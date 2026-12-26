// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onopenpage-page-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 57520 and 57521, codeunits 57554 and 57556 (walkers) and 57555 (tests), pages 57520 to 57527
// local object: what a ListPart reads and logs when its OnOpenPage leaves Rec on a row whose open window reaches neither the first
//   nor the last row, after its First and Last, and what a part opens on after its host set its order, when its OnOpenPage finds
//   a row without a Get, does not touch Rec, or runs one of the statements of round 11 below.
// Probe (al-runner issue 10534, review of runner PR 10543, round 8d): round 8c measured the part's First and Last with unread rows
//   on one side of the window. This file measures:
//   - E1 to E4, with a ListPart over a temporary source without a link (rows 1 to 100, Seq = No., its OnOpenPage gets row 40) on
//     a ListPlus host opened by OpenEdit (host rows A, B, C): the part's First; its Last; its First, then its Last; its Last,
//     then its First;
//   - G1 and G2, with the same kind of part over rows 1 to 7 whose OnOpenPage logs the order of Rec, then finds a row without a
//     Get (G1 FindFirst, G2 Find('-')), on a host whose OnOpenPage sets the part's order to Seq descending through a procedure
//     of the part before the part opens (log K).
//   Log: O<n> where the part's OnOpenPage left Rec, P<n> for each OnAfterGetRecord of the part, S(<key>,<ascending>) the order
//   of Rec at the start of the part's OnOpenPage, E(<key>,<ascending>) its order after the find, K when the host's code sets
//   the order. Each test opens the host once and closes it (a warm open), then observes the part's row and the log of the second
//   open, the result, the part's row and the log of each move, and the log of Close.
// Result (the same on 27.5, 28.5 and 29.0): with 100 rows and Rec on row 40, the open reads rows 40 to 59, then 40 back to 20.
//   The part's First reads P40, then rows 20 down to 1; its Last reads P40, then rows 59 to 100. After a First, a Last reads
//   rows 59 to 100 without P1; after a Last, a First reads rows 20 down to 1 without P100. The close reads nothing. When the host
//   sets Seq descending before the part opens and the part's OnOpenPage finds a row with FindFirst or Find('-') without a Get,
//   the OnOpenPage starts in the primary key ascending order (S(No.,Yes)), lands on row 1 and keeps that order; the open reads
//   rows 1 to 7, then 1, and the close reads nothing.
// Not measured by the cells of this file: a CardPart, a part with a link or a stored source, other row counts or targets, a
//   sort order other than Seq descending set by the host, other host types, OpenView, the host's code setting the primary key
//   descending, a page or table extension, a find with a filter on Rec.
// Open log: on 29.0 the part's OnOpenPage is sometimes logged twice at the second open (O<n>;O<n>;), so the count of O<n>;
//   there is not measured: each cell strips one repeated leading O<n>; (OpenLog, which says where it was seen) and asserts the
//   rest of the log in full.
// Round 11 (review of runner PR 10543): what a host-set order (Seq descending) does under further OnOpenPage bodies, over rows 1
//   to 7: the part's OnOpenPage without any Rec access; FindFirst, Find('-'), Get(1), SetCurrentKey(Seq), SetCurrentKey("No.")
//   and SetRange("No.", 2, 6) with the rows filled by the host's OnOpenPage before the order is set; Get(1),
//   SetCurrentKey(Seq), SetCurrentKey("No.") and SetRange with the rows filled by the part's OnOpenPage first; and controls
//   without a host order for the no-access body and each of the six with the rows filled by the host (codeunit 57556, pages
//   57524 to 57527). G1 and G2 above cover FindFirst and Find('-') after a fill in OnOpenPage.
// Result of round 11 (the same on 27.5, 28.5 and 29.0): none of these bodies keeps the host's descending order. Where the
//   part's OnOpenPage logs its sort order (every body but the no-access one), it starts in the primary key ascending
//   (S(No.,Yes)). The open reads ascending or in the order the OnOpenPage
//   itself set: without Rec access rows 1 to 7, then 1; with the rows filled by the host, FindFirst, Find('-'), Get(1) and
//   both SetCurrentKey bodies read rows 1 to 7, then 1 (SetCurrentKey(Seq) leaves E(Seq,Yes)), and SetRange reads 2 to 6,
//   then 2. With the rows filled by the part, Get(1) reads 1 to 7, then 1; both SetCurrentKey bodies leave Rec on row 7:
//   SetCurrentKey(Seq) reads 7, then 7 down to 1, and SetCurrentKey("No.") reads 7 down to 1; SetRange reads 6 down to 2. The controls without a host order read the same, without K.
// BC versions: 27-29

// Rows numbered by No. with a second key on Seq (Seq = No.).
table 57520 "LT PX Seq Row"
{
    TableType = Temporary;

    fields
    {
        field(1; "No."; Integer) { }
        field(2; Seq; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
        key(BySeq; Seq) { }
    }
}

// The host's rows.
table 57521 "LT PX Host Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Code; Code[10]) { }
    }

    keys
    {
        key(PK; Code) { Clustered = true; }
    }
}

