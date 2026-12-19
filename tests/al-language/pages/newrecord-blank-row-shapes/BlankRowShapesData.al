// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-trigger-onnewrecord
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects: this folder (tables, log, pages, test codeunits)
// local object: pages, tables and the SingleInstance log of the blank-row shapes probe; each test codeunit opens one page shape
// Probe: al-runner issue 6924, pull request 10950 review findings; every literal asserted below is what BC produced on 27.5, 28.5 and 29.0.
// Existing cases compared (corpus standing rule 4): pages/newrecord-blank-row (open pull request) pins the empty-view open of the plain page types,
//   the held OnNewRecord error and the calls on the blank row. The cells here add what that folder does not hold: the calls after a row appears,
//   page variable and Rec field controls after the held error, InsertAllowed = false with the repeater Editable true and false, pages with a part,
//   a handed record whose filter excludes the blank row, OpenNew over a table with rows, TestField after a filter, a Card with Editable = false,
//   and the number of OnFindRecord reads under Page.Run and RunModal.
// Facts: a TestPage (or Page.Run / Page.RunModal with a handler) opens a page; the trail records which page triggers run and in what order,
//   and each call after the open records its result or error text.
// singleinstance-shared-on-purpose: the page triggers and the test share one log; every test resets it with Start() first and no test reads what another left
table 55706 "BRY Row"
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

table 55707 "BRY Det"
{
    fields
    {
        field(1; Id; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 55708 "BRY Log"
{
    SingleInstance = true;

    var
        TrailText: Text;
        OpsT: Text;
        FactN: List of [Text];
        FactV: List of [Text];
        HideFlag: Boolean;
        ClosedFlag: Boolean;
        RaiseMode: Integer;
        NewErr: Label 'BRY new raised';

    procedure Start(Hide: Boolean; Raise: Integer; Ops: Text)
    begin
        TrailText := '';
        Clear(FactN);
        Clear(FactV);
        HideFlag := Hide;
        RaiseMode := Raise;
        OpsT := Ops;
        ClosedFlag := false;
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

    procedure StepRec(Name: Text; var Rec: Record "BRY Row")
    begin
        Step(Name + '(' + Format(Rec.Id) + '|' + Rec.Name + ')');
    end;

    procedure NewRec(var Rec: Record "BRY Row")
    begin
        StepRec('New', Rec);
        case RaiseMode of
            1:
                Error(NewErr);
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
