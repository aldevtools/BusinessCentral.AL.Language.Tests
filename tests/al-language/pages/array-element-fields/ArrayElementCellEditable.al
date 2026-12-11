// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-editable-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own table 78866, pages 78867 to 78882, test codeunit 78883
// local object: the pages under test (their controls, properties and page types are what the cells measure) and the table they show.
// Probe (al-runner issue 10710): Editable() of a control bound to an element of a page array variable (`field(Cell1; CellData[1])`),
//   next to a control bound to a plain page variable on the same page, in the same state. The reported shape: a ListPart's
//   repeater cell `CellData[1]` (array[12] of Decimal), shown by a Card without a source table as `part(Cells; ...)`, the Card
//   opened with OpenEdit; nothing says anything about Editable. Base App's matrix parts (a ListPart with
//   `field(Field1; MATRIX_CellData[1])`) have that shape.
//   Each cell below flips one fact of that shape, and reads the plain-variable control of the same state as its control:
//   - the element: the last one (CellData[12]); an element of an array of Integer, Text[30], Code[20], Boolean, Date and Option;
//     an element of a two-dimensional array (GridData[1, 2]); an arithmetic expression of two elements (CellData[1] + CellData[2]);
//   - the control's own Editable: `Editable = false`, `Editable = true`, and an Editable bound to a page variable that is false
//     and one that is true (twins on plain variables);
//   - the host's route: OpenView and OpenNew (which fails); the part's second row (after Next);
//   - the part control on the host: `Editable = false`, and `Editable = PartEditable` with the variable true;
//   - the host: a Card that says `Editable = false` (its own group's controls and the part's);
//   - the part: a CardPart (a group, no repeater); a ListPart that says `Editable = false`; a ListPart whose repeater says
//     `Editable = false`;
//   - not a part: a List page's repeater by OpenEdit and OpenView; a List page that says `Editable = false`; the own group of a
//     Card without a source table by OpenEdit and OpenView (with an arithmetic expression of two elements, and a group that says
//     `Editable = false`); the own group of a Card over the table by OpenEdit; a Card without a source table whose OnOpenPage
//     calls CurrPage.Editable(false), by OpenEdit and OpenView.
//   Each observation is Format(<control>.Editable()). The two-dimensional element and the arithmetic expression are read in
//   tests of their own (`*_GridAndSumCells`), and so are the read-only host's own cells and its part's.
// Result: the array-element control answers Editable() as its plain-variable twin in every state: Yes in the reported shape,
//   for every element type and index, by OpenView, on the part's second row, in a CardPart, with the part control's Editable
//   a variable that is true, on a List page by OpenEdit and OpenView, in a Card's own group with or without a source table, and
//   by OpenView of a Card whose OnOpenPage calls CurrPage.Editable(false); No where its own Editable is false or a variable
//   that is false, where the part control says Editable = false, in the part and the own group of a Card that says
//   Editable = false, in a ListPart that says Editable = false, under a repeater or a group that says Editable = false, on a
//   List page that says Editable = false, and by OpenEdit of the Card whose OnOpenPage calls CurrPage.Editable(false). The
//   two-dimensional element reads Yes; the arithmetic expression of two elements reads No, in the part and in a Card's own
//   group. OpenNew of the Card host without a source table fails with "Sorry, the current permissions prevented the action."
//   before any cell is read. BC 27.5, 28.5 and 29.0 agree.
// BC versions: 27-29