// The log (Add, Take) and the setup a test sets for its parts: Rows (N), Target (R) and Mode (0 Get, 1 FindFirst, 2 Find('-')).
codeunit 57554 "LT PX Walker"
{
    SingleInstance = true;

    var
        Entries: Text;
        RowCount: Integer;
        TargetNo: Integer;
        FindMode: Integer;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;

    procedure Setup(NewRows: Integer; NewTarget: Integer; NewMode: Integer)
    begin
        RowCount := NewRows;
        TargetNo := NewTarget;
        FindMode := NewMode;
    end;

    // Logs the order of Row.
    procedure Seen(var Row: Record "LT PX Seq Row"; Prefix: Text)
    begin
        Add(Prefix + '(' + Row.CurrentKey() + ',' + Format(Row.Ascending()) + ')');
    end;

    // The host's code sets the order of the part's Rec: Seq descending.
    procedure ApplyHostOrder(var Row: Record "LT PX Seq Row")
    begin
        Add('K');
        Row.SetCurrentKey(Seq);
        Row.Ascending(false);
    end;

    // Fills rows 1 to Rows and gets row Target; logs O and the row.
    procedure Fill(var Row: Record "LT PX Seq Row")
    var
        No: Integer;
    begin
        for No := 1 to RowCount do begin
            Row.Init();
            Row."No." := No;
            Row.Seq := No;
            Row.Insert();
        end;
        Row.Get(TargetNo);
        Add('O' + Format(Row."No."));
    end;

    // Logs the order of Rec, fills rows 1 to Rows and finds a row without a Get (Mode 1 FindFirst, 2 Find('-')); logs O, the
    // row and the order of Rec.
    procedure FillAndFind(var Row: Record "LT PX Seq Row")
    var
        No: Integer;
    begin
        Seen(Row, 'S');
        for No := 1 to RowCount do begin
            Row.Init();
            Row."No." := No;
            Row.Seq := No;
            Row.Insert();
        end;
        case FindMode of
            1:
                Row.FindFirst();
            2:
                Row.Find('-');
        end;
        Add('O' + Format(Row."No."));
        Seen(Row, 'E');
    end;
}

// A ListPart whose OnOpenPage fills rows 1 to Rows and gets row Target.
page 57520 "LT PX Moving Part"
{
    PageType = ListPart;
    SourceTable = "LT PX Seq Row";
    SourceTableTemporary = true;
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; Editable = false; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Walker.Fill(Rec);
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Add('P' + Format(Rec."No."));
    end;

    var
        Walker: Codeunit "LT PX Walker";
}

// A ListPlus host of the moving part.
page 57521 "LT PX Moving Host"
{
    PageType = ListPlus;
    SourceTable = "LT PX Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PX Moving Part") { ApplicationArea = All; }
        }
    }
}

// A ListPart whose OnOpenPage logs the order of Rec, fills rows 1 to Rows and finds a row without a Get (FindFirst or Find('-')
// by Mode); the host sets its order through SetOrder.
page 57522 "LT PX Finding Part"
{
    PageType = ListPart;
    SourceTable = "LT PX Seq Row";
    SourceTableTemporary = true;
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; Editable = false; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Walker.FillAndFind(Rec);
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Add('P' + Format(Rec."No."));
    end;

    var
        Walker: Codeunit "LT PX Walker";

    // The host's code sets the part's order.
    procedure SetOrder()
    begin
        Walker.ApplyHostOrder(Rec);
    end;
}

// A ListPlus host of the finding part whose OnOpenPage sets the part's order through its SetOrder.
page 57523 "LT PX Order Host"
{
    PageType = ListPlus;
    SourceTable = "LT PX Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PX Finding Part") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        CurrPage.Lines.Page.SetOrder();
    end;
}

// Settings and log of the order-reset cells (round 11): whether the host sets an order, which statement the part's OnOpenPage runs
// (0 none, 1 FindFirst, 2 Find('-'), 3 Get(1), 4 SetCurrentKey(Seq), 5 SetCurrentKey("No."), 6 SetRange("No.", 2, 6)) and whether
// OnOpenPage fills the rows itself or the host's OnOpenPage fills them before the part opens.
codeunit 57556 "LT PX Reset Walker"
{
    SingleInstance = true;

    var
        Entries: Text;
        HostOrders: Boolean;
        BodyNo: Integer;
        InPart: Boolean;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;

    procedure Setup(NewHostOrders: Boolean; NewBodyNo: Integer; NewInPart: Boolean)
    begin
        HostOrders := NewHostOrders;
        BodyNo := NewBodyNo;
        InPart := NewInPart;
    end;

    procedure Body(): Integer
    begin
        exit(BodyNo);
    end;

    procedure FillsInPart(): Boolean
    begin
        exit(InPart);
    end;

    // Logs the order of Row.
    procedure Seen(var Row: Record "LT PX Seq Row"; Prefix: Text)
    begin
        Add(Prefix + '(' + Row.CurrentKey() + ',' + Format(Row.Ascending()) + ')');
    end;

    // Fills rows 1 to 7.
    procedure FillRows(var Row: Record "LT PX Seq Row")
    var
        No: Integer;
    begin
        for No := 1 to 7 do begin
            Row.Init();
            Row."No." := No;
            Row.Seq := No;
            Row.Insert();
        end;
    end;

    // What the host does to the part before the part opens: the rows (unless OnOpenPage fills them), then Seq descending.
    procedure Prepare(var Row: Record "LT PX Seq Row")
    begin
        if not InPart then begin
            FillRows(Row);
            Row.Init();
            Row."No." := 0;
        end;
        if HostOrders then begin
            Add('K');
            Row.SetCurrentKey(Seq);
            Row.Ascending(false);
        end;
    end;
}

