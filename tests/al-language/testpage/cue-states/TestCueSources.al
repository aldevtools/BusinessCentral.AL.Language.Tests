// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/
//   dev-itpro/developer/methods-auto/testfield/testfield-value-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Assert; BC versions: 27.5+
//
// Area: the Value of a control in a plain and a wide cuegroup of a Card, by what the control shows (a table field, a page variable, an
// expression, a FlowField, each also from a page extension), with BlankZero and BlankNumbers on the control and on the table field, for
// twelve numbers and ordinals of an Integer, a BigInteger, a Boolean, an Option and an Enum; and a row with and without values for eight
// other types.
// Result: the type and the value alone decide. An Integer and the ordinal of an Option or an Enum show themselves, or `999+` with more
// than three characters (1000, -100); a BigInteger, a Boolean and every other type show `0`, blank or not. What the control shows, the
// page extension and the blank properties change nothing, nor does CuegroupLayout = Wide.
// The controls of the page extension state ApplicationArea = All: without it their tests failed in CI on BC 28 and 29.
// local object: the field classes, the properties and the extension controls are what is under test
enum 70247 "TP Cue Kind"
{
    Extensible = false;

    value(0; V0) { }
    value(1; V1) { }
    value(2; V2) { }
    value(9; V9) { }
    value(10; V10) { }
    value(99; V99) { }
    value(100; V100) { }
    value(999; V999) { }
    value(1000; V1000) { }
}

table 70247 "TP Cue Source Row"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(10; IntValue; Integer) { }
        field(20; IntFieldZero; Integer) { BlankZero = true; }
        field(30; IntFieldNums; Integer) { BlankNumbers = BlankNegAndZero; }
        field(11; BigValue; BigInteger) { }
        field(21; BigFieldZero; BigInteger) { BlankZero = true; }
        field(31; BigFieldNums; BigInteger) { BlankNumbers = BlankNegAndZero; }
        field(12; BoolValue; Boolean) { }
        field(22; BoolFieldZero; Boolean) { BlankZero = true; }
        field(32; BoolFieldNums; Boolean) { BlankNumbers = BlankNegAndZero; }
        field(13; OptValue; Option) { OptionMembers = Zero,One,Two; }
        field(23; OptFieldZero; Option) { BlankZero = true; OptionMembers = Zero,One,Two; }
        field(33; OptFieldNums; Option) { BlankNumbers = BlankNegAndZero; OptionMembers = Zero,One,Two; }
        field(14; EnumValue; Enum "TP Cue Kind") { }
        field(24; EnumFieldZero; Enum "TP Cue Kind") { BlankZero = true; }
        field(34; EnumFieldNums; Enum "TP Cue Kind") { BlankNumbers = BlankNegAndZero; }
        field(40; TextValue; Text[30]) { }
        field(41; CodeValue; Code[20]) { }
        field(42; DateValue; Date) { }
        field(43; TimeValue; Time) { }
        field(44; DateTimeValue; DateTime) { }
        field(45; GuidValue; Guid) { }
        field(46; DurationValue; Duration) { }
        field(47; FormulaValue; DateFormula) { }
        field(50; IntFlow; Integer) { FieldClass = FlowField; CalcFormula = lookup("TP Cue Source Row".IntValue where("No." = const('LINE'))); }
        field(51; BigFlow; BigInteger) { FieldClass = FlowField; CalcFormula = lookup("TP Cue Source Row".BigValue where("No." = const('LINE'))); }
        field(52; BoolFlow; Boolean) { FieldClass = FlowField; CalcFormula = lookup("TP Cue Source Row".BoolValue where("No." = const('LINE'))); }
        field(53; OptFlow; Option) { FieldClass = FlowField; CalcFormula = lookup("TP Cue Source Row".OptValue where("No." = const('LINE'))); OptionMembers = Zero,One,Two; }
        field(54; EnumFlow; Enum "TP Cue Kind") { FieldClass = FlowField; CalcFormula = lookup("TP Cue Source Row".EnumValue where("No." = const('LINE'))); }
        field(60; SumFlow; Integer) { FieldClass = FlowField; CalcFormula = sum("TP Cue Source Row".IntValue where("No." = const('LINE'))); }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

