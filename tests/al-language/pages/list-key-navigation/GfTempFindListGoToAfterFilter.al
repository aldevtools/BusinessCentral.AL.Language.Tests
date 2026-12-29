// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-gotorecord-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onfindrecord-page-trigger
// Scope: in-scope (Cloud). TestPage, no UI handlers.
// Fixtures used: Probe Observer (codeunit 69160); own table 68971, log codeunit 68972, pages 68973 and 68974, test codeunit 68975
// Probe (al-runner issue 12431): TestPage.GoToRecord after TestPage.Filter.SetFilter on a list with a temporary source table that
//   OnOpenPage fills with ten rows and leaves Rec on the last one, whose OnFindRecord answers Rec.Find(Which) and which has
//   OnAfterGetRecord. Cells vary which rows the filter leaves (the last two, the first two, two in the middle, one, five) and the
//   order of the GoToRecord calls, plus a control without a filter and one without OnFindRecord.
// Observed: after the open, after SetFilter and after each GoToRecord, the log (F:<which>=<answer>@<row Rec stands on> for
//   OnFindRecord, R:<row> for OnAfterGetRecord), the result, the row shown and the variable column OnAfterGetRecord sets.
// local object: the page's own trigger calls are what the test checks
// BC versions: 27, 28, 29

table 68971 "LT GF Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Order No."; Code[20]) { DataClassification = SystemMetadata; }
        field(2; "Line No."; Integer) { DataClassification = SystemMetadata; }
        field(3; "Item No."; Code[20]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Order No.", "Line No.") { Clustered = true; }
    }
}

codeunit 68972 "LT GF Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        FirstMatch: Integer;
        LastMatch: Integer;

    procedure Setup(NewFirstMatch: Integer; NewLastMatch: Integer)
    begin
        Entries := '';
        FirstMatch := NewFirstMatch;
        LastMatch := NewLastMatch;
    end;

    procedure Matches(No: Integer): Boolean
    begin
        exit((No >= FirstMatch) and (No <= LastMatch));
    end;

    procedure Add(Line: Text)
    begin
        Entries += Line + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;
}

page 68973 "LT GF Find List"
{
    PageType = List;
    SourceTable = "LT GF Row";
    SourceTableTemporary = true;
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Order No."; Rec."Order No.") { ApplicationArea = All; }
                field("Item No."; Rec."Item No.") { ApplicationArea = All; }
                field(Flag; Flag) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        No: Integer;
    begin
        Rec.Reset();
        Rec.DeleteAll(false);
        for No := 1 to 10 do begin
            Rec.Init();
            Rec."Order No." := 'O' + Format(100 + No);
            Rec."Line No." := 10000;
            if Log.Matches(No) then
                Rec."Item No." := 'BIKE'
            else
                Rec."Item No." := 'CART';
            Rec.Insert(false);
        end;
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('F:' + Which + '=' + Format(Found) + '@' + Rec."Order No.");
        exit(Found);
    end;

    trigger OnAfterGetRecord()
    begin
        Flag := Rec."Order No." = 'O110';
        Log.Add('R:' + Rec."Order No.");
    end;

    var
        Log: Codeunit "LT GF Log";
        Flag: Boolean;
}

page 68974 "LT GF Plain List"
{
    PageType = List;
    SourceTable = "LT GF Row";
    SourceTableTemporary = true;
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Order No."; Rec."Order No.") { ApplicationArea = All; }
                field("Item No."; Rec."Item No.") { ApplicationArea = All; }
                field(Flag; Flag) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        No: Integer;
    begin
        Rec.Reset();
        Rec.DeleteAll(false);
        for No := 1 to 10 do begin
            Rec.Init();
            Rec."Order No." := 'O' + Format(100 + No);
            Rec."Line No." := 10000;
            if Log.Matches(No) then
                Rec."Item No." := 'BIKE'
            else
                Rec."Item No." := 'CART';
            Rec.Insert(false);
        end;
    end;

    trigger OnAfterGetRecord()
    begin
        Flag := Rec."Order No." = 'O110';
        Log.Add('R:' + Rec."Order No.");
    end;

    var
        Log: Codeunit "LT GF Log";
        Flag: Boolean;
}

