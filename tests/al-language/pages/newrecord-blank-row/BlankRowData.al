// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-trigger-onnewrecord
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects: this folder (tables, log, pages, test codeunits)
// local object: the pages and the SingleInstance log of the blank-row probe; each test codeunit opens one page shape
// Probe: al-runner issue 6924; written against BC on the corpus CI matrix (27.5, 28.5, 29.0); every literal asserted below is what that tier produced.
// Existing cases compared (corpus standing rule 4): pages/opennew-findrecord/OpenNewFindRecord.al (OpenNew over an empty table without a view filter, OnFindRecord trace),
//   pages/triggers/FilterChangeNewLine.al (SetValue after a filter on a TestPage) and pages/actions/ActionFilterEmptyView.al (the cursor after an action leaves no row) assert other facts.
//   The cells here assert which of OnNewRecord and OnAfterGetCurrRecord run, how often and in what order, when a page opens over a view that holds no row, and none of them repeats an existing case.
// Facts: a TestPage (or Page.Run / Page.RunModal with a handler) opens a page whose OnOpenPage filters the table to an empty view, and whose
//   OnNewRecord logs or raises. Axes: page type, the repeater property Editable, the page's own Editable (property, CurrPage.Editable), open mode,
//   error shape, rows outside the view, AfterGetCurrRecord, system parts, CurrPage.Update, a subscriber that empties the view, calls after the open.
// singleinstance-shared-on-purpose: the page triggers and the test share one log; every test resets it with Start() first and no test reads what another left
table 54240 "BRW Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[20]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 54241 "BRW Head"
{
    fields
    {
        field(1; Code; Code[10]) { }
    }
    keys
    {
        key(PK; Code) { Clustered = true; }
    }
}

codeunit 54242 "BRW Log"
{
    SingleInstance = true;

    var
        TrailText: Text;
        FactN: List of [Text];
        FactV: List of [Text];
        HideFlag: Boolean;
        RaiseMode: Integer;
        NewErr: Label 'BRW new raised';

    procedure Start(Hide: Boolean; Raise: Integer)
    begin
        TrailText := '';
        Clear(FactN);
        Clear(FactV);
        HideFlag := Hide;
        RaiseMode := Raise;
    end;

    procedure Hide(): Boolean
    begin
        exit(HideFlag);
    end;

    procedure Step(Name: Text)
    begin
        TrailText += Name + ';';
    end;

    procedure NewRec(var Rec: Record "BRW Row")
    begin
        Step('New');
        case RaiseMode of
            1:
                Error(NewErr);
            2:
                Error('');
            3:
                Rec.TestField(Id);
        end;
    end;

    procedure Fact(Name: Text; Value: Text)
    begin
        FactN.Add(Name);
        FactV.Add(Value);
    end;

    procedure Dump(var Obs: Codeunit "Probe Observer")
    var
        I: Integer;
    begin
        Obs.Observe('trail', TrailText);
        for I := 1 to FactN.Count() do
            Obs.Observe(FactN.Get(I), FactV.Get(I));
    end;
}
