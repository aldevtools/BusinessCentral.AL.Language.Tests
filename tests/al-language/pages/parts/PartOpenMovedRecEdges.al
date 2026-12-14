// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onopenpage-page-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 57520 and 57521, codeunits 57554 (walker) and 57555 (tests), pages 57520 to 57523
// local object: what a ListPart reads and logs when its OnOpenPage leaves Rec on a row whose open window reaches neither the first
//   nor the last row, after its First and Last, and what a part opens on when its OnOpenPage finds a row without a Get after the
//   host set its order.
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
// Result: observe round, not yet measured (the tests end with Observer.Finish(); the next commit turns the values BC produced
//   into assertions).
// Not measured: a CardPart, a part with a link or a stored source, other row counts or targets, a sort order other than Seq
//   descending set by the host, other host types, OpenView, the host's code setting the primary key descending, a page or table
//   extension, a find with a filter on Rec.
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

codeunit 57555 "LT PX Edge Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";
        Walker: Codeunit "LT PX Walker";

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
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveMove(Host, 'first', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Finish();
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
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveMove(Host, 'last', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Finish();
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
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveMove(Host, 'first', 1);
        ObserveMove(Host, 'last', 2);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Finish();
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
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        ObserveMove(Host, 'last', 2);
        ObserveMove(Host, 'first', 1);
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Finish();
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
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Finish();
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
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Finish();
    end;
}
