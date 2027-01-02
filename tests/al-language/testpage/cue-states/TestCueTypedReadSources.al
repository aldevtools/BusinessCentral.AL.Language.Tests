// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/
//   dev-itpro/developer/methods-auto/testfield/testfield-assertequals-method (and Value, AsInteger, AsDecimal, AsBoolean, AsDate, AsTime)
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Assert; BC versions: 27.5+
//
// Area: the typed reads and AssertEquals of a control in a cuegroup of a Card on a stored row, by what the control shows: a page variable,
// an expression, a FlowField, a field or a variable of a page extension, a field with HideValue and one with a number format, for
// thirteen types. Then the same on a page without a row (an empty table, a filter on it, a filter that took the row) and on the new
// row of OpenNew, there also a variable and an expression that OnOpenPage gave a value.
// Result: the source, the format and HideValue change nothing: every read takes the whole number the cue holds, as with a plain field.
// Without a row each control holds 0, also a variable of 1000; after a filter took the row one that shows a number holds an empty text.
// Left out: AsDateTime, and AssertEquals of a value that is no Text on a control that shows 0 for its type
// or, without a row, shows a number: BC then ends the test with an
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
                field(OpenVariableText; OpenText) { }
                field(OpenVariableCode; OpenCode) { }
                field(OpenVariableInt; OpenInt) { }
                field(OpenVariableOpt; OpenOpt) { }
                field(OpenVariableEnum; OpenEnum) { }
                field(OpenVariableDec; OpenDec) { }
                field(OpenVariableBool; OpenBool) { }
                field(OpenVariableDate; OpenDate) { }
                field(OpenVariableBig; OpenBig) { }
                field(OpenVariableTime; OpenTime) { }
                field(OpenVariableDateTime; OpenDateTime) { }
                field(OpenVariableGuid; OpenGuid) { }
                field(OpenVariableDur; OpenDur) { }
                field(OpenExpressionText; OpenTextOf()) { }
                field(OpenExpressionCode; OpenCodeOf()) { }
                field(OpenExpressionInt; OpenIntOf()) { }
                field(OpenExpressionOpt; OpenOptOf()) { }
                field(OpenExpressionEnum; OpenEnumOf()) { }
                field(OpenExpressionDec; OpenDecOf()) { }
                field(OpenExpressionBool; OpenBoolOf()) { }
                field(OpenExpressionDate; OpenDateOf()) { }
                field(OpenExpressionBig; OpenBigOf()) { }
                field(OpenExpressionTime; OpenTimeOf()) { }
                field(OpenExpressionDateTime; OpenDateTimeOf()) { }
                field(OpenExpressionGuid; OpenGuidOf()) { }
                field(OpenExpressionDur; OpenDurOf()) { }
            }
        }
    }

    trigger OnOpenPage()
    begin
        OpenText := 'Alpha';
        OpenCode := 'BETA';
        OpenInt := 1000;
        OpenOpt := OpenOpt::One;
        OpenEnum := OpenEnum::One;
        OpenDec := 1.5;
        OpenBool := true;
        OpenDate := 20260131D;
        OpenBig := 77;
        OpenTime := 101500T;
        OpenDateTime := CreateDateTime(20260131D, 101500T);
        OpenGuid := '{11111111-2222-3333-4444-555555555555}';
        OpenDur := 60000;
    end;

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
        OpenText: Text[30];
        OpenCode: Code[20];
        OpenInt: Integer;
        OpenOpt: Option Zero,One;
        OpenEnum: Enum "TP Cue Read Kind";
        OpenDec: Decimal;
        OpenBool: Boolean;
        OpenDate: Date;
        OpenBig: BigInteger;
        OpenTime: Time;
        OpenDateTime: DateTime;
        OpenGuid: Guid;
        OpenDur: Duration;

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

    local procedure OpenTextOf(): Text[30]
    begin
        exit(OpenText);
    end;

    local procedure OpenCodeOf(): Code[20]
    begin
        exit(OpenCode);
    end;

    local procedure OpenIntOf(): Integer
    begin
        exit(OpenInt);
    end;

    local procedure OpenOptOf(): Option
    begin
        exit(OpenOpt);
    end;

    local procedure OpenEnumOf(): Enum "TP Cue Read Kind"
    begin
        exit(OpenEnum);
    end;

    local procedure OpenDecOf(): Decimal
    begin
        exit(OpenDec);
    end;

    local procedure OpenBoolOf(): Boolean
    begin
        exit(OpenBool);
    end;

    local procedure OpenDateOf(): Date
    begin
        exit(OpenDate);
    end;

    local procedure OpenBigOf(): BigInteger
    begin
        exit(OpenBig);
    end;

    local procedure OpenTimeOf(): Time
    begin
        exit(OpenTime);
    end;

    local procedure OpenDateTimeOf(): DateTime
    begin
        exit(OpenDateTime);
    end;

    local procedure OpenGuidOf(): Guid
    begin
        exit(OpenGuid);
    end;

    local procedure OpenDurOf(): Duration
    begin
        exit(OpenDur);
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
        Shown += 'Int_AsInteger=' + Read(Pg, 3) + '; ';
        Shown += 'Int_Short=' + Read(Pg, 99) + '; ';
        Shown += 'Int_Text=' + Read(Pg, 100) + '; ';
        Shown += 'Int_Number=' + Read(Pg, 101) + '; ';
        Shown += 'Opt_Value=' + Read(Pg, 102) + '; ';
        Shown += 'Opt_AsInteger=' + Read(Pg, 4) + '; ';
        Shown += 'Opt_Short=' + Read(Pg, 103) + '; ';
        Shown += 'Opt_Text=' + Read(Pg, 104) + '; ';
        Shown += 'Opt_Number=' + Read(Pg, 105) + '; ';
        Shown += 'Enum_Value=' + Read(Pg, 106) + '; ';
        Shown += 'Enum_AsInteger=' + Read(Pg, 5) + '; ';
        Shown += 'Enum_Short=' + Read(Pg, 107) + '; ';
        Shown += 'Enum_Text=' + Read(Pg, 108) + '; ';
        Shown += 'Enum_Number=' + Read(Pg, 109) + '; ';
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
        Shown += 'Text=' + Read(Pg, 110) + '; ';
        Shown += 'Code=' + Read(Pg, 111) + '; ';
        Shown += 'Int=' + Read(Pg, 112) + '; ';
        Shown += 'Opt=' + Read(Pg, 113) + '; ';
        Shown += 'Enum=' + Read(Pg, 114) + '; ';
        Shown += 'Dec=' + Read(Pg, 115) + '; ';
        Shown += 'Bool=' + Read(Pg, 116) + '; ';
        Shown += 'Date=' + Read(Pg, 117) + '; ';
        Shown += 'Big=' + Read(Pg, 118) + '; ';
        Shown += 'Time=' + Read(Pg, 119) + '; ';
        Shown += 'DateTime=' + Read(Pg, 120) + '; ';
        Shown += 'Guid=' + Read(Pg, 121) + '; ';
        Shown += 'Dur=' + Read(Pg, 122) + '; ';
        Shown += 'Sum=' + Read(Pg, 123) + '; ';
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
        Shown += 'Text=' + Read(Pg, 124) + '; ';
        Shown += 'Code=' + Read(Pg, 125) + '; ';
        Shown += 'Int=' + Read(Pg, 126) + '; ';
        Shown += 'Opt=' + Read(Pg, 127) + '; ';
        Shown += 'Enum=' + Read(Pg, 128) + '; ';
        Shown += 'Dec=' + Read(Pg, 129) + '; ';
        Shown += 'Bool=' + Read(Pg, 130) + '; ';
        Shown += 'Date=' + Read(Pg, 131) + '; ';
        Shown += 'Big=' + Read(Pg, 132) + '; ';
        Shown += 'Time=' + Read(Pg, 133) + '; ';
        Shown += 'DateTime=' + Read(Pg, 134) + '; ';
        Shown += 'Guid=' + Read(Pg, 135) + '; ';
        Shown += 'Dur=' + Read(Pg, 136) + '; ';
        Shown += 'Sum=' + Read(Pg, 137) + '; ';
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
        Shown += 'Text=' + Read(Pg, 138) + '; ';
        Shown += 'Code=' + Read(Pg, 139) + '; ';
        Shown += 'Int=' + Read(Pg, 140) + '; ';
        Shown += 'Opt=' + Read(Pg, 141) + '; ';
        Shown += 'Enum=' + Read(Pg, 142) + '; ';
        Shown += 'Dec=' + Read(Pg, 143) + '; ';
        Shown += 'Bool=' + Read(Pg, 144) + '; ';
        Shown += 'Date=' + Read(Pg, 145) + '; ';
        Shown += 'Big=' + Read(Pg, 146) + '; ';
        Shown += 'Time=' + Read(Pg, 147) + '; ';
        Shown += 'DateTime=' + Read(Pg, 148) + '; ';
        Shown += 'Guid=' + Read(Pg, 149) + '; ';
        Shown += 'Dur=' + Read(Pg, 150) + '; ';
        Shown += 'Sum=' + Read(Pg, 151) + '; ';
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
        Shown += 'Text=' + Read(Pg, 152) + '; ';
        Shown += 'Code=' + Read(Pg, 153) + '; ';
        Shown += 'Int=' + Read(Pg, 154) + '; ';
        Shown += 'Opt=' + Read(Pg, 155) + '; ';
        Shown += 'Enum=' + Read(Pg, 156) + '; ';
        Shown += 'Dec=' + Read(Pg, 157) + '; ';
        Shown += 'Bool=' + Read(Pg, 158) + '; ';
        Shown += 'Date=' + Read(Pg, 159) + '; ';
        Shown += 'Big=' + Read(Pg, 160) + '; ';
        Shown += 'Time=' + Read(Pg, 161) + '; ';
        Shown += 'DateTime=' + Read(Pg, 162) + '; ';
        Shown += 'Guid=' + Read(Pg, 163) + '; ';
        Shown += 'Dur=' + Read(Pg, 164) + '; ';
        Shown += 'Sum=' + Read(Pg, 165) + '; ';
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
        Shown += 'Text=' + Read(Pg, 166) + '; ';
        Shown += 'Code=' + Read(Pg, 167) + '; ';
        Shown += 'Int=' + Read(Pg, 168) + '; ';
        Shown += 'Opt=' + Read(Pg, 169) + '; ';
        Shown += 'Enum=' + Read(Pg, 170) + '; ';
        Shown += 'Dec=' + Read(Pg, 171) + '; ';
        Shown += 'Bool=' + Read(Pg, 172) + '; ';
        Shown += 'Date=' + Read(Pg, 173) + '; ';
        Shown += 'Big=' + Read(Pg, 174) + '; ';
        Shown += 'Time=' + Read(Pg, 175) + '; ';
        Shown += 'DateTime=' + Read(Pg, 176) + '; ';
        Shown += 'Guid=' + Read(Pg, 177) + '; ';
        Shown += 'Dur=' + Read(Pg, 178) + '; ';
        Shown += 'Sum=' + Read(Pg, 179) + '; ';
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
        Shown += 'Int_0=' + Read(Pg, 180) + '; ';
        Shown += 'Int_1=' + Read(Pg, 181) + '; ';
        Shown += 'Int_Number=' + Read(Pg, 182) + '; ';
        Shown += 'Int_Empty=' + Read(Pg, 183) + '; ';
        Shown += 'Opt_0=' + Read(Pg, 184) + '; ';
        Shown += 'Opt_1=' + Read(Pg, 185) + '; ';
        Shown += 'Opt_Number=' + Read(Pg, 186) + '; ';
        Shown += 'Opt_Empty=' + Read(Pg, 187) + '; ';
        Shown += 'Opt_Stored=' + Read(Pg, 188) + '; ';
        Shown += 'Enum_0=' + Read(Pg, 189) + '; ';
        Shown += 'Enum_1=' + Read(Pg, 190) + '; ';
        Shown += 'Enum_Number=' + Read(Pg, 191) + '; ';
        Shown += 'Enum_Empty=' + Read(Pg, 192) + '; ';
        Shown += 'Enum_Stored=' + Read(Pg, 193) + '; ';
        Shown += 'Dec_0=' + Read(Pg, 194) + '; ';
        Shown += 'Dec_Number=' + Read(Pg, 195) + '; ';
        Shown += 'Sum_0=' + Read(Pg, 196) + '; ';
        Shown += 'Sum_1=' + Read(Pg, 197) + '; ';
        Shown += 'Sum_Number=' + Read(Pg, 198) + '; ';
        Shown += 'Sum_Empty=' + Read(Pg, 199) + '; ';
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
        Shown += 'Text_0=' + Read(Pg, 200) + '; ';
        Shown += 'Text_Stored=' + Read(Pg, 201) + '; ';
        Shown += 'Text_Number=' + Read(Pg, 202) + '; ';
        Shown += 'Text_Boolean=' + Read(Pg, 203) + '; ';
        Shown += 'Code_0=' + Read(Pg, 204) + '; ';
        Shown += 'Code_Stored=' + Read(Pg, 205) + '; ';
        Shown += 'Code_Number=' + Read(Pg, 206) + '; ';
        Shown += 'Code_Boolean=' + Read(Pg, 207) + '; ';
        Shown += 'Bool_0=' + Read(Pg, 208) + '; ';
        Shown += 'Bool_Stored=' + Read(Pg, 209) + '; ';
        Shown += 'Date_0=' + Read(Pg, 210) + '; ';
        Shown += 'Big_0=' + Read(Pg, 211) + '; ';
        Shown += 'Time_0=' + Read(Pg, 212) + '; ';
        Shown += 'DateTime_0=' + Read(Pg, 213) + '; ';
        Shown += 'Guid_0=' + Read(Pg, 214) + '; ';
        Shown += 'Dur_0=' + Read(Pg, 215) + '; ';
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
        Shown += 'Int_Value=' + Read(Pg, 216) + '; ';
        Shown += 'Int_AsInteger=' + Read(Pg, 112) + '; ';
        Shown += 'Int_Short=' + Read(Pg, 217) + '; ';
        Shown += 'Int_Text=' + Read(Pg, 218) + '; ';
        Shown += 'Int_Number=' + Read(Pg, 219) + '; ';
        Shown += 'Opt_Value=' + Read(Pg, 220) + '; ';
        Shown += 'Opt_AsInteger=' + Read(Pg, 113) + '; ';
        Shown += 'Opt_Short=' + Read(Pg, 221) + '; ';
        Shown += 'Opt_Text=' + Read(Pg, 222) + '; ';
        Shown += 'Opt_Number=' + Read(Pg, 223) + '; ';
        Shown += 'Enum_Value=' + Read(Pg, 224) + '; ';
        Shown += 'Enum_AsInteger=' + Read(Pg, 114) + '; ';
        Shown += 'Enum_Short=' + Read(Pg, 225) + '; ';
        Shown += 'Enum_Text=' + Read(Pg, 226) + '; ';
        Shown += 'Enum_Number=' + Read(Pg, 227) + '; ';
        Shown += 'Sum_Value=' + Read(Pg, 228) + '; ';
        Shown += 'Sum_AsInteger=' + Read(Pg, 123) + '; ';
        Shown += 'Sum_Short=' + Read(Pg, 229) + '; ';
        Shown += 'Sum_Text=' + Read(Pg, 230) + '; ';
        Shown += 'Sum_Number=' + Read(Pg, 231) + '; ';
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
        Shown += 'Text=' + Read(Pg, 232) + '; ';
        Shown += 'Code=' + Read(Pg, 233) + '; ';
        Shown += 'Int=' + Read(Pg, 234) + '; ';
        Shown += 'Opt=' + Read(Pg, 235) + '; ';
        Shown += 'Enum=' + Read(Pg, 236) + '; ';
        Shown += 'Dec=' + Read(Pg, 237) + '; ';
        Shown += 'Bool=' + Read(Pg, 238) + '; ';
        Shown += 'Date=' + Read(Pg, 239) + '; ';
        Shown += 'Big=' + Read(Pg, 240) + '; ';
        Shown += 'Time=' + Read(Pg, 241) + '; ';
        Shown += 'DateTime=' + Read(Pg, 242) + '; ';
        Shown += 'Guid=' + Read(Pg, 243) + '; ';
        Shown += 'Dur=' + Read(Pg, 244) + '; ';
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
        Shown += 'Text=' + Read(Pg, 245) + '; ';
        Shown += 'Code=' + Read(Pg, 246) + '; ';
        Shown += 'Int=' + Read(Pg, 247) + '; ';
        Shown += 'Opt=' + Read(Pg, 248) + '; ';
        Shown += 'Enum=' + Read(Pg, 249) + '; ';
        Shown += 'Dec=' + Read(Pg, 250) + '; ';
        Shown += 'Bool=' + Read(Pg, 251) + '; ';
        Shown += 'Date=' + Read(Pg, 252) + '; ';
        Shown += 'Big=' + Read(Pg, 253) + '; ';
        Shown += 'Time=' + Read(Pg, 254) + '; ';
        Shown += 'DateTime=' + Read(Pg, 255) + '; ';
        Shown += 'Guid=' + Read(Pg, 256) + '; ';
        Shown += 'Dur=' + Read(Pg, 257) + '; ';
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
        Shown += 'Text=' + Read(Pg, 258) + '; ';
        Shown += 'Code=' + Read(Pg, 259) + '; ';
        Shown += 'Int=' + Read(Pg, 260) + '; ';
        Shown += 'Opt=' + Read(Pg, 261) + '; ';
        Shown += 'Enum=' + Read(Pg, 262) + '; ';
        Shown += 'Dec=' + Read(Pg, 263) + '; ';
        Shown += 'Bool=' + Read(Pg, 264) + '; ';
        Shown += 'Date=' + Read(Pg, 265) + '; ';
        Shown += 'Big=' + Read(Pg, 266) + '; ';
        Shown += 'Time=' + Read(Pg, 267) + '; ';
        Shown += 'DateTime=' + Read(Pg, 268) + '; ';
        Shown += 'Guid=' + Read(Pg, 269) + '; ';
        Shown += 'Dur=' + Read(Pg, 270) + '; ';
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
        Shown += 'Text=' + Read(Pg, 271) + '; ';
        Shown += 'Code=' + Read(Pg, 272) + '; ';
        Shown += 'Int=' + Read(Pg, 273) + '; ';
        Shown += 'Opt=' + Read(Pg, 274) + '; ';
        Shown += 'Enum=' + Read(Pg, 275) + '; ';
        Shown += 'Dec=' + Read(Pg, 276) + '; ';
        Shown += 'Bool=' + Read(Pg, 277) + '; ';
        Shown += 'Date=' + Read(Pg, 278) + '; ';
        Shown += 'Big=' + Read(Pg, 279) + '; ';
        Shown += 'Time=' + Read(Pg, 280) + '; ';
        Shown += 'DateTime=' + Read(Pg, 281) + '; ';
        Shown += 'Guid=' + Read(Pg, 282) + '; ';
        Shown += 'Dur=' + Read(Pg, 283) + '; ';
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
        Shown += 'Text=' + Read(Pg, 284) + '; ';
        Shown += 'Code=' + Read(Pg, 285) + '; ';
        Shown += 'Int=' + Read(Pg, 286) + '; ';
        Shown += 'Opt=' + Read(Pg, 287) + '; ';
        Shown += 'Enum=' + Read(Pg, 288) + '; ';
        Shown += 'Dec=' + Read(Pg, 289) + '; ';
        Shown += 'Bool=' + Read(Pg, 290) + '; ';
        Shown += 'Date=' + Read(Pg, 291) + '; ';
        Shown += 'Big=' + Read(Pg, 292) + '; ';
        Shown += 'Time=' + Read(Pg, 293) + '; ';
        Shown += 'DateTime=' + Read(Pg, 294) + '; ';
        Shown += 'Guid=' + Read(Pg, 295) + '; ';
        Shown += 'Dur=' + Read(Pg, 296) + '; ';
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
        Shown += 'Int_0=' + Read(Pg, 297) + '; ';
        Shown += 'Int_1=' + Read(Pg, 298) + '; ';
        Shown += 'Int_Number=' + Read(Pg, 299) + '; ';
        Shown += 'Int_Empty=' + Read(Pg, 300) + '; ';
        Shown += 'Opt_0=' + Read(Pg, 301) + '; ';
        Shown += 'Opt_1=' + Read(Pg, 302) + '; ';
        Shown += 'Opt_Number=' + Read(Pg, 303) + '; ';
        Shown += 'Opt_Empty=' + Read(Pg, 304) + '; ';
        Shown += 'Opt_Stored=' + Read(Pg, 305) + '; ';
        Shown += 'Enum_0=' + Read(Pg, 306) + '; ';
        Shown += 'Enum_1=' + Read(Pg, 307) + '; ';
        Shown += 'Enum_Number=' + Read(Pg, 308) + '; ';
        Shown += 'Enum_Empty=' + Read(Pg, 309) + '; ';
        Shown += 'Enum_Stored=' + Read(Pg, 310) + '; ';
        Shown += 'Dec_0=' + Read(Pg, 311) + '; ';
        Shown += 'Dec_Number=' + Read(Pg, 312) + '; ';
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
        Shown += 'Text_0=' + Read(Pg, 313) + '; ';
        Shown += 'Text_Stored=' + Read(Pg, 314) + '; ';
        Shown += 'Text_Number=' + Read(Pg, 315) + '; ';
        Shown += 'Text_Boolean=' + Read(Pg, 316) + '; ';
        Shown += 'Code_0=' + Read(Pg, 317) + '; ';
        Shown += 'Code_Stored=' + Read(Pg, 318) + '; ';
        Shown += 'Code_Number=' + Read(Pg, 319) + '; ';
        Shown += 'Code_Boolean=' + Read(Pg, 320) + '; ';
        Shown += 'Bool_0=' + Read(Pg, 321) + '; ';
        Shown += 'Bool_Stored=' + Read(Pg, 322) + '; ';
        Shown += 'Date_0=' + Read(Pg, 323) + '; ';
        Shown += 'Big_0=' + Read(Pg, 324) + '; ';
        Shown += 'Time_0=' + Read(Pg, 325) + '; ';
        Shown += 'DateTime_0=' + Read(Pg, 326) + '; ';
        Shown += 'Guid_0=' + Read(Pg, 327) + '; ';
        Shown += 'Dur_0=' + Read(Pg, 328) + '; ';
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
        Shown += 'Int_Value=' + Read(Pg, 329) + '; ';
        Shown += 'Int_AsInteger=' + Read(Pg, 234) + '; ';
        Shown += 'Int_Short=' + Read(Pg, 330) + '; ';
        Shown += 'Int_Text=' + Read(Pg, 331) + '; ';
        Shown += 'Int_Number=' + Read(Pg, 332) + '; ';
        Shown += 'Opt_Value=' + Read(Pg, 333) + '; ';
        Shown += 'Opt_AsInteger=' + Read(Pg, 235) + '; ';
        Shown += 'Opt_Short=' + Read(Pg, 334) + '; ';
        Shown += 'Opt_Text=' + Read(Pg, 335) + '; ';
        Shown += 'Opt_Number=' + Read(Pg, 336) + '; ';
        Shown += 'Enum_Value=' + Read(Pg, 337) + '; ';
        Shown += 'Enum_AsInteger=' + Read(Pg, 236) + '; ';
        Shown += 'Enum_Short=' + Read(Pg, 338) + '; ';
        Shown += 'Enum_Text=' + Read(Pg, 339) + '; ';
        Shown += 'Enum_Number=' + Read(Pg, 340) + '; ';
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
        Shown += 'Text=' + Read(Pg, 341) + '; ';
        Shown += 'Code=' + Read(Pg, 342) + '; ';
        Shown += 'Int=' + Read(Pg, 343) + '; ';
        Shown += 'Opt=' + Read(Pg, 344) + '; ';
        Shown += 'Enum=' + Read(Pg, 345) + '; ';
        Shown += 'Dec=' + Read(Pg, 346) + '; ';
        Shown += 'Bool=' + Read(Pg, 347) + '; ';
        Shown += 'Date=' + Read(Pg, 348) + '; ';
        Shown += 'Big=' + Read(Pg, 349) + '; ';
        Shown += 'Time=' + Read(Pg, 350) + '; ';
        Shown += 'DateTime=' + Read(Pg, 351) + '; ';
        Shown += 'Guid=' + Read(Pg, 352) + '; ';
        Shown += 'Dur=' + Read(Pg, 353) + '; ';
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
        Shown += 'Text=' + Read(Pg, 354) + '; ';
        Shown += 'Code=' + Read(Pg, 355) + '; ';
        Shown += 'Int=' + Read(Pg, 356) + '; ';
        Shown += 'Opt=' + Read(Pg, 357) + '; ';
        Shown += 'Enum=' + Read(Pg, 358) + '; ';
        Shown += 'Dec=' + Read(Pg, 359) + '; ';
        Shown += 'Bool=' + Read(Pg, 360) + '; ';
        Shown += 'Date=' + Read(Pg, 361) + '; ';
        Shown += 'Big=' + Read(Pg, 362) + '; ';
        Shown += 'Time=' + Read(Pg, 363) + '; ';
        Shown += 'DateTime=' + Read(Pg, 364) + '; ';
        Shown += 'Guid=' + Read(Pg, 365) + '; ';
        Shown += 'Dur=' + Read(Pg, 366) + '; ';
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
        Shown += 'Text=' + Read(Pg, 367) + '; ';
        Shown += 'Code=' + Read(Pg, 368) + '; ';
        Shown += 'Int=' + Read(Pg, 369) + '; ';
        Shown += 'Opt=' + Read(Pg, 370) + '; ';
        Shown += 'Enum=' + Read(Pg, 371) + '; ';
        Shown += 'Dec=' + Read(Pg, 372) + '; ';
        Shown += 'Bool=' + Read(Pg, 373) + '; ';
        Shown += 'Date=' + Read(Pg, 374) + '; ';
        Shown += 'Big=' + Read(Pg, 375) + '; ';
        Shown += 'Time=' + Read(Pg, 376) + '; ';
        Shown += 'DateTime=' + Read(Pg, 377) + '; ';
        Shown += 'Guid=' + Read(Pg, 378) + '; ';
        Shown += 'Dur=' + Read(Pg, 379) + '; ';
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
        Shown += 'Text=' + Read(Pg, 380) + '; ';
        Shown += 'Code=' + Read(Pg, 381) + '; ';
        Shown += 'Int=' + Read(Pg, 382) + '; ';
        Shown += 'Opt=' + Read(Pg, 383) + '; ';
        Shown += 'Enum=' + Read(Pg, 384) + '; ';
        Shown += 'Dec=' + Read(Pg, 385) + '; ';
        Shown += 'Bool=' + Read(Pg, 386) + '; ';
        Shown += 'Date=' + Read(Pg, 387) + '; ';
        Shown += 'Big=' + Read(Pg, 388) + '; ';
        Shown += 'Time=' + Read(Pg, 389) + '; ';
        Shown += 'DateTime=' + Read(Pg, 390) + '; ';
        Shown += 'Guid=' + Read(Pg, 391) + '; ';
        Shown += 'Dur=' + Read(Pg, 392) + '; ';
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
        Shown += 'Text=' + Read(Pg, 393) + '; ';
        Shown += 'Code=' + Read(Pg, 394) + '; ';
        Shown += 'Int=' + Read(Pg, 395) + '; ';
        Shown += 'Opt=' + Read(Pg, 396) + '; ';
        Shown += 'Enum=' + Read(Pg, 397) + '; ';
        Shown += 'Dec=' + Read(Pg, 398) + '; ';
        Shown += 'Bool=' + Read(Pg, 399) + '; ';
        Shown += 'Date=' + Read(Pg, 400) + '; ';
        Shown += 'Big=' + Read(Pg, 401) + '; ';
        Shown += 'Time=' + Read(Pg, 402) + '; ';
        Shown += 'DateTime=' + Read(Pg, 403) + '; ';
        Shown += 'Guid=' + Read(Pg, 404) + '; ';
        Shown += 'Dur=' + Read(Pg, 405) + '; ';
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
        Shown += 'Int_0=' + Read(Pg, 406) + '; ';
        Shown += 'Int_1=' + Read(Pg, 407) + '; ';
        Shown += 'Int_Number=' + Read(Pg, 408) + '; ';
        Shown += 'Int_Empty=' + Read(Pg, 409) + '; ';
        Shown += 'Opt_0=' + Read(Pg, 410) + '; ';
        Shown += 'Opt_1=' + Read(Pg, 411) + '; ';
        Shown += 'Opt_Number=' + Read(Pg, 412) + '; ';
        Shown += 'Opt_Empty=' + Read(Pg, 413) + '; ';
        Shown += 'Opt_Stored=' + Read(Pg, 414) + '; ';
        Shown += 'Enum_0=' + Read(Pg, 415) + '; ';
        Shown += 'Enum_1=' + Read(Pg, 416) + '; ';
        Shown += 'Enum_Number=' + Read(Pg, 417) + '; ';
        Shown += 'Enum_Empty=' + Read(Pg, 418) + '; ';
        Shown += 'Enum_Stored=' + Read(Pg, 419) + '; ';
        Shown += 'Dec_0=' + Read(Pg, 420) + '; ';
        Shown += 'Dec_Number=' + Read(Pg, 421) + '; ';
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
        Shown += 'Text_0=' + Read(Pg, 422) + '; ';
        Shown += 'Text_Stored=' + Read(Pg, 423) + '; ';
        Shown += 'Text_Number=' + Read(Pg, 424) + '; ';
        Shown += 'Text_Boolean=' + Read(Pg, 425) + '; ';
        Shown += 'Code_0=' + Read(Pg, 426) + '; ';
        Shown += 'Code_Stored=' + Read(Pg, 427) + '; ';
        Shown += 'Code_Number=' + Read(Pg, 428) + '; ';
        Shown += 'Code_Boolean=' + Read(Pg, 429) + '; ';
        Shown += 'Bool_0=' + Read(Pg, 430) + '; ';
        Shown += 'Bool_Stored=' + Read(Pg, 431) + '; ';
        Shown += 'Date_0=' + Read(Pg, 432) + '; ';
        Shown += 'Big_0=' + Read(Pg, 433) + '; ';
        Shown += 'Time_0=' + Read(Pg, 434) + '; ';
        Shown += 'DateTime_0=' + Read(Pg, 435) + '; ';
        Shown += 'Guid_0=' + Read(Pg, 436) + '; ';
        Shown += 'Dur_0=' + Read(Pg, 437) + '; ';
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
        Shown += 'Int_Value=' + Read(Pg, 438) + '; ';
        Shown += 'Int_AsInteger=' + Read(Pg, 343) + '; ';
        Shown += 'Int_Short=' + Read(Pg, 439) + '; ';
        Shown += 'Int_Text=' + Read(Pg, 440) + '; ';
        Shown += 'Int_Number=' + Read(Pg, 441) + '; ';
        Shown += 'Opt_Value=' + Read(Pg, 442) + '; ';
        Shown += 'Opt_AsInteger=' + Read(Pg, 344) + '; ';
        Shown += 'Opt_Short=' + Read(Pg, 443) + '; ';
        Shown += 'Opt_Text=' + Read(Pg, 444) + '; ';
        Shown += 'Opt_Number=' + Read(Pg, 445) + '; ';
        Shown += 'Enum_Value=' + Read(Pg, 446) + '; ';
        Shown += 'Enum_AsInteger=' + Read(Pg, 345) + '; ';
        Shown += 'Enum_Short=' + Read(Pg, 447) + '; ';
        Shown += 'Enum_Text=' + Read(Pg, 448) + '; ';
        Shown += 'Enum_Number=' + Read(Pg, 449) + '; ';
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
        Shown += 'Int=' + Read(Pg, 450) + '; ';
        Shown += 'IntAuto=' + Read(Pg, 451) + '; ';
        Shown += 'IntFld=' + Read(Pg, 452) + '; ';
        Shown += 'Opt=' + Read(Pg, 453) + '; ';
        Shown += 'Dec=' + Read(Pg, 454) + '; ';
        Shown += 'DecPlaces=' + Read(Pg, 455) + '; ';
        Shown += 'Big=' + Read(Pg, 456) + '; ';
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
        Shown += 'Int=' + Read(Pg, 457) + '; ';
        Shown += 'IntAuto=' + Read(Pg, 458) + '; ';
        Shown += 'IntFld=' + Read(Pg, 459) + '; ';
        Shown += 'Opt=' + Read(Pg, 460) + '; ';
        Shown += 'Dec=' + Read(Pg, 461) + '; ';
        Shown += 'DecPlaces=' + Read(Pg, 462) + '; ';
        Shown += 'Big=' + Read(Pg, 463) + '; ';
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
        Shown += 'Int=' + Read(Pg, 464) + '; ';
        Shown += 'IntAuto=' + Read(Pg, 465) + '; ';
        Shown += 'IntFld=' + Read(Pg, 466) + '; ';
        Shown += 'Opt=' + Read(Pg, 467) + '; ';
        Shown += 'Dec=' + Read(Pg, 468) + '; ';
        Shown += 'DecPlaces=' + Read(Pg, 469) + '; ';
        Shown += 'Big=' + Read(Pg, 470) + '; ';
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
        Shown += 'Int=' + Read(Pg, 471) + '; ';
        Shown += 'IntAuto=' + Read(Pg, 472) + '; ';
        Shown += 'IntFld=' + Read(Pg, 473) + '; ';
        Shown += 'Opt=' + Read(Pg, 474) + '; ';
        Shown += 'Dec=' + Read(Pg, 475) + '; ';
        Shown += 'DecPlaces=' + Read(Pg, 476) + '; ';
        Shown += 'Big=' + Read(Pg, 477) + '; ';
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
        Shown += 'Int=' + Read(Pg, 478) + '; ';
        Shown += 'IntAuto=' + Read(Pg, 479) + '; ';
        Shown += 'IntFld=' + Read(Pg, 480) + '; ';
        Shown += 'Opt=' + Read(Pg, 481) + '; ';
        Shown += 'Dec=' + Read(Pg, 482) + '; ';
        Shown += 'DecPlaces=' + Read(Pg, 483) + '; ';
        Shown += 'Big=' + Read(Pg, 484) + '; ';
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
        Shown += 'Int_0=' + Read(Pg, 485) + '; ';
        Shown += 'Int_1=' + Read(Pg, 486) + '; ';
        Shown += 'Int_Number=' + Read(Pg, 487) + '; ';
        Shown += 'Int_Empty=' + Read(Pg, 488) + '; ';
        Shown += 'IntAuto_0=' + Read(Pg, 489) + '; ';
        Shown += 'IntAuto_1=' + Read(Pg, 490) + '; ';
        Shown += 'IntAuto_Number=' + Read(Pg, 491) + '; ';
        Shown += 'IntAuto_Empty=' + Read(Pg, 492) + '; ';
        Shown += 'IntFld_0=' + Read(Pg, 493) + '; ';
        Shown += 'IntFld_1=' + Read(Pg, 494) + '; ';
        Shown += 'IntFld_Number=' + Read(Pg, 495) + '; ';
        Shown += 'IntFld_Empty=' + Read(Pg, 496) + '; ';
        Shown += 'Opt_0=' + Read(Pg, 497) + '; ';
        Shown += 'Opt_1=' + Read(Pg, 498) + '; ';
        Shown += 'Opt_Number=' + Read(Pg, 499) + '; ';
        Shown += 'Opt_Empty=' + Read(Pg, 500) + '; ';
        Shown += 'Opt_Stored=' + Read(Pg, 501) + '; ';
        Shown += 'Dec_0=' + Read(Pg, 502) + '; ';
        Shown += 'Dec_Number=' + Read(Pg, 503) + '; ';
        Shown += 'DecPlaces_0=' + Read(Pg, 504) + '; ';
        Shown += 'DecPlaces_Number=' + Read(Pg, 505) + '; ';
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
        Shown += 'Big_0=' + Read(Pg, 506) + '; ';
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
        Shown += 'Int_Value=' + Read(Pg, 507) + '; ';
        Shown += 'Int_AsInteger=' + Read(Pg, 450) + '; ';
        Shown += 'Int_Short=' + Read(Pg, 508) + '; ';
        Shown += 'Int_Text=' + Read(Pg, 509) + '; ';
        Shown += 'Int_Number=' + Read(Pg, 510) + '; ';
        Shown += 'IntAuto_Value=' + Read(Pg, 511) + '; ';
        Shown += 'IntAuto_AsInteger=' + Read(Pg, 451) + '; ';
        Shown += 'IntAuto_Short=' + Read(Pg, 512) + '; ';
        Shown += 'IntAuto_Text=' + Read(Pg, 513) + '; ';
        Shown += 'IntAuto_Number=' + Read(Pg, 514) + '; ';
        Shown += 'IntFld_Value=' + Read(Pg, 515) + '; ';
        Shown += 'IntFld_AsInteger=' + Read(Pg, 452) + '; ';
        Shown += 'IntFld_Short=' + Read(Pg, 516) + '; ';
        Shown += 'IntFld_Text=' + Read(Pg, 517) + '; ';
        Shown += 'IntFld_Number=' + Read(Pg, 518) + '; ';
        Shown += 'Opt_Value=' + Read(Pg, 519) + '; ';
        Shown += 'Opt_AsInteger=' + Read(Pg, 453) + '; ';
        Shown += 'Opt_Short=' + Read(Pg, 520) + '; ';
        Shown += 'Opt_Text=' + Read(Pg, 521) + '; ';
        Shown += 'Opt_Number=' + Read(Pg, 522) + '; ';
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
        Shown += 'Text=' + Read(Pg, 523) + '; ';
        Shown += 'Code=' + Read(Pg, 524) + '; ';
        Shown += 'Int=' + Read(Pg, 525) + '; ';
        Shown += 'Opt=' + Read(Pg, 526) + '; ';
        Shown += 'Enum=' + Read(Pg, 527) + '; ';
        Shown += 'Dec=' + Read(Pg, 528) + '; ';
        Shown += 'Bool=' + Read(Pg, 529) + '; ';
        Shown += 'Date=' + Read(Pg, 530) + '; ';
        Shown += 'Big=' + Read(Pg, 531) + '; ';
        Shown += 'Time=' + Read(Pg, 532) + '; ';
        Shown += 'DateTime=' + Read(Pg, 533) + '; ';
        Shown += 'Guid=' + Read(Pg, 534) + '; ';
        Shown += 'Dur=' + Read(Pg, 535) + '; ';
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
        Shown += 'Text=' + Read(Pg, 536) + '; ';
        Shown += 'Code=' + Read(Pg, 537) + '; ';
        Shown += 'Int=' + Read(Pg, 538) + '; ';
        Shown += 'Opt=' + Read(Pg, 539) + '; ';
        Shown += 'Enum=' + Read(Pg, 540) + '; ';
        Shown += 'Dec=' + Read(Pg, 541) + '; ';
        Shown += 'Bool=' + Read(Pg, 542) + '; ';
        Shown += 'Date=' + Read(Pg, 543) + '; ';
        Shown += 'Big=' + Read(Pg, 544) + '; ';
        Shown += 'Time=' + Read(Pg, 545) + '; ';
        Shown += 'DateTime=' + Read(Pg, 546) + '; ';
        Shown += 'Guid=' + Read(Pg, 547) + '; ';
        Shown += 'Dur=' + Read(Pg, 548) + '; ';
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
        Shown += 'Text=' + Read(Pg, 549) + '; ';
        Shown += 'Code=' + Read(Pg, 550) + '; ';
        Shown += 'Int=' + Read(Pg, 551) + '; ';
        Shown += 'Opt=' + Read(Pg, 552) + '; ';
        Shown += 'Enum=' + Read(Pg, 553) + '; ';
        Shown += 'Dec=' + Read(Pg, 554) + '; ';
        Shown += 'Bool=' + Read(Pg, 555) + '; ';
        Shown += 'Date=' + Read(Pg, 556) + '; ';
        Shown += 'Big=' + Read(Pg, 557) + '; ';
        Shown += 'Time=' + Read(Pg, 558) + '; ';
        Shown += 'DateTime=' + Read(Pg, 559) + '; ';
        Shown += 'Guid=' + Read(Pg, 560) + '; ';
        Shown += 'Dur=' + Read(Pg, 561) + '; ';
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
        Shown += 'Text=' + Read(Pg, 562) + '; ';
        Shown += 'Code=' + Read(Pg, 563) + '; ';
        Shown += 'Int=' + Read(Pg, 564) + '; ';
        Shown += 'Opt=' + Read(Pg, 565) + '; ';
        Shown += 'Enum=' + Read(Pg, 566) + '; ';
        Shown += 'Dec=' + Read(Pg, 567) + '; ';
        Shown += 'Bool=' + Read(Pg, 568) + '; ';
        Shown += 'Date=' + Read(Pg, 569) + '; ';
        Shown += 'Big=' + Read(Pg, 570) + '; ';
        Shown += 'Time=' + Read(Pg, 571) + '; ';
        Shown += 'DateTime=' + Read(Pg, 572) + '; ';
        Shown += 'Guid=' + Read(Pg, 573) + '; ';
        Shown += 'Dur=' + Read(Pg, 574) + '; ';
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
        Shown += 'Text=' + Read(Pg, 575) + '; ';
        Shown += 'Code=' + Read(Pg, 576) + '; ';
        Shown += 'Int=' + Read(Pg, 577) + '; ';
        Shown += 'Opt=' + Read(Pg, 578) + '; ';
        Shown += 'Enum=' + Read(Pg, 579) + '; ';
        Shown += 'Dec=' + Read(Pg, 580) + '; ';
        Shown += 'Bool=' + Read(Pg, 581) + '; ';
        Shown += 'Date=' + Read(Pg, 582) + '; ';
        Shown += 'Big=' + Read(Pg, 583) + '; ';
        Shown += 'Time=' + Read(Pg, 584) + '; ';
        Shown += 'DateTime=' + Read(Pg, 585) + '; ';
        Shown += 'Guid=' + Read(Pg, 586) + '; ';
        Shown += 'Dur=' + Read(Pg, 587) + '; ';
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
        Shown += 'Int_0=' + Read(Pg, 588) + '; ';
        Shown += 'Int_1=' + Read(Pg, 589) + '; ';
        Shown += 'Int_Number=' + Read(Pg, 590) + '; ';
        Shown += 'Int_Empty=' + Read(Pg, 591) + '; ';
        Shown += 'Opt_0=' + Read(Pg, 592) + '; ';
        Shown += 'Opt_1=' + Read(Pg, 593) + '; ';
        Shown += 'Opt_Number=' + Read(Pg, 594) + '; ';
        Shown += 'Opt_Empty=' + Read(Pg, 595) + '; ';
        Shown += 'Opt_Stored=' + Read(Pg, 596) + '; ';
        Shown += 'Enum_0=' + Read(Pg, 597) + '; ';
        Shown += 'Enum_1=' + Read(Pg, 598) + '; ';
        Shown += 'Enum_Number=' + Read(Pg, 599) + '; ';
        Shown += 'Enum_Empty=' + Read(Pg, 600) + '; ';
        Shown += 'Enum_Stored=' + Read(Pg, 601) + '; ';
        Shown += 'Dec_0=' + Read(Pg, 602) + '; ';
        Shown += 'Dec_Number=' + Read(Pg, 603) + '; ';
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
        Shown += 'Text_0=' + Read(Pg, 604) + '; ';
        Shown += 'Text_Stored=' + Read(Pg, 605) + '; ';
        Shown += 'Text_Number=' + Read(Pg, 606) + '; ';
        Shown += 'Text_Boolean=' + Read(Pg, 607) + '; ';
        Shown += 'Code_0=' + Read(Pg, 608) + '; ';
        Shown += 'Code_Stored=' + Read(Pg, 609) + '; ';
        Shown += 'Code_Number=' + Read(Pg, 610) + '; ';
        Shown += 'Code_Boolean=' + Read(Pg, 611) + '; ';
        Shown += 'Bool_0=' + Read(Pg, 612) + '; ';
        Shown += 'Bool_Stored=' + Read(Pg, 613) + '; ';
        Shown += 'Date_0=' + Read(Pg, 614) + '; ';
        Shown += 'Big_0=' + Read(Pg, 615) + '; ';
        Shown += 'Time_0=' + Read(Pg, 616) + '; ';
        Shown += 'DateTime_0=' + Read(Pg, 617) + '; ';
        Shown += 'Guid_0=' + Read(Pg, 618) + '; ';
        Shown += 'Dur_0=' + Read(Pg, 619) + '; ';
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
        Shown += 'Int_Value=' + Read(Pg, 620) + '; ';
        Shown += 'Int_AsInteger=' + Read(Pg, 525) + '; ';
        Shown += 'Int_Short=' + Read(Pg, 621) + '; ';
        Shown += 'Int_Text=' + Read(Pg, 622) + '; ';
        Shown += 'Int_Number=' + Read(Pg, 623) + '; ';
        Shown += 'Opt_Value=' + Read(Pg, 624) + '; ';
        Shown += 'Opt_AsInteger=' + Read(Pg, 526) + '; ';
        Shown += 'Opt_Short=' + Read(Pg, 625) + '; ';
        Shown += 'Opt_Text=' + Read(Pg, 626) + '; ';
        Shown += 'Opt_Number=' + Read(Pg, 627) + '; ';
        Shown += 'Enum_Value=' + Read(Pg, 628) + '; ';
        Shown += 'Enum_AsInteger=' + Read(Pg, 527) + '; ';
        Shown += 'Enum_Short=' + Read(Pg, 629) + '; ';
        Shown += 'Enum_Text=' + Read(Pg, 630) + '; ';
        Shown += 'Enum_Number=' + Read(Pg, 631) + '; ';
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
        Shown += 'Text=' + Read(Pg, 632) + '; ';
        Shown += 'Code=' + Read(Pg, 633) + '; ';
        Shown += 'Int=' + Read(Pg, 634) + '; ';
        Shown += 'Opt=' + Read(Pg, 635) + '; ';
        Shown += 'Enum=' + Read(Pg, 636) + '; ';
        Shown += 'Dec=' + Read(Pg, 637) + '; ';
        Shown += 'Bool=' + Read(Pg, 638) + '; ';
        Shown += 'Date=' + Read(Pg, 639) + '; ';
        Shown += 'Big=' + Read(Pg, 640) + '; ';
        Shown += 'Time=' + Read(Pg, 641) + '; ';
        Shown += 'DateTime=' + Read(Pg, 642) + '; ';
        Shown += 'Guid=' + Read(Pg, 643) + '; ';
        Shown += 'Dur=' + Read(Pg, 644) + '; ';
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
        Shown += 'Text=' + Read(Pg, 645) + '; ';
        Shown += 'Code=' + Read(Pg, 646) + '; ';
        Shown += 'Int=' + Read(Pg, 647) + '; ';
        Shown += 'Opt=' + Read(Pg, 648) + '; ';
        Shown += 'Enum=' + Read(Pg, 649) + '; ';
        Shown += 'Dec=' + Read(Pg, 650) + '; ';
        Shown += 'Bool=' + Read(Pg, 651) + '; ';
        Shown += 'Date=' + Read(Pg, 652) + '; ';
        Shown += 'Big=' + Read(Pg, 653) + '; ';
        Shown += 'Time=' + Read(Pg, 654) + '; ';
        Shown += 'DateTime=' + Read(Pg, 655) + '; ';
        Shown += 'Guid=' + Read(Pg, 656) + '; ';
        Shown += 'Dur=' + Read(Pg, 657) + '; ';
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
        Shown += 'Text=' + Read(Pg, 658) + '; ';
        Shown += 'Code=' + Read(Pg, 659) + '; ';
        Shown += 'Int=' + Read(Pg, 660) + '; ';
        Shown += 'Opt=' + Read(Pg, 661) + '; ';
        Shown += 'Enum=' + Read(Pg, 662) + '; ';
        Shown += 'Dec=' + Read(Pg, 663) + '; ';
        Shown += 'Bool=' + Read(Pg, 664) + '; ';
        Shown += 'Date=' + Read(Pg, 665) + '; ';
        Shown += 'Big=' + Read(Pg, 666) + '; ';
        Shown += 'Time=' + Read(Pg, 667) + '; ';
        Shown += 'DateTime=' + Read(Pg, 668) + '; ';
        Shown += 'Guid=' + Read(Pg, 669) + '; ';
        Shown += 'Dur=' + Read(Pg, 670) + '; ';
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
        Shown += 'Text=' + Read(Pg, 671) + '; ';
        Shown += 'Code=' + Read(Pg, 672) + '; ';
        Shown += 'Int=' + Read(Pg, 673) + '; ';
        Shown += 'Opt=' + Read(Pg, 674) + '; ';
        Shown += 'Enum=' + Read(Pg, 675) + '; ';
        Shown += 'Dec=' + Read(Pg, 676) + '; ';
        Shown += 'Bool=' + Read(Pg, 677) + '; ';
        Shown += 'Date=' + Read(Pg, 678) + '; ';
        Shown += 'Big=' + Read(Pg, 679) + '; ';
        Shown += 'Time=' + Read(Pg, 680) + '; ';
        Shown += 'DateTime=' + Read(Pg, 681) + '; ';
        Shown += 'Guid=' + Read(Pg, 682) + '; ';
        Shown += 'Dur=' + Read(Pg, 683) + '; ';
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
        Shown += 'Text=' + Read(Pg, 684) + '; ';
        Shown += 'Code=' + Read(Pg, 685) + '; ';
        Shown += 'Int=' + Read(Pg, 686) + '; ';
        Shown += 'Opt=' + Read(Pg, 687) + '; ';
        Shown += 'Enum=' + Read(Pg, 688) + '; ';
        Shown += 'Dec=' + Read(Pg, 689) + '; ';
        Shown += 'Bool=' + Read(Pg, 690) + '; ';
        Shown += 'Date=' + Read(Pg, 691) + '; ';
        Shown += 'Big=' + Read(Pg, 692) + '; ';
        Shown += 'Time=' + Read(Pg, 693) + '; ';
        Shown += 'DateTime=' + Read(Pg, 694) + '; ';
        Shown += 'Guid=' + Read(Pg, 695) + '; ';
        Shown += 'Dur=' + Read(Pg, 696) + '; ';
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
        Shown += 'Int_0=' + Read(Pg, 697) + '; ';
        Shown += 'Int_1=' + Read(Pg, 698) + '; ';
        Shown += 'Int_Number=' + Read(Pg, 699) + '; ';
        Shown += 'Int_Empty=' + Read(Pg, 700) + '; ';
        Shown += 'Opt_0=' + Read(Pg, 701) + '; ';
        Shown += 'Opt_1=' + Read(Pg, 702) + '; ';
        Shown += 'Opt_Number=' + Read(Pg, 703) + '; ';
        Shown += 'Opt_Empty=' + Read(Pg, 704) + '; ';
        Shown += 'Opt_Stored=' + Read(Pg, 705) + '; ';
        Shown += 'Enum_0=' + Read(Pg, 706) + '; ';
        Shown += 'Enum_1=' + Read(Pg, 707) + '; ';
        Shown += 'Enum_Number=' + Read(Pg, 708) + '; ';
        Shown += 'Enum_Empty=' + Read(Pg, 709) + '; ';
        Shown += 'Enum_Stored=' + Read(Pg, 710) + '; ';
        Shown += 'Dec_0=' + Read(Pg, 711) + '; ';
        Shown += 'Dec_Number=' + Read(Pg, 712) + '; ';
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
        Shown += 'Text_0=' + Read(Pg, 713) + '; ';
        Shown += 'Text_Stored=' + Read(Pg, 714) + '; ';
        Shown += 'Text_Number=' + Read(Pg, 715) + '; ';
        Shown += 'Text_Boolean=' + Read(Pg, 716) + '; ';
        Shown += 'Code_0=' + Read(Pg, 717) + '; ';
        Shown += 'Code_Stored=' + Read(Pg, 718) + '; ';
        Shown += 'Code_Number=' + Read(Pg, 719) + '; ';
        Shown += 'Code_Boolean=' + Read(Pg, 720) + '; ';
        Shown += 'Bool_0=' + Read(Pg, 721) + '; ';
        Shown += 'Bool_Stored=' + Read(Pg, 722) + '; ';
        Shown += 'Date_0=' + Read(Pg, 723) + '; ';
        Shown += 'Big_0=' + Read(Pg, 724) + '; ';
        Shown += 'Time_0=' + Read(Pg, 725) + '; ';
        Shown += 'DateTime_0=' + Read(Pg, 726) + '; ';
        Shown += 'Guid_0=' + Read(Pg, 727) + '; ';
        Shown += 'Dur_0=' + Read(Pg, 728) + '; ';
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
        Shown += 'Int_Value=' + Read(Pg, 729) + '; ';
        Shown += 'Int_AsInteger=' + Read(Pg, 634) + '; ';
        Shown += 'Int_Short=' + Read(Pg, 730) + '; ';
        Shown += 'Int_Text=' + Read(Pg, 731) + '; ';
        Shown += 'Int_Number=' + Read(Pg, 732) + '; ';
        Shown += 'Opt_Value=' + Read(Pg, 733) + '; ';
        Shown += 'Opt_AsInteger=' + Read(Pg, 635) + '; ';
        Shown += 'Opt_Short=' + Read(Pg, 734) + '; ';
        Shown += 'Opt_Text=' + Read(Pg, 735) + '; ';
        Shown += 'Opt_Number=' + Read(Pg, 736) + '; ';
        Shown += 'Enum_Value=' + Read(Pg, 737) + '; ';
        Shown += 'Enum_AsInteger=' + Read(Pg, 636) + '; ';
        Shown += 'Enum_Short=' + Read(Pg, 738) + '; ';
        Shown += 'Enum_Text=' + Read(Pg, 739) + '; ';
        Shown += 'Enum_Number=' + Read(Pg, 740) + '; ';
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

    // Value, AsInteger, AsBoolean on an empty table, source or property: Variable.
    [Test]
    procedure Variable_NoRow_Reads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual(ExpectedNoRowReads('Variable'), VariableReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AsDecimal, AsDate, AsTime on an empty table, source or property: Variable.
    [Test]
    procedure Variable_NoRow_MoreReads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual(ExpectedNoRowMoreReads('Variable'), VariableMoreReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AssertEquals on an empty table, source or property: Variable.
    [Test]
    procedure Variable_NoRow_AssertEquals()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual(ExpectedNoRowAssertEquals('Variable'), VariableAssertEquals(Pg), 'Each read');
        Pg.Close();
    end;

    // Value, AsInteger, AsBoolean on an empty table after a filter, source or property: Variable.
    [Test]
    procedure Variable_FilterOnNoRow_Reads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedNoRowReads('Variable'), VariableReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AsDecimal, AsDate, AsTime on an empty table after a filter, source or property: Variable.
    [Test]
    procedure Variable_FilterOnNoRow_MoreReads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedNoRowMoreReads('Variable'), VariableMoreReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AssertEquals on an empty table after a filter, source or property: Variable.
    [Test]
    procedure Variable_FilterOnNoRow_AssertEquals()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedNoRowAssertEquals('Variable'), VariableAssertEquals(Pg), 'Each read');
        Pg.Close();
    end;

    // Value, AsInteger, AsBoolean after a filter took the row, source or property: Variable.
    [Test]
    procedure Variable_FilterWithoutMatch_Reads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedFilterWithoutMatchReads('Variable'), VariableReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AsDecimal, AsDate, AsTime after a filter took the row, source or property: Variable.
    [Test]
    procedure Variable_FilterWithoutMatch_MoreReads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedFilterWithoutMatchMoreReads('Variable'), VariableMoreReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AssertEquals after a filter took the row, source or property: Variable.
    [Test]
    procedure Variable_FilterWithoutMatch_AssertEquals()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedFilterWithoutMatchAssertEquals('Variable'), VariableAssertEquals(Pg), 'Each read');
        Pg.Close();
    end;

    // Value, AsInteger, AsBoolean on the new row of OpenNew, source or property: Variable.
    [Test]
    procedure Variable_OpenNew_Reads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenNew();
        Assert.AreEqual(ExpectedOpenNewReads('Variable'), VariableReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AsDecimal, AsDate, AsTime on the new row of OpenNew, source or property: Variable.
    [Test]
    procedure Variable_OpenNew_MoreReads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenNew();
        Assert.AreEqual(ExpectedOpenNewMoreReads('Variable'), VariableMoreReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AssertEquals on the new row of OpenNew, source or property: Variable.
    [Test]
    procedure Variable_OpenNew_AssertEquals()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenNew();
        Assert.AreEqual(ExpectedOpenNewAssertEquals('Variable'), VariableAssertEquals2(Pg), 'Each read');
        Pg.Close();
    end;

    // Value, AsInteger, AsBoolean on an empty table, source or property: Expression.
    [Test]
    procedure Expression_NoRow_Reads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual(ExpectedNoRowReads('Expression'), ExpressionReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AsDecimal, AsDate, AsTime on an empty table, source or property: Expression.
    [Test]
    procedure Expression_NoRow_MoreReads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual(ExpectedNoRowMoreReads('Expression'), ExpressionMoreReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AssertEquals on an empty table, source or property: Expression.
    [Test]
    procedure Expression_NoRow_AssertEquals()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual(ExpectedNoRowAssertEquals('Expression'), ExpressionAssertEquals(Pg), 'Each read');
        Pg.Close();
    end;

    // Value, AsInteger, AsBoolean on an empty table after a filter, source or property: Expression.
    [Test]
    procedure Expression_FilterOnNoRow_Reads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedNoRowReads('Expression'), ExpressionReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AsDecimal, AsDate, AsTime on an empty table after a filter, source or property: Expression.
    [Test]
    procedure Expression_FilterOnNoRow_MoreReads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedNoRowMoreReads('Expression'), ExpressionMoreReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AssertEquals on an empty table after a filter, source or property: Expression.
    [Test]
    procedure Expression_FilterOnNoRow_AssertEquals()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedNoRowAssertEquals('Expression'), ExpressionAssertEquals(Pg), 'Each read');
        Pg.Close();
    end;

    // Value, AsInteger, AsBoolean after a filter took the row, source or property: Expression.
    [Test]
    procedure Expression_FilterWithoutMatch_Reads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedFilterWithoutMatchReads('Expression'), ExpressionReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AsDecimal, AsDate, AsTime after a filter took the row, source or property: Expression.
    [Test]
    procedure Expression_FilterWithoutMatch_MoreReads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedFilterWithoutMatchMoreReads('Expression'), ExpressionMoreReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AssertEquals after a filter took the row, source or property: Expression.
    [Test]
    procedure Expression_FilterWithoutMatch_AssertEquals()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedFilterWithoutMatchAssertEquals('Expression'), ExpressionAssertEquals(Pg), 'Each read');
        Pg.Close();
    end;

    // Value, AsInteger, AsBoolean on the new row of OpenNew, source or property: Expression.
    [Test]
    procedure Expression_OpenNew_Reads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenNew();
        Assert.AreEqual(ExpectedOpenNewReads('Expression'), ExpressionReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AsDecimal, AsDate, AsTime on the new row of OpenNew, source or property: Expression.
    [Test]
    procedure Expression_OpenNew_MoreReads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenNew();
        Assert.AreEqual(ExpectedOpenNewMoreReads('Expression'), ExpressionMoreReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AssertEquals on the new row of OpenNew, source or property: Expression.
    [Test]
    procedure Expression_OpenNew_AssertEquals()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenNew();
        Assert.AreEqual(ExpectedOpenNewAssertEquals('Expression'), ExpressionAssertEquals2(Pg), 'Each read');
        Pg.Close();
    end;

    // Value, AsInteger, AsBoolean on an empty table, source or property: FlowField.
    [Test]
    procedure FlowField_NoRow_Reads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual(ExpectedNoRowReads('FlowField'), FlowFieldReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AsDecimal, AsDate, AsTime on an empty table, source or property: FlowField.
    [Test]
    procedure FlowField_NoRow_MoreReads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual(ExpectedNoRowMoreReads('FlowField'), FlowFieldMoreReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AssertEquals on an empty table, source or property: FlowField.
    [Test]
    procedure FlowField_NoRow_AssertEquals()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual(ExpectedNoRowAssertEquals('FlowField'), FlowFieldAssertEquals(Pg), 'Each read');
        Pg.Close();
    end;

    // Value, AsInteger, AsBoolean on an empty table after a filter, source or property: FlowField.
    [Test]
    procedure FlowField_FilterOnNoRow_Reads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedNoRowReads('FlowField'), FlowFieldReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AsDecimal, AsDate, AsTime on an empty table after a filter, source or property: FlowField.
    [Test]
    procedure FlowField_FilterOnNoRow_MoreReads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedNoRowMoreReads('FlowField'), FlowFieldMoreReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AssertEquals on an empty table after a filter, source or property: FlowField.
    [Test]
    procedure FlowField_FilterOnNoRow_AssertEquals()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedNoRowAssertEquals('FlowField'), FlowFieldAssertEquals(Pg), 'Each read');
        Pg.Close();
    end;

    // Value, AsInteger, AsBoolean after a filter took the row, source or property: FlowField.
    [Test]
    procedure FlowField_FilterWithoutMatch_Reads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedFilterWithoutMatchReads('FlowField'), FlowFieldReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AsDecimal, AsDate, AsTime after a filter took the row, source or property: FlowField.
    [Test]
    procedure FlowField_FilterWithoutMatch_MoreReads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedFilterWithoutMatchMoreReads('FlowField'), FlowFieldMoreReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AssertEquals after a filter took the row, source or property: FlowField.
    [Test]
    procedure FlowField_FilterWithoutMatch_AssertEquals()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedFilterWithoutMatchAssertEquals('FlowField'), FlowFieldAssertEquals(Pg), 'Each read');
        Pg.Close();
    end;

    // Value, AsInteger, AsBoolean on the new row of OpenNew, source or property: FlowField.
    [Test]
    procedure FlowField_OpenNew_Reads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenNew();
        Assert.AreEqual(ExpectedOpenNewReads('FlowField'), FlowFieldReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AsDecimal, AsDate, AsTime on the new row of OpenNew, source or property: FlowField.
    [Test]
    procedure FlowField_OpenNew_MoreReads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenNew();
        Assert.AreEqual(ExpectedOpenNewMoreReads('FlowField'), FlowFieldMoreReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AssertEquals on the new row of OpenNew, source or property: FlowField.
    [Test]
    procedure FlowField_OpenNew_AssertEquals()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenNew();
        Assert.AreEqual(ExpectedOpenNewAssertEquals('FlowField'), FlowFieldAssertEquals2(Pg), 'Each read');
        Pg.Close();
    end;

    // Value, AsInteger, AsBoolean on an empty table, source or property: HideValue.
    [Test]
    procedure HideValue_NoRow_Reads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual(ExpectedNoRowReads('HideValue'), HideValueReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AsDecimal, AsDate, AsTime on an empty table, source or property: HideValue.
    [Test]
    procedure HideValue_NoRow_MoreReads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual(ExpectedNoRowMoreReads('HideValue'), HideValueMoreReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AssertEquals on an empty table, source or property: HideValue.
    [Test]
    procedure HideValue_NoRow_AssertEquals()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual(ExpectedNoRowAssertEquals('HideValue'), HideValueAssertEquals(Pg), 'Each read');
        Pg.Close();
    end;

    // Value, AsInteger, AsBoolean on an empty table after a filter, source or property: HideValue.
    [Test]
    procedure HideValue_FilterOnNoRow_Reads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedNoRowReads('HideValue'), HideValueReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AsDecimal, AsDate, AsTime on an empty table after a filter, source or property: HideValue.
    [Test]
    procedure HideValue_FilterOnNoRow_MoreReads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedNoRowMoreReads('HideValue'), HideValueMoreReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AssertEquals on an empty table after a filter, source or property: HideValue.
    [Test]
    procedure HideValue_FilterOnNoRow_AssertEquals()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedNoRowAssertEquals('HideValue'), HideValueAssertEquals(Pg), 'Each read');
        Pg.Close();
    end;

    // Value, AsInteger, AsBoolean after a filter took the row, source or property: HideValue.
    [Test]
    procedure HideValue_FilterWithoutMatch_Reads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedFilterWithoutMatchReads('HideValue'), HideValueReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AsDecimal, AsDate, AsTime after a filter took the row, source or property: HideValue.
    [Test]
    procedure HideValue_FilterWithoutMatch_MoreReads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedFilterWithoutMatchMoreReads('HideValue'), HideValueMoreReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AssertEquals after a filter took the row, source or property: HideValue.
    [Test]
    procedure HideValue_FilterWithoutMatch_AssertEquals()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedFilterWithoutMatchAssertEquals('HideValue'), HideValueAssertEquals(Pg), 'Each read');
        Pg.Close();
    end;

    // Value, AsInteger, AsBoolean on the new row of OpenNew, source or property: HideValue.
    [Test]
    procedure HideValue_OpenNew_Reads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenNew();
        Assert.AreEqual(ExpectedOpenNewReads('HideValue'), HideValueReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AsDecimal, AsDate, AsTime on the new row of OpenNew, source or property: HideValue.
    [Test]
    procedure HideValue_OpenNew_MoreReads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenNew();
        Assert.AreEqual(ExpectedOpenNewMoreReads('HideValue'), HideValueMoreReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AssertEquals on the new row of OpenNew, source or property: HideValue.
    [Test]
    procedure HideValue_OpenNew_AssertEquals()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenNew();
        Assert.AreEqual(ExpectedOpenNewAssertEquals('HideValue'), HideValueAssertEquals2(Pg), 'Each read');
        Pg.Close();
    end;

    // Value, AsInteger, AsBoolean on an empty table, source or property: Format.
    [Test]
    procedure Format_NoRow_Reads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual(ExpectedNoRowReads2('Format'), FormatReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AsDecimal, AsDate, AsTime on an empty table, source or property: Format.
    [Test]
    procedure Format_NoRow_MoreReads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual(ExpectedNoRowMoreReads2('Format'), FormatMoreReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AssertEquals on an empty table, source or property: Format.
    [Test]
    procedure Format_NoRow_AssertEquals()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual(ExpectedNoRowAssertEquals2('Format'), FormatAssertEquals(Pg), 'Each read');
        Pg.Close();
    end;

    // Value, AsInteger, AsBoolean on an empty table after a filter, source or property: Format.
    [Test]
    procedure Format_FilterOnNoRow_Reads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedNoRowReads2('Format'), FormatReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AsDecimal, AsDate, AsTime on an empty table after a filter, source or property: Format.
    [Test]
    procedure Format_FilterOnNoRow_MoreReads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedNoRowMoreReads2('Format'), FormatMoreReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AssertEquals on an empty table after a filter, source or property: Format.
    [Test]
    procedure Format_FilterOnNoRow_AssertEquals()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedNoRowAssertEquals2('Format'), FormatAssertEquals(Pg), 'Each read');
        Pg.Close();
    end;

    // Value, AsInteger, AsBoolean after a filter took the row, source or property: Format.
    [Test]
    procedure Format_FilterWithoutMatch_Reads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedFilterWithoutMatchReads2('Format'), FormatReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AsDecimal, AsDate, AsTime after a filter took the row, source or property: Format.
    [Test]
    procedure Format_FilterWithoutMatch_MoreReads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedFilterWithoutMatchMoreReads2('Format'), FormatMoreReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AssertEquals after a filter took the row, source or property: Format.
    [Test]
    procedure Format_FilterWithoutMatch_AssertEquals()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedFilterWithoutMatchAssertEquals2('Format'), FormatAssertEquals(Pg), 'Each read');
        Pg.Close();
    end;

    // Value, AsInteger, AsBoolean on the new row of OpenNew, source or property: Format.
    [Test]
    procedure Format_OpenNew_Reads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenNew();
        Assert.AreEqual(ExpectedOpenNewReads2('Format'), FormatReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AsDecimal, AsDate, AsTime on the new row of OpenNew, source or property: Format.
    [Test]
    procedure Format_OpenNew_MoreReads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenNew();
        Assert.AreEqual(ExpectedOpenNewMoreReads2('Format'), FormatMoreReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AssertEquals on the new row of OpenNew, source or property: Format.
    [Test]
    procedure Format_OpenNew_AssertEquals()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenNew();
        Assert.AreEqual(ExpectedOpenNewAssertEquals2('Format'), FormatAssertEquals2(Pg), 'Each read');
        Pg.Close();
    end;

    // Value, AsInteger, AsBoolean on an empty table, source or property: Format.
    [Test]
    procedure FormatMore_NoRow_Reads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual(ExpectedNoRowReads3('Format'), FormatMoreReads2(Pg), 'Each read');
        Pg.Close();
    end;

    // AsDecimal, AsDate, AsTime on an empty table, source or property: Format.
    [Test]
    procedure FormatMore_NoRow_MoreReads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual(ExpectedNoRowMoreReads3('Format'), FormatMoreMoreReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AssertEquals on an empty table, source or property: Format.
    [Test]
    procedure FormatMore_NoRow_AssertEquals()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual(ExpectedNoRowAssertEquals3('Format'), FormatMoreAssertEquals(Pg), 'Each read');
        Pg.Close();
    end;

    // Value, AsInteger, AsBoolean on an empty table after a filter, source or property: Format.
    [Test]
    procedure FormatMore_FilterOnNoRow_Reads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedNoRowReads3('Format'), FormatMoreReads2(Pg), 'Each read');
        Pg.Close();
    end;

    // AsDecimal, AsDate, AsTime on an empty table after a filter, source or property: Format.
    [Test]
    procedure FormatMore_FilterOnNoRow_MoreReads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedNoRowMoreReads3('Format'), FormatMoreMoreReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AssertEquals on an empty table after a filter, source or property: Format.
    [Test]
    procedure FormatMore_FilterOnNoRow_AssertEquals()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedNoRowAssertEquals3('Format'), FormatMoreAssertEquals(Pg), 'Each read');
        Pg.Close();
    end;

    // Value, AsInteger, AsBoolean after a filter took the row, source or property: Format.
    [Test]
    procedure FormatMore_FilterWithoutMatch_Reads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedFilterWithoutMatchReads3('Format'), FormatMoreReads2(Pg), 'Each read');
        Pg.Close();
    end;

    // AsDecimal, AsDate, AsTime after a filter took the row, source or property: Format.
    [Test]
    procedure FormatMore_FilterWithoutMatch_MoreReads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedFilterWithoutMatchMoreReads3('Format'), FormatMoreMoreReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AssertEquals after a filter took the row, source or property: Format.
    [Test]
    procedure FormatMore_FilterWithoutMatch_AssertEquals()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedFilterWithoutMatchAssertEquals3('Format'), FormatMoreAssertEquals(Pg), 'Each read');
        Pg.Close();
    end;

    // Value, AsInteger, AsBoolean on the new row of OpenNew, source or property: Format.
    [Test]
    procedure FormatMore_OpenNew_Reads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenNew();
        Assert.AreEqual(ExpectedOpenNewReads3('Format'), FormatMoreReads2(Pg), 'Each read');
        Pg.Close();
    end;

    // AsDecimal, AsDate, AsTime on the new row of OpenNew, source or property: Format.
    [Test]
    procedure FormatMore_OpenNew_MoreReads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenNew();
        Assert.AreEqual(ExpectedOpenNewMoreReads3('Format'), FormatMoreMoreReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AssertEquals on the new row of OpenNew, source or property: Format.
    [Test]
    procedure FormatMore_OpenNew_AssertEquals()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenNew();
        Assert.AreEqual(ExpectedOpenNewAssertEquals3('Format'), FormatMoreAssertEquals2(Pg), 'Each read');
        Pg.Close();
    end;

    // Value, AsInteger, AsBoolean on an empty table, source or property: ExtField.
    [Test]
    procedure ExtField_NoRow_Reads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual(ExpectedNoRowReads('ExtField'), ExtFieldReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AsDecimal, AsDate, AsTime on an empty table, source or property: ExtField.
    [Test]
    procedure ExtField_NoRow_MoreReads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual(ExpectedNoRowMoreReads('ExtField'), ExtFieldMoreReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AssertEquals on an empty table, source or property: ExtField.
    [Test]
    procedure ExtField_NoRow_AssertEquals()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual(ExpectedNoRowAssertEquals('ExtField'), ExtFieldAssertEquals(Pg), 'Each read');
        Pg.Close();
    end;

    // Value, AsInteger, AsBoolean on an empty table after a filter, source or property: ExtField.
    [Test]
    procedure ExtField_FilterOnNoRow_Reads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedNoRowReads('ExtField'), ExtFieldReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AsDecimal, AsDate, AsTime on an empty table after a filter, source or property: ExtField.
    [Test]
    procedure ExtField_FilterOnNoRow_MoreReads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedNoRowMoreReads('ExtField'), ExtFieldMoreReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AssertEquals on an empty table after a filter, source or property: ExtField.
    [Test]
    procedure ExtField_FilterOnNoRow_AssertEquals()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedNoRowAssertEquals('ExtField'), ExtFieldAssertEquals(Pg), 'Each read');
        Pg.Close();
    end;

    // Value, AsInteger, AsBoolean after a filter took the row, source or property: ExtField.
    [Test]
    procedure ExtField_FilterWithoutMatch_Reads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedFilterWithoutMatchReads('ExtField'), ExtFieldReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AsDecimal, AsDate, AsTime after a filter took the row, source or property: ExtField.
    [Test]
    procedure ExtField_FilterWithoutMatch_MoreReads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedFilterWithoutMatchMoreReads('ExtField'), ExtFieldMoreReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AssertEquals after a filter took the row, source or property: ExtField.
    [Test]
    procedure ExtField_FilterWithoutMatch_AssertEquals()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedFilterWithoutMatchAssertEquals('ExtField'), ExtFieldAssertEquals(Pg), 'Each read');
        Pg.Close();
    end;

    // Value, AsInteger, AsBoolean on the new row of OpenNew, source or property: ExtField.
    [Test]
    procedure ExtField_OpenNew_Reads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenNew();
        Assert.AreEqual(ExpectedOpenNewReads('ExtField'), ExtFieldReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AsDecimal, AsDate, AsTime on the new row of OpenNew, source or property: ExtField.
    [Test]
    procedure ExtField_OpenNew_MoreReads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenNew();
        Assert.AreEqual(ExpectedOpenNewMoreReads('ExtField'), ExtFieldMoreReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AssertEquals on the new row of OpenNew, source or property: ExtField.
    [Test]
    procedure ExtField_OpenNew_AssertEquals()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenNew();
        Assert.AreEqual(ExpectedOpenNewAssertEquals('ExtField'), ExtFieldAssertEquals2(Pg), 'Each read');
        Pg.Close();
    end;

    // Value, AsInteger, AsBoolean on an empty table, source or property: ExtVariable.
    [Test]
    procedure ExtVariable_NoRow_Reads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual(ExpectedNoRowReads('ExtVariable'), ExtVariableReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AsDecimal, AsDate, AsTime on an empty table, source or property: ExtVariable.
    [Test]
    procedure ExtVariable_NoRow_MoreReads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual(ExpectedNoRowMoreReads('ExtVariable'), ExtVariableMoreReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AssertEquals on an empty table, source or property: ExtVariable.
    [Test]
    procedure ExtVariable_NoRow_AssertEquals()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual(ExpectedNoRowAssertEquals('ExtVariable'), ExtVariableAssertEquals(Pg), 'Each read');
        Pg.Close();
    end;

    // Value, AsInteger, AsBoolean on an empty table after a filter, source or property: ExtVariable.
    [Test]
    procedure ExtVariable_FilterOnNoRow_Reads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedNoRowReads('ExtVariable'), ExtVariableReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AsDecimal, AsDate, AsTime on an empty table after a filter, source or property: ExtVariable.
    [Test]
    procedure ExtVariable_FilterOnNoRow_MoreReads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedNoRowMoreReads('ExtVariable'), ExtVariableMoreReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AssertEquals on an empty table after a filter, source or property: ExtVariable.
    [Test]
    procedure ExtVariable_FilterOnNoRow_AssertEquals()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedNoRowAssertEquals('ExtVariable'), ExtVariableAssertEquals(Pg), 'Each read');
        Pg.Close();
    end;

    // Value, AsInteger, AsBoolean after a filter took the row, source or property: ExtVariable.
    [Test]
    procedure ExtVariable_FilterWithoutMatch_Reads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedFilterWithoutMatchReads('ExtVariable'), ExtVariableReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AsDecimal, AsDate, AsTime after a filter took the row, source or property: ExtVariable.
    [Test]
    procedure ExtVariable_FilterWithoutMatch_MoreReads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedFilterWithoutMatchMoreReads('ExtVariable'), ExtVariableMoreReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AssertEquals after a filter took the row, source or property: ExtVariable.
    [Test]
    procedure ExtVariable_FilterWithoutMatch_AssertEquals()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedFilterWithoutMatchAssertEquals('ExtVariable'), ExtVariableAssertEquals(Pg), 'Each read');
        Pg.Close();
    end;

    // Value, AsInteger, AsBoolean on the new row of OpenNew, source or property: ExtVariable.
    [Test]
    procedure ExtVariable_OpenNew_Reads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenNew();
        Assert.AreEqual(ExpectedOpenNewReads('ExtVariable'), ExtVariableReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AsDecimal, AsDate, AsTime on the new row of OpenNew, source or property: ExtVariable.
    [Test]
    procedure ExtVariable_OpenNew_MoreReads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenNew();
        Assert.AreEqual(ExpectedOpenNewMoreReads('ExtVariable'), ExtVariableMoreReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AssertEquals on the new row of OpenNew, source or property: ExtVariable.
    [Test]
    procedure ExtVariable_OpenNew_AssertEquals()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenNew();
        Assert.AreEqual(ExpectedOpenNewAssertEquals('ExtVariable'), ExtVariableAssertEquals2(Pg), 'Each read');
        Pg.Close();
    end;

    // Value, AsInteger, AsBoolean on an empty table, source or property: OpenVariable.
    [Test]
    procedure OpenVariable_NoRow_Reads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual(ExpectedNoRowReads('OpenVariable'), OpenVariableReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AsDecimal, AsDate, AsTime on an empty table, source or property: OpenVariable.
    [Test]
    procedure OpenVariable_NoRow_MoreReads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual(ExpectedNoRowMoreReads('OpenVariable'), OpenVariableMoreReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AssertEquals on an empty table, source or property: OpenVariable.
    [Test]
    procedure OpenVariable_NoRow_AssertEquals()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual(ExpectedNoRowAssertEquals('OpenVariable'), OpenVariableAssertEquals(Pg), 'Each read');
        Pg.Close();
    end;

    // Value, AsInteger, AsBoolean on an empty table after a filter, source or property: OpenVariable.
    [Test]
    procedure OpenVariable_FilterOnNoRow_Reads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedNoRowReads('OpenVariable'), OpenVariableReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AsDecimal, AsDate, AsTime on an empty table after a filter, source or property: OpenVariable.
    [Test]
    procedure OpenVariable_FilterOnNoRow_MoreReads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedNoRowMoreReads('OpenVariable'), OpenVariableMoreReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AssertEquals on an empty table after a filter, source or property: OpenVariable.
    [Test]
    procedure OpenVariable_FilterOnNoRow_AssertEquals()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedNoRowAssertEquals('OpenVariable'), OpenVariableAssertEquals(Pg), 'Each read');
        Pg.Close();
    end;

    // Value, AsInteger, AsBoolean after a filter took the row, source or property: OpenVariable.
    [Test]
    procedure OpenVariable_FilterWithoutMatch_Reads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedFilterWithoutMatchReads('OpenVariable'), OpenVariableReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AsDecimal, AsDate, AsTime after a filter took the row, source or property: OpenVariable.
    [Test]
    procedure OpenVariable_FilterWithoutMatch_MoreReads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedFilterWithoutMatchMoreReads('OpenVariable'), OpenVariableMoreReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AssertEquals after a filter took the row, source or property: OpenVariable.
    [Test]
    procedure OpenVariable_FilterWithoutMatch_AssertEquals()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedFilterWithoutMatchAssertEquals('OpenVariable'), OpenVariableAssertEquals(Pg), 'Each read');
        Pg.Close();
    end;

    // Value, AsInteger, AsBoolean on the new row of OpenNew, source or property: OpenVariable.
    [Test]
    procedure OpenVariable_OpenNew_Reads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenNew();
        Assert.AreEqual(ExpectedOpenNewReads4('OpenVariable'), OpenVariableReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AsDecimal, AsDate, AsTime on the new row of OpenNew, source or property: OpenVariable.
    [Test]
    procedure OpenVariable_OpenNew_MoreReads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenNew();
        Assert.AreEqual(ExpectedOpenNewMoreReads4('OpenVariable'), OpenVariableMoreReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AssertEquals on the new row of OpenNew, source or property: OpenVariable.
    [Test]
    procedure OpenVariable_OpenNew_AssertEquals()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenNew();
        Assert.AreEqual(ExpectedOpenNewAssertEquals4('OpenVariable'), OpenVariableAssertEquals2(Pg), 'Each read');
        Pg.Close();
    end;

    // Value, AsInteger, AsBoolean on an empty table, source or property: OpenExpression.
    [Test]
    procedure OpenExpression_NoRow_Reads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual(ExpectedNoRowReads('OpenExpression'), OpenExpressionReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AsDecimal, AsDate, AsTime on an empty table, source or property: OpenExpression.
    [Test]
    procedure OpenExpression_NoRow_MoreReads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual(ExpectedNoRowMoreReads('OpenExpression'), OpenExpressionMoreReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AssertEquals on an empty table, source or property: OpenExpression.
    [Test]
    procedure OpenExpression_NoRow_AssertEquals()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Assert.AreEqual(ExpectedNoRowAssertEquals('OpenExpression'), OpenExpressionAssertEquals(Pg), 'Each read');
        Pg.Close();
    end;

    // Value, AsInteger, AsBoolean on an empty table after a filter, source or property: OpenExpression.
    [Test]
    procedure OpenExpression_FilterOnNoRow_Reads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedNoRowReads('OpenExpression'), OpenExpressionReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AsDecimal, AsDate, AsTime on an empty table after a filter, source or property: OpenExpression.
    [Test]
    procedure OpenExpression_FilterOnNoRow_MoreReads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedNoRowMoreReads('OpenExpression'), OpenExpressionMoreReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AssertEquals on an empty table after a filter, source or property: OpenExpression.
    [Test]
    procedure OpenExpression_FilterOnNoRow_AssertEquals()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedNoRowAssertEquals('OpenExpression'), OpenExpressionAssertEquals(Pg), 'Each read');
        Pg.Close();
    end;

    // Value, AsInteger, AsBoolean after a filter took the row, source or property: OpenExpression.
    [Test]
    procedure OpenExpression_FilterWithoutMatch_Reads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedFilterWithoutMatchReads('OpenExpression'), OpenExpressionReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AsDecimal, AsDate, AsTime after a filter took the row, source or property: OpenExpression.
    [Test]
    procedure OpenExpression_FilterWithoutMatch_MoreReads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedFilterWithoutMatchMoreReads('OpenExpression'), OpenExpressionMoreReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AssertEquals after a filter took the row, source or property: OpenExpression.
    [Test]
    procedure OpenExpression_FilterWithoutMatch_AssertEquals()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Store(1);
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        Assert.AreEqual(ExpectedFilterWithoutMatchAssertEquals('OpenExpression'), OpenExpressionAssertEquals(Pg), 'Each read');
        Pg.Close();
    end;

    // Value, AsInteger, AsBoolean on the new row of OpenNew, source or property: OpenExpression.
    [Test]
    procedure OpenExpression_OpenNew_Reads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenNew();
        Assert.AreEqual(ExpectedOpenNewReads4('OpenExpression'), OpenExpressionReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AsDecimal, AsDate, AsTime on the new row of OpenNew, source or property: OpenExpression.
    [Test]
    procedure OpenExpression_OpenNew_MoreReads()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenNew();
        Assert.AreEqual(ExpectedOpenNewMoreReads4('OpenExpression'), OpenExpressionMoreReads(Pg), 'Each read');
        Pg.Close();
    end;

    // AssertEquals on the new row of OpenNew, source or property: OpenExpression.
    [Test]
    procedure OpenExpression_OpenNew_AssertEquals()
    var
        Pg: TestPage "TP Cue Read Card";
    begin
        Initialize();
        Pg.OpenNew();
        Assert.AreEqual(ExpectedOpenNewAssertEquals4('OpenExpression'), OpenExpressionAssertEquals2(Pg), 'Each read');
        Pg.Close();
    end;

    local procedure ExpectedNoRowReads(Source: Text): Text
    begin
        exit(StrSubstNo(
            'Text_Value=0; ' +
            'Text_AsInteger=0; ' +
            'Text_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Code_Value=0; ' +
            'Code_AsInteger=0; ' +
            'Code_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Int_Value=0; ' +
            'Int_AsInteger=0; ' +
            'Int_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Opt_Value=0; ' +
            'Opt_AsInteger=0; ' +
            'Opt_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Enum_Value=0; ' +
            'Enum_AsInteger=0; ' +
            'Enum_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Dec_Value=0; ' +
            'Dec_AsInteger=0; ' +
            'Dec_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Bool_Value=0; ' +
            'Bool_AsInteger=0; ' +
            'Bool_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Date_Value=0; ' +
            'Date_AsInteger=0; ' +
            'Date_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Big_Value=0; ' +
            'Big_AsInteger=0; ' +
            'Big_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Time_Value=0; ' +
            'Time_AsInteger=0; ' +
            'Time_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'DateTime_Value=0; ' +
            'DateTime_AsInteger=0; ' +
            'DateTime_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Guid_Value=0; ' +
            'Guid_AsInteger=0; ' +
            'Guid_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Dur_Value=0; ' +
            'Dur_AsInteger=0; ' +
            'Dur_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ',
            Source));
    end;

    local procedure ExpectedNoRowMoreReads(Source: Text): Text
    begin
        exit(StrSubstNo(
            'Text_AsDecimal=0; ' +
            'Text_AsDate=; ' +
            'Text_AsTime=; ' +
            'Code_AsDecimal=0; ' +
            'Code_AsDate=; ' +
            'Code_AsTime=; ' +
            'Int_AsDecimal=0; ' +
            'Int_AsDate=; ' +
            'Int_AsTime=; ' +
            'Opt_AsDecimal=0; ' +
            'Opt_AsDate=; ' +
            'Opt_AsTime=; ' +
            'Enum_AsDecimal=0; ' +
            'Enum_AsDate=; ' +
            'Enum_AsTime=; ' +
            'Dec_AsDecimal=0; ' +
            'Dec_AsDate=; ' +
            'Dec_AsTime=; ' +
            'Bool_AsDecimal=0; ' +
            'Bool_AsDate=; ' +
            'Bool_AsTime=; ' +
            'Date_AsDecimal=0; ' +
            'Date_AsDate=; ' +
            'Date_AsTime=; ' +
            'Big_AsDecimal=0; ' +
            'Big_AsDate=; ' +
            'Big_AsTime=; ' +
            'Time_AsDecimal=0; ' +
            'Time_AsDate=; ' +
            'Time_AsTime=; ' +
            'DateTime_AsDecimal=0; ' +
            'DateTime_AsDate=; ' +
            'DateTime_AsTime=; ' +
            'Guid_AsDecimal=0; ' +
            'Guid_AsDate=; ' +
            'Guid_AsTime=; ' +
            'Dur_AsDecimal=0; ' +
            'Dur_AsDate=; ' +
            'Dur_AsTime=; ',
            Source));
    end;

    local procedure ExpectedNoRowAssertEquals(Source: Text): Text
    begin
        exit(StrSubstNo(
            'Text_0=equal; ' +
            'Text_Empty=error TestAssertEquals: AssertEquals for Field: %1Text Expected = '''', Actual = ''0''; ' +
            'Text_Number=error TestAssertEquals: AssertEquals for Field: %1Text Expected = ''1000'', Actual = ''0''; ' +
            'Code_0=equal; ' +
            'Code_Empty=error TestAssertEquals: AssertEquals for Field: %1Code Expected = '''', Actual = ''0''; ' +
            'Int_0=equal; ' +
            'Int_Empty=error TestAssertEquals: AssertEquals for Field: %1Int Expected = '''', Actual = ''0''; ' +
            'Opt_0=equal; ' +
            'Opt_Empty=error TestAssertEquals: AssertEquals for Field: %1Opt Expected = '''', Actual = ''0''; ' +
            'Enum_0=equal; ' +
            'Enum_Empty=error TestAssertEquals: AssertEquals for Field: %1Enum Expected = '''', Actual = ''0''; ' +
            'Dec_0=equal; ' +
            'Dec_Empty=error TestAssertEquals: AssertEquals for Field: %1Dec Expected = '''', Actual = ''0''; ' +
            'Bool_0=equal; ' +
            'Bool_Empty=error TestAssertEquals: AssertEquals for Field: %1Bool Expected = '''', Actual = ''0''; ' +
            'Date_0=equal; ' +
            'Date_Empty=error TestAssertEquals: AssertEquals for Field: %1Date Expected = '''', Actual = ''0''; ' +
            'Big_0=equal; ' +
            'Big_Empty=error TestAssertEquals: AssertEquals for Field: %1Big Expected = '''', Actual = ''0''; ' +
            'Time_0=equal; ' +
            'Time_Empty=error TestAssertEquals: AssertEquals for Field: %1Time Expected = '''', Actual = ''0''; ' +
            'DateTime_0=equal; ' +
            'DateTime_Empty=error TestAssertEquals: AssertEquals for Field: %1DateTime Expected = '''', Actual = ''0''; ' +
            'Guid_0=equal; ' +
            'Guid_Empty=error TestAssertEquals: AssertEquals for Field: %1Guid Expected = '''', Actual = ''0''; ' +
            'Dur_0=equal; ' +
            'Dur_Empty=error TestAssertEquals: AssertEquals for Field: %1Dur Expected = '''', Actual = ''0''; ',
            Source));
    end;

    local procedure ExpectedFilterWithoutMatchReads(Source: Text): Text
    begin
        exit(StrSubstNo(
            'Text_Value=0; ' +
            'Text_AsInteger=0; ' +
            'Text_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Code_Value=0; ' +
            'Code_AsInteger=0; ' +
            'Code_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Int_Value=; ' +
            'Int_AsInteger=error Argument: Invalid Conversion. Source: String, Destination: NavInteger.; ' +
            'Int_AsBoolean=error Argument: Invalid Conversion. Source: String, Destination: NavBoolean.; ' +
            'Opt_Value=; ' +
            'Opt_AsInteger=error Argument: Invalid Conversion. Source: String, Destination: NavInteger.; ' +
            'Opt_AsBoolean=error Argument: Invalid Conversion. Source: String, Destination: NavBoolean.; ' +
            'Enum_Value=; ' +
            'Enum_AsInteger=error Argument: Invalid Conversion. Source: String, Destination: NavInteger.; ' +
            'Enum_AsBoolean=error Argument: Invalid Conversion. Source: String, Destination: NavBoolean.; ' +
            'Dec_Value=; ' +
            'Dec_AsInteger=error Argument: Invalid Conversion. Source: String, Destination: NavInteger.; ' +
            'Dec_AsBoolean=error Argument: Invalid Conversion. Source: String, Destination: NavBoolean.; ' +
            'Bool_Value=0; ' +
            'Bool_AsInteger=0; ' +
            'Bool_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Date_Value=0; ' +
            'Date_AsInteger=0; ' +
            'Date_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Big_Value=0; ' +
            'Big_AsInteger=0; ' +
            'Big_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Time_Value=0; ' +
            'Time_AsInteger=0; ' +
            'Time_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'DateTime_Value=0; ' +
            'DateTime_AsInteger=0; ' +
            'DateTime_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Guid_Value=0; ' +
            'Guid_AsInteger=0; ' +
            'Guid_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Dur_Value=0; ' +
            'Dur_AsInteger=0; ' +
            'Dur_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ',
            Source));
    end;

    local procedure ExpectedFilterWithoutMatchMoreReads(Source: Text): Text
    begin
        exit(StrSubstNo(
            'Text_AsDecimal=0; ' +
            'Text_AsDate=; ' +
            'Text_AsTime=; ' +
            'Code_AsDecimal=0; ' +
            'Code_AsDate=; ' +
            'Code_AsTime=; ' +
            'Int_AsDecimal=error AL:Format: The input string '''' was not in a correct format.; ' +
            'Int_AsDate=error Argument: Invalid Conversion. Source: String, Destination: NavDate.; ' +
            'Int_AsTime=error AL:Format: The input string '''' was not in a correct format.; ' +
            'Opt_AsDecimal=error AL:Format: The input string '''' was not in a correct format.; ' +
            'Opt_AsDate=error Argument: Invalid Conversion. Source: String, Destination: NavDate.; ' +
            'Opt_AsTime=error AL:Format: The input string '''' was not in a correct format.; ' +
            'Enum_AsDecimal=error AL:Format: The input string '''' was not in a correct format.; ' +
            'Enum_AsDate=error Argument: Invalid Conversion. Source: String, Destination: NavDate.; ' +
            'Enum_AsTime=error AL:Format: The input string '''' was not in a correct format.; ' +
            'Dec_AsDecimal=error AL:Format: The input string '''' was not in a correct format.; ' +
            'Dec_AsDate=error Argument: Invalid Conversion. Source: String, Destination: NavDate.; ' +
            'Dec_AsTime=error AL:Format: The input string '''' was not in a correct format.; ' +
            'Bool_AsDecimal=0; ' +
            'Bool_AsDate=; ' +
            'Bool_AsTime=; ' +
            'Date_AsDecimal=0; ' +
            'Date_AsDate=; ' +
            'Date_AsTime=; ' +
            'Big_AsDecimal=0; ' +
            'Big_AsDate=; ' +
            'Big_AsTime=; ' +
            'Time_AsDecimal=0; ' +
            'Time_AsDate=; ' +
            'Time_AsTime=; ' +
            'DateTime_AsDecimal=0; ' +
            'DateTime_AsDate=; ' +
            'DateTime_AsTime=; ' +
            'Guid_AsDecimal=0; ' +
            'Guid_AsDate=; ' +
            'Guid_AsTime=; ' +
            'Dur_AsDecimal=0; ' +
            'Dur_AsDate=; ' +
            'Dur_AsTime=; ',
            Source));
    end;

    local procedure ExpectedFilterWithoutMatchAssertEquals(Source: Text): Text
    begin
        exit(StrSubstNo(
            'Text_0=equal; ' +
            'Text_Empty=error TestAssertEquals: AssertEquals for Field: %1Text Expected = '''', Actual = ''0''; ' +
            'Text_Number=error TestAssertEquals: AssertEquals for Field: %1Text Expected = ''1000'', Actual = ''0''; ' +
            'Code_0=equal; ' +
            'Code_Empty=error TestAssertEquals: AssertEquals for Field: %1Code Expected = '''', Actual = ''0''; ' +
            'Int_0=error TestAssertEquals: AssertEquals for Field: %1Int Expected = ''0'', Actual = ''''; ' +
            'Int_Empty=equal; ' +
            'Opt_0=error TestAssertEquals: AssertEquals for Field: %1Opt Expected = ''0'', Actual = ''''; ' +
            'Opt_Empty=equal; ' +
            'Enum_0=error TestAssertEquals: AssertEquals for Field: %1Enum Expected = ''0'', Actual = ''''; ' +
            'Enum_Empty=equal; ' +
            'Dec_0=error TestAssertEquals: AssertEquals for Field: %1Dec Expected = ''0'', Actual = ''''; ' +
            'Dec_Empty=equal; ' +
            'Bool_0=equal; ' +
            'Bool_Empty=error TestAssertEquals: AssertEquals for Field: %1Bool Expected = '''', Actual = ''0''; ' +
            'Date_0=equal; ' +
            'Date_Empty=error TestAssertEquals: AssertEquals for Field: %1Date Expected = '''', Actual = ''0''; ' +
            'Big_0=equal; ' +
            'Big_Empty=error TestAssertEquals: AssertEquals for Field: %1Big Expected = '''', Actual = ''0''; ' +
            'Time_0=equal; ' +
            'Time_Empty=error TestAssertEquals: AssertEquals for Field: %1Time Expected = '''', Actual = ''0''; ' +
            'DateTime_0=equal; ' +
            'DateTime_Empty=error TestAssertEquals: AssertEquals for Field: %1DateTime Expected = '''', Actual = ''0''; ' +
            'Guid_0=equal; ' +
            'Guid_Empty=error TestAssertEquals: AssertEquals for Field: %1Guid Expected = '''', Actual = ''0''; ' +
            'Dur_0=equal; ' +
            'Dur_Empty=error TestAssertEquals: AssertEquals for Field: %1Dur Expected = '''', Actual = ''0''; ',
            Source));
    end;

    local procedure ExpectedOpenNewReads(Source: Text): Text
    begin
        exit(StrSubstNo(
            'Text_Value=0; ' +
            'Text_AsInteger=0; ' +
            'Text_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Code_Value=0; ' +
            'Code_AsInteger=0; ' +
            'Code_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Int_Value=0; ' +
            'Int_AsInteger=0; ' +
            'Int_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Opt_Value=0; ' +
            'Opt_AsInteger=0; ' +
            'Opt_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Enum_Value=0; ' +
            'Enum_AsInteger=0; ' +
            'Enum_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Dec_Value=0.00; ' +
            'Dec_AsInteger=0; ' +
            'Dec_AsBoolean=error Argument: Invalid Conversion. Source: Decimal, Destination: NavBoolean.; ' +
            'Bool_Value=0; ' +
            'Bool_AsInteger=0; ' +
            'Bool_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Date_Value=0; ' +
            'Date_AsInteger=0; ' +
            'Date_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Big_Value=0; ' +
            'Big_AsInteger=0; ' +
            'Big_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Time_Value=0; ' +
            'Time_AsInteger=0; ' +
            'Time_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'DateTime_Value=0; ' +
            'DateTime_AsInteger=0; ' +
            'DateTime_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Guid_Value=0; ' +
            'Guid_AsInteger=0; ' +
            'Guid_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Dur_Value=0; ' +
            'Dur_AsInteger=0; ' +
            'Dur_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ',
            Source));
    end;

    local procedure ExpectedOpenNewMoreReads(Source: Text): Text
    begin
        exit(StrSubstNo(
            'Text_AsDecimal=0; ' +
            'Text_AsDate=; ' +
            'Text_AsTime=; ' +
            'Code_AsDecimal=0; ' +
            'Code_AsDate=; ' +
            'Code_AsTime=; ' +
            'Int_AsDecimal=0; ' +
            'Int_AsDate=; ' +
            'Int_AsTime=; ' +
            'Opt_AsDecimal=0; ' +
            'Opt_AsDate=; ' +
            'Opt_AsTime=; ' +
            'Enum_AsDecimal=0; ' +
            'Enum_AsDate=; ' +
            'Enum_AsTime=; ' +
            'Dec_AsDecimal=0; ' +
            'Dec_AsDate=error Argument: Invalid Conversion. Source: Decimal, Destination: NavDate.; ' +
            'Dec_AsTime=; ' +
            'Bool_AsDecimal=0; ' +
            'Bool_AsDate=; ' +
            'Bool_AsTime=; ' +
            'Date_AsDecimal=0; ' +
            'Date_AsDate=; ' +
            'Date_AsTime=; ' +
            'Big_AsDecimal=0; ' +
            'Big_AsDate=; ' +
            'Big_AsTime=; ' +
            'Time_AsDecimal=0; ' +
            'Time_AsDate=; ' +
            'Time_AsTime=; ' +
            'DateTime_AsDecimal=0; ' +
            'DateTime_AsDate=; ' +
            'DateTime_AsTime=; ' +
            'Guid_AsDecimal=0; ' +
            'Guid_AsDate=; ' +
            'Guid_AsTime=; ' +
            'Dur_AsDecimal=0; ' +
            'Dur_AsDate=; ' +
            'Dur_AsTime=; ',
            Source));
    end;

    local procedure ExpectedOpenNewAssertEquals(Source: Text): Text
    begin
        exit(StrSubstNo(
            'Text_0=equal; ' +
            'Text_Empty=error TestAssertEquals: AssertEquals for Field: %1Text Expected = '''', Actual = ''0''; ' +
            'Text_Number=error TestAssertEquals: AssertEquals for Field: %1Text Expected = ''1000'', Actual = ''0''; ' +
            'Code_0=equal; ' +
            'Code_Empty=error TestAssertEquals: AssertEquals for Field: %1Code Expected = '''', Actual = ''0''; ' +
            'Int_0=equal; ' +
            'Int_Empty=error TestAssertEquals: AssertEquals for Field: %1Int Expected = '''', Actual = ''0''; ' +
            'Int_Number=error TestAssertEquals: AssertEquals for Field: %1Int Expected = ''1000'', Actual = ''0''; ' +
            'Opt_0=equal; ' +
            'Opt_Empty=error TestAssertEquals: AssertEquals for Field: %1Opt Expected = '''', Actual = ''0''; ' +
            'Opt_Number=error TestAssertEquals: AssertEquals for Field: %1Opt Expected = ''1000'', Actual = ''0''; ' +
            'Enum_0=equal; ' +
            'Enum_Empty=error TestAssertEquals: AssertEquals for Field: %1Enum Expected = '''', Actual = ''0''; ' +
            'Dec_0=error TestAssertEquals: AssertEquals for Field: %1Dec Expected = ''0'', Actual = ''0.00''; ' +
            'Dec_Empty=error TestAssertEquals: AssertEquals for Field: %1Dec Expected = '''', Actual = ''0.00''; ' +
            'Dec_Number=error TestAssertEquals: AssertEquals for Field: %1Dec Expected = ''1,000.00'', Actual = ''0.00''; ' +
            'Bool_0=equal; ' +
            'Bool_Empty=error TestAssertEquals: AssertEquals for Field: %1Bool Expected = '''', Actual = ''0''; ' +
            'Date_0=equal; ' +
            'Date_Empty=error TestAssertEquals: AssertEquals for Field: %1Date Expected = '''', Actual = ''0''; ' +
            'Big_0=equal; ' +
            'Big_Empty=error TestAssertEquals: AssertEquals for Field: %1Big Expected = '''', Actual = ''0''; ' +
            'Time_0=equal; ' +
            'Time_Empty=error TestAssertEquals: AssertEquals for Field: %1Time Expected = '''', Actual = ''0''; ' +
            'DateTime_0=equal; ' +
            'DateTime_Empty=error TestAssertEquals: AssertEquals for Field: %1DateTime Expected = '''', Actual = ''0''; ' +
            'Guid_0=equal; ' +
            'Guid_Empty=error TestAssertEquals: AssertEquals for Field: %1Guid Expected = '''', Actual = ''0''; ' +
            'Dur_0=equal; ' +
            'Dur_Empty=error TestAssertEquals: AssertEquals for Field: %1Dur Expected = '''', Actual = ''0''; ',
            Source));
    end;

    local procedure ExpectedNoRowReads2(Source: Text): Text
    begin
        exit(StrSubstNo(
            'Int_Value=0; ' +
            'Int_AsInteger=0; ' +
            'Int_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Opt_Value=0; ' +
            'Opt_AsInteger=0; ' +
            'Opt_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Dec_Value=0; ' +
            'Dec_AsInteger=0; ' +
            'Dec_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Big_Value=0; ' +
            'Big_AsInteger=0; ' +
            'Big_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ',
            Source));
    end;

    local procedure ExpectedNoRowMoreReads2(Source: Text): Text
    begin
        exit(StrSubstNo(
            'Int_AsDecimal=0; ' +
            'Int_AsDate=; ' +
            'Int_AsTime=; ' +
            'Opt_AsDecimal=0; ' +
            'Opt_AsDate=; ' +
            'Opt_AsTime=; ' +
            'Dec_AsDecimal=0; ' +
            'Dec_AsDate=; ' +
            'Dec_AsTime=; ' +
            'Big_AsDecimal=0; ' +
            'Big_AsDate=; ' +
            'Big_AsTime=; ',
            Source));
    end;

    local procedure ExpectedNoRowAssertEquals2(Source: Text): Text
    begin
        exit(StrSubstNo(
            'Int_0=equal; ' +
            'Int_Empty=error TestAssertEquals: AssertEquals for Field: %1Int Expected = '''', Actual = ''0''; ' +
            'Opt_0=equal; ' +
            'Opt_Empty=error TestAssertEquals: AssertEquals for Field: %1Opt Expected = '''', Actual = ''0''; ' +
            'Dec_0=equal; ' +
            'Dec_Empty=error TestAssertEquals: AssertEquals for Field: %1Dec Expected = '''', Actual = ''0''; ' +
            'Big_0=equal; ' +
            'Big_Empty=error TestAssertEquals: AssertEquals for Field: %1Big Expected = '''', Actual = ''0''; ',
            Source));
    end;

    local procedure ExpectedFilterWithoutMatchReads2(Source: Text): Text
    begin
        exit(StrSubstNo(
            'Int_Value=; ' +
            'Int_AsInteger=error Argument: Invalid Conversion. Source: String, Destination: NavInteger.; ' +
            'Int_AsBoolean=error Argument: Invalid Conversion. Source: String, Destination: NavBoolean.; ' +
            'Opt_Value=; ' +
            'Opt_AsInteger=error Argument: Invalid Conversion. Source: String, Destination: NavInteger.; ' +
            'Opt_AsBoolean=error Argument: Invalid Conversion. Source: String, Destination: NavBoolean.; ' +
            'Dec_Value=; ' +
            'Dec_AsInteger=error Argument: Invalid Conversion. Source: String, Destination: NavInteger.; ' +
            'Dec_AsBoolean=error Argument: Invalid Conversion. Source: String, Destination: NavBoolean.; ' +
            'Big_Value=0; ' +
            'Big_AsInteger=0; ' +
            'Big_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ',
            Source));
    end;

    local procedure ExpectedFilterWithoutMatchMoreReads2(Source: Text): Text
    begin
        exit(StrSubstNo(
            'Int_AsDecimal=error AL:Format: The input string '''' was not in a correct format.; ' +
            'Int_AsDate=error Argument: Invalid Conversion. Source: String, Destination: NavDate.; ' +
            'Int_AsTime=error AL:Format: The input string '''' was not in a correct format.; ' +
            'Opt_AsDecimal=error AL:Format: The input string '''' was not in a correct format.; ' +
            'Opt_AsDate=error Argument: Invalid Conversion. Source: String, Destination: NavDate.; ' +
            'Opt_AsTime=error AL:Format: The input string '''' was not in a correct format.; ' +
            'Dec_AsDecimal=error AL:Format: The input string '''' was not in a correct format.; ' +
            'Dec_AsDate=error Argument: Invalid Conversion. Source: String, Destination: NavDate.; ' +
            'Dec_AsTime=error AL:Format: The input string '''' was not in a correct format.; ' +
            'Big_AsDecimal=0; ' +
            'Big_AsDate=; ' +
            'Big_AsTime=; ',
            Source));
    end;

    local procedure ExpectedFilterWithoutMatchAssertEquals2(Source: Text): Text
    begin
        exit(StrSubstNo(
            'Int_0=error TestAssertEquals: AssertEquals for Field: %1Int Expected = ''0'', Actual = ''''; ' +
            'Int_Empty=equal; ' +
            'Opt_0=error TestAssertEquals: AssertEquals for Field: %1Opt Expected = ''0'', Actual = ''''; ' +
            'Opt_Empty=equal; ' +
            'Dec_0=error TestAssertEquals: AssertEquals for Field: %1Dec Expected = ''0'', Actual = ''''; ' +
            'Dec_Empty=equal; ' +
            'Big_0=equal; ' +
            'Big_Empty=error TestAssertEquals: AssertEquals for Field: %1Big Expected = '''', Actual = ''0''; ',
            Source));
    end;

    local procedure ExpectedOpenNewReads2(Source: Text): Text
    begin
        exit(StrSubstNo(
            'Int_Value=0; ' +
            'Int_AsInteger=0; ' +
            'Int_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Opt_Value=0; ' +
            'Opt_AsInteger=0; ' +
            'Opt_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Dec_Value=0.00; ' +
            'Dec_AsInteger=0; ' +
            'Dec_AsBoolean=error Argument: Invalid Conversion. Source: Decimal, Destination: NavBoolean.; ' +
            'Big_Value=0; ' +
            'Big_AsInteger=0; ' +
            'Big_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ',
            Source));
    end;

    local procedure ExpectedOpenNewMoreReads2(Source: Text): Text
    begin
        exit(StrSubstNo(
            'Int_AsDecimal=0; ' +
            'Int_AsDate=; ' +
            'Int_AsTime=; ' +
            'Opt_AsDecimal=0; ' +
            'Opt_AsDate=; ' +
            'Opt_AsTime=; ' +
            'Dec_AsDecimal=0; ' +
            'Dec_AsDate=error Argument: Invalid Conversion. Source: Decimal, Destination: NavDate.; ' +
            'Dec_AsTime=; ' +
            'Big_AsDecimal=0; ' +
            'Big_AsDate=; ' +
            'Big_AsTime=; ',
            Source));
    end;

    local procedure ExpectedOpenNewAssertEquals2(Source: Text): Text
    begin
        exit(StrSubstNo(
            'Int_0=equal; ' +
            'Int_Empty=error TestAssertEquals: AssertEquals for Field: %1Int Expected = '''', Actual = ''0''; ' +
            'Int_Number=error TestAssertEquals: AssertEquals for Field: %1Int Expected = ''1000'', Actual = ''0''; ' +
            'Opt_0=equal; ' +
            'Opt_Empty=error TestAssertEquals: AssertEquals for Field: %1Opt Expected = '''', Actual = ''0''; ' +
            'Opt_Number=error TestAssertEquals: AssertEquals for Field: %1Opt Expected = ''1000'', Actual = ''0''; ' +
            'Dec_0=error TestAssertEquals: AssertEquals for Field: %1Dec Expected = ''0'', Actual = ''0.00''; ' +
            'Dec_Empty=error TestAssertEquals: AssertEquals for Field: %1Dec Expected = '''', Actual = ''0.00''; ' +
            'Dec_Number=error TestAssertEquals: AssertEquals for Field: %1Dec Expected = ''1,000.00'', Actual = ''0.00''; ' +
            'Big_0=equal; ' +
            'Big_Empty=error TestAssertEquals: AssertEquals for Field: %1Big Expected = '''', Actual = ''0''; ',
            Source));
    end;

    local procedure ExpectedNoRowReads3(Source: Text): Text
    begin
        exit(StrSubstNo(
            'IntAuto_Value=0; ' +
            'IntAuto_AsInteger=0; ' +
            'IntAuto_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'IntFld_Value=0; ' +
            'IntFld_AsInteger=0; ' +
            'IntFld_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'DecPlaces_Value=0; ' +
            'DecPlaces_AsInteger=0; ' +
            'DecPlaces_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ',
            Source));
    end;

    local procedure ExpectedNoRowMoreReads3(Source: Text): Text
    begin
        exit(StrSubstNo(
            'IntAuto_AsDecimal=0; ' +
            'IntAuto_AsDate=; ' +
            'IntAuto_AsTime=; ' +
            'IntFld_AsDecimal=0; ' +
            'IntFld_AsDate=; ' +
            'IntFld_AsTime=; ' +
            'DecPlaces_AsDecimal=0; ' +
            'DecPlaces_AsDate=; ' +
            'DecPlaces_AsTime=; ',
            Source));
    end;

    local procedure ExpectedNoRowAssertEquals3(Source: Text): Text
    begin
        exit(StrSubstNo(
            'IntAuto_0=equal; ' +
            'IntAuto_Empty=error TestAssertEquals: AssertEquals for Field: %1IntAuto Expected = '''', Actual = ''0''; ' +
            'IntFld_0=equal; ' +
            'IntFld_Empty=error TestAssertEquals: AssertEquals for Field: %1IntFld Expected = '''', Actual = ''0''; ' +
            'DecPlaces_0=equal; ' +
            'DecPlaces_Empty=error TestAssertEquals: AssertEquals for Field: %1DecPlaces Expected = '''', Actual = ''0''; ',
            Source));
    end;

    local procedure ExpectedFilterWithoutMatchReads3(Source: Text): Text
    begin
        exit(StrSubstNo(
            'IntAuto_Value=; ' +
            'IntAuto_AsInteger=error Argument: Invalid Conversion. Source: String, Destination: NavInteger.; ' +
            'IntAuto_AsBoolean=error Argument: Invalid Conversion. Source: String, Destination: NavBoolean.; ' +
            'IntFld_Value=; ' +
            'IntFld_AsInteger=error Argument: Invalid Conversion. Source: String, Destination: NavInteger.; ' +
            'IntFld_AsBoolean=error Argument: Invalid Conversion. Source: String, Destination: NavBoolean.; ' +
            'DecPlaces_Value=; ' +
            'DecPlaces_AsInteger=error Argument: Invalid Conversion. Source: String, Destination: NavInteger.; ' +
            'DecPlaces_AsBoolean=error Argument: Invalid Conversion. Source: String, Destination: NavBoolean.; ',
            Source));
    end;

    local procedure ExpectedFilterWithoutMatchMoreReads3(Source: Text): Text
    begin
        exit(StrSubstNo(
            'IntAuto_AsDecimal=error AL:Format: The input string '''' was not in a correct format.; ' +
            'IntAuto_AsDate=error Argument: Invalid Conversion. Source: String, Destination: NavDate.; ' +
            'IntAuto_AsTime=error AL:Format: The input string '''' was not in a correct format.; ' +
            'IntFld_AsDecimal=error AL:Format: The input string '''' was not in a correct format.; ' +
            'IntFld_AsDate=error Argument: Invalid Conversion. Source: String, Destination: NavDate.; ' +
            'IntFld_AsTime=error AL:Format: The input string '''' was not in a correct format.; ' +
            'DecPlaces_AsDecimal=error AL:Format: The input string '''' was not in a correct format.; ' +
            'DecPlaces_AsDate=error Argument: Invalid Conversion. Source: String, Destination: NavDate.; ' +
            'DecPlaces_AsTime=error AL:Format: The input string '''' was not in a correct format.; ',
            Source));
    end;

    local procedure ExpectedFilterWithoutMatchAssertEquals3(Source: Text): Text
    begin
        exit(StrSubstNo(
            'IntAuto_0=error TestAssertEquals: AssertEquals for Field: %1IntAuto Expected = ''0'', Actual = ''''; ' +
            'IntAuto_Empty=equal; ' +
            'IntFld_0=error TestAssertEquals: AssertEquals for Field: %1IntFld Expected = ''0'', Actual = ''''; ' +
            'IntFld_Empty=equal; ' +
            'DecPlaces_0=error TestAssertEquals: AssertEquals for Field: %1DecPlaces Expected = ''0'', Actual = ''''; ' +
            'DecPlaces_Empty=equal; ',
            Source));
    end;

    local procedure ExpectedOpenNewReads3(Source: Text): Text
    begin
        exit(StrSubstNo(
            'IntAuto_Value=0; ' +
            'IntAuto_AsInteger=0; ' +
            'IntAuto_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'IntFld_Value=0; ' +
            'IntFld_AsInteger=0; ' +
            'IntFld_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'DecPlaces_Value=0.000; ' +
            'DecPlaces_AsInteger=0; ' +
            'DecPlaces_AsBoolean=error Argument: Invalid Conversion. Source: Decimal, Destination: NavBoolean.; ',
            Source));
    end;

    local procedure ExpectedOpenNewMoreReads3(Source: Text): Text
    begin
        exit(StrSubstNo(
            'IntAuto_AsDecimal=0; ' +
            'IntAuto_AsDate=; ' +
            'IntAuto_AsTime=; ' +
            'IntFld_AsDecimal=0; ' +
            'IntFld_AsDate=; ' +
            'IntFld_AsTime=; ' +
            'DecPlaces_AsDecimal=0; ' +
            'DecPlaces_AsDate=error Argument: Invalid Conversion. Source: Decimal, Destination: NavDate.; ' +
            'DecPlaces_AsTime=; ',
            Source));
    end;

    local procedure ExpectedOpenNewAssertEquals3(Source: Text): Text
    begin
        exit(StrSubstNo(
            'IntAuto_0=equal; ' +
            'IntAuto_Empty=error TestAssertEquals: AssertEquals for Field: %1IntAuto Expected = '''', Actual = ''0''; ' +
            'IntAuto_Number=error TestAssertEquals: AssertEquals for Field: %1IntAuto Expected = ''1000'', Actual = ''0''; ' +
            'IntFld_0=equal; ' +
            'IntFld_Empty=error TestAssertEquals: AssertEquals for Field: %1IntFld Expected = '''', Actual = ''0''; ' +
            'IntFld_Number=error TestAssertEquals: AssertEquals for Field: %1IntFld Expected = ''1000'', Actual = ''0''; ' +
            'DecPlaces_0=error TestAssertEquals: AssertEquals for Field: %1DecPlaces Expected = ''0'', Actual = ''0.000''; ' +
            'DecPlaces_Empty=error TestAssertEquals: AssertEquals for Field: %1DecPlaces Expected = '''', Actual = ''0.000''; ' +
            'DecPlaces_Number=error TestAssertEquals: AssertEquals for Field: %1DecPlaces Expected = ''1,000.000'', Actual = ''0.000''; ',
            Source));
    end;

    local procedure ExpectedOpenNewReads4(Source: Text): Text
    begin
        exit(StrSubstNo(
            'Text_Value=0; ' +
            'Text_AsInteger=0; ' +
            'Text_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Code_Value=0; ' +
            'Code_AsInteger=0; ' +
            'Code_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Int_Value=999+; ' +
            'Int_AsInteger=1000; ' +
            'Int_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Opt_Value=1; ' +
            'Opt_AsInteger=1; ' +
            'Opt_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Enum_Value=1; ' +
            'Enum_AsInteger=1; ' +
            'Enum_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Dec_Value=1.50; ' +
            'Dec_AsInteger=2; ' +
            'Dec_AsBoolean=error Argument: Invalid Conversion. Source: Decimal, Destination: NavBoolean.; ' +
            'Bool_Value=0; ' +
            'Bool_AsInteger=0; ' +
            'Bool_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Date_Value=0; ' +
            'Date_AsInteger=0; ' +
            'Date_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Big_Value=0; ' +
            'Big_AsInteger=0; ' +
            'Big_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Time_Value=0; ' +
            'Time_AsInteger=0; ' +
            'Time_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'DateTime_Value=0; ' +
            'DateTime_AsInteger=0; ' +
            'DateTime_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Guid_Value=0; ' +
            'Guid_AsInteger=0; ' +
            'Guid_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ' +
            'Dur_Value=0; ' +
            'Dur_AsInteger=0; ' +
            'Dur_AsBoolean=error Argument: Invalid Conversion. Source: Int32, Destination: NavBoolean.; ',
            Source));
    end;

    local procedure ExpectedOpenNewMoreReads4(Source: Text): Text
    begin
        exit(StrSubstNo(
            'Text_AsDecimal=0; ' +
            'Text_AsDate=; ' +
            'Text_AsTime=; ' +
            'Code_AsDecimal=0; ' +
            'Code_AsDate=; ' +
            'Code_AsTime=; ' +
            'Int_AsDecimal=1000; ' +
            'Int_AsDate=0001-05-14; ' +
            'Int_AsTime=00:00:00.999; ' +
            'Opt_AsDecimal=1; ' +
            'Opt_AsDate=0001-01-02; ' +
            'Opt_AsTime=00:00:00; ' +
            'Enum_AsDecimal=1; ' +
            'Enum_AsDate=0001-01-02; ' +
            'Enum_AsTime=00:00:00; ' +
            'Dec_AsDecimal=1.5; ' +
            'Dec_AsDate=error Argument: Invalid Conversion. Source: Decimal, Destination: NavDate.; ' +
            'Dec_AsTime=00:00:00.001; ' +
            'Bool_AsDecimal=0; ' +
            'Bool_AsDate=; ' +
            'Bool_AsTime=; ' +
            'Date_AsDecimal=0; ' +
            'Date_AsDate=; ' +
            'Date_AsTime=; ' +
            'Big_AsDecimal=0; ' +
            'Big_AsDate=; ' +
            'Big_AsTime=; ' +
            'Time_AsDecimal=0; ' +
            'Time_AsDate=; ' +
            'Time_AsTime=; ' +
            'DateTime_AsDecimal=0; ' +
            'DateTime_AsDate=; ' +
            'DateTime_AsTime=; ' +
            'Guid_AsDecimal=0; ' +
            'Guid_AsDate=; ' +
            'Guid_AsTime=; ' +
            'Dur_AsDecimal=0; ' +
            'Dur_AsDate=; ' +
            'Dur_AsTime=; ',
            Source));
    end;

    local procedure ExpectedOpenNewAssertEquals4(Source: Text): Text
    begin
        exit(StrSubstNo(
            'Text_0=equal; ' +
            'Text_Empty=error TestAssertEquals: AssertEquals for Field: %1Text Expected = '''', Actual = ''0''; ' +
            'Text_Number=error TestAssertEquals: AssertEquals for Field: %1Text Expected = ''1000'', Actual = ''0''; ' +
            'Code_0=equal; ' +
            'Code_Empty=error TestAssertEquals: AssertEquals for Field: %1Code Expected = '''', Actual = ''0''; ' +
            'Int_0=error TestAssertEquals: AssertEquals for Field: %1Int Expected = ''0'', Actual = ''999+''; ' +
            'Int_Empty=error TestAssertEquals: AssertEquals for Field: %1Int Expected = '''', Actual = ''999+''; ' +
            'Int_Number=error TestAssertEquals: AssertEquals for Field: %1Int Expected = ''1000'', Actual = ''999+''; ' +
            'Opt_0=error TestAssertEquals: AssertEquals for Field: %1Opt Expected = ''0'', Actual = ''1''; ' +
            'Opt_Empty=error TestAssertEquals: AssertEquals for Field: %1Opt Expected = '''', Actual = ''1''; ' +
            'Opt_Number=error TestAssertEquals: AssertEquals for Field: %1Opt Expected = ''1000'', Actual = ''1''; ' +
            'Enum_0=error TestAssertEquals: AssertEquals for Field: %1Enum Expected = ''0'', Actual = ''1''; ' +
            'Enum_Empty=error TestAssertEquals: AssertEquals for Field: %1Enum Expected = '''', Actual = ''1''; ' +
            'Dec_0=error TestAssertEquals: AssertEquals for Field: %1Dec Expected = ''0'', Actual = ''1.50''; ' +
            'Dec_Empty=error TestAssertEquals: AssertEquals for Field: %1Dec Expected = '''', Actual = ''1.50''; ' +
            'Dec_Number=error TestAssertEquals: AssertEquals for Field: %1Dec Expected = ''1,000.00'', Actual = ''1.50''; ' +
            'Bool_0=equal; ' +
            'Bool_Empty=error TestAssertEquals: AssertEquals for Field: %1Bool Expected = '''', Actual = ''0''; ' +
            'Date_0=equal; ' +
            'Date_Empty=error TestAssertEquals: AssertEquals for Field: %1Date Expected = '''', Actual = ''0''; ' +
            'Big_0=equal; ' +
            'Big_Empty=error TestAssertEquals: AssertEquals for Field: %1Big Expected = '''', Actual = ''0''; ' +
            'Time_0=equal; ' +
            'Time_Empty=error TestAssertEquals: AssertEquals for Field: %1Time Expected = '''', Actual = ''0''; ' +
            'DateTime_0=equal; ' +
            'DateTime_Empty=error TestAssertEquals: AssertEquals for Field: %1DateTime Expected = '''', Actual = ''0''; ' +
            'Guid_0=equal; ' +
            'Guid_Empty=error TestAssertEquals: AssertEquals for Field: %1Guid Expected = '''', Actual = ''0''; ' +
            'Dur_0=equal; ' +
            'Dur_Empty=error TestAssertEquals: AssertEquals for Field: %1Dur Expected = '''', Actual = ''0''; ',
            Source));
    end;

    local procedure VariableReads(var Pg: TestPage "TP Cue Read Card") Shown: Text
    begin
        Shown += 'Text_Value=' + Read(Pg, 741) + '; ';
        Shown += 'Text_AsInteger=' + Read(Pg, 1) + '; ';
        Shown += 'Text_AsBoolean=' + Read(Pg, 27) + '; ';
        Shown += 'Code_Value=' + Read(Pg, 742) + '; ';
        Shown += 'Code_AsInteger=' + Read(Pg, 2) + '; ';
        Shown += 'Code_AsBoolean=' + Read(Pg, 28) + '; ';
        Shown += 'Int_Value=' + Read(Pg, 98) + '; ';
        Shown += 'Int_AsInteger=' + Read(Pg, 3) + '; ';
        Shown += 'Int_AsBoolean=' + Read(Pg, 29) + '; ';
        Shown += 'Opt_Value=' + Read(Pg, 102) + '; ';
        Shown += 'Opt_AsInteger=' + Read(Pg, 4) + '; ';
        Shown += 'Opt_AsBoolean=' + Read(Pg, 30) + '; ';
        Shown += 'Enum_Value=' + Read(Pg, 106) + '; ';
        Shown += 'Enum_AsInteger=' + Read(Pg, 5) + '; ';
        Shown += 'Enum_AsBoolean=' + Read(Pg, 31) + '; ';
        Shown += 'Dec_Value=' + Read(Pg, 743) + '; ';
        Shown += 'Dec_AsInteger=' + Read(Pg, 6) + '; ';
        Shown += 'Dec_AsBoolean=' + Read(Pg, 32) + '; ';
        Shown += 'Bool_Value=' + Read(Pg, 744) + '; ';
        Shown += 'Bool_AsInteger=' + Read(Pg, 7) + '; ';
        Shown += 'Bool_AsBoolean=' + Read(Pg, 33) + '; ';
        Shown += 'Date_Value=' + Read(Pg, 745) + '; ';
        Shown += 'Date_AsInteger=' + Read(Pg, 8) + '; ';
        Shown += 'Date_AsBoolean=' + Read(Pg, 34) + '; ';
        Shown += 'Big_Value=' + Read(Pg, 746) + '; ';
        Shown += 'Big_AsInteger=' + Read(Pg, 9) + '; ';
        Shown += 'Big_AsBoolean=' + Read(Pg, 35) + '; ';
        Shown += 'Time_Value=' + Read(Pg, 747) + '; ';
        Shown += 'Time_AsInteger=' + Read(Pg, 10) + '; ';
        Shown += 'Time_AsBoolean=' + Read(Pg, 36) + '; ';
        Shown += 'DateTime_Value=' + Read(Pg, 748) + '; ';
        Shown += 'DateTime_AsInteger=' + Read(Pg, 11) + '; ';
        Shown += 'DateTime_AsBoolean=' + Read(Pg, 37) + '; ';
        Shown += 'Guid_Value=' + Read(Pg, 749) + '; ';
        Shown += 'Guid_AsInteger=' + Read(Pg, 12) + '; ';
        Shown += 'Guid_AsBoolean=' + Read(Pg, 38) + '; ';
        Shown += 'Dur_Value=' + Read(Pg, 750) + '; ';
        Shown += 'Dur_AsInteger=' + Read(Pg, 13) + '; ';
        Shown += 'Dur_AsBoolean=' + Read(Pg, 39) + '; ';
    end;

    local procedure VariableMoreReads(var Pg: TestPage "TP Cue Read Card") Shown: Text
    begin
        Shown += 'Text_AsDecimal=' + Read(Pg, 14) + '; ';
        Shown += 'Text_AsDate=' + Read(Pg, 40) + '; ';
        Shown += 'Text_AsTime=' + Read(Pg, 53) + '; ';
        Shown += 'Code_AsDecimal=' + Read(Pg, 15) + '; ';
        Shown += 'Code_AsDate=' + Read(Pg, 41) + '; ';
        Shown += 'Code_AsTime=' + Read(Pg, 54) + '; ';
        Shown += 'Int_AsDecimal=' + Read(Pg, 16) + '; ';
        Shown += 'Int_AsDate=' + Read(Pg, 42) + '; ';
        Shown += 'Int_AsTime=' + Read(Pg, 55) + '; ';
        Shown += 'Opt_AsDecimal=' + Read(Pg, 17) + '; ';
        Shown += 'Opt_AsDate=' + Read(Pg, 43) + '; ';
        Shown += 'Opt_AsTime=' + Read(Pg, 56) + '; ';
        Shown += 'Enum_AsDecimal=' + Read(Pg, 18) + '; ';
        Shown += 'Enum_AsDate=' + Read(Pg, 44) + '; ';
        Shown += 'Enum_AsTime=' + Read(Pg, 57) + '; ';
        Shown += 'Dec_AsDecimal=' + Read(Pg, 19) + '; ';
        Shown += 'Dec_AsDate=' + Read(Pg, 45) + '; ';
        Shown += 'Dec_AsTime=' + Read(Pg, 58) + '; ';
        Shown += 'Bool_AsDecimal=' + Read(Pg, 20) + '; ';
        Shown += 'Bool_AsDate=' + Read(Pg, 46) + '; ';
        Shown += 'Bool_AsTime=' + Read(Pg, 59) + '; ';
        Shown += 'Date_AsDecimal=' + Read(Pg, 21) + '; ';
        Shown += 'Date_AsDate=' + Read(Pg, 47) + '; ';
        Shown += 'Date_AsTime=' + Read(Pg, 60) + '; ';
        Shown += 'Big_AsDecimal=' + Read(Pg, 22) + '; ';
        Shown += 'Big_AsDate=' + Read(Pg, 48) + '; ';
        Shown += 'Big_AsTime=' + Read(Pg, 61) + '; ';
        Shown += 'Time_AsDecimal=' + Read(Pg, 23) + '; ';
        Shown += 'Time_AsDate=' + Read(Pg, 49) + '; ';
        Shown += 'Time_AsTime=' + Read(Pg, 62) + '; ';
        Shown += 'DateTime_AsDecimal=' + Read(Pg, 24) + '; ';
        Shown += 'DateTime_AsDate=' + Read(Pg, 50) + '; ';
        Shown += 'DateTime_AsTime=' + Read(Pg, 63) + '; ';
        Shown += 'Guid_AsDecimal=' + Read(Pg, 25) + '; ';
        Shown += 'Guid_AsDate=' + Read(Pg, 51) + '; ';
        Shown += 'Guid_AsTime=' + Read(Pg, 64) + '; ';
        Shown += 'Dur_AsDecimal=' + Read(Pg, 26) + '; ';
        Shown += 'Dur_AsDate=' + Read(Pg, 52) + '; ';
        Shown += 'Dur_AsTime=' + Read(Pg, 65) + '; ';
    end;

    local procedure VariableAssertEquals(var Pg: TestPage "TP Cue Read Card") Shown: Text
    begin
        Shown += 'Text_0=' + Read(Pg, 82) + '; ';
        Shown += 'Text_Empty=' + Read(Pg, 751) + '; ';
        Shown += 'Text_Number=' + Read(Pg, 752) + '; ';
        Shown += 'Code_0=' + Read(Pg, 86) + '; ';
        Shown += 'Code_Empty=' + Read(Pg, 753) + '; ';
        Shown += 'Int_0=' + Read(Pg, 66) + '; ';
        Shown += 'Int_Empty=' + Read(Pg, 69) + '; ';
        Shown += 'Opt_0=' + Read(Pg, 70) + '; ';
        Shown += 'Opt_Empty=' + Read(Pg, 73) + '; ';
        Shown += 'Enum_0=' + Read(Pg, 75) + '; ';
        Shown += 'Enum_Empty=' + Read(Pg, 78) + '; ';
        Shown += 'Dec_0=' + Read(Pg, 80) + '; ';
        Shown += 'Dec_Empty=' + Read(Pg, 754) + '; ';
        Shown += 'Bool_0=' + Read(Pg, 90) + '; ';
        Shown += 'Bool_Empty=' + Read(Pg, 755) + '; ';
        Shown += 'Date_0=' + Read(Pg, 92) + '; ';
        Shown += 'Date_Empty=' + Read(Pg, 756) + '; ';
        Shown += 'Big_0=' + Read(Pg, 93) + '; ';
        Shown += 'Big_Empty=' + Read(Pg, 757) + '; ';
        Shown += 'Time_0=' + Read(Pg, 94) + '; ';
        Shown += 'Time_Empty=' + Read(Pg, 758) + '; ';
        Shown += 'DateTime_0=' + Read(Pg, 95) + '; ';
        Shown += 'DateTime_Empty=' + Read(Pg, 759) + '; ';
        Shown += 'Guid_0=' + Read(Pg, 96) + '; ';
        Shown += 'Guid_Empty=' + Read(Pg, 760) + '; ';
        Shown += 'Dur_0=' + Read(Pg, 97) + '; ';
        Shown += 'Dur_Empty=' + Read(Pg, 761) + '; ';
    end;

    local procedure VariableAssertEquals2(var Pg: TestPage "TP Cue Read Card") Shown: Text
    begin
        Shown += 'Text_0=' + Read(Pg, 82) + '; ';
        Shown += 'Text_Empty=' + Read(Pg, 751) + '; ';
        Shown += 'Text_Number=' + Read(Pg, 752) + '; ';
        Shown += 'Code_0=' + Read(Pg, 86) + '; ';
        Shown += 'Code_Empty=' + Read(Pg, 753) + '; ';
        Shown += 'Int_0=' + Read(Pg, 66) + '; ';
        Shown += 'Int_Empty=' + Read(Pg, 69) + '; ';
        Shown += 'Int_Number=' + Read(Pg, 101) + '; ';
        Shown += 'Opt_0=' + Read(Pg, 70) + '; ';
        Shown += 'Opt_Empty=' + Read(Pg, 73) + '; ';
        Shown += 'Opt_Number=' + Read(Pg, 105) + '; ';
        Shown += 'Enum_0=' + Read(Pg, 75) + '; ';
        Shown += 'Enum_Empty=' + Read(Pg, 78) + '; ';
        Shown += 'Dec_0=' + Read(Pg, 80) + '; ';
        Shown += 'Dec_Empty=' + Read(Pg, 754) + '; ';
        Shown += 'Dec_Number=' + Read(Pg, 762) + '; ';
        Shown += 'Bool_0=' + Read(Pg, 90) + '; ';
        Shown += 'Bool_Empty=' + Read(Pg, 755) + '; ';
        Shown += 'Date_0=' + Read(Pg, 92) + '; ';
        Shown += 'Date_Empty=' + Read(Pg, 756) + '; ';
        Shown += 'Big_0=' + Read(Pg, 93) + '; ';
        Shown += 'Big_Empty=' + Read(Pg, 757) + '; ';
        Shown += 'Time_0=' + Read(Pg, 94) + '; ';
        Shown += 'Time_Empty=' + Read(Pg, 758) + '; ';
        Shown += 'DateTime_0=' + Read(Pg, 95) + '; ';
        Shown += 'DateTime_Empty=' + Read(Pg, 759) + '; ';
        Shown += 'Guid_0=' + Read(Pg, 96) + '; ';
        Shown += 'Guid_Empty=' + Read(Pg, 760) + '; ';
        Shown += 'Dur_0=' + Read(Pg, 97) + '; ';
        Shown += 'Dur_Empty=' + Read(Pg, 761) + '; ';
    end;

    local procedure ExpressionReads(var Pg: TestPage "TP Cue Read Card") Shown: Text
    begin
        Shown += 'Text_Value=' + Read(Pg, 763) + '; ';
        Shown += 'Text_AsInteger=' + Read(Pg, 110) + '; ';
        Shown += 'Text_AsBoolean=' + Read(Pg, 138) + '; ';
        Shown += 'Code_Value=' + Read(Pg, 764) + '; ';
        Shown += 'Code_AsInteger=' + Read(Pg, 111) + '; ';
        Shown += 'Code_AsBoolean=' + Read(Pg, 139) + '; ';
        Shown += 'Int_Value=' + Read(Pg, 216) + '; ';
        Shown += 'Int_AsInteger=' + Read(Pg, 112) + '; ';
        Shown += 'Int_AsBoolean=' + Read(Pg, 140) + '; ';
        Shown += 'Opt_Value=' + Read(Pg, 220) + '; ';
        Shown += 'Opt_AsInteger=' + Read(Pg, 113) + '; ';
        Shown += 'Opt_AsBoolean=' + Read(Pg, 141) + '; ';
        Shown += 'Enum_Value=' + Read(Pg, 224) + '; ';
        Shown += 'Enum_AsInteger=' + Read(Pg, 114) + '; ';
        Shown += 'Enum_AsBoolean=' + Read(Pg, 142) + '; ';
        Shown += 'Dec_Value=' + Read(Pg, 765) + '; ';
        Shown += 'Dec_AsInteger=' + Read(Pg, 115) + '; ';
        Shown += 'Dec_AsBoolean=' + Read(Pg, 143) + '; ';
        Shown += 'Bool_Value=' + Read(Pg, 766) + '; ';
        Shown += 'Bool_AsInteger=' + Read(Pg, 116) + '; ';
        Shown += 'Bool_AsBoolean=' + Read(Pg, 144) + '; ';
        Shown += 'Date_Value=' + Read(Pg, 767) + '; ';
        Shown += 'Date_AsInteger=' + Read(Pg, 117) + '; ';
        Shown += 'Date_AsBoolean=' + Read(Pg, 145) + '; ';
        Shown += 'Big_Value=' + Read(Pg, 768) + '; ';
        Shown += 'Big_AsInteger=' + Read(Pg, 118) + '; ';
        Shown += 'Big_AsBoolean=' + Read(Pg, 146) + '; ';
        Shown += 'Time_Value=' + Read(Pg, 769) + '; ';
        Shown += 'Time_AsInteger=' + Read(Pg, 119) + '; ';
        Shown += 'Time_AsBoolean=' + Read(Pg, 147) + '; ';
        Shown += 'DateTime_Value=' + Read(Pg, 770) + '; ';
        Shown += 'DateTime_AsInteger=' + Read(Pg, 120) + '; ';
        Shown += 'DateTime_AsBoolean=' + Read(Pg, 148) + '; ';
        Shown += 'Guid_Value=' + Read(Pg, 771) + '; ';
        Shown += 'Guid_AsInteger=' + Read(Pg, 121) + '; ';
        Shown += 'Guid_AsBoolean=' + Read(Pg, 149) + '; ';
        Shown += 'Dur_Value=' + Read(Pg, 772) + '; ';
        Shown += 'Dur_AsInteger=' + Read(Pg, 122) + '; ';
        Shown += 'Dur_AsBoolean=' + Read(Pg, 150) + '; ';
    end;

    local procedure ExpressionMoreReads(var Pg: TestPage "TP Cue Read Card") Shown: Text
    begin
        Shown += 'Text_AsDecimal=' + Read(Pg, 124) + '; ';
        Shown += 'Text_AsDate=' + Read(Pg, 152) + '; ';
        Shown += 'Text_AsTime=' + Read(Pg, 166) + '; ';
        Shown += 'Code_AsDecimal=' + Read(Pg, 125) + '; ';
        Shown += 'Code_AsDate=' + Read(Pg, 153) + '; ';
        Shown += 'Code_AsTime=' + Read(Pg, 167) + '; ';
        Shown += 'Int_AsDecimal=' + Read(Pg, 126) + '; ';
        Shown += 'Int_AsDate=' + Read(Pg, 154) + '; ';
        Shown += 'Int_AsTime=' + Read(Pg, 168) + '; ';
        Shown += 'Opt_AsDecimal=' + Read(Pg, 127) + '; ';
        Shown += 'Opt_AsDate=' + Read(Pg, 155) + '; ';
        Shown += 'Opt_AsTime=' + Read(Pg, 169) + '; ';
        Shown += 'Enum_AsDecimal=' + Read(Pg, 128) + '; ';
        Shown += 'Enum_AsDate=' + Read(Pg, 156) + '; ';
        Shown += 'Enum_AsTime=' + Read(Pg, 170) + '; ';
        Shown += 'Dec_AsDecimal=' + Read(Pg, 129) + '; ';
        Shown += 'Dec_AsDate=' + Read(Pg, 157) + '; ';
        Shown += 'Dec_AsTime=' + Read(Pg, 171) + '; ';
        Shown += 'Bool_AsDecimal=' + Read(Pg, 130) + '; ';
        Shown += 'Bool_AsDate=' + Read(Pg, 158) + '; ';
        Shown += 'Bool_AsTime=' + Read(Pg, 172) + '; ';
        Shown += 'Date_AsDecimal=' + Read(Pg, 131) + '; ';
        Shown += 'Date_AsDate=' + Read(Pg, 159) + '; ';
        Shown += 'Date_AsTime=' + Read(Pg, 173) + '; ';
        Shown += 'Big_AsDecimal=' + Read(Pg, 132) + '; ';
        Shown += 'Big_AsDate=' + Read(Pg, 160) + '; ';
        Shown += 'Big_AsTime=' + Read(Pg, 174) + '; ';
        Shown += 'Time_AsDecimal=' + Read(Pg, 133) + '; ';
        Shown += 'Time_AsDate=' + Read(Pg, 161) + '; ';
        Shown += 'Time_AsTime=' + Read(Pg, 175) + '; ';
        Shown += 'DateTime_AsDecimal=' + Read(Pg, 134) + '; ';
        Shown += 'DateTime_AsDate=' + Read(Pg, 162) + '; ';
        Shown += 'DateTime_AsTime=' + Read(Pg, 176) + '; ';
        Shown += 'Guid_AsDecimal=' + Read(Pg, 135) + '; ';
        Shown += 'Guid_AsDate=' + Read(Pg, 163) + '; ';
        Shown += 'Guid_AsTime=' + Read(Pg, 177) + '; ';
        Shown += 'Dur_AsDecimal=' + Read(Pg, 136) + '; ';
        Shown += 'Dur_AsDate=' + Read(Pg, 164) + '; ';
        Shown += 'Dur_AsTime=' + Read(Pg, 178) + '; ';
    end;

    local procedure ExpressionAssertEquals(var Pg: TestPage "TP Cue Read Card") Shown: Text
    begin
        Shown += 'Text_0=' + Read(Pg, 200) + '; ';
        Shown += 'Text_Empty=' + Read(Pg, 773) + '; ';
        Shown += 'Text_Number=' + Read(Pg, 774) + '; ';
        Shown += 'Code_0=' + Read(Pg, 204) + '; ';
        Shown += 'Code_Empty=' + Read(Pg, 775) + '; ';
        Shown += 'Int_0=' + Read(Pg, 180) + '; ';
        Shown += 'Int_Empty=' + Read(Pg, 183) + '; ';
        Shown += 'Opt_0=' + Read(Pg, 184) + '; ';
        Shown += 'Opt_Empty=' + Read(Pg, 187) + '; ';
        Shown += 'Enum_0=' + Read(Pg, 189) + '; ';
        Shown += 'Enum_Empty=' + Read(Pg, 192) + '; ';
        Shown += 'Dec_0=' + Read(Pg, 194) + '; ';
        Shown += 'Dec_Empty=' + Read(Pg, 776) + '; ';
        Shown += 'Bool_0=' + Read(Pg, 208) + '; ';
        Shown += 'Bool_Empty=' + Read(Pg, 777) + '; ';
        Shown += 'Date_0=' + Read(Pg, 210) + '; ';
        Shown += 'Date_Empty=' + Read(Pg, 778) + '; ';
        Shown += 'Big_0=' + Read(Pg, 211) + '; ';
        Shown += 'Big_Empty=' + Read(Pg, 779) + '; ';
        Shown += 'Time_0=' + Read(Pg, 212) + '; ';
        Shown += 'Time_Empty=' + Read(Pg, 780) + '; ';
        Shown += 'DateTime_0=' + Read(Pg, 213) + '; ';
        Shown += 'DateTime_Empty=' + Read(Pg, 781) + '; ';
        Shown += 'Guid_0=' + Read(Pg, 214) + '; ';
        Shown += 'Guid_Empty=' + Read(Pg, 782) + '; ';
        Shown += 'Dur_0=' + Read(Pg, 215) + '; ';
        Shown += 'Dur_Empty=' + Read(Pg, 783) + '; ';
    end;

    local procedure ExpressionAssertEquals2(var Pg: TestPage "TP Cue Read Card") Shown: Text
    begin
        Shown += 'Text_0=' + Read(Pg, 200) + '; ';
        Shown += 'Text_Empty=' + Read(Pg, 773) + '; ';
        Shown += 'Text_Number=' + Read(Pg, 774) + '; ';
        Shown += 'Code_0=' + Read(Pg, 204) + '; ';
        Shown += 'Code_Empty=' + Read(Pg, 775) + '; ';
        Shown += 'Int_0=' + Read(Pg, 180) + '; ';
        Shown += 'Int_Empty=' + Read(Pg, 183) + '; ';
        Shown += 'Int_Number=' + Read(Pg, 219) + '; ';
        Shown += 'Opt_0=' + Read(Pg, 184) + '; ';
        Shown += 'Opt_Empty=' + Read(Pg, 187) + '; ';
        Shown += 'Opt_Number=' + Read(Pg, 223) + '; ';
        Shown += 'Enum_0=' + Read(Pg, 189) + '; ';
        Shown += 'Enum_Empty=' + Read(Pg, 192) + '; ';
        Shown += 'Dec_0=' + Read(Pg, 194) + '; ';
        Shown += 'Dec_Empty=' + Read(Pg, 776) + '; ';
        Shown += 'Dec_Number=' + Read(Pg, 784) + '; ';
        Shown += 'Bool_0=' + Read(Pg, 208) + '; ';
        Shown += 'Bool_Empty=' + Read(Pg, 777) + '; ';
        Shown += 'Date_0=' + Read(Pg, 210) + '; ';
        Shown += 'Date_Empty=' + Read(Pg, 778) + '; ';
        Shown += 'Big_0=' + Read(Pg, 211) + '; ';
        Shown += 'Big_Empty=' + Read(Pg, 779) + '; ';
        Shown += 'Time_0=' + Read(Pg, 212) + '; ';
        Shown += 'Time_Empty=' + Read(Pg, 780) + '; ';
        Shown += 'DateTime_0=' + Read(Pg, 213) + '; ';
        Shown += 'DateTime_Empty=' + Read(Pg, 781) + '; ';
        Shown += 'Guid_0=' + Read(Pg, 214) + '; ';
        Shown += 'Guid_Empty=' + Read(Pg, 782) + '; ';
        Shown += 'Dur_0=' + Read(Pg, 215) + '; ';
        Shown += 'Dur_Empty=' + Read(Pg, 783) + '; ';
    end;

    local procedure FlowFieldReads(var Pg: TestPage "TP Cue Read Card") Shown: Text
    begin
        Shown += 'Text_Value=' + Read(Pg, 785) + '; ';
        Shown += 'Text_AsInteger=' + Read(Pg, 232) + '; ';
        Shown += 'Text_AsBoolean=' + Read(Pg, 258) + '; ';
        Shown += 'Code_Value=' + Read(Pg, 786) + '; ';
        Shown += 'Code_AsInteger=' + Read(Pg, 233) + '; ';
        Shown += 'Code_AsBoolean=' + Read(Pg, 259) + '; ';
        Shown += 'Int_Value=' + Read(Pg, 329) + '; ';
        Shown += 'Int_AsInteger=' + Read(Pg, 234) + '; ';
        Shown += 'Int_AsBoolean=' + Read(Pg, 260) + '; ';
        Shown += 'Opt_Value=' + Read(Pg, 333) + '; ';
        Shown += 'Opt_AsInteger=' + Read(Pg, 235) + '; ';
        Shown += 'Opt_AsBoolean=' + Read(Pg, 261) + '; ';
        Shown += 'Enum_Value=' + Read(Pg, 337) + '; ';
        Shown += 'Enum_AsInteger=' + Read(Pg, 236) + '; ';
        Shown += 'Enum_AsBoolean=' + Read(Pg, 262) + '; ';
        Shown += 'Dec_Value=' + Read(Pg, 787) + '; ';
        Shown += 'Dec_AsInteger=' + Read(Pg, 237) + '; ';
        Shown += 'Dec_AsBoolean=' + Read(Pg, 263) + '; ';
        Shown += 'Bool_Value=' + Read(Pg, 788) + '; ';
        Shown += 'Bool_AsInteger=' + Read(Pg, 238) + '; ';
        Shown += 'Bool_AsBoolean=' + Read(Pg, 264) + '; ';
        Shown += 'Date_Value=' + Read(Pg, 789) + '; ';
        Shown += 'Date_AsInteger=' + Read(Pg, 239) + '; ';
        Shown += 'Date_AsBoolean=' + Read(Pg, 265) + '; ';
        Shown += 'Big_Value=' + Read(Pg, 790) + '; ';
        Shown += 'Big_AsInteger=' + Read(Pg, 240) + '; ';
        Shown += 'Big_AsBoolean=' + Read(Pg, 266) + '; ';
        Shown += 'Time_Value=' + Read(Pg, 791) + '; ';
        Shown += 'Time_AsInteger=' + Read(Pg, 241) + '; ';
        Shown += 'Time_AsBoolean=' + Read(Pg, 267) + '; ';
        Shown += 'DateTime_Value=' + Read(Pg, 792) + '; ';
        Shown += 'DateTime_AsInteger=' + Read(Pg, 242) + '; ';
        Shown += 'DateTime_AsBoolean=' + Read(Pg, 268) + '; ';
        Shown += 'Guid_Value=' + Read(Pg, 793) + '; ';
        Shown += 'Guid_AsInteger=' + Read(Pg, 243) + '; ';
        Shown += 'Guid_AsBoolean=' + Read(Pg, 269) + '; ';
        Shown += 'Dur_Value=' + Read(Pg, 794) + '; ';
        Shown += 'Dur_AsInteger=' + Read(Pg, 244) + '; ';
        Shown += 'Dur_AsBoolean=' + Read(Pg, 270) + '; ';
    end;

    local procedure FlowFieldMoreReads(var Pg: TestPage "TP Cue Read Card") Shown: Text
    begin
        Shown += 'Text_AsDecimal=' + Read(Pg, 245) + '; ';
        Shown += 'Text_AsDate=' + Read(Pg, 271) + '; ';
        Shown += 'Text_AsTime=' + Read(Pg, 284) + '; ';
        Shown += 'Code_AsDecimal=' + Read(Pg, 246) + '; ';
        Shown += 'Code_AsDate=' + Read(Pg, 272) + '; ';
        Shown += 'Code_AsTime=' + Read(Pg, 285) + '; ';
        Shown += 'Int_AsDecimal=' + Read(Pg, 247) + '; ';
        Shown += 'Int_AsDate=' + Read(Pg, 273) + '; ';
        Shown += 'Int_AsTime=' + Read(Pg, 286) + '; ';
        Shown += 'Opt_AsDecimal=' + Read(Pg, 248) + '; ';
        Shown += 'Opt_AsDate=' + Read(Pg, 274) + '; ';
        Shown += 'Opt_AsTime=' + Read(Pg, 287) + '; ';
        Shown += 'Enum_AsDecimal=' + Read(Pg, 249) + '; ';
        Shown += 'Enum_AsDate=' + Read(Pg, 275) + '; ';
        Shown += 'Enum_AsTime=' + Read(Pg, 288) + '; ';
        Shown += 'Dec_AsDecimal=' + Read(Pg, 250) + '; ';
        Shown += 'Dec_AsDate=' + Read(Pg, 276) + '; ';
        Shown += 'Dec_AsTime=' + Read(Pg, 289) + '; ';
        Shown += 'Bool_AsDecimal=' + Read(Pg, 251) + '; ';
        Shown += 'Bool_AsDate=' + Read(Pg, 277) + '; ';
        Shown += 'Bool_AsTime=' + Read(Pg, 290) + '; ';
        Shown += 'Date_AsDecimal=' + Read(Pg, 252) + '; ';
        Shown += 'Date_AsDate=' + Read(Pg, 278) + '; ';
        Shown += 'Date_AsTime=' + Read(Pg, 291) + '; ';
        Shown += 'Big_AsDecimal=' + Read(Pg, 253) + '; ';
        Shown += 'Big_AsDate=' + Read(Pg, 279) + '; ';
        Shown += 'Big_AsTime=' + Read(Pg, 292) + '; ';
        Shown += 'Time_AsDecimal=' + Read(Pg, 254) + '; ';
        Shown += 'Time_AsDate=' + Read(Pg, 280) + '; ';
        Shown += 'Time_AsTime=' + Read(Pg, 293) + '; ';
        Shown += 'DateTime_AsDecimal=' + Read(Pg, 255) + '; ';
        Shown += 'DateTime_AsDate=' + Read(Pg, 281) + '; ';
        Shown += 'DateTime_AsTime=' + Read(Pg, 294) + '; ';
        Shown += 'Guid_AsDecimal=' + Read(Pg, 256) + '; ';
        Shown += 'Guid_AsDate=' + Read(Pg, 282) + '; ';
        Shown += 'Guid_AsTime=' + Read(Pg, 295) + '; ';
        Shown += 'Dur_AsDecimal=' + Read(Pg, 257) + '; ';
        Shown += 'Dur_AsDate=' + Read(Pg, 283) + '; ';
        Shown += 'Dur_AsTime=' + Read(Pg, 296) + '; ';
    end;

    local procedure FlowFieldAssertEquals(var Pg: TestPage "TP Cue Read Card") Shown: Text
    begin
        Shown += 'Text_0=' + Read(Pg, 313) + '; ';
        Shown += 'Text_Empty=' + Read(Pg, 795) + '; ';
        Shown += 'Text_Number=' + Read(Pg, 796) + '; ';
        Shown += 'Code_0=' + Read(Pg, 317) + '; ';
        Shown += 'Code_Empty=' + Read(Pg, 797) + '; ';
        Shown += 'Int_0=' + Read(Pg, 297) + '; ';
        Shown += 'Int_Empty=' + Read(Pg, 300) + '; ';
        Shown += 'Opt_0=' + Read(Pg, 301) + '; ';
        Shown += 'Opt_Empty=' + Read(Pg, 304) + '; ';
        Shown += 'Enum_0=' + Read(Pg, 306) + '; ';
        Shown += 'Enum_Empty=' + Read(Pg, 309) + '; ';
        Shown += 'Dec_0=' + Read(Pg, 311) + '; ';
        Shown += 'Dec_Empty=' + Read(Pg, 798) + '; ';
        Shown += 'Bool_0=' + Read(Pg, 321) + '; ';
        Shown += 'Bool_Empty=' + Read(Pg, 799) + '; ';
        Shown += 'Date_0=' + Read(Pg, 323) + '; ';
        Shown += 'Date_Empty=' + Read(Pg, 800) + '; ';
        Shown += 'Big_0=' + Read(Pg, 324) + '; ';
        Shown += 'Big_Empty=' + Read(Pg, 801) + '; ';
        Shown += 'Time_0=' + Read(Pg, 325) + '; ';
        Shown += 'Time_Empty=' + Read(Pg, 802) + '; ';
        Shown += 'DateTime_0=' + Read(Pg, 326) + '; ';
        Shown += 'DateTime_Empty=' + Read(Pg, 803) + '; ';
        Shown += 'Guid_0=' + Read(Pg, 327) + '; ';
        Shown += 'Guid_Empty=' + Read(Pg, 804) + '; ';
        Shown += 'Dur_0=' + Read(Pg, 328) + '; ';
        Shown += 'Dur_Empty=' + Read(Pg, 805) + '; ';
    end;

    local procedure FlowFieldAssertEquals2(var Pg: TestPage "TP Cue Read Card") Shown: Text
    begin
        Shown += 'Text_0=' + Read(Pg, 313) + '; ';
        Shown += 'Text_Empty=' + Read(Pg, 795) + '; ';
        Shown += 'Text_Number=' + Read(Pg, 796) + '; ';
        Shown += 'Code_0=' + Read(Pg, 317) + '; ';
        Shown += 'Code_Empty=' + Read(Pg, 797) + '; ';
        Shown += 'Int_0=' + Read(Pg, 297) + '; ';
        Shown += 'Int_Empty=' + Read(Pg, 300) + '; ';
        Shown += 'Int_Number=' + Read(Pg, 332) + '; ';
        Shown += 'Opt_0=' + Read(Pg, 301) + '; ';
        Shown += 'Opt_Empty=' + Read(Pg, 304) + '; ';
        Shown += 'Opt_Number=' + Read(Pg, 336) + '; ';
        Shown += 'Enum_0=' + Read(Pg, 306) + '; ';
        Shown += 'Enum_Empty=' + Read(Pg, 309) + '; ';
        Shown += 'Dec_0=' + Read(Pg, 311) + '; ';
        Shown += 'Dec_Empty=' + Read(Pg, 798) + '; ';
        Shown += 'Dec_Number=' + Read(Pg, 806) + '; ';
        Shown += 'Bool_0=' + Read(Pg, 321) + '; ';
        Shown += 'Bool_Empty=' + Read(Pg, 799) + '; ';
        Shown += 'Date_0=' + Read(Pg, 323) + '; ';
        Shown += 'Date_Empty=' + Read(Pg, 800) + '; ';
        Shown += 'Big_0=' + Read(Pg, 324) + '; ';
        Shown += 'Big_Empty=' + Read(Pg, 801) + '; ';
        Shown += 'Time_0=' + Read(Pg, 325) + '; ';
        Shown += 'Time_Empty=' + Read(Pg, 802) + '; ';
        Shown += 'DateTime_0=' + Read(Pg, 326) + '; ';
        Shown += 'DateTime_Empty=' + Read(Pg, 803) + '; ';
        Shown += 'Guid_0=' + Read(Pg, 327) + '; ';
        Shown += 'Guid_Empty=' + Read(Pg, 804) + '; ';
        Shown += 'Dur_0=' + Read(Pg, 328) + '; ';
        Shown += 'Dur_Empty=' + Read(Pg, 805) + '; ';
    end;

    local procedure HideValueReads(var Pg: TestPage "TP Cue Read Card") Shown: Text
    begin
        Shown += 'Text_Value=' + Read(Pg, 807) + '; ';
        Shown += 'Text_AsInteger=' + Read(Pg, 341) + '; ';
        Shown += 'Text_AsBoolean=' + Read(Pg, 367) + '; ';
        Shown += 'Code_Value=' + Read(Pg, 808) + '; ';
        Shown += 'Code_AsInteger=' + Read(Pg, 342) + '; ';
        Shown += 'Code_AsBoolean=' + Read(Pg, 368) + '; ';
        Shown += 'Int_Value=' + Read(Pg, 438) + '; ';
        Shown += 'Int_AsInteger=' + Read(Pg, 343) + '; ';
        Shown += 'Int_AsBoolean=' + Read(Pg, 369) + '; ';
        Shown += 'Opt_Value=' + Read(Pg, 442) + '; ';
        Shown += 'Opt_AsInteger=' + Read(Pg, 344) + '; ';
        Shown += 'Opt_AsBoolean=' + Read(Pg, 370) + '; ';
        Shown += 'Enum_Value=' + Read(Pg, 446) + '; ';
        Shown += 'Enum_AsInteger=' + Read(Pg, 345) + '; ';
        Shown += 'Enum_AsBoolean=' + Read(Pg, 371) + '; ';
        Shown += 'Dec_Value=' + Read(Pg, 809) + '; ';
        Shown += 'Dec_AsInteger=' + Read(Pg, 346) + '; ';
        Shown += 'Dec_AsBoolean=' + Read(Pg, 372) + '; ';
        Shown += 'Bool_Value=' + Read(Pg, 810) + '; ';
        Shown += 'Bool_AsInteger=' + Read(Pg, 347) + '; ';
        Shown += 'Bool_AsBoolean=' + Read(Pg, 373) + '; ';
        Shown += 'Date_Value=' + Read(Pg, 811) + '; ';
        Shown += 'Date_AsInteger=' + Read(Pg, 348) + '; ';
        Shown += 'Date_AsBoolean=' + Read(Pg, 374) + '; ';
        Shown += 'Big_Value=' + Read(Pg, 812) + '; ';
        Shown += 'Big_AsInteger=' + Read(Pg, 349) + '; ';
        Shown += 'Big_AsBoolean=' + Read(Pg, 375) + '; ';
        Shown += 'Time_Value=' + Read(Pg, 813) + '; ';
        Shown += 'Time_AsInteger=' + Read(Pg, 350) + '; ';
        Shown += 'Time_AsBoolean=' + Read(Pg, 376) + '; ';
        Shown += 'DateTime_Value=' + Read(Pg, 814) + '; ';
        Shown += 'DateTime_AsInteger=' + Read(Pg, 351) + '; ';
        Shown += 'DateTime_AsBoolean=' + Read(Pg, 377) + '; ';
        Shown += 'Guid_Value=' + Read(Pg, 815) + '; ';
        Shown += 'Guid_AsInteger=' + Read(Pg, 352) + '; ';
        Shown += 'Guid_AsBoolean=' + Read(Pg, 378) + '; ';
        Shown += 'Dur_Value=' + Read(Pg, 816) + '; ';
        Shown += 'Dur_AsInteger=' + Read(Pg, 353) + '; ';
        Shown += 'Dur_AsBoolean=' + Read(Pg, 379) + '; ';
    end;

    local procedure HideValueMoreReads(var Pg: TestPage "TP Cue Read Card") Shown: Text
    begin
        Shown += 'Text_AsDecimal=' + Read(Pg, 354) + '; ';
        Shown += 'Text_AsDate=' + Read(Pg, 380) + '; ';
        Shown += 'Text_AsTime=' + Read(Pg, 393) + '; ';
        Shown += 'Code_AsDecimal=' + Read(Pg, 355) + '; ';
        Shown += 'Code_AsDate=' + Read(Pg, 381) + '; ';
        Shown += 'Code_AsTime=' + Read(Pg, 394) + '; ';
        Shown += 'Int_AsDecimal=' + Read(Pg, 356) + '; ';
        Shown += 'Int_AsDate=' + Read(Pg, 382) + '; ';
        Shown += 'Int_AsTime=' + Read(Pg, 395) + '; ';
        Shown += 'Opt_AsDecimal=' + Read(Pg, 357) + '; ';
        Shown += 'Opt_AsDate=' + Read(Pg, 383) + '; ';
        Shown += 'Opt_AsTime=' + Read(Pg, 396) + '; ';
        Shown += 'Enum_AsDecimal=' + Read(Pg, 358) + '; ';
        Shown += 'Enum_AsDate=' + Read(Pg, 384) + '; ';
        Shown += 'Enum_AsTime=' + Read(Pg, 397) + '; ';
        Shown += 'Dec_AsDecimal=' + Read(Pg, 359) + '; ';
        Shown += 'Dec_AsDate=' + Read(Pg, 385) + '; ';
        Shown += 'Dec_AsTime=' + Read(Pg, 398) + '; ';
        Shown += 'Bool_AsDecimal=' + Read(Pg, 360) + '; ';
        Shown += 'Bool_AsDate=' + Read(Pg, 386) + '; ';
        Shown += 'Bool_AsTime=' + Read(Pg, 399) + '; ';
        Shown += 'Date_AsDecimal=' + Read(Pg, 361) + '; ';
        Shown += 'Date_AsDate=' + Read(Pg, 387) + '; ';
        Shown += 'Date_AsTime=' + Read(Pg, 400) + '; ';
        Shown += 'Big_AsDecimal=' + Read(Pg, 362) + '; ';
        Shown += 'Big_AsDate=' + Read(Pg, 388) + '; ';
        Shown += 'Big_AsTime=' + Read(Pg, 401) + '; ';
        Shown += 'Time_AsDecimal=' + Read(Pg, 363) + '; ';
        Shown += 'Time_AsDate=' + Read(Pg, 389) + '; ';
        Shown += 'Time_AsTime=' + Read(Pg, 402) + '; ';
        Shown += 'DateTime_AsDecimal=' + Read(Pg, 364) + '; ';
        Shown += 'DateTime_AsDate=' + Read(Pg, 390) + '; ';
        Shown += 'DateTime_AsTime=' + Read(Pg, 403) + '; ';
        Shown += 'Guid_AsDecimal=' + Read(Pg, 365) + '; ';
        Shown += 'Guid_AsDate=' + Read(Pg, 391) + '; ';
        Shown += 'Guid_AsTime=' + Read(Pg, 404) + '; ';
        Shown += 'Dur_AsDecimal=' + Read(Pg, 366) + '; ';
        Shown += 'Dur_AsDate=' + Read(Pg, 392) + '; ';
        Shown += 'Dur_AsTime=' + Read(Pg, 405) + '; ';
    end;

    local procedure HideValueAssertEquals(var Pg: TestPage "TP Cue Read Card") Shown: Text
    begin
        Shown += 'Text_0=' + Read(Pg, 422) + '; ';
        Shown += 'Text_Empty=' + Read(Pg, 817) + '; ';
        Shown += 'Text_Number=' + Read(Pg, 818) + '; ';
        Shown += 'Code_0=' + Read(Pg, 426) + '; ';
        Shown += 'Code_Empty=' + Read(Pg, 819) + '; ';
        Shown += 'Int_0=' + Read(Pg, 406) + '; ';
        Shown += 'Int_Empty=' + Read(Pg, 409) + '; ';
        Shown += 'Opt_0=' + Read(Pg, 410) + '; ';
        Shown += 'Opt_Empty=' + Read(Pg, 413) + '; ';
        Shown += 'Enum_0=' + Read(Pg, 415) + '; ';
        Shown += 'Enum_Empty=' + Read(Pg, 418) + '; ';
        Shown += 'Dec_0=' + Read(Pg, 420) + '; ';
        Shown += 'Dec_Empty=' + Read(Pg, 820) + '; ';
        Shown += 'Bool_0=' + Read(Pg, 430) + '; ';
        Shown += 'Bool_Empty=' + Read(Pg, 821) + '; ';
        Shown += 'Date_0=' + Read(Pg, 432) + '; ';
        Shown += 'Date_Empty=' + Read(Pg, 822) + '; ';
        Shown += 'Big_0=' + Read(Pg, 433) + '; ';
        Shown += 'Big_Empty=' + Read(Pg, 823) + '; ';
        Shown += 'Time_0=' + Read(Pg, 434) + '; ';
        Shown += 'Time_Empty=' + Read(Pg, 824) + '; ';
        Shown += 'DateTime_0=' + Read(Pg, 435) + '; ';
        Shown += 'DateTime_Empty=' + Read(Pg, 825) + '; ';
        Shown += 'Guid_0=' + Read(Pg, 436) + '; ';
        Shown += 'Guid_Empty=' + Read(Pg, 826) + '; ';
        Shown += 'Dur_0=' + Read(Pg, 437) + '; ';
        Shown += 'Dur_Empty=' + Read(Pg, 827) + '; ';
    end;

    local procedure HideValueAssertEquals2(var Pg: TestPage "TP Cue Read Card") Shown: Text
    begin
        Shown += 'Text_0=' + Read(Pg, 422) + '; ';
        Shown += 'Text_Empty=' + Read(Pg, 817) + '; ';
        Shown += 'Text_Number=' + Read(Pg, 818) + '; ';
        Shown += 'Code_0=' + Read(Pg, 426) + '; ';
        Shown += 'Code_Empty=' + Read(Pg, 819) + '; ';
        Shown += 'Int_0=' + Read(Pg, 406) + '; ';
        Shown += 'Int_Empty=' + Read(Pg, 409) + '; ';
        Shown += 'Int_Number=' + Read(Pg, 441) + '; ';
        Shown += 'Opt_0=' + Read(Pg, 410) + '; ';
        Shown += 'Opt_Empty=' + Read(Pg, 413) + '; ';
        Shown += 'Opt_Number=' + Read(Pg, 445) + '; ';
        Shown += 'Enum_0=' + Read(Pg, 415) + '; ';
        Shown += 'Enum_Empty=' + Read(Pg, 418) + '; ';
        Shown += 'Dec_0=' + Read(Pg, 420) + '; ';
        Shown += 'Dec_Empty=' + Read(Pg, 820) + '; ';
        Shown += 'Dec_Number=' + Read(Pg, 828) + '; ';
        Shown += 'Bool_0=' + Read(Pg, 430) + '; ';
        Shown += 'Bool_Empty=' + Read(Pg, 821) + '; ';
        Shown += 'Date_0=' + Read(Pg, 432) + '; ';
        Shown += 'Date_Empty=' + Read(Pg, 822) + '; ';
        Shown += 'Big_0=' + Read(Pg, 433) + '; ';
        Shown += 'Big_Empty=' + Read(Pg, 823) + '; ';
        Shown += 'Time_0=' + Read(Pg, 434) + '; ';
        Shown += 'Time_Empty=' + Read(Pg, 824) + '; ';
        Shown += 'DateTime_0=' + Read(Pg, 435) + '; ';
        Shown += 'DateTime_Empty=' + Read(Pg, 825) + '; ';
        Shown += 'Guid_0=' + Read(Pg, 436) + '; ';
        Shown += 'Guid_Empty=' + Read(Pg, 826) + '; ';
        Shown += 'Dur_0=' + Read(Pg, 437) + '; ';
        Shown += 'Dur_Empty=' + Read(Pg, 827) + '; ';
    end;

    local procedure FormatReads(var Pg: TestPage "TP Cue Read Card") Shown: Text
    begin
        Shown += 'Int_Value=' + Read(Pg, 507) + '; ';
        Shown += 'Int_AsInteger=' + Read(Pg, 450) + '; ';
        Shown += 'Int_AsBoolean=' + Read(Pg, 464) + '; ';
        Shown += 'Opt_Value=' + Read(Pg, 519) + '; ';
        Shown += 'Opt_AsInteger=' + Read(Pg, 453) + '; ';
        Shown += 'Opt_AsBoolean=' + Read(Pg, 467) + '; ';
        Shown += 'Dec_Value=' + Read(Pg, 829) + '; ';
        Shown += 'Dec_AsInteger=' + Read(Pg, 454) + '; ';
        Shown += 'Dec_AsBoolean=' + Read(Pg, 468) + '; ';
        Shown += 'Big_Value=' + Read(Pg, 830) + '; ';
        Shown += 'Big_AsInteger=' + Read(Pg, 456) + '; ';
        Shown += 'Big_AsBoolean=' + Read(Pg, 470) + '; ';
    end;

    local procedure FormatMoreReads(var Pg: TestPage "TP Cue Read Card") Shown: Text
    begin
        Shown += 'Int_AsDecimal=' + Read(Pg, 457) + '; ';
        Shown += 'Int_AsDate=' + Read(Pg, 471) + '; ';
        Shown += 'Int_AsTime=' + Read(Pg, 478) + '; ';
        Shown += 'Opt_AsDecimal=' + Read(Pg, 460) + '; ';
        Shown += 'Opt_AsDate=' + Read(Pg, 474) + '; ';
        Shown += 'Opt_AsTime=' + Read(Pg, 481) + '; ';
        Shown += 'Dec_AsDecimal=' + Read(Pg, 461) + '; ';
        Shown += 'Dec_AsDate=' + Read(Pg, 475) + '; ';
        Shown += 'Dec_AsTime=' + Read(Pg, 482) + '; ';
        Shown += 'Big_AsDecimal=' + Read(Pg, 463) + '; ';
        Shown += 'Big_AsDate=' + Read(Pg, 477) + '; ';
        Shown += 'Big_AsTime=' + Read(Pg, 484) + '; ';
    end;

    local procedure FormatAssertEquals(var Pg: TestPage "TP Cue Read Card") Shown: Text
    begin
        Shown += 'Int_0=' + Read(Pg, 485) + '; ';
        Shown += 'Int_Empty=' + Read(Pg, 488) + '; ';
        Shown += 'Opt_0=' + Read(Pg, 497) + '; ';
        Shown += 'Opt_Empty=' + Read(Pg, 500) + '; ';
        Shown += 'Dec_0=' + Read(Pg, 502) + '; ';
        Shown += 'Dec_Empty=' + Read(Pg, 831) + '; ';
        Shown += 'Big_0=' + Read(Pg, 506) + '; ';
        Shown += 'Big_Empty=' + Read(Pg, 832) + '; ';
    end;

    local procedure FormatAssertEquals2(var Pg: TestPage "TP Cue Read Card") Shown: Text
    begin
        Shown += 'Int_0=' + Read(Pg, 485) + '; ';
        Shown += 'Int_Empty=' + Read(Pg, 488) + '; ';
        Shown += 'Int_Number=' + Read(Pg, 510) + '; ';
        Shown += 'Opt_0=' + Read(Pg, 497) + '; ';
        Shown += 'Opt_Empty=' + Read(Pg, 500) + '; ';
        Shown += 'Opt_Number=' + Read(Pg, 522) + '; ';
        Shown += 'Dec_0=' + Read(Pg, 502) + '; ';
        Shown += 'Dec_Empty=' + Read(Pg, 831) + '; ';
        Shown += 'Dec_Number=' + Read(Pg, 833) + '; ';
        Shown += 'Big_0=' + Read(Pg, 506) + '; ';
        Shown += 'Big_Empty=' + Read(Pg, 832) + '; ';
    end;

    local procedure FormatMoreReads2(var Pg: TestPage "TP Cue Read Card") Shown: Text
    begin
        Shown += 'IntAuto_Value=' + Read(Pg, 511) + '; ';
        Shown += 'IntAuto_AsInteger=' + Read(Pg, 451) + '; ';
        Shown += 'IntAuto_AsBoolean=' + Read(Pg, 465) + '; ';
        Shown += 'IntFld_Value=' + Read(Pg, 515) + '; ';
        Shown += 'IntFld_AsInteger=' + Read(Pg, 452) + '; ';
        Shown += 'IntFld_AsBoolean=' + Read(Pg, 466) + '; ';
        Shown += 'DecPlaces_Value=' + Read(Pg, 834) + '; ';
        Shown += 'DecPlaces_AsInteger=' + Read(Pg, 455) + '; ';
        Shown += 'DecPlaces_AsBoolean=' + Read(Pg, 469) + '; ';
    end;

    local procedure FormatMoreMoreReads(var Pg: TestPage "TP Cue Read Card") Shown: Text
    begin
        Shown += 'IntAuto_AsDecimal=' + Read(Pg, 458) + '; ';
        Shown += 'IntAuto_AsDate=' + Read(Pg, 472) + '; ';
        Shown += 'IntAuto_AsTime=' + Read(Pg, 479) + '; ';
        Shown += 'IntFld_AsDecimal=' + Read(Pg, 459) + '; ';
        Shown += 'IntFld_AsDate=' + Read(Pg, 473) + '; ';
        Shown += 'IntFld_AsTime=' + Read(Pg, 480) + '; ';
        Shown += 'DecPlaces_AsDecimal=' + Read(Pg, 462) + '; ';
        Shown += 'DecPlaces_AsDate=' + Read(Pg, 476) + '; ';
        Shown += 'DecPlaces_AsTime=' + Read(Pg, 483) + '; ';
    end;

    local procedure FormatMoreAssertEquals(var Pg: TestPage "TP Cue Read Card") Shown: Text
    begin
        Shown += 'IntAuto_0=' + Read(Pg, 489) + '; ';
        Shown += 'IntAuto_Empty=' + Read(Pg, 492) + '; ';
        Shown += 'IntFld_0=' + Read(Pg, 493) + '; ';
        Shown += 'IntFld_Empty=' + Read(Pg, 496) + '; ';
        Shown += 'DecPlaces_0=' + Read(Pg, 504) + '; ';
        Shown += 'DecPlaces_Empty=' + Read(Pg, 835) + '; ';
    end;

    local procedure FormatMoreAssertEquals2(var Pg: TestPage "TP Cue Read Card") Shown: Text
    begin
        Shown += 'IntAuto_0=' + Read(Pg, 489) + '; ';
        Shown += 'IntAuto_Empty=' + Read(Pg, 492) + '; ';
        Shown += 'IntAuto_Number=' + Read(Pg, 514) + '; ';
        Shown += 'IntFld_0=' + Read(Pg, 493) + '; ';
        Shown += 'IntFld_Empty=' + Read(Pg, 496) + '; ';
        Shown += 'IntFld_Number=' + Read(Pg, 518) + '; ';
        Shown += 'DecPlaces_0=' + Read(Pg, 504) + '; ';
        Shown += 'DecPlaces_Empty=' + Read(Pg, 835) + '; ';
        Shown += 'DecPlaces_Number=' + Read(Pg, 836) + '; ';
    end;

    local procedure ExtFieldReads(var Pg: TestPage "TP Cue Read Card") Shown: Text
    begin
        Shown += 'Text_Value=' + Read(Pg, 837) + '; ';
        Shown += 'Text_AsInteger=' + Read(Pg, 523) + '; ';
        Shown += 'Text_AsBoolean=' + Read(Pg, 549) + '; ';
        Shown += 'Code_Value=' + Read(Pg, 838) + '; ';
        Shown += 'Code_AsInteger=' + Read(Pg, 524) + '; ';
        Shown += 'Code_AsBoolean=' + Read(Pg, 550) + '; ';
        Shown += 'Int_Value=' + Read(Pg, 620) + '; ';
        Shown += 'Int_AsInteger=' + Read(Pg, 525) + '; ';
        Shown += 'Int_AsBoolean=' + Read(Pg, 551) + '; ';
        Shown += 'Opt_Value=' + Read(Pg, 624) + '; ';
        Shown += 'Opt_AsInteger=' + Read(Pg, 526) + '; ';
        Shown += 'Opt_AsBoolean=' + Read(Pg, 552) + '; ';
        Shown += 'Enum_Value=' + Read(Pg, 628) + '; ';
        Shown += 'Enum_AsInteger=' + Read(Pg, 527) + '; ';
        Shown += 'Enum_AsBoolean=' + Read(Pg, 553) + '; ';
        Shown += 'Dec_Value=' + Read(Pg, 839) + '; ';
        Shown += 'Dec_AsInteger=' + Read(Pg, 528) + '; ';
        Shown += 'Dec_AsBoolean=' + Read(Pg, 554) + '; ';
        Shown += 'Bool_Value=' + Read(Pg, 840) + '; ';
        Shown += 'Bool_AsInteger=' + Read(Pg, 529) + '; ';
        Shown += 'Bool_AsBoolean=' + Read(Pg, 555) + '; ';
        Shown += 'Date_Value=' + Read(Pg, 841) + '; ';
        Shown += 'Date_AsInteger=' + Read(Pg, 530) + '; ';
        Shown += 'Date_AsBoolean=' + Read(Pg, 556) + '; ';
        Shown += 'Big_Value=' + Read(Pg, 842) + '; ';
        Shown += 'Big_AsInteger=' + Read(Pg, 531) + '; ';
        Shown += 'Big_AsBoolean=' + Read(Pg, 557) + '; ';
        Shown += 'Time_Value=' + Read(Pg, 843) + '; ';
        Shown += 'Time_AsInteger=' + Read(Pg, 532) + '; ';
        Shown += 'Time_AsBoolean=' + Read(Pg, 558) + '; ';
        Shown += 'DateTime_Value=' + Read(Pg, 844) + '; ';
        Shown += 'DateTime_AsInteger=' + Read(Pg, 533) + '; ';
        Shown += 'DateTime_AsBoolean=' + Read(Pg, 559) + '; ';
        Shown += 'Guid_Value=' + Read(Pg, 845) + '; ';
        Shown += 'Guid_AsInteger=' + Read(Pg, 534) + '; ';
        Shown += 'Guid_AsBoolean=' + Read(Pg, 560) + '; ';
        Shown += 'Dur_Value=' + Read(Pg, 846) + '; ';
        Shown += 'Dur_AsInteger=' + Read(Pg, 535) + '; ';
        Shown += 'Dur_AsBoolean=' + Read(Pg, 561) + '; ';
    end;

    local procedure ExtFieldMoreReads(var Pg: TestPage "TP Cue Read Card") Shown: Text
    begin
        Shown += 'Text_AsDecimal=' + Read(Pg, 536) + '; ';
        Shown += 'Text_AsDate=' + Read(Pg, 562) + '; ';
        Shown += 'Text_AsTime=' + Read(Pg, 575) + '; ';
        Shown += 'Code_AsDecimal=' + Read(Pg, 537) + '; ';
        Shown += 'Code_AsDate=' + Read(Pg, 563) + '; ';
        Shown += 'Code_AsTime=' + Read(Pg, 576) + '; ';
        Shown += 'Int_AsDecimal=' + Read(Pg, 538) + '; ';
        Shown += 'Int_AsDate=' + Read(Pg, 564) + '; ';
        Shown += 'Int_AsTime=' + Read(Pg, 577) + '; ';
        Shown += 'Opt_AsDecimal=' + Read(Pg, 539) + '; ';
        Shown += 'Opt_AsDate=' + Read(Pg, 565) + '; ';
        Shown += 'Opt_AsTime=' + Read(Pg, 578) + '; ';
        Shown += 'Enum_AsDecimal=' + Read(Pg, 540) + '; ';
        Shown += 'Enum_AsDate=' + Read(Pg, 566) + '; ';
        Shown += 'Enum_AsTime=' + Read(Pg, 579) + '; ';
        Shown += 'Dec_AsDecimal=' + Read(Pg, 541) + '; ';
        Shown += 'Dec_AsDate=' + Read(Pg, 567) + '; ';
        Shown += 'Dec_AsTime=' + Read(Pg, 580) + '; ';
        Shown += 'Bool_AsDecimal=' + Read(Pg, 542) + '; ';
        Shown += 'Bool_AsDate=' + Read(Pg, 568) + '; ';
        Shown += 'Bool_AsTime=' + Read(Pg, 581) + '; ';
        Shown += 'Date_AsDecimal=' + Read(Pg, 543) + '; ';
        Shown += 'Date_AsDate=' + Read(Pg, 569) + '; ';
        Shown += 'Date_AsTime=' + Read(Pg, 582) + '; ';
        Shown += 'Big_AsDecimal=' + Read(Pg, 544) + '; ';
        Shown += 'Big_AsDate=' + Read(Pg, 570) + '; ';
        Shown += 'Big_AsTime=' + Read(Pg, 583) + '; ';
        Shown += 'Time_AsDecimal=' + Read(Pg, 545) + '; ';
        Shown += 'Time_AsDate=' + Read(Pg, 571) + '; ';
        Shown += 'Time_AsTime=' + Read(Pg, 584) + '; ';
        Shown += 'DateTime_AsDecimal=' + Read(Pg, 546) + '; ';
        Shown += 'DateTime_AsDate=' + Read(Pg, 572) + '; ';
        Shown += 'DateTime_AsTime=' + Read(Pg, 585) + '; ';
        Shown += 'Guid_AsDecimal=' + Read(Pg, 547) + '; ';
        Shown += 'Guid_AsDate=' + Read(Pg, 573) + '; ';
        Shown += 'Guid_AsTime=' + Read(Pg, 586) + '; ';
        Shown += 'Dur_AsDecimal=' + Read(Pg, 548) + '; ';
        Shown += 'Dur_AsDate=' + Read(Pg, 574) + '; ';
        Shown += 'Dur_AsTime=' + Read(Pg, 587) + '; ';
    end;

    local procedure ExtFieldAssertEquals(var Pg: TestPage "TP Cue Read Card") Shown: Text
    begin
        Shown += 'Text_0=' + Read(Pg, 604) + '; ';
        Shown += 'Text_Empty=' + Read(Pg, 847) + '; ';
        Shown += 'Text_Number=' + Read(Pg, 848) + '; ';
        Shown += 'Code_0=' + Read(Pg, 608) + '; ';
        Shown += 'Code_Empty=' + Read(Pg, 849) + '; ';
        Shown += 'Int_0=' + Read(Pg, 588) + '; ';
        Shown += 'Int_Empty=' + Read(Pg, 591) + '; ';
        Shown += 'Opt_0=' + Read(Pg, 592) + '; ';
        Shown += 'Opt_Empty=' + Read(Pg, 595) + '; ';
        Shown += 'Enum_0=' + Read(Pg, 597) + '; ';
        Shown += 'Enum_Empty=' + Read(Pg, 600) + '; ';
        Shown += 'Dec_0=' + Read(Pg, 602) + '; ';
        Shown += 'Dec_Empty=' + Read(Pg, 850) + '; ';
        Shown += 'Bool_0=' + Read(Pg, 612) + '; ';
        Shown += 'Bool_Empty=' + Read(Pg, 851) + '; ';
        Shown += 'Date_0=' + Read(Pg, 614) + '; ';
        Shown += 'Date_Empty=' + Read(Pg, 852) + '; ';
        Shown += 'Big_0=' + Read(Pg, 615) + '; ';
        Shown += 'Big_Empty=' + Read(Pg, 853) + '; ';
        Shown += 'Time_0=' + Read(Pg, 616) + '; ';
        Shown += 'Time_Empty=' + Read(Pg, 854) + '; ';
        Shown += 'DateTime_0=' + Read(Pg, 617) + '; ';
        Shown += 'DateTime_Empty=' + Read(Pg, 855) + '; ';
        Shown += 'Guid_0=' + Read(Pg, 618) + '; ';
        Shown += 'Guid_Empty=' + Read(Pg, 856) + '; ';
        Shown += 'Dur_0=' + Read(Pg, 619) + '; ';
        Shown += 'Dur_Empty=' + Read(Pg, 857) + '; ';
    end;

    local procedure ExtFieldAssertEquals2(var Pg: TestPage "TP Cue Read Card") Shown: Text
    begin
        Shown += 'Text_0=' + Read(Pg, 604) + '; ';
        Shown += 'Text_Empty=' + Read(Pg, 847) + '; ';
        Shown += 'Text_Number=' + Read(Pg, 848) + '; ';
        Shown += 'Code_0=' + Read(Pg, 608) + '; ';
        Shown += 'Code_Empty=' + Read(Pg, 849) + '; ';
        Shown += 'Int_0=' + Read(Pg, 588) + '; ';
        Shown += 'Int_Empty=' + Read(Pg, 591) + '; ';
        Shown += 'Int_Number=' + Read(Pg, 623) + '; ';
        Shown += 'Opt_0=' + Read(Pg, 592) + '; ';
        Shown += 'Opt_Empty=' + Read(Pg, 595) + '; ';
        Shown += 'Opt_Number=' + Read(Pg, 627) + '; ';
        Shown += 'Enum_0=' + Read(Pg, 597) + '; ';
        Shown += 'Enum_Empty=' + Read(Pg, 600) + '; ';
        Shown += 'Dec_0=' + Read(Pg, 602) + '; ';
        Shown += 'Dec_Empty=' + Read(Pg, 850) + '; ';
        Shown += 'Dec_Number=' + Read(Pg, 858) + '; ';
        Shown += 'Bool_0=' + Read(Pg, 612) + '; ';
        Shown += 'Bool_Empty=' + Read(Pg, 851) + '; ';
        Shown += 'Date_0=' + Read(Pg, 614) + '; ';
        Shown += 'Date_Empty=' + Read(Pg, 852) + '; ';
        Shown += 'Big_0=' + Read(Pg, 615) + '; ';
        Shown += 'Big_Empty=' + Read(Pg, 853) + '; ';
        Shown += 'Time_0=' + Read(Pg, 616) + '; ';
        Shown += 'Time_Empty=' + Read(Pg, 854) + '; ';
        Shown += 'DateTime_0=' + Read(Pg, 617) + '; ';
        Shown += 'DateTime_Empty=' + Read(Pg, 855) + '; ';
        Shown += 'Guid_0=' + Read(Pg, 618) + '; ';
        Shown += 'Guid_Empty=' + Read(Pg, 856) + '; ';
        Shown += 'Dur_0=' + Read(Pg, 619) + '; ';
        Shown += 'Dur_Empty=' + Read(Pg, 857) + '; ';
    end;

    local procedure ExtVariableReads(var Pg: TestPage "TP Cue Read Card") Shown: Text
    begin
        Shown += 'Text_Value=' + Read(Pg, 859) + '; ';
        Shown += 'Text_AsInteger=' + Read(Pg, 632) + '; ';
        Shown += 'Text_AsBoolean=' + Read(Pg, 658) + '; ';
        Shown += 'Code_Value=' + Read(Pg, 860) + '; ';
        Shown += 'Code_AsInteger=' + Read(Pg, 633) + '; ';
        Shown += 'Code_AsBoolean=' + Read(Pg, 659) + '; ';
        Shown += 'Int_Value=' + Read(Pg, 729) + '; ';
        Shown += 'Int_AsInteger=' + Read(Pg, 634) + '; ';
        Shown += 'Int_AsBoolean=' + Read(Pg, 660) + '; ';
        Shown += 'Opt_Value=' + Read(Pg, 733) + '; ';
        Shown += 'Opt_AsInteger=' + Read(Pg, 635) + '; ';
        Shown += 'Opt_AsBoolean=' + Read(Pg, 661) + '; ';
        Shown += 'Enum_Value=' + Read(Pg, 737) + '; ';
        Shown += 'Enum_AsInteger=' + Read(Pg, 636) + '; ';
        Shown += 'Enum_AsBoolean=' + Read(Pg, 662) + '; ';
        Shown += 'Dec_Value=' + Read(Pg, 861) + '; ';
        Shown += 'Dec_AsInteger=' + Read(Pg, 637) + '; ';
        Shown += 'Dec_AsBoolean=' + Read(Pg, 663) + '; ';
        Shown += 'Bool_Value=' + Read(Pg, 862) + '; ';
        Shown += 'Bool_AsInteger=' + Read(Pg, 638) + '; ';
        Shown += 'Bool_AsBoolean=' + Read(Pg, 664) + '; ';
        Shown += 'Date_Value=' + Read(Pg, 863) + '; ';
        Shown += 'Date_AsInteger=' + Read(Pg, 639) + '; ';
        Shown += 'Date_AsBoolean=' + Read(Pg, 665) + '; ';
        Shown += 'Big_Value=' + Read(Pg, 864) + '; ';
        Shown += 'Big_AsInteger=' + Read(Pg, 640) + '; ';
        Shown += 'Big_AsBoolean=' + Read(Pg, 666) + '; ';
        Shown += 'Time_Value=' + Read(Pg, 865) + '; ';
        Shown += 'Time_AsInteger=' + Read(Pg, 641) + '; ';
        Shown += 'Time_AsBoolean=' + Read(Pg, 667) + '; ';
        Shown += 'DateTime_Value=' + Read(Pg, 866) + '; ';
        Shown += 'DateTime_AsInteger=' + Read(Pg, 642) + '; ';
        Shown += 'DateTime_AsBoolean=' + Read(Pg, 668) + '; ';
        Shown += 'Guid_Value=' + Read(Pg, 867) + '; ';
        Shown += 'Guid_AsInteger=' + Read(Pg, 643) + '; ';
        Shown += 'Guid_AsBoolean=' + Read(Pg, 669) + '; ';
        Shown += 'Dur_Value=' + Read(Pg, 868) + '; ';
        Shown += 'Dur_AsInteger=' + Read(Pg, 644) + '; ';
        Shown += 'Dur_AsBoolean=' + Read(Pg, 670) + '; ';
    end;

    local procedure ExtVariableMoreReads(var Pg: TestPage "TP Cue Read Card") Shown: Text
    begin
        Shown += 'Text_AsDecimal=' + Read(Pg, 645) + '; ';
        Shown += 'Text_AsDate=' + Read(Pg, 671) + '; ';
        Shown += 'Text_AsTime=' + Read(Pg, 684) + '; ';
        Shown += 'Code_AsDecimal=' + Read(Pg, 646) + '; ';
        Shown += 'Code_AsDate=' + Read(Pg, 672) + '; ';
        Shown += 'Code_AsTime=' + Read(Pg, 685) + '; ';
        Shown += 'Int_AsDecimal=' + Read(Pg, 647) + '; ';
        Shown += 'Int_AsDate=' + Read(Pg, 673) + '; ';
        Shown += 'Int_AsTime=' + Read(Pg, 686) + '; ';
        Shown += 'Opt_AsDecimal=' + Read(Pg, 648) + '; ';
        Shown += 'Opt_AsDate=' + Read(Pg, 674) + '; ';
        Shown += 'Opt_AsTime=' + Read(Pg, 687) + '; ';
        Shown += 'Enum_AsDecimal=' + Read(Pg, 649) + '; ';
        Shown += 'Enum_AsDate=' + Read(Pg, 675) + '; ';
        Shown += 'Enum_AsTime=' + Read(Pg, 688) + '; ';
        Shown += 'Dec_AsDecimal=' + Read(Pg, 650) + '; ';
        Shown += 'Dec_AsDate=' + Read(Pg, 676) + '; ';
        Shown += 'Dec_AsTime=' + Read(Pg, 689) + '; ';
        Shown += 'Bool_AsDecimal=' + Read(Pg, 651) + '; ';
        Shown += 'Bool_AsDate=' + Read(Pg, 677) + '; ';
        Shown += 'Bool_AsTime=' + Read(Pg, 690) + '; ';
        Shown += 'Date_AsDecimal=' + Read(Pg, 652) + '; ';
        Shown += 'Date_AsDate=' + Read(Pg, 678) + '; ';
        Shown += 'Date_AsTime=' + Read(Pg, 691) + '; ';
        Shown += 'Big_AsDecimal=' + Read(Pg, 653) + '; ';
        Shown += 'Big_AsDate=' + Read(Pg, 679) + '; ';
        Shown += 'Big_AsTime=' + Read(Pg, 692) + '; ';
        Shown += 'Time_AsDecimal=' + Read(Pg, 654) + '; ';
        Shown += 'Time_AsDate=' + Read(Pg, 680) + '; ';
        Shown += 'Time_AsTime=' + Read(Pg, 693) + '; ';
        Shown += 'DateTime_AsDecimal=' + Read(Pg, 655) + '; ';
        Shown += 'DateTime_AsDate=' + Read(Pg, 681) + '; ';
        Shown += 'DateTime_AsTime=' + Read(Pg, 694) + '; ';
        Shown += 'Guid_AsDecimal=' + Read(Pg, 656) + '; ';
        Shown += 'Guid_AsDate=' + Read(Pg, 682) + '; ';
        Shown += 'Guid_AsTime=' + Read(Pg, 695) + '; ';
        Shown += 'Dur_AsDecimal=' + Read(Pg, 657) + '; ';
        Shown += 'Dur_AsDate=' + Read(Pg, 683) + '; ';
        Shown += 'Dur_AsTime=' + Read(Pg, 696) + '; ';
    end;

    local procedure ExtVariableAssertEquals(var Pg: TestPage "TP Cue Read Card") Shown: Text
    begin
        Shown += 'Text_0=' + Read(Pg, 713) + '; ';
        Shown += 'Text_Empty=' + Read(Pg, 869) + '; ';
        Shown += 'Text_Number=' + Read(Pg, 870) + '; ';
        Shown += 'Code_0=' + Read(Pg, 717) + '; ';
        Shown += 'Code_Empty=' + Read(Pg, 871) + '; ';
        Shown += 'Int_0=' + Read(Pg, 697) + '; ';
        Shown += 'Int_Empty=' + Read(Pg, 700) + '; ';
        Shown += 'Opt_0=' + Read(Pg, 701) + '; ';
        Shown += 'Opt_Empty=' + Read(Pg, 704) + '; ';
        Shown += 'Enum_0=' + Read(Pg, 706) + '; ';
        Shown += 'Enum_Empty=' + Read(Pg, 709) + '; ';
        Shown += 'Dec_0=' + Read(Pg, 711) + '; ';
        Shown += 'Dec_Empty=' + Read(Pg, 872) + '; ';
        Shown += 'Bool_0=' + Read(Pg, 721) + '; ';
        Shown += 'Bool_Empty=' + Read(Pg, 873) + '; ';
        Shown += 'Date_0=' + Read(Pg, 723) + '; ';
        Shown += 'Date_Empty=' + Read(Pg, 874) + '; ';
        Shown += 'Big_0=' + Read(Pg, 724) + '; ';
        Shown += 'Big_Empty=' + Read(Pg, 875) + '; ';
        Shown += 'Time_0=' + Read(Pg, 725) + '; ';
        Shown += 'Time_Empty=' + Read(Pg, 876) + '; ';
        Shown += 'DateTime_0=' + Read(Pg, 726) + '; ';
        Shown += 'DateTime_Empty=' + Read(Pg, 877) + '; ';
        Shown += 'Guid_0=' + Read(Pg, 727) + '; ';
        Shown += 'Guid_Empty=' + Read(Pg, 878) + '; ';
        Shown += 'Dur_0=' + Read(Pg, 728) + '; ';
        Shown += 'Dur_Empty=' + Read(Pg, 879) + '; ';
    end;

    local procedure ExtVariableAssertEquals2(var Pg: TestPage "TP Cue Read Card") Shown: Text
    begin
        Shown += 'Text_0=' + Read(Pg, 713) + '; ';
        Shown += 'Text_Empty=' + Read(Pg, 869) + '; ';
        Shown += 'Text_Number=' + Read(Pg, 870) + '; ';
        Shown += 'Code_0=' + Read(Pg, 717) + '; ';
        Shown += 'Code_Empty=' + Read(Pg, 871) + '; ';
        Shown += 'Int_0=' + Read(Pg, 697) + '; ';
        Shown += 'Int_Empty=' + Read(Pg, 700) + '; ';
        Shown += 'Int_Number=' + Read(Pg, 732) + '; ';
        Shown += 'Opt_0=' + Read(Pg, 701) + '; ';
        Shown += 'Opt_Empty=' + Read(Pg, 704) + '; ';
        Shown += 'Opt_Number=' + Read(Pg, 736) + '; ';
        Shown += 'Enum_0=' + Read(Pg, 706) + '; ';
        Shown += 'Enum_Empty=' + Read(Pg, 709) + '; ';
        Shown += 'Dec_0=' + Read(Pg, 711) + '; ';
        Shown += 'Dec_Empty=' + Read(Pg, 872) + '; ';
        Shown += 'Dec_Number=' + Read(Pg, 880) + '; ';
        Shown += 'Bool_0=' + Read(Pg, 721) + '; ';
        Shown += 'Bool_Empty=' + Read(Pg, 873) + '; ';
        Shown += 'Date_0=' + Read(Pg, 723) + '; ';
        Shown += 'Date_Empty=' + Read(Pg, 874) + '; ';
        Shown += 'Big_0=' + Read(Pg, 724) + '; ';
        Shown += 'Big_Empty=' + Read(Pg, 875) + '; ';
        Shown += 'Time_0=' + Read(Pg, 725) + '; ';
        Shown += 'Time_Empty=' + Read(Pg, 876) + '; ';
        Shown += 'DateTime_0=' + Read(Pg, 726) + '; ';
        Shown += 'DateTime_Empty=' + Read(Pg, 877) + '; ';
        Shown += 'Guid_0=' + Read(Pg, 727) + '; ';
        Shown += 'Guid_Empty=' + Read(Pg, 878) + '; ';
        Shown += 'Dur_0=' + Read(Pg, 728) + '; ';
        Shown += 'Dur_Empty=' + Read(Pg, 879) + '; ';
    end;

    local procedure OpenVariableReads(var Pg: TestPage "TP Cue Read Card") Shown: Text
    begin
        Shown += 'Text_Value=' + Read(Pg, 881) + '; ';
        Shown += 'Text_AsInteger=' + Read(Pg, 882) + '; ';
        Shown += 'Text_AsBoolean=' + Read(Pg, 883) + '; ';
        Shown += 'Code_Value=' + Read(Pg, 884) + '; ';
        Shown += 'Code_AsInteger=' + Read(Pg, 885) + '; ';
        Shown += 'Code_AsBoolean=' + Read(Pg, 886) + '; ';
        Shown += 'Int_Value=' + Read(Pg, 887) + '; ';
        Shown += 'Int_AsInteger=' + Read(Pg, 888) + '; ';
        Shown += 'Int_AsBoolean=' + Read(Pg, 889) + '; ';
        Shown += 'Opt_Value=' + Read(Pg, 890) + '; ';
        Shown += 'Opt_AsInteger=' + Read(Pg, 891) + '; ';
        Shown += 'Opt_AsBoolean=' + Read(Pg, 892) + '; ';
        Shown += 'Enum_Value=' + Read(Pg, 893) + '; ';
        Shown += 'Enum_AsInteger=' + Read(Pg, 894) + '; ';
        Shown += 'Enum_AsBoolean=' + Read(Pg, 895) + '; ';
        Shown += 'Dec_Value=' + Read(Pg, 896) + '; ';
        Shown += 'Dec_AsInteger=' + Read(Pg, 897) + '; ';
        Shown += 'Dec_AsBoolean=' + Read(Pg, 898) + '; ';
        Shown += 'Bool_Value=' + Read(Pg, 899) + '; ';
        Shown += 'Bool_AsInteger=' + Read(Pg, 900) + '; ';
        Shown += 'Bool_AsBoolean=' + Read(Pg, 901) + '; ';
        Shown += 'Date_Value=' + Read(Pg, 902) + '; ';
        Shown += 'Date_AsInteger=' + Read(Pg, 903) + '; ';
        Shown += 'Date_AsBoolean=' + Read(Pg, 904) + '; ';
        Shown += 'Big_Value=' + Read(Pg, 905) + '; ';
        Shown += 'Big_AsInteger=' + Read(Pg, 906) + '; ';
        Shown += 'Big_AsBoolean=' + Read(Pg, 907) + '; ';
        Shown += 'Time_Value=' + Read(Pg, 908) + '; ';
        Shown += 'Time_AsInteger=' + Read(Pg, 909) + '; ';
        Shown += 'Time_AsBoolean=' + Read(Pg, 910) + '; ';
        Shown += 'DateTime_Value=' + Read(Pg, 911) + '; ';
        Shown += 'DateTime_AsInteger=' + Read(Pg, 912) + '; ';
        Shown += 'DateTime_AsBoolean=' + Read(Pg, 913) + '; ';
        Shown += 'Guid_Value=' + Read(Pg, 914) + '; ';
        Shown += 'Guid_AsInteger=' + Read(Pg, 915) + '; ';
        Shown += 'Guid_AsBoolean=' + Read(Pg, 916) + '; ';
        Shown += 'Dur_Value=' + Read(Pg, 917) + '; ';
        Shown += 'Dur_AsInteger=' + Read(Pg, 918) + '; ';
        Shown += 'Dur_AsBoolean=' + Read(Pg, 919) + '; ';
    end;

    local procedure OpenVariableMoreReads(var Pg: TestPage "TP Cue Read Card") Shown: Text
    begin
        Shown += 'Text_AsDecimal=' + Read(Pg, 920) + '; ';
        Shown += 'Text_AsDate=' + Read(Pg, 921) + '; ';
        Shown += 'Text_AsTime=' + Read(Pg, 922) + '; ';
        Shown += 'Code_AsDecimal=' + Read(Pg, 923) + '; ';
        Shown += 'Code_AsDate=' + Read(Pg, 924) + '; ';
        Shown += 'Code_AsTime=' + Read(Pg, 925) + '; ';
        Shown += 'Int_AsDecimal=' + Read(Pg, 926) + '; ';
        Shown += 'Int_AsDate=' + Read(Pg, 927) + '; ';
        Shown += 'Int_AsTime=' + Read(Pg, 928) + '; ';
        Shown += 'Opt_AsDecimal=' + Read(Pg, 929) + '; ';
        Shown += 'Opt_AsDate=' + Read(Pg, 930) + '; ';
        Shown += 'Opt_AsTime=' + Read(Pg, 931) + '; ';
        Shown += 'Enum_AsDecimal=' + Read(Pg, 932) + '; ';
        Shown += 'Enum_AsDate=' + Read(Pg, 933) + '; ';
        Shown += 'Enum_AsTime=' + Read(Pg, 934) + '; ';
        Shown += 'Dec_AsDecimal=' + Read(Pg, 935) + '; ';
        Shown += 'Dec_AsDate=' + Read(Pg, 936) + '; ';
        Shown += 'Dec_AsTime=' + Read(Pg, 937) + '; ';
        Shown += 'Bool_AsDecimal=' + Read(Pg, 938) + '; ';
        Shown += 'Bool_AsDate=' + Read(Pg, 939) + '; ';
        Shown += 'Bool_AsTime=' + Read(Pg, 940) + '; ';
        Shown += 'Date_AsDecimal=' + Read(Pg, 941) + '; ';
        Shown += 'Date_AsDate=' + Read(Pg, 942) + '; ';
        Shown += 'Date_AsTime=' + Read(Pg, 943) + '; ';
        Shown += 'Big_AsDecimal=' + Read(Pg, 944) + '; ';
        Shown += 'Big_AsDate=' + Read(Pg, 945) + '; ';
        Shown += 'Big_AsTime=' + Read(Pg, 946) + '; ';
        Shown += 'Time_AsDecimal=' + Read(Pg, 947) + '; ';
        Shown += 'Time_AsDate=' + Read(Pg, 948) + '; ';
        Shown += 'Time_AsTime=' + Read(Pg, 949) + '; ';
        Shown += 'DateTime_AsDecimal=' + Read(Pg, 950) + '; ';
        Shown += 'DateTime_AsDate=' + Read(Pg, 951) + '; ';
        Shown += 'DateTime_AsTime=' + Read(Pg, 952) + '; ';
        Shown += 'Guid_AsDecimal=' + Read(Pg, 953) + '; ';
        Shown += 'Guid_AsDate=' + Read(Pg, 954) + '; ';
        Shown += 'Guid_AsTime=' + Read(Pg, 955) + '; ';
        Shown += 'Dur_AsDecimal=' + Read(Pg, 956) + '; ';
        Shown += 'Dur_AsDate=' + Read(Pg, 957) + '; ';
        Shown += 'Dur_AsTime=' + Read(Pg, 958) + '; ';
    end;

    local procedure OpenVariableAssertEquals(var Pg: TestPage "TP Cue Read Card") Shown: Text
    begin
        Shown += 'Text_0=' + Read(Pg, 959) + '; ';
        Shown += 'Text_Empty=' + Read(Pg, 960) + '; ';
        Shown += 'Text_Number=' + Read(Pg, 961) + '; ';
        Shown += 'Code_0=' + Read(Pg, 962) + '; ';
        Shown += 'Code_Empty=' + Read(Pg, 963) + '; ';
        Shown += 'Int_0=' + Read(Pg, 964) + '; ';
        Shown += 'Int_Empty=' + Read(Pg, 965) + '; ';
        Shown += 'Opt_0=' + Read(Pg, 966) + '; ';
        Shown += 'Opt_Empty=' + Read(Pg, 967) + '; ';
        Shown += 'Enum_0=' + Read(Pg, 968) + '; ';
        Shown += 'Enum_Empty=' + Read(Pg, 969) + '; ';
        Shown += 'Dec_0=' + Read(Pg, 970) + '; ';
        Shown += 'Dec_Empty=' + Read(Pg, 971) + '; ';
        Shown += 'Bool_0=' + Read(Pg, 972) + '; ';
        Shown += 'Bool_Empty=' + Read(Pg, 973) + '; ';
        Shown += 'Date_0=' + Read(Pg, 974) + '; ';
        Shown += 'Date_Empty=' + Read(Pg, 975) + '; ';
        Shown += 'Big_0=' + Read(Pg, 976) + '; ';
        Shown += 'Big_Empty=' + Read(Pg, 977) + '; ';
        Shown += 'Time_0=' + Read(Pg, 978) + '; ';
        Shown += 'Time_Empty=' + Read(Pg, 979) + '; ';
        Shown += 'DateTime_0=' + Read(Pg, 980) + '; ';
        Shown += 'DateTime_Empty=' + Read(Pg, 981) + '; ';
        Shown += 'Guid_0=' + Read(Pg, 982) + '; ';
        Shown += 'Guid_Empty=' + Read(Pg, 983) + '; ';
        Shown += 'Dur_0=' + Read(Pg, 984) + '; ';
        Shown += 'Dur_Empty=' + Read(Pg, 985) + '; ';
    end;

    local procedure OpenVariableAssertEquals2(var Pg: TestPage "TP Cue Read Card") Shown: Text
    begin
        Shown += 'Text_0=' + Read(Pg, 959) + '; ';
        Shown += 'Text_Empty=' + Read(Pg, 960) + '; ';
        Shown += 'Text_Number=' + Read(Pg, 961) + '; ';
        Shown += 'Code_0=' + Read(Pg, 962) + '; ';
        Shown += 'Code_Empty=' + Read(Pg, 963) + '; ';
        Shown += 'Int_0=' + Read(Pg, 964) + '; ';
        Shown += 'Int_Empty=' + Read(Pg, 965) + '; ';
        Shown += 'Int_Number=' + Read(Pg, 986) + '; ';
        Shown += 'Opt_0=' + Read(Pg, 966) + '; ';
        Shown += 'Opt_Empty=' + Read(Pg, 967) + '; ';
        Shown += 'Opt_Number=' + Read(Pg, 987) + '; ';
        Shown += 'Enum_0=' + Read(Pg, 968) + '; ';
        Shown += 'Enum_Empty=' + Read(Pg, 969) + '; ';
        Shown += 'Dec_0=' + Read(Pg, 970) + '; ';
        Shown += 'Dec_Empty=' + Read(Pg, 971) + '; ';
        Shown += 'Dec_Number=' + Read(Pg, 988) + '; ';
        Shown += 'Bool_0=' + Read(Pg, 972) + '; ';
        Shown += 'Bool_Empty=' + Read(Pg, 973) + '; ';
        Shown += 'Date_0=' + Read(Pg, 974) + '; ';
        Shown += 'Date_Empty=' + Read(Pg, 975) + '; ';
        Shown += 'Big_0=' + Read(Pg, 976) + '; ';
        Shown += 'Big_Empty=' + Read(Pg, 977) + '; ';
        Shown += 'Time_0=' + Read(Pg, 978) + '; ';
        Shown += 'Time_Empty=' + Read(Pg, 979) + '; ';
        Shown += 'DateTime_0=' + Read(Pg, 980) + '; ';
        Shown += 'DateTime_Empty=' + Read(Pg, 981) + '; ';
        Shown += 'Guid_0=' + Read(Pg, 982) + '; ';
        Shown += 'Guid_Empty=' + Read(Pg, 983) + '; ';
        Shown += 'Dur_0=' + Read(Pg, 984) + '; ';
        Shown += 'Dur_Empty=' + Read(Pg, 985) + '; ';
    end;

    local procedure OpenExpressionReads(var Pg: TestPage "TP Cue Read Card") Shown: Text
    begin
        Shown += 'Text_Value=' + Read(Pg, 989) + '; ';
        Shown += 'Text_AsInteger=' + Read(Pg, 990) + '; ';
        Shown += 'Text_AsBoolean=' + Read(Pg, 991) + '; ';
        Shown += 'Code_Value=' + Read(Pg, 992) + '; ';
        Shown += 'Code_AsInteger=' + Read(Pg, 993) + '; ';
        Shown += 'Code_AsBoolean=' + Read(Pg, 994) + '; ';
        Shown += 'Int_Value=' + Read(Pg, 995) + '; ';
        Shown += 'Int_AsInteger=' + Read(Pg, 996) + '; ';
        Shown += 'Int_AsBoolean=' + Read(Pg, 997) + '; ';
        Shown += 'Opt_Value=' + Read(Pg, 998) + '; ';
        Shown += 'Opt_AsInteger=' + Read(Pg, 999) + '; ';
        Shown += 'Opt_AsBoolean=' + Read(Pg, 1000) + '; ';
        Shown += 'Enum_Value=' + Read(Pg, 1001) + '; ';
        Shown += 'Enum_AsInteger=' + Read(Pg, 1002) + '; ';
        Shown += 'Enum_AsBoolean=' + Read(Pg, 1003) + '; ';
        Shown += 'Dec_Value=' + Read(Pg, 1004) + '; ';
        Shown += 'Dec_AsInteger=' + Read(Pg, 1005) + '; ';
        Shown += 'Dec_AsBoolean=' + Read(Pg, 1006) + '; ';
        Shown += 'Bool_Value=' + Read(Pg, 1007) + '; ';
        Shown += 'Bool_AsInteger=' + Read(Pg, 1008) + '; ';
        Shown += 'Bool_AsBoolean=' + Read(Pg, 1009) + '; ';
        Shown += 'Date_Value=' + Read(Pg, 1010) + '; ';
        Shown += 'Date_AsInteger=' + Read(Pg, 1011) + '; ';
        Shown += 'Date_AsBoolean=' + Read(Pg, 1012) + '; ';
        Shown += 'Big_Value=' + Read(Pg, 1013) + '; ';
        Shown += 'Big_AsInteger=' + Read(Pg, 1014) + '; ';
        Shown += 'Big_AsBoolean=' + Read(Pg, 1015) + '; ';
        Shown += 'Time_Value=' + Read(Pg, 1016) + '; ';
        Shown += 'Time_AsInteger=' + Read(Pg, 1017) + '; ';
        Shown += 'Time_AsBoolean=' + Read(Pg, 1018) + '; ';
        Shown += 'DateTime_Value=' + Read(Pg, 1019) + '; ';
        Shown += 'DateTime_AsInteger=' + Read(Pg, 1020) + '; ';
        Shown += 'DateTime_AsBoolean=' + Read(Pg, 1021) + '; ';
        Shown += 'Guid_Value=' + Read(Pg, 1022) + '; ';
        Shown += 'Guid_AsInteger=' + Read(Pg, 1023) + '; ';
        Shown += 'Guid_AsBoolean=' + Read(Pg, 1024) + '; ';
        Shown += 'Dur_Value=' + Read(Pg, 1025) + '; ';
        Shown += 'Dur_AsInteger=' + Read(Pg, 1026) + '; ';
        Shown += 'Dur_AsBoolean=' + Read(Pg, 1027) + '; ';
    end;

    local procedure OpenExpressionMoreReads(var Pg: TestPage "TP Cue Read Card") Shown: Text
    begin
        Shown += 'Text_AsDecimal=' + Read(Pg, 1028) + '; ';
        Shown += 'Text_AsDate=' + Read(Pg, 1029) + '; ';
        Shown += 'Text_AsTime=' + Read(Pg, 1030) + '; ';
        Shown += 'Code_AsDecimal=' + Read(Pg, 1031) + '; ';
        Shown += 'Code_AsDate=' + Read(Pg, 1032) + '; ';
        Shown += 'Code_AsTime=' + Read(Pg, 1033) + '; ';
        Shown += 'Int_AsDecimal=' + Read(Pg, 1034) + '; ';
        Shown += 'Int_AsDate=' + Read(Pg, 1035) + '; ';
        Shown += 'Int_AsTime=' + Read(Pg, 1036) + '; ';
        Shown += 'Opt_AsDecimal=' + Read(Pg, 1037) + '; ';
        Shown += 'Opt_AsDate=' + Read(Pg, 1038) + '; ';
        Shown += 'Opt_AsTime=' + Read(Pg, 1039) + '; ';
        Shown += 'Enum_AsDecimal=' + Read(Pg, 1040) + '; ';
        Shown += 'Enum_AsDate=' + Read(Pg, 1041) + '; ';
        Shown += 'Enum_AsTime=' + Read(Pg, 1042) + '; ';
        Shown += 'Dec_AsDecimal=' + Read(Pg, 1043) + '; ';
        Shown += 'Dec_AsDate=' + Read(Pg, 1044) + '; ';
        Shown += 'Dec_AsTime=' + Read(Pg, 1045) + '; ';
        Shown += 'Bool_AsDecimal=' + Read(Pg, 1046) + '; ';
        Shown += 'Bool_AsDate=' + Read(Pg, 1047) + '; ';
        Shown += 'Bool_AsTime=' + Read(Pg, 1048) + '; ';
        Shown += 'Date_AsDecimal=' + Read(Pg, 1049) + '; ';
        Shown += 'Date_AsDate=' + Read(Pg, 1050) + '; ';
        Shown += 'Date_AsTime=' + Read(Pg, 1051) + '; ';
        Shown += 'Big_AsDecimal=' + Read(Pg, 1052) + '; ';
        Shown += 'Big_AsDate=' + Read(Pg, 1053) + '; ';
        Shown += 'Big_AsTime=' + Read(Pg, 1054) + '; ';
        Shown += 'Time_AsDecimal=' + Read(Pg, 1055) + '; ';
        Shown += 'Time_AsDate=' + Read(Pg, 1056) + '; ';
        Shown += 'Time_AsTime=' + Read(Pg, 1057) + '; ';
        Shown += 'DateTime_AsDecimal=' + Read(Pg, 1058) + '; ';
        Shown += 'DateTime_AsDate=' + Read(Pg, 1059) + '; ';
        Shown += 'DateTime_AsTime=' + Read(Pg, 1060) + '; ';
        Shown += 'Guid_AsDecimal=' + Read(Pg, 1061) + '; ';
        Shown += 'Guid_AsDate=' + Read(Pg, 1062) + '; ';
        Shown += 'Guid_AsTime=' + Read(Pg, 1063) + '; ';
        Shown += 'Dur_AsDecimal=' + Read(Pg, 1064) + '; ';
        Shown += 'Dur_AsDate=' + Read(Pg, 1065) + '; ';
        Shown += 'Dur_AsTime=' + Read(Pg, 1066) + '; ';
    end;

    local procedure OpenExpressionAssertEquals(var Pg: TestPage "TP Cue Read Card") Shown: Text
    begin
        Shown += 'Text_0=' + Read(Pg, 1067) + '; ';
        Shown += 'Text_Empty=' + Read(Pg, 1068) + '; ';
        Shown += 'Text_Number=' + Read(Pg, 1069) + '; ';
        Shown += 'Code_0=' + Read(Pg, 1070) + '; ';
        Shown += 'Code_Empty=' + Read(Pg, 1071) + '; ';
        Shown += 'Int_0=' + Read(Pg, 1072) + '; ';
        Shown += 'Int_Empty=' + Read(Pg, 1073) + '; ';
        Shown += 'Opt_0=' + Read(Pg, 1074) + '; ';
        Shown += 'Opt_Empty=' + Read(Pg, 1075) + '; ';
        Shown += 'Enum_0=' + Read(Pg, 1076) + '; ';
        Shown += 'Enum_Empty=' + Read(Pg, 1077) + '; ';
        Shown += 'Dec_0=' + Read(Pg, 1078) + '; ';
        Shown += 'Dec_Empty=' + Read(Pg, 1079) + '; ';
        Shown += 'Bool_0=' + Read(Pg, 1080) + '; ';
        Shown += 'Bool_Empty=' + Read(Pg, 1081) + '; ';
        Shown += 'Date_0=' + Read(Pg, 1082) + '; ';
        Shown += 'Date_Empty=' + Read(Pg, 1083) + '; ';
        Shown += 'Big_0=' + Read(Pg, 1084) + '; ';
        Shown += 'Big_Empty=' + Read(Pg, 1085) + '; ';
        Shown += 'Time_0=' + Read(Pg, 1086) + '; ';
        Shown += 'Time_Empty=' + Read(Pg, 1087) + '; ';
        Shown += 'DateTime_0=' + Read(Pg, 1088) + '; ';
        Shown += 'DateTime_Empty=' + Read(Pg, 1089) + '; ';
        Shown += 'Guid_0=' + Read(Pg, 1090) + '; ';
        Shown += 'Guid_Empty=' + Read(Pg, 1091) + '; ';
        Shown += 'Dur_0=' + Read(Pg, 1092) + '; ';
        Shown += 'Dur_Empty=' + Read(Pg, 1093) + '; ';
    end;

    local procedure OpenExpressionAssertEquals2(var Pg: TestPage "TP Cue Read Card") Shown: Text
    begin
        Shown += 'Text_0=' + Read(Pg, 1067) + '; ';
        Shown += 'Text_Empty=' + Read(Pg, 1068) + '; ';
        Shown += 'Text_Number=' + Read(Pg, 1069) + '; ';
        Shown += 'Code_0=' + Read(Pg, 1070) + '; ';
        Shown += 'Code_Empty=' + Read(Pg, 1071) + '; ';
        Shown += 'Int_0=' + Read(Pg, 1072) + '; ';
        Shown += 'Int_Empty=' + Read(Pg, 1073) + '; ';
        Shown += 'Int_Number=' + Read(Pg, 1094) + '; ';
        Shown += 'Opt_0=' + Read(Pg, 1074) + '; ';
        Shown += 'Opt_Empty=' + Read(Pg, 1075) + '; ';
        Shown += 'Opt_Number=' + Read(Pg, 1095) + '; ';
        Shown += 'Enum_0=' + Read(Pg, 1076) + '; ';
        Shown += 'Enum_Empty=' + Read(Pg, 1077) + '; ';
        Shown += 'Dec_0=' + Read(Pg, 1078) + '; ';
        Shown += 'Dec_Empty=' + Read(Pg, 1079) + '; ';
        Shown += 'Dec_Number=' + Read(Pg, 1096) + '; ';
        Shown += 'Bool_0=' + Read(Pg, 1080) + '; ';
        Shown += 'Bool_Empty=' + Read(Pg, 1081) + '; ';
        Shown += 'Date_0=' + Read(Pg, 1082) + '; ';
        Shown += 'Date_Empty=' + Read(Pg, 1083) + '; ';
        Shown += 'Big_0=' + Read(Pg, 1084) + '; ';
        Shown += 'Big_Empty=' + Read(Pg, 1085) + '; ';
        Shown += 'Time_0=' + Read(Pg, 1086) + '; ';
        Shown += 'Time_Empty=' + Read(Pg, 1087) + '; ';
        Shown += 'DateTime_0=' + Read(Pg, 1088) + '; ';
        Shown += 'DateTime_Empty=' + Read(Pg, 1089) + '; ';
        Shown += 'Guid_0=' + Read(Pg, 1090) + '; ';
        Shown += 'Guid_Empty=' + Read(Pg, 1091) + '; ';
        Shown += 'Dur_0=' + Read(Pg, 1092) + '; ';
        Shown += 'Dur_Empty=' + Read(Pg, 1093) + '; ';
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
            20:
                Done := Try21(Pg, Cell, Shown);
            21:
                Done := Try22(Pg, Cell, Shown);
            22:
                Done := Try23(Pg, Cell, Shown);
            23:
                Done := Try24(Pg, Cell, Shown);
            24:
                Done := Try25(Pg, Cell, Shown);
            25:
                Done := Try26(Pg, Cell, Shown);
            26:
                Done := Try27(Pg, Cell, Shown);
            27:
                Done := Try28(Pg, Cell, Shown);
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
                Pg.VariableInt.AssertEquals('999+');
            100:
                Pg.VariableInt.AssertEquals('1000');
            101:
                Pg.VariableInt.AssertEquals(1000);
            102:
                Shown := Pg.VariableOpt.Value();
            103:
                Pg.VariableOpt.AssertEquals('999+');
            104:
                Pg.VariableOpt.AssertEquals('1000');
            105:
                Pg.VariableOpt.AssertEquals(1000);
            106:
                Shown := Pg.VariableEnum.Value();
            107:
                Pg.VariableEnum.AssertEquals('999+');
            108:
                Pg.VariableEnum.AssertEquals('1000');
            109:
                Pg.VariableEnum.AssertEquals(1000);
            110:
                Shown := Format(Pg.ExpressionText.AsInteger(), 0, 9);
            111:
                Shown := Format(Pg.ExpressionCode.AsInteger(), 0, 9);
            112:
                Shown := Format(Pg.ExpressionInt.AsInteger(), 0, 9);
            113:
                Shown := Format(Pg.ExpressionOpt.AsInteger(), 0, 9);
            114:
                Shown := Format(Pg.ExpressionEnum.AsInteger(), 0, 9);
            115:
                Shown := Format(Pg.ExpressionDec.AsInteger(), 0, 9);
            116:
                Shown := Format(Pg.ExpressionBool.AsInteger(), 0, 9);
            117:
                Shown := Format(Pg.ExpressionDate.AsInteger(), 0, 9);
            118:
                Shown := Format(Pg.ExpressionBig.AsInteger(), 0, 9);
            119:
                Shown := Format(Pg.ExpressionTime.AsInteger(), 0, 9);
            120:
                Shown := Format(Pg.ExpressionDateTime.AsInteger(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure Try4(var Pg: TestPage "TP Cue Read Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            121:
                Shown := Format(Pg.ExpressionGuid.AsInteger(), 0, 9);
            122:
                Shown := Format(Pg.ExpressionDur.AsInteger(), 0, 9);
            123:
                Shown := Format(Pg.ExpressionSum.AsInteger(), 0, 9);
            124:
                Shown := Format(Pg.ExpressionText.AsDecimal(), 0, 9);
            125:
                Shown := Format(Pg.ExpressionCode.AsDecimal(), 0, 9);
            126:
                Shown := Format(Pg.ExpressionInt.AsDecimal(), 0, 9);
            127:
                Shown := Format(Pg.ExpressionOpt.AsDecimal(), 0, 9);
            128:
                Shown := Format(Pg.ExpressionEnum.AsDecimal(), 0, 9);
            129:
                Shown := Format(Pg.ExpressionDec.AsDecimal(), 0, 9);
            130:
                Shown := Format(Pg.ExpressionBool.AsDecimal(), 0, 9);
            131:
                Shown := Format(Pg.ExpressionDate.AsDecimal(), 0, 9);
            132:
                Shown := Format(Pg.ExpressionBig.AsDecimal(), 0, 9);
            133:
                Shown := Format(Pg.ExpressionTime.AsDecimal(), 0, 9);
            134:
                Shown := Format(Pg.ExpressionDateTime.AsDecimal(), 0, 9);
            135:
                Shown := Format(Pg.ExpressionGuid.AsDecimal(), 0, 9);
            136:
                Shown := Format(Pg.ExpressionDur.AsDecimal(), 0, 9);
            137:
                Shown := Format(Pg.ExpressionSum.AsDecimal(), 0, 9);
            138:
                Shown := Format(Pg.ExpressionText.AsBoolean(), 0, 9);
            139:
                Shown := Format(Pg.ExpressionCode.AsBoolean(), 0, 9);
            140:
                Shown := Format(Pg.ExpressionInt.AsBoolean(), 0, 9);
            141:
                Shown := Format(Pg.ExpressionOpt.AsBoolean(), 0, 9);
            142:
                Shown := Format(Pg.ExpressionEnum.AsBoolean(), 0, 9);
            143:
                Shown := Format(Pg.ExpressionDec.AsBoolean(), 0, 9);
            144:
                Shown := Format(Pg.ExpressionBool.AsBoolean(), 0, 9);
            145:
                Shown := Format(Pg.ExpressionDate.AsBoolean(), 0, 9);
            146:
                Shown := Format(Pg.ExpressionBig.AsBoolean(), 0, 9);
            147:
                Shown := Format(Pg.ExpressionTime.AsBoolean(), 0, 9);
            148:
                Shown := Format(Pg.ExpressionDateTime.AsBoolean(), 0, 9);
            149:
                Shown := Format(Pg.ExpressionGuid.AsBoolean(), 0, 9);
            150:
                Shown := Format(Pg.ExpressionDur.AsBoolean(), 0, 9);
            151:
                Shown := Format(Pg.ExpressionSum.AsBoolean(), 0, 9);
            152:
                Shown := Format(Pg.ExpressionText.AsDate(), 0, 9);
            153:
                Shown := Format(Pg.ExpressionCode.AsDate(), 0, 9);
            154:
                Shown := Format(Pg.ExpressionInt.AsDate(), 0, 9);
            155:
                Shown := Format(Pg.ExpressionOpt.AsDate(), 0, 9);
            156:
                Shown := Format(Pg.ExpressionEnum.AsDate(), 0, 9);
            157:
                Shown := Format(Pg.ExpressionDec.AsDate(), 0, 9);
            158:
                Shown := Format(Pg.ExpressionBool.AsDate(), 0, 9);
            159:
                Shown := Format(Pg.ExpressionDate.AsDate(), 0, 9);
            160:
                Shown := Format(Pg.ExpressionBig.AsDate(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure Try5(var Pg: TestPage "TP Cue Read Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            161:
                Shown := Format(Pg.ExpressionTime.AsDate(), 0, 9);
            162:
                Shown := Format(Pg.ExpressionDateTime.AsDate(), 0, 9);
            163:
                Shown := Format(Pg.ExpressionGuid.AsDate(), 0, 9);
            164:
                Shown := Format(Pg.ExpressionDur.AsDate(), 0, 9);
            165:
                Shown := Format(Pg.ExpressionSum.AsDate(), 0, 9);
            166:
                Shown := Format(Pg.ExpressionText.AsTime(), 0, 9);
            167:
                Shown := Format(Pg.ExpressionCode.AsTime(), 0, 9);
            168:
                Shown := Format(Pg.ExpressionInt.AsTime(), 0, 9);
            169:
                Shown := Format(Pg.ExpressionOpt.AsTime(), 0, 9);
            170:
                Shown := Format(Pg.ExpressionEnum.AsTime(), 0, 9);
            171:
                Shown := Format(Pg.ExpressionDec.AsTime(), 0, 9);
            172:
                Shown := Format(Pg.ExpressionBool.AsTime(), 0, 9);
            173:
                Shown := Format(Pg.ExpressionDate.AsTime(), 0, 9);
            174:
                Shown := Format(Pg.ExpressionBig.AsTime(), 0, 9);
            175:
                Shown := Format(Pg.ExpressionTime.AsTime(), 0, 9);
            176:
                Shown := Format(Pg.ExpressionDateTime.AsTime(), 0, 9);
            177:
                Shown := Format(Pg.ExpressionGuid.AsTime(), 0, 9);
            178:
                Shown := Format(Pg.ExpressionDur.AsTime(), 0, 9);
            179:
                Shown := Format(Pg.ExpressionSum.AsTime(), 0, 9);
            180:
                Pg.ExpressionInt.AssertEquals('0');
            181:
                Pg.ExpressionInt.AssertEquals('1');
            182:
                Pg.ExpressionInt.AssertEquals(1);
            183:
                Pg.ExpressionInt.AssertEquals('');
            184:
                Pg.ExpressionOpt.AssertEquals('0');
            185:
                Pg.ExpressionOpt.AssertEquals('1');
            186:
                Pg.ExpressionOpt.AssertEquals(1);
            187:
                Pg.ExpressionOpt.AssertEquals('');
            188:
                Pg.ExpressionOpt.AssertEquals('One');
            189:
                Pg.ExpressionEnum.AssertEquals('0');
            190:
                Pg.ExpressionEnum.AssertEquals('1');
            191:
                Pg.ExpressionEnum.AssertEquals(1);
            192:
                Pg.ExpressionEnum.AssertEquals('');
            193:
                Pg.ExpressionEnum.AssertEquals('One');
            194:
                Pg.ExpressionDec.AssertEquals('0');
            195:
                Pg.ExpressionDec.AssertEquals(1.5);
            196:
                Pg.ExpressionSum.AssertEquals('0');
            197:
                Pg.ExpressionSum.AssertEquals('1');
            198:
                Pg.ExpressionSum.AssertEquals(1);
            199:
                Pg.ExpressionSum.AssertEquals('');
            200:
                Pg.ExpressionText.AssertEquals('0');
        end;
    end;

    [TryFunction]
    local procedure Try6(var Pg: TestPage "TP Cue Read Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            201:
                Pg.ExpressionText.AssertEquals('Alpha');
            202:
                Pg.ExpressionText.AssertEquals(0);
            203:
                Pg.ExpressionText.AssertEquals(false);
            204:
                Pg.ExpressionCode.AssertEquals('0');
            205:
                Pg.ExpressionCode.AssertEquals('BETA');
            206:
                Pg.ExpressionCode.AssertEquals(0);
            207:
                Pg.ExpressionCode.AssertEquals(false);
            208:
                Pg.ExpressionBool.AssertEquals('0');
            209:
                Pg.ExpressionBool.AssertEquals('Yes');
            210:
                Pg.ExpressionDate.AssertEquals('0');
            211:
                Pg.ExpressionBig.AssertEquals('0');
            212:
                Pg.ExpressionTime.AssertEquals('0');
            213:
                Pg.ExpressionDateTime.AssertEquals('0');
            214:
                Pg.ExpressionGuid.AssertEquals('0');
            215:
                Pg.ExpressionDur.AssertEquals('0');
            216:
                Shown := Pg.ExpressionInt.Value();
            217:
                Pg.ExpressionInt.AssertEquals('999+');
            218:
                Pg.ExpressionInt.AssertEquals('1000');
            219:
                Pg.ExpressionInt.AssertEquals(1000);
            220:
                Shown := Pg.ExpressionOpt.Value();
            221:
                Pg.ExpressionOpt.AssertEquals('999+');
            222:
                Pg.ExpressionOpt.AssertEquals('1000');
            223:
                Pg.ExpressionOpt.AssertEquals(1000);
            224:
                Shown := Pg.ExpressionEnum.Value();
            225:
                Pg.ExpressionEnum.AssertEquals('999+');
            226:
                Pg.ExpressionEnum.AssertEquals('1000');
            227:
                Pg.ExpressionEnum.AssertEquals(1000);
            228:
                Shown := Pg.ExpressionSum.Value();
            229:
                Pg.ExpressionSum.AssertEquals('999+');
            230:
                Pg.ExpressionSum.AssertEquals('1000');
            231:
                Pg.ExpressionSum.AssertEquals(1000);
            232:
                Shown := Format(Pg.FlowFieldText.AsInteger(), 0, 9);
            233:
                Shown := Format(Pg.FlowFieldCode.AsInteger(), 0, 9);
            234:
                Shown := Format(Pg.FlowFieldInt.AsInteger(), 0, 9);
            235:
                Shown := Format(Pg.FlowFieldOpt.AsInteger(), 0, 9);
            236:
                Shown := Format(Pg.FlowFieldEnum.AsInteger(), 0, 9);
            237:
                Shown := Format(Pg.FlowFieldDec.AsInteger(), 0, 9);
            238:
                Shown := Format(Pg.FlowFieldBool.AsInteger(), 0, 9);
            239:
                Shown := Format(Pg.FlowFieldDate.AsInteger(), 0, 9);
            240:
                Shown := Format(Pg.FlowFieldBig.AsInteger(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure Try7(var Pg: TestPage "TP Cue Read Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            241:
                Shown := Format(Pg.FlowFieldTime.AsInteger(), 0, 9);
            242:
                Shown := Format(Pg.FlowFieldDateTime.AsInteger(), 0, 9);
            243:
                Shown := Format(Pg.FlowFieldGuid.AsInteger(), 0, 9);
            244:
                Shown := Format(Pg.FlowFieldDur.AsInteger(), 0, 9);
            245:
                Shown := Format(Pg.FlowFieldText.AsDecimal(), 0, 9);
            246:
                Shown := Format(Pg.FlowFieldCode.AsDecimal(), 0, 9);
            247:
                Shown := Format(Pg.FlowFieldInt.AsDecimal(), 0, 9);
            248:
                Shown := Format(Pg.FlowFieldOpt.AsDecimal(), 0, 9);
            249:
                Shown := Format(Pg.FlowFieldEnum.AsDecimal(), 0, 9);
            250:
                Shown := Format(Pg.FlowFieldDec.AsDecimal(), 0, 9);
            251:
                Shown := Format(Pg.FlowFieldBool.AsDecimal(), 0, 9);
            252:
                Shown := Format(Pg.FlowFieldDate.AsDecimal(), 0, 9);
            253:
                Shown := Format(Pg.FlowFieldBig.AsDecimal(), 0, 9);
            254:
                Shown := Format(Pg.FlowFieldTime.AsDecimal(), 0, 9);
            255:
                Shown := Format(Pg.FlowFieldDateTime.AsDecimal(), 0, 9);
            256:
                Shown := Format(Pg.FlowFieldGuid.AsDecimal(), 0, 9);
            257:
                Shown := Format(Pg.FlowFieldDur.AsDecimal(), 0, 9);
            258:
                Shown := Format(Pg.FlowFieldText.AsBoolean(), 0, 9);
            259:
                Shown := Format(Pg.FlowFieldCode.AsBoolean(), 0, 9);
            260:
                Shown := Format(Pg.FlowFieldInt.AsBoolean(), 0, 9);
            261:
                Shown := Format(Pg.FlowFieldOpt.AsBoolean(), 0, 9);
            262:
                Shown := Format(Pg.FlowFieldEnum.AsBoolean(), 0, 9);
            263:
                Shown := Format(Pg.FlowFieldDec.AsBoolean(), 0, 9);
            264:
                Shown := Format(Pg.FlowFieldBool.AsBoolean(), 0, 9);
            265:
                Shown := Format(Pg.FlowFieldDate.AsBoolean(), 0, 9);
            266:
                Shown := Format(Pg.FlowFieldBig.AsBoolean(), 0, 9);
            267:
                Shown := Format(Pg.FlowFieldTime.AsBoolean(), 0, 9);
            268:
                Shown := Format(Pg.FlowFieldDateTime.AsBoolean(), 0, 9);
            269:
                Shown := Format(Pg.FlowFieldGuid.AsBoolean(), 0, 9);
            270:
                Shown := Format(Pg.FlowFieldDur.AsBoolean(), 0, 9);
            271:
                Shown := Format(Pg.FlowFieldText.AsDate(), 0, 9);
            272:
                Shown := Format(Pg.FlowFieldCode.AsDate(), 0, 9);
            273:
                Shown := Format(Pg.FlowFieldInt.AsDate(), 0, 9);
            274:
                Shown := Format(Pg.FlowFieldOpt.AsDate(), 0, 9);
            275:
                Shown := Format(Pg.FlowFieldEnum.AsDate(), 0, 9);
            276:
                Shown := Format(Pg.FlowFieldDec.AsDate(), 0, 9);
            277:
                Shown := Format(Pg.FlowFieldBool.AsDate(), 0, 9);
            278:
                Shown := Format(Pg.FlowFieldDate.AsDate(), 0, 9);
            279:
                Shown := Format(Pg.FlowFieldBig.AsDate(), 0, 9);
            280:
                Shown := Format(Pg.FlowFieldTime.AsDate(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure Try8(var Pg: TestPage "TP Cue Read Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            281:
                Shown := Format(Pg.FlowFieldDateTime.AsDate(), 0, 9);
            282:
                Shown := Format(Pg.FlowFieldGuid.AsDate(), 0, 9);
            283:
                Shown := Format(Pg.FlowFieldDur.AsDate(), 0, 9);
            284:
                Shown := Format(Pg.FlowFieldText.AsTime(), 0, 9);
            285:
                Shown := Format(Pg.FlowFieldCode.AsTime(), 0, 9);
            286:
                Shown := Format(Pg.FlowFieldInt.AsTime(), 0, 9);
            287:
                Shown := Format(Pg.FlowFieldOpt.AsTime(), 0, 9);
            288:
                Shown := Format(Pg.FlowFieldEnum.AsTime(), 0, 9);
            289:
                Shown := Format(Pg.FlowFieldDec.AsTime(), 0, 9);
            290:
                Shown := Format(Pg.FlowFieldBool.AsTime(), 0, 9);
            291:
                Shown := Format(Pg.FlowFieldDate.AsTime(), 0, 9);
            292:
                Shown := Format(Pg.FlowFieldBig.AsTime(), 0, 9);
            293:
                Shown := Format(Pg.FlowFieldTime.AsTime(), 0, 9);
            294:
                Shown := Format(Pg.FlowFieldDateTime.AsTime(), 0, 9);
            295:
                Shown := Format(Pg.FlowFieldGuid.AsTime(), 0, 9);
            296:
                Shown := Format(Pg.FlowFieldDur.AsTime(), 0, 9);
            297:
                Pg.FlowFieldInt.AssertEquals('0');
            298:
                Pg.FlowFieldInt.AssertEquals('1');
            299:
                Pg.FlowFieldInt.AssertEquals(1);
            300:
                Pg.FlowFieldInt.AssertEquals('');
            301:
                Pg.FlowFieldOpt.AssertEquals('0');
            302:
                Pg.FlowFieldOpt.AssertEquals('1');
            303:
                Pg.FlowFieldOpt.AssertEquals(1);
            304:
                Pg.FlowFieldOpt.AssertEquals('');
            305:
                Pg.FlowFieldOpt.AssertEquals('One');
            306:
                Pg.FlowFieldEnum.AssertEquals('0');
            307:
                Pg.FlowFieldEnum.AssertEquals('1');
            308:
                Pg.FlowFieldEnum.AssertEquals(1);
            309:
                Pg.FlowFieldEnum.AssertEquals('');
            310:
                Pg.FlowFieldEnum.AssertEquals('One');
            311:
                Pg.FlowFieldDec.AssertEquals('0');
            312:
                Pg.FlowFieldDec.AssertEquals(1.5);
            313:
                Pg.FlowFieldText.AssertEquals('0');
            314:
                Pg.FlowFieldText.AssertEquals('Alpha');
            315:
                Pg.FlowFieldText.AssertEquals(0);
            316:
                Pg.FlowFieldText.AssertEquals(false);
            317:
                Pg.FlowFieldCode.AssertEquals('0');
            318:
                Pg.FlowFieldCode.AssertEquals('BETA');
            319:
                Pg.FlowFieldCode.AssertEquals(0);
            320:
                Pg.FlowFieldCode.AssertEquals(false);
        end;
    end;

    [TryFunction]
    local procedure Try9(var Pg: TestPage "TP Cue Read Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            321:
                Pg.FlowFieldBool.AssertEquals('0');
            322:
                Pg.FlowFieldBool.AssertEquals('Yes');
            323:
                Pg.FlowFieldDate.AssertEquals('0');
            324:
                Pg.FlowFieldBig.AssertEquals('0');
            325:
                Pg.FlowFieldTime.AssertEquals('0');
            326:
                Pg.FlowFieldDateTime.AssertEquals('0');
            327:
                Pg.FlowFieldGuid.AssertEquals('0');
            328:
                Pg.FlowFieldDur.AssertEquals('0');
            329:
                Shown := Pg.FlowFieldInt.Value();
            330:
                Pg.FlowFieldInt.AssertEquals('999+');
            331:
                Pg.FlowFieldInt.AssertEquals('1000');
            332:
                Pg.FlowFieldInt.AssertEquals(1000);
            333:
                Shown := Pg.FlowFieldOpt.Value();
            334:
                Pg.FlowFieldOpt.AssertEquals('999+');
            335:
                Pg.FlowFieldOpt.AssertEquals('1000');
            336:
                Pg.FlowFieldOpt.AssertEquals(1000);
            337:
                Shown := Pg.FlowFieldEnum.Value();
            338:
                Pg.FlowFieldEnum.AssertEquals('999+');
            339:
                Pg.FlowFieldEnum.AssertEquals('1000');
            340:
                Pg.FlowFieldEnum.AssertEquals(1000);
            341:
                Shown := Format(Pg.HideValueText.AsInteger(), 0, 9);
            342:
                Shown := Format(Pg.HideValueCode.AsInteger(), 0, 9);
            343:
                Shown := Format(Pg.HideValueInt.AsInteger(), 0, 9);
            344:
                Shown := Format(Pg.HideValueOpt.AsInteger(), 0, 9);
            345:
                Shown := Format(Pg.HideValueEnum.AsInteger(), 0, 9);
            346:
                Shown := Format(Pg.HideValueDec.AsInteger(), 0, 9);
            347:
                Shown := Format(Pg.HideValueBool.AsInteger(), 0, 9);
            348:
                Shown := Format(Pg.HideValueDate.AsInteger(), 0, 9);
            349:
                Shown := Format(Pg.HideValueBig.AsInteger(), 0, 9);
            350:
                Shown := Format(Pg.HideValueTime.AsInteger(), 0, 9);
            351:
                Shown := Format(Pg.HideValueDateTime.AsInteger(), 0, 9);
            352:
                Shown := Format(Pg.HideValueGuid.AsInteger(), 0, 9);
            353:
                Shown := Format(Pg.HideValueDur.AsInteger(), 0, 9);
            354:
                Shown := Format(Pg.HideValueText.AsDecimal(), 0, 9);
            355:
                Shown := Format(Pg.HideValueCode.AsDecimal(), 0, 9);
            356:
                Shown := Format(Pg.HideValueInt.AsDecimal(), 0, 9);
            357:
                Shown := Format(Pg.HideValueOpt.AsDecimal(), 0, 9);
            358:
                Shown := Format(Pg.HideValueEnum.AsDecimal(), 0, 9);
            359:
                Shown := Format(Pg.HideValueDec.AsDecimal(), 0, 9);
            360:
                Shown := Format(Pg.HideValueBool.AsDecimal(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure Try10(var Pg: TestPage "TP Cue Read Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            361:
                Shown := Format(Pg.HideValueDate.AsDecimal(), 0, 9);
            362:
                Shown := Format(Pg.HideValueBig.AsDecimal(), 0, 9);
            363:
                Shown := Format(Pg.HideValueTime.AsDecimal(), 0, 9);
            364:
                Shown := Format(Pg.HideValueDateTime.AsDecimal(), 0, 9);
            365:
                Shown := Format(Pg.HideValueGuid.AsDecimal(), 0, 9);
            366:
                Shown := Format(Pg.HideValueDur.AsDecimal(), 0, 9);
            367:
                Shown := Format(Pg.HideValueText.AsBoolean(), 0, 9);
            368:
                Shown := Format(Pg.HideValueCode.AsBoolean(), 0, 9);
            369:
                Shown := Format(Pg.HideValueInt.AsBoolean(), 0, 9);
            370:
                Shown := Format(Pg.HideValueOpt.AsBoolean(), 0, 9);
            371:
                Shown := Format(Pg.HideValueEnum.AsBoolean(), 0, 9);
            372:
                Shown := Format(Pg.HideValueDec.AsBoolean(), 0, 9);
            373:
                Shown := Format(Pg.HideValueBool.AsBoolean(), 0, 9);
            374:
                Shown := Format(Pg.HideValueDate.AsBoolean(), 0, 9);
            375:
                Shown := Format(Pg.HideValueBig.AsBoolean(), 0, 9);
            376:
                Shown := Format(Pg.HideValueTime.AsBoolean(), 0, 9);
            377:
                Shown := Format(Pg.HideValueDateTime.AsBoolean(), 0, 9);
            378:
                Shown := Format(Pg.HideValueGuid.AsBoolean(), 0, 9);
            379:
                Shown := Format(Pg.HideValueDur.AsBoolean(), 0, 9);
            380:
                Shown := Format(Pg.HideValueText.AsDate(), 0, 9);
            381:
                Shown := Format(Pg.HideValueCode.AsDate(), 0, 9);
            382:
                Shown := Format(Pg.HideValueInt.AsDate(), 0, 9);
            383:
                Shown := Format(Pg.HideValueOpt.AsDate(), 0, 9);
            384:
                Shown := Format(Pg.HideValueEnum.AsDate(), 0, 9);
            385:
                Shown := Format(Pg.HideValueDec.AsDate(), 0, 9);
            386:
                Shown := Format(Pg.HideValueBool.AsDate(), 0, 9);
            387:
                Shown := Format(Pg.HideValueDate.AsDate(), 0, 9);
            388:
                Shown := Format(Pg.HideValueBig.AsDate(), 0, 9);
            389:
                Shown := Format(Pg.HideValueTime.AsDate(), 0, 9);
            390:
                Shown := Format(Pg.HideValueDateTime.AsDate(), 0, 9);
            391:
                Shown := Format(Pg.HideValueGuid.AsDate(), 0, 9);
            392:
                Shown := Format(Pg.HideValueDur.AsDate(), 0, 9);
            393:
                Shown := Format(Pg.HideValueText.AsTime(), 0, 9);
            394:
                Shown := Format(Pg.HideValueCode.AsTime(), 0, 9);
            395:
                Shown := Format(Pg.HideValueInt.AsTime(), 0, 9);
            396:
                Shown := Format(Pg.HideValueOpt.AsTime(), 0, 9);
            397:
                Shown := Format(Pg.HideValueEnum.AsTime(), 0, 9);
            398:
                Shown := Format(Pg.HideValueDec.AsTime(), 0, 9);
            399:
                Shown := Format(Pg.HideValueBool.AsTime(), 0, 9);
            400:
                Shown := Format(Pg.HideValueDate.AsTime(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure Try11(var Pg: TestPage "TP Cue Read Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            401:
                Shown := Format(Pg.HideValueBig.AsTime(), 0, 9);
            402:
                Shown := Format(Pg.HideValueTime.AsTime(), 0, 9);
            403:
                Shown := Format(Pg.HideValueDateTime.AsTime(), 0, 9);
            404:
                Shown := Format(Pg.HideValueGuid.AsTime(), 0, 9);
            405:
                Shown := Format(Pg.HideValueDur.AsTime(), 0, 9);
            406:
                Pg.HideValueInt.AssertEquals('0');
            407:
                Pg.HideValueInt.AssertEquals('1');
            408:
                Pg.HideValueInt.AssertEquals(1);
            409:
                Pg.HideValueInt.AssertEquals('');
            410:
                Pg.HideValueOpt.AssertEquals('0');
            411:
                Pg.HideValueOpt.AssertEquals('1');
            412:
                Pg.HideValueOpt.AssertEquals(1);
            413:
                Pg.HideValueOpt.AssertEquals('');
            414:
                Pg.HideValueOpt.AssertEquals('One');
            415:
                Pg.HideValueEnum.AssertEquals('0');
            416:
                Pg.HideValueEnum.AssertEquals('1');
            417:
                Pg.HideValueEnum.AssertEquals(1);
            418:
                Pg.HideValueEnum.AssertEquals('');
            419:
                Pg.HideValueEnum.AssertEquals('One');
            420:
                Pg.HideValueDec.AssertEquals('0');
            421:
                Pg.HideValueDec.AssertEquals(1.5);
            422:
                Pg.HideValueText.AssertEquals('0');
            423:
                Pg.HideValueText.AssertEquals('Alpha');
            424:
                Pg.HideValueText.AssertEquals(0);
            425:
                Pg.HideValueText.AssertEquals(false);
            426:
                Pg.HideValueCode.AssertEquals('0');
            427:
                Pg.HideValueCode.AssertEquals('BETA');
            428:
                Pg.HideValueCode.AssertEquals(0);
            429:
                Pg.HideValueCode.AssertEquals(false);
            430:
                Pg.HideValueBool.AssertEquals('0');
            431:
                Pg.HideValueBool.AssertEquals('Yes');
            432:
                Pg.HideValueDate.AssertEquals('0');
            433:
                Pg.HideValueBig.AssertEquals('0');
            434:
                Pg.HideValueTime.AssertEquals('0');
            435:
                Pg.HideValueDateTime.AssertEquals('0');
            436:
                Pg.HideValueGuid.AssertEquals('0');
            437:
                Pg.HideValueDur.AssertEquals('0');
            438:
                Shown := Pg.HideValueInt.Value();
            439:
                Pg.HideValueInt.AssertEquals('999+');
            440:
                Pg.HideValueInt.AssertEquals('1000');
        end;
    end;

    [TryFunction]
    local procedure Try12(var Pg: TestPage "TP Cue Read Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            441:
                Pg.HideValueInt.AssertEquals(1000);
            442:
                Shown := Pg.HideValueOpt.Value();
            443:
                Pg.HideValueOpt.AssertEquals('999+');
            444:
                Pg.HideValueOpt.AssertEquals('1000');
            445:
                Pg.HideValueOpt.AssertEquals(1000);
            446:
                Shown := Pg.HideValueEnum.Value();
            447:
                Pg.HideValueEnum.AssertEquals('999+');
            448:
                Pg.HideValueEnum.AssertEquals('1000');
            449:
                Pg.HideValueEnum.AssertEquals(1000);
            450:
                Shown := Format(Pg.FormatInt.AsInteger(), 0, 9);
            451:
                Shown := Format(Pg.FormatIntAuto.AsInteger(), 0, 9);
            452:
                Shown := Format(Pg.FormatIntFld.AsInteger(), 0, 9);
            453:
                Shown := Format(Pg.FormatOpt.AsInteger(), 0, 9);
            454:
                Shown := Format(Pg.FormatDec.AsInteger(), 0, 9);
            455:
                Shown := Format(Pg.FormatDecPlaces.AsInteger(), 0, 9);
            456:
                Shown := Format(Pg.FormatBig.AsInteger(), 0, 9);
            457:
                Shown := Format(Pg.FormatInt.AsDecimal(), 0, 9);
            458:
                Shown := Format(Pg.FormatIntAuto.AsDecimal(), 0, 9);
            459:
                Shown := Format(Pg.FormatIntFld.AsDecimal(), 0, 9);
            460:
                Shown := Format(Pg.FormatOpt.AsDecimal(), 0, 9);
            461:
                Shown := Format(Pg.FormatDec.AsDecimal(), 0, 9);
            462:
                Shown := Format(Pg.FormatDecPlaces.AsDecimal(), 0, 9);
            463:
                Shown := Format(Pg.FormatBig.AsDecimal(), 0, 9);
            464:
                Shown := Format(Pg.FormatInt.AsBoolean(), 0, 9);
            465:
                Shown := Format(Pg.FormatIntAuto.AsBoolean(), 0, 9);
            466:
                Shown := Format(Pg.FormatIntFld.AsBoolean(), 0, 9);
            467:
                Shown := Format(Pg.FormatOpt.AsBoolean(), 0, 9);
            468:
                Shown := Format(Pg.FormatDec.AsBoolean(), 0, 9);
            469:
                Shown := Format(Pg.FormatDecPlaces.AsBoolean(), 0, 9);
            470:
                Shown := Format(Pg.FormatBig.AsBoolean(), 0, 9);
            471:
                Shown := Format(Pg.FormatInt.AsDate(), 0, 9);
            472:
                Shown := Format(Pg.FormatIntAuto.AsDate(), 0, 9);
            473:
                Shown := Format(Pg.FormatIntFld.AsDate(), 0, 9);
            474:
                Shown := Format(Pg.FormatOpt.AsDate(), 0, 9);
            475:
                Shown := Format(Pg.FormatDec.AsDate(), 0, 9);
            476:
                Shown := Format(Pg.FormatDecPlaces.AsDate(), 0, 9);
            477:
                Shown := Format(Pg.FormatBig.AsDate(), 0, 9);
            478:
                Shown := Format(Pg.FormatInt.AsTime(), 0, 9);
            479:
                Shown := Format(Pg.FormatIntAuto.AsTime(), 0, 9);
            480:
                Shown := Format(Pg.FormatIntFld.AsTime(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure Try13(var Pg: TestPage "TP Cue Read Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            481:
                Shown := Format(Pg.FormatOpt.AsTime(), 0, 9);
            482:
                Shown := Format(Pg.FormatDec.AsTime(), 0, 9);
            483:
                Shown := Format(Pg.FormatDecPlaces.AsTime(), 0, 9);
            484:
                Shown := Format(Pg.FormatBig.AsTime(), 0, 9);
            485:
                Pg.FormatInt.AssertEquals('0');
            486:
                Pg.FormatInt.AssertEquals('1');
            487:
                Pg.FormatInt.AssertEquals(1);
            488:
                Pg.FormatInt.AssertEquals('');
            489:
                Pg.FormatIntAuto.AssertEquals('0');
            490:
                Pg.FormatIntAuto.AssertEquals('1');
            491:
                Pg.FormatIntAuto.AssertEquals(1);
            492:
                Pg.FormatIntAuto.AssertEquals('');
            493:
                Pg.FormatIntFld.AssertEquals('0');
            494:
                Pg.FormatIntFld.AssertEquals('1');
            495:
                Pg.FormatIntFld.AssertEquals(1);
            496:
                Pg.FormatIntFld.AssertEquals('');
            497:
                Pg.FormatOpt.AssertEquals('0');
            498:
                Pg.FormatOpt.AssertEquals('1');
            499:
                Pg.FormatOpt.AssertEquals(1);
            500:
                Pg.FormatOpt.AssertEquals('');
            501:
                Pg.FormatOpt.AssertEquals('One');
            502:
                Pg.FormatDec.AssertEquals('0');
            503:
                Pg.FormatDec.AssertEquals(1.5);
            504:
                Pg.FormatDecPlaces.AssertEquals('0');
            505:
                Pg.FormatDecPlaces.AssertEquals(1.5);
            506:
                Pg.FormatBig.AssertEquals('0');
            507:
                Shown := Pg.FormatInt.Value();
            508:
                Pg.FormatInt.AssertEquals('999+');
            509:
                Pg.FormatInt.AssertEquals('1000');
            510:
                Pg.FormatInt.AssertEquals(1000);
            511:
                Shown := Pg.FormatIntAuto.Value();
            512:
                Pg.FormatIntAuto.AssertEquals('999+');
            513:
                Pg.FormatIntAuto.AssertEquals('1000');
            514:
                Pg.FormatIntAuto.AssertEquals(1000);
            515:
                Shown := Pg.FormatIntFld.Value();
            516:
                Pg.FormatIntFld.AssertEquals('999+');
            517:
                Pg.FormatIntFld.AssertEquals('1000');
            518:
                Pg.FormatIntFld.AssertEquals(1000);
            519:
                Shown := Pg.FormatOpt.Value();
            520:
                Pg.FormatOpt.AssertEquals('999+');
        end;
    end;

    [TryFunction]
    local procedure Try14(var Pg: TestPage "TP Cue Read Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            521:
                Pg.FormatOpt.AssertEquals('1000');
            522:
                Pg.FormatOpt.AssertEquals(1000);
            523:
                Shown := Format(Pg.ExtFieldText.AsInteger(), 0, 9);
            524:
                Shown := Format(Pg.ExtFieldCode.AsInteger(), 0, 9);
            525:
                Shown := Format(Pg.ExtFieldInt.AsInteger(), 0, 9);
            526:
                Shown := Format(Pg.ExtFieldOpt.AsInteger(), 0, 9);
            527:
                Shown := Format(Pg.ExtFieldEnum.AsInteger(), 0, 9);
            528:
                Shown := Format(Pg.ExtFieldDec.AsInteger(), 0, 9);
            529:
                Shown := Format(Pg.ExtFieldBool.AsInteger(), 0, 9);
            530:
                Shown := Format(Pg.ExtFieldDate.AsInteger(), 0, 9);
            531:
                Shown := Format(Pg.ExtFieldBig.AsInteger(), 0, 9);
            532:
                Shown := Format(Pg.ExtFieldTime.AsInteger(), 0, 9);
            533:
                Shown := Format(Pg.ExtFieldDateTime.AsInteger(), 0, 9);
            534:
                Shown := Format(Pg.ExtFieldGuid.AsInteger(), 0, 9);
            535:
                Shown := Format(Pg.ExtFieldDur.AsInteger(), 0, 9);
            536:
                Shown := Format(Pg.ExtFieldText.AsDecimal(), 0, 9);
            537:
                Shown := Format(Pg.ExtFieldCode.AsDecimal(), 0, 9);
            538:
                Shown := Format(Pg.ExtFieldInt.AsDecimal(), 0, 9);
            539:
                Shown := Format(Pg.ExtFieldOpt.AsDecimal(), 0, 9);
            540:
                Shown := Format(Pg.ExtFieldEnum.AsDecimal(), 0, 9);
            541:
                Shown := Format(Pg.ExtFieldDec.AsDecimal(), 0, 9);
            542:
                Shown := Format(Pg.ExtFieldBool.AsDecimal(), 0, 9);
            543:
                Shown := Format(Pg.ExtFieldDate.AsDecimal(), 0, 9);
            544:
                Shown := Format(Pg.ExtFieldBig.AsDecimal(), 0, 9);
            545:
                Shown := Format(Pg.ExtFieldTime.AsDecimal(), 0, 9);
            546:
                Shown := Format(Pg.ExtFieldDateTime.AsDecimal(), 0, 9);
            547:
                Shown := Format(Pg.ExtFieldGuid.AsDecimal(), 0, 9);
            548:
                Shown := Format(Pg.ExtFieldDur.AsDecimal(), 0, 9);
            549:
                Shown := Format(Pg.ExtFieldText.AsBoolean(), 0, 9);
            550:
                Shown := Format(Pg.ExtFieldCode.AsBoolean(), 0, 9);
            551:
                Shown := Format(Pg.ExtFieldInt.AsBoolean(), 0, 9);
            552:
                Shown := Format(Pg.ExtFieldOpt.AsBoolean(), 0, 9);
            553:
                Shown := Format(Pg.ExtFieldEnum.AsBoolean(), 0, 9);
            554:
                Shown := Format(Pg.ExtFieldDec.AsBoolean(), 0, 9);
            555:
                Shown := Format(Pg.ExtFieldBool.AsBoolean(), 0, 9);
            556:
                Shown := Format(Pg.ExtFieldDate.AsBoolean(), 0, 9);
            557:
                Shown := Format(Pg.ExtFieldBig.AsBoolean(), 0, 9);
            558:
                Shown := Format(Pg.ExtFieldTime.AsBoolean(), 0, 9);
            559:
                Shown := Format(Pg.ExtFieldDateTime.AsBoolean(), 0, 9);
            560:
                Shown := Format(Pg.ExtFieldGuid.AsBoolean(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure Try15(var Pg: TestPage "TP Cue Read Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            561:
                Shown := Format(Pg.ExtFieldDur.AsBoolean(), 0, 9);
            562:
                Shown := Format(Pg.ExtFieldText.AsDate(), 0, 9);
            563:
                Shown := Format(Pg.ExtFieldCode.AsDate(), 0, 9);
            564:
                Shown := Format(Pg.ExtFieldInt.AsDate(), 0, 9);
            565:
                Shown := Format(Pg.ExtFieldOpt.AsDate(), 0, 9);
            566:
                Shown := Format(Pg.ExtFieldEnum.AsDate(), 0, 9);
            567:
                Shown := Format(Pg.ExtFieldDec.AsDate(), 0, 9);
            568:
                Shown := Format(Pg.ExtFieldBool.AsDate(), 0, 9);
            569:
                Shown := Format(Pg.ExtFieldDate.AsDate(), 0, 9);
            570:
                Shown := Format(Pg.ExtFieldBig.AsDate(), 0, 9);
            571:
                Shown := Format(Pg.ExtFieldTime.AsDate(), 0, 9);
            572:
                Shown := Format(Pg.ExtFieldDateTime.AsDate(), 0, 9);
            573:
                Shown := Format(Pg.ExtFieldGuid.AsDate(), 0, 9);
            574:
                Shown := Format(Pg.ExtFieldDur.AsDate(), 0, 9);
            575:
                Shown := Format(Pg.ExtFieldText.AsTime(), 0, 9);
            576:
                Shown := Format(Pg.ExtFieldCode.AsTime(), 0, 9);
            577:
                Shown := Format(Pg.ExtFieldInt.AsTime(), 0, 9);
            578:
                Shown := Format(Pg.ExtFieldOpt.AsTime(), 0, 9);
            579:
                Shown := Format(Pg.ExtFieldEnum.AsTime(), 0, 9);
            580:
                Shown := Format(Pg.ExtFieldDec.AsTime(), 0, 9);
            581:
                Shown := Format(Pg.ExtFieldBool.AsTime(), 0, 9);
            582:
                Shown := Format(Pg.ExtFieldDate.AsTime(), 0, 9);
            583:
                Shown := Format(Pg.ExtFieldBig.AsTime(), 0, 9);
            584:
                Shown := Format(Pg.ExtFieldTime.AsTime(), 0, 9);
            585:
                Shown := Format(Pg.ExtFieldDateTime.AsTime(), 0, 9);
            586:
                Shown := Format(Pg.ExtFieldGuid.AsTime(), 0, 9);
            587:
                Shown := Format(Pg.ExtFieldDur.AsTime(), 0, 9);
            588:
                Pg.ExtFieldInt.AssertEquals('0');
            589:
                Pg.ExtFieldInt.AssertEquals('1');
            590:
                Pg.ExtFieldInt.AssertEquals(1);
            591:
                Pg.ExtFieldInt.AssertEquals('');
            592:
                Pg.ExtFieldOpt.AssertEquals('0');
            593:
                Pg.ExtFieldOpt.AssertEquals('1');
            594:
                Pg.ExtFieldOpt.AssertEquals(1);
            595:
                Pg.ExtFieldOpt.AssertEquals('');
            596:
                Pg.ExtFieldOpt.AssertEquals('One');
            597:
                Pg.ExtFieldEnum.AssertEquals('0');
            598:
                Pg.ExtFieldEnum.AssertEquals('1');
            599:
                Pg.ExtFieldEnum.AssertEquals(1);
            600:
                Pg.ExtFieldEnum.AssertEquals('');
        end;
    end;

    [TryFunction]
    local procedure Try16(var Pg: TestPage "TP Cue Read Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            601:
                Pg.ExtFieldEnum.AssertEquals('One');
            602:
                Pg.ExtFieldDec.AssertEquals('0');
            603:
                Pg.ExtFieldDec.AssertEquals(1.5);
            604:
                Pg.ExtFieldText.AssertEquals('0');
            605:
                Pg.ExtFieldText.AssertEquals('Alpha');
            606:
                Pg.ExtFieldText.AssertEquals(0);
            607:
                Pg.ExtFieldText.AssertEquals(false);
            608:
                Pg.ExtFieldCode.AssertEquals('0');
            609:
                Pg.ExtFieldCode.AssertEquals('BETA');
            610:
                Pg.ExtFieldCode.AssertEquals(0);
            611:
                Pg.ExtFieldCode.AssertEquals(false);
            612:
                Pg.ExtFieldBool.AssertEquals('0');
            613:
                Pg.ExtFieldBool.AssertEquals('Yes');
            614:
                Pg.ExtFieldDate.AssertEquals('0');
            615:
                Pg.ExtFieldBig.AssertEquals('0');
            616:
                Pg.ExtFieldTime.AssertEquals('0');
            617:
                Pg.ExtFieldDateTime.AssertEquals('0');
            618:
                Pg.ExtFieldGuid.AssertEquals('0');
            619:
                Pg.ExtFieldDur.AssertEquals('0');
            620:
                Shown := Pg.ExtFieldInt.Value();
            621:
                Pg.ExtFieldInt.AssertEquals('999+');
            622:
                Pg.ExtFieldInt.AssertEquals('1000');
            623:
                Pg.ExtFieldInt.AssertEquals(1000);
            624:
                Shown := Pg.ExtFieldOpt.Value();
            625:
                Pg.ExtFieldOpt.AssertEquals('999+');
            626:
                Pg.ExtFieldOpt.AssertEquals('1000');
            627:
                Pg.ExtFieldOpt.AssertEquals(1000);
            628:
                Shown := Pg.ExtFieldEnum.Value();
            629:
                Pg.ExtFieldEnum.AssertEquals('999+');
            630:
                Pg.ExtFieldEnum.AssertEquals('1000');
            631:
                Pg.ExtFieldEnum.AssertEquals(1000);
            632:
                Shown := Format(Pg.ExtVariableText.AsInteger(), 0, 9);
            633:
                Shown := Format(Pg.ExtVariableCode.AsInteger(), 0, 9);
            634:
                Shown := Format(Pg.ExtVariableInt.AsInteger(), 0, 9);
            635:
                Shown := Format(Pg.ExtVariableOpt.AsInteger(), 0, 9);
            636:
                Shown := Format(Pg.ExtVariableEnum.AsInteger(), 0, 9);
            637:
                Shown := Format(Pg.ExtVariableDec.AsInteger(), 0, 9);
            638:
                Shown := Format(Pg.ExtVariableBool.AsInteger(), 0, 9);
            639:
                Shown := Format(Pg.ExtVariableDate.AsInteger(), 0, 9);
            640:
                Shown := Format(Pg.ExtVariableBig.AsInteger(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure Try17(var Pg: TestPage "TP Cue Read Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            641:
                Shown := Format(Pg.ExtVariableTime.AsInteger(), 0, 9);
            642:
                Shown := Format(Pg.ExtVariableDateTime.AsInteger(), 0, 9);
            643:
                Shown := Format(Pg.ExtVariableGuid.AsInteger(), 0, 9);
            644:
                Shown := Format(Pg.ExtVariableDur.AsInteger(), 0, 9);
            645:
                Shown := Format(Pg.ExtVariableText.AsDecimal(), 0, 9);
            646:
                Shown := Format(Pg.ExtVariableCode.AsDecimal(), 0, 9);
            647:
                Shown := Format(Pg.ExtVariableInt.AsDecimal(), 0, 9);
            648:
                Shown := Format(Pg.ExtVariableOpt.AsDecimal(), 0, 9);
            649:
                Shown := Format(Pg.ExtVariableEnum.AsDecimal(), 0, 9);
            650:
                Shown := Format(Pg.ExtVariableDec.AsDecimal(), 0, 9);
            651:
                Shown := Format(Pg.ExtVariableBool.AsDecimal(), 0, 9);
            652:
                Shown := Format(Pg.ExtVariableDate.AsDecimal(), 0, 9);
            653:
                Shown := Format(Pg.ExtVariableBig.AsDecimal(), 0, 9);
            654:
                Shown := Format(Pg.ExtVariableTime.AsDecimal(), 0, 9);
            655:
                Shown := Format(Pg.ExtVariableDateTime.AsDecimal(), 0, 9);
            656:
                Shown := Format(Pg.ExtVariableGuid.AsDecimal(), 0, 9);
            657:
                Shown := Format(Pg.ExtVariableDur.AsDecimal(), 0, 9);
            658:
                Shown := Format(Pg.ExtVariableText.AsBoolean(), 0, 9);
            659:
                Shown := Format(Pg.ExtVariableCode.AsBoolean(), 0, 9);
            660:
                Shown := Format(Pg.ExtVariableInt.AsBoolean(), 0, 9);
            661:
                Shown := Format(Pg.ExtVariableOpt.AsBoolean(), 0, 9);
            662:
                Shown := Format(Pg.ExtVariableEnum.AsBoolean(), 0, 9);
            663:
                Shown := Format(Pg.ExtVariableDec.AsBoolean(), 0, 9);
            664:
                Shown := Format(Pg.ExtVariableBool.AsBoolean(), 0, 9);
            665:
                Shown := Format(Pg.ExtVariableDate.AsBoolean(), 0, 9);
            666:
                Shown := Format(Pg.ExtVariableBig.AsBoolean(), 0, 9);
            667:
                Shown := Format(Pg.ExtVariableTime.AsBoolean(), 0, 9);
            668:
                Shown := Format(Pg.ExtVariableDateTime.AsBoolean(), 0, 9);
            669:
                Shown := Format(Pg.ExtVariableGuid.AsBoolean(), 0, 9);
            670:
                Shown := Format(Pg.ExtVariableDur.AsBoolean(), 0, 9);
            671:
                Shown := Format(Pg.ExtVariableText.AsDate(), 0, 9);
            672:
                Shown := Format(Pg.ExtVariableCode.AsDate(), 0, 9);
            673:
                Shown := Format(Pg.ExtVariableInt.AsDate(), 0, 9);
            674:
                Shown := Format(Pg.ExtVariableOpt.AsDate(), 0, 9);
            675:
                Shown := Format(Pg.ExtVariableEnum.AsDate(), 0, 9);
            676:
                Shown := Format(Pg.ExtVariableDec.AsDate(), 0, 9);
            677:
                Shown := Format(Pg.ExtVariableBool.AsDate(), 0, 9);
            678:
                Shown := Format(Pg.ExtVariableDate.AsDate(), 0, 9);
            679:
                Shown := Format(Pg.ExtVariableBig.AsDate(), 0, 9);
            680:
                Shown := Format(Pg.ExtVariableTime.AsDate(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure Try18(var Pg: TestPage "TP Cue Read Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            681:
                Shown := Format(Pg.ExtVariableDateTime.AsDate(), 0, 9);
            682:
                Shown := Format(Pg.ExtVariableGuid.AsDate(), 0, 9);
            683:
                Shown := Format(Pg.ExtVariableDur.AsDate(), 0, 9);
            684:
                Shown := Format(Pg.ExtVariableText.AsTime(), 0, 9);
            685:
                Shown := Format(Pg.ExtVariableCode.AsTime(), 0, 9);
            686:
                Shown := Format(Pg.ExtVariableInt.AsTime(), 0, 9);
            687:
                Shown := Format(Pg.ExtVariableOpt.AsTime(), 0, 9);
            688:
                Shown := Format(Pg.ExtVariableEnum.AsTime(), 0, 9);
            689:
                Shown := Format(Pg.ExtVariableDec.AsTime(), 0, 9);
            690:
                Shown := Format(Pg.ExtVariableBool.AsTime(), 0, 9);
            691:
                Shown := Format(Pg.ExtVariableDate.AsTime(), 0, 9);
            692:
                Shown := Format(Pg.ExtVariableBig.AsTime(), 0, 9);
            693:
                Shown := Format(Pg.ExtVariableTime.AsTime(), 0, 9);
            694:
                Shown := Format(Pg.ExtVariableDateTime.AsTime(), 0, 9);
            695:
                Shown := Format(Pg.ExtVariableGuid.AsTime(), 0, 9);
            696:
                Shown := Format(Pg.ExtVariableDur.AsTime(), 0, 9);
            697:
                Pg.ExtVariableInt.AssertEquals('0');
            698:
                Pg.ExtVariableInt.AssertEquals('1');
            699:
                Pg.ExtVariableInt.AssertEquals(1);
            700:
                Pg.ExtVariableInt.AssertEquals('');
            701:
                Pg.ExtVariableOpt.AssertEquals('0');
            702:
                Pg.ExtVariableOpt.AssertEquals('1');
            703:
                Pg.ExtVariableOpt.AssertEquals(1);
            704:
                Pg.ExtVariableOpt.AssertEquals('');
            705:
                Pg.ExtVariableOpt.AssertEquals('One');
            706:
                Pg.ExtVariableEnum.AssertEquals('0');
            707:
                Pg.ExtVariableEnum.AssertEquals('1');
            708:
                Pg.ExtVariableEnum.AssertEquals(1);
            709:
                Pg.ExtVariableEnum.AssertEquals('');
            710:
                Pg.ExtVariableEnum.AssertEquals('One');
            711:
                Pg.ExtVariableDec.AssertEquals('0');
            712:
                Pg.ExtVariableDec.AssertEquals(1.5);
            713:
                Pg.ExtVariableText.AssertEquals('0');
            714:
                Pg.ExtVariableText.AssertEquals('Alpha');
            715:
                Pg.ExtVariableText.AssertEquals(0);
            716:
                Pg.ExtVariableText.AssertEquals(false);
            717:
                Pg.ExtVariableCode.AssertEquals('0');
            718:
                Pg.ExtVariableCode.AssertEquals('BETA');
            719:
                Pg.ExtVariableCode.AssertEquals(0);
            720:
                Pg.ExtVariableCode.AssertEquals(false);
        end;
    end;

    [TryFunction]
    local procedure Try19(var Pg: TestPage "TP Cue Read Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            721:
                Pg.ExtVariableBool.AssertEquals('0');
            722:
                Pg.ExtVariableBool.AssertEquals('Yes');
            723:
                Pg.ExtVariableDate.AssertEquals('0');
            724:
                Pg.ExtVariableBig.AssertEquals('0');
            725:
                Pg.ExtVariableTime.AssertEquals('0');
            726:
                Pg.ExtVariableDateTime.AssertEquals('0');
            727:
                Pg.ExtVariableGuid.AssertEquals('0');
            728:
                Pg.ExtVariableDur.AssertEquals('0');
            729:
                Shown := Pg.ExtVariableInt.Value();
            730:
                Pg.ExtVariableInt.AssertEquals('999+');
            731:
                Pg.ExtVariableInt.AssertEquals('1000');
            732:
                Pg.ExtVariableInt.AssertEquals(1000);
            733:
                Shown := Pg.ExtVariableOpt.Value();
            734:
                Pg.ExtVariableOpt.AssertEquals('999+');
            735:
                Pg.ExtVariableOpt.AssertEquals('1000');
            736:
                Pg.ExtVariableOpt.AssertEquals(1000);
            737:
                Shown := Pg.ExtVariableEnum.Value();
            738:
                Pg.ExtVariableEnum.AssertEquals('999+');
            739:
                Pg.ExtVariableEnum.AssertEquals('1000');
            740:
                Pg.ExtVariableEnum.AssertEquals(1000);
            741:
                Shown := Pg.VariableText.Value();
            742:
                Shown := Pg.VariableCode.Value();
            743:
                Shown := Pg.VariableDec.Value();
            744:
                Shown := Pg.VariableBool.Value();
            745:
                Shown := Pg.VariableDate.Value();
            746:
                Shown := Pg.VariableBig.Value();
            747:
                Shown := Pg.VariableTime.Value();
            748:
                Shown := Pg.VariableDateTime.Value();
            749:
                Shown := Pg.VariableGuid.Value();
            750:
                Shown := Pg.VariableDur.Value();
            751:
                Pg.VariableText.AssertEquals('');
            752:
                Pg.VariableText.AssertEquals(1000);
            753:
                Pg.VariableCode.AssertEquals('');
            754:
                Pg.VariableDec.AssertEquals('');
            755:
                Pg.VariableBool.AssertEquals('');
            756:
                Pg.VariableDate.AssertEquals('');
            757:
                Pg.VariableBig.AssertEquals('');
            758:
                Pg.VariableTime.AssertEquals('');
            759:
                Pg.VariableDateTime.AssertEquals('');
            760:
                Pg.VariableGuid.AssertEquals('');
        end;
    end;

    [TryFunction]
    local procedure Try20(var Pg: TestPage "TP Cue Read Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            761:
                Pg.VariableDur.AssertEquals('');
            762:
                Pg.VariableDec.AssertEquals(1000);
            763:
                Shown := Pg.ExpressionText.Value();
            764:
                Shown := Pg.ExpressionCode.Value();
            765:
                Shown := Pg.ExpressionDec.Value();
            766:
                Shown := Pg.ExpressionBool.Value();
            767:
                Shown := Pg.ExpressionDate.Value();
            768:
                Shown := Pg.ExpressionBig.Value();
            769:
                Shown := Pg.ExpressionTime.Value();
            770:
                Shown := Pg.ExpressionDateTime.Value();
            771:
                Shown := Pg.ExpressionGuid.Value();
            772:
                Shown := Pg.ExpressionDur.Value();
            773:
                Pg.ExpressionText.AssertEquals('');
            774:
                Pg.ExpressionText.AssertEquals(1000);
            775:
                Pg.ExpressionCode.AssertEquals('');
            776:
                Pg.ExpressionDec.AssertEquals('');
            777:
                Pg.ExpressionBool.AssertEquals('');
            778:
                Pg.ExpressionDate.AssertEquals('');
            779:
                Pg.ExpressionBig.AssertEquals('');
            780:
                Pg.ExpressionTime.AssertEquals('');
            781:
                Pg.ExpressionDateTime.AssertEquals('');
            782:
                Pg.ExpressionGuid.AssertEquals('');
            783:
                Pg.ExpressionDur.AssertEquals('');
            784:
                Pg.ExpressionDec.AssertEquals(1000);
            785:
                Shown := Pg.FlowFieldText.Value();
            786:
                Shown := Pg.FlowFieldCode.Value();
            787:
                Shown := Pg.FlowFieldDec.Value();
            788:
                Shown := Pg.FlowFieldBool.Value();
            789:
                Shown := Pg.FlowFieldDate.Value();
            790:
                Shown := Pg.FlowFieldBig.Value();
            791:
                Shown := Pg.FlowFieldTime.Value();
            792:
                Shown := Pg.FlowFieldDateTime.Value();
            793:
                Shown := Pg.FlowFieldGuid.Value();
            794:
                Shown := Pg.FlowFieldDur.Value();
            795:
                Pg.FlowFieldText.AssertEquals('');
            796:
                Pg.FlowFieldText.AssertEquals(1000);
            797:
                Pg.FlowFieldCode.AssertEquals('');
            798:
                Pg.FlowFieldDec.AssertEquals('');
            799:
                Pg.FlowFieldBool.AssertEquals('');
            800:
                Pg.FlowFieldDate.AssertEquals('');
        end;
    end;

    [TryFunction]
    local procedure Try21(var Pg: TestPage "TP Cue Read Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            801:
                Pg.FlowFieldBig.AssertEquals('');
            802:
                Pg.FlowFieldTime.AssertEquals('');
            803:
                Pg.FlowFieldDateTime.AssertEquals('');
            804:
                Pg.FlowFieldGuid.AssertEquals('');
            805:
                Pg.FlowFieldDur.AssertEquals('');
            806:
                Pg.FlowFieldDec.AssertEquals(1000);
            807:
                Shown := Pg.HideValueText.Value();
            808:
                Shown := Pg.HideValueCode.Value();
            809:
                Shown := Pg.HideValueDec.Value();
            810:
                Shown := Pg.HideValueBool.Value();
            811:
                Shown := Pg.HideValueDate.Value();
            812:
                Shown := Pg.HideValueBig.Value();
            813:
                Shown := Pg.HideValueTime.Value();
            814:
                Shown := Pg.HideValueDateTime.Value();
            815:
                Shown := Pg.HideValueGuid.Value();
            816:
                Shown := Pg.HideValueDur.Value();
            817:
                Pg.HideValueText.AssertEquals('');
            818:
                Pg.HideValueText.AssertEquals(1000);
            819:
                Pg.HideValueCode.AssertEquals('');
            820:
                Pg.HideValueDec.AssertEquals('');
            821:
                Pg.HideValueBool.AssertEquals('');
            822:
                Pg.HideValueDate.AssertEquals('');
            823:
                Pg.HideValueBig.AssertEquals('');
            824:
                Pg.HideValueTime.AssertEquals('');
            825:
                Pg.HideValueDateTime.AssertEquals('');
            826:
                Pg.HideValueGuid.AssertEquals('');
            827:
                Pg.HideValueDur.AssertEquals('');
            828:
                Pg.HideValueDec.AssertEquals(1000);
            829:
                Shown := Pg.FormatDec.Value();
            830:
                Shown := Pg.FormatBig.Value();
            831:
                Pg.FormatDec.AssertEquals('');
            832:
                Pg.FormatBig.AssertEquals('');
            833:
                Pg.FormatDec.AssertEquals(1000);
            834:
                Shown := Pg.FormatDecPlaces.Value();
            835:
                Pg.FormatDecPlaces.AssertEquals('');
            836:
                Pg.FormatDecPlaces.AssertEquals(1000);
            837:
                Shown := Pg.ExtFieldText.Value();
            838:
                Shown := Pg.ExtFieldCode.Value();
            839:
                Shown := Pg.ExtFieldDec.Value();
            840:
                Shown := Pg.ExtFieldBool.Value();
        end;
    end;

    [TryFunction]
    local procedure Try22(var Pg: TestPage "TP Cue Read Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            841:
                Shown := Pg.ExtFieldDate.Value();
            842:
                Shown := Pg.ExtFieldBig.Value();
            843:
                Shown := Pg.ExtFieldTime.Value();
            844:
                Shown := Pg.ExtFieldDateTime.Value();
            845:
                Shown := Pg.ExtFieldGuid.Value();
            846:
                Shown := Pg.ExtFieldDur.Value();
            847:
                Pg.ExtFieldText.AssertEquals('');
            848:
                Pg.ExtFieldText.AssertEquals(1000);
            849:
                Pg.ExtFieldCode.AssertEquals('');
            850:
                Pg.ExtFieldDec.AssertEquals('');
            851:
                Pg.ExtFieldBool.AssertEquals('');
            852:
                Pg.ExtFieldDate.AssertEquals('');
            853:
                Pg.ExtFieldBig.AssertEquals('');
            854:
                Pg.ExtFieldTime.AssertEquals('');
            855:
                Pg.ExtFieldDateTime.AssertEquals('');
            856:
                Pg.ExtFieldGuid.AssertEquals('');
            857:
                Pg.ExtFieldDur.AssertEquals('');
            858:
                Pg.ExtFieldDec.AssertEquals(1000);
            859:
                Shown := Pg.ExtVariableText.Value();
            860:
                Shown := Pg.ExtVariableCode.Value();
            861:
                Shown := Pg.ExtVariableDec.Value();
            862:
                Shown := Pg.ExtVariableBool.Value();
            863:
                Shown := Pg.ExtVariableDate.Value();
            864:
                Shown := Pg.ExtVariableBig.Value();
            865:
                Shown := Pg.ExtVariableTime.Value();
            866:
                Shown := Pg.ExtVariableDateTime.Value();
            867:
                Shown := Pg.ExtVariableGuid.Value();
            868:
                Shown := Pg.ExtVariableDur.Value();
            869:
                Pg.ExtVariableText.AssertEquals('');
            870:
                Pg.ExtVariableText.AssertEquals(1000);
            871:
                Pg.ExtVariableCode.AssertEquals('');
            872:
                Pg.ExtVariableDec.AssertEquals('');
            873:
                Pg.ExtVariableBool.AssertEquals('');
            874:
                Pg.ExtVariableDate.AssertEquals('');
            875:
                Pg.ExtVariableBig.AssertEquals('');
            876:
                Pg.ExtVariableTime.AssertEquals('');
            877:
                Pg.ExtVariableDateTime.AssertEquals('');
            878:
                Pg.ExtVariableGuid.AssertEquals('');
            879:
                Pg.ExtVariableDur.AssertEquals('');
            880:
                Pg.ExtVariableDec.AssertEquals(1000);
        end;
    end;

    [TryFunction]
    local procedure Try23(var Pg: TestPage "TP Cue Read Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            881:
                Shown := Pg.OpenVariableText.Value();
            882:
                Shown := Format(Pg.OpenVariableText.AsInteger(), 0, 9);
            883:
                Shown := Format(Pg.OpenVariableText.AsBoolean(), 0, 9);
            884:
                Shown := Pg.OpenVariableCode.Value();
            885:
                Shown := Format(Pg.OpenVariableCode.AsInteger(), 0, 9);
            886:
                Shown := Format(Pg.OpenVariableCode.AsBoolean(), 0, 9);
            887:
                Shown := Pg.OpenVariableInt.Value();
            888:
                Shown := Format(Pg.OpenVariableInt.AsInteger(), 0, 9);
            889:
                Shown := Format(Pg.OpenVariableInt.AsBoolean(), 0, 9);
            890:
                Shown := Pg.OpenVariableOpt.Value();
            891:
                Shown := Format(Pg.OpenVariableOpt.AsInteger(), 0, 9);
            892:
                Shown := Format(Pg.OpenVariableOpt.AsBoolean(), 0, 9);
            893:
                Shown := Pg.OpenVariableEnum.Value();
            894:
                Shown := Format(Pg.OpenVariableEnum.AsInteger(), 0, 9);
            895:
                Shown := Format(Pg.OpenVariableEnum.AsBoolean(), 0, 9);
            896:
                Shown := Pg.OpenVariableDec.Value();
            897:
                Shown := Format(Pg.OpenVariableDec.AsInteger(), 0, 9);
            898:
                Shown := Format(Pg.OpenVariableDec.AsBoolean(), 0, 9);
            899:
                Shown := Pg.OpenVariableBool.Value();
            900:
                Shown := Format(Pg.OpenVariableBool.AsInteger(), 0, 9);
            901:
                Shown := Format(Pg.OpenVariableBool.AsBoolean(), 0, 9);
            902:
                Shown := Pg.OpenVariableDate.Value();
            903:
                Shown := Format(Pg.OpenVariableDate.AsInteger(), 0, 9);
            904:
                Shown := Format(Pg.OpenVariableDate.AsBoolean(), 0, 9);
            905:
                Shown := Pg.OpenVariableBig.Value();
            906:
                Shown := Format(Pg.OpenVariableBig.AsInteger(), 0, 9);
            907:
                Shown := Format(Pg.OpenVariableBig.AsBoolean(), 0, 9);
            908:
                Shown := Pg.OpenVariableTime.Value();
            909:
                Shown := Format(Pg.OpenVariableTime.AsInteger(), 0, 9);
            910:
                Shown := Format(Pg.OpenVariableTime.AsBoolean(), 0, 9);
            911:
                Shown := Pg.OpenVariableDateTime.Value();
            912:
                Shown := Format(Pg.OpenVariableDateTime.AsInteger(), 0, 9);
            913:
                Shown := Format(Pg.OpenVariableDateTime.AsBoolean(), 0, 9);
            914:
                Shown := Pg.OpenVariableGuid.Value();
            915:
                Shown := Format(Pg.OpenVariableGuid.AsInteger(), 0, 9);
            916:
                Shown := Format(Pg.OpenVariableGuid.AsBoolean(), 0, 9);
            917:
                Shown := Pg.OpenVariableDur.Value();
            918:
                Shown := Format(Pg.OpenVariableDur.AsInteger(), 0, 9);
            919:
                Shown := Format(Pg.OpenVariableDur.AsBoolean(), 0, 9);
            920:
                Shown := Format(Pg.OpenVariableText.AsDecimal(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure Try24(var Pg: TestPage "TP Cue Read Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            921:
                Shown := Format(Pg.OpenVariableText.AsDate(), 0, 9);
            922:
                Shown := Format(Pg.OpenVariableText.AsTime(), 0, 9);
            923:
                Shown := Format(Pg.OpenVariableCode.AsDecimal(), 0, 9);
            924:
                Shown := Format(Pg.OpenVariableCode.AsDate(), 0, 9);
            925:
                Shown := Format(Pg.OpenVariableCode.AsTime(), 0, 9);
            926:
                Shown := Format(Pg.OpenVariableInt.AsDecimal(), 0, 9);
            927:
                Shown := Format(Pg.OpenVariableInt.AsDate(), 0, 9);
            928:
                Shown := Format(Pg.OpenVariableInt.AsTime(), 0, 9);
            929:
                Shown := Format(Pg.OpenVariableOpt.AsDecimal(), 0, 9);
            930:
                Shown := Format(Pg.OpenVariableOpt.AsDate(), 0, 9);
            931:
                Shown := Format(Pg.OpenVariableOpt.AsTime(), 0, 9);
            932:
                Shown := Format(Pg.OpenVariableEnum.AsDecimal(), 0, 9);
            933:
                Shown := Format(Pg.OpenVariableEnum.AsDate(), 0, 9);
            934:
                Shown := Format(Pg.OpenVariableEnum.AsTime(), 0, 9);
            935:
                Shown := Format(Pg.OpenVariableDec.AsDecimal(), 0, 9);
            936:
                Shown := Format(Pg.OpenVariableDec.AsDate(), 0, 9);
            937:
                Shown := Format(Pg.OpenVariableDec.AsTime(), 0, 9);
            938:
                Shown := Format(Pg.OpenVariableBool.AsDecimal(), 0, 9);
            939:
                Shown := Format(Pg.OpenVariableBool.AsDate(), 0, 9);
            940:
                Shown := Format(Pg.OpenVariableBool.AsTime(), 0, 9);
            941:
                Shown := Format(Pg.OpenVariableDate.AsDecimal(), 0, 9);
            942:
                Shown := Format(Pg.OpenVariableDate.AsDate(), 0, 9);
            943:
                Shown := Format(Pg.OpenVariableDate.AsTime(), 0, 9);
            944:
                Shown := Format(Pg.OpenVariableBig.AsDecimal(), 0, 9);
            945:
                Shown := Format(Pg.OpenVariableBig.AsDate(), 0, 9);
            946:
                Shown := Format(Pg.OpenVariableBig.AsTime(), 0, 9);
            947:
                Shown := Format(Pg.OpenVariableTime.AsDecimal(), 0, 9);
            948:
                Shown := Format(Pg.OpenVariableTime.AsDate(), 0, 9);
            949:
                Shown := Format(Pg.OpenVariableTime.AsTime(), 0, 9);
            950:
                Shown := Format(Pg.OpenVariableDateTime.AsDecimal(), 0, 9);
            951:
                Shown := Format(Pg.OpenVariableDateTime.AsDate(), 0, 9);
            952:
                Shown := Format(Pg.OpenVariableDateTime.AsTime(), 0, 9);
            953:
                Shown := Format(Pg.OpenVariableGuid.AsDecimal(), 0, 9);
            954:
                Shown := Format(Pg.OpenVariableGuid.AsDate(), 0, 9);
            955:
                Shown := Format(Pg.OpenVariableGuid.AsTime(), 0, 9);
            956:
                Shown := Format(Pg.OpenVariableDur.AsDecimal(), 0, 9);
            957:
                Shown := Format(Pg.OpenVariableDur.AsDate(), 0, 9);
            958:
                Shown := Format(Pg.OpenVariableDur.AsTime(), 0, 9);
            959:
                Pg.OpenVariableText.AssertEquals('0');
            960:
                Pg.OpenVariableText.AssertEquals('');
        end;
    end;

    [TryFunction]
    local procedure Try25(var Pg: TestPage "TP Cue Read Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            961:
                Pg.OpenVariableText.AssertEquals(1000);
            962:
                Pg.OpenVariableCode.AssertEquals('0');
            963:
                Pg.OpenVariableCode.AssertEquals('');
            964:
                Pg.OpenVariableInt.AssertEquals('0');
            965:
                Pg.OpenVariableInt.AssertEquals('');
            966:
                Pg.OpenVariableOpt.AssertEquals('0');
            967:
                Pg.OpenVariableOpt.AssertEquals('');
            968:
                Pg.OpenVariableEnum.AssertEquals('0');
            969:
                Pg.OpenVariableEnum.AssertEquals('');
            970:
                Pg.OpenVariableDec.AssertEquals('0');
            971:
                Pg.OpenVariableDec.AssertEquals('');
            972:
                Pg.OpenVariableBool.AssertEquals('0');
            973:
                Pg.OpenVariableBool.AssertEquals('');
            974:
                Pg.OpenVariableDate.AssertEquals('0');
            975:
                Pg.OpenVariableDate.AssertEquals('');
            976:
                Pg.OpenVariableBig.AssertEquals('0');
            977:
                Pg.OpenVariableBig.AssertEquals('');
            978:
                Pg.OpenVariableTime.AssertEquals('0');
            979:
                Pg.OpenVariableTime.AssertEquals('');
            980:
                Pg.OpenVariableDateTime.AssertEquals('0');
            981:
                Pg.OpenVariableDateTime.AssertEquals('');
            982:
                Pg.OpenVariableGuid.AssertEquals('0');
            983:
                Pg.OpenVariableGuid.AssertEquals('');
            984:
                Pg.OpenVariableDur.AssertEquals('0');
            985:
                Pg.OpenVariableDur.AssertEquals('');
            986:
                Pg.OpenVariableInt.AssertEquals(1000);
            987:
                Pg.OpenVariableOpt.AssertEquals(1000);
            988:
                Pg.OpenVariableDec.AssertEquals(1000);
            989:
                Shown := Pg.OpenExpressionText.Value();
            990:
                Shown := Format(Pg.OpenExpressionText.AsInteger(), 0, 9);
            991:
                Shown := Format(Pg.OpenExpressionText.AsBoolean(), 0, 9);
            992:
                Shown := Pg.OpenExpressionCode.Value();
            993:
                Shown := Format(Pg.OpenExpressionCode.AsInteger(), 0, 9);
            994:
                Shown := Format(Pg.OpenExpressionCode.AsBoolean(), 0, 9);
            995:
                Shown := Pg.OpenExpressionInt.Value();
            996:
                Shown := Format(Pg.OpenExpressionInt.AsInteger(), 0, 9);
            997:
                Shown := Format(Pg.OpenExpressionInt.AsBoolean(), 0, 9);
            998:
                Shown := Pg.OpenExpressionOpt.Value();
            999:
                Shown := Format(Pg.OpenExpressionOpt.AsInteger(), 0, 9);
            1000:
                Shown := Format(Pg.OpenExpressionOpt.AsBoolean(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure Try26(var Pg: TestPage "TP Cue Read Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            1001:
                Shown := Pg.OpenExpressionEnum.Value();
            1002:
                Shown := Format(Pg.OpenExpressionEnum.AsInteger(), 0, 9);
            1003:
                Shown := Format(Pg.OpenExpressionEnum.AsBoolean(), 0, 9);
            1004:
                Shown := Pg.OpenExpressionDec.Value();
            1005:
                Shown := Format(Pg.OpenExpressionDec.AsInteger(), 0, 9);
            1006:
                Shown := Format(Pg.OpenExpressionDec.AsBoolean(), 0, 9);
            1007:
                Shown := Pg.OpenExpressionBool.Value();
            1008:
                Shown := Format(Pg.OpenExpressionBool.AsInteger(), 0, 9);
            1009:
                Shown := Format(Pg.OpenExpressionBool.AsBoolean(), 0, 9);
            1010:
                Shown := Pg.OpenExpressionDate.Value();
            1011:
                Shown := Format(Pg.OpenExpressionDate.AsInteger(), 0, 9);
            1012:
                Shown := Format(Pg.OpenExpressionDate.AsBoolean(), 0, 9);
            1013:
                Shown := Pg.OpenExpressionBig.Value();
            1014:
                Shown := Format(Pg.OpenExpressionBig.AsInteger(), 0, 9);
            1015:
                Shown := Format(Pg.OpenExpressionBig.AsBoolean(), 0, 9);
            1016:
                Shown := Pg.OpenExpressionTime.Value();
            1017:
                Shown := Format(Pg.OpenExpressionTime.AsInteger(), 0, 9);
            1018:
                Shown := Format(Pg.OpenExpressionTime.AsBoolean(), 0, 9);
            1019:
                Shown := Pg.OpenExpressionDateTime.Value();
            1020:
                Shown := Format(Pg.OpenExpressionDateTime.AsInteger(), 0, 9);
            1021:
                Shown := Format(Pg.OpenExpressionDateTime.AsBoolean(), 0, 9);
            1022:
                Shown := Pg.OpenExpressionGuid.Value();
            1023:
                Shown := Format(Pg.OpenExpressionGuid.AsInteger(), 0, 9);
            1024:
                Shown := Format(Pg.OpenExpressionGuid.AsBoolean(), 0, 9);
            1025:
                Shown := Pg.OpenExpressionDur.Value();
            1026:
                Shown := Format(Pg.OpenExpressionDur.AsInteger(), 0, 9);
            1027:
                Shown := Format(Pg.OpenExpressionDur.AsBoolean(), 0, 9);
            1028:
                Shown := Format(Pg.OpenExpressionText.AsDecimal(), 0, 9);
            1029:
                Shown := Format(Pg.OpenExpressionText.AsDate(), 0, 9);
            1030:
                Shown := Format(Pg.OpenExpressionText.AsTime(), 0, 9);
            1031:
                Shown := Format(Pg.OpenExpressionCode.AsDecimal(), 0, 9);
            1032:
                Shown := Format(Pg.OpenExpressionCode.AsDate(), 0, 9);
            1033:
                Shown := Format(Pg.OpenExpressionCode.AsTime(), 0, 9);
            1034:
                Shown := Format(Pg.OpenExpressionInt.AsDecimal(), 0, 9);
            1035:
                Shown := Format(Pg.OpenExpressionInt.AsDate(), 0, 9);
            1036:
                Shown := Format(Pg.OpenExpressionInt.AsTime(), 0, 9);
            1037:
                Shown := Format(Pg.OpenExpressionOpt.AsDecimal(), 0, 9);
            1038:
                Shown := Format(Pg.OpenExpressionOpt.AsDate(), 0, 9);
            1039:
                Shown := Format(Pg.OpenExpressionOpt.AsTime(), 0, 9);
            1040:
                Shown := Format(Pg.OpenExpressionEnum.AsDecimal(), 0, 9);
        end;
    end;

    [TryFunction]
    local procedure Try27(var Pg: TestPage "TP Cue Read Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            1041:
                Shown := Format(Pg.OpenExpressionEnum.AsDate(), 0, 9);
            1042:
                Shown := Format(Pg.OpenExpressionEnum.AsTime(), 0, 9);
            1043:
                Shown := Format(Pg.OpenExpressionDec.AsDecimal(), 0, 9);
            1044:
                Shown := Format(Pg.OpenExpressionDec.AsDate(), 0, 9);
            1045:
                Shown := Format(Pg.OpenExpressionDec.AsTime(), 0, 9);
            1046:
                Shown := Format(Pg.OpenExpressionBool.AsDecimal(), 0, 9);
            1047:
                Shown := Format(Pg.OpenExpressionBool.AsDate(), 0, 9);
            1048:
                Shown := Format(Pg.OpenExpressionBool.AsTime(), 0, 9);
            1049:
                Shown := Format(Pg.OpenExpressionDate.AsDecimal(), 0, 9);
            1050:
                Shown := Format(Pg.OpenExpressionDate.AsDate(), 0, 9);
            1051:
                Shown := Format(Pg.OpenExpressionDate.AsTime(), 0, 9);
            1052:
                Shown := Format(Pg.OpenExpressionBig.AsDecimal(), 0, 9);
            1053:
                Shown := Format(Pg.OpenExpressionBig.AsDate(), 0, 9);
            1054:
                Shown := Format(Pg.OpenExpressionBig.AsTime(), 0, 9);
            1055:
                Shown := Format(Pg.OpenExpressionTime.AsDecimal(), 0, 9);
            1056:
                Shown := Format(Pg.OpenExpressionTime.AsDate(), 0, 9);
            1057:
                Shown := Format(Pg.OpenExpressionTime.AsTime(), 0, 9);
            1058:
                Shown := Format(Pg.OpenExpressionDateTime.AsDecimal(), 0, 9);
            1059:
                Shown := Format(Pg.OpenExpressionDateTime.AsDate(), 0, 9);
            1060:
                Shown := Format(Pg.OpenExpressionDateTime.AsTime(), 0, 9);
            1061:
                Shown := Format(Pg.OpenExpressionGuid.AsDecimal(), 0, 9);
            1062:
                Shown := Format(Pg.OpenExpressionGuid.AsDate(), 0, 9);
            1063:
                Shown := Format(Pg.OpenExpressionGuid.AsTime(), 0, 9);
            1064:
                Shown := Format(Pg.OpenExpressionDur.AsDecimal(), 0, 9);
            1065:
                Shown := Format(Pg.OpenExpressionDur.AsDate(), 0, 9);
            1066:
                Shown := Format(Pg.OpenExpressionDur.AsTime(), 0, 9);
            1067:
                Pg.OpenExpressionText.AssertEquals('0');
            1068:
                Pg.OpenExpressionText.AssertEquals('');
            1069:
                Pg.OpenExpressionText.AssertEquals(1000);
            1070:
                Pg.OpenExpressionCode.AssertEquals('0');
            1071:
                Pg.OpenExpressionCode.AssertEquals('');
            1072:
                Pg.OpenExpressionInt.AssertEquals('0');
            1073:
                Pg.OpenExpressionInt.AssertEquals('');
            1074:
                Pg.OpenExpressionOpt.AssertEquals('0');
            1075:
                Pg.OpenExpressionOpt.AssertEquals('');
            1076:
                Pg.OpenExpressionEnum.AssertEquals('0');
            1077:
                Pg.OpenExpressionEnum.AssertEquals('');
            1078:
                Pg.OpenExpressionDec.AssertEquals('0');
            1079:
                Pg.OpenExpressionDec.AssertEquals('');
            1080:
                Pg.OpenExpressionBool.AssertEquals('0');
        end;
    end;

    [TryFunction]
    local procedure Try28(var Pg: TestPage "TP Cue Read Card"; Cell: Integer; var Shown: Text)
    begin
        Shown := 'equal';
        case Cell of
            1081:
                Pg.OpenExpressionBool.AssertEquals('');
            1082:
                Pg.OpenExpressionDate.AssertEquals('0');
            1083:
                Pg.OpenExpressionDate.AssertEquals('');
            1084:
                Pg.OpenExpressionBig.AssertEquals('0');
            1085:
                Pg.OpenExpressionBig.AssertEquals('');
            1086:
                Pg.OpenExpressionTime.AssertEquals('0');
            1087:
                Pg.OpenExpressionTime.AssertEquals('');
            1088:
                Pg.OpenExpressionDateTime.AssertEquals('0');
            1089:
                Pg.OpenExpressionDateTime.AssertEquals('');
            1090:
                Pg.OpenExpressionGuid.AssertEquals('0');
            1091:
                Pg.OpenExpressionGuid.AssertEquals('');
            1092:
                Pg.OpenExpressionDur.AssertEquals('0');
            1093:
                Pg.OpenExpressionDur.AssertEquals('');
            1094:
                Pg.OpenExpressionInt.AssertEquals(1000);
            1095:
                Pg.OpenExpressionOpt.AssertEquals(1000);
            1096:
                Pg.OpenExpressionDec.AssertEquals(1000);
        end;
    end;
}