// A ListPart whose OnOpenPage does not touch Rec.
page 57524 "LT PX Bare Part"
{
    PageType = ListPart;
    SourceTable = "LT PX Seq Row";
    SourceTableTemporary = true;
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; Editable = false; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Walker.Add('O');
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Add('P' + Format(Rec."No."));
    end;

    var
        Walker: Codeunit "LT PX Reset Walker";

    procedure Prepare()
    begin
        Walker.Prepare(Rec);
    end;
}

// A ListPart whose OnOpenPage logs the order of Rec, runs the statement the walker names, then logs the row and the order again.
page 57525 "LT PX Reset Part"
{
    PageType = ListPart;
    SourceTable = "LT PX Seq Row";
    SourceTableTemporary = true;
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; Editable = false; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Walker.Seen(Rec, 'S');
        if Walker.FillsInPart() then
            Walker.FillRows(Rec);
        case Walker.Body() of
            1:
                Rec.FindFirst();
            2:
                Rec.Find('-');
            3:
                Rec.Get(1);
            4:
                Rec.SetCurrentKey(Seq);
            5:
                Rec.SetCurrentKey("No.");
            6:
                Rec.SetRange("No.", 2, 6);
        end;
        Walker.Add('O' + Format(Rec."No."));
        Walker.Seen(Rec, 'E');
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Add('P' + Format(Rec."No."));
    end;

    var
        Walker: Codeunit "LT PX Reset Walker";

    procedure Prepare()
    begin
        Walker.Prepare(Rec);
    end;
}

// A ListPlus host of the bare part whose OnOpenPage prepares the part before it opens.
page 57526 "LT PX Bare Host"
{
    PageType = ListPlus;
    SourceTable = "LT PX Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PX Bare Part") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        CurrPage.Lines.Page.Prepare();
    end;
}

// The same host of the reset part.
page 57527 "LT PX Reset Host"
{
    PageType = ListPlus;
    SourceTable = "LT PX Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PX Reset Part") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        CurrPage.Lines.Page.Prepare();
    end;
}

