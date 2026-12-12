// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-editable-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 80777 and 80778, pages 80779 to 80791, test codeunit 80792
// local object: the pages under test (their page types, Editable properties, part controls and code are what the cells
//   measure) and the tables they show.
// Probe (al-runner issue 10726): Editable() of a part's controls when the page that shows the part is read-only. Probe
//   pages/array-element-fields/ArrayElementCellEditable.al measured one shape: a Card without a source table that says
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
//   The host's own page variable reads No as well, also on the Document and the ListPlus.
// Result: (BC 27.5, 28.5 and 29.0 the same, every cell) the Ro* tests read No for every control of every part and for the
//   host's own controls. The control hosts (no property, Editable = true) read Yes for every part control by OpenEdit; by
//   OpenView the part's page-variable controls stay Yes, and the part's field of Rec reads No on a host over a table and
//   Yes on a Card host without one (the host's own field of Rec reads No by OpenView). A Card host whose OnOpenPage calls
//   CurrPage.Editable(false) is not the same: by OpenEdit its own page variable and its parts' fields of Rec read No, and its
//   parts' page-variable controls and array elements stay Yes; by OpenView everything reads Yes. An empty CardPart of the
//   editable Card host reads its field of Rec No.
//   Not measured: a part of a part, a page extension of the host or the part, a host made read-only by its own group, and
//   Enabled() and SetValue of the part's controls.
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

table 80778 "LT RHP Head"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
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
    SourceTable = "LT RHP Head";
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
    SourceTable = "LT RHP Head";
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
    SourceTable = "LT RHP Head";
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
    SourceTable = "LT RHP Head";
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
    SourceTable = "LT RHP Head";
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
    SourceTable = "LT RHP Head";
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

    [ModalPageHandler]
    procedure RoHostModalHandler(var Host: TestPage "LT RHP RO Host")
    begin
        ObserveRoHost(Host, HandlerObserver);
    end;

    local procedure Initialize(RowCount: Integer)
    var
        Line: Record "LT RHP Line";
        Head: Record "LT RHP Head";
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
}
