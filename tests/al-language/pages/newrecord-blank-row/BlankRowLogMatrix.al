// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-trigger-onnewrecord
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects: this folder (tables of Data.al, log, pages, test codeunits)
// local object: the pages and the SingleInstance log of the blank-row matrix (second part); each test codeunit opens one page shape
// Probe: al-runner issue 6924; written against BC on the corpus CI matrix (27.5, 28.5, 29.0); every literal asserted below is what that tier produced.
// Existing cases compared (corpus standing rule 4): pages/opennew-findrecord/OpenNewFindRecord.al (OpenNew over an empty table without a view filter, OnFindRecord trace),
//   pages/triggers/FilterChangeNewLine.al (SetValue after a filter on a TestPage) and pages/actions/ActionFilterEmptyView.al (the cursor after an action leaves no row) assert other facts.
//   The cells here assert which of OnNewRecord and OnAfterGetCurrRecord run, how often and in what order, when a page opens over a view that holds no row, and none of them repeats an existing case.
// Facts: a TestPage (or Page.Run / Page.RunModal with a handler) opens a page whose OnOpenPage filters the table to an empty view, and whose
//   OnNewRecord logs or raises. Axes: page type (Card, Document, List, Worksheet, ListPlus), open route, page and repeater Editable, InsertAllowed,
//   SourceTableTemporary, OnFindRecord, error shape (Error text, empty, TestField, ErrorInfo), and the calls after the landing (First, Next, Previous,
//   Last, New, GoToRecord, filter, insert and delete of the last row, Value and SetValue on a row control and on a page variable, Close).
// singleinstance-shared-on-purpose: the page triggers and the test share one log; every test resets it with Start() first and no test reads what another left
codeunit 54302 "BRX Log"
{
    SingleInstance = true;

    var
        TrailText: Text;
        OpsT: Text;
        FactN: List of [Text];
        FactV: List of [Text];
        HideFlag: Boolean;
        AssignFlag: Boolean;
        ClosedFlag: Boolean;
        RaiseMode: Integer;
        Side: Record "BRX Side";
        NewErr: Label 'BRX new raised';

    procedure Start(Hide: Boolean; Raise: Integer; Assign: Boolean; Ops: Text)
    begin
        TrailText := '';
        Clear(FactN);
        Clear(FactV);
        HideFlag := Hide;
        RaiseMode := Raise;
        AssignFlag := Assign;
        OpsT := Ops;
        ClosedFlag := false;
        Side.DeleteAll();
    end;

    procedure Hide(): Boolean
    begin
        exit(HideFlag);
    end;

    procedure OpsText(): Text
    begin
        exit(OpsT);
    end;

    procedure SetClosed()
    begin
        ClosedFlag := true;
    end;

    procedure IsClosed(): Boolean
    begin
        exit(ClosedFlag);
    end;

    procedure Step(Name: Text)
    begin
        TrailText += Name + ';';
    end;

    procedure StepRec(Name: Text; var Rec: Record "BRW Row")
    begin
        Step(Name + '(' + Format(Rec.Id) + '|' + Rec.Name + ')');
    end;

    procedure NewRec(var Rec: Record "BRW Row")
    var
        Info: ErrorInfo;
    begin
        StepRec('New', Rec);
        if AssignFlag then
            Rec.Name := 'assigned';
        case RaiseMode of
            1:
                Error(NewErr);
            2:
                Error('');
            7:
                begin
                    Side.Id := Side.Count() + 1;
                    Side.Insert();
                    Error(NewErr);
                end;
            3:
                Rec.TestField(Id);
            4:
                begin
                    Info := ErrorInfo.Create('BRX info raised');
                    Error(Info);
                end;
            5:
                begin
                    Info := ErrorInfo.Create();
                    Error(Info);
                end;
            6:
                begin
                    Info := ErrorInfo.Create('BRX info collectible', true);
                    Error(Info);
                end;
        end;
    end;

    procedure SideFact(Tag: Text)
    begin
        if RaiseMode = 7 then
            Fact('side.' + Tag, Format(Side.Count()));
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
        SideFact('end');
        Obs.Observe('trail', TrailText);
        for I := 1 to FactN.Count() do
            Obs.Observe(FactN.Get(I), FactV.Get(I));
    end;
}
