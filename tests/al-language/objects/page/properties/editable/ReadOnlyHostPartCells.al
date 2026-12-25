// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-editable-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 80777 and 74775, pages 80779 to 80791 and 80793 to 80798, test
//   codeunit 80792
// local object: the pages under test (their page types, Editable properties, part controls and code are what the cells
//   measure) and the tables they show.
// Probe (al-runner issue 10726): Editable() of a part's controls when the page that shows the part is read-only. Probe
//   objects/page/properties/editable/ArrayElementCellEditable.al measured one shape: a Card without a source table that says
//   Editable = false, with a ListPart, by OpenEdit and OpenView; the part's page-variable control reads No there, while a
//   Card host that the test opens with OpenView leaves it Yes. This file measures the neighbourhood of that shape, one fact at
//   a time and in pairs, next to controls that flip nothing:
//   - how the host is read-only: its page says Editable = false; its OnOpenPage calls CurrPage.Editable(false); the test
//     opens it with OpenView; its page says Editable = true; nothing (the control hosts);
//   - the route: OpenEdit, OpenView, OpenNew (hosts over a table), TestPage.Trap with Page.Run, Page.RunModal with a
//     ModalPageHandler;
//   - the host: a Card without a source table, a Card over a table, a Document and a ListPlus over a table;
//   - the part: a ListPart, a CardPart, a ListPart that says Editable = true; the part control: no property, Editable = true,
//     inside a group of the host, in area(FactBoxes), linked by SubPageLink;
//   - the rows: one row, an empty table, the part's second row after Next().
//   Round 2 (OpenEdit and OpenView of a Card without a source table that says Editable = false, "LT RHP RO Prop Host",
//   next to the same parts on one that does not, "LT RHP Prop Host"), one fact at a time:
//   - the part control: ApplicationArea, Caption, UpdatePropagation = Both, Visible, Enabled and Editable from a host
//     variable that is true, Enabled = false, Editable = false;
//   - the part page: one that says Editable = false, one whose OnOpenPage calls CurrPage.Editable(true);
//   - the part's field controls ("LT RHP Prop Cells", a field of Rec and a page variable): Enabled = false; Editable,
//     Enabled and Visible from a page variable that is true; ToolTip, Caption, ApplicationArea;
//   - the host's code: a Card that says Editable = false whose OnOpenPage calls CurrPage.Editable(true)
//     ("LT RHP RO Code Host").
//   Each part has five controls: "No." (a field of Rec that says Editable = false; its value is the row), Qty (a field of
//   Rec), Plain (a Decimal page variable), PlainOwnOn (a Decimal page variable whose control says Editable = true) and Cell1
//   (an element of a page array). The host's own group has HostPlain (a page variable) and, on a host over a table, HostNo
//   (a field of Rec). Each observation is Format(<control>.Editable()), or the row; every call that may raise (the open, a
//   read, Next(), Close) goes through a TryFunction, so an error is recorded and the test goes on.
// Fact: a host page that says Editable = false makes every control of its parts read Editable() No: the field of Rec, the
//   page variable, the page variable whose control says Editable = true and the array element. It does so on each host
//   (a Card with and without a source table, a Document, a ListPlus), by each route (OpenEdit, OpenView, OpenNew, Trap with
//   Page.Run, RunModal), in each part (a ListPart, a CardPart, a ListPart that says Editable = true), under each part control
//   (no property, Editable = true, in a group, in area(FactBoxes), linked), over an empty table and on the part's second row.
//   The host's own page variable reads No as well, also on the Document and the ListPlus. No fact of round 2 changes
//   that: under the host that says Editable = false every part control property, part page and field control property of
//   round 2 reads No, and so do the part whose OnOpenPage calls CurrPage.Editable(true) and a host whose OnOpenPage calls
//   CurrPage.Editable(true).
// Result: (BC 27.5, 28.5 and 29.0 the same, every cell) the Ro* tests read No for every control of every part and for the
//   host's own controls. The control hosts (no property, Editable = true) read Yes for every part control by OpenEdit; by
//   OpenView the part's page-variable controls stay Yes, and the part's field of Rec reads No on a host over a table and
//   Yes on a Card host without one (the host's own field of Rec reads No by OpenView). A Card host whose OnOpenPage calls
//   CurrPage.Editable(false) is not the same: by OpenEdit its own page variable and its parts' fields of Rec read No, and its
//   parts' page-variable controls and array elements stay Yes; by OpenView everything reads Yes. An empty CardPart of the
//   editable Card host reads its field of Rec No. Round 2: "LT RHP RO Prop Host" and "LT RHP RO Code Host" read No for
//   every control, by OpenEdit and OpenView. On "LT RHP Prop Host" every control reads Yes, also under Enabled = false and
//   the variable properties, except the part page that says Editable = false and the part control that says
//   Editable = false (No).
//   Not measured: a part of a part, a page extension of the host or the part, a host made read-only by its own group, a
//   CurrPage.Editable call after the open, a variable property that is false, and Enabled() and SetValue of the part's
//   controls.
//   Round 3 (al-runner issue 11094): the routes and host states the rounds above keep fixed, each on the host that says
//   Editable = false and on the same host without it, with a field of Rec, a page variable, a page variable whose control
//   says Editable = true and an array element of each part: a PageHandler (Page.Run), a Page variable's Run (through Trap
//   and through a PageHandler) and RunModal, the View action after OpenEdit, the host's own reads before the part is read;
//   on the hosts over a table also no row, Next(), GoToKey(), a filter on the host, Page.Run with a record and a Page
//   variable's SetRecord before Run.
//   Result of round 3 (BC 27.5, 28.5 and 29.0 the same): under the read-only host every Editable() read is No, on every
//   route and host state (the host's own page variable still reads Visible() and Enabled() Yes). Under the editable host every read is Yes, except after
//   the View action, where the part's field of Rec reads No and its page variables and array element stay Yes (on a host over a table the host's own field of Rec
//   reads No there as well), and on a host over a table that stands on no row, where the host's own field of Rec reads No
//   and every other read stays Yes.
// BC versions: 27-29

table 80777 "LT RHP Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Qty; Decimal) { }
        field(3; Head; Code[10]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

page 80779 "LT RHP Cells"
{
    PageType = ListPart;
    SourceTable = "LT RHP Line";
    InsertAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { Editable = false; }
                field(Qty; Rec.Qty) { }
                field(Plain; PlainCell) { }
                field(PlainOwnOn; PlainOnCell) { Editable = true; }
                field(Cell1; CellData[1]) { }
            }
        }
    }


    trigger OnAfterGetRecord()
    begin
        PlainCell := Rec.Qty;
        PlainOnCell := Rec.Qty;
        CellData[1] := Rec.Qty;
    end;

    var
        PlainCell: Decimal;
        PlainOnCell: Decimal;
        CellData: array[12] of Decimal;
}

page 80780 "LT RHP Card Cells"
{
    PageType = CardPart;
    SourceTable = "LT RHP Line";
    InsertAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Fields)
            {
                field("No."; Rec."No.") { Editable = false; }
                field(Qty; Rec.Qty) { }
                field(Plain; PlainCell) { }
                field(PlainOwnOn; PlainOnCell) { Editable = true; }
                field(Cell1; CellData[1]) { }
            }
        }
    }


    trigger OnAfterGetRecord()
    begin
        PlainCell := Rec.Qty;
        PlainOnCell := Rec.Qty;
        CellData[1] := Rec.Qty;
    end;

    var
        PlainCell: Decimal;
        PlainOnCell: Decimal;
        CellData: array[12] of Decimal;
}

page 80781 "LT RHP Ed Cells"
{
    PageType = ListPart;
    SourceTable = "LT RHP Line";
    InsertAllowed = false;
    DeleteAllowed = false;
    Editable = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { Editable = false; }
                field(Qty; Rec.Qty) { }
                field(Plain; PlainCell) { }
                field(PlainOwnOn; PlainOnCell) { Editable = true; }
                field(Cell1; CellData[1]) { }
            }
        }
    }


    trigger OnAfterGetRecord()
    begin
        PlainCell := Rec.Qty;
        PlainOnCell := Rec.Qty;
        CellData[1] := Rec.Qty;
    end;

    var
        PlainCell: Decimal;
        PlainOnCell: Decimal;
        CellData: array[12] of Decimal;
}

page 80793 "LT RHP Prop Cells"
{
    PageType = ListPart;
    SourceTable = "LT RHP Line";
    InsertAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { Editable = false; }
                field(Qty; Rec.Qty) { }
                field(QtyEnOff; Rec.Qty) { Enabled = false; }
                field(QtyEdVar; Rec.Qty) { Editable = IsTrue; }
                field(QtyVisVar; Rec.Qty) { Visible = IsTrue; }
                field(Plain; PlainCell) { }
                field(PlainEnOff; PlainCell) { Enabled = false; }
                field(PlainEdVar; PlainCell) { Editable = IsTrue; }
                field(PlainEnVar; PlainCell) { Enabled = IsTrue; }
                field(PlainVisVar; PlainCell) { Visible = IsTrue; }
                field(PlainTip; PlainCell) { ToolTip = 'A page variable.'; }
                field(PlainCap; PlainCell) { Caption = 'Plain Caption'; }
                field(PlainAa; PlainCell) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    begin
        IsTrue := true;
    end;

    trigger OnAfterGetRecord()
    begin
        PlainCell := Rec.Qty;
    end;

    var
        PlainCell: Decimal;
        IsTrue: Boolean;
}

page 80794 "LT RHP Code Cells"
{
    PageType = ListPart;
    SourceTable = "LT RHP Line";
    InsertAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { Editable = false; }
                field(Qty; Rec.Qty) { }
                field(Plain; PlainCell) { }
                field(PlainOwnOn; PlainOnCell) { Editable = true; }
                field(Cell1; CellData[1]) { }
            }
        }
    }

    trigger OnOpenPage()
    begin
        CurrPage.Editable(true);
    end;

    trigger OnAfterGetRecord()
    begin
        PlainCell := Rec.Qty;
        PlainOnCell := Rec.Qty;
        CellData[1] := Rec.Qty;
    end;

    var
        PlainCell: Decimal;
        PlainOnCell: Decimal;
        CellData: array[12] of Decimal;
}

page 80795 "LT RHP RO Cells"
{
    PageType = ListPart;
    SourceTable = "LT RHP Line";
    InsertAllowed = false;
    DeleteAllowed = false;
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { Editable = false; }
                field(Qty; Rec.Qty) { }
                field(Plain; PlainCell) { }
                field(PlainOwnOn; PlainOnCell) { Editable = true; }
                field(Cell1; CellData[1]) { }
            }
        }
    }


    trigger OnAfterGetRecord()
    begin
        PlainCell := Rec.Qty;
        PlainOnCell := Rec.Qty;
        CellData[1] := Rec.Qty;
    end;

    var
        PlainCell: Decimal;
        PlainOnCell: Decimal;
        CellData: array[12] of Decimal;
}

page 80782 "LT RHP Host"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(HostPlain; HostPlainCell) { }
            }
            part(Cells; "LT RHP Cells") { }
            part(CardCells; "LT RHP Card Cells") { }
        }
    }

    var
        HostPlainCell: Decimal;
}

page 80783 "LT RHP RO Host"
{
    PageType = Card;
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(HostPlain; HostPlainCell) { }
            }
            part(Cells; "LT RHP Cells") { }
            part(CardCells; "LT RHP Card Cells") { }
            part(EdCells; "LT RHP Ed Cells") { }
            part(CellsEdOn; "LT RHP Cells") { Editable = true; }
            group(Inner)
            {
                part(GrpCells; "LT RHP Cells") { }
            }
        }
        area(FactBoxes)
        {
            part(FbCells; "LT RHP Cells") { }
        }
    }

    var
        HostPlainCell: Decimal;
}

page 80784 "LT RHP Locked Host"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(HostPlain; HostPlainCell) { }
            }
            part(Cells; "LT RHP Cells") { }
            part(CardCells; "LT RHP Card Cells") { }
        }
    }

    trigger OnOpenPage()
    begin
        CurrPage.Editable(false);
    end;

    var
        HostPlainCell: Decimal;
}

page 80785 "LT RHP RO Src Host"
{
    PageType = Card;
    SourceTable = "LT SPNB Header";
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(HostNo; Rec."No.") { }
                field(HostPlain; HostPlainCell) { }
            }
            part(Cells; "LT RHP Cells") { }
            part(Linked; "LT RHP Cells") { SubPageLink = Head = field("No."); }
        }
    }

    var
        HostPlainCell: Decimal;
}

page 80786 "LT RHP Src Host"
{
    PageType = Card;
    SourceTable = "LT SPNB Header";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(HostNo; Rec."No.") { }
                field(HostPlain; HostPlainCell) { }
            }
            part(Cells; "LT RHP Cells") { }
            part(Linked; "LT RHP Cells") { SubPageLink = Head = field("No."); }
        }
    }

    var
        HostPlainCell: Decimal;
}

page 80787 "LT RHP RO Doc Host"
{
    PageType = Document;
    SourceTable = "LT SPNB Header";
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(HostNo; Rec."No.") { }
                field(HostPlain; HostPlainCell) { }
            }
            part(Linked; "LT RHP Cells") { SubPageLink = Head = field("No."); }
        }
    }

    var
        HostPlainCell: Decimal;
}

page 80788 "LT RHP Doc Host"
{
    PageType = Document;
    SourceTable = "LT SPNB Header";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(HostNo; Rec."No.") { }
                field(HostPlain; HostPlainCell) { }
            }
            part(Linked; "LT RHP Cells") { SubPageLink = Head = field("No."); }
        }
    }

    var
        HostPlainCell: Decimal;
}

page 80789 "LT RHP RO ListPlus Host"
{
    PageType = ListPlus;
    SourceTable = "LT SPNB Header";
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(HostNo; Rec."No.") { }
                field(HostPlain; HostPlainCell) { }
            }
            part(Linked; "LT RHP Cells") { SubPageLink = Head = field("No."); }
        }
    }

    var
        HostPlainCell: Decimal;
}

page 80790 "LT RHP ListPlus Host"
{
    PageType = ListPlus;
    SourceTable = "LT SPNB Header";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(HostNo; Rec."No.") { }
                field(HostPlain; HostPlainCell) { }
            }
            part(Linked; "LT RHP Cells") { SubPageLink = Head = field("No."); }
        }
    }

    var
        HostPlainCell: Decimal;
}

page 80791 "LT RHP True Host"
{
    PageType = Card;
    Editable = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(HostPlain; HostPlainCell) { }
            }
            part(Cells; "LT RHP Cells") { }
        }
    }

    var
        HostPlainCell: Decimal;
}

page 80796 "LT RHP RO Prop Host"
{
    PageType = Card;
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(HostPlain; HostPlainCell) { }
            }
            part(Cells; "LT RHP Cells") { }
            part(Props; "LT RHP Prop Cells") { }
            part(CodeCells; "LT RHP Code Cells") { }
            part(RoCells; "LT RHP RO Cells") { }
            part(AaCells; "LT RHP Cells") { ApplicationArea = All; }
            part(CapCells; "LT RHP Cells") { Caption = 'Lines'; }
            part(UpdCells; "LT RHP Cells") { UpdatePropagation = Both; }
            part(VisCells; "LT RHP Cells") { Visible = HostTrue; }
            part(EnOffCells; "LT RHP Cells") { Enabled = false; }
            part(EnVarCells; "LT RHP Cells") { Enabled = HostTrue; }
            part(EdVarCells; "LT RHP Cells") { Editable = HostTrue; }
            part(EdOffCells; "LT RHP Cells") { Editable = false; }
        }
    }

    trigger OnInit()
    begin
        HostTrue := true;
    end;

    var
        HostPlainCell: Decimal;
        HostTrue: Boolean;
}

page 80797 "LT RHP Prop Host"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(HostPlain; HostPlainCell) { }
            }
            part(Cells; "LT RHP Cells") { }
            part(Props; "LT RHP Prop Cells") { }
            part(CodeCells; "LT RHP Code Cells") { }
            part(RoCells; "LT RHP RO Cells") { }
            part(AaCells; "LT RHP Cells") { ApplicationArea = All; }
            part(CapCells; "LT RHP Cells") { Caption = 'Lines'; }
            part(UpdCells; "LT RHP Cells") { UpdatePropagation = Both; }
            part(VisCells; "LT RHP Cells") { Visible = HostTrue; }
            part(EnOffCells; "LT RHP Cells") { Enabled = false; }
            part(EnVarCells; "LT RHP Cells") { Enabled = HostTrue; }
            part(EdVarCells; "LT RHP Cells") { Editable = HostTrue; }
            part(EdOffCells; "LT RHP Cells") { Editable = false; }
        }
    }

    trigger OnInit()
    begin
        HostTrue := true;
    end;

    var
        HostPlainCell: Decimal;
        HostTrue: Boolean;
}

page 80798 "LT RHP RO Code Host"
{
    PageType = Card;
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(HostPlain; HostPlainCell) { }
            }
            part(Cells; "LT RHP Cells") { }
            part(CardCells; "LT RHP Card Cells") { }
        }
    }

    trigger OnOpenPage()
    begin
        CurrPage.Editable(true);
    end;

    var
        HostPlainCell: Decimal;
}

