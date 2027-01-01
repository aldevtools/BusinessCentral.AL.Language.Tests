// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-gotorecord-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onfindrecord-page-trigger
// Scope: in-scope (Cloud). TestPage, no UI handlers.
// Fixtures used: Probe Observer (codeunit 69160); own table 68971, setup codeunit 68972, SH Trace (codeunit 53001), pages 68973, 68974, 68976 and 68977, test codeunit 68975
// Probe (al-runner issue 12431; values from the CI run on BC 27.5, 28.5 and 29.0, the same on all three): TestPage.GoToRecord
//   after TestPage.Filter.SetFilter on a list with a temporary source table that OnOpenPage fills with ten rows and leaves Rec on
//   the last one (some PlainFind_* cells use 2, 30, 60 or 70 rows, or leave Rec elsewhere), whose OnFindRecord answers Rec.Find(Which) and which has OnAfterGetRecord. Cells vary which rows the filter
//   leaves (none, the last two, the first two, two in the middle, one, three, five, 19, 20 or 60), whether OnOpenPage leaves Rec on the first row instead, a
//   GoToRecord before the filter and the order of the GoToRecord calls; controls without a filter, OnFindRecord or
//   OnAfterGetRecord.
// Observed: after the open, after SetFilter and after each GoToRecord, the log (F:<row Rec stood on><which>=<answer>@<row
//   after> for OnFindRecord, R:<row> for OnAfterGetRecord), the result, the row shown and the variable column OnAfterGetRecord
//   sets, as shown for that row. The PlainFind_* cells observe only after SetFilter and after each GoToRecord.
// Result: on the pages that log OnFindRecord (68973, 68976), SetFilter asks OnFindRecord('-') and stands on the first match; with OnAfterGetRecord
//   it reads the matches forward, and the GoToRecord calls then run neither OnFindRecord nor OnAfterGetRecord.
//   The PlainFind_* cells (page 68977, OnFindRecord exactly exit(Rec.Find(Which)), which logs nothing) show the same after
//   SetFilter with 0, 1, 2, 3, 5, 19, 20 and 60 matching rows, from several positions of Rec, after a GoToRecord and on a
//   second SetFilter: the first match shown, the matches read forward, 20 rows at most.
// The *Open_* cells (al-runner issue 12438; pages 68973, 68974 and 68977, 1, 2, 10 or 30 rows, Rec left on various rows) observe
//   the open and then First(); the *ThenFirst cells move with Next(), Previous() or Last() in between. BC shows the row Rec was left on, reads from it forward up to 20 rows, reads it again when it
//   read more than one, then reads up to 20 rows above it. First() past the rows held, also after Next() or Previous(), reads
//   the row the page stands on, the top row held and on to the first; Last() does the same downward.
// Not measured: OpenEdit, OnNextRecord, OnAfterGetCurrRecord, a database source, other page types, a part, a page extension,
//   GoToRecord with more than 20 matching rows, SetCurrentKey and Ascending.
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

codeunit 68972 "LT GF Setup"
{
    SingleInstance = true;

    var
        FirstMatch: Integer;
        LastMatch: Integer;
        OnFirst: Boolean;
        Total: Integer;
        StandNo: Integer;

    procedure Setup(NewFirstMatch: Integer; NewLastMatch: Integer)
    begin
        FirstMatch := NewFirstMatch;
        LastMatch := NewLastMatch;
        OnFirst := false;
        Total := 10;
        StandNo := 0;
    end;

    procedure SetTotal(NewTotal: Integer)
    begin
        Total := NewTotal;
    end;

    procedure Rows(): Integer
    begin
        exit(Total);
    end;

    procedure StandOn(No: Integer)
    begin
        StandNo := No;
    end;

    procedure StandsOn(): Integer
    begin
        exit(StandNo);
    end;

    procedure Matches(No: Integer): Boolean
    begin
        exit((No >= FirstMatch) and (No <= LastMatch));
    end;

    procedure StandOnFirst()
    begin
        OnFirst := true;
    end;

    procedure StandsOnFirst(): Boolean
    begin
        exit(OnFirst);
    end;
}
page 68977 "LT GF Rec Find List"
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
        for No := 1 to Setup.Rows() do begin
            Rec.Init();
            Rec."Order No." := 'O' + Format(100 + No);
            Rec."Line No." := 10000;
            if Setup.Matches(No) then
                Rec."Item No." := 'BIKE'
            else
                Rec."Item No." := 'CART';
            Rec.Insert(false);
        end;
        if Setup.StandsOnFirst() then
            Rec.FindFirst();
        if Setup.StandsOn() <> 0 then
            Rec.Get('O' + Format(100 + Setup.StandsOn()), 10000);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(Rec.Find(Which));
    end;

    trigger OnAfterGetRecord()
    begin
        Seen := Rec."Order No.";
        Trace.Add('R:' + Rec."Order No.");
    end;

    var
        Setup: Codeunit "LT GF Setup";
        Trace: Codeunit "SH Trace";
        Seen: Code[20];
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
        for No := 1 to Setup.Rows() do begin
            Rec.Init();
            Rec."Order No." := 'O' + Format(100 + No);
            Rec."Line No." := 10000;
            if Setup.Matches(No) then
                Rec."Item No." := 'BIKE'
            else
                Rec."Item No." := 'CART';
            Rec.Insert(false);
        end;
        if Setup.StandsOnFirst() then
            Rec.FindFirst();
        if Setup.StandsOn() <> 0 then
            Rec.Get('O' + Format(100 + Setup.StandsOn()), 10000);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
        Before: Code[20];
    begin
        Before := Rec."Order No.";
        Found := Rec.Find(Which);
        Trace.Add('F:' + Before + Which + '=' + Format(Found) + '@' + Rec."Order No.");
        exit(Found);
    end;

    trigger OnAfterGetRecord()
    begin
        Seen := Rec."Order No.";
        Trace.Add('R:' + Rec."Order No.");
    end;

    var
        Setup: Codeunit "LT GF Setup";
        Trace: Codeunit "SH Trace";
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
            if Setup.Matches(No) then
                Rec."Item No." := 'BIKE'
            else
                Rec."Item No." := 'CART';
            Rec.Insert(false);
        end;
        if Setup.StandsOnFirst() then
            Rec.FindFirst();
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
        Before: Code[20];
    begin
        Before := Rec."Order No.";
        Found := Rec.Find(Which);
        Trace.Add('F:' + Before + Which + '=' + Format(Found) + '@' + Rec."Order No.");
        exit(Found);
    end;

    var
        Setup: Codeunit "LT GF Setup";
        Trace: Codeunit "SH Trace";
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
        for No := 1 to Setup.Rows() do begin
            Rec.Init();
            Rec."Order No." := 'O' + Format(100 + No);
            Rec."Line No." := 10000;
            if Setup.Matches(No) then
                Rec."Item No." := 'BIKE'
            else
                Rec."Item No." := 'CART';
            Rec.Insert(false);
        end;
        if Setup.StandsOnFirst() then
            Rec.FindFirst();
        if Setup.StandsOn() <> 0 then
            Rec.Get('O' + Format(100 + Setup.StandsOn()), 10000);
    end;

    trigger OnAfterGetRecord()
    begin
        Seen := Rec."Order No.";
        Trace.Add('R:' + Rec."Order No.");
    end;

    var
        Setup: Codeunit "LT GF Setup";
        Trace: Codeunit "SH Trace";
        Seen: Code[20];
}

