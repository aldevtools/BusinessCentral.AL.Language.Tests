// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/
//   dev-itpro/developer/methods-auto/testfield/testfield-assertequals-method (and Value, AsInteger, AsDecimal, AsBoolean, AsDate, AsTime)
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Assert; BC versions: 27.5+
//
// Area: the typed reads and AssertEquals of a control in a cuegroup of a Card on a stored row, by what the control shows: a page variable,
// an expression, a FlowField, a field or a variable of a page extension, a field with HideValue and one with a number format, for
// thirteen types.
// Result: the source, the format and HideValue change nothing: every read takes the whole number the cue holds, as with a plain field.
// Left out: AsDateTime, and AssertEquals of a value that is no Text on a control that shows 0 for its type: BC then ends the test with an
// exception no AL code catches.
// local object: the sources and properties of the controls are what is under test
enum 70275 "TP Cue Read Kind"
{
    Extensible = false;

    value(0; Zero) { }
    value(1; One) { }
    value(1000; Long) { }
}

table 70275 "TP Cue Read Row"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(10; TextValue; Text[30]) { }
        field(11; CodeValue; Code[20]) { }
        field(12; IntValue; Integer) { }
        field(13; OptValue; Option) { OptionMembers = Zero,One; }
        field(14; EnumValue; Enum "TP Cue Read Kind") { }
        field(15; DecValue; Decimal) { }
        field(16; BoolValue; Boolean) { }
        field(17; DateValue; Date) { }
        field(18; BigValue; BigInteger) { }
        field(19; TimeValue; Time) { }
        field(20; DateTimeValue; DateTime) { }
        field(21; GuidValue; Guid) { }
        field(22; DurValue; Duration) { }
        field(30; IntBlank; Integer) { BlankNumbers = BlankPos; }
        field(40; TextFlow; Text[30]) { FieldClass = FlowField; CalcFormula = lookup("TP Cue Read Row".TextValue where("No." = field("No."))); }
        field(41; CodeFlow; Code[20]) { FieldClass = FlowField; CalcFormula = lookup("TP Cue Read Row".CodeValue where("No." = field("No."))); }
        field(42; IntFlow; Integer) { FieldClass = FlowField; CalcFormula = lookup("TP Cue Read Row".IntValue where("No." = field("No."))); }
        field(43; OptFlow; Option) { OptionMembers = Zero,One; FieldClass = FlowField; CalcFormula = lookup("TP Cue Read Row".OptValue where("No." = field("No."))); }
        field(44; EnumFlow; Enum "TP Cue Read Kind") { FieldClass = FlowField; CalcFormula = lookup("TP Cue Read Row".EnumValue where("No." = field("No."))); }
        field(45; DecFlow; Decimal) { FieldClass = FlowField; CalcFormula = lookup("TP Cue Read Row".DecValue where("No." = field("No."))); }
        field(46; BoolFlow; Boolean) { FieldClass = FlowField; CalcFormula = lookup("TP Cue Read Row".BoolValue where("No." = field("No."))); }
        field(47; DateFlow; Date) { FieldClass = FlowField; CalcFormula = lookup("TP Cue Read Row".DateValue where("No." = field("No."))); }
        field(48; BigFlow; BigInteger) { FieldClass = FlowField; CalcFormula = lookup("TP Cue Read Row".BigValue where("No." = field("No."))); }
        field(49; TimeFlow; Time) { FieldClass = FlowField; CalcFormula = lookup("TP Cue Read Row".TimeValue where("No." = field("No."))); }
        field(50; DateTimeFlow; DateTime) { FieldClass = FlowField; CalcFormula = lookup("TP Cue Read Row".DateTimeValue where("No." = field("No."))); }
        field(51; GuidFlow; Guid) { FieldClass = FlowField; CalcFormula = lookup("TP Cue Read Row".GuidValue where("No." = field("No."))); }
        field(52; DurFlow; Duration) { FieldClass = FlowField; CalcFormula = lookup("TP Cue Read Row".DurValue where("No." = field("No."))); }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