codeunit 68975 "LT GF GoTo After Filter Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT GF Log";
        Observer: Codeunit "Probe Observer";

    local procedure GoTo(var P: TestPage "LT GF Find List"; OrderNo: Code[20])
    var
        TempRow: Record "LT GF Row" temporary;
    begin
        TempRow."Order No." := OrderNo;
        TempRow."Line No." := 10000;
        Observer.Observe(OrderNo + '-goto', Format(P.GoToRecord(TempRow)));
        Observer.Observe(OrderNo + '-shown', P."Order No.".Value() + '|' + Format(P.Flag.AsBoolean()));
        Observer.Observe(OrderNo + '-log', Log.Take());
    end;

    local procedure GoToPlain(var P: TestPage "LT GF Plain List"; OrderNo: Code[20])
    var
        TempRow: Record "LT GF Row" temporary;
    begin
        TempRow."Order No." := OrderNo;
        TempRow."Line No." := 10000;
        Observer.Observe(OrderNo + '-goto', Format(P.GoToRecord(TempRow)));
        Observer.Observe(OrderNo + '-shown', P."Order No.".Value() + '|' + Format(P.Flag.AsBoolean()));
        Observer.Observe(OrderNo + '-log', Log.Take());
    end;

    [Test]
    procedure LastTwo_GoToRecordFirstThenSecond()
    // CLAIM: the filter leaves the last two rows
    var
        P: TestPage "LT GF Find List";
    begin
        Log.Setup(9, 10);
        P.OpenView();
        Observer.Observe('open-shown', P."Order No.".Value());
        Observer.Observe('open-log', Log.Take());
        P.Filter.SetFilter("Item No.", 'BIKE');
        Observer.Observe('filter-shown', P."Order No.".Value());
        Observer.Observe('filter-log', Log.Take());
        GoTo(P, 'O109');
        GoTo(P, 'O110');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure LastTwo_GoToRecordSecondThenFirst()
    // CLAIM: the filter leaves the last two rows, GoToRecord goes to the second first
    var
        P: TestPage "LT GF Find List";
    begin
        Log.Setup(9, 10);
        P.OpenView();
        Observer.Observe('open-shown', P."Order No.".Value());
        Observer.Observe('open-log', Log.Take());
        P.Filter.SetFilter("Item No.", 'BIKE');
        Observer.Observe('filter-shown', P."Order No.".Value());
        Observer.Observe('filter-log', Log.Take());
        GoTo(P, 'O110');
        GoTo(P, 'O109');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FirstTwo_GoToRecordFirstThenSecond()
    // CLAIM: the filter leaves the first two rows
    var
        P: TestPage "LT GF Find List";
    begin
        Log.Setup(1, 2);
        P.OpenView();
        Observer.Observe('open-shown', P."Order No.".Value());
        Observer.Observe('open-log', Log.Take());
        P.Filter.SetFilter("Item No.", 'BIKE');
        Observer.Observe('filter-shown', P."Order No.".Value());
        Observer.Observe('filter-log', Log.Take());
        GoTo(P, 'O101');
        GoTo(P, 'O102');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure MiddleTwo_GoToRecordFirstThenSecond()
    // CLAIM: the filter leaves two rows in the middle
    var
        P: TestPage "LT GF Find List";
    begin
        Log.Setup(5, 6);
        P.OpenView();
        Observer.Observe('open-shown', P."Order No.".Value());
        Observer.Observe('open-log', Log.Take());
        P.Filter.SetFilter("Item No.", 'BIKE');
        Observer.Observe('filter-shown', P."Order No.".Value());
        Observer.Observe('filter-log', Log.Take());
        GoTo(P, 'O105');
        GoTo(P, 'O106');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure LastOnly_GoToRecord()
    // CLAIM: the filter leaves the last row only
    var
        P: TestPage "LT GF Find List";
    begin
        Log.Setup(10, 10);
        P.OpenView();
        Observer.Observe('open-shown', P."Order No.".Value());
        Observer.Observe('open-log', Log.Take());
        P.Filter.SetFilter("Item No.", 'BIKE');
        Observer.Observe('filter-shown', P."Order No.".Value());
        Observer.Observe('filter-log', Log.Take());
        GoTo(P, 'O110');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure MiddleOnly_GoToRecord()
    // CLAIM: the filter leaves one row in the middle
    var
        P: TestPage "LT GF Find List";
    begin
        Log.Setup(5, 5);
        P.OpenView();
        Observer.Observe('open-shown', P."Order No.".Value());
        Observer.Observe('open-log', Log.Take());
        P.Filter.SetFilter("Item No.", 'BIKE');
        Observer.Observe('filter-shown', P."Order No.".Value());
        Observer.Observe('filter-log', Log.Take());
        GoTo(P, 'O105');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure LastFive_GoToRecordFirstLastThird()
    // CLAIM: the filter leaves the last five rows
    var
        P: TestPage "LT GF Find List";
    begin
        Log.Setup(6, 10);
        P.OpenView();
        Observer.Observe('open-shown', P."Order No.".Value());
        Observer.Observe('open-log', Log.Take());
        P.Filter.SetFilter("Item No.", 'BIKE');
        Observer.Observe('filter-shown', P."Order No.".Value());
        Observer.Observe('filter-log', Log.Take());
        GoTo(P, 'O106');
        GoTo(P, 'O110');
        GoTo(P, 'O108');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure MiddleFive_GoToRecordFirstLastThird()
    // CLAIM: the filter leaves five rows in the middle
    var
        P: TestPage "LT GF Find List";
    begin
        Log.Setup(3, 7);
        P.OpenView();
        Observer.Observe('open-shown', P."Order No.".Value());
        Observer.Observe('open-log', Log.Take());
        P.Filter.SetFilter("Item No.", 'BIKE');
        Observer.Observe('filter-shown', P."Order No.".Value());
        Observer.Observe('filter-log', Log.Take());
        GoTo(P, 'O103');
        GoTo(P, 'O107');
        GoTo(P, 'O105');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure NoFilter_GoToRecordNinthThenTenth()
    // CLAIM: control: no filter
    var
        P: TestPage "LT GF Find List";
    begin
        Log.Setup(9, 10);
        P.OpenView();
        Observer.Observe('open-shown', P."Order No.".Value());
        Observer.Observe('open-log', Log.Take());
        GoTo(P, 'O109');
        GoTo(P, 'O110');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure PlainList_LastTwo_GoToRecordFirstThenSecond()
    // CLAIM: control: the same list without OnFindRecord
    var
        P: TestPage "LT GF Plain List";
    begin
        Log.Setup(9, 10);
        P.OpenView();
        Observer.Observe('open-shown', P."Order No.".Value());
        Observer.Observe('open-log', Log.Take());
        P.Filter.SetFilter("Item No.", 'BIKE');
        Observer.Observe('filter-shown', P."Order No.".Value());
        Observer.Observe('filter-log', Log.Take());
        GoToPlain(P, 'O109');
        GoToPlain(P, 'O110');
        P.Close();
        Observer.Finish();
    end;
}
