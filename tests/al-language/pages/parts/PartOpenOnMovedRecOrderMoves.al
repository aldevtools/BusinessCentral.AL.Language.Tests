// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onopenpage-page-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 76810 and 76811, codeunits 76811 (walker) and 76812 (tests), pages 76810 to
//   76823
// local object: where a part opens, how it moves and what its host's close reads when the part's Rec stands on a row other than
//   the first of its view in a sort order other than the primary key ascending.
// Probe (al-runner issue 10534, review of runner PR 10543, round 4, HIGH 3 and 4): PartOpenOnMovedRecCloses.al measured a part
//   whose OnOpenPage sets a second key ascending or descending, the primary key descending or MarkedOnly, then gets row 5 of
//   rows 1 to 7, and its host's close with no call between. This file measures, with the host asking nothing:
//   - the same orders on a part that also declares OnAfterGetCurrRecord (logged C<n>);
//   - the second key descending set by the part's SourceTableView instead of its OnOpenPage, on a ListPart and a CardPart;
//   - the second key descending set by the host's OnOpenPage through a procedure of the part (logged K), not by the part;
//   - the part's First, Last, Next and Previous in each of those orders, each followed by the host's close.
//   The host is a ListPlus page over row A. Log: O<n> where the part's OnOpenPage left Rec, P<n> for each OnAfterGetRecord of
//   the part, C<n> for each OnAfterGetCurrRecord. Each test opens the host once and closes it (a warm open), then observes the
//   part's row and the log of the second open, the result and log of the move, and the log of Close.
// Result: asserted. BC 27.5, 28.5 and 29.0 gave the same values (observe round, run 48825272793). In every order the part
//   opens on row 5, where its OnOpenPage left Rec:
//   - with OnAfterGetCurrRecord a ListPart reads as without it, then row 5 again before the trigger: three times in a second
//     key (`...;P1;P5;P5;P5;C5;`), twice in the primary key descending and on marked rows; a CardPart reads row 5 once more
//     in a second key only, then runs the trigger (`O5;P5;P5;C5;`, marked rows `O5;P5;C5;`); the close reads nothing;
//   - the second key descending set by the part's SourceTableView reads as the same order set by its OnOpenPage
//     (`5|O5;P5;P5;P4;...;P1;P5;P6;P7;`, close `P5;`);
//   - the second key descending set by the host's code before the part opened is dropped: the part reads in the primary key
//     ascending (`5|K;O5;P5;P6;P7;P5;P4;P3;P2;P1;`, close `P5;`);
//   - the part's First, Last, Next and Previous move as in a list in each order. On a ListPart they read nothing and the
//     close reads the row the part stands on, except after First (close empty); on a CardPart they read the row they land
//     on, Last answers No and stays on row 5, and the close reads nothing.
// BC versions: 27-29

// Rows numbered by No. with a second key on Seq (Seq = No.).
table 76810 "LT OPM Seq Row"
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
table 76811 "LT OPM Host Row"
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

// The log (Add, Take) and the setup a test sets for its part: Rows (N), Target (K), Order (0 none, 1 Seq ascending, 2 Seq
// descending, 3 MarkedOnly on rows 2, 4, 5 and 6, 4 the primary key descending) and whether the part's OnOpenPage sets it.
codeunit 76811 "LT OPM Walker"
{
    SingleInstance = true;

    var
        Entries: Text;
        RowCount: Integer;
        TargetNo: Integer;
        OrderKind: Integer;
        OrderInOpen: Boolean;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;

    procedure Setup(NewRows: Integer; NewTarget: Integer; NewOrder: Integer; NewOrderInOpen: Boolean)
    begin
        RowCount := NewRows;
        TargetNo := NewTarget;
        OrderKind := NewOrder;
        OrderInOpen := NewOrderInOpen;
    end;

    // Sets the walker's key and order on Row (not its marks).
    procedure ApplyOrder(var Row: Record "LT OPM Seq Row")
    begin
        case OrderKind of
            1:
                Row.SetCurrentKey(Seq);
            2:
                begin
                    Row.SetCurrentKey(Seq);
                    Row.Ascending(false);
                end;
            4:
                Row.Ascending(false);
        end;
    end;

    // Sets the order on Rec when the part's OnOpenPage sets it, fills rows 1 to Rows, marks them for MarkedOnly, and gets
    // row Target.
    procedure Fill(var Row: Record "LT OPM Seq Row")
    var
        No: Integer;
    begin
        if OrderInOpen then
            ApplyOrder(Row);
        for No := 1 to RowCount do begin
            Row.Init();
            Row."No." := No;
            Row.Seq := No;
            Row.Insert();
            if (OrderKind = 3) and (No in [2, 4, 5, 6]) then
                Row.Mark(true);
        end;
        if OrderKind = 3 then
            Row.MarkedOnly(true);
        Row.Get(TargetNo);
        Add('O' + Format(Row."No."));
    end;
}