page 70275 "TP Cue Read Card"
{
    PageType = Card;
    SourceTable = "TP Cue Read Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            cuegroup(Cues)
            {
                field(VariableText; VarText) { }
                field(VariableCode; VarCode) { }
                field(VariableInt; VarInt) { }
                field(VariableOpt; VarOpt) { }
                field(VariableEnum; VarEnum) { }
                field(VariableDec; VarDec) { }
                field(VariableBool; VarBool) { }
                field(VariableDate; VarDate) { }
                field(VariableBig; VarBig) { }
                field(VariableTime; VarTime) { }
                field(VariableDateTime; VarDateTime) { }
                field(VariableGuid; VarGuid) { }
                field(VariableDur; VarDur) { }
                field(ExpressionText; TextOf()) { }
                field(ExpressionCode; CodeOf()) { }
                field(ExpressionInt; IntOf()) { }
                field(ExpressionOpt; OptOf()) { }
                field(ExpressionEnum; EnumOf()) { }
                field(ExpressionDec; DecOf()) { }
                field(ExpressionBool; BoolOf()) { }
                field(ExpressionDate; DateOf()) { }
                field(ExpressionBig; BigOf()) { }
                field(ExpressionTime; TimeOf()) { }
                field(ExpressionDateTime; DateTimeOf()) { }
                field(ExpressionGuid; GuidOf()) { }
                field(ExpressionDur; DurOf()) { }
                field(ExpressionSum; Rec.IntValue + 0) { }
                field(FlowFieldText; Rec.TextFlow) { }
                field(FlowFieldCode; Rec.CodeFlow) { }
                field(FlowFieldInt; Rec.IntFlow) { }
                field(FlowFieldOpt; Rec.OptFlow) { }
                field(FlowFieldEnum; Rec.EnumFlow) { }
                field(FlowFieldDec; Rec.DecFlow) { }
                field(FlowFieldBool; Rec.BoolFlow) { }
                field(FlowFieldDate; Rec.DateFlow) { }
                field(FlowFieldBig; Rec.BigFlow) { }
                field(FlowFieldTime; Rec.TimeFlow) { }
                field(FlowFieldDateTime; Rec.DateTimeFlow) { }
                field(FlowFieldGuid; Rec.GuidFlow) { }
                field(FlowFieldDur; Rec.DurFlow) { }
                field(HideValueText; Rec.TextValue) { HideValue = true; }
                field(HideValueCode; Rec.CodeValue) { HideValue = true; }
                field(HideValueInt; Rec.IntValue) { HideValue = true; }
                field(HideValueOpt; Rec.OptValue) { HideValue = true; }
                field(HideValueEnum; Rec.EnumValue) { HideValue = true; }
                field(HideValueDec; Rec.DecValue) { HideValue = true; }
                field(HideValueBool; Rec.BoolValue) { HideValue = true; }
                field(HideValueDate; Rec.DateValue) { HideValue = true; }
                field(HideValueBig; Rec.BigValue) { HideValue = true; }
                field(HideValueTime; Rec.TimeValue) { HideValue = true; }
                field(HideValueDateTime; Rec.DateTimeValue) { HideValue = true; }
                field(HideValueGuid; Rec.GuidValue) { HideValue = true; }
                field(HideValueDur; Rec.DurValue) { HideValue = true; }
                field(FormatInt; Rec.IntValue) { BlankNumbers = BlankPos; }
                field(FormatIntAuto; Rec.IntValue) { AutoFormatType = 11; AutoFormatExpression = '<Precision,1:1><Standard Format,0>'; }
                field(FormatIntFld; Rec.IntBlank) { }
                field(FormatOpt; Rec.OptValue) { BlankNumbers = BlankPos; }
                field(FormatDec; Rec.DecValue) { BlankNumbers = BlankPos; }
                field(FormatDecPlaces; Rec.DecValue) { DecimalPlaces = 3 : 3; }
                field(FormatBig; Rec.BigValue) { BlankNumbers = BlankPos; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        VarText := Rec.TextValue;
        VarCode := Rec.CodeValue;
        VarInt := Rec.IntValue;
        VarOpt := Rec.OptValue;
        VarEnum := Rec.EnumValue;
        VarDec := Rec.DecValue;
        VarBool := Rec.BoolValue;
        VarDate := Rec.DateValue;
        VarBig := Rec.BigValue;
        VarTime := Rec.TimeValue;
        VarDateTime := Rec.DateTimeValue;
        VarGuid := Rec.GuidValue;
        VarDur := Rec.DurValue;
    end;

    var
        VarText: Text[30];
        VarCode: Code[20];
        VarInt: Integer;
        VarOpt: Option Zero,One;
        VarEnum: Enum "TP Cue Read Kind";
        VarDec: Decimal;
        VarBool: Boolean;
        VarDate: Date;
        VarBig: BigInteger;
        VarTime: Time;
        VarDateTime: DateTime;
        VarGuid: Guid;
        VarDur: Duration;

    local procedure TextOf(): Text[30]
    begin
        exit(Rec.TextValue);
    end;

    local procedure CodeOf(): Code[20]
    begin
        exit(Rec.CodeValue);
    end;

    local procedure IntOf(): Integer
    begin
        exit(Rec.IntValue);
    end;

    local procedure OptOf(): Option
    begin
        exit(Rec.OptValue);
    end;

    local procedure EnumOf(): Enum "TP Cue Read Kind"
    begin
        exit(Rec.EnumValue);
    end;

    local procedure DecOf(): Decimal
    begin
        exit(Rec.DecValue);
    end;

    local procedure BoolOf(): Boolean
    begin
        exit(Rec.BoolValue);
    end;

    local procedure DateOf(): Date
    begin
        exit(Rec.DateValue);
    end;

    local procedure BigOf(): BigInteger
    begin
        exit(Rec.BigValue);
    end;

    local procedure TimeOf(): Time
    begin
        exit(Rec.TimeValue);
    end;

    local procedure DateTimeOf(): DateTime
    begin
        exit(Rec.DateTimeValue);
    end;

    local procedure GuidOf(): Guid
    begin
        exit(Rec.GuidValue);
    end;

    local procedure DurOf(): Duration
    begin
        exit(Rec.DurValue);
    end;
}

pageextension 70275 "TP Cue Read Card Ext" extends "TP Cue Read Card"
{
    layout
    {
        addlast(Cues)
        {
            field(ExtFieldText; Rec.TextValue) { ApplicationArea = All; }
            field(ExtFieldCode; Rec.CodeValue) { ApplicationArea = All; }
            field(ExtFieldInt; Rec.IntValue) { ApplicationArea = All; }
            field(ExtFieldOpt; Rec.OptValue) { ApplicationArea = All; }
            field(ExtFieldEnum; Rec.EnumValue) { ApplicationArea = All; }
            field(ExtFieldDec; Rec.DecValue) { ApplicationArea = All; }
            field(ExtFieldBool; Rec.BoolValue) { ApplicationArea = All; }
            field(ExtFieldDate; Rec.DateValue) { ApplicationArea = All; }
            field(ExtFieldBig; Rec.BigValue) { ApplicationArea = All; }
            field(ExtFieldTime; Rec.TimeValue) { ApplicationArea = All; }
            field(ExtFieldDateTime; Rec.DateTimeValue) { ApplicationArea = All; }
            field(ExtFieldGuid; Rec.GuidValue) { ApplicationArea = All; }
            field(ExtFieldDur; Rec.DurValue) { ApplicationArea = All; }
            field(ExtVariableText; ExtVarText) { ApplicationArea = All; }
            field(ExtVariableCode; ExtVarCode) { ApplicationArea = All; }
            field(ExtVariableInt; ExtVarInt) { ApplicationArea = All; }
            field(ExtVariableOpt; ExtVarOpt) { ApplicationArea = All; }
            field(ExtVariableEnum; ExtVarEnum) { ApplicationArea = All; }
            field(ExtVariableDec; ExtVarDec) { ApplicationArea = All; }
            field(ExtVariableBool; ExtVarBool) { ApplicationArea = All; }
            field(ExtVariableDate; ExtVarDate) { ApplicationArea = All; }
            field(ExtVariableBig; ExtVarBig) { ApplicationArea = All; }
            field(ExtVariableTime; ExtVarTime) { ApplicationArea = All; }
            field(ExtVariableDateTime; ExtVarDateTime) { ApplicationArea = All; }
            field(ExtVariableGuid; ExtVarGuid) { ApplicationArea = All; }
            field(ExtVariableDur; ExtVarDur) { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        ExtVarText := Rec.TextValue;
        ExtVarCode := Rec.CodeValue;
        ExtVarInt := Rec.IntValue;
        ExtVarOpt := Rec.OptValue;
        ExtVarEnum := Rec.EnumValue;
        ExtVarDec := Rec.DecValue;
        ExtVarBool := Rec.BoolValue;
        ExtVarDate := Rec.DateValue;
        ExtVarBig := Rec.BigValue;
        ExtVarTime := Rec.TimeValue;
        ExtVarDateTime := Rec.DateTimeValue;
        ExtVarGuid := Rec.GuidValue;
        ExtVarDur := Rec.DurValue;
    end;

    var
        ExtVarText: Text[30];
        ExtVarCode: Code[20];
        ExtVarInt: Integer;
        ExtVarOpt: Option Zero,One;
        ExtVarEnum: Enum "TP Cue Read Kind";
        ExtVarDec: Decimal;
        ExtVarBool: Boolean;
        ExtVarDate: Date;
        ExtVarBig: BigInteger;
        ExtVarTime: Time;
        ExtVarDateTime: DateTime;
        ExtVarGuid: Guid;
        ExtVarDur: Duration;
}

codeunit 70275 "TP Cue Read Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    local procedure Initialize()
    var
        Row: Record "TP Cue Read Row";
    begin
        Row.DeleteAll();
    end;

    local procedure Store(Number: Integer)
    var
        Row: Record "TP Cue Read Row";
    begin
        Row."No." := 'R1';
        Row.TextValue := 'Alpha';
        Row.CodeValue := 'BETA';
        Row.IntValue := Number;
        Row.OptValue := Number;
        Row.DecValue := 1.5;
        Row.BoolValue := true;
        Row.DateValue := 20260131D;
        Row.BigValue := 77;
        Row.TimeValue := 101500T;
        Row.DateTimeValue := CreateDateTime(20260131D, 101500T);
        Row.GuidValue := '{11111111-2222-3333-4444-555555555555}';
        Row.DurValue := 60000;
        Row.EnumValue := Enum::"TP Cue Read Kind".FromInteger(Number);
        Row.IntBlank := Number;
        Row.Insert();
    end;

    // AsInteger of each type, source or property: Variable.
    [Test]
    procedure Variable_AsInteger()
    var
        Pg: TestPage "TP Cue Read Card";
        Shown: Text;
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Shown += 'Text=' + Read(Pg, 1) + '; ';
        Shown += 'Code=' + Read(Pg, 2) + '; ';
        Shown += 'Int=' + Read(Pg, 3) + '; ';
        Shown += 'Opt=' + Read(Pg, 4) + '; ';
        Shown += 'Enum=' + Read(Pg, 5) + '; ';
        Shown += 'Dec=' + Read(Pg, 6) + '; ';
        Shown += 'Bool=' + Read(Pg, 7) + '; ';
        Shown += 'Date=' + Read(Pg, 8) + '; ';
        Shown += 'Big=' + Read(Pg, 9) + '; ';
        Shown += 'Time=' + Read(Pg, 10) + '; ';
        Shown += 'DateTime=' + Read(Pg, 11) + '; ';
        Shown += 'Guid=' + Read(Pg, 12) + '; ';
        Shown += 'Dur=' + Read(Pg, 13) + '; ';
        Pg.Close();
        Assert.AreEqual(
            'Text=0; ' +
            'Code=0; ' +
            'Int=1; ' +
            'Opt=1; ' +
            'Enum=1; ' +
            'Dec=2; ' +
            'Bool=0; ' +
            'Date=0; ' +
            'Big=0; ' +
            'Time=0; ' +
            'DateTime=0; ' +
            'Guid=0; ' +
            'Dur=0; ',
            Shown, 'Each read');
    end;

    // AsDecimal of each type, source or property: Variable.
    [Test]
    procedure Variable_AsDecimal()
    var
        Pg: TestPage "TP Cue Read Card";
        Shown: Text;
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Shown += 'Text=' + Read(Pg, 14) + '; ';
        Shown += 'Code=' + Read(Pg, 15) + '; ';
        Shown += 'Int=' + Read(Pg, 16) + '; ';
        Shown += 'Opt=' + Read(Pg, 17) + '; ';
        Shown += 'Enum=' + Read(Pg, 18) + '; ';
        Shown += 'Dec=' + Read(Pg, 19) + '; ';
        Shown += 'Bool=' + Read(Pg, 20) + '; ';
        Shown += 'Date=' + Read(Pg, 21) + '; ';
        Shown += 'Big=' + Read(Pg, 22) + '; ';
        Shown += 'Time=' + Read(Pg, 23) + '; ';
        Shown += 'DateTime=' + Read(Pg, 24) + '; ';
        Shown += 'Guid=' + Read(Pg, 25) + '; ';
        Shown += 'Dur=' + Read(Pg, 26) + '; ';
        Pg.Close();
        Assert.AreEqual(
            'Text=0; ' +
            'Code=0; ' +
            'Int=1; ' +
            'Opt=1; ' +
            'Enum=1; ' +
            'Dec=1.5; ' +
            'Bool=0; ' +
            'Date=0; ' +
            'Big=0; ' +
            'Time=0; ' +
            'DateTime=0; ' +
            'Guid=0; ' +
            'Dur=0; ',
            Shown, 'Each read');
    end;

    // AsBoolean of each type, source or property: Variable.
    [Test]
    procedure Variable_AsBoolean()
    var
        Pg: TestPage "TP Cue Read Card";
        Shown: Text;
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Shown += 'Text=' + Read(Pg, 27) + '; ';
        Shown += 'Code=' + Read(Pg, 28) + '; ';
        Shown += 'Int=' + Read(Pg, 29) + '; ';
        Shown += 'Opt=' + Read(Pg, 30) + '; ';
        Shown += 'Enum=' + Read(Pg, 31) + '; ';
        Shown += 'Dec=' + Read(Pg, 32) + '; ';
        Shown += 'Bool=' + Read(Pg, 33) + '; ';
        Shown += 'Date=' + Read(Pg, 34) + '; ';
        Shown += 'Big=' + Read(Pg, 35) + '; ';
        Shown += 'Time=' + Read(Pg, 36) + '; ';
        Shown += 'DateTime=' + Read(Pg, 37) + '; ';
        Shown += 'Guid=' + Read(Pg, 38) + '; ';
        Shown += 'Dur=' + Read(Pg, 39) + '; ';
        Pg.Close();
        Assert.AreEqual(
            'Text=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Code=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Int=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Opt=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Enum=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Dec=error Argument: Invalid Conversion. Source: Decimal, Destination: NavBoolean.; ' +
            'Bool=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Date=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Big=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Time=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'DateTime=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Guid=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Dur=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ',
            Shown, 'Each read');
    end;

    // AsDate of each type, source or property: Variable.
    [Test]
    procedure Variable_AsDate()
    var
        Pg: TestPage "TP Cue Read Card";
        Shown: Text;
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Shown += 'Text=' + Read(Pg, 40) + '; ';
        Shown += 'Code=' + Read(Pg, 41) + '; ';
        Shown += 'Int=' + Read(Pg, 42) + '; ';
        Shown += 'Opt=' + Read(Pg, 43) + '; ';
        Shown += 'Enum=' + Read(Pg, 44) + '; ';
        Shown += 'Dec=' + Read(Pg, 45) + '; ';
        Shown += 'Bool=' + Read(Pg, 46) + '; ';
        Shown += 'Date=' + Read(Pg, 47) + '; ';
        Shown += 'Big=' + Read(Pg, 48) + '; ';
        Shown += 'Time=' + Read(Pg, 49) + '; ';
        Shown += 'DateTime=' + Read(Pg, 50) + '; ';
        Shown += 'Guid=' + Read(Pg, 51) + '; ';
        Shown += 'Dur=' + Read(Pg, 52) + '; ';
        Pg.Close();
        Assert.AreEqual(
            'Text=; ' +
            'Code=; ' +
            'Int=0001-01-02; ' +
            'Opt=0001-01-02; ' +
            'Enum=0001-01-02; ' +
            'Dec=error Argument: Invalid Conversion. Source: Decimal, Destination: NavDate.; ' +
            'Bool=; ' +
            'Date=; ' +
            'Big=; ' +
            'Time=; ' +
            'DateTime=; ' +
            'Guid=; ' +
            'Dur=; ',
            Shown, 'Each read');
    end;

    // AsTime of each type, source or property: Variable.
    [Test]
    procedure Variable_AsTime()
    var
        Pg: TestPage "TP Cue Read Card";
        Shown: Text;
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Shown += 'Text=' + Read(Pg, 53) + '; ';
        Shown += 'Code=' + Read(Pg, 54) + '; ';
        Shown += 'Int=' + Read(Pg, 55) + '; ';
        Shown += 'Opt=' + Read(Pg, 56) + '; ';
        Shown += 'Enum=' + Read(Pg, 57) + '; ';
        Shown += 'Dec=' + Read(Pg, 58) + '; ';
        Shown += 'Bool=' + Read(Pg, 59) + '; ';
        Shown += 'Date=' + Read(Pg, 60) + '; ';
        Shown += 'Big=' + Read(Pg, 61) + '; ';
        Shown += 'Time=' + Read(Pg, 62) + '; ';
        Shown += 'DateTime=' + Read(Pg, 63) + '; ';
        Shown += 'Guid=' + Read(Pg, 64) + '; ';
        Shown += 'Dur=' + Read(Pg, 65) + '; ';
        Pg.Close();
        Assert.AreEqual(
            'Text=; ' +
            'Code=; ' +
            'Int=00:00:00; ' +
            'Opt=00:00:00; ' +
            'Enum=00:00:00; ' +
            'Dec=00:00:00.001; ' +
            'Bool=; ' +
            'Date=; ' +
            'Big=; ' +
            'Time=; ' +
            'DateTime=; ' +
            'Guid=; ' +
            'Dur=; ',
            Shown, 'Each read');
    end;

    // AssertEquals of texts and of a number on a control that shows a number, source or property: Variable.
    [Test]
    procedure Variable_AssertEquals_Numbers()
    var
        Pg: TestPage "TP Cue Read Card";
        Shown: Text;
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Shown += 'Int_0=' + Read(Pg, 66) + '; ';
        Shown += 'Int_1=' + Read(Pg, 67) + '; ';
        Shown += 'Int_Number=' + Read(Pg, 68) + '; ';
        Shown += 'Int_Empty=' + Read(Pg, 69) + '; ';
        Shown += 'Opt_0=' + Read(Pg, 70) + '; ';
        Shown += 'Opt_1=' + Read(Pg, 71) + '; ';
        Shown += 'Opt_Number=' + Read(Pg, 72) + '; ';
        Shown += 'Opt_Empty=' + Read(Pg, 73) + '; ';
        Shown += 'Opt_Stored=' + Read(Pg, 74) + '; ';
        Shown += 'Enum_0=' + Read(Pg, 75) + '; ';
        Shown += 'Enum_1=' + Read(Pg, 76) + '; ';
        Shown += 'Enum_Number=' + Read(Pg, 77) + '; ';
        Shown += 'Enum_Empty=' + Read(Pg, 78) + '; ';
        Shown += 'Enum_Stored=' + Read(Pg, 79) + '; ';
        Shown += 'Dec_0=' + Read(Pg, 80) + '; ';
        Shown += 'Dec_Number=' + Read(Pg, 81) + '; ';
        Pg.Close();
        Assert.AreEqual(
            'Int_0=error TestAssertEquals: AssertEquals for Field: VariableInt Expected = ''0'', Actual = ''1''; ' +
            'Int_1=equal; ' +
            'Int_Number=equal; ' +
            'Int_Empty=error TestAssertEquals: AssertEquals for Field: VariableInt Expected = '''', Actual = ''1''; ' +
            'Opt_0=error TestAssertEquals: AssertEquals for Field: VariableOpt Expected = ''0'', Actual = ''1''; ' +
            'Opt_1=equal; ' +
            'Opt_Number=equal; ' +
            'Opt_Empty=error TestAssertEquals: AssertEquals for Field: VariableOpt Expected = '''', Actual = ''1''; ' +
            'Opt_Stored=error TestAssertEquals: AssertEquals for Field: VariableOpt Expected = ''One'', Actual = ''1''; ' +
            'Enum_0=error TestAssertEquals: AssertEquals for Field: VariableEnum Expected = ''0'', Actual = ''1''; ' +
            'Enum_1=equal; ' +
            'Enum_Number=equal; ' +
            'Enum_Empty=error TestAssertEquals: AssertEquals for Field: VariableEnum Expected = '''', Actual = ''1''; ' +
            'Enum_Stored=error TestAssertEquals: AssertEquals for Field: VariableEnum Expected = ''One'', Actual = ''1''; ' +
            'Dec_0=error TestAssertEquals: AssertEquals for Field: VariableDec Expected = ''0'', Actual = ''1.50''; ' +
            'Dec_Number=equal; ',
            Shown, 'Each read');
    end;

    // AssertEquals of texts, 0 and a Boolean on a control that shows 0, source or property: Variable.
    [Test]
    procedure Variable_AssertEquals_OtherTypes()
    var
        Pg: TestPage "TP Cue Read Card";
        Shown: Text;
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Shown += 'Text_0=' + Read(Pg, 82) + '; ';
        Shown += 'Text_Stored=' + Read(Pg, 83) + '; ';
        Shown += 'Text_Number=' + Read(Pg, 84) + '; ';
        Shown += 'Text_Boolean=' + Read(Pg, 85) + '; ';
        Shown += 'Code_0=' + Read(Pg, 86) + '; ';
        Shown += 'Code_Stored=' + Read(Pg, 87) + '; ';
        Shown += 'Code_Number=' + Read(Pg, 88) + '; ';
        Shown += 'Code_Boolean=' + Read(Pg, 89) + '; ';
        Shown += 'Bool_0=' + Read(Pg, 90) + '; ';
        Shown += 'Bool_Stored=' + Read(Pg, 91) + '; ';
        Shown += 'Date_0=' + Read(Pg, 92) + '; ';
        Shown += 'Big_0=' + Read(Pg, 93) + '; ';
        Shown += 'Time_0=' + Read(Pg, 94) + '; ';
        Shown += 'DateTime_0=' + Read(Pg, 95) + '; ';
        Shown += 'Guid_0=' + Read(Pg, 96) + '; ';
        Shown += 'Dur_0=' + Read(Pg, 97) + '; ';
        Pg.Close();
        Assert.AreEqual(
            'Text_0=equal; ' +
            'Text_Stored=error TestAssertEquals: AssertEquals for Field: VariableText Expected = ''Alpha'', Actual = ''0''; ' +
            'Text_Number=equal; ' +
            'Text_Boolean=error TestAssertEquals: AssertEquals for Field: VariableText Expected = ''No'', Actual = ''0''; ' +
            'Code_0=equal; ' +
            'Code_Stored=error TestAssertEquals: AssertEquals for Field: VariableCode Expected = ''BETA'', Actual = ''0''; ' +
            'Code_Number=equal; ' +
            'Code_Boolean=error TestAssertEquals: AssertEquals for Field: VariableCode Expected = ''NO'', Actual = ''0''; ' +
            'Bool_0=equal; ' +
            'Bool_Stored=error TestAssertEquals: AssertEquals for Field: VariableBool Expected = ''Yes'', Actual = ''0''; ' +
            'Date_0=equal; ' +
            'Big_0=equal; ' +
            'Time_0=equal; ' +
            'DateTime_0=equal; ' +
            'Guid_0=equal; ' +
            'Dur_0=equal; ',
            Shown, 'Each read');
    end;

    // An Integer and an ordinal of 1000, source or property: Variable.
    [Test]
    procedure Variable_LongNumber()
    var
        Pg: TestPage "TP Cue Read Card";
        Shown: Text;
    begin
        Initialize();
        Store(1000);
        Pg.OpenView();
        Shown += 'Int_Value=' + Read(Pg, 98) + '; ';
        Shown += 'Int_AsInteger=' + Read(Pg, 99) + '; ';
        Shown += 'Int_Short=' + Read(Pg, 100) + '; ';
        Shown += 'Int_Text=' + Read(Pg, 101) + '; ';
        Shown += 'Int_Number=' + Read(Pg, 102) + '; ';
        Shown += 'Opt_Value=' + Read(Pg, 103) + '; ';
        Shown += 'Opt_AsInteger=' + Read(Pg, 104) + '; ';
        Shown += 'Opt_Short=' + Read(Pg, 105) + '; ';
        Shown += 'Opt_Text=' + Read(Pg, 106) + '; ';
        Shown += 'Opt_Number=' + Read(Pg, 107) + '; ';
        Shown += 'Enum_Value=' + Read(Pg, 108) + '; ';
        Shown += 'Enum_AsInteger=' + Read(Pg, 109) + '; ';
        Shown += 'Enum_Short=' + Read(Pg, 110) + '; ';
        Shown += 'Enum_Text=' + Read(Pg, 111) + '; ';
        Shown += 'Enum_Number=' + Read(Pg, 112) + '; ';
        Pg.Close();
        Assert.AreEqual(
            'Int_Value=999+; ' +
            'Int_AsInteger=1000; ' +
            'Int_Short=equal; ' +
            'Int_Text=error TestAssertEquals: AssertEquals for Field: VariableInt Expected = ''1000'', Actual = ''999+''; ' +
            'Int_Number=error TestAssertEquals: AssertEquals for Field: VariableInt Expected = ''1000'', Actual = ''999+''; ' +
            'Opt_Value=999+; ' +
            'Opt_AsInteger=1000; ' +
            'Opt_Short=equal; ' +
            'Opt_Text=error TestAssertEquals: AssertEquals for Field: VariableOpt Expected = ''1000'', Actual = ''999+''; ' +
            'Opt_Number=error TestAssertEquals: AssertEquals for Field: VariableOpt Expected = ''1000'', Actual = ''999+''; ' +
            'Enum_Value=999+; ' +
            'Enum_AsInteger=1000; ' +
            'Enum_Short=equal; ' +
            'Enum_Text=error TestAssertEquals: AssertEquals for Field: VariableEnum Expected = ''1000'', Actual = ''999+''; ' +
            'Enum_Number=error TestAssertEquals: AssertEquals for Field: VariableEnum Expected = ''1000'', Actual = ''999+''; ',
            Shown, 'Each read');
    end;

    // AsInteger of each type, source or property: Expression.
    [Test]
    procedure Expression_AsInteger()
    var
        Pg: TestPage "TP Cue Read Card";
        Shown: Text;
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Shown += 'Text=' + Read(Pg, 113) + '; ';
        Shown += 'Code=' + Read(Pg, 114) + '; ';
        Shown += 'Int=' + Read(Pg, 115) + '; ';
        Shown += 'Opt=' + Read(Pg, 116) + '; ';
        Shown += 'Enum=' + Read(Pg, 117) + '; ';
        Shown += 'Dec=' + Read(Pg, 118) + '; ';
        Shown += 'Bool=' + Read(Pg, 119) + '; ';
        Shown += 'Date=' + Read(Pg, 120) + '; ';
        Shown += 'Big=' + Read(Pg, 121) + '; ';
        Shown += 'Time=' + Read(Pg, 122) + '; ';
        Shown += 'DateTime=' + Read(Pg, 123) + '; ';
        Shown += 'Guid=' + Read(Pg, 124) + '; ';
        Shown += 'Dur=' + Read(Pg, 125) + '; ';
        Shown += 'Sum=' + Read(Pg, 126) + '; ';
        Pg.Close();
        Assert.AreEqual(
            'Text=0; ' +
            'Code=0; ' +
            'Int=1; ' +
            'Opt=1; ' +
            'Enum=1; ' +
            'Dec=2; ' +
            'Bool=0; ' +
            'Date=0; ' +
            'Big=0; ' +
            'Time=0; ' +
            'DateTime=0; ' +
            'Guid=0; ' +
            'Dur=0; ' +
            'Sum=1; ',
            Shown, 'Each read');
    end;

    // AsDecimal of each type, source or property: Expression.
    [Test]
    procedure Expression_AsDecimal()
    var
        Pg: TestPage "TP Cue Read Card";
        Shown: Text;
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Shown += 'Text=' + Read(Pg, 127) + '; ';
        Shown += 'Code=' + Read(Pg, 128) + '; ';
        Shown += 'Int=' + Read(Pg, 129) + '; ';
        Shown += 'Opt=' + Read(Pg, 130) + '; ';
        Shown += 'Enum=' + Read(Pg, 131) + '; ';
        Shown += 'Dec=' + Read(Pg, 132) + '; ';
        Shown += 'Bool=' + Read(Pg, 133) + '; ';
        Shown += 'Date=' + Read(Pg, 134) + '; ';
        Shown += 'Big=' + Read(Pg, 135) + '; ';
        Shown += 'Time=' + Read(Pg, 136) + '; ';
        Shown += 'DateTime=' + Read(Pg, 137) + '; ';
        Shown += 'Guid=' + Read(Pg, 138) + '; ';
        Shown += 'Dur=' + Read(Pg, 139) + '; ';
        Shown += 'Sum=' + Read(Pg, 140) + '; ';
        Pg.Close();
        Assert.AreEqual(
            'Text=0; ' +
            'Code=0; ' +
            'Int=1; ' +
            'Opt=1; ' +
            'Enum=1; ' +
            'Dec=1.5; ' +
            'Bool=0; ' +
            'Date=0; ' +
            'Big=0; ' +
            'Time=0; ' +
            'DateTime=0; ' +
            'Guid=0; ' +
            'Dur=0; ' +
            'Sum=1; ',
            Shown, 'Each read');
    end;

    // AsBoolean of each type, source or property: Expression.
    [Test]
    procedure Expression_AsBoolean()
    var
        Pg: TestPage "TP Cue Read Card";
        Shown: Text;
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Shown += 'Text=' + Read(Pg, 141) + '; ';
        Shown += 'Code=' + Read(Pg, 142) + '; ';
        Shown += 'Int=' + Read(Pg, 143) + '; ';
        Shown += 'Opt=' + Read(Pg, 144) + '; ';
        Shown += 'Enum=' + Read(Pg, 145) + '; ';
        Shown += 'Dec=' + Read(Pg, 146) + '; ';
        Shown += 'Bool=' + Read(Pg, 147) + '; ';
        Shown += 'Date=' + Read(Pg, 148) + '; ';
        Shown += 'Big=' + Read(Pg, 149) + '; ';
        Shown += 'Time=' + Read(Pg, 150) + '; ';
        Shown += 'DateTime=' + Read(Pg, 151) + '; ';
        Shown += 'Guid=' + Read(Pg, 152) + '; ';
        Shown += 'Dur=' + Read(Pg, 153) + '; ';
        Shown += 'Sum=' + Read(Pg, 154) + '; ';
        Pg.Close();
        Assert.AreEqual(
            'Text=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Code=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Int=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Opt=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Enum=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Dec=error Argument: Invalid Conversion. Source: Decimal, Destination: NavBoolean.; ' +
            'Bool=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Date=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Big=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Time=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'DateTime=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Guid=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Dur=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Sum=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ',
            Shown, 'Each read');
    end;

    // AsDate of each type, source or property: Expression.
    [Test]
    procedure Expression_AsDate()
    var
        Pg: TestPage "TP Cue Read Card";
        Shown: Text;
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Shown += 'Text=' + Read(Pg, 155) + '; ';
        Shown += 'Code=' + Read(Pg, 156) + '; ';
        Shown += 'Int=' + Read(Pg, 157) + '; ';
        Shown += 'Opt=' + Read(Pg, 158) + '; ';
        Shown += 'Enum=' + Read(Pg, 159) + '; ';
        Shown += 'Dec=' + Read(Pg, 160) + '; ';
        Shown += 'Bool=' + Read(Pg, 161) + '; ';
        Shown += 'Date=' + Read(Pg, 162) + '; ';
        Shown += 'Big=' + Read(Pg, 163) + '; ';
        Shown += 'Time=' + Read(Pg, 164) + '; ';
        Shown += 'DateTime=' + Read(Pg, 165) + '; ';
        Shown += 'Guid=' + Read(Pg, 166) + '; ';
        Shown += 'Dur=' + Read(Pg, 167) + '; ';
        Shown += 'Sum=' + Read(Pg, 168) + '; ';
        Pg.Close();
        Assert.AreEqual(
            'Text=; ' +
            'Code=; ' +
            'Int=0001-01-02; ' +
            'Opt=0001-01-02; ' +
            'Enum=0001-01-02; ' +
            'Dec=error Argument: Invalid Conversion. Source: Decimal, Destination: NavDate.; ' +
            'Bool=; ' +
            'Date=; ' +
            'Big=; ' +
            'Time=; ' +
            'DateTime=; ' +
            'Guid=; ' +
            'Dur=; ' +
            'Sum=0001-01-02; ',
            Shown, 'Each read');
    end;

    // AsTime of each type, source or property: Expression.
    [Test]
    procedure Expression_AsTime()
    var
        Pg: TestPage "TP Cue Read Card";
        Shown: Text;
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Shown += 'Text=' + Read(Pg, 169) + '; ';
        Shown += 'Code=' + Read(Pg, 170) + '; ';
        Shown += 'Int=' + Read(Pg, 171) + '; ';
        Shown += 'Opt=' + Read(Pg, 172) + '; ';
        Shown += 'Enum=' + Read(Pg, 173) + '; ';
        Shown += 'Dec=' + Read(Pg, 174) + '; ';
        Shown += 'Bool=' + Read(Pg, 175) + '; ';
        Shown += 'Date=' + Read(Pg, 176) + '; ';
        Shown += 'Big=' + Read(Pg, 177) + '; ';
        Shown += 'Time=' + Read(Pg, 178) + '; ';
        Shown += 'DateTime=' + Read(Pg, 179) + '; ';
        Shown += 'Guid=' + Read(Pg, 180) + '; ';
        Shown += 'Dur=' + Read(Pg, 181) + '; ';
        Shown += 'Sum=' + Read(Pg, 182) + '; ';
        Pg.Close();
        Assert.AreEqual(
            'Text=; ' +
            'Code=; ' +
            'Int=00:00:00; ' +
            'Opt=00:00:00; ' +
            'Enum=00:00:00; ' +
            'Dec=00:00:00.001; ' +
            'Bool=; ' +
            'Date=; ' +
            'Big=; ' +
            'Time=; ' +
            'DateTime=; ' +
            'Guid=; ' +
            'Dur=; ' +
            'Sum=00:00:00; ',
            Shown, 'Each read');
    end;

    // AssertEquals of texts and of a number on a control that shows a number, source or property: Expression.
    [Test]
    procedure Expression_AssertEquals_Numbers()
    var
        Pg: TestPage "TP Cue Read Card";
        Shown: Text;
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Shown += 'Int_0=' + Read(Pg, 183) + '; ';
        Shown += 'Int_1=' + Read(Pg, 184) + '; ';
        Shown += 'Int_Number=' + Read(Pg, 185) + '; ';
        Shown += 'Int_Empty=' + Read(Pg, 186) + '; ';
        Shown += 'Opt_0=' + Read(Pg, 187) + '; ';
        Shown += 'Opt_1=' + Read(Pg, 188) + '; ';
        Shown += 'Opt_Number=' + Read(Pg, 189) + '; ';
        Shown += 'Opt_Empty=' + Read(Pg, 190) + '; ';
        Shown += 'Opt_Stored=' + Read(Pg, 191) + '; ';
        Shown += 'Enum_0=' + Read(Pg, 192) + '; ';
        Shown += 'Enum_1=' + Read(Pg, 193) + '; ';
        Shown += 'Enum_Number=' + Read(Pg, 194) + '; ';
        Shown += 'Enum_Empty=' + Read(Pg, 195) + '; ';
        Shown += 'Enum_Stored=' + Read(Pg, 196) + '; ';
        Shown += 'Dec_0=' + Read(Pg, 197) + '; ';
        Shown += 'Dec_Number=' + Read(Pg, 198) + '; ';
        Shown += 'Sum_0=' + Read(Pg, 199) + '; ';
        Shown += 'Sum_1=' + Read(Pg, 200) + '; ';
        Shown += 'Sum_Number=' + Read(Pg, 201) + '; ';
        Shown += 'Sum_Empty=' + Read(Pg, 202) + '; ';
        Pg.Close();
        Assert.AreEqual(
            'Int_0=error TestAssertEquals: AssertEquals for Field: ExpressionInt Expected = ''0'', Actual = ''1''; ' +
            'Int_1=equal; ' +
            'Int_Number=equal; ' +
            'Int_Empty=error TestAssertEquals: AssertEquals for Field: ExpressionInt Expected = '''', Actual = ''1''; ' +
            'Opt_0=error TestAssertEquals: AssertEquals for Field: ExpressionOpt Expected = ''0'', Actual = ''1''; ' +
            'Opt_1=equal; ' +
            'Opt_Number=equal; ' +
            'Opt_Empty=error TestAssertEquals: AssertEquals for Field: ExpressionOpt Expected = '''', Actual = ''1''; ' +
            'Opt_Stored=error TestAssertEquals: AssertEquals for Field: ExpressionOpt Expected = ''One'', Actual = ''1''; ' +
            'Enum_0=error TestAssertEquals: AssertEquals for Field: ExpressionEnum Expected = ''0'', Actual = ''1''; ' +
            'Enum_1=equal; ' +
            'Enum_Number=equal; ' +
            'Enum_Empty=error TestAssertEquals: AssertEquals for Field: ExpressionEnum Expected = '''', Actual = ''1''; ' +
            'Enum_Stored=error TestAssertEquals: AssertEquals for Field: ExpressionEnum Expected = ''One'', Actual = ''1''; ' +
            'Dec_0=error TestAssertEquals: AssertEquals for Field: ExpressionDec Expected = ''0'', Actual = ''1.50''; ' +
            'Dec_Number=equal; ' +
            'Sum_0=error TestAssertEquals: AssertEquals for Field: ExpressionSum Expected = ''0'', Actual = ''1''; ' +
            'Sum_1=equal; ' +
            'Sum_Number=equal; ' +
            'Sum_Empty=error TestAssertEquals: AssertEquals for Field: ExpressionSum Expected = '''', Actual = ''1''; ',
            Shown, 'Each read');
    end;

    // AssertEquals of texts, 0 and a Boolean on a control that shows 0, source or property: Expression.
    [Test]
    procedure Expression_AssertEquals_OtherTypes()
    var
        Pg: TestPage "TP Cue Read Card";
        Shown: Text;
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Shown += 'Text_0=' + Read(Pg, 203) + '; ';
        Shown += 'Text_Stored=' + Read(Pg, 204) + '; ';
        Shown += 'Text_Number=' + Read(Pg, 205) + '; ';
        Shown += 'Text_Boolean=' + Read(Pg, 206) + '; ';
        Shown += 'Code_0=' + Read(Pg, 207) + '; ';
        Shown += 'Code_Stored=' + Read(Pg, 208) + '; ';
        Shown += 'Code_Number=' + Read(Pg, 209) + '; ';
        Shown += 'Code_Boolean=' + Read(Pg, 210) + '; ';
        Shown += 'Bool_0=' + Read(Pg, 211) + '; ';
        Shown += 'Bool_Stored=' + Read(Pg, 212) + '; ';
        Shown += 'Date_0=' + Read(Pg, 213) + '; ';
        Shown += 'Big_0=' + Read(Pg, 214) + '; ';
        Shown += 'Time_0=' + Read(Pg, 215) + '; ';
        Shown += 'DateTime_0=' + Read(Pg, 216) + '; ';
        Shown += 'Guid_0=' + Read(Pg, 217) + '; ';
        Shown += 'Dur_0=' + Read(Pg, 218) + '; ';
        Pg.Close();
        Assert.AreEqual(
            'Text_0=equal; ' +
            'Text_Stored=error TestAssertEquals: AssertEquals for Field: ExpressionText Expected = ''Alpha'', Actual = ''0''; ' +
            'Text_Number=equal; ' +
            'Text_Boolean=error TestAssertEquals: AssertEquals for Field: ExpressionText Expected = ''No'', Actual = ''0''; ' +
            'Code_0=equal; ' +
            'Code_Stored=error TestAssertEquals: AssertEquals for Field: ExpressionCode Expected = ''BETA'', Actual = ''0''; ' +
            'Code_Number=equal; ' +
            'Code_Boolean=error TestAssertEquals: AssertEquals for Field: ExpressionCode Expected = ''NO'', Actual = ''0''; ' +
            'Bool_0=equal; ' +
            'Bool_Stored=error TestAssertEquals: AssertEquals for Field: ExpressionBool Expected = ''Yes'', Actual = ''0''; ' +
            'Date_0=equal; ' +
            'Big_0=equal; ' +
            'Time_0=equal; ' +
            'DateTime_0=equal; ' +
            'Guid_0=equal; ' +
            'Dur_0=equal; ',
            Shown, 'Each read');
    end;

    // An Integer and an ordinal of 1000, source or property: Expression.
    [Test]
    procedure Expression_LongNumber()
    var
        Pg: TestPage "TP Cue Read Card";
        Shown: Text;
    begin
        Initialize();
        Store(1000);
        Pg.OpenView();
        Shown += 'Int_Value=' + Read(Pg, 219) + '; ';
        Shown += 'Int_AsInteger=' + Read(Pg, 220) + '; ';
        Shown += 'Int_Short=' + Read(Pg, 221) + '; ';
        Shown += 'Int_Text=' + Read(Pg, 222) + '; ';
        Shown += 'Int_Number=' + Read(Pg, 223) + '; ';
        Shown += 'Opt_Value=' + Read(Pg, 224) + '; ';
        Shown += 'Opt_AsInteger=' + Read(Pg, 225) + '; ';
        Shown += 'Opt_Short=' + Read(Pg, 226) + '; ';
        Shown += 'Opt_Text=' + Read(Pg, 227) + '; ';
        Shown += 'Opt_Number=' + Read(Pg, 228) + '; ';
        Shown += 'Enum_Value=' + Read(Pg, 229) + '; ';
        Shown += 'Enum_AsInteger=' + Read(Pg, 230) + '; ';
        Shown += 'Enum_Short=' + Read(Pg, 231) + '; ';
        Shown += 'Enum_Text=' + Read(Pg, 232) + '; ';
        Shown += 'Enum_Number=' + Read(Pg, 233) + '; ';
        Shown += 'Sum_Value=' + Read(Pg, 234) + '; ';
        Shown += 'Sum_AsInteger=' + Read(Pg, 235) + '; ';
        Shown += 'Sum_Short=' + Read(Pg, 236) + '; ';
        Shown += 'Sum_Text=' + Read(Pg, 237) + '; ';
        Shown += 'Sum_Number=' + Read(Pg, 238) + '; ';
        Pg.Close();
        Assert.AreEqual(
            'Int_Value=999+; ' +
            'Int_AsInteger=1000; ' +
            'Int_Short=equal; ' +
            'Int_Text=error TestAssertEquals: AssertEquals for Field: ExpressionInt Expected = ''1000'', Actual = ''999+''; ' +
            'Int_Number=error TestAssertEquals: AssertEquals for Field: ExpressionInt Expected = ''1000'', Actual = ''999+''; ' +
            'Opt_Value=999+; ' +
            'Opt_AsInteger=1000; ' +
            'Opt_Short=equal; ' +
            'Opt_Text=error TestAssertEquals: AssertEquals for Field: ExpressionOpt Expected = ''1000'', Actual = ''999+''; ' +
            'Opt_Number=error TestAssertEquals: AssertEquals for Field: ExpressionOpt Expected = ''1000'', Actual = ''999+''; ' +
            'Enum_Value=999+; ' +
            'Enum_AsInteger=1000; ' +
            'Enum_Short=equal; ' +
            'Enum_Text=error TestAssertEquals: AssertEquals for Field: ExpressionEnum Expected = ''1000'', Actual = ''999+''; ' +
            'Enum_Number=error TestAssertEquals: AssertEquals for Field: ExpressionEnum Expected = ''1000'', Actual = ''999+''; ' +
            'Sum_Value=999+; ' +
            'Sum_AsInteger=1000; ' +
            'Sum_Short=equal; ' +
            'Sum_Text=error TestAssertEquals: AssertEquals for Field: ExpressionSum Expected = ''1000'', Actual = ''999+''; ' +
            'Sum_Number=error TestAssertEquals: AssertEquals for Field: ExpressionSum Expected = ''1000'', Actual = ''999+''; ',
            Shown, 'Each read');
    end;

    // AsInteger of each type, source or property: FlowField.
    [Test]
    procedure FlowField_AsInteger()
    var
        Pg: TestPage "TP Cue Read Card";
        Shown: Text;
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Shown += 'Text=' + Read(Pg, 239) + '; ';
        Shown += 'Code=' + Read(Pg, 240) + '; ';
        Shown += 'Int=' + Read(Pg, 241) + '; ';
        Shown += 'Opt=' + Read(Pg, 242) + '; ';
        Shown += 'Enum=' + Read(Pg, 243) + '; ';
        Shown += 'Dec=' + Read(Pg, 244) + '; ';
        Shown += 'Bool=' + Read(Pg, 245) + '; ';
        Shown += 'Date=' + Read(Pg, 246) + '; ';
        Shown += 'Big=' + Read(Pg, 247) + '; ';
        Shown += 'Time=' + Read(Pg, 248) + '; ';
        Shown += 'DateTime=' + Read(Pg, 249) + '; ';
        Shown += 'Guid=' + Read(Pg, 250) + '; ';
        Shown += 'Dur=' + Read(Pg, 251) + '; ';
        Pg.Close();
        Assert.AreEqual(
            'Text=0; ' +
            'Code=0; ' +
            'Int=1; ' +
            'Opt=1; ' +
            'Enum=1; ' +
            'Dec=2; ' +
            'Bool=0; ' +
            'Date=0; ' +
            'Big=0; ' +
            'Time=0; ' +
            'DateTime=0; ' +
            'Guid=0; ' +
            'Dur=0; ',
            Shown, 'Each read');
    end;

    // AsDecimal of each type, source or property: FlowField.
    [Test]
    procedure FlowField_AsDecimal()
    var
        Pg: TestPage "TP Cue Read Card";
        Shown: Text;
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Shown += 'Text=' + Read(Pg, 252) + '; ';
        Shown += 'Code=' + Read(Pg, 253) + '; ';
        Shown += 'Int=' + Read(Pg, 254) + '; ';
        Shown += 'Opt=' + Read(Pg, 255) + '; ';
        Shown += 'Enum=' + Read(Pg, 256) + '; ';
        Shown += 'Dec=' + Read(Pg, 257) + '; ';
        Shown += 'Bool=' + Read(Pg, 258) + '; ';
        Shown += 'Date=' + Read(Pg, 259) + '; ';
        Shown += 'Big=' + Read(Pg, 260) + '; ';
        Shown += 'Time=' + Read(Pg, 261) + '; ';
        Shown += 'DateTime=' + Read(Pg, 262) + '; ';
        Shown += 'Guid=' + Read(Pg, 263) + '; ';
        Shown += 'Dur=' + Read(Pg, 264) + '; ';
        Pg.Close();
        Assert.AreEqual(
            'Text=0; ' +
            'Code=0; ' +
            'Int=1; ' +
            'Opt=1; ' +
            'Enum=1; ' +
            'Dec=1.5; ' +
            'Bool=0; ' +
            'Date=0; ' +
            'Big=0; ' +
            'Time=0; ' +
            'DateTime=0; ' +
            'Guid=0; ' +
            'Dur=0; ',
            Shown, 'Each read');
    end;

    // AsBoolean of each type, source or property: FlowField.
    [Test]
    procedure FlowField_AsBoolean()
    var
        Pg: TestPage "TP Cue Read Card";
        Shown: Text;
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Shown += 'Text=' + Read(Pg, 265) + '; ';
        Shown += 'Code=' + Read(Pg, 266) + '; ';
        Shown += 'Int=' + Read(Pg, 267) + '; ';
        Shown += 'Opt=' + Read(Pg, 268) + '; ';
        Shown += 'Enum=' + Read(Pg, 269) + '; ';
        Shown += 'Dec=' + Read(Pg, 270) + '; ';
        Shown += 'Bool=' + Read(Pg, 271) + '; ';
        Shown += 'Date=' + Read(Pg, 272) + '; ';
        Shown += 'Big=' + Read(Pg, 273) + '; ';
        Shown += 'Time=' + Read(Pg, 274) + '; ';
        Shown += 'DateTime=' + Read(Pg, 275) + '; ';
        Shown += 'Guid=' + Read(Pg, 276) + '; ';
        Shown += 'Dur=' + Read(Pg, 277) + '; ';
        Pg.Close();
        Assert.AreEqual(
            'Text=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Code=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Int=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Opt=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Enum=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Dec=error Argument: Invalid Conversion. Source: Decimal, Destination: NavBoolean.; ' +
            'Bool=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Date=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Big=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Time=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'DateTime=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Guid=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Dur=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ',
            Shown, 'Each read');
    end;

    // AsDate of each type, source or property: FlowField.
    [Test]
    procedure FlowField_AsDate()
    var
        Pg: TestPage "TP Cue Read Card";
        Shown: Text;
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Shown += 'Text=' + Read(Pg, 278) + '; ';
        Shown += 'Code=' + Read(Pg, 279) + '; ';
        Shown += 'Int=' + Read(Pg, 280) + '; ';
        Shown += 'Opt=' + Read(Pg, 281) + '; ';
        Shown += 'Enum=' + Read(Pg, 282) + '; ';
        Shown += 'Dec=' + Read(Pg, 283) + '; ';
        Shown += 'Bool=' + Read(Pg, 284) + '; ';
        Shown += 'Date=' + Read(Pg, 285) + '; ';
        Shown += 'Big=' + Read(Pg, 286) + '; ';
        Shown += 'Time=' + Read(Pg, 287) + '; ';
        Shown += 'DateTime=' + Read(Pg, 288) + '; ';
        Shown += 'Guid=' + Read(Pg, 289) + '; ';
        Shown += 'Dur=' + Read(Pg, 290) + '; ';
        Pg.Close();
        Assert.AreEqual(
            'Text=; ' +
            'Code=; ' +
            'Int=0001-01-02; ' +
            'Opt=0001-01-02; ' +
            'Enum=0001-01-02; ' +
            'Dec=error Argument: Invalid Conversion. Source: Decimal, Destination: NavDate.; ' +
            'Bool=; ' +
            'Date=; ' +
            'Big=; ' +
            'Time=; ' +
            'DateTime=; ' +
            'Guid=; ' +
            'Dur=; ',
            Shown, 'Each read');
    end;

    // AsTime of each type, source or property: FlowField.
    [Test]
    procedure FlowField_AsTime()
    var
        Pg: TestPage "TP Cue Read Card";
        Shown: Text;
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Shown += 'Text=' + Read(Pg, 291) + '; ';
        Shown += 'Code=' + Read(Pg, 292) + '; ';
        Shown += 'Int=' + Read(Pg, 293) + '; ';
        Shown += 'Opt=' + Read(Pg, 294) + '; ';
        Shown += 'Enum=' + Read(Pg, 295) + '; ';
        Shown += 'Dec=' + Read(Pg, 296) + '; ';
        Shown += 'Bool=' + Read(Pg, 297) + '; ';
        Shown += 'Date=' + Read(Pg, 298) + '; ';
        Shown += 'Big=' + Read(Pg, 299) + '; ';
        Shown += 'Time=' + Read(Pg, 300) + '; ';
        Shown += 'DateTime=' + Read(Pg, 301) + '; ';
        Shown += 'Guid=' + Read(Pg, 302) + '; ';
        Shown += 'Dur=' + Read(Pg, 303) + '; ';
        Pg.Close();
        Assert.AreEqual(
            'Text=; ' +
            'Code=; ' +
            'Int=00:00:00; ' +
            'Opt=00:00:00; ' +
            'Enum=00:00:00; ' +
            'Dec=00:00:00.001; ' +
            'Bool=; ' +
            'Date=; ' +
            'Big=; ' +
            'Time=; ' +
            'DateTime=; ' +
            'Guid=; ' +
            'Dur=; ',
            Shown, 'Each read');
    end;

    // AssertEquals of texts and of a number on a control that shows a number, source or property: FlowField.
    [Test]
    procedure FlowField_AssertEquals_Numbers()
    var
        Pg: TestPage "TP Cue Read Card";
        Shown: Text;
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Shown += 'Int_0=' + Read(Pg, 304) + '; ';
        Shown += 'Int_1=' + Read(Pg, 305) + '; ';
        Shown += 'Int_Number=' + Read(Pg, 306) + '; ';
        Shown += 'Int_Empty=' + Read(Pg, 307) + '; ';
        Shown += 'Opt_0=' + Read(Pg, 308) + '; ';
        Shown += 'Opt_1=' + Read(Pg, 309) + '; ';
        Shown += 'Opt_Number=' + Read(Pg, 310) + '; ';
        Shown += 'Opt_Empty=' + Read(Pg, 311) + '; ';
        Shown += 'Opt_Stored=' + Read(Pg, 312) + '; ';
        Shown += 'Enum_0=' + Read(Pg, 313) + '; ';
        Shown += 'Enum_1=' + Read(Pg, 314) + '; ';
        Shown += 'Enum_Number=' + Read(Pg, 315) + '; ';
        Shown += 'Enum_Empty=' + Read(Pg, 316) + '; ';
        Shown += 'Enum_Stored=' + Read(Pg, 317) + '; ';
        Shown += 'Dec_0=' + Read(Pg, 318) + '; ';
        Shown += 'Dec_Number=' + Read(Pg, 319) + '; ';
        Pg.Close();
        Assert.AreEqual(
            'Int_0=error TestAssertEquals: AssertEquals for Field: FlowFieldInt Expected = ''0'', Actual = ''1''; ' +
            'Int_1=equal; ' +
            'Int_Number=equal; ' +
            'Int_Empty=error TestAssertEquals: AssertEquals for Field: FlowFieldInt Expected = '''', Actual = ''1''; ' +
            'Opt_0=error TestAssertEquals: AssertEquals for Field: FlowFieldOpt Expected = ''0'', Actual = ''1''; ' +
            'Opt_1=equal; ' +
            'Opt_Number=equal; ' +
            'Opt_Empty=error TestAssertEquals: AssertEquals for Field: FlowFieldOpt Expected = '''', Actual = ''1''; ' +
            'Opt_Stored=error TestAssertEquals: AssertEquals for Field: FlowFieldOpt Expected = ''One'', Actual = ''1''; ' +
            'Enum_0=error TestAssertEquals: AssertEquals for Field: FlowFieldEnum Expected = ''0'', Actual = ''1''; ' +
            'Enum_1=equal; ' +
            'Enum_Number=equal; ' +
            'Enum_Empty=error TestAssertEquals: AssertEquals for Field: FlowFieldEnum Expected = '''', Actual = ''1''; ' +
            'Enum_Stored=error TestAssertEquals: AssertEquals for Field: FlowFieldEnum Expected = ''One'', Actual = ''1''; ' +
            'Dec_0=error TestAssertEquals: AssertEquals for Field: FlowFieldDec Expected = ''0'', Actual = ''1.50''; ' +
            'Dec_Number=equal; ',
            Shown, 'Each read');
    end;

    // AssertEquals of texts, 0 and a Boolean on a control that shows 0, source or property: FlowField.
    [Test]
    procedure FlowField_AssertEquals_OtherTypes()
    var
        Pg: TestPage "TP Cue Read Card";
        Shown: Text;
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Shown += 'Text_0=' + Read(Pg, 320) + '; ';
        Shown += 'Text_Stored=' + Read(Pg, 321) + '; ';
        Shown += 'Text_Number=' + Read(Pg, 322) + '; ';
        Shown += 'Text_Boolean=' + Read(Pg, 323) + '; ';
        Shown += 'Code_0=' + Read(Pg, 324) + '; ';
        Shown += 'Code_Stored=' + Read(Pg, 325) + '; ';
        Shown += 'Code_Number=' + Read(Pg, 326) + '; ';
        Shown += 'Code_Boolean=' + Read(Pg, 327) + '; ';
        Shown += 'Bool_0=' + Read(Pg, 328) + '; ';
        Shown += 'Bool_Stored=' + Read(Pg, 329) + '; ';
        Shown += 'Date_0=' + Read(Pg, 330) + '; ';
        Shown += 'Big_0=' + Read(Pg, 331) + '; ';
        Shown += 'Time_0=' + Read(Pg, 332) + '; ';
        Shown += 'DateTime_0=' + Read(Pg, 333) + '; ';
        Shown += 'Guid_0=' + Read(Pg, 334) + '; ';
        Shown += 'Dur_0=' + Read(Pg, 335) + '; ';
        Pg.Close();
        Assert.AreEqual(
            'Text_0=equal; ' +
            'Text_Stored=error TestAssertEquals: AssertEquals for Field: FlowFieldText Expected = ''Alpha'', Actual = ''0''; ' +
            'Text_Number=equal; ' +
            'Text_Boolean=error TestAssertEquals: AssertEquals for Field: FlowFieldText Expected = ''No'', Actual = ''0''; ' +
            'Code_0=equal; ' +
            'Code_Stored=error TestAssertEquals: AssertEquals for Field: FlowFieldCode Expected = ''BETA'', Actual = ''0''; ' +
            'Code_Number=equal; ' +
            'Code_Boolean=error TestAssertEquals: AssertEquals for Field: FlowFieldCode Expected = ''NO'', Actual = ''0''; ' +
            'Bool_0=equal; ' +
            'Bool_Stored=error TestAssertEquals: AssertEquals for Field: FlowFieldBool Expected = ''Yes'', Actual = ''0''; ' +
            'Date_0=equal; ' +
            'Big_0=equal; ' +
            'Time_0=equal; ' +
            'DateTime_0=equal; ' +
            'Guid_0=equal; ' +
            'Dur_0=equal; ',
            Shown, 'Each read');
    end;

    // An Integer and an ordinal of 1000, source or property: FlowField.
    [Test]
    procedure FlowField_LongNumber()
    var
        Pg: TestPage "TP Cue Read Card";
        Shown: Text;
    begin
        Initialize();
        Store(1000);
        Pg.OpenView();
        Shown += 'Int_Value=' + Read(Pg, 336) + '; ';
        Shown += 'Int_AsInteger=' + Read(Pg, 337) + '; ';
        Shown += 'Int_Short=' + Read(Pg, 338) + '; ';
        Shown += 'Int_Text=' + Read(Pg, 339) + '; ';
        Shown += 'Int_Number=' + Read(Pg, 340) + '; ';
        Shown += 'Opt_Value=' + Read(Pg, 341) + '; ';
        Shown += 'Opt_AsInteger=' + Read(Pg, 342) + '; ';
        Shown += 'Opt_Short=' + Read(Pg, 343) + '; ';
        Shown += 'Opt_Text=' + Read(Pg, 344) + '; ';
        Shown += 'Opt_Number=' + Read(Pg, 345) + '; ';
        Shown += 'Enum_Value=' + Read(Pg, 346) + '; ';
        Shown += 'Enum_AsInteger=' + Read(Pg, 347) + '; ';
        Shown += 'Enum_Short=' + Read(Pg, 348) + '; ';
        Shown += 'Enum_Text=' + Read(Pg, 349) + '; ';
        Shown += 'Enum_Number=' + Read(Pg, 350) + '; ';
        Pg.Close();
        Assert.AreEqual(
            'Int_Value=999+; ' +
            'Int_AsInteger=1000; ' +
            'Int_Short=equal; ' +
            'Int_Text=error TestAssertEquals: AssertEquals for Field: FlowFieldInt Expected = ''1000'', Actual = ''999+''; ' +
            'Int_Number=error TestAssertEquals: AssertEquals for Field: FlowFieldInt Expected = ''1000'', Actual = ''999+''; ' +
            'Opt_Value=999+; ' +
            'Opt_AsInteger=1000; ' +
            'Opt_Short=equal; ' +
            'Opt_Text=error TestAssertEquals: AssertEquals for Field: FlowFieldOpt Expected = ''1000'', Actual = ''999+''; ' +
            'Opt_Number=error TestAssertEquals: AssertEquals for Field: FlowFieldOpt Expected = ''1000'', Actual = ''999+''; ' +
            'Enum_Value=999+; ' +
            'Enum_AsInteger=1000; ' +
            'Enum_Short=equal; ' +
            'Enum_Text=error TestAssertEquals: AssertEquals for Field: FlowFieldEnum Expected = ''1000'', Actual = ''999+''; ' +
            'Enum_Number=error TestAssertEquals: AssertEquals for Field: FlowFieldEnum Expected = ''1000'', Actual = ''999+''; ',
            Shown, 'Each read');
    end;

    // AsInteger of each type, source or property: HideValue.
    [Test]
    procedure HideValue_AsInteger()
    var
        Pg: TestPage "TP Cue Read Card";
        Shown: Text;
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Shown += 'Text=' + Read(Pg, 351) + '; ';
        Shown += 'Code=' + Read(Pg, 352) + '; ';
        Shown += 'Int=' + Read(Pg, 353) + '; ';
        Shown += 'Opt=' + Read(Pg, 354) + '; ';
        Shown += 'Enum=' + Read(Pg, 355) + '; ';
        Shown += 'Dec=' + Read(Pg, 356) + '; ';
        Shown += 'Bool=' + Read(Pg, 357) + '; ';
        Shown += 'Date=' + Read(Pg, 358) + '; ';
        Shown += 'Big=' + Read(Pg, 359) + '; ';
        Shown += 'Time=' + Read(Pg, 360) + '; ';
        Shown += 'DateTime=' + Read(Pg, 361) + '; ';
        Shown += 'Guid=' + Read(Pg, 362) + '; ';
        Shown += 'Dur=' + Read(Pg, 363) + '; ';
        Pg.Close();
        Assert.AreEqual(
            'Text=0; ' +
            'Code=0; ' +
            'Int=1; ' +
            'Opt=1; ' +
            'Enum=1; ' +
            'Dec=2; ' +
            'Bool=0; ' +
            'Date=0; ' +
            'Big=0; ' +
            'Time=0; ' +
            'DateTime=0; ' +
            'Guid=0; ' +
            'Dur=0; ',
            Shown, 'Each read');
    end;

    // AsDecimal of each type, source or property: HideValue.
    [Test]
    procedure HideValue_AsDecimal()
    var
        Pg: TestPage "TP Cue Read Card";
        Shown: Text;
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Shown += 'Text=' + Read(Pg, 364) + '; ';
        Shown += 'Code=' + Read(Pg, 365) + '; ';
        Shown += 'Int=' + Read(Pg, 366) + '; ';
        Shown += 'Opt=' + Read(Pg, 367) + '; ';
        Shown += 'Enum=' + Read(Pg, 368) + '; ';
        Shown += 'Dec=' + Read(Pg, 369) + '; ';
        Shown += 'Bool=' + Read(Pg, 370) + '; ';
        Shown += 'Date=' + Read(Pg, 371) + '; ';
        Shown += 'Big=' + Read(Pg, 372) + '; ';
        Shown += 'Time=' + Read(Pg, 373) + '; ';
        Shown += 'DateTime=' + Read(Pg, 374) + '; ';
        Shown += 'Guid=' + Read(Pg, 375) + '; ';
        Shown += 'Dur=' + Read(Pg, 376) + '; ';
        Pg.Close();
        Assert.AreEqual(
            'Text=0; ' +
            'Code=0; ' +
            'Int=1; ' +
            'Opt=1; ' +
            'Enum=1; ' +
            'Dec=1.5; ' +
            'Bool=0; ' +
            'Date=0; ' +
            'Big=0; ' +
            'Time=0; ' +
            'DateTime=0; ' +
            'Guid=0; ' +
            'Dur=0; ',
            Shown, 'Each read');
    end;

    // AsBoolean of each type, source or property: HideValue.
    [Test]
    procedure HideValue_AsBoolean()
    var
        Pg: TestPage "TP Cue Read Card";
        Shown: Text;
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Shown += 'Text=' + Read(Pg, 377) + '; ';
        Shown += 'Code=' + Read(Pg, 378) + '; ';
        Shown += 'Int=' + Read(Pg, 379) + '; ';
        Shown += 'Opt=' + Read(Pg, 380) + '; ';
        Shown += 'Enum=' + Read(Pg, 381) + '; ';
        Shown += 'Dec=' + Read(Pg, 382) + '; ';
        Shown += 'Bool=' + Read(Pg, 383) + '; ';
        Shown += 'Date=' + Read(Pg, 384) + '; ';
        Shown += 'Big=' + Read(Pg, 385) + '; ';
        Shown += 'Time=' + Read(Pg, 386) + '; ';
        Shown += 'DateTime=' + Read(Pg, 387) + '; ';
        Shown += 'Guid=' + Read(Pg, 388) + '; ';
        Shown += 'Dur=' + Read(Pg, 389) + '; ';
        Pg.Close();
        Assert.AreEqual(
            'Text=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Code=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Int=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Opt=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Enum=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Dec=error Argument: Invalid Conversion. Source: Decimal, Destination: NavBoolean.; ' +
            'Bool=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Date=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Big=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Time=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'DateTime=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Guid=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Dur=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ',
            Shown, 'Each read');
    end;

    // AsDate of each type, source or property: HideValue.
    [Test]
    procedure HideValue_AsDate()
    var
        Pg: TestPage "TP Cue Read Card";
        Shown: Text;
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Shown += 'Text=' + Read(Pg, 390) + '; ';
        Shown += 'Code=' + Read(Pg, 391) + '; ';
        Shown += 'Int=' + Read(Pg, 392) + '; ';
        Shown += 'Opt=' + Read(Pg, 393) + '; ';
        Shown += 'Enum=' + Read(Pg, 394) + '; ';
        Shown += 'Dec=' + Read(Pg, 395) + '; ';
        Shown += 'Bool=' + Read(Pg, 396) + '; ';
        Shown += 'Date=' + Read(Pg, 397) + '; ';
        Shown += 'Big=' + Read(Pg, 398) + '; ';
        Shown += 'Time=' + Read(Pg, 399) + '; ';
        Shown += 'DateTime=' + Read(Pg, 400) + '; ';
        Shown += 'Guid=' + Read(Pg, 401) + '; ';
        Shown += 'Dur=' + Read(Pg, 402) + '; ';
        Pg.Close();
        Assert.AreEqual(
            'Text=; ' +
            'Code=; ' +
            'Int=0001-01-02; ' +
            'Opt=0001-01-02; ' +
            'Enum=0001-01-02; ' +
            'Dec=error Argument: Invalid Conversion. Source: Decimal, Destination: NavDate.; ' +
            'Bool=; ' +
            'Date=; ' +
            'Big=; ' +
            'Time=; ' +
            'DateTime=; ' +
            'Guid=; ' +
            'Dur=; ',
            Shown, 'Each read');
    end;

    // AsTime of each type, source or property: HideValue.
    [Test]
    procedure HideValue_AsTime()
    var
        Pg: TestPage "TP Cue Read Card";
        Shown: Text;
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Shown += 'Text=' + Read(Pg, 403) + '; ';
        Shown += 'Code=' + Read(Pg, 404) + '; ';
        Shown += 'Int=' + Read(Pg, 405) + '; ';
        Shown += 'Opt=' + Read(Pg, 406) + '; ';
        Shown += 'Enum=' + Read(Pg, 407) + '; ';
        Shown += 'Dec=' + Read(Pg, 408) + '; ';
        Shown += 'Bool=' + Read(Pg, 409) + '; ';
        Shown += 'Date=' + Read(Pg, 410) + '; ';
        Shown += 'Big=' + Read(Pg, 411) + '; ';
        Shown += 'Time=' + Read(Pg, 412) + '; ';
        Shown += 'DateTime=' + Read(Pg, 413) + '; ';
        Shown += 'Guid=' + Read(Pg, 414) + '; ';
        Shown += 'Dur=' + Read(Pg, 415) + '; ';
        Pg.Close();
        Assert.AreEqual(
            'Text=; ' +
            'Code=; ' +
            'Int=00:00:00; ' +
            'Opt=00:00:00; ' +
            'Enum=00:00:00; ' +
            'Dec=00:00:00.001; ' +
            'Bool=; ' +
            'Date=; ' +
            'Big=; ' +
            'Time=; ' +
            'DateTime=; ' +
            'Guid=; ' +
            'Dur=; ',
            Shown, 'Each read');
    end;

    // AssertEquals of texts and of a number on a control that shows a number, source or property: HideValue.
    [Test]
    procedure HideValue_AssertEquals_Numbers()
    var
        Pg: TestPage "TP Cue Read Card";
        Shown: Text;
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Shown += 'Int_0=' + Read(Pg, 416) + '; ';
        Shown += 'Int_1=' + Read(Pg, 417) + '; ';
        Shown += 'Int_Number=' + Read(Pg, 418) + '; ';
        Shown += 'Int_Empty=' + Read(Pg, 419) + '; ';
        Shown += 'Opt_0=' + Read(Pg, 420) + '; ';
        Shown += 'Opt_1=' + Read(Pg, 421) + '; ';
        Shown += 'Opt_Number=' + Read(Pg, 422) + '; ';
        Shown += 'Opt_Empty=' + Read(Pg, 423) + '; ';
        Shown += 'Opt_Stored=' + Read(Pg, 424) + '; ';
        Shown += 'Enum_0=' + Read(Pg, 425) + '; ';
        Shown += 'Enum_1=' + Read(Pg, 426) + '; ';
        Shown += 'Enum_Number=' + Read(Pg, 427) + '; ';
        Shown += 'Enum_Empty=' + Read(Pg, 428) + '; ';
        Shown += 'Enum_Stored=' + Read(Pg, 429) + '; ';
        Shown += 'Dec_0=' + Read(Pg, 430) + '; ';
        Shown += 'Dec_Number=' + Read(Pg, 431) + '; ';
        Pg.Close();
        Assert.AreEqual(
            'Int_0=error TestAssertEquals: AssertEquals for Field: HideValueInt Expected = ''0'', Actual = ''1''; ' +
            'Int_1=equal; ' +
            'Int_Number=equal; ' +
            'Int_Empty=error TestAssertEquals: AssertEquals for Field: HideValueInt Expected = '''', Actual = ''1''; ' +
            'Opt_0=error TestAssertEquals: AssertEquals for Field: HideValueOpt Expected = ''0'', Actual = ''1''; ' +
            'Opt_1=equal; ' +
            'Opt_Number=equal; ' +
            'Opt_Empty=error TestAssertEquals: AssertEquals for Field: HideValueOpt Expected = '''', Actual = ''1''; ' +
            'Opt_Stored=error TestAssertEquals: AssertEquals for Field: HideValueOpt Expected = ''One'', Actual = ''1''; ' +
            'Enum_0=error TestAssertEquals: AssertEquals for Field: HideValueEnum Expected = ''0'', Actual = ''1''; ' +
            'Enum_1=equal; ' +
            'Enum_Number=equal; ' +
            'Enum_Empty=error TestAssertEquals: AssertEquals for Field: HideValueEnum Expected = '''', Actual = ''1''; ' +
            'Enum_Stored=error TestAssertEquals: AssertEquals for Field: HideValueEnum Expected = ''One'', Actual = ''1''; ' +
            'Dec_0=error TestAssertEquals: AssertEquals for Field: HideValueDec Expected = ''0'', Actual = ''1.50''; ' +
            'Dec_Number=equal; ',
            Shown, 'Each read');
    end;

    // AssertEquals of texts, 0 and a Boolean on a control that shows 0, source or property: HideValue.
    [Test]
    procedure HideValue_AssertEquals_OtherTypes()
    var
        Pg: TestPage "TP Cue Read Card";
        Shown: Text;
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Shown += 'Text_0=' + Read(Pg, 432) + '; ';
        Shown += 'Text_Stored=' + Read(Pg, 433) + '; ';
        Shown += 'Text_Number=' + Read(Pg, 434) + '; ';
        Shown += 'Text_Boolean=' + Read(Pg, 435) + '; ';
        Shown += 'Code_0=' + Read(Pg, 436) + '; ';
        Shown += 'Code_Stored=' + Read(Pg, 437) + '; ';
        Shown += 'Code_Number=' + Read(Pg, 438) + '; ';
        Shown += 'Code_Boolean=' + Read(Pg, 439) + '; ';
        Shown += 'Bool_0=' + Read(Pg, 440) + '; ';
        Shown += 'Bool_Stored=' + Read(Pg, 441) + '; ';
        Shown += 'Date_0=' + Read(Pg, 442) + '; ';
        Shown += 'Big_0=' + Read(Pg, 443) + '; ';
        Shown += 'Time_0=' + Read(Pg, 444) + '; ';
        Shown += 'DateTime_0=' + Read(Pg, 445) + '; ';
        Shown += 'Guid_0=' + Read(Pg, 446) + '; ';
        Shown += 'Dur_0=' + Read(Pg, 447) + '; ';
        Pg.Close();
        Assert.AreEqual(
            'Text_0=equal; ' +
            'Text_Stored=error TestAssertEquals: AssertEquals for Field: HideValueText Expected = ''Alpha'', Actual = ''0''; ' +
            'Text_Number=equal; ' +
            'Text_Boolean=error TestAssertEquals: AssertEquals for Field: HideValueText Expected = ''No'', Actual = ''0''; ' +
            'Code_0=equal; ' +
            'Code_Stored=error TestAssertEquals: AssertEquals for Field: HideValueCode Expected = ''BETA'', Actual = ''0''; ' +
            'Code_Number=equal; ' +
            'Code_Boolean=error TestAssertEquals: AssertEquals for Field: HideValueCode Expected = ''NO'', Actual = ''0''; ' +
            'Bool_0=equal; ' +
            'Bool_Stored=error TestAssertEquals: AssertEquals for Field: HideValueBool Expected = ''Yes'', Actual = ''0''; ' +
            'Date_0=equal; ' +
            'Big_0=equal; ' +
            'Time_0=equal; ' +
            'DateTime_0=equal; ' +
            'Guid_0=equal; ' +
            'Dur_0=equal; ',
            Shown, 'Each read');
    end;

    // An Integer and an ordinal of 1000, source or property: HideValue.
    [Test]
    procedure HideValue_LongNumber()
    var
        Pg: TestPage "TP Cue Read Card";
        Shown: Text;
    begin
        Initialize();
        Store(1000);
        Pg.OpenView();
        Shown += 'Int_Value=' + Read(Pg, 448) + '; ';
        Shown += 'Int_AsInteger=' + Read(Pg, 449) + '; ';
        Shown += 'Int_Short=' + Read(Pg, 450) + '; ';
        Shown += 'Int_Text=' + Read(Pg, 451) + '; ';
        Shown += 'Int_Number=' + Read(Pg, 452) + '; ';
        Shown += 'Opt_Value=' + Read(Pg, 453) + '; ';
        Shown += 'Opt_AsInteger=' + Read(Pg, 454) + '; ';
        Shown += 'Opt_Short=' + Read(Pg, 455) + '; ';
        Shown += 'Opt_Text=' + Read(Pg, 456) + '; ';
        Shown += 'Opt_Number=' + Read(Pg, 457) + '; ';
        Shown += 'Enum_Value=' + Read(Pg, 458) + '; ';
        Shown += 'Enum_AsInteger=' + Read(Pg, 459) + '; ';
        Shown += 'Enum_Short=' + Read(Pg, 460) + '; ';
        Shown += 'Enum_Text=' + Read(Pg, 461) + '; ';
        Shown += 'Enum_Number=' + Read(Pg, 462) + '; ';
        Pg.Close();
        Assert.AreEqual(
            'Int_Value=999+; ' +
            'Int_AsInteger=1000; ' +
            'Int_Short=equal; ' +
            'Int_Text=error TestAssertEquals: AssertEquals for Field: HideValueInt Expected = ''1000'', Actual = ''999+''; ' +
            'Int_Number=error TestAssertEquals: AssertEquals for Field: HideValueInt Expected = ''1000'', Actual = ''999+''; ' +
            'Opt_Value=999+; ' +
            'Opt_AsInteger=1000; ' +
            'Opt_Short=equal; ' +
            'Opt_Text=error TestAssertEquals: AssertEquals for Field: HideValueOpt Expected = ''1000'', Actual = ''999+''; ' +
            'Opt_Number=error TestAssertEquals: AssertEquals for Field: HideValueOpt Expected = ''1000'', Actual = ''999+''; ' +
            'Enum_Value=999+; ' +
            'Enum_AsInteger=1000; ' +
            'Enum_Short=equal; ' +
            'Enum_Text=error TestAssertEquals: AssertEquals for Field: HideValueEnum Expected = ''1000'', Actual = ''999+''; ' +
            'Enum_Number=error TestAssertEquals: AssertEquals for Field: HideValueEnum Expected = ''1000'', Actual = ''999+''; ',
            Shown, 'Each read');
    end;

    // AsInteger of each type, source or property: Format.
    [Test]
    procedure Format_AsInteger()
    var
        Pg: TestPage "TP Cue Read Card";
        Shown: Text;
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Shown += 'Int=' + Read(Pg, 463) + '; ';
        Shown += 'IntAuto=' + Read(Pg, 464) + '; ';
        Shown += 'IntFld=' + Read(Pg, 465) + '; ';
        Shown += 'Opt=' + Read(Pg, 466) + '; ';
        Shown += 'Dec=' + Read(Pg, 467) + '; ';
        Shown += 'DecPlaces=' + Read(Pg, 468) + '; ';
        Shown += 'Big=' + Read(Pg, 469) + '; ';
        Pg.Close();
        Assert.AreEqual(
            'Int=1; ' +
            'IntAuto=1; ' +
            'IntFld=1; ' +
            'Opt=1; ' +
            'Dec=2; ' +
            'DecPlaces=2; ' +
            'Big=0; ',
            Shown, 'Each read');
    end;

    // AsDecimal of each type, source or property: Format.
    [Test]
    procedure Format_AsDecimal()
    var
        Pg: TestPage "TP Cue Read Card";
        Shown: Text;
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Shown += 'Int=' + Read(Pg, 470) + '; ';
        Shown += 'IntAuto=' + Read(Pg, 471) + '; ';
        Shown += 'IntFld=' + Read(Pg, 472) + '; ';
        Shown += 'Opt=' + Read(Pg, 473) + '; ';
        Shown += 'Dec=' + Read(Pg, 474) + '; ';
        Shown += 'DecPlaces=' + Read(Pg, 475) + '; ';
        Shown += 'Big=' + Read(Pg, 476) + '; ';
        Pg.Close();
        Assert.AreEqual(
            'Int=1; ' +
            'IntAuto=1; ' +
            'IntFld=1; ' +
            'Opt=1; ' +
            'Dec=1.5; ' +
            'DecPlaces=1.5; ' +
            'Big=0; ',
            Shown, 'Each read');
    end;

    // AsBoolean of each type, source or property: Format.
    [Test]
    procedure Format_AsBoolean()
    var
        Pg: TestPage "TP Cue Read Card";
        Shown: Text;
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Shown += 'Int=' + Read(Pg, 477) + '; ';
        Shown += 'IntAuto=' + Read(Pg, 478) + '; ';
        Shown += 'IntFld=' + Read(Pg, 479) + '; ';
        Shown += 'Opt=' + Read(Pg, 480) + '; ';
        Shown += 'Dec=' + Read(Pg, 481) + '; ';
        Shown += 'DecPlaces=' + Read(Pg, 482) + '; ';
        Shown += 'Big=' + Read(Pg, 483) + '; ';
        Pg.Close();
        Assert.AreEqual(
            'Int=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'IntAuto=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'IntFld=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Opt=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Dec=error Argument: Invalid Conversion. Source: Decimal, Destination: NavBoolean.; ' +
            'DecPlaces=error Argument: Invalid Conversion. Source: Decimal, Destination: NavBoolean.; ' +
            'Big=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ',
            Shown, 'Each read');
    end;

    // AsDate of each type, source or property: Format.
    [Test]
    procedure Format_AsDate()
    var
        Pg: TestPage "TP Cue Read Card";
        Shown: Text;
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Shown += 'Int=' + Read(Pg, 484) + '; ';
        Shown += 'IntAuto=' + Read(Pg, 485) + '; ';
        Shown += 'IntFld=' + Read(Pg, 486) + '; ';
        Shown += 'Opt=' + Read(Pg, 487) + '; ';
        Shown += 'Dec=' + Read(Pg, 488) + '; ';
        Shown += 'DecPlaces=' + Read(Pg, 489) + '; ';
        Shown += 'Big=' + Read(Pg, 490) + '; ';
        Pg.Close();
        Assert.AreEqual(
            'Int=0001-01-02; ' +
            'IntAuto=0001-01-02; ' +
            'IntFld=0001-01-02; ' +
            'Opt=0001-01-02; ' +
            'Dec=error Argument: Invalid Conversion. Source: Decimal, Destination: NavDate.; ' +
            'DecPlaces=error Argument: Invalid Conversion. Source: Decimal, Destination: NavDate.; ' +
            'Big=; ',
            Shown, 'Each read');
    end;

    // AsTime of each type, source or property: Format.
    [Test]
    procedure Format_AsTime()
    var
        Pg: TestPage "TP Cue Read Card";
        Shown: Text;
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Shown += 'Int=' + Read(Pg, 491) + '; ';
        Shown += 'IntAuto=' + Read(Pg, 492) + '; ';
        Shown += 'IntFld=' + Read(Pg, 493) + '; ';
        Shown += 'Opt=' + Read(Pg, 494) + '; ';
        Shown += 'Dec=' + Read(Pg, 495) + '; ';
        Shown += 'DecPlaces=' + Read(Pg, 496) + '; ';
        Shown += 'Big=' + Read(Pg, 497) + '; ';
        Pg.Close();
        Assert.AreEqual(
            'Int=00:00:00; ' +
            'IntAuto=00:00:00; ' +
            'IntFld=00:00:00; ' +
            'Opt=00:00:00; ' +
            'Dec=00:00:00.001; ' +
            'DecPlaces=00:00:00.001; ' +
            'Big=; ',
            Shown, 'Each read');
    end;

    // AssertEquals of texts and of a number on a control that shows a number, source or property: Format.
    [Test]
    procedure Format_AssertEquals_Numbers()
    var
        Pg: TestPage "TP Cue Read Card";
        Shown: Text;
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Shown += 'Int_0=' + Read(Pg, 498) + '; ';
        Shown += 'Int_1=' + Read(Pg, 499) + '; ';
        Shown += 'Int_Number=' + Read(Pg, 500) + '; ';
        Shown += 'Int_Empty=' + Read(Pg, 501) + '; ';
        Shown += 'IntAuto_0=' + Read(Pg, 502) + '; ';
        Shown += 'IntAuto_1=' + Read(Pg, 503) + '; ';
        Shown += 'IntAuto_Number=' + Read(Pg, 504) + '; ';
        Shown += 'IntAuto_Empty=' + Read(Pg, 505) + '; ';
        Shown += 'IntFld_0=' + Read(Pg, 506) + '; ';
        Shown += 'IntFld_1=' + Read(Pg, 507) + '; ';
        Shown += 'IntFld_Number=' + Read(Pg, 508) + '; ';
        Shown += 'IntFld_Empty=' + Read(Pg, 509) + '; ';
        Shown += 'Opt_0=' + Read(Pg, 510) + '; ';
        Shown += 'Opt_1=' + Read(Pg, 511) + '; ';
        Shown += 'Opt_Number=' + Read(Pg, 512) + '; ';
        Shown += 'Opt_Empty=' + Read(Pg, 513) + '; ';
        Shown += 'Opt_Stored=' + Read(Pg, 514) + '; ';
        Shown += 'Dec_0=' + Read(Pg, 515) + '; ';
        Shown += 'Dec_Number=' + Read(Pg, 516) + '; ';
        Shown += 'DecPlaces_0=' + Read(Pg, 517) + '; ';
        Shown += 'DecPlaces_Number=' + Read(Pg, 518) + '; ';
        Pg.Close();
        Assert.AreEqual(
            'Int_0=error TestAssertEquals: AssertEquals for Field: FormatInt Expected = ''0'', Actual = ''1''; ' +
            'Int_1=equal; ' +
            'Int_Number=equal; ' +
            'Int_Empty=error TestAssertEquals: AssertEquals for Field: FormatInt Expected = '''', Actual = ''1''; ' +
            'IntAuto_0=error TestAssertEquals: AssertEquals for Field: FormatIntAuto Expected = ''0'', Actual = ''1''; ' +
            'IntAuto_1=equal; ' +
            'IntAuto_Number=equal; ' +
            'IntAuto_Empty=error TestAssertEquals: AssertEquals for Field: FormatIntAuto Expected = '''', Actual = ''1''; ' +
            'IntFld_0=error TestAssertEquals: AssertEquals for Field: FormatIntFld Expected = ''0'', Actual = ''1''; ' +
            'IntFld_1=equal; ' +
            'IntFld_Number=equal; ' +
            'IntFld_Empty=error TestAssertEquals: AssertEquals for Field: FormatIntFld Expected = '''', Actual = ''1''; ' +
            'Opt_0=error TestAssertEquals: AssertEquals for Field: FormatOpt Expected = ''0'', Actual = ''1''; ' +
            'Opt_1=equal; ' +
            'Opt_Number=equal; ' +
            'Opt_Empty=error TestAssertEquals: AssertEquals for Field: FormatOpt Expected = '''', Actual = ''1''; ' +
            'Opt_Stored=error TestAssertEquals: AssertEquals for Field: FormatOpt Expected = ''One'', Actual = ''1''; ' +
            'Dec_0=error TestAssertEquals: AssertEquals for Field: FormatDec Expected = ''0'', Actual = ''1.50''; ' +
            'Dec_Number=equal; ' +
            'DecPlaces_0=error TestAssertEquals: AssertEquals for Field: FormatDecPlaces Expected = ''0'', Actual = ''1.500''; ' +
            'DecPlaces_Number=equal; ',
            Shown, 'Each read');
    end;

    // AssertEquals of texts, 0 and a Boolean on a control that shows 0, source or property: Format.
    [Test]
    procedure Format_AssertEquals_OtherTypes()
    var
        Pg: TestPage "TP Cue Read Card";
        Shown: Text;
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Shown += 'Big_0=' + Read(Pg, 519) + '; ';
        Pg.Close();
        Assert.AreEqual(
            'Big_0=equal; ',
            Shown, 'Each read');
    end;

    // An Integer and an ordinal of 1000, source or property: Format.
    [Test]
    procedure Format_LongNumber()
    var
        Pg: TestPage "TP Cue Read Card";
        Shown: Text;
    begin
        Initialize();
        Store(1000);
        Pg.OpenView();
        Shown += 'Int_Value=' + Read(Pg, 520) + '; ';
        Shown += 'Int_AsInteger=' + Read(Pg, 521) + '; ';
        Shown += 'Int_Short=' + Read(Pg, 522) + '; ';
        Shown += 'Int_Text=' + Read(Pg, 523) + '; ';
        Shown += 'Int_Number=' + Read(Pg, 524) + '; ';
        Shown += 'IntAuto_Value=' + Read(Pg, 525) + '; ';
        Shown += 'IntAuto_AsInteger=' + Read(Pg, 526) + '; ';
        Shown += 'IntAuto_Short=' + Read(Pg, 527) + '; ';
        Shown += 'IntAuto_Text=' + Read(Pg, 528) + '; ';
        Shown += 'IntAuto_Number=' + Read(Pg, 529) + '; ';
        Shown += 'IntFld_Value=' + Read(Pg, 530) + '; ';
        Shown += 'IntFld_AsInteger=' + Read(Pg, 531) + '; ';
        Shown += 'IntFld_Short=' + Read(Pg, 532) + '; ';
        Shown += 'IntFld_Text=' + Read(Pg, 533) + '; ';
        Shown += 'IntFld_Number=' + Read(Pg, 534) + '; ';
        Shown += 'Opt_Value=' + Read(Pg, 535) + '; ';
        Shown += 'Opt_AsInteger=' + Read(Pg, 536) + '; ';
        Shown += 'Opt_Short=' + Read(Pg, 537) + '; ';
        Shown += 'Opt_Text=' + Read(Pg, 538) + '; ';
        Shown += 'Opt_Number=' + Read(Pg, 539) + '; ';
        Pg.Close();
        Assert.AreEqual(
            'Int_Value=999+; ' +
            'Int_AsInteger=1000; ' +
            'Int_Short=equal; ' +
            'Int_Text=error TestAssertEquals: AssertEquals for Field: FormatInt Expected = ''1000'', Actual = ''999+''; ' +
            'Int_Number=error TestAssertEquals: AssertEquals for Field: FormatInt Expected = ''1000'', Actual = ''999+''; ' +
            'IntAuto_Value=999+; ' +
            'IntAuto_AsInteger=1000; ' +
            'IntAuto_Short=equal; ' +
            'IntAuto_Text=error TestAssertEquals: AssertEquals for Field: FormatIntAuto Expected = ''1000'', Actual = ''999+''; ' +
            'IntAuto_Number=error TestAssertEquals: AssertEquals for Field: FormatIntAuto Expected = ''1000'', Actual = ''999+''; ' +
            'IntFld_Value=999+; ' +
            'IntFld_AsInteger=1000; ' +
            'IntFld_Short=equal; ' +
            'IntFld_Text=error TestAssertEquals: AssertEquals for Field: FormatIntFld Expected = ''1000'', Actual = ''999+''; ' +
            'IntFld_Number=error TestAssertEquals: AssertEquals for Field: FormatIntFld Expected = ''1000'', Actual = ''999+''; ' +
            'Opt_Value=999+; ' +
            'Opt_AsInteger=1000; ' +
            'Opt_Short=equal; ' +
            'Opt_Text=error TestAssertEquals: AssertEquals for Field: FormatOpt Expected = ''1000'', Actual = ''999+''; ' +
            'Opt_Number=error TestAssertEquals: AssertEquals for Field: FormatOpt Expected = ''1000'', Actual = ''999+''; ',
            Shown, 'Each read');
    end;

    // AsInteger of each type, source or property: ExtField.
    [Test]
    procedure ExtField_AsInteger()
    var
        Pg: TestPage "TP Cue Read Card";
        Shown: Text;
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Shown += 'Text=' + Read(Pg, 540) + '; ';
        Shown += 'Code=' + Read(Pg, 541) + '; ';
        Shown += 'Int=' + Read(Pg, 542) + '; ';
        Shown += 'Opt=' + Read(Pg, 543) + '; ';
        Shown += 'Enum=' + Read(Pg, 544) + '; ';
        Shown += 'Dec=' + Read(Pg, 545) + '; ';
        Shown += 'Bool=' + Read(Pg, 546) + '; ';
        Shown += 'Date=' + Read(Pg, 547) + '; ';
        Shown += 'Big=' + Read(Pg, 548) + '; ';
        Shown += 'Time=' + Read(Pg, 549) + '; ';
        Shown += 'DateTime=' + Read(Pg, 550) + '; ';
        Shown += 'Guid=' + Read(Pg, 551) + '; ';
        Shown += 'Dur=' + Read(Pg, 552) + '; ';
        Pg.Close();
        Assert.AreEqual(
            'Text=0; ' +
            'Code=0; ' +
            'Int=1; ' +
            'Opt=1; ' +
            'Enum=1; ' +
            'Dec=2; ' +
            'Bool=0; ' +
            'Date=0; ' +
            'Big=0; ' +
            'Time=0; ' +
            'DateTime=0; ' +
            'Guid=0; ' +
            'Dur=0; ',
            Shown, 'Each read');
    end;

    // AsDecimal of each type, source or property: ExtField.
    [Test]
    procedure ExtField_AsDecimal()
    var
        Pg: TestPage "TP Cue Read Card";
        Shown: Text;
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Shown += 'Text=' + Read(Pg, 553) + '; ';
        Shown += 'Code=' + Read(Pg, 554) + '; ';
        Shown += 'Int=' + Read(Pg, 555) + '; ';
        Shown += 'Opt=' + Read(Pg, 556) + '; ';
        Shown += 'Enum=' + Read(Pg, 557) + '; ';
        Shown += 'Dec=' + Read(Pg, 558) + '; ';
        Shown += 'Bool=' + Read(Pg, 559) + '; ';
        Shown += 'Date=' + Read(Pg, 560) + '; ';
        Shown += 'Big=' + Read(Pg, 561) + '; ';
        Shown += 'Time=' + Read(Pg, 562) + '; ';
        Shown += 'DateTime=' + Read(Pg, 563) + '; ';
        Shown += 'Guid=' + Read(Pg, 564) + '; ';
        Shown += 'Dur=' + Read(Pg, 565) + '; ';
        Pg.Close();
        Assert.AreEqual(
            'Text=0; ' +
            'Code=0; ' +
            'Int=1; ' +
            'Opt=1; ' +
            'Enum=1; ' +
            'Dec=1.5; ' +
            'Bool=0; ' +
            'Date=0; ' +
            'Big=0; ' +
            'Time=0; ' +
            'DateTime=0; ' +
            'Guid=0; ' +
            'Dur=0; ',
            Shown, 'Each read');
    end;

    // AsBoolean of each type, source or property: ExtField.
    [Test]
    procedure ExtField_AsBoolean()
    var
        Pg: TestPage "TP Cue Read Card";
        Shown: Text;
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Shown += 'Text=' + Read(Pg, 566) + '; ';
        Shown += 'Code=' + Read(Pg, 567) + '; ';
        Shown += 'Int=' + Read(Pg, 568) + '; ';
        Shown += 'Opt=' + Read(Pg, 569) + '; ';
        Shown += 'Enum=' + Read(Pg, 570) + '; ';
        Shown += 'Dec=' + Read(Pg, 571) + '; ';
        Shown += 'Bool=' + Read(Pg, 572) + '; ';
        Shown += 'Date=' + Read(Pg, 573) + '; ';
        Shown += 'Big=' + Read(Pg, 574) + '; ';
        Shown += 'Time=' + Read(Pg, 575) + '; ';
        Shown += 'DateTime=' + Read(Pg, 576) + '; ';
        Shown += 'Guid=' + Read(Pg, 577) + '; ';
        Shown += 'Dur=' + Read(Pg, 578) + '; ';
        Pg.Close();
        Assert.AreEqual(
            'Text=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Code=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Int=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Opt=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Enum=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Dec=error Argument: Invalid Conversion. Source: Decimal, Destination: NavBoolean.; ' +
            'Bool=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Date=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Big=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Time=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'DateTime=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Guid=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Dur=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ',
            Shown, 'Each read');
    end;

    // AsDate of each type, source or property: ExtField.
    [Test]
    procedure ExtField_AsDate()
    var
        Pg: TestPage "TP Cue Read Card";
        Shown: Text;
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Shown += 'Text=' + Read(Pg, 579) + '; ';
        Shown += 'Code=' + Read(Pg, 580) + '; ';
        Shown += 'Int=' + Read(Pg, 581) + '; ';
        Shown += 'Opt=' + Read(Pg, 582) + '; ';
        Shown += 'Enum=' + Read(Pg, 583) + '; ';
        Shown += 'Dec=' + Read(Pg, 584) + '; ';
        Shown += 'Bool=' + Read(Pg, 585) + '; ';
        Shown += 'Date=' + Read(Pg, 586) + '; ';
        Shown += 'Big=' + Read(Pg, 587) + '; ';
        Shown += 'Time=' + Read(Pg, 588) + '; ';
        Shown += 'DateTime=' + Read(Pg, 589) + '; ';
        Shown += 'Guid=' + Read(Pg, 590) + '; ';
        Shown += 'Dur=' + Read(Pg, 591) + '; ';
        Pg.Close();
        Assert.AreEqual(
            'Text=; ' +
            'Code=; ' +
            'Int=0001-01-02; ' +
            'Opt=0001-01-02; ' +
            'Enum=0001-01-02; ' +
            'Dec=error Argument: Invalid Conversion. Source: Decimal, Destination: NavDate.; ' +
            'Bool=; ' +
            'Date=; ' +
            'Big=; ' +
            'Time=; ' +
            'DateTime=; ' +
            'Guid=; ' +
            'Dur=; ',
            Shown, 'Each read');
    end;

    // AsTime of each type, source or property: ExtField.
    [Test]
    procedure ExtField_AsTime()
    var
        Pg: TestPage "TP Cue Read Card";
        Shown: Text;
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Shown += 'Text=' + Read(Pg, 592) + '; ';
        Shown += 'Code=' + Read(Pg, 593) + '; ';
        Shown += 'Int=' + Read(Pg, 594) + '; ';
        Shown += 'Opt=' + Read(Pg, 595) + '; ';
        Shown += 'Enum=' + Read(Pg, 596) + '; ';
        Shown += 'Dec=' + Read(Pg, 597) + '; ';
        Shown += 'Bool=' + Read(Pg, 598) + '; ';
        Shown += 'Date=' + Read(Pg, 599) + '; ';
        Shown += 'Big=' + Read(Pg, 600) + '; ';
        Shown += 'Time=' + Read(Pg, 601) + '; ';
        Shown += 'DateTime=' + Read(Pg, 602) + '; ';
        Shown += 'Guid=' + Read(Pg, 603) + '; ';
        Shown += 'Dur=' + Read(Pg, 604) + '; ';
        Pg.Close();
        Assert.AreEqual(
            'Text=; ' +
            'Code=; ' +
            'Int=00:00:00; ' +
            'Opt=00:00:00; ' +
            'Enum=00:00:00; ' +
            'Dec=00:00:00.001; ' +
            'Bool=; ' +
            'Date=; ' +
            'Big=; ' +
            'Time=; ' +
            'DateTime=; ' +
            'Guid=; ' +
            'Dur=; ',
            Shown, 'Each read');
    end;

    // AssertEquals of texts and of a number on a control that shows a number, source or property: ExtField.
    [Test]
    procedure ExtField_AssertEquals_Numbers()
    var
        Pg: TestPage "TP Cue Read Card";
        Shown: Text;
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Shown += 'Int_0=' + Read(Pg, 605) + '; ';
        Shown += 'Int_1=' + Read(Pg, 606) + '; ';
        Shown += 'Int_Number=' + Read(Pg, 607) + '; ';
        Shown += 'Int_Empty=' + Read(Pg, 608) + '; ';
        Shown += 'Opt_0=' + Read(Pg, 609) + '; ';
        Shown += 'Opt_1=' + Read(Pg, 610) + '; ';
        Shown += 'Opt_Number=' + Read(Pg, 611) + '; ';
        Shown += 'Opt_Empty=' + Read(Pg, 612) + '; ';
        Shown += 'Opt_Stored=' + Read(Pg, 613) + '; ';
        Shown += 'Enum_0=' + Read(Pg, 614) + '; ';
        Shown += 'Enum_1=' + Read(Pg, 615) + '; ';
        Shown += 'Enum_Number=' + Read(Pg, 616) + '; ';
        Shown += 'Enum_Empty=' + Read(Pg, 617) + '; ';
        Shown += 'Enum_Stored=' + Read(Pg, 618) + '; ';
        Shown += 'Dec_0=' + Read(Pg, 619) + '; ';
        Shown += 'Dec_Number=' + Read(Pg, 620) + '; ';
        Pg.Close();
        Assert.AreEqual(
            'Int_0=error TestAssertEquals: AssertEquals for Field: ExtFieldInt Expected = ''0'', Actual = ''1''; ' +
            'Int_1=equal; ' +
            'Int_Number=equal; ' +
            'Int_Empty=error TestAssertEquals: AssertEquals for Field: ExtFieldInt Expected = '''', Actual = ''1''; ' +
            'Opt_0=error TestAssertEquals: AssertEquals for Field: ExtFieldOpt Expected = ''0'', Actual = ''1''; ' +
            'Opt_1=equal; ' +
            'Opt_Number=equal; ' +
            'Opt_Empty=error TestAssertEquals: AssertEquals for Field: ExtFieldOpt Expected = '''', Actual = ''1''; ' +
            'Opt_Stored=error TestAssertEquals: AssertEquals for Field: ExtFieldOpt Expected = ''One'', Actual = ''1''; ' +
            'Enum_0=error TestAssertEquals: AssertEquals for Field: ExtFieldEnum Expected = ''0'', Actual = ''1''; ' +
            'Enum_1=equal; ' +
            'Enum_Number=equal; ' +
            'Enum_Empty=error TestAssertEquals: AssertEquals for Field: ExtFieldEnum Expected = '''', Actual = ''1''; ' +
            'Enum_Stored=error TestAssertEquals: AssertEquals for Field: ExtFieldEnum Expected = ''One'', Actual = ''1''; ' +
            'Dec_0=error TestAssertEquals: AssertEquals for Field: ExtFieldDec Expected = ''0'', Actual = ''1.50''; ' +
            'Dec_Number=equal; ',
            Shown, 'Each read');
    end;

    // AssertEquals of texts, 0 and a Boolean on a control that shows 0, source or property: ExtField.
    [Test]
    procedure ExtField_AssertEquals_OtherTypes()
    var
        Pg: TestPage "TP Cue Read Card";
        Shown: Text;
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Shown += 'Text_0=' + Read(Pg, 621) + '; ';
        Shown += 'Text_Stored=' + Read(Pg, 622) + '; ';
        Shown += 'Text_Number=' + Read(Pg, 623) + '; ';
        Shown += 'Text_Boolean=' + Read(Pg, 624) + '; ';
        Shown += 'Code_0=' + Read(Pg, 625) + '; ';
        Shown += 'Code_Stored=' + Read(Pg, 626) + '; ';
        Shown += 'Code_Number=' + Read(Pg, 627) + '; ';
        Shown += 'Code_Boolean=' + Read(Pg, 628) + '; ';
        Shown += 'Bool_0=' + Read(Pg, 629) + '; ';
        Shown += 'Bool_Stored=' + Read(Pg, 630) + '; ';
        Shown += 'Date_0=' + Read(Pg, 631) + '; ';
        Shown += 'Big_0=' + Read(Pg, 632) + '; ';
        Shown += 'Time_0=' + Read(Pg, 633) + '; ';
        Shown += 'DateTime_0=' + Read(Pg, 634) + '; ';
        Shown += 'Guid_0=' + Read(Pg, 635) + '; ';
        Shown += 'Dur_0=' + Read(Pg, 636) + '; ';
        Pg.Close();
        Assert.AreEqual(
            'Text_0=equal; ' +
            'Text_Stored=error TestAssertEquals: AssertEquals for Field: ExtFieldText Expected = ''Alpha'', Actual = ''0''; ' +
            'Text_Number=equal; ' +
            'Text_Boolean=error TestAssertEquals: AssertEquals for Field: ExtFieldText Expected = ''No'', Actual = ''0''; ' +
            'Code_0=equal; ' +
            'Code_Stored=error TestAssertEquals: AssertEquals for Field: ExtFieldCode Expected = ''BETA'', Actual = ''0''; ' +
            'Code_Number=equal; ' +
            'Code_Boolean=error TestAssertEquals: AssertEquals for Field: ExtFieldCode Expected = ''NO'', Actual = ''0''; ' +
            'Bool_0=equal; ' +
            'Bool_Stored=error TestAssertEquals: AssertEquals for Field: ExtFieldBool Expected = ''Yes'', Actual = ''0''; ' +
            'Date_0=equal; ' +
            'Big_0=equal; ' +
            'Time_0=equal; ' +
            'DateTime_0=equal; ' +
            'Guid_0=equal; ' +
            'Dur_0=equal; ',
            Shown, 'Each read');
    end;

    // An Integer and an ordinal of 1000, source or property: ExtField.
    [Test]
    procedure ExtField_LongNumber()
    var
        Pg: TestPage "TP Cue Read Card";
        Shown: Text;
    begin
        Initialize();
        Store(1000);
        Pg.OpenView();
        Shown += 'Int_Value=' + Read(Pg, 637) + '; ';
        Shown += 'Int_AsInteger=' + Read(Pg, 638) + '; ';
        Shown += 'Int_Short=' + Read(Pg, 639) + '; ';
        Shown += 'Int_Text=' + Read(Pg, 640) + '; ';
        Shown += 'Int_Number=' + Read(Pg, 641) + '; ';
        Shown += 'Opt_Value=' + Read(Pg, 642) + '; ';
        Shown += 'Opt_AsInteger=' + Read(Pg, 643) + '; ';
        Shown += 'Opt_Short=' + Read(Pg, 644) + '; ';
        Shown += 'Opt_Text=' + Read(Pg, 645) + '; ';
        Shown += 'Opt_Number=' + Read(Pg, 646) + '; ';
        Shown += 'Enum_Value=' + Read(Pg, 647) + '; ';
        Shown += 'Enum_AsInteger=' + Read(Pg, 648) + '; ';
        Shown += 'Enum_Short=' + Read(Pg, 649) + '; ';
        Shown += 'Enum_Text=' + Read(Pg, 650) + '; ';
        Shown += 'Enum_Number=' + Read(Pg, 651) + '; ';
        Pg.Close();
        Assert.AreEqual(
            'Int_Value=999+; ' +
            'Int_AsInteger=1000; ' +
            'Int_Short=equal; ' +
            'Int_Text=error TestAssertEquals: AssertEquals for Field: ExtFieldInt Expected = ''1000'', Actual = ''999+''; ' +
            'Int_Number=error TestAssertEquals: AssertEquals for Field: ExtFieldInt Expected = ''1000'', Actual = ''999+''; ' +
            'Opt_Value=999+; ' +
            'Opt_AsInteger=1000; ' +
            'Opt_Short=equal; ' +
            'Opt_Text=error TestAssertEquals: AssertEquals for Field: ExtFieldOpt Expected = ''1000'', Actual = ''999+''; ' +
            'Opt_Number=error TestAssertEquals: AssertEquals for Field: ExtFieldOpt Expected = ''1000'', Actual = ''999+''; ' +
            'Enum_Value=999+; ' +
            'Enum_AsInteger=1000; ' +
            'Enum_Short=equal; ' +
            'Enum_Text=error TestAssertEquals: AssertEquals for Field: ExtFieldEnum Expected = ''1000'', Actual = ''999+''; ' +
            'Enum_Number=error TestAssertEquals: AssertEquals for Field: ExtFieldEnum Expected = ''1000'', Actual = ''999+''; ',
            Shown, 'Each read');
    end;

    // AsInteger of each type, source or property: ExtVariable.
    [Test]
    procedure ExtVariable_AsInteger()
    var
        Pg: TestPage "TP Cue Read Card";
        Shown: Text;
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Shown += 'Text=' + Read(Pg, 652) + '; ';
        Shown += 'Code=' + Read(Pg, 653) + '; ';
        Shown += 'Int=' + Read(Pg, 654) + '; ';
        Shown += 'Opt=' + Read(Pg, 655) + '; ';
        Shown += 'Enum=' + Read(Pg, 656) + '; ';
        Shown += 'Dec=' + Read(Pg, 657) + '; ';
        Shown += 'Bool=' + Read(Pg, 658) + '; ';
        Shown += 'Date=' + Read(Pg, 659) + '; ';
        Shown += 'Big=' + Read(Pg, 660) + '; ';
        Shown += 'Time=' + Read(Pg, 661) + '; ';
        Shown += 'DateTime=' + Read(Pg, 662) + '; ';
        Shown += 'Guid=' + Read(Pg, 663) + '; ';
        Shown += 'Dur=' + Read(Pg, 664) + '; ';
        Pg.Close();
        Assert.AreEqual(
            'Text=0; ' +
            'Code=0; ' +
            'Int=1; ' +
            'Opt=1; ' +
            'Enum=1; ' +
            'Dec=2; ' +
            'Bool=0; ' +
            'Date=0; ' +
            'Big=0; ' +
            'Time=0; ' +
            'DateTime=0; ' +
            'Guid=0; ' +
            'Dur=0; ',
            Shown, 'Each read');
    end;

    // AsDecimal of each type, source or property: ExtVariable.
    [Test]
    procedure ExtVariable_AsDecimal()
    var
        Pg: TestPage "TP Cue Read Card";
        Shown: Text;
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Shown += 'Text=' + Read(Pg, 665) + '; ';
        Shown += 'Code=' + Read(Pg, 666) + '; ';
        Shown += 'Int=' + Read(Pg, 667) + '; ';
        Shown += 'Opt=' + Read(Pg, 668) + '; ';
        Shown += 'Enum=' + Read(Pg, 669) + '; ';
        Shown += 'Dec=' + Read(Pg, 670) + '; ';
        Shown += 'Bool=' + Read(Pg, 671) + '; ';
        Shown += 'Date=' + Read(Pg, 672) + '; ';
        Shown += 'Big=' + Read(Pg, 673) + '; ';
        Shown += 'Time=' + Read(Pg, 674) + '; ';
        Shown += 'DateTime=' + Read(Pg, 675) + '; ';
        Shown += 'Guid=' + Read(Pg, 676) + '; ';
        Shown += 'Dur=' + Read(Pg, 677) + '; ';
        Pg.Close();
        Assert.AreEqual(
            'Text=0; ' +
            'Code=0; ' +
            'Int=1; ' +
            'Opt=1; ' +
            'Enum=1; ' +
            'Dec=1.5; ' +
            'Bool=0; ' +
            'Date=0; ' +
            'Big=0; ' +
            'Time=0; ' +
            'DateTime=0; ' +
            'Guid=0; ' +
            'Dur=0; ',
            Shown, 'Each read');
    end;

    // AsBoolean of each type, source or property: ExtVariable.
    [Test]
    procedure ExtVariable_AsBoolean()
    var
        Pg: TestPage "TP Cue Read Card";
        Shown: Text;
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Shown += 'Text=' + Read(Pg, 678) + '; ';
        Shown += 'Code=' + Read(Pg, 679) + '; ';
        Shown += 'Int=' + Read(Pg, 680) + '; ';
        Shown += 'Opt=' + Read(Pg, 681) + '; ';
        Shown += 'Enum=' + Read(Pg, 682) + '; ';
        Shown += 'Dec=' + Read(Pg, 683) + '; ';
        Shown += 'Bool=' + Read(Pg, 684) + '; ';
        Shown += 'Date=' + Read(Pg, 685) + '; ';
        Shown += 'Big=' + Read(Pg, 686) + '; ';
        Shown += 'Time=' + Read(Pg, 687) + '; ';
        Shown += 'DateTime=' + Read(Pg, 688) + '; ';
        Shown += 'Guid=' + Read(Pg, 689) + '; ';
        Shown += 'Dur=' + Read(Pg, 690) + '; ';
        Pg.Close();
        Assert.AreEqual(
            'Text=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Code=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Int=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Opt=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Enum=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Dec=error Argument: Invalid Conversion. Source: Decimal, Destination: NavBoolean.; ' +
            'Bool=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Date=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Big=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Time=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'DateTime=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Guid=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Dur=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ',
            Shown, 'Each read');
    end;

    // AsDate of each type, source or property: ExtVariable.
    [Test]
    procedure ExtVariable_AsDate()
    var
        Pg: TestPage "TP Cue Read Card";
        Shown: Text;
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Shown += 'Text=' + Read(Pg, 691) + '; ';
        Shown += 'Code=' + Read(Pg, 692) + '; ';
        Shown += 'Int=' + Read(Pg, 693) + '; ';
        Shown += 'Opt=' + Read(Pg, 694) + '; ';
        Shown += 'Enum=' + Read(Pg, 695) + '; ';
        Shown += 'Dec=' + Read(Pg, 696) + '; ';
        Shown += 'Bool=' + Read(Pg, 697) + '; ';
        Shown += 'Date=' + Read(Pg, 698) + '; ';
        Shown += 'Big=' + Read(Pg, 699) + '; ';
        Shown += 'Time=' + Read(Pg, 700) + '; ';
        Shown += 'DateTime=' + Read(Pg, 701) + '; ';
        Shown += 'Guid=' + Read(Pg, 702) + '; ';
        Shown += 'Dur=' + Read(Pg, 703) + '; ';
        Pg.Close();
        Assert.AreEqual(
            'Text=; ' +
            'Code=; ' +
            'Int=0001-01-02; ' +
            'Opt=0001-01-02; ' +
            'Enum=0001-01-02; ' +
            'Dec=error Argument: Invalid Conversion. Source: Decimal, Destination: NavDate.; ' +
            'Bool=; ' +
            'Date=; ' +
            'Big=; ' +
            'Time=; ' +
            'DateTime=; ' +
            'Guid=; ' +
            'Dur=; ',
            Shown, 'Each read');
    end;

    // AsTime of each type, source or property: ExtVariable.
    [Test]
    procedure ExtVariable_AsTime()
    var
        Pg: TestPage "TP Cue Read Card";
        Shown: Text;
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Shown += 'Text=' + Read(Pg, 704) + '; ';
        Shown += 'Code=' + Read(Pg, 705) + '; ';
        Shown += 'Int=' + Read(Pg, 706) + '; ';
        Shown += 'Opt=' + Read(Pg, 707) + '; ';
        Shown += 'Enum=' + Read(Pg, 708) + '; ';
        Shown += 'Dec=' + Read(Pg, 709) + '; ';
        Shown += 'Bool=' + Read(Pg, 710) + '; ';
        Shown += 'Date=' + Read(Pg, 711) + '; ';
        Shown += 'Big=' + Read(Pg, 712) + '; ';
        Shown += 'Time=' + Read(Pg, 713) + '; ';
        Shown += 'DateTime=' + Read(Pg, 714) + '; ';
        Shown += 'Guid=' + Read(Pg, 715) + '; ';
        Shown += 'Dur=' + Read(Pg, 716) + '; ';
        Pg.Close();
        Assert.AreEqual(
            'Text=; ' +
            'Code=; ' +
            'Int=00:00:00; ' +
            'Opt=00:00:00; ' +
            'Enum=00:00:00; ' +
            'Dec=00:00:00.001; ' +
            'Bool=; ' +
            'Date=; ' +
            'Big=; ' +
            'Time=; ' +
            'DateTime=; ' +
            'Guid=; ' +
            'Dur=; ',
            Shown, 'Each read');
    end;

    // AssertEquals of texts and of a number on a control that shows a number, source or property: ExtVariable.
    [Test]
    procedure ExtVariable_AssertEquals_Numbers()
    var
        Pg: TestPage "TP Cue Read Card";
        Shown: Text;
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Shown += 'Int_0=' + Read(Pg, 717) + '; ';
        Shown += 'Int_1=' + Read(Pg, 718) + '; ';
        Shown += 'Int_Number=' + Read(Pg, 719) + '; ';
        Shown += 'Int_Empty=' + Read(Pg, 720) + '; ';
        Shown += 'Opt_0=' + Read(Pg, 721) + '; ';
        Shown += 'Opt_1=' + Read(Pg, 722) + '; ';
        Shown += 'Opt_Number=' + Read(Pg, 723) + '; ';
        Shown += 'Opt_Empty=' + Read(Pg, 724) + '; ';
        Shown += 'Opt_Stored=' + Read(Pg, 725) + '; ';
        Shown += 'Enum_0=' + Read(Pg, 726) + '; ';
        Shown += 'Enum_1=' + Read(Pg, 727) + '; ';
        Shown += 'Enum_Number=' + Read(Pg, 728) + '; ';
        Shown += 'Enum_Empty=' + Read(Pg, 729) + '; ';
        Shown += 'Enum_Stored=' + Read(Pg, 730) + '; ';
        Shown += 'Dec_0=' + Read(Pg, 731) + '; ';
        Shown += 'Dec_Number=' + Read(Pg, 732) + '; ';
        Pg.Close();
        Assert.AreEqual(
            'Int_0=error TestAssertEquals: AssertEquals for Field: ExtVariableInt Expected = ''0'', Actual = ''1''; ' +
            'Int_1=equal; ' +
            'Int_Number=equal; ' +
            'Int_Empty=error TestAssertEquals: AssertEquals for Field: ExtVariableInt Expected = '''', Actual = ''1''; ' +
            'Opt_0=error TestAssertEquals: AssertEquals for Field: ExtVariableOpt Expected = ''0'', Actual = ''1''; ' +
            'Opt_1=equal; ' +
            'Opt_Number=equal; ' +
            'Opt_Empty=error TestAssertEquals: AssertEquals for Field: ExtVariableOpt Expected = '''', Actual = ''1''; ' +
            'Opt_Stored=error TestAssertEquals: AssertEquals for Field: ExtVariableOpt Expected = ''One'', Actual = ''1''; ' +
            'Enum_0=error TestAssertEquals: AssertEquals for Field: ExtVariableEnum Expected = ''0'', Actual = ''1''; ' +
            'Enum_1=equal; ' +
            'Enum_Number=equal; ' +
            'Enum_Empty=error TestAssertEquals: AssertEquals for Field: ExtVariableEnum Expected = '''', Actual = ''1''; ' +
            'Enum_Stored=error TestAssertEquals: AssertEquals for Field: ExtVariableEnum Expected = ''One'', Actual = ''1''; ' +
            'Dec_0=error TestAssertEquals: AssertEquals for Field: ExtVariableDec Expected = ''0'', Actual = ''1.50''; ' +
            'Dec_Number=equal; ',
            Shown, 'Each read');
    end;

    // AssertEquals of texts, 0 and a Boolean on a control that shows 0, source or property: ExtVariable.
    [Test]
    procedure ExtVariable_AssertEquals_OtherTypes()
    var
        Pg: TestPage "TP Cue Read Card";
        Shown: Text;
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Shown += 'Text_0=' + Read(Pg, 733) + '; ';
        Shown += 'Text_Stored=' + Read(Pg, 734) + '; ';
        Shown += 'Text_Number=' + Read(Pg, 735) + '; ';
        Shown += 'Text_Boolean=' + Read(Pg, 736) + '; ';
        Shown += 'Code_0=' + Read(Pg, 737) + '; ';
        Shown += 'Code_Stored=' + Read(Pg, 738) + '; ';
        Shown += 'Code_Number=' + Read(Pg, 739) + '; ';
        Shown += 'Code_Boolean=' + Read(Pg, 740) + '; ';
        Shown += 'Bool_0=' + Read(Pg, 741) + '; ';
        Shown += 'Bool_Stored=' + Read(Pg, 742) + '; ';
        Shown += 'Date_0=' + Read(Pg, 743) + '; ';
        Shown += 'Big_0=' + Read(Pg, 744) + '; ';
        Shown += 'Time_0=' + Read(Pg, 745) + '; ';
        Shown += 'DateTime_0=' + Read(Pg, 746) + '; ';
        Shown += 'Guid_0=' + Read(Pg, 747) + '; ';
        Shown += 'Dur_0=' + Read(Pg, 748) + '; ';
        Pg.Close();
        Assert.AreEqual(
            'Text_0=equal; ' +
            'Text_Stored=error TestAssertEquals: AssertEquals for Field: ExtVariableText Expected = ''Alpha'', Actual = ''0''; ' +
            'Text_Number=equal; ' +
            'Text_Boolean=error TestAssertEquals: AssertEquals for Field: ExtVariableText Expected = ''No'', Actual = ''0''; ' +
            'Code_0=equal; ' +
            'Code_Stored=error TestAssertEquals: AssertEquals for Field: ExtVariableCode Expected = ''BETA'', Actual = ''0''; ' +
            'Code_Number=equal; ' +
            'Code_Boolean=error TestAssertEquals: AssertEquals for Field: ExtVariableCode Expected = ''NO'', Actual = ''0''; ' +
            'Bool_0=equal; ' +
            'Bool_Stored=error TestAssertEquals: AssertEquals for Field: ExtVariableBool Expected = ''Yes'', Actual = ''0''; ' +
            'Date_0=equal; ' +
            'Big_0=equal; ' +
            'Time_0=equal; ' +
            'DateTime_0=equal; ' +
            'Guid_0=equal; ' +
            'Dur_0=equal; ',
            Shown, 'Each read');
    end;

    // An Integer and an ordinal of 1000, source or property: ExtVariable.
    [Test]
    procedure ExtVariable_LongNumber()
    var
        Pg: TestPage "TP Cue Read Card";
        Shown: Text;
    begin
        Initialize();
        Store(1000);
        Pg.OpenView();
        Shown += 'Int_Value=' + Read(Pg, 749) + '; ';
        Shown += 'Int_AsInteger=' + Read(Pg, 750) + '; ';
        Shown += 'Int_Short=' + Read(Pg, 751) + '; ';
        Shown += 'Int_Text=' + Read(Pg, 752) + '; ';
        Shown += 'Int_Number=' + Read(Pg, 753) + '; ';
        Shown += 'Opt_Value=' + Read(Pg, 754) + '; ';
        Shown += 'Opt_AsInteger=' + Read(Pg, 755) + '; ';
        Shown += 'Opt_Short=' + Read(Pg, 756) + '; ';
        Shown += 'Opt_Text=' + Read(Pg, 757) + '; ';
        Shown += 'Opt_Number=' + Read(Pg, 758) + '; ';
        Shown += 'Enum_Value=' + Read(Pg, 759) + '; ';
        Shown += 'Enum_AsInteger=' + Read(Pg, 760) + '; ';
        Shown += 'Enum_Short=' + Read(Pg, 761) + '; ';
        Shown += 'Enum_Text=' + Read(Pg, 762) + '; ';
        Shown += 'Enum_Number=' + Read(Pg, 763) + '; ';
        Pg.Close();
        Assert.AreEqual(
            'Int_Value=999+; ' +
            'Int_AsInteger=1000; ' +
            'Int_Short=equal; ' +
            'Int_Text=error TestAssertEquals: AssertEquals for Field: ExtVariableInt Expected = ''1000'', Actual = ''999+''; ' +
            'Int_Number=error TestAssertEquals: AssertEquals for Field: ExtVariableInt Expected = ''1000'', Actual = ''999+''; ' +
            'Opt_Value=999+; ' +
            'Opt_AsInteger=1000; ' +
            'Opt_Short=equal; ' +
            'Opt_Text=error TestAssertEquals: AssertEquals for Field: ExtVariableOpt Expected = ''1000'', Actual = ''999+''; ' +
            'Opt_Number=error TestAssertEquals: AssertEquals for Field: ExtVariableOpt Expected = ''1000'', Actual = ''999+''; ' +
            'Enum_Value=999+; ' +
            'Enum_AsInteger=1000; ' +
            'Enum_Short=equal; ' +
            'Enum_Text=error TestAssertEquals: AssertEquals for Field: ExtVariableEnum Expected = ''1000'', Actual = ''999+''; ' +
            'Enum_Number=error TestAssertEquals: AssertEquals for Field: ExtVariableEnum Expected = ''1000'', Actual = ''999+''; ',
            Shown, 'Each read');
    end;

    local procedure Read(var Pg: TestPage "TP Cue Read Card"; Cell: Integer): Text
    var
        Shown: Text;
        Done: Boolean;
    begin
        ClearLastError();
        case (Cell - 1) div 40 of
            0:
                Done := Try1(Pg, Cell, Shown);
            1:
                Done := Try2(Pg, Cell, Shown);
            2:
                Done := Try3(Pg, Cell, Shown);
            3:
                Done := Try4(Pg, Cell, Shown);
            4:
                Done := Try5(Pg, Cell, Shown);
            5:
                Done := Try6(Pg, Cell, Shown);
            6:
                Done := Try7(Pg, Cell, Shown);
            7:
                Done := Try8(Pg, Cell, Shown);
            8:
                Done := Try9(Pg, Cell, Shown);
            9:
                Done := Try10(Pg, Cell, Shown);
            10:
                Done := Try11(Pg, Cell, Shown);
            11:
                Done := Try12(Pg, Cell, Shown);
            12:
                Done := Try13(Pg, Cell, Shown);
            13:
                Done := Try14(Pg, Cell, Shown);
            14:
                Done := Try15(Pg, Cell, Shown);
            15:
                Done := Try16(Pg, Cell, Shown);
            16:
                Done := Try17(Pg, Cell, Shown);
            17:
                Done := Try18(Pg, Cell, Shown);
            18:
                Done := Try19(Pg, Cell, Shown);
            19:
                Done := Try20(Pg, Cell, Shown);
        end;
        if Done then
            exit(Shown);
        exit('error ' + GetLastErrorCode() + ': ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure Try1(var Pg: TestPage "TP Cue Read Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            1:
                Shown := Format(Pg.VariableText.AsInteger(), 0, 9);
            2:
                Shown := Format(Pg.VariableCode.AsInteger(), 0, 9);
            3:
                Shown := Format(Pg.VariableInt.AsInteger(), 0, 9);
            4:
                Shown := Format(Pg.VariableOpt.AsInteger(), 0, 9);
            5:
                Shown := Format(Pg.VariableEnum.AsInteger(), 0, 9);
            6:
                Shown := Format(Pg.VariableDec.AsInteger(), 0, 9);
            7:
                Shown := Format(Pg.VariableBool.AsInteger(), 0, 9);
            8:
                Shown := Format(Pg.VariableDate.AsInteger(), 0, 9);
            9:
                Shown := Format(Pg.VariableBig.AsInteger(), 0, 9);
            10:
                Shown := Format(Pg.VariableTime.AsInteger(), 0, 9);
            11:
                Shown := Format(Pg.VariableDateTime.AsInteger(), 0, 9);
            12:
                Shown := Format(Pg.VariableGuid.AsInteger(), 0, 9);
            13:
                Shown := Format(Pg.VariableDur.AsInteger(), 0, 9);
            14:
                Shown := Format(Pg.VariableText.AsDecimal(), 0, 9);
            15:
                Shown := Format(Pg.VariableCode.AsDecimal(), 0, 9);
            16:
                Shown := Format(Pg.VariableInt.AsDecimal(), 0, 9);
            17:
                Shown := Format(Pg.VariableOpt.AsDecimal(), 0, 9);
            18:
                Shown := Format(Pg.VariableEnum.AsDecimal(), 0, 9);
            19:
                Shown := Format(Pg.VariableDec.AsDecimal(), 0, 9);
            20:
                Shown := Format(Pg.VariableBool.AsDecimal(), 0, 9);
            21:
                Shown := Format(Pg.VariableDate.AsDecimal(), 0, 9);
            22:
                Shown := Format(Pg.VariableBig.AsDecimal(), 0, 9);
            23:
                Shown := Format(Pg.VariableTime.AsDecimal(), 0, 9);
            24:
                Shown := Format(Pg.VariableDateTime.AsDecimal(), 0, 9);
            25:
                Shown := Format(Pg.VariableGuid.AsDecimal(), 0, 9);
            26:
                Shown := Format(Pg.VariableDur.AsDecimal(), 0, 9);
            27:
                Shown := Format(Pg.VariableText.AsBoolean(), 0, 9);
            28:
                Shown := Format(Pg.VariableCode.AsBoolean(), 0, 9);
            29:
                Shown := Format(Pg.VariableInt.AsBoolean(), 0, 9);
            30:
                Shown := Format(Pg.VariableOpt.AsBoolean(), 0, 9);
            31:
                Shown := Format(Pg.VariableEnum.AsBoolean(), 0, 9);
            32:
                Shown := Format(Pg.VariableDec.AsBoolean(), 0, 9);
            33:
                Shown := Format(Pg.VariableBool.AsBoolean(), 0, 9);
            34:
                Shown := Format(Pg.VariableDate.AsBoolean(), 0, 9);
            35:
                Shown := Format(Pg.VariableBig.AsBoolean(), 0, 9);
            36:
                Shown := Format(Pg.VariableTime.AsBoolean(), 0, 9);
            37:
                Shown := Format(Pg.VariableDateTime.AsBoolean(), 0, 9);
            38:
                Shown := Format(Pg.VariableGuid.AsBoolean(), 0, 9);
            39:
                Shown := Format(Pg.VariableDur.AsBoolean(), 0, 9);
            40:
                Shown := Format(Pg.VariableText.AsDate(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure Try2(var Pg: TestPage "TP Cue Read Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            41:
                Shown := Format(Pg.VariableCode.AsDate(), 0, 9);
            42:
                Shown := Format(Pg.VariableInt.AsDate(), 0, 9);
            43:
                Shown := Format(Pg.VariableOpt.AsDate(), 0, 9);
            44:
                Shown := Format(Pg.VariableEnum.AsDate(), 0, 9);
            45:
                Shown := Format(Pg.VariableDec.AsDate(), 0, 9);
            46:
                Shown := Format(Pg.VariableBool.AsDate(), 0, 9);
            47:
                Shown := Format(Pg.VariableDate.AsDate(), 0, 9);
            48:
                Shown := Format(Pg.VariableBig.AsDate(), 0, 9);
            49:
                Shown := Format(Pg.VariableTime.AsDate(), 0, 9);
            50:
                Shown := Format(Pg.VariableDateTime.AsDate(), 0, 9);
            51:
                Shown := Format(Pg.VariableGuid.AsDate(), 0, 9);
            52:
                Shown := Format(Pg.VariableDur.AsDate(), 0, 9);
            53:
                Shown := Format(Pg.VariableText.AsTime(), 0, 9);
            54:
                Shown := Format(Pg.VariableCode.AsTime(), 0, 9);
            55:
                Shown := Format(Pg.VariableInt.AsTime(), 0, 9);
            56:
                Shown := Format(Pg.VariableOpt.AsTime(), 0, 9);
            57:
                Shown := Format(Pg.VariableEnum.AsTime(), 0, 9);
            58:
                Shown := Format(Pg.VariableDec.AsTime(), 0, 9);
            59:
                Shown := Format(Pg.VariableBool.AsTime(), 0, 9);
            60:
                Shown := Format(Pg.VariableDate.AsTime(), 0, 9);
            61:
                Shown := Format(Pg.VariableBig.AsTime(), 0, 9);
            62:
                Shown := Format(Pg.VariableTime.AsTime(), 0, 9);
            63:
                Shown := Format(Pg.VariableDateTime.AsTime(), 0, 9);
            64:
                Shown := Format(Pg.VariableGuid.AsTime(), 0, 9);
            65:
                Shown := Format(Pg.VariableDur.AsTime(), 0, 9);
            66:
                Pg.VariableInt.AssertEquals('0');
            67:
                Pg.VariableInt.AssertEquals('1');
            68:
                Pg.VariableInt.AssertEquals(1);
            69:
                Pg.VariableInt.AssertEquals('');
            70:
                Pg.VariableOpt.AssertEquals('0');
            71:
                Pg.VariableOpt.AssertEquals('1');
            72:
                Pg.VariableOpt.AssertEquals(1);
            73:
                Pg.VariableOpt.AssertEquals('');
            74:
                Pg.VariableOpt.AssertEquals('One');
            75:
                Pg.VariableEnum.AssertEquals('0');
            76:
                Pg.VariableEnum.AssertEquals('1');
            77:
                Pg.VariableEnum.AssertEquals(1);
            78:
                Pg.VariableEnum.AssertEquals('');
            79:
                Pg.VariableEnum.AssertEquals('One');
            80:
                Pg.VariableDec.AssertEquals('0');
        end;
    end;

    [TryFunction]
    local procedure Try3(var Pg: TestPage "TP Cue Read Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            81:
                Pg.VariableDec.AssertEquals(1.5);
            82:
                Pg.VariableText.AssertEquals('0');
            83:
                Pg.VariableText.AssertEquals('Alpha');
            84:
                Pg.VariableText.AssertEquals(0);
            85:
                Pg.VariableText.AssertEquals(false);
            86:
                Pg.VariableCode.AssertEquals('0');
            87:
                Pg.VariableCode.AssertEquals('BETA');
            88:
                Pg.VariableCode.AssertEquals(0);
            89:
                Pg.VariableCode.AssertEquals(false);
            90:
                Pg.VariableBool.AssertEquals('0');
            91:
                Pg.VariableBool.AssertEquals('Yes');
            92:
                Pg.VariableDate.AssertEquals('0');
            93:
                Pg.VariableBig.AssertEquals('0');
            94:
                Pg.VariableTime.AssertEquals('0');
            95:
                Pg.VariableDateTime.AssertEquals('0');
            96:
                Pg.VariableGuid.AssertEquals('0');
            97:
                Pg.VariableDur.AssertEquals('0');
            98:
                Shown := Pg.VariableInt.Value();
            99:
                Shown := Format(Pg.VariableInt.AsInteger(), 0, 9);
            100:
                Pg.VariableInt.AssertEquals('999+');
            101:
                Pg.VariableInt.AssertEquals('1000');
            102:
                Pg.VariableInt.AssertEquals(1000);
            103:
                Shown := Pg.VariableOpt.Value();
            104:
                Shown := Format(Pg.VariableOpt.AsInteger(), 0, 9);
            105:
                Pg.VariableOpt.AssertEquals('999+');
            106:
                Pg.VariableOpt.AssertEquals('1000');
            107:
                Pg.VariableOpt.AssertEquals(1000);
            108:
                Shown := Pg.VariableEnum.Value();
            109:
                Shown := Format(Pg.VariableEnum.AsInteger(), 0, 9);
            110:
                Pg.VariableEnum.AssertEquals('999+');
            111:
                Pg.VariableEnum.AssertEquals('1000');
            112:
                Pg.VariableEnum.AssertEquals(1000);
            113:
                Shown := Format(Pg.ExpressionText.AsInteger(), 0, 9);
            114:
                Shown := Format(Pg.ExpressionCode.AsInteger(), 0, 9);
            115:
                Shown := Format(Pg.ExpressionInt.AsInteger(), 0, 9);
            116:
                Shown := Format(Pg.ExpressionOpt.AsInteger(), 0, 9);
            117:
                Shown := Format(Pg.ExpressionEnum.AsInteger(), 0, 9);
            118:
                Shown := Format(Pg.ExpressionDec.AsInteger(), 0, 9);
            119:
                Shown := Format(Pg.ExpressionBool.AsInteger(), 0, 9);
            120:
                Shown := Format(Pg.ExpressionDate.AsInteger(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure Try4(var Pg: TestPage "TP Cue Read Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            121:
                Shown := Format(Pg.ExpressionBig.AsInteger(), 0, 9);
            122:
                Shown := Format(Pg.ExpressionTime.AsInteger(), 0, 9);
            123:
                Shown := Format(Pg.ExpressionDateTime.AsInteger(), 0, 9);
            124:
                Shown := Format(Pg.ExpressionGuid.AsInteger(), 0, 9);
            125:
                Shown := Format(Pg.ExpressionDur.AsInteger(), 0, 9);
            126:
                Shown := Format(Pg.ExpressionSum.AsInteger(), 0, 9);
            127:
                Shown := Format(Pg.ExpressionText.AsDecimal(), 0, 9);
            128:
                Shown := Format(Pg.ExpressionCode.AsDecimal(), 0, 9);
            129:
                Shown := Format(Pg.ExpressionInt.AsDecimal(), 0, 9);
            130:
                Shown := Format(Pg.ExpressionOpt.AsDecimal(), 0, 9);
            131:
                Shown := Format(Pg.ExpressionEnum.AsDecimal(), 0, 9);
            132:
                Shown := Format(Pg.ExpressionDec.AsDecimal(), 0, 9);
            133:
                Shown := Format(Pg.ExpressionBool.AsDecimal(), 0, 9);
            134:
                Shown := Format(Pg.ExpressionDate.AsDecimal(), 0, 9);
            135:
                Shown := Format(Pg.ExpressionBig.AsDecimal(), 0, 9);
            136:
                Shown := Format(Pg.ExpressionTime.AsDecimal(), 0, 9);
            137:
                Shown := Format(Pg.ExpressionDateTime.AsDecimal(), 0, 9);
            138:
                Shown := Format(Pg.ExpressionGuid.AsDecimal(), 0, 9);
            139:
                Shown := Format(Pg.ExpressionDur.AsDecimal(), 0, 9);
            140:
                Shown := Format(Pg.ExpressionSum.AsDecimal(), 0, 9);
            141:
                Shown := Format(Pg.ExpressionText.AsBoolean(), 0, 9);
            142:
                Shown := Format(Pg.ExpressionCode.AsBoolean(), 0, 9);
            143:
                Shown := Format(Pg.ExpressionInt.AsBoolean(), 0, 9);
            144:
                Shown := Format(Pg.ExpressionOpt.AsBoolean(), 0, 9);
            145:
                Shown := Format(Pg.ExpressionEnum.AsBoolean(), 0, 9);
            146:
                Shown := Format(Pg.ExpressionDec.AsBoolean(), 0, 9);
            147:
                Shown := Format(Pg.ExpressionBool.AsBoolean(), 0, 9);
            148:
                Shown := Format(Pg.ExpressionDate.AsBoolean(), 0, 9);
            149:
                Shown := Format(Pg.ExpressionBig.AsBoolean(), 0, 9);
            150:
                Shown := Format(Pg.ExpressionTime.AsBoolean(), 0, 9);
            151:
                Shown := Format(Pg.ExpressionDateTime.AsBoolean(), 0, 9);
            152:
                Shown := Format(Pg.ExpressionGuid.AsBoolean(), 0, 9);
            153:
                Shown := Format(Pg.ExpressionDur.AsBoolean(), 0, 9);
            154:
                Shown := Format(Pg.ExpressionSum.AsBoolean(), 0, 9);
            155:
                Shown := Format(Pg.ExpressionText.AsDate(), 0, 9);
            156:
                Shown := Format(Pg.ExpressionCode.AsDate(), 0, 9);
            157:
                Shown := Format(Pg.ExpressionInt.AsDate(), 0, 9);
            158:
                Shown := Format(Pg.ExpressionOpt.AsDate(), 0, 9);
            159:
                Shown := Format(Pg.ExpressionEnum.AsDate(), 0, 9);
            160:
                Shown := Format(Pg.ExpressionDec.AsDate(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure Try5(var Pg: TestPage "TP Cue Read Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            161:
                Shown := Format(Pg.ExpressionBool.AsDate(), 0, 9);
            162:
                Shown := Format(Pg.ExpressionDate.AsDate(), 0, 9);
            163:
                Shown := Format(Pg.ExpressionBig.AsDate(), 0, 9);
            164:
                Shown := Format(Pg.ExpressionTime.AsDate(), 0, 9);
            165:
                Shown := Format(Pg.ExpressionDateTime.AsDate(), 0, 9);
            166:
                Shown := Format(Pg.ExpressionGuid.AsDate(), 0, 9);
            167:
                Shown := Format(Pg.ExpressionDur.AsDate(), 0, 9);
            168:
                Shown := Format(Pg.ExpressionSum.AsDate(), 0, 9);
            169:
                Shown := Format(Pg.ExpressionText.AsTime(), 0, 9);
            170:
                Shown := Format(Pg.ExpressionCode.AsTime(), 0, 9);
            171:
                Shown := Format(Pg.ExpressionInt.AsTime(), 0, 9);
            172:
                Shown := Format(Pg.ExpressionOpt.AsTime(), 0, 9);
            173:
                Shown := Format(Pg.ExpressionEnum.AsTime(), 0, 9);
            174:
                Shown := Format(Pg.ExpressionDec.AsTime(), 0, 9);
            175:
                Shown := Format(Pg.ExpressionBool.AsTime(), 0, 9);
            176:
                Shown := Format(Pg.ExpressionDate.AsTime(), 0, 9);
            177:
                Shown := Format(Pg.ExpressionBig.AsTime(), 0, 9);
            178:
                Shown := Format(Pg.ExpressionTime.AsTime(), 0, 9);
            179:
                Shown := Format(Pg.ExpressionDateTime.AsTime(), 0, 9);
            180:
                Shown := Format(Pg.ExpressionGuid.AsTime(), 0, 9);
            181:
                Shown := Format(Pg.ExpressionDur.AsTime(), 0, 9);
            182:
                Shown := Format(Pg.ExpressionSum.AsTime(), 0, 9);
            183:
                Pg.ExpressionInt.AssertEquals('0');
            184:
                Pg.ExpressionInt.AssertEquals('1');
            185:
                Pg.ExpressionInt.AssertEquals(1);
            186:
                Pg.ExpressionInt.AssertEquals('');
            187:
                Pg.ExpressionOpt.AssertEquals('0');
            188:
                Pg.ExpressionOpt.AssertEquals('1');
            189:
                Pg.ExpressionOpt.AssertEquals(1);
            190:
                Pg.ExpressionOpt.AssertEquals('');
            191:
                Pg.ExpressionOpt.AssertEquals('One');
            192:
                Pg.ExpressionEnum.AssertEquals('0');
            193:
                Pg.ExpressionEnum.AssertEquals('1');
            194:
                Pg.ExpressionEnum.AssertEquals(1);
            195:
                Pg.ExpressionEnum.AssertEquals('');
            196:
                Pg.ExpressionEnum.AssertEquals('One');
            197:
                Pg.ExpressionDec.AssertEquals('0');
            198:
                Pg.ExpressionDec.AssertEquals(1.5);
            199:
                Pg.ExpressionSum.AssertEquals('0');
            200:
                Pg.ExpressionSum.AssertEquals('1');
        end;
    end;

    [TryFunction]
    local procedure Try6(var Pg: TestPage "TP Cue Read Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            201:
                Pg.ExpressionSum.AssertEquals(1);
            202:
                Pg.ExpressionSum.AssertEquals('');
            203:
                Pg.ExpressionText.AssertEquals('0');
            204:
                Pg.ExpressionText.AssertEquals('Alpha');
            205:
                Pg.ExpressionText.AssertEquals(0);
            206:
                Pg.ExpressionText.AssertEquals(false);
            207:
                Pg.ExpressionCode.AssertEquals('0');
            208:
                Pg.ExpressionCode.AssertEquals('BETA');
            209:
                Pg.ExpressionCode.AssertEquals(0);
            210:
                Pg.ExpressionCode.AssertEquals(false);
            211:
                Pg.ExpressionBool.AssertEquals('0');
            212:
                Pg.ExpressionBool.AssertEquals('Yes');
            213:
                Pg.ExpressionDate.AssertEquals('0');
            214:
                Pg.ExpressionBig.AssertEquals('0');
            215:
                Pg.ExpressionTime.AssertEquals('0');
            216:
                Pg.ExpressionDateTime.AssertEquals('0');
            217:
                Pg.ExpressionGuid.AssertEquals('0');
            218:
                Pg.ExpressionDur.AssertEquals('0');
            219:
                Shown := Pg.ExpressionInt.Value();
            220:
                Shown := Format(Pg.ExpressionInt.AsInteger(), 0, 9);
            221:
                Pg.ExpressionInt.AssertEquals('999+');
            222:
                Pg.ExpressionInt.AssertEquals('1000');
            223:
                Pg.ExpressionInt.AssertEquals(1000);
            224:
                Shown := Pg.ExpressionOpt.Value();
            225:
                Shown := Format(Pg.ExpressionOpt.AsInteger(), 0, 9);
            226:
                Pg.ExpressionOpt.AssertEquals('999+');
            227:
                Pg.ExpressionOpt.AssertEquals('1000');
            228:
                Pg.ExpressionOpt.AssertEquals(1000);
            229:
                Shown := Pg.ExpressionEnum.Value();
            230:
                Shown := Format(Pg.ExpressionEnum.AsInteger(), 0, 9);
            231:
                Pg.ExpressionEnum.AssertEquals('999+');
            232:
                Pg.ExpressionEnum.AssertEquals('1000');
            233:
                Pg.ExpressionEnum.AssertEquals(1000);
            234:
                Shown := Pg.ExpressionSum.Value();
            235:
                Shown := Format(Pg.ExpressionSum.AsInteger(), 0, 9);
            236:
                Pg.ExpressionSum.AssertEquals('999+');
            237:
                Pg.ExpressionSum.AssertEquals('1000');
            238:
                Pg.ExpressionSum.AssertEquals(1000);
            239:
                Shown := Format(Pg.FlowFieldText.AsInteger(), 0, 9);
            240:
                Shown := Format(Pg.FlowFieldCode.AsInteger(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure Try7(var Pg: TestPage "TP Cue Read Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            241:
                Shown := Format(Pg.FlowFieldInt.AsInteger(), 0, 9);
            242:
                Shown := Format(Pg.FlowFieldOpt.AsInteger(), 0, 9);
            243:
                Shown := Format(Pg.FlowFieldEnum.AsInteger(), 0, 9);
            244:
                Shown := Format(Pg.FlowFieldDec.AsInteger(), 0, 9);
            245:
                Shown := Format(Pg.FlowFieldBool.AsInteger(), 0, 9);
            246:
                Shown := Format(Pg.FlowFieldDate.AsInteger(), 0, 9);
            247:
                Shown := Format(Pg.FlowFieldBig.AsInteger(), 0, 9);
            248:
                Shown := Format(Pg.FlowFieldTime.AsInteger(), 0, 9);
            249:
                Shown := Format(Pg.FlowFieldDateTime.AsInteger(), 0, 9);
            250:
                Shown := Format(Pg.FlowFieldGuid.AsInteger(), 0, 9);
            251:
                Shown := Format(Pg.FlowFieldDur.AsInteger(), 0, 9);
            252:
                Shown := Format(Pg.FlowFieldText.AsDecimal(), 0, 9);
            253:
                Shown := Format(Pg.FlowFieldCode.AsDecimal(), 0, 9);
            254:
                Shown := Format(Pg.FlowFieldInt.AsDecimal(), 0, 9);
            255:
                Shown := Format(Pg.FlowFieldOpt.AsDecimal(), 0, 9);
            256:
                Shown := Format(Pg.FlowFieldEnum.AsDecimal(), 0, 9);
            257:
                Shown := Format(Pg.FlowFieldDec.AsDecimal(), 0, 9);
            258:
                Shown := Format(Pg.FlowFieldBool.AsDecimal(), 0, 9);
            259:
                Shown := Format(Pg.FlowFieldDate.AsDecimal(), 0, 9);
            260:
                Shown := Format(Pg.FlowFieldBig.AsDecimal(), 0, 9);
            261:
                Shown := Format(Pg.FlowFieldTime.AsDecimal(), 0, 9);
            262:
                Shown := Format(Pg.FlowFieldDateTime.AsDecimal(), 0, 9);
            263:
                Shown := Format(Pg.FlowFieldGuid.AsDecimal(), 0, 9);
            264:
                Shown := Format(Pg.FlowFieldDur.AsDecimal(), 0, 9);
            265:
                Shown := Format(Pg.FlowFieldText.AsBoolean(), 0, 9);
            266:
                Shown := Format(Pg.FlowFieldCode.AsBoolean(), 0, 9);
            267:
                Shown := Format(Pg.FlowFieldInt.AsBoolean(), 0, 9);
            268:
                Shown := Format(Pg.FlowFieldOpt.AsBoolean(), 0, 9);
            269:
                Shown := Format(Pg.FlowFieldEnum.AsBoolean(), 0, 9);
            270:
                Shown := Format(Pg.FlowFieldDec.AsBoolean(), 0, 9);
            271:
                Shown := Format(Pg.FlowFieldBool.AsBoolean(), 0, 9);
            272:
                Shown := Format(Pg.FlowFieldDate.AsBoolean(), 0, 9);
            273:
                Shown := Format(Pg.FlowFieldBig.AsBoolean(), 0, 9);
            274:
                Shown := Format(Pg.FlowFieldTime.AsBoolean(), 0, 9);
            275:
                Shown := Format(Pg.FlowFieldDateTime.AsBoolean(), 0, 9);
            276:
                Shown := Format(Pg.FlowFieldGuid.AsBoolean(), 0, 9);
            277:
                Shown := Format(Pg.FlowFieldDur.AsBoolean(), 0, 9);
            278:
                Shown := Format(Pg.FlowFieldText.AsDate(), 0, 9);
            279:
                Shown := Format(Pg.FlowFieldCode.AsDate(), 0, 9);
            280:
                Shown := Format(Pg.FlowFieldInt.AsDate(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure Try8(var Pg: TestPage "TP Cue Read Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            281:
                Shown := Format(Pg.FlowFieldOpt.AsDate(), 0, 9);
            282:
                Shown := Format(Pg.FlowFieldEnum.AsDate(), 0, 9);
            283:
                Shown := Format(Pg.FlowFieldDec.AsDate(), 0, 9);
            284:
                Shown := Format(Pg.FlowFieldBool.AsDate(), 0, 9);
            285:
                Shown := Format(Pg.FlowFieldDate.AsDate(), 0, 9);
            286:
                Shown := Format(Pg.FlowFieldBig.AsDate(), 0, 9);
            287:
                Shown := Format(Pg.FlowFieldTime.AsDate(), 0, 9);
            288:
                Shown := Format(Pg.FlowFieldDateTime.AsDate(), 0, 9);
            289:
                Shown := Format(Pg.FlowFieldGuid.AsDate(), 0, 9);
            290:
                Shown := Format(Pg.FlowFieldDur.AsDate(), 0, 9);
            291:
                Shown := Format(Pg.FlowFieldText.AsTime(), 0, 9);
            292:
                Shown := Format(Pg.FlowFieldCode.AsTime(), 0, 9);
            293:
                Shown := Format(Pg.FlowFieldInt.AsTime(), 0, 9);
            294:
                Shown := Format(Pg.FlowFieldOpt.AsTime(), 0, 9);
            295:
                Shown := Format(Pg.FlowFieldEnum.AsTime(), 0, 9);
            296:
                Shown := Format(Pg.FlowFieldDec.AsTime(), 0, 9);
            297:
                Shown := Format(Pg.FlowFieldBool.AsTime(), 0, 9);
            298:
                Shown := Format(Pg.FlowFieldDate.AsTime(), 0, 9);
            299:
                Shown := Format(Pg.FlowFieldBig.AsTime(), 0, 9);
            300:
                Shown := Format(Pg.FlowFieldTime.AsTime(), 0, 9);
            301:
                Shown := Format(Pg.FlowFieldDateTime.AsTime(), 0, 9);
            302:
                Shown := Format(Pg.FlowFieldGuid.AsTime(), 0, 9);
            303:
                Shown := Format(Pg.FlowFieldDur.AsTime(), 0, 9);
            304:
                Pg.FlowFieldInt.AssertEquals('0');
            305:
                Pg.FlowFieldInt.AssertEquals('1');
            306:
                Pg.FlowFieldInt.AssertEquals(1);
            307:
                Pg.FlowFieldInt.AssertEquals('');
            308:
                Pg.FlowFieldOpt.AssertEquals('0');
            309:
                Pg.FlowFieldOpt.AssertEquals('1');
            310:
                Pg.FlowFieldOpt.AssertEquals(1);
            311:
                Pg.FlowFieldOpt.AssertEquals('');
            312:
                Pg.FlowFieldOpt.AssertEquals('One');
            313:
                Pg.FlowFieldEnum.AssertEquals('0');
            314:
                Pg.FlowFieldEnum.AssertEquals('1');
            315:
                Pg.FlowFieldEnum.AssertEquals(1);
            316:
                Pg.FlowFieldEnum.AssertEquals('');
            317:
                Pg.FlowFieldEnum.AssertEquals('One');
            318:
                Pg.FlowFieldDec.AssertEquals('0');
            319:
                Pg.FlowFieldDec.AssertEquals(1.5);
            320:
                Pg.FlowFieldText.AssertEquals('0');
        end;
    end;

    [TryFunction]
    local procedure Try9(var Pg: TestPage "TP Cue Read Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            321:
                Pg.FlowFieldText.AssertEquals('Alpha');
            322:
                Pg.FlowFieldText.AssertEquals(0);
            323:
                Pg.FlowFieldText.AssertEquals(false);
            324:
                Pg.FlowFieldCode.AssertEquals('0');
            325:
                Pg.FlowFieldCode.AssertEquals('BETA');
            326:
                Pg.FlowFieldCode.AssertEquals(0);
            327:
                Pg.FlowFieldCode.AssertEquals(false);
            328:
                Pg.FlowFieldBool.AssertEquals('0');
            329:
                Pg.FlowFieldBool.AssertEquals('Yes');
            330:
                Pg.FlowFieldDate.AssertEquals('0');
            331:
                Pg.FlowFieldBig.AssertEquals('0');
            332:
                Pg.FlowFieldTime.AssertEquals('0');
            333:
                Pg.FlowFieldDateTime.AssertEquals('0');
            334:
                Pg.FlowFieldGuid.AssertEquals('0');
            335:
                Pg.FlowFieldDur.AssertEquals('0');
            336:
                Shown := Pg.FlowFieldInt.Value();
            337:
                Shown := Format(Pg.FlowFieldInt.AsInteger(), 0, 9);
            338:
                Pg.FlowFieldInt.AssertEquals('999+');
            339:
                Pg.FlowFieldInt.AssertEquals('1000');
            340:
                Pg.FlowFieldInt.AssertEquals(1000);
            341:
                Shown := Pg.FlowFieldOpt.Value();
            342:
                Shown := Format(Pg.FlowFieldOpt.AsInteger(), 0, 9);
            343:
                Pg.FlowFieldOpt.AssertEquals('999+');
            344:
                Pg.FlowFieldOpt.AssertEquals('1000');
            345:
                Pg.FlowFieldOpt.AssertEquals(1000);
            346:
                Shown := Pg.FlowFieldEnum.Value();
            347:
                Shown := Format(Pg.FlowFieldEnum.AsInteger(), 0, 9);
            348:
                Pg.FlowFieldEnum.AssertEquals('999+');
            349:
                Pg.FlowFieldEnum.AssertEquals('1000');
            350:
                Pg.FlowFieldEnum.AssertEquals(1000);
            351:
                Shown := Format(Pg.HideValueText.AsInteger(), 0, 9);
            352:
                Shown := Format(Pg.HideValueCode.AsInteger(), 0, 9);
            353:
                Shown := Format(Pg.HideValueInt.AsInteger(), 0, 9);
            354:
                Shown := Format(Pg.HideValueOpt.AsInteger(), 0, 9);
            355:
                Shown := Format(Pg.HideValueEnum.AsInteger(), 0, 9);
            356:
                Shown := Format(Pg.HideValueDec.AsInteger(), 0, 9);
            357:
                Shown := Format(Pg.HideValueBool.AsInteger(), 0, 9);
            358:
                Shown := Format(Pg.HideValueDate.AsInteger(), 0, 9);
            359:
                Shown := Format(Pg.HideValueBig.AsInteger(), 0, 9);
            360:
                Shown := Format(Pg.HideValueTime.AsInteger(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure Try10(var Pg: TestPage "TP Cue Read Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            361:
                Shown := Format(Pg.HideValueDateTime.AsInteger(), 0, 9);
            362:
                Shown := Format(Pg.HideValueGuid.AsInteger(), 0, 9);
            363:
                Shown := Format(Pg.HideValueDur.AsInteger(), 0, 9);
            364:
                Shown := Format(Pg.HideValueText.AsDecimal(), 0, 9);
            365:
                Shown := Format(Pg.HideValueCode.AsDecimal(), 0, 9);
            366:
                Shown := Format(Pg.HideValueInt.AsDecimal(), 0, 9);
            367:
                Shown := Format(Pg.HideValueOpt.AsDecimal(), 0, 9);
            368:
                Shown := Format(Pg.HideValueEnum.AsDecimal(), 0, 9);
            369:
                Shown := Format(Pg.HideValueDec.AsDecimal(), 0, 9);
            370:
                Shown := Format(Pg.HideValueBool.AsDecimal(), 0, 9);
            371:
                Shown := Format(Pg.HideValueDate.AsDecimal(), 0, 9);
            372:
                Shown := Format(Pg.HideValueBig.AsDecimal(), 0, 9);
            373:
                Shown := Format(Pg.HideValueTime.AsDecimal(), 0, 9);
            374:
                Shown := Format(Pg.HideValueDateTime.AsDecimal(), 0, 9);
            375:
                Shown := Format(Pg.HideValueGuid.AsDecimal(), 0, 9);
            376:
                Shown := Format(Pg.HideValueDur.AsDecimal(), 0, 9);
            377:
                Shown := Format(Pg.HideValueText.AsBoolean(), 0, 9);
            378:
                Shown := Format(Pg.HideValueCode.AsBoolean(), 0, 9);
            379:
                Shown := Format(Pg.HideValueInt.AsBoolean(), 0, 9);
            380:
                Shown := Format(Pg.HideValueOpt.AsBoolean(), 0, 9);
            381:
                Shown := Format(Pg.HideValueEnum.AsBoolean(), 0, 9);
            382:
                Shown := Format(Pg.HideValueDec.AsBoolean(), 0, 9);
            383:
                Shown := Format(Pg.HideValueBool.AsBoolean(), 0, 9);
            384:
                Shown := Format(Pg.HideValueDate.AsBoolean(), 0, 9);
            385:
                Shown := Format(Pg.HideValueBig.AsBoolean(), 0, 9);
            386:
                Shown := Format(Pg.HideValueTime.AsBoolean(), 0, 9);
            387:
                Shown := Format(Pg.HideValueDateTime.AsBoolean(), 0, 9);
            388:
                Shown := Format(Pg.HideValueGuid.AsBoolean(), 0, 9);
            389:
                Shown := Format(Pg.HideValueDur.AsBoolean(), 0, 9);
            390:
                Shown := Format(Pg.HideValueText.AsDate(), 0, 9);
            391:
                Shown := Format(Pg.HideValueCode.AsDate(), 0, 9);
            392:
                Shown := Format(Pg.HideValueInt.AsDate(), 0, 9);
            393:
                Shown := Format(Pg.HideValueOpt.AsDate(), 0, 9);
            394:
                Shown := Format(Pg.HideValueEnum.AsDate(), 0, 9);
            395:
                Shown := Format(Pg.HideValueDec.AsDate(), 0, 9);
            396:
                Shown := Format(Pg.HideValueBool.AsDate(), 0, 9);
            397:
                Shown := Format(Pg.HideValueDate.AsDate(), 0, 9);
            398:
                Shown := Format(Pg.HideValueBig.AsDate(), 0, 9);
            399:
                Shown := Format(Pg.HideValueTime.AsDate(), 0, 9);
            400:
                Shown := Format(Pg.HideValueDateTime.AsDate(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure Try11(var Pg: TestPage "TP Cue Read Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            401:
                Shown := Format(Pg.HideValueGuid.AsDate(), 0, 9);
            402:
                Shown := Format(Pg.HideValueDur.AsDate(), 0, 9);
            403:
                Shown := Format(Pg.HideValueText.AsTime(), 0, 9);
            404:
                Shown := Format(Pg.HideValueCode.AsTime(), 0, 9);
            405:
                Shown := Format(Pg.HideValueInt.AsTime(), 0, 9);
            406:
                Shown := Format(Pg.HideValueOpt.AsTime(), 0, 9);
            407:
                Shown := Format(Pg.HideValueEnum.AsTime(), 0, 9);
            408:
                Shown := Format(Pg.HideValueDec.AsTime(), 0, 9);
            409:
                Shown := Format(Pg.HideValueBool.AsTime(), 0, 9);
            410:
                Shown := Format(Pg.HideValueDate.AsTime(), 0, 9);
            411:
                Shown := Format(Pg.HideValueBig.AsTime(), 0, 9);
            412:
                Shown := Format(Pg.HideValueTime.AsTime(), 0, 9);
            413:
                Shown := Format(Pg.HideValueDateTime.AsTime(), 0, 9);
            414:
                Shown := Format(Pg.HideValueGuid.AsTime(), 0, 9);
            415:
                Shown := Format(Pg.HideValueDur.AsTime(), 0, 9);
            416:
                Pg.HideValueInt.AssertEquals('0');
            417:
                Pg.HideValueInt.AssertEquals('1');
            418:
                Pg.HideValueInt.AssertEquals(1);
            419:
                Pg.HideValueInt.AssertEquals('');
            420:
                Pg.HideValueOpt.AssertEquals('0');
            421:
                Pg.HideValueOpt.AssertEquals('1');
            422:
                Pg.HideValueOpt.AssertEquals(1);
            423:
                Pg.HideValueOpt.AssertEquals('');
            424:
                Pg.HideValueOpt.AssertEquals('One');
            425:
                Pg.HideValueEnum.AssertEquals('0');
            426:
                Pg.HideValueEnum.AssertEquals('1');
            427:
                Pg.HideValueEnum.AssertEquals(1);
            428:
                Pg.HideValueEnum.AssertEquals('');
            429:
                Pg.HideValueEnum.AssertEquals('One');
            430:
                Pg.HideValueDec.AssertEquals('0');
            431:
                Pg.HideValueDec.AssertEquals(1.5);
            432:
                Pg.HideValueText.AssertEquals('0');
            433:
                Pg.HideValueText.AssertEquals('Alpha');
            434:
                Pg.HideValueText.AssertEquals(0);
            435:
                Pg.HideValueText.AssertEquals(false);
            436:
                Pg.HideValueCode.AssertEquals('0');
            437:
                Pg.HideValueCode.AssertEquals('BETA');
            438:
                Pg.HideValueCode.AssertEquals(0);
            439:
                Pg.HideValueCode.AssertEquals(false);
            440:
                Pg.HideValueBool.AssertEquals('0');
        end;
    end;

    [TryFunction]
    local procedure Try12(var Pg: TestPage "TP Cue Read Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            441:
                Pg.HideValueBool.AssertEquals('Yes');
            442:
                Pg.HideValueDate.AssertEquals('0');
            443:
                Pg.HideValueBig.AssertEquals('0');
            444:
                Pg.HideValueTime.AssertEquals('0');
            445:
                Pg.HideValueDateTime.AssertEquals('0');
            446:
                Pg.HideValueGuid.AssertEquals('0');
            447:
                Pg.HideValueDur.AssertEquals('0');
            448:
                Shown := Pg.HideValueInt.Value();
            449:
                Shown := Format(Pg.HideValueInt.AsInteger(), 0, 9);
            450:
                Pg.HideValueInt.AssertEquals('999+');
            451:
                Pg.HideValueInt.AssertEquals('1000');
            452:
                Pg.HideValueInt.AssertEquals(1000);
            453:
                Shown := Pg.HideValueOpt.Value();
            454:
                Shown := Format(Pg.HideValueOpt.AsInteger(), 0, 9);
            455:
                Pg.HideValueOpt.AssertEquals('999+');
            456:
                Pg.HideValueOpt.AssertEquals('1000');
            457:
                Pg.HideValueOpt.AssertEquals(1000);
            458:
                Shown := Pg.HideValueEnum.Value();
            459:
                Shown := Format(Pg.HideValueEnum.AsInteger(), 0, 9);
            460:
                Pg.HideValueEnum.AssertEquals('999+');
            461:
                Pg.HideValueEnum.AssertEquals('1000');
            462:
                Pg.HideValueEnum.AssertEquals(1000);
            463:
                Shown := Format(Pg.FormatInt.AsInteger(), 0, 9);
            464:
                Shown := Format(Pg.FormatIntAuto.AsInteger(), 0, 9);
            465:
                Shown := Format(Pg.FormatIntFld.AsInteger(), 0, 9);
            466:
                Shown := Format(Pg.FormatOpt.AsInteger(), 0, 9);
            467:
                Shown := Format(Pg.FormatDec.AsInteger(), 0, 9);
            468:
                Shown := Format(Pg.FormatDecPlaces.AsInteger(), 0, 9);
            469:
                Shown := Format(Pg.FormatBig.AsInteger(), 0, 9);
            470:
                Shown := Format(Pg.FormatInt.AsDecimal(), 0, 9);
            471:
                Shown := Format(Pg.FormatIntAuto.AsDecimal(), 0, 9);
            472:
                Shown := Format(Pg.FormatIntFld.AsDecimal(), 0, 9);
            473:
                Shown := Format(Pg.FormatOpt.AsDecimal(), 0, 9);
            474:
                Shown := Format(Pg.FormatDec.AsDecimal(), 0, 9);
            475:
                Shown := Format(Pg.FormatDecPlaces.AsDecimal(), 0, 9);
            476:
                Shown := Format(Pg.FormatBig.AsDecimal(), 0, 9);
            477:
                Shown := Format(Pg.FormatInt.AsBoolean(), 0, 9);
            478:
                Shown := Format(Pg.FormatIntAuto.AsBoolean(), 0, 9);
            479:
                Shown := Format(Pg.FormatIntFld.AsBoolean(), 0, 9);
            480:
                Shown := Format(Pg.FormatOpt.AsBoolean(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure Try13(var Pg: TestPage "TP Cue Read Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            481:
                Shown := Format(Pg.FormatDec.AsBoolean(), 0, 9);
            482:
                Shown := Format(Pg.FormatDecPlaces.AsBoolean(), 0, 9);
            483:
                Shown := Format(Pg.FormatBig.AsBoolean(), 0, 9);
            484:
                Shown := Format(Pg.FormatInt.AsDate(), 0, 9);
            485:
                Shown := Format(Pg.FormatIntAuto.AsDate(), 0, 9);
            486:
                Shown := Format(Pg.FormatIntFld.AsDate(), 0, 9);
            487:
                Shown := Format(Pg.FormatOpt.AsDate(), 0, 9);
            488:
                Shown := Format(Pg.FormatDec.AsDate(), 0, 9);
            489:
                Shown := Format(Pg.FormatDecPlaces.AsDate(), 0, 9);
            490:
                Shown := Format(Pg.FormatBig.AsDate(), 0, 9);
            491:
                Shown := Format(Pg.FormatInt.AsTime(), 0, 9);
            492:
                Shown := Format(Pg.FormatIntAuto.AsTime(), 0, 9);
            493:
                Shown := Format(Pg.FormatIntFld.AsTime(), 0, 9);
            494:
                Shown := Format(Pg.FormatOpt.AsTime(), 0, 9);
            495:
                Shown := Format(Pg.FormatDec.AsTime(), 0, 9);
            496:
                Shown := Format(Pg.FormatDecPlaces.AsTime(), 0, 9);
            497:
                Shown := Format(Pg.FormatBig.AsTime(), 0, 9);
            498:
                Pg.FormatInt.AssertEquals('0');
            499:
                Pg.FormatInt.AssertEquals('1');
            500:
                Pg.FormatInt.AssertEquals(1);
            501:
                Pg.FormatInt.AssertEquals('');
            502:
                Pg.FormatIntAuto.AssertEquals('0');
            503:
                Pg.FormatIntAuto.AssertEquals('1');
            504:
                Pg.FormatIntAuto.AssertEquals(1);
            505:
                Pg.FormatIntAuto.AssertEquals('');
            506:
                Pg.FormatIntFld.AssertEquals('0');
            507:
                Pg.FormatIntFld.AssertEquals('1');
            508:
                Pg.FormatIntFld.AssertEquals(1);
            509:
                Pg.FormatIntFld.AssertEquals('');
            510:
                Pg.FormatOpt.AssertEquals('0');
            511:
                Pg.FormatOpt.AssertEquals('1');
            512:
                Pg.FormatOpt.AssertEquals(1);
            513:
                Pg.FormatOpt.AssertEquals('');
            514:
                Pg.FormatOpt.AssertEquals('One');
            515:
                Pg.FormatDec.AssertEquals('0');
            516:
                Pg.FormatDec.AssertEquals(1.5);
            517:
                Pg.FormatDecPlaces.AssertEquals('0');
            518:
                Pg.FormatDecPlaces.AssertEquals(1.5);
            519:
                Pg.FormatBig.AssertEquals('0');
            520:
                Shown := Pg.FormatInt.Value();
        end;
    end;

    [TryFunction]
    local procedure Try14(var Pg: TestPage "TP Cue Read Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            521:
                Shown := Format(Pg.FormatInt.AsInteger(), 0, 9);
            522:
                Pg.FormatInt.AssertEquals('999+');
            523:
                Pg.FormatInt.AssertEquals('1000');
            524:
                Pg.FormatInt.AssertEquals(1000);
            525:
                Shown := Pg.FormatIntAuto.Value();
            526:
                Shown := Format(Pg.FormatIntAuto.AsInteger(), 0, 9);
            527:
                Pg.FormatIntAuto.AssertEquals('999+');
            528:
                Pg.FormatIntAuto.AssertEquals('1000');
            529:
                Pg.FormatIntAuto.AssertEquals(1000);
            530:
                Shown := Pg.FormatIntFld.Value();
            531:
                Shown := Format(Pg.FormatIntFld.AsInteger(), 0, 9);
            532:
                Pg.FormatIntFld.AssertEquals('999+');
            533:
                Pg.FormatIntFld.AssertEquals('1000');
            534:
                Pg.FormatIntFld.AssertEquals(1000);
            535:
                Shown := Pg.FormatOpt.Value();
            536:
                Shown := Format(Pg.FormatOpt.AsInteger(), 0, 9);
            537:
                Pg.FormatOpt.AssertEquals('999+');
            538:
                Pg.FormatOpt.AssertEquals('1000');
            539:
                Pg.FormatOpt.AssertEquals(1000);
            540:
                Shown := Format(Pg.ExtFieldText.AsInteger(), 0, 9);
            541:
                Shown := Format(Pg.ExtFieldCode.AsInteger(), 0, 9);
            542:
                Shown := Format(Pg.ExtFieldInt.AsInteger(), 0, 9);
            543:
                Shown := Format(Pg.ExtFieldOpt.AsInteger(), 0, 9);
            544:
                Shown := Format(Pg.ExtFieldEnum.AsInteger(), 0, 9);
            545:
                Shown := Format(Pg.ExtFieldDec.AsInteger(), 0, 9);
            546:
                Shown := Format(Pg.ExtFieldBool.AsInteger(), 0, 9);
            547:
                Shown := Format(Pg.ExtFieldDate.AsInteger(), 0, 9);
            548:
                Shown := Format(Pg.ExtFieldBig.AsInteger(), 0, 9);
            549:
                Shown := Format(Pg.ExtFieldTime.AsInteger(), 0, 9);
            550:
                Shown := Format(Pg.ExtFieldDateTime.AsInteger(), 0, 9);
            551:
                Shown := Format(Pg.ExtFieldGuid.AsInteger(), 0, 9);
            552:
                Shown := Format(Pg.ExtFieldDur.AsInteger(), 0, 9);
            553:
                Shown := Format(Pg.ExtFieldText.AsDecimal(), 0, 9);
            554:
                Shown := Format(Pg.ExtFieldCode.AsDecimal(), 0, 9);
            555:
                Shown := Format(Pg.ExtFieldInt.AsDecimal(), 0, 9);
            556:
                Shown := Format(Pg.ExtFieldOpt.AsDecimal(), 0, 9);
            557:
                Shown := Format(Pg.ExtFieldEnum.AsDecimal(), 0, 9);
            558:
                Shown := Format(Pg.ExtFieldDec.AsDecimal(), 0, 9);
            559:
                Shown := Format(Pg.ExtFieldBool.AsDecimal(), 0, 9);
            560:
                Shown := Format(Pg.ExtFieldDate.AsDecimal(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure Try15(var Pg: TestPage "TP Cue Read Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            561:
                Shown := Format(Pg.ExtFieldBig.AsDecimal(), 0, 9);
            562:
                Shown := Format(Pg.ExtFieldTime.AsDecimal(), 0, 9);
            563:
                Shown := Format(Pg.ExtFieldDateTime.AsDecimal(), 0, 9);
            564:
                Shown := Format(Pg.ExtFieldGuid.AsDecimal(), 0, 9);
            565:
                Shown := Format(Pg.ExtFieldDur.AsDecimal(), 0, 9);
            566:
                Shown := Format(Pg.ExtFieldText.AsBoolean(), 0, 9);
            567:
                Shown := Format(Pg.ExtFieldCode.AsBoolean(), 0, 9);
            568:
                Shown := Format(Pg.ExtFieldInt.AsBoolean(), 0, 9);
            569:
                Shown := Format(Pg.ExtFieldOpt.AsBoolean(), 0, 9);
            570:
                Shown := Format(Pg.ExtFieldEnum.AsBoolean(), 0, 9);
            571:
                Shown := Format(Pg.ExtFieldDec.AsBoolean(), 0, 9);
            572:
                Shown := Format(Pg.ExtFieldBool.AsBoolean(), 0, 9);
            573:
                Shown := Format(Pg.ExtFieldDate.AsBoolean(), 0, 9);
            574:
                Shown := Format(Pg.ExtFieldBig.AsBoolean(), 0, 9);
            575:
                Shown := Format(Pg.ExtFieldTime.AsBoolean(), 0, 9);
            576:
                Shown := Format(Pg.ExtFieldDateTime.AsBoolean(), 0, 9);
            577:
                Shown := Format(Pg.ExtFieldGuid.AsBoolean(), 0, 9);
            578:
                Shown := Format(Pg.ExtFieldDur.AsBoolean(), 0, 9);
            579:
                Shown := Format(Pg.ExtFieldText.AsDate(), 0, 9);
            580:
                Shown := Format(Pg.ExtFieldCode.AsDate(), 0, 9);
            581:
                Shown := Format(Pg.ExtFieldInt.AsDate(), 0, 9);
            582:
                Shown := Format(Pg.ExtFieldOpt.AsDate(), 0, 9);
            583:
                Shown := Format(Pg.ExtFieldEnum.AsDate(), 0, 9);
            584:
                Shown := Format(Pg.ExtFieldDec.AsDate(), 0, 9);
            585:
                Shown := Format(Pg.ExtFieldBool.AsDate(), 0, 9);
            586:
                Shown := Format(Pg.ExtFieldDate.AsDate(), 0, 9);
            587:
                Shown := Format(Pg.ExtFieldBig.AsDate(), 0, 9);
            588:
                Shown := Format(Pg.ExtFieldTime.AsDate(), 0, 9);
            589:
                Shown := Format(Pg.ExtFieldDateTime.AsDate(), 0, 9);
            590:
                Shown := Format(Pg.ExtFieldGuid.AsDate(), 0, 9);
            591:
                Shown := Format(Pg.ExtFieldDur.AsDate(), 0, 9);
            592:
                Shown := Format(Pg.ExtFieldText.AsTime(), 0, 9);
            593:
                Shown := Format(Pg.ExtFieldCode.AsTime(), 0, 9);
            594:
                Shown := Format(Pg.ExtFieldInt.AsTime(), 0, 9);
            595:
                Shown := Format(Pg.ExtFieldOpt.AsTime(), 0, 9);
            596:
                Shown := Format(Pg.ExtFieldEnum.AsTime(), 0, 9);
            597:
                Shown := Format(Pg.ExtFieldDec.AsTime(), 0, 9);
            598:
                Shown := Format(Pg.ExtFieldBool.AsTime(), 0, 9);
            599:
                Shown := Format(Pg.ExtFieldDate.AsTime(), 0, 9);
            600:
                Shown := Format(Pg.ExtFieldBig.AsTime(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure Try16(var Pg: TestPage "TP Cue Read Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            601:
                Shown := Format(Pg.ExtFieldTime.AsTime(), 0, 9);
            602:
                Shown := Format(Pg.ExtFieldDateTime.AsTime(), 0, 9);
            603:
                Shown := Format(Pg.ExtFieldGuid.AsTime(), 0, 9);
            604:
                Shown := Format(Pg.ExtFieldDur.AsTime(), 0, 9);
            605:
                Pg.ExtFieldInt.AssertEquals('0');
            606:
                Pg.ExtFieldInt.AssertEquals('1');
            607:
                Pg.ExtFieldInt.AssertEquals(1);
            608:
                Pg.ExtFieldInt.AssertEquals('');
            609:
                Pg.ExtFieldOpt.AssertEquals('0');
            610:
                Pg.ExtFieldOpt.AssertEquals('1');
            611:
                Pg.ExtFieldOpt.AssertEquals(1);
            612:
                Pg.ExtFieldOpt.AssertEquals('');
            613:
                Pg.ExtFieldOpt.AssertEquals('One');
            614:
                Pg.ExtFieldEnum.AssertEquals('0');
            615:
                Pg.ExtFieldEnum.AssertEquals('1');
            616:
                Pg.ExtFieldEnum.AssertEquals(1);
            617:
                Pg.ExtFieldEnum.AssertEquals('');
            618:
                Pg.ExtFieldEnum.AssertEquals('One');
            619:
                Pg.ExtFieldDec.AssertEquals('0');
            620:
                Pg.ExtFieldDec.AssertEquals(1.5);
            621:
                Pg.ExtFieldText.AssertEquals('0');
            622:
                Pg.ExtFieldText.AssertEquals('Alpha');
            623:
                Pg.ExtFieldText.AssertEquals(0);
            624:
                Pg.ExtFieldText.AssertEquals(false);
            625:
                Pg.ExtFieldCode.AssertEquals('0');
            626:
                Pg.ExtFieldCode.AssertEquals('BETA');
            627:
                Pg.ExtFieldCode.AssertEquals(0);
            628:
                Pg.ExtFieldCode.AssertEquals(false);
            629:
                Pg.ExtFieldBool.AssertEquals('0');
            630:
                Pg.ExtFieldBool.AssertEquals('Yes');
            631:
                Pg.ExtFieldDate.AssertEquals('0');
            632:
                Pg.ExtFieldBig.AssertEquals('0');
            633:
                Pg.ExtFieldTime.AssertEquals('0');
            634:
                Pg.ExtFieldDateTime.AssertEquals('0');
            635:
                Pg.ExtFieldGuid.AssertEquals('0');
            636:
                Pg.ExtFieldDur.AssertEquals('0');
            637:
                Shown := Pg.ExtFieldInt.Value();
            638:
                Shown := Format(Pg.ExtFieldInt.AsInteger(), 0, 9);
            639:
                Pg.ExtFieldInt.AssertEquals('999+');
            640:
                Pg.ExtFieldInt.AssertEquals('1000');
        end;
    end;

    [TryFunction]
    local procedure Try17(var Pg: TestPage "TP Cue Read Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            641:
                Pg.ExtFieldInt.AssertEquals(1000);
            642:
                Shown := Pg.ExtFieldOpt.Value();
            643:
                Shown := Format(Pg.ExtFieldOpt.AsInteger(), 0, 9);
            644:
                Pg.ExtFieldOpt.AssertEquals('999+');
            645:
                Pg.ExtFieldOpt.AssertEquals('1000');
            646:
                Pg.ExtFieldOpt.AssertEquals(1000);
            647:
                Shown := Pg.ExtFieldEnum.Value();
            648:
                Shown := Format(Pg.ExtFieldEnum.AsInteger(), 0, 9);
            649:
                Pg.ExtFieldEnum.AssertEquals('999+');
            650:
                Pg.ExtFieldEnum.AssertEquals('1000');
            651:
                Pg.ExtFieldEnum.AssertEquals(1000);
            652:
                Shown := Format(Pg.ExtVariableText.AsInteger(), 0, 9);
            653:
                Shown := Format(Pg.ExtVariableCode.AsInteger(), 0, 9);
            654:
                Shown := Format(Pg.ExtVariableInt.AsInteger(), 0, 9);
            655:
                Shown := Format(Pg.ExtVariableOpt.AsInteger(), 0, 9);
            656:
                Shown := Format(Pg.ExtVariableEnum.AsInteger(), 0, 9);
            657:
                Shown := Format(Pg.ExtVariableDec.AsInteger(), 0, 9);
            658:
                Shown := Format(Pg.ExtVariableBool.AsInteger(), 0, 9);
            659:
                Shown := Format(Pg.ExtVariableDate.AsInteger(), 0, 9);
            660:
                Shown := Format(Pg.ExtVariableBig.AsInteger(), 0, 9);
            661:
                Shown := Format(Pg.ExtVariableTime.AsInteger(), 0, 9);
            662:
                Shown := Format(Pg.ExtVariableDateTime.AsInteger(), 0, 9);
            663:
                Shown := Format(Pg.ExtVariableGuid.AsInteger(), 0, 9);
            664:
                Shown := Format(Pg.ExtVariableDur.AsInteger(), 0, 9);
            665:
                Shown := Format(Pg.ExtVariableText.AsDecimal(), 0, 9);
            666:
                Shown := Format(Pg.ExtVariableCode.AsDecimal(), 0, 9);
            667:
                Shown := Format(Pg.ExtVariableInt.AsDecimal(), 0, 9);
            668:
                Shown := Format(Pg.ExtVariableOpt.AsDecimal(), 0, 9);
            669:
                Shown := Format(Pg.ExtVariableEnum.AsDecimal(), 0, 9);
            670:
                Shown := Format(Pg.ExtVariableDec.AsDecimal(), 0, 9);
            671:
                Shown := Format(Pg.ExtVariableBool.AsDecimal(), 0, 9);
            672:
                Shown := Format(Pg.ExtVariableDate.AsDecimal(), 0, 9);
            673:
                Shown := Format(Pg.ExtVariableBig.AsDecimal(), 0, 9);
            674:
                Shown := Format(Pg.ExtVariableTime.AsDecimal(), 0, 9);
            675:
                Shown := Format(Pg.ExtVariableDateTime.AsDecimal(), 0, 9);
            676:
                Shown := Format(Pg.ExtVariableGuid.AsDecimal(), 0, 9);
            677:
                Shown := Format(Pg.ExtVariableDur.AsDecimal(), 0, 9);
            678:
                Shown := Format(Pg.ExtVariableText.AsBoolean(), 0, 9);
            679:
                Shown := Format(Pg.ExtVariableCode.AsBoolean(), 0, 9);
            680:
                Shown := Format(Pg.ExtVariableInt.AsBoolean(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure Try18(var Pg: TestPage "TP Cue Read Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            681:
                Shown := Format(Pg.ExtVariableOpt.AsBoolean(), 0, 9);
            682:
                Shown := Format(Pg.ExtVariableEnum.AsBoolean(), 0, 9);
            683:
                Shown := Format(Pg.ExtVariableDec.AsBoolean(), 0, 9);
            684:
                Shown := Format(Pg.ExtVariableBool.AsBoolean(), 0, 9);
            685:
                Shown := Format(Pg.ExtVariableDate.AsBoolean(), 0, 9);
            686:
                Shown := Format(Pg.ExtVariableBig.AsBoolean(), 0, 9);
            687:
                Shown := Format(Pg.ExtVariableTime.AsBoolean(), 0, 9);
            688:
                Shown := Format(Pg.ExtVariableDateTime.AsBoolean(), 0, 9);
            689:
                Shown := Format(Pg.ExtVariableGuid.AsBoolean(), 0, 9);
            690:
                Shown := Format(Pg.ExtVariableDur.AsBoolean(), 0, 9);
            691:
                Shown := Format(Pg.ExtVariableText.AsDate(), 0, 9);
            692:
                Shown := Format(Pg.ExtVariableCode.AsDate(), 0, 9);
            693:
                Shown := Format(Pg.ExtVariableInt.AsDate(), 0, 9);
            694:
                Shown := Format(Pg.ExtVariableOpt.AsDate(), 0, 9);
            695:
                Shown := Format(Pg.ExtVariableEnum.AsDate(), 0, 9);
            696:
                Shown := Format(Pg.ExtVariableDec.AsDate(), 0, 9);
            697:
                Shown := Format(Pg.ExtVariableBool.AsDate(), 0, 9);
            698:
                Shown := Format(Pg.ExtVariableDate.AsDate(), 0, 9);
            699:
                Shown := Format(Pg.ExtVariableBig.AsDate(), 0, 9);
            700:
                Shown := Format(Pg.ExtVariableTime.AsDate(), 0, 9);
            701:
                Shown := Format(Pg.ExtVariableDateTime.AsDate(), 0, 9);
            702:
                Shown := Format(Pg.ExtVariableGuid.AsDate(), 0, 9);
            703:
                Shown := Format(Pg.ExtVariableDur.AsDate(), 0, 9);
            704:
                Shown := Format(Pg.ExtVariableText.AsTime(), 0, 9);
            705:
                Shown := Format(Pg.ExtVariableCode.AsTime(), 0, 9);
            706:
                Shown := Format(Pg.ExtVariableInt.AsTime(), 0, 9);
            707:
                Shown := Format(Pg.ExtVariableOpt.AsTime(), 0, 9);
            708:
                Shown := Format(Pg.ExtVariableEnum.AsTime(), 0, 9);
            709:
                Shown := Format(Pg.ExtVariableDec.AsTime(), 0, 9);
            710:
                Shown := Format(Pg.ExtVariableBool.AsTime(), 0, 9);
            711:
                Shown := Format(Pg.ExtVariableDate.AsTime(), 0, 9);
            712:
                Shown := Format(Pg.ExtVariableBig.AsTime(), 0, 9);
            713:
                Shown := Format(Pg.ExtVariableTime.AsTime(), 0, 9);
            714:
                Shown := Format(Pg.ExtVariableDateTime.AsTime(), 0, 9);
            715:
                Shown := Format(Pg.ExtVariableGuid.AsTime(), 0, 9);
            716:
                Shown := Format(Pg.ExtVariableDur.AsTime(), 0, 9);
            717:
                Pg.ExtVariableInt.AssertEquals('0');
            718:
                Pg.ExtVariableInt.AssertEquals('1');
            719:
                Pg.ExtVariableInt.AssertEquals(1);
            720:
                Pg.ExtVariableInt.AssertEquals('');
        end;
    end;

    [TryFunction]
    local procedure Try19(var Pg: TestPage "TP Cue Read Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            721:
                Pg.ExtVariableOpt.AssertEquals('0');
            722:
                Pg.ExtVariableOpt.AssertEquals('1');
            723:
                Pg.ExtVariableOpt.AssertEquals(1);
            724:
                Pg.ExtVariableOpt.AssertEquals('');
            725:
                Pg.ExtVariableOpt.AssertEquals('One');
            726:
                Pg.ExtVariableEnum.AssertEquals('0');
            727:
                Pg.ExtVariableEnum.AssertEquals('1');
            728:
                Pg.ExtVariableEnum.AssertEquals(1);
            729:
                Pg.ExtVariableEnum.AssertEquals('');
            730:
                Pg.ExtVariableEnum.AssertEquals('One');
            731:
                Pg.ExtVariableDec.AssertEquals('0');
            732:
                Pg.ExtVariableDec.AssertEquals(1.5);
            733:
                Pg.ExtVariableText.AssertEquals('0');
            734:
                Pg.ExtVariableText.AssertEquals('Alpha');
            735:
                Pg.ExtVariableText.AssertEquals(0);
            736:
                Pg.ExtVariableText.AssertEquals(false);
            737:
                Pg.ExtVariableCode.AssertEquals('0');
            738:
                Pg.ExtVariableCode.AssertEquals('BETA');
            739:
                Pg.ExtVariableCode.AssertEquals(0);
            740:
                Pg.ExtVariableCode.AssertEquals(false);
            741:
                Pg.ExtVariableBool.AssertEquals('0');
            742:
                Pg.ExtVariableBool.AssertEquals('Yes');
            743:
                Pg.ExtVariableDate.AssertEquals('0');
            744:
                Pg.ExtVariableBig.AssertEquals('0');
            745:
                Pg.ExtVariableTime.AssertEquals('0');
            746:
                Pg.ExtVariableDateTime.AssertEquals('0');
            747:
                Pg.ExtVariableGuid.AssertEquals('0');
            748:
                Pg.ExtVariableDur.AssertEquals('0');
            749:
                Shown := Pg.ExtVariableInt.Value();
            750:
                Shown := Format(Pg.ExtVariableInt.AsInteger(), 0, 9);
            751:
                Pg.ExtVariableInt.AssertEquals('999+');
            752:
                Pg.ExtVariableInt.AssertEquals('1000');
            753:
                Pg.ExtVariableInt.AssertEquals(1000);
            754:
                Shown := Pg.ExtVariableOpt.Value();
            755:
                Shown := Format(Pg.ExtVariableOpt.AsInteger(), 0, 9);
            756:
                Pg.ExtVariableOpt.AssertEquals('999+');
            757:
                Pg.ExtVariableOpt.AssertEquals('1000');
            758:
                Pg.ExtVariableOpt.AssertEquals(1000);
            759:
                Shown := Pg.ExtVariableEnum.Value();
            760:
                Shown := Format(Pg.ExtVariableEnum.AsInteger(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure Try20(var Pg: TestPage "TP Cue Read Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            761:
                Pg.ExtVariableEnum.AssertEquals('999+');
            762:
                Pg.ExtVariableEnum.AssertEquals('1000');
            763:
                Pg.ExtVariableEnum.AssertEquals(1000);
        end;
    end;
}