table 78866 "LT ACE Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// The reported part: a matrix ListPart whose cells are page variables. Cell1 is the reported cell, Plain its control.
page 78867 "LT ACE Cells"
{
    PageType = ListPart;
    SourceTable = "LT ACE Row";
    DeleteAllowed = false;
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; Editable = false; }
                field(Plain; PlainCell) { ApplicationArea = All; Caption = 'Plain'; DecimalPlaces = 0 : 5; }
                field(Cell1; CellData[1]) { ApplicationArea = All; Caption = 'Cell 1'; DecimalPlaces = 0 : 5; }
                field(Cell12; CellData[12]) { ApplicationArea = All; Caption = 'Cell 12'; DecimalPlaces = 0 : 5; }
                field(IntCell; IntData[2]) { ApplicationArea = All; Caption = 'Int'; }
                field(TextCell; TextData[2]) { ApplicationArea = All; Caption = 'Text'; }
                field(CodeCell; CodeData[2]) { ApplicationArea = All; Caption = 'Code'; }
                field(BoolCell; BoolData[2]) { ApplicationArea = All; Caption = 'Bool'; }
                field(DateCell; DateData[2]) { ApplicationArea = All; Caption = 'Date'; }
                field(OptCell; OptData[2]) { ApplicationArea = All; Caption = 'Opt'; }
                field(GridCell; GridData[1, 2]) { ApplicationArea = All; Caption = 'Grid'; DecimalPlaces = 0 : 5; }
                field(SumCell; CellData[1] + CellData[2]) { ApplicationArea = All; Caption = 'Sum'; DecimalPlaces = 0 : 5; }
                field(OwnOff; CellData[3]) { ApplicationArea = All; Caption = 'Own off'; Editable = false; }
                field(PlainOwnOff; PlainOwnOffCell) { ApplicationArea = All; Caption = 'Plain own off'; Editable = false; }
                field(OwnOn; CellData[4]) { ApplicationArea = All; Caption = 'Own on'; Editable = true; }
                field(PlainOwnOn; PlainOwnOnCell) { ApplicationArea = All; Caption = 'Plain own on'; Editable = true; }
                field(VarOff; CellData[5]) { ApplicationArea = All; Caption = 'Var off'; Editable = EditOff; }
                field(PlainVarOff; PlainVarOffCell) { ApplicationArea = All; Caption = 'Plain var off'; Editable = EditOff; }
                field(VarOn; CellData[6]) { ApplicationArea = All; Caption = 'Var on'; Editable = EditOn; }
                field(PlainVarOn; PlainVarOnCell) { ApplicationArea = All; Caption = 'Plain var on'; Editable = EditOn; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        PlainCell := 8;
        CellData[1] := 8;
        CellData[2] := 1;
        CellData[12] := 12;
        IntData[2] := 2;
        TextData[2] := 'two';
        CodeData[2] := 'TWO';
        BoolData[2] := true;
        DateData[2] := 20260102D;
        OptData[2] := OptData[2]::Second;
        GridData[1, 2] := 12;
        EditOff := false;
        EditOn := true;
    end;

    var
        CellData: array[12] of Decimal;
        IntData: array[3] of Integer;
        TextData: array[3] of Text[30];
        CodeData: array[3] of Code[20];
        BoolData: array[3] of Boolean;
        DateData: array[3] of Date;
        OptData: array[3] of Option First,Second,Third;
        GridData: array[2, 3] of Decimal;
        PlainCell: Decimal;
        PlainOwnOffCell: Decimal;
        PlainOwnOnCell: Decimal;
        PlainVarOffCell: Decimal;
        PlainVarOnCell: Decimal;
        EditOff: Boolean;
        EditOn: Boolean;
}

// The reported host: a Card without a source table that shows the part; nothing says anything about Editable.
page 78868 "LT ACE Card"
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
                field(ReasonField; Reason) { ApplicationArea = All; Caption = 'Reason'; }
            }
            part(Cells; "LT ACE Cells") { ApplicationArea = All; }
        }
    }

    var
        Reason: Text[100];
}

// The reported host whose part control says Editable = false.
page 78869 "LT ACE Card Part Off"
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
                field(ReasonField; Reason) { ApplicationArea = All; Caption = 'Reason'; }
            }
            part(Cells; "LT ACE Cells") { ApplicationArea = All; Editable = false; }
        }
    }

    var
        Reason: Text[100];
}

// The reported host whose part control's Editable is a page variable, true from OnOpenPage on.
page 78870 "LT ACE Card Part Var"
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
                field(ReasonField; Reason) { ApplicationArea = All; Caption = 'Reason'; }
            }
            part(Cells; "LT ACE Cells") { ApplicationArea = All; Editable = PartEditable; }
        }
    }

    trigger OnOpenPage()
    begin
        PartEditable := true;
    end;

    var
        Reason: Text[100];
        PartEditable: Boolean;
}

// A Card that says Editable = false, with a group of its own page-variable controls and the reported part.
page 78871 "LT ACE RO Card"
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
                field(HostPlain; HostPlainCell) { ApplicationArea = All; Caption = 'Host plain'; }
                field(HostCell; HostData[1]) { ApplicationArea = All; Caption = 'Host cell'; }
            }
            part(Cells; "LT ACE Cells") { ApplicationArea = All; }
        }
    }

    var
        HostData: array[12] of Decimal;
        HostPlainCell: Decimal;
}