codeunit 68975 "LT GF GoTo After Filter Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Setup: Codeunit "LT GF Setup";
        Trace: Codeunit "SH Trace";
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
        Observer.Observe(OrderNo + '-log', Trace.Take());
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
        Observer.Observe(OrderNo + '-log', Trace.Take());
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
        Observer.Observe(OrderNo + '-log', Trace.Take());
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
        Observer.Observe('filter-log', Trace.Take());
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
        Observer.Observe('filter-log', Trace.Take());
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
        Observer.Observe('filter-log', Trace.Take());
    end;

    [TryFunction]
    local procedure TryGoToRec(var P: TestPage "LT GF Rec Find List"; OrderNo: Code[20]; var Found: Boolean)
    var
        TempRow: Record "LT GF Row" temporary;
    begin
        TempRow."Order No." := OrderNo;
        TempRow."Line No." := 10000;
        Found := P.GoToRecord(TempRow);
    end;

    local procedure GoToRec(var P: TestPage "LT GF Rec Find List"; OrderNo: Code[20])
    var
        Found: Boolean;
    begin
        if TryGoToRec(P, OrderNo, Found) then begin
            Observer.Observe(OrderNo + '-goto', Format(Found));
            Observer.Observe(OrderNo + '-shown', P."Order No.".Value() + '|' + P.Seen.Value());
        end else
            Observer.ObserveError(OrderNo + '-goto');
        Observer.Observe(OrderNo + '-log', Trace.Take());
    end;

    [TryFunction]
    local procedure TrySetBikeFilterRec(var P: TestPage "LT GF Rec Find List")
    begin
        P.Filter.SetFilter("Item No.", 'BIKE');
    end;

    local procedure SetBikeFilterRec(var P: TestPage "LT GF Rec Find List")
    begin
        if TrySetBikeFilterRec(P) then
            Observer.Observe('filter-shown', P."Order No.".Value())
        else
            Observer.ObserveError('filter');
        Observer.Observe('filter-log', Trace.Take());
    end;

    local procedure SetCartFilterRec(var P: TestPage "LT GF Rec Find List")
    begin
        if TrySetCartFilterRec(P) then
            Observer.Observe('second-shown', P."Order No.".Value())
        else
            Observer.ObserveError('second');
        Observer.Observe('second-log', Trace.Take());
    end;

    [TryFunction]
    local procedure TrySetCartFilterRec(var P: TestPage "LT GF Rec Find List")
    begin
        P.Filter.SetFilter("Item No.", 'CART');
    end;

    local procedure PlainCell(Total: Integer; FirstMatch: Integer; LastMatch: Integer; StandNo: Integer; var P: TestPage "LT GF Rec Find List")
    begin
        Initialize(FirstMatch, LastMatch);
        Setup.SetTotal(Total);
        Setup.StandOn(StandNo);
        P.OpenView();
        Trace.Take();
        SetBikeFilterRec(P);
    end;

    // CLAIM: after Next() on the OnFindRecord list of 30 rows opened on row 25, First() reads the row the page stands on, then on to the first of the view
    [Test]
    procedure FindOpen_30Rows_RecOnRow25_NextThenFirst()
    var
        P: TestPage "LT GF Find List";
    begin
        Initialize(1, 30);
        Setup.SetTotal(30);
        Setup.StandOn(25);
        P.OpenView();
        Trace.Take();
        Observer.Observe('move', Format(P.Next()));
        Observer.Observe('move-shown', P."Order No.".Value());
        Observer.Observe('move-log', Trace.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('first-shown', P."Order No.".Value());
        Observer.Observe('first-log', Trace.Take());
        P.Close();
        Observer.Expect('move', 'Yes');
        Observer.Expect('move-shown', 'O126');
        Observer.Expect('move-log', '');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first-shown', 'O101');
        Observer.Expect('first-log', 'R:O126;R:O105;R:O104;R:O103;R:O102;R:O101;');
        Observer.Verify();
    end;

    // CLAIM: after Previous() on the OnFindRecord list of 30 rows opened on row 25, First() reads the row the page stands on, then on to the first of the view
    [Test]
    procedure FindOpen_30Rows_RecOnRow25_PreviousThenFirst()
    var
        P: TestPage "LT GF Find List";
    begin
        Initialize(1, 30);
        Setup.SetTotal(30);
        Setup.StandOn(25);
        P.OpenView();
        Trace.Take();
        Observer.Observe('move', Format(P.Previous()));
        Observer.Observe('move-shown', P."Order No.".Value());
        Observer.Observe('move-log', Trace.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('first-shown', P."Order No.".Value());
        Observer.Observe('first-log', Trace.Take());
        P.Close();
        Observer.Expect('move', 'Yes');
        Observer.Expect('move-shown', 'O124');
        Observer.Expect('move-log', '');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first-shown', 'O101');
        Observer.Expect('first-log', 'R:O124;R:O105;R:O104;R:O103;R:O102;R:O101;');
        Observer.Verify();
    end;

    // CLAIM: on the OnFindRecord list of 30 rows opened on row 5, Last() reads the row the page stands on and on to the last, and First() then reads nothing
    [Test]
    procedure FindOpen_30Rows_RecOnRow5_LastThenFirst()
    var
        P: TestPage "LT GF Find List";
    begin
        Initialize(1, 30);
        Setup.SetTotal(30);
        Setup.StandOn(5);
        P.OpenView();
        Trace.Take();
        Observer.Observe('move', Format(P.Last()));
        Observer.Observe('move-shown', P."Order No.".Value());
        Observer.Observe('move-log', Trace.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('first-shown', P."Order No.".Value());
        Observer.Observe('first-log', Trace.Take());
        P.Close();
        Observer.Expect('move', 'Yes');
        Observer.Expect('move-shown', 'O130');
        Observer.Expect('move-log', 'R:O105;R:O124;R:O125;R:O126;R:O127;R:O128;R:O129;R:O130;');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first-shown', 'O101');
        Observer.Expect('first-log', '');
        Observer.Verify();
    end;

    // CLAIM: after Next() on the plain list of 30 rows opened on row 25, First() reads the row the page stands on, then on to the first of the view
    [Test]
    procedure PlainOpen_30Rows_RecOnRow25_NextThenFirst()
    var
        P: TestPage "LT GF Plain List";
    begin
        Initialize(1, 30);
        Setup.SetTotal(30);
        Setup.StandOn(25);
        P.OpenView();
        Trace.Take();
        Observer.Observe('move', Format(P.Next()));
        Observer.Observe('move-shown', P."Order No.".Value());
        Observer.Observe('move-log', Trace.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('first-shown', P."Order No.".Value());
        Observer.Observe('first-log', Trace.Take());
        P.Close();
        Observer.Expect('move', 'Yes');
        Observer.Expect('move-shown', 'O126');
        Observer.Expect('move-log', '');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first-shown', 'O101');
        Observer.Expect('first-log', 'R:O126;R:O105;R:O104;R:O103;R:O102;R:O101;');
        Observer.Verify();
    end;

    // CLAIM: after Previous() on the plain list of 30 rows opened on row 25, First() reads the row the page stands on, then on to the first of the view
    [Test]
    procedure PlainOpen_30Rows_RecOnRow25_PreviousThenFirst()
    var
        P: TestPage "LT GF Plain List";
    begin
        Initialize(1, 30);
        Setup.SetTotal(30);
        Setup.StandOn(25);
        P.OpenView();
        Trace.Take();
        Observer.Observe('move', Format(P.Previous()));
        Observer.Observe('move-shown', P."Order No.".Value());
        Observer.Observe('move-log', Trace.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('first-shown', P."Order No.".Value());
        Observer.Observe('first-log', Trace.Take());
        P.Close();
        Observer.Expect('move', 'Yes');
        Observer.Expect('move-shown', 'O124');
        Observer.Expect('move-log', '');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first-shown', 'O101');
        Observer.Expect('first-log', 'R:O124;R:O105;R:O104;R:O103;R:O102;R:O101;');
        Observer.Verify();
    end;

    // CLAIM: on the plain list of 30 rows opened on row 5, Last() reads the row the page stands on and on to the last, and First() then reads nothing
    [Test]
    procedure PlainOpen_30Rows_RecOnRow5_LastThenFirst()
    var
        P: TestPage "LT GF Plain List";
    begin
        Initialize(1, 30);
        Setup.SetTotal(30);
        Setup.StandOn(5);
        P.OpenView();
        Trace.Take();
        Observer.Observe('move', Format(P.Last()));
        Observer.Observe('move-shown', P."Order No.".Value());
        Observer.Observe('move-log', Trace.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('first-shown', P."Order No.".Value());
        Observer.Observe('first-log', Trace.Take());
        P.Close();
        Observer.Expect('move', 'Yes');
        Observer.Expect('move-shown', 'O130');
        Observer.Expect('move-log', 'R:O105;R:O124;R:O125;R:O126;R:O127;R:O128;R:O129;R:O130;');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first-shown', 'O101');
        Observer.Expect('first-log', '');
        Observer.Verify();
    end;

    local procedure OpenCellFind(Total: Integer; StandNo: Integer)
    var
        P: TestPage "LT GF Find List";
    begin
        Initialize(1, Total);
        Setup.SetTotal(Total);
        Setup.StandOn(StandNo);
        P.OpenView();
        Observer.Observe('open-shown', P."Order No.".Value());
        Observer.Observe('open-log', Trace.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('first-shown', P."Order No.".Value());
        Observer.Observe('first-log', Trace.Take());
        P.Close();
    end;

    local procedure OpenCellPlain(Total: Integer; StandNo: Integer)
    var
        P: TestPage "LT GF Plain List";
    begin
        Initialize(1, Total);
        Setup.SetTotal(Total);
        Setup.StandOn(StandNo);
        P.OpenView();
        Observer.Observe('open-shown', P."Order No.".Value());
        Observer.Observe('open-log', Trace.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('first-shown', P."Order No.".Value());
        Observer.Observe('first-log', Trace.Take());
        P.Close();
    end;

    local procedure OpenCellRec(Total: Integer; StandNo: Integer)
    var
        P: TestPage "LT GF Rec Find List";
    begin
        Initialize(1, Total);
        Setup.SetTotal(Total);
        Setup.StandOn(StandNo);
        P.OpenView();
        Observer.Observe('open-shown', P."Order No.".Value());
        Observer.Observe('open-log', Trace.Take());
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('first-shown', P."Order No.".Value());
        Observer.Observe('first-log', Trace.Take());
        P.Close();
    end;

    local procedure Initialize(FirstMatch: Integer; LastMatch: Integer)
    begin
        Observer.Discard();
        Trace.Reset();
        Setup.Setup(FirstMatch, LastMatch);
    end;

    [Test]
    procedure LastTwoRows_SetFilterAsksMinus_GoToRecordFirstThenSecondRunsNoLoggedTrigger()
    // CLAIM: with the last two rows left, SetFilter asks OnFindRecord(-), stands on the first of them, and GoToRecord to each runs neither OnFindRecord nor OnAfterGetRecord
    var
        P: TestPage "LT GF Find List";
    begin
        Initialize(9, 10);
        P.OpenView();
        Observer.Observe('open-shown', P."Order No.".Value());
        Observer.Observe('open-log', Trace.Take());
        SetBikeFilter(P);
        GoTo(P, 'O109');
        GoTo(P, 'O110');
        P.Close();
        Observer.Expect('open-shown', 'O110');
        Observer.Expect('open-log', 'F:O110=>=Yes@O110;R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;R:O104;R:O103;R:O102;R:O101;');
        Observer.Expect('filter-shown', 'O109');
        Observer.Expect('filter-log', 'F:O101-=Yes@O109;R:O109;R:O110;');
        Observer.Expect('O109-goto', 'Yes');
        Observer.Expect('O109-shown', 'O109|O109');
        Observer.Expect('O109-log', '');
        Observer.Expect('O110-goto', 'Yes');
        Observer.Expect('O110-shown', 'O110|O110');
        Observer.Expect('O110-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure LastTwoRows_SetFilterAsksMinus_GoToRecordSecondThenFirstRunsNoLoggedTrigger()
    // CLAIM: with the last two rows left, GoToRecord to the second and then the first finds both and runs neither OnFindRecord nor OnAfterGetRecord
    var
        P: TestPage "LT GF Find List";
    begin
        Initialize(9, 10);
        P.OpenView();
        Observer.Observe('open-shown', P."Order No.".Value());
        Observer.Observe('open-log', Trace.Take());
        SetBikeFilter(P);
        GoTo(P, 'O110');
        GoTo(P, 'O109');
        P.Close();
        Observer.Expect('open-shown', 'O110');
        Observer.Expect('open-log', 'F:O110=>=Yes@O110;R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;R:O104;R:O103;R:O102;R:O101;');
        Observer.Expect('filter-shown', 'O109');
        Observer.Expect('filter-log', 'F:O101-=Yes@O109;R:O109;R:O110;');
        Observer.Expect('O110-goto', 'Yes');
        Observer.Expect('O110-shown', 'O110|O110');
        Observer.Expect('O110-log', '');
        Observer.Expect('O109-goto', 'Yes');
        Observer.Expect('O109-shown', 'O109|O109');
        Observer.Expect('O109-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure FirstTwoRows_SetFilterAsksMinus_GoToRecordRunsNoLoggedTrigger()
    // CLAIM: with the first two rows left, SetFilter asks OnFindRecord(-) and GoToRecord runs neither OnFindRecord nor OnAfterGetRecord
    var
        P: TestPage "LT GF Find List";
    begin
        Initialize(1, 2);
        P.OpenView();
        Observer.Observe('open-shown', P."Order No.".Value());
        Observer.Observe('open-log', Trace.Take());
        SetBikeFilter(P);
        GoTo(P, 'O101');
        GoTo(P, 'O102');
        P.Close();
        Observer.Expect('open-shown', 'O110');
        Observer.Expect('open-log', 'F:O110=>=Yes@O110;R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;R:O104;R:O103;R:O102;R:O101;');
        Observer.Expect('filter-shown', 'O101');
        Observer.Expect('filter-log', 'F:O101-=Yes@O101;R:O101;R:O102;');
        Observer.Expect('O101-goto', 'Yes');
        Observer.Expect('O101-shown', 'O101|O101');
        Observer.Expect('O101-log', '');
        Observer.Expect('O102-goto', 'Yes');
        Observer.Expect('O102-shown', 'O102|O102');
        Observer.Expect('O102-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure MiddleTwoRows_SetFilterAsksMinus_GoToRecordRunsNoLoggedTrigger()
    // CLAIM: with two middle rows left, SetFilter asks OnFindRecord(-) and GoToRecord runs neither OnFindRecord nor OnAfterGetRecord
    var
        P: TestPage "LT GF Find List";
    begin
        Initialize(5, 6);
        P.OpenView();
        Observer.Observe('open-shown', P."Order No.".Value());
        Observer.Observe('open-log', Trace.Take());
        SetBikeFilter(P);
        GoTo(P, 'O105');
        GoTo(P, 'O106');
        P.Close();
        Observer.Expect('open-shown', 'O110');
        Observer.Expect('open-log', 'F:O110=>=Yes@O110;R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;R:O104;R:O103;R:O102;R:O101;');
        Observer.Expect('filter-shown', 'O105');
        Observer.Expect('filter-log', 'F:O101-=Yes@O105;R:O105;R:O106;');
        Observer.Expect('O105-goto', 'Yes');
        Observer.Expect('O105-shown', 'O105|O105');
        Observer.Expect('O105-log', '');
        Observer.Expect('O106-goto', 'Yes');
        Observer.Expect('O106-shown', 'O106|O106');
        Observer.Expect('O106-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure LastRowOnly_SetFilterAsksMinus_GoToRecordRunsNoLoggedTrigger()
    // CLAIM: with the last row left, SetFilter asks OnFindRecord(-) and GoToRecord runs neither OnFindRecord nor OnAfterGetRecord
    var
        P: TestPage "LT GF Find List";
    begin
        Initialize(10, 10);
        P.OpenView();
        Observer.Observe('open-shown', P."Order No.".Value());
        Observer.Observe('open-log', Trace.Take());
        SetBikeFilter(P);
        GoTo(P, 'O110');
        P.Close();
        Observer.Expect('open-shown', 'O110');
        Observer.Expect('open-log', 'F:O110=>=Yes@O110;R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;R:O104;R:O103;R:O102;R:O101;');
        Observer.Expect('filter-shown', 'O110');
        Observer.Expect('filter-log', 'F:O101-=Yes@O110;R:O110;');
        Observer.Expect('O110-goto', 'Yes');
        Observer.Expect('O110-shown', 'O110|O110');
        Observer.Expect('O110-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure MiddleRowOnly_SetFilterAsksMinus_GoToRecordRunsNoLoggedTrigger()
    // CLAIM: with one middle row left, SetFilter asks OnFindRecord(-) and GoToRecord runs neither OnFindRecord nor OnAfterGetRecord
    var
        P: TestPage "LT GF Find List";
    begin
        Initialize(5, 5);
        P.OpenView();
        Observer.Observe('open-shown', P."Order No.".Value());
        Observer.Observe('open-log', Trace.Take());
        SetBikeFilter(P);
        GoTo(P, 'O105');
        P.Close();
        Observer.Expect('open-shown', 'O110');
        Observer.Expect('open-log', 'F:O110=>=Yes@O110;R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;R:O104;R:O103;R:O102;R:O101;');
        Observer.Expect('filter-shown', 'O105');
        Observer.Expect('filter-log', 'F:O101-=Yes@O105;R:O105;');
        Observer.Expect('O105-goto', 'Yes');
        Observer.Expect('O105-shown', 'O105|O105');
        Observer.Expect('O105-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure LastFiveRows_SetFilterReadsThemAll_GoToRecordRunsNoLoggedTrigger()
    // CLAIM: with the last five rows left, SetFilter reads all five and GoToRecord runs neither OnFindRecord nor OnAfterGetRecord
    var
        P: TestPage "LT GF Find List";
    begin
        Initialize(6, 10);
        P.OpenView();
        Observer.Observe('open-shown', P."Order No.".Value());
        Observer.Observe('open-log', Trace.Take());
        SetBikeFilter(P);
        GoTo(P, 'O106');
        GoTo(P, 'O110');
        GoTo(P, 'O108');
        P.Close();
        Observer.Expect('open-shown', 'O110');
        Observer.Expect('open-log', 'F:O110=>=Yes@O110;R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;R:O104;R:O103;R:O102;R:O101;');
        Observer.Expect('filter-shown', 'O106');
        Observer.Expect('filter-log', 'F:O101-=Yes@O106;R:O106;R:O107;R:O108;R:O109;R:O110;');
        Observer.Expect('O106-goto', 'Yes');
        Observer.Expect('O106-shown', 'O106|O106');
        Observer.Expect('O106-log', '');
        Observer.Expect('O110-goto', 'Yes');
        Observer.Expect('O110-shown', 'O110|O110');
        Observer.Expect('O110-log', '');
        Observer.Expect('O108-goto', 'Yes');
        Observer.Expect('O108-shown', 'O108|O108');
        Observer.Expect('O108-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure MiddleFiveRows_SetFilterReadsThemAll_GoToRecordRunsNoLoggedTrigger()
    // CLAIM: with five middle rows left, SetFilter reads all five and GoToRecord runs neither OnFindRecord nor OnAfterGetRecord
    var
        P: TestPage "LT GF Find List";
    begin
        Initialize(5, 9);
        P.OpenView();
        Observer.Observe('open-shown', P."Order No.".Value());
        Observer.Observe('open-log', Trace.Take());
        SetBikeFilter(P);
        GoTo(P, 'O105');
        GoTo(P, 'O109');
        GoTo(P, 'O107');
        P.Close();
        Observer.Expect('open-shown', 'O110');
        Observer.Expect('open-log', 'F:O110=>=Yes@O110;R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;R:O104;R:O103;R:O102;R:O101;');
        Observer.Expect('filter-shown', 'O105');
        Observer.Expect('filter-log', 'F:O101-=Yes@O105;R:O105;R:O106;R:O107;R:O108;R:O109;');
        Observer.Expect('O105-goto', 'Yes');
        Observer.Expect('O105-shown', 'O105|O105');
        Observer.Expect('O105-log', '');
        Observer.Expect('O109-goto', 'Yes');
        Observer.Expect('O109-shown', 'O109|O109');
        Observer.Expect('O109-log', '');
        Observer.Expect('O107-goto', 'Yes');
        Observer.Expect('O107-shown', 'O107|O107');
        Observer.Expect('O107-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NoFilter_OpenReadsRowsFromTheLastUp_GoToRecordRunsNoLoggedTrigger()
    // CLAIM: control: without a filter the open asks OnFindRecord(=>) and reads all ten rows from the last up; GoToRecord runs neither OnFindRecord nor OnAfterGetRecord
    var
        P: TestPage "LT GF Find List";
    begin
        Initialize(9, 10);
        P.OpenView();
        Observer.Observe('open-shown', P."Order No.".Value());
        Observer.Observe('open-log', Trace.Take());
        GoTo(P, 'O109');
        GoTo(P, 'O110');
        P.Close();
        Observer.Expect('open-shown', 'O110');
        Observer.Expect('open-log', 'F:O110=>=Yes@O110;R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;R:O104;R:O103;R:O102;R:O101;');
        Observer.Expect('O109-goto', 'Yes');
        Observer.Expect('O109-shown', 'O109|O109');
        Observer.Expect('O109-log', '');
        Observer.Expect('O110-goto', 'Yes');
        Observer.Expect('O110-shown', 'O110|O110');
        Observer.Expect('O110-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure PlainList_LastTwoRows_StandsOnTheFirstMatch()
    // CLAIM: control: the same list without OnFindRecord stands on the first match after SetFilter and reads the two rows
    var
        P: TestPage "LT GF Plain List";
    begin
        Initialize(9, 10);
        P.OpenView();
        Observer.Observe('open-shown', P."Order No.".Value());
        Observer.Observe('open-log', Trace.Take());
        SetBikeFilterPlain(P);
        GoToPlain(P, 'O109');
        GoToPlain(P, 'O110');
        P.Close();
        Observer.Expect('open-shown', 'O110');
        Observer.Expect('open-log', 'R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;R:O104;R:O103;R:O102;R:O101;');
        Observer.Expect('filter-shown', 'O109');
        Observer.Expect('filter-log', 'R:O109;R:O110;');
        Observer.Expect('O109-goto', 'Yes');
        Observer.Expect('O109-shown', 'O109|O109');
        Observer.Expect('O109-log', '');
        Observer.Expect('O110-goto', 'Yes');
        Observer.Expect('O110-shown', 'O110|O110');
        Observer.Expect('O110-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecOnFirstRowAtOpen_SetFilterAsksMinus_GoToRecordRunsNoLoggedTrigger()
    // CLAIM: with OnOpenPage leaving Rec on the first row, SetFilter asks OnFindRecord(-) and GoToRecord finds both rows, running neither trigger
    var
        P: TestPage "LT GF Find List";
    begin
        Initialize(9, 10);
        Setup.StandOnFirst();
        P.OpenView();
        Observer.Observe('open-shown', P."Order No.".Value());
        Observer.Observe('open-log', Trace.Take());
        SetBikeFilter(P);
        GoTo(P, 'O109');
        GoTo(P, 'O110');
        P.Close();
        Observer.Expect('open-shown', 'O101');
        Observer.Expect('open-log', 'F:O101=>=Yes@O101;R:O101;R:O102;R:O103;R:O104;R:O105;R:O106;R:O107;R:O108;R:O109;R:O110;R:O101;');
        Observer.Expect('filter-shown', 'O109');
        Observer.Expect('filter-log', 'F:O101-=Yes@O109;R:O109;R:O110;');
        Observer.Expect('O109-goto', 'Yes');
        Observer.Expect('O109-shown', 'O109|O109');
        Observer.Expect('O109-log', '');
        Observer.Expect('O110-goto', 'Yes');
        Observer.Expect('O110-shown', 'O110|O110');
        Observer.Expect('O110-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure GoToRecordBeforeTheFilter_SetFilterAsksMinus_GoToRecordRunsNoLoggedTrigger()
    // CLAIM: after a GoToRecord before the filter, SetFilter asks OnFindRecord(-) and GoToRecord finds both rows, running neither trigger
    var
        P: TestPage "LT GF Find List";
    begin
        Initialize(9, 10);
        P.OpenView();
        Observer.Observe('open-shown', P."Order No.".Value());
        Observer.Observe('open-log', Trace.Take());
        GoTo(P, 'O102');
        SetBikeFilter(P);
        GoTo(P, 'O109');
        GoTo(P, 'O110');
        P.Close();
        Observer.Expect('open-shown', 'O110');
        Observer.Expect('open-log', 'F:O110=>=Yes@O110;R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;R:O104;R:O103;R:O102;R:O101;');
        Observer.Expect('O102-goto', 'Yes');
        Observer.Expect('O102-shown', 'O102|O102');
        Observer.Expect('O102-log', '');
        Observer.Expect('filter-shown', 'O109');
        Observer.Expect('filter-log', 'F:O101-=Yes@O109;R:O109;R:O110;');
        Observer.Expect('O109-goto', 'Yes');
        Observer.Expect('O109-shown', 'O109|O109');
        Observer.Expect('O109-log', '');
        Observer.Expect('O110-goto', 'Yes');
        Observer.Expect('O110-shown', 'O110|O110');
        Observer.Expect('O110-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure NoOnAfterGetRecord_SetFilterAsksMinus_GoToRecordFindsBothRows()
    // CLAIM: without OnAfterGetRecord, SetFilter asks OnFindRecord(-), GoToRecord finds both rows and the variable column stays blank
    var
        P: TestPage "LT GF Find Only List";
    begin
        Initialize(9, 10);
        P.OpenView();
        Observer.Observe('open-shown', P."Order No.".Value());
        Observer.Observe('open-log', Trace.Take());
        SetBikeFilterNoRead(P);
        GoToNoRead(P, 'O109');
        GoToNoRead(P, 'O110');
        P.Close();
        Observer.Expect('open-shown', 'O110');
        Observer.Expect('open-log', 'F:O110=>=Yes@O110;');
        Observer.Expect('filter-shown', 'O109');
        Observer.Expect('filter-log', 'F:O101-=Yes@O109;');
        Observer.Expect('O109-goto', 'Yes');
        Observer.Expect('O109-shown', 'O109|');
        Observer.Expect('O109-log', '');
        Observer.Expect('O110-goto', 'Yes');
        Observer.Expect('O110-shown', 'O110|');
        Observer.Expect('O110-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure PlainFind_LastTwoRows_SetFilterReadsBoth_GoToRecordReadsNothingMore()
    // CLAIM: with OnFindRecord as exit(Rec.Find(Which)) and the last two rows left, SetFilter reads both and GoToRecord to each finds it and runs no OnAfterGetRecord
    var
        P: TestPage "LT GF Rec Find List";
    begin
        Initialize(9, 10);
        P.OpenView();
        Trace.Take();
        SetBikeFilterRec(P);
        GoToRec(P, 'O109');
        GoToRec(P, 'O110');
        P.Close();
        Observer.Expect('filter-shown', 'O109');
        Observer.Expect('filter-log', 'R:O109;R:O110;');
        Observer.Expect('O109-goto', 'Yes');
        Observer.Expect('O109-shown', 'O109|O109');
        Observer.Expect('O109-log', '');
        Observer.Expect('O110-goto', 'Yes');
        Observer.Expect('O110-shown', 'O110|O110');
        Observer.Expect('O110-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure PlainFind_LastTwoRows_GoToRecordSecondThenFirstFindsBoth()
    // CLAIM: the same with GoToRecord to the second row first: both are found and no OnAfterGetRecord runs
    var
        P: TestPage "LT GF Rec Find List";
    begin
        Initialize(9, 10);
        P.OpenView();
        Trace.Take();
        SetBikeFilterRec(P);
        GoToRec(P, 'O110');
        GoToRec(P, 'O109');
        P.Close();
        Observer.Expect('filter-shown', 'O109');
        Observer.Expect('filter-log', 'R:O109;R:O110;');
        Observer.Expect('O110-goto', 'Yes');
        Observer.Expect('O110-shown', 'O110|O110');
        Observer.Expect('O110-log', '');
        Observer.Expect('O109-goto', 'Yes');
        Observer.Expect('O109-shown', 'O109|O109');
        Observer.Expect('O109-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure PlainFind_FirstTwoRows_SetFilterReadsBoth_GoToRecordFindsBoth()
    // CLAIM: with the first two rows left, SetFilter reads both and GoToRecord finds each, running no OnAfterGetRecord
    var
        P: TestPage "LT GF Rec Find List";
    begin
        Initialize(1, 2);
        P.OpenView();
        Trace.Take();
        SetBikeFilterRec(P);
        GoToRec(P, 'O101');
        GoToRec(P, 'O102');
        P.Close();
        Observer.Expect('filter-shown', 'O101');
        Observer.Expect('filter-log', 'R:O101;R:O102;');
        Observer.Expect('O101-goto', 'Yes');
        Observer.Expect('O101-shown', 'O101|O101');
        Observer.Expect('O101-log', '');
        Observer.Expect('O102-goto', 'Yes');
        Observer.Expect('O102-shown', 'O102|O102');
        Observer.Expect('O102-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure PlainFind_MiddleTwoRows_SetFilterReadsBoth_GoToRecordFindsBoth()
    // CLAIM: with two middle rows left, SetFilter reads both and GoToRecord finds each, running no OnAfterGetRecord
    var
        P: TestPage "LT GF Rec Find List";
    begin
        Initialize(5, 6);
        P.OpenView();
        Trace.Take();
        SetBikeFilterRec(P);
        GoToRec(P, 'O105');
        GoToRec(P, 'O106');
        P.Close();
        Observer.Expect('filter-shown', 'O105');
        Observer.Expect('filter-log', 'R:O105;R:O106;');
        Observer.Expect('O105-goto', 'Yes');
        Observer.Expect('O105-shown', 'O105|O105');
        Observer.Expect('O105-log', '');
        Observer.Expect('O106-goto', 'Yes');
        Observer.Expect('O106-shown', 'O106|O106');
        Observer.Expect('O106-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure PlainFind_LastRowOnly_SetFilterReadsIt_GoToRecordFindsIt()
    // CLAIM: with the last row left, SetFilter reads it and GoToRecord finds it, running no OnAfterGetRecord
    var
        P: TestPage "LT GF Rec Find List";
    begin
        Initialize(10, 10);
        P.OpenView();
        Trace.Take();
        SetBikeFilterRec(P);
        GoToRec(P, 'O110');
        P.Close();
        Observer.Expect('filter-shown', 'O110');
        Observer.Expect('filter-log', 'R:O110;');
        Observer.Expect('O110-goto', 'Yes');
        Observer.Expect('O110-shown', 'O110|O110');
        Observer.Expect('O110-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure PlainFind_MiddleFiveRows_SetFilterReadsThemAll_GoToRecordFindsThem()
    // CLAIM: with five middle rows left, SetFilter reads all five and GoToRecord finds three of them, running no OnAfterGetRecord
    var
        P: TestPage "LT GF Rec Find List";
    begin
        Initialize(5, 9);
        P.OpenView();
        Trace.Take();
        SetBikeFilterRec(P);
        GoToRec(P, 'O105');
        GoToRec(P, 'O109');
        GoToRec(P, 'O107');
        P.Close();
        Observer.Expect('filter-shown', 'O105');
        Observer.Expect('filter-log', 'R:O105;R:O106;R:O107;R:O108;R:O109;');
        Observer.Expect('O105-goto', 'Yes');
        Observer.Expect('O105-shown', 'O105|O105');
        Observer.Expect('O105-log', '');
        Observer.Expect('O109-goto', 'Yes');
        Observer.Expect('O109-shown', 'O109|O109');
        Observer.Expect('O109-log', '');
        Observer.Expect('O107-goto', 'Yes');
        Observer.Expect('O107-shown', 'O107|O107');
        Observer.Expect('O107-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure PlainFind_NoRow_SetFilterShowsNoRow()
    // CLAIM: a filter that leaves no row shows none and reads none
    var
        P: TestPage "LT GF Rec Find List";
    begin
        PlainCell(10, 11, 12, 0, P);
        P.Close();
        Observer.Expect('filter-shown', '');
        Observer.Expect('filter-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure PlainFind_LastThreeRows_SetFilterReadsThem_GoToRecordFindsThem()
    // CLAIM: with three rows left SetFilter reads all three and GoToRecord finds each, reading nothing more
    var
        P: TestPage "LT GF Rec Find List";
    begin
        PlainCell(10, 8, 10, 0, P);
        GoToRec(P, 'O109');
        GoToRec(P, 'O108');
        GoToRec(P, 'O110');
        P.Close();
        Observer.Expect('filter-shown', 'O108');
        Observer.Expect('filter-log', 'R:O108;R:O109;R:O110;');
        Observer.Expect('O109-goto', 'Yes');
        Observer.Expect('O109-shown', 'O109|O109');
        Observer.Expect('O109-log', '');
        Observer.Expect('O108-goto', 'Yes');
        Observer.Expect('O108-shown', 'O108|O108');
        Observer.Expect('O108-log', '');
        Observer.Expect('O110-goto', 'Yes');
        Observer.Expect('O110-shown', 'O110|O110');
        Observer.Expect('O110-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure PlainFind_NineteenRows_SetFilterReadsThem_GoToRecordFindsThem()
    // CLAIM: with 19 rows left SetFilter reads all 19 and GoToRecord finds three of them, reading nothing more
    var
        P: TestPage "LT GF Rec Find List";
    begin
        PlainCell(30, 12, 30, 0, P);
        GoToRec(P, 'O121');
        GoToRec(P, 'O130');
        GoToRec(P, 'O112');
        P.Close();
        Observer.Expect('filter-shown', 'O112');
        Observer.Expect('filter-log', 'R:O112;R:O113;R:O114;R:O115;R:O116;R:O117;R:O118;R:O119;R:O120;R:O121;R:O122;R:O123;R:O124;R:O125;R:O126;R:O127;R:O128;R:O129;R:O130;');
        Observer.Expect('O121-goto', 'Yes');
        Observer.Expect('O121-shown', 'O121|O121');
        Observer.Expect('O121-log', '');
        Observer.Expect('O130-goto', 'Yes');
        Observer.Expect('O130-shown', 'O130|O130');
        Observer.Expect('O130-log', '');
        Observer.Expect('O112-goto', 'Yes');
        Observer.Expect('O112-shown', 'O112|O112');
        Observer.Expect('O112-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure PlainFind_TwentyRows_SetFilterReadsThem_GoToRecordFindsThem()
    // CLAIM: with 20 rows left SetFilter reads all 20 and GoToRecord finds three of them, reading nothing more
    var
        P: TestPage "LT GF Rec Find List";
    begin
        PlainCell(30, 11, 30, 0, P);
        GoToRec(P, 'O121');
        GoToRec(P, 'O130');
        GoToRec(P, 'O111');
        P.Close();
        Observer.Expect('filter-shown', 'O111');
        Observer.Expect('filter-log', 'R:O111;R:O112;R:O113;R:O114;R:O115;R:O116;R:O117;R:O118;R:O119;R:O120;R:O121;R:O122;R:O123;R:O124;R:O125;R:O126;R:O127;R:O128;R:O129;R:O130;');
        Observer.Expect('O121-goto', 'Yes');
        Observer.Expect('O121-shown', 'O121|O121');
        Observer.Expect('O121-log', '');
        Observer.Expect('O130-goto', 'Yes');
        Observer.Expect('O130-shown', 'O130|O130');
        Observer.Expect('O130-log', '');
        Observer.Expect('O111-goto', 'Yes');
        Observer.Expect('O111-shown', 'O111|O111');
        Observer.Expect('O111-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure PlainFind_SixtyRows_SetFilterReadsTwenty()
    // CLAIM: with 60 of 70 rows left SetFilter stands on the first and reads 20
    var
        P: TestPage "LT GF Rec Find List";
    begin
        PlainCell(70, 11, 70, 0, P);
        P.Close();
        Observer.Expect('filter-shown', 'O111');
        Observer.Expect('filter-log', 'R:O111;R:O112;R:O113;R:O114;R:O115;R:O116;R:O117;R:O118;R:O119;R:O120;R:O121;R:O122;R:O123;R:O124;R:O125;R:O126;R:O127;R:O128;R:O129;R:O130;');
        Observer.Verify();
    end;

    [Test]
    procedure PlainFind_SixtyOfSixtyRows_SetFilterReadsTwenty()
    // CLAIM: with all of 60 rows matching SetFilter stands on the first and reads 20
    var
        P: TestPage "LT GF Rec Find List";
    begin
        PlainCell(60, 1, 60, 0, P);
        P.Close();
        Observer.Expect('filter-shown', 'O101');
        Observer.Expect('filter-log', 'R:O101;R:O102;R:O103;R:O104;R:O105;R:O106;R:O107;R:O108;R:O109;R:O110;R:O111;R:O112;R:O113;R:O114;R:O115;R:O116;R:O117;R:O118;R:O119;R:O120;');
        Observer.Verify();
    end;

    [Test]
    procedure PlainFind_TwoOfTwoRows_SetFilterThenGoToRecord()
    // CLAIM: with both of two rows matching SetFilter reads both and GoToRecord finds each
    var
        P: TestPage "LT GF Rec Find List";
    begin
        PlainCell(2, 1, 2, 0, P);
        GoToRec(P, 'O101');
        GoToRec(P, 'O102');
        P.Close();
        Observer.Expect('filter-shown', 'O101');
        Observer.Expect('filter-log', 'R:O101;R:O102;');
        Observer.Expect('O101-goto', 'Yes');
        Observer.Expect('O101-shown', 'O101|O101');
        Observer.Expect('O101-log', '');
        Observer.Expect('O102-goto', 'Yes');
        Observer.Expect('O102-shown', 'O102|O102');
        Observer.Expect('O102-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure PlainFind_RecOnFirstRowOfAll_LastTwoRows()
    // CLAIM: with Rec left on the first row, outside the filter, SetFilter stands on the first match
    var
        P: TestPage "LT GF Rec Find List";
    begin
        PlainCell(10, 9, 10, 1, P);
        GoToRec(P, 'O109');
        GoToRec(P, 'O110');
        P.Close();
        Observer.Expect('filter-shown', 'O109');
        Observer.Expect('filter-log', 'R:O109;R:O110;');
        Observer.Expect('O109-goto', 'Yes');
        Observer.Expect('O109-shown', 'O109|O109');
        Observer.Expect('O109-log', '');
        Observer.Expect('O110-goto', 'Yes');
        Observer.Expect('O110-shown', 'O110|O110');
        Observer.Expect('O110-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure PlainFind_RecInsideView_LastThreeRows()
    // CLAIM: with Rec left on the middle row of the view, SetFilter stands on the first match
    var
        P: TestPage "LT GF Rec Find List";
    begin
        PlainCell(10, 8, 10, 9, P);
        GoToRec(P, 'O108');
        GoToRec(P, 'O110');
        P.Close();
        Observer.Expect('filter-shown', 'O108');
        Observer.Expect('filter-log', 'R:O108;R:O109;R:O110;');
        Observer.Expect('O108-goto', 'Yes');
        Observer.Expect('O108-shown', 'O108|O108');
        Observer.Expect('O108-log', '');
        Observer.Expect('O110-goto', 'Yes');
        Observer.Expect('O110-shown', 'O110|O110');
        Observer.Expect('O110-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure PlainFind_RecOnFirstOfView_LastTwoRows()
    // CLAIM: with Rec left on the first row of the view, SetFilter reads both matches
    var
        P: TestPage "LT GF Rec Find List";
    begin
        PlainCell(10, 9, 10, 9, P);
        GoToRec(P, 'O110');
        GoToRec(P, 'O109');
        P.Close();
        Observer.Expect('filter-shown', 'O109');
        Observer.Expect('filter-log', 'R:O109;R:O110;');
        Observer.Expect('O110-goto', 'Yes');
        Observer.Expect('O110-shown', 'O110|O110');
        Observer.Expect('O110-log', '');
        Observer.Expect('O109-goto', 'Yes');
        Observer.Expect('O109-shown', 'O109|O109');
        Observer.Expect('O109-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure PlainFind_RecAfterView_MiddleTwoRows()
    // CLAIM: with Rec left after the view, SetFilter stands on the first match
    var
        P: TestPage "LT GF Rec Find List";
    begin
        PlainCell(10, 5, 6, 0, P);
        GoToRec(P, 'O106');
        GoToRec(P, 'O105');
        P.Close();
        Observer.Expect('filter-shown', 'O105');
        Observer.Expect('filter-log', 'R:O105;R:O106;');
        Observer.Expect('O106-goto', 'Yes');
        Observer.Expect('O106-shown', 'O106|O106');
        Observer.Expect('O106-log', '');
        Observer.Expect('O105-goto', 'Yes');
        Observer.Expect('O105-shown', 'O105|O105');
        Observer.Expect('O105-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure PlainFind_SecondSetFilter_ReadsTheNewView()
    // CLAIM: a second SetFilter stands on the first row of the new view and reads it forward
    var
        P: TestPage "LT GF Rec Find List";
    begin
        PlainCell(10, 9, 10, 0, P);
        SetCartFilterRec(P);
        GoToRec(P, 'O108');
        GoToRec(P, 'O101');
        P.Close();
        Observer.Expect('filter-shown', 'O109');
        Observer.Expect('filter-log', 'R:O109;R:O110;');
        Observer.Expect('second-shown', 'O101');
        Observer.Expect('second-log', 'R:O101;R:O102;R:O103;R:O104;R:O105;R:O106;R:O107;R:O108;');
        Observer.Expect('O108-goto', 'Yes');
        Observer.Expect('O108-shown', 'O108|O108');
        Observer.Expect('O108-log', '');
        Observer.Expect('O101-goto', 'Yes');
        Observer.Expect('O101-shown', 'O101|O101');
        Observer.Expect('O101-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure PlainFind_GoToRecordBeforeTheFilter()
    // CLAIM: after a GoToRecord, SetFilter still stands on the first match
    var
        P: TestPage "LT GF Rec Find List";
    begin
        Initialize(9, 10);
        P.OpenView();
        Trace.Take();
        GoToRec(P, 'O102');
        SetBikeFilterRec(P);
        GoToRec(P, 'O110');
        GoToRec(P, 'O109');
        P.Close();
        Observer.Expect('O102-goto', 'Yes');
        Observer.Expect('O102-shown', 'O102|O102');
        Observer.Expect('O102-log', '');
        Observer.Expect('filter-shown', 'O109');
        Observer.Expect('filter-log', 'R:O109;R:O110;');
        Observer.Expect('O110-goto', 'Yes');
        Observer.Expect('O110-shown', 'O110|O110');
        Observer.Expect('O110-log', '');
        Observer.Expect('O109-goto', 'Yes');
        Observer.Expect('O109-shown', 'O109|O109');
        Observer.Expect('O109-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure FindOpen_1Rows_RecOnRow1()
    // CLAIM: a temporary list with OnFindRecord opened with Rec left on row 1 of 1 reads forward from the first row
    begin
        OpenCellFind(1, 1);
        Observer.Expect('open-shown', 'O101');
        Observer.Expect('open-log', 'F:O101=>=Yes@O101;R:O101;');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first-shown', 'O101');
        Observer.Expect('first-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure PlainOpen_1Rows_RecOnRow1()
    // CLAIM: a temporary list opened with Rec left on row 1 of 1 reads forward from the first row
    begin
        OpenCellPlain(1, 1);
        Observer.Expect('open-shown', 'O101');
        Observer.Expect('open-log', 'R:O101;');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first-shown', 'O101');
        Observer.Expect('first-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure FindOpen_2Rows_RecOnRow1()
    // CLAIM: a temporary list with OnFindRecord opened with Rec left on row 1 of 2 reads forward from the first row and then reads it again
    begin
        OpenCellFind(2, 1);
        Observer.Expect('open-shown', 'O101');
        Observer.Expect('open-log', 'F:O101=>=Yes@O101;R:O101;R:O102;R:O101;');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first-shown', 'O101');
        Observer.Expect('first-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure PlainOpen_2Rows_RecOnRow1()
    // CLAIM: a temporary list opened with Rec left on row 1 of 2 reads forward from the first row and then reads it again
    begin
        OpenCellPlain(2, 1);
        Observer.Expect('open-shown', 'O101');
        Observer.Expect('open-log', 'R:O101;R:O102;R:O101;');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first-shown', 'O101');
        Observer.Expect('first-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure FindOpen_2Rows_RecOnRow2()
    // CLAIM: a temporary list with OnFindRecord opened with Rec left on row 2 of 2 reads from that row forward and then the rows above it
    begin
        OpenCellFind(2, 2);
        Observer.Expect('open-shown', 'O102');
        Observer.Expect('open-log', 'F:O102=>=Yes@O102;R:O102;R:O101;');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first-shown', 'O101');
        Observer.Expect('first-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure PlainOpen_2Rows_RecOnRow2()
    // CLAIM: a temporary list opened with Rec left on row 2 of 2 reads from that row forward and then the rows above it
    begin
        OpenCellPlain(2, 2);
        Observer.Expect('open-shown', 'O102');
        Observer.Expect('open-log', 'R:O102;R:O101;');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first-shown', 'O101');
        Observer.Expect('first-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure FindOpen_10Rows_RecOnRow1()
    // CLAIM: a temporary list with OnFindRecord opened with Rec left on row 1 of 10 reads forward from the first row and then reads it again
    begin
        OpenCellFind(10, 1);
        Observer.Expect('open-shown', 'O101');
        Observer.Expect('open-log', 'F:O101=>=Yes@O101;R:O101;R:O102;R:O103;R:O104;R:O105;R:O106;R:O107;R:O108;R:O109;R:O110;R:O101;');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first-shown', 'O101');
        Observer.Expect('first-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure PlainOpen_10Rows_RecOnRow1()
    // CLAIM: a temporary list opened with Rec left on row 1 of 10 reads forward from the first row and then reads it again
    begin
        OpenCellPlain(10, 1);
        Observer.Expect('open-shown', 'O101');
        Observer.Expect('open-log', 'R:O101;R:O102;R:O103;R:O104;R:O105;R:O106;R:O107;R:O108;R:O109;R:O110;R:O101;');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first-shown', 'O101');
        Observer.Expect('first-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure FindOpen_10Rows_RecOnRow2()
    // CLAIM: a temporary list with OnFindRecord opened with Rec left on row 2 of 10 reads from that row forward and then the rows above it
    begin
        OpenCellFind(10, 2);
        Observer.Expect('open-shown', 'O102');
        Observer.Expect('open-log', 'F:O102=>=Yes@O102;R:O102;R:O103;R:O104;R:O105;R:O106;R:O107;R:O108;R:O109;R:O110;R:O102;R:O101;');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first-shown', 'O101');
        Observer.Expect('first-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure PlainOpen_10Rows_RecOnRow2()
    // CLAIM: a temporary list opened with Rec left on row 2 of 10 reads from that row forward and then the rows above it
    begin
        OpenCellPlain(10, 2);
        Observer.Expect('open-shown', 'O102');
        Observer.Expect('open-log', 'R:O102;R:O103;R:O104;R:O105;R:O106;R:O107;R:O108;R:O109;R:O110;R:O102;R:O101;');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first-shown', 'O101');
        Observer.Expect('first-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure FindOpen_10Rows_RecOnRow5()
    // CLAIM: a temporary list with OnFindRecord opened with Rec left on row 5 of 10 reads from that row forward and then the rows above it
    begin
        OpenCellFind(10, 5);
        Observer.Expect('open-shown', 'O105');
        Observer.Expect('open-log', 'F:O105=>=Yes@O105;R:O105;R:O106;R:O107;R:O108;R:O109;R:O110;R:O105;R:O104;R:O103;R:O102;R:O101;');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first-shown', 'O101');
        Observer.Expect('first-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure PlainOpen_10Rows_RecOnRow5()
    // CLAIM: a temporary list opened with Rec left on row 5 of 10 reads from that row forward and then the rows above it
    begin
        OpenCellPlain(10, 5);
        Observer.Expect('open-shown', 'O105');
        Observer.Expect('open-log', 'R:O105;R:O106;R:O107;R:O108;R:O109;R:O110;R:O105;R:O104;R:O103;R:O102;R:O101;');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first-shown', 'O101');
        Observer.Expect('first-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure FindOpen_10Rows_RecOnRow9()
    // CLAIM: a temporary list with OnFindRecord opened with Rec left on row 9 of 10 reads from that row forward and then the rows above it
    begin
        OpenCellFind(10, 9);
        Observer.Expect('open-shown', 'O109');
        Observer.Expect('open-log', 'F:O109=>=Yes@O109;R:O109;R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;R:O104;R:O103;R:O102;R:O101;');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first-shown', 'O101');
        Observer.Expect('first-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure PlainOpen_10Rows_RecOnRow9()
    // CLAIM: a temporary list opened with Rec left on row 9 of 10 reads from that row forward and then the rows above it
    begin
        OpenCellPlain(10, 9);
        Observer.Expect('open-shown', 'O109');
        Observer.Expect('open-log', 'R:O109;R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;R:O104;R:O103;R:O102;R:O101;');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first-shown', 'O101');
        Observer.Expect('first-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure FindOpen_10Rows_RecOnRow10()
    // CLAIM: a temporary list with OnFindRecord opened with Rec left on row 10 of 10 reads from that row forward and then the rows above it
    begin
        OpenCellFind(10, 10);
        Observer.Expect('open-shown', 'O110');
        Observer.Expect('open-log', 'F:O110=>=Yes@O110;R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;R:O104;R:O103;R:O102;R:O101;');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first-shown', 'O101');
        Observer.Expect('first-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure PlainOpen_10Rows_RecOnRow10()
    // CLAIM: a temporary list opened with Rec left on row 10 of 10 reads from that row forward and then the rows above it
    begin
        OpenCellPlain(10, 10);
        Observer.Expect('open-shown', 'O110');
        Observer.Expect('open-log', 'R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;R:O104;R:O103;R:O102;R:O101;');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first-shown', 'O101');
        Observer.Expect('first-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure FindOpen_30Rows_RecOnRow1()
    // CLAIM: a temporary list with OnFindRecord opened with Rec left on row 1 of 30 reads forward from the first row and then reads it again
    begin
        OpenCellFind(30, 1);
        Observer.Expect('open-shown', 'O101');
        Observer.Expect('open-log', 'F:O101=>=Yes@O101;R:O101;R:O102;R:O103;R:O104;R:O105;R:O106;R:O107;R:O108;R:O109;R:O110;R:O111;R:O112;R:O113;R:O114;R:O115;R:O116;R:O117;R:O118;R:O119;R:O120;R:O101;');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first-shown', 'O101');
        Observer.Expect('first-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure PlainOpen_30Rows_RecOnRow1()
    // CLAIM: a temporary list opened with Rec left on row 1 of 30 reads forward from the first row and then reads it again
    begin
        OpenCellPlain(30, 1);
        Observer.Expect('open-shown', 'O101');
        Observer.Expect('open-log', 'R:O101;R:O102;R:O103;R:O104;R:O105;R:O106;R:O107;R:O108;R:O109;R:O110;R:O111;R:O112;R:O113;R:O114;R:O115;R:O116;R:O117;R:O118;R:O119;R:O120;R:O101;');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first-shown', 'O101');
        Observer.Expect('first-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure FindOpen_30Rows_RecOnRow15()
    // CLAIM: a temporary list with OnFindRecord opened with Rec left on row 15 of 30 reads from that row forward and then the rows above it
    begin
        OpenCellFind(30, 15);
        Observer.Expect('open-shown', 'O115');
        Observer.Expect('open-log', 'F:O115=>=Yes@O115;R:O115;R:O116;R:O117;R:O118;R:O119;R:O120;R:O121;R:O122;R:O123;R:O124;R:O125;R:O126;R:O127;R:O128;R:O129;R:O130;R:O115;R:O114;R:O113;R:O112;R:O111;R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;R:O104;R:O103;R:O102;R:O101;');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first-shown', 'O101');
        Observer.Expect('first-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure PlainOpen_30Rows_RecOnRow15()
    // CLAIM: a temporary list opened with Rec left on row 15 of 30 reads from that row forward and then the rows above it
    begin
        OpenCellPlain(30, 15);
        Observer.Expect('open-shown', 'O115');
        Observer.Expect('open-log', 'R:O115;R:O116;R:O117;R:O118;R:O119;R:O120;R:O121;R:O122;R:O123;R:O124;R:O125;R:O126;R:O127;R:O128;R:O129;R:O130;R:O115;R:O114;R:O113;R:O112;R:O111;R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;R:O104;R:O103;R:O102;R:O101;');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first-shown', 'O101');
        Observer.Expect('first-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure FindOpen_30Rows_RecOnRow25()
    // CLAIM: a temporary list with OnFindRecord opened with Rec left on row 25 of 30 reads from that row forward, then 20 rows above it, and First() reads the rest
    begin
        OpenCellFind(30, 25);
        Observer.Expect('open-shown', 'O125');
        Observer.Expect('open-log', 'F:O125=>=Yes@O125;R:O125;R:O126;R:O127;R:O128;R:O129;R:O130;R:O125;R:O124;R:O123;R:O122;R:O121;R:O120;R:O119;R:O118;R:O117;R:O116;R:O115;R:O114;R:O113;R:O112;R:O111;R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first-shown', 'O101');
        Observer.Expect('first-log', 'R:O125;R:O105;R:O104;R:O103;R:O102;R:O101;');
        Observer.Verify();
    end;

    [Test]
    procedure PlainOpen_30Rows_RecOnRow25()
    // CLAIM: a temporary list opened with Rec left on row 25 of 30 reads from that row forward, then 20 rows above it, and First() reads the rest
    begin
        OpenCellPlain(30, 25);
        Observer.Expect('open-shown', 'O125');
        Observer.Expect('open-log', 'R:O125;R:O126;R:O127;R:O128;R:O129;R:O130;R:O125;R:O124;R:O123;R:O122;R:O121;R:O120;R:O119;R:O118;R:O117;R:O116;R:O115;R:O114;R:O113;R:O112;R:O111;R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first-shown', 'O101');
        Observer.Expect('first-log', 'R:O125;R:O105;R:O104;R:O103;R:O102;R:O101;');
        Observer.Verify();
    end;

    [Test]
    procedure FindOpen_30Rows_RecOnRow30()
    // CLAIM: a temporary list with OnFindRecord opened with Rec left on row 30 of 30 reads from that row forward, then 20 rows above it, and First() reads the rest
    begin
        OpenCellFind(30, 30);
        Observer.Expect('open-shown', 'O130');
        Observer.Expect('open-log', 'F:O130=>=Yes@O130;R:O130;R:O129;R:O128;R:O127;R:O126;R:O125;R:O124;R:O123;R:O122;R:O121;R:O120;R:O119;R:O118;R:O117;R:O116;R:O115;R:O114;R:O113;R:O112;R:O111;R:O110;');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first-shown', 'O101');
        Observer.Expect('first-log', 'R:O130;R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;R:O104;R:O103;R:O102;R:O101;');
        Observer.Verify();
    end;

    [Test]
    procedure PlainOpen_30Rows_RecOnRow30()
    // CLAIM: a temporary list opened with Rec left on row 30 of 30 reads from that row forward, then 20 rows above it, and First() reads the rest
    begin
        OpenCellPlain(30, 30);
        Observer.Expect('open-shown', 'O130');
        Observer.Expect('open-log', 'R:O130;R:O129;R:O128;R:O127;R:O126;R:O125;R:O124;R:O123;R:O122;R:O121;R:O120;R:O119;R:O118;R:O117;R:O116;R:O115;R:O114;R:O113;R:O112;R:O111;R:O110;');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first-shown', 'O101');
        Observer.Expect('first-log', 'R:O130;R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;R:O104;R:O103;R:O102;R:O101;');
        Observer.Verify();
    end;

    [Test]
    procedure FindOpen_30Rows_RecOnRow5()
    // CLAIM: a temporary list with OnFindRecord opened with Rec left on row 5 of 30 reads from that row forward, then the rows above it
    begin
        OpenCellFind(30, 5);
        Observer.Expect('open-shown', 'O105');
        Observer.Expect('open-log', 'F:O105=>=Yes@O105;R:O105;R:O106;R:O107;R:O108;R:O109;R:O110;R:O111;R:O112;R:O113;R:O114;R:O115;R:O116;R:O117;R:O118;R:O119;R:O120;R:O121;R:O122;R:O123;R:O124;R:O105;R:O104;R:O103;R:O102;R:O101;');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first-shown', 'O101');
        Observer.Expect('first-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure FindOpen_30Rows_RecOnRow11()
    // CLAIM: a temporary list with OnFindRecord opened with Rec left on row 11 of 30 reads from that row forward, then the rows above it
    begin
        OpenCellFind(30, 11);
        Observer.Expect('open-shown', 'O111');
        Observer.Expect('open-log', 'F:O111=>=Yes@O111;R:O111;R:O112;R:O113;R:O114;R:O115;R:O116;R:O117;R:O118;R:O119;R:O120;R:O121;R:O122;R:O123;R:O124;R:O125;R:O126;R:O127;R:O128;R:O129;R:O130;R:O111;R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;R:O104;R:O103;R:O102;R:O101;');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first-shown', 'O101');
        Observer.Expect('first-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure PlainOpen_30Rows_RecOnRow5()
    // CLAIM: a temporary list opened with Rec left on row 5 of 30 reads from that row forward, then the rows above it
    begin
        OpenCellPlain(30, 5);
        Observer.Expect('open-shown', 'O105');
        Observer.Expect('open-log', 'R:O105;R:O106;R:O107;R:O108;R:O109;R:O110;R:O111;R:O112;R:O113;R:O114;R:O115;R:O116;R:O117;R:O118;R:O119;R:O120;R:O121;R:O122;R:O123;R:O124;R:O105;R:O104;R:O103;R:O102;R:O101;');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first-shown', 'O101');
        Observer.Expect('first-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure PlainOpen_30Rows_RecOnRow11()
    // CLAIM: a temporary list opened with Rec left on row 11 of 30 reads from that row forward, then the rows above it
    begin
        OpenCellPlain(30, 11);
        Observer.Expect('open-shown', 'O111');
        Observer.Expect('open-log', 'R:O111;R:O112;R:O113;R:O114;R:O115;R:O116;R:O117;R:O118;R:O119;R:O120;R:O121;R:O122;R:O123;R:O124;R:O125;R:O126;R:O127;R:O128;R:O129;R:O130;R:O111;R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;R:O104;R:O103;R:O102;R:O101;');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first-shown', 'O101');
        Observer.Expect('first-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecOpen_1Rows_RecOnRow1()
    // CLAIM: a temporary list with OnFindRecord opened with Rec left on row 1 of 1 reads from that row forward and no row above it
    begin
        OpenCellRec(1, 1);
        Observer.Expect('open-shown', 'O101');
        Observer.Expect('open-log', 'R:O101;');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first-shown', 'O101');
        Observer.Expect('first-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecOpen_2Rows_RecOnRow2()
    // CLAIM: a temporary list with OnFindRecord opened with Rec left on row 2 of 2 reads from that row forward, then the rows above it
    begin
        OpenCellRec(2, 2);
        Observer.Expect('open-shown', 'O102');
        Observer.Expect('open-log', 'R:O102;R:O101;');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first-shown', 'O101');
        Observer.Expect('first-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecOpen_10Rows_RecOnRow1()
    // CLAIM: a temporary list with OnFindRecord opened with Rec left on row 1 of 10 reads from that row forward and no row above it
    begin
        OpenCellRec(10, 1);
        Observer.Expect('open-shown', 'O101');
        Observer.Expect('open-log', 'R:O101;R:O102;R:O103;R:O104;R:O105;R:O106;R:O107;R:O108;R:O109;R:O110;R:O101;');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first-shown', 'O101');
        Observer.Expect('first-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecOpen_10Rows_RecOnRow5()
    // CLAIM: a temporary list with OnFindRecord opened with Rec left on row 5 of 10 reads from that row forward, then the rows above it
    begin
        OpenCellRec(10, 5);
        Observer.Expect('open-shown', 'O105');
        Observer.Expect('open-log', 'R:O105;R:O106;R:O107;R:O108;R:O109;R:O110;R:O105;R:O104;R:O103;R:O102;R:O101;');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first-shown', 'O101');
        Observer.Expect('first-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecOpen_10Rows_RecOnRow10()
    // CLAIM: a temporary list with OnFindRecord opened with Rec left on row 10 of 10 reads from that row forward, then the rows above it
    begin
        OpenCellRec(10, 10);
        Observer.Expect('open-shown', 'O110');
        Observer.Expect('open-log', 'R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;R:O104;R:O103;R:O102;R:O101;');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first-shown', 'O101');
        Observer.Expect('first-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecOpen_30Rows_RecOnRow1()
    // CLAIM: a temporary list with OnFindRecord opened with Rec left on row 1 of 30 reads from that row forward and no row above it
    begin
        OpenCellRec(30, 1);
        Observer.Expect('open-shown', 'O101');
        Observer.Expect('open-log', 'R:O101;R:O102;R:O103;R:O104;R:O105;R:O106;R:O107;R:O108;R:O109;R:O110;R:O111;R:O112;R:O113;R:O114;R:O115;R:O116;R:O117;R:O118;R:O119;R:O120;R:O101;');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first-shown', 'O101');
        Observer.Expect('first-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecOpen_30Rows_RecOnRow5()
    // CLAIM: a temporary list with OnFindRecord opened with Rec left on row 5 of 30 reads from that row forward, then the rows above it
    begin
        OpenCellRec(30, 5);
        Observer.Expect('open-shown', 'O105');
        Observer.Expect('open-log', 'R:O105;R:O106;R:O107;R:O108;R:O109;R:O110;R:O111;R:O112;R:O113;R:O114;R:O115;R:O116;R:O117;R:O118;R:O119;R:O120;R:O121;R:O122;R:O123;R:O124;R:O105;R:O104;R:O103;R:O102;R:O101;');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first-shown', 'O101');
        Observer.Expect('first-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecOpen_30Rows_RecOnRow25()
    // CLAIM: a temporary list with OnFindRecord opened with Rec left on row 25 of 30 reads from that row forward, then the rows above it, and First() reads further rows
    begin
        OpenCellRec(30, 25);
        Observer.Expect('open-shown', 'O125');
        Observer.Expect('open-log', 'R:O125;R:O126;R:O127;R:O128;R:O129;R:O130;R:O125;R:O124;R:O123;R:O122;R:O121;R:O120;R:O119;R:O118;R:O117;R:O116;R:O115;R:O114;R:O113;R:O112;R:O111;R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first-shown', 'O101');
        Observer.Expect('first-log', 'R:O125;R:O105;R:O104;R:O103;R:O102;R:O101;');
        Observer.Verify();
    end;

    [Test]
    procedure RecOpen_30Rows_RecOnRow30()
    // CLAIM: a temporary list with OnFindRecord opened with Rec left on row 30 of 30 reads from that row forward, then the rows above it, and First() reads further rows
    begin
        OpenCellRec(30, 30);
        Observer.Expect('open-shown', 'O130');
        Observer.Expect('open-log', 'R:O130;R:O129;R:O128;R:O127;R:O126;R:O125;R:O124;R:O123;R:O122;R:O121;R:O120;R:O119;R:O118;R:O117;R:O116;R:O115;R:O114;R:O113;R:O112;R:O111;R:O110;');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first-shown', 'O101');
        Observer.Expect('first-log', 'R:O130;R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;R:O104;R:O103;R:O102;R:O101;');
        Observer.Verify();
    end;
}
