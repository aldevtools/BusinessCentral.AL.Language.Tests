// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-gotorecord-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onfindrecord-page-trigger
// Scope: in-scope (Cloud). TestPage, no UI handlers.
// Fixtures used: Probe Observer (codeunit 69160); own table 68971, log codeunit 68972, pages 68973, 68974 and 68976, test codeunit 68975
// Probe (al-runner issue 12431): TestPage.GoToRecord after TestPage.Filter.SetFilter on a list with a temporary source table that
//   OnOpenPage fills with ten rows and leaves Rec on the last one, whose OnFindRecord answers Rec.Find(Which) and which has
//   OnAfterGetRecord. Cells vary which rows the filter leaves (the last two, the first two, two in the middle, one, five), where Rec
//   stands at the filter and the order of the GoToRecord calls; controls without a filter, OnFindRecord or OnAfterGetRecord.
// Observed: after the open, after SetFilter and after each GoToRecord, the log (F:<which>=<answer>@<row Rec stands on> for
//   OnFindRecord, R:<row> for OnAfterGetRecord), the result, the row shown and the variable column that holds the row OnAfterGetRecord read last.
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
        OnFirst: Boolean;

    procedure Setup(NewFirstMatch: Integer; NewLastMatch: Integer)
    begin
        Entries := '';
        FirstMatch := NewFirstMatch;
        LastMatch := NewLastMatch;
        OnFirst := false;
    end;

    procedure StandOnFirst()
    begin
        OnFirst := true;
    end;

    procedure StandsOnFirst(): Boolean
    begin
        exit(OnFirst);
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
                field(Seen; Seen) { ApplicationArea = All; }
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
        if Log.StandsOnFirst() then
            Rec.FindFirst();
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
        Before: Code[20];
    begin
        Before := Rec."Order No.";
        Found := Rec.Find(Which);
        Log.Add('F:' + Before + Which + '=' + Format(Found) + '@' + Rec."Order No.");
        exit(Found);
    end;

    trigger OnAfterGetRecord()
    begin
        Seen := Rec."Order No.";
        Log.Add('R:' + Rec."Order No.");
    end;

    var
        Log: Codeunit "LT GF Log";
        Seen: Code[20];
}

page 68976 "LT GF Find Only List"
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
                field(Seen; Seen) { ApplicationArea = All; }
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
        if Log.StandsOnFirst() then
            Rec.FindFirst();
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
        Before: Code[20];
    begin
        Before := Rec."Order No.";
        Found := Rec.Find(Which);
        Log.Add('F:' + Before + Which + '=' + Format(Found) + '@' + Rec."Order No.");
        exit(Found);
    end;

    var
        Log: Codeunit "LT GF Log";
        Seen: Code[20];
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
                field(Seen; Seen) { ApplicationArea = All; }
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
        if Log.StandsOnFirst() then
            Rec.FindFirst();
    end;

    trigger OnAfterGetRecord()
    begin
        Seen := Rec."Order No.";
        Log.Add('R:' + Rec."Order No.");
    end;

    var
        Log: Codeunit "LT GF Log";
        Seen: Code[20];
}