// A CardPart: the two cells in a group, no repeater.
page 78872 "LT ACE Card Cells"
{
    PageType = CardPart;
    SourceTable = "LT ACE Row";
    DeleteAllowed = false;
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Facts)
            {
                field("No."; Rec."No.") { ApplicationArea = All; Editable = false; }
                field(Plain; PlainCell) { ApplicationArea = All; Caption = 'Plain'; }
                field(Cell1; CellData[1]) { ApplicationArea = All; Caption = 'Cell 1'; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        PlainCell := 8;
        CellData[1] := 8;
    end;

    var
        CellData: array[12] of Decimal;
        PlainCell: Decimal;
}

page 78873 "LT ACE Card Cells Host"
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
                field(ReasonField; Reason) { ApplicationArea = All; Caption = 'Reason'; }
            }
            part(Cells; "LT ACE Card Cells") { ApplicationArea = All; }
        }
    }

    var
        Reason: Text[100];
}

// A List page (not a part) with the two cells in its repeater.
page 78874 "LT ACE List"
{
    PageType = List;
    SourceTable = "LT ACE Row";
    DeleteAllowed = false;
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; Editable = false; }
                field(Plain; PlainCell) { ApplicationArea = All; Caption = 'Plain'; }
                field(Cell1; CellData[1]) { ApplicationArea = All; Caption = 'Cell 1'; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        PlainCell := 8;
        CellData[1] := 8;
    end;

    var
        CellData: array[12] of Decimal;
        PlainCell: Decimal;
}

// The List page that says Editable = false.
page 78875 "LT ACE RO List"
{
    PageType = List;
    SourceTable = "LT ACE Row";
    Editable = false;
    DeleteAllowed = false;
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Plain; PlainCell) { ApplicationArea = All; Caption = 'Plain'; }
                field(Cell1; CellData[1]) { ApplicationArea = All; Caption = 'Cell 1'; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        PlainCell := 8;
        CellData[1] := 8;
    end;

    var
        CellData: array[12] of Decimal;
        PlainCell: Decimal;
}

// A ListPart that says Editable = false.
page 78876 "LT ACE RO Cells"
{
    PageType = ListPart;
    SourceTable = "LT ACE Row";
    Editable = false;
    DeleteAllowed = false;
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Plain; PlainCell) { ApplicationArea = All; Caption = 'Plain'; }
                field(Cell1; CellData[1]) { ApplicationArea = All; Caption = 'Cell 1'; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        PlainCell := 8;
        CellData[1] := 8;
    end;

    var
        CellData: array[12] of Decimal;
        PlainCell: Decimal;
}

page 78877 "LT ACE RO Cells Host"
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
                field(ReasonField; Reason) { ApplicationArea = All; Caption = 'Reason'; }
            }
            part(Cells; "LT ACE RO Cells") { ApplicationArea = All; }
        }
    }

    var
        Reason: Text[100];
}

// A ListPart whose repeater says Editable = false.
page 78878 "LT ACE RO Rows Cells"
{
    PageType = ListPart;
    SourceTable = "LT ACE Row";
    DeleteAllowed = false;
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                Editable = false;
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Plain; PlainCell) { ApplicationArea = All; Caption = 'Plain'; }
                field(Cell1; CellData[1]) { ApplicationArea = All; Caption = 'Cell 1'; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        PlainCell := 8;
        CellData[1] := 8;
    end;

    var
        CellData: array[12] of Decimal;
        PlainCell: Decimal;
}

page 78879 "LT ACE RO Rows Host"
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
                field(ReasonField; Reason) { ApplicationArea = All; Caption = 'Reason'; }
            }
            part(Cells; "LT ACE RO Rows Cells") { ApplicationArea = All; }
        }
    }

    var
        Reason: Text[100];
}

// A Card (not a part) with the two cells in a group of its own, and a group that says Editable = false.
page 78880 "LT ACE Own Card"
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
                field(HostPlain; HostPlainCell) { ApplicationArea = All; Caption = 'Host plain'; }
                field(HostCell; HostData[1]) { ApplicationArea = All; Caption = 'Host cell'; }
                field(HostSum; HostData[1] + HostData[2]) { ApplicationArea = All; Caption = 'Host sum'; }
            }
            group(Locked)
            {
                Editable = false;
                field(LockedPlain; LockedPlainCell) { ApplicationArea = All; Caption = 'Locked plain'; }
                field(LockedCell; HostData[2]) { ApplicationArea = All; Caption = 'Locked cell'; }
            }
        }
    }

    var
        HostData: array[12] of Decimal;
        HostPlainCell: Decimal;
        LockedPlainCell: Decimal;
}

