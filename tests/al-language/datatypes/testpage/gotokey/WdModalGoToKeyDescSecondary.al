// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-gotokey-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); self-contained objects 90796, 90798-90799, 53001; SH Trace (codeunit 53001)
// Probe: written against al-runner issue 6363. A lookup opened with Page.RunModal(Page, Rec) on a list that sorts descending on a key other than the primary key
//        and declares OnAfterGetRecord and OnAfterGetCurrRecord (the shape of Posted Sales Invoices): what a ModalPageHandler sees after GoToKey (result, current
//        row, trigger log) and what Rec holds after OK. The same list ascending is the comparison. R:<no> = OnAfterGetRecord, C:<no> = OnAfterGetCurrRecord.
// Added for al-runner issue 9500 (its open item on GoToKey in a ModalPageHandler on a list descending in a secondary key): the cells _45Rows_* and
//        _60Rows_Top have MORE rows above the rows the open read holds than a window (30 rows hold 21 with 9 above; 45 rows leave 24 above, 60 rows 39).
//        Targets: the first row of the view, a row above the rows held, and a row inside them. Measured on BC 28.4 (W1, on Linux) on 2026-12-06:
//        the open reads as with 30 rows (it lands on D01, the last row of the view); GoToKey reads each row from D21 up to the first row of the
//        view once, then walks down from the first row to the key as the 30-row cells do (each row read three times, then OnAfterGetCurrRecord).
// Added for al-runner issue 9500, second part: does the same rule hold with more rows above the rows held (39, 40, 79 and 179), for other targets
//        (a row above the rows held, the last row of the view) and with five rows on each date? These cells (_Many_*) have numbers of three digits, and
//        ExpectWalk builds the expected log from the rule, because the longest log has 4080 characters. Measured on BC 28.4 (W1, on Linux) on
//        2027-01-01 with the same page in an app of its own: all nine as the rule says. The first row of 60 is measured by _60Rows_First.
//        Not measured: a key the view does not have, a second GoToKey, a move after the first one.
// BC versions: 27, 28, 29

table 90796 "LT WD Doc"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; "Posting Date"; Date) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
        key(ByDate; "Posting Date") { }
    }
}