// A ListPart whose OnOpenPage sets the walker's order, fills rows 1 to Rows and gets row Target.
page 76810 "LT OPM List Part"
{
    PageType = ListPart;
    SourceTable = "LT OPM Seq Row";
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
                field("No."; Rec."No.") { ApplicationArea = All; }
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
        Walker: Codeunit "LT OPM Walker";
}

// Part 76810 as a CardPart.
page 76811 "LT OPM Card Part"
{
    PageType = CardPart;
    SourceTable = "LT OPM Seq Row";
    SourceTableTemporary = true;
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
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
        Walker: Codeunit "LT OPM Walker";
}

// Part 76810 with OnAfterGetCurrRecord.
page 76812 "LT OPM Curr List Part"
{
    PageType = ListPart;
    SourceTable = "LT OPM Seq Row";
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
                field("No."; Rec."No.") { ApplicationArea = All; }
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

    trigger OnAfterGetCurrRecord()
    begin
        Walker.Add('C' + Format(Rec."No."));
    end;

    var
        Walker: Codeunit "LT OPM Walker";
}

// Part 76811 with OnAfterGetCurrRecord.
page 76813 "LT OPM Curr Card Part"
{
    PageType = CardPart;
    SourceTable = "LT OPM Seq Row";
    SourceTableTemporary = true;
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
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

    trigger OnAfterGetCurrRecord()
    begin
        Walker.Add('C' + Format(Rec."No."));
    end;

    var
        Walker: Codeunit "LT OPM Walker";
}

// A ListPart whose SourceTableView sorts by Seq descending; its OnOpenPage sets no order.
page 76814 "LT OPM View List Part"
{
    PageType = ListPart;
    SourceTable = "LT OPM Seq Row";
    SourceTableTemporary = true;
    SourceTableView = sorting(Seq) order(descending);
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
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
        Walker: Codeunit "LT OPM Walker";
}

// Part 76814 as a CardPart.
page 76815 "LT OPM View Card Part"
{
    PageType = CardPart;
    SourceTable = "LT OPM Seq Row";
    SourceTableTemporary = true;
    SourceTableView = sorting(Seq) order(descending);
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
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
        Walker: Codeunit "LT OPM Walker";
}

// A ListPart whose OnOpenPage sets no order; the host's code sets it through SetOrder.
page 76816 "LT OPM Code List Part"
{
    PageType = ListPart;
    SourceTable = "LT OPM Seq Row";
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
                field("No."; Rec."No.") { ApplicationArea = All; }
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
        Walker: Codeunit "LT OPM Walker";

    // The host's code sets the walker's order on the part's Rec.
    procedure SetOrder()
    begin
        Walker.Add('K');
        Walker.ApplyOrder(Rec);
    end;
}

// A ListPlus host of part 76810.
page 76817 "LT OPM List Host"
{
    PageType = ListPlus;
    SourceTable = "LT OPM Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT OPM List Part") { ApplicationArea = All; }
        }
    }
}

// A ListPlus host of part 76811.
page 76818 "LT OPM Card Host"
{
    PageType = ListPlus;
    SourceTable = "LT OPM Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT OPM Card Part") { ApplicationArea = All; }
        }
    }
}

// A ListPlus host of part 76812.
page 76819 "LT OPM Curr List Host"
{
    PageType = ListPlus;
    SourceTable = "LT OPM Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT OPM Curr List Part") { ApplicationArea = All; }
        }
    }
}

// A ListPlus host of part 76813.
page 76820 "LT OPM Curr Card Host"
{
    PageType = ListPlus;
    SourceTable = "LT OPM Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT OPM Curr Card Part") { ApplicationArea = All; }
        }
    }
}

// A ListPlus host of part 76814.
page 76821 "LT OPM View List Host"
{
    PageType = ListPlus;
    SourceTable = "LT OPM Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT OPM View List Part") { ApplicationArea = All; }
        }
    }
}