// A Card whose OnOpenPage calls CurrPage.Editable(false), with the two cells in a group of its own.
page 78881 "LT ACE Locked Card"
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
                field(HostPlain; HostPlainCell) { ApplicationArea = All; Caption = 'Host plain'; }
                field(HostCell; HostData[1]) { ApplicationArea = All; Caption = 'Host cell'; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        CurrPage.Editable(false);
    end;

    var
        HostData: array[12] of Decimal;
        HostPlainCell: Decimal;
}

// A Card over the table, with the two cells in a group of its own.
page 78882 "LT ACE Own Row Card"
{
    PageType = Card;
    SourceTable = "LT ACE Row";
    DeleteAllowed = false;
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; Editable = false; }
                field(HostPlain; HostPlainCell) { ApplicationArea = All; Caption = 'Host plain'; }
                field(HostCell; HostData[1]) { ApplicationArea = All; Caption = 'Host cell'; }
            }
        }
    }

    var
        HostData: array[12] of Decimal;
        HostPlainCell: Decimal;
}

codeunit 78883 "LT ACE Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure OpenEdit_CardHost_ListPartCells()
    var
        Host: TestPage "LT ACE Card";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('row', Host.Cells."No.".Value());
        Observer.Observe('Plain', Format(Host.Cells.Plain.Editable()));
        Observer.Observe('Cell1', Format(Host.Cells.Cell1.Editable()));
        Observer.Observe('Cell12', Format(Host.Cells.Cell12.Editable()));
        Observer.Observe('IntCell', Format(Host.Cells.IntCell.Editable()));
        Observer.Observe('TextCell', Format(Host.Cells.TextCell.Editable()));
        Observer.Observe('CodeCell', Format(Host.Cells.CodeCell.Editable()));
        Observer.Observe('BoolCell', Format(Host.Cells.BoolCell.Editable()));
        Observer.Observe('DateCell', Format(Host.Cells.DateCell.Editable()));
        Observer.Observe('OptCell', Format(Host.Cells.OptCell.Editable()));
        Observer.Observe('OwnOff', Format(Host.Cells.OwnOff.Editable()));
        Observer.Observe('PlainOwnOff', Format(Host.Cells.PlainOwnOff.Editable()));
        Observer.Observe('OwnOn', Format(Host.Cells.OwnOn.Editable()));
        Observer.Observe('PlainOwnOn', Format(Host.Cells.PlainOwnOn.Editable()));
        Observer.Observe('VarOff', Format(Host.Cells.VarOff.Editable()));
        Observer.Observe('PlainVarOff', Format(Host.Cells.PlainVarOff.Editable()));
        Observer.Observe('VarOn', Format(Host.Cells.VarOn.Editable()));
        Observer.Observe('PlainVarOn', Format(Host.Cells.PlainVarOn.Editable()));
        Host.Close();
        Observer.Expect('row', 'C1');
        Observer.Expect('Plain', 'Yes');
        Observer.Expect('Cell1', 'Yes');
        Observer.Expect('Cell12', 'Yes');
        Observer.Expect('IntCell', 'Yes');
        Observer.Expect('TextCell', 'Yes');
        Observer.Expect('CodeCell', 'Yes');
        Observer.Expect('BoolCell', 'Yes');
        Observer.Expect('DateCell', 'Yes');
        Observer.Expect('OptCell', 'Yes');
        Observer.Expect('OwnOff', 'No');
        Observer.Expect('PlainOwnOff', 'No');
        Observer.Expect('OwnOn', 'Yes');
        Observer.Expect('PlainOwnOn', 'Yes');
        Observer.Expect('VarOff', 'No');
        Observer.Expect('PlainVarOff', 'No');
        Observer.Expect('VarOn', 'Yes');
        Observer.Expect('PlainVarOn', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_CardHost_GridAndSumCells()
    var
        Host: TestPage "LT ACE Card";
        Observer: Codeunit "Probe Observer";
    begin
        // The element of a two-dimensional array and an arithmetic expression of two elements, next to the plain cell.
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('row', Host.Cells."No.".Value());
        Observer.Observe('Plain', Format(Host.Cells.Plain.Editable()));
        Observer.Observe('GridCell', Format(Host.Cells.GridCell.Editable()));
        Observer.Observe('SumCell', Format(Host.Cells.SumCell.Editable()));
        Host.Close();
        Observer.Expect('row', 'C1');
        Observer.Expect('Plain', 'Yes');
        Observer.Expect('GridCell', 'Yes');
        Observer.Expect('SumCell', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardHost_ListPartCells()
    var
        Host: TestPage "LT ACE Card";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(1);
        Host.OpenView();
        Observer.Observe('row', Host.Cells."No.".Value());
        Observer.Observe('Plain', Format(Host.Cells.Plain.Editable()));
        Observer.Observe('Cell1', Format(Host.Cells.Cell1.Editable()));
        Observer.Observe('Cell12', Format(Host.Cells.Cell12.Editable()));
        Observer.Observe('IntCell', Format(Host.Cells.IntCell.Editable()));
        Observer.Observe('TextCell', Format(Host.Cells.TextCell.Editable()));
        Observer.Observe('CodeCell', Format(Host.Cells.CodeCell.Editable()));
        Observer.Observe('BoolCell', Format(Host.Cells.BoolCell.Editable()));
        Observer.Observe('DateCell', Format(Host.Cells.DateCell.Editable()));
        Observer.Observe('OptCell', Format(Host.Cells.OptCell.Editable()));
        Observer.Observe('OwnOff', Format(Host.Cells.OwnOff.Editable()));
        Observer.Observe('PlainOwnOff', Format(Host.Cells.PlainOwnOff.Editable()));
        Observer.Observe('OwnOn', Format(Host.Cells.OwnOn.Editable()));
        Observer.Observe('PlainOwnOn', Format(Host.Cells.PlainOwnOn.Editable()));
        Observer.Observe('VarOff', Format(Host.Cells.VarOff.Editable()));
        Observer.Observe('PlainVarOff', Format(Host.Cells.PlainVarOff.Editable()));
        Observer.Observe('VarOn', Format(Host.Cells.VarOn.Editable()));
        Observer.Observe('PlainVarOn', Format(Host.Cells.PlainVarOn.Editable()));
        Host.Close();
        Observer.Expect('row', 'C1');
        Observer.Expect('Plain', 'Yes');
        Observer.Expect('Cell1', 'Yes');
        Observer.Expect('Cell12', 'Yes');
        Observer.Expect('IntCell', 'Yes');
        Observer.Expect('TextCell', 'Yes');
        Observer.Expect('CodeCell', 'Yes');
        Observer.Expect('BoolCell', 'Yes');
        Observer.Expect('DateCell', 'Yes');
        Observer.Expect('OptCell', 'Yes');
        Observer.Expect('OwnOff', 'No');
        Observer.Expect('PlainOwnOff', 'No');
        Observer.Expect('OwnOn', 'Yes');
        Observer.Expect('PlainOwnOn', 'Yes');
        Observer.Expect('VarOff', 'No');
        Observer.Expect('PlainVarOff', 'No');
        Observer.Expect('VarOn', 'Yes');
        Observer.Expect('PlainVarOn', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardHost_GridAndSumCells()
    var
        Host: TestPage "LT ACE Card";
        Observer: Codeunit "Probe Observer";
    begin
        // The element of a two-dimensional array and an arithmetic expression of two elements, next to the plain cell.
        Initialize(1);
        Host.OpenView();
        Observer.Observe('row', Host.Cells."No.".Value());
        Observer.Observe('Plain', Format(Host.Cells.Plain.Editable()));
        Observer.Observe('GridCell', Format(Host.Cells.GridCell.Editable()));
        Observer.Observe('SumCell', Format(Host.Cells.SumCell.Editable()));
        Host.Close();
        Observer.Expect('row', 'C1');
        Observer.Expect('Plain', 'Yes');
        Observer.Expect('GridCell', 'Yes');
        Observer.Expect('SumCell', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure OpenNew_CardHostWithoutSourceTable_Fails()
    var
        Host: TestPage "LT ACE Card";
        Observer: Codeunit "Probe Observer";
    begin
        // OpenNew of the Card host, which has no source table, fails before any cell can be read.
        Initialize(1);
        asserterror Host.OpenNew();
        Observer.Observe('opennew', GetLastErrorText());
        Observer.Expect('opennew', 'Sorry, the current permissions prevented the action. (Page 78868 LT ACE Card Insert: AL Language Coverage Tests)');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_CardHost_ListPartSecondRow()
    var
        Host: TestPage "LT ACE Card";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('next', Format(Host.Cells.Next()));
        Observer.Observe('row', Host.Cells."No.".Value());
        Observer.Observe('Plain', Format(Host.Cells.Plain.Editable()));
        Observer.Observe('Cell1', Format(Host.Cells.Cell1.Editable()));
        Host.Close();
        Observer.Expect('next', 'Yes');
        Observer.Expect('row', 'C2');
        Observer.Expect('Plain', 'Yes');
        Observer.Expect('Cell1', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_CardHost_PartControlEditableFalse()
    var
        Host: TestPage "LT ACE Card Part Off";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('row', Host.Cells."No.".Value());
        Observer.Observe('Plain', Format(Host.Cells.Plain.Editable()));
        Observer.Observe('Cell1', Format(Host.Cells.Cell1.Editable()));
        Host.Close();
        Observer.Expect('row', 'C1');
        Observer.Expect('Plain', 'No');
        Observer.Expect('Cell1', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_CardHost_PartControlEditableVariableTrue()
    var
        Host: TestPage "LT ACE Card Part Var";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('row', Host.Cells."No.".Value());
        Observer.Observe('Plain', Format(Host.Cells.Plain.Editable()));
        Observer.Observe('Cell1', Format(Host.Cells.Cell1.Editable()));
        Host.Close();
        Observer.Expect('row', 'C1');
        Observer.Expect('Plain', 'Yes');
        Observer.Expect('Cell1', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_ReadOnlyCardHost_OwnCells()
    var
        Host: TestPage "LT ACE RO Card";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('HostPlain', Format(Host.HostPlain.Editable()));
        Observer.Observe('HostCell', Format(Host.HostCell.Editable()));
        Host.Close();
        Observer.Expect('HostPlain', 'No');
        Observer.Expect('HostCell', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_ReadOnlyCardHost_PartCells()
    var
        Host: TestPage "LT ACE RO Card";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('row', Host.Cells."No.".Value());
        Observer.Observe('Plain', Format(Host.Cells.Plain.Editable()));
        Observer.Observe('Cell1', Format(Host.Cells.Cell1.Editable()));
        Host.Close();
        Observer.Expect('row', 'C1');
        Observer.Expect('Plain', 'No');
        Observer.Expect('Cell1', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_CardHost_CardPartCells()
    var
        Host: TestPage "LT ACE Card Cells Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('row', Host.Cells."No.".Value());
        Observer.Observe('Plain', Format(Host.Cells.Plain.Editable()));
        Observer.Observe('Cell1', Format(Host.Cells.Cell1.Editable()));
        Host.Close();
        Observer.Expect('row', 'C1');
        Observer.Expect('Plain', 'Yes');
        Observer.Expect('Cell1', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_CardHost_ReadOnlyListPartCells()
    var
        Host: TestPage "LT ACE RO Cells Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('row', Host.Cells."No.".Value());
        Observer.Observe('Plain', Format(Host.Cells.Plain.Editable()));
        Observer.Observe('Cell1', Format(Host.Cells.Cell1.Editable()));
        Host.Close();
        Observer.Expect('row', 'C1');
        Observer.Expect('Plain', 'No');
        Observer.Expect('Cell1', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_CardHost_ReadOnlyRepeaterCells()
    var
        Host: TestPage "LT ACE RO Rows Host";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('row', Host.Cells."No.".Value());
        Observer.Observe('Plain', Format(Host.Cells.Plain.Editable()));
        Observer.Observe('Cell1', Format(Host.Cells.Cell1.Editable()));
        Host.Close();
        Observer.Expect('row', 'C1');
        Observer.Expect('Plain', 'No');
        Observer.Expect('Cell1', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_ListPageCells()
    var
        Rows: TestPage "LT ACE List";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(1);
        Rows.OpenEdit();
        Observer.Observe('row', Rows."No.".Value());
        Observer.Observe('Plain', Format(Rows.Plain.Editable()));
        Observer.Observe('Cell1', Format(Rows.Cell1.Editable()));
        Rows.Close();
        Observer.Expect('row', 'C1');
        Observer.Expect('Plain', 'Yes');
        Observer.Expect('Cell1', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_ListPageCells()
    var
        Rows: TestPage "LT ACE List";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(1);
        Rows.OpenView();
        Observer.Observe('row', Rows."No.".Value());
        Observer.Observe('Plain', Format(Rows.Plain.Editable()));
        Observer.Observe('Cell1', Format(Rows.Cell1.Editable()));
        Rows.Close();
        Observer.Expect('row', 'C1');
        Observer.Expect('Plain', 'Yes');
        Observer.Expect('Cell1', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_ReadOnlyListPageCells()
    var
        Rows: TestPage "LT ACE RO List";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(1);
        Rows.OpenEdit();
        Observer.Observe('row', Rows."No.".Value());
        Observer.Observe('Plain', Format(Rows.Plain.Editable()));
        Observer.Observe('Cell1', Format(Rows.Cell1.Editable()));
        Rows.Close();
        Observer.Expect('row', 'C1');
        Observer.Expect('Plain', 'No');
        Observer.Expect('Cell1', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_CardOwnCells()
    var
        Card: TestPage "LT ACE Own Card";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(1);
        Card.OpenEdit();
        Observer.Observe('HostPlain', Format(Card.HostPlain.Editable()));
        Observer.Observe('HostCell', Format(Card.HostCell.Editable()));
        Observer.Observe('HostSum', Format(Card.HostSum.Editable()));
        Observer.Observe('LockedPlain', Format(Card.LockedPlain.Editable()));
        Observer.Observe('LockedCell', Format(Card.LockedCell.Editable()));
        Card.Close();
        Observer.Expect('HostPlain', 'Yes');
        Observer.Expect('HostCell', 'Yes');
        Observer.Expect('HostSum', 'No');
        Observer.Expect('LockedPlain', 'No');
        Observer.Expect('LockedCell', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardOwnCells()
    var
        Card: TestPage "LT ACE Own Card";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(1);
        Card.OpenView();
        Observer.Observe('HostPlain', Format(Card.HostPlain.Editable()));
        Observer.Observe('HostCell', Format(Card.HostCell.Editable()));
        Observer.Observe('HostSum', Format(Card.HostSum.Editable()));
        Observer.Observe('LockedPlain', Format(Card.LockedPlain.Editable()));
        Observer.Observe('LockedCell', Format(Card.LockedCell.Editable()));
        Card.Close();
        Observer.Expect('HostPlain', 'Yes');
        Observer.Expect('HostCell', 'Yes');
        Observer.Expect('HostSum', 'No');
        Observer.Expect('LockedPlain', 'No');
        Observer.Expect('LockedCell', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_CurrPageEditableFalseCard()
    var
        Card: TestPage "LT ACE Locked Card";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(1);
        Card.OpenEdit();
        Observer.Observe('HostPlain', Format(Card.HostPlain.Editable()));
        Observer.Observe('HostCell', Format(Card.HostCell.Editable()));
        Card.Close();
        Observer.Expect('HostPlain', 'No');
        Observer.Expect('HostCell', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CurrPageEditableFalseCard()
    var
        Card: TestPage "LT ACE Locked Card";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(1);
        Card.OpenView();
        Observer.Observe('HostPlain', Format(Card.HostPlain.Editable()));
        Observer.Observe('HostCell', Format(Card.HostCell.Editable()));
        Card.Close();
        Observer.Expect('HostPlain', 'Yes');
        Observer.Expect('HostCell', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_SourceCardOwnCells()
    var
        Card: TestPage "LT ACE Own Row Card";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(1);
        Card.OpenEdit();
        Observer.Observe('row', Card."No.".Value());
        Observer.Observe('HostPlain', Format(Card.HostPlain.Editable()));
        Observer.Observe('HostCell', Format(Card.HostCell.Editable()));
        Card.Close();
        Observer.Expect('row', 'C1');
        Observer.Expect('HostPlain', 'Yes');
        Observer.Expect('HostCell', 'Yes');
        Observer.Verify();
    end;

    local procedure Initialize(RowCount: Integer)
    var
        Row: Record "LT ACE Row";
        Index: Integer;
    begin
        Row.DeleteAll();
        for Index := 1 to RowCount do begin
            Row."No." := 'C' + Format(Index);
            Row.Insert();
        end;
    end;
}