page 90796 "LT WD Docs Desc"
{
    PageType = List;
    SourceTable = "LT WD Doc";
    SourceTableView = sorting("Posting Date") order(descending);
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(No; Rec."No.") { }
                field(PostingDate; Rec."Posting Date") { }
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('R:' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('C:' + Rec."No.");
    end;
}

page 90798 "LT WD Docs Asc"
{
    PageType = List;
    SourceTable = "LT WD Doc";
    SourceTableView = sorting("Posting Date") order(ascending);
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(No; Rec."No.") { }
                field(PostingDate; Rec."Posting Date") { }
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('R:' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('C:' + Rec."No.");
    end;
}

codeunit 90799 "LT WD Modal GoToKey Desc"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        WantedNo: Code[20];
        Observer: Codeunit "Probe Observer";

    local procedure Seed(Rows: Integer)
    var
        Doc: Record "LT WD Doc";
        Log: Codeunit "SH Trace";
        i: Integer;
    begin
        Log.Reset();
        Log.SetSeparator(',', true);
        Doc.DeleteAll();
        for i := 1 to Rows do begin
            Doc."No." := 'D' + Format(i, 2, '<Integer,2><Filler Character,0>');
            Doc."Posting Date" := 20260101D + i;
            Doc.Insert();
        end;
    end;

    [Test]
    [HandlerFunctions('PickDescHandler')]
    procedure WD_ModalGoToKey_Descending_Last()
    var
        Doc: Record "LT WD Doc";
    begin
        Seed(30);
        WantedNo := 'D01';
        Observer.Observe('RunModal', Format(Page.RunModal(Page::"LT WD Docs Desc", Doc)));
        Observer.Observe('picked', Doc."No.");
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01,R:D01,R:D01,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D30,R:D30,C:D30,R:D29,R:D29,R:D29,C:D29,R:D28,R:D28,R:D28,C:D28,R:D27,R:D27,R:D27,C:D27,R:D26,R:D26,R:D26,C:D26,R:D25,R:D25,R:D25,C:D25,R:D24,R:D24,R:D24,C:D24,R:D23,R:D23,R:D23,C:D23,R:D22,R:D22,R:D22,C:D22,R:D21,R:D21,R:D21,C:D21,R:D20,R:D20,R:D20,C:D20,R:D19,R:D19,R:D19,C:D19,R:D18,R:D18,R:D18,C:D18,R:D17,R:D17,R:D17,C:D17,R:D16,R:D16,R:D16,C:D16,R:D15,R:D15,R:D15,C:D15,R:D14,R:D14,R:D14,C:D14,R:D13,R:D13,R:D13,C:D13,R:D12,R:D12,R:D12,C:D12,R:D11,R:D11,R:D11,C:D11,R:D10,R:D10,R:D10,C:D10,R:D09,R:D09,R:D09,C:D09,R:D08,R:D08,R:D08,C:D08,R:D07,R:D07,R:D07,C:D07,R:D06,R:D06,R:D06,C:D06,R:D05,R:D05,R:D05,C:D05,R:D04,R:D04,R:D04,C:D04,R:D03,R:D03,R:D03,C:D03,R:D02,R:D02,R:D02,C:D02,R:D01,R:D01,R:D01,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickDescHandler')]
    procedure WD_ModalGoToKey_Descending_First()
    var
        Doc: Record "LT WD Doc";
    begin
        Seed(30);
        WantedNo := 'D30';
        Observer.Observe('RunModal', Format(Page.RunModal(Page::"LT WD Docs Desc", Doc)));
        Observer.Observe('picked', Doc."No.");
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01,R:D01,R:D01,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D30,R:D30,C:D30');
        Observer.Expect('current', 'D30');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D30');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickDescHandler')]
    procedure WD_ModalGoToKey_Descending_FiveRows()
    var
        Doc: Record "LT WD Doc";
    begin
        Seed(5);
        WantedNo := 'D02';
        Observer.Observe('RunModal', Format(Page.RunModal(Page::"LT WD Docs Desc", Doc)));
        Observer.Observe('picked', Doc."No.");
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D01,R:D01,R:D01,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D05,R:D05,R:D05,C:D05,R:D04,R:D04,R:D04,C:D04,R:D03,R:D03,R:D03,C:D03,R:D02,R:D02,R:D02,C:D02');
        Observer.Expect('current', 'D02');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D02');
        Observer.Verify();
    end;

    local procedure PickFromRows(Rows: Integer; Wanted: Code[20])
    var
        Doc: Record "LT WD Doc";
    begin
        Seed(Rows);
        WantedNo := Wanted;
        Observer.Observe('RunModal', Format(Page.RunModal(Page::"LT WD Docs Desc", Doc)));
        Observer.Observe('picked', Doc."No.");
    end;

    [Test]
    [HandlerFunctions('PickDescHandler')]
    procedure WD_ModalGoToKey_Descending_45Rows_First()
    begin
        PickFromRows(45, 'D45');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01,R:D01,R:D01,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D45,R:D45,C:D45');
        Observer.Expect('current', 'D45');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D45');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickDescHandler')]
    procedure WD_ModalGoToKey_Descending_45Rows_AboveTheRowsHeld()
    begin
        PickFromRows(45, 'D30');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01,R:D01,R:D01,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D45,R:D45,C:D45,R:D44,R:D44,R:D44,C:D44,R:D43,R:D43,R:D43,C:D43,R:D42,R:D42,R:D42,C:D42,R:D41,R:D41,R:D41,C:D41,R:D40,R:D40,R:D40,C:D40,R:D39,R:D39,R:D39,C:D39,R:D38,R:D38,R:D38,C:D38,R:D37,R:D37,R:D37,C:D37,R:D36,R:D36,R:D36,C:D36,R:D35,R:D35,R:D35,C:D35,R:D34,R:D34,R:D34,C:D34,R:D33,R:D33,R:D33,C:D33,R:D32,R:D32,R:D32,C:D32,R:D31,R:D31,R:D31,C:D31,R:D30,R:D30,R:D30,C:D30');
        Observer.Expect('current', 'D30');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D30');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickDescHandler')]
    procedure WD_ModalGoToKey_Descending_45Rows_InsideTheRowsHeld()
    begin
        PickFromRows(45, 'D03');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01,R:D01,R:D01,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D45,R:D45,C:D45,R:D44,R:D44,R:D44,C:D44,R:D43,R:D43,R:D43,C:D43,R:D42,R:D42,R:D42,C:D42,R:D41,R:D41,R:D41,C:D41,R:D40,R:D40,R:D40,C:D40,R:D39,R:D39,R:D39,C:D39,R:D38,R:D38,R:D38,C:D38,R:D37,R:D37,R:D37,C:D37,R:D36,R:D36,R:D36,C:D36,R:D35,R:D35,R:D35,C:D35,R:D34,R:D34,R:D34,C:D34,R:D33,R:D33,R:D33,C:D33,R:D32,R:D32,R:D32,C:D32,R:D31,R:D31,R:D31,C:D31,R:D30,R:D30,R:D30,C:D30,R:D29,R:D29,R:D29,C:D29,R:D28,R:D28,R:D28,C:D28,R:D27,R:D27,R:D27,C:D27,R:D26,R:D26,R:D26,C:D26,R:D25,R:D25,R:D25,C:D25,R:D24,R:D24,R:D24,C:D24,R:D23,R:D23,R:D23,C:D23,R:D22,R:D22,R:D22,C:D22,R:D21,R:D21,R:D21,C:D21,R:D20,R:D20,R:D20,C:D20,R:D19,R:D19,R:D19,C:D19,R:D18,R:D18,R:D18,C:D18,R:D17,R:D17,R:D17,C:D17,R:D16,R:D16,R:D16,C:D16,R:D15,R:D15,R:D15,C:D15,R:D14,R:D14,R:D14,C:D14,R:D13,R:D13,R:D13,C:D13,R:D12,R:D12,R:D12,C:D12,R:D11,R:D11,R:D11,C:D11,R:D10,R:D10,R:D10,C:D10,R:D09,R:D09,R:D09,C:D09,R:D08,R:D08,R:D08,C:D08,R:D07,R:D07,R:D07,C:D07,R:D06,R:D06,R:D06,C:D06,R:D05,R:D05,R:D05,C:D05,R:D04,R:D04,R:D04,C:D04,R:D03,R:D03,R:D03,C:D03');
        Observer.Expect('current', 'D03');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D03');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickDescHandler')]
    procedure WD_ModalGoToKey_Descending_60Rows_First()
    begin
        PickFromRows(60, 'D60');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01,R:D01,R:D01,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60,R:D60,R:D60,C:D60');
        Observer.Expect('current', 'D60');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D60');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickDescHandler')]
    procedure WD_ModalGoToKey_Descending_Many_60Rows_RowAboveTheRowsHeld_WalksDownFromTheFirst()
    // CLAIM: 60 rows, 39 above the rows held, to a row above them. GoToKey reads each row up to the first one once, then walks down to the key.
    begin
        PickFromManyRows(60, 1, 30);
        ExpectWalk(60, 30);
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickDescHandler')]
    procedure WD_ModalGoToKey_Descending_Many_60Rows_LastRow_WalksDownFromTheFirst()
    // CLAIM: 60 rows, 39 above, to the last row of the view, on which the page already stands. GoToKey reads each row up to the first one once, then walks down to the key.
    begin
        PickFromManyRows(60, 1, 1);
        ExpectWalk(60, 1);
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickDescHandler')]
    procedure WD_ModalGoToKey_Descending_Many_61Rows_FirstRow_WalksDownFromTheFirst()
    // CLAIM: 61 rows, 40 above, to the first row of the view. GoToKey reads each row up to the first one once, then walks down to the key.
    begin
        PickFromManyRows(61, 1, 61);
        ExpectWalk(61, 61);
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickDescHandler')]
    procedure WD_ModalGoToKey_Descending_Many_100Rows_FirstRow_WalksDownFromTheFirst()
    // CLAIM: 100 rows, 79 above, to the first row of the view. GoToKey reads each row up to the first one once, then walks down to the key.
    begin
        PickFromManyRows(100, 1, 100);
        ExpectWalk(100, 100);
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickDescHandler')]
    procedure WD_ModalGoToKey_Descending_Many_100Rows_RowAboveTheRowsHeld_WalksDownFromTheFirst()
    // CLAIM: 100 rows, 79 above, to a row above the rows held. GoToKey reads each row up to the first one once, then walks down to the key.
    begin
        PickFromManyRows(100, 1, 50);
        ExpectWalk(100, 50);
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickDescHandler')]
    procedure WD_ModalGoToKey_Descending_Many_100Rows_LastRow_WalksDownFromTheFirst()
    // CLAIM: 100 rows, 79 above, to the last row of the view. GoToKey reads each row up to the first one once, then walks down to the key.
    begin
        PickFromManyRows(100, 1, 1);
        ExpectWalk(100, 1);
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickDescHandler')]
    procedure WD_ModalGoToKey_Descending_Many_200Rows_RowAboveTheRowsHeld_WalksDownFromTheFirst()
    // CLAIM: 200 rows, 179 above, to a row above the rows held. GoToKey reads each row up to the first one once, then walks down to the key.
    begin
        PickFromManyRows(200, 1, 100);
        ExpectWalk(200, 100);
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickDescHandler')]
    procedure WD_ModalGoToKey_Descending_Many_100Rows_SharedDates_RowAboveTheRowsHeld_WalksDownFromTheFirst()
    // CLAIM: 100 rows, five on each date, to a row above the rows held: inside one date the primary key descends. GoToKey reads each row up to the first one once, then walks down to the key.
    begin
        PickFromManyRows(100, 5, 50);
        ExpectWalk(100, 50);
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickDescHandler')]
    procedure WD_ModalGoToKey_Descending_Many_100Rows_SharedDates_LastRow_WalksDownFromTheFirst()
    // CLAIM: 100 rows, five on each date, to the last row of the view. GoToKey reads each row up to the first one once, then walks down to the key.
    begin
        PickFromManyRows(100, 5, 1);
        ExpectWalk(100, 1);
        Observer.Verify();
    end;

    // Rows numbered D001, D002, ... with PerDate rows on each date.
    local procedure PickFromManyRows(Rows: Integer; PerDate: Integer; Wanted: Integer)
    var
        Doc: Record "LT WD Doc";
        i: Integer;
    begin
        Seed(0);
        for i := 1 to Rows do begin
            Doc."No." := LongNo(i);
            Doc."Posting Date" := 20260101D + (i - 1) div PerDate;
            Doc.Insert();
        end;
        Clear(Doc);
        WantedNo := LongNo(Wanted);
        Observer.Observe('RunModal', Format(Page.RunModal(Page::"LT WD Docs Desc", Doc)));
        Observer.Observe('picked', Doc."No.");
    end;

    // The open reads the 21 rows held and lands on D001. GoToKey reads each row from D021 up to the one before the first row of the view once,
    // then lands on each row from the first one down to the wanted one.
    local procedure ExpectWalk(Rows: Integer; Wanted: Integer)
    var
        OpeningLog: Text;
        GoToKeyLog: Text;
        i: Integer;
    begin
        for i := 1 to 21 do
            OpeningLog += StrSubstNo('R:%1,', LongNo(i));
        OpeningLog += Landed(1);
        for i := 21 to Rows - 1 do
            GoToKeyLog += StrSubstNo('R:%1,', LongNo(i));
        for i := Rows downto Wanted do
            GoToKeyLog += Landed(i);
        Observer.Expect('opening log', OpeningLog.TrimEnd(','));
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', GoToKeyLog.TrimEnd(','));
        Observer.Expect('current', LongNo(Wanted));
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', LongNo(Wanted));
    end;

    // What the page logs for a row it lands on.
    local procedure Landed(RowNo: Integer): Text
    begin
        exit(StrSubstNo('R:%1,R:%1,R:%1,C:%1,', LongNo(RowNo)));
    end;

    local procedure LongNo(RowNo: Integer): Code[20]
    begin
        exit('D' + Format(RowNo, 3, '<Integer,3><Filler Character,0>'));
    end;

    [Test]
    [HandlerFunctions('PickAscHandler')]
    procedure WD_ModalGoToKey_Ascending()
    var
        Doc: Record "LT WD Doc";
    begin
        Seed(30);
        WantedNo := 'D01';
        Observer.Observe('RunModal', Format(Page.RunModal(Page::"LT WD Docs Asc", Doc)));
        Observer.Observe('picked', Doc."No.");
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D01,R:D01,R:D01,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', '');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure PickDescHandler(var Docs: TestPage "LT WD Docs Desc")
    var
        Log: Codeunit "SH Trace";
    begin
        Observer.Observe('opening log', Log.Take());
        Observer.Observe('GoToKey', Format(Docs.GoToKey(WantedNo)));
        Observer.Observe('GoToKey log', Log.Take());
        Observer.Observe('current', Docs.No.Value());
        Docs.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure PickAscHandler(var Docs: TestPage "LT WD Docs Asc")
    var
        Log: Codeunit "SH Trace";
    begin
        Observer.Observe('opening log', Log.Take());
        Observer.Observe('GoToKey', Format(Docs.GoToKey(WantedNo)));
        Observer.Observe('GoToKey log', Log.Take());
        Observer.Observe('current', Docs.No.Value());
        Docs.OK().Invoke();
    end;
}