codeunit 80792 "LT RHP Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        HandlerObserver: Codeunit "Probe Observer";

    [Test]
    procedure OpenEdit_Host()
    var
        Host: TestPage "LT RHP Host";
        Observer: Codeunit "Probe Observer";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(1);
        Read := TryHost(Host, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'open', Read, Result);
        ObserveHost(Host, Observer);
        Read := TryHost(Host, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Expect('open', '');
        Observer.Expect('HostPlain', 'Yes');
        Observer.Expect('Cells.row', 'C1');
        Observer.Expect('Cells.Qty', 'Yes');
        Observer.Expect('Cells.Plain', 'Yes');
        Observer.Expect('Cells.PlainOwnOn', 'Yes');
        Observer.Expect('Cells.Cell1', 'Yes');
        Observer.Expect('CardCells.row', 'C1');
        Observer.Expect('CardCells.Qty', 'Yes');
        Observer.Expect('CardCells.Plain', 'Yes');
        Observer.Expect('CardCells.PlainOwnOn', 'Yes');
        Observer.Expect('CardCells.Cell1', 'Yes');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Host()
    var
        Host: TestPage "LT RHP Host";
        Observer: Codeunit "Probe Observer";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(1);
        Read := TryHost(Host, 'open:OpenView', Result);
        ObserveRead(Observer, 'open', Read, Result);
        ObserveHost(Host, Observer);
        Read := TryHost(Host, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Expect('open', '');
        Observer.Expect('HostPlain', 'Yes');
        Observer.Expect('Cells.row', 'C1');
        Observer.Expect('Cells.Qty', 'Yes');
        Observer.Expect('Cells.Plain', 'Yes');
        Observer.Expect('Cells.PlainOwnOn', 'Yes');
        Observer.Expect('Cells.Cell1', 'Yes');
        Observer.Expect('CardCells.row', 'C1');
        Observer.Expect('CardCells.Qty', 'Yes');
        Observer.Expect('CardCells.Plain', 'Yes');
        Observer.Expect('CardCells.PlainOwnOn', 'Yes');
        Observer.Expect('CardCells.Cell1', 'Yes');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_Host_Empty()
    var
        Host: TestPage "LT RHP Host";
        Observer: Codeunit "Probe Observer";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(0);
        Read := TryHost(Host, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'open', Read, Result);
        ObserveHost(Host, Observer);
        Read := TryHost(Host, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Expect('open', '');
        Observer.Expect('HostPlain', 'Yes');
        Observer.Expect('Cells.row', '');
        Observer.Expect('Cells.Qty', 'Yes');
        Observer.Expect('Cells.Plain', 'Yes');
        Observer.Expect('Cells.PlainOwnOn', 'Yes');
        Observer.Expect('Cells.Cell1', 'Yes');
        Observer.Expect('CardCells.row', '');
        Observer.Expect('CardCells.Qty', 'No');
        Observer.Expect('CardCells.Plain', 'Yes');
        Observer.Expect('CardCells.PlainOwnOn', 'Yes');
        Observer.Expect('CardCells.Cell1', 'Yes');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_RoHost()
    var
        Host: TestPage "LT RHP RO Host";
        Observer: Codeunit "Probe Observer";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(1);
        Read := TryRoHost(Host, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'open', Read, Result);
        ObserveRoHost(Host, Observer);
        Read := TryRoHost(Host, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Expect('open', '');
        Observer.Expect('HostPlain', 'No');
        Observer.Expect('Cells.row', 'C1');
        Observer.Expect('Cells.Qty', 'No');
        Observer.Expect('Cells.Plain', 'No');
        Observer.Expect('Cells.PlainOwnOn', 'No');
        Observer.Expect('Cells.Cell1', 'No');
        Observer.Expect('CardCells.row', 'C1');
        Observer.Expect('CardCells.Qty', 'No');
        Observer.Expect('CardCells.Plain', 'No');
        Observer.Expect('CardCells.PlainOwnOn', 'No');
        Observer.Expect('CardCells.Cell1', 'No');
        Observer.Expect('EdCells.row', 'C1');
        Observer.Expect('EdCells.Qty', 'No');
        Observer.Expect('EdCells.Plain', 'No');
        Observer.Expect('EdCells.PlainOwnOn', 'No');
        Observer.Expect('EdCells.Cell1', 'No');
        Observer.Expect('CellsEdOn.row', 'C1');
        Observer.Expect('CellsEdOn.Qty', 'No');
        Observer.Expect('CellsEdOn.Plain', 'No');
        Observer.Expect('CellsEdOn.PlainOwnOn', 'No');
        Observer.Expect('CellsEdOn.Cell1', 'No');
        Observer.Expect('GrpCells.row', 'C1');
        Observer.Expect('GrpCells.Qty', 'No');
        Observer.Expect('GrpCells.Plain', 'No');
        Observer.Expect('GrpCells.PlainOwnOn', 'No');
        Observer.Expect('GrpCells.Cell1', 'No');
        Observer.Expect('FbCells.row', 'C1');
        Observer.Expect('FbCells.Qty', 'No');
        Observer.Expect('FbCells.Plain', 'No');
        Observer.Expect('FbCells.PlainOwnOn', 'No');
        Observer.Expect('FbCells.Cell1', 'No');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_RoHost()
    var
        Host: TestPage "LT RHP RO Host";
        Observer: Codeunit "Probe Observer";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(1);
        Read := TryRoHost(Host, 'open:OpenView', Result);
        ObserveRead(Observer, 'open', Read, Result);
        ObserveRoHost(Host, Observer);
        Read := TryRoHost(Host, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Expect('open', '');
        Observer.Expect('HostPlain', 'No');
        Observer.Expect('Cells.row', 'C1');
        Observer.Expect('Cells.Qty', 'No');
        Observer.Expect('Cells.Plain', 'No');
        Observer.Expect('Cells.PlainOwnOn', 'No');
        Observer.Expect('Cells.Cell1', 'No');
        Observer.Expect('CardCells.row', 'C1');
        Observer.Expect('CardCells.Qty', 'No');
        Observer.Expect('CardCells.Plain', 'No');
        Observer.Expect('CardCells.PlainOwnOn', 'No');
        Observer.Expect('CardCells.Cell1', 'No');
        Observer.Expect('EdCells.row', 'C1');
        Observer.Expect('EdCells.Qty', 'No');
        Observer.Expect('EdCells.Plain', 'No');
        Observer.Expect('EdCells.PlainOwnOn', 'No');
        Observer.Expect('EdCells.Cell1', 'No');
        Observer.Expect('CellsEdOn.row', 'C1');
        Observer.Expect('CellsEdOn.Qty', 'No');
        Observer.Expect('CellsEdOn.Plain', 'No');
        Observer.Expect('CellsEdOn.PlainOwnOn', 'No');
        Observer.Expect('CellsEdOn.Cell1', 'No');
        Observer.Expect('GrpCells.row', 'C1');
        Observer.Expect('GrpCells.Qty', 'No');
        Observer.Expect('GrpCells.Plain', 'No');
        Observer.Expect('GrpCells.PlainOwnOn', 'No');
        Observer.Expect('GrpCells.Cell1', 'No');
        Observer.Expect('FbCells.row', 'C1');
        Observer.Expect('FbCells.Qty', 'No');
        Observer.Expect('FbCells.Plain', 'No');
        Observer.Expect('FbCells.PlainOwnOn', 'No');
        Observer.Expect('FbCells.Cell1', 'No');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_RoHost_Empty()
    var
        Host: TestPage "LT RHP RO Host";
        Observer: Codeunit "Probe Observer";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(0);
        Read := TryRoHost(Host, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'open', Read, Result);
        ObserveRoHost(Host, Observer);
        Read := TryRoHost(Host, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Expect('open', '');
        Observer.Expect('HostPlain', 'No');
        Observer.Expect('Cells.row', '');
        Observer.Expect('Cells.Qty', 'No');
        Observer.Expect('Cells.Plain', 'No');
        Observer.Expect('Cells.PlainOwnOn', 'No');
        Observer.Expect('Cells.Cell1', 'No');
        Observer.Expect('CardCells.row', '');
        Observer.Expect('CardCells.Qty', 'No');
        Observer.Expect('CardCells.Plain', 'No');
        Observer.Expect('CardCells.PlainOwnOn', 'No');
        Observer.Expect('CardCells.Cell1', 'No');
        Observer.Expect('EdCells.row', '');
        Observer.Expect('EdCells.Qty', 'No');
        Observer.Expect('EdCells.Plain', 'No');
        Observer.Expect('EdCells.PlainOwnOn', 'No');
        Observer.Expect('EdCells.Cell1', 'No');
        Observer.Expect('CellsEdOn.row', '');
        Observer.Expect('CellsEdOn.Qty', 'No');
        Observer.Expect('CellsEdOn.Plain', 'No');
        Observer.Expect('CellsEdOn.PlainOwnOn', 'No');
        Observer.Expect('CellsEdOn.Cell1', 'No');
        Observer.Expect('GrpCells.row', '');
        Observer.Expect('GrpCells.Qty', 'No');
        Observer.Expect('GrpCells.Plain', 'No');
        Observer.Expect('GrpCells.PlainOwnOn', 'No');
        Observer.Expect('GrpCells.Cell1', 'No');
        Observer.Expect('FbCells.row', '');
        Observer.Expect('FbCells.Qty', 'No');
        Observer.Expect('FbCells.Plain', 'No');
        Observer.Expect('FbCells.PlainOwnOn', 'No');
        Observer.Expect('FbCells.Cell1', 'No');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_RoHost_Empty()
    var
        Host: TestPage "LT RHP RO Host";
        Observer: Codeunit "Probe Observer";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(0);
        Read := TryRoHost(Host, 'open:OpenView', Result);
        ObserveRead(Observer, 'open', Read, Result);
        ObserveRoHost(Host, Observer);
        Read := TryRoHost(Host, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Expect('open', '');
        Observer.Expect('HostPlain', 'No');
        Observer.Expect('Cells.row', '');
        Observer.Expect('Cells.Qty', 'No');
        Observer.Expect('Cells.Plain', 'No');
        Observer.Expect('Cells.PlainOwnOn', 'No');
        Observer.Expect('Cells.Cell1', 'No');
        Observer.Expect('CardCells.row', '');
        Observer.Expect('CardCells.Qty', 'No');
        Observer.Expect('CardCells.Plain', 'No');
        Observer.Expect('CardCells.PlainOwnOn', 'No');
        Observer.Expect('CardCells.Cell1', 'No');
        Observer.Expect('EdCells.row', '');
        Observer.Expect('EdCells.Qty', 'No');
        Observer.Expect('EdCells.Plain', 'No');
        Observer.Expect('EdCells.PlainOwnOn', 'No');
        Observer.Expect('EdCells.Cell1', 'No');
        Observer.Expect('CellsEdOn.row', '');
        Observer.Expect('CellsEdOn.Qty', 'No');
        Observer.Expect('CellsEdOn.Plain', 'No');
        Observer.Expect('CellsEdOn.PlainOwnOn', 'No');
        Observer.Expect('CellsEdOn.Cell1', 'No');
        Observer.Expect('GrpCells.row', '');
        Observer.Expect('GrpCells.Qty', 'No');
        Observer.Expect('GrpCells.Plain', 'No');
        Observer.Expect('GrpCells.PlainOwnOn', 'No');
        Observer.Expect('GrpCells.Cell1', 'No');
        Observer.Expect('FbCells.row', '');
        Observer.Expect('FbCells.Qty', 'No');
        Observer.Expect('FbCells.Plain', 'No');
        Observer.Expect('FbCells.PlainOwnOn', 'No');
        Observer.Expect('FbCells.Cell1', 'No');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_RoHost_PartNext()
    var
        Host: TestPage "LT RHP RO Host";
        Observer: Codeunit "Probe Observer";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryRoHost(Host, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryRoHost(Host, 'Cells.next', Result);
        ObserveRead(Observer, 'Cells.next', Read, Result);
        ObserveRoHost(Host, Observer);
        Read := TryRoHost(Host, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Expect('open', '');
        Observer.Expect('Cells.next', 'Yes');
        Observer.Expect('HostPlain', 'No');
        Observer.Expect('Cells.row', 'C2');
        Observer.Expect('Cells.Qty', 'No');
        Observer.Expect('Cells.Plain', 'No');
        Observer.Expect('Cells.PlainOwnOn', 'No');
        Observer.Expect('Cells.Cell1', 'No');
        Observer.Expect('CardCells.row', 'C1');
        Observer.Expect('CardCells.Qty', 'No');
        Observer.Expect('CardCells.Plain', 'No');
        Observer.Expect('CardCells.PlainOwnOn', 'No');
        Observer.Expect('CardCells.Cell1', 'No');
        Observer.Expect('EdCells.row', 'C1');
        Observer.Expect('EdCells.Qty', 'No');
        Observer.Expect('EdCells.Plain', 'No');
        Observer.Expect('EdCells.PlainOwnOn', 'No');
        Observer.Expect('EdCells.Cell1', 'No');
        Observer.Expect('CellsEdOn.row', 'C1');
        Observer.Expect('CellsEdOn.Qty', 'No');
        Observer.Expect('CellsEdOn.Plain', 'No');
        Observer.Expect('CellsEdOn.PlainOwnOn', 'No');
        Observer.Expect('CellsEdOn.Cell1', 'No');
        Observer.Expect('GrpCells.row', 'C1');
        Observer.Expect('GrpCells.Qty', 'No');
        Observer.Expect('GrpCells.Plain', 'No');
        Observer.Expect('GrpCells.PlainOwnOn', 'No');
        Observer.Expect('GrpCells.Cell1', 'No');
        Observer.Expect('FbCells.row', 'C1');
        Observer.Expect('FbCells.Qty', 'No');
        Observer.Expect('FbCells.Plain', 'No');
        Observer.Expect('FbCells.PlainOwnOn', 'No');
        Observer.Expect('FbCells.Cell1', 'No');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure PageRun_RoHost()
    var
        Host: TestPage "LT RHP RO Host";
        Observer: Codeunit "Probe Observer";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(1);
        Host.Trap();
        Page.Run(Page::"LT RHP RO Host");
        ObserveRoHost(Host, Observer);
        Read := TryRoHost(Host, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Expect('HostPlain', 'No');
        Observer.Expect('Cells.row', 'C1');
        Observer.Expect('Cells.Qty', 'No');
        Observer.Expect('Cells.Plain', 'No');
        Observer.Expect('Cells.PlainOwnOn', 'No');
        Observer.Expect('Cells.Cell1', 'No');
        Observer.Expect('CardCells.row', 'C1');
        Observer.Expect('CardCells.Qty', 'No');
        Observer.Expect('CardCells.Plain', 'No');
        Observer.Expect('CardCells.PlainOwnOn', 'No');
        Observer.Expect('CardCells.Cell1', 'No');
        Observer.Expect('EdCells.row', 'C1');
        Observer.Expect('EdCells.Qty', 'No');
        Observer.Expect('EdCells.Plain', 'No');
        Observer.Expect('EdCells.PlainOwnOn', 'No');
        Observer.Expect('EdCells.Cell1', 'No');
        Observer.Expect('CellsEdOn.row', 'C1');
        Observer.Expect('CellsEdOn.Qty', 'No');
        Observer.Expect('CellsEdOn.Plain', 'No');
        Observer.Expect('CellsEdOn.PlainOwnOn', 'No');
        Observer.Expect('CellsEdOn.Cell1', 'No');
        Observer.Expect('GrpCells.row', 'C1');
        Observer.Expect('GrpCells.Qty', 'No');
        Observer.Expect('GrpCells.Plain', 'No');
        Observer.Expect('GrpCells.PlainOwnOn', 'No');
        Observer.Expect('GrpCells.Cell1', 'No');
        Observer.Expect('FbCells.row', 'C1');
        Observer.Expect('FbCells.Qty', 'No');
        Observer.Expect('FbCells.Plain', 'No');
        Observer.Expect('FbCells.PlainOwnOn', 'No');
        Observer.Expect('FbCells.Cell1', 'No');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RoHostModalHandler')]
    procedure RunModal_RoHost()
    begin
        Initialize(1);
        Clear(HandlerObserver);
        Page.RunModal(Page::"LT RHP RO Host");
        HandlerObserver.Expect('HostPlain', 'No');
        HandlerObserver.Expect('Cells.row', 'C1');
        HandlerObserver.Expect('Cells.Qty', 'No');
        HandlerObserver.Expect('Cells.Plain', 'No');
        HandlerObserver.Expect('Cells.PlainOwnOn', 'No');
        HandlerObserver.Expect('Cells.Cell1', 'No');
        HandlerObserver.Expect('CardCells.row', 'C1');
        HandlerObserver.Expect('CardCells.Qty', 'No');
        HandlerObserver.Expect('CardCells.Plain', 'No');
        HandlerObserver.Expect('CardCells.PlainOwnOn', 'No');
        HandlerObserver.Expect('CardCells.Cell1', 'No');
        HandlerObserver.Expect('EdCells.row', 'C1');
        HandlerObserver.Expect('EdCells.Qty', 'No');
        HandlerObserver.Expect('EdCells.Plain', 'No');
        HandlerObserver.Expect('EdCells.PlainOwnOn', 'No');
        HandlerObserver.Expect('EdCells.Cell1', 'No');
        HandlerObserver.Expect('CellsEdOn.row', 'C1');
        HandlerObserver.Expect('CellsEdOn.Qty', 'No');
        HandlerObserver.Expect('CellsEdOn.Plain', 'No');
        HandlerObserver.Expect('CellsEdOn.PlainOwnOn', 'No');
        HandlerObserver.Expect('CellsEdOn.Cell1', 'No');
        HandlerObserver.Expect('GrpCells.row', 'C1');
        HandlerObserver.Expect('GrpCells.Qty', 'No');
        HandlerObserver.Expect('GrpCells.Plain', 'No');
        HandlerObserver.Expect('GrpCells.PlainOwnOn', 'No');
        HandlerObserver.Expect('GrpCells.Cell1', 'No');
        HandlerObserver.Expect('FbCells.row', 'C1');
        HandlerObserver.Expect('FbCells.Qty', 'No');
        HandlerObserver.Expect('FbCells.Plain', 'No');
        HandlerObserver.Expect('FbCells.PlainOwnOn', 'No');
        HandlerObserver.Expect('FbCells.Cell1', 'No');
        HandlerObserver.Verify();
    end;

    [Test]
    procedure OpenEdit_LockedHost()
    var
        Host: TestPage "LT RHP Locked Host";
        Observer: Codeunit "Probe Observer";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(1);
        Read := TryLockedHost(Host, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'open', Read, Result);
        ObserveLockedHost(Host, Observer);
        Read := TryLockedHost(Host, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Expect('open', '');
        Observer.Expect('HostPlain', 'No');
        Observer.Expect('Cells.row', 'C1');
        Observer.Expect('Cells.Qty', 'No');
        Observer.Expect('Cells.Plain', 'Yes');
        Observer.Expect('Cells.PlainOwnOn', 'Yes');
        Observer.Expect('Cells.Cell1', 'Yes');
        Observer.Expect('CardCells.row', 'C1');
        Observer.Expect('CardCells.Qty', 'No');
        Observer.Expect('CardCells.Plain', 'Yes');
        Observer.Expect('CardCells.PlainOwnOn', 'Yes');
        Observer.Expect('CardCells.Cell1', 'Yes');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_LockedHost()
    var
        Host: TestPage "LT RHP Locked Host";
        Observer: Codeunit "Probe Observer";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(1);
        Read := TryLockedHost(Host, 'open:OpenView', Result);
        ObserveRead(Observer, 'open', Read, Result);
        ObserveLockedHost(Host, Observer);
        Read := TryLockedHost(Host, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Expect('open', '');
        Observer.Expect('HostPlain', 'Yes');
        Observer.Expect('Cells.row', 'C1');
        Observer.Expect('Cells.Qty', 'Yes');
        Observer.Expect('Cells.Plain', 'Yes');
        Observer.Expect('Cells.PlainOwnOn', 'Yes');
        Observer.Expect('Cells.Cell1', 'Yes');
        Observer.Expect('CardCells.row', 'C1');
        Observer.Expect('CardCells.Qty', 'Yes');
        Observer.Expect('CardCells.Plain', 'Yes');
        Observer.Expect('CardCells.PlainOwnOn', 'Yes');
        Observer.Expect('CardCells.Cell1', 'Yes');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_RoSrcHost()
    var
        Host: TestPage "LT RHP RO Src Host";
        Observer: Codeunit "Probe Observer";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(1);
        Read := TryRoSrcHost(Host, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'open', Read, Result);
        ObserveRoSrcHost(Host, Observer);
        Read := TryRoSrcHost(Host, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Expect('open', '');
        Observer.Expect('HostNo', 'No');
        Observer.Expect('HostPlain', 'No');
        Observer.Expect('Cells.row', 'C1');
        Observer.Expect('Cells.Qty', 'No');
        Observer.Expect('Cells.Plain', 'No');
        Observer.Expect('Cells.PlainOwnOn', 'No');
        Observer.Expect('Cells.Cell1', 'No');
        Observer.Expect('Linked.row', 'C1');
        Observer.Expect('Linked.Qty', 'No');
        Observer.Expect('Linked.Plain', 'No');
        Observer.Expect('Linked.PlainOwnOn', 'No');
        Observer.Expect('Linked.Cell1', 'No');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_RoSrcHost()
    var
        Host: TestPage "LT RHP RO Src Host";
        Observer: Codeunit "Probe Observer";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(1);
        Read := TryRoSrcHost(Host, 'open:OpenView', Result);
        ObserveRead(Observer, 'open', Read, Result);
        ObserveRoSrcHost(Host, Observer);
        Read := TryRoSrcHost(Host, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Expect('open', '');
        Observer.Expect('HostNo', 'No');
        Observer.Expect('HostPlain', 'No');
        Observer.Expect('Cells.row', 'C1');
        Observer.Expect('Cells.Qty', 'No');
        Observer.Expect('Cells.Plain', 'No');
        Observer.Expect('Cells.PlainOwnOn', 'No');
        Observer.Expect('Cells.Cell1', 'No');
        Observer.Expect('Linked.row', 'C1');
        Observer.Expect('Linked.Qty', 'No');
        Observer.Expect('Linked.Plain', 'No');
        Observer.Expect('Linked.PlainOwnOn', 'No');
        Observer.Expect('Linked.Cell1', 'No');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure OpenNew_RoSrcHost()
    var
        Host: TestPage "LT RHP RO Src Host";
        Observer: Codeunit "Probe Observer";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(1);
        Read := TryRoSrcHost(Host, 'open:OpenNew', Result);
        ObserveRead(Observer, 'open', Read, Result);
        ObserveRoSrcHost(Host, Observer);
        Read := TryRoSrcHost(Host, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Expect('open', '');
        Observer.Expect('HostNo', 'No');
        Observer.Expect('HostPlain', 'No');
        Observer.Expect('Cells.row', 'C1');
        Observer.Expect('Cells.Qty', 'No');
        Observer.Expect('Cells.Plain', 'No');
        Observer.Expect('Cells.PlainOwnOn', 'No');
        Observer.Expect('Cells.Cell1', 'No');
        Observer.Expect('Linked.row', 'C1');
        Observer.Expect('Linked.Qty', 'No');
        Observer.Expect('Linked.Plain', 'No');
        Observer.Expect('Linked.PlainOwnOn', 'No');
        Observer.Expect('Linked.Cell1', 'No');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_SrcHost()
    var
        Host: TestPage "LT RHP Src Host";
        Observer: Codeunit "Probe Observer";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(1);
        Read := TrySrcHost(Host, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'open', Read, Result);
        ObserveSrcHost(Host, Observer);
        Read := TrySrcHost(Host, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Expect('open', '');
        Observer.Expect('HostNo', 'Yes');
        Observer.Expect('HostPlain', 'Yes');
        Observer.Expect('Cells.row', 'C1');
        Observer.Expect('Cells.Qty', 'Yes');
        Observer.Expect('Cells.Plain', 'Yes');
        Observer.Expect('Cells.PlainOwnOn', 'Yes');
        Observer.Expect('Cells.Cell1', 'Yes');
        Observer.Expect('Linked.row', 'C1');
        Observer.Expect('Linked.Qty', 'Yes');
        Observer.Expect('Linked.Plain', 'Yes');
        Observer.Expect('Linked.PlainOwnOn', 'Yes');
        Observer.Expect('Linked.Cell1', 'Yes');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_SrcHost()
    var
        Host: TestPage "LT RHP Src Host";
        Observer: Codeunit "Probe Observer";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(1);
        Read := TrySrcHost(Host, 'open:OpenView', Result);
        ObserveRead(Observer, 'open', Read, Result);
        ObserveSrcHost(Host, Observer);
        Read := TrySrcHost(Host, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Expect('open', '');
        Observer.Expect('HostNo', 'No');
        Observer.Expect('HostPlain', 'Yes');
        Observer.Expect('Cells.row', 'C1');
        Observer.Expect('Cells.Qty', 'No');
        Observer.Expect('Cells.Plain', 'Yes');
        Observer.Expect('Cells.PlainOwnOn', 'Yes');
        Observer.Expect('Cells.Cell1', 'Yes');
        Observer.Expect('Linked.row', 'C1');
        Observer.Expect('Linked.Qty', 'No');
        Observer.Expect('Linked.Plain', 'Yes');
        Observer.Expect('Linked.PlainOwnOn', 'Yes');
        Observer.Expect('Linked.Cell1', 'Yes');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure OpenNew_SrcHost()
    var
        Host: TestPage "LT RHP Src Host";
        Observer: Codeunit "Probe Observer";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(1);
        Read := TrySrcHost(Host, 'open:OpenNew', Result);
        ObserveRead(Observer, 'open', Read, Result);
        ObserveSrcHost(Host, Observer);
        Read := TrySrcHost(Host, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Expect('open', '');
        Observer.Expect('HostNo', 'Yes');
        Observer.Expect('HostPlain', 'Yes');
        Observer.Expect('Cells.row', 'C1');
        Observer.Expect('Cells.Qty', 'Yes');
        Observer.Expect('Cells.Plain', 'Yes');
        Observer.Expect('Cells.PlainOwnOn', 'Yes');
        Observer.Expect('Cells.Cell1', 'Yes');
        Observer.Expect('Linked.row', '');
        Observer.Expect('Linked.Qty', 'Yes');
        Observer.Expect('Linked.Plain', 'Yes');
        Observer.Expect('Linked.PlainOwnOn', 'Yes');
        Observer.Expect('Linked.Cell1', 'Yes');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_RoDocHost()
    var
        Host: TestPage "LT RHP RO Doc Host";
        Observer: Codeunit "Probe Observer";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(1);
        Read := TryRoDocHost(Host, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'open', Read, Result);
        ObserveRoDocHost(Host, Observer);
        Read := TryRoDocHost(Host, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Expect('open', '');
        Observer.Expect('HostNo', 'No');
        Observer.Expect('HostPlain', 'No');
        Observer.Expect('Linked.row', 'C1');
        Observer.Expect('Linked.Qty', 'No');
        Observer.Expect('Linked.Plain', 'No');
        Observer.Expect('Linked.PlainOwnOn', 'No');
        Observer.Expect('Linked.Cell1', 'No');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_RoDocHost()
    var
        Host: TestPage "LT RHP RO Doc Host";
        Observer: Codeunit "Probe Observer";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(1);
        Read := TryRoDocHost(Host, 'open:OpenView', Result);
        ObserveRead(Observer, 'open', Read, Result);
        ObserveRoDocHost(Host, Observer);
        Read := TryRoDocHost(Host, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Expect('open', '');
        Observer.Expect('HostNo', 'No');
        Observer.Expect('HostPlain', 'No');
        Observer.Expect('Linked.row', 'C1');
        Observer.Expect('Linked.Qty', 'No');
        Observer.Expect('Linked.Plain', 'No');
        Observer.Expect('Linked.PlainOwnOn', 'No');
        Observer.Expect('Linked.Cell1', 'No');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_DocHost()
    var
        Host: TestPage "LT RHP Doc Host";
        Observer: Codeunit "Probe Observer";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(1);
        Read := TryDocHost(Host, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'open', Read, Result);
        ObserveDocHost(Host, Observer);
        Read := TryDocHost(Host, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Expect('open', '');
        Observer.Expect('HostNo', 'Yes');
        Observer.Expect('HostPlain', 'Yes');
        Observer.Expect('Linked.row', 'C1');
        Observer.Expect('Linked.Qty', 'Yes');
        Observer.Expect('Linked.Plain', 'Yes');
        Observer.Expect('Linked.PlainOwnOn', 'Yes');
        Observer.Expect('Linked.Cell1', 'Yes');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_DocHost()
    var
        Host: TestPage "LT RHP Doc Host";
        Observer: Codeunit "Probe Observer";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(1);
        Read := TryDocHost(Host, 'open:OpenView', Result);
        ObserveRead(Observer, 'open', Read, Result);
        ObserveDocHost(Host, Observer);
        Read := TryDocHost(Host, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Expect('open', '');
        Observer.Expect('HostNo', 'No');
        Observer.Expect('HostPlain', 'Yes');
        Observer.Expect('Linked.row', 'C1');
        Observer.Expect('Linked.Qty', 'No');
        Observer.Expect('Linked.Plain', 'Yes');
        Observer.Expect('Linked.PlainOwnOn', 'Yes');
        Observer.Expect('Linked.Cell1', 'Yes');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_RoPlusHost()
    var
        Host: TestPage "LT RHP RO ListPlus Host";
        Observer: Codeunit "Probe Observer";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(1);
        Read := TryRoPlusHost(Host, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'open', Read, Result);
        ObserveRoPlusHost(Host, Observer);
        Read := TryRoPlusHost(Host, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Expect('open', '');
        Observer.Expect('HostNo', 'No');
        Observer.Expect('HostPlain', 'No');
        Observer.Expect('Linked.row', 'C1');
        Observer.Expect('Linked.Qty', 'No');
        Observer.Expect('Linked.Plain', 'No');
        Observer.Expect('Linked.PlainOwnOn', 'No');
        Observer.Expect('Linked.Cell1', 'No');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_RoPlusHost()
    var
        Host: TestPage "LT RHP RO ListPlus Host";
        Observer: Codeunit "Probe Observer";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(1);
        Read := TryRoPlusHost(Host, 'open:OpenView', Result);
        ObserveRead(Observer, 'open', Read, Result);
        ObserveRoPlusHost(Host, Observer);
        Read := TryRoPlusHost(Host, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Expect('open', '');
        Observer.Expect('HostNo', 'No');
        Observer.Expect('HostPlain', 'No');
        Observer.Expect('Linked.row', 'C1');
        Observer.Expect('Linked.Qty', 'No');
        Observer.Expect('Linked.Plain', 'No');
        Observer.Expect('Linked.PlainOwnOn', 'No');
        Observer.Expect('Linked.Cell1', 'No');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_PlusHost()
    var
        Host: TestPage "LT RHP ListPlus Host";
        Observer: Codeunit "Probe Observer";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(1);
        Read := TryPlusHost(Host, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'open', Read, Result);
        ObservePlusHost(Host, Observer);
        Read := TryPlusHost(Host, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Expect('open', '');
        Observer.Expect('HostNo', 'Yes');
        Observer.Expect('HostPlain', 'Yes');
        Observer.Expect('Linked.row', 'C1');
        Observer.Expect('Linked.Qty', 'Yes');
        Observer.Expect('Linked.Plain', 'Yes');
        Observer.Expect('Linked.PlainOwnOn', 'Yes');
        Observer.Expect('Linked.Cell1', 'Yes');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_PlusHost()
    var
        Host: TestPage "LT RHP ListPlus Host";
        Observer: Codeunit "Probe Observer";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(1);
        Read := TryPlusHost(Host, 'open:OpenView', Result);
        ObserveRead(Observer, 'open', Read, Result);
        ObservePlusHost(Host, Observer);
        Read := TryPlusHost(Host, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Expect('open', '');
        Observer.Expect('HostNo', 'No');
        Observer.Expect('HostPlain', 'Yes');
        Observer.Expect('Linked.row', 'C1');
        Observer.Expect('Linked.Qty', 'No');
        Observer.Expect('Linked.Plain', 'Yes');
        Observer.Expect('Linked.PlainOwnOn', 'Yes');
        Observer.Expect('Linked.Cell1', 'Yes');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_TrueHost()
    var
        Host: TestPage "LT RHP True Host";
        Observer: Codeunit "Probe Observer";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(1);
        Read := TryTrueHost(Host, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'open', Read, Result);
        ObserveTrueHost(Host, Observer);
        Read := TryTrueHost(Host, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Expect('open', '');
        Observer.Expect('HostPlain', 'Yes');
        Observer.Expect('Cells.row', 'C1');
        Observer.Expect('Cells.Qty', 'Yes');
        Observer.Expect('Cells.Plain', 'Yes');
        Observer.Expect('Cells.PlainOwnOn', 'Yes');
        Observer.Expect('Cells.Cell1', 'Yes');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_TrueHost()
    var
        Host: TestPage "LT RHP True Host";
        Observer: Codeunit "Probe Observer";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(1);
        Read := TryTrueHost(Host, 'open:OpenView', Result);
        ObserveRead(Observer, 'open', Read, Result);
        ObserveTrueHost(Host, Observer);
        Read := TryTrueHost(Host, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Expect('open', '');
        Observer.Expect('HostPlain', 'Yes');
        Observer.Expect('Cells.row', 'C1');
        Observer.Expect('Cells.Qty', 'Yes');
        Observer.Expect('Cells.Plain', 'Yes');
        Observer.Expect('Cells.PlainOwnOn', 'Yes');
        Observer.Expect('Cells.Cell1', 'Yes');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_RoPropHost()
    var
        Host: TestPage "LT RHP RO Prop Host";
        Observer: Codeunit "Probe Observer";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(1);
        Read := TryRoPropHost(Host, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'open', Read, Result);
        ObserveRoPropHost(Host, Observer);
        Read := TryRoPropHost(Host, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Expect('open', '');
        Observer.Expect('HostPlain', 'No');
        Observer.Expect('Cells.row', 'C1');
        Observer.Expect('Cells.Qty', 'No');
        Observer.Expect('Cells.Plain', 'No');
        Observer.Expect('Cells.PlainOwnOn', 'No');
        Observer.Expect('Cells.Cell1', 'No');
        Observer.Expect('Props.row', 'C1');
        Observer.Expect('Props.Qty', 'No');
        Observer.Expect('Props.QtyEnOff', 'No');
        Observer.Expect('Props.QtyEdVar', 'No');
        Observer.Expect('Props.QtyVisVar', 'No');
        Observer.Expect('Props.Plain', 'No');
        Observer.Expect('Props.PlainEnOff', 'No');
        Observer.Expect('Props.PlainEdVar', 'No');
        Observer.Expect('Props.PlainEnVar', 'No');
        Observer.Expect('Props.PlainVisVar', 'No');
        Observer.Expect('Props.PlainTip', 'No');
        Observer.Expect('Props.PlainCap', 'No');
        Observer.Expect('Props.PlainAa', 'No');
        Observer.Expect('CodeCells.row', 'C1');
        Observer.Expect('CodeCells.Qty', 'No');
        Observer.Expect('CodeCells.Plain', 'No');
        Observer.Expect('CodeCells.PlainOwnOn', 'No');
        Observer.Expect('CodeCells.Cell1', 'No');
        Observer.Expect('RoCells.row', 'C1');
        Observer.Expect('RoCells.Qty', 'No');
        Observer.Expect('RoCells.Plain', 'No');
        Observer.Expect('RoCells.PlainOwnOn', 'No');
        Observer.Expect('RoCells.Cell1', 'No');
        Observer.Expect('AaCells.row', 'C1');
        Observer.Expect('AaCells.Qty', 'No');
        Observer.Expect('AaCells.Plain', 'No');
        Observer.Expect('AaCells.PlainOwnOn', 'No');
        Observer.Expect('AaCells.Cell1', 'No');
        Observer.Expect('CapCells.row', 'C1');
        Observer.Expect('CapCells.Qty', 'No');
        Observer.Expect('CapCells.Plain', 'No');
        Observer.Expect('CapCells.PlainOwnOn', 'No');
        Observer.Expect('CapCells.Cell1', 'No');
        Observer.Expect('UpdCells.row', 'C1');
        Observer.Expect('UpdCells.Qty', 'No');
        Observer.Expect('UpdCells.Plain', 'No');
        Observer.Expect('UpdCells.PlainOwnOn', 'No');
        Observer.Expect('UpdCells.Cell1', 'No');
        Observer.Expect('VisCells.row', 'C1');
        Observer.Expect('VisCells.Qty', 'No');
        Observer.Expect('VisCells.Plain', 'No');
        Observer.Expect('VisCells.PlainOwnOn', 'No');
        Observer.Expect('VisCells.Cell1', 'No');
        Observer.Expect('EnOffCells.row', 'C1');
        Observer.Expect('EnOffCells.Qty', 'No');
        Observer.Expect('EnOffCells.Plain', 'No');
        Observer.Expect('EnOffCells.PlainOwnOn', 'No');
        Observer.Expect('EnOffCells.Cell1', 'No');
        Observer.Expect('EnVarCells.row', 'C1');
        Observer.Expect('EnVarCells.Qty', 'No');
        Observer.Expect('EnVarCells.Plain', 'No');
        Observer.Expect('EnVarCells.PlainOwnOn', 'No');
        Observer.Expect('EnVarCells.Cell1', 'No');
        Observer.Expect('EdVarCells.row', 'C1');
        Observer.Expect('EdVarCells.Qty', 'No');
        Observer.Expect('EdVarCells.Plain', 'No');
        Observer.Expect('EdVarCells.PlainOwnOn', 'No');
        Observer.Expect('EdVarCells.Cell1', 'No');
        Observer.Expect('EdOffCells.row', 'C1');
        Observer.Expect('EdOffCells.Qty', 'No');
        Observer.Expect('EdOffCells.Plain', 'No');
        Observer.Expect('EdOffCells.PlainOwnOn', 'No');
        Observer.Expect('EdOffCells.Cell1', 'No');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_RoPropHost()
    var
        Host: TestPage "LT RHP RO Prop Host";
        Observer: Codeunit "Probe Observer";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(1);
        Read := TryRoPropHost(Host, 'open:OpenView', Result);
        ObserveRead(Observer, 'open', Read, Result);
        ObserveRoPropHost(Host, Observer);
        Read := TryRoPropHost(Host, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Expect('open', '');
        Observer.Expect('HostPlain', 'No');
        Observer.Expect('Cells.row', 'C1');
        Observer.Expect('Cells.Qty', 'No');
        Observer.Expect('Cells.Plain', 'No');
        Observer.Expect('Cells.PlainOwnOn', 'No');
        Observer.Expect('Cells.Cell1', 'No');
        Observer.Expect('Props.row', 'C1');
        Observer.Expect('Props.Qty', 'No');
        Observer.Expect('Props.QtyEnOff', 'No');
        Observer.Expect('Props.QtyEdVar', 'No');
        Observer.Expect('Props.QtyVisVar', 'No');
        Observer.Expect('Props.Plain', 'No');
        Observer.Expect('Props.PlainEnOff', 'No');
        Observer.Expect('Props.PlainEdVar', 'No');
        Observer.Expect('Props.PlainEnVar', 'No');
        Observer.Expect('Props.PlainVisVar', 'No');
        Observer.Expect('Props.PlainTip', 'No');
        Observer.Expect('Props.PlainCap', 'No');
        Observer.Expect('Props.PlainAa', 'No');
        Observer.Expect('CodeCells.row', 'C1');
        Observer.Expect('CodeCells.Qty', 'No');
        Observer.Expect('CodeCells.Plain', 'No');
        Observer.Expect('CodeCells.PlainOwnOn', 'No');
        Observer.Expect('CodeCells.Cell1', 'No');
        Observer.Expect('RoCells.row', 'C1');
        Observer.Expect('RoCells.Qty', 'No');
        Observer.Expect('RoCells.Plain', 'No');
        Observer.Expect('RoCells.PlainOwnOn', 'No');
        Observer.Expect('RoCells.Cell1', 'No');
        Observer.Expect('AaCells.row', 'C1');
        Observer.Expect('AaCells.Qty', 'No');
        Observer.Expect('AaCells.Plain', 'No');
        Observer.Expect('AaCells.PlainOwnOn', 'No');
        Observer.Expect('AaCells.Cell1', 'No');
        Observer.Expect('CapCells.row', 'C1');
        Observer.Expect('CapCells.Qty', 'No');
        Observer.Expect('CapCells.Plain', 'No');
        Observer.Expect('CapCells.PlainOwnOn', 'No');
        Observer.Expect('CapCells.Cell1', 'No');
        Observer.Expect('UpdCells.row', 'C1');
        Observer.Expect('UpdCells.Qty', 'No');
        Observer.Expect('UpdCells.Plain', 'No');
        Observer.Expect('UpdCells.PlainOwnOn', 'No');
        Observer.Expect('UpdCells.Cell1', 'No');
        Observer.Expect('VisCells.row', 'C1');
        Observer.Expect('VisCells.Qty', 'No');
        Observer.Expect('VisCells.Plain', 'No');
        Observer.Expect('VisCells.PlainOwnOn', 'No');
        Observer.Expect('VisCells.Cell1', 'No');
        Observer.Expect('EnOffCells.row', 'C1');
        Observer.Expect('EnOffCells.Qty', 'No');
        Observer.Expect('EnOffCells.Plain', 'No');
        Observer.Expect('EnOffCells.PlainOwnOn', 'No');
        Observer.Expect('EnOffCells.Cell1', 'No');
        Observer.Expect('EnVarCells.row', 'C1');
        Observer.Expect('EnVarCells.Qty', 'No');
        Observer.Expect('EnVarCells.Plain', 'No');
        Observer.Expect('EnVarCells.PlainOwnOn', 'No');
        Observer.Expect('EnVarCells.Cell1', 'No');
        Observer.Expect('EdVarCells.row', 'C1');
        Observer.Expect('EdVarCells.Qty', 'No');
        Observer.Expect('EdVarCells.Plain', 'No');
        Observer.Expect('EdVarCells.PlainOwnOn', 'No');
        Observer.Expect('EdVarCells.Cell1', 'No');
        Observer.Expect('EdOffCells.row', 'C1');
        Observer.Expect('EdOffCells.Qty', 'No');
        Observer.Expect('EdOffCells.Plain', 'No');
        Observer.Expect('EdOffCells.PlainOwnOn', 'No');
        Observer.Expect('EdOffCells.Cell1', 'No');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_PropHost()
    var
        Host: TestPage "LT RHP Prop Host";
        Observer: Codeunit "Probe Observer";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(1);
        Read := TryPropHost(Host, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'open', Read, Result);
        ObservePropHost(Host, Observer);
        Read := TryPropHost(Host, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Expect('open', '');
        Observer.Expect('HostPlain', 'Yes');
        Observer.Expect('Cells.row', 'C1');
        Observer.Expect('Cells.Qty', 'Yes');
        Observer.Expect('Cells.Plain', 'Yes');
        Observer.Expect('Cells.PlainOwnOn', 'Yes');
        Observer.Expect('Cells.Cell1', 'Yes');
        Observer.Expect('Props.row', 'C1');
        Observer.Expect('Props.Qty', 'Yes');
        Observer.Expect('Props.QtyEnOff', 'Yes');
        Observer.Expect('Props.QtyEdVar', 'Yes');
        Observer.Expect('Props.QtyVisVar', 'Yes');
        Observer.Expect('Props.Plain', 'Yes');
        Observer.Expect('Props.PlainEnOff', 'Yes');
        Observer.Expect('Props.PlainEdVar', 'Yes');
        Observer.Expect('Props.PlainEnVar', 'Yes');
        Observer.Expect('Props.PlainVisVar', 'Yes');
        Observer.Expect('Props.PlainTip', 'Yes');
        Observer.Expect('Props.PlainCap', 'Yes');
        Observer.Expect('Props.PlainAa', 'Yes');
        Observer.Expect('CodeCells.row', 'C1');
        Observer.Expect('CodeCells.Qty', 'Yes');
        Observer.Expect('CodeCells.Plain', 'Yes');
        Observer.Expect('CodeCells.PlainOwnOn', 'Yes');
        Observer.Expect('CodeCells.Cell1', 'Yes');
        Observer.Expect('RoCells.row', 'C1');
        Observer.Expect('RoCells.Qty', 'No');
        Observer.Expect('RoCells.Plain', 'No');
        Observer.Expect('RoCells.PlainOwnOn', 'No');
        Observer.Expect('RoCells.Cell1', 'No');
        Observer.Expect('AaCells.row', 'C1');
        Observer.Expect('AaCells.Qty', 'Yes');
        Observer.Expect('AaCells.Plain', 'Yes');
        Observer.Expect('AaCells.PlainOwnOn', 'Yes');
        Observer.Expect('AaCells.Cell1', 'Yes');
        Observer.Expect('CapCells.row', 'C1');
        Observer.Expect('CapCells.Qty', 'Yes');
        Observer.Expect('CapCells.Plain', 'Yes');
        Observer.Expect('CapCells.PlainOwnOn', 'Yes');
        Observer.Expect('CapCells.Cell1', 'Yes');
        Observer.Expect('UpdCells.row', 'C1');
        Observer.Expect('UpdCells.Qty', 'Yes');
        Observer.Expect('UpdCells.Plain', 'Yes');
        Observer.Expect('UpdCells.PlainOwnOn', 'Yes');
        Observer.Expect('UpdCells.Cell1', 'Yes');
        Observer.Expect('VisCells.row', 'C1');
        Observer.Expect('VisCells.Qty', 'Yes');
        Observer.Expect('VisCells.Plain', 'Yes');
        Observer.Expect('VisCells.PlainOwnOn', 'Yes');
        Observer.Expect('VisCells.Cell1', 'Yes');
        Observer.Expect('EnOffCells.row', 'C1');
        Observer.Expect('EnOffCells.Qty', 'Yes');
        Observer.Expect('EnOffCells.Plain', 'Yes');
        Observer.Expect('EnOffCells.PlainOwnOn', 'Yes');
        Observer.Expect('EnOffCells.Cell1', 'Yes');
        Observer.Expect('EnVarCells.row', 'C1');
        Observer.Expect('EnVarCells.Qty', 'Yes');
        Observer.Expect('EnVarCells.Plain', 'Yes');
        Observer.Expect('EnVarCells.PlainOwnOn', 'Yes');
        Observer.Expect('EnVarCells.Cell1', 'Yes');
        Observer.Expect('EdVarCells.row', 'C1');
        Observer.Expect('EdVarCells.Qty', 'Yes');
        Observer.Expect('EdVarCells.Plain', 'Yes');
        Observer.Expect('EdVarCells.PlainOwnOn', 'Yes');
        Observer.Expect('EdVarCells.Cell1', 'Yes');
        Observer.Expect('EdOffCells.row', 'C1');
        Observer.Expect('EdOffCells.Qty', 'No');
        Observer.Expect('EdOffCells.Plain', 'No');
        Observer.Expect('EdOffCells.PlainOwnOn', 'No');
        Observer.Expect('EdOffCells.Cell1', 'No');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_PropHost()
    var
        Host: TestPage "LT RHP Prop Host";
        Observer: Codeunit "Probe Observer";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(1);
        Read := TryPropHost(Host, 'open:OpenView', Result);
        ObserveRead(Observer, 'open', Read, Result);
        ObservePropHost(Host, Observer);
        Read := TryPropHost(Host, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Expect('open', '');
        Observer.Expect('HostPlain', 'Yes');
        Observer.Expect('Cells.row', 'C1');
        Observer.Expect('Cells.Qty', 'Yes');
        Observer.Expect('Cells.Plain', 'Yes');
        Observer.Expect('Cells.PlainOwnOn', 'Yes');
        Observer.Expect('Cells.Cell1', 'Yes');
        Observer.Expect('Props.row', 'C1');
        Observer.Expect('Props.Qty', 'Yes');
        Observer.Expect('Props.QtyEnOff', 'Yes');
        Observer.Expect('Props.QtyEdVar', 'Yes');
        Observer.Expect('Props.QtyVisVar', 'Yes');
        Observer.Expect('Props.Plain', 'Yes');
        Observer.Expect('Props.PlainEnOff', 'Yes');
        Observer.Expect('Props.PlainEdVar', 'Yes');
        Observer.Expect('Props.PlainEnVar', 'Yes');
        Observer.Expect('Props.PlainVisVar', 'Yes');
        Observer.Expect('Props.PlainTip', 'Yes');
        Observer.Expect('Props.PlainCap', 'Yes');
        Observer.Expect('Props.PlainAa', 'Yes');
        Observer.Expect('CodeCells.row', 'C1');
        Observer.Expect('CodeCells.Qty', 'Yes');
        Observer.Expect('CodeCells.Plain', 'Yes');
        Observer.Expect('CodeCells.PlainOwnOn', 'Yes');
        Observer.Expect('CodeCells.Cell1', 'Yes');
        Observer.Expect('RoCells.row', 'C1');
        Observer.Expect('RoCells.Qty', 'No');
        Observer.Expect('RoCells.Plain', 'No');
        Observer.Expect('RoCells.PlainOwnOn', 'No');
        Observer.Expect('RoCells.Cell1', 'No');
        Observer.Expect('AaCells.row', 'C1');
        Observer.Expect('AaCells.Qty', 'Yes');
        Observer.Expect('AaCells.Plain', 'Yes');
        Observer.Expect('AaCells.PlainOwnOn', 'Yes');
        Observer.Expect('AaCells.Cell1', 'Yes');
        Observer.Expect('CapCells.row', 'C1');
        Observer.Expect('CapCells.Qty', 'Yes');
        Observer.Expect('CapCells.Plain', 'Yes');
        Observer.Expect('CapCells.PlainOwnOn', 'Yes');
        Observer.Expect('CapCells.Cell1', 'Yes');
        Observer.Expect('UpdCells.row', 'C1');
        Observer.Expect('UpdCells.Qty', 'Yes');
        Observer.Expect('UpdCells.Plain', 'Yes');
        Observer.Expect('UpdCells.PlainOwnOn', 'Yes');
        Observer.Expect('UpdCells.Cell1', 'Yes');
        Observer.Expect('VisCells.row', 'C1');
        Observer.Expect('VisCells.Qty', 'Yes');
        Observer.Expect('VisCells.Plain', 'Yes');
        Observer.Expect('VisCells.PlainOwnOn', 'Yes');
        Observer.Expect('VisCells.Cell1', 'Yes');
        Observer.Expect('EnOffCells.row', 'C1');
        Observer.Expect('EnOffCells.Qty', 'Yes');
        Observer.Expect('EnOffCells.Plain', 'Yes');
        Observer.Expect('EnOffCells.PlainOwnOn', 'Yes');
        Observer.Expect('EnOffCells.Cell1', 'Yes');
        Observer.Expect('EnVarCells.row', 'C1');
        Observer.Expect('EnVarCells.Qty', 'Yes');
        Observer.Expect('EnVarCells.Plain', 'Yes');
        Observer.Expect('EnVarCells.PlainOwnOn', 'Yes');
        Observer.Expect('EnVarCells.Cell1', 'Yes');
        Observer.Expect('EdVarCells.row', 'C1');
        Observer.Expect('EdVarCells.Qty', 'Yes');
        Observer.Expect('EdVarCells.Plain', 'Yes');
        Observer.Expect('EdVarCells.PlainOwnOn', 'Yes');
        Observer.Expect('EdVarCells.Cell1', 'Yes');
        Observer.Expect('EdOffCells.row', 'C1');
        Observer.Expect('EdOffCells.Qty', 'No');
        Observer.Expect('EdOffCells.Plain', 'No');
        Observer.Expect('EdOffCells.PlainOwnOn', 'No');
        Observer.Expect('EdOffCells.Cell1', 'No');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_RoCodeHost()
    var
        Host: TestPage "LT RHP RO Code Host";
        Observer: Codeunit "Probe Observer";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(1);
        Read := TryRoCodeHost(Host, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'open', Read, Result);
        ObserveRoCodeHost(Host, Observer);
        Read := TryRoCodeHost(Host, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Expect('open', '');
        Observer.Expect('HostPlain', 'No');
        Observer.Expect('Cells.row', 'C1');
        Observer.Expect('Cells.Qty', 'No');
        Observer.Expect('Cells.Plain', 'No');
        Observer.Expect('Cells.PlainOwnOn', 'No');
        Observer.Expect('Cells.Cell1', 'No');
        Observer.Expect('CardCells.row', 'C1');
        Observer.Expect('CardCells.Qty', 'No');
        Observer.Expect('CardCells.Plain', 'No');
        Observer.Expect('CardCells.PlainOwnOn', 'No');
        Observer.Expect('CardCells.Cell1', 'No');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_RoCodeHost()
    var
        Host: TestPage "LT RHP RO Code Host";
        Observer: Codeunit "Probe Observer";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(1);
        Read := TryRoCodeHost(Host, 'open:OpenView', Result);
        ObserveRead(Observer, 'open', Read, Result);
        ObserveRoCodeHost(Host, Observer);
        Read := TryRoCodeHost(Host, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Expect('open', '');
        Observer.Expect('HostPlain', 'No');
        Observer.Expect('Cells.row', 'C1');
        Observer.Expect('Cells.Qty', 'No');
        Observer.Expect('Cells.Plain', 'No');
        Observer.Expect('Cells.PlainOwnOn', 'No');
        Observer.Expect('Cells.Cell1', 'No');
        Observer.Expect('CardCells.row', 'C1');
        Observer.Expect('CardCells.Qty', 'No');
        Observer.Expect('CardCells.Plain', 'No');
        Observer.Expect('CardCells.PlainOwnOn', 'No');
        Observer.Expect('CardCells.Cell1', 'No');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure RoHostModalHandler(var Host: TestPage "LT RHP RO Host")
    begin
        ObserveRoHost(Host, HandlerObserver);
    end;

    local procedure Initialize(RowCount: Integer)
    var
        Line: Record "LT RHP Line";
        Head: Record "LT SPNB Header";
        Index: Integer;
    begin
        Line.DeleteAll();
        Head.DeleteAll();
        Head."No." := 'H1';
        Head.Insert();
        for Index := 1 to RowCount do begin
            Line."No." := 'C' + Format(Index);
            Line.Qty := Index;
            Line.Head := 'H1';
            Line.Insert();
        end;
    end;

    local procedure ObserveRead(var Observer: Codeunit "Probe Observer"; ObservedName: Text; Read: Boolean; Result: Text)
    begin
        if Read then
            Observer.Observe(ObservedName, Result)
        else
            Observer.ObserveError(ObservedName);
    end;

    local procedure ObserveHost(var Host: TestPage "LT RHP Host"; var Observer: Codeunit "Probe Observer")
    var
        Keys: List of [Text];
        Name: Text;
        Result: Text;
        Read: Boolean;
    begin
        Keys.Add('HostPlain');
        Keys.Add('Cells.row');
        Keys.Add('Cells.Qty');
        Keys.Add('Cells.Plain');
        Keys.Add('Cells.PlainOwnOn');
        Keys.Add('Cells.Cell1');
        Keys.Add('CardCells.row');
        Keys.Add('CardCells.Qty');
        Keys.Add('CardCells.Plain');
        Keys.Add('CardCells.PlainOwnOn');
        Keys.Add('CardCells.Cell1');
        foreach Name in Keys do begin
            Read := TryHost(Host, Name, Result);
            ObserveRead(Observer, Name, Read, Result);
        end;
    end;

    [TryFunction]
    local procedure TryHost(var Host: TestPage "LT RHP Host"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'HostPlain':
                Result := Format(Host.HostPlain.Editable());
            'Cells.row':
                Result := Host.Cells."No.".Value();
            'Cells.Qty':
                Result := Format(Host.Cells.Qty.Editable());
            'Cells.Plain':
                Result := Format(Host.Cells.Plain.Editable());
            'Cells.PlainOwnOn':
                Result := Format(Host.Cells.PlainOwnOn.Editable());
            'Cells.Cell1':
                Result := Format(Host.Cells.Cell1.Editable());
            'CardCells.row':
                Result := Host.CardCells."No.".Value();
            'CardCells.Qty':
                Result := Format(Host.CardCells.Qty.Editable());
            'CardCells.Plain':
                Result := Format(Host.CardCells.Plain.Editable());
            'CardCells.PlainOwnOn':
                Result := Format(Host.CardCells.PlainOwnOn.Editable());
            'CardCells.Cell1':
                Result := Format(Host.CardCells.Cell1.Editable());
            'Cells.next':
                Result := Format(Host.Cells.Next());
            'CardCells.next':
                Result := Format(Host.CardCells.Next());
            'open:OpenEdit':
                Host.OpenEdit();
            'open:OpenView':
                Host.OpenView();
            'open:OpenNew':
                Host.OpenNew();
            'close':
                Host.Close();
        end;
    end;

    local procedure ObserveRoHost(var Host: TestPage "LT RHP RO Host"; var Observer: Codeunit "Probe Observer")
    var
        Keys: List of [Text];
        Name: Text;
        Result: Text;
        Read: Boolean;
    begin
        Keys.Add('HostPlain');
        Keys.Add('Cells.row');
        Keys.Add('Cells.Qty');
        Keys.Add('Cells.Plain');
        Keys.Add('Cells.PlainOwnOn');
        Keys.Add('Cells.Cell1');
        Keys.Add('CardCells.row');
        Keys.Add('CardCells.Qty');
        Keys.Add('CardCells.Plain');
        Keys.Add('CardCells.PlainOwnOn');
        Keys.Add('CardCells.Cell1');
        Keys.Add('EdCells.row');
        Keys.Add('EdCells.Qty');
        Keys.Add('EdCells.Plain');
        Keys.Add('EdCells.PlainOwnOn');
        Keys.Add('EdCells.Cell1');
        Keys.Add('CellsEdOn.row');
        Keys.Add('CellsEdOn.Qty');
        Keys.Add('CellsEdOn.Plain');
        Keys.Add('CellsEdOn.PlainOwnOn');
        Keys.Add('CellsEdOn.Cell1');
        Keys.Add('GrpCells.row');
        Keys.Add('GrpCells.Qty');
        Keys.Add('GrpCells.Plain');
        Keys.Add('GrpCells.PlainOwnOn');
        Keys.Add('GrpCells.Cell1');
        Keys.Add('FbCells.row');
        Keys.Add('FbCells.Qty');
        Keys.Add('FbCells.Plain');
        Keys.Add('FbCells.PlainOwnOn');
        Keys.Add('FbCells.Cell1');
        foreach Name in Keys do begin
            Read := TryRoHost(Host, Name, Result);
            ObserveRead(Observer, Name, Read, Result);
        end;
    end;

    [TryFunction]
    local procedure TryRoHost(var Host: TestPage "LT RHP RO Host"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'HostPlain':
                Result := Format(Host.HostPlain.Editable());
            'Cells.row':
                Result := Host.Cells."No.".Value();
            'Cells.Qty':
                Result := Format(Host.Cells.Qty.Editable());
            'Cells.Plain':
                Result := Format(Host.Cells.Plain.Editable());
            'Cells.PlainOwnOn':
                Result := Format(Host.Cells.PlainOwnOn.Editable());
            'Cells.Cell1':
                Result := Format(Host.Cells.Cell1.Editable());
            'CardCells.row':
                Result := Host.CardCells."No.".Value();
            'CardCells.Qty':
                Result := Format(Host.CardCells.Qty.Editable());
            'CardCells.Plain':
                Result := Format(Host.CardCells.Plain.Editable());
            'CardCells.PlainOwnOn':
                Result := Format(Host.CardCells.PlainOwnOn.Editable());
            'CardCells.Cell1':
                Result := Format(Host.CardCells.Cell1.Editable());
            'EdCells.row':
                Result := Host.EdCells."No.".Value();
            'EdCells.Qty':
                Result := Format(Host.EdCells.Qty.Editable());
            'EdCells.Plain':
                Result := Format(Host.EdCells.Plain.Editable());
            'EdCells.PlainOwnOn':
                Result := Format(Host.EdCells.PlainOwnOn.Editable());
            'EdCells.Cell1':
                Result := Format(Host.EdCells.Cell1.Editable());
            'CellsEdOn.row':
                Result := Host.CellsEdOn."No.".Value();
            'CellsEdOn.Qty':
                Result := Format(Host.CellsEdOn.Qty.Editable());
            'CellsEdOn.Plain':
                Result := Format(Host.CellsEdOn.Plain.Editable());
            'CellsEdOn.PlainOwnOn':
                Result := Format(Host.CellsEdOn.PlainOwnOn.Editable());
            'CellsEdOn.Cell1':
                Result := Format(Host.CellsEdOn.Cell1.Editable());
            'GrpCells.row':
                Result := Host.GrpCells."No.".Value();
            'GrpCells.Qty':
                Result := Format(Host.GrpCells.Qty.Editable());
            'GrpCells.Plain':
                Result := Format(Host.GrpCells.Plain.Editable());
            'GrpCells.PlainOwnOn':
                Result := Format(Host.GrpCells.PlainOwnOn.Editable());
            'GrpCells.Cell1':
                Result := Format(Host.GrpCells.Cell1.Editable());
            'FbCells.row':
                Result := Host.FbCells."No.".Value();
            'FbCells.Qty':
                Result := Format(Host.FbCells.Qty.Editable());
            'FbCells.Plain':
                Result := Format(Host.FbCells.Plain.Editable());
            'FbCells.PlainOwnOn':
                Result := Format(Host.FbCells.PlainOwnOn.Editable());
            'FbCells.Cell1':
                Result := Format(Host.FbCells.Cell1.Editable());
            'Cells.next':
                Result := Format(Host.Cells.Next());
            'CardCells.next':
                Result := Format(Host.CardCells.Next());
            'EdCells.next':
                Result := Format(Host.EdCells.Next());
            'CellsEdOn.next':
                Result := Format(Host.CellsEdOn.Next());
            'GrpCells.next':
                Result := Format(Host.GrpCells.Next());
            'FbCells.next':
                Result := Format(Host.FbCells.Next());
            'open:OpenEdit':
                Host.OpenEdit();
            'open:OpenView':
                Host.OpenView();
            'open:OpenNew':
                Host.OpenNew();
            'close':
                Host.Close();
        end;
    end;

    local procedure ObserveLockedHost(var Host: TestPage "LT RHP Locked Host"; var Observer: Codeunit "Probe Observer")
    var
        Keys: List of [Text];
        Name: Text;
        Result: Text;
        Read: Boolean;
    begin
        Keys.Add('HostPlain');
        Keys.Add('Cells.row');
        Keys.Add('Cells.Qty');
        Keys.Add('Cells.Plain');
        Keys.Add('Cells.PlainOwnOn');
        Keys.Add('Cells.Cell1');
        Keys.Add('CardCells.row');
        Keys.Add('CardCells.Qty');
        Keys.Add('CardCells.Plain');
        Keys.Add('CardCells.PlainOwnOn');
        Keys.Add('CardCells.Cell1');
        foreach Name in Keys do begin
            Read := TryLockedHost(Host, Name, Result);
            ObserveRead(Observer, Name, Read, Result);
        end;
    end;

    [TryFunction]
    local procedure TryLockedHost(var Host: TestPage "LT RHP Locked Host"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'HostPlain':
                Result := Format(Host.HostPlain.Editable());
            'Cells.row':
                Result := Host.Cells."No.".Value();
            'Cells.Qty':
                Result := Format(Host.Cells.Qty.Editable());
            'Cells.Plain':
                Result := Format(Host.Cells.Plain.Editable());
            'Cells.PlainOwnOn':
                Result := Format(Host.Cells.PlainOwnOn.Editable());
            'Cells.Cell1':
                Result := Format(Host.Cells.Cell1.Editable());
            'CardCells.row':
                Result := Host.CardCells."No.".Value();
            'CardCells.Qty':
                Result := Format(Host.CardCells.Qty.Editable());
            'CardCells.Plain':
                Result := Format(Host.CardCells.Plain.Editable());
            'CardCells.PlainOwnOn':
                Result := Format(Host.CardCells.PlainOwnOn.Editable());
            'CardCells.Cell1':
                Result := Format(Host.CardCells.Cell1.Editable());
            'Cells.next':
                Result := Format(Host.Cells.Next());
            'CardCells.next':
                Result := Format(Host.CardCells.Next());
            'open:OpenEdit':
                Host.OpenEdit();
            'open:OpenView':
                Host.OpenView();
            'open:OpenNew':
                Host.OpenNew();
            'close':
                Host.Close();
        end;
    end;

    local procedure ObserveRoSrcHost(var Host: TestPage "LT RHP RO Src Host"; var Observer: Codeunit "Probe Observer")
    var
        Keys: List of [Text];
        Name: Text;
        Result: Text;
        Read: Boolean;
    begin
        Keys.Add('HostNo');
        Keys.Add('HostPlain');
        Keys.Add('Cells.row');
        Keys.Add('Cells.Qty');
        Keys.Add('Cells.Plain');
        Keys.Add('Cells.PlainOwnOn');
        Keys.Add('Cells.Cell1');
        Keys.Add('Linked.row');
        Keys.Add('Linked.Qty');
        Keys.Add('Linked.Plain');
        Keys.Add('Linked.PlainOwnOn');
        Keys.Add('Linked.Cell1');
        foreach Name in Keys do begin
            Read := TryRoSrcHost(Host, Name, Result);
            ObserveRead(Observer, Name, Read, Result);
        end;
    end;

    [TryFunction]
    local procedure TryRoSrcHost(var Host: TestPage "LT RHP RO Src Host"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'HostNo':
                Result := Format(Host.HostNo.Editable());
            'HostPlain':
                Result := Format(Host.HostPlain.Editable());
            'Cells.row':
                Result := Host.Cells."No.".Value();
            'Cells.Qty':
                Result := Format(Host.Cells.Qty.Editable());
            'Cells.Plain':
                Result := Format(Host.Cells.Plain.Editable());
            'Cells.PlainOwnOn':
                Result := Format(Host.Cells.PlainOwnOn.Editable());
            'Cells.Cell1':
                Result := Format(Host.Cells.Cell1.Editable());
            'Linked.row':
                Result := Host.Linked."No.".Value();
            'Linked.Qty':
                Result := Format(Host.Linked.Qty.Editable());
            'Linked.Plain':
                Result := Format(Host.Linked.Plain.Editable());
            'Linked.PlainOwnOn':
                Result := Format(Host.Linked.PlainOwnOn.Editable());
            'Linked.Cell1':
                Result := Format(Host.Linked.Cell1.Editable());
            'Cells.next':
                Result := Format(Host.Cells.Next());
            'Linked.next':
                Result := Format(Host.Linked.Next());
            'open:OpenEdit':
                Host.OpenEdit();
            'open:OpenView':
                Host.OpenView();
            'open:OpenNew':
                Host.OpenNew();
            'close':
                Host.Close();
        end;
    end;

    local procedure ObserveSrcHost(var Host: TestPage "LT RHP Src Host"; var Observer: Codeunit "Probe Observer")
    var
        Keys: List of [Text];
        Name: Text;
        Result: Text;
        Read: Boolean;
    begin
        Keys.Add('HostNo');
        Keys.Add('HostPlain');
        Keys.Add('Cells.row');
        Keys.Add('Cells.Qty');
        Keys.Add('Cells.Plain');
        Keys.Add('Cells.PlainOwnOn');
        Keys.Add('Cells.Cell1');
        Keys.Add('Linked.row');
        Keys.Add('Linked.Qty');
        Keys.Add('Linked.Plain');
        Keys.Add('Linked.PlainOwnOn');
        Keys.Add('Linked.Cell1');
        foreach Name in Keys do begin
            Read := TrySrcHost(Host, Name, Result);
            ObserveRead(Observer, Name, Read, Result);
        end;
    end;

    [TryFunction]
    local procedure TrySrcHost(var Host: TestPage "LT RHP Src Host"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'HostNo':
                Result := Format(Host.HostNo.Editable());
            'HostPlain':
                Result := Format(Host.HostPlain.Editable());
            'Cells.row':
                Result := Host.Cells."No.".Value();
            'Cells.Qty':
                Result := Format(Host.Cells.Qty.Editable());
            'Cells.Plain':
                Result := Format(Host.Cells.Plain.Editable());
            'Cells.PlainOwnOn':
                Result := Format(Host.Cells.PlainOwnOn.Editable());
            'Cells.Cell1':
                Result := Format(Host.Cells.Cell1.Editable());
            'Linked.row':
                Result := Host.Linked."No.".Value();
            'Linked.Qty':
                Result := Format(Host.Linked.Qty.Editable());
            'Linked.Plain':
                Result := Format(Host.Linked.Plain.Editable());
            'Linked.PlainOwnOn':
                Result := Format(Host.Linked.PlainOwnOn.Editable());
            'Linked.Cell1':
                Result := Format(Host.Linked.Cell1.Editable());
            'Cells.next':
                Result := Format(Host.Cells.Next());
            'Linked.next':
                Result := Format(Host.Linked.Next());
            'open:OpenEdit':
                Host.OpenEdit();
            'open:OpenView':
                Host.OpenView();
            'open:OpenNew':
                Host.OpenNew();
            'close':
                Host.Close();
        end;
    end;

    local procedure ObserveRoDocHost(var Host: TestPage "LT RHP RO Doc Host"; var Observer: Codeunit "Probe Observer")
    var
        Keys: List of [Text];
        Name: Text;
        Result: Text;
        Read: Boolean;
    begin
        Keys.Add('HostNo');
        Keys.Add('HostPlain');
        Keys.Add('Linked.row');
        Keys.Add('Linked.Qty');
        Keys.Add('Linked.Plain');
        Keys.Add('Linked.PlainOwnOn');
        Keys.Add('Linked.Cell1');
        foreach Name in Keys do begin
            Read := TryRoDocHost(Host, Name, Result);
            ObserveRead(Observer, Name, Read, Result);
        end;
    end;

    [TryFunction]
    local procedure TryRoDocHost(var Host: TestPage "LT RHP RO Doc Host"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'HostNo':
                Result := Format(Host.HostNo.Editable());
            'HostPlain':
                Result := Format(Host.HostPlain.Editable());
            'Linked.row':
                Result := Host.Linked."No.".Value();
            'Linked.Qty':
                Result := Format(Host.Linked.Qty.Editable());
            'Linked.Plain':
                Result := Format(Host.Linked.Plain.Editable());
            'Linked.PlainOwnOn':
                Result := Format(Host.Linked.PlainOwnOn.Editable());
            'Linked.Cell1':
                Result := Format(Host.Linked.Cell1.Editable());
            'Linked.next':
                Result := Format(Host.Linked.Next());
            'open:OpenEdit':
                Host.OpenEdit();
            'open:OpenView':
                Host.OpenView();
            'open:OpenNew':
                Host.OpenNew();
            'close':
                Host.Close();
        end;
    end;

    local procedure ObserveDocHost(var Host: TestPage "LT RHP Doc Host"; var Observer: Codeunit "Probe Observer")
    var
        Keys: List of [Text];
        Name: Text;
        Result: Text;
        Read: Boolean;
    begin
        Keys.Add('HostNo');
        Keys.Add('HostPlain');
        Keys.Add('Linked.row');
        Keys.Add('Linked.Qty');
        Keys.Add('Linked.Plain');
        Keys.Add('Linked.PlainOwnOn');
        Keys.Add('Linked.Cell1');
        foreach Name in Keys do begin
            Read := TryDocHost(Host, Name, Result);
            ObserveRead(Observer, Name, Read, Result);
        end;
    end;

    [TryFunction]
    local procedure TryDocHost(var Host: TestPage "LT RHP Doc Host"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'HostNo':
                Result := Format(Host.HostNo.Editable());
            'HostPlain':
                Result := Format(Host.HostPlain.Editable());
            'Linked.row':
                Result := Host.Linked."No.".Value();
            'Linked.Qty':
                Result := Format(Host.Linked.Qty.Editable());
            'Linked.Plain':
                Result := Format(Host.Linked.Plain.Editable());
            'Linked.PlainOwnOn':
                Result := Format(Host.Linked.PlainOwnOn.Editable());
            'Linked.Cell1':
                Result := Format(Host.Linked.Cell1.Editable());
            'Linked.next':
                Result := Format(Host.Linked.Next());
            'open:OpenEdit':
                Host.OpenEdit();
            'open:OpenView':
                Host.OpenView();
            'open:OpenNew':
                Host.OpenNew();
            'close':
                Host.Close();
        end;
    end;

    local procedure ObserveRoPlusHost(var Host: TestPage "LT RHP RO ListPlus Host"; var Observer: Codeunit "Probe Observer")
    var
        Keys: List of [Text];
        Name: Text;
        Result: Text;
        Read: Boolean;
    begin
        Keys.Add('HostNo');
        Keys.Add('HostPlain');
        Keys.Add('Linked.row');
        Keys.Add('Linked.Qty');
        Keys.Add('Linked.Plain');
        Keys.Add('Linked.PlainOwnOn');
        Keys.Add('Linked.Cell1');
        foreach Name in Keys do begin
            Read := TryRoPlusHost(Host, Name, Result);
            ObserveRead(Observer, Name, Read, Result);
        end;
    end;

    [TryFunction]
    local procedure TryRoPlusHost(var Host: TestPage "LT RHP RO ListPlus Host"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'HostNo':
                Result := Format(Host.HostNo.Editable());
            'HostPlain':
                Result := Format(Host.HostPlain.Editable());
            'Linked.row':
                Result := Host.Linked."No.".Value();
            'Linked.Qty':
                Result := Format(Host.Linked.Qty.Editable());
            'Linked.Plain':
                Result := Format(Host.Linked.Plain.Editable());
            'Linked.PlainOwnOn':
                Result := Format(Host.Linked.PlainOwnOn.Editable());
            'Linked.Cell1':
                Result := Format(Host.Linked.Cell1.Editable());
            'Linked.next':
                Result := Format(Host.Linked.Next());
            'open:OpenEdit':
                Host.OpenEdit();
            'open:OpenView':
                Host.OpenView();
            'open:OpenNew':
                Host.OpenNew();
            'close':
                Host.Close();
        end;
    end;

    local procedure ObservePlusHost(var Host: TestPage "LT RHP ListPlus Host"; var Observer: Codeunit "Probe Observer")
    var
        Keys: List of [Text];
        Name: Text;
        Result: Text;
        Read: Boolean;
    begin
        Keys.Add('HostNo');
        Keys.Add('HostPlain');
        Keys.Add('Linked.row');
        Keys.Add('Linked.Qty');
        Keys.Add('Linked.Plain');
        Keys.Add('Linked.PlainOwnOn');
        Keys.Add('Linked.Cell1');
        foreach Name in Keys do begin
            Read := TryPlusHost(Host, Name, Result);
            ObserveRead(Observer, Name, Read, Result);
        end;
    end;

    [TryFunction]
    local procedure TryPlusHost(var Host: TestPage "LT RHP ListPlus Host"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'HostNo':
                Result := Format(Host.HostNo.Editable());
            'HostPlain':
                Result := Format(Host.HostPlain.Editable());
            'Linked.row':
                Result := Host.Linked."No.".Value();
            'Linked.Qty':
                Result := Format(Host.Linked.Qty.Editable());
            'Linked.Plain':
                Result := Format(Host.Linked.Plain.Editable());
            'Linked.PlainOwnOn':
                Result := Format(Host.Linked.PlainOwnOn.Editable());
            'Linked.Cell1':
                Result := Format(Host.Linked.Cell1.Editable());
            'Linked.next':
                Result := Format(Host.Linked.Next());
            'open:OpenEdit':
                Host.OpenEdit();
            'open:OpenView':
                Host.OpenView();
            'open:OpenNew':
                Host.OpenNew();
            'close':
                Host.Close();
        end;
    end;

    local procedure ObserveTrueHost(var Host: TestPage "LT RHP True Host"; var Observer: Codeunit "Probe Observer")
    var
        Keys: List of [Text];
        Name: Text;
        Result: Text;
        Read: Boolean;
    begin
        Keys.Add('HostPlain');
        Keys.Add('Cells.row');
        Keys.Add('Cells.Qty');
        Keys.Add('Cells.Plain');
        Keys.Add('Cells.PlainOwnOn');
        Keys.Add('Cells.Cell1');
        foreach Name in Keys do begin
            Read := TryTrueHost(Host, Name, Result);
            ObserveRead(Observer, Name, Read, Result);
        end;
    end;

    [TryFunction]
    local procedure TryTrueHost(var Host: TestPage "LT RHP True Host"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'HostPlain':
                Result := Format(Host.HostPlain.Editable());
            'Cells.row':
                Result := Host.Cells."No.".Value();
            'Cells.Qty':
                Result := Format(Host.Cells.Qty.Editable());
            'Cells.Plain':
                Result := Format(Host.Cells.Plain.Editable());
            'Cells.PlainOwnOn':
                Result := Format(Host.Cells.PlainOwnOn.Editable());
            'Cells.Cell1':
                Result := Format(Host.Cells.Cell1.Editable());
            'Cells.next':
                Result := Format(Host.Cells.Next());
            'open:OpenEdit':
                Host.OpenEdit();
            'open:OpenView':
                Host.OpenView();
            'open:OpenNew':
                Host.OpenNew();
            'close':
                Host.Close();
        end;
    end;

    local procedure ObserveRoPropHost(var Host: TestPage "LT RHP RO Prop Host"; var Observer: Codeunit "Probe Observer")
    var
        Keys: List of [Text];
        Name: Text;
        Result: Text;
        Read: Boolean;
    begin
        Keys.Add('HostPlain');
        Keys.Add('Cells.row');
        Keys.Add('Cells.Qty');
        Keys.Add('Cells.Plain');
        Keys.Add('Cells.PlainOwnOn');
        Keys.Add('Cells.Cell1');
        Keys.Add('Props.row');
        Keys.Add('Props.Qty');
        Keys.Add('Props.QtyEnOff');
        Keys.Add('Props.QtyEdVar');
        Keys.Add('Props.QtyVisVar');
        Keys.Add('Props.Plain');
        Keys.Add('Props.PlainEnOff');
        Keys.Add('Props.PlainEdVar');
        Keys.Add('Props.PlainEnVar');
        Keys.Add('Props.PlainVisVar');
        Keys.Add('Props.PlainTip');
        Keys.Add('Props.PlainCap');
        Keys.Add('Props.PlainAa');
        Keys.Add('CodeCells.row');
        Keys.Add('CodeCells.Qty');
        Keys.Add('CodeCells.Plain');
        Keys.Add('CodeCells.PlainOwnOn');
        Keys.Add('CodeCells.Cell1');
        Keys.Add('RoCells.row');
        Keys.Add('RoCells.Qty');
        Keys.Add('RoCells.Plain');
        Keys.Add('RoCells.PlainOwnOn');
        Keys.Add('RoCells.Cell1');
        Keys.Add('AaCells.row');
        Keys.Add('AaCells.Qty');
        Keys.Add('AaCells.Plain');
        Keys.Add('AaCells.PlainOwnOn');
        Keys.Add('AaCells.Cell1');
        Keys.Add('CapCells.row');
        Keys.Add('CapCells.Qty');
        Keys.Add('CapCells.Plain');
        Keys.Add('CapCells.PlainOwnOn');
        Keys.Add('CapCells.Cell1');
        Keys.Add('UpdCells.row');
        Keys.Add('UpdCells.Qty');
        Keys.Add('UpdCells.Plain');
        Keys.Add('UpdCells.PlainOwnOn');
        Keys.Add('UpdCells.Cell1');
        Keys.Add('VisCells.row');
        Keys.Add('VisCells.Qty');
        Keys.Add('VisCells.Plain');
        Keys.Add('VisCells.PlainOwnOn');
        Keys.Add('VisCells.Cell1');
        Keys.Add('EnOffCells.row');
        Keys.Add('EnOffCells.Qty');
        Keys.Add('EnOffCells.Plain');
        Keys.Add('EnOffCells.PlainOwnOn');
        Keys.Add('EnOffCells.Cell1');
        Keys.Add('EnVarCells.row');
        Keys.Add('EnVarCells.Qty');
        Keys.Add('EnVarCells.Plain');
        Keys.Add('EnVarCells.PlainOwnOn');
        Keys.Add('EnVarCells.Cell1');
        Keys.Add('EdVarCells.row');
        Keys.Add('EdVarCells.Qty');
        Keys.Add('EdVarCells.Plain');
        Keys.Add('EdVarCells.PlainOwnOn');
        Keys.Add('EdVarCells.Cell1');
        Keys.Add('EdOffCells.row');
        Keys.Add('EdOffCells.Qty');
        Keys.Add('EdOffCells.Plain');
        Keys.Add('EdOffCells.PlainOwnOn');
        Keys.Add('EdOffCells.Cell1');
        foreach Name in Keys do begin
            Read := TryRoPropHost(Host, Name, Result);
            ObserveRead(Observer, Name, Read, Result);
        end;
    end;

    [TryFunction]
    local procedure TryRoPropHost(var Host: TestPage "LT RHP RO Prop Host"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'HostPlain':
                Result := Format(Host.HostPlain.Editable());
            'Cells.row':
                Result := Host.Cells."No.".Value();
            'Cells.Qty':
                Result := Format(Host.Cells.Qty.Editable());
            'Cells.Plain':
                Result := Format(Host.Cells.Plain.Editable());
            'Cells.PlainOwnOn':
                Result := Format(Host.Cells.PlainOwnOn.Editable());
            'Cells.Cell1':
                Result := Format(Host.Cells.Cell1.Editable());
            'Props.row':
                Result := Host.Props."No.".Value();
            'Props.Qty':
                Result := Format(Host.Props.Qty.Editable());
            'Props.QtyEnOff':
                Result := Format(Host.Props.QtyEnOff.Editable());
            'Props.QtyEdVar':
                Result := Format(Host.Props.QtyEdVar.Editable());
            'Props.QtyVisVar':
                Result := Format(Host.Props.QtyVisVar.Editable());
            'Props.Plain':
                Result := Format(Host.Props.Plain.Editable());
            'Props.PlainEnOff':
                Result := Format(Host.Props.PlainEnOff.Editable());
            'Props.PlainEdVar':
                Result := Format(Host.Props.PlainEdVar.Editable());
            'Props.PlainEnVar':
                Result := Format(Host.Props.PlainEnVar.Editable());
            'Props.PlainVisVar':
                Result := Format(Host.Props.PlainVisVar.Editable());
            'Props.PlainTip':
                Result := Format(Host.Props.PlainTip.Editable());
            'Props.PlainCap':
                Result := Format(Host.Props.PlainCap.Editable());
            'Props.PlainAa':
                Result := Format(Host.Props.PlainAa.Editable());
            'CodeCells.row':
                Result := Host.CodeCells."No.".Value();
            'CodeCells.Qty':
                Result := Format(Host.CodeCells.Qty.Editable());
            'CodeCells.Plain':
                Result := Format(Host.CodeCells.Plain.Editable());
            'CodeCells.PlainOwnOn':
                Result := Format(Host.CodeCells.PlainOwnOn.Editable());
            'CodeCells.Cell1':
                Result := Format(Host.CodeCells.Cell1.Editable());
            'RoCells.row':
                Result := Host.RoCells."No.".Value();
            'RoCells.Qty':
                Result := Format(Host.RoCells.Qty.Editable());
            'RoCells.Plain':
                Result := Format(Host.RoCells.Plain.Editable());
            'RoCells.PlainOwnOn':
                Result := Format(Host.RoCells.PlainOwnOn.Editable());
            'RoCells.Cell1':
                Result := Format(Host.RoCells.Cell1.Editable());
            'AaCells.row':
                Result := Host.AaCells."No.".Value();
            'AaCells.Qty':
                Result := Format(Host.AaCells.Qty.Editable());
            'AaCells.Plain':
                Result := Format(Host.AaCells.Plain.Editable());
            'AaCells.PlainOwnOn':
                Result := Format(Host.AaCells.PlainOwnOn.Editable());
            'AaCells.Cell1':
                Result := Format(Host.AaCells.Cell1.Editable());
            'CapCells.row':
                Result := Host.CapCells."No.".Value();
            'CapCells.Qty':
                Result := Format(Host.CapCells.Qty.Editable());
            'CapCells.Plain':
                Result := Format(Host.CapCells.Plain.Editable());
            'CapCells.PlainOwnOn':
                Result := Format(Host.CapCells.PlainOwnOn.Editable());
            'CapCells.Cell1':
                Result := Format(Host.CapCells.Cell1.Editable());
            'UpdCells.row':
                Result := Host.UpdCells."No.".Value();
            'UpdCells.Qty':
                Result := Format(Host.UpdCells.Qty.Editable());
            'UpdCells.Plain':
                Result := Format(Host.UpdCells.Plain.Editable());
            'UpdCells.PlainOwnOn':
                Result := Format(Host.UpdCells.PlainOwnOn.Editable());
            'UpdCells.Cell1':
                Result := Format(Host.UpdCells.Cell1.Editable());
            'VisCells.row':
                Result := Host.VisCells."No.".Value();
            'VisCells.Qty':
                Result := Format(Host.VisCells.Qty.Editable());
            'VisCells.Plain':
                Result := Format(Host.VisCells.Plain.Editable());
            'VisCells.PlainOwnOn':
                Result := Format(Host.VisCells.PlainOwnOn.Editable());
            'VisCells.Cell1':
                Result := Format(Host.VisCells.Cell1.Editable());
            'EnOffCells.row':
                Result := Host.EnOffCells."No.".Value();
            'EnOffCells.Qty':
                Result := Format(Host.EnOffCells.Qty.Editable());
            'EnOffCells.Plain':
                Result := Format(Host.EnOffCells.Plain.Editable());
            'EnOffCells.PlainOwnOn':
                Result := Format(Host.EnOffCells.PlainOwnOn.Editable());
            'EnOffCells.Cell1':
                Result := Format(Host.EnOffCells.Cell1.Editable());
            'EnVarCells.row':
                Result := Host.EnVarCells."No.".Value();
            'EnVarCells.Qty':
                Result := Format(Host.EnVarCells.Qty.Editable());
            'EnVarCells.Plain':
                Result := Format(Host.EnVarCells.Plain.Editable());
            'EnVarCells.PlainOwnOn':
                Result := Format(Host.EnVarCells.PlainOwnOn.Editable());
            'EnVarCells.Cell1':
                Result := Format(Host.EnVarCells.Cell1.Editable());
            'EdVarCells.row':
                Result := Host.EdVarCells."No.".Value();
            'EdVarCells.Qty':
                Result := Format(Host.EdVarCells.Qty.Editable());
            'EdVarCells.Plain':
                Result := Format(Host.EdVarCells.Plain.Editable());
            'EdVarCells.PlainOwnOn':
                Result := Format(Host.EdVarCells.PlainOwnOn.Editable());
            'EdVarCells.Cell1':
                Result := Format(Host.EdVarCells.Cell1.Editable());
            'EdOffCells.row':
                Result := Host.EdOffCells."No.".Value();
            'EdOffCells.Qty':
                Result := Format(Host.EdOffCells.Qty.Editable());
            'EdOffCells.Plain':
                Result := Format(Host.EdOffCells.Plain.Editable());
            'EdOffCells.PlainOwnOn':
                Result := Format(Host.EdOffCells.PlainOwnOn.Editable());
            'EdOffCells.Cell1':
                Result := Format(Host.EdOffCells.Cell1.Editable());
            'Cells.next':
                Result := Format(Host.Cells.Next());
            'Props.next':
                Result := Format(Host.Props.Next());
            'CodeCells.next':
                Result := Format(Host.CodeCells.Next());
            'RoCells.next':
                Result := Format(Host.RoCells.Next());
            'AaCells.next':
                Result := Format(Host.AaCells.Next());
            'CapCells.next':
                Result := Format(Host.CapCells.Next());
            'UpdCells.next':
                Result := Format(Host.UpdCells.Next());
            'VisCells.next':
                Result := Format(Host.VisCells.Next());
            'EnOffCells.next':
                Result := Format(Host.EnOffCells.Next());
            'EnVarCells.next':
                Result := Format(Host.EnVarCells.Next());
            'EdVarCells.next':
                Result := Format(Host.EdVarCells.Next());
            'EdOffCells.next':
                Result := Format(Host.EdOffCells.Next());
            'open:OpenEdit':
                Host.OpenEdit();
            'open:OpenView':
                Host.OpenView();
            'open:OpenNew':
                Host.OpenNew();
            'close':
                Host.Close();
        end;
    end;

    local procedure ObservePropHost(var Host: TestPage "LT RHP Prop Host"; var Observer: Codeunit "Probe Observer")
    var
        Keys: List of [Text];
        Name: Text;
        Result: Text;
        Read: Boolean;
    begin
        Keys.Add('HostPlain');
        Keys.Add('Cells.row');
        Keys.Add('Cells.Qty');
        Keys.Add('Cells.Plain');
        Keys.Add('Cells.PlainOwnOn');
        Keys.Add('Cells.Cell1');
        Keys.Add('Props.row');
        Keys.Add('Props.Qty');
        Keys.Add('Props.QtyEnOff');
        Keys.Add('Props.QtyEdVar');
        Keys.Add('Props.QtyVisVar');
        Keys.Add('Props.Plain');
        Keys.Add('Props.PlainEnOff');
        Keys.Add('Props.PlainEdVar');
        Keys.Add('Props.PlainEnVar');
        Keys.Add('Props.PlainVisVar');
        Keys.Add('Props.PlainTip');
        Keys.Add('Props.PlainCap');
        Keys.Add('Props.PlainAa');
        Keys.Add('CodeCells.row');
        Keys.Add('CodeCells.Qty');
        Keys.Add('CodeCells.Plain');
        Keys.Add('CodeCells.PlainOwnOn');
        Keys.Add('CodeCells.Cell1');
        Keys.Add('RoCells.row');
        Keys.Add('RoCells.Qty');
        Keys.Add('RoCells.Plain');
        Keys.Add('RoCells.PlainOwnOn');
        Keys.Add('RoCells.Cell1');
        Keys.Add('AaCells.row');
        Keys.Add('AaCells.Qty');
        Keys.Add('AaCells.Plain');
        Keys.Add('AaCells.PlainOwnOn');
        Keys.Add('AaCells.Cell1');
        Keys.Add('CapCells.row');
        Keys.Add('CapCells.Qty');
        Keys.Add('CapCells.Plain');
        Keys.Add('CapCells.PlainOwnOn');
        Keys.Add('CapCells.Cell1');
        Keys.Add('UpdCells.row');
        Keys.Add('UpdCells.Qty');
        Keys.Add('UpdCells.Plain');
        Keys.Add('UpdCells.PlainOwnOn');
        Keys.Add('UpdCells.Cell1');
        Keys.Add('VisCells.row');
        Keys.Add('VisCells.Qty');
        Keys.Add('VisCells.Plain');
        Keys.Add('VisCells.PlainOwnOn');
        Keys.Add('VisCells.Cell1');
        Keys.Add('EnOffCells.row');
        Keys.Add('EnOffCells.Qty');
        Keys.Add('EnOffCells.Plain');
        Keys.Add('EnOffCells.PlainOwnOn');
        Keys.Add('EnOffCells.Cell1');
        Keys.Add('EnVarCells.row');
        Keys.Add('EnVarCells.Qty');
        Keys.Add('EnVarCells.Plain');
        Keys.Add('EnVarCells.PlainOwnOn');
        Keys.Add('EnVarCells.Cell1');
        Keys.Add('EdVarCells.row');
        Keys.Add('EdVarCells.Qty');
        Keys.Add('EdVarCells.Plain');
        Keys.Add('EdVarCells.PlainOwnOn');
        Keys.Add('EdVarCells.Cell1');
        Keys.Add('EdOffCells.row');
        Keys.Add('EdOffCells.Qty');
        Keys.Add('EdOffCells.Plain');
        Keys.Add('EdOffCells.PlainOwnOn');
        Keys.Add('EdOffCells.Cell1');
        foreach Name in Keys do begin
            Read := TryPropHost(Host, Name, Result);
            ObserveRead(Observer, Name, Read, Result);
        end;
    end;

    [TryFunction]
    local procedure TryPropHost(var Host: TestPage "LT RHP Prop Host"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'HostPlain':
                Result := Format(Host.HostPlain.Editable());
            'Cells.row':
                Result := Host.Cells."No.".Value();
            'Cells.Qty':
                Result := Format(Host.Cells.Qty.Editable());
            'Cells.Plain':
                Result := Format(Host.Cells.Plain.Editable());
            'Cells.PlainOwnOn':
                Result := Format(Host.Cells.PlainOwnOn.Editable());
            'Cells.Cell1':
                Result := Format(Host.Cells.Cell1.Editable());
            'Props.row':
                Result := Host.Props."No.".Value();
            'Props.Qty':
                Result := Format(Host.Props.Qty.Editable());
            'Props.QtyEnOff':
                Result := Format(Host.Props.QtyEnOff.Editable());
            'Props.QtyEdVar':
                Result := Format(Host.Props.QtyEdVar.Editable());
            'Props.QtyVisVar':
                Result := Format(Host.Props.QtyVisVar.Editable());
            'Props.Plain':
                Result := Format(Host.Props.Plain.Editable());
            'Props.PlainEnOff':
                Result := Format(Host.Props.PlainEnOff.Editable());
            'Props.PlainEdVar':
                Result := Format(Host.Props.PlainEdVar.Editable());
            'Props.PlainEnVar':
                Result := Format(Host.Props.PlainEnVar.Editable());
            'Props.PlainVisVar':
                Result := Format(Host.Props.PlainVisVar.Editable());
            'Props.PlainTip':
                Result := Format(Host.Props.PlainTip.Editable());
            'Props.PlainCap':
                Result := Format(Host.Props.PlainCap.Editable());
            'Props.PlainAa':
                Result := Format(Host.Props.PlainAa.Editable());
            'CodeCells.row':
                Result := Host.CodeCells."No.".Value();
            'CodeCells.Qty':
                Result := Format(Host.CodeCells.Qty.Editable());
            'CodeCells.Plain':
                Result := Format(Host.CodeCells.Plain.Editable());
            'CodeCells.PlainOwnOn':
                Result := Format(Host.CodeCells.PlainOwnOn.Editable());
            'CodeCells.Cell1':
                Result := Format(Host.CodeCells.Cell1.Editable());
            'RoCells.row':
                Result := Host.RoCells."No.".Value();
            'RoCells.Qty':
                Result := Format(Host.RoCells.Qty.Editable());
            'RoCells.Plain':
                Result := Format(Host.RoCells.Plain.Editable());
            'RoCells.PlainOwnOn':
                Result := Format(Host.RoCells.PlainOwnOn.Editable());
            'RoCells.Cell1':
                Result := Format(Host.RoCells.Cell1.Editable());
            'AaCells.row':
                Result := Host.AaCells."No.".Value();
            'AaCells.Qty':
                Result := Format(Host.AaCells.Qty.Editable());
            'AaCells.Plain':
                Result := Format(Host.AaCells.Plain.Editable());
            'AaCells.PlainOwnOn':
                Result := Format(Host.AaCells.PlainOwnOn.Editable());
            'AaCells.Cell1':
                Result := Format(Host.AaCells.Cell1.Editable());
            'CapCells.row':
                Result := Host.CapCells."No.".Value();
            'CapCells.Qty':
                Result := Format(Host.CapCells.Qty.Editable());
            'CapCells.Plain':
                Result := Format(Host.CapCells.Plain.Editable());
            'CapCells.PlainOwnOn':
                Result := Format(Host.CapCells.PlainOwnOn.Editable());
            'CapCells.Cell1':
                Result := Format(Host.CapCells.Cell1.Editable());
            'UpdCells.row':
                Result := Host.UpdCells."No.".Value();
            'UpdCells.Qty':
                Result := Format(Host.UpdCells.Qty.Editable());
            'UpdCells.Plain':
                Result := Format(Host.UpdCells.Plain.Editable());
            'UpdCells.PlainOwnOn':
                Result := Format(Host.UpdCells.PlainOwnOn.Editable());
            'UpdCells.Cell1':
                Result := Format(Host.UpdCells.Cell1.Editable());
            'VisCells.row':
                Result := Host.VisCells."No.".Value();
            'VisCells.Qty':
                Result := Format(Host.VisCells.Qty.Editable());
            'VisCells.Plain':
                Result := Format(Host.VisCells.Plain.Editable());
            'VisCells.PlainOwnOn':
                Result := Format(Host.VisCells.PlainOwnOn.Editable());
            'VisCells.Cell1':
                Result := Format(Host.VisCells.Cell1.Editable());
            'EnOffCells.row':
                Result := Host.EnOffCells."No.".Value();
            'EnOffCells.Qty':
                Result := Format(Host.EnOffCells.Qty.Editable());
            'EnOffCells.Plain':
                Result := Format(Host.EnOffCells.Plain.Editable());
            'EnOffCells.PlainOwnOn':
                Result := Format(Host.EnOffCells.PlainOwnOn.Editable());
            'EnOffCells.Cell1':
                Result := Format(Host.EnOffCells.Cell1.Editable());
            'EnVarCells.row':
                Result := Host.EnVarCells."No.".Value();
            'EnVarCells.Qty':
                Result := Format(Host.EnVarCells.Qty.Editable());
            'EnVarCells.Plain':
                Result := Format(Host.EnVarCells.Plain.Editable());
            'EnVarCells.PlainOwnOn':
                Result := Format(Host.EnVarCells.PlainOwnOn.Editable());
            'EnVarCells.Cell1':
                Result := Format(Host.EnVarCells.Cell1.Editable());
            'EdVarCells.row':
                Result := Host.EdVarCells."No.".Value();
            'EdVarCells.Qty':
                Result := Format(Host.EdVarCells.Qty.Editable());
            'EdVarCells.Plain':
                Result := Format(Host.EdVarCells.Plain.Editable());
            'EdVarCells.PlainOwnOn':
                Result := Format(Host.EdVarCells.PlainOwnOn.Editable());
            'EdVarCells.Cell1':
                Result := Format(Host.EdVarCells.Cell1.Editable());
            'EdOffCells.row':
                Result := Host.EdOffCells."No.".Value();
            'EdOffCells.Qty':
                Result := Format(Host.EdOffCells.Qty.Editable());
            'EdOffCells.Plain':
                Result := Format(Host.EdOffCells.Plain.Editable());
            'EdOffCells.PlainOwnOn':
                Result := Format(Host.EdOffCells.PlainOwnOn.Editable());
            'EdOffCells.Cell1':
                Result := Format(Host.EdOffCells.Cell1.Editable());
            'Cells.next':
                Result := Format(Host.Cells.Next());
            'Props.next':
                Result := Format(Host.Props.Next());
            'CodeCells.next':
                Result := Format(Host.CodeCells.Next());
            'RoCells.next':
                Result := Format(Host.RoCells.Next());
            'AaCells.next':
                Result := Format(Host.AaCells.Next());
            'CapCells.next':
                Result := Format(Host.CapCells.Next());
            'UpdCells.next':
                Result := Format(Host.UpdCells.Next());
            'VisCells.next':
                Result := Format(Host.VisCells.Next());
            'EnOffCells.next':
                Result := Format(Host.EnOffCells.Next());
            'EnVarCells.next':
                Result := Format(Host.EnVarCells.Next());
            'EdVarCells.next':
                Result := Format(Host.EdVarCells.Next());
            'EdOffCells.next':
                Result := Format(Host.EdOffCells.Next());
            'open:OpenEdit':
                Host.OpenEdit();
            'open:OpenView':
                Host.OpenView();
            'open:OpenNew':
                Host.OpenNew();
            'close':
                Host.Close();
        end;
    end;

    local procedure ObserveRoCodeHost(var Host: TestPage "LT RHP RO Code Host"; var Observer: Codeunit "Probe Observer")
    var
        Keys: List of [Text];
        Name: Text;
        Result: Text;
        Read: Boolean;
    begin
        Keys.Add('HostPlain');
        Keys.Add('Cells.row');
        Keys.Add('Cells.Qty');
        Keys.Add('Cells.Plain');
        Keys.Add('Cells.PlainOwnOn');
        Keys.Add('Cells.Cell1');
        Keys.Add('CardCells.row');
        Keys.Add('CardCells.Qty');
        Keys.Add('CardCells.Plain');
        Keys.Add('CardCells.PlainOwnOn');
        Keys.Add('CardCells.Cell1');
        foreach Name in Keys do begin
            Read := TryRoCodeHost(Host, Name, Result);
            ObserveRead(Observer, Name, Read, Result);
        end;
    end;

    [TryFunction]
    local procedure TryRoCodeHost(var Host: TestPage "LT RHP RO Code Host"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'HostPlain':
                Result := Format(Host.HostPlain.Editable());
            'Cells.row':
                Result := Host.Cells."No.".Value();
            'Cells.Qty':
                Result := Format(Host.Cells.Qty.Editable());
            'Cells.Plain':
                Result := Format(Host.Cells.Plain.Editable());
            'Cells.PlainOwnOn':
                Result := Format(Host.Cells.PlainOwnOn.Editable());
            'Cells.Cell1':
                Result := Format(Host.Cells.Cell1.Editable());
            'CardCells.row':
                Result := Host.CardCells."No.".Value();
            'CardCells.Qty':
                Result := Format(Host.CardCells.Qty.Editable());
            'CardCells.Plain':
                Result := Format(Host.CardCells.Plain.Editable());
            'CardCells.PlainOwnOn':
                Result := Format(Host.CardCells.PlainOwnOn.Editable());
            'CardCells.Cell1':
                Result := Format(Host.CardCells.Cell1.Editable());
            'Cells.next':
                Result := Format(Host.Cells.Next());
            'CardCells.next':
                Result := Format(Host.CardCells.Next());
            'open:OpenEdit':
                Host.OpenEdit();
            'open:OpenView':
                Host.OpenView();
            'open:OpenNew':
                Host.OpenNew();
            'close':
                Host.Close();
        end;
    end;

    [Test]
    [HandlerFunctions('ReadRoPageHandler')]
    procedure PageHandlerRo()
    // CLAIM: Editable() of the host's and its parts' controls, the read-only host run by Page.Run into a PageHandler.
    var
        Host: TestPage "LT RHP RO Host";
        HostPage: Page "LT RHP RO Host";
    begin
        Initialize(1);
        Clear(HandlerObserver);
        StepRo(Host, HostPage, 'PageRun', HandlerObserver);
        HandlerObserver.Expect('Host', 'N');
        HandlerObserver.Expect('Cells', 'C1 NNNN');
        HandlerObserver.Expect('CardCells', 'C1 NNNN');
        HandlerObserver.Verify();
    end;

    [Test]
    procedure VarRunTrapRo()
    // CLAIM: Editable() of the host's and its parts' controls, the read-only host run by a Page variable's Run into a Trap.
    var
        Host: TestPage "LT RHP RO Host";
        HostPage: Page "LT RHP RO Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(1);
        StepRo(Host, HostPage, 'Trap', Observer);
        StepRo(Host, HostPage, 'VarRun', Observer);
        ReadRo(Host, Observer);
        Observer.Expect('Host', 'N');
        Observer.Expect('Cells', 'C1 NNNN');
        Observer.Expect('CardCells', 'C1 NNNN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadRoPageHandler')]
    procedure VarRunHandlerRo()
    // CLAIM: Editable() of the host's and its parts' controls, the read-only host run by a Page variable's Run into a PageHandler.
    var
        Host: TestPage "LT RHP RO Host";
        HostPage: Page "LT RHP RO Host";
    begin
        Initialize(1);
        Clear(HandlerObserver);
        StepRo(Host, HostPage, 'VarRun', HandlerObserver);
        HandlerObserver.Expect('Host', 'N');
        HandlerObserver.Expect('Cells', 'C1 NNNN');
        HandlerObserver.Expect('CardCells', 'C1 NNNN');
        HandlerObserver.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadRoModalHandler')]
    procedure VarRunModalRo()
    // CLAIM: Editable() of the host's and its parts' controls, the read-only host run by a Page variable's RunModal.
    var
        Host: TestPage "LT RHP RO Host";
        HostPage: Page "LT RHP RO Host";
    begin
        Initialize(1);
        Clear(HandlerObserver);
        StepRo(Host, HostPage, 'VarRunModal', HandlerObserver);
        HandlerObserver.Expect('Host', 'N');
        HandlerObserver.Expect('Cells', 'C1 NNNN');
        HandlerObserver.Expect('CardCells', 'C1 NNNN');
        HandlerObserver.Verify();
    end;

    [Test]
    procedure ViewActionRo()
    // CLAIM: Editable() of the host's and its parts' controls, the read-only host opened by OpenEdit, then the View action.
    var
        Host: TestPage "LT RHP RO Host";
        HostPage: Page "LT RHP RO Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(1);
        StepRo(Host, HostPage, 'OpenEdit', Observer);
        StepRo(Host, HostPage, 'View', Observer);
        ReadRo(Host, Observer);
        Observer.Expect('Host', 'N');
        Observer.Expect('Cells', 'C1 NNNN');
        Observer.Expect('CardCells', 'C1 NNNN');
        Observer.Verify();
    end;

    [Test]
    procedure HostReadsRo()
    // CLAIM: Editable() of the host's and its parts' controls, the read-only host opened by OpenEdit, after reads of the host itself.
    var
        Host: TestPage "LT RHP RO Host";
        HostPage: Page "LT RHP RO Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(1);
        StepRo(Host, HostPage, 'OpenEdit', Observer);
        StepRo(Host, HostPage, 'page', Observer);
        ReadRo(Host, Observer);
        Observer.Expect('page', 'NYYHostPlain');
        Observer.Expect('Host', 'N');
        Observer.Expect('Cells', 'C1 NNNN');
        Observer.Expect('CardCells', 'C1 NNNN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadEdPageHandler')]
    procedure PageHandlerEd()
    // CLAIM: Editable() of the host's and its parts' controls, the editable host run by Page.Run into a PageHandler.
    var
        Host: TestPage "LT RHP Host";
        HostPage: Page "LT RHP Host";
    begin
        Initialize(1);
        Clear(HandlerObserver);
        StepEd(Host, HostPage, 'PageRun', HandlerObserver);
        HandlerObserver.Expect('Host', 'Y');
        HandlerObserver.Expect('Cells', 'C1 YYYY');
        HandlerObserver.Expect('CardCells', 'C1 YYYY');
        HandlerObserver.Verify();
    end;

    [Test]
    procedure VarRunTrapEd()
    // CLAIM: Editable() of the host's and its parts' controls, the editable host run by a Page variable's Run into a Trap.
    var
        Host: TestPage "LT RHP Host";
        HostPage: Page "LT RHP Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(1);
        StepEd(Host, HostPage, 'Trap', Observer);
        StepEd(Host, HostPage, 'VarRun', Observer);
        ReadEd(Host, Observer);
        Observer.Expect('Host', 'Y');
        Observer.Expect('Cells', 'C1 YYYY');
        Observer.Expect('CardCells', 'C1 YYYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadEdPageHandler')]
    procedure VarRunHandlerEd()
    // CLAIM: Editable() of the host's and its parts' controls, the editable host run by a Page variable's Run into a PageHandler.
    var
        Host: TestPage "LT RHP Host";
        HostPage: Page "LT RHP Host";
    begin
        Initialize(1);
        Clear(HandlerObserver);
        StepEd(Host, HostPage, 'VarRun', HandlerObserver);
        HandlerObserver.Expect('Host', 'Y');
        HandlerObserver.Expect('Cells', 'C1 YYYY');
        HandlerObserver.Expect('CardCells', 'C1 YYYY');
        HandlerObserver.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadEdModalHandler')]
    procedure VarRunModalEd()
    // CLAIM: Editable() of the host's and its parts' controls, the editable host run by a Page variable's RunModal.
    var
        Host: TestPage "LT RHP Host";
        HostPage: Page "LT RHP Host";
    begin
        Initialize(1);
        Clear(HandlerObserver);
        StepEd(Host, HostPage, 'VarRunModal', HandlerObserver);
        HandlerObserver.Expect('Host', 'Y');
        HandlerObserver.Expect('Cells', 'C1 YYYY');
        HandlerObserver.Expect('CardCells', 'C1 YYYY');
        HandlerObserver.Verify();
    end;

    [Test]
    procedure ViewActionEd()
    // CLAIM: Editable() of the host's and its parts' controls, the editable host opened by OpenEdit, then the View action.
    var
        Host: TestPage "LT RHP Host";
        HostPage: Page "LT RHP Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(1);
        StepEd(Host, HostPage, 'OpenEdit', Observer);
        StepEd(Host, HostPage, 'View', Observer);
        ReadEd(Host, Observer);
        Observer.Expect('Host', 'Y');
        Observer.Expect('Cells', 'C1 NYYY');
        Observer.Expect('CardCells', 'C1 NYYY');
        Observer.Verify();
    end;

    [Test]
    procedure HostReadsEd()
    // CLAIM: Editable() of the host's and its parts' controls, the editable host opened by OpenEdit, after reads of the host itself.
    var
        Host: TestPage "LT RHP Host";
        HostPage: Page "LT RHP Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(1);
        StepEd(Host, HostPage, 'OpenEdit', Observer);
        StepEd(Host, HostPage, 'page', Observer);
        ReadEd(Host, Observer);
        Observer.Expect('page', 'YYYHostPlain');
        Observer.Expect('Host', 'Y');
        Observer.Expect('Cells', 'C1 YYYY');
        Observer.Expect('CardCells', 'C1 YYYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadRoSrcPageHandler')]
    procedure PageHandlerRoSrc()
    // CLAIM: Editable() of the host's and its parts' controls, the read-only host over a table run by Page.Run into a PageHandler.
    var
        Host: TestPage "LT RHP RO Src Host";
        HostPage: Page "LT RHP RO Src Host";
    begin
        Initialize(1);
        Clear(HandlerObserver);
        StepRoSrc(Host, HostPage, 'PageRun', HandlerObserver);
        HandlerObserver.Expect('Host', 'NNH1');
        HandlerObserver.Expect('Cells', 'C1 NNNN');
        HandlerObserver.Expect('Linked', 'C1 NNNN');
        HandlerObserver.Verify();
    end;

    [Test]
    procedure VarRunTrapRoSrc()
    // CLAIM: Editable() of the host's and its parts' controls, the read-only host over a table run by a Page variable's Run into a Trap.
    var
        Host: TestPage "LT RHP RO Src Host";
        HostPage: Page "LT RHP RO Src Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(1);
        StepRoSrc(Host, HostPage, 'Trap', Observer);
        StepRoSrc(Host, HostPage, 'VarRun', Observer);
        ReadRoSrc(Host, Observer);
        Observer.Expect('Host', 'NNH1');
        Observer.Expect('Cells', 'C1 NNNN');
        Observer.Expect('Linked', 'C1 NNNN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadRoSrcPageHandler')]
    procedure VarRunHandlerRoSrc()
    // CLAIM: Editable() of the host's and its parts' controls, the read-only host over a table run by a Page variable's Run into a PageHandler.
    var
        Host: TestPage "LT RHP RO Src Host";
        HostPage: Page "LT RHP RO Src Host";
    begin
        Initialize(1);
        Clear(HandlerObserver);
        StepRoSrc(Host, HostPage, 'VarRun', HandlerObserver);
        HandlerObserver.Expect('Host', 'NNH1');
        HandlerObserver.Expect('Cells', 'C1 NNNN');
        HandlerObserver.Expect('Linked', 'C1 NNNN');
        HandlerObserver.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadRoSrcModalHandler')]
    procedure VarRunModalRoSrc()
    // CLAIM: Editable() of the host's and its parts' controls, the read-only host over a table run by a Page variable's RunModal.
    var
        Host: TestPage "LT RHP RO Src Host";
        HostPage: Page "LT RHP RO Src Host";
    begin
        Initialize(1);
        Clear(HandlerObserver);
        StepRoSrc(Host, HostPage, 'VarRunModal', HandlerObserver);
        HandlerObserver.Expect('Host', 'NNH1');
        HandlerObserver.Expect('Cells', 'C1 NNNN');
        HandlerObserver.Expect('Linked', 'C1 NNNN');
        HandlerObserver.Verify();
    end;

    [Test]
    procedure ViewActionRoSrc()
    // CLAIM: Editable() of the host's and its parts' controls, the read-only host over a table opened by OpenEdit, then the View action.
    var
        Host: TestPage "LT RHP RO Src Host";
        HostPage: Page "LT RHP RO Src Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(1);
        StepRoSrc(Host, HostPage, 'OpenEdit', Observer);
        StepRoSrc(Host, HostPage, 'View', Observer);
        ReadRoSrc(Host, Observer);
        Observer.Expect('Host', 'NNH1');
        Observer.Expect('Cells', 'C1 NNNN');
        Observer.Expect('Linked', 'C1 NNNN');
        Observer.Verify();
    end;

    [Test]
    procedure HostReadsRoSrc()
    // CLAIM: Editable() of the host's and its parts' controls, the read-only host over a table opened by OpenEdit, after reads of the host itself.
    var
        Host: TestPage "LT RHP RO Src Host";
        HostPage: Page "LT RHP RO Src Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(1);
        StepRoSrc(Host, HostPage, 'OpenEdit', Observer);
        StepRoSrc(Host, HostPage, 'page', Observer);
        ReadRoSrc(Host, Observer);
        Observer.Expect('page', 'NYYHostPlain');
        Observer.Expect('Host', 'NNH1');
        Observer.Expect('Cells', 'C1 NNNN');
        Observer.Expect('Linked', 'C1 NNNN');
        Observer.Verify();
    end;

    [Test]
    procedure NoRowRoSrc()
    // CLAIM: Editable() of the host's and its parts' controls, the read-only host over a table opened by OpenEdit on no row.
    var
        Host: TestPage "LT RHP RO Src Host";
        HostPage: Page "LT RHP RO Src Host";
        Observer: Codeunit "Probe Observer";
        Head: Record "LT SPNB Header";
    begin
        Initialize(1);
        Head.DeleteAll();
        StepRoSrc(Host, HostPage, 'OpenEdit', Observer);
        ReadRoSrc(Host, Observer);
        Observer.Expect('Host', 'NN');
        Observer.Expect('Cells', 'C1 NNNN');
        Observer.Expect('Linked', ' NNNN');
        Observer.Verify();
    end;

    [Test]
    procedure NextRoSrc()
    // CLAIM: Editable() of the host's and its parts' controls, the read-only host over a table opened by OpenEdit, after Next().
    var
        Host: TestPage "LT RHP RO Src Host";
        HostPage: Page "LT RHP RO Src Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(1);
        AddHead('H2');
        StepRoSrc(Host, HostPage, 'OpenEdit', Observer);
        StepRoSrc(Host, HostPage, 'Next', Observer);
        ReadRoSrc(Host, Observer);
        Observer.Expect('Next', 'Yes');
        Observer.Expect('Host', 'NNH2');
        Observer.Expect('Cells', 'C1 NNNN');
        Observer.Expect('Linked', 'C2 NNNN');
        Observer.Verify();
    end;

    [Test]
    procedure GoToKeyRoSrc()
    // CLAIM: Editable() of the host's and its parts' controls, the read-only host over a table opened by OpenEdit, after GoToKey.
    var
        Host: TestPage "LT RHP RO Src Host";
        HostPage: Page "LT RHP RO Src Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(1);
        AddHead('H2');
        StepRoSrc(Host, HostPage, 'OpenEdit', Observer);
        StepRoSrc(Host, HostPage, 'GoToKey', Observer);
        ReadRoSrc(Host, Observer);
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('Host', 'NNH2');
        Observer.Expect('Cells', 'C1 NNNN');
        Observer.Expect('Linked', 'C2 NNNN');
        Observer.Verify();
    end;

    [Test]
    procedure FilteredRoSrc()
    // CLAIM: Editable() of the host's and its parts' controls, the read-only host over a table opened by OpenEdit, after a filter the test sets.
    var
        Host: TestPage "LT RHP RO Src Host";
        HostPage: Page "LT RHP RO Src Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(1);
        AddHead('H2');
        StepRoSrc(Host, HostPage, 'OpenEdit', Observer);
        StepRoSrc(Host, HostPage, 'Filter', Observer);
        ReadRoSrc(Host, Observer);
        Observer.Expect('Host', 'NNH2');
        Observer.Expect('Cells', 'C1 NNNN');
        Observer.Expect('Linked', 'C2 NNNN');
        Observer.Verify();
    end;

    [Test]
    procedure RunRecordTrapRoSrc()
    // CLAIM: Editable() of the host's and its parts' controls, the read-only host over a table run by Page.Run with a record into a Trap.
    var
        Host: TestPage "LT RHP RO Src Host";
        HostPage: Page "LT RHP RO Src Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(1);
        StepRoSrc(Host, HostPage, 'Trap', Observer);
        StepRoSrc(Host, HostPage, 'RunRecord', Observer);
        ReadRoSrc(Host, Observer);
        Observer.Expect('Host', 'NNH1');
        Observer.Expect('Cells', 'C1 NNNN');
        Observer.Expect('Linked', 'C1 NNNN');
        Observer.Verify();
    end;

    [Test]
    procedure SetRecordRunTrapRoSrc()
    // CLAIM: Editable() of the host's and its parts' controls, the read-only host over a table run by a Page variable's SetRecord and Run into a Trap.
    var
        Host: TestPage "LT RHP RO Src Host";
        HostPage: Page "LT RHP RO Src Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(1);
        StepRoSrc(Host, HostPage, 'SetRecord', Observer);
        StepRoSrc(Host, HostPage, 'Trap', Observer);
        StepRoSrc(Host, HostPage, 'VarRun', Observer);
        ReadRoSrc(Host, Observer);
        Observer.Expect('Host', 'NNH1');
        Observer.Expect('Cells', 'C1 NNNN');
        Observer.Expect('Linked', 'C1 NNNN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadEdSrcPageHandler')]
    procedure PageHandlerEdSrc()
    // CLAIM: Editable() of the host's and its parts' controls, the editable host over a table run by Page.Run into a PageHandler.
    var
        Host: TestPage "LT RHP Src Host";
        HostPage: Page "LT RHP Src Host";
    begin
        Initialize(1);
        Clear(HandlerObserver);
        StepEdSrc(Host, HostPage, 'PageRun', HandlerObserver);
        HandlerObserver.Expect('Host', 'YYH1');
        HandlerObserver.Expect('Cells', 'C1 YYYY');
        HandlerObserver.Expect('Linked', 'C1 YYYY');
        HandlerObserver.Verify();
    end;

    [Test]
    procedure VarRunTrapEdSrc()
    // CLAIM: Editable() of the host's and its parts' controls, the editable host over a table run by a Page variable's Run into a Trap.
    var
        Host: TestPage "LT RHP Src Host";
        HostPage: Page "LT RHP Src Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(1);
        StepEdSrc(Host, HostPage, 'Trap', Observer);
        StepEdSrc(Host, HostPage, 'VarRun', Observer);
        ReadEdSrc(Host, Observer);
        Observer.Expect('Host', 'YYH1');
        Observer.Expect('Cells', 'C1 YYYY');
        Observer.Expect('Linked', 'C1 YYYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadEdSrcPageHandler')]
    procedure VarRunHandlerEdSrc()
    // CLAIM: Editable() of the host's and its parts' controls, the editable host over a table run by a Page variable's Run into a PageHandler.
    var
        Host: TestPage "LT RHP Src Host";
        HostPage: Page "LT RHP Src Host";
    begin
        Initialize(1);
        Clear(HandlerObserver);
        StepEdSrc(Host, HostPage, 'VarRun', HandlerObserver);
        HandlerObserver.Expect('Host', 'YYH1');
        HandlerObserver.Expect('Cells', 'C1 YYYY');
        HandlerObserver.Expect('Linked', 'C1 YYYY');
        HandlerObserver.Verify();
    end;

    [Test]
    [HandlerFunctions('ReadEdSrcModalHandler')]
    procedure VarRunModalEdSrc()
    // CLAIM: Editable() of the host's and its parts' controls, the editable host over a table run by a Page variable's RunModal.
    var
        Host: TestPage "LT RHP Src Host";
        HostPage: Page "LT RHP Src Host";
    begin
        Initialize(1);
        Clear(HandlerObserver);
        StepEdSrc(Host, HostPage, 'VarRunModal', HandlerObserver);
        HandlerObserver.Expect('Host', 'YYH1');
        HandlerObserver.Expect('Cells', 'C1 YYYY');
        HandlerObserver.Expect('Linked', 'C1 YYYY');
        HandlerObserver.Verify();
    end;

    [Test]
    procedure ViewActionEdSrc()
    // CLAIM: Editable() of the host's and its parts' controls, the editable host over a table opened by OpenEdit, then the View action.
    var
        Host: TestPage "LT RHP Src Host";
        HostPage: Page "LT RHP Src Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(1);
        StepEdSrc(Host, HostPage, 'OpenEdit', Observer);
        StepEdSrc(Host, HostPage, 'View', Observer);
        ReadEdSrc(Host, Observer);
        Observer.Expect('Host', 'YNH1');
        Observer.Expect('Cells', 'C1 NYYY');
        Observer.Expect('Linked', 'C1 NYYY');
        Observer.Verify();
    end;

    [Test]
    procedure HostReadsEdSrc()
    // CLAIM: Editable() of the host's and its parts' controls, the editable host over a table opened by OpenEdit, after reads of the host itself.
    var
        Host: TestPage "LT RHP Src Host";
        HostPage: Page "LT RHP Src Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(1);
        StepEdSrc(Host, HostPage, 'OpenEdit', Observer);
        StepEdSrc(Host, HostPage, 'page', Observer);
        ReadEdSrc(Host, Observer);
        Observer.Expect('page', 'YYYHostPlain');
        Observer.Expect('Host', 'YYH1');
        Observer.Expect('Cells', 'C1 YYYY');
        Observer.Expect('Linked', 'C1 YYYY');
        Observer.Verify();
    end;

    [Test]
    procedure NoRowEdSrc()
    // CLAIM: Editable() of the host's and its parts' controls, the editable host over a table opened by OpenEdit on no row.
    var
        Host: TestPage "LT RHP Src Host";
        HostPage: Page "LT RHP Src Host";
        Observer: Codeunit "Probe Observer";
        Head: Record "LT SPNB Header";
    begin
        Initialize(1);
        Head.DeleteAll();
        StepEdSrc(Host, HostPage, 'OpenEdit', Observer);
        ReadEdSrc(Host, Observer);
        Observer.Expect('Host', 'YN');
        Observer.Expect('Cells', 'C1 YYYY');
        Observer.Expect('Linked', ' YYYY');
        Observer.Verify();
    end;

    [Test]
    procedure NextEdSrc()
    // CLAIM: Editable() of the host's and its parts' controls, the editable host over a table opened by OpenEdit, after Next().
    var
        Host: TestPage "LT RHP Src Host";
        HostPage: Page "LT RHP Src Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(1);
        AddHead('H2');
        StepEdSrc(Host, HostPage, 'OpenEdit', Observer);
        StepEdSrc(Host, HostPage, 'Next', Observer);
        ReadEdSrc(Host, Observer);
        Observer.Expect('Next', 'Yes');
        Observer.Expect('Host', 'YYH2');
        Observer.Expect('Cells', 'C1 YYYY');
        Observer.Expect('Linked', 'C2 YYYY');
        Observer.Verify();
    end;

    [Test]
    procedure GoToKeyEdSrc()
    // CLAIM: Editable() of the host's and its parts' controls, the editable host over a table opened by OpenEdit, after GoToKey.
    var
        Host: TestPage "LT RHP Src Host";
        HostPage: Page "LT RHP Src Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(1);
        AddHead('H2');
        StepEdSrc(Host, HostPage, 'OpenEdit', Observer);
        StepEdSrc(Host, HostPage, 'GoToKey', Observer);
        ReadEdSrc(Host, Observer);
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('Host', 'YYH2');
        Observer.Expect('Cells', 'C1 YYYY');
        Observer.Expect('Linked', 'C2 YYYY');
        Observer.Verify();
    end;

    [Test]
    procedure FilteredEdSrc()
    // CLAIM: Editable() of the host's and its parts' controls, the editable host over a table opened by OpenEdit, after a filter the test sets.
    var
        Host: TestPage "LT RHP Src Host";
        HostPage: Page "LT RHP Src Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(1);
        AddHead('H2');
        StepEdSrc(Host, HostPage, 'OpenEdit', Observer);
        StepEdSrc(Host, HostPage, 'Filter', Observer);
        ReadEdSrc(Host, Observer);
        Observer.Expect('Host', 'YYH2');
        Observer.Expect('Cells', 'C1 YYYY');
        Observer.Expect('Linked', 'C2 YYYY');
        Observer.Verify();
    end;

    [Test]
    procedure RunRecordTrapEdSrc()
    // CLAIM: Editable() of the host's and its parts' controls, the editable host over a table run by Page.Run with a record into a Trap.
    var
        Host: TestPage "LT RHP Src Host";
        HostPage: Page "LT RHP Src Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(1);
        StepEdSrc(Host, HostPage, 'Trap', Observer);
        StepEdSrc(Host, HostPage, 'RunRecord', Observer);
        ReadEdSrc(Host, Observer);
        Observer.Expect('Host', 'YYH1');
        Observer.Expect('Cells', 'C1 YYYY');
        Observer.Expect('Linked', 'C1 YYYY');
        Observer.Verify();
    end;

    [Test]
    procedure SetRecordRunTrapEdSrc()
    // CLAIM: Editable() of the host's and its parts' controls, the editable host over a table run by a Page variable's SetRecord and Run into a Trap.
    var
        Host: TestPage "LT RHP Src Host";
        HostPage: Page "LT RHP Src Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(1);
        StepEdSrc(Host, HostPage, 'SetRecord', Observer);
        StepEdSrc(Host, HostPage, 'Trap', Observer);
        StepEdSrc(Host, HostPage, 'VarRun', Observer);
        ReadEdSrc(Host, Observer);
        Observer.Expect('Host', 'YYH1');
        Observer.Expect('Cells', 'C1 YYYY');
        Observer.Expect('Linked', 'C1 YYYY');
        Observer.Verify();
    end;

    [PageHandler]
    procedure ReadRoPageHandler(var Host: TestPage "LT RHP RO Host")
    begin
        ReadRo(Host, HandlerObserver);
    end;

    [ModalPageHandler]
    procedure ReadRoModalHandler(var Host: TestPage "LT RHP RO Host")
    begin
        ReadRo(Host, HandlerObserver);
    end;

    [PageHandler]
    procedure ReadEdPageHandler(var Host: TestPage "LT RHP Host")
    begin
        ReadEd(Host, HandlerObserver);
    end;

    [ModalPageHandler]
    procedure ReadEdModalHandler(var Host: TestPage "LT RHP Host")
    begin
        ReadEd(Host, HandlerObserver);
    end;

    [PageHandler]
    procedure ReadRoSrcPageHandler(var Host: TestPage "LT RHP RO Src Host")
    begin
        ReadRoSrc(Host, HandlerObserver);
    end;

    [ModalPageHandler]
    procedure ReadRoSrcModalHandler(var Host: TestPage "LT RHP RO Src Host")
    begin
        ReadRoSrc(Host, HandlerObserver);
    end;

    [PageHandler]
    procedure ReadEdSrcPageHandler(var Host: TestPage "LT RHP Src Host")
    begin
        ReadEdSrc(Host, HandlerObserver);
    end;

    [ModalPageHandler]
    procedure ReadEdSrcModalHandler(var Host: TestPage "LT RHP Src Host")
    begin
        ReadEdSrc(Host, HandlerObserver);
    end;

    [TryFunction]
    local procedure TryRoStep(var Host: TestPage "LT RHP RO Host"; var HostPage: Page "LT RHP RO Host"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'PageRun':
                Page.Run(Page::"LT RHP RO Host");
            'Trap':
                Host.Trap();
            'VarRun':
                HostPage.Run();
            'VarRunModal':
                HostPage.RunModal();
            'OpenEdit':
                Host.OpenEdit();
            'View':
                Host.View().Invoke();
            'page':
                Result := L(Host.Editable()) + L(Host.HostPlain.Visible()) + L(Host.HostPlain.Enabled()) + Host.HostPlain.Caption();
        end;
    end;

    local procedure StepRo(var Host: TestPage "LT RHP RO Host"; var HostPage: Page "LT RHP RO Host"; What: Text; var Observer: Codeunit "Probe Observer")
    var
        Result: Text;
    begin
        if not TryRoStep(Host, HostPage, What, Result) then
            Observer.ObserveError(What + '-err')
        else
            if Result <> '' then
                Observer.Observe(What, Result);
    end;

    [TryFunction]
    local procedure TryRoHost(var Host: TestPage "LT RHP RO Host"; var Result: Text)
    begin
        Result := L(Host.HostPlain.Editable());
    end;
    [TryFunction]
    local procedure TryRoCells(var Host: TestPage "LT RHP RO Host"; var Result: Text)
    begin
        Result := Host.Cells."No.".Value() + ' ' + L(Host.Cells.Qty.Editable()) + L(Host.Cells.Plain.Editable()) + L(Host.Cells.PlainOwnOn.Editable()) + L(Host.Cells.Cell1.Editable());
    end;
    [TryFunction]
    local procedure TryRoCardCells(var Host: TestPage "LT RHP RO Host"; var Result: Text)
    begin
        Result := Host.CardCells."No.".Value() + ' ' + L(Host.CardCells.Qty.Editable()) + L(Host.CardCells.Plain.Editable()) + L(Host.CardCells.PlainOwnOn.Editable()) + L(Host.CardCells.Cell1.Editable());
    end;
    local procedure ReadRo(var Host: TestPage "LT RHP RO Host"; var Observer: Codeunit "Probe Observer")
    var
        Result: Text;
    begin
        if TryRoHost(Host, Result) then
            Observer.Observe('Host', Result)
        else
            Observer.ObserveError('Host-err');
        if TryRoCells(Host, Result) then
            Observer.Observe('Cells', Result)
        else
            Observer.ObserveError('Cells-err');
        if TryRoCardCells(Host, Result) then
            Observer.Observe('CardCells', Result)
        else
            Observer.ObserveError('CardCells-err');
    end;

    [TryFunction]
    local procedure TryEdStep(var Host: TestPage "LT RHP Host"; var HostPage: Page "LT RHP Host"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'PageRun':
                Page.Run(Page::"LT RHP Host");
            'Trap':
                Host.Trap();
            'VarRun':
                HostPage.Run();
            'VarRunModal':
                HostPage.RunModal();
            'OpenEdit':
                Host.OpenEdit();
            'View':
                Host.View().Invoke();
            'page':
                Result := L(Host.Editable()) + L(Host.HostPlain.Visible()) + L(Host.HostPlain.Enabled()) + Host.HostPlain.Caption();
        end;
    end;

    local procedure StepEd(var Host: TestPage "LT RHP Host"; var HostPage: Page "LT RHP Host"; What: Text; var Observer: Codeunit "Probe Observer")
    var
        Result: Text;
    begin
        if not TryEdStep(Host, HostPage, What, Result) then
            Observer.ObserveError(What + '-err')
        else
            if Result <> '' then
                Observer.Observe(What, Result);
    end;

    [TryFunction]
    local procedure TryEdHost(var Host: TestPage "LT RHP Host"; var Result: Text)
    begin
        Result := L(Host.HostPlain.Editable());
    end;
    [TryFunction]
    local procedure TryEdCells(var Host: TestPage "LT RHP Host"; var Result: Text)
    begin
        Result := Host.Cells."No.".Value() + ' ' + L(Host.Cells.Qty.Editable()) + L(Host.Cells.Plain.Editable()) + L(Host.Cells.PlainOwnOn.Editable()) + L(Host.Cells.Cell1.Editable());
    end;
    [TryFunction]
    local procedure TryEdCardCells(var Host: TestPage "LT RHP Host"; var Result: Text)
    begin
        Result := Host.CardCells."No.".Value() + ' ' + L(Host.CardCells.Qty.Editable()) + L(Host.CardCells.Plain.Editable()) + L(Host.CardCells.PlainOwnOn.Editable()) + L(Host.CardCells.Cell1.Editable());
    end;
    local procedure ReadEd(var Host: TestPage "LT RHP Host"; var Observer: Codeunit "Probe Observer")
    var
        Result: Text;
    begin
        if TryEdHost(Host, Result) then
            Observer.Observe('Host', Result)
        else
            Observer.ObserveError('Host-err');
        if TryEdCells(Host, Result) then
            Observer.Observe('Cells', Result)
        else
            Observer.ObserveError('Cells-err');
        if TryEdCardCells(Host, Result) then
            Observer.Observe('CardCells', Result)
        else
            Observer.ObserveError('CardCells-err');
    end;

    [TryFunction]
    local procedure TryRoSrcStep(var Host: TestPage "LT RHP RO Src Host"; var HostPage: Page "LT RHP RO Src Host"; What: Text; var Result: Text)
    var
        Head: Record "LT SPNB Header";
    begin
        Result := '';
        case What of
            'PageRun':
                Page.Run(Page::"LT RHP RO Src Host");
            'Trap':
                Host.Trap();
            'VarRun':
                HostPage.Run();
            'VarRunModal':
                HostPage.RunModal();
            'OpenEdit':
                Host.OpenEdit();
            'View':
                Host.View().Invoke();
            'page':
                Result := L(Host.Editable()) + L(Host.HostPlain.Visible()) + L(Host.HostPlain.Enabled()) + Host.HostPlain.Caption();
            'Next':
                Result := Format(Host.Next());
            'GoToKey':
                Result := Format(Host.GoToKey('H2'));
            'Filter':
                Host.Filter.SetFilter("No.", 'H2');
            'RunRecord':
                begin
                    Head.Get('H1');
                    Page.Run(Page::"LT RHP RO Src Host", Head);
                end;
            'SetRecord':
                begin
                    Head.Get('H1');
                    HostPage.SetRecord(Head);
                end;
        end;
    end;

    local procedure StepRoSrc(var Host: TestPage "LT RHP RO Src Host"; var HostPage: Page "LT RHP RO Src Host"; What: Text; var Observer: Codeunit "Probe Observer")
    var
        Result: Text;
    begin
        if not TryRoSrcStep(Host, HostPage, What, Result) then
            Observer.ObserveError(What + '-err')
        else
            if Result <> '' then
                Observer.Observe(What, Result);
    end;

    [TryFunction]
    local procedure TryRoSrcHost(var Host: TestPage "LT RHP RO Src Host"; var Result: Text)
    begin
        Result := L(Host.HostPlain.Editable()) + L(Host.HostNo.Editable()) + Host.HostNo.Value();
    end;
    [TryFunction]
    local procedure TryRoSrcCells(var Host: TestPage "LT RHP RO Src Host"; var Result: Text)
    begin
        Result := Host.Cells."No.".Value() + ' ' + L(Host.Cells.Qty.Editable()) + L(Host.Cells.Plain.Editable()) + L(Host.Cells.PlainOwnOn.Editable()) + L(Host.Cells.Cell1.Editable());
    end;
    [TryFunction]
    local procedure TryRoSrcLinked(var Host: TestPage "LT RHP RO Src Host"; var Result: Text)
    begin
        Result := Host.Linked."No.".Value() + ' ' + L(Host.Linked.Qty.Editable()) + L(Host.Linked.Plain.Editable()) + L(Host.Linked.PlainOwnOn.Editable()) + L(Host.Linked.Cell1.Editable());
    end;
    local procedure ReadRoSrc(var Host: TestPage "LT RHP RO Src Host"; var Observer: Codeunit "Probe Observer")
    var
        Result: Text;
    begin
        if TryRoSrcHost(Host, Result) then
            Observer.Observe('Host', Result)
        else
            Observer.ObserveError('Host-err');
        if TryRoSrcCells(Host, Result) then
            Observer.Observe('Cells', Result)
        else
            Observer.ObserveError('Cells-err');
        if TryRoSrcLinked(Host, Result) then
            Observer.Observe('Linked', Result)
        else
            Observer.ObserveError('Linked-err');
    end;

    [TryFunction]
    local procedure TryEdSrcStep(var Host: TestPage "LT RHP Src Host"; var HostPage: Page "LT RHP Src Host"; What: Text; var Result: Text)
    var
        Head: Record "LT SPNB Header";
    begin
        Result := '';
        case What of
            'PageRun':
                Page.Run(Page::"LT RHP Src Host");
            'Trap':
                Host.Trap();
            'VarRun':
                HostPage.Run();
            'VarRunModal':
                HostPage.RunModal();
            'OpenEdit':
                Host.OpenEdit();
            'View':
                Host.View().Invoke();
            'page':
                Result := L(Host.Editable()) + L(Host.HostPlain.Visible()) + L(Host.HostPlain.Enabled()) + Host.HostPlain.Caption();
            'Next':
                Result := Format(Host.Next());
            'GoToKey':
                Result := Format(Host.GoToKey('H2'));
            'Filter':
                Host.Filter.SetFilter("No.", 'H2');
            'RunRecord':
                begin
                    Head.Get('H1');
                    Page.Run(Page::"LT RHP Src Host", Head);
                end;
            'SetRecord':
                begin
                    Head.Get('H1');
                    HostPage.SetRecord(Head);
                end;
        end;
    end;

    local procedure StepEdSrc(var Host: TestPage "LT RHP Src Host"; var HostPage: Page "LT RHP Src Host"; What: Text; var Observer: Codeunit "Probe Observer")
    var
        Result: Text;
    begin
        if not TryEdSrcStep(Host, HostPage, What, Result) then
            Observer.ObserveError(What + '-err')
        else
            if Result <> '' then
                Observer.Observe(What, Result);
    end;

    [TryFunction]
    local procedure TryEdSrcHost(var Host: TestPage "LT RHP Src Host"; var Result: Text)
    begin
        Result := L(Host.HostPlain.Editable()) + L(Host.HostNo.Editable()) + Host.HostNo.Value();
    end;
    [TryFunction]
    local procedure TryEdSrcCells(var Host: TestPage "LT RHP Src Host"; var Result: Text)
    begin
        Result := Host.Cells."No.".Value() + ' ' + L(Host.Cells.Qty.Editable()) + L(Host.Cells.Plain.Editable()) + L(Host.Cells.PlainOwnOn.Editable()) + L(Host.Cells.Cell1.Editable());
    end;
    [TryFunction]
    local procedure TryEdSrcLinked(var Host: TestPage "LT RHP Src Host"; var Result: Text)
    begin
        Result := Host.Linked."No.".Value() + ' ' + L(Host.Linked.Qty.Editable()) + L(Host.Linked.Plain.Editable()) + L(Host.Linked.PlainOwnOn.Editable()) + L(Host.Linked.Cell1.Editable());
    end;
    local procedure ReadEdSrc(var Host: TestPage "LT RHP Src Host"; var Observer: Codeunit "Probe Observer")
    var
        Result: Text;
    begin
        if TryEdSrcHost(Host, Result) then
            Observer.Observe('Host', Result)
        else
            Observer.ObserveError('Host-err');
        if TryEdSrcCells(Host, Result) then
            Observer.Observe('Cells', Result)
        else
            Observer.ObserveError('Cells-err');
        if TryEdSrcLinked(Host, Result) then
            Observer.Observe('Linked', Result)
        else
            Observer.ObserveError('Linked-err');
    end;

    local procedure AddHead(No: Code[10])
    var
        Head: Record "LT SPNB Header";
        Line: Record "LT RHP Line";
    begin
        Head."No." := No;
        Head.Insert();
        Line."No." := 'C2';
        Line.Qty := 2;
        Line.Head := No;
        Line.Insert();
    end;

    local procedure L(Value: Boolean): Text
    begin
        if Value then
            exit('Y');
        exit('N');
    end;
}