page 70247 "TP Cue Sources"
{
    PageType = Card;
    SourceTable = "TP Cue Source Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            cuegroup(SourceCues)
            {
                field(IntField; Rec.IntValue) { }
                field(BigField; Rec.BigValue) { }
                field(BoolField; Rec.BoolValue) { }
                field(OptField; Rec.OptValue) { }
                field(EnumField; Rec.EnumValue) { }
                field(IntVar; IntVar) { }
                field(BigVar; BigVar) { }
                field(BoolVar; BoolVar) { }
                field(OptVar; OptVar) { }
                field(EnumVar; EnumVar) { }
                field(IntExpr; IntVar + 0) { }
                field(BigExpr; BigVar + 0) { }
                field(BoolExpr; not NotVar) { }
                field(OptExpr; OptOf()) { }
                field(EnumExpr; EnumOf()) { }
                field(IntFlow; Rec.IntFlow) { }
                field(BigFlow; Rec.BigFlow) { }
                field(BoolFlow; Rec.BoolFlow) { }
                field(OptFlow; Rec.OptFlow) { }
                field(EnumFlow; Rec.EnumFlow) { }
                field(SumFlow; Rec.SumFlow) { }
            }
            cuegroup(SourceWideCues)
            {
                CuegroupLayout = Wide;

                field(WideIntField; Rec.IntValue) { }
                field(WideBigField; Rec.BigValue) { }
                field(WideBoolField; Rec.BoolValue) { }
                field(WideOptField; Rec.OptValue) { }
                field(WideEnumField; Rec.EnumValue) { }
                field(WideIntVar; IntVar) { }
                field(WideBigVar; BigVar) { }
                field(WideBoolVar; BoolVar) { }
                field(WideOptVar; OptVar) { }
                field(WideEnumVar; EnumVar) { }
                field(WideIntExpr; IntVar + 0) { }
                field(WideBigExpr; BigVar + 0) { }
                field(WideBoolExpr; not NotVar) { }
                field(WideOptExpr; OptOf()) { }
                field(WideEnumExpr; EnumOf()) { }
                field(WideIntFlow; Rec.IntFlow) { }
                field(WideBigFlow; Rec.BigFlow) { }
                field(WideBoolFlow; Rec.BoolFlow) { }
                field(WideOptFlow; Rec.OptFlow) { }
                field(WideEnumFlow; Rec.EnumFlow) { }
                field(WideSumFlow; Rec.SumFlow) { }
            }
            cuegroup(FormatCues)
            {
                field(IntCtlZero; Rec.IntValue) { BlankZero = true; }
                field(BigCtlZero; Rec.BigValue) { BlankZero = true; }
                field(BoolCtlZero; Rec.BoolValue) { BlankZero = true; }
                field(OptCtlZero; Rec.OptValue) { BlankZero = true; }
                field(EnumCtlZero; Rec.EnumValue) { BlankZero = true; }
                field(IntCtlNums; Rec.IntValue) { BlankNumbers = BlankNegAndZero; }
                field(BigCtlNums; Rec.BigValue) { BlankNumbers = BlankNegAndZero; }
                field(BoolCtlNums; Rec.BoolValue) { BlankNumbers = BlankNegAndZero; }
                field(OptCtlNums; Rec.OptValue) { BlankNumbers = BlankNegAndZero; }
                field(EnumCtlNums; Rec.EnumValue) { BlankNumbers = BlankNegAndZero; }
                field(IntFieldZero; Rec.IntFieldZero) { }
                field(BigFieldZero; Rec.BigFieldZero) { }
                field(BoolFieldZero; Rec.BoolFieldZero) { }
                field(OptFieldZero; Rec.OptFieldZero) { }
                field(EnumFieldZero; Rec.EnumFieldZero) { }
                field(IntFieldNums; Rec.IntFieldNums) { }
                field(BigFieldNums; Rec.BigFieldNums) { }
                field(BoolFieldNums; Rec.BoolFieldNums) { }
                field(OptFieldNums; Rec.OptFieldNums) { }
                field(EnumFieldNums; Rec.EnumFieldNums) { }
            }
            cuegroup(FormatWideCues)
            {
                CuegroupLayout = Wide;

                field(WideIntCtlZero; Rec.IntValue) { BlankZero = true; }
                field(WideBigCtlZero; Rec.BigValue) { BlankZero = true; }
                field(WideBoolCtlZero; Rec.BoolValue) { BlankZero = true; }
                field(WideOptCtlZero; Rec.OptValue) { BlankZero = true; }
                field(WideEnumCtlZero; Rec.EnumValue) { BlankZero = true; }
                field(WideIntCtlNums; Rec.IntValue) { BlankNumbers = BlankNegAndZero; }
                field(WideBigCtlNums; Rec.BigValue) { BlankNumbers = BlankNegAndZero; }
                field(WideBoolCtlNums; Rec.BoolValue) { BlankNumbers = BlankNegAndZero; }
                field(WideOptCtlNums; Rec.OptValue) { BlankNumbers = BlankNegAndZero; }
                field(WideEnumCtlNums; Rec.EnumValue) { BlankNumbers = BlankNegAndZero; }
                field(WideIntFieldZero; Rec.IntFieldZero) { }
                field(WideBigFieldZero; Rec.BigFieldZero) { }
                field(WideBoolFieldZero; Rec.BoolFieldZero) { }
                field(WideOptFieldZero; Rec.OptFieldZero) { }
                field(WideEnumFieldZero; Rec.EnumFieldZero) { }
                field(WideIntFieldNums; Rec.IntFieldNums) { }
                field(WideBigFieldNums; Rec.BigFieldNums) { }
                field(WideBoolFieldNums; Rec.BoolFieldNums) { }
                field(WideOptFieldNums; Rec.OptFieldNums) { }
                field(WideEnumFieldNums; Rec.EnumFieldNums) { }
            }
            cuegroup(TypeCues)
            {
                field(TextType; Rec.TextValue) { }
                field(CodeType; Rec.CodeValue) { }
                field(DateType; Rec.DateValue) { }
                field(TimeType; Rec.TimeValue) { }
                field(DateTimeType; Rec.DateTimeValue) { }
                field(GuidType; Rec.GuidValue) { }
                field(DurationType; Rec.DurationValue) { }
                field(FormulaType; Rec.FormulaValue) { }
            }
            cuegroup(TypeWideCues)
            {
                CuegroupLayout = Wide;

                field(WideTextType; Rec.TextValue) { }
                field(WideCodeType; Rec.CodeValue) { }
                field(WideDateType; Rec.DateValue) { }
                field(WideTimeType; Rec.TimeValue) { }
                field(WideDateTimeType; Rec.DateTimeValue) { }
                field(WideGuidType; Rec.GuidValue) { }
                field(WideDurationType; Rec.DurationValue) { }
                field(WideFormulaType; Rec.FormulaValue) { }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        IntVar := Rec.IntValue;
        BigVar := Rec.BigValue;
        BoolVar := Rec.BoolValue;
        OptVar := Rec.OptValue;
        EnumVar := Rec.EnumValue;
        NotVar := not BoolVar;
    end;

    var
        IntVar: Integer;
        BigVar: BigInteger;
        BoolVar: Boolean;
        OptVar: Option Zero,One,Two;
        EnumVar: Enum "TP Cue Kind";
        NotVar: Boolean;

    local procedure OptOf(): Option Zero,One,Two
    begin
        exit(OptVar);
    end;

    local procedure EnumOf(): Enum "TP Cue Kind"
    begin
        exit(EnumVar);
    end;
}

pageextension 70247 "TP Cue Sources Ext" extends "TP Cue Sources"
{
    layout
    {
        addlast(Content)
        {
            cuegroup(ExtCues)
            {
                field(ExtIntField; Rec.IntValue) { ApplicationArea = All; }
                field(ExtBigField; Rec.BigValue) { ApplicationArea = All; }
                field(ExtBoolField; Rec.BoolValue) { ApplicationArea = All; }
                field(ExtOptField; Rec.OptValue) { ApplicationArea = All; }
                field(ExtEnumField; Rec.EnumValue) { ApplicationArea = All; }
                field(ExtIntVar; ExtIntVar) { ApplicationArea = All; }
                field(ExtBigVar; ExtBigVar) { ApplicationArea = All; }
                field(ExtBoolVar; ExtBoolVar) { ApplicationArea = All; }
                field(ExtOptVar; ExtOptVar) { ApplicationArea = All; }
                field(ExtEnumVar; ExtEnumVar) { ApplicationArea = All; }
                field(ExtIntFlow; Rec.IntFlow) { ApplicationArea = All; }
                field(ExtBigFlow; Rec.BigFlow) { ApplicationArea = All; }
                field(ExtBoolFlow; Rec.BoolFlow) { ApplicationArea = All; }
                field(ExtOptFlow; Rec.OptFlow) { ApplicationArea = All; }
                field(ExtEnumFlow; Rec.EnumFlow) { ApplicationArea = All; }
            }
            cuegroup(ExtWideCues)
            {
                CuegroupLayout = Wide;

                field(WideExtIntField; Rec.IntValue) { ApplicationArea = All; }
                field(WideExtBigField; Rec.BigValue) { ApplicationArea = All; }
                field(WideExtBoolField; Rec.BoolValue) { ApplicationArea = All; }
                field(WideExtOptField; Rec.OptValue) { ApplicationArea = All; }
                field(WideExtEnumField; Rec.EnumValue) { ApplicationArea = All; }
                field(WideExtIntVar; ExtIntVar) { ApplicationArea = All; }
                field(WideExtBigVar; ExtBigVar) { ApplicationArea = All; }
                field(WideExtBoolVar; ExtBoolVar) { ApplicationArea = All; }
                field(WideExtOptVar; ExtOptVar) { ApplicationArea = All; }
                field(WideExtEnumVar; ExtEnumVar) { ApplicationArea = All; }
                field(WideExtIntFlow; Rec.IntFlow) { ApplicationArea = All; }
                field(WideExtBigFlow; Rec.BigFlow) { ApplicationArea = All; }
                field(WideExtBoolFlow; Rec.BoolFlow) { ApplicationArea = All; }
                field(WideExtOptFlow; Rec.OptFlow) { ApplicationArea = All; }
                field(WideExtEnumFlow; Rec.EnumFlow) { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        ExtIntVar := Rec.IntValue;
        ExtBigVar := Rec.BigValue;
        ExtBoolVar := Rec.BoolValue;
        ExtOptVar := Rec.OptValue;
        ExtEnumVar := Rec.EnumValue;
    end;

    var
        ExtIntVar: Integer;
        ExtBigVar: BigInteger;
        ExtBoolVar: Boolean;
        ExtOptVar: Option Zero,One,Two;
        ExtEnumVar: Enum "TP Cue Kind";
}

codeunit 70247 "TP Cue Source Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    local procedure Initialize()
    var
        Row: Record "TP Cue Source Row";
    begin
        Row.DeleteAll();
    end;

    // The row the page shows, and the row the lookups and the sum read.
    local procedure Store(Number: Integer)
    begin
        StoreAs('CARD', Number);
        StoreAs('LINE', Number);
    end;

    local procedure StoreAs(No: Code[20]; Number: Integer)
    var
        Row: Record "TP Cue Source Row";
    begin
        Row."No." := No;
        Row.IntValue := Number;
        Row.IntFieldZero := Number;
        Row.IntFieldNums := Number;
        Row.BigValue := Number;
        Row.BigFieldZero := Number;
        Row.BigFieldNums := Number;
        Row.BoolValue := Number <> 0;
        Row.BoolFieldZero := Number <> 0;
        Row.BoolFieldNums := Number <> 0;
        Row.OptValue := Number;
        Row.OptFieldZero := Number;
        Row.OptFieldNums := Number;
        if Number >= 0 then begin
            Row.EnumValue := Enum::"TP Cue Kind".FromInteger(Number);
            Row.EnumFieldZero := Row.EnumValue;
            Row.EnumFieldNums := Row.EnumValue;
        end;
        Row.Insert();
    end;

    local procedure StoreOtherTypes()
    var
        Row: Record "TP Cue Source Row";
    begin
        Row."No." := 'CARD';
        Row.TextValue := 'Alpha';
        Row.CodeValue := 'ALPHA';
        Row.DateValue := 20260401D;
        Row.TimeValue := 101500T;
        Row.DateTimeValue := CreateDateTime(20260401D, 101500T);
        Row.GuidValue := '{5d0a3e71-7c1b-4f0e-9a52-3b8f6b1c7a10}';
        Row.DurationValue := 60000;
        Evaluate(Row.FormulaValue, '<1M>');
        Row.Insert();
    end;

    local procedure Open(var Pg: TestPage "TP Cue Sources")
    begin
        Pg.OpenView();
        Pg.GoToKey('CARD');
    end;

    // Controls over table fields, in a plain cuegroup, number 0.
    [Test]
    procedure Field_Plain_0()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(0);
        Open(Pg);
        Assert.AreEqual(
            'IntField=0;BigField=0;BoolField=0;OptField=0;EnumField=0;',
            ReadField(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, in a plain cuegroup, number 1.
    [Test]
    procedure Field_Plain_1()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(1);
        Open(Pg);
        Assert.AreEqual(
            'IntField=1;BigField=0;BoolField=0;OptField=1;EnumField=1;',
            ReadField(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, in a plain cuegroup, number 2.
    [Test]
    procedure Field_Plain_2()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(2);
        Open(Pg);
        Assert.AreEqual(
            'IntField=2;BigField=0;BoolField=0;OptField=2;EnumField=2;',
            ReadField(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, in a plain cuegroup, number 9.
    [Test]
    procedure Field_Plain_9()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(9);
        Open(Pg);
        Assert.AreEqual(
            'IntField=9;BigField=0;BoolField=0;OptField=9;EnumField=9;',
            ReadField(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, in a plain cuegroup, number 10.
    [Test]
    procedure Field_Plain_10()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(10);
        Open(Pg);
        Assert.AreEqual(
            'IntField=10;BigField=0;BoolField=0;OptField=10;EnumField=10;',
            ReadField(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, in a plain cuegroup, number 99.
    [Test]
    procedure Field_Plain_99()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(99);
        Open(Pg);
        Assert.AreEqual(
            'IntField=99;BigField=0;BoolField=0;OptField=99;EnumField=99;',
            ReadField(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, in a plain cuegroup, number 100.
    [Test]
    procedure Field_Plain_100()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(100);
        Open(Pg);
        Assert.AreEqual(
            'IntField=100;BigField=0;BoolField=0;OptField=100;EnumField=100;',
            ReadField(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, in a plain cuegroup, number 999.
    [Test]
    procedure Field_Plain_999()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(999);
        Open(Pg);
        Assert.AreEqual(
            'IntField=999;BigField=0;BoolField=0;OptField=999;EnumField=999;',
            ReadField(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, in a plain cuegroup, number 1000.
    [Test]
    procedure Field_Plain_1000()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(1000);
        Open(Pg);
        Assert.AreEqual(
            'IntField=999+;BigField=0;BoolField=0;OptField=999+;EnumField=999+;',
            ReadField(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, in a plain cuegroup, number -1.
    [Test]
    procedure Field_Plain_Minus1()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-1);
        Open(Pg);
        Assert.AreEqual(
            'IntField=-1;BigField=0;BoolField=0;OptField=-1;EnumField=0;',
            ReadField(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, in a plain cuegroup, number -99.
    [Test]
    procedure Field_Plain_Minus99()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-99);
        Open(Pg);
        Assert.AreEqual(
            'IntField=-99;BigField=0;BoolField=0;OptField=-99;EnumField=0;',
            ReadField(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, in a plain cuegroup, number -100.
    [Test]
    procedure Field_Plain_Minus100()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-100);
        Open(Pg);
        Assert.AreEqual(
            'IntField=999+;BigField=0;BoolField=0;OptField=999+;EnumField=0;',
            ReadField(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, in a wide cuegroup, number 0.
    [Test]
    procedure Field_Wide_0()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(0);
        Open(Pg);
        Assert.AreEqual(
            'WideIntField=0;WideBigField=0;WideBoolField=0;WideOptField=0;WideEnumField=0;',
            ReadFieldWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, in a wide cuegroup, number 1.
    [Test]
    procedure Field_Wide_1()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(1);
        Open(Pg);
        Assert.AreEqual(
            'WideIntField=1;WideBigField=0;WideBoolField=0;WideOptField=1;WideEnumField=1;',
            ReadFieldWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, in a wide cuegroup, number 2.
    [Test]
    procedure Field_Wide_2()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(2);
        Open(Pg);
        Assert.AreEqual(
            'WideIntField=2;WideBigField=0;WideBoolField=0;WideOptField=2;WideEnumField=2;',
            ReadFieldWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, in a wide cuegroup, number 9.
    [Test]
    procedure Field_Wide_9()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(9);
        Open(Pg);
        Assert.AreEqual(
            'WideIntField=9;WideBigField=0;WideBoolField=0;WideOptField=9;WideEnumField=9;',
            ReadFieldWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, in a wide cuegroup, number 10.
    [Test]
    procedure Field_Wide_10()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(10);
        Open(Pg);
        Assert.AreEqual(
            'WideIntField=10;WideBigField=0;WideBoolField=0;WideOptField=10;WideEnumField=10;',
            ReadFieldWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, in a wide cuegroup, number 99.
    [Test]
    procedure Field_Wide_99()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(99);
        Open(Pg);
        Assert.AreEqual(
            'WideIntField=99;WideBigField=0;WideBoolField=0;WideOptField=99;WideEnumField=99;',
            ReadFieldWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, in a wide cuegroup, number 100.
    [Test]
    procedure Field_Wide_100()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(100);
        Open(Pg);
        Assert.AreEqual(
            'WideIntField=100;WideBigField=0;WideBoolField=0;WideOptField=100;WideEnumField=100;',
            ReadFieldWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, in a wide cuegroup, number 999.
    [Test]
    procedure Field_Wide_999()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(999);
        Open(Pg);
        Assert.AreEqual(
            'WideIntField=999;WideBigField=0;WideBoolField=0;WideOptField=999;WideEnumField=999;',
            ReadFieldWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, in a wide cuegroup, number 1000.
    [Test]
    procedure Field_Wide_1000()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(1000);
        Open(Pg);
        Assert.AreEqual(
            'WideIntField=999+;WideBigField=0;WideBoolField=0;WideOptField=999+;WideEnumField=999+;',
            ReadFieldWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, in a wide cuegroup, number -1.
    [Test]
    procedure Field_Wide_Minus1()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-1);
        Open(Pg);
        Assert.AreEqual(
            'WideIntField=-1;WideBigField=0;WideBoolField=0;WideOptField=-1;WideEnumField=0;',
            ReadFieldWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, in a wide cuegroup, number -99.
    [Test]
    procedure Field_Wide_Minus99()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-99);
        Open(Pg);
        Assert.AreEqual(
            'WideIntField=-99;WideBigField=0;WideBoolField=0;WideOptField=-99;WideEnumField=0;',
            ReadFieldWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, in a wide cuegroup, number -100.
    [Test]
    procedure Field_Wide_Minus100()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-100);
        Open(Pg);
        Assert.AreEqual(
            'WideIntField=999+;WideBigField=0;WideBoolField=0;WideOptField=999+;WideEnumField=0;',
            ReadFieldWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over page variables, in a plain cuegroup, number 0.
    [Test]
    procedure Variable_Plain_0()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(0);
        Open(Pg);
        Assert.AreEqual(
            'IntVar=0;BigVar=0;BoolVar=0;OptVar=0;EnumVar=0;',
            ReadVariable(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over page variables, in a plain cuegroup, number 1.
    [Test]
    procedure Variable_Plain_1()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(1);
        Open(Pg);
        Assert.AreEqual(
            'IntVar=1;BigVar=0;BoolVar=0;OptVar=1;EnumVar=1;',
            ReadVariable(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over page variables, in a plain cuegroup, number 2.
    [Test]
    procedure Variable_Plain_2()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(2);
        Open(Pg);
        Assert.AreEqual(
            'IntVar=2;BigVar=0;BoolVar=0;OptVar=2;EnumVar=2;',
            ReadVariable(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over page variables, in a plain cuegroup, number 9.
    [Test]
    procedure Variable_Plain_9()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(9);
        Open(Pg);
        Assert.AreEqual(
            'IntVar=9;BigVar=0;BoolVar=0;OptVar=9;EnumVar=9;',
            ReadVariable(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over page variables, in a plain cuegroup, number 10.
    [Test]
    procedure Variable_Plain_10()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(10);
        Open(Pg);
        Assert.AreEqual(
            'IntVar=10;BigVar=0;BoolVar=0;OptVar=10;EnumVar=10;',
            ReadVariable(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over page variables, in a plain cuegroup, number 99.
    [Test]
    procedure Variable_Plain_99()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(99);
        Open(Pg);
        Assert.AreEqual(
            'IntVar=99;BigVar=0;BoolVar=0;OptVar=99;EnumVar=99;',
            ReadVariable(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over page variables, in a plain cuegroup, number 100.
    [Test]
    procedure Variable_Plain_100()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(100);
        Open(Pg);
        Assert.AreEqual(
            'IntVar=100;BigVar=0;BoolVar=0;OptVar=100;EnumVar=100;',
            ReadVariable(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over page variables, in a plain cuegroup, number 999.
    [Test]
    procedure Variable_Plain_999()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(999);
        Open(Pg);
        Assert.AreEqual(
            'IntVar=999;BigVar=0;BoolVar=0;OptVar=999;EnumVar=999;',
            ReadVariable(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over page variables, in a plain cuegroup, number 1000.
    [Test]
    procedure Variable_Plain_1000()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(1000);
        Open(Pg);
        Assert.AreEqual(
            'IntVar=999+;BigVar=0;BoolVar=0;OptVar=999+;EnumVar=999+;',
            ReadVariable(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over page variables, in a plain cuegroup, number -1.
    [Test]
    procedure Variable_Plain_Minus1()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-1);
        Open(Pg);
        Assert.AreEqual(
            'IntVar=-1;BigVar=0;BoolVar=0;OptVar=-1;EnumVar=0;',
            ReadVariable(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over page variables, in a plain cuegroup, number -99.
    [Test]
    procedure Variable_Plain_Minus99()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-99);
        Open(Pg);
        Assert.AreEqual(
            'IntVar=-99;BigVar=0;BoolVar=0;OptVar=-99;EnumVar=0;',
            ReadVariable(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over page variables, in a plain cuegroup, number -100.
    [Test]
    procedure Variable_Plain_Minus100()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-100);
        Open(Pg);
        Assert.AreEqual(
            'IntVar=999+;BigVar=0;BoolVar=0;OptVar=999+;EnumVar=0;',
            ReadVariable(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over page variables, in a wide cuegroup, number 0.
    [Test]
    procedure Variable_Wide_0()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(0);
        Open(Pg);
        Assert.AreEqual(
            'WideIntVar=0;WideBigVar=0;WideBoolVar=0;WideOptVar=0;WideEnumVar=0;',
            ReadVariableWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over page variables, in a wide cuegroup, number 1.
    [Test]
    procedure Variable_Wide_1()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(1);
        Open(Pg);
        Assert.AreEqual(
            'WideIntVar=1;WideBigVar=0;WideBoolVar=0;WideOptVar=1;WideEnumVar=1;',
            ReadVariableWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over page variables, in a wide cuegroup, number 2.
    [Test]
    procedure Variable_Wide_2()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(2);
        Open(Pg);
        Assert.AreEqual(
            'WideIntVar=2;WideBigVar=0;WideBoolVar=0;WideOptVar=2;WideEnumVar=2;',
            ReadVariableWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over page variables, in a wide cuegroup, number 9.
    [Test]
    procedure Variable_Wide_9()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(9);
        Open(Pg);
        Assert.AreEqual(
            'WideIntVar=9;WideBigVar=0;WideBoolVar=0;WideOptVar=9;WideEnumVar=9;',
            ReadVariableWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over page variables, in a wide cuegroup, number 10.
    [Test]
    procedure Variable_Wide_10()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(10);
        Open(Pg);
        Assert.AreEqual(
            'WideIntVar=10;WideBigVar=0;WideBoolVar=0;WideOptVar=10;WideEnumVar=10;',
            ReadVariableWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over page variables, in a wide cuegroup, number 99.
    [Test]
    procedure Variable_Wide_99()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(99);
        Open(Pg);
        Assert.AreEqual(
            'WideIntVar=99;WideBigVar=0;WideBoolVar=0;WideOptVar=99;WideEnumVar=99;',
            ReadVariableWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over page variables, in a wide cuegroup, number 100.
    [Test]
    procedure Variable_Wide_100()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(100);
        Open(Pg);
        Assert.AreEqual(
            'WideIntVar=100;WideBigVar=0;WideBoolVar=0;WideOptVar=100;WideEnumVar=100;',
            ReadVariableWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over page variables, in a wide cuegroup, number 999.
    [Test]
    procedure Variable_Wide_999()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(999);
        Open(Pg);
        Assert.AreEqual(
            'WideIntVar=999;WideBigVar=0;WideBoolVar=0;WideOptVar=999;WideEnumVar=999;',
            ReadVariableWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over page variables, in a wide cuegroup, number 1000.
    [Test]
    procedure Variable_Wide_1000()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(1000);
        Open(Pg);
        Assert.AreEqual(
            'WideIntVar=999+;WideBigVar=0;WideBoolVar=0;WideOptVar=999+;WideEnumVar=999+;',
            ReadVariableWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over page variables, in a wide cuegroup, number -1.
    [Test]
    procedure Variable_Wide_Minus1()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-1);
        Open(Pg);
        Assert.AreEqual(
            'WideIntVar=-1;WideBigVar=0;WideBoolVar=0;WideOptVar=-1;WideEnumVar=0;',
            ReadVariableWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over page variables, in a wide cuegroup, number -99.
    [Test]
    procedure Variable_Wide_Minus99()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-99);
        Open(Pg);
        Assert.AreEqual(
            'WideIntVar=-99;WideBigVar=0;WideBoolVar=0;WideOptVar=-99;WideEnumVar=0;',
            ReadVariableWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over page variables, in a wide cuegroup, number -100.
    [Test]
    procedure Variable_Wide_Minus100()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-100);
        Open(Pg);
        Assert.AreEqual(
            'WideIntVar=999+;WideBigVar=0;WideBoolVar=0;WideOptVar=999+;WideEnumVar=0;',
            ReadVariableWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over expressions, in a plain cuegroup, number 0.
    [Test]
    procedure Expression_Plain_0()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(0);
        Open(Pg);
        Assert.AreEqual(
            'IntExpr=0;BigExpr=0;BoolExpr=0;OptExpr=0;EnumExpr=0;',
            ReadExpression(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over expressions, in a plain cuegroup, number 1.
    [Test]
    procedure Expression_Plain_1()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(1);
        Open(Pg);
        Assert.AreEqual(
            'IntExpr=1;BigExpr=0;BoolExpr=0;OptExpr=1;EnumExpr=1;',
            ReadExpression(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over expressions, in a plain cuegroup, number 2.
    [Test]
    procedure Expression_Plain_2()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(2);
        Open(Pg);
        Assert.AreEqual(
            'IntExpr=2;BigExpr=0;BoolExpr=0;OptExpr=2;EnumExpr=2;',
            ReadExpression(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over expressions, in a plain cuegroup, number 9.
    [Test]
    procedure Expression_Plain_9()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(9);
        Open(Pg);
        Assert.AreEqual(
            'IntExpr=9;BigExpr=0;BoolExpr=0;OptExpr=9;EnumExpr=9;',
            ReadExpression(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over expressions, in a plain cuegroup, number 10.
    [Test]
    procedure Expression_Plain_10()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(10);
        Open(Pg);
        Assert.AreEqual(
            'IntExpr=10;BigExpr=0;BoolExpr=0;OptExpr=10;EnumExpr=10;',
            ReadExpression(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over expressions, in a plain cuegroup, number 99.
    [Test]
    procedure Expression_Plain_99()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(99);
        Open(Pg);
        Assert.AreEqual(
            'IntExpr=99;BigExpr=0;BoolExpr=0;OptExpr=99;EnumExpr=99;',
            ReadExpression(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over expressions, in a plain cuegroup, number 100.
    [Test]
    procedure Expression_Plain_100()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(100);
        Open(Pg);
        Assert.AreEqual(
            'IntExpr=100;BigExpr=0;BoolExpr=0;OptExpr=100;EnumExpr=100;',
            ReadExpression(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over expressions, in a plain cuegroup, number 999.
    [Test]
    procedure Expression_Plain_999()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(999);
        Open(Pg);
        Assert.AreEqual(
            'IntExpr=999;BigExpr=0;BoolExpr=0;OptExpr=999;EnumExpr=999;',
            ReadExpression(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over expressions, in a plain cuegroup, number 1000.
    [Test]
    procedure Expression_Plain_1000()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(1000);
        Open(Pg);
        Assert.AreEqual(
            'IntExpr=999+;BigExpr=0;BoolExpr=0;OptExpr=999+;EnumExpr=999+;',
            ReadExpression(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over expressions, in a plain cuegroup, number -1.
    [Test]
    procedure Expression_Plain_Minus1()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-1);
        Open(Pg);
        Assert.AreEqual(
            'IntExpr=-1;BigExpr=0;BoolExpr=0;OptExpr=-1;EnumExpr=0;',
            ReadExpression(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over expressions, in a plain cuegroup, number -99.
    [Test]
    procedure Expression_Plain_Minus99()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-99);
        Open(Pg);
        Assert.AreEqual(
            'IntExpr=-99;BigExpr=0;BoolExpr=0;OptExpr=-99;EnumExpr=0;',
            ReadExpression(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over expressions, in a plain cuegroup, number -100.
    [Test]
    procedure Expression_Plain_Minus100()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-100);
        Open(Pg);
        Assert.AreEqual(
            'IntExpr=999+;BigExpr=0;BoolExpr=0;OptExpr=999+;EnumExpr=0;',
            ReadExpression(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over expressions, in a wide cuegroup, number 0.
    [Test]
    procedure Expression_Wide_0()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(0);
        Open(Pg);
        Assert.AreEqual(
            'WideIntExpr=0;WideBigExpr=0;WideBoolExpr=0;WideOptExpr=0;WideEnumExpr=0;',
            ReadExpressionWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over expressions, in a wide cuegroup, number 1.
    [Test]
    procedure Expression_Wide_1()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(1);
        Open(Pg);
        Assert.AreEqual(
            'WideIntExpr=1;WideBigExpr=0;WideBoolExpr=0;WideOptExpr=1;WideEnumExpr=1;',
            ReadExpressionWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over expressions, in a wide cuegroup, number 2.
    [Test]
    procedure Expression_Wide_2()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(2);
        Open(Pg);
        Assert.AreEqual(
            'WideIntExpr=2;WideBigExpr=0;WideBoolExpr=0;WideOptExpr=2;WideEnumExpr=2;',
            ReadExpressionWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over expressions, in a wide cuegroup, number 9.
    [Test]
    procedure Expression_Wide_9()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(9);
        Open(Pg);
        Assert.AreEqual(
            'WideIntExpr=9;WideBigExpr=0;WideBoolExpr=0;WideOptExpr=9;WideEnumExpr=9;',
            ReadExpressionWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over expressions, in a wide cuegroup, number 10.
    [Test]
    procedure Expression_Wide_10()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(10);
        Open(Pg);
        Assert.AreEqual(
            'WideIntExpr=10;WideBigExpr=0;WideBoolExpr=0;WideOptExpr=10;WideEnumExpr=10;',
            ReadExpressionWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over expressions, in a wide cuegroup, number 99.
    [Test]
    procedure Expression_Wide_99()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(99);
        Open(Pg);
        Assert.AreEqual(
            'WideIntExpr=99;WideBigExpr=0;WideBoolExpr=0;WideOptExpr=99;WideEnumExpr=99;',
            ReadExpressionWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over expressions, in a wide cuegroup, number 100.
    [Test]
    procedure Expression_Wide_100()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(100);
        Open(Pg);
        Assert.AreEqual(
            'WideIntExpr=100;WideBigExpr=0;WideBoolExpr=0;WideOptExpr=100;WideEnumExpr=100;',
            ReadExpressionWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over expressions, in a wide cuegroup, number 999.
    [Test]
    procedure Expression_Wide_999()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(999);
        Open(Pg);
        Assert.AreEqual(
            'WideIntExpr=999;WideBigExpr=0;WideBoolExpr=0;WideOptExpr=999;WideEnumExpr=999;',
            ReadExpressionWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over expressions, in a wide cuegroup, number 1000.
    [Test]
    procedure Expression_Wide_1000()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(1000);
        Open(Pg);
        Assert.AreEqual(
            'WideIntExpr=999+;WideBigExpr=0;WideBoolExpr=0;WideOptExpr=999+;WideEnumExpr=999+;',
            ReadExpressionWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over expressions, in a wide cuegroup, number -1.
    [Test]
    procedure Expression_Wide_Minus1()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-1);
        Open(Pg);
        Assert.AreEqual(
            'WideIntExpr=-1;WideBigExpr=0;WideBoolExpr=0;WideOptExpr=-1;WideEnumExpr=0;',
            ReadExpressionWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over expressions, in a wide cuegroup, number -99.
    [Test]
    procedure Expression_Wide_Minus99()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-99);
        Open(Pg);
        Assert.AreEqual(
            'WideIntExpr=-99;WideBigExpr=0;WideBoolExpr=0;WideOptExpr=-99;WideEnumExpr=0;',
            ReadExpressionWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over expressions, in a wide cuegroup, number -100.
    [Test]
    procedure Expression_Wide_Minus100()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-100);
        Open(Pg);
        Assert.AreEqual(
            'WideIntExpr=999+;WideBigExpr=0;WideBoolExpr=0;WideOptExpr=999+;WideEnumExpr=0;',
            ReadExpressionWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over FlowFields, in a plain cuegroup, number 0.
    [Test]
    procedure FlowField_Plain_0()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(0);
        Open(Pg);
        Assert.AreEqual(
            'IntFlow=0;BigFlow=0;BoolFlow=0;OptFlow=0;EnumFlow=0;SumFlow=0;',
            ReadFlowField(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over FlowFields, in a plain cuegroup, number 1.
    [Test]
    procedure FlowField_Plain_1()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(1);
        Open(Pg);
        Assert.AreEqual(
            'IntFlow=1;BigFlow=0;BoolFlow=0;OptFlow=1;EnumFlow=1;SumFlow=1;',
            ReadFlowField(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over FlowFields, in a plain cuegroup, number 2.
    [Test]
    procedure FlowField_Plain_2()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(2);
        Open(Pg);
        Assert.AreEqual(
            'IntFlow=2;BigFlow=0;BoolFlow=0;OptFlow=2;EnumFlow=2;SumFlow=2;',
            ReadFlowField(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over FlowFields, in a plain cuegroup, number 9.
    [Test]
    procedure FlowField_Plain_9()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(9);
        Open(Pg);
        Assert.AreEqual(
            'IntFlow=9;BigFlow=0;BoolFlow=0;OptFlow=9;EnumFlow=9;SumFlow=9;',
            ReadFlowField(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over FlowFields, in a plain cuegroup, number 10.
    [Test]
    procedure FlowField_Plain_10()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(10);
        Open(Pg);
        Assert.AreEqual(
            'IntFlow=10;BigFlow=0;BoolFlow=0;OptFlow=10;EnumFlow=10;SumFlow=10;',
            ReadFlowField(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over FlowFields, in a plain cuegroup, number 99.
    [Test]
    procedure FlowField_Plain_99()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(99);
        Open(Pg);
        Assert.AreEqual(
            'IntFlow=99;BigFlow=0;BoolFlow=0;OptFlow=99;EnumFlow=99;SumFlow=99;',
            ReadFlowField(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over FlowFields, in a plain cuegroup, number 100.
    [Test]
    procedure FlowField_Plain_100()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(100);
        Open(Pg);
        Assert.AreEqual(
            'IntFlow=100;BigFlow=0;BoolFlow=0;OptFlow=100;EnumFlow=100;SumFlow=100;',
            ReadFlowField(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over FlowFields, in a plain cuegroup, number 999.
    [Test]
    procedure FlowField_Plain_999()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(999);
        Open(Pg);
        Assert.AreEqual(
            'IntFlow=999;BigFlow=0;BoolFlow=0;OptFlow=999;EnumFlow=999;SumFlow=999;',
            ReadFlowField(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over FlowFields, in a plain cuegroup, number 1000.
    [Test]
    procedure FlowField_Plain_1000()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(1000);
        Open(Pg);
        Assert.AreEqual(
            'IntFlow=999+;BigFlow=0;BoolFlow=0;OptFlow=999+;EnumFlow=999+;SumFlow=999+;',
            ReadFlowField(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over FlowFields, in a plain cuegroup, number -1.
    [Test]
    procedure FlowField_Plain_Minus1()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-1);
        Open(Pg);
        Assert.AreEqual(
            'IntFlow=-1;BigFlow=0;BoolFlow=0;OptFlow=-1;EnumFlow=0;SumFlow=-1;',
            ReadFlowField(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over FlowFields, in a plain cuegroup, number -99.
    [Test]
    procedure FlowField_Plain_Minus99()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-99);
        Open(Pg);
        Assert.AreEqual(
            'IntFlow=-99;BigFlow=0;BoolFlow=0;OptFlow=-99;EnumFlow=0;SumFlow=-99;',
            ReadFlowField(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over FlowFields, in a plain cuegroup, number -100.
    [Test]
    procedure FlowField_Plain_Minus100()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-100);
        Open(Pg);
        Assert.AreEqual(
            'IntFlow=999+;BigFlow=0;BoolFlow=0;OptFlow=999+;EnumFlow=0;SumFlow=999+;',
            ReadFlowField(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over FlowFields, in a wide cuegroup, number 0.
    [Test]
    procedure FlowField_Wide_0()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(0);
        Open(Pg);
        Assert.AreEqual(
            'WideIntFlow=0;WideBigFlow=0;WideBoolFlow=0;WideOptFlow=0;WideEnumFlow=0;WideSumFlow=0;',
            ReadFlowFieldWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over FlowFields, in a wide cuegroup, number 1.
    [Test]
    procedure FlowField_Wide_1()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(1);
        Open(Pg);
        Assert.AreEqual(
            'WideIntFlow=1;WideBigFlow=0;WideBoolFlow=0;WideOptFlow=1;WideEnumFlow=1;WideSumFlow=1;',
            ReadFlowFieldWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over FlowFields, in a wide cuegroup, number 2.
    [Test]
    procedure FlowField_Wide_2()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(2);
        Open(Pg);
        Assert.AreEqual(
            'WideIntFlow=2;WideBigFlow=0;WideBoolFlow=0;WideOptFlow=2;WideEnumFlow=2;WideSumFlow=2;',
            ReadFlowFieldWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over FlowFields, in a wide cuegroup, number 9.
    [Test]
    procedure FlowField_Wide_9()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(9);
        Open(Pg);
        Assert.AreEqual(
            'WideIntFlow=9;WideBigFlow=0;WideBoolFlow=0;WideOptFlow=9;WideEnumFlow=9;WideSumFlow=9;',
            ReadFlowFieldWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over FlowFields, in a wide cuegroup, number 10.
    [Test]
    procedure FlowField_Wide_10()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(10);
        Open(Pg);
        Assert.AreEqual(
            'WideIntFlow=10;WideBigFlow=0;WideBoolFlow=0;WideOptFlow=10;WideEnumFlow=10;WideSumFlow=10;',
            ReadFlowFieldWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over FlowFields, in a wide cuegroup, number 99.
    [Test]
    procedure FlowField_Wide_99()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(99);
        Open(Pg);
        Assert.AreEqual(
            'WideIntFlow=99;WideBigFlow=0;WideBoolFlow=0;WideOptFlow=99;WideEnumFlow=99;WideSumFlow=99;',
            ReadFlowFieldWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over FlowFields, in a wide cuegroup, number 100.
    [Test]
    procedure FlowField_Wide_100()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(100);
        Open(Pg);
        Assert.AreEqual(
            'WideIntFlow=100;WideBigFlow=0;WideBoolFlow=0;WideOptFlow=100;WideEnumFlow=100;WideSumFlow=100;',
            ReadFlowFieldWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over FlowFields, in a wide cuegroup, number 999.
    [Test]
    procedure FlowField_Wide_999()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(999);
        Open(Pg);
        Assert.AreEqual(
            'WideIntFlow=999;WideBigFlow=0;WideBoolFlow=0;WideOptFlow=999;WideEnumFlow=999;WideSumFlow=999;',
            ReadFlowFieldWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over FlowFields, in a wide cuegroup, number 1000.
    [Test]
    procedure FlowField_Wide_1000()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(1000);
        Open(Pg);
        Assert.AreEqual(
            'WideIntFlow=999+;WideBigFlow=0;WideBoolFlow=0;WideOptFlow=999+;WideEnumFlow=999+;WideSumFlow=999+;',
            ReadFlowFieldWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over FlowFields, in a wide cuegroup, number -1.
    [Test]
    procedure FlowField_Wide_Minus1()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-1);
        Open(Pg);
        Assert.AreEqual(
            'WideIntFlow=-1;WideBigFlow=0;WideBoolFlow=0;WideOptFlow=-1;WideEnumFlow=0;WideSumFlow=-1;',
            ReadFlowFieldWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over FlowFields, in a wide cuegroup, number -99.
    [Test]
    procedure FlowField_Wide_Minus99()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-99);
        Open(Pg);
        Assert.AreEqual(
            'WideIntFlow=-99;WideBigFlow=0;WideBoolFlow=0;WideOptFlow=-99;WideEnumFlow=0;WideSumFlow=-99;',
            ReadFlowFieldWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over FlowFields, in a wide cuegroup, number -100.
    [Test]
    procedure FlowField_Wide_Minus100()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-100);
        Open(Pg);
        Assert.AreEqual(
            'WideIntFlow=999+;WideBigFlow=0;WideBoolFlow=0;WideOptFlow=999+;WideEnumFlow=0;WideSumFlow=999+;',
            ReadFlowFieldWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls with BlankZero, in a plain cuegroup, number 0.
    [Test]
    procedure ControlBlankZero_Plain_0()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(0);
        Open(Pg);
        Assert.AreEqual(
            'IntCtlZero=0;BigCtlZero=0;BoolCtlZero=0;OptCtlZero=0;EnumCtlZero=0;',
            ReadControlBlankZero(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls with BlankZero, in a plain cuegroup, number 1.
    [Test]
    procedure ControlBlankZero_Plain_1()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(1);
        Open(Pg);
        Assert.AreEqual(
            'IntCtlZero=1;BigCtlZero=0;BoolCtlZero=0;OptCtlZero=1;EnumCtlZero=1;',
            ReadControlBlankZero(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls with BlankZero, in a plain cuegroup, number 2.
    [Test]
    procedure ControlBlankZero_Plain_2()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(2);
        Open(Pg);
        Assert.AreEqual(
            'IntCtlZero=2;BigCtlZero=0;BoolCtlZero=0;OptCtlZero=2;EnumCtlZero=2;',
            ReadControlBlankZero(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls with BlankZero, in a plain cuegroup, number 9.
    [Test]
    procedure ControlBlankZero_Plain_9()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(9);
        Open(Pg);
        Assert.AreEqual(
            'IntCtlZero=9;BigCtlZero=0;BoolCtlZero=0;OptCtlZero=9;EnumCtlZero=9;',
            ReadControlBlankZero(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls with BlankZero, in a plain cuegroup, number 10.
    [Test]
    procedure ControlBlankZero_Plain_10()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(10);
        Open(Pg);
        Assert.AreEqual(
            'IntCtlZero=10;BigCtlZero=0;BoolCtlZero=0;OptCtlZero=10;EnumCtlZero=10;',
            ReadControlBlankZero(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls with BlankZero, in a plain cuegroup, number 99.
    [Test]
    procedure ControlBlankZero_Plain_99()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(99);
        Open(Pg);
        Assert.AreEqual(
            'IntCtlZero=99;BigCtlZero=0;BoolCtlZero=0;OptCtlZero=99;EnumCtlZero=99;',
            ReadControlBlankZero(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls with BlankZero, in a plain cuegroup, number 100.
    [Test]
    procedure ControlBlankZero_Plain_100()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(100);
        Open(Pg);
        Assert.AreEqual(
            'IntCtlZero=100;BigCtlZero=0;BoolCtlZero=0;OptCtlZero=100;EnumCtlZero=100;',
            ReadControlBlankZero(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls with BlankZero, in a plain cuegroup, number 999.
    [Test]
    procedure ControlBlankZero_Plain_999()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(999);
        Open(Pg);
        Assert.AreEqual(
            'IntCtlZero=999;BigCtlZero=0;BoolCtlZero=0;OptCtlZero=999;EnumCtlZero=999;',
            ReadControlBlankZero(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls with BlankZero, in a plain cuegroup, number 1000.
    [Test]
    procedure ControlBlankZero_Plain_1000()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(1000);
        Open(Pg);
        Assert.AreEqual(
            'IntCtlZero=999+;BigCtlZero=0;BoolCtlZero=0;OptCtlZero=999+;EnumCtlZero=999+;',
            ReadControlBlankZero(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls with BlankZero, in a plain cuegroup, number -1.
    [Test]
    procedure ControlBlankZero_Plain_Minus1()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-1);
        Open(Pg);
        Assert.AreEqual(
            'IntCtlZero=-1;BigCtlZero=0;BoolCtlZero=0;OptCtlZero=-1;EnumCtlZero=0;',
            ReadControlBlankZero(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls with BlankZero, in a plain cuegroup, number -99.
    [Test]
    procedure ControlBlankZero_Plain_Minus99()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-99);
        Open(Pg);
        Assert.AreEqual(
            'IntCtlZero=-99;BigCtlZero=0;BoolCtlZero=0;OptCtlZero=-99;EnumCtlZero=0;',
            ReadControlBlankZero(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls with BlankZero, in a plain cuegroup, number -100.
    [Test]
    procedure ControlBlankZero_Plain_Minus100()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-100);
        Open(Pg);
        Assert.AreEqual(
            'IntCtlZero=999+;BigCtlZero=0;BoolCtlZero=0;OptCtlZero=999+;EnumCtlZero=0;',
            ReadControlBlankZero(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls with BlankZero, in a wide cuegroup, number 0.
    [Test]
    procedure ControlBlankZero_Wide_0()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(0);
        Open(Pg);
        Assert.AreEqual(
            'WideIntCtlZero=0;WideBigCtlZero=0;WideBoolCtlZero=0;WideOptCtlZero=0;WideEnumCtlZero=0;',
            ReadControlBlankZeroWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls with BlankZero, in a wide cuegroup, number 1.
    [Test]
    procedure ControlBlankZero_Wide_1()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(1);
        Open(Pg);
        Assert.AreEqual(
            'WideIntCtlZero=1;WideBigCtlZero=0;WideBoolCtlZero=0;WideOptCtlZero=1;WideEnumCtlZero=1;',
            ReadControlBlankZeroWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls with BlankZero, in a wide cuegroup, number 2.
    [Test]
    procedure ControlBlankZero_Wide_2()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(2);
        Open(Pg);
        Assert.AreEqual(
            'WideIntCtlZero=2;WideBigCtlZero=0;WideBoolCtlZero=0;WideOptCtlZero=2;WideEnumCtlZero=2;',
            ReadControlBlankZeroWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls with BlankZero, in a wide cuegroup, number 9.
    [Test]
    procedure ControlBlankZero_Wide_9()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(9);
        Open(Pg);
        Assert.AreEqual(
            'WideIntCtlZero=9;WideBigCtlZero=0;WideBoolCtlZero=0;WideOptCtlZero=9;WideEnumCtlZero=9;',
            ReadControlBlankZeroWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls with BlankZero, in a wide cuegroup, number 10.
    [Test]
    procedure ControlBlankZero_Wide_10()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(10);
        Open(Pg);
        Assert.AreEqual(
            'WideIntCtlZero=10;WideBigCtlZero=0;WideBoolCtlZero=0;WideOptCtlZero=10;WideEnumCtlZero=10;',
            ReadControlBlankZeroWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls with BlankZero, in a wide cuegroup, number 99.
    [Test]
    procedure ControlBlankZero_Wide_99()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(99);
        Open(Pg);
        Assert.AreEqual(
            'WideIntCtlZero=99;WideBigCtlZero=0;WideBoolCtlZero=0;WideOptCtlZero=99;WideEnumCtlZero=99;',
            ReadControlBlankZeroWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls with BlankZero, in a wide cuegroup, number 100.
    [Test]
    procedure ControlBlankZero_Wide_100()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(100);
        Open(Pg);
        Assert.AreEqual(
            'WideIntCtlZero=100;WideBigCtlZero=0;WideBoolCtlZero=0;WideOptCtlZero=100;WideEnumCtlZero=100;',
            ReadControlBlankZeroWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls with BlankZero, in a wide cuegroup, number 999.
    [Test]
    procedure ControlBlankZero_Wide_999()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(999);
        Open(Pg);
        Assert.AreEqual(
            'WideIntCtlZero=999;WideBigCtlZero=0;WideBoolCtlZero=0;WideOptCtlZero=999;WideEnumCtlZero=999;',
            ReadControlBlankZeroWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls with BlankZero, in a wide cuegroup, number 1000.
    [Test]
    procedure ControlBlankZero_Wide_1000()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(1000);
        Open(Pg);
        Assert.AreEqual(
            'WideIntCtlZero=999+;WideBigCtlZero=0;WideBoolCtlZero=0;WideOptCtlZero=999+;WideEnumCtlZero=999+;',
            ReadControlBlankZeroWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls with BlankZero, in a wide cuegroup, number -1.
    [Test]
    procedure ControlBlankZero_Wide_Minus1()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-1);
        Open(Pg);
        Assert.AreEqual(
            'WideIntCtlZero=-1;WideBigCtlZero=0;WideBoolCtlZero=0;WideOptCtlZero=-1;WideEnumCtlZero=0;',
            ReadControlBlankZeroWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls with BlankZero, in a wide cuegroup, number -99.
    [Test]
    procedure ControlBlankZero_Wide_Minus99()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-99);
        Open(Pg);
        Assert.AreEqual(
            'WideIntCtlZero=-99;WideBigCtlZero=0;WideBoolCtlZero=0;WideOptCtlZero=-99;WideEnumCtlZero=0;',
            ReadControlBlankZeroWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls with BlankZero, in a wide cuegroup, number -100.
    [Test]
    procedure ControlBlankZero_Wide_Minus100()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-100);
        Open(Pg);
        Assert.AreEqual(
            'WideIntCtlZero=999+;WideBigCtlZero=0;WideBoolCtlZero=0;WideOptCtlZero=999+;WideEnumCtlZero=0;',
            ReadControlBlankZeroWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls with BlankNumbers, in a plain cuegroup, number 0.
    [Test]
    procedure ControlBlankNumbers_Plain_0()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(0);
        Open(Pg);
        Assert.AreEqual(
            'IntCtlNums=0;BigCtlNums=0;BoolCtlNums=0;OptCtlNums=0;EnumCtlNums=0;',
            ReadControlBlankNumbers(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls with BlankNumbers, in a plain cuegroup, number 1.
    [Test]
    procedure ControlBlankNumbers_Plain_1()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(1);
        Open(Pg);
        Assert.AreEqual(
            'IntCtlNums=1;BigCtlNums=0;BoolCtlNums=0;OptCtlNums=1;EnumCtlNums=1;',
            ReadControlBlankNumbers(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls with BlankNumbers, in a plain cuegroup, number 2.
    [Test]
    procedure ControlBlankNumbers_Plain_2()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(2);
        Open(Pg);
        Assert.AreEqual(
            'IntCtlNums=2;BigCtlNums=0;BoolCtlNums=0;OptCtlNums=2;EnumCtlNums=2;',
            ReadControlBlankNumbers(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls with BlankNumbers, in a plain cuegroup, number 9.
    [Test]
    procedure ControlBlankNumbers_Plain_9()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(9);
        Open(Pg);
        Assert.AreEqual(
            'IntCtlNums=9;BigCtlNums=0;BoolCtlNums=0;OptCtlNums=9;EnumCtlNums=9;',
            ReadControlBlankNumbers(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls with BlankNumbers, in a plain cuegroup, number 10.
    [Test]
    procedure ControlBlankNumbers_Plain_10()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(10);
        Open(Pg);
        Assert.AreEqual(
            'IntCtlNums=10;BigCtlNums=0;BoolCtlNums=0;OptCtlNums=10;EnumCtlNums=10;',
            ReadControlBlankNumbers(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls with BlankNumbers, in a plain cuegroup, number 99.
    [Test]
    procedure ControlBlankNumbers_Plain_99()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(99);
        Open(Pg);
        Assert.AreEqual(
            'IntCtlNums=99;BigCtlNums=0;BoolCtlNums=0;OptCtlNums=99;EnumCtlNums=99;',
            ReadControlBlankNumbers(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls with BlankNumbers, in a plain cuegroup, number 100.
    [Test]
    procedure ControlBlankNumbers_Plain_100()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(100);
        Open(Pg);
        Assert.AreEqual(
            'IntCtlNums=100;BigCtlNums=0;BoolCtlNums=0;OptCtlNums=100;EnumCtlNums=100;',
            ReadControlBlankNumbers(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls with BlankNumbers, in a plain cuegroup, number 999.
    [Test]
    procedure ControlBlankNumbers_Plain_999()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(999);
        Open(Pg);
        Assert.AreEqual(
            'IntCtlNums=999;BigCtlNums=0;BoolCtlNums=0;OptCtlNums=999;EnumCtlNums=999;',
            ReadControlBlankNumbers(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls with BlankNumbers, in a plain cuegroup, number 1000.
    [Test]
    procedure ControlBlankNumbers_Plain_1000()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(1000);
        Open(Pg);
        Assert.AreEqual(
            'IntCtlNums=999+;BigCtlNums=0;BoolCtlNums=0;OptCtlNums=999+;EnumCtlNums=999+;',
            ReadControlBlankNumbers(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls with BlankNumbers, in a plain cuegroup, number -1.
    [Test]
    procedure ControlBlankNumbers_Plain_Minus1()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-1);
        Open(Pg);
        Assert.AreEqual(
            'IntCtlNums=-1;BigCtlNums=0;BoolCtlNums=0;OptCtlNums=-1;EnumCtlNums=0;',
            ReadControlBlankNumbers(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls with BlankNumbers, in a plain cuegroup, number -99.
    [Test]
    procedure ControlBlankNumbers_Plain_Minus99()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-99);
        Open(Pg);
        Assert.AreEqual(
            'IntCtlNums=-99;BigCtlNums=0;BoolCtlNums=0;OptCtlNums=-99;EnumCtlNums=0;',
            ReadControlBlankNumbers(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls with BlankNumbers, in a plain cuegroup, number -100.
    [Test]
    procedure ControlBlankNumbers_Plain_Minus100()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-100);
        Open(Pg);
        Assert.AreEqual(
            'IntCtlNums=999+;BigCtlNums=0;BoolCtlNums=0;OptCtlNums=999+;EnumCtlNums=0;',
            ReadControlBlankNumbers(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls with BlankNumbers, in a wide cuegroup, number 0.
    [Test]
    procedure ControlBlankNumbers_Wide_0()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(0);
        Open(Pg);
        Assert.AreEqual(
            'WideIntCtlNums=0;WideBigCtlNums=0;WideBoolCtlNums=0;WideOptCtlNums=0;WideEnumCtlNums=0;',
            ReadControlBlankNumbersWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls with BlankNumbers, in a wide cuegroup, number 1.
    [Test]
    procedure ControlBlankNumbers_Wide_1()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(1);
        Open(Pg);
        Assert.AreEqual(
            'WideIntCtlNums=1;WideBigCtlNums=0;WideBoolCtlNums=0;WideOptCtlNums=1;WideEnumCtlNums=1;',
            ReadControlBlankNumbersWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls with BlankNumbers, in a wide cuegroup, number 2.
    [Test]
    procedure ControlBlankNumbers_Wide_2()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(2);
        Open(Pg);
        Assert.AreEqual(
            'WideIntCtlNums=2;WideBigCtlNums=0;WideBoolCtlNums=0;WideOptCtlNums=2;WideEnumCtlNums=2;',
            ReadControlBlankNumbersWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls with BlankNumbers, in a wide cuegroup, number 9.
    [Test]
    procedure ControlBlankNumbers_Wide_9()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(9);
        Open(Pg);
        Assert.AreEqual(
            'WideIntCtlNums=9;WideBigCtlNums=0;WideBoolCtlNums=0;WideOptCtlNums=9;WideEnumCtlNums=9;',
            ReadControlBlankNumbersWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls with BlankNumbers, in a wide cuegroup, number 10.
    [Test]
    procedure ControlBlankNumbers_Wide_10()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(10);
        Open(Pg);
        Assert.AreEqual(
            'WideIntCtlNums=10;WideBigCtlNums=0;WideBoolCtlNums=0;WideOptCtlNums=10;WideEnumCtlNums=10;',
            ReadControlBlankNumbersWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls with BlankNumbers, in a wide cuegroup, number 99.
    [Test]
    procedure ControlBlankNumbers_Wide_99()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(99);
        Open(Pg);
        Assert.AreEqual(
            'WideIntCtlNums=99;WideBigCtlNums=0;WideBoolCtlNums=0;WideOptCtlNums=99;WideEnumCtlNums=99;',
            ReadControlBlankNumbersWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls with BlankNumbers, in a wide cuegroup, number 100.
    [Test]
    procedure ControlBlankNumbers_Wide_100()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(100);
        Open(Pg);
        Assert.AreEqual(
            'WideIntCtlNums=100;WideBigCtlNums=0;WideBoolCtlNums=0;WideOptCtlNums=100;WideEnumCtlNums=100;',
            ReadControlBlankNumbersWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls with BlankNumbers, in a wide cuegroup, number 999.
    [Test]
    procedure ControlBlankNumbers_Wide_999()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(999);
        Open(Pg);
        Assert.AreEqual(
            'WideIntCtlNums=999;WideBigCtlNums=0;WideBoolCtlNums=0;WideOptCtlNums=999;WideEnumCtlNums=999;',
            ReadControlBlankNumbersWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls with BlankNumbers, in a wide cuegroup, number 1000.
    [Test]
    procedure ControlBlankNumbers_Wide_1000()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(1000);
        Open(Pg);
        Assert.AreEqual(
            'WideIntCtlNums=999+;WideBigCtlNums=0;WideBoolCtlNums=0;WideOptCtlNums=999+;WideEnumCtlNums=999+;',
            ReadControlBlankNumbersWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls with BlankNumbers, in a wide cuegroup, number -1.
    [Test]
    procedure ControlBlankNumbers_Wide_Minus1()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-1);
        Open(Pg);
        Assert.AreEqual(
            'WideIntCtlNums=-1;WideBigCtlNums=0;WideBoolCtlNums=0;WideOptCtlNums=-1;WideEnumCtlNums=0;',
            ReadControlBlankNumbersWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls with BlankNumbers, in a wide cuegroup, number -99.
    [Test]
    procedure ControlBlankNumbers_Wide_Minus99()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-99);
        Open(Pg);
        Assert.AreEqual(
            'WideIntCtlNums=-99;WideBigCtlNums=0;WideBoolCtlNums=0;WideOptCtlNums=-99;WideEnumCtlNums=0;',
            ReadControlBlankNumbersWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls with BlankNumbers, in a wide cuegroup, number -100.
    [Test]
    procedure ControlBlankNumbers_Wide_Minus100()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-100);
        Open(Pg);
        Assert.AreEqual(
            'WideIntCtlNums=999+;WideBigCtlNums=0;WideBoolCtlNums=0;WideOptCtlNums=999+;WideEnumCtlNums=0;',
            ReadControlBlankNumbersWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields with BlankZero, in a plain cuegroup, number 0.
    [Test]
    procedure FieldBlankZero_Plain_0()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(0);
        Open(Pg);
        Assert.AreEqual(
            'IntFieldZero=0;BigFieldZero=0;BoolFieldZero=0;OptFieldZero=0;EnumFieldZero=0;',
            ReadFieldBlankZero(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields with BlankZero, in a plain cuegroup, number 1.
    [Test]
    procedure FieldBlankZero_Plain_1()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(1);
        Open(Pg);
        Assert.AreEqual(
            'IntFieldZero=1;BigFieldZero=0;BoolFieldZero=0;OptFieldZero=1;EnumFieldZero=1;',
            ReadFieldBlankZero(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields with BlankZero, in a plain cuegroup, number 2.
    [Test]
    procedure FieldBlankZero_Plain_2()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(2);
        Open(Pg);
        Assert.AreEqual(
            'IntFieldZero=2;BigFieldZero=0;BoolFieldZero=0;OptFieldZero=2;EnumFieldZero=2;',
            ReadFieldBlankZero(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields with BlankZero, in a plain cuegroup, number 9.
    [Test]
    procedure FieldBlankZero_Plain_9()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(9);
        Open(Pg);
        Assert.AreEqual(
            'IntFieldZero=9;BigFieldZero=0;BoolFieldZero=0;OptFieldZero=9;EnumFieldZero=9;',
            ReadFieldBlankZero(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields with BlankZero, in a plain cuegroup, number 10.
    [Test]
    procedure FieldBlankZero_Plain_10()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(10);
        Open(Pg);
        Assert.AreEqual(
            'IntFieldZero=10;BigFieldZero=0;BoolFieldZero=0;OptFieldZero=10;EnumFieldZero=10;',
            ReadFieldBlankZero(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields with BlankZero, in a plain cuegroup, number 99.
    [Test]
    procedure FieldBlankZero_Plain_99()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(99);
        Open(Pg);
        Assert.AreEqual(
            'IntFieldZero=99;BigFieldZero=0;BoolFieldZero=0;OptFieldZero=99;EnumFieldZero=99;',
            ReadFieldBlankZero(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields with BlankZero, in a plain cuegroup, number 100.
    [Test]
    procedure FieldBlankZero_Plain_100()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(100);
        Open(Pg);
        Assert.AreEqual(
            'IntFieldZero=100;BigFieldZero=0;BoolFieldZero=0;OptFieldZero=100;EnumFieldZero=100;',
            ReadFieldBlankZero(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields with BlankZero, in a plain cuegroup, number 999.
    [Test]
    procedure FieldBlankZero_Plain_999()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(999);
        Open(Pg);
        Assert.AreEqual(
            'IntFieldZero=999;BigFieldZero=0;BoolFieldZero=0;OptFieldZero=999;EnumFieldZero=999;',
            ReadFieldBlankZero(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields with BlankZero, in a plain cuegroup, number 1000.
    [Test]
    procedure FieldBlankZero_Plain_1000()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(1000);
        Open(Pg);
        Assert.AreEqual(
            'IntFieldZero=999+;BigFieldZero=0;BoolFieldZero=0;OptFieldZero=999+;EnumFieldZero=999+;',
            ReadFieldBlankZero(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields with BlankZero, in a plain cuegroup, number -1.
    [Test]
    procedure FieldBlankZero_Plain_Minus1()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-1);
        Open(Pg);
        Assert.AreEqual(
            'IntFieldZero=-1;BigFieldZero=0;BoolFieldZero=0;OptFieldZero=-1;EnumFieldZero=0;',
            ReadFieldBlankZero(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields with BlankZero, in a plain cuegroup, number -99.
    [Test]
    procedure FieldBlankZero_Plain_Minus99()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-99);
        Open(Pg);
        Assert.AreEqual(
            'IntFieldZero=-99;BigFieldZero=0;BoolFieldZero=0;OptFieldZero=-99;EnumFieldZero=0;',
            ReadFieldBlankZero(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields with BlankZero, in a plain cuegroup, number -100.
    [Test]
    procedure FieldBlankZero_Plain_Minus100()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-100);
        Open(Pg);
        Assert.AreEqual(
            'IntFieldZero=999+;BigFieldZero=0;BoolFieldZero=0;OptFieldZero=999+;EnumFieldZero=0;',
            ReadFieldBlankZero(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields with BlankZero, in a wide cuegroup, number 0.
    [Test]
    procedure FieldBlankZero_Wide_0()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(0);
        Open(Pg);
        Assert.AreEqual(
            'WideIntFieldZero=0;WideBigFieldZero=0;WideBoolFieldZero=0;WideOptFieldZero=0;WideEnumFieldZero=0;',
            ReadFieldBlankZeroWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields with BlankZero, in a wide cuegroup, number 1.
    [Test]
    procedure FieldBlankZero_Wide_1()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(1);
        Open(Pg);
        Assert.AreEqual(
            'WideIntFieldZero=1;WideBigFieldZero=0;WideBoolFieldZero=0;WideOptFieldZero=1;WideEnumFieldZero=1;',
            ReadFieldBlankZeroWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields with BlankZero, in a wide cuegroup, number 2.
    [Test]
    procedure FieldBlankZero_Wide_2()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(2);
        Open(Pg);
        Assert.AreEqual(
            'WideIntFieldZero=2;WideBigFieldZero=0;WideBoolFieldZero=0;WideOptFieldZero=2;WideEnumFieldZero=2;',
            ReadFieldBlankZeroWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields with BlankZero, in a wide cuegroup, number 9.
    [Test]
    procedure FieldBlankZero_Wide_9()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(9);
        Open(Pg);
        Assert.AreEqual(
            'WideIntFieldZero=9;WideBigFieldZero=0;WideBoolFieldZero=0;WideOptFieldZero=9;WideEnumFieldZero=9;',
            ReadFieldBlankZeroWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields with BlankZero, in a wide cuegroup, number 10.
    [Test]
    procedure FieldBlankZero_Wide_10()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(10);
        Open(Pg);
        Assert.AreEqual(
            'WideIntFieldZero=10;WideBigFieldZero=0;WideBoolFieldZero=0;WideOptFieldZero=10;WideEnumFieldZero=10;',
            ReadFieldBlankZeroWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields with BlankZero, in a wide cuegroup, number 99.
    [Test]
    procedure FieldBlankZero_Wide_99()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(99);
        Open(Pg);
        Assert.AreEqual(
            'WideIntFieldZero=99;WideBigFieldZero=0;WideBoolFieldZero=0;WideOptFieldZero=99;WideEnumFieldZero=99;',
            ReadFieldBlankZeroWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields with BlankZero, in a wide cuegroup, number 100.
    [Test]
    procedure FieldBlankZero_Wide_100()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(100);
        Open(Pg);
        Assert.AreEqual(
            'WideIntFieldZero=100;WideBigFieldZero=0;WideBoolFieldZero=0;WideOptFieldZero=100;WideEnumFieldZero=100;',
            ReadFieldBlankZeroWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields with BlankZero, in a wide cuegroup, number 999.
    [Test]
    procedure FieldBlankZero_Wide_999()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(999);
        Open(Pg);
        Assert.AreEqual(
            'WideIntFieldZero=999;WideBigFieldZero=0;WideBoolFieldZero=0;WideOptFieldZero=999;WideEnumFieldZero=999;',
            ReadFieldBlankZeroWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields with BlankZero, in a wide cuegroup, number 1000.
    [Test]
    procedure FieldBlankZero_Wide_1000()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(1000);
        Open(Pg);
        Assert.AreEqual(
            'WideIntFieldZero=999+;WideBigFieldZero=0;WideBoolFieldZero=0;WideOptFieldZero=999+;WideEnumFieldZero=999+;',
            ReadFieldBlankZeroWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields with BlankZero, in a wide cuegroup, number -1.
    [Test]
    procedure FieldBlankZero_Wide_Minus1()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-1);
        Open(Pg);
        Assert.AreEqual(
            'WideIntFieldZero=-1;WideBigFieldZero=0;WideBoolFieldZero=0;WideOptFieldZero=-1;WideEnumFieldZero=0;',
            ReadFieldBlankZeroWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields with BlankZero, in a wide cuegroup, number -99.
    [Test]
    procedure FieldBlankZero_Wide_Minus99()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-99);
        Open(Pg);
        Assert.AreEqual(
            'WideIntFieldZero=-99;WideBigFieldZero=0;WideBoolFieldZero=0;WideOptFieldZero=-99;WideEnumFieldZero=0;',
            ReadFieldBlankZeroWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields with BlankZero, in a wide cuegroup, number -100.
    [Test]
    procedure FieldBlankZero_Wide_Minus100()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-100);
        Open(Pg);
        Assert.AreEqual(
            'WideIntFieldZero=999+;WideBigFieldZero=0;WideBoolFieldZero=0;WideOptFieldZero=999+;WideEnumFieldZero=0;',
            ReadFieldBlankZeroWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields with BlankNumbers, in a plain cuegroup, number 0.
    [Test]
    procedure FieldBlankNumbers_Plain_0()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(0);
        Open(Pg);
        Assert.AreEqual(
            'IntFieldNums=0;BigFieldNums=0;BoolFieldNums=0;OptFieldNums=0;EnumFieldNums=0;',
            ReadFieldBlankNumbers(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields with BlankNumbers, in a plain cuegroup, number 1.
    [Test]
    procedure FieldBlankNumbers_Plain_1()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(1);
        Open(Pg);
        Assert.AreEqual(
            'IntFieldNums=1;BigFieldNums=0;BoolFieldNums=0;OptFieldNums=1;EnumFieldNums=1;',
            ReadFieldBlankNumbers(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields with BlankNumbers, in a plain cuegroup, number 2.
    [Test]
    procedure FieldBlankNumbers_Plain_2()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(2);
        Open(Pg);
        Assert.AreEqual(
            'IntFieldNums=2;BigFieldNums=0;BoolFieldNums=0;OptFieldNums=2;EnumFieldNums=2;',
            ReadFieldBlankNumbers(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields with BlankNumbers, in a plain cuegroup, number 9.
    [Test]
    procedure FieldBlankNumbers_Plain_9()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(9);
        Open(Pg);
        Assert.AreEqual(
            'IntFieldNums=9;BigFieldNums=0;BoolFieldNums=0;OptFieldNums=9;EnumFieldNums=9;',
            ReadFieldBlankNumbers(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields with BlankNumbers, in a plain cuegroup, number 10.
    [Test]
    procedure FieldBlankNumbers_Plain_10()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(10);
        Open(Pg);
        Assert.AreEqual(
            'IntFieldNums=10;BigFieldNums=0;BoolFieldNums=0;OptFieldNums=10;EnumFieldNums=10;',
            ReadFieldBlankNumbers(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields with BlankNumbers, in a plain cuegroup, number 99.
    [Test]
    procedure FieldBlankNumbers_Plain_99()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(99);
        Open(Pg);
        Assert.AreEqual(
            'IntFieldNums=99;BigFieldNums=0;BoolFieldNums=0;OptFieldNums=99;EnumFieldNums=99;',
            ReadFieldBlankNumbers(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields with BlankNumbers, in a plain cuegroup, number 100.
    [Test]
    procedure FieldBlankNumbers_Plain_100()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(100);
        Open(Pg);
        Assert.AreEqual(
            'IntFieldNums=100;BigFieldNums=0;BoolFieldNums=0;OptFieldNums=100;EnumFieldNums=100;',
            ReadFieldBlankNumbers(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields with BlankNumbers, in a plain cuegroup, number 999.
    [Test]
    procedure FieldBlankNumbers_Plain_999()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(999);
        Open(Pg);
        Assert.AreEqual(
            'IntFieldNums=999;BigFieldNums=0;BoolFieldNums=0;OptFieldNums=999;EnumFieldNums=999;',
            ReadFieldBlankNumbers(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields with BlankNumbers, in a plain cuegroup, number 1000.
    [Test]
    procedure FieldBlankNumbers_Plain_1000()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(1000);
        Open(Pg);
        Assert.AreEqual(
            'IntFieldNums=999+;BigFieldNums=0;BoolFieldNums=0;OptFieldNums=999+;EnumFieldNums=999+;',
            ReadFieldBlankNumbers(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields with BlankNumbers, in a plain cuegroup, number -1.
    [Test]
    procedure FieldBlankNumbers_Plain_Minus1()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-1);
        Open(Pg);
        Assert.AreEqual(
            'IntFieldNums=-1;BigFieldNums=0;BoolFieldNums=0;OptFieldNums=-1;EnumFieldNums=0;',
            ReadFieldBlankNumbers(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields with BlankNumbers, in a plain cuegroup, number -99.
    [Test]
    procedure FieldBlankNumbers_Plain_Minus99()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-99);
        Open(Pg);
        Assert.AreEqual(
            'IntFieldNums=-99;BigFieldNums=0;BoolFieldNums=0;OptFieldNums=-99;EnumFieldNums=0;',
            ReadFieldBlankNumbers(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields with BlankNumbers, in a plain cuegroup, number -100.
    [Test]
    procedure FieldBlankNumbers_Plain_Minus100()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-100);
        Open(Pg);
        Assert.AreEqual(
            'IntFieldNums=999+;BigFieldNums=0;BoolFieldNums=0;OptFieldNums=999+;EnumFieldNums=0;',
            ReadFieldBlankNumbers(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields with BlankNumbers, in a wide cuegroup, number 0.
    [Test]
    procedure FieldBlankNumbers_Wide_0()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(0);
        Open(Pg);
        Assert.AreEqual(
            'WideIntFieldNums=0;WideBigFieldNums=0;WideBoolFieldNums=0;WideOptFieldNums=0;WideEnumFieldNums=0;',
            ReadFieldBlankNumbersWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields with BlankNumbers, in a wide cuegroup, number 1.
    [Test]
    procedure FieldBlankNumbers_Wide_1()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(1);
        Open(Pg);
        Assert.AreEqual(
            'WideIntFieldNums=1;WideBigFieldNums=0;WideBoolFieldNums=0;WideOptFieldNums=1;WideEnumFieldNums=1;',
            ReadFieldBlankNumbersWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields with BlankNumbers, in a wide cuegroup, number 2.
    [Test]
    procedure FieldBlankNumbers_Wide_2()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(2);
        Open(Pg);
        Assert.AreEqual(
            'WideIntFieldNums=2;WideBigFieldNums=0;WideBoolFieldNums=0;WideOptFieldNums=2;WideEnumFieldNums=2;',
            ReadFieldBlankNumbersWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields with BlankNumbers, in a wide cuegroup, number 9.
    [Test]
    procedure FieldBlankNumbers_Wide_9()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(9);
        Open(Pg);
        Assert.AreEqual(
            'WideIntFieldNums=9;WideBigFieldNums=0;WideBoolFieldNums=0;WideOptFieldNums=9;WideEnumFieldNums=9;',
            ReadFieldBlankNumbersWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields with BlankNumbers, in a wide cuegroup, number 10.
    [Test]
    procedure FieldBlankNumbers_Wide_10()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(10);
        Open(Pg);
        Assert.AreEqual(
            'WideIntFieldNums=10;WideBigFieldNums=0;WideBoolFieldNums=0;WideOptFieldNums=10;WideEnumFieldNums=10;',
            ReadFieldBlankNumbersWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields with BlankNumbers, in a wide cuegroup, number 99.
    [Test]
    procedure FieldBlankNumbers_Wide_99()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(99);
        Open(Pg);
        Assert.AreEqual(
            'WideIntFieldNums=99;WideBigFieldNums=0;WideBoolFieldNums=0;WideOptFieldNums=99;WideEnumFieldNums=99;',
            ReadFieldBlankNumbersWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields with BlankNumbers, in a wide cuegroup, number 100.
    [Test]
    procedure FieldBlankNumbers_Wide_100()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(100);
        Open(Pg);
        Assert.AreEqual(
            'WideIntFieldNums=100;WideBigFieldNums=0;WideBoolFieldNums=0;WideOptFieldNums=100;WideEnumFieldNums=100;',
            ReadFieldBlankNumbersWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields with BlankNumbers, in a wide cuegroup, number 999.
    [Test]
    procedure FieldBlankNumbers_Wide_999()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(999);
        Open(Pg);
        Assert.AreEqual(
            'WideIntFieldNums=999;WideBigFieldNums=0;WideBoolFieldNums=0;WideOptFieldNums=999;WideEnumFieldNums=999;',
            ReadFieldBlankNumbersWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields with BlankNumbers, in a wide cuegroup, number 1000.
    [Test]
    procedure FieldBlankNumbers_Wide_1000()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(1000);
        Open(Pg);
        Assert.AreEqual(
            'WideIntFieldNums=999+;WideBigFieldNums=0;WideBoolFieldNums=0;WideOptFieldNums=999+;WideEnumFieldNums=999+;',
            ReadFieldBlankNumbersWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields with BlankNumbers, in a wide cuegroup, number -1.
    [Test]
    procedure FieldBlankNumbers_Wide_Minus1()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-1);
        Open(Pg);
        Assert.AreEqual(
            'WideIntFieldNums=-1;WideBigFieldNums=0;WideBoolFieldNums=0;WideOptFieldNums=-1;WideEnumFieldNums=0;',
            ReadFieldBlankNumbersWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields with BlankNumbers, in a wide cuegroup, number -99.
    [Test]
    procedure FieldBlankNumbers_Wide_Minus99()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-99);
        Open(Pg);
        Assert.AreEqual(
            'WideIntFieldNums=-99;WideBigFieldNums=0;WideBoolFieldNums=0;WideOptFieldNums=-99;WideEnumFieldNums=0;',
            ReadFieldBlankNumbersWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields with BlankNumbers, in a wide cuegroup, number -100.
    [Test]
    procedure FieldBlankNumbers_Wide_Minus100()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-100);
        Open(Pg);
        Assert.AreEqual(
            'WideIntFieldNums=999+;WideBigFieldNums=0;WideBoolFieldNums=0;WideOptFieldNums=999+;WideEnumFieldNums=0;',
            ReadFieldBlankNumbersWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls of a page extension, in a plain cuegroup, number 0.
    [Test]
    procedure ExtField_Plain_0()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(0);
        Open(Pg);
        Assert.AreEqual(
            'ExtIntField=0;ExtBigField=0;ExtBoolField=0;ExtOptField=0;ExtEnumField=0;',
            ReadExtField(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls of a page extension, in a plain cuegroup, number 1.
    [Test]
    procedure ExtField_Plain_1()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(1);
        Open(Pg);
        Assert.AreEqual(
            'ExtIntField=1;ExtBigField=0;ExtBoolField=0;ExtOptField=1;ExtEnumField=1;',
            ReadExtField(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls of a page extension, in a plain cuegroup, number 2.
    [Test]
    procedure ExtField_Plain_2()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(2);
        Open(Pg);
        Assert.AreEqual(
            'ExtIntField=2;ExtBigField=0;ExtBoolField=0;ExtOptField=2;ExtEnumField=2;',
            ReadExtField(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls of a page extension, in a plain cuegroup, number 9.
    [Test]
    procedure ExtField_Plain_9()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(9);
        Open(Pg);
        Assert.AreEqual(
            'ExtIntField=9;ExtBigField=0;ExtBoolField=0;ExtOptField=9;ExtEnumField=9;',
            ReadExtField(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls of a page extension, in a plain cuegroup, number 10.
    [Test]
    procedure ExtField_Plain_10()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(10);
        Open(Pg);
        Assert.AreEqual(
            'ExtIntField=10;ExtBigField=0;ExtBoolField=0;ExtOptField=10;ExtEnumField=10;',
            ReadExtField(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls of a page extension, in a plain cuegroup, number 99.
    [Test]
    procedure ExtField_Plain_99()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(99);
        Open(Pg);
        Assert.AreEqual(
            'ExtIntField=99;ExtBigField=0;ExtBoolField=0;ExtOptField=99;ExtEnumField=99;',
            ReadExtField(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls of a page extension, in a plain cuegroup, number 100.
    [Test]
    procedure ExtField_Plain_100()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(100);
        Open(Pg);
        Assert.AreEqual(
            'ExtIntField=100;ExtBigField=0;ExtBoolField=0;ExtOptField=100;ExtEnumField=100;',
            ReadExtField(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls of a page extension, in a plain cuegroup, number 999.
    [Test]
    procedure ExtField_Plain_999()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(999);
        Open(Pg);
        Assert.AreEqual(
            'ExtIntField=999;ExtBigField=0;ExtBoolField=0;ExtOptField=999;ExtEnumField=999;',
            ReadExtField(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls of a page extension, in a plain cuegroup, number 1000.
    [Test]
    procedure ExtField_Plain_1000()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(1000);
        Open(Pg);
        Assert.AreEqual(
            'ExtIntField=999+;ExtBigField=0;ExtBoolField=0;ExtOptField=999+;ExtEnumField=999+;',
            ReadExtField(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls of a page extension, in a plain cuegroup, number -1.
    [Test]
    procedure ExtField_Plain_Minus1()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-1);
        Open(Pg);
        Assert.AreEqual(
            'ExtIntField=-1;ExtBigField=0;ExtBoolField=0;ExtOptField=-1;ExtEnumField=0;',
            ReadExtField(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls of a page extension, in a plain cuegroup, number -99.
    [Test]
    procedure ExtField_Plain_Minus99()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-99);
        Open(Pg);
        Assert.AreEqual(
            'ExtIntField=-99;ExtBigField=0;ExtBoolField=0;ExtOptField=-99;ExtEnumField=0;',
            ReadExtField(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls of a page extension, in a plain cuegroup, number -100.
    [Test]
    procedure ExtField_Plain_Minus100()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-100);
        Open(Pg);
        Assert.AreEqual(
            'ExtIntField=999+;ExtBigField=0;ExtBoolField=0;ExtOptField=999+;ExtEnumField=0;',
            ReadExtField(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls of a page extension, in a wide cuegroup, number 0.
    [Test]
    procedure ExtField_Wide_0()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(0);
        Open(Pg);
        Assert.AreEqual(
            'WideExtIntField=0;WideExtBigField=0;WideExtBoolField=0;WideExtOptField=0;WideExtEnumField=0;',
            ReadExtFieldWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls of a page extension, in a wide cuegroup, number 1.
    [Test]
    procedure ExtField_Wide_1()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(1);
        Open(Pg);
        Assert.AreEqual(
            'WideExtIntField=1;WideExtBigField=0;WideExtBoolField=0;WideExtOptField=1;WideExtEnumField=1;',
            ReadExtFieldWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls of a page extension, in a wide cuegroup, number 2.
    [Test]
    procedure ExtField_Wide_2()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(2);
        Open(Pg);
        Assert.AreEqual(
            'WideExtIntField=2;WideExtBigField=0;WideExtBoolField=0;WideExtOptField=2;WideExtEnumField=2;',
            ReadExtFieldWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls of a page extension, in a wide cuegroup, number 9.
    [Test]
    procedure ExtField_Wide_9()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(9);
        Open(Pg);
        Assert.AreEqual(
            'WideExtIntField=9;WideExtBigField=0;WideExtBoolField=0;WideExtOptField=9;WideExtEnumField=9;',
            ReadExtFieldWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls of a page extension, in a wide cuegroup, number 10.
    [Test]
    procedure ExtField_Wide_10()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(10);
        Open(Pg);
        Assert.AreEqual(
            'WideExtIntField=10;WideExtBigField=0;WideExtBoolField=0;WideExtOptField=10;WideExtEnumField=10;',
            ReadExtFieldWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls of a page extension, in a wide cuegroup, number 99.
    [Test]
    procedure ExtField_Wide_99()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(99);
        Open(Pg);
        Assert.AreEqual(
            'WideExtIntField=99;WideExtBigField=0;WideExtBoolField=0;WideExtOptField=99;WideExtEnumField=99;',
            ReadExtFieldWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls of a page extension, in a wide cuegroup, number 100.
    [Test]
    procedure ExtField_Wide_100()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(100);
        Open(Pg);
        Assert.AreEqual(
            'WideExtIntField=100;WideExtBigField=0;WideExtBoolField=0;WideExtOptField=100;WideExtEnumField=100;',
            ReadExtFieldWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls of a page extension, in a wide cuegroup, number 999.
    [Test]
    procedure ExtField_Wide_999()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(999);
        Open(Pg);
        Assert.AreEqual(
            'WideExtIntField=999;WideExtBigField=0;WideExtBoolField=0;WideExtOptField=999;WideExtEnumField=999;',
            ReadExtFieldWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls of a page extension, in a wide cuegroup, number 1000.
    [Test]
    procedure ExtField_Wide_1000()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(1000);
        Open(Pg);
        Assert.AreEqual(
            'WideExtIntField=999+;WideExtBigField=0;WideExtBoolField=0;WideExtOptField=999+;WideExtEnumField=999+;',
            ReadExtFieldWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls of a page extension, in a wide cuegroup, number -1.
    [Test]
    procedure ExtField_Wide_Minus1()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-1);
        Open(Pg);
        Assert.AreEqual(
            'WideExtIntField=-1;WideExtBigField=0;WideExtBoolField=0;WideExtOptField=-1;WideExtEnumField=0;',
            ReadExtFieldWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls of a page extension, in a wide cuegroup, number -99.
    [Test]
    procedure ExtField_Wide_Minus99()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-99);
        Open(Pg);
        Assert.AreEqual(
            'WideExtIntField=-99;WideExtBigField=0;WideExtBoolField=0;WideExtOptField=-99;WideExtEnumField=0;',
            ReadExtFieldWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over table fields, the controls of a page extension, in a wide cuegroup, number -100.
    [Test]
    procedure ExtField_Wide_Minus100()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-100);
        Open(Pg);
        Assert.AreEqual(
            'WideExtIntField=999+;WideExtBigField=0;WideExtBoolField=0;WideExtOptField=999+;WideExtEnumField=0;',
            ReadExtFieldWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over variables of a page extension, in a plain cuegroup, number 0.
    [Test]
    procedure ExtVariable_Plain_0()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(0);
        Open(Pg);
        Assert.AreEqual(
            'ExtIntVar=0;ExtBigVar=0;ExtBoolVar=0;ExtOptVar=0;ExtEnumVar=0;',
            ReadExtVariable(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over variables of a page extension, in a plain cuegroup, number 1.
    [Test]
    procedure ExtVariable_Plain_1()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(1);
        Open(Pg);
        Assert.AreEqual(
            'ExtIntVar=1;ExtBigVar=0;ExtBoolVar=0;ExtOptVar=1;ExtEnumVar=1;',
            ReadExtVariable(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over variables of a page extension, in a plain cuegroup, number 2.
    [Test]
    procedure ExtVariable_Plain_2()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(2);
        Open(Pg);
        Assert.AreEqual(
            'ExtIntVar=2;ExtBigVar=0;ExtBoolVar=0;ExtOptVar=2;ExtEnumVar=2;',
            ReadExtVariable(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over variables of a page extension, in a plain cuegroup, number 9.
    [Test]
    procedure ExtVariable_Plain_9()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(9);
        Open(Pg);
        Assert.AreEqual(
            'ExtIntVar=9;ExtBigVar=0;ExtBoolVar=0;ExtOptVar=9;ExtEnumVar=9;',
            ReadExtVariable(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over variables of a page extension, in a plain cuegroup, number 10.
    [Test]
    procedure ExtVariable_Plain_10()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(10);
        Open(Pg);
        Assert.AreEqual(
            'ExtIntVar=10;ExtBigVar=0;ExtBoolVar=0;ExtOptVar=10;ExtEnumVar=10;',
            ReadExtVariable(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over variables of a page extension, in a plain cuegroup, number 99.
    [Test]
    procedure ExtVariable_Plain_99()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(99);
        Open(Pg);
        Assert.AreEqual(
            'ExtIntVar=99;ExtBigVar=0;ExtBoolVar=0;ExtOptVar=99;ExtEnumVar=99;',
            ReadExtVariable(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over variables of a page extension, in a plain cuegroup, number 100.
    [Test]
    procedure ExtVariable_Plain_100()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(100);
        Open(Pg);
        Assert.AreEqual(
            'ExtIntVar=100;ExtBigVar=0;ExtBoolVar=0;ExtOptVar=100;ExtEnumVar=100;',
            ReadExtVariable(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over variables of a page extension, in a plain cuegroup, number 999.
    [Test]
    procedure ExtVariable_Plain_999()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(999);
        Open(Pg);
        Assert.AreEqual(
            'ExtIntVar=999;ExtBigVar=0;ExtBoolVar=0;ExtOptVar=999;ExtEnumVar=999;',
            ReadExtVariable(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over variables of a page extension, in a plain cuegroup, number 1000.
    [Test]
    procedure ExtVariable_Plain_1000()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(1000);
        Open(Pg);
        Assert.AreEqual(
            'ExtIntVar=999+;ExtBigVar=0;ExtBoolVar=0;ExtOptVar=999+;ExtEnumVar=999+;',
            ReadExtVariable(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over variables of a page extension, in a plain cuegroup, number -1.
    [Test]
    procedure ExtVariable_Plain_Minus1()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-1);
        Open(Pg);
        Assert.AreEqual(
            'ExtIntVar=-1;ExtBigVar=0;ExtBoolVar=0;ExtOptVar=-1;ExtEnumVar=0;',
            ReadExtVariable(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over variables of a page extension, in a plain cuegroup, number -99.
    [Test]
    procedure ExtVariable_Plain_Minus99()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-99);
        Open(Pg);
        Assert.AreEqual(
            'ExtIntVar=-99;ExtBigVar=0;ExtBoolVar=0;ExtOptVar=-99;ExtEnumVar=0;',
            ReadExtVariable(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over variables of a page extension, in a plain cuegroup, number -100.
    [Test]
    procedure ExtVariable_Plain_Minus100()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-100);
        Open(Pg);
        Assert.AreEqual(
            'ExtIntVar=999+;ExtBigVar=0;ExtBoolVar=0;ExtOptVar=999+;ExtEnumVar=0;',
            ReadExtVariable(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over variables of a page extension, in a wide cuegroup, number 0.
    [Test]
    procedure ExtVariable_Wide_0()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(0);
        Open(Pg);
        Assert.AreEqual(
            'WideExtIntVar=0;WideExtBigVar=0;WideExtBoolVar=0;WideExtOptVar=0;WideExtEnumVar=0;',
            ReadExtVariableWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over variables of a page extension, in a wide cuegroup, number 1.
    [Test]
    procedure ExtVariable_Wide_1()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(1);
        Open(Pg);
        Assert.AreEqual(
            'WideExtIntVar=1;WideExtBigVar=0;WideExtBoolVar=0;WideExtOptVar=1;WideExtEnumVar=1;',
            ReadExtVariableWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over variables of a page extension, in a wide cuegroup, number 2.
    [Test]
    procedure ExtVariable_Wide_2()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(2);
        Open(Pg);
        Assert.AreEqual(
            'WideExtIntVar=2;WideExtBigVar=0;WideExtBoolVar=0;WideExtOptVar=2;WideExtEnumVar=2;',
            ReadExtVariableWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over variables of a page extension, in a wide cuegroup, number 9.
    [Test]
    procedure ExtVariable_Wide_9()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(9);
        Open(Pg);
        Assert.AreEqual(
            'WideExtIntVar=9;WideExtBigVar=0;WideExtBoolVar=0;WideExtOptVar=9;WideExtEnumVar=9;',
            ReadExtVariableWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over variables of a page extension, in a wide cuegroup, number 10.
    [Test]
    procedure ExtVariable_Wide_10()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(10);
        Open(Pg);
        Assert.AreEqual(
            'WideExtIntVar=10;WideExtBigVar=0;WideExtBoolVar=0;WideExtOptVar=10;WideExtEnumVar=10;',
            ReadExtVariableWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over variables of a page extension, in a wide cuegroup, number 99.
    [Test]
    procedure ExtVariable_Wide_99()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(99);
        Open(Pg);
        Assert.AreEqual(
            'WideExtIntVar=99;WideExtBigVar=0;WideExtBoolVar=0;WideExtOptVar=99;WideExtEnumVar=99;',
            ReadExtVariableWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over variables of a page extension, in a wide cuegroup, number 100.
    [Test]
    procedure ExtVariable_Wide_100()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(100);
        Open(Pg);
        Assert.AreEqual(
            'WideExtIntVar=100;WideExtBigVar=0;WideExtBoolVar=0;WideExtOptVar=100;WideExtEnumVar=100;',
            ReadExtVariableWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over variables of a page extension, in a wide cuegroup, number 999.
    [Test]
    procedure ExtVariable_Wide_999()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(999);
        Open(Pg);
        Assert.AreEqual(
            'WideExtIntVar=999;WideExtBigVar=0;WideExtBoolVar=0;WideExtOptVar=999;WideExtEnumVar=999;',
            ReadExtVariableWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over variables of a page extension, in a wide cuegroup, number 1000.
    [Test]
    procedure ExtVariable_Wide_1000()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(1000);
        Open(Pg);
        Assert.AreEqual(
            'WideExtIntVar=999+;WideExtBigVar=0;WideExtBoolVar=0;WideExtOptVar=999+;WideExtEnumVar=999+;',
            ReadExtVariableWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over variables of a page extension, in a wide cuegroup, number -1.
    [Test]
    procedure ExtVariable_Wide_Minus1()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-1);
        Open(Pg);
        Assert.AreEqual(
            'WideExtIntVar=-1;WideExtBigVar=0;WideExtBoolVar=0;WideExtOptVar=-1;WideExtEnumVar=0;',
            ReadExtVariableWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over variables of a page extension, in a wide cuegroup, number -99.
    [Test]
    procedure ExtVariable_Wide_Minus99()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-99);
        Open(Pg);
        Assert.AreEqual(
            'WideExtIntVar=-99;WideExtBigVar=0;WideExtBoolVar=0;WideExtOptVar=-99;WideExtEnumVar=0;',
            ReadExtVariableWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over variables of a page extension, in a wide cuegroup, number -100.
    [Test]
    procedure ExtVariable_Wide_Minus100()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-100);
        Open(Pg);
        Assert.AreEqual(
            'WideExtIntVar=999+;WideExtBigVar=0;WideExtBoolVar=0;WideExtOptVar=999+;WideExtEnumVar=0;',
            ReadExtVariableWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over FlowFields, the controls of a page extension, in a plain cuegroup, number 0.
    [Test]
    procedure ExtFlowField_Plain_0()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(0);
        Open(Pg);
        Assert.AreEqual(
            'ExtIntFlow=0;ExtBigFlow=0;ExtBoolFlow=0;ExtOptFlow=0;ExtEnumFlow=0;',
            ReadExtFlowField(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over FlowFields, the controls of a page extension, in a plain cuegroup, number 1.
    [Test]
    procedure ExtFlowField_Plain_1()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(1);
        Open(Pg);
        Assert.AreEqual(
            'ExtIntFlow=1;ExtBigFlow=0;ExtBoolFlow=0;ExtOptFlow=1;ExtEnumFlow=1;',
            ReadExtFlowField(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over FlowFields, the controls of a page extension, in a plain cuegroup, number 2.
    [Test]
    procedure ExtFlowField_Plain_2()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(2);
        Open(Pg);
        Assert.AreEqual(
            'ExtIntFlow=2;ExtBigFlow=0;ExtBoolFlow=0;ExtOptFlow=2;ExtEnumFlow=2;',
            ReadExtFlowField(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over FlowFields, the controls of a page extension, in a plain cuegroup, number 9.
    [Test]
    procedure ExtFlowField_Plain_9()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(9);
        Open(Pg);
        Assert.AreEqual(
            'ExtIntFlow=9;ExtBigFlow=0;ExtBoolFlow=0;ExtOptFlow=9;ExtEnumFlow=9;',
            ReadExtFlowField(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over FlowFields, the controls of a page extension, in a plain cuegroup, number 10.
    [Test]
    procedure ExtFlowField_Plain_10()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(10);
        Open(Pg);
        Assert.AreEqual(
            'ExtIntFlow=10;ExtBigFlow=0;ExtBoolFlow=0;ExtOptFlow=10;ExtEnumFlow=10;',
            ReadExtFlowField(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over FlowFields, the controls of a page extension, in a plain cuegroup, number 99.
    [Test]
    procedure ExtFlowField_Plain_99()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(99);
        Open(Pg);
        Assert.AreEqual(
            'ExtIntFlow=99;ExtBigFlow=0;ExtBoolFlow=0;ExtOptFlow=99;ExtEnumFlow=99;',
            ReadExtFlowField(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over FlowFields, the controls of a page extension, in a plain cuegroup, number 100.
    [Test]
    procedure ExtFlowField_Plain_100()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(100);
        Open(Pg);
        Assert.AreEqual(
            'ExtIntFlow=100;ExtBigFlow=0;ExtBoolFlow=0;ExtOptFlow=100;ExtEnumFlow=100;',
            ReadExtFlowField(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over FlowFields, the controls of a page extension, in a plain cuegroup, number 999.
    [Test]
    procedure ExtFlowField_Plain_999()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(999);
        Open(Pg);
        Assert.AreEqual(
            'ExtIntFlow=999;ExtBigFlow=0;ExtBoolFlow=0;ExtOptFlow=999;ExtEnumFlow=999;',
            ReadExtFlowField(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over FlowFields, the controls of a page extension, in a plain cuegroup, number 1000.
    [Test]
    procedure ExtFlowField_Plain_1000()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(1000);
        Open(Pg);
        Assert.AreEqual(
            'ExtIntFlow=999+;ExtBigFlow=0;ExtBoolFlow=0;ExtOptFlow=999+;ExtEnumFlow=999+;',
            ReadExtFlowField(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over FlowFields, the controls of a page extension, in a plain cuegroup, number -1.
    [Test]
    procedure ExtFlowField_Plain_Minus1()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-1);
        Open(Pg);
        Assert.AreEqual(
            'ExtIntFlow=-1;ExtBigFlow=0;ExtBoolFlow=0;ExtOptFlow=-1;ExtEnumFlow=0;',
            ReadExtFlowField(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over FlowFields, the controls of a page extension, in a plain cuegroup, number -99.
    [Test]
    procedure ExtFlowField_Plain_Minus99()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-99);
        Open(Pg);
        Assert.AreEqual(
            'ExtIntFlow=-99;ExtBigFlow=0;ExtBoolFlow=0;ExtOptFlow=-99;ExtEnumFlow=0;',
            ReadExtFlowField(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over FlowFields, the controls of a page extension, in a plain cuegroup, number -100.
    [Test]
    procedure ExtFlowField_Plain_Minus100()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-100);
        Open(Pg);
        Assert.AreEqual(
            'ExtIntFlow=999+;ExtBigFlow=0;ExtBoolFlow=0;ExtOptFlow=999+;ExtEnumFlow=0;',
            ReadExtFlowField(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over FlowFields, the controls of a page extension, in a wide cuegroup, number 0.
    [Test]
    procedure ExtFlowField_Wide_0()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(0);
        Open(Pg);
        Assert.AreEqual(
            'WideExtIntFlow=0;WideExtBigFlow=0;WideExtBoolFlow=0;WideExtOptFlow=0;WideExtEnumFlow=0;',
            ReadExtFlowFieldWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over FlowFields, the controls of a page extension, in a wide cuegroup, number 1.
    [Test]
    procedure ExtFlowField_Wide_1()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(1);
        Open(Pg);
        Assert.AreEqual(
            'WideExtIntFlow=1;WideExtBigFlow=0;WideExtBoolFlow=0;WideExtOptFlow=1;WideExtEnumFlow=1;',
            ReadExtFlowFieldWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over FlowFields, the controls of a page extension, in a wide cuegroup, number 2.
    [Test]
    procedure ExtFlowField_Wide_2()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(2);
        Open(Pg);
        Assert.AreEqual(
            'WideExtIntFlow=2;WideExtBigFlow=0;WideExtBoolFlow=0;WideExtOptFlow=2;WideExtEnumFlow=2;',
            ReadExtFlowFieldWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over FlowFields, the controls of a page extension, in a wide cuegroup, number 9.
    [Test]
    procedure ExtFlowField_Wide_9()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(9);
        Open(Pg);
        Assert.AreEqual(
            'WideExtIntFlow=9;WideExtBigFlow=0;WideExtBoolFlow=0;WideExtOptFlow=9;WideExtEnumFlow=9;',
            ReadExtFlowFieldWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over FlowFields, the controls of a page extension, in a wide cuegroup, number 10.
    [Test]
    procedure ExtFlowField_Wide_10()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(10);
        Open(Pg);
        Assert.AreEqual(
            'WideExtIntFlow=10;WideExtBigFlow=0;WideExtBoolFlow=0;WideExtOptFlow=10;WideExtEnumFlow=10;',
            ReadExtFlowFieldWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over FlowFields, the controls of a page extension, in a wide cuegroup, number 99.
    [Test]
    procedure ExtFlowField_Wide_99()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(99);
        Open(Pg);
        Assert.AreEqual(
            'WideExtIntFlow=99;WideExtBigFlow=0;WideExtBoolFlow=0;WideExtOptFlow=99;WideExtEnumFlow=99;',
            ReadExtFlowFieldWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over FlowFields, the controls of a page extension, in a wide cuegroup, number 100.
    [Test]
    procedure ExtFlowField_Wide_100()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(100);
        Open(Pg);
        Assert.AreEqual(
            'WideExtIntFlow=100;WideExtBigFlow=0;WideExtBoolFlow=0;WideExtOptFlow=100;WideExtEnumFlow=100;',
            ReadExtFlowFieldWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over FlowFields, the controls of a page extension, in a wide cuegroup, number 999.
    [Test]
    procedure ExtFlowField_Wide_999()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(999);
        Open(Pg);
        Assert.AreEqual(
            'WideExtIntFlow=999;WideExtBigFlow=0;WideExtBoolFlow=0;WideExtOptFlow=999;WideExtEnumFlow=999;',
            ReadExtFlowFieldWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over FlowFields, the controls of a page extension, in a wide cuegroup, number 1000.
    [Test]
    procedure ExtFlowField_Wide_1000()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(1000);
        Open(Pg);
        Assert.AreEqual(
            'WideExtIntFlow=999+;WideExtBigFlow=0;WideExtBoolFlow=0;WideExtOptFlow=999+;WideExtEnumFlow=999+;',
            ReadExtFlowFieldWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over FlowFields, the controls of a page extension, in a wide cuegroup, number -1.
    [Test]
    procedure ExtFlowField_Wide_Minus1()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-1);
        Open(Pg);
        Assert.AreEqual(
            'WideExtIntFlow=-1;WideExtBigFlow=0;WideExtBoolFlow=0;WideExtOptFlow=-1;WideExtEnumFlow=0;',
            ReadExtFlowFieldWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over FlowFields, the controls of a page extension, in a wide cuegroup, number -99.
    [Test]
    procedure ExtFlowField_Wide_Minus99()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-99);
        Open(Pg);
        Assert.AreEqual(
            'WideExtIntFlow=-99;WideExtBigFlow=0;WideExtBoolFlow=0;WideExtOptFlow=-99;WideExtEnumFlow=0;',
            ReadExtFlowFieldWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls over FlowFields, the controls of a page extension, in a wide cuegroup, number -100.
    [Test]
    procedure ExtFlowField_Wide_Minus100()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        Store(-100);
        Open(Pg);
        Assert.AreEqual(
            'WideExtIntFlow=999+;WideExtBigFlow=0;WideExtBoolFlow=0;WideExtOptFlow=999+;WideExtEnumFlow=0;',
            ReadExtFlowFieldWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls of eight other types in a plain cuegroup, the row blank.
    [Test]
    procedure OtherTypes_Plain_Blank()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        StoreAs('CARD', 0);
        Open(Pg);
        Assert.AreEqual(
            'TextType=0;CodeType=0;DateType=0;TimeType=0;DateTimeType=0;GuidType=0;DurationType=0;FormulaType=0;',
            ReadTypes(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls of eight other types in a plain cuegroup, the row filled.
    [Test]
    procedure OtherTypes_Plain_Filled()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        StoreOtherTypes();
        Open(Pg);
        Assert.AreEqual(
            'TextType=0;CodeType=0;DateType=0;TimeType=0;DateTimeType=0;GuidType=0;DurationType=0;FormulaType=0;',
            ReadTypes(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls of eight other types in a wide cuegroup, the row blank.
    [Test]
    procedure OtherTypes_Wide_Blank()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        StoreAs('CARD', 0);
        Open(Pg);
        Assert.AreEqual(
            'WideTextType=0;WideCodeType=0;WideDateType=0;WideTimeType=0;WideDateTimeType=0;WideGuidType=0;WideDurationType=0;WideFormulaType=0;',
            ReadTypesWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    // Controls of eight other types in a wide cuegroup, the row filled.
    [Test]
    procedure OtherTypes_Wide_Filled()
    var
        Pg: TestPage "TP Cue Sources";
    begin
        Initialize();
        StoreOtherTypes();
        Open(Pg);
        Assert.AreEqual(
            'WideTextType=0;WideCodeType=0;WideDateType=0;WideTimeType=0;WideDateTimeType=0;WideGuidType=0;WideDurationType=0;WideFormulaType=0;',
            ReadTypesWide(Pg), 'Value of each control');
        Pg.Close();
    end;

    local procedure ReadField(var Pg: TestPage "TP Cue Sources") Shown: Text
    begin
        Shown += 'IntField=' + Pg.IntField.Value() + ';';
        Shown += 'BigField=' + Pg.BigField.Value() + ';';
        Shown += 'BoolField=' + Pg.BoolField.Value() + ';';
        Shown += 'OptField=' + Pg.OptField.Value() + ';';
        Shown += 'EnumField=' + Pg.EnumField.Value() + ';';
    end;

    local procedure ReadFieldWide(var Pg: TestPage "TP Cue Sources") Shown: Text
    begin
        Shown += 'WideIntField=' + Pg.WideIntField.Value() + ';';
        Shown += 'WideBigField=' + Pg.WideBigField.Value() + ';';
        Shown += 'WideBoolField=' + Pg.WideBoolField.Value() + ';';
        Shown += 'WideOptField=' + Pg.WideOptField.Value() + ';';
        Shown += 'WideEnumField=' + Pg.WideEnumField.Value() + ';';
    end;

    local procedure ReadVariable(var Pg: TestPage "TP Cue Sources") Shown: Text
    begin
        Shown += 'IntVar=' + Pg.IntVar.Value() + ';';
        Shown += 'BigVar=' + Pg.BigVar.Value() + ';';
        Shown += 'BoolVar=' + Pg.BoolVar.Value() + ';';
        Shown += 'OptVar=' + Pg.OptVar.Value() + ';';
        Shown += 'EnumVar=' + Pg.EnumVar.Value() + ';';
    end;

    local procedure ReadVariableWide(var Pg: TestPage "TP Cue Sources") Shown: Text
    begin
        Shown += 'WideIntVar=' + Pg.WideIntVar.Value() + ';';
        Shown += 'WideBigVar=' + Pg.WideBigVar.Value() + ';';
        Shown += 'WideBoolVar=' + Pg.WideBoolVar.Value() + ';';
        Shown += 'WideOptVar=' + Pg.WideOptVar.Value() + ';';
        Shown += 'WideEnumVar=' + Pg.WideEnumVar.Value() + ';';
    end;

    local procedure ReadExpression(var Pg: TestPage "TP Cue Sources") Shown: Text
    begin
        Shown += 'IntExpr=' + Pg.IntExpr.Value() + ';';
        Shown += 'BigExpr=' + Pg.BigExpr.Value() + ';';
        Shown += 'BoolExpr=' + Pg.BoolExpr.Value() + ';';
        Shown += 'OptExpr=' + Pg.OptExpr.Value() + ';';
        Shown += 'EnumExpr=' + Pg.EnumExpr.Value() + ';';
    end;

    local procedure ReadExpressionWide(var Pg: TestPage "TP Cue Sources") Shown: Text
    begin
        Shown += 'WideIntExpr=' + Pg.WideIntExpr.Value() + ';';
        Shown += 'WideBigExpr=' + Pg.WideBigExpr.Value() + ';';
        Shown += 'WideBoolExpr=' + Pg.WideBoolExpr.Value() + ';';
        Shown += 'WideOptExpr=' + Pg.WideOptExpr.Value() + ';';
        Shown += 'WideEnumExpr=' + Pg.WideEnumExpr.Value() + ';';
    end;

    local procedure ReadFlowField(var Pg: TestPage "TP Cue Sources") Shown: Text
    begin
        Shown += 'IntFlow=' + Pg.IntFlow.Value() + ';';
        Shown += 'BigFlow=' + Pg.BigFlow.Value() + ';';
        Shown += 'BoolFlow=' + Pg.BoolFlow.Value() + ';';
        Shown += 'OptFlow=' + Pg.OptFlow.Value() + ';';
        Shown += 'EnumFlow=' + Pg.EnumFlow.Value() + ';';
        Shown += 'SumFlow=' + Pg.SumFlow.Value() + ';';
    end;

    local procedure ReadFlowFieldWide(var Pg: TestPage "TP Cue Sources") Shown: Text
    begin
        Shown += 'WideIntFlow=' + Pg.WideIntFlow.Value() + ';';
        Shown += 'WideBigFlow=' + Pg.WideBigFlow.Value() + ';';
        Shown += 'WideBoolFlow=' + Pg.WideBoolFlow.Value() + ';';
        Shown += 'WideOptFlow=' + Pg.WideOptFlow.Value() + ';';
        Shown += 'WideEnumFlow=' + Pg.WideEnumFlow.Value() + ';';
        Shown += 'WideSumFlow=' + Pg.WideSumFlow.Value() + ';';
    end;

    local procedure ReadControlBlankZero(var Pg: TestPage "TP Cue Sources") Shown: Text
    begin
        Shown += 'IntCtlZero=' + Pg.IntCtlZero.Value() + ';';
        Shown += 'BigCtlZero=' + Pg.BigCtlZero.Value() + ';';
        Shown += 'BoolCtlZero=' + Pg.BoolCtlZero.Value() + ';';
        Shown += 'OptCtlZero=' + Pg.OptCtlZero.Value() + ';';
        Shown += 'EnumCtlZero=' + Pg.EnumCtlZero.Value() + ';';
    end;

    local procedure ReadControlBlankZeroWide(var Pg: TestPage "TP Cue Sources") Shown: Text
    begin
        Shown += 'WideIntCtlZero=' + Pg.WideIntCtlZero.Value() + ';';
        Shown += 'WideBigCtlZero=' + Pg.WideBigCtlZero.Value() + ';';
        Shown += 'WideBoolCtlZero=' + Pg.WideBoolCtlZero.Value() + ';';
        Shown += 'WideOptCtlZero=' + Pg.WideOptCtlZero.Value() + ';';
        Shown += 'WideEnumCtlZero=' + Pg.WideEnumCtlZero.Value() + ';';
    end;

    local procedure ReadControlBlankNumbers(var Pg: TestPage "TP Cue Sources") Shown: Text
    begin
        Shown += 'IntCtlNums=' + Pg.IntCtlNums.Value() + ';';
        Shown += 'BigCtlNums=' + Pg.BigCtlNums.Value() + ';';
        Shown += 'BoolCtlNums=' + Pg.BoolCtlNums.Value() + ';';
        Shown += 'OptCtlNums=' + Pg.OptCtlNums.Value() + ';';
        Shown += 'EnumCtlNums=' + Pg.EnumCtlNums.Value() + ';';
    end;

    local procedure ReadControlBlankNumbersWide(var Pg: TestPage "TP Cue Sources") Shown: Text
    begin
        Shown += 'WideIntCtlNums=' + Pg.WideIntCtlNums.Value() + ';';
        Shown += 'WideBigCtlNums=' + Pg.WideBigCtlNums.Value() + ';';
        Shown += 'WideBoolCtlNums=' + Pg.WideBoolCtlNums.Value() + ';';
        Shown += 'WideOptCtlNums=' + Pg.WideOptCtlNums.Value() + ';';
        Shown += 'WideEnumCtlNums=' + Pg.WideEnumCtlNums.Value() + ';';
    end;

    local procedure ReadFieldBlankZero(var Pg: TestPage "TP Cue Sources") Shown: Text
    begin
        Shown += 'IntFieldZero=' + Pg.IntFieldZero.Value() + ';';
        Shown += 'BigFieldZero=' + Pg.BigFieldZero.Value() + ';';
        Shown += 'BoolFieldZero=' + Pg.BoolFieldZero.Value() + ';';
        Shown += 'OptFieldZero=' + Pg.OptFieldZero.Value() + ';';
        Shown += 'EnumFieldZero=' + Pg.EnumFieldZero.Value() + ';';
    end;

    local procedure ReadFieldBlankZeroWide(var Pg: TestPage "TP Cue Sources") Shown: Text
    begin
        Shown += 'WideIntFieldZero=' + Pg.WideIntFieldZero.Value() + ';';
        Shown += 'WideBigFieldZero=' + Pg.WideBigFieldZero.Value() + ';';
        Shown += 'WideBoolFieldZero=' + Pg.WideBoolFieldZero.Value() + ';';
        Shown += 'WideOptFieldZero=' + Pg.WideOptFieldZero.Value() + ';';
        Shown += 'WideEnumFieldZero=' + Pg.WideEnumFieldZero.Value() + ';';
    end;

    local procedure ReadFieldBlankNumbers(var Pg: TestPage "TP Cue Sources") Shown: Text
    begin
        Shown += 'IntFieldNums=' + Pg.IntFieldNums.Value() + ';';
        Shown += 'BigFieldNums=' + Pg.BigFieldNums.Value() + ';';
        Shown += 'BoolFieldNums=' + Pg.BoolFieldNums.Value() + ';';
        Shown += 'OptFieldNums=' + Pg.OptFieldNums.Value() + ';';
        Shown += 'EnumFieldNums=' + Pg.EnumFieldNums.Value() + ';';
    end;

    local procedure ReadFieldBlankNumbersWide(var Pg: TestPage "TP Cue Sources") Shown: Text
    begin
        Shown += 'WideIntFieldNums=' + Pg.WideIntFieldNums.Value() + ';';
        Shown += 'WideBigFieldNums=' + Pg.WideBigFieldNums.Value() + ';';
        Shown += 'WideBoolFieldNums=' + Pg.WideBoolFieldNums.Value() + ';';
        Shown += 'WideOptFieldNums=' + Pg.WideOptFieldNums.Value() + ';';
        Shown += 'WideEnumFieldNums=' + Pg.WideEnumFieldNums.Value() + ';';
    end;

    local procedure ReadExtField(var Pg: TestPage "TP Cue Sources") Shown: Text
    begin
        Shown += 'ExtIntField=' + Pg.ExtIntField.Value() + ';';
        Shown += 'ExtBigField=' + Pg.ExtBigField.Value() + ';';
        Shown += 'ExtBoolField=' + Pg.ExtBoolField.Value() + ';';
        Shown += 'ExtOptField=' + Pg.ExtOptField.Value() + ';';
        Shown += 'ExtEnumField=' + Pg.ExtEnumField.Value() + ';';
    end;

    local procedure ReadExtFieldWide(var Pg: TestPage "TP Cue Sources") Shown: Text
    begin
        Shown += 'WideExtIntField=' + Pg.WideExtIntField.Value() + ';';
        Shown += 'WideExtBigField=' + Pg.WideExtBigField.Value() + ';';
        Shown += 'WideExtBoolField=' + Pg.WideExtBoolField.Value() + ';';
        Shown += 'WideExtOptField=' + Pg.WideExtOptField.Value() + ';';
        Shown += 'WideExtEnumField=' + Pg.WideExtEnumField.Value() + ';';
    end;

    local procedure ReadExtVariable(var Pg: TestPage "TP Cue Sources") Shown: Text
    begin
        Shown += 'ExtIntVar=' + Pg.ExtIntVar.Value() + ';';
        Shown += 'ExtBigVar=' + Pg.ExtBigVar.Value() + ';';
        Shown += 'ExtBoolVar=' + Pg.ExtBoolVar.Value() + ';';
        Shown += 'ExtOptVar=' + Pg.ExtOptVar.Value() + ';';
        Shown += 'ExtEnumVar=' + Pg.ExtEnumVar.Value() + ';';
    end;

    local procedure ReadExtVariableWide(var Pg: TestPage "TP Cue Sources") Shown: Text
    begin
        Shown += 'WideExtIntVar=' + Pg.WideExtIntVar.Value() + ';';
        Shown += 'WideExtBigVar=' + Pg.WideExtBigVar.Value() + ';';
        Shown += 'WideExtBoolVar=' + Pg.WideExtBoolVar.Value() + ';';
        Shown += 'WideExtOptVar=' + Pg.WideExtOptVar.Value() + ';';
        Shown += 'WideExtEnumVar=' + Pg.WideExtEnumVar.Value() + ';';
    end;

    local procedure ReadExtFlowField(var Pg: TestPage "TP Cue Sources") Shown: Text
    begin
        Shown += 'ExtIntFlow=' + Pg.ExtIntFlow.Value() + ';';
        Shown += 'ExtBigFlow=' + Pg.ExtBigFlow.Value() + ';';
        Shown += 'ExtBoolFlow=' + Pg.ExtBoolFlow.Value() + ';';
        Shown += 'ExtOptFlow=' + Pg.ExtOptFlow.Value() + ';';
        Shown += 'ExtEnumFlow=' + Pg.ExtEnumFlow.Value() + ';';
    end;

    local procedure ReadExtFlowFieldWide(var Pg: TestPage "TP Cue Sources") Shown: Text
    begin
        Shown += 'WideExtIntFlow=' + Pg.WideExtIntFlow.Value() + ';';
        Shown += 'WideExtBigFlow=' + Pg.WideExtBigFlow.Value() + ';';
        Shown += 'WideExtBoolFlow=' + Pg.WideExtBoolFlow.Value() + ';';
        Shown += 'WideExtOptFlow=' + Pg.WideExtOptFlow.Value() + ';';
        Shown += 'WideExtEnumFlow=' + Pg.WideExtEnumFlow.Value() + ';';
    end;

    local procedure ReadTypes(var Pg: TestPage "TP Cue Sources") Shown: Text
    begin
        Shown += 'TextType=' + Pg.TextType.Value() + ';';
        Shown += 'CodeType=' + Pg.CodeType.Value() + ';';
        Shown += 'DateType=' + Pg.DateType.Value() + ';';
        Shown += 'TimeType=' + Pg.TimeType.Value() + ';';
        Shown += 'DateTimeType=' + Pg.DateTimeType.Value() + ';';
        Shown += 'GuidType=' + Pg.GuidType.Value() + ';';
        Shown += 'DurationType=' + Pg.DurationType.Value() + ';';
        Shown += 'FormulaType=' + Pg.FormulaType.Value() + ';';
    end;

    local procedure ReadTypesWide(var Pg: TestPage "TP Cue Sources") Shown: Text
    begin
        Shown += 'WideTextType=' + Pg.WideTextType.Value() + ';';
        Shown += 'WideCodeType=' + Pg.WideCodeType.Value() + ';';
        Shown += 'WideDateType=' + Pg.WideDateType.Value() + ';';
        Shown += 'WideTimeType=' + Pg.WideTimeType.Value() + ';';
        Shown += 'WideDateTimeType=' + Pg.WideDateTimeType.Value() + ';';
        Shown += 'WideGuidType=' + Pg.WideGuidType.Value() + ';';
        Shown += 'WideDurationType=' + Pg.WideDurationType.Value() + ';';
        Shown += 'WideFormulaType=' + Pg.WideFormulaType.Value() + ';';
    end;
}
