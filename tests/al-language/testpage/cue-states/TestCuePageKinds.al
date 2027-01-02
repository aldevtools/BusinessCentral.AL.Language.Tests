// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/
//   dev-itpro/developer/methods-auto/testfield/testfield-value-method (and AsInteger, AsDecimal, AsBoolean, AsDate, AssertEquals)
// Scope: in-scope (Cloud-compatible)
// Fixtures used: table 70162 of TestCueWithoutRow.al; BC versions: 27.5+
//
// Area: what a long Integer in a cuegroup, which a Card shows as `999+`, answers on the other page kinds and in a CardPart and a ListPart
// of six host kinds, and what a cue over a page variable answers on a Card without a source table.
// Result: every page kind answers as a Card does, and a page without a source table as one with it; a label shows its caption.
// local object: the page type and the missing source table of pages 70169 to 70183 are what is under test
page 70169 "TP Cue On Worksheet"
{
    PageType = Worksheet;
    SourceTable = "TP Cue State Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            cuegroup(Cues)
            {
                field(IntCue; Rec.IntValue) { }
                field(TextCue; Rec.TextValue) { }
            }
        }
    }
}

page 70170 "TP Cue On ListPlus"
{
    PageType = ListPlus;
    SourceTable = "TP Cue State Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            cuegroup(Cues)
            {
                field(IntCue; Rec.IntValue) { }
                field(TextCue; Rec.TextValue) { }
            }
        }
    }
}

page 70171 "TP Cue On NavigatePage"
{
    PageType = NavigatePage;
    SourceTable = "TP Cue State Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            cuegroup(Cues)
            {
                field(IntCue; Rec.IntValue) { }
                field(TextCue; Rec.TextValue) { }
            }
        }
    }
}

page 70172 "TP Cue On StandardDialog"
{
    PageType = StandardDialog;
    SourceTable = "TP Cue State Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            cuegroup(Cues)
            {
                field(IntCue; Rec.IntValue) { }
                field(TextCue; Rec.TextValue) { }
            }
        }
    }
}

page 70173 "TP Cue On ConfirmationDialog"
{
    PageType = ConfirmationDialog;
    SourceTable = "TP Cue State Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            cuegroup(Cues)
            {
                field(IntCue; Rec.IntValue) { }
                field(TextCue; Rec.TextValue) { }
            }
        }
    }
}

page 70174 "TP Cue On NoPageType"
{
    SourceTable = "TP Cue State Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            cuegroup(Cues)
            {
                field(IntCue; Rec.IntValue) { }
                field(TextCue; Rec.TextValue) { }
            }
        }
    }
}

page 70175 "TP Cue Card Part"
{
    PageType = CardPart;
    SourceTable = "TP Cue State Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            cuegroup(Cues)
            {
                field(IntCue; Rec.IntValue) { }
                field(TextCue; Rec.TextValue) { }
            }
        }
    }
}

page 70176 "TP Cue List Part"
{
    PageType = ListPart;
    SourceTable = "TP Cue State Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            cuegroup(Cues)
            {
                field(IntCue; Rec.IntValue) { }
                field(TextCue; Rec.TextValue) { }
            }
        }
    }
}

page 70177 "TP Cue Card Host"
{
    PageType = Card;
    SourceTable = "TP Cue State Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { }
            part(CardPart; "TP Cue Card Part") { SubPageLink = "No." = field("No."); }
            part(ListPart; "TP Cue List Part") { SubPageLink = "No." = field("No."); }
        }
    }
}

page 70178 "TP Cue Document Host"
{
    PageType = Document;
    SourceTable = "TP Cue State Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { }
            part(CardPart; "TP Cue Card Part") { SubPageLink = "No." = field("No."); }
            part(ListPart; "TP Cue List Part") { SubPageLink = "No." = field("No."); }
        }
    }
}

page 70179 "TP Cue List Host"
{
    PageType = List;
    SourceTable = "TP Cue State Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { }
            part(CardPart; "TP Cue Card Part") { SubPageLink = "No." = field("No."); }
            part(ListPart; "TP Cue List Part") { SubPageLink = "No." = field("No."); }
        }
    }
}

page 70180 "TP Cue ListPlus Host"
{
    PageType = ListPlus;
    SourceTable = "TP Cue State Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { }
            part(CardPart; "TP Cue Card Part") { SubPageLink = "No." = field("No."); }
            part(ListPart; "TP Cue List Part") { SubPageLink = "No." = field("No."); }
        }
    }
}

page 70181 "TP Cue Worksheet Host"
{
    PageType = Worksheet;
    SourceTable = "TP Cue State Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { }
            part(CardPart; "TP Cue Card Part") { SubPageLink = "No." = field("No."); }
            part(ListPart; "TP Cue List Part") { SubPageLink = "No." = field("No."); }
        }
    }
}

page 70182 "TP Cue NavigatePage Host"
{
    PageType = NavigatePage;
    SourceTable = "TP Cue State Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { }
            part(CardPart; "TP Cue Card Part") { SubPageLink = "No." = field("No."); }
            part(ListPart; "TP Cue List Part") { SubPageLink = "No." = field("No."); }
        }
    }
}

