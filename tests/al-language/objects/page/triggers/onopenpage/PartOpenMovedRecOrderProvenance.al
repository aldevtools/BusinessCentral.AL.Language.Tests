// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onopenpage-page-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 56800 and 56801, codeunits 97610 (walker) and 97611 (tests), pages 56800 to 56817
// local object: what a ListPart or CardPart opens on and what its host's close reads when its OnOpenPage gets a row other than the
//   first, after the host's code set the part's order before the part opened and the part's OnOpenPage kept or restored the primary
//   key ascending, with and without a SourceTableView.
// Probe (al-runner issue 10534, review of runner PR 10543, round 8, HIGH 1): PartOpenOnMovedRecOrderMoves.al measured the host's
//   code setting the part's second key descending before the part opened (the part's OnOpenPage then set no order). This file
//   measures, with a part over a temporary source without a link (rows 1 to 7, its OnOpenPage gets row 5), on a ListPlus host
//   opened by OpenEdit, one fact at a time:
//   - the host's OnOpenPage sets the part's order first through a procedure of the part (none, Seq descending, the primary key
//     descending);
//   - the part's OnOpenPage restores the primary key ascending (SetCurrentKey("No."); Ascending(true)) before its Get, or keeps
//     what order Rec had;
//   - the part's SourceTableView (none, sorting("No.") order(ascending), sorting(Seq) order(descending));
//   - a ListPart or a CardPart.
//   Log: S(<key>,<ascending>) the order of Rec at the start of the part's OnOpenPage, O<n> where the part's OnOpenPage left
//   Rec, E(<key>,<ascending>) the order of Rec after the Get, K when the host's code sets the part's order, P<n> for each
//   OnAfterGetRecord of the part. Each test opens the host once and closes it (a warm open), then observes the part's row and the
//   log of the second open, and the log of Close.
// Result (the same on 27.5, 28.5 and 29.0): the order the host's code gives the part before the part opens does not reach the
//   part's OnOpenPage: Rec starts it in the order of the part's SourceTableView, or the primary key ascending without one
//   (S(No.,Yes) after K with either host order). The ListPart then reads in the order Rec has after its OnOpenPage:
//   P5;P6;P7;P5;P4;P3;P2;P1; with the primary key ascending, P5;P5;P4;P3;P2;P1;P5;P6;P7; with Seq descending kept from the
//   view. A CardPart reads its row once. The close reads the ListPart's row (P5;) and nothing for the CardPart.
// Not measured: a part with a link, a stored source, other row counts or targets, other host types, OpenView, the part's own moves
//   after the open, the order set by a host procedure call after the part opened, MarkedOnly and an ad hoc sort.
// BC versions: 27-29

// Rows numbered by No. with a second key on Seq (Seq = No.).
table 56800 "LT PA Seq Row"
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
table 56801 "LT PA Host Row"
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

// The log (Add, Take) and the setup a test sets for its parts: Rows (N), Target (K) and HostOrder (0 none, 2 Seq descending, 4 the
// primary key descending) that the host's code sets on the part before it opens.
codeunit 97610 "LT PA Walker"
{
    SingleInstance = true;

    var
        Entries: Text;
        RowCount: Integer;
        TargetNo: Integer;
        HostOrder: Integer;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;

    procedure Setup(NewRows: Integer; NewTarget: Integer; NewHostOrder: Integer)
    begin
        RowCount := NewRows;
        TargetNo := NewTarget;
        HostOrder := NewHostOrder;
    end;

    // The host's code sets the order of the part's Rec.
    procedure ApplyHostOrder(var Row: Record "LT PA Seq Row")
    begin
        case HostOrder of
            2:
                begin
                    Row.SetCurrentKey(Seq);
                    Row.Ascending(false);
                end;
            4:
                Row.Ascending(false);
        end;
    end;

    // Logs the order of Row.
    procedure Seen(var Row: Record "LT PA Seq Row"; Prefix: Text)
    begin
        Add(Prefix + '(' + Row.CurrentKey() + ',' + Format(Row.Ascending()) + ')');
    end;

    // Fills rows 1 to Rows, gets row Target and logs it and the order of Rec.
    procedure Fill(var Row: Record "LT PA Seq Row")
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
        Seen(Row, 'E');
    end;
}