// A ListPlus host of part 76815.
page 76822 "LT OPM View Card Host"
{
    PageType = ListPlus;
    SourceTable = "LT OPM Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT OPM View Card Part") { ApplicationArea = All; }
        }
    }
}

// A ListPlus host of part 76816 whose OnOpenPage asks the part to set the walker's order.
page 76823 "LT OPM Code List Host"
{
    PageType = ListPlus;
    SourceTable = "LT OPM Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT OPM Code List Part") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        CurrPage.Lines.Page.SetOrder();
    end;
}

codeunit 76812 "LT OPM Order Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";

    // The log of OnAfterGetRecord (P<n>) from row FromNo to row ToNo, either way.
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

    // Host row A; the part's setup; an empty log.
    local procedure Initialize(OrderKind: Integer; OrderInOpen: Boolean)
    var
        HostRow: Record "LT OPM Host Row";
        Walker: Codeunit "LT OPM Walker";
    begin
        HostRow.DeleteAll();
        HostRow.Code := 'A';
        HostRow.Insert();
        Walker.Setup(7, 5, OrderKind, OrderInOpen);
        Walker.Take();
    end;

    // No host row stays for other files.
    local procedure Cleanup()
    var
        HostRow: Record "LT OPM Host Row";
    begin
        HostRow.DeleteAll();
    end;

    // A ListPart with OnAfterGetCurrRecord over Seq ascending, row 5 of rows 1 to 7.
    [Test]
    procedure OpenEdit_CurrListPart_SecondKeyAsc_GetRow5()
    var
        Walker: Codeunit "LT OPM Walker";
        Host: TestPage "LT OPM Curr List Host";
    begin
        Initialize(1, true);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;P5;P5;P6;P7;' + Reads('P', 5, 1) + 'P5;P5;P5;C5;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A ListPart with OnAfterGetCurrRecord over Seq descending, row 5 of rows 1 to 7.
    [Test]
    procedure OpenEdit_CurrListPart_SecondKeyDesc_GetRow5()
    var
        Walker: Codeunit "LT OPM Walker";
        Host: TestPage "LT OPM Curr List Host";
    begin
        Initialize(2, true);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;P5;' + Reads('P', 5, 1) + 'P5;P6;P7;P5;P5;P5;C5;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A ListPart with OnAfterGetCurrRecord over MarkedOnly on rows 2, 4, 5 and 6, row 5 of rows 1 to 7.
    [Test]
    procedure OpenEdit_CurrListPart_MarkedOnly_GetRow5()
    var
        Walker: Codeunit "LT OPM Walker";
        Host: TestPage "LT OPM Curr List Host";
    begin
        Initialize(3, true);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;P5;P6;P5;P4;P2;P5;P5;C5;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A ListPart with OnAfterGetCurrRecord over the primary key descending, row 5 of rows 1 to 7.
    [Test]
    procedure OpenEdit_CurrListPart_PrimaryKeyDesc_GetRow5()
    var
        Walker: Codeunit "LT OPM Walker";
        Host: TestPage "LT OPM Curr List Host";
    begin
        Initialize(4, true);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;' + Reads('P', 5, 1) + 'P5;P6;P7;P5;P5;C5;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A CardPart with OnAfterGetCurrRecord over Seq ascending, row 5 of rows 1 to 7.
    [Test]
    procedure OpenEdit_CurrCardPart_SecondKeyAsc_GetRow5()
    var
        Walker: Codeunit "LT OPM Walker";
        Host: TestPage "LT OPM Curr Card Host";
    begin
        Initialize(1, true);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;P5;P5;C5;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A CardPart with OnAfterGetCurrRecord over Seq descending, row 5 of rows 1 to 7.
    [Test]
    procedure OpenEdit_CurrCardPart_SecondKeyDesc_GetRow5()
    var
        Walker: Codeunit "LT OPM Walker";
        Host: TestPage "LT OPM Curr Card Host";
    begin
        Initialize(2, true);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;P5;P5;C5;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A CardPart with OnAfterGetCurrRecord over MarkedOnly on rows 2, 4, 5 and 6, row 5 of rows 1 to 7.
    [Test]
    procedure OpenEdit_CurrCardPart_MarkedOnly_GetRow5()
    var
        Walker: Codeunit "LT OPM Walker";
        Host: TestPage "LT OPM Curr Card Host";
    begin
        Initialize(3, true);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;P5;C5;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A ListPart sorted by its SourceTableView (Seq descending), row 5 of rows 1 to 7.
    [Test]
    procedure OpenEdit_ViewListPart_SecondKeyDesc_GetRow5()
    var
        Walker: Codeunit "LT OPM Walker";
        Host: TestPage "LT OPM View List Host";
    begin
        Initialize(0, false);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;P5;' + Reads('P', 5, 1) + 'P5;P6;P7;');
        Observer.Expect('close', 'P5;');
        Observer.Verify();
    end;

    // A CardPart sorted by its SourceTableView (Seq descending), row 5 of rows 1 to 7.
    [Test]
    procedure OpenEdit_ViewCardPart_SecondKeyDesc_GetRow5()
    var
        Walker: Codeunit "LT OPM Walker";
        Host: TestPage "LT OPM View Card Host";
    begin
        Initialize(0, false);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;P5;P5;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A ListPart sorted by the host's code (Seq descending), row 5 of rows 1 to 7.
    [Test]
    procedure OpenEdit_CodeListPart_SecondKeyDesc_GetRow5()
    var
        Walker: Codeunit "LT OPM Walker";
        Host: TestPage "LT OPM Code List Host";
    begin
        Initialize(2, false);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|K;O5;P5;P6;P7;' + Reads('P', 5, 1));
        Observer.Expect('close', 'P5;');
        Observer.Verify();
    end;

    // A ListPart over Seq ascending, row 5 of rows 1 to 7: the part's First, then Close.
    [Test]
    procedure OpenEdit_ListPart_SecondKeyAsc_PartFirst_ThenClose()
    var
        Walker: Codeunit "LT OPM Walker";
        Host: TestPage "LT OPM List Host";
        Result: Text;
    begin
        Initialize(1, true);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        if TryFirstListHost(Host, Result) then
            Observer.Observe('first', Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError('first error');
            Observer.Observe('first', Walker.Take());
        end;
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;P5;P5;P6;P7;' + Reads('P', 5, 1));
        Observer.Expect('first', 'Yes|1|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A ListPart over Seq ascending, row 5 of rows 1 to 7: the part's Last, then Close.
    [Test]
    procedure OpenEdit_ListPart_SecondKeyAsc_PartLast_ThenClose()
    var
        Walker: Codeunit "LT OPM Walker";
        Host: TestPage "LT OPM List Host";
        Result: Text;
    begin
        Initialize(1, true);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        if TryLastListHost(Host, Result) then
            Observer.Observe('last', Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError('last error');
            Observer.Observe('last', Walker.Take());
        end;
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;P5;P5;P6;P7;' + Reads('P', 5, 1));
        Observer.Expect('last', 'Yes|7|');
        Observer.Expect('close', 'P7;');
        Observer.Verify();
    end;

    // A ListPart over Seq ascending, row 5 of rows 1 to 7: the part's Next, then Close.
    [Test]
    procedure OpenEdit_ListPart_SecondKeyAsc_PartNext_ThenClose()
    var
        Walker: Codeunit "LT OPM Walker";
        Host: TestPage "LT OPM List Host";
        Result: Text;
    begin
        Initialize(1, true);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        if TryNextListHost(Host, Result) then
            Observer.Observe('next', Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError('next error');
            Observer.Observe('next', Walker.Take());
        end;
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;P5;P5;P6;P7;' + Reads('P', 5, 1));
        Observer.Expect('next', 'Yes|6|');
        Observer.Expect('close', 'P6;');
        Observer.Verify();
    end;

    // A ListPart over Seq ascending, row 5 of rows 1 to 7: the part's Previous, then Close.
    [Test]
    procedure OpenEdit_ListPart_SecondKeyAsc_PartPrevious_ThenClose()
    var
        Walker: Codeunit "LT OPM Walker";
        Host: TestPage "LT OPM List Host";
        Result: Text;
    begin
        Initialize(1, true);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        if TryPreviousListHost(Host, Result) then
            Observer.Observe('previous', Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError('previous error');
            Observer.Observe('previous', Walker.Take());
        end;
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;P5;P5;P6;P7;' + Reads('P', 5, 1));
        Observer.Expect('previous', 'Yes|4|');
        Observer.Expect('close', 'P4;');
        Observer.Verify();
    end;

    // A ListPart over Seq descending, row 5 of rows 1 to 7: the part's First, then Close.
    [Test]
    procedure OpenEdit_ListPart_SecondKeyDesc_PartFirst_ThenClose()
    var
        Walker: Codeunit "LT OPM Walker";
        Host: TestPage "LT OPM List Host";
        Result: Text;
    begin
        Initialize(2, true);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        if TryFirstListHost(Host, Result) then
            Observer.Observe('first', Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError('first error');
            Observer.Observe('first', Walker.Take());
        end;
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;P5;' + Reads('P', 5, 1) + 'P5;P6;P7;');
        Observer.Expect('first', 'Yes|7|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A ListPart over Seq descending, row 5 of rows 1 to 7: the part's Last, then Close.
    [Test]
    procedure OpenEdit_ListPart_SecondKeyDesc_PartLast_ThenClose()
    var
        Walker: Codeunit "LT OPM Walker";
        Host: TestPage "LT OPM List Host";
        Result: Text;
    begin
        Initialize(2, true);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        if TryLastListHost(Host, Result) then
            Observer.Observe('last', Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError('last error');
            Observer.Observe('last', Walker.Take());
        end;
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;P5;' + Reads('P', 5, 1) + 'P5;P6;P7;');
        Observer.Expect('last', 'Yes|1|');
        Observer.Expect('close', 'P1;');
        Observer.Verify();
    end;

    // A ListPart over Seq descending, row 5 of rows 1 to 7: the part's Next, then Close.
    [Test]
    procedure OpenEdit_ListPart_SecondKeyDesc_PartNext_ThenClose()
    var
        Walker: Codeunit "LT OPM Walker";
        Host: TestPage "LT OPM List Host";
        Result: Text;
    begin
        Initialize(2, true);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        if TryNextListHost(Host, Result) then
            Observer.Observe('next', Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError('next error');
            Observer.Observe('next', Walker.Take());
        end;
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;P5;' + Reads('P', 5, 1) + 'P5;P6;P7;');
        Observer.Expect('next', 'Yes|4|');
        Observer.Expect('close', 'P4;');
        Observer.Verify();
    end;

    // A ListPart over Seq descending, row 5 of rows 1 to 7: the part's Previous, then Close.
    [Test]
    procedure OpenEdit_ListPart_SecondKeyDesc_PartPrevious_ThenClose()
    var
        Walker: Codeunit "LT OPM Walker";
        Host: TestPage "LT OPM List Host";
        Result: Text;
    begin
        Initialize(2, true);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        if TryPreviousListHost(Host, Result) then
            Observer.Observe('previous', Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError('previous error');
            Observer.Observe('previous', Walker.Take());
        end;
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;P5;' + Reads('P', 5, 1) + 'P5;P6;P7;');
        Observer.Expect('previous', 'Yes|6|');
        Observer.Expect('close', 'P6;');
        Observer.Verify();
    end;

    // A ListPart over MarkedOnly on rows 2, 4, 5 and 6, row 5 of rows 1 to 7: the part's First, then Close.
    [Test]
    procedure OpenEdit_ListPart_MarkedOnly_PartFirst_ThenClose()
    var
        Walker: Codeunit "LT OPM Walker";
        Host: TestPage "LT OPM List Host";
        Result: Text;
    begin
        Initialize(3, true);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        if TryFirstListHost(Host, Result) then
            Observer.Observe('first', Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError('first error');
            Observer.Observe('first', Walker.Take());
        end;
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;P5;P6;P5;P4;P2;');
        Observer.Expect('first', 'Yes|2|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A ListPart over MarkedOnly on rows 2, 4, 5 and 6, row 5 of rows 1 to 7: the part's Last, then Close.
    [Test]
    procedure OpenEdit_ListPart_MarkedOnly_PartLast_ThenClose()
    var
        Walker: Codeunit "LT OPM Walker";
        Host: TestPage "LT OPM List Host";
        Result: Text;
    begin
        Initialize(3, true);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        if TryLastListHost(Host, Result) then
            Observer.Observe('last', Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError('last error');
            Observer.Observe('last', Walker.Take());
        end;
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;P5;P6;P5;P4;P2;');
        Observer.Expect('last', 'Yes|6|');
        Observer.Expect('close', 'P6;');
        Observer.Verify();
    end;

    // A ListPart over MarkedOnly on rows 2, 4, 5 and 6, row 5 of rows 1 to 7: the part's Next, then Close.
    [Test]
    procedure OpenEdit_ListPart_MarkedOnly_PartNext_ThenClose()
    var
        Walker: Codeunit "LT OPM Walker";
        Host: TestPage "LT OPM List Host";
        Result: Text;
    begin
        Initialize(3, true);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        if TryNextListHost(Host, Result) then
            Observer.Observe('next', Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError('next error');
            Observer.Observe('next', Walker.Take());
        end;
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;P5;P6;P5;P4;P2;');
        Observer.Expect('next', 'Yes|6|');
        Observer.Expect('close', 'P6;');
        Observer.Verify();
    end;

    // A ListPart over MarkedOnly on rows 2, 4, 5 and 6, row 5 of rows 1 to 7: the part's Previous, then Close.
    [Test]
    procedure OpenEdit_ListPart_MarkedOnly_PartPrevious_ThenClose()
    var
        Walker: Codeunit "LT OPM Walker";
        Host: TestPage "LT OPM List Host";
        Result: Text;
    begin
        Initialize(3, true);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        if TryPreviousListHost(Host, Result) then
            Observer.Observe('previous', Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError('previous error');
            Observer.Observe('previous', Walker.Take());
        end;
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;P5;P6;P5;P4;P2;');
        Observer.Expect('previous', 'Yes|4|');
        Observer.Expect('close', 'P4;');
        Observer.Verify();
    end;

    // A ListPart over the primary key descending, row 5 of rows 1 to 7: the part's First, then Close.
    [Test]
    procedure OpenEdit_ListPart_PrimaryKeyDesc_PartFirst_ThenClose()
    var
        Walker: Codeunit "LT OPM Walker";
        Host: TestPage "LT OPM List Host";
        Result: Text;
    begin
        Initialize(4, true);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        if TryFirstListHost(Host, Result) then
            Observer.Observe('first', Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError('first error');
            Observer.Observe('first', Walker.Take());
        end;
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;' + Reads('P', 5, 1) + 'P5;P6;P7;');
        Observer.Expect('first', 'Yes|7|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A ListPart over the primary key descending, row 5 of rows 1 to 7: the part's Last, then Close.
    [Test]
    procedure OpenEdit_ListPart_PrimaryKeyDesc_PartLast_ThenClose()
    var
        Walker: Codeunit "LT OPM Walker";
        Host: TestPage "LT OPM List Host";
        Result: Text;
    begin
        Initialize(4, true);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        if TryLastListHost(Host, Result) then
            Observer.Observe('last', Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError('last error');
            Observer.Observe('last', Walker.Take());
        end;
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;' + Reads('P', 5, 1) + 'P5;P6;P7;');
        Observer.Expect('last', 'Yes|1|');
        Observer.Expect('close', 'P1;');
        Observer.Verify();
    end;

    // A ListPart over the primary key descending, row 5 of rows 1 to 7: the part's Next, then Close.
    [Test]
    procedure OpenEdit_ListPart_PrimaryKeyDesc_PartNext_ThenClose()
    var
        Walker: Codeunit "LT OPM Walker";
        Host: TestPage "LT OPM List Host";
        Result: Text;
    begin
        Initialize(4, true);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        if TryNextListHost(Host, Result) then
            Observer.Observe('next', Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError('next error');
            Observer.Observe('next', Walker.Take());
        end;
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;' + Reads('P', 5, 1) + 'P5;P6;P7;');
        Observer.Expect('next', 'Yes|4|');
        Observer.Expect('close', 'P4;');
        Observer.Verify();
    end;

    // A ListPart over the primary key descending, row 5 of rows 1 to 7: the part's Previous, then Close.
    [Test]
    procedure OpenEdit_ListPart_PrimaryKeyDesc_PartPrevious_ThenClose()
    var
        Walker: Codeunit "LT OPM Walker";
        Host: TestPage "LT OPM List Host";
        Result: Text;
    begin
        Initialize(4, true);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        if TryPreviousListHost(Host, Result) then
            Observer.Observe('previous', Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError('previous error');
            Observer.Observe('previous', Walker.Take());
        end;
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;' + Reads('P', 5, 1) + 'P5;P6;P7;');
        Observer.Expect('previous', 'Yes|6|');
        Observer.Expect('close', 'P6;');
        Observer.Verify();
    end;

    // A CardPart over Seq ascending, row 5 of rows 1 to 7: the part's First, then Close.
    [Test]
    procedure OpenEdit_CardPart_SecondKeyAsc_PartFirst_ThenClose()
    var
        Walker: Codeunit "LT OPM Walker";
        Host: TestPage "LT OPM Card Host";
        Result: Text;
    begin
        Initialize(1, true);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        if TryFirstCardHost(Host, Result) then
            Observer.Observe('first', Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError('first error');
            Observer.Observe('first', Walker.Take());
        end;
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;P5;P5;');
        Observer.Expect('first', 'Yes|1|P1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A CardPart over Seq ascending, row 5 of rows 1 to 7: the part's Last, then Close.
    [Test]
    procedure OpenEdit_CardPart_SecondKeyAsc_PartLast_ThenClose()
    var
        Walker: Codeunit "LT OPM Walker";
        Host: TestPage "LT OPM Card Host";
        Result: Text;
    begin
        Initialize(1, true);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        if TryLastCardHost(Host, Result) then
            Observer.Observe('last', Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError('last error');
            Observer.Observe('last', Walker.Take());
        end;
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;P5;P5;');
        Observer.Expect('last', 'No|5|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A CardPart over Seq ascending, row 5 of rows 1 to 7: the part's Next, then Close.
    [Test]
    procedure OpenEdit_CardPart_SecondKeyAsc_PartNext_ThenClose()
    var
        Walker: Codeunit "LT OPM Walker";
        Host: TestPage "LT OPM Card Host";
        Result: Text;
    begin
        Initialize(1, true);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        if TryNextCardHost(Host, Result) then
            Observer.Observe('next', Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError('next error');
            Observer.Observe('next', Walker.Take());
        end;
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;P5;P5;');
        Observer.Expect('next', 'Yes|6|P6;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A CardPart over Seq ascending, row 5 of rows 1 to 7: the part's Previous, then Close.
    [Test]
    procedure OpenEdit_CardPart_SecondKeyAsc_PartPrevious_ThenClose()
    var
        Walker: Codeunit "LT OPM Walker";
        Host: TestPage "LT OPM Card Host";
        Result: Text;
    begin
        Initialize(1, true);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        if TryPreviousCardHost(Host, Result) then
            Observer.Observe('previous', Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError('previous error');
            Observer.Observe('previous', Walker.Take());
        end;
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;P5;P5;');
        Observer.Expect('previous', 'Yes|4|P4;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A CardPart over Seq descending, row 5 of rows 1 to 7: the part's First, then Close.
    [Test]
    procedure OpenEdit_CardPart_SecondKeyDesc_PartFirst_ThenClose()
    var
        Walker: Codeunit "LT OPM Walker";
        Host: TestPage "LT OPM Card Host";
        Result: Text;
    begin
        Initialize(2, true);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        if TryFirstCardHost(Host, Result) then
            Observer.Observe('first', Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError('first error');
            Observer.Observe('first', Walker.Take());
        end;
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;P5;P5;');
        Observer.Expect('first', 'Yes|7|P7;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A CardPart over Seq descending, row 5 of rows 1 to 7: the part's Last, then Close.
    [Test]
    procedure OpenEdit_CardPart_SecondKeyDesc_PartLast_ThenClose()
    var
        Walker: Codeunit "LT OPM Walker";
        Host: TestPage "LT OPM Card Host";
        Result: Text;
    begin
        Initialize(2, true);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        if TryLastCardHost(Host, Result) then
            Observer.Observe('last', Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError('last error');
            Observer.Observe('last', Walker.Take());
        end;
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;P5;P5;');
        Observer.Expect('last', 'No|5|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A CardPart over Seq descending, row 5 of rows 1 to 7: the part's Next, then Close.
    [Test]
    procedure OpenEdit_CardPart_SecondKeyDesc_PartNext_ThenClose()
    var
        Walker: Codeunit "LT OPM Walker";
        Host: TestPage "LT OPM Card Host";
        Result: Text;
    begin
        Initialize(2, true);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        if TryNextCardHost(Host, Result) then
            Observer.Observe('next', Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError('next error');
            Observer.Observe('next', Walker.Take());
        end;
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;P5;P5;');
        Observer.Expect('next', 'Yes|4|P4;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A CardPart over Seq descending, row 5 of rows 1 to 7: the part's Previous, then Close.
    [Test]
    procedure OpenEdit_CardPart_SecondKeyDesc_PartPrevious_ThenClose()
    var
        Walker: Codeunit "LT OPM Walker";
        Host: TestPage "LT OPM Card Host";
        Result: Text;
    begin
        Initialize(2, true);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        if TryPreviousCardHost(Host, Result) then
            Observer.Observe('previous', Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError('previous error');
            Observer.Observe('previous', Walker.Take());
        end;
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;P5;P5;');
        Observer.Expect('previous', 'Yes|6|P6;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A CardPart over MarkedOnly on rows 2, 4, 5 and 6, row 5 of rows 1 to 7: the part's First, then Close.
    [Test]
    procedure OpenEdit_CardPart_MarkedOnly_PartFirst_ThenClose()
    var
        Walker: Codeunit "LT OPM Walker";
        Host: TestPage "LT OPM Card Host";
        Result: Text;
    begin
        Initialize(3, true);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        if TryFirstCardHost(Host, Result) then
            Observer.Observe('first', Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError('first error');
            Observer.Observe('first', Walker.Take());
        end;
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;P5;');
        Observer.Expect('first', 'Yes|2|P2;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A CardPart over MarkedOnly on rows 2, 4, 5 and 6, row 5 of rows 1 to 7: the part's Last, then Close.
    [Test]
    procedure OpenEdit_CardPart_MarkedOnly_PartLast_ThenClose()
    var
        Walker: Codeunit "LT OPM Walker";
        Host: TestPage "LT OPM Card Host";
        Result: Text;
    begin
        Initialize(3, true);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        if TryLastCardHost(Host, Result) then
            Observer.Observe('last', Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError('last error');
            Observer.Observe('last', Walker.Take());
        end;
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;P5;');
        Observer.Expect('last', 'No|5|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A CardPart over MarkedOnly on rows 2, 4, 5 and 6, row 5 of rows 1 to 7: the part's Next, then Close.
    [Test]
    procedure OpenEdit_CardPart_MarkedOnly_PartNext_ThenClose()
    var
        Walker: Codeunit "LT OPM Walker";
        Host: TestPage "LT OPM Card Host";
        Result: Text;
    begin
        Initialize(3, true);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        if TryNextCardHost(Host, Result) then
            Observer.Observe('next', Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError('next error');
            Observer.Observe('next', Walker.Take());
        end;
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;P5;');
        Observer.Expect('next', 'Yes|6|P6;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A CardPart over MarkedOnly on rows 2, 4, 5 and 6, row 5 of rows 1 to 7: the part's Previous, then Close.
    [Test]
    procedure OpenEdit_CardPart_MarkedOnly_PartPrevious_ThenClose()
    var
        Walker: Codeunit "LT OPM Walker";
        Host: TestPage "LT OPM Card Host";
        Result: Text;
    begin
        Initialize(3, true);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        if TryPreviousCardHost(Host, Result) then
            Observer.Observe('previous', Result + '|' + Walker.Take())
        else begin
            Observer.ObserveError('previous error');
            Observer.Observe('previous', Walker.Take());
        end;
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|O5;P5;');
        Observer.Expect('previous', 'Yes|4|P4;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // The part's First; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryFirstListHost(var Host: TestPage "LT OPM List Host"; var Result: Text)
    begin
        Result := Format(Host.Lines.First()) + '|' + Host.Lines."No.".Value();
    end;

    // The part's Last; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryLastListHost(var Host: TestPage "LT OPM List Host"; var Result: Text)
    begin
        Result := Format(Host.Lines.Last()) + '|' + Host.Lines."No.".Value();
    end;

    // The part's Next; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryNextListHost(var Host: TestPage "LT OPM List Host"; var Result: Text)
    begin
        Result := Format(Host.Lines.Next()) + '|' + Host.Lines."No.".Value();
    end;

    // The part's Previous; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryPreviousListHost(var Host: TestPage "LT OPM List Host"; var Result: Text)
    begin
        Result := Format(Host.Lines.Previous()) + '|' + Host.Lines."No.".Value();
    end;

    // The part's First; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryFirstCardHost(var Host: TestPage "LT OPM Card Host"; var Result: Text)
    begin
        Result := Format(Host.Lines.First()) + '|' + Host.Lines."No.".Value();
    end;

    // The part's Last; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryLastCardHost(var Host: TestPage "LT OPM Card Host"; var Result: Text)
    begin
        Result := Format(Host.Lines.Last()) + '|' + Host.Lines."No.".Value();
    end;

    // The part's Next; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryNextCardHost(var Host: TestPage "LT OPM Card Host"; var Result: Text)
    begin
        Result := Format(Host.Lines.Next()) + '|' + Host.Lines."No.".Value();
    end;

    // The part's Previous; false when it raises (the test records the error and goes on).
    [TryFunction]
    local procedure TryPreviousCardHost(var Host: TestPage "LT OPM Card Host"; var Result: Text)
    begin
        Result := Format(Host.Lines.Previous()) + '|' + Host.Lines."No.".Value();
    end;
}