codeunit 68975 "LT GF GoTo After Filter Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT GF Log";
        Observer: Codeunit "Probe Observer";

    [TryFunction]
    local procedure TryGoTo(var P: TestPage "LT GF Find List"; OrderNo: Code[20]; var Found: Boolean)
    var
        TempRow: Record "LT GF Row" temporary;
    begin
        TempRow."Order No." := OrderNo;
        TempRow."Line No." := 10000;
        Found := P.GoToRecord(TempRow);
    end;

    local procedure GoTo(var P: TestPage "LT GF Find List"; OrderNo: Code[20])
    var
        Found: Boolean;
    begin
        if TryGoTo(P, OrderNo, Found) then begin
            Observer.Observe(OrderNo + '-goto', Format(Found));
            Observer.Observe(OrderNo + '-shown', P."Order No.".Value() + '|' + P.Seen.Value());
        end else
            Observer.ObserveError(OrderNo + '-goto');
        Observer.Observe(OrderNo + '-log', Log.Take());
    end;

    [TryFunction]
    local procedure TryGoToPlain(var P: TestPage "LT GF Plain List"; OrderNo: Code[20]; var Found: Boolean)
    var
        TempRow: Record "LT GF Row" temporary;
    begin
        TempRow."Order No." := OrderNo;
        TempRow."Line No." := 10000;
        Found := P.GoToRecord(TempRow);
    end;

    local procedure GoToPlain(var P: TestPage "LT GF Plain List"; OrderNo: Code[20])
    var
        Found: Boolean;
    begin
        if TryGoToPlain(P, OrderNo, Found) then begin
            Observer.Observe(OrderNo + '-goto', Format(Found));
            Observer.Observe(OrderNo + '-shown', P."Order No.".Value() + '|' + P.Seen.Value());
        end else
            Observer.ObserveError(OrderNo + '-goto');
        Observer.Observe(OrderNo + '-log', Log.Take());
    end;

    [TryFunction]
    local procedure TryGoToNoRead(var P: TestPage "LT GF Find Only List"; OrderNo: Code[20]; var Found: Boolean)
    var
        TempRow: Record "LT GF Row" temporary;
    begin
        TempRow."Order No." := OrderNo;
        TempRow."Line No." := 10000;
        Found := P.GoToRecord(TempRow);
    end;

    local procedure GoToNoRead(var P: TestPage "LT GF Find Only List"; OrderNo: Code[20])
    var
        Found: Boolean;
    begin
        if TryGoToNoRead(P, OrderNo, Found) then begin
            Observer.Observe(OrderNo + '-goto', Format(Found));
            Observer.Observe(OrderNo + '-shown', P."Order No.".Value() + '|' + P.Seen.Value());
        end else
            Observer.ObserveError(OrderNo + '-goto');
        Observer.Observe(OrderNo + '-log', Log.Take());
    end;

    [TryFunction]
    local procedure TrySetBikeFilter(var P: TestPage "LT GF Find List")
    begin
        P.Filter.SetFilter("Item No.", 'BIKE');
    end;

    local procedure SetBikeFilter(var P: TestPage "LT GF Find List")
    begin
        if TrySetBikeFilter(P) then
            Observer.Observe('filter-shown', P."Order No.".Value())
        else
            Observer.ObserveError('filter');
        Observer.Observe('filter-log', Log.Take());
    end;

    [TryFunction]
    local procedure TrySetBikeFilterPlain(var P: TestPage "LT GF Plain List")
    begin
        P.Filter.SetFilter("Item No.", 'BIKE');
    end;

    local procedure SetBikeFilterPlain(var P: TestPage "LT GF Plain List")
    begin
        if TrySetBikeFilterPlain(P) then
            Observer.Observe('filter-shown', P."Order No.".Value())
        else
            Observer.ObserveError('filter');
        Observer.Observe('filter-log', Log.Take());
    end;

    [TryFunction]
    local procedure TrySetBikeFilterNoRead(var P: TestPage "LT GF Find Only List")
    begin
        P.Filter.SetFilter("Item No.", 'BIKE');
    end;

    local procedure SetBikeFilterNoRead(var P: TestPage "LT GF Find Only List")
    begin
        if TrySetBikeFilterNoRead(P) then
            Observer.Observe('filter-shown', P."Order No.".Value())
        else
            Observer.ObserveError('filter');
        Observer.Observe('filter-log', Log.Take());
    end;

    local procedure Initialize(FirstMatch: Integer; LastMatch: Integer)
    begin
        Observer.Discard();
        Log.Setup(FirstMatch, LastMatch);
    end;

    [Test]
    procedure LastTwo_GoToRecordFirstThenSecond()
    // CLAIM: the filter leaves the last two rows
    var
        P: TestPage "LT GF Find List";
    begin
        Initialize(9, 10);
        P.OpenView();
        Observer.Observe('open-shown', P."Order No.".Value());
        Observer.Observe('open-log', Log.Take());
        SetBikeFilter(P);
        GoTo(P, 'O109');
        GoTo(P, 'O110');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure LastTwo_GoToRecordFirstThenSecond_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure LastTwo_GoToRecordSecondThenFirst()
    // CLAIM: the filter leaves the last two rows, GoToRecord goes to the second first
    var
        P: TestPage "LT GF Find List";
    begin
        Initialize(9, 10);
        P.OpenView();
        Observer.Observe('open-shown', P."Order No.".Value());
        Observer.Observe('open-log', Log.Take());
        SetBikeFilter(P);
        GoTo(P, 'O110');
        GoTo(P, 'O109');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure LastTwo_GoToRecordSecondThenFirst_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure FirstTwo_GoToRecordFirstThenSecond()
    // CLAIM: the filter leaves the first two rows
    var
        P: TestPage "LT GF Find List";
    begin
        Initialize(1, 2);
        P.OpenView();
        Observer.Observe('open-shown', P."Order No.".Value());
        Observer.Observe('open-log', Log.Take());
        SetBikeFilter(P);
        GoTo(P, 'O101');
        GoTo(P, 'O102');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure FirstTwo_GoToRecordFirstThenSecond_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure MiddleTwo_GoToRecordFirstThenSecond()
    // CLAIM: the filter leaves two rows in the middle
    var
        P: TestPage "LT GF Find List";
    begin
        Initialize(5, 6);
        P.OpenView();
        Observer.Observe('open-shown', P."Order No.".Value());
        Observer.Observe('open-log', Log.Take());
        SetBikeFilter(P);
        GoTo(P, 'O105');
        GoTo(P, 'O106');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure MiddleTwo_GoToRecordFirstThenSecond_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure LastOnly_GoToRecord()
    // CLAIM: the filter leaves the last row only
    var
        P: TestPage "LT GF Find List";
    begin
        Initialize(10, 10);
        P.OpenView();
        Observer.Observe('open-shown', P."Order No.".Value());
        Observer.Observe('open-log', Log.Take());
        SetBikeFilter(P);
        GoTo(P, 'O110');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure LastOnly_GoToRecord_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure MiddleOnly_GoToRecord()
    // CLAIM: the filter leaves one row in the middle
    var
        P: TestPage "LT GF Find List";
    begin
        Initialize(5, 5);
        P.OpenView();
        Observer.Observe('open-shown', P."Order No.".Value());
        Observer.Observe('open-log', Log.Take());
        SetBikeFilter(P);
        GoTo(P, 'O105');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure MiddleOnly_GoToRecord_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure LastFive_GoToRecordFirstLastThird()
    // CLAIM: the filter leaves the last five rows
    var
        P: TestPage "LT GF Find List";
    begin
        Initialize(6, 10);
        P.OpenView();
        Observer.Observe('open-shown', P."Order No.".Value());
        Observer.Observe('open-log', Log.Take());
        SetBikeFilter(P);
        GoTo(P, 'O106');
        GoTo(P, 'O110');
        GoTo(P, 'O108');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure LastFive_GoToRecordFirstLastThird_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure MiddleFive_GoToRecordFirstLastThird()
    // CLAIM: the filter leaves five rows in the middle
    var
        P: TestPage "LT GF Find List";
    begin
        Initialize(5, 9);
        P.OpenView();
        Observer.Observe('open-shown', P."Order No.".Value());
        Observer.Observe('open-log', Log.Take());
        SetBikeFilter(P);
        GoTo(P, 'O105');
        GoTo(P, 'O109');
        GoTo(P, 'O107');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure MiddleFive_GoToRecordFirstLastThird_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure NoFilter_GoToRecordNinthThenTenth()
    // CLAIM: control: no filter
    var
        P: TestPage "LT GF Find List";
    begin
        Initialize(9, 10);
        P.OpenView();
        Observer.Observe('open-shown', P."Order No.".Value());
        Observer.Observe('open-log', Log.Take());
        GoTo(P, 'O109');
        GoTo(P, 'O110');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure NoFilter_GoToRecordNinthThenTenth_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure PlainList_LastTwo_GoToRecordFirstThenSecond()
    // CLAIM: control: the same list without OnFindRecord
    var
        P: TestPage "LT GF Plain List";
    begin
        Initialize(9, 10);
        P.OpenView();
        Observer.Observe('open-shown', P."Order No.".Value());
        Observer.Observe('open-log', Log.Take());
        SetBikeFilterPlain(P);
        GoToPlain(P, 'O109');
        GoToPlain(P, 'O110');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure PlainList_LastTwo_GoToRecordFirstThenSecond_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure LastTwo_RecOnFirstAtOpen_GoToRecordFirstThenSecond()
    // CLAIM: OnOpenPage leaves Rec on the first row
    var
        P: TestPage "LT GF Find List";
    begin
        Initialize(9, 10);
        Log.StandOnFirst();
        P.OpenView();
        Observer.Observe('open-shown', P."Order No.".Value());
        Observer.Observe('open-log', Log.Take());
        SetBikeFilter(P);
        GoTo(P, 'O109');
        GoTo(P, 'O110');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure LastTwo_RecOnFirstAtOpen_GoToRecordFirstThenSecond_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure LastTwo_GoToRecordBeforeFilter_GoToRecordFirstThenSecond()
    // CLAIM: the test stands on the second row before the filter
    var
        P: TestPage "LT GF Find List";
    begin
        Initialize(9, 10);
        P.OpenView();
        Observer.Observe('open-shown', P."Order No.".Value());
        Observer.Observe('open-log', Log.Take());
        GoTo(P, 'O102');
        SetBikeFilter(P);
        GoTo(P, 'O109');
        GoTo(P, 'O110');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure LastTwo_GoToRecordBeforeFilter_GoToRecordFirstThenSecond_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure NoRowTrigger_LastTwo_GoToRecordFirstThenSecond()
    // CLAIM: control: the same list without OnAfterGetRecord
    var
        P: TestPage "LT GF Find Only List";
    begin
        Initialize(9, 10);
        P.OpenView();
        Observer.Observe('open-shown', P."Order No.".Value());
        Observer.Observe('open-log', Log.Take());
        SetBikeFilterNoRead(P);
        GoToNoRead(P, 'O109');
        GoToNoRead(P, 'O110');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure NoRowTrigger_LastTwo_GoToRecordFirstThenSecond_More1()
    begin
        Observer.More();
    end;
}