// A ListPart with no SourceTableView; its OnOpenPage restores the primary key ascending, fills rows 1 to Rows and gets row Target.
page 56800 "LT PA Part L0R"
{
    PageType = ListPart;
    SourceTable = "LT PA Seq Row";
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
        Rec.SetCurrentKey("No.");
        Rec.Ascending(true);
        Walker.Fill(Rec);
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Add('P' + Format(Rec."No."));
    end;

    var
        Walker: Codeunit "LT PA Walker";

    // The host's code sets the walker's order on the part's Rec.
    procedure SetOrder()
    begin
        Walker.Add('K');
        Walker.ApplyHostOrder(Rec);
    end;
}

// A ListPart with no SourceTableView; its OnOpenPage keeps the order of Rec, fills rows 1 to Rows and gets row Target.
page 56801 "LT PA Part L0K"
{
    PageType = ListPart;
    SourceTable = "LT PA Seq Row";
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
        Walker.Fill(Rec);
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Add('P' + Format(Rec."No."));
    end;

    var
        Walker: Codeunit "LT PA Walker";

    // The host's code sets the walker's order on the part's Rec.
    procedure SetOrder()
    begin
        Walker.Add('K');
        Walker.ApplyHostOrder(Rec);
    end;
}

// A ListPart with SourceTableView sorting("No.") order(ascending); its OnOpenPage keeps the order of Rec, fills rows 1 to Rows and gets row Target.
page 56802 "LT PA Part LV1K"
{
    PageType = ListPart;
    SourceTable = "LT PA Seq Row";
    SourceTableTemporary = true;
    SourceTableView = sorting("No.") order(ascending);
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
        Walker.Fill(Rec);
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Add('P' + Format(Rec."No."));
    end;

    var
        Walker: Codeunit "LT PA Walker";

    // The host's code sets the walker's order on the part's Rec.
    procedure SetOrder()
    begin
        Walker.Add('K');
        Walker.ApplyHostOrder(Rec);
    end;
}

// A ListPart with SourceTableView sorting("No.") order(ascending); its OnOpenPage restores the primary key ascending, fills rows 1 to Rows and gets row Target.
page 56803 "LT PA Part LV1R"
{
    PageType = ListPart;
    SourceTable = "LT PA Seq Row";
    SourceTableTemporary = true;
    SourceTableView = sorting("No.") order(ascending);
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
        Rec.SetCurrentKey("No.");
        Rec.Ascending(true);
        Walker.Fill(Rec);
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Add('P' + Format(Rec."No."));
    end;

    var
        Walker: Codeunit "LT PA Walker";

    // The host's code sets the walker's order on the part's Rec.
    procedure SetOrder()
    begin
        Walker.Add('K');
        Walker.ApplyHostOrder(Rec);
    end;
}