codeunit 57555 "LT PX Edge Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";
        Walker: Codeunit "LT PX Walker";
        ResetWalker: Codeunit "LT PX Reset Walker";

    // Host rows A, B and C; rows 1 to Rows, the part's OnOpenPage gets row Target (Mode 0) or finds a row (Mode 1, 2); an empty log.
    local procedure Initialize(Rows: Integer; Target: Integer; Mode: Integer)
    var
        HostRow: Record "LT PX Host Row";
    begin
        Cleanup();
        HostRow.Code := 'A';
        HostRow.Insert();
        HostRow.Code := 'B';
        HostRow.Insert();
        HostRow.Code := 'C';
        HostRow.Insert();
        Walker.Setup(Rows, Target, Mode);
        Walker.Take();
    end;

    // No host row stays for other files.
    local procedure Cleanup()
    var
        HostRow: Record "LT PX Host Row";
    begin
        HostRow.DeleteAll();
    end;

    // One move of the part (1 First, 2 Last); false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryMove(var Host: TestPage "LT PX Moving Host"; Op: Integer; var Result: Text)
    begin
        case Op of
            1:
                Result := Format(Host.Lines.First()) + '|' + Host.Lines."No.".Value();
            2:
                Result := Format(Host.Lines.Last()) + '|' + Host.Lines."No.".Value();
        end;
    end;

    local procedure ObserveMove(var Host: TestPage "LT PX Moving Host"; Name: Text; Op: Integer)
    var
        Result: Text;
    begin
        if TryMove(Host, Op, Result) then
            Observer.Observe(Name, Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError(Name + ' error');
            Observer.Observe(Name, Walker.Take());
        end;
    end;

    // Cell E1: the part's First (rows 1 to 100, Rec on row 40); then Close.
    [Test]
    procedure OpenEdit_ListPart_First_BothEdgesUnread()
    var
        Host: TestPage "LT PX Moving Host";
    begin
        Initialize(100, 40, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove(Host, 'first', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '40|O40;' + Reads('P', 40, 59) + Reads('P', 40, 20));
        Observer.Expect('first', 'Yes|1|P40;' + Reads('P', 20, 1));
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell E2: the part's Last (rows 1 to 100, Rec on row 40); then Close.
    [Test]
    procedure OpenEdit_ListPart_Last_BothEdgesUnread()
    var
        Host: TestPage "LT PX Moving Host";
    begin
        Initialize(100, 40, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove(Host, 'last', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '40|O40;' + Reads('P', 40, 59) + Reads('P', 40, 20));
        Observer.Expect('last', 'Yes|100|P40;' + Reads('P', 59, 100));
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell E3: the part's First, then its Last (rows 1 to 100, Rec on row 40); then Close.
    [Test]
    procedure OpenEdit_ListPart_FirstThenLast_BothEdgesUnread()
    var
        Host: TestPage "LT PX Moving Host";
    begin
        Initialize(100, 40, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove(Host, 'first', 1);
        ObserveMove(Host, 'last', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '40|O40;' + Reads('P', 40, 59) + Reads('P', 40, 20));
        Observer.Expect('first', 'Yes|1|P40;' + Reads('P', 20, 1));
        Observer.Expect('last', 'Yes|100|' + Reads('P', 59, 100));
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell E4: the part's Last, then its First (rows 1 to 100, Rec on row 40); then Close.
    [Test]
    procedure OpenEdit_ListPart_LastThenFirst_BothEdgesUnread()
    var
        Host: TestPage "LT PX Moving Host";
    begin
        Initialize(100, 40, 0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        ObserveMove(Host, 'last', 2);
        ObserveMove(Host, 'first', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '40|O40;' + Reads('P', 40, 59) + Reads('P', 40, 20));
        Observer.Expect('last', 'Yes|100|P40;' + Reads('P', 59, 100));
        Observer.Expect('first', 'Yes|1|' + Reads('P', 20, 1));
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell G1: the host's OnOpenPage sets the part's order to Seq descending; the part's OnOpenPage logs its order and does FindFirst without a Get (rows 1 to 7); then Close.
    [Test]
    procedure OpenEdit_HostSeqDesc_PartFindFirst_NoGet()
    var
        Host: TestPage "LT PX Order Host";
    begin
        Initialize(7, 0, 1);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '1|K;S(No.,Yes);O1;E(No.,Yes);' + Reads('P', 1, 7) + 'P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell G2: the host's OnOpenPage sets the part's order to Seq descending; the part's OnOpenPage logs its order and does Find('-') without a Get (rows 1 to 7); then Close.
    [Test]
    procedure OpenEdit_HostSeqDesc_PartFindMinus_NoGet()
    var
        Host: TestPage "LT PX Order Host";
    begin
        Initialize(7, 0, 2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + OpenLog(Walker.Take()));
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '1|K;S(No.,Yes);O1;E(No.,Yes);' + Reads('P', 1, 7) + 'P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // The part's row of the bare host; false when the read raises.
    [TryFunction]
    local procedure TryRowBare(var Host: TestPage "LT PX Bare Host"; var Result: Text)
    begin
        Result := Host.Lines."No.".Value();
    end;

    // The part's row of the reset host; false when the read raises.
    [TryFunction]
    local procedure TryRowReset(var Host: TestPage "LT PX Reset Host"; var Result: Text)
    begin
        Result := Host.Lines."No.".Value();
    end;

    // Cell: the host sets Seq descending; the part's OnOpenPage does not touch Rec.
    // CLAIM: BC opens on row 1 with K;O;P1;..P7;P1; -- Close reads nothing
    [Test]
    procedure OpenEdit_HostSeqDesc_PartNoRecAccess()
    var
        Host: TestPage "LT PX Bare Host";
        Row: Text;
    begin
        Initialize(7, 0, 0);
        ResetWalker.Setup(true, 0, false);
        Host.OpenEdit();
        Host.Close();
        ResetWalker.Take();
        Host.OpenEdit();
        if TryRowBare(Host, Row) then
            Observer.Observe('open', Row + '|' + OpenLog(ResetWalker.Take()))
        else begin
            Observer.ObserveError('open error');
            Observer.Observe('open', OpenLog(ResetWalker.Take()));
        end;
        Host.Close();
        Observer.Observe('close', ResetWalker.Take());
        Cleanup();
        Observer.Expect('open', '1|K;O;' + Reads('P', 1, 7) + 'P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: control of the cell above with no order set by the host.
    // CLAIM: BC opens on row 1 with O;P1;..P7;P1; -- Close reads nothing
    [Test]
    procedure OpenEdit_NoHostOrder_PartNoRecAccess()
    var
        Host: TestPage "LT PX Bare Host";
        Row: Text;
    begin
        Initialize(7, 0, 0);
        ResetWalker.Setup(false, 0, false);
        Host.OpenEdit();
        Host.Close();
        ResetWalker.Take();
        Host.OpenEdit();
        if TryRowBare(Host, Row) then
            Observer.Observe('open', Row + '|' + OpenLog(ResetWalker.Take()))
        else begin
            Observer.ObserveError('open error');
            Observer.Observe('open', OpenLog(ResetWalker.Take()));
        end;
        Host.Close();
        Observer.Observe('close', ResetWalker.Take());
        Cleanup();
        Observer.Expect('open', '1|O;' + Reads('P', 1, 7) + 'P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: the host fills the rows and sets Seq descending before the part opens; the part's OnOpenPage runs FindFirst.
    // CLAIM: BC opens on row 1 with K;S(No.,Yes);O1;E(No.,Yes);P1;..P7;P1; -- Close reads nothing
    [Test]
    procedure OpenEdit_HostSeqDesc_RowsBefore_FindFirst()
    var
        Host: TestPage "LT PX Reset Host";
        Row: Text;
    begin
        Initialize(7, 0, 0);
        ResetWalker.Setup(true, 1, false);
        Host.OpenEdit();
        Host.Close();
        ResetWalker.Take();
        Host.OpenEdit();
        if TryRowReset(Host, Row) then
            Observer.Observe('open', Row + '|' + OpenLog(ResetWalker.Take()))
        else begin
            Observer.ObserveError('open error');
            Observer.Observe('open', OpenLog(ResetWalker.Take()));
        end;
        Host.Close();
        Observer.Observe('close', ResetWalker.Take());
        Cleanup();
        Observer.Expect('open', '1|K;S(No.,Yes);O1;E(No.,Yes);' + Reads('P', 1, 7) + 'P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: the host fills the rows and sets Seq descending before the part opens; the part's OnOpenPage runs Find('-').
    // CLAIM: BC opens on row 1 with K;S(No.,Yes);O1;E(No.,Yes);P1;..P7;P1; -- Close reads nothing
    [Test]
    procedure OpenEdit_HostSeqDesc_RowsBefore_FindMinus()
    var
        Host: TestPage "LT PX Reset Host";
        Row: Text;
    begin
        Initialize(7, 0, 0);
        ResetWalker.Setup(true, 2, false);
        Host.OpenEdit();
        Host.Close();
        ResetWalker.Take();
        Host.OpenEdit();
        if TryRowReset(Host, Row) then
            Observer.Observe('open', Row + '|' + OpenLog(ResetWalker.Take()))
        else begin
            Observer.ObserveError('open error');
            Observer.Observe('open', OpenLog(ResetWalker.Take()));
        end;
        Host.Close();
        Observer.Observe('close', ResetWalker.Take());
        Cleanup();
        Observer.Expect('open', '1|K;S(No.,Yes);O1;E(No.,Yes);' + Reads('P', 1, 7) + 'P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: the host fills the rows and sets Seq descending before the part opens; the part's OnOpenPage runs Get(1).
    // CLAIM: BC opens on row 1 with K;S(No.,Yes);O1;E(No.,Yes);P1;..P7;P1; -- Close reads nothing
    [Test]
    procedure OpenEdit_HostSeqDesc_RowsBefore_GetFirstRow()
    var
        Host: TestPage "LT PX Reset Host";
        Row: Text;
    begin
        Initialize(7, 0, 0);
        ResetWalker.Setup(true, 3, false);
        Host.OpenEdit();
        Host.Close();
        ResetWalker.Take();
        Host.OpenEdit();
        if TryRowReset(Host, Row) then
            Observer.Observe('open', Row + '|' + OpenLog(ResetWalker.Take()))
        else begin
            Observer.ObserveError('open error');
            Observer.Observe('open', OpenLog(ResetWalker.Take()));
        end;
        Host.Close();
        Observer.Observe('close', ResetWalker.Take());
        Cleanup();
        Observer.Expect('open', '1|K;S(No.,Yes);O1;E(No.,Yes);' + Reads('P', 1, 7) + 'P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: the host fills the rows and sets Seq descending before the part opens; the part's OnOpenPage runs
    //   SetCurrentKey(Seq).
    // CLAIM: BC opens on row 1 with K;S(No.,Yes);O0;E(Seq,Yes);P1;..P7;P1; -- Close reads nothing
    [Test]
    procedure OpenEdit_HostSeqDesc_RowsBefore_SetCurrentKeySeq()
    var
        Host: TestPage "LT PX Reset Host";
        Row: Text;
    begin
        Initialize(7, 0, 0);
        ResetWalker.Setup(true, 4, false);
        Host.OpenEdit();
        Host.Close();
        ResetWalker.Take();
        Host.OpenEdit();
        if TryRowReset(Host, Row) then
            Observer.Observe('open', Row + '|' + OpenLog(ResetWalker.Take()))
        else begin
            Observer.ObserveError('open error');
            Observer.Observe('open', OpenLog(ResetWalker.Take()));
        end;
        Host.Close();
        Observer.Observe('close', ResetWalker.Take());
        Cleanup();
        Observer.Expect('open', '1|K;S(No.,Yes);O0;E(Seq,Yes);' + Reads('P', 1, 7) + 'P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: the host fills the rows and sets Seq descending before the part opens; the part's OnOpenPage runs
    //   SetCurrentKey("No.").
    // CLAIM: BC opens on row 1 with K;S(No.,Yes);O0;E(No.,Yes);P1;..P7;P1; -- Close reads nothing
    [Test]
    procedure OpenEdit_HostSeqDesc_RowsBefore_SetCurrentKeyNo()
    var
        Host: TestPage "LT PX Reset Host";
        Row: Text;
    begin
        Initialize(7, 0, 0);
        ResetWalker.Setup(true, 5, false);
        Host.OpenEdit();
        Host.Close();
        ResetWalker.Take();
        Host.OpenEdit();
        if TryRowReset(Host, Row) then
            Observer.Observe('open', Row + '|' + OpenLog(ResetWalker.Take()))
        else begin
            Observer.ObserveError('open error');
            Observer.Observe('open', OpenLog(ResetWalker.Take()));
        end;
        Host.Close();
        Observer.Observe('close', ResetWalker.Take());
        Cleanup();
        Observer.Expect('open', '1|K;S(No.,Yes);O0;E(No.,Yes);' + Reads('P', 1, 7) + 'P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: the host fills the rows and sets Seq descending before the part opens; the part's OnOpenPage runs SetRange("No.",
    //   2, 6).
    // CLAIM: BC opens on row 2 with K;S(No.,Yes);O0;E(No.,Yes);P2;..P6;P2; -- Close reads nothing
    [Test]
    procedure OpenEdit_HostSeqDesc_RowsBefore_SetRange()
    var
        Host: TestPage "LT PX Reset Host";
        Row: Text;
    begin
        Initialize(7, 0, 0);
        ResetWalker.Setup(true, 6, false);
        Host.OpenEdit();
        Host.Close();
        ResetWalker.Take();
        Host.OpenEdit();
        if TryRowReset(Host, Row) then
            Observer.Observe('open', Row + '|' + OpenLog(ResetWalker.Take()))
        else begin
            Observer.ObserveError('open error');
            Observer.Observe('open', OpenLog(ResetWalker.Take()));
        end;
        Host.Close();
        Observer.Observe('close', ResetWalker.Take());
        Cleanup();
        Observer.Expect('open', '2|K;S(No.,Yes);O0;E(No.,Yes);' + Reads('P', 2, 6) + 'P2;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: control of the SetRange cell with no order set by the host.
    // CLAIM: BC opens on row 2 with S(No.,Yes);O0;E(No.,Yes);P2;..P6;P2; -- Close reads nothing
    [Test]
    procedure OpenEdit_NoHostOrder_RowsBefore_SetRange()
    var
        Host: TestPage "LT PX Reset Host";
        Row: Text;
    begin
        Initialize(7, 0, 0);
        ResetWalker.Setup(false, 6, false);
        Host.OpenEdit();
        Host.Close();
        ResetWalker.Take();
        Host.OpenEdit();
        if TryRowReset(Host, Row) then
            Observer.Observe('open', Row + '|' + OpenLog(ResetWalker.Take()))
        else begin
            Observer.ObserveError('open error');
            Observer.Observe('open', OpenLog(ResetWalker.Take()));
        end;
        Host.Close();
        Observer.Observe('close', ResetWalker.Take());
        Cleanup();
        Observer.Expect('open', '2|S(No.,Yes);O0;E(No.,Yes);' + Reads('P', 2, 6) + 'P2;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: the host sets Seq descending; the part's OnOpenPage fills the rows, then runs Get(1).
    // CLAIM: BC opens on row 1 with K;S(No.,Yes);O1;E(No.,Yes);P1;..P7;P1; -- Close reads nothing
    [Test]
    procedure OpenEdit_HostSeqDesc_RowsInPart_GetFirstRow()
    var
        Host: TestPage "LT PX Reset Host";
        Row: Text;
    begin
        Initialize(7, 0, 0);
        ResetWalker.Setup(true, 3, true);
        Host.OpenEdit();
        Host.Close();
        ResetWalker.Take();
        Host.OpenEdit();
        if TryRowReset(Host, Row) then
            Observer.Observe('open', Row + '|' + OpenLog(ResetWalker.Take()))
        else begin
            Observer.ObserveError('open error');
            Observer.Observe('open', OpenLog(ResetWalker.Take()));
        end;
        Host.Close();
        Observer.Observe('close', ResetWalker.Take());
        Cleanup();
        Observer.Expect('open', '1|K;S(No.,Yes);O1;E(No.,Yes);' + Reads('P', 1, 7) + 'P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: the host sets Seq descending; the part's OnOpenPage fills the rows, then runs SetCurrentKey(Seq).
    // CLAIM: BC opens on row 7 with K;S(No.,Yes);O7;E(Seq,Yes);P7;P7;..P1; -- Close reads P7;
    [Test]
    procedure OpenEdit_HostSeqDesc_RowsInPart_SetCurrentKeySeq()
    var
        Host: TestPage "LT PX Reset Host";
        Row: Text;
    begin
        Initialize(7, 0, 0);
        ResetWalker.Setup(true, 4, true);
        Host.OpenEdit();
        Host.Close();
        ResetWalker.Take();
        Host.OpenEdit();
        if TryRowReset(Host, Row) then
            Observer.Observe('open', Row + '|' + OpenLog(ResetWalker.Take()))
        else begin
            Observer.ObserveError('open error');
            Observer.Observe('open', OpenLog(ResetWalker.Take()));
        end;
        Host.Close();
        Observer.Observe('close', ResetWalker.Take());
        Cleanup();
        Observer.Expect('open', '7|K;S(No.,Yes);O7;E(Seq,Yes);P7;' + Reads('P', 7, 1));
        Observer.Expect('close', 'P7;');
        Observer.Verify();
    end;

    // Cell: the host sets Seq descending; the part's OnOpenPage fills the rows, then runs SetRange("No.", 2, 6).
    // CLAIM: BC opens on row 6 with K;S(No.,Yes);O7;E(No.,Yes);P6;..P2; -- Close reads P6;
    [Test]
    procedure OpenEdit_HostSeqDesc_RowsInPart_SetRange()
    var
        Host: TestPage "LT PX Reset Host";
        Row: Text;
    begin
        Initialize(7, 0, 0);
        ResetWalker.Setup(true, 6, true);
        Host.OpenEdit();
        Host.Close();
        ResetWalker.Take();
        Host.OpenEdit();
        if TryRowReset(Host, Row) then
            Observer.Observe('open', Row + '|' + OpenLog(ResetWalker.Take()))
        else begin
            Observer.ObserveError('open error');
            Observer.Observe('open', OpenLog(ResetWalker.Take()));
        end;
        Host.Close();
        Observer.Observe('close', ResetWalker.Take());
        Cleanup();
        Observer.Expect('open', '6|K;S(No.,Yes);O7;E(No.,Yes);' + Reads('P', 6, 2));
        Observer.Expect('close', 'P6;');
        Observer.Verify();
    end;

    // Cell: control with no order set by the host; the host fills the rows; the part's OnOpenPage runs FindFirst.
    // CLAIM: BC opens on row 1 with S(No.,Yes);O1;E(No.,Yes);P1;..P7;P1; -- Close reads nothing
    [Test]
    procedure OpenEdit_NoHostOrder_RowsBefore_FindFirst()
    var
        Host: TestPage "LT PX Reset Host";
        Row: Text;
    begin
        Initialize(7, 0, 0);
        ResetWalker.Setup(false, 1, false);
        Host.OpenEdit();
        Host.Close();
        ResetWalker.Take();
        Host.OpenEdit();
        if TryRowReset(Host, Row) then
            Observer.Observe('open', Row + '|' + OpenLog(ResetWalker.Take()))
        else begin
            Observer.ObserveError('open error');
            Observer.Observe('open', OpenLog(ResetWalker.Take()));
        end;
        Host.Close();
        Observer.Observe('close', ResetWalker.Take());
        Cleanup();
        Observer.Expect('open', '1|S(No.,Yes);O1;E(No.,Yes);' + Reads('P', 1, 7) + 'P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: control with no order set by the host; the host fills the rows; the part's OnOpenPage runs Find('-').
    // CLAIM: BC opens on row 1 with S(No.,Yes);O1;E(No.,Yes);P1;..P7;P1; -- Close reads nothing
    [Test]
    procedure OpenEdit_NoHostOrder_RowsBefore_FindMinus()
    var
        Host: TestPage "LT PX Reset Host";
        Row: Text;
    begin
        Initialize(7, 0, 0);
        ResetWalker.Setup(false, 2, false);
        Host.OpenEdit();
        Host.Close();
        ResetWalker.Take();
        Host.OpenEdit();
        if TryRowReset(Host, Row) then
            Observer.Observe('open', Row + '|' + OpenLog(ResetWalker.Take()))
        else begin
            Observer.ObserveError('open error');
            Observer.Observe('open', OpenLog(ResetWalker.Take()));
        end;
        Host.Close();
        Observer.Observe('close', ResetWalker.Take());
        Cleanup();
        Observer.Expect('open', '1|S(No.,Yes);O1;E(No.,Yes);' + Reads('P', 1, 7) + 'P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: control with no order set by the host; the host fills the rows; the part's OnOpenPage runs Get(1).
    // CLAIM: BC opens on row 1 with S(No.,Yes);O1;E(No.,Yes);P1;..P7;P1; -- Close reads nothing
    [Test]
    procedure OpenEdit_NoHostOrder_RowsBefore_GetFirstRow()
    var
        Host: TestPage "LT PX Reset Host";
        Row: Text;
    begin
        Initialize(7, 0, 0);
        ResetWalker.Setup(false, 3, false);
        Host.OpenEdit();
        Host.Close();
        ResetWalker.Take();
        Host.OpenEdit();
        if TryRowReset(Host, Row) then
            Observer.Observe('open', Row + '|' + OpenLog(ResetWalker.Take()))
        else begin
            Observer.ObserveError('open error');
            Observer.Observe('open', OpenLog(ResetWalker.Take()));
        end;
        Host.Close();
        Observer.Observe('close', ResetWalker.Take());
        Cleanup();
        Observer.Expect('open', '1|S(No.,Yes);O1;E(No.,Yes);' + Reads('P', 1, 7) + 'P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: control with no order set by the host; the host fills the rows; the part's OnOpenPage runs SetCurrentKey(Seq).
    // CLAIM: BC opens on row 1 with S(No.,Yes);O0;E(Seq,Yes);P1;..P7;P1; -- Close reads nothing
    [Test]
    procedure OpenEdit_NoHostOrder_RowsBefore_SetCurrentKeySeq()
    var
        Host: TestPage "LT PX Reset Host";
        Row: Text;
    begin
        Initialize(7, 0, 0);
        ResetWalker.Setup(false, 4, false);
        Host.OpenEdit();
        Host.Close();
        ResetWalker.Take();
        Host.OpenEdit();
        if TryRowReset(Host, Row) then
            Observer.Observe('open', Row + '|' + OpenLog(ResetWalker.Take()))
        else begin
            Observer.ObserveError('open error');
            Observer.Observe('open', OpenLog(ResetWalker.Take()));
        end;
        Host.Close();
        Observer.Observe('close', ResetWalker.Take());
        Cleanup();
        Observer.Expect('open', '1|S(No.,Yes);O0;E(Seq,Yes);' + Reads('P', 1, 7) + 'P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: control with no order set by the host; the host fills the rows; the part's OnOpenPage runs SetCurrentKey("No.").
    // CLAIM: BC opens on row 1 with S(No.,Yes);O0;E(No.,Yes);P1;..P7;P1; -- Close reads nothing
    [Test]
    procedure OpenEdit_NoHostOrder_RowsBefore_SetCurrentKeyNo()
    var
        Host: TestPage "LT PX Reset Host";
        Row: Text;
    begin
        Initialize(7, 0, 0);
        ResetWalker.Setup(false, 5, false);
        Host.OpenEdit();
        Host.Close();
        ResetWalker.Take();
        Host.OpenEdit();
        if TryRowReset(Host, Row) then
            Observer.Observe('open', Row + '|' + OpenLog(ResetWalker.Take()))
        else begin
            Observer.ObserveError('open error');
            Observer.Observe('open', OpenLog(ResetWalker.Take()));
        end;
        Host.Close();
        Observer.Observe('close', ResetWalker.Take());
        Cleanup();
        Observer.Expect('open', '1|S(No.,Yes);O0;E(No.,Yes);' + Reads('P', 1, 7) + 'P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell: the host sets Seq descending; the part's OnOpenPage fills the rows, then runs SetCurrentKey("No.").
    // CLAIM: BC opens on row 7 with K;S(No.,Yes);O7;E(No.,Yes);P7;..P1; -- Close reads P7;
    [Test]
    procedure OpenEdit_HostSeqDesc_RowsInPart_SetCurrentKeyNo()
    var
        Host: TestPage "LT PX Reset Host";
        Row: Text;
    begin
        Initialize(7, 0, 0);
        ResetWalker.Setup(true, 5, true);
        Host.OpenEdit();
        Host.Close();
        ResetWalker.Take();
        Host.OpenEdit();
        if TryRowReset(Host, Row) then
            Observer.Observe('open', Row + '|' + OpenLog(ResetWalker.Take()))
        else begin
            Observer.ObserveError('open error');
            Observer.Observe('open', OpenLog(ResetWalker.Take()));
        end;
        Host.Close();
        Observer.Observe('close', ResetWalker.Take());
        Cleanup();
        Observer.Expect('open', '7|K;S(No.,Yes);O7;E(No.,Yes);' + Reads('P', 7, 1));
        Observer.Expect('close', 'P7;');
        Observer.Verify();
    end;

    // The log of the second open without a repeated leading O<n>;. On BC 29.0.54011.55816 the part's OnOpenPage is sometimes
    // logged twice at the second open of a warm open (O2;O2; where other tries of the same cell give O2;): cell
    // OpenEdit_N10R2_PartAction_LogsB gave it in job 154386814834 and passed in jobs 151370854271 and 152339785664; cell
    // OpenEdit_N60R58_PartField_ValidatedWrite gave it in job 152313134531 and passed in job 151370854271. BC gives that
    // count two ways, so the cells assert the log with one O<n>; and everything after it in full.
    local procedure OpenLog(Log: Text): Text
    var
        Pos: Integer;
    begin
        if not Log.StartsWith('O') then
            exit(Log);
        Pos := Log.IndexOf(';');
        if (Pos = 0) or (Pos >= StrLen(Log)) then
            exit(Log);
        if Log.Substring(Pos + 1).StartsWith(Log.Substring(1, Pos)) then
            exit(Log.Substring(Pos + 1));
        exit(Log);
    end;

    // The log of reads of the rows FromNo to ToNo, in that order (P<n>; for each).
    local procedure Reads(Prefix: Text; FromNo: Integer; ToNo: Integer) Log: Text
    var
        No: Integer;
    begin
        if FromNo <= ToNo then
            for No := FromNo to ToNo do
                Log += Prefix + Format(No) + ';'
        else
            for No := FromNo downto ToNo do
                Log += Prefix + Format(No) + ';';
    end;
}