page 70183 "TP Cue No Source"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            cuegroup(Cues)
            {
                field(VarText; TextVar) { }
                field(VarOption; OptVar) { }
                field(VarBool; BoolVar) { }
                field(VarDec; DecVar) { }
                field(VarInt; IntVar) { }
                field(VarLong; LongVar) { }
                label(InfoLabel) { Caption = 'Info'; }
            }
            cuegroup(WideCues)
            {
                CuegroupLayout = Wide;

                field(WideVarText; TextVar) { }
                field(WideVarOption; OptVar) { }
                field(WideVarBool; BoolVar) { }
                field(WideVarDec; DecVar) { }
                field(WideVarInt; IntVar) { }
                field(WideVarLong; LongVar) { }
                label(WideInfoLabel) { Caption = 'Wide info'; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        TextVar := 'Alpha';
        OptVar := OptVar::One;
        BoolVar := true;
        DecVar := 1.5;
        IntVar := 5;
        LongVar := 1000;
    end;

    var
        TextVar: Text;
        OptVar: Option Zero,One;
        BoolVar: Boolean;
        DecVar: Decimal;
        IntVar: Integer;
        LongVar: Integer;
}

codeunit 70166 "TP Cue Page Kinds"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    local procedure Initialize()
    var
        Row: Record "TP Cue State Row";
        Line: Record "TP Cue State Line";
    begin
        Row.DeleteAll();
        Line.DeleteAll();
    end;

    local procedure Store(IntValue: Integer; DecValue: Decimal)
    var
        Row: Record "TP Cue State Row";
        Line: Record "TP Cue State Line";
    begin
        Row."No." := 'R1';
        Row.IntValue := IntValue;
        Row.IntBlankZero := IntValue;
        Row.IntBlankNeg := IntValue;
        Row.TextValue := 'Alpha';
        Row.DecValue := DecValue;
        Row.DecPlaces := DecValue;
        Row.DecAuto := DecValue;
        Row.OptValue := IntValue;
        Row.Insert();
        Line."Row No." := 'R1';
        Line."Line No." := 1;
        Line.Name := 'Beta';
        Line.Amount := DecValue;
        Line.Insert();
    end;

    local procedure Failure(): Text
    begin
        exit('error ' + GetLastErrorCode() + ': ' + GetLastErrorText());
    end;

    // An Integer that stores 1000 in a cuegroup, page kind Worksheet.
    [Test]
    procedure Worksheet_LongInteger_Reads()
    var
        Pg: TestPage "TP Cue On Worksheet";
    begin
        Initialize();
        Store(1000, 0);
        Pg.OpenView();
        CheckWorksheet(Pg, 1,
            'Value|AsInteger|Number|Text|Short',
            '999+|1000|error TestAssertEquals: AssertEquals for Field: IntCue Expected = ''1000'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: IntCue Expected = ''1000'', Actual = ''999+''|equal');
        Pg.Close();
    end;

    // A Text that stores Alpha in a cuegroup, page kind Worksheet.
    [Test]
    procedure Worksheet_Text_Reads()
    var
        Pg: TestPage "TP Cue On Worksheet";
    begin
        Initialize();
        Store(1000, 0);
        Pg.OpenView();
        CheckWorksheet(Pg, 6,
            'Value|AsInteger|Zero|Stored',
            '0|0|equal|error TestAssertEquals: AssertEquals for Field: TextCue Expected = ''Alpha'', Actual = ''0''');
        Pg.Close();
    end;

    // An Integer that stores 1000 in a cuegroup, page kind ListPlus.
    [Test]
    procedure ListPlus_LongInteger_Reads()
    var
        Pg: TestPage "TP Cue On ListPlus";
    begin
        Initialize();
        Store(1000, 0);
        Pg.OpenView();
        CheckListPlus(Pg, 1,
            'Value|AsInteger|Number|Text|Short',
            '999+|1000|error TestAssertEquals: AssertEquals for Field: IntCue Expected = ''1000'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: IntCue Expected = ''1000'', Actual = ''999+''|equal');
        Pg.Close();
    end;

    // A Text that stores Alpha in a cuegroup, page kind ListPlus.
    [Test]
    procedure ListPlus_Text_Reads()
    var
        Pg: TestPage "TP Cue On ListPlus";
    begin
        Initialize();
        Store(1000, 0);
        Pg.OpenView();
        CheckListPlus(Pg, 6,
            'Value|AsInteger|Zero|Stored',
            '0|0|equal|error TestAssertEquals: AssertEquals for Field: TextCue Expected = ''Alpha'', Actual = ''0''');
        Pg.Close();
    end;

    // An Integer that stores 1000 in a cuegroup, page kind NavigatePage.
    [Test]
    procedure NavigatePage_LongInteger_Reads()
    var
        Pg: TestPage "TP Cue On NavigatePage";
    begin
        Initialize();
        Store(1000, 0);
        Pg.OpenView();
        CheckNavigatePage(Pg, 1,
            'Value|AsInteger|Number|Text|Short',
            '999+|1000|error TestAssertEquals: AssertEquals for Field: IntCue Expected = ''1000'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: IntCue Expected = ''1000'', Actual = ''999+''|equal');
        Pg.Close();
    end;

    // A Text that stores Alpha in a cuegroup, page kind NavigatePage.
    [Test]
    procedure NavigatePage_Text_Reads()
    var
        Pg: TestPage "TP Cue On NavigatePage";
    begin
        Initialize();
        Store(1000, 0);
        Pg.OpenView();
        CheckNavigatePage(Pg, 6,
            'Value|AsInteger|Zero|Stored',
            '0|0|equal|error TestAssertEquals: AssertEquals for Field: TextCue Expected = ''Alpha'', Actual = ''0''');
        Pg.Close();
    end;

    // An Integer that stores 1000 in a cuegroup, page kind StandardDialog.
    [Test]
    procedure StandardDialog_LongInteger_Reads()
    var
        Pg: TestPage "TP Cue On StandardDialog";
    begin
        Initialize();
        Store(1000, 0);
        Pg.OpenView();
        CheckStandardDialog(Pg, 1,
            'Value|AsInteger|Number|Text|Short',
            '999+|1000|error TestAssertEquals: AssertEquals for Field: IntCue Expected = ''1000'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: IntCue Expected = ''1000'', Actual = ''999+''|equal');
    end;

    // A Text that stores Alpha in a cuegroup, page kind StandardDialog.
    [Test]
    procedure StandardDialog_Text_Reads()
    var
        Pg: TestPage "TP Cue On StandardDialog";
    begin
        Initialize();
        Store(1000, 0);
        Pg.OpenView();
        CheckStandardDialog(Pg, 6,
            'Value|AsInteger|Zero|Stored',
            '0|0|equal|error TestAssertEquals: AssertEquals for Field: TextCue Expected = ''Alpha'', Actual = ''0''');
    end;

    // An Integer that stores 1000 in a cuegroup, page kind ConfirmationDialog.
    [Test]
    procedure ConfirmationDialog_LongInteger_Reads()
    var
        Pg: TestPage "TP Cue On ConfirmationDialog";
    begin
        Initialize();
        Store(1000, 0);
        Pg.OpenView();
        CheckConfirmationDialog(Pg, 1,
            'Value|AsInteger|Number|Text|Short',
            '999+|1000|error TestAssertEquals: AssertEquals for Field: IntCue Expected = ''1000'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: IntCue Expected = ''1000'', Actual = ''999+''|equal');
    end;

    // A Text that stores Alpha in a cuegroup, page kind ConfirmationDialog.
    [Test]
    procedure ConfirmationDialog_Text_Reads()
    var
        Pg: TestPage "TP Cue On ConfirmationDialog";
    begin
        Initialize();
        Store(1000, 0);
        Pg.OpenView();
        CheckConfirmationDialog(Pg, 6,
            'Value|AsInteger|Zero|Stored',
            '0|0|equal|error TestAssertEquals: AssertEquals for Field: TextCue Expected = ''Alpha'', Actual = ''0''');
    end;

    // An Integer that stores 1000 in a cuegroup, page kind NoPageType.
    [Test]
    procedure NoPageType_LongInteger_Reads()
    var
        Pg: TestPage "TP Cue On NoPageType";
    begin
        Initialize();
        Store(1000, 0);
        Pg.OpenView();
        CheckNoPageType(Pg, 1,
            'Value|AsInteger|Number|Text|Short',
            '999+|1000|error TestAssertEquals: AssertEquals for Field: IntCue Expected = ''1000'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: IntCue Expected = ''1000'', Actual = ''999+''|equal');
        Pg.Close();
    end;

    // A Text that stores Alpha in a cuegroup, page kind NoPageType.
    [Test]
    procedure NoPageType_Text_Reads()
    var
        Pg: TestPage "TP Cue On NoPageType";
    begin
        Initialize();
        Store(1000, 0);
        Pg.OpenView();
        CheckNoPageType(Pg, 6,
            'Value|AsInteger|Zero|Stored',
            '0|0|equal|error TestAssertEquals: AssertEquals for Field: TextCue Expected = ''Alpha'', Actual = ''0''');
        Pg.Close();
    end;

    // An Integer that stores 1000 in a cuegroup of a CardPart, host kind Card.
    [Test]
    procedure CardPartOfCard_LongInteger_Reads()
    var
        Pg: TestPage "TP Cue Card Host";
    begin
        Initialize();
        Store(1000, 0);
        Pg.OpenView();
        CheckCardHost(Pg, 1,
            'Value|AsInteger|Number|Text|Short',
            '999+|1000|error TestAssertEquals: AssertEquals for Field: IntCue Expected = ''1000'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: IntCue Expected = ''1000'', Actual = ''999+''|equal');
        Pg.Close();
    end;

    // An Integer that stores 1000 in a cuegroup of a ListPart, host kind Card.
    [Test]
    procedure ListPartOfCard_LongInteger_Reads()
    var
        Pg: TestPage "TP Cue Card Host";
    begin
        Initialize();
        Store(1000, 0);
        Pg.OpenView();
        CheckCardHost(Pg, 6,
            'Value|AsInteger|Number|Text|Short',
            '999+|1000|error TestAssertEquals: AssertEquals for Field: IntCue Expected = ''1000'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: IntCue Expected = ''1000'', Actual = ''999+''|equal');
        Pg.Close();
    end;

    // An Integer that stores 1000 in a cuegroup of a CardPart, host kind Document.
    [Test]
    procedure CardPartOfDocument_LongInteger_Reads()
    var
        Pg: TestPage "TP Cue Document Host";
    begin
        Initialize();
        Store(1000, 0);
        Pg.OpenView();
        CheckDocumentHost(Pg, 1,
            'Value|AsInteger|Number|Text|Short',
            '999+|1000|error TestAssertEquals: AssertEquals for Field: IntCue Expected = ''1000'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: IntCue Expected = ''1000'', Actual = ''999+''|equal');
        Pg.Close();
    end;

    // An Integer that stores 1000 in a cuegroup of a ListPart, host kind Document.
    [Test]
    procedure ListPartOfDocument_LongInteger_Reads()
    var
        Pg: TestPage "TP Cue Document Host";
    begin
        Initialize();
        Store(1000, 0);
        Pg.OpenView();
        CheckDocumentHost(Pg, 6,
            'Value|AsInteger|Number|Text|Short',
            '999+|1000|error TestAssertEquals: AssertEquals for Field: IntCue Expected = ''1000'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: IntCue Expected = ''1000'', Actual = ''999+''|equal');
        Pg.Close();
    end;

    // An Integer that stores 1000 in a cuegroup of a CardPart, host kind List.
    [Test]
    procedure CardPartOfList_LongInteger_Reads()
    var
        Pg: TestPage "TP Cue List Host";
    begin
        Initialize();
        Store(1000, 0);
        Pg.OpenView();
        CheckListHost(Pg, 1,
            'Value|AsInteger|Number|Text|Short',
            '999+|1000|error TestAssertEquals: AssertEquals for Field: IntCue Expected = ''1000'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: IntCue Expected = ''1000'', Actual = ''999+''|equal');
        Pg.Close();
    end;

    // An Integer that stores 1000 in a cuegroup of a ListPart, host kind List.
    [Test]
    procedure ListPartOfList_LongInteger_Reads()
    var
        Pg: TestPage "TP Cue List Host";
    begin
        Initialize();
        Store(1000, 0);
        Pg.OpenView();
        CheckListHost(Pg, 6,
            'Value|AsInteger|Number|Text|Short',
            '999+|1000|error TestAssertEquals: AssertEquals for Field: IntCue Expected = ''1000'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: IntCue Expected = ''1000'', Actual = ''999+''|equal');
        Pg.Close();
    end;

    // An Integer that stores 1000 in a cuegroup of a CardPart, host kind ListPlus.
    [Test]
    procedure CardPartOfListPlus_LongInteger_Reads()
    var
        Pg: TestPage "TP Cue ListPlus Host";
    begin
        Initialize();
        Store(1000, 0);
        Pg.OpenView();
        CheckListPlusHost(Pg, 1,
            'Value|AsInteger|Number|Text|Short',
            '999+|1000|error TestAssertEquals: AssertEquals for Field: IntCue Expected = ''1000'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: IntCue Expected = ''1000'', Actual = ''999+''|equal');
        Pg.Close();
    end;

    // An Integer that stores 1000 in a cuegroup of a ListPart, host kind ListPlus.
    [Test]
    procedure ListPartOfListPlus_LongInteger_Reads()
    var
        Pg: TestPage "TP Cue ListPlus Host";
    begin
        Initialize();
        Store(1000, 0);
        Pg.OpenView();
        CheckListPlusHost(Pg, 6,
            'Value|AsInteger|Number|Text|Short',
            '999+|1000|error TestAssertEquals: AssertEquals for Field: IntCue Expected = ''1000'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: IntCue Expected = ''1000'', Actual = ''999+''|equal');
        Pg.Close();
    end;

    // An Integer that stores 1000 in a cuegroup of a CardPart, host kind Worksheet.
    [Test]
    procedure CardPartOfWorksheet_LongInteger_Reads()
    var
        Pg: TestPage "TP Cue Worksheet Host";
    begin
        Initialize();
        Store(1000, 0);
        Pg.OpenView();
        CheckWorksheetHost(Pg, 1,
            'Value|AsInteger|Number|Text|Short',
            '999+|1000|error TestAssertEquals: AssertEquals for Field: IntCue Expected = ''1000'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: IntCue Expected = ''1000'', Actual = ''999+''|equal');
        Pg.Close();
    end;

    // An Integer that stores 1000 in a cuegroup of a ListPart, host kind Worksheet.
    [Test]
    procedure ListPartOfWorksheet_LongInteger_Reads()
    var
        Pg: TestPage "TP Cue Worksheet Host";
    begin
        Initialize();
        Store(1000, 0);
        Pg.OpenView();
        CheckWorksheetHost(Pg, 6,
            'Value|AsInteger|Number|Text|Short',
            '999+|1000|error TestAssertEquals: AssertEquals for Field: IntCue Expected = ''1000'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: IntCue Expected = ''1000'', Actual = ''999+''|equal');
        Pg.Close();
    end;

    // An Integer that stores 1000 in a cuegroup of a CardPart, host kind NavigatePage.
    [Test]
    procedure CardPartOfNavigatePage_LongInteger_Reads()
    var
        Pg: TestPage "TP Cue NavigatePage Host";
    begin
        Initialize();
        Store(1000, 0);
        Pg.OpenView();
        CheckNavigatePageHost(Pg, 1,
            'Value|AsInteger|Number|Text|Short',
            '999+|1000|error TestAssertEquals: AssertEquals for Field: IntCue Expected = ''1000'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: IntCue Expected = ''1000'', Actual = ''999+''|equal');
        Pg.Close();
    end;

    // An Integer that stores 1000 in a cuegroup of a ListPart, host kind NavigatePage.
    [Test]
    procedure ListPartOfNavigatePage_LongInteger_Reads()
    var
        Pg: TestPage "TP Cue NavigatePage Host";
    begin
        Initialize();
        Store(1000, 0);
        Pg.OpenView();
        CheckNavigatePageHost(Pg, 6,
            'Value|AsInteger|Number|Text|Short',
            '999+|1000|error TestAssertEquals: AssertEquals for Field: IntCue Expected = ''1000'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: IntCue Expected = ''1000'', Actual = ''999+''|equal');
        Pg.Close();
    end;

    // Value of variables of each type and of a label in a cuegroup, on a Card without a source table.
    [Test]
    procedure NoSource_Plain_Value()
    var
        Pg: TestPage "TP Cue No Source";
    begin
        Initialize();
        Pg.OpenView();
        CheckNoSource(Pg, 1,
            'VarText|VarOption|VarBool|VarDec|VarInt|VarLong|InfoLabel',
            '0|1|0|1.50|5|999+|Info');
        Pg.Close();
    end;

    // The same through GetField, in a cuegroup.
    [Test]
    procedure NoSource_Plain_ValueById()
    var
        Pg: TestPage "TP Cue No Source";
    begin
        Initialize();
        Pg.OpenView();
        CheckNoSource(Pg, 8,
            'VarText|VarOption|VarBool|VarDec|VarInt|VarLong|InfoLabel',
            '0|1|0|1.50|5|999+|Info');
        Pg.Close();
    end;

    // AsInteger of the same controls in a cuegroup.
    [Test]
    procedure NoSource_Plain_AsInteger()
    var
        Pg: TestPage "TP Cue No Source";
    begin
        Initialize();
        Pg.OpenView();
        CheckNoSource(Pg, 15,
            'VarText|VarOption|VarBool|VarDec|VarInt|VarLong',
            '0|1|0|2|5|1000');
        Pg.Close();
    end;

    // AsDecimal of the same controls in a cuegroup.
    [Test]
    procedure NoSource_Plain_AsDecimal()
    var
        Pg: TestPage "TP Cue No Source";
    begin
        Initialize();
        Pg.OpenView();
        CheckNoSource(Pg, 21,
            'VarText|VarOption|VarBool|VarDec|VarInt|VarLong',
            '0|1|0|1.5|5|1000');
        Pg.Close();
    end;

    // AsBoolean of the same controls in a cuegroup.
    [Test]
    procedure NoSource_Plain_AsBoolean()
    var
        Pg: TestPage "TP Cue No Source";
    begin
        Initialize();
        Pg.OpenView();
        CheckNoSource(Pg, 27,
            'VarText|VarOption|VarBool|VarDec|VarInt|VarLong',
            'error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.|' +
            'error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.|' +
            'error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.|' +
            'error Argument: Invalid Conversion. Source: Decimal, Destination: NavBoolean.|' +
            'error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.|' +
            'error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.');
        Pg.Close();
    end;

    // AssertEquals of the stored value, of '0' and of '999+' in a cuegroup.
    [Test]
    procedure NoSource_Plain_AssertEquals()
    var
        Pg: TestPage "TP Cue No Source";
    begin
        Initialize();
        Pg.OpenView();
        CheckNoSource(Pg, 33,
            'VarText_Stored|VarText_Zero|VarText_Short|VarOption_Stored|VarOption_Zero|VarOption_Short|VarBool_Stored|VarBool_Zero|' +
            'VarBool_Short|VarDec_Stored|VarDec_Zero|VarDec_Short|VarInt_Stored|VarInt_Zero|VarInt_Short|VarLong_Stored|VarLong_Zero|' +
            'VarLong_Short',
            'error TestAssertEquals: AssertEquals for Field: VarText Expected = ''Alpha'', Actual = ''0''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: VarText Expected = ''999+'', Actual = ''0''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: VarOption Expected = ''0'', Actual = ''1''|' +
            'error TestAssertEquals: AssertEquals for Field: VarOption Expected = ''999+'', Actual = ''1''|' +
            'error TestAssertEquals: AssertEquals for Field: VarBool Expected = ''Yes'', Actual = ''0''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: VarBool Expected = ''999+'', Actual = ''0''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: VarDec Expected = ''0'', Actual = ''1.50''|' +
            'error TestAssertEquals: AssertEquals for Field: VarDec Expected = ''999+'', Actual = ''1.50''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: VarInt Expected = ''0'', Actual = ''5''|' +
            'error TestAssertEquals: AssertEquals for Field: VarInt Expected = ''999+'', Actual = ''5''|' +
            'error TestAssertEquals: AssertEquals for Field: VarLong Expected = ''1000'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: VarLong Expected = ''0'', Actual = ''999+''|equal');
        Pg.Close();
    end;

    // Value of variables of each type and of a label in a wide cuegroup, on a Card without a source table.
    [Test]
    procedure NoSource_Wide_Value()
    var
        Pg: TestPage "TP Cue No Source";
    begin
        Initialize();
        Pg.OpenView();
        CheckNoSource(Pg, 51,
            'WideVarText|WideVarOption|WideVarBool|WideVarDec|WideVarInt|WideVarLong|WideInfoLabel',
            '0|1|0|1.50|5|999+|Wide info');
        Pg.Close();
    end;

    // The same through GetField, in a wide cuegroup.
    [Test]
    procedure NoSource_Wide_ValueById()
    var
        Pg: TestPage "TP Cue No Source";
    begin
        Initialize();
        Pg.OpenView();
        CheckNoSource(Pg, 58,
            'WideVarText|WideVarOption|WideVarBool|WideVarDec|WideVarInt|WideVarLong|WideInfoLabel',
            '0|1|0|1.50|5|999+|Wide info');
        Pg.Close();
    end;

    // AsInteger of the same controls in a wide cuegroup.
    [Test]
    procedure NoSource_Wide_AsInteger()
    var
        Pg: TestPage "TP Cue No Source";
    begin
        Initialize();
        Pg.OpenView();
        CheckNoSource(Pg, 65,
            'WideVarText|WideVarOption|WideVarBool|WideVarDec|WideVarInt|WideVarLong',
            '0|1|0|2|5|1000');
        Pg.Close();
    end;

    // AsDecimal of the same controls in a wide cuegroup.
    [Test]
    procedure NoSource_Wide_AsDecimal()
    var
        Pg: TestPage "TP Cue No Source";
    begin
        Initialize();
        Pg.OpenView();
        CheckNoSource(Pg, 71,
            'WideVarText|WideVarOption|WideVarBool|WideVarDec|WideVarInt|WideVarLong',
            '0|1|0|1.5|5|1000');
        Pg.Close();
    end;

    // AsBoolean of the same controls in a wide cuegroup.
    [Test]
    procedure NoSource_Wide_AsBoolean()
    var
        Pg: TestPage "TP Cue No Source";
    begin
        Initialize();
        Pg.OpenView();
        CheckNoSource(Pg, 77,
            'WideVarText|WideVarOption|WideVarBool|WideVarDec|WideVarInt|WideVarLong',
            'error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.|' +
            'error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.|' +
            'error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.|' +
            'error Argument: Invalid Conversion. Source: Decimal, Destination: NavBoolean.|' +
            'error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.|' +
            'error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.');
        Pg.Close();
    end;

    // AssertEquals of the stored value, of '0' and of '999+' in a wide cuegroup.
    [Test]
    procedure NoSource_Wide_AssertEquals()
    var
        Pg: TestPage "TP Cue No Source";
    begin
        Initialize();
        Pg.OpenView();
        CheckNoSource(Pg, 83,
            'WideVarText_Stored|WideVarText_Zero|WideVarText_Short|WideVarOption_Stored|WideVarOption_Zero|WideVarOption_Short|' +
            'WideVarBool_Stored|WideVarBool_Zero|WideVarBool_Short|WideVarDec_Stored|WideVarDec_Zero|WideVarDec_Short|WideVarInt_Stored|' +
            'WideVarInt_Zero|WideVarInt_Short|WideVarLong_Stored|WideVarLong_Zero|WideVarLong_Short',
            'error TestAssertEquals: AssertEquals for Field: WideVarText Expected = ''Alpha'', Actual = ''0''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: WideVarText Expected = ''999+'', Actual = ''0''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: WideVarOption Expected = ''0'', Actual = ''1''|' +
            'error TestAssertEquals: AssertEquals for Field: WideVarOption Expected = ''999+'', Actual = ''1''|' +
            'error TestAssertEquals: AssertEquals for Field: WideVarBool Expected = ''Yes'', Actual = ''0''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: WideVarBool Expected = ''999+'', Actual = ''0''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: WideVarDec Expected = ''0'', Actual = ''1.50''|' +
            'error TestAssertEquals: AssertEquals for Field: WideVarDec Expected = ''999+'', Actual = ''1.50''|equal|' +
            'error TestAssertEquals: AssertEquals for Field: WideVarInt Expected = ''0'', Actual = ''5''|' +
            'error TestAssertEquals: AssertEquals for Field: WideVarInt Expected = ''999+'', Actual = ''5''|' +
            'error TestAssertEquals: AssertEquals for Field: WideVarLong Expected = ''1000'', Actual = ''999+''|' +
            'error TestAssertEquals: AssertEquals for Field: WideVarLong Expected = ''0'', Actual = ''999+''|equal');
        Pg.Close();
    end;

    [TryFunction]
    local procedure TryWorksheet1(var Pg: TestPage "TP Cue On Worksheet"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            1: Shown := Pg.IntCue.Value();
            2: Shown := Format(Pg.IntCue.AsInteger(), 0, 9);
            3: Pg.IntCue.AssertEquals(1000);
            4: Pg.IntCue.AssertEquals('1000');
            5: Pg.IntCue.AssertEquals('999+');
            6: Shown := Pg.TextCue.Value();
            7: Shown := Format(Pg.TextCue.AsInteger(), 0, 9);
            8: Pg.TextCue.AssertEquals('0');
            9: Pg.TextCue.AssertEquals('Alpha');
        end;
    end;

    local procedure ReadWorksheet(var Pg: TestPage "TP Cue On Worksheet"; Cell: Integer): Text
    var
        Shown: Text;
        Done: Boolean;
    begin
        ClearLastError();
        case (Cell - 1) div 40 of
            0: Done := TryWorksheet1(Pg, Cell, Shown);
        end;
        if Done then
            exit(Shown);
        exit(Failure());
    end;

    /// Reads the cells from First on, one for each name in Cells, and compares each with its value in Expected (one value: for all).
    local procedure CheckWorksheet(var Pg: TestPage "TP Cue On Worksheet"; First: Integer; Cells: Text; Expected: Text)
    var
        Names: List of [Text];
        Values: List of [Text];
        i: Integer;
    begin
        Names := Cells.Split('|');
        Values := Expected.Split('|');
        Assert.IsTrue(Values.Count() in [1, Names.Count()], 'one value, or one for each cell');
        for i := 1 to Names.Count() do
            if Values.Count() = 1 then
                Assert.AreEqual(Values.Get(1), ReadWorksheet(Pg, First + i - 1), Names.Get(i))
            else
                Assert.AreEqual(Values.Get(i), ReadWorksheet(Pg, First + i - 1), Names.Get(i));
    end;

    [TryFunction]
    local procedure TryListPlus1(var Pg: TestPage "TP Cue On ListPlus"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            1: Shown := Pg.IntCue.Value();
            2: Shown := Format(Pg.IntCue.AsInteger(), 0, 9);
            3: Pg.IntCue.AssertEquals(1000);
            4: Pg.IntCue.AssertEquals('1000');
            5: Pg.IntCue.AssertEquals('999+');
            6: Shown := Pg.TextCue.Value();
            7: Shown := Format(Pg.TextCue.AsInteger(), 0, 9);
            8: Pg.TextCue.AssertEquals('0');
            9: Pg.TextCue.AssertEquals('Alpha');
        end;
    end;

    local procedure ReadListPlus(var Pg: TestPage "TP Cue On ListPlus"; Cell: Integer): Text
    var
        Shown: Text;
        Done: Boolean;
    begin
        ClearLastError();
        case (Cell - 1) div 40 of
            0: Done := TryListPlus1(Pg, Cell, Shown);
        end;
        if Done then
            exit(Shown);
        exit(Failure());
    end;

    /// Reads the cells from First on, one for each name in Cells, and compares each with its value in Expected (one value: for all).
    local procedure CheckListPlus(var Pg: TestPage "TP Cue On ListPlus"; First: Integer; Cells: Text; Expected: Text)
    var
        Names: List of [Text];
        Values: List of [Text];
        i: Integer;
    begin
        Names := Cells.Split('|');
        Values := Expected.Split('|');
        Assert.IsTrue(Values.Count() in [1, Names.Count()], 'one value, or one for each cell');
        for i := 1 to Names.Count() do
            if Values.Count() = 1 then
                Assert.AreEqual(Values.Get(1), ReadListPlus(Pg, First + i - 1), Names.Get(i))
            else
                Assert.AreEqual(Values.Get(i), ReadListPlus(Pg, First + i - 1), Names.Get(i));
    end;

    [TryFunction]
    local procedure TryNavigatePage1(var Pg: TestPage "TP Cue On NavigatePage"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            1: Shown := Pg.IntCue.Value();
            2: Shown := Format(Pg.IntCue.AsInteger(), 0, 9);
            3: Pg.IntCue.AssertEquals(1000);
            4: Pg.IntCue.AssertEquals('1000');
            5: Pg.IntCue.AssertEquals('999+');
            6: Shown := Pg.TextCue.Value();
            7: Shown := Format(Pg.TextCue.AsInteger(), 0, 9);
            8: Pg.TextCue.AssertEquals('0');
            9: Pg.TextCue.AssertEquals('Alpha');
        end;
    end;

    local procedure ReadNavigatePage(var Pg: TestPage "TP Cue On NavigatePage"; Cell: Integer): Text
    var
        Shown: Text;
        Done: Boolean;
    begin
        ClearLastError();
        case (Cell - 1) div 40 of
            0: Done := TryNavigatePage1(Pg, Cell, Shown);
        end;
        if Done then
            exit(Shown);
        exit(Failure());
    end;

    /// Reads the cells from First on, one for each name in Cells, and compares each with its value in Expected (one value: for all).
    local procedure CheckNavigatePage(var Pg: TestPage "TP Cue On NavigatePage"; First: Integer; Cells: Text; Expected: Text)
    var
        Names: List of [Text];
        Values: List of [Text];
        i: Integer;
    begin
        Names := Cells.Split('|');
        Values := Expected.Split('|');
        Assert.IsTrue(Values.Count() in [1, Names.Count()], 'one value, or one for each cell');
        for i := 1 to Names.Count() do
            if Values.Count() = 1 then
                Assert.AreEqual(Values.Get(1), ReadNavigatePage(Pg, First + i - 1), Names.Get(i))
            else
                Assert.AreEqual(Values.Get(i), ReadNavigatePage(Pg, First + i - 1), Names.Get(i));
    end;

    [TryFunction]
    local procedure TryStandardDialog1(var Pg: TestPage "TP Cue On StandardDialog"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            1: Shown := Pg.IntCue.Value();
            2: Shown := Format(Pg.IntCue.AsInteger(), 0, 9);
            3: Pg.IntCue.AssertEquals(1000);
            4: Pg.IntCue.AssertEquals('1000');
            5: Pg.IntCue.AssertEquals('999+');
            6: Shown := Pg.TextCue.Value();
            7: Shown := Format(Pg.TextCue.AsInteger(), 0, 9);
            8: Pg.TextCue.AssertEquals('0');
            9: Pg.TextCue.AssertEquals('Alpha');
        end;
    end;

    local procedure ReadStandardDialog(var Pg: TestPage "TP Cue On StandardDialog"; Cell: Integer): Text
    var
        Shown: Text;
        Done: Boolean;
    begin
        ClearLastError();
        case (Cell - 1) div 40 of
            0: Done := TryStandardDialog1(Pg, Cell, Shown);
        end;
        if Done then
            exit(Shown);
        exit(Failure());
    end;

    /// Reads the cells from First on, one for each name in Cells, and compares each with its value in Expected (one value: for all).
    local procedure CheckStandardDialog(var Pg: TestPage "TP Cue On StandardDialog"; First: Integer; Cells: Text; Expected: Text)
    var
        Names: List of [Text];
        Values: List of [Text];
        i: Integer;
    begin
        Names := Cells.Split('|');
        Values := Expected.Split('|');
        Assert.IsTrue(Values.Count() in [1, Names.Count()], 'one value, or one for each cell');
        for i := 1 to Names.Count() do
            if Values.Count() = 1 then
                Assert.AreEqual(Values.Get(1), ReadStandardDialog(Pg, First + i - 1), Names.Get(i))
            else
                Assert.AreEqual(Values.Get(i), ReadStandardDialog(Pg, First + i - 1), Names.Get(i));
    end;

    [TryFunction]
    local procedure TryConfirmationDialog1(var Pg: TestPage "TP Cue On ConfirmationDialog"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            1: Shown := Pg.IntCue.Value();
            2: Shown := Format(Pg.IntCue.AsInteger(), 0, 9);
            3: Pg.IntCue.AssertEquals(1000);
            4: Pg.IntCue.AssertEquals('1000');
            5: Pg.IntCue.AssertEquals('999+');
            6: Shown := Pg.TextCue.Value();
            7: Shown := Format(Pg.TextCue.AsInteger(), 0, 9);
            8: Pg.TextCue.AssertEquals('0');
            9: Pg.TextCue.AssertEquals('Alpha');
        end;
    end;

    local procedure ReadConfirmationDialog(var Pg: TestPage "TP Cue On ConfirmationDialog"; Cell: Integer): Text
    var
        Shown: Text;
        Done: Boolean;
    begin
        ClearLastError();
        case (Cell - 1) div 40 of
            0: Done := TryConfirmationDialog1(Pg, Cell, Shown);
        end;
        if Done then
            exit(Shown);
        exit(Failure());
    end;

    /// Reads the cells from First on, one for each name in Cells, and compares each with its value in Expected (one value: for all).
    local procedure CheckConfirmationDialog(var Pg: TestPage "TP Cue On ConfirmationDialog"; First: Integer; Cells: Text; Expected: Text)
    var
        Names: List of [Text];
        Values: List of [Text];
        i: Integer;
    begin
        Names := Cells.Split('|');
        Values := Expected.Split('|');
        Assert.IsTrue(Values.Count() in [1, Names.Count()], 'one value, or one for each cell');
        for i := 1 to Names.Count() do
            if Values.Count() = 1 then
                Assert.AreEqual(Values.Get(1), ReadConfirmationDialog(Pg, First + i - 1), Names.Get(i))
            else
                Assert.AreEqual(Values.Get(i), ReadConfirmationDialog(Pg, First + i - 1), Names.Get(i));
    end;

    [TryFunction]
    local procedure TryNoPageType1(var Pg: TestPage "TP Cue On NoPageType"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            1: Shown := Pg.IntCue.Value();
            2: Shown := Format(Pg.IntCue.AsInteger(), 0, 9);
            3: Pg.IntCue.AssertEquals(1000);
            4: Pg.IntCue.AssertEquals('1000');
            5: Pg.IntCue.AssertEquals('999+');
            6: Shown := Pg.TextCue.Value();
            7: Shown := Format(Pg.TextCue.AsInteger(), 0, 9);
            8: Pg.TextCue.AssertEquals('0');
            9: Pg.TextCue.AssertEquals('Alpha');
        end;
    end;

    local procedure ReadNoPageType(var Pg: TestPage "TP Cue On NoPageType"; Cell: Integer): Text
    var
        Shown: Text;
        Done: Boolean;
    begin
        ClearLastError();
        case (Cell - 1) div 40 of
            0: Done := TryNoPageType1(Pg, Cell, Shown);
        end;
        if Done then
            exit(Shown);
        exit(Failure());
    end;

    /// Reads the cells from First on, one for each name in Cells, and compares each with its value in Expected (one value: for all).
    local procedure CheckNoPageType(var Pg: TestPage "TP Cue On NoPageType"; First: Integer; Cells: Text; Expected: Text)
    var
        Names: List of [Text];
        Values: List of [Text];
        i: Integer;
    begin
        Names := Cells.Split('|');
        Values := Expected.Split('|');
        Assert.IsTrue(Values.Count() in [1, Names.Count()], 'one value, or one for each cell');
        for i := 1 to Names.Count() do
            if Values.Count() = 1 then
                Assert.AreEqual(Values.Get(1), ReadNoPageType(Pg, First + i - 1), Names.Get(i))
            else
                Assert.AreEqual(Values.Get(i), ReadNoPageType(Pg, First + i - 1), Names.Get(i));
    end;

    [TryFunction]
    local procedure TryCardHost1(var Pg: TestPage "TP Cue Card Host"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            1: Shown := Pg.CardPart.IntCue.Value();
            2: Shown := Format(Pg.CardPart.IntCue.AsInteger(), 0, 9);
            3: Pg.CardPart.IntCue.AssertEquals(1000);
            4: Pg.CardPart.IntCue.AssertEquals('1000');
            5: Pg.CardPart.IntCue.AssertEquals('999+');
            6: Shown := Pg.ListPart.IntCue.Value();
            7: Shown := Format(Pg.ListPart.IntCue.AsInteger(), 0, 9);
            8: Pg.ListPart.IntCue.AssertEquals(1000);
            9: Pg.ListPart.IntCue.AssertEquals('1000');
            10: Pg.ListPart.IntCue.AssertEquals('999+');
        end;
    end;

    local procedure ReadCardHost(var Pg: TestPage "TP Cue Card Host"; Cell: Integer): Text
    var
        Shown: Text;
        Done: Boolean;
    begin
        ClearLastError();
        case (Cell - 1) div 40 of
            0: Done := TryCardHost1(Pg, Cell, Shown);
        end;
        if Done then
            exit(Shown);
        exit(Failure());
    end;

    /// Reads the cells from First on, one for each name in Cells, and compares each with its value in Expected (one value: for all).
    local procedure CheckCardHost(var Pg: TestPage "TP Cue Card Host"; First: Integer; Cells: Text; Expected: Text)
    var
        Names: List of [Text];
        Values: List of [Text];
        i: Integer;
    begin
        Names := Cells.Split('|');
        Values := Expected.Split('|');
        Assert.IsTrue(Values.Count() in [1, Names.Count()], 'one value, or one for each cell');
        for i := 1 to Names.Count() do
            if Values.Count() = 1 then
                Assert.AreEqual(Values.Get(1), ReadCardHost(Pg, First + i - 1), Names.Get(i))
            else
                Assert.AreEqual(Values.Get(i), ReadCardHost(Pg, First + i - 1), Names.Get(i));
    end;

    [TryFunction]
    local procedure TryDocumentHost1(var Pg: TestPage "TP Cue Document Host"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            1: Shown := Pg.CardPart.IntCue.Value();
            2: Shown := Format(Pg.CardPart.IntCue.AsInteger(), 0, 9);
            3: Pg.CardPart.IntCue.AssertEquals(1000);
            4: Pg.CardPart.IntCue.AssertEquals('1000');
            5: Pg.CardPart.IntCue.AssertEquals('999+');
            6: Shown := Pg.ListPart.IntCue.Value();
            7: Shown := Format(Pg.ListPart.IntCue.AsInteger(), 0, 9);
            8: Pg.ListPart.IntCue.AssertEquals(1000);
            9: Pg.ListPart.IntCue.AssertEquals('1000');
            10: Pg.ListPart.IntCue.AssertEquals('999+');
        end;
    end;

    local procedure ReadDocumentHost(var Pg: TestPage "TP Cue Document Host"; Cell: Integer): Text
    var
        Shown: Text;
        Done: Boolean;
    begin
        ClearLastError();
        case (Cell - 1) div 40 of
            0: Done := TryDocumentHost1(Pg, Cell, Shown);
        end;
        if Done then
            exit(Shown);
        exit(Failure());
    end;

    /// Reads the cells from First on, one for each name in Cells, and compares each with its value in Expected (one value: for all).
    local procedure CheckDocumentHost(var Pg: TestPage "TP Cue Document Host"; First: Integer; Cells: Text; Expected: Text)
    var
        Names: List of [Text];
        Values: List of [Text];
        i: Integer;
    begin
        Names := Cells.Split('|');
        Values := Expected.Split('|');
        Assert.IsTrue(Values.Count() in [1, Names.Count()], 'one value, or one for each cell');
        for i := 1 to Names.Count() do
            if Values.Count() = 1 then
                Assert.AreEqual(Values.Get(1), ReadDocumentHost(Pg, First + i - 1), Names.Get(i))
            else
                Assert.AreEqual(Values.Get(i), ReadDocumentHost(Pg, First + i - 1), Names.Get(i));
    end;

    [TryFunction]
    local procedure TryListHost1(var Pg: TestPage "TP Cue List Host"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            1: Shown := Pg.CardPart.IntCue.Value();
            2: Shown := Format(Pg.CardPart.IntCue.AsInteger(), 0, 9);
            3: Pg.CardPart.IntCue.AssertEquals(1000);
            4: Pg.CardPart.IntCue.AssertEquals('1000');
            5: Pg.CardPart.IntCue.AssertEquals('999+');
            6: Shown := Pg.ListPart.IntCue.Value();
            7: Shown := Format(Pg.ListPart.IntCue.AsInteger(), 0, 9);
            8: Pg.ListPart.IntCue.AssertEquals(1000);
            9: Pg.ListPart.IntCue.AssertEquals('1000');
            10: Pg.ListPart.IntCue.AssertEquals('999+');
        end;
    end;

    local procedure ReadListHost(var Pg: TestPage "TP Cue List Host"; Cell: Integer): Text
    var
        Shown: Text;
        Done: Boolean;
    begin
        ClearLastError();
        case (Cell - 1) div 40 of
            0: Done := TryListHost1(Pg, Cell, Shown);
        end;
        if Done then
            exit(Shown);
        exit(Failure());
    end;

    /// Reads the cells from First on, one for each name in Cells, and compares each with its value in Expected (one value: for all).
    local procedure CheckListHost(var Pg: TestPage "TP Cue List Host"; First: Integer; Cells: Text; Expected: Text)
    var
        Names: List of [Text];
        Values: List of [Text];
        i: Integer;
    begin
        Names := Cells.Split('|');
        Values := Expected.Split('|');
        Assert.IsTrue(Values.Count() in [1, Names.Count()], 'one value, or one for each cell');
        for i := 1 to Names.Count() do
            if Values.Count() = 1 then
                Assert.AreEqual(Values.Get(1), ReadListHost(Pg, First + i - 1), Names.Get(i))
            else
                Assert.AreEqual(Values.Get(i), ReadListHost(Pg, First + i - 1), Names.Get(i));
    end;

    [TryFunction]
    local procedure TryListPlusHost1(var Pg: TestPage "TP Cue ListPlus Host"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            1: Shown := Pg.CardPart.IntCue.Value();
            2: Shown := Format(Pg.CardPart.IntCue.AsInteger(), 0, 9);
            3: Pg.CardPart.IntCue.AssertEquals(1000);
            4: Pg.CardPart.IntCue.AssertEquals('1000');
            5: Pg.CardPart.IntCue.AssertEquals('999+');
            6: Shown := Pg.ListPart.IntCue.Value();
            7: Shown := Format(Pg.ListPart.IntCue.AsInteger(), 0, 9);
            8: Pg.ListPart.IntCue.AssertEquals(1000);
            9: Pg.ListPart.IntCue.AssertEquals('1000');
            10: Pg.ListPart.IntCue.AssertEquals('999+');
        end;
    end;

    local procedure ReadListPlusHost(var Pg: TestPage "TP Cue ListPlus Host"; Cell: Integer): Text
    var
        Shown: Text;
        Done: Boolean;
    begin
        ClearLastError();
        case (Cell - 1) div 40 of
            0: Done := TryListPlusHost1(Pg, Cell, Shown);
        end;
        if Done then
            exit(Shown);
        exit(Failure());
    end;

    /// Reads the cells from First on, one for each name in Cells, and compares each with its value in Expected (one value: for all).
    local procedure CheckListPlusHost(var Pg: TestPage "TP Cue ListPlus Host"; First: Integer; Cells: Text; Expected: Text)
    var
        Names: List of [Text];
        Values: List of [Text];
        i: Integer;
    begin
        Names := Cells.Split('|');
        Values := Expected.Split('|');
        Assert.IsTrue(Values.Count() in [1, Names.Count()], 'one value, or one for each cell');
        for i := 1 to Names.Count() do
            if Values.Count() = 1 then
                Assert.AreEqual(Values.Get(1), ReadListPlusHost(Pg, First + i - 1), Names.Get(i))
            else
                Assert.AreEqual(Values.Get(i), ReadListPlusHost(Pg, First + i - 1), Names.Get(i));
    end;

    [TryFunction]
    local procedure TryWorksheetHost1(var Pg: TestPage "TP Cue Worksheet Host"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            1: Shown := Pg.CardPart.IntCue.Value();
            2: Shown := Format(Pg.CardPart.IntCue.AsInteger(), 0, 9);
            3: Pg.CardPart.IntCue.AssertEquals(1000);
            4: Pg.CardPart.IntCue.AssertEquals('1000');
            5: Pg.CardPart.IntCue.AssertEquals('999+');
            6: Shown := Pg.ListPart.IntCue.Value();
            7: Shown := Format(Pg.ListPart.IntCue.AsInteger(), 0, 9);
            8: Pg.ListPart.IntCue.AssertEquals(1000);
            9: Pg.ListPart.IntCue.AssertEquals('1000');
            10: Pg.ListPart.IntCue.AssertEquals('999+');
        end;
    end;

    local procedure ReadWorksheetHost(var Pg: TestPage "TP Cue Worksheet Host"; Cell: Integer): Text
    var
        Shown: Text;
        Done: Boolean;
    begin
        ClearLastError();
        case (Cell - 1) div 40 of
            0: Done := TryWorksheetHost1(Pg, Cell, Shown);
        end;
        if Done then
            exit(Shown);
        exit(Failure());
    end;

    /// Reads the cells from First on, one for each name in Cells, and compares each with its value in Expected (one value: for all).
    local procedure CheckWorksheetHost(var Pg: TestPage "TP Cue Worksheet Host"; First: Integer; Cells: Text; Expected: Text)
    var
        Names: List of [Text];
        Values: List of [Text];
        i: Integer;
    begin
        Names := Cells.Split('|');
        Values := Expected.Split('|');
        Assert.IsTrue(Values.Count() in [1, Names.Count()], 'one value, or one for each cell');
        for i := 1 to Names.Count() do
            if Values.Count() = 1 then
                Assert.AreEqual(Values.Get(1), ReadWorksheetHost(Pg, First + i - 1), Names.Get(i))
            else
                Assert.AreEqual(Values.Get(i), ReadWorksheetHost(Pg, First + i - 1), Names.Get(i));
    end;

    [TryFunction]
    local procedure TryNavigatePageHost1(var Pg: TestPage "TP Cue NavigatePage Host"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            1: Shown := Pg.CardPart.IntCue.Value();
            2: Shown := Format(Pg.CardPart.IntCue.AsInteger(), 0, 9);
            3: Pg.CardPart.IntCue.AssertEquals(1000);
            4: Pg.CardPart.IntCue.AssertEquals('1000');
            5: Pg.CardPart.IntCue.AssertEquals('999+');
            6: Shown := Pg.ListPart.IntCue.Value();
            7: Shown := Format(Pg.ListPart.IntCue.AsInteger(), 0, 9);
            8: Pg.ListPart.IntCue.AssertEquals(1000);
            9: Pg.ListPart.IntCue.AssertEquals('1000');
            10: Pg.ListPart.IntCue.AssertEquals('999+');
        end;
    end;

    local procedure ReadNavigatePageHost(var Pg: TestPage "TP Cue NavigatePage Host"; Cell: Integer): Text
    var
        Shown: Text;
        Done: Boolean;
    begin
        ClearLastError();
        case (Cell - 1) div 40 of
            0: Done := TryNavigatePageHost1(Pg, Cell, Shown);
        end;
        if Done then
            exit(Shown);
        exit(Failure());
    end;

    /// Reads the cells from First on, one for each name in Cells, and compares each with its value in Expected (one value: for all).
    local procedure CheckNavigatePageHost(var Pg: TestPage "TP Cue NavigatePage Host"; First: Integer; Cells: Text; Expected: Text)
    var
        Names: List of [Text];
        Values: List of [Text];
        i: Integer;
    begin
        Names := Cells.Split('|');
        Values := Expected.Split('|');
        Assert.IsTrue(Values.Count() in [1, Names.Count()], 'one value, or one for each cell');
        for i := 1 to Names.Count() do
            if Values.Count() = 1 then
                Assert.AreEqual(Values.Get(1), ReadNavigatePageHost(Pg, First + i - 1), Names.Get(i))
            else
                Assert.AreEqual(Values.Get(i), ReadNavigatePageHost(Pg, First + i - 1), Names.Get(i));
    end;

    [TryFunction]
    local procedure TryNoSource1(var Pg: TestPage "TP Cue No Source"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            1: Shown := Pg.VarText.Value();
            2: Shown := Pg.VarOption.Value();
            3: Shown := Pg.VarBool.Value();
            4: Shown := Pg.VarDec.Value();
            5: Shown := Pg.VarInt.Value();
            6: Shown := Pg.VarLong.Value();
            7: Shown := Pg.InfoLabel.Value();
            8: Shown := Pg.GetField(1467803256).Value();
            9: Shown := Pg.GetField(907273274).Value();
            10: Shown := Pg.GetField(460654485).Value();
            11: Shown := Pg.GetField(128226289).Value();
            12: Shown := Pg.GetField(1101774718).Value();
            13: Shown := Pg.GetField(1342234167).Value();
            14: Shown := Pg.GetField(1818079416).Value();
            15: Shown := Format(Pg.VarText.AsInteger(), 0, 9);
            16: Shown := Format(Pg.VarOption.AsInteger(), 0, 9);
            17: Shown := Format(Pg.VarBool.AsInteger(), 0, 9);
            18: Shown := Format(Pg.VarDec.AsInteger(), 0, 9);
            19: Shown := Format(Pg.VarInt.AsInteger(), 0, 9);
            20: Shown := Format(Pg.VarLong.AsInteger(), 0, 9);
            21: Shown := Format(Pg.VarText.AsDecimal(), 0, 9);
            22: Shown := Format(Pg.VarOption.AsDecimal(), 0, 9);
            23: Shown := Format(Pg.VarBool.AsDecimal(), 0, 9);
            24: Shown := Format(Pg.VarDec.AsDecimal(), 0, 9);
            25: Shown := Format(Pg.VarInt.AsDecimal(), 0, 9);
            26: Shown := Format(Pg.VarLong.AsDecimal(), 0, 9);
            27: Shown := Format(Pg.VarText.AsBoolean(), 0, 9);
            28: Shown := Format(Pg.VarOption.AsBoolean(), 0, 9);
            29: Shown := Format(Pg.VarBool.AsBoolean(), 0, 9);
            30: Shown := Format(Pg.VarDec.AsBoolean(), 0, 9);
            31: Shown := Format(Pg.VarInt.AsBoolean(), 0, 9);
            32: Shown := Format(Pg.VarLong.AsBoolean(), 0, 9);
            33: Pg.VarText.AssertEquals('Alpha');
            34: Pg.VarText.AssertEquals('0');
            35: Pg.VarText.AssertEquals('999+');
            36: Pg.VarOption.AssertEquals(1);
            37: Pg.VarOption.AssertEquals('0');
            38: Pg.VarOption.AssertEquals('999+');
            39: Pg.VarBool.AssertEquals('Yes');
            40: Pg.VarBool.AssertEquals('0');
        end;
    end;

    [TryFunction]
    local procedure TryNoSource2(var Pg: TestPage "TP Cue No Source"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            41: Pg.VarBool.AssertEquals('999+');
            42: Pg.VarDec.AssertEquals(1.5);
            43: Pg.VarDec.AssertEquals('0');
            44: Pg.VarDec.AssertEquals('999+');
            45: Pg.VarInt.AssertEquals(5);
            46: Pg.VarInt.AssertEquals('0');
            47: Pg.VarInt.AssertEquals('999+');
            48: Pg.VarLong.AssertEquals(1000);
            49: Pg.VarLong.AssertEquals('0');
            50: Pg.VarLong.AssertEquals('999+');
            51: Shown := Pg.WideVarText.Value();
            52: Shown := Pg.WideVarOption.Value();
            53: Shown := Pg.WideVarBool.Value();
            54: Shown := Pg.WideVarDec.Value();
            55: Shown := Pg.WideVarInt.Value();
            56: Shown := Pg.WideVarLong.Value();
            57: Shown := Pg.WideInfoLabel.Value();
            58: Shown := Pg.GetField(609357711).Value();
            59: Shown := Pg.GetField(1996612303).Value();
            60: Shown := Pg.GetField(924964812).Value();
            61: Shown := Pg.GetField(1176501024).Value();
            62: Shown := Pg.GetField(734972961).Value();
            63: Shown := Pg.GetField(1525181136).Value();
            64: Shown := Pg.GetField(532252001).Value();
            65: Shown := Format(Pg.WideVarText.AsInteger(), 0, 9);
            66: Shown := Format(Pg.WideVarOption.AsInteger(), 0, 9);
            67: Shown := Format(Pg.WideVarBool.AsInteger(), 0, 9);
            68: Shown := Format(Pg.WideVarDec.AsInteger(), 0, 9);
            69: Shown := Format(Pg.WideVarInt.AsInteger(), 0, 9);
            70: Shown := Format(Pg.WideVarLong.AsInteger(), 0, 9);
            71: Shown := Format(Pg.WideVarText.AsDecimal(), 0, 9);
            72: Shown := Format(Pg.WideVarOption.AsDecimal(), 0, 9);
            73: Shown := Format(Pg.WideVarBool.AsDecimal(), 0, 9);
            74: Shown := Format(Pg.WideVarDec.AsDecimal(), 0, 9);
            75: Shown := Format(Pg.WideVarInt.AsDecimal(), 0, 9);
            76: Shown := Format(Pg.WideVarLong.AsDecimal(), 0, 9);
            77: Shown := Format(Pg.WideVarText.AsBoolean(), 0, 9);
            78: Shown := Format(Pg.WideVarOption.AsBoolean(), 0, 9);
            79: Shown := Format(Pg.WideVarBool.AsBoolean(), 0, 9);
            80: Shown := Format(Pg.WideVarDec.AsBoolean(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryNoSource3(var Pg: TestPage "TP Cue No Source"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            81: Shown := Format(Pg.WideVarInt.AsBoolean(), 0, 9);
            82: Shown := Format(Pg.WideVarLong.AsBoolean(), 0, 9);
            83: Pg.WideVarText.AssertEquals('Alpha');
            84: Pg.WideVarText.AssertEquals('0');
            85: Pg.WideVarText.AssertEquals('999+');
            86: Pg.WideVarOption.AssertEquals(1);
            87: Pg.WideVarOption.AssertEquals('0');
            88: Pg.WideVarOption.AssertEquals('999+');
            89: Pg.WideVarBool.AssertEquals('Yes');
            90: Pg.WideVarBool.AssertEquals('0');
            91: Pg.WideVarBool.AssertEquals('999+');
            92: Pg.WideVarDec.AssertEquals(1.5);
            93: Pg.WideVarDec.AssertEquals('0');
            94: Pg.WideVarDec.AssertEquals('999+');
            95: Pg.WideVarInt.AssertEquals(5);
            96: Pg.WideVarInt.AssertEquals('0');
            97: Pg.WideVarInt.AssertEquals('999+');
            98: Pg.WideVarLong.AssertEquals(1000);
            99: Pg.WideVarLong.AssertEquals('0');
            100: Pg.WideVarLong.AssertEquals('999+');
        end;
    end;

    local procedure ReadNoSource(var Pg: TestPage "TP Cue No Source"; Cell: Integer): Text
    var
        Shown: Text;
        Done: Boolean;
    begin
        ClearLastError();
        case (Cell - 1) div 40 of
            0: Done := TryNoSource1(Pg, Cell, Shown);
            1: Done := TryNoSource2(Pg, Cell, Shown);
            2: Done := TryNoSource3(Pg, Cell, Shown);
        end;
        if Done then
            exit(Shown);
        exit(Failure());
    end;

    /// Reads the cells from First on, one for each name in Cells, and compares each with its value in Expected (one value: for all).
    local procedure CheckNoSource(var Pg: TestPage "TP Cue No Source"; First: Integer; Cells: Text; Expected: Text)
    var
        Names: List of [Text];
        Values: List of [Text];
        i: Integer;
    begin
        Names := Cells.Split('|');
        Values := Expected.Split('|');
        Assert.IsTrue(Values.Count() in [1, Names.Count()], 'one value, or one for each cell');
        for i := 1 to Names.Count() do
            if Values.Count() = 1 then
                Assert.AreEqual(Values.Get(1), ReadNoSource(Pg, First + i - 1), Names.Get(i))
            else
                Assert.AreEqual(Values.Get(i), ReadNoSource(Pg, First + i - 1), Names.Get(i));
    end;
}