// A ListPart with SourceTableView sorting(Seq) order(descending); its OnOpenPage restores the primary key ascending, fills rows 1 to Rows and gets row Target.
page 56804 "LT PA Part LVdR"
{
    PageType = ListPart;
    SourceTable = "LT PA Seq Row";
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
                field("No."; Rec."No.") { ApplicationArea = All; Editable = false; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Walker.Seen(Rec, 'S');
        Rec.SetCurrentKey("No.");
        Rec.Ascending(true);
        Walker.Fill(Rec);
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Add('P' + Format(Rec."No."));
    end;

    var
        Walker: Codeunit "LT PA Walker";

    // The host's code sets the walker's order on the part's Rec.
    procedure SetOrder()
    begin
        Walker.Add('K');
        Walker.ApplyHostOrder(Rec);
    end;
}

// A ListPart with SourceTableView sorting(Seq) order(descending); its OnOpenPage keeps the order of Rec, fills rows 1 to Rows and gets row Target.
page 56805 "LT PA Part LVdK"
{
    PageType = ListPart;
    SourceTable = "LT PA Seq Row";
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
                field("No."; Rec."No.") { ApplicationArea = All; Editable = false; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Walker.Seen(Rec, 'S');
        Walker.Fill(Rec);
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Add('P' + Format(Rec."No."));
    end;

    var
        Walker: Codeunit "LT PA Walker";

    // The host's code sets the walker's order on the part's Rec.
    procedure SetOrder()
    begin
        Walker.Add('K');
        Walker.ApplyHostOrder(Rec);
    end;
}

// A CardPart with no SourceTableView; its OnOpenPage restores the primary key ascending, fills rows 1 to Rows and gets row Target.
page 56806 "LT PA Part C0R"
{
    PageType = CardPart;
    SourceTable = "LT PA Seq Row";
    SourceTableTemporary = true;
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; Editable = false; }
        }
    }

    trigger OnOpenPage()
    begin
        Walker.Seen(Rec, 'S');
        Rec.SetCurrentKey("No.");
        Rec.Ascending(true);
        Walker.Fill(Rec);
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Add('P' + Format(Rec."No."));
    end;

    var
        Walker: Codeunit "LT PA Walker";

    // The host's code sets the walker's order on the part's Rec.
    procedure SetOrder()
    begin
        Walker.Add('K');
        Walker.ApplyHostOrder(Rec);
    end;
}

// A CardPart with SourceTableView sorting("No.") order(ascending); its OnOpenPage keeps the order of Rec, fills rows 1 to Rows and gets row Target.
page 56807 "LT PA Part CV1K"
{
    PageType = CardPart;
    SourceTable = "LT PA Seq Row";
    SourceTableTemporary = true;
    SourceTableView = sorting("No.") order(ascending);
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; Editable = false; }
        }
    }

    trigger OnOpenPage()
    begin
        Walker.Seen(Rec, 'S');
        Walker.Fill(Rec);
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Add('P' + Format(Rec."No."));
    end;

    var
        Walker: Codeunit "LT PA Walker";

    // The host's code sets the walker's order on the part's Rec.
    procedure SetOrder()
    begin
        Walker.Add('K');
        Walker.ApplyHostOrder(Rec);
    end;
}

// A ListPlus host of part 56800 that asks nothing.
page 56808 "LT PA Host L0R"
{
    PageType = ListPlus;
    SourceTable = "LT PA Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PA Part L0R") { ApplicationArea = All; }
        }
    }
}

// A ListPlus host of part 56802 that asks nothing.
page 56809 "LT PA Host LV1K"
{
    PageType = ListPlus;
    SourceTable = "LT PA Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PA Part LV1K") { ApplicationArea = All; }
        }
    }
}

// A ListPlus host of part 56804 that asks nothing.
page 56810 "LT PA Host LVdR"
{
    PageType = ListPlus;
    SourceTable = "LT PA Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PA Part LVdR") { ApplicationArea = All; }
        }
    }
}

// A ListPlus host of part 56800 whose OnOpenPage sets the part's order through its SetOrder.
page 56811 "LT PA Set Host L0R"
{
    PageType = ListPlus;
    SourceTable = "LT PA Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PA Part L0R") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        CurrPage.Lines.Page.SetOrder();
    end;
}

// A ListPlus host of part 56801 whose OnOpenPage sets the part's order through its SetOrder.
page 56812 "LT PA Set Host L0K"
{
    PageType = ListPlus;
    SourceTable = "LT PA Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PA Part L0K") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        CurrPage.Lines.Page.SetOrder();
    end;
}

// A ListPlus host of part 56802 whose OnOpenPage sets the part's order through its SetOrder.
page 56813 "LT PA Set Host LV1K"
{
    PageType = ListPlus;
    SourceTable = "LT PA Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PA Part LV1K") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        CurrPage.Lines.Page.SetOrder();
    end;
}

// A ListPlus host of part 56803 whose OnOpenPage sets the part's order through its SetOrder.
page 56814 "LT PA Set Host LV1R"
{
    PageType = ListPlus;
    SourceTable = "LT PA Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PA Part LV1R") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        CurrPage.Lines.Page.SetOrder();
    end;
}

// A ListPlus host of part 56805 whose OnOpenPage sets the part's order through its SetOrder.
page 56815 "LT PA Set Host LVdK"
{
    PageType = ListPlus;
    SourceTable = "LT PA Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PA Part LVdK") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        CurrPage.Lines.Page.SetOrder();
    end;
}

// A ListPlus host of part 56806 whose OnOpenPage sets the part's order through its SetOrder.
page 56816 "LT PA Set Host C0R"
{
    PageType = ListPlus;
    SourceTable = "LT PA Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PA Part C0R") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        CurrPage.Lines.Page.SetOrder();
    end;
}

// A ListPlus host of part 56807 whose OnOpenPage sets the part's order through its SetOrder.
page 56817 "LT PA Set Host CV1K"
{
    PageType = ListPlus;
    SourceTable = "LT PA Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT PA Part CV1K") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        CurrPage.Lines.Page.SetOrder();
    end;
}

codeunit 97611 "LT PA Order Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";
        Walker: Codeunit "LT PA Walker";

    // Host row A; rows 1 to 7, the part's OnOpenPage gets row 5; the order the host's code sets; an empty log.
    local procedure Initialize(HostOrder: Integer)
    var
        HostRow: Record "LT PA Host Row";
    begin
        HostRow.DeleteAll();
        HostRow.Code := 'A';
        HostRow.Insert();
        Walker.Setup(7, 5, HostOrder);
        Walker.Take();
    end;

    // No host row stays for other files.
    local procedure Cleanup()
    var
        HostRow: Record "LT PA Host Row";
    begin
        HostRow.DeleteAll();
    end;

    // Cell A1: host sets no order, the part restores the primary key ascending, no SourceTableView; then Close.
    [Test]
    procedure OpenEdit_HostNone_PartRestoresKey_NoView()
    var
        Host: TestPage "LT PA Host L0R";
    begin
        Initialize(0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|S(No.,Yes);O5;E(No.,Yes);P5;P6;P7;' + Reads('P', 5, 1));
        Observer.Expect('close', 'P5;');
        Observer.Verify();
    end;

    // Cell A2: host sets Seq descending, the part restores the primary key ascending, no SourceTableView; then Close.
    [Test]
    procedure OpenEdit_HostSeqDesc_PartRestoresKey_NoView()
    var
        Host: TestPage "LT PA Set Host L0R";
    begin
        Initialize(2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|K;S(No.,Yes);O5;E(No.,Yes);P5;P6;P7;' + Reads('P', 5, 1));
        Observer.Expect('close', 'P5;');
        Observer.Verify();
    end;

    // Cell A3: host sets the primary key descending, the part restores the primary key ascending, no SourceTableView; then Close.
    [Test]
    procedure OpenEdit_HostPkDesc_PartRestoresKey_NoView()
    var
        Host: TestPage "LT PA Set Host L0R";
    begin
        Initialize(4);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|K;S(No.,Yes);O5;E(No.,Yes);P5;P6;P7;' + Reads('P', 5, 1));
        Observer.Expect('close', 'P5;');
        Observer.Verify();
    end;

    // Cell A4: host sets Seq descending, the part keeps the order of Rec, no SourceTableView (control, as the code part of PartOpenOnMovedRecOrderMoves.al); then Close.
    [Test]
    procedure OpenEdit_HostSeqDesc_PartKeepsOrder_NoView()
    var
        Host: TestPage "LT PA Set Host L0K";
    begin
        Initialize(2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|K;S(No.,Yes);O5;E(No.,Yes);P5;P6;P7;' + Reads('P', 5, 1));
        Observer.Expect('close', 'P5;');
        Observer.Verify();
    end;

    // Cell A4b: host sets the primary key descending, the part keeps the order of Rec, no SourceTableView; then Close.
    [Test]
    procedure OpenEdit_HostPkDesc_PartKeepsOrder_NoView()
    var
        Host: TestPage "LT PA Set Host L0K";
    begin
        Initialize(4);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|K;S(No.,Yes);O5;E(No.,Yes);P5;P6;P7;' + Reads('P', 5, 1));
        Observer.Expect('close', 'P5;');
        Observer.Verify();
    end;

    // Cell A5: host sets Seq descending, the part keeps the order of Rec, SourceTableView sorting("No.") order(ascending); then Close.
    [Test]
    procedure OpenEdit_HostSeqDesc_PartKeepsOrder_ViewPkAsc()
    var
        Host: TestPage "LT PA Set Host LV1K";
    begin
        Initialize(2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|K;S(No.,Yes);O5;E(No.,Yes);P5;P6;P7;' + Reads('P', 5, 1));
        Observer.Expect('close', 'P5;');
        Observer.Verify();
    end;

    // Cell A6: host sets Seq descending, the part restores the primary key ascending, SourceTableView sorting("No.") order(ascending); then Close.
    [Test]
    procedure OpenEdit_HostSeqDesc_PartRestoresKey_ViewPkAsc()
    var
        Host: TestPage "LT PA Set Host LV1R";
    begin
        Initialize(2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|K;S(No.,Yes);O5;E(No.,Yes);P5;P6;P7;' + Reads('P', 5, 1));
        Observer.Expect('close', 'P5;');
        Observer.Verify();
    end;

    // Cell A7: host sets no order, the part keeps the order of Rec, SourceTableView sorting("No.") order(ascending) (control); then Close.
    [Test]
    procedure OpenEdit_HostNone_PartKeepsOrder_ViewPkAsc()
    var
        Host: TestPage "LT PA Host LV1K";
    begin
        Initialize(0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|S(No.,Yes);O5;E(No.,Yes);P5;P6;P7;' + Reads('P', 5, 1));
        Observer.Expect('close', 'P5;');
        Observer.Verify();
    end;

    // Cell A8: cell A2 as a CardPart; then Close.
    [Test]
    procedure OpenEdit_CardPart_HostSeqDesc_PartRestoresKey_NoView()
    var
        Host: TestPage "LT PA Set Host C0R";
    begin
        Initialize(2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|K;S(No.,Yes);O5;E(No.,Yes);P5;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell A9: cell A5 as a CardPart; then Close.
    [Test]
    procedure OpenEdit_CardPart_HostSeqDesc_PartKeepsOrder_ViewPkAsc()
    var
        Host: TestPage "LT PA Set Host CV1K";
    begin
        Initialize(2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|K;S(No.,Yes);O5;E(No.,Yes);P5;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Cell A10: host sets no order, the part restores the primary key ascending, SourceTableView sorting(Seq) order(descending); then Close.
    [Test]
    procedure OpenEdit_HostNone_PartRestoresKey_ViewSeqDesc()
    var
        Host: TestPage "LT PA Host LVdR";
    begin
        Initialize(0);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|S(Seq,No);O5;E(No.,Yes);P5;P6;P7;' + Reads('P', 5, 1));
        Observer.Expect('close', 'P5;');
        Observer.Verify();
    end;

    // Cell A11: host sets Seq descending, the part keeps the order of Rec, SourceTableView sorting(Seq) order(descending); then Close.
    [Test]
    procedure OpenEdit_HostSeqDesc_PartKeepsOrder_ViewSeqDesc()
    var
        Host: TestPage "LT PA Set Host LVdK";
    begin
        Initialize(2);
        Host.OpenEdit();
        Host.Close();
        Walker.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '5|K;S(Seq,No);O5;E(Seq,No);P5;' + Reads('P', 5, 1) + 'P5;P6;P7;');
        Observer.Expect('close', 'P5;');
        Observer.Verify();
    end;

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
