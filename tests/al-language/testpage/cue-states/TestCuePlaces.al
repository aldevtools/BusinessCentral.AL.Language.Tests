// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/
//   dev-itpro/developer/methods-auto/testfield/testfield-value-method (and AsInteger, AsDecimal, AsBoolean, AsDate, AsTime, AssertEquals)
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Assert; BC versions: 27.5+
//
// Area: Value, AsInteger, AsDecimal, AsBoolean, AsDate, AsTime and AssertEquals of a control in a plain and a wide cuegroup of each page kind
// opened as a TestPage of its own, for thirteen types, by what the control shows (a field, a variable, an expression, a FlowField, on a
// Card and a List also a field and a variable of a page extension), with HideValue and with number formats, and by the row the page shows.
// Result: the value and its type alone decide, on every page kind and for every source: an Integer and an ordinal show themselves or `999+`, a
// Decimal its decimal places, every other type 0. Without a row each holds 0; after a filter took the row a number holds the empty text.
// OpenNew shows no row on a NavigatePage, a StandardDialog and a ConfirmationDialog; a Worksheet has no OpenNew.
// local object: the page kinds, the sources and properties of the controls are what is under test
enum 70150 "TP Cue Place Kind"
{
    Extensible = false;

    value(0; Zero) { }
    value(1; One) { }
    value(1000; Long) { }
}

table 70150 "TP Cue Place Row"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; "Part No."; Code[20]) { }
        field(10; TextValue; Text[30]) { }
        field(11; CodeValue; Code[20]) { }
        field(12; IntValue; Integer) { }
        field(13; OptValue; Option) { OptionMembers = Zero,One; }
        field(14; EnumValue; Enum "TP Cue Place Kind") { }
        field(15; DecValue; Decimal) { }
        field(16; BoolValue; Boolean) { }
        field(17; DateValue; Date) { }
        field(18; BigValue; BigInteger) { }
        field(19; TimeValue; Time) { }
        field(20; DateTimeValue; DateTime) { }
        field(21; GuidValue; Guid) { }
        field(22; DurValue; Duration) { }
        field(30; IntBlank; Integer) { BlankNumbers = BlankPos; }
        field(40; TextFlow; Text[30]) { FieldClass = FlowField; CalcFormula = lookup("TP Cue Place Row".TextValue where("No." = field("No."))); }
        field(41; CodeFlow; Code[20]) { FieldClass = FlowField; CalcFormula = lookup("TP Cue Place Row".CodeValue where("No." = field("No."))); }
        field(42; IntFlow; Integer) { FieldClass = FlowField; CalcFormula = lookup("TP Cue Place Row".IntValue where("No." = field("No."))); }
        field(43; OptFlow; Option) { OptionMembers = Zero,One; FieldClass = FlowField; CalcFormula = lookup("TP Cue Place Row".OptValue where("No." = field("No."))); }
        field(44; EnumFlow; Enum "TP Cue Place Kind") { FieldClass = FlowField; CalcFormula = lookup("TP Cue Place Row".EnumValue where("No." = field("No."))); }
        field(45; DecFlow; Decimal) { FieldClass = FlowField; CalcFormula = lookup("TP Cue Place Row".DecValue where("No." = field("No."))); }
        field(46; BoolFlow; Boolean) { FieldClass = FlowField; CalcFormula = lookup("TP Cue Place Row".BoolValue where("No." = field("No."))); }
        field(47; DateFlow; Date) { FieldClass = FlowField; CalcFormula = lookup("TP Cue Place Row".DateValue where("No." = field("No."))); }
        field(48; BigFlow; BigInteger) { FieldClass = FlowField; CalcFormula = lookup("TP Cue Place Row".BigValue where("No." = field("No."))); }
        field(49; TimeFlow; Time) { FieldClass = FlowField; CalcFormula = lookup("TP Cue Place Row".TimeValue where("No." = field("No."))); }
        field(50; DateTimeFlow; DateTime) { FieldClass = FlowField; CalcFormula = lookup("TP Cue Place Row".DateTimeValue where("No." = field("No."))); }
        field(51; GuidFlow; Guid) { FieldClass = FlowField; CalcFormula = lookup("TP Cue Place Row".GuidValue where("No." = field("No."))); }
        field(52; DurFlow; Duration) { FieldClass = FlowField; CalcFormula = lookup("TP Cue Place Row".DurValue where("No." = field("No."))); }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

page 70102 "TP Cue In Card"
{
    PageType = Card;
    SourceTable = "TP Cue Place Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            cuegroup(PlainCues)
            {
                field(PFieldText; Rec.TextValue) { }
                field(PFieldCode; Rec.CodeValue) { }
                field(PFieldInt; Rec.IntValue) { }
                field(PFieldOpt; Rec.OptValue) { }
                field(PFieldEnum; Rec.EnumValue) { }
                field(PFieldDec; Rec.DecValue) { }
                field(PFieldBool; Rec.BoolValue) { }
                field(PFieldDate; Rec.DateValue) { }
                field(PFieldBig; Rec.BigValue) { }
                field(PFieldTime; Rec.TimeValue) { }
                field(PFieldDateTime; Rec.DateTimeValue) { }
                field(PFieldGuid; Rec.GuidValue) { }
                field(PFieldDur; Rec.DurValue) { }
                field(PVariableText; VarText) { }
                field(PVariableCode; VarCode) { }
                field(PVariableInt; VarInt) { }
                field(PVariableOpt; VarOpt) { }
                field(PVariableEnum; VarEnum) { }
                field(PVariableDec; VarDec) { }
                field(PVariableBool; VarBool) { }
                field(PVariableDate; VarDate) { }
                field(PVariableBig; VarBig) { }
                field(PVariableTime; VarTime) { }
                field(PVariableDateTime; VarDateTime) { }
                field(PVariableGuid; VarGuid) { }
                field(PVariableDur; VarDur) { }
                field(POpenedText; OpenedText) { }
                field(POpenedCode; OpenedCode) { }
                field(POpenedInt; OpenedInt) { }
                field(POpenedOpt; OpenedOpt) { }
                field(POpenedEnum; OpenedEnum) { }
                field(POpenedDec; OpenedDec) { }
                field(POpenedBool; OpenedBool) { }
                field(POpenedDate; OpenedDate) { }
                field(POpenedBig; OpenedBig) { }
                field(POpenedTime; OpenedTime) { }
                field(POpenedDateTime; OpenedDateTime) { }
                field(POpenedGuid; OpenedGuid) { }
                field(POpenedDur; OpenedDur) { }
                field(PExpressionText; TextOf()) { }
                field(PExpressionCode; CodeOf()) { }
                field(PExpressionInt; IntOf()) { }
                field(PExpressionOpt; OptOf()) { }
                field(PExpressionEnum; EnumOf()) { }
                field(PExpressionDec; DecOf()) { }
                field(PExpressionBool; BoolOf()) { }
                field(PExpressionDate; DateOf()) { }
                field(PExpressionBig; BigOf()) { }
                field(PExpressionTime; TimeOf()) { }
                field(PExpressionDateTime; DateTimeOf()) { }
                field(PExpressionGuid; GuidOf()) { }
                field(PExpressionDur; DurOf()) { }
                field(PFlowFieldText; Rec.TextFlow) { }
                field(PFlowFieldCode; Rec.CodeFlow) { }
                field(PFlowFieldInt; Rec.IntFlow) { }
                field(PFlowFieldOpt; Rec.OptFlow) { }
                field(PFlowFieldEnum; Rec.EnumFlow) { }
                field(PFlowFieldDec; Rec.DecFlow) { }
                field(PFlowFieldBool; Rec.BoolFlow) { }
                field(PFlowFieldDate; Rec.DateFlow) { }
                field(PFlowFieldBig; Rec.BigFlow) { }
                field(PFlowFieldTime; Rec.TimeFlow) { }
                field(PFlowFieldDateTime; Rec.DateTimeFlow) { }
                field(PFlowFieldGuid; Rec.GuidFlow) { }
                field(PFlowFieldDur; Rec.DurFlow) { }
                field(PHideValueText; Rec.TextValue) { HideValue = true; }
                field(PHideValueCode; Rec.CodeValue) { HideValue = true; }
                field(PHideValueInt; Rec.IntValue) { HideValue = true; }
                field(PHideValueOpt; Rec.OptValue) { HideValue = true; }
                field(PHideValueEnum; Rec.EnumValue) { HideValue = true; }
                field(PHideValueDec; Rec.DecValue) { HideValue = true; }
                field(PHideValueBool; Rec.BoolValue) { HideValue = true; }
                field(PHideValueDate; Rec.DateValue) { HideValue = true; }
                field(PHideValueBig; Rec.BigValue) { HideValue = true; }
                field(PHideValueTime; Rec.TimeValue) { HideValue = true; }
                field(PHideValueDateTime; Rec.DateTimeValue) { HideValue = true; }
                field(PHideValueGuid; Rec.GuidValue) { HideValue = true; }
                field(PHideValueDur; Rec.DurValue) { HideValue = true; }
                field(PFormatInt; Rec.IntValue) { BlankNumbers = BlankPos; }
                field(PFormatIntAuto; Rec.IntValue) { AutoFormatType = 11; AutoFormatExpression = '<Precision,1:1><Standard Format,0>'; }
                field(PFormatIntFld; Rec.IntBlank) { }
                field(PFormatOpt; Rec.OptValue) { BlankNumbers = BlankPos; }
                field(PFormatDec; Rec.DecValue) { BlankNumbers = BlankPos; }
                field(PFormatDecPlaces; Rec.DecValue) { DecimalPlaces = 3 : 3; }
                field(PFormatBig; Rec.BigValue) { BlankNumbers = BlankPos; }
            }
            cuegroup(WideCues)
            {
                CuegroupLayout = Wide;
                field(WFieldText; Rec.TextValue) { }
                field(WFieldCode; Rec.CodeValue) { }
                field(WFieldInt; Rec.IntValue) { }
                field(WFieldOpt; Rec.OptValue) { }
                field(WFieldEnum; Rec.EnumValue) { }
                field(WFieldDec; Rec.DecValue) { }
                field(WFieldBool; Rec.BoolValue) { }
                field(WFieldDate; Rec.DateValue) { }
                field(WFieldBig; Rec.BigValue) { }
                field(WFieldTime; Rec.TimeValue) { }
                field(WFieldDateTime; Rec.DateTimeValue) { }
                field(WFieldGuid; Rec.GuidValue) { }
                field(WFieldDur; Rec.DurValue) { }
                field(WVariableText; VarText) { }
                field(WVariableCode; VarCode) { }
                field(WVariableInt; VarInt) { }
                field(WVariableOpt; VarOpt) { }
                field(WVariableEnum; VarEnum) { }
                field(WVariableDec; VarDec) { }
                field(WVariableBool; VarBool) { }
                field(WVariableDate; VarDate) { }
                field(WVariableBig; VarBig) { }
                field(WVariableTime; VarTime) { }
                field(WVariableDateTime; VarDateTime) { }
                field(WVariableGuid; VarGuid) { }
                field(WVariableDur; VarDur) { }
                field(WOpenedText; OpenedText) { }
                field(WOpenedCode; OpenedCode) { }
                field(WOpenedInt; OpenedInt) { }
                field(WOpenedOpt; OpenedOpt) { }
                field(WOpenedEnum; OpenedEnum) { }
                field(WOpenedDec; OpenedDec) { }
                field(WOpenedBool; OpenedBool) { }
                field(WOpenedDate; OpenedDate) { }
                field(WOpenedBig; OpenedBig) { }
                field(WOpenedTime; OpenedTime) { }
                field(WOpenedDateTime; OpenedDateTime) { }
                field(WOpenedGuid; OpenedGuid) { }
                field(WOpenedDur; OpenedDur) { }
                field(WExpressionText; TextOf()) { }
                field(WExpressionCode; CodeOf()) { }
                field(WExpressionInt; IntOf()) { }
                field(WExpressionOpt; OptOf()) { }
                field(WExpressionEnum; EnumOf()) { }
                field(WExpressionDec; DecOf()) { }
                field(WExpressionBool; BoolOf()) { }
                field(WExpressionDate; DateOf()) { }
                field(WExpressionBig; BigOf()) { }
                field(WExpressionTime; TimeOf()) { }
                field(WExpressionDateTime; DateTimeOf()) { }
                field(WExpressionGuid; GuidOf()) { }
                field(WExpressionDur; DurOf()) { }
                field(WFlowFieldText; Rec.TextFlow) { }
                field(WFlowFieldCode; Rec.CodeFlow) { }
                field(WFlowFieldInt; Rec.IntFlow) { }
                field(WFlowFieldOpt; Rec.OptFlow) { }
                field(WFlowFieldEnum; Rec.EnumFlow) { }
                field(WFlowFieldDec; Rec.DecFlow) { }
                field(WFlowFieldBool; Rec.BoolFlow) { }
                field(WFlowFieldDate; Rec.DateFlow) { }
                field(WFlowFieldBig; Rec.BigFlow) { }
                field(WFlowFieldTime; Rec.TimeFlow) { }
                field(WFlowFieldDateTime; Rec.DateTimeFlow) { }
                field(WFlowFieldGuid; Rec.GuidFlow) { }
                field(WFlowFieldDur; Rec.DurFlow) { }
                field(WHideValueText; Rec.TextValue) { HideValue = true; }
                field(WHideValueCode; Rec.CodeValue) { HideValue = true; }
                field(WHideValueInt; Rec.IntValue) { HideValue = true; }
                field(WHideValueOpt; Rec.OptValue) { HideValue = true; }
                field(WHideValueEnum; Rec.EnumValue) { HideValue = true; }
                field(WHideValueDec; Rec.DecValue) { HideValue = true; }
                field(WHideValueBool; Rec.BoolValue) { HideValue = true; }
                field(WHideValueDate; Rec.DateValue) { HideValue = true; }
                field(WHideValueBig; Rec.BigValue) { HideValue = true; }
                field(WHideValueTime; Rec.TimeValue) { HideValue = true; }
                field(WHideValueDateTime; Rec.DateTimeValue) { HideValue = true; }
                field(WHideValueGuid; Rec.GuidValue) { HideValue = true; }
                field(WHideValueDur; Rec.DurValue) { HideValue = true; }
                field(WFormatInt; Rec.IntValue) { BlankNumbers = BlankPos; }
                field(WFormatIntAuto; Rec.IntValue) { AutoFormatType = 11; AutoFormatExpression = '<Precision,1:1><Standard Format,0>'; }
                field(WFormatIntFld; Rec.IntBlank) { }
                field(WFormatOpt; Rec.OptValue) { BlankNumbers = BlankPos; }
                field(WFormatDec; Rec.DecValue) { BlankNumbers = BlankPos; }
                field(WFormatDecPlaces; Rec.DecValue) { DecimalPlaces = 3 : 3; }
                field(WFormatBig; Rec.BigValue) { BlankNumbers = BlankPos; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        OpenedText := 'Alpha';
        OpenedCode := 'BETA';
        OpenedInt := 1000;
        OpenedOpt := OpenedOpt::One;
        OpenedEnum := OpenedEnum::One;
        OpenedDec := 1.5;
        OpenedBool := true;
        OpenedDate := 20260131D;
        OpenedBig := 77;
        OpenedTime := 101500T;
        OpenedDateTime := CreateDateTime(20260131D, 101500T);
        OpenedGuid := '{11111111-2222-3333-4444-555555555555}';
        OpenedDur := 60000;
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
        VarText, OpenedText: Text[30];
        VarCode, OpenedCode: Code[20];
        VarInt, OpenedInt: Integer;
        VarOpt, OpenedOpt: Option Zero,One;
        VarEnum, OpenedEnum: Enum "TP Cue Place Kind";
        VarDec, OpenedDec: Decimal;
        VarBool, OpenedBool: Boolean;
        VarDate, OpenedDate: Date;
        VarBig, OpenedBig: BigInteger;
        VarTime, OpenedTime: Time;
        VarDateTime, OpenedDateTime: DateTime;
        VarGuid, OpenedGuid: Guid;
        VarDur, OpenedDur: Duration;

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

    local procedure EnumOf(): Enum "TP Cue Place Kind"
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

page 70103 "TP Cue In List"
{
    PageType = List;
    SourceTable = "TP Cue Place Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            cuegroup(PlainCues)
            {
                field(PFieldText; Rec.TextValue) { }
                field(PFieldCode; Rec.CodeValue) { }
                field(PFieldInt; Rec.IntValue) { }
                field(PFieldOpt; Rec.OptValue) { }
                field(PFieldEnum; Rec.EnumValue) { }
                field(PFieldDec; Rec.DecValue) { }
                field(PFieldBool; Rec.BoolValue) { }
                field(PFieldDate; Rec.DateValue) { }
                field(PFieldBig; Rec.BigValue) { }
                field(PFieldTime; Rec.TimeValue) { }
                field(PFieldDateTime; Rec.DateTimeValue) { }
                field(PFieldGuid; Rec.GuidValue) { }
                field(PFieldDur; Rec.DurValue) { }
                field(PVariableText; VarText) { }
                field(PVariableCode; VarCode) { }
                field(PVariableInt; VarInt) { }
                field(PVariableOpt; VarOpt) { }
                field(PVariableEnum; VarEnum) { }
                field(PVariableDec; VarDec) { }
                field(PVariableBool; VarBool) { }
                field(PVariableDate; VarDate) { }
                field(PVariableBig; VarBig) { }
                field(PVariableTime; VarTime) { }
                field(PVariableDateTime; VarDateTime) { }
                field(PVariableGuid; VarGuid) { }
                field(PVariableDur; VarDur) { }
                field(POpenedText; OpenedText) { }
                field(POpenedCode; OpenedCode) { }
                field(POpenedInt; OpenedInt) { }
                field(POpenedOpt; OpenedOpt) { }
                field(POpenedEnum; OpenedEnum) { }
                field(POpenedDec; OpenedDec) { }
                field(POpenedBool; OpenedBool) { }
                field(POpenedDate; OpenedDate) { }
                field(POpenedBig; OpenedBig) { }
                field(POpenedTime; OpenedTime) { }
                field(POpenedDateTime; OpenedDateTime) { }
                field(POpenedGuid; OpenedGuid) { }
                field(POpenedDur; OpenedDur) { }
                field(PExpressionText; TextOf()) { }
                field(PExpressionCode; CodeOf()) { }
                field(PExpressionInt; IntOf()) { }
                field(PExpressionOpt; OptOf()) { }
                field(PExpressionEnum; EnumOf()) { }
                field(PExpressionDec; DecOf()) { }
                field(PExpressionBool; BoolOf()) { }
                field(PExpressionDate; DateOf()) { }
                field(PExpressionBig; BigOf()) { }
                field(PExpressionTime; TimeOf()) { }
                field(PExpressionDateTime; DateTimeOf()) { }
                field(PExpressionGuid; GuidOf()) { }
                field(PExpressionDur; DurOf()) { }
                field(PFlowFieldText; Rec.TextFlow) { }
                field(PFlowFieldCode; Rec.CodeFlow) { }
                field(PFlowFieldInt; Rec.IntFlow) { }
                field(PFlowFieldOpt; Rec.OptFlow) { }
                field(PFlowFieldEnum; Rec.EnumFlow) { }
                field(PFlowFieldDec; Rec.DecFlow) { }
                field(PFlowFieldBool; Rec.BoolFlow) { }
                field(PFlowFieldDate; Rec.DateFlow) { }
                field(PFlowFieldBig; Rec.BigFlow) { }
                field(PFlowFieldTime; Rec.TimeFlow) { }
                field(PFlowFieldDateTime; Rec.DateTimeFlow) { }
                field(PFlowFieldGuid; Rec.GuidFlow) { }
                field(PFlowFieldDur; Rec.DurFlow) { }
                field(PHideValueText; Rec.TextValue) { HideValue = true; }
                field(PHideValueCode; Rec.CodeValue) { HideValue = true; }
                field(PHideValueInt; Rec.IntValue) { HideValue = true; }
                field(PHideValueOpt; Rec.OptValue) { HideValue = true; }
                field(PHideValueEnum; Rec.EnumValue) { HideValue = true; }
                field(PHideValueDec; Rec.DecValue) { HideValue = true; }
                field(PHideValueBool; Rec.BoolValue) { HideValue = true; }
                field(PHideValueDate; Rec.DateValue) { HideValue = true; }
                field(PHideValueBig; Rec.BigValue) { HideValue = true; }
                field(PHideValueTime; Rec.TimeValue) { HideValue = true; }
                field(PHideValueDateTime; Rec.DateTimeValue) { HideValue = true; }
                field(PHideValueGuid; Rec.GuidValue) { HideValue = true; }
                field(PHideValueDur; Rec.DurValue) { HideValue = true; }
                field(PFormatInt; Rec.IntValue) { BlankNumbers = BlankPos; }
                field(PFormatIntAuto; Rec.IntValue) { AutoFormatType = 11; AutoFormatExpression = '<Precision,1:1><Standard Format,0>'; }
                field(PFormatIntFld; Rec.IntBlank) { }
                field(PFormatOpt; Rec.OptValue) { BlankNumbers = BlankPos; }
                field(PFormatDec; Rec.DecValue) { BlankNumbers = BlankPos; }
                field(PFormatDecPlaces; Rec.DecValue) { DecimalPlaces = 3 : 3; }
                field(PFormatBig; Rec.BigValue) { BlankNumbers = BlankPos; }
            }
            cuegroup(WideCues)
            {
                CuegroupLayout = Wide;
                field(WFieldText; Rec.TextValue) { }
                field(WFieldCode; Rec.CodeValue) { }
                field(WFieldInt; Rec.IntValue) { }
                field(WFieldOpt; Rec.OptValue) { }
                field(WFieldEnum; Rec.EnumValue) { }
                field(WFieldDec; Rec.DecValue) { }
                field(WFieldBool; Rec.BoolValue) { }
                field(WFieldDate; Rec.DateValue) { }
                field(WFieldBig; Rec.BigValue) { }
                field(WFieldTime; Rec.TimeValue) { }
                field(WFieldDateTime; Rec.DateTimeValue) { }
                field(WFieldGuid; Rec.GuidValue) { }
                field(WFieldDur; Rec.DurValue) { }
                field(WVariableText; VarText) { }
                field(WVariableCode; VarCode) { }
                field(WVariableInt; VarInt) { }
                field(WVariableOpt; VarOpt) { }
                field(WVariableEnum; VarEnum) { }
                field(WVariableDec; VarDec) { }
                field(WVariableBool; VarBool) { }
                field(WVariableDate; VarDate) { }
                field(WVariableBig; VarBig) { }
                field(WVariableTime; VarTime) { }
                field(WVariableDateTime; VarDateTime) { }
                field(WVariableGuid; VarGuid) { }
                field(WVariableDur; VarDur) { }
                field(WOpenedText; OpenedText) { }
                field(WOpenedCode; OpenedCode) { }
                field(WOpenedInt; OpenedInt) { }
                field(WOpenedOpt; OpenedOpt) { }
                field(WOpenedEnum; OpenedEnum) { }
                field(WOpenedDec; OpenedDec) { }
                field(WOpenedBool; OpenedBool) { }
                field(WOpenedDate; OpenedDate) { }
                field(WOpenedBig; OpenedBig) { }
                field(WOpenedTime; OpenedTime) { }
                field(WOpenedDateTime; OpenedDateTime) { }
                field(WOpenedGuid; OpenedGuid) { }
                field(WOpenedDur; OpenedDur) { }
                field(WExpressionText; TextOf()) { }
                field(WExpressionCode; CodeOf()) { }
                field(WExpressionInt; IntOf()) { }
                field(WExpressionOpt; OptOf()) { }
                field(WExpressionEnum; EnumOf()) { }
                field(WExpressionDec; DecOf()) { }
                field(WExpressionBool; BoolOf()) { }
                field(WExpressionDate; DateOf()) { }
                field(WExpressionBig; BigOf()) { }
                field(WExpressionTime; TimeOf()) { }
                field(WExpressionDateTime; DateTimeOf()) { }
                field(WExpressionGuid; GuidOf()) { }
                field(WExpressionDur; DurOf()) { }
                field(WFlowFieldText; Rec.TextFlow) { }
                field(WFlowFieldCode; Rec.CodeFlow) { }
                field(WFlowFieldInt; Rec.IntFlow) { }
                field(WFlowFieldOpt; Rec.OptFlow) { }
                field(WFlowFieldEnum; Rec.EnumFlow) { }
                field(WFlowFieldDec; Rec.DecFlow) { }
                field(WFlowFieldBool; Rec.BoolFlow) { }
                field(WFlowFieldDate; Rec.DateFlow) { }
                field(WFlowFieldBig; Rec.BigFlow) { }
                field(WFlowFieldTime; Rec.TimeFlow) { }
                field(WFlowFieldDateTime; Rec.DateTimeFlow) { }
                field(WFlowFieldGuid; Rec.GuidFlow) { }
                field(WFlowFieldDur; Rec.DurFlow) { }
                field(WHideValueText; Rec.TextValue) { HideValue = true; }
                field(WHideValueCode; Rec.CodeValue) { HideValue = true; }
                field(WHideValueInt; Rec.IntValue) { HideValue = true; }
                field(WHideValueOpt; Rec.OptValue) { HideValue = true; }
                field(WHideValueEnum; Rec.EnumValue) { HideValue = true; }
                field(WHideValueDec; Rec.DecValue) { HideValue = true; }
                field(WHideValueBool; Rec.BoolValue) { HideValue = true; }
                field(WHideValueDate; Rec.DateValue) { HideValue = true; }
                field(WHideValueBig; Rec.BigValue) { HideValue = true; }
                field(WHideValueTime; Rec.TimeValue) { HideValue = true; }
                field(WHideValueDateTime; Rec.DateTimeValue) { HideValue = true; }
                field(WHideValueGuid; Rec.GuidValue) { HideValue = true; }
                field(WHideValueDur; Rec.DurValue) { HideValue = true; }
                field(WFormatInt; Rec.IntValue) { BlankNumbers = BlankPos; }
                field(WFormatIntAuto; Rec.IntValue) { AutoFormatType = 11; AutoFormatExpression = '<Precision,1:1><Standard Format,0>'; }
                field(WFormatIntFld; Rec.IntBlank) { }
                field(WFormatOpt; Rec.OptValue) { BlankNumbers = BlankPos; }
                field(WFormatDec; Rec.DecValue) { BlankNumbers = BlankPos; }
                field(WFormatDecPlaces; Rec.DecValue) { DecimalPlaces = 3 : 3; }
                field(WFormatBig; Rec.BigValue) { BlankNumbers = BlankPos; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        OpenedText := 'Alpha';
        OpenedCode := 'BETA';
        OpenedInt := 1000;
        OpenedOpt := OpenedOpt::One;
        OpenedEnum := OpenedEnum::One;
        OpenedDec := 1.5;
        OpenedBool := true;
        OpenedDate := 20260131D;
        OpenedBig := 77;
        OpenedTime := 101500T;
        OpenedDateTime := CreateDateTime(20260131D, 101500T);
        OpenedGuid := '{11111111-2222-3333-4444-555555555555}';
        OpenedDur := 60000;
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
        VarText, OpenedText: Text[30];
        VarCode, OpenedCode: Code[20];
        VarInt, OpenedInt: Integer;
        VarOpt, OpenedOpt: Option Zero,One;
        VarEnum, OpenedEnum: Enum "TP Cue Place Kind";
        VarDec, OpenedDec: Decimal;
        VarBool, OpenedBool: Boolean;
        VarDate, OpenedDate: Date;
        VarBig, OpenedBig: BigInteger;
        VarTime, OpenedTime: Time;
        VarDateTime, OpenedDateTime: DateTime;
        VarGuid, OpenedGuid: Guid;
        VarDur, OpenedDur: Duration;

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

    local procedure EnumOf(): Enum "TP Cue Place Kind"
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

page 70104 "TP Cue In Document"
{
    PageType = Document;
    SourceTable = "TP Cue Place Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            cuegroup(PlainCues)
            {
                field(PFieldText; Rec.TextValue) { }
                field(PFieldCode; Rec.CodeValue) { }
                field(PFieldInt; Rec.IntValue) { }
                field(PFieldOpt; Rec.OptValue) { }
                field(PFieldEnum; Rec.EnumValue) { }
                field(PFieldDec; Rec.DecValue) { }
                field(PFieldBool; Rec.BoolValue) { }
                field(PFieldDate; Rec.DateValue) { }
                field(PFieldBig; Rec.BigValue) { }
                field(PFieldTime; Rec.TimeValue) { }
                field(PFieldDateTime; Rec.DateTimeValue) { }
                field(PFieldGuid; Rec.GuidValue) { }
                field(PFieldDur; Rec.DurValue) { }
                field(PVariableText; VarText) { }
                field(PVariableCode; VarCode) { }
                field(PVariableInt; VarInt) { }
                field(PVariableOpt; VarOpt) { }
                field(PVariableEnum; VarEnum) { }
                field(PVariableDec; VarDec) { }
                field(PVariableBool; VarBool) { }
                field(PVariableDate; VarDate) { }
                field(PVariableBig; VarBig) { }
                field(PVariableTime; VarTime) { }
                field(PVariableDateTime; VarDateTime) { }
                field(PVariableGuid; VarGuid) { }
                field(PVariableDur; VarDur) { }
                field(POpenedText; OpenedText) { }
                field(POpenedCode; OpenedCode) { }
                field(POpenedInt; OpenedInt) { }
                field(POpenedOpt; OpenedOpt) { }
                field(POpenedEnum; OpenedEnum) { }
                field(POpenedDec; OpenedDec) { }
                field(POpenedBool; OpenedBool) { }
                field(POpenedDate; OpenedDate) { }
                field(POpenedBig; OpenedBig) { }
                field(POpenedTime; OpenedTime) { }
                field(POpenedDateTime; OpenedDateTime) { }
                field(POpenedGuid; OpenedGuid) { }
                field(POpenedDur; OpenedDur) { }
                field(PExpressionText; TextOf()) { }
                field(PExpressionCode; CodeOf()) { }
                field(PExpressionInt; IntOf()) { }
                field(PExpressionOpt; OptOf()) { }
                field(PExpressionEnum; EnumOf()) { }
                field(PExpressionDec; DecOf()) { }
                field(PExpressionBool; BoolOf()) { }
                field(PExpressionDate; DateOf()) { }
                field(PExpressionBig; BigOf()) { }
                field(PExpressionTime; TimeOf()) { }
                field(PExpressionDateTime; DateTimeOf()) { }
                field(PExpressionGuid; GuidOf()) { }
                field(PExpressionDur; DurOf()) { }
                field(PFlowFieldText; Rec.TextFlow) { }
                field(PFlowFieldCode; Rec.CodeFlow) { }
                field(PFlowFieldInt; Rec.IntFlow) { }
                field(PFlowFieldOpt; Rec.OptFlow) { }
                field(PFlowFieldEnum; Rec.EnumFlow) { }
                field(PFlowFieldDec; Rec.DecFlow) { }
                field(PFlowFieldBool; Rec.BoolFlow) { }
                field(PFlowFieldDate; Rec.DateFlow) { }
                field(PFlowFieldBig; Rec.BigFlow) { }
                field(PFlowFieldTime; Rec.TimeFlow) { }
                field(PFlowFieldDateTime; Rec.DateTimeFlow) { }
                field(PFlowFieldGuid; Rec.GuidFlow) { }
                field(PFlowFieldDur; Rec.DurFlow) { }
                field(PHideValueText; Rec.TextValue) { HideValue = true; }
                field(PHideValueCode; Rec.CodeValue) { HideValue = true; }
                field(PHideValueInt; Rec.IntValue) { HideValue = true; }
                field(PHideValueOpt; Rec.OptValue) { HideValue = true; }
                field(PHideValueEnum; Rec.EnumValue) { HideValue = true; }
                field(PHideValueDec; Rec.DecValue) { HideValue = true; }
                field(PHideValueBool; Rec.BoolValue) { HideValue = true; }
                field(PHideValueDate; Rec.DateValue) { HideValue = true; }
                field(PHideValueBig; Rec.BigValue) { HideValue = true; }
                field(PHideValueTime; Rec.TimeValue) { HideValue = true; }
                field(PHideValueDateTime; Rec.DateTimeValue) { HideValue = true; }
                field(PHideValueGuid; Rec.GuidValue) { HideValue = true; }
                field(PHideValueDur; Rec.DurValue) { HideValue = true; }
                field(PFormatInt; Rec.IntValue) { BlankNumbers = BlankPos; }
                field(PFormatIntAuto; Rec.IntValue) { AutoFormatType = 11; AutoFormatExpression = '<Precision,1:1><Standard Format,0>'; }
                field(PFormatIntFld; Rec.IntBlank) { }
                field(PFormatOpt; Rec.OptValue) { BlankNumbers = BlankPos; }
                field(PFormatDec; Rec.DecValue) { BlankNumbers = BlankPos; }
                field(PFormatDecPlaces; Rec.DecValue) { DecimalPlaces = 3 : 3; }
                field(PFormatBig; Rec.BigValue) { BlankNumbers = BlankPos; }
            }
            cuegroup(WideCues)
            {
                CuegroupLayout = Wide;
                field(WFieldText; Rec.TextValue) { }
                field(WFieldCode; Rec.CodeValue) { }
                field(WFieldInt; Rec.IntValue) { }
                field(WFieldOpt; Rec.OptValue) { }
                field(WFieldEnum; Rec.EnumValue) { }
                field(WFieldDec; Rec.DecValue) { }
                field(WFieldBool; Rec.BoolValue) { }
                field(WFieldDate; Rec.DateValue) { }
                field(WFieldBig; Rec.BigValue) { }
                field(WFieldTime; Rec.TimeValue) { }
                field(WFieldDateTime; Rec.DateTimeValue) { }
                field(WFieldGuid; Rec.GuidValue) { }
                field(WFieldDur; Rec.DurValue) { }
                field(WVariableText; VarText) { }
                field(WVariableCode; VarCode) { }
                field(WVariableInt; VarInt) { }
                field(WVariableOpt; VarOpt) { }
                field(WVariableEnum; VarEnum) { }
                field(WVariableDec; VarDec) { }
                field(WVariableBool; VarBool) { }
                field(WVariableDate; VarDate) { }
                field(WVariableBig; VarBig) { }
                field(WVariableTime; VarTime) { }
                field(WVariableDateTime; VarDateTime) { }
                field(WVariableGuid; VarGuid) { }
                field(WVariableDur; VarDur) { }
                field(WOpenedText; OpenedText) { }
                field(WOpenedCode; OpenedCode) { }
                field(WOpenedInt; OpenedInt) { }
                field(WOpenedOpt; OpenedOpt) { }
                field(WOpenedEnum; OpenedEnum) { }
                field(WOpenedDec; OpenedDec) { }
                field(WOpenedBool; OpenedBool) { }
                field(WOpenedDate; OpenedDate) { }
                field(WOpenedBig; OpenedBig) { }
                field(WOpenedTime; OpenedTime) { }
                field(WOpenedDateTime; OpenedDateTime) { }
                field(WOpenedGuid; OpenedGuid) { }
                field(WOpenedDur; OpenedDur) { }
                field(WExpressionText; TextOf()) { }
                field(WExpressionCode; CodeOf()) { }
                field(WExpressionInt; IntOf()) { }
                field(WExpressionOpt; OptOf()) { }
                field(WExpressionEnum; EnumOf()) { }
                field(WExpressionDec; DecOf()) { }
                field(WExpressionBool; BoolOf()) { }
                field(WExpressionDate; DateOf()) { }
                field(WExpressionBig; BigOf()) { }
                field(WExpressionTime; TimeOf()) { }
                field(WExpressionDateTime; DateTimeOf()) { }
                field(WExpressionGuid; GuidOf()) { }
                field(WExpressionDur; DurOf()) { }
                field(WFlowFieldText; Rec.TextFlow) { }
                field(WFlowFieldCode; Rec.CodeFlow) { }
                field(WFlowFieldInt; Rec.IntFlow) { }
                field(WFlowFieldOpt; Rec.OptFlow) { }
                field(WFlowFieldEnum; Rec.EnumFlow) { }
                field(WFlowFieldDec; Rec.DecFlow) { }
                field(WFlowFieldBool; Rec.BoolFlow) { }
                field(WFlowFieldDate; Rec.DateFlow) { }
                field(WFlowFieldBig; Rec.BigFlow) { }
                field(WFlowFieldTime; Rec.TimeFlow) { }
                field(WFlowFieldDateTime; Rec.DateTimeFlow) { }
                field(WFlowFieldGuid; Rec.GuidFlow) { }
                field(WFlowFieldDur; Rec.DurFlow) { }
                field(WHideValueText; Rec.TextValue) { HideValue = true; }
                field(WHideValueCode; Rec.CodeValue) { HideValue = true; }
                field(WHideValueInt; Rec.IntValue) { HideValue = true; }
                field(WHideValueOpt; Rec.OptValue) { HideValue = true; }
                field(WHideValueEnum; Rec.EnumValue) { HideValue = true; }
                field(WHideValueDec; Rec.DecValue) { HideValue = true; }
                field(WHideValueBool; Rec.BoolValue) { HideValue = true; }
                field(WHideValueDate; Rec.DateValue) { HideValue = true; }
                field(WHideValueBig; Rec.BigValue) { HideValue = true; }
                field(WHideValueTime; Rec.TimeValue) { HideValue = true; }
                field(WHideValueDateTime; Rec.DateTimeValue) { HideValue = true; }
                field(WHideValueGuid; Rec.GuidValue) { HideValue = true; }
                field(WHideValueDur; Rec.DurValue) { HideValue = true; }
                field(WFormatInt; Rec.IntValue) { BlankNumbers = BlankPos; }
                field(WFormatIntAuto; Rec.IntValue) { AutoFormatType = 11; AutoFormatExpression = '<Precision,1:1><Standard Format,0>'; }
                field(WFormatIntFld; Rec.IntBlank) { }
                field(WFormatOpt; Rec.OptValue) { BlankNumbers = BlankPos; }
                field(WFormatDec; Rec.DecValue) { BlankNumbers = BlankPos; }
                field(WFormatDecPlaces; Rec.DecValue) { DecimalPlaces = 3 : 3; }
                field(WFormatBig; Rec.BigValue) { BlankNumbers = BlankPos; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        OpenedText := 'Alpha';
        OpenedCode := 'BETA';
        OpenedInt := 1000;
        OpenedOpt := OpenedOpt::One;
        OpenedEnum := OpenedEnum::One;
        OpenedDec := 1.5;
        OpenedBool := true;
        OpenedDate := 20260131D;
        OpenedBig := 77;
        OpenedTime := 101500T;
        OpenedDateTime := CreateDateTime(20260131D, 101500T);
        OpenedGuid := '{11111111-2222-3333-4444-555555555555}';
        OpenedDur := 60000;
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
        VarText, OpenedText: Text[30];
        VarCode, OpenedCode: Code[20];
        VarInt, OpenedInt: Integer;
        VarOpt, OpenedOpt: Option Zero,One;
        VarEnum, OpenedEnum: Enum "TP Cue Place Kind";
        VarDec, OpenedDec: Decimal;
        VarBool, OpenedBool: Boolean;
        VarDate, OpenedDate: Date;
        VarBig, OpenedBig: BigInteger;
        VarTime, OpenedTime: Time;
        VarDateTime, OpenedDateTime: DateTime;
        VarGuid, OpenedGuid: Guid;
        VarDur, OpenedDur: Duration;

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

    local procedure EnumOf(): Enum "TP Cue Place Kind"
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

page 70105 "TP Cue In Worksheet"
{
    PageType = Worksheet;
    SourceTable = "TP Cue Place Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            cuegroup(PlainCues)
            {
                field(PFieldText; Rec.TextValue) { }
                field(PFieldCode; Rec.CodeValue) { }
                field(PFieldInt; Rec.IntValue) { }
                field(PFieldOpt; Rec.OptValue) { }
                field(PFieldEnum; Rec.EnumValue) { }
                field(PFieldDec; Rec.DecValue) { }
                field(PFieldBool; Rec.BoolValue) { }
                field(PFieldDate; Rec.DateValue) { }
                field(PFieldBig; Rec.BigValue) { }
                field(PFieldTime; Rec.TimeValue) { }
                field(PFieldDateTime; Rec.DateTimeValue) { }
                field(PFieldGuid; Rec.GuidValue) { }
                field(PFieldDur; Rec.DurValue) { }
                field(PVariableText; VarText) { }
                field(PVariableCode; VarCode) { }
                field(PVariableInt; VarInt) { }
                field(PVariableOpt; VarOpt) { }
                field(PVariableEnum; VarEnum) { }
                field(PVariableDec; VarDec) { }
                field(PVariableBool; VarBool) { }
                field(PVariableDate; VarDate) { }
                field(PVariableBig; VarBig) { }
                field(PVariableTime; VarTime) { }
                field(PVariableDateTime; VarDateTime) { }
                field(PVariableGuid; VarGuid) { }
                field(PVariableDur; VarDur) { }
                field(POpenedText; OpenedText) { }
                field(POpenedCode; OpenedCode) { }
                field(POpenedInt; OpenedInt) { }
                field(POpenedOpt; OpenedOpt) { }
                field(POpenedEnum; OpenedEnum) { }
                field(POpenedDec; OpenedDec) { }
                field(POpenedBool; OpenedBool) { }
                field(POpenedDate; OpenedDate) { }
                field(POpenedBig; OpenedBig) { }
                field(POpenedTime; OpenedTime) { }
                field(POpenedDateTime; OpenedDateTime) { }
                field(POpenedGuid; OpenedGuid) { }
                field(POpenedDur; OpenedDur) { }
                field(PExpressionText; TextOf()) { }
                field(PExpressionCode; CodeOf()) { }
                field(PExpressionInt; IntOf()) { }
                field(PExpressionOpt; OptOf()) { }
                field(PExpressionEnum; EnumOf()) { }
                field(PExpressionDec; DecOf()) { }
                field(PExpressionBool; BoolOf()) { }
                field(PExpressionDate; DateOf()) { }
                field(PExpressionBig; BigOf()) { }
                field(PExpressionTime; TimeOf()) { }
                field(PExpressionDateTime; DateTimeOf()) { }
                field(PExpressionGuid; GuidOf()) { }
                field(PExpressionDur; DurOf()) { }
                field(PFlowFieldText; Rec.TextFlow) { }
                field(PFlowFieldCode; Rec.CodeFlow) { }
                field(PFlowFieldInt; Rec.IntFlow) { }
                field(PFlowFieldOpt; Rec.OptFlow) { }
                field(PFlowFieldEnum; Rec.EnumFlow) { }
                field(PFlowFieldDec; Rec.DecFlow) { }
                field(PFlowFieldBool; Rec.BoolFlow) { }
                field(PFlowFieldDate; Rec.DateFlow) { }
                field(PFlowFieldBig; Rec.BigFlow) { }
                field(PFlowFieldTime; Rec.TimeFlow) { }
                field(PFlowFieldDateTime; Rec.DateTimeFlow) { }
                field(PFlowFieldGuid; Rec.GuidFlow) { }
                field(PFlowFieldDur; Rec.DurFlow) { }
                field(PHideValueText; Rec.TextValue) { HideValue = true; }
                field(PHideValueCode; Rec.CodeValue) { HideValue = true; }
                field(PHideValueInt; Rec.IntValue) { HideValue = true; }
                field(PHideValueOpt; Rec.OptValue) { HideValue = true; }
                field(PHideValueEnum; Rec.EnumValue) { HideValue = true; }
                field(PHideValueDec; Rec.DecValue) { HideValue = true; }
                field(PHideValueBool; Rec.BoolValue) { HideValue = true; }
                field(PHideValueDate; Rec.DateValue) { HideValue = true; }
                field(PHideValueBig; Rec.BigValue) { HideValue = true; }
                field(PHideValueTime; Rec.TimeValue) { HideValue = true; }
                field(PHideValueDateTime; Rec.DateTimeValue) { HideValue = true; }
                field(PHideValueGuid; Rec.GuidValue) { HideValue = true; }
                field(PHideValueDur; Rec.DurValue) { HideValue = true; }
                field(PFormatInt; Rec.IntValue) { BlankNumbers = BlankPos; }
                field(PFormatIntAuto; Rec.IntValue) { AutoFormatType = 11; AutoFormatExpression = '<Precision,1:1><Standard Format,0>'; }
                field(PFormatIntFld; Rec.IntBlank) { }
                field(PFormatOpt; Rec.OptValue) { BlankNumbers = BlankPos; }
                field(PFormatDec; Rec.DecValue) { BlankNumbers = BlankPos; }
                field(PFormatDecPlaces; Rec.DecValue) { DecimalPlaces = 3 : 3; }
                field(PFormatBig; Rec.BigValue) { BlankNumbers = BlankPos; }
            }
            cuegroup(WideCues)
            {
                CuegroupLayout = Wide;
                field(WFieldText; Rec.TextValue) { }
                field(WFieldCode; Rec.CodeValue) { }
                field(WFieldInt; Rec.IntValue) { }
                field(WFieldOpt; Rec.OptValue) { }
                field(WFieldEnum; Rec.EnumValue) { }
                field(WFieldDec; Rec.DecValue) { }
                field(WFieldBool; Rec.BoolValue) { }
                field(WFieldDate; Rec.DateValue) { }
                field(WFieldBig; Rec.BigValue) { }
                field(WFieldTime; Rec.TimeValue) { }
                field(WFieldDateTime; Rec.DateTimeValue) { }
                field(WFieldGuid; Rec.GuidValue) { }
                field(WFieldDur; Rec.DurValue) { }
                field(WVariableText; VarText) { }
                field(WVariableCode; VarCode) { }
                field(WVariableInt; VarInt) { }
                field(WVariableOpt; VarOpt) { }
                field(WVariableEnum; VarEnum) { }
                field(WVariableDec; VarDec) { }
                field(WVariableBool; VarBool) { }
                field(WVariableDate; VarDate) { }
                field(WVariableBig; VarBig) { }
                field(WVariableTime; VarTime) { }
                field(WVariableDateTime; VarDateTime) { }
                field(WVariableGuid; VarGuid) { }
                field(WVariableDur; VarDur) { }
                field(WOpenedText; OpenedText) { }
                field(WOpenedCode; OpenedCode) { }
                field(WOpenedInt; OpenedInt) { }
                field(WOpenedOpt; OpenedOpt) { }
                field(WOpenedEnum; OpenedEnum) { }
                field(WOpenedDec; OpenedDec) { }
                field(WOpenedBool; OpenedBool) { }
                field(WOpenedDate; OpenedDate) { }
                field(WOpenedBig; OpenedBig) { }
                field(WOpenedTime; OpenedTime) { }
                field(WOpenedDateTime; OpenedDateTime) { }
                field(WOpenedGuid; OpenedGuid) { }
                field(WOpenedDur; OpenedDur) { }
                field(WExpressionText; TextOf()) { }
                field(WExpressionCode; CodeOf()) { }
                field(WExpressionInt; IntOf()) { }
                field(WExpressionOpt; OptOf()) { }
                field(WExpressionEnum; EnumOf()) { }
                field(WExpressionDec; DecOf()) { }
                field(WExpressionBool; BoolOf()) { }
                field(WExpressionDate; DateOf()) { }
                field(WExpressionBig; BigOf()) { }
                field(WExpressionTime; TimeOf()) { }
                field(WExpressionDateTime; DateTimeOf()) { }
                field(WExpressionGuid; GuidOf()) { }
                field(WExpressionDur; DurOf()) { }
                field(WFlowFieldText; Rec.TextFlow) { }
                field(WFlowFieldCode; Rec.CodeFlow) { }
                field(WFlowFieldInt; Rec.IntFlow) { }
                field(WFlowFieldOpt; Rec.OptFlow) { }
                field(WFlowFieldEnum; Rec.EnumFlow) { }
                field(WFlowFieldDec; Rec.DecFlow) { }
                field(WFlowFieldBool; Rec.BoolFlow) { }
                field(WFlowFieldDate; Rec.DateFlow) { }
                field(WFlowFieldBig; Rec.BigFlow) { }
                field(WFlowFieldTime; Rec.TimeFlow) { }
                field(WFlowFieldDateTime; Rec.DateTimeFlow) { }
                field(WFlowFieldGuid; Rec.GuidFlow) { }
                field(WFlowFieldDur; Rec.DurFlow) { }
                field(WHideValueText; Rec.TextValue) { HideValue = true; }
                field(WHideValueCode; Rec.CodeValue) { HideValue = true; }
                field(WHideValueInt; Rec.IntValue) { HideValue = true; }
                field(WHideValueOpt; Rec.OptValue) { HideValue = true; }
                field(WHideValueEnum; Rec.EnumValue) { HideValue = true; }
                field(WHideValueDec; Rec.DecValue) { HideValue = true; }
                field(WHideValueBool; Rec.BoolValue) { HideValue = true; }
                field(WHideValueDate; Rec.DateValue) { HideValue = true; }
                field(WHideValueBig; Rec.BigValue) { HideValue = true; }
                field(WHideValueTime; Rec.TimeValue) { HideValue = true; }
                field(WHideValueDateTime; Rec.DateTimeValue) { HideValue = true; }
                field(WHideValueGuid; Rec.GuidValue) { HideValue = true; }
                field(WHideValueDur; Rec.DurValue) { HideValue = true; }
                field(WFormatInt; Rec.IntValue) { BlankNumbers = BlankPos; }
                field(WFormatIntAuto; Rec.IntValue) { AutoFormatType = 11; AutoFormatExpression = '<Precision,1:1><Standard Format,0>'; }
                field(WFormatIntFld; Rec.IntBlank) { }
                field(WFormatOpt; Rec.OptValue) { BlankNumbers = BlankPos; }
                field(WFormatDec; Rec.DecValue) { BlankNumbers = BlankPos; }
                field(WFormatDecPlaces; Rec.DecValue) { DecimalPlaces = 3 : 3; }
                field(WFormatBig; Rec.BigValue) { BlankNumbers = BlankPos; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        OpenedText := 'Alpha';
        OpenedCode := 'BETA';
        OpenedInt := 1000;
        OpenedOpt := OpenedOpt::One;
        OpenedEnum := OpenedEnum::One;
        OpenedDec := 1.5;
        OpenedBool := true;
        OpenedDate := 20260131D;
        OpenedBig := 77;
        OpenedTime := 101500T;
        OpenedDateTime := CreateDateTime(20260131D, 101500T);
        OpenedGuid := '{11111111-2222-3333-4444-555555555555}';
        OpenedDur := 60000;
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
        VarText, OpenedText: Text[30];
        VarCode, OpenedCode: Code[20];
        VarInt, OpenedInt: Integer;
        VarOpt, OpenedOpt: Option Zero,One;
        VarEnum, OpenedEnum: Enum "TP Cue Place Kind";
        VarDec, OpenedDec: Decimal;
        VarBool, OpenedBool: Boolean;
        VarDate, OpenedDate: Date;
        VarBig, OpenedBig: BigInteger;
        VarTime, OpenedTime: Time;
        VarDateTime, OpenedDateTime: DateTime;
        VarGuid, OpenedGuid: Guid;
        VarDur, OpenedDur: Duration;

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

    local procedure EnumOf(): Enum "TP Cue Place Kind"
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

page 70106 "TP Cue In ListPlus"
{
    PageType = ListPlus;
    SourceTable = "TP Cue Place Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            cuegroup(PlainCues)
            {
                field(PFieldText; Rec.TextValue) { }
                field(PFieldCode; Rec.CodeValue) { }
                field(PFieldInt; Rec.IntValue) { }
                field(PFieldOpt; Rec.OptValue) { }
                field(PFieldEnum; Rec.EnumValue) { }
                field(PFieldDec; Rec.DecValue) { }
                field(PFieldBool; Rec.BoolValue) { }
                field(PFieldDate; Rec.DateValue) { }
                field(PFieldBig; Rec.BigValue) { }
                field(PFieldTime; Rec.TimeValue) { }
                field(PFieldDateTime; Rec.DateTimeValue) { }
                field(PFieldGuid; Rec.GuidValue) { }
                field(PFieldDur; Rec.DurValue) { }
                field(PVariableText; VarText) { }
                field(PVariableCode; VarCode) { }
                field(PVariableInt; VarInt) { }
                field(PVariableOpt; VarOpt) { }
                field(PVariableEnum; VarEnum) { }
                field(PVariableDec; VarDec) { }
                field(PVariableBool; VarBool) { }
                field(PVariableDate; VarDate) { }
                field(PVariableBig; VarBig) { }
                field(PVariableTime; VarTime) { }
                field(PVariableDateTime; VarDateTime) { }
                field(PVariableGuid; VarGuid) { }
                field(PVariableDur; VarDur) { }
                field(POpenedText; OpenedText) { }
                field(POpenedCode; OpenedCode) { }
                field(POpenedInt; OpenedInt) { }
                field(POpenedOpt; OpenedOpt) { }
                field(POpenedEnum; OpenedEnum) { }
                field(POpenedDec; OpenedDec) { }
                field(POpenedBool; OpenedBool) { }
                field(POpenedDate; OpenedDate) { }
                field(POpenedBig; OpenedBig) { }
                field(POpenedTime; OpenedTime) { }
                field(POpenedDateTime; OpenedDateTime) { }
                field(POpenedGuid; OpenedGuid) { }
                field(POpenedDur; OpenedDur) { }
                field(PExpressionText; TextOf()) { }
                field(PExpressionCode; CodeOf()) { }
                field(PExpressionInt; IntOf()) { }
                field(PExpressionOpt; OptOf()) { }
                field(PExpressionEnum; EnumOf()) { }
                field(PExpressionDec; DecOf()) { }
                field(PExpressionBool; BoolOf()) { }
                field(PExpressionDate; DateOf()) { }
                field(PExpressionBig; BigOf()) { }
                field(PExpressionTime; TimeOf()) { }
                field(PExpressionDateTime; DateTimeOf()) { }
                field(PExpressionGuid; GuidOf()) { }
                field(PExpressionDur; DurOf()) { }
                field(PFlowFieldText; Rec.TextFlow) { }
                field(PFlowFieldCode; Rec.CodeFlow) { }
                field(PFlowFieldInt; Rec.IntFlow) { }
                field(PFlowFieldOpt; Rec.OptFlow) { }
                field(PFlowFieldEnum; Rec.EnumFlow) { }
                field(PFlowFieldDec; Rec.DecFlow) { }
                field(PFlowFieldBool; Rec.BoolFlow) { }
                field(PFlowFieldDate; Rec.DateFlow) { }
                field(PFlowFieldBig; Rec.BigFlow) { }
                field(PFlowFieldTime; Rec.TimeFlow) { }
                field(PFlowFieldDateTime; Rec.DateTimeFlow) { }
                field(PFlowFieldGuid; Rec.GuidFlow) { }
                field(PFlowFieldDur; Rec.DurFlow) { }
                field(PHideValueText; Rec.TextValue) { HideValue = true; }
                field(PHideValueCode; Rec.CodeValue) { HideValue = true; }
                field(PHideValueInt; Rec.IntValue) { HideValue = true; }
                field(PHideValueOpt; Rec.OptValue) { HideValue = true; }
                field(PHideValueEnum; Rec.EnumValue) { HideValue = true; }
                field(PHideValueDec; Rec.DecValue) { HideValue = true; }
                field(PHideValueBool; Rec.BoolValue) { HideValue = true; }
                field(PHideValueDate; Rec.DateValue) { HideValue = true; }
                field(PHideValueBig; Rec.BigValue) { HideValue = true; }
                field(PHideValueTime; Rec.TimeValue) { HideValue = true; }
                field(PHideValueDateTime; Rec.DateTimeValue) { HideValue = true; }
                field(PHideValueGuid; Rec.GuidValue) { HideValue = true; }
                field(PHideValueDur; Rec.DurValue) { HideValue = true; }
                field(PFormatInt; Rec.IntValue) { BlankNumbers = BlankPos; }
                field(PFormatIntAuto; Rec.IntValue) { AutoFormatType = 11; AutoFormatExpression = '<Precision,1:1><Standard Format,0>'; }
                field(PFormatIntFld; Rec.IntBlank) { }
                field(PFormatOpt; Rec.OptValue) { BlankNumbers = BlankPos; }
                field(PFormatDec; Rec.DecValue) { BlankNumbers = BlankPos; }
                field(PFormatDecPlaces; Rec.DecValue) { DecimalPlaces = 3 : 3; }
                field(PFormatBig; Rec.BigValue) { BlankNumbers = BlankPos; }
            }
            cuegroup(WideCues)
            {
                CuegroupLayout = Wide;
                field(WFieldText; Rec.TextValue) { }
                field(WFieldCode; Rec.CodeValue) { }
                field(WFieldInt; Rec.IntValue) { }
                field(WFieldOpt; Rec.OptValue) { }
                field(WFieldEnum; Rec.EnumValue) { }
                field(WFieldDec; Rec.DecValue) { }
                field(WFieldBool; Rec.BoolValue) { }
                field(WFieldDate; Rec.DateValue) { }
                field(WFieldBig; Rec.BigValue) { }
                field(WFieldTime; Rec.TimeValue) { }
                field(WFieldDateTime; Rec.DateTimeValue) { }
                field(WFieldGuid; Rec.GuidValue) { }
                field(WFieldDur; Rec.DurValue) { }
                field(WVariableText; VarText) { }
                field(WVariableCode; VarCode) { }
                field(WVariableInt; VarInt) { }
                field(WVariableOpt; VarOpt) { }
                field(WVariableEnum; VarEnum) { }
                field(WVariableDec; VarDec) { }
                field(WVariableBool; VarBool) { }
                field(WVariableDate; VarDate) { }
                field(WVariableBig; VarBig) { }
                field(WVariableTime; VarTime) { }
                field(WVariableDateTime; VarDateTime) { }
                field(WVariableGuid; VarGuid) { }
                field(WVariableDur; VarDur) { }
                field(WOpenedText; OpenedText) { }
                field(WOpenedCode; OpenedCode) { }
                field(WOpenedInt; OpenedInt) { }
                field(WOpenedOpt; OpenedOpt) { }
                field(WOpenedEnum; OpenedEnum) { }
                field(WOpenedDec; OpenedDec) { }
                field(WOpenedBool; OpenedBool) { }
                field(WOpenedDate; OpenedDate) { }
                field(WOpenedBig; OpenedBig) { }
                field(WOpenedTime; OpenedTime) { }
                field(WOpenedDateTime; OpenedDateTime) { }
                field(WOpenedGuid; OpenedGuid) { }
                field(WOpenedDur; OpenedDur) { }
                field(WExpressionText; TextOf()) { }
                field(WExpressionCode; CodeOf()) { }
                field(WExpressionInt; IntOf()) { }
                field(WExpressionOpt; OptOf()) { }
                field(WExpressionEnum; EnumOf()) { }
                field(WExpressionDec; DecOf()) { }
                field(WExpressionBool; BoolOf()) { }
                field(WExpressionDate; DateOf()) { }
                field(WExpressionBig; BigOf()) { }
                field(WExpressionTime; TimeOf()) { }
                field(WExpressionDateTime; DateTimeOf()) { }
                field(WExpressionGuid; GuidOf()) { }
                field(WExpressionDur; DurOf()) { }
                field(WFlowFieldText; Rec.TextFlow) { }
                field(WFlowFieldCode; Rec.CodeFlow) { }
                field(WFlowFieldInt; Rec.IntFlow) { }
                field(WFlowFieldOpt; Rec.OptFlow) { }
                field(WFlowFieldEnum; Rec.EnumFlow) { }
                field(WFlowFieldDec; Rec.DecFlow) { }
                field(WFlowFieldBool; Rec.BoolFlow) { }
                field(WFlowFieldDate; Rec.DateFlow) { }
                field(WFlowFieldBig; Rec.BigFlow) { }
                field(WFlowFieldTime; Rec.TimeFlow) { }
                field(WFlowFieldDateTime; Rec.DateTimeFlow) { }
                field(WFlowFieldGuid; Rec.GuidFlow) { }
                field(WFlowFieldDur; Rec.DurFlow) { }
                field(WHideValueText; Rec.TextValue) { HideValue = true; }
                field(WHideValueCode; Rec.CodeValue) { HideValue = true; }
                field(WHideValueInt; Rec.IntValue) { HideValue = true; }
                field(WHideValueOpt; Rec.OptValue) { HideValue = true; }
                field(WHideValueEnum; Rec.EnumValue) { HideValue = true; }
                field(WHideValueDec; Rec.DecValue) { HideValue = true; }
                field(WHideValueBool; Rec.BoolValue) { HideValue = true; }
                field(WHideValueDate; Rec.DateValue) { HideValue = true; }
                field(WHideValueBig; Rec.BigValue) { HideValue = true; }
                field(WHideValueTime; Rec.TimeValue) { HideValue = true; }
                field(WHideValueDateTime; Rec.DateTimeValue) { HideValue = true; }
                field(WHideValueGuid; Rec.GuidValue) { HideValue = true; }
                field(WHideValueDur; Rec.DurValue) { HideValue = true; }
                field(WFormatInt; Rec.IntValue) { BlankNumbers = BlankPos; }
                field(WFormatIntAuto; Rec.IntValue) { AutoFormatType = 11; AutoFormatExpression = '<Precision,1:1><Standard Format,0>'; }
                field(WFormatIntFld; Rec.IntBlank) { }
                field(WFormatOpt; Rec.OptValue) { BlankNumbers = BlankPos; }
                field(WFormatDec; Rec.DecValue) { BlankNumbers = BlankPos; }
                field(WFormatDecPlaces; Rec.DecValue) { DecimalPlaces = 3 : 3; }
                field(WFormatBig; Rec.BigValue) { BlankNumbers = BlankPos; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        OpenedText := 'Alpha';
        OpenedCode := 'BETA';
        OpenedInt := 1000;
        OpenedOpt := OpenedOpt::One;
        OpenedEnum := OpenedEnum::One;
        OpenedDec := 1.5;
        OpenedBool := true;
        OpenedDate := 20260131D;
        OpenedBig := 77;
        OpenedTime := 101500T;
        OpenedDateTime := CreateDateTime(20260131D, 101500T);
        OpenedGuid := '{11111111-2222-3333-4444-555555555555}';
        OpenedDur := 60000;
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
        VarText, OpenedText: Text[30];
        VarCode, OpenedCode: Code[20];
        VarInt, OpenedInt: Integer;
        VarOpt, OpenedOpt: Option Zero,One;
        VarEnum, OpenedEnum: Enum "TP Cue Place Kind";
        VarDec, OpenedDec: Decimal;
        VarBool, OpenedBool: Boolean;
        VarDate, OpenedDate: Date;
        VarBig, OpenedBig: BigInteger;
        VarTime, OpenedTime: Time;
        VarDateTime, OpenedDateTime: DateTime;
        VarGuid, OpenedGuid: Guid;
        VarDur, OpenedDur: Duration;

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

    local procedure EnumOf(): Enum "TP Cue Place Kind"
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

page 70107 "TP Cue In NavigatePage"
{
    PageType = NavigatePage;
    SourceTable = "TP Cue Place Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            cuegroup(PlainCues)
            {
                field(PFieldText; Rec.TextValue) { }
                field(PFieldCode; Rec.CodeValue) { }
                field(PFieldInt; Rec.IntValue) { }
                field(PFieldOpt; Rec.OptValue) { }
                field(PFieldEnum; Rec.EnumValue) { }
                field(PFieldDec; Rec.DecValue) { }
                field(PFieldBool; Rec.BoolValue) { }
                field(PFieldDate; Rec.DateValue) { }
                field(PFieldBig; Rec.BigValue) { }
                field(PFieldTime; Rec.TimeValue) { }
                field(PFieldDateTime; Rec.DateTimeValue) { }
                field(PFieldGuid; Rec.GuidValue) { }
                field(PFieldDur; Rec.DurValue) { }
                field(PVariableText; VarText) { }
                field(PVariableCode; VarCode) { }
                field(PVariableInt; VarInt) { }
                field(PVariableOpt; VarOpt) { }
                field(PVariableEnum; VarEnum) { }
                field(PVariableDec; VarDec) { }
                field(PVariableBool; VarBool) { }
                field(PVariableDate; VarDate) { }
                field(PVariableBig; VarBig) { }
                field(PVariableTime; VarTime) { }
                field(PVariableDateTime; VarDateTime) { }
                field(PVariableGuid; VarGuid) { }
                field(PVariableDur; VarDur) { }
                field(POpenedText; OpenedText) { }
                field(POpenedCode; OpenedCode) { }
                field(POpenedInt; OpenedInt) { }
                field(POpenedOpt; OpenedOpt) { }
                field(POpenedEnum; OpenedEnum) { }
                field(POpenedDec; OpenedDec) { }
                field(POpenedBool; OpenedBool) { }
                field(POpenedDate; OpenedDate) { }
                field(POpenedBig; OpenedBig) { }
                field(POpenedTime; OpenedTime) { }
                field(POpenedDateTime; OpenedDateTime) { }
                field(POpenedGuid; OpenedGuid) { }
                field(POpenedDur; OpenedDur) { }
                field(PExpressionText; TextOf()) { }
                field(PExpressionCode; CodeOf()) { }
                field(PExpressionInt; IntOf()) { }
                field(PExpressionOpt; OptOf()) { }
                field(PExpressionEnum; EnumOf()) { }
                field(PExpressionDec; DecOf()) { }
                field(PExpressionBool; BoolOf()) { }
                field(PExpressionDate; DateOf()) { }
                field(PExpressionBig; BigOf()) { }
                field(PExpressionTime; TimeOf()) { }
                field(PExpressionDateTime; DateTimeOf()) { }
                field(PExpressionGuid; GuidOf()) { }
                field(PExpressionDur; DurOf()) { }
                field(PFlowFieldText; Rec.TextFlow) { }
                field(PFlowFieldCode; Rec.CodeFlow) { }
                field(PFlowFieldInt; Rec.IntFlow) { }
                field(PFlowFieldOpt; Rec.OptFlow) { }
                field(PFlowFieldEnum; Rec.EnumFlow) { }
                field(PFlowFieldDec; Rec.DecFlow) { }
                field(PFlowFieldBool; Rec.BoolFlow) { }
                field(PFlowFieldDate; Rec.DateFlow) { }
                field(PFlowFieldBig; Rec.BigFlow) { }
                field(PFlowFieldTime; Rec.TimeFlow) { }
                field(PFlowFieldDateTime; Rec.DateTimeFlow) { }
                field(PFlowFieldGuid; Rec.GuidFlow) { }
                field(PFlowFieldDur; Rec.DurFlow) { }
                field(PHideValueText; Rec.TextValue) { HideValue = true; }
                field(PHideValueCode; Rec.CodeValue) { HideValue = true; }
                field(PHideValueInt; Rec.IntValue) { HideValue = true; }
                field(PHideValueOpt; Rec.OptValue) { HideValue = true; }
                field(PHideValueEnum; Rec.EnumValue) { HideValue = true; }
                field(PHideValueDec; Rec.DecValue) { HideValue = true; }
                field(PHideValueBool; Rec.BoolValue) { HideValue = true; }
                field(PHideValueDate; Rec.DateValue) { HideValue = true; }
                field(PHideValueBig; Rec.BigValue) { HideValue = true; }
                field(PHideValueTime; Rec.TimeValue) { HideValue = true; }
                field(PHideValueDateTime; Rec.DateTimeValue) { HideValue = true; }
                field(PHideValueGuid; Rec.GuidValue) { HideValue = true; }
                field(PHideValueDur; Rec.DurValue) { HideValue = true; }
                field(PFormatInt; Rec.IntValue) { BlankNumbers = BlankPos; }
                field(PFormatIntAuto; Rec.IntValue) { AutoFormatType = 11; AutoFormatExpression = '<Precision,1:1><Standard Format,0>'; }
                field(PFormatIntFld; Rec.IntBlank) { }
                field(PFormatOpt; Rec.OptValue) { BlankNumbers = BlankPos; }
                field(PFormatDec; Rec.DecValue) { BlankNumbers = BlankPos; }
                field(PFormatDecPlaces; Rec.DecValue) { DecimalPlaces = 3 : 3; }
                field(PFormatBig; Rec.BigValue) { BlankNumbers = BlankPos; }
            }
            cuegroup(WideCues)
            {
                CuegroupLayout = Wide;
                field(WFieldText; Rec.TextValue) { }
                field(WFieldCode; Rec.CodeValue) { }
                field(WFieldInt; Rec.IntValue) { }
                field(WFieldOpt; Rec.OptValue) { }
                field(WFieldEnum; Rec.EnumValue) { }
                field(WFieldDec; Rec.DecValue) { }
                field(WFieldBool; Rec.BoolValue) { }
                field(WFieldDate; Rec.DateValue) { }
                field(WFieldBig; Rec.BigValue) { }
                field(WFieldTime; Rec.TimeValue) { }
                field(WFieldDateTime; Rec.DateTimeValue) { }
                field(WFieldGuid; Rec.GuidValue) { }
                field(WFieldDur; Rec.DurValue) { }
                field(WVariableText; VarText) { }
                field(WVariableCode; VarCode) { }
                field(WVariableInt; VarInt) { }
                field(WVariableOpt; VarOpt) { }
                field(WVariableEnum; VarEnum) { }
                field(WVariableDec; VarDec) { }
                field(WVariableBool; VarBool) { }
                field(WVariableDate; VarDate) { }
                field(WVariableBig; VarBig) { }
                field(WVariableTime; VarTime) { }
                field(WVariableDateTime; VarDateTime) { }
                field(WVariableGuid; VarGuid) { }
                field(WVariableDur; VarDur) { }
                field(WOpenedText; OpenedText) { }
                field(WOpenedCode; OpenedCode) { }
                field(WOpenedInt; OpenedInt) { }
                field(WOpenedOpt; OpenedOpt) { }
                field(WOpenedEnum; OpenedEnum) { }
                field(WOpenedDec; OpenedDec) { }
                field(WOpenedBool; OpenedBool) { }
                field(WOpenedDate; OpenedDate) { }
                field(WOpenedBig; OpenedBig) { }
                field(WOpenedTime; OpenedTime) { }
                field(WOpenedDateTime; OpenedDateTime) { }
                field(WOpenedGuid; OpenedGuid) { }
                field(WOpenedDur; OpenedDur) { }
                field(WExpressionText; TextOf()) { }
                field(WExpressionCode; CodeOf()) { }
                field(WExpressionInt; IntOf()) { }
                field(WExpressionOpt; OptOf()) { }
                field(WExpressionEnum; EnumOf()) { }
                field(WExpressionDec; DecOf()) { }
                field(WExpressionBool; BoolOf()) { }
                field(WExpressionDate; DateOf()) { }
                field(WExpressionBig; BigOf()) { }
                field(WExpressionTime; TimeOf()) { }
                field(WExpressionDateTime; DateTimeOf()) { }
                field(WExpressionGuid; GuidOf()) { }
                field(WExpressionDur; DurOf()) { }
                field(WFlowFieldText; Rec.TextFlow) { }
                field(WFlowFieldCode; Rec.CodeFlow) { }
                field(WFlowFieldInt; Rec.IntFlow) { }
                field(WFlowFieldOpt; Rec.OptFlow) { }
                field(WFlowFieldEnum; Rec.EnumFlow) { }
                field(WFlowFieldDec; Rec.DecFlow) { }
                field(WFlowFieldBool; Rec.BoolFlow) { }
                field(WFlowFieldDate; Rec.DateFlow) { }
                field(WFlowFieldBig; Rec.BigFlow) { }
                field(WFlowFieldTime; Rec.TimeFlow) { }
                field(WFlowFieldDateTime; Rec.DateTimeFlow) { }
                field(WFlowFieldGuid; Rec.GuidFlow) { }
                field(WFlowFieldDur; Rec.DurFlow) { }
                field(WHideValueText; Rec.TextValue) { HideValue = true; }
                field(WHideValueCode; Rec.CodeValue) { HideValue = true; }
                field(WHideValueInt; Rec.IntValue) { HideValue = true; }
                field(WHideValueOpt; Rec.OptValue) { HideValue = true; }
                field(WHideValueEnum; Rec.EnumValue) { HideValue = true; }
                field(WHideValueDec; Rec.DecValue) { HideValue = true; }
                field(WHideValueBool; Rec.BoolValue) { HideValue = true; }
                field(WHideValueDate; Rec.DateValue) { HideValue = true; }
                field(WHideValueBig; Rec.BigValue) { HideValue = true; }
                field(WHideValueTime; Rec.TimeValue) { HideValue = true; }
                field(WHideValueDateTime; Rec.DateTimeValue) { HideValue = true; }
                field(WHideValueGuid; Rec.GuidValue) { HideValue = true; }
                field(WHideValueDur; Rec.DurValue) { HideValue = true; }
                field(WFormatInt; Rec.IntValue) { BlankNumbers = BlankPos; }
                field(WFormatIntAuto; Rec.IntValue) { AutoFormatType = 11; AutoFormatExpression = '<Precision,1:1><Standard Format,0>'; }
                field(WFormatIntFld; Rec.IntBlank) { }
                field(WFormatOpt; Rec.OptValue) { BlankNumbers = BlankPos; }
                field(WFormatDec; Rec.DecValue) { BlankNumbers = BlankPos; }
                field(WFormatDecPlaces; Rec.DecValue) { DecimalPlaces = 3 : 3; }
                field(WFormatBig; Rec.BigValue) { BlankNumbers = BlankPos; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        OpenedText := 'Alpha';
        OpenedCode := 'BETA';
        OpenedInt := 1000;
        OpenedOpt := OpenedOpt::One;
        OpenedEnum := OpenedEnum::One;
        OpenedDec := 1.5;
        OpenedBool := true;
        OpenedDate := 20260131D;
        OpenedBig := 77;
        OpenedTime := 101500T;
        OpenedDateTime := CreateDateTime(20260131D, 101500T);
        OpenedGuid := '{11111111-2222-3333-4444-555555555555}';
        OpenedDur := 60000;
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
        VarText, OpenedText: Text[30];
        VarCode, OpenedCode: Code[20];
        VarInt, OpenedInt: Integer;
        VarOpt, OpenedOpt: Option Zero,One;
        VarEnum, OpenedEnum: Enum "TP Cue Place Kind";
        VarDec, OpenedDec: Decimal;
        VarBool, OpenedBool: Boolean;
        VarDate, OpenedDate: Date;
        VarBig, OpenedBig: BigInteger;
        VarTime, OpenedTime: Time;
        VarDateTime, OpenedDateTime: DateTime;
        VarGuid, OpenedGuid: Guid;
        VarDur, OpenedDur: Duration;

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

    local procedure EnumOf(): Enum "TP Cue Place Kind"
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

page 70108 "TP Cue In StandardDialog"
{
    PageType = StandardDialog;
    SourceTable = "TP Cue Place Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            cuegroup(PlainCues)
            {
                field(PFieldText; Rec.TextValue) { }
                field(PFieldCode; Rec.CodeValue) { }
                field(PFieldInt; Rec.IntValue) { }
                field(PFieldOpt; Rec.OptValue) { }
                field(PFieldEnum; Rec.EnumValue) { }
                field(PFieldDec; Rec.DecValue) { }
                field(PFieldBool; Rec.BoolValue) { }
                field(PFieldDate; Rec.DateValue) { }
                field(PFieldBig; Rec.BigValue) { }
                field(PFieldTime; Rec.TimeValue) { }
                field(PFieldDateTime; Rec.DateTimeValue) { }
                field(PFieldGuid; Rec.GuidValue) { }
                field(PFieldDur; Rec.DurValue) { }
                field(PVariableText; VarText) { }
                field(PVariableCode; VarCode) { }
                field(PVariableInt; VarInt) { }
                field(PVariableOpt; VarOpt) { }
                field(PVariableEnum; VarEnum) { }
                field(PVariableDec; VarDec) { }
                field(PVariableBool; VarBool) { }
                field(PVariableDate; VarDate) { }
                field(PVariableBig; VarBig) { }
                field(PVariableTime; VarTime) { }
                field(PVariableDateTime; VarDateTime) { }
                field(PVariableGuid; VarGuid) { }
                field(PVariableDur; VarDur) { }
                field(POpenedText; OpenedText) { }
                field(POpenedCode; OpenedCode) { }
                field(POpenedInt; OpenedInt) { }
                field(POpenedOpt; OpenedOpt) { }
                field(POpenedEnum; OpenedEnum) { }
                field(POpenedDec; OpenedDec) { }
                field(POpenedBool; OpenedBool) { }
                field(POpenedDate; OpenedDate) { }
                field(POpenedBig; OpenedBig) { }
                field(POpenedTime; OpenedTime) { }
                field(POpenedDateTime; OpenedDateTime) { }
                field(POpenedGuid; OpenedGuid) { }
                field(POpenedDur; OpenedDur) { }
                field(PExpressionText; TextOf()) { }
                field(PExpressionCode; CodeOf()) { }
                field(PExpressionInt; IntOf()) { }
                field(PExpressionOpt; OptOf()) { }
                field(PExpressionEnum; EnumOf()) { }
                field(PExpressionDec; DecOf()) { }
                field(PExpressionBool; BoolOf()) { }
                field(PExpressionDate; DateOf()) { }
                field(PExpressionBig; BigOf()) { }
                field(PExpressionTime; TimeOf()) { }
                field(PExpressionDateTime; DateTimeOf()) { }
                field(PExpressionGuid; GuidOf()) { }
                field(PExpressionDur; DurOf()) { }
                field(PFlowFieldText; Rec.TextFlow) { }
                field(PFlowFieldCode; Rec.CodeFlow) { }
                field(PFlowFieldInt; Rec.IntFlow) { }
                field(PFlowFieldOpt; Rec.OptFlow) { }
                field(PFlowFieldEnum; Rec.EnumFlow) { }
                field(PFlowFieldDec; Rec.DecFlow) { }
                field(PFlowFieldBool; Rec.BoolFlow) { }
                field(PFlowFieldDate; Rec.DateFlow) { }
                field(PFlowFieldBig; Rec.BigFlow) { }
                field(PFlowFieldTime; Rec.TimeFlow) { }
                field(PFlowFieldDateTime; Rec.DateTimeFlow) { }
                field(PFlowFieldGuid; Rec.GuidFlow) { }
                field(PFlowFieldDur; Rec.DurFlow) { }
                field(PHideValueText; Rec.TextValue) { HideValue = true; }
                field(PHideValueCode; Rec.CodeValue) { HideValue = true; }
                field(PHideValueInt; Rec.IntValue) { HideValue = true; }
                field(PHideValueOpt; Rec.OptValue) { HideValue = true; }
                field(PHideValueEnum; Rec.EnumValue) { HideValue = true; }
                field(PHideValueDec; Rec.DecValue) { HideValue = true; }
                field(PHideValueBool; Rec.BoolValue) { HideValue = true; }
                field(PHideValueDate; Rec.DateValue) { HideValue = true; }
                field(PHideValueBig; Rec.BigValue) { HideValue = true; }
                field(PHideValueTime; Rec.TimeValue) { HideValue = true; }
                field(PHideValueDateTime; Rec.DateTimeValue) { HideValue = true; }
                field(PHideValueGuid; Rec.GuidValue) { HideValue = true; }
                field(PHideValueDur; Rec.DurValue) { HideValue = true; }
                field(PFormatInt; Rec.IntValue) { BlankNumbers = BlankPos; }
                field(PFormatIntAuto; Rec.IntValue) { AutoFormatType = 11; AutoFormatExpression = '<Precision,1:1><Standard Format,0>'; }
                field(PFormatIntFld; Rec.IntBlank) { }
                field(PFormatOpt; Rec.OptValue) { BlankNumbers = BlankPos; }
                field(PFormatDec; Rec.DecValue) { BlankNumbers = BlankPos; }
                field(PFormatDecPlaces; Rec.DecValue) { DecimalPlaces = 3 : 3; }
                field(PFormatBig; Rec.BigValue) { BlankNumbers = BlankPos; }
            }
            cuegroup(WideCues)
            {
                CuegroupLayout = Wide;
                field(WFieldText; Rec.TextValue) { }
                field(WFieldCode; Rec.CodeValue) { }
                field(WFieldInt; Rec.IntValue) { }
                field(WFieldOpt; Rec.OptValue) { }
                field(WFieldEnum; Rec.EnumValue) { }
                field(WFieldDec; Rec.DecValue) { }
                field(WFieldBool; Rec.BoolValue) { }
                field(WFieldDate; Rec.DateValue) { }
                field(WFieldBig; Rec.BigValue) { }
                field(WFieldTime; Rec.TimeValue) { }
                field(WFieldDateTime; Rec.DateTimeValue) { }
                field(WFieldGuid; Rec.GuidValue) { }
                field(WFieldDur; Rec.DurValue) { }
                field(WVariableText; VarText) { }
                field(WVariableCode; VarCode) { }
                field(WVariableInt; VarInt) { }
                field(WVariableOpt; VarOpt) { }
                field(WVariableEnum; VarEnum) { }
                field(WVariableDec; VarDec) { }
                field(WVariableBool; VarBool) { }
                field(WVariableDate; VarDate) { }
                field(WVariableBig; VarBig) { }
                field(WVariableTime; VarTime) { }
                field(WVariableDateTime; VarDateTime) { }
                field(WVariableGuid; VarGuid) { }
                field(WVariableDur; VarDur) { }
                field(WOpenedText; OpenedText) { }
                field(WOpenedCode; OpenedCode) { }
                field(WOpenedInt; OpenedInt) { }
                field(WOpenedOpt; OpenedOpt) { }
                field(WOpenedEnum; OpenedEnum) { }
                field(WOpenedDec; OpenedDec) { }
                field(WOpenedBool; OpenedBool) { }
                field(WOpenedDate; OpenedDate) { }
                field(WOpenedBig; OpenedBig) { }
                field(WOpenedTime; OpenedTime) { }
                field(WOpenedDateTime; OpenedDateTime) { }
                field(WOpenedGuid; OpenedGuid) { }
                field(WOpenedDur; OpenedDur) { }
                field(WExpressionText; TextOf()) { }
                field(WExpressionCode; CodeOf()) { }
                field(WExpressionInt; IntOf()) { }
                field(WExpressionOpt; OptOf()) { }
                field(WExpressionEnum; EnumOf()) { }
                field(WExpressionDec; DecOf()) { }
                field(WExpressionBool; BoolOf()) { }
                field(WExpressionDate; DateOf()) { }
                field(WExpressionBig; BigOf()) { }
                field(WExpressionTime; TimeOf()) { }
                field(WExpressionDateTime; DateTimeOf()) { }
                field(WExpressionGuid; GuidOf()) { }
                field(WExpressionDur; DurOf()) { }
                field(WFlowFieldText; Rec.TextFlow) { }
                field(WFlowFieldCode; Rec.CodeFlow) { }
                field(WFlowFieldInt; Rec.IntFlow) { }
                field(WFlowFieldOpt; Rec.OptFlow) { }
                field(WFlowFieldEnum; Rec.EnumFlow) { }
                field(WFlowFieldDec; Rec.DecFlow) { }
                field(WFlowFieldBool; Rec.BoolFlow) { }
                field(WFlowFieldDate; Rec.DateFlow) { }
                field(WFlowFieldBig; Rec.BigFlow) { }
                field(WFlowFieldTime; Rec.TimeFlow) { }
                field(WFlowFieldDateTime; Rec.DateTimeFlow) { }
                field(WFlowFieldGuid; Rec.GuidFlow) { }
                field(WFlowFieldDur; Rec.DurFlow) { }
                field(WHideValueText; Rec.TextValue) { HideValue = true; }
                field(WHideValueCode; Rec.CodeValue) { HideValue = true; }
                field(WHideValueInt; Rec.IntValue) { HideValue = true; }
                field(WHideValueOpt; Rec.OptValue) { HideValue = true; }
                field(WHideValueEnum; Rec.EnumValue) { HideValue = true; }
                field(WHideValueDec; Rec.DecValue) { HideValue = true; }
                field(WHideValueBool; Rec.BoolValue) { HideValue = true; }
                field(WHideValueDate; Rec.DateValue) { HideValue = true; }
                field(WHideValueBig; Rec.BigValue) { HideValue = true; }
                field(WHideValueTime; Rec.TimeValue) { HideValue = true; }
                field(WHideValueDateTime; Rec.DateTimeValue) { HideValue = true; }
                field(WHideValueGuid; Rec.GuidValue) { HideValue = true; }
                field(WHideValueDur; Rec.DurValue) { HideValue = true; }
                field(WFormatInt; Rec.IntValue) { BlankNumbers = BlankPos; }
                field(WFormatIntAuto; Rec.IntValue) { AutoFormatType = 11; AutoFormatExpression = '<Precision,1:1><Standard Format,0>'; }
                field(WFormatIntFld; Rec.IntBlank) { }
                field(WFormatOpt; Rec.OptValue) { BlankNumbers = BlankPos; }
                field(WFormatDec; Rec.DecValue) { BlankNumbers = BlankPos; }
                field(WFormatDecPlaces; Rec.DecValue) { DecimalPlaces = 3 : 3; }
                field(WFormatBig; Rec.BigValue) { BlankNumbers = BlankPos; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        OpenedText := 'Alpha';
        OpenedCode := 'BETA';
        OpenedInt := 1000;
        OpenedOpt := OpenedOpt::One;
        OpenedEnum := OpenedEnum::One;
        OpenedDec := 1.5;
        OpenedBool := true;
        OpenedDate := 20260131D;
        OpenedBig := 77;
        OpenedTime := 101500T;
        OpenedDateTime := CreateDateTime(20260131D, 101500T);
        OpenedGuid := '{11111111-2222-3333-4444-555555555555}';
        OpenedDur := 60000;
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
        VarText, OpenedText: Text[30];
        VarCode, OpenedCode: Code[20];
        VarInt, OpenedInt: Integer;
        VarOpt, OpenedOpt: Option Zero,One;
        VarEnum, OpenedEnum: Enum "TP Cue Place Kind";
        VarDec, OpenedDec: Decimal;
        VarBool, OpenedBool: Boolean;
        VarDate, OpenedDate: Date;
        VarBig, OpenedBig: BigInteger;
        VarTime, OpenedTime: Time;
        VarDateTime, OpenedDateTime: DateTime;
        VarGuid, OpenedGuid: Guid;
        VarDur, OpenedDur: Duration;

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

    local procedure EnumOf(): Enum "TP Cue Place Kind"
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

page 70109 "TP Cue In ConfirmationDialog"
{
    PageType = ConfirmationDialog;
    SourceTable = "TP Cue Place Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            cuegroup(PlainCues)
            {
                field(PFieldText; Rec.TextValue) { }
                field(PFieldCode; Rec.CodeValue) { }
                field(PFieldInt; Rec.IntValue) { }
                field(PFieldOpt; Rec.OptValue) { }
                field(PFieldEnum; Rec.EnumValue) { }
                field(PFieldDec; Rec.DecValue) { }
                field(PFieldBool; Rec.BoolValue) { }
                field(PFieldDate; Rec.DateValue) { }
                field(PFieldBig; Rec.BigValue) { }
                field(PFieldTime; Rec.TimeValue) { }
                field(PFieldDateTime; Rec.DateTimeValue) { }
                field(PFieldGuid; Rec.GuidValue) { }
                field(PFieldDur; Rec.DurValue) { }
                field(PVariableText; VarText) { }
                field(PVariableCode; VarCode) { }
                field(PVariableInt; VarInt) { }
                field(PVariableOpt; VarOpt) { }
                field(PVariableEnum; VarEnum) { }
                field(PVariableDec; VarDec) { }
                field(PVariableBool; VarBool) { }
                field(PVariableDate; VarDate) { }
                field(PVariableBig; VarBig) { }
                field(PVariableTime; VarTime) { }
                field(PVariableDateTime; VarDateTime) { }
                field(PVariableGuid; VarGuid) { }
                field(PVariableDur; VarDur) { }
                field(POpenedText; OpenedText) { }
                field(POpenedCode; OpenedCode) { }
                field(POpenedInt; OpenedInt) { }
                field(POpenedOpt; OpenedOpt) { }
                field(POpenedEnum; OpenedEnum) { }
                field(POpenedDec; OpenedDec) { }
                field(POpenedBool; OpenedBool) { }
                field(POpenedDate; OpenedDate) { }
                field(POpenedBig; OpenedBig) { }
                field(POpenedTime; OpenedTime) { }
                field(POpenedDateTime; OpenedDateTime) { }
                field(POpenedGuid; OpenedGuid) { }
                field(POpenedDur; OpenedDur) { }
                field(PExpressionText; TextOf()) { }
                field(PExpressionCode; CodeOf()) { }
                field(PExpressionInt; IntOf()) { }
                field(PExpressionOpt; OptOf()) { }
                field(PExpressionEnum; EnumOf()) { }
                field(PExpressionDec; DecOf()) { }
                field(PExpressionBool; BoolOf()) { }
                field(PExpressionDate; DateOf()) { }
                field(PExpressionBig; BigOf()) { }
                field(PExpressionTime; TimeOf()) { }
                field(PExpressionDateTime; DateTimeOf()) { }
                field(PExpressionGuid; GuidOf()) { }
                field(PExpressionDur; DurOf()) { }
                field(PFlowFieldText; Rec.TextFlow) { }
                field(PFlowFieldCode; Rec.CodeFlow) { }
                field(PFlowFieldInt; Rec.IntFlow) { }
                field(PFlowFieldOpt; Rec.OptFlow) { }
                field(PFlowFieldEnum; Rec.EnumFlow) { }
                field(PFlowFieldDec; Rec.DecFlow) { }
                field(PFlowFieldBool; Rec.BoolFlow) { }
                field(PFlowFieldDate; Rec.DateFlow) { }
                field(PFlowFieldBig; Rec.BigFlow) { }
                field(PFlowFieldTime; Rec.TimeFlow) { }
                field(PFlowFieldDateTime; Rec.DateTimeFlow) { }
                field(PFlowFieldGuid; Rec.GuidFlow) { }
                field(PFlowFieldDur; Rec.DurFlow) { }
                field(PHideValueText; Rec.TextValue) { HideValue = true; }
                field(PHideValueCode; Rec.CodeValue) { HideValue = true; }
                field(PHideValueInt; Rec.IntValue) { HideValue = true; }
                field(PHideValueOpt; Rec.OptValue) { HideValue = true; }
                field(PHideValueEnum; Rec.EnumValue) { HideValue = true; }
                field(PHideValueDec; Rec.DecValue) { HideValue = true; }
                field(PHideValueBool; Rec.BoolValue) { HideValue = true; }
                field(PHideValueDate; Rec.DateValue) { HideValue = true; }
                field(PHideValueBig; Rec.BigValue) { HideValue = true; }
                field(PHideValueTime; Rec.TimeValue) { HideValue = true; }
                field(PHideValueDateTime; Rec.DateTimeValue) { HideValue = true; }
                field(PHideValueGuid; Rec.GuidValue) { HideValue = true; }
                field(PHideValueDur; Rec.DurValue) { HideValue = true; }
                field(PFormatInt; Rec.IntValue) { BlankNumbers = BlankPos; }
                field(PFormatIntAuto; Rec.IntValue) { AutoFormatType = 11; AutoFormatExpression = '<Precision,1:1><Standard Format,0>'; }
                field(PFormatIntFld; Rec.IntBlank) { }
                field(PFormatOpt; Rec.OptValue) { BlankNumbers = BlankPos; }
                field(PFormatDec; Rec.DecValue) { BlankNumbers = BlankPos; }
                field(PFormatDecPlaces; Rec.DecValue) { DecimalPlaces = 3 : 3; }
                field(PFormatBig; Rec.BigValue) { BlankNumbers = BlankPos; }
            }
            cuegroup(WideCues)
            {
                CuegroupLayout = Wide;
                field(WFieldText; Rec.TextValue) { }
                field(WFieldCode; Rec.CodeValue) { }
                field(WFieldInt; Rec.IntValue) { }
                field(WFieldOpt; Rec.OptValue) { }
                field(WFieldEnum; Rec.EnumValue) { }
                field(WFieldDec; Rec.DecValue) { }
                field(WFieldBool; Rec.BoolValue) { }
                field(WFieldDate; Rec.DateValue) { }
                field(WFieldBig; Rec.BigValue) { }
                field(WFieldTime; Rec.TimeValue) { }
                field(WFieldDateTime; Rec.DateTimeValue) { }
                field(WFieldGuid; Rec.GuidValue) { }
                field(WFieldDur; Rec.DurValue) { }
                field(WVariableText; VarText) { }
                field(WVariableCode; VarCode) { }
                field(WVariableInt; VarInt) { }
                field(WVariableOpt; VarOpt) { }
                field(WVariableEnum; VarEnum) { }
                field(WVariableDec; VarDec) { }
                field(WVariableBool; VarBool) { }
                field(WVariableDate; VarDate) { }
                field(WVariableBig; VarBig) { }
                field(WVariableTime; VarTime) { }
                field(WVariableDateTime; VarDateTime) { }
                field(WVariableGuid; VarGuid) { }
                field(WVariableDur; VarDur) { }
                field(WOpenedText; OpenedText) { }
                field(WOpenedCode; OpenedCode) { }
                field(WOpenedInt; OpenedInt) { }
                field(WOpenedOpt; OpenedOpt) { }
                field(WOpenedEnum; OpenedEnum) { }
                field(WOpenedDec; OpenedDec) { }
                field(WOpenedBool; OpenedBool) { }
                field(WOpenedDate; OpenedDate) { }
                field(WOpenedBig; OpenedBig) { }
                field(WOpenedTime; OpenedTime) { }
                field(WOpenedDateTime; OpenedDateTime) { }
                field(WOpenedGuid; OpenedGuid) { }
                field(WOpenedDur; OpenedDur) { }
                field(WExpressionText; TextOf()) { }
                field(WExpressionCode; CodeOf()) { }
                field(WExpressionInt; IntOf()) { }
                field(WExpressionOpt; OptOf()) { }
                field(WExpressionEnum; EnumOf()) { }
                field(WExpressionDec; DecOf()) { }
                field(WExpressionBool; BoolOf()) { }
                field(WExpressionDate; DateOf()) { }
                field(WExpressionBig; BigOf()) { }
                field(WExpressionTime; TimeOf()) { }
                field(WExpressionDateTime; DateTimeOf()) { }
                field(WExpressionGuid; GuidOf()) { }
                field(WExpressionDur; DurOf()) { }
                field(WFlowFieldText; Rec.TextFlow) { }
                field(WFlowFieldCode; Rec.CodeFlow) { }
                field(WFlowFieldInt; Rec.IntFlow) { }
                field(WFlowFieldOpt; Rec.OptFlow) { }
                field(WFlowFieldEnum; Rec.EnumFlow) { }
                field(WFlowFieldDec; Rec.DecFlow) { }
                field(WFlowFieldBool; Rec.BoolFlow) { }
                field(WFlowFieldDate; Rec.DateFlow) { }
                field(WFlowFieldBig; Rec.BigFlow) { }
                field(WFlowFieldTime; Rec.TimeFlow) { }
                field(WFlowFieldDateTime; Rec.DateTimeFlow) { }
                field(WFlowFieldGuid; Rec.GuidFlow) { }
                field(WFlowFieldDur; Rec.DurFlow) { }
                field(WHideValueText; Rec.TextValue) { HideValue = true; }
                field(WHideValueCode; Rec.CodeValue) { HideValue = true; }
                field(WHideValueInt; Rec.IntValue) { HideValue = true; }
                field(WHideValueOpt; Rec.OptValue) { HideValue = true; }
                field(WHideValueEnum; Rec.EnumValue) { HideValue = true; }
                field(WHideValueDec; Rec.DecValue) { HideValue = true; }
                field(WHideValueBool; Rec.BoolValue) { HideValue = true; }
                field(WHideValueDate; Rec.DateValue) { HideValue = true; }
                field(WHideValueBig; Rec.BigValue) { HideValue = true; }
                field(WHideValueTime; Rec.TimeValue) { HideValue = true; }
                field(WHideValueDateTime; Rec.DateTimeValue) { HideValue = true; }
                field(WHideValueGuid; Rec.GuidValue) { HideValue = true; }
                field(WHideValueDur; Rec.DurValue) { HideValue = true; }
                field(WFormatInt; Rec.IntValue) { BlankNumbers = BlankPos; }
                field(WFormatIntAuto; Rec.IntValue) { AutoFormatType = 11; AutoFormatExpression = '<Precision,1:1><Standard Format,0>'; }
                field(WFormatIntFld; Rec.IntBlank) { }
                field(WFormatOpt; Rec.OptValue) { BlankNumbers = BlankPos; }
                field(WFormatDec; Rec.DecValue) { BlankNumbers = BlankPos; }
                field(WFormatDecPlaces; Rec.DecValue) { DecimalPlaces = 3 : 3; }
                field(WFormatBig; Rec.BigValue) { BlankNumbers = BlankPos; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        OpenedText := 'Alpha';
        OpenedCode := 'BETA';
        OpenedInt := 1000;
        OpenedOpt := OpenedOpt::One;
        OpenedEnum := OpenedEnum::One;
        OpenedDec := 1.5;
        OpenedBool := true;
        OpenedDate := 20260131D;
        OpenedBig := 77;
        OpenedTime := 101500T;
        OpenedDateTime := CreateDateTime(20260131D, 101500T);
        OpenedGuid := '{11111111-2222-3333-4444-555555555555}';
        OpenedDur := 60000;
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
        VarText, OpenedText: Text[30];
        VarCode, OpenedCode: Code[20];
        VarInt, OpenedInt: Integer;
        VarOpt, OpenedOpt: Option Zero,One;
        VarEnum, OpenedEnum: Enum "TP Cue Place Kind";
        VarDec, OpenedDec: Decimal;
        VarBool, OpenedBool: Boolean;
        VarDate, OpenedDate: Date;
        VarBig, OpenedBig: BigInteger;
        VarTime, OpenedTime: Time;
        VarDateTime, OpenedDateTime: DateTime;
        VarGuid, OpenedGuid: Guid;
        VarDur, OpenedDur: Duration;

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

    local procedure EnumOf(): Enum "TP Cue Place Kind"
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

page 70110 "TP Cue In NoPageType"
{
    SourceTable = "TP Cue Place Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            cuegroup(PlainCues)
            {
                field(PFieldText; Rec.TextValue) { }
                field(PFieldCode; Rec.CodeValue) { }
                field(PFieldInt; Rec.IntValue) { }
                field(PFieldOpt; Rec.OptValue) { }
                field(PFieldEnum; Rec.EnumValue) { }
                field(PFieldDec; Rec.DecValue) { }
                field(PFieldBool; Rec.BoolValue) { }
                field(PFieldDate; Rec.DateValue) { }
                field(PFieldBig; Rec.BigValue) { }
                field(PFieldTime; Rec.TimeValue) { }
                field(PFieldDateTime; Rec.DateTimeValue) { }
                field(PFieldGuid; Rec.GuidValue) { }
                field(PFieldDur; Rec.DurValue) { }
                field(PVariableText; VarText) { }
                field(PVariableCode; VarCode) { }
                field(PVariableInt; VarInt) { }
                field(PVariableOpt; VarOpt) { }
                field(PVariableEnum; VarEnum) { }
                field(PVariableDec; VarDec) { }
                field(PVariableBool; VarBool) { }
                field(PVariableDate; VarDate) { }
                field(PVariableBig; VarBig) { }
                field(PVariableTime; VarTime) { }
                field(PVariableDateTime; VarDateTime) { }
                field(PVariableGuid; VarGuid) { }
                field(PVariableDur; VarDur) { }
                field(POpenedText; OpenedText) { }
                field(POpenedCode; OpenedCode) { }
                field(POpenedInt; OpenedInt) { }
                field(POpenedOpt; OpenedOpt) { }
                field(POpenedEnum; OpenedEnum) { }
                field(POpenedDec; OpenedDec) { }
                field(POpenedBool; OpenedBool) { }
                field(POpenedDate; OpenedDate) { }
                field(POpenedBig; OpenedBig) { }
                field(POpenedTime; OpenedTime) { }
                field(POpenedDateTime; OpenedDateTime) { }
                field(POpenedGuid; OpenedGuid) { }
                field(POpenedDur; OpenedDur) { }
                field(PExpressionText; TextOf()) { }
                field(PExpressionCode; CodeOf()) { }
                field(PExpressionInt; IntOf()) { }
                field(PExpressionOpt; OptOf()) { }
                field(PExpressionEnum; EnumOf()) { }
                field(PExpressionDec; DecOf()) { }
                field(PExpressionBool; BoolOf()) { }
                field(PExpressionDate; DateOf()) { }
                field(PExpressionBig; BigOf()) { }
                field(PExpressionTime; TimeOf()) { }
                field(PExpressionDateTime; DateTimeOf()) { }
                field(PExpressionGuid; GuidOf()) { }
                field(PExpressionDur; DurOf()) { }
                field(PFlowFieldText; Rec.TextFlow) { }
                field(PFlowFieldCode; Rec.CodeFlow) { }
                field(PFlowFieldInt; Rec.IntFlow) { }
                field(PFlowFieldOpt; Rec.OptFlow) { }
                field(PFlowFieldEnum; Rec.EnumFlow) { }
                field(PFlowFieldDec; Rec.DecFlow) { }
                field(PFlowFieldBool; Rec.BoolFlow) { }
                field(PFlowFieldDate; Rec.DateFlow) { }
                field(PFlowFieldBig; Rec.BigFlow) { }
                field(PFlowFieldTime; Rec.TimeFlow) { }
                field(PFlowFieldDateTime; Rec.DateTimeFlow) { }
                field(PFlowFieldGuid; Rec.GuidFlow) { }
                field(PFlowFieldDur; Rec.DurFlow) { }
                field(PHideValueText; Rec.TextValue) { HideValue = true; }
                field(PHideValueCode; Rec.CodeValue) { HideValue = true; }
                field(PHideValueInt; Rec.IntValue) { HideValue = true; }
                field(PHideValueOpt; Rec.OptValue) { HideValue = true; }
                field(PHideValueEnum; Rec.EnumValue) { HideValue = true; }
                field(PHideValueDec; Rec.DecValue) { HideValue = true; }
                field(PHideValueBool; Rec.BoolValue) { HideValue = true; }
                field(PHideValueDate; Rec.DateValue) { HideValue = true; }
                field(PHideValueBig; Rec.BigValue) { HideValue = true; }
                field(PHideValueTime; Rec.TimeValue) { HideValue = true; }
                field(PHideValueDateTime; Rec.DateTimeValue) { HideValue = true; }
                field(PHideValueGuid; Rec.GuidValue) { HideValue = true; }
                field(PHideValueDur; Rec.DurValue) { HideValue = true; }
                field(PFormatInt; Rec.IntValue) { BlankNumbers = BlankPos; }
                field(PFormatIntAuto; Rec.IntValue) { AutoFormatType = 11; AutoFormatExpression = '<Precision,1:1><Standard Format,0>'; }
                field(PFormatIntFld; Rec.IntBlank) { }
                field(PFormatOpt; Rec.OptValue) { BlankNumbers = BlankPos; }
                field(PFormatDec; Rec.DecValue) { BlankNumbers = BlankPos; }
                field(PFormatDecPlaces; Rec.DecValue) { DecimalPlaces = 3 : 3; }
                field(PFormatBig; Rec.BigValue) { BlankNumbers = BlankPos; }
            }
            cuegroup(WideCues)
            {
                CuegroupLayout = Wide;
                field(WFieldText; Rec.TextValue) { }
                field(WFieldCode; Rec.CodeValue) { }
                field(WFieldInt; Rec.IntValue) { }
                field(WFieldOpt; Rec.OptValue) { }
                field(WFieldEnum; Rec.EnumValue) { }
                field(WFieldDec; Rec.DecValue) { }
                field(WFieldBool; Rec.BoolValue) { }
                field(WFieldDate; Rec.DateValue) { }
                field(WFieldBig; Rec.BigValue) { }
                field(WFieldTime; Rec.TimeValue) { }
                field(WFieldDateTime; Rec.DateTimeValue) { }
                field(WFieldGuid; Rec.GuidValue) { }
                field(WFieldDur; Rec.DurValue) { }
                field(WVariableText; VarText) { }
                field(WVariableCode; VarCode) { }
                field(WVariableInt; VarInt) { }
                field(WVariableOpt; VarOpt) { }
                field(WVariableEnum; VarEnum) { }
                field(WVariableDec; VarDec) { }
                field(WVariableBool; VarBool) { }
                field(WVariableDate; VarDate) { }
                field(WVariableBig; VarBig) { }
                field(WVariableTime; VarTime) { }
                field(WVariableDateTime; VarDateTime) { }
                field(WVariableGuid; VarGuid) { }
                field(WVariableDur; VarDur) { }
                field(WOpenedText; OpenedText) { }
                field(WOpenedCode; OpenedCode) { }
                field(WOpenedInt; OpenedInt) { }
                field(WOpenedOpt; OpenedOpt) { }
                field(WOpenedEnum; OpenedEnum) { }
                field(WOpenedDec; OpenedDec) { }
                field(WOpenedBool; OpenedBool) { }
                field(WOpenedDate; OpenedDate) { }
                field(WOpenedBig; OpenedBig) { }
                field(WOpenedTime; OpenedTime) { }
                field(WOpenedDateTime; OpenedDateTime) { }
                field(WOpenedGuid; OpenedGuid) { }
                field(WOpenedDur; OpenedDur) { }
                field(WExpressionText; TextOf()) { }
                field(WExpressionCode; CodeOf()) { }
                field(WExpressionInt; IntOf()) { }
                field(WExpressionOpt; OptOf()) { }
                field(WExpressionEnum; EnumOf()) { }
                field(WExpressionDec; DecOf()) { }
                field(WExpressionBool; BoolOf()) { }
                field(WExpressionDate; DateOf()) { }
                field(WExpressionBig; BigOf()) { }
                field(WExpressionTime; TimeOf()) { }
                field(WExpressionDateTime; DateTimeOf()) { }
                field(WExpressionGuid; GuidOf()) { }
                field(WExpressionDur; DurOf()) { }
                field(WFlowFieldText; Rec.TextFlow) { }
                field(WFlowFieldCode; Rec.CodeFlow) { }
                field(WFlowFieldInt; Rec.IntFlow) { }
                field(WFlowFieldOpt; Rec.OptFlow) { }
                field(WFlowFieldEnum; Rec.EnumFlow) { }
                field(WFlowFieldDec; Rec.DecFlow) { }
                field(WFlowFieldBool; Rec.BoolFlow) { }
                field(WFlowFieldDate; Rec.DateFlow) { }
                field(WFlowFieldBig; Rec.BigFlow) { }
                field(WFlowFieldTime; Rec.TimeFlow) { }
                field(WFlowFieldDateTime; Rec.DateTimeFlow) { }
                field(WFlowFieldGuid; Rec.GuidFlow) { }
                field(WFlowFieldDur; Rec.DurFlow) { }
                field(WHideValueText; Rec.TextValue) { HideValue = true; }
                field(WHideValueCode; Rec.CodeValue) { HideValue = true; }
                field(WHideValueInt; Rec.IntValue) { HideValue = true; }
                field(WHideValueOpt; Rec.OptValue) { HideValue = true; }
                field(WHideValueEnum; Rec.EnumValue) { HideValue = true; }
                field(WHideValueDec; Rec.DecValue) { HideValue = true; }
                field(WHideValueBool; Rec.BoolValue) { HideValue = true; }
                field(WHideValueDate; Rec.DateValue) { HideValue = true; }
                field(WHideValueBig; Rec.BigValue) { HideValue = true; }
                field(WHideValueTime; Rec.TimeValue) { HideValue = true; }
                field(WHideValueDateTime; Rec.DateTimeValue) { HideValue = true; }
                field(WHideValueGuid; Rec.GuidValue) { HideValue = true; }
                field(WHideValueDur; Rec.DurValue) { HideValue = true; }
                field(WFormatInt; Rec.IntValue) { BlankNumbers = BlankPos; }
                field(WFormatIntAuto; Rec.IntValue) { AutoFormatType = 11; AutoFormatExpression = '<Precision,1:1><Standard Format,0>'; }
                field(WFormatIntFld; Rec.IntBlank) { }
                field(WFormatOpt; Rec.OptValue) { BlankNumbers = BlankPos; }
                field(WFormatDec; Rec.DecValue) { BlankNumbers = BlankPos; }
                field(WFormatDecPlaces; Rec.DecValue) { DecimalPlaces = 3 : 3; }
                field(WFormatBig; Rec.BigValue) { BlankNumbers = BlankPos; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        OpenedText := 'Alpha';
        OpenedCode := 'BETA';
        OpenedInt := 1000;
        OpenedOpt := OpenedOpt::One;
        OpenedEnum := OpenedEnum::One;
        OpenedDec := 1.5;
        OpenedBool := true;
        OpenedDate := 20260131D;
        OpenedBig := 77;
        OpenedTime := 101500T;
        OpenedDateTime := CreateDateTime(20260131D, 101500T);
        OpenedGuid := '{11111111-2222-3333-4444-555555555555}';
        OpenedDur := 60000;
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
        VarText, OpenedText: Text[30];
        VarCode, OpenedCode: Code[20];
        VarInt, OpenedInt: Integer;
        VarOpt, OpenedOpt: Option Zero,One;
        VarEnum, OpenedEnum: Enum "TP Cue Place Kind";
        VarDec, OpenedDec: Decimal;
        VarBool, OpenedBool: Boolean;
        VarDate, OpenedDate: Date;
        VarBig, OpenedBig: BigInteger;
        VarTime, OpenedTime: Time;
        VarDateTime, OpenedDateTime: DateTime;
        VarGuid, OpenedGuid: Guid;
        VarDur, OpenedDur: Duration;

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

    local procedure EnumOf(): Enum "TP Cue Place Kind"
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

page 70111 "TP Cue In CardPart"
{
    PageType = CardPart;
    SourceTable = "TP Cue Place Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            cuegroup(PlainCues)
            {
                field(PFieldText; Rec.TextValue) { }
                field(PFieldCode; Rec.CodeValue) { }
                field(PFieldInt; Rec.IntValue) { }
                field(PFieldOpt; Rec.OptValue) { }
                field(PFieldEnum; Rec.EnumValue) { }
                field(PFieldDec; Rec.DecValue) { }
                field(PFieldBool; Rec.BoolValue) { }
                field(PFieldDate; Rec.DateValue) { }
                field(PFieldBig; Rec.BigValue) { }
                field(PFieldTime; Rec.TimeValue) { }
                field(PFieldDateTime; Rec.DateTimeValue) { }
                field(PFieldGuid; Rec.GuidValue) { }
                field(PFieldDur; Rec.DurValue) { }
                field(PVariableText; VarText) { }
                field(PVariableCode; VarCode) { }
                field(PVariableInt; VarInt) { }
                field(PVariableOpt; VarOpt) { }
                field(PVariableEnum; VarEnum) { }
                field(PVariableDec; VarDec) { }
                field(PVariableBool; VarBool) { }
                field(PVariableDate; VarDate) { }
                field(PVariableBig; VarBig) { }
                field(PVariableTime; VarTime) { }
                field(PVariableDateTime; VarDateTime) { }
                field(PVariableGuid; VarGuid) { }
                field(PVariableDur; VarDur) { }
                field(POpenedText; OpenedText) { }
                field(POpenedCode; OpenedCode) { }
                field(POpenedInt; OpenedInt) { }
                field(POpenedOpt; OpenedOpt) { }
                field(POpenedEnum; OpenedEnum) { }
                field(POpenedDec; OpenedDec) { }
                field(POpenedBool; OpenedBool) { }
                field(POpenedDate; OpenedDate) { }
                field(POpenedBig; OpenedBig) { }
                field(POpenedTime; OpenedTime) { }
                field(POpenedDateTime; OpenedDateTime) { }
                field(POpenedGuid; OpenedGuid) { }
                field(POpenedDur; OpenedDur) { }
                field(PExpressionText; TextOf()) { }
                field(PExpressionCode; CodeOf()) { }
                field(PExpressionInt; IntOf()) { }
                field(PExpressionOpt; OptOf()) { }
                field(PExpressionEnum; EnumOf()) { }
                field(PExpressionDec; DecOf()) { }
                field(PExpressionBool; BoolOf()) { }
                field(PExpressionDate; DateOf()) { }
                field(PExpressionBig; BigOf()) { }
                field(PExpressionTime; TimeOf()) { }
                field(PExpressionDateTime; DateTimeOf()) { }
                field(PExpressionGuid; GuidOf()) { }
                field(PExpressionDur; DurOf()) { }
                field(PFlowFieldText; Rec.TextFlow) { }
                field(PFlowFieldCode; Rec.CodeFlow) { }
                field(PFlowFieldInt; Rec.IntFlow) { }
                field(PFlowFieldOpt; Rec.OptFlow) { }
                field(PFlowFieldEnum; Rec.EnumFlow) { }
                field(PFlowFieldDec; Rec.DecFlow) { }
                field(PFlowFieldBool; Rec.BoolFlow) { }
                field(PFlowFieldDate; Rec.DateFlow) { }
                field(PFlowFieldBig; Rec.BigFlow) { }
                field(PFlowFieldTime; Rec.TimeFlow) { }
                field(PFlowFieldDateTime; Rec.DateTimeFlow) { }
                field(PFlowFieldGuid; Rec.GuidFlow) { }
                field(PFlowFieldDur; Rec.DurFlow) { }
                field(PHideValueText; Rec.TextValue) { HideValue = true; }
                field(PHideValueCode; Rec.CodeValue) { HideValue = true; }
                field(PHideValueInt; Rec.IntValue) { HideValue = true; }
                field(PHideValueOpt; Rec.OptValue) { HideValue = true; }
                field(PHideValueEnum; Rec.EnumValue) { HideValue = true; }
                field(PHideValueDec; Rec.DecValue) { HideValue = true; }
                field(PHideValueBool; Rec.BoolValue) { HideValue = true; }
                field(PHideValueDate; Rec.DateValue) { HideValue = true; }
                field(PHideValueBig; Rec.BigValue) { HideValue = true; }
                field(PHideValueTime; Rec.TimeValue) { HideValue = true; }
                field(PHideValueDateTime; Rec.DateTimeValue) { HideValue = true; }
                field(PHideValueGuid; Rec.GuidValue) { HideValue = true; }
                field(PHideValueDur; Rec.DurValue) { HideValue = true; }
                field(PFormatInt; Rec.IntValue) { BlankNumbers = BlankPos; }
                field(PFormatIntAuto; Rec.IntValue) { AutoFormatType = 11; AutoFormatExpression = '<Precision,1:1><Standard Format,0>'; }
                field(PFormatIntFld; Rec.IntBlank) { }
                field(PFormatOpt; Rec.OptValue) { BlankNumbers = BlankPos; }
                field(PFormatDec; Rec.DecValue) { BlankNumbers = BlankPos; }
                field(PFormatDecPlaces; Rec.DecValue) { DecimalPlaces = 3 : 3; }
                field(PFormatBig; Rec.BigValue) { BlankNumbers = BlankPos; }
            }
            cuegroup(WideCues)
            {
                CuegroupLayout = Wide;
                field(WFieldText; Rec.TextValue) { }
                field(WFieldCode; Rec.CodeValue) { }
                field(WFieldInt; Rec.IntValue) { }
                field(WFieldOpt; Rec.OptValue) { }
                field(WFieldEnum; Rec.EnumValue) { }
                field(WFieldDec; Rec.DecValue) { }
                field(WFieldBool; Rec.BoolValue) { }
                field(WFieldDate; Rec.DateValue) { }
                field(WFieldBig; Rec.BigValue) { }
                field(WFieldTime; Rec.TimeValue) { }
                field(WFieldDateTime; Rec.DateTimeValue) { }
                field(WFieldGuid; Rec.GuidValue) { }
                field(WFieldDur; Rec.DurValue) { }
                field(WVariableText; VarText) { }
                field(WVariableCode; VarCode) { }
                field(WVariableInt; VarInt) { }
                field(WVariableOpt; VarOpt) { }
                field(WVariableEnum; VarEnum) { }
                field(WVariableDec; VarDec) { }
                field(WVariableBool; VarBool) { }
                field(WVariableDate; VarDate) { }
                field(WVariableBig; VarBig) { }
                field(WVariableTime; VarTime) { }
                field(WVariableDateTime; VarDateTime) { }
                field(WVariableGuid; VarGuid) { }
                field(WVariableDur; VarDur) { }
                field(WOpenedText; OpenedText) { }
                field(WOpenedCode; OpenedCode) { }
                field(WOpenedInt; OpenedInt) { }
                field(WOpenedOpt; OpenedOpt) { }
                field(WOpenedEnum; OpenedEnum) { }
                field(WOpenedDec; OpenedDec) { }
                field(WOpenedBool; OpenedBool) { }
                field(WOpenedDate; OpenedDate) { }
                field(WOpenedBig; OpenedBig) { }
                field(WOpenedTime; OpenedTime) { }
                field(WOpenedDateTime; OpenedDateTime) { }
                field(WOpenedGuid; OpenedGuid) { }
                field(WOpenedDur; OpenedDur) { }
                field(WExpressionText; TextOf()) { }
                field(WExpressionCode; CodeOf()) { }
                field(WExpressionInt; IntOf()) { }
                field(WExpressionOpt; OptOf()) { }
                field(WExpressionEnum; EnumOf()) { }
                field(WExpressionDec; DecOf()) { }
                field(WExpressionBool; BoolOf()) { }
                field(WExpressionDate; DateOf()) { }
                field(WExpressionBig; BigOf()) { }
                field(WExpressionTime; TimeOf()) { }
                field(WExpressionDateTime; DateTimeOf()) { }
                field(WExpressionGuid; GuidOf()) { }
                field(WExpressionDur; DurOf()) { }
                field(WFlowFieldText; Rec.TextFlow) { }
                field(WFlowFieldCode; Rec.CodeFlow) { }
                field(WFlowFieldInt; Rec.IntFlow) { }
                field(WFlowFieldOpt; Rec.OptFlow) { }
                field(WFlowFieldEnum; Rec.EnumFlow) { }
                field(WFlowFieldDec; Rec.DecFlow) { }
                field(WFlowFieldBool; Rec.BoolFlow) { }
                field(WFlowFieldDate; Rec.DateFlow) { }
                field(WFlowFieldBig; Rec.BigFlow) { }
                field(WFlowFieldTime; Rec.TimeFlow) { }
                field(WFlowFieldDateTime; Rec.DateTimeFlow) { }
                field(WFlowFieldGuid; Rec.GuidFlow) { }
                field(WFlowFieldDur; Rec.DurFlow) { }
                field(WHideValueText; Rec.TextValue) { HideValue = true; }
                field(WHideValueCode; Rec.CodeValue) { HideValue = true; }
                field(WHideValueInt; Rec.IntValue) { HideValue = true; }
                field(WHideValueOpt; Rec.OptValue) { HideValue = true; }
                field(WHideValueEnum; Rec.EnumValue) { HideValue = true; }
                field(WHideValueDec; Rec.DecValue) { HideValue = true; }
                field(WHideValueBool; Rec.BoolValue) { HideValue = true; }
                field(WHideValueDate; Rec.DateValue) { HideValue = true; }
                field(WHideValueBig; Rec.BigValue) { HideValue = true; }
                field(WHideValueTime; Rec.TimeValue) { HideValue = true; }
                field(WHideValueDateTime; Rec.DateTimeValue) { HideValue = true; }
                field(WHideValueGuid; Rec.GuidValue) { HideValue = true; }
                field(WHideValueDur; Rec.DurValue) { HideValue = true; }
                field(WFormatInt; Rec.IntValue) { BlankNumbers = BlankPos; }
                field(WFormatIntAuto; Rec.IntValue) { AutoFormatType = 11; AutoFormatExpression = '<Precision,1:1><Standard Format,0>'; }
                field(WFormatIntFld; Rec.IntBlank) { }
                field(WFormatOpt; Rec.OptValue) { BlankNumbers = BlankPos; }
                field(WFormatDec; Rec.DecValue) { BlankNumbers = BlankPos; }
                field(WFormatDecPlaces; Rec.DecValue) { DecimalPlaces = 3 : 3; }
                field(WFormatBig; Rec.BigValue) { BlankNumbers = BlankPos; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        OpenedText := 'Alpha';
        OpenedCode := 'BETA';
        OpenedInt := 1000;
        OpenedOpt := OpenedOpt::One;
        OpenedEnum := OpenedEnum::One;
        OpenedDec := 1.5;
        OpenedBool := true;
        OpenedDate := 20260131D;
        OpenedBig := 77;
        OpenedTime := 101500T;
        OpenedDateTime := CreateDateTime(20260131D, 101500T);
        OpenedGuid := '{11111111-2222-3333-4444-555555555555}';
        OpenedDur := 60000;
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
        VarText, OpenedText: Text[30];
        VarCode, OpenedCode: Code[20];
        VarInt, OpenedInt: Integer;
        VarOpt, OpenedOpt: Option Zero,One;
        VarEnum, OpenedEnum: Enum "TP Cue Place Kind";
        VarDec, OpenedDec: Decimal;
        VarBool, OpenedBool: Boolean;
        VarDate, OpenedDate: Date;
        VarBig, OpenedBig: BigInteger;
        VarTime, OpenedTime: Time;
        VarDateTime, OpenedDateTime: DateTime;
        VarGuid, OpenedGuid: Guid;
        VarDur, OpenedDur: Duration;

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

    local procedure EnumOf(): Enum "TP Cue Place Kind"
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

page 70112 "TP Cue In ListPart"
{
    PageType = ListPart;
    SourceTable = "TP Cue Place Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            cuegroup(PlainCues)
            {
                field(PFieldText; Rec.TextValue) { }
                field(PFieldCode; Rec.CodeValue) { }
                field(PFieldInt; Rec.IntValue) { }
                field(PFieldOpt; Rec.OptValue) { }
                field(PFieldEnum; Rec.EnumValue) { }
                field(PFieldDec; Rec.DecValue) { }
                field(PFieldBool; Rec.BoolValue) { }
                field(PFieldDate; Rec.DateValue) { }
                field(PFieldBig; Rec.BigValue) { }
                field(PFieldTime; Rec.TimeValue) { }
                field(PFieldDateTime; Rec.DateTimeValue) { }
                field(PFieldGuid; Rec.GuidValue) { }
                field(PFieldDur; Rec.DurValue) { }
                field(PVariableText; VarText) { }
                field(PVariableCode; VarCode) { }
                field(PVariableInt; VarInt) { }
                field(PVariableOpt; VarOpt) { }
                field(PVariableEnum; VarEnum) { }
                field(PVariableDec; VarDec) { }
                field(PVariableBool; VarBool) { }
                field(PVariableDate; VarDate) { }
                field(PVariableBig; VarBig) { }
                field(PVariableTime; VarTime) { }
                field(PVariableDateTime; VarDateTime) { }
                field(PVariableGuid; VarGuid) { }
                field(PVariableDur; VarDur) { }
                field(POpenedText; OpenedText) { }
                field(POpenedCode; OpenedCode) { }
                field(POpenedInt; OpenedInt) { }
                field(POpenedOpt; OpenedOpt) { }
                field(POpenedEnum; OpenedEnum) { }
                field(POpenedDec; OpenedDec) { }
                field(POpenedBool; OpenedBool) { }
                field(POpenedDate; OpenedDate) { }
                field(POpenedBig; OpenedBig) { }
                field(POpenedTime; OpenedTime) { }
                field(POpenedDateTime; OpenedDateTime) { }
                field(POpenedGuid; OpenedGuid) { }
                field(POpenedDur; OpenedDur) { }
                field(PExpressionText; TextOf()) { }
                field(PExpressionCode; CodeOf()) { }
                field(PExpressionInt; IntOf()) { }
                field(PExpressionOpt; OptOf()) { }
                field(PExpressionEnum; EnumOf()) { }
                field(PExpressionDec; DecOf()) { }
                field(PExpressionBool; BoolOf()) { }
                field(PExpressionDate; DateOf()) { }
                field(PExpressionBig; BigOf()) { }
                field(PExpressionTime; TimeOf()) { }
                field(PExpressionDateTime; DateTimeOf()) { }
                field(PExpressionGuid; GuidOf()) { }
                field(PExpressionDur; DurOf()) { }
                field(PFlowFieldText; Rec.TextFlow) { }
                field(PFlowFieldCode; Rec.CodeFlow) { }
                field(PFlowFieldInt; Rec.IntFlow) { }
                field(PFlowFieldOpt; Rec.OptFlow) { }
                field(PFlowFieldEnum; Rec.EnumFlow) { }
                field(PFlowFieldDec; Rec.DecFlow) { }
                field(PFlowFieldBool; Rec.BoolFlow) { }
                field(PFlowFieldDate; Rec.DateFlow) { }
                field(PFlowFieldBig; Rec.BigFlow) { }
                field(PFlowFieldTime; Rec.TimeFlow) { }
                field(PFlowFieldDateTime; Rec.DateTimeFlow) { }
                field(PFlowFieldGuid; Rec.GuidFlow) { }
                field(PFlowFieldDur; Rec.DurFlow) { }
                field(PHideValueText; Rec.TextValue) { HideValue = true; }
                field(PHideValueCode; Rec.CodeValue) { HideValue = true; }
                field(PHideValueInt; Rec.IntValue) { HideValue = true; }
                field(PHideValueOpt; Rec.OptValue) { HideValue = true; }
                field(PHideValueEnum; Rec.EnumValue) { HideValue = true; }
                field(PHideValueDec; Rec.DecValue) { HideValue = true; }
                field(PHideValueBool; Rec.BoolValue) { HideValue = true; }
                field(PHideValueDate; Rec.DateValue) { HideValue = true; }
                field(PHideValueBig; Rec.BigValue) { HideValue = true; }
                field(PHideValueTime; Rec.TimeValue) { HideValue = true; }
                field(PHideValueDateTime; Rec.DateTimeValue) { HideValue = true; }
                field(PHideValueGuid; Rec.GuidValue) { HideValue = true; }
                field(PHideValueDur; Rec.DurValue) { HideValue = true; }
                field(PFormatInt; Rec.IntValue) { BlankNumbers = BlankPos; }
                field(PFormatIntAuto; Rec.IntValue) { AutoFormatType = 11; AutoFormatExpression = '<Precision,1:1><Standard Format,0>'; }
                field(PFormatIntFld; Rec.IntBlank) { }
                field(PFormatOpt; Rec.OptValue) { BlankNumbers = BlankPos; }
                field(PFormatDec; Rec.DecValue) { BlankNumbers = BlankPos; }
                field(PFormatDecPlaces; Rec.DecValue) { DecimalPlaces = 3 : 3; }
                field(PFormatBig; Rec.BigValue) { BlankNumbers = BlankPos; }
            }
            cuegroup(WideCues)
            {
                CuegroupLayout = Wide;
                field(WFieldText; Rec.TextValue) { }
                field(WFieldCode; Rec.CodeValue) { }
                field(WFieldInt; Rec.IntValue) { }
                field(WFieldOpt; Rec.OptValue) { }
                field(WFieldEnum; Rec.EnumValue) { }
                field(WFieldDec; Rec.DecValue) { }
                field(WFieldBool; Rec.BoolValue) { }
                field(WFieldDate; Rec.DateValue) { }
                field(WFieldBig; Rec.BigValue) { }
                field(WFieldTime; Rec.TimeValue) { }
                field(WFieldDateTime; Rec.DateTimeValue) { }
                field(WFieldGuid; Rec.GuidValue) { }
                field(WFieldDur; Rec.DurValue) { }
                field(WVariableText; VarText) { }
                field(WVariableCode; VarCode) { }
                field(WVariableInt; VarInt) { }
                field(WVariableOpt; VarOpt) { }
                field(WVariableEnum; VarEnum) { }
                field(WVariableDec; VarDec) { }
                field(WVariableBool; VarBool) { }
                field(WVariableDate; VarDate) { }
                field(WVariableBig; VarBig) { }
                field(WVariableTime; VarTime) { }
                field(WVariableDateTime; VarDateTime) { }
                field(WVariableGuid; VarGuid) { }
                field(WVariableDur; VarDur) { }
                field(WOpenedText; OpenedText) { }
                field(WOpenedCode; OpenedCode) { }
                field(WOpenedInt; OpenedInt) { }
                field(WOpenedOpt; OpenedOpt) { }
                field(WOpenedEnum; OpenedEnum) { }
                field(WOpenedDec; OpenedDec) { }
                field(WOpenedBool; OpenedBool) { }
                field(WOpenedDate; OpenedDate) { }
                field(WOpenedBig; OpenedBig) { }
                field(WOpenedTime; OpenedTime) { }
                field(WOpenedDateTime; OpenedDateTime) { }
                field(WOpenedGuid; OpenedGuid) { }
                field(WOpenedDur; OpenedDur) { }
                field(WExpressionText; TextOf()) { }
                field(WExpressionCode; CodeOf()) { }
                field(WExpressionInt; IntOf()) { }
                field(WExpressionOpt; OptOf()) { }
                field(WExpressionEnum; EnumOf()) { }
                field(WExpressionDec; DecOf()) { }
                field(WExpressionBool; BoolOf()) { }
                field(WExpressionDate; DateOf()) { }
                field(WExpressionBig; BigOf()) { }
                field(WExpressionTime; TimeOf()) { }
                field(WExpressionDateTime; DateTimeOf()) { }
                field(WExpressionGuid; GuidOf()) { }
                field(WExpressionDur; DurOf()) { }
                field(WFlowFieldText; Rec.TextFlow) { }
                field(WFlowFieldCode; Rec.CodeFlow) { }
                field(WFlowFieldInt; Rec.IntFlow) { }
                field(WFlowFieldOpt; Rec.OptFlow) { }
                field(WFlowFieldEnum; Rec.EnumFlow) { }
                field(WFlowFieldDec; Rec.DecFlow) { }
                field(WFlowFieldBool; Rec.BoolFlow) { }
                field(WFlowFieldDate; Rec.DateFlow) { }
                field(WFlowFieldBig; Rec.BigFlow) { }
                field(WFlowFieldTime; Rec.TimeFlow) { }
                field(WFlowFieldDateTime; Rec.DateTimeFlow) { }
                field(WFlowFieldGuid; Rec.GuidFlow) { }
                field(WFlowFieldDur; Rec.DurFlow) { }
                field(WHideValueText; Rec.TextValue) { HideValue = true; }
                field(WHideValueCode; Rec.CodeValue) { HideValue = true; }
                field(WHideValueInt; Rec.IntValue) { HideValue = true; }
                field(WHideValueOpt; Rec.OptValue) { HideValue = true; }
                field(WHideValueEnum; Rec.EnumValue) { HideValue = true; }
                field(WHideValueDec; Rec.DecValue) { HideValue = true; }
                field(WHideValueBool; Rec.BoolValue) { HideValue = true; }
                field(WHideValueDate; Rec.DateValue) { HideValue = true; }
                field(WHideValueBig; Rec.BigValue) { HideValue = true; }
                field(WHideValueTime; Rec.TimeValue) { HideValue = true; }
                field(WHideValueDateTime; Rec.DateTimeValue) { HideValue = true; }
                field(WHideValueGuid; Rec.GuidValue) { HideValue = true; }
                field(WHideValueDur; Rec.DurValue) { HideValue = true; }
                field(WFormatInt; Rec.IntValue) { BlankNumbers = BlankPos; }
                field(WFormatIntAuto; Rec.IntValue) { AutoFormatType = 11; AutoFormatExpression = '<Precision,1:1><Standard Format,0>'; }
                field(WFormatIntFld; Rec.IntBlank) { }
                field(WFormatOpt; Rec.OptValue) { BlankNumbers = BlankPos; }
                field(WFormatDec; Rec.DecValue) { BlankNumbers = BlankPos; }
                field(WFormatDecPlaces; Rec.DecValue) { DecimalPlaces = 3 : 3; }
                field(WFormatBig; Rec.BigValue) { BlankNumbers = BlankPos; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        OpenedText := 'Alpha';
        OpenedCode := 'BETA';
        OpenedInt := 1000;
        OpenedOpt := OpenedOpt::One;
        OpenedEnum := OpenedEnum::One;
        OpenedDec := 1.5;
        OpenedBool := true;
        OpenedDate := 20260131D;
        OpenedBig := 77;
        OpenedTime := 101500T;
        OpenedDateTime := CreateDateTime(20260131D, 101500T);
        OpenedGuid := '{11111111-2222-3333-4444-555555555555}';
        OpenedDur := 60000;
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
        VarText, OpenedText: Text[30];
        VarCode, OpenedCode: Code[20];
        VarInt, OpenedInt: Integer;
        VarOpt, OpenedOpt: Option Zero,One;
        VarEnum, OpenedEnum: Enum "TP Cue Place Kind";
        VarDec, OpenedDec: Decimal;
        VarBool, OpenedBool: Boolean;
        VarDate, OpenedDate: Date;
        VarBig, OpenedBig: BigInteger;
        VarTime, OpenedTime: Time;
        VarDateTime, OpenedDateTime: DateTime;
        VarGuid, OpenedGuid: Guid;
        VarDur, OpenedDur: Duration;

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

    local procedure EnumOf(): Enum "TP Cue Place Kind"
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

pageextension 70102 "TP Cue In Card Ext" extends "TP Cue In Card"
{
    layout
    {
        addlast(PlainCues)
        {
                field(PExtFieldText; Rec.TextValue) { ApplicationArea = All; }
                field(PExtFieldCode; Rec.CodeValue) { ApplicationArea = All; }
                field(PExtFieldInt; Rec.IntValue) { ApplicationArea = All; }
                field(PExtFieldOpt; Rec.OptValue) { ApplicationArea = All; }
                field(PExtFieldEnum; Rec.EnumValue) { ApplicationArea = All; }
                field(PExtFieldDec; Rec.DecValue) { ApplicationArea = All; }
                field(PExtFieldBool; Rec.BoolValue) { ApplicationArea = All; }
                field(PExtFieldDate; Rec.DateValue) { ApplicationArea = All; }
                field(PExtFieldBig; Rec.BigValue) { ApplicationArea = All; }
                field(PExtFieldTime; Rec.TimeValue) { ApplicationArea = All; }
                field(PExtFieldDateTime; Rec.DateTimeValue) { ApplicationArea = All; }
                field(PExtFieldGuid; Rec.GuidValue) { ApplicationArea = All; }
                field(PExtFieldDur; Rec.DurValue) { ApplicationArea = All; }
                field(PExtVariableText; ExtVarText) { ApplicationArea = All; }
                field(PExtVariableCode; ExtVarCode) { ApplicationArea = All; }
                field(PExtVariableInt; ExtVarInt) { ApplicationArea = All; }
                field(PExtVariableOpt; ExtVarOpt) { ApplicationArea = All; }
                field(PExtVariableEnum; ExtVarEnum) { ApplicationArea = All; }
                field(PExtVariableDec; ExtVarDec) { ApplicationArea = All; }
                field(PExtVariableBool; ExtVarBool) { ApplicationArea = All; }
                field(PExtVariableDate; ExtVarDate) { ApplicationArea = All; }
                field(PExtVariableBig; ExtVarBig) { ApplicationArea = All; }
                field(PExtVariableTime; ExtVarTime) { ApplicationArea = All; }
                field(PExtVariableDateTime; ExtVarDateTime) { ApplicationArea = All; }
                field(PExtVariableGuid; ExtVarGuid) { ApplicationArea = All; }
                field(PExtVariableDur; ExtVarDur) { ApplicationArea = All; }
        }
        addlast(WideCues)
        {
                field(WExtFieldText; Rec.TextValue) { ApplicationArea = All; }
                field(WExtFieldCode; Rec.CodeValue) { ApplicationArea = All; }
                field(WExtFieldInt; Rec.IntValue) { ApplicationArea = All; }
                field(WExtFieldOpt; Rec.OptValue) { ApplicationArea = All; }
                field(WExtFieldEnum; Rec.EnumValue) { ApplicationArea = All; }
                field(WExtFieldDec; Rec.DecValue) { ApplicationArea = All; }
                field(WExtFieldBool; Rec.BoolValue) { ApplicationArea = All; }
                field(WExtFieldDate; Rec.DateValue) { ApplicationArea = All; }
                field(WExtFieldBig; Rec.BigValue) { ApplicationArea = All; }
                field(WExtFieldTime; Rec.TimeValue) { ApplicationArea = All; }
                field(WExtFieldDateTime; Rec.DateTimeValue) { ApplicationArea = All; }
                field(WExtFieldGuid; Rec.GuidValue) { ApplicationArea = All; }
                field(WExtFieldDur; Rec.DurValue) { ApplicationArea = All; }
                field(WExtVariableText; ExtVarText) { ApplicationArea = All; }
                field(WExtVariableCode; ExtVarCode) { ApplicationArea = All; }
                field(WExtVariableInt; ExtVarInt) { ApplicationArea = All; }
                field(WExtVariableOpt; ExtVarOpt) { ApplicationArea = All; }
                field(WExtVariableEnum; ExtVarEnum) { ApplicationArea = All; }
                field(WExtVariableDec; ExtVarDec) { ApplicationArea = All; }
                field(WExtVariableBool; ExtVarBool) { ApplicationArea = All; }
                field(WExtVariableDate; ExtVarDate) { ApplicationArea = All; }
                field(WExtVariableBig; ExtVarBig) { ApplicationArea = All; }
                field(WExtVariableTime; ExtVarTime) { ApplicationArea = All; }
                field(WExtVariableDateTime; ExtVarDateTime) { ApplicationArea = All; }
                field(WExtVariableGuid; ExtVarGuid) { ApplicationArea = All; }
                field(WExtVariableDur; ExtVarDur) { ApplicationArea = All; }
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
        ExtVarEnum: Enum "TP Cue Place Kind";
        ExtVarDec: Decimal;
        ExtVarBool: Boolean;
        ExtVarDate: Date;
        ExtVarBig: BigInteger;
        ExtVarTime: Time;
        ExtVarDateTime: DateTime;
        ExtVarGuid: Guid;
        ExtVarDur: Duration;
}

pageextension 70103 "TP Cue In List Ext" extends "TP Cue In List"
{
    layout
    {
        addlast(PlainCues)
        {
                field(PExtFieldText; Rec.TextValue) { ApplicationArea = All; }
                field(PExtFieldCode; Rec.CodeValue) { ApplicationArea = All; }
                field(PExtFieldInt; Rec.IntValue) { ApplicationArea = All; }
                field(PExtFieldOpt; Rec.OptValue) { ApplicationArea = All; }
                field(PExtFieldEnum; Rec.EnumValue) { ApplicationArea = All; }
                field(PExtFieldDec; Rec.DecValue) { ApplicationArea = All; }
                field(PExtFieldBool; Rec.BoolValue) { ApplicationArea = All; }
                field(PExtFieldDate; Rec.DateValue) { ApplicationArea = All; }
                field(PExtFieldBig; Rec.BigValue) { ApplicationArea = All; }
                field(PExtFieldTime; Rec.TimeValue) { ApplicationArea = All; }
                field(PExtFieldDateTime; Rec.DateTimeValue) { ApplicationArea = All; }
                field(PExtFieldGuid; Rec.GuidValue) { ApplicationArea = All; }
                field(PExtFieldDur; Rec.DurValue) { ApplicationArea = All; }
                field(PExtVariableText; ExtVarText) { ApplicationArea = All; }
                field(PExtVariableCode; ExtVarCode) { ApplicationArea = All; }
                field(PExtVariableInt; ExtVarInt) { ApplicationArea = All; }
                field(PExtVariableOpt; ExtVarOpt) { ApplicationArea = All; }
                field(PExtVariableEnum; ExtVarEnum) { ApplicationArea = All; }
                field(PExtVariableDec; ExtVarDec) { ApplicationArea = All; }
                field(PExtVariableBool; ExtVarBool) { ApplicationArea = All; }
                field(PExtVariableDate; ExtVarDate) { ApplicationArea = All; }
                field(PExtVariableBig; ExtVarBig) { ApplicationArea = All; }
                field(PExtVariableTime; ExtVarTime) { ApplicationArea = All; }
                field(PExtVariableDateTime; ExtVarDateTime) { ApplicationArea = All; }
                field(PExtVariableGuid; ExtVarGuid) { ApplicationArea = All; }
                field(PExtVariableDur; ExtVarDur) { ApplicationArea = All; }
        }
        addlast(WideCues)
        {
                field(WExtFieldText; Rec.TextValue) { ApplicationArea = All; }
                field(WExtFieldCode; Rec.CodeValue) { ApplicationArea = All; }
                field(WExtFieldInt; Rec.IntValue) { ApplicationArea = All; }
                field(WExtFieldOpt; Rec.OptValue) { ApplicationArea = All; }
                field(WExtFieldEnum; Rec.EnumValue) { ApplicationArea = All; }
                field(WExtFieldDec; Rec.DecValue) { ApplicationArea = All; }
                field(WExtFieldBool; Rec.BoolValue) { ApplicationArea = All; }
                field(WExtFieldDate; Rec.DateValue) { ApplicationArea = All; }
                field(WExtFieldBig; Rec.BigValue) { ApplicationArea = All; }
                field(WExtFieldTime; Rec.TimeValue) { ApplicationArea = All; }
                field(WExtFieldDateTime; Rec.DateTimeValue) { ApplicationArea = All; }
                field(WExtFieldGuid; Rec.GuidValue) { ApplicationArea = All; }
                field(WExtFieldDur; Rec.DurValue) { ApplicationArea = All; }
                field(WExtVariableText; ExtVarText) { ApplicationArea = All; }
                field(WExtVariableCode; ExtVarCode) { ApplicationArea = All; }
                field(WExtVariableInt; ExtVarInt) { ApplicationArea = All; }
                field(WExtVariableOpt; ExtVarOpt) { ApplicationArea = All; }
                field(WExtVariableEnum; ExtVarEnum) { ApplicationArea = All; }
                field(WExtVariableDec; ExtVarDec) { ApplicationArea = All; }
                field(WExtVariableBool; ExtVarBool) { ApplicationArea = All; }
                field(WExtVariableDate; ExtVarDate) { ApplicationArea = All; }
                field(WExtVariableBig; ExtVarBig) { ApplicationArea = All; }
                field(WExtVariableTime; ExtVarTime) { ApplicationArea = All; }
                field(WExtVariableDateTime; ExtVarDateTime) { ApplicationArea = All; }
                field(WExtVariableGuid; ExtVarGuid) { ApplicationArea = All; }
                field(WExtVariableDur; ExtVarDur) { ApplicationArea = All; }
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
        ExtVarEnum: Enum "TP Cue Place Kind";
        ExtVarDec: Decimal;
        ExtVarBool: Boolean;
        ExtVarDate: Date;
        ExtVarBig: BigInteger;
        ExtVarTime: Time;
        ExtVarDateTime: DateTime;
        ExtVarGuid: Guid;
        ExtVarDur: Duration;
}

codeunit 70150 "TP Cue Place Values"
{
    // The names of the controls of a cuegroup, in the order of the lists of expected values, without the P or the W in front.
    procedure Names(WithExtension: Boolean) Result: List of [Text]
    var
        Kind, Source: Text;
    begin
        foreach Source in 'Field,Variable,Opened,Expression,FlowField,HideValue'.Split(',') do
            foreach Kind in Kinds().Split(',') do
                Result.Add(Source + Kind);
        foreach Kind in 'Int,IntAuto,IntFld,Opt,Dec,DecPlaces,Big'.Split(',') do
            Result.Add('Format' + Kind);
        if WithExtension then
            foreach Source in 'ExtField,ExtVariable'.Split(',') do
                foreach Kind in Kinds().Split(',') do
                    Result.Add(Source + Kind);
    end;

    local procedure Kinds(): Text
    begin
        exit('Text,Code,Int,Opt,Enum,Dec,Bool,Date,Big,Time,DateTime,Guid,Dur');
    end;

    // What a cue that holds Held answers: Value, AsInteger, AsDecimal, AsBoolean, AsDate, AsTime, AssertEquals('0') and AssertEquals('').
    procedure Answer(Held: Text; Call: Integer; Control: Text): Text
    begin
        case Call of
            1:
                exit(Held);
            7:
                exit(Compared('0', Held, Control));
            8:
                exit(Compared('', Held, Control));
        end;
        case Held of
            '':
                exit(SelectStr(Call - 1, Raised('String', 'Integer') + ',' + NoNumber() + ',' + Raised('String', 'Boolean') + ',' + Raised('String', 'Date') + ',' + NoNumber()));
            '0':
                exit(SelectStr(Call - 1, '0,0,' + Raised('Int32', 'Boolean') + ',,'));
            '1':
                exit(SelectStr(Call - 1, '1,1,' + Raised('Int32', 'Boolean') + ',0001-01-02,00:00:00'));
            '999+':
                exit(SelectStr(Call - 1, '1000,1000,' + Raised('Int32', 'Boolean') + ',0001-05-14,00:00:00.999'));
            '0.00', '0.000':
                exit(SelectStr(Call - 1, '0,0,' + Raised('Decimal', 'Boolean') + ',' + Raised('Decimal', 'Date') + ','));
            '1.50', '1.500':
                exit(SelectStr(Call - 1, '2,1.5,' + Raised('Decimal', 'Boolean') + ',' + Raised('Decimal', 'Date') + ',00:00:00.001'));
        end;
    end;

    local procedure Compared(Expected: Text; Held: Text; Control: Text): Text
    begin
        if Expected = Held then
            exit('equal');
        exit(StrSubstNo('AssertEquals for Field: %1 Expected = ''%2'', Actual = ''%3''', Control, Expected, Held));
    end;

    // SelectStr cuts at a comma, so a text of BC stands here with a semicolon in its place.
    local procedure Raised(Source: Text; Destination: Text): Text
    begin
        exit(StrSubstNo('Invalid Conversion. Source: %1; Destination: Nav%2.', Source, Destination));
    end;

    local procedure NoNumber(): Text
    begin
        exit('The input string '''' was not in a correct format.');
    end;
}

codeunit 70152 "TP Cue Place Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        CuePlaceValues: Codeunit "TP Cue Place Values";

    local procedure Initialize()
    var
        Row: Record "TP Cue Place Row";
    begin
        Row.DeleteAll();
    end;

    local procedure Store(Number: Integer; PartNo: Code[20])
    var
        Row: Record "TP Cue Place Row";
    begin
        Row."No." := 'R1';
        Row."Part No." := PartNo;
        Row.TextValue := 'Alpha';
        Row.CodeValue := 'BETA';
        Row.IntValue := Number;
        Row.OptValue := Number;
        Row.EnumValue := Enum::"TP Cue Place Kind".FromInteger(Number);
        Row.DecValue := 1.5;
        Row.BoolValue := true;
        Row.DateValue := 20260131D;
        Row.BigValue := 77;
        Row.TimeValue := 101500T;
        Row.DateTimeValue := CreateDateTime(20260131D, 101500T);
        Row.GuidValue := '{11111111-2222-3333-4444-555555555555}';
        Row.DurValue := 60000;
        Row.IntBlank := Number;
        Row.Insert();
    end;

    // A Card, a plain cuegroup, a stored row.
    [Test]
    procedure Card_Plain_StoredRow()
    var
        Pg: TestPage "TP Cue In Card";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        CheckCard(Pg, 'P', HeldStoredRowWithExtension());
        Pg.Close();
    end;

    // A Card, a wide cuegroup, a stored row.
    [Test]
    procedure Card_Wide_StoredRow()
    var
        Pg: TestPage "TP Cue In Card";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        CheckCard(Pg, 'W', HeldStoredRowWithExtension());
        Pg.Close();
    end;

    // A Card, a plain cuegroup, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure Card_Plain_LongNumber()
    var
        Pg: TestPage "TP Cue In Card";
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        CheckCard(Pg, 'P', HeldLongNumberWithExtension());
        Pg.Close();
    end;

    // A Card, a wide cuegroup, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure Card_Wide_LongNumber()
    var
        Pg: TestPage "TP Cue In Card";
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        CheckCard(Pg, 'W', HeldLongNumberWithExtension());
        Pg.Close();
    end;

    // A Card, a plain cuegroup, an empty table.
    [Test]
    procedure Card_Plain_NoRow()
    var
        Pg: TestPage "TP Cue In Card";
    begin
        Initialize();
        Pg.OpenView();
        CheckCard(Pg, 'P', HeldNoRowWithExtension());
        Pg.Close();
    end;

    // A Card, a wide cuegroup, an empty table.
    [Test]
    procedure Card_Wide_NoRow()
    var
        Pg: TestPage "TP Cue In Card";
    begin
        Initialize();
        Pg.OpenView();
        CheckCard(Pg, 'W', HeldNoRowWithExtension());
        Pg.Close();
    end;

    // A Card, a plain cuegroup, an empty table and a filter.
    [Test]
    procedure Card_Plain_FilterOnNoRow()
    var
        Pg: TestPage "TP Cue In Card";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        CheckCard(Pg, 'P', HeldNoRowWithExtension());
        Pg.Close();
    end;

    // A Card, a wide cuegroup, an empty table and a filter.
    [Test]
    procedure Card_Wide_FilterOnNoRow()
    var
        Pg: TestPage "TP Cue In Card";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        CheckCard(Pg, 'W', HeldNoRowWithExtension());
        Pg.Close();
    end;

    // A Card, a plain cuegroup, a filter that took the row.
    [Test]
    procedure Card_Plain_FilterWithoutMatch()
    var
        Pg: TestPage "TP Cue In Card";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        CheckCard(Pg, 'P', HeldFilterWithoutMatchWithExtension());
        Pg.Close();
    end;

    // A Card, a wide cuegroup, a filter that took the row.
    [Test]
    procedure Card_Wide_FilterWithoutMatch()
    var
        Pg: TestPage "TP Cue In Card";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        CheckCard(Pg, 'W', HeldFilterWithoutMatchWithExtension());
        Pg.Close();
    end;

    // A Card, a plain cuegroup, the new row of OpenNew.
    [Test]
    procedure Card_Plain_OpenNew()
    var
        Pg: TestPage "TP Cue In Card";
    begin
        Initialize();
        Pg.OpenNew();
        CheckCard(Pg, 'P', HeldOpenNewWithExtension());
        Pg.Close();
    end;

    // A Card, a wide cuegroup, the new row of OpenNew.
    [Test]
    procedure Card_Wide_OpenNew()
    var
        Pg: TestPage "TP Cue In Card";
    begin
        Initialize();
        Pg.OpenNew();
        CheckCard(Pg, 'W', HeldOpenNewWithExtension());
        Pg.Close();
    end;

    // A Card, a plain cuegroup, an empty table opened with OpenEdit.
    [Test]
    procedure Card_Plain_NoRowOpenEdit()
    var
        Pg: TestPage "TP Cue In Card";
    begin
        Initialize();
        Pg.OpenEdit();
        CheckCard(Pg, 'P', HeldNoRowWithExtension());
        Pg.Close();
    end;

    // A Card, a wide cuegroup, an empty table opened with OpenEdit.
    [Test]
    procedure Card_Wide_NoRowOpenEdit()
    var
        Pg: TestPage "TP Cue In Card";
    begin
        Initialize();
        Pg.OpenEdit();
        CheckCard(Pg, 'W', HeldNoRowWithExtension());
        Pg.Close();
    end;

    // A Card, a plain cuegroup, OpenEdit and a filter that took the row.
    [Test]
    procedure Card_Plain_FilterWithoutMatchOpenEdit()
    var
        Pg: TestPage "TP Cue In Card";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenEdit();
        Pg.Filter.SetFilter("No.", 'X');
        CheckCard(Pg, 'P', HeldFilterWithoutMatchWithExtension());
        Pg.Close();
    end;

    // A Card, a wide cuegroup, OpenEdit and a filter that took the row.
    [Test]
    procedure Card_Wide_FilterWithoutMatchOpenEdit()
    var
        Pg: TestPage "TP Cue In Card";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenEdit();
        Pg.Filter.SetFilter("No.", 'X');
        CheckCard(Pg, 'W', HeldFilterWithoutMatchWithExtension());
        Pg.Close();
    end;

    // A Card, controls by name instead of by id, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure Card_ByName()
    var
        Pg: TestPage "TP Cue In Card";
        All, Shown: Text;
        Call: Integer;
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        for Call := 1 to 16 do begin
            Shown := 'equal';
            ClearLastError();
            if not TryCardByName(Pg, Call, Shown) then
                Shown := GetLastErrorText();
            All += Shown + ' | ';
        end;
        Pg.Close();
        Assert.AreEqual(
            '0 | ' +
            '0 | ' +
            'AssertEquals for Field: PFieldText Expected = ''Alpha'', Actual = ''0'' | ' +
            '999+ | ' +
            '1000 | ' +
            'equal | ' +
            'AssertEquals for Field: PFieldInt Expected = ''1000'', Actual = ''999+'' | ' +
            'Invalid Conversion. Source: Int32, Destination: NavBoolean. | ' +
            ' | ' +
            'equal | ' +
            'equal | ' +
            '1.50 | ' +
            '0 | ' +
            '999+ | ' +
            'AssertEquals for Field: WFieldInt Expected = ''1000'', Actual = ''999+'' | ' +
            '0 | ',
            All, 'Reads by name');
    end;

    [TryFunction]
    local procedure TryCardByName(var Pg: TestPage "TP Cue In Card"; Call: Integer; var Shown: Text)
    begin
        case Call of
            1:
                Shown := Pg.PFieldText.Value();
            2:
                Shown := Format(Pg.PFieldText.AsInteger(), 0, 9);
            3:
                Pg.PFieldText.AssertEquals('Alpha');
            4:
                Shown := Pg.PFieldInt.Value();
            5:
                Shown := Format(Pg.PFieldInt.AsInteger(), 0, 9);
            6:
                Pg.PFieldInt.AssertEquals('999+');
            7:
                Pg.PFieldInt.AssertEquals(1000);
            8:
                Shown := Format(Pg.PFieldBool.AsBoolean(), 0, 9);
            9:
                Shown := Format(Pg.PFieldDate.AsDate(), 0, 9);
            10:
                Pg.PFieldEnum.AssertEquals('999+');
            11:
                Pg.PVariableText.AssertEquals('0');
            12:
                Shown := Pg.PHideValueDec.Value();
            13:
                Shown := Pg.WFieldText.Value();
            14:
                Shown := Pg.WFieldInt.Value();
            15:
                Pg.WFieldInt.AssertEquals('1000');
            16:
                Shown := Format(Pg.WVariableText.AsInteger(), 0, 9);
        end;
    end;

    // A List, a plain cuegroup, a stored row.
    [Test]
    procedure List_Plain_StoredRow()
    var
        Pg: TestPage "TP Cue In List";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        CheckList(Pg, 'P', HeldStoredRowWithExtension());
        Pg.Close();
    end;

    // A List, a wide cuegroup, a stored row.
    [Test]
    procedure List_Wide_StoredRow()
    var
        Pg: TestPage "TP Cue In List";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        CheckList(Pg, 'W', HeldStoredRowWithExtension());
        Pg.Close();
    end;

    // A List, a plain cuegroup, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure List_Plain_LongNumber()
    var
        Pg: TestPage "TP Cue In List";
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        CheckList(Pg, 'P', HeldLongNumberWithExtension());
        Pg.Close();
    end;

    // A List, a wide cuegroup, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure List_Wide_LongNumber()
    var
        Pg: TestPage "TP Cue In List";
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        CheckList(Pg, 'W', HeldLongNumberWithExtension());
        Pg.Close();
    end;

    // A List, a plain cuegroup, an empty table.
    [Test]
    procedure List_Plain_NoRow()
    var
        Pg: TestPage "TP Cue In List";
    begin
        Initialize();
        Pg.OpenView();
        CheckList(Pg, 'P', HeldNoRowWithExtension());
        Pg.Close();
    end;

    // A List, a wide cuegroup, an empty table.
    [Test]
    procedure List_Wide_NoRow()
    var
        Pg: TestPage "TP Cue In List";
    begin
        Initialize();
        Pg.OpenView();
        CheckList(Pg, 'W', HeldNoRowWithExtension());
        Pg.Close();
    end;

    // A List, a plain cuegroup, an empty table and a filter.
    [Test]
    procedure List_Plain_FilterOnNoRow()
    var
        Pg: TestPage "TP Cue In List";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        CheckList(Pg, 'P', HeldNoRowWithExtension());
        Pg.Close();
    end;

    // A List, a wide cuegroup, an empty table and a filter.
    [Test]
    procedure List_Wide_FilterOnNoRow()
    var
        Pg: TestPage "TP Cue In List";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        CheckList(Pg, 'W', HeldNoRowWithExtension());
        Pg.Close();
    end;

    // A List, a plain cuegroup, a filter that took the row.
    [Test]
    procedure List_Plain_FilterWithoutMatch()
    var
        Pg: TestPage "TP Cue In List";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        CheckList(Pg, 'P', HeldFilterWithoutMatchWithExtension());
        Pg.Close();
    end;

    // A List, a wide cuegroup, a filter that took the row.
    [Test]
    procedure List_Wide_FilterWithoutMatch()
    var
        Pg: TestPage "TP Cue In List";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        CheckList(Pg, 'W', HeldFilterWithoutMatchWithExtension());
        Pg.Close();
    end;

    // A List, a plain cuegroup, the new row of OpenNew.
    [Test]
    procedure List_Plain_OpenNew()
    var
        Pg: TestPage "TP Cue In List";
    begin
        Initialize();
        Pg.OpenNew();
        CheckList(Pg, 'P', HeldOpenNewWithExtension());
        Pg.Close();
    end;

    // A List, a wide cuegroup, the new row of OpenNew.
    [Test]
    procedure List_Wide_OpenNew()
    var
        Pg: TestPage "TP Cue In List";
    begin
        Initialize();
        Pg.OpenNew();
        CheckList(Pg, 'W', HeldOpenNewWithExtension());
        Pg.Close();
    end;

    // A List, a plain cuegroup, an empty table opened with OpenEdit.
    [Test]
    procedure List_Plain_NoRowOpenEdit()
    var
        Pg: TestPage "TP Cue In List";
    begin
        Initialize();
        Pg.OpenEdit();
        CheckList(Pg, 'P', HeldNoRowWithExtension());
        Pg.Close();
    end;

    // A List, a wide cuegroup, an empty table opened with OpenEdit.
    [Test]
    procedure List_Wide_NoRowOpenEdit()
    var
        Pg: TestPage "TP Cue In List";
    begin
        Initialize();
        Pg.OpenEdit();
        CheckList(Pg, 'W', HeldNoRowWithExtension());
        Pg.Close();
    end;

    // A List, a plain cuegroup, OpenEdit and a filter that took the row.
    [Test]
    procedure List_Plain_FilterWithoutMatchOpenEdit()
    var
        Pg: TestPage "TP Cue In List";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenEdit();
        Pg.Filter.SetFilter("No.", 'X');
        CheckList(Pg, 'P', HeldFilterWithoutMatchWithExtension());
        Pg.Close();
    end;

    // A List, a wide cuegroup, OpenEdit and a filter that took the row.
    [Test]
    procedure List_Wide_FilterWithoutMatchOpenEdit()
    var
        Pg: TestPage "TP Cue In List";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenEdit();
        Pg.Filter.SetFilter("No.", 'X');
        CheckList(Pg, 'W', HeldFilterWithoutMatchWithExtension());
        Pg.Close();
    end;

    // A List, controls by name instead of by id, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure List_ByName()
    var
        Pg: TestPage "TP Cue In List";
        All, Shown: Text;
        Call: Integer;
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        for Call := 1 to 16 do begin
            Shown := 'equal';
            ClearLastError();
            if not TryListByName(Pg, Call, Shown) then
                Shown := GetLastErrorText();
            All += Shown + ' | ';
        end;
        Pg.Close();
        Assert.AreEqual(
            '0 | ' +
            '0 | ' +
            'AssertEquals for Field: PFieldText Expected = ''Alpha'', Actual = ''0'' | ' +
            '999+ | ' +
            '1000 | ' +
            'equal | ' +
            'AssertEquals for Field: PFieldInt Expected = ''1000'', Actual = ''999+'' | ' +
            'Invalid Conversion. Source: Int32, Destination: NavBoolean. | ' +
            ' | ' +
            'equal | ' +
            'equal | ' +
            '1.50 | ' +
            '0 | ' +
            '999+ | ' +
            'AssertEquals for Field: WFieldInt Expected = ''1000'', Actual = ''999+'' | ' +
            '0 | ',
            All, 'Reads by name');
    end;

    [TryFunction]
    local procedure TryListByName(var Pg: TestPage "TP Cue In List"; Call: Integer; var Shown: Text)
    begin
        case Call of
            1:
                Shown := Pg.PFieldText.Value();
            2:
                Shown := Format(Pg.PFieldText.AsInteger(), 0, 9);
            3:
                Pg.PFieldText.AssertEquals('Alpha');
            4:
                Shown := Pg.PFieldInt.Value();
            5:
                Shown := Format(Pg.PFieldInt.AsInteger(), 0, 9);
            6:
                Pg.PFieldInt.AssertEquals('999+');
            7:
                Pg.PFieldInt.AssertEquals(1000);
            8:
                Shown := Format(Pg.PFieldBool.AsBoolean(), 0, 9);
            9:
                Shown := Format(Pg.PFieldDate.AsDate(), 0, 9);
            10:
                Pg.PFieldEnum.AssertEquals('999+');
            11:
                Pg.PVariableText.AssertEquals('0');
            12:
                Shown := Pg.PHideValueDec.Value();
            13:
                Shown := Pg.WFieldText.Value();
            14:
                Shown := Pg.WFieldInt.Value();
            15:
                Pg.WFieldInt.AssertEquals('1000');
            16:
                Shown := Format(Pg.WVariableText.AsInteger(), 0, 9);
        end;
    end;

    // A Document, a plain cuegroup, a stored row.
    [Test]
    procedure Document_Plain_StoredRow()
    var
        Pg: TestPage "TP Cue In Document";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        CheckDocument(Pg, 'P', HeldStoredRow());
        Pg.Close();
    end;

    // A Document, a wide cuegroup, a stored row.
    [Test]
    procedure Document_Wide_StoredRow()
    var
        Pg: TestPage "TP Cue In Document";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        CheckDocument(Pg, 'W', HeldStoredRow());
        Pg.Close();
    end;

    // A Document, a plain cuegroup, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure Document_Plain_LongNumber()
    var
        Pg: TestPage "TP Cue In Document";
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        CheckDocument(Pg, 'P', HeldLongNumber());
        Pg.Close();
    end;

    // A Document, a wide cuegroup, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure Document_Wide_LongNumber()
    var
        Pg: TestPage "TP Cue In Document";
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        CheckDocument(Pg, 'W', HeldLongNumber());
        Pg.Close();
    end;

    // A Document, a plain cuegroup, an empty table.
    [Test]
    procedure Document_Plain_NoRow()
    var
        Pg: TestPage "TP Cue In Document";
    begin
        Initialize();
        Pg.OpenView();
        CheckDocument(Pg, 'P', HeldNoRow());
        Pg.Close();
    end;

    // A Document, a wide cuegroup, an empty table.
    [Test]
    procedure Document_Wide_NoRow()
    var
        Pg: TestPage "TP Cue In Document";
    begin
        Initialize();
        Pg.OpenView();
        CheckDocument(Pg, 'W', HeldNoRow());
        Pg.Close();
    end;

    // A Document, a plain cuegroup, an empty table and a filter.
    [Test]
    procedure Document_Plain_FilterOnNoRow()
    var
        Pg: TestPage "TP Cue In Document";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        CheckDocument(Pg, 'P', HeldNoRow());
        Pg.Close();
    end;

    // A Document, a wide cuegroup, an empty table and a filter.
    [Test]
    procedure Document_Wide_FilterOnNoRow()
    var
        Pg: TestPage "TP Cue In Document";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        CheckDocument(Pg, 'W', HeldNoRow());
        Pg.Close();
    end;

    // A Document, a plain cuegroup, a filter that took the row.
    [Test]
    procedure Document_Plain_FilterWithoutMatch()
    var
        Pg: TestPage "TP Cue In Document";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        CheckDocument(Pg, 'P', HeldFilterWithoutMatch());
        Pg.Close();
    end;

    // A Document, a wide cuegroup, a filter that took the row.
    [Test]
    procedure Document_Wide_FilterWithoutMatch()
    var
        Pg: TestPage "TP Cue In Document";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        CheckDocument(Pg, 'W', HeldFilterWithoutMatch());
        Pg.Close();
    end;

    // A Document, a plain cuegroup, the new row of OpenNew.
    [Test]
    procedure Document_Plain_OpenNew()
    var
        Pg: TestPage "TP Cue In Document";
    begin
        Initialize();
        Pg.OpenNew();
        CheckDocument(Pg, 'P', HeldOpenNew());
        Pg.Close();
    end;

    // A Document, a wide cuegroup, the new row of OpenNew.
    [Test]
    procedure Document_Wide_OpenNew()
    var
        Pg: TestPage "TP Cue In Document";
    begin
        Initialize();
        Pg.OpenNew();
        CheckDocument(Pg, 'W', HeldOpenNew());
        Pg.Close();
    end;

    // A Document, a plain cuegroup, an empty table opened with OpenEdit.
    [Test]
    procedure Document_Plain_NoRowOpenEdit()
    var
        Pg: TestPage "TP Cue In Document";
    begin
        Initialize();
        Pg.OpenEdit();
        CheckDocument(Pg, 'P', HeldNoRow());
        Pg.Close();
    end;

    // A Document, a wide cuegroup, an empty table opened with OpenEdit.
    [Test]
    procedure Document_Wide_NoRowOpenEdit()
    var
        Pg: TestPage "TP Cue In Document";
    begin
        Initialize();
        Pg.OpenEdit();
        CheckDocument(Pg, 'W', HeldNoRow());
        Pg.Close();
    end;

    // A Document, a plain cuegroup, OpenEdit and a filter that took the row.
    [Test]
    procedure Document_Plain_FilterWithoutMatchOpenEdit()
    var
        Pg: TestPage "TP Cue In Document";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenEdit();
        Pg.Filter.SetFilter("No.", 'X');
        CheckDocument(Pg, 'P', HeldFilterWithoutMatch());
        Pg.Close();
    end;

    // A Document, a wide cuegroup, OpenEdit and a filter that took the row.
    [Test]
    procedure Document_Wide_FilterWithoutMatchOpenEdit()
    var
        Pg: TestPage "TP Cue In Document";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenEdit();
        Pg.Filter.SetFilter("No.", 'X');
        CheckDocument(Pg, 'W', HeldFilterWithoutMatch());
        Pg.Close();
    end;

    // A Document, controls by name instead of by id, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure Document_ByName()
    var
        Pg: TestPage "TP Cue In Document";
        All, Shown: Text;
        Call: Integer;
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        for Call := 1 to 16 do begin
            Shown := 'equal';
            ClearLastError();
            if not TryDocumentByName(Pg, Call, Shown) then
                Shown := GetLastErrorText();
            All += Shown + ' | ';
        end;
        Pg.Close();
        Assert.AreEqual(
            '0 | ' +
            '0 | ' +
            'AssertEquals for Field: PFieldText Expected = ''Alpha'', Actual = ''0'' | ' +
            '999+ | ' +
            '1000 | ' +
            'equal | ' +
            'AssertEquals for Field: PFieldInt Expected = ''1000'', Actual = ''999+'' | ' +
            'Invalid Conversion. Source: Int32, Destination: NavBoolean. | ' +
            ' | ' +
            'equal | ' +
            'equal | ' +
            '1.50 | ' +
            '0 | ' +
            '999+ | ' +
            'AssertEquals for Field: WFieldInt Expected = ''1000'', Actual = ''999+'' | ' +
            '0 | ',
            All, 'Reads by name');
    end;

    [TryFunction]
    local procedure TryDocumentByName(var Pg: TestPage "TP Cue In Document"; Call: Integer; var Shown: Text)
    begin
        case Call of
            1:
                Shown := Pg.PFieldText.Value();
            2:
                Shown := Format(Pg.PFieldText.AsInteger(), 0, 9);
            3:
                Pg.PFieldText.AssertEquals('Alpha');
            4:
                Shown := Pg.PFieldInt.Value();
            5:
                Shown := Format(Pg.PFieldInt.AsInteger(), 0, 9);
            6:
                Pg.PFieldInt.AssertEquals('999+');
            7:
                Pg.PFieldInt.AssertEquals(1000);
            8:
                Shown := Format(Pg.PFieldBool.AsBoolean(), 0, 9);
            9:
                Shown := Format(Pg.PFieldDate.AsDate(), 0, 9);
            10:
                Pg.PFieldEnum.AssertEquals('999+');
            11:
                Pg.PVariableText.AssertEquals('0');
            12:
                Shown := Pg.PHideValueDec.Value();
            13:
                Shown := Pg.WFieldText.Value();
            14:
                Shown := Pg.WFieldInt.Value();
            15:
                Pg.WFieldInt.AssertEquals('1000');
            16:
                Shown := Format(Pg.WVariableText.AsInteger(), 0, 9);
        end;
    end;

    // A Worksheet, a plain cuegroup, a stored row.
    [Test]
    procedure Worksheet_Plain_StoredRow()
    var
        Pg: TestPage "TP Cue In Worksheet";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        CheckWorksheet(Pg, 'P', HeldStoredRow());
        Pg.Close();
    end;

    // A Worksheet, a wide cuegroup, a stored row.
    [Test]
    procedure Worksheet_Wide_StoredRow()
    var
        Pg: TestPage "TP Cue In Worksheet";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        CheckWorksheet(Pg, 'W', HeldStoredRow());
        Pg.Close();
    end;

    // A Worksheet, a plain cuegroup, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure Worksheet_Plain_LongNumber()
    var
        Pg: TestPage "TP Cue In Worksheet";
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        CheckWorksheet(Pg, 'P', HeldLongNumber());
        Pg.Close();
    end;

    // A Worksheet, a wide cuegroup, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure Worksheet_Wide_LongNumber()
    var
        Pg: TestPage "TP Cue In Worksheet";
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        CheckWorksheet(Pg, 'W', HeldLongNumber());
        Pg.Close();
    end;

    // A Worksheet, a plain cuegroup, an empty table.
    [Test]
    procedure Worksheet_Plain_NoRow()
    var
        Pg: TestPage "TP Cue In Worksheet";
    begin
        Initialize();
        Pg.OpenView();
        CheckWorksheet(Pg, 'P', HeldNoRow());
        Pg.Close();
    end;

    // A Worksheet, a wide cuegroup, an empty table.
    [Test]
    procedure Worksheet_Wide_NoRow()
    var
        Pg: TestPage "TP Cue In Worksheet";
    begin
        Initialize();
        Pg.OpenView();
        CheckWorksheet(Pg, 'W', HeldNoRow());
        Pg.Close();
    end;

    // A Worksheet, a plain cuegroup, an empty table and a filter.
    [Test]
    procedure Worksheet_Plain_FilterOnNoRow()
    var
        Pg: TestPage "TP Cue In Worksheet";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        CheckWorksheet(Pg, 'P', HeldNoRow());
        Pg.Close();
    end;

    // A Worksheet, a wide cuegroup, an empty table and a filter.
    [Test]
    procedure Worksheet_Wide_FilterOnNoRow()
    var
        Pg: TestPage "TP Cue In Worksheet";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        CheckWorksheet(Pg, 'W', HeldNoRow());
        Pg.Close();
    end;

    // A Worksheet, a plain cuegroup, a filter that took the row.
    [Test]
    procedure Worksheet_Plain_FilterWithoutMatch()
    var
        Pg: TestPage "TP Cue In Worksheet";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        CheckWorksheet(Pg, 'P', HeldFilterWithoutMatch());
        Pg.Close();
    end;

    // A Worksheet, a wide cuegroup, a filter that took the row.
    [Test]
    procedure Worksheet_Wide_FilterWithoutMatch()
    var
        Pg: TestPage "TP Cue In Worksheet";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        CheckWorksheet(Pg, 'W', HeldFilterWithoutMatch());
        Pg.Close();
    end;

    // A Worksheet, a plain cuegroup, an empty table opened with OpenEdit.
    [Test]
    procedure Worksheet_Plain_NoRowOpenEdit()
    var
        Pg: TestPage "TP Cue In Worksheet";
    begin
        Initialize();
        Pg.OpenEdit();
        CheckWorksheet(Pg, 'P', HeldNoRow());
        Pg.Close();
    end;

    // A Worksheet, a wide cuegroup, an empty table opened with OpenEdit.
    [Test]
    procedure Worksheet_Wide_NoRowOpenEdit()
    var
        Pg: TestPage "TP Cue In Worksheet";
    begin
        Initialize();
        Pg.OpenEdit();
        CheckWorksheet(Pg, 'W', HeldNoRow());
        Pg.Close();
    end;

    // A Worksheet, a plain cuegroup, OpenEdit and a filter that took the row.
    [Test]
    procedure Worksheet_Plain_FilterWithoutMatchOpenEdit()
    var
        Pg: TestPage "TP Cue In Worksheet";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenEdit();
        Pg.Filter.SetFilter("No.", 'X');
        CheckWorksheet(Pg, 'P', HeldFilterWithoutMatch());
        Pg.Close();
    end;

    // A Worksheet, a wide cuegroup, OpenEdit and a filter that took the row.
    [Test]
    procedure Worksheet_Wide_FilterWithoutMatchOpenEdit()
    var
        Pg: TestPage "TP Cue In Worksheet";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenEdit();
        Pg.Filter.SetFilter("No.", 'X');
        CheckWorksheet(Pg, 'W', HeldFilterWithoutMatch());
        Pg.Close();
    end;

    // A Worksheet, controls by name instead of by id, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure Worksheet_ByName()
    var
        Pg: TestPage "TP Cue In Worksheet";
        All, Shown: Text;
        Call: Integer;
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        for Call := 1 to 16 do begin
            Shown := 'equal';
            ClearLastError();
            if not TryWorksheetByName(Pg, Call, Shown) then
                Shown := GetLastErrorText();
            All += Shown + ' | ';
        end;
        Pg.Close();
        Assert.AreEqual(
            '0 | ' +
            '0 | ' +
            'AssertEquals for Field: PFieldText Expected = ''Alpha'', Actual = ''0'' | ' +
            '999+ | ' +
            '1000 | ' +
            'equal | ' +
            'AssertEquals for Field: PFieldInt Expected = ''1000'', Actual = ''999+'' | ' +
            'Invalid Conversion. Source: Int32, Destination: NavBoolean. | ' +
            ' | ' +
            'equal | ' +
            'equal | ' +
            '1.50 | ' +
            '0 | ' +
            '999+ | ' +
            'AssertEquals for Field: WFieldInt Expected = ''1000'', Actual = ''999+'' | ' +
            '0 | ',
            All, 'Reads by name');
    end;

    [TryFunction]
    local procedure TryWorksheetByName(var Pg: TestPage "TP Cue In Worksheet"; Call: Integer; var Shown: Text)
    begin
        case Call of
            1:
                Shown := Pg.PFieldText.Value();
            2:
                Shown := Format(Pg.PFieldText.AsInteger(), 0, 9);
            3:
                Pg.PFieldText.AssertEquals('Alpha');
            4:
                Shown := Pg.PFieldInt.Value();
            5:
                Shown := Format(Pg.PFieldInt.AsInteger(), 0, 9);
            6:
                Pg.PFieldInt.AssertEquals('999+');
            7:
                Pg.PFieldInt.AssertEquals(1000);
            8:
                Shown := Format(Pg.PFieldBool.AsBoolean(), 0, 9);
            9:
                Shown := Format(Pg.PFieldDate.AsDate(), 0, 9);
            10:
                Pg.PFieldEnum.AssertEquals('999+');
            11:
                Pg.PVariableText.AssertEquals('0');
            12:
                Shown := Pg.PHideValueDec.Value();
            13:
                Shown := Pg.WFieldText.Value();
            14:
                Shown := Pg.WFieldInt.Value();
            15:
                Pg.WFieldInt.AssertEquals('1000');
            16:
                Shown := Format(Pg.WVariableText.AsInteger(), 0, 9);
        end;
    end;

    // A ListPlus, a plain cuegroup, a stored row.
    [Test]
    procedure ListPlus_Plain_StoredRow()
    var
        Pg: TestPage "TP Cue In ListPlus";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        CheckListPlus(Pg, 'P', HeldStoredRow());
        Pg.Close();
    end;

    // A ListPlus, a wide cuegroup, a stored row.
    [Test]
    procedure ListPlus_Wide_StoredRow()
    var
        Pg: TestPage "TP Cue In ListPlus";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        CheckListPlus(Pg, 'W', HeldStoredRow());
        Pg.Close();
    end;

    // A ListPlus, a plain cuegroup, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure ListPlus_Plain_LongNumber()
    var
        Pg: TestPage "TP Cue In ListPlus";
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        CheckListPlus(Pg, 'P', HeldLongNumber());
        Pg.Close();
    end;

    // A ListPlus, a wide cuegroup, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure ListPlus_Wide_LongNumber()
    var
        Pg: TestPage "TP Cue In ListPlus";
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        CheckListPlus(Pg, 'W', HeldLongNumber());
        Pg.Close();
    end;

    // A ListPlus, a plain cuegroup, an empty table.
    [Test]
    procedure ListPlus_Plain_NoRow()
    var
        Pg: TestPage "TP Cue In ListPlus";
    begin
        Initialize();
        Pg.OpenView();
        CheckListPlus(Pg, 'P', HeldNoRow());
        Pg.Close();
    end;

    // A ListPlus, a wide cuegroup, an empty table.
    [Test]
    procedure ListPlus_Wide_NoRow()
    var
        Pg: TestPage "TP Cue In ListPlus";
    begin
        Initialize();
        Pg.OpenView();
        CheckListPlus(Pg, 'W', HeldNoRow());
        Pg.Close();
    end;

    // A ListPlus, a plain cuegroup, an empty table and a filter.
    [Test]
    procedure ListPlus_Plain_FilterOnNoRow()
    var
        Pg: TestPage "TP Cue In ListPlus";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        CheckListPlus(Pg, 'P', HeldNoRow());
        Pg.Close();
    end;

    // A ListPlus, a wide cuegroup, an empty table and a filter.
    [Test]
    procedure ListPlus_Wide_FilterOnNoRow()
    var
        Pg: TestPage "TP Cue In ListPlus";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        CheckListPlus(Pg, 'W', HeldNoRow());
        Pg.Close();
    end;

    // A ListPlus, a plain cuegroup, a filter that took the row.
    [Test]
    procedure ListPlus_Plain_FilterWithoutMatch()
    var
        Pg: TestPage "TP Cue In ListPlus";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        CheckListPlus(Pg, 'P', HeldFilterWithoutMatch());
        Pg.Close();
    end;

    // A ListPlus, a wide cuegroup, a filter that took the row.
    [Test]
    procedure ListPlus_Wide_FilterWithoutMatch()
    var
        Pg: TestPage "TP Cue In ListPlus";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        CheckListPlus(Pg, 'W', HeldFilterWithoutMatch());
        Pg.Close();
    end;

    // A ListPlus, a plain cuegroup, the new row of OpenNew.
    [Test]
    procedure ListPlus_Plain_OpenNew()
    var
        Pg: TestPage "TP Cue In ListPlus";
    begin
        Initialize();
        Pg.OpenNew();
        CheckListPlus(Pg, 'P', HeldOpenNew());
        Pg.Close();
    end;

    // A ListPlus, a wide cuegroup, the new row of OpenNew.
    [Test]
    procedure ListPlus_Wide_OpenNew()
    var
        Pg: TestPage "TP Cue In ListPlus";
    begin
        Initialize();
        Pg.OpenNew();
        CheckListPlus(Pg, 'W', HeldOpenNew());
        Pg.Close();
    end;

    // A ListPlus, a plain cuegroup, an empty table opened with OpenEdit.
    [Test]
    procedure ListPlus_Plain_NoRowOpenEdit()
    var
        Pg: TestPage "TP Cue In ListPlus";
    begin
        Initialize();
        Pg.OpenEdit();
        CheckListPlus(Pg, 'P', HeldNoRow());
        Pg.Close();
    end;

    // A ListPlus, a wide cuegroup, an empty table opened with OpenEdit.
    [Test]
    procedure ListPlus_Wide_NoRowOpenEdit()
    var
        Pg: TestPage "TP Cue In ListPlus";
    begin
        Initialize();
        Pg.OpenEdit();
        CheckListPlus(Pg, 'W', HeldNoRow());
        Pg.Close();
    end;

    // A ListPlus, a plain cuegroup, OpenEdit and a filter that took the row.
    [Test]
    procedure ListPlus_Plain_FilterWithoutMatchOpenEdit()
    var
        Pg: TestPage "TP Cue In ListPlus";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenEdit();
        Pg.Filter.SetFilter("No.", 'X');
        CheckListPlus(Pg, 'P', HeldFilterWithoutMatch());
        Pg.Close();
    end;

    // A ListPlus, a wide cuegroup, OpenEdit and a filter that took the row.
    [Test]
    procedure ListPlus_Wide_FilterWithoutMatchOpenEdit()
    var
        Pg: TestPage "TP Cue In ListPlus";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenEdit();
        Pg.Filter.SetFilter("No.", 'X');
        CheckListPlus(Pg, 'W', HeldFilterWithoutMatch());
        Pg.Close();
    end;

    // A ListPlus, controls by name instead of by id, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure ListPlus_ByName()
    var
        Pg: TestPage "TP Cue In ListPlus";
        All, Shown: Text;
        Call: Integer;
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        for Call := 1 to 16 do begin
            Shown := 'equal';
            ClearLastError();
            if not TryListPlusByName(Pg, Call, Shown) then
                Shown := GetLastErrorText();
            All += Shown + ' | ';
        end;
        Pg.Close();
        Assert.AreEqual(
            '0 | ' +
            '0 | ' +
            'AssertEquals for Field: PFieldText Expected = ''Alpha'', Actual = ''0'' | ' +
            '999+ | ' +
            '1000 | ' +
            'equal | ' +
            'AssertEquals for Field: PFieldInt Expected = ''1000'', Actual = ''999+'' | ' +
            'Invalid Conversion. Source: Int32, Destination: NavBoolean. | ' +
            ' | ' +
            'equal | ' +
            'equal | ' +
            '1.50 | ' +
            '0 | ' +
            '999+ | ' +
            'AssertEquals for Field: WFieldInt Expected = ''1000'', Actual = ''999+'' | ' +
            '0 | ',
            All, 'Reads by name');
    end;

    [TryFunction]
    local procedure TryListPlusByName(var Pg: TestPage "TP Cue In ListPlus"; Call: Integer; var Shown: Text)
    begin
        case Call of
            1:
                Shown := Pg.PFieldText.Value();
            2:
                Shown := Format(Pg.PFieldText.AsInteger(), 0, 9);
            3:
                Pg.PFieldText.AssertEquals('Alpha');
            4:
                Shown := Pg.PFieldInt.Value();
            5:
                Shown := Format(Pg.PFieldInt.AsInteger(), 0, 9);
            6:
                Pg.PFieldInt.AssertEquals('999+');
            7:
                Pg.PFieldInt.AssertEquals(1000);
            8:
                Shown := Format(Pg.PFieldBool.AsBoolean(), 0, 9);
            9:
                Shown := Format(Pg.PFieldDate.AsDate(), 0, 9);
            10:
                Pg.PFieldEnum.AssertEquals('999+');
            11:
                Pg.PVariableText.AssertEquals('0');
            12:
                Shown := Pg.PHideValueDec.Value();
            13:
                Shown := Pg.WFieldText.Value();
            14:
                Shown := Pg.WFieldInt.Value();
            15:
                Pg.WFieldInt.AssertEquals('1000');
            16:
                Shown := Format(Pg.WVariableText.AsInteger(), 0, 9);
        end;
    end;

    // A NavigatePage, a plain cuegroup, a stored row.
    [Test]
    procedure NavigatePage_Plain_StoredRow()
    var
        Pg: TestPage "TP Cue In NavigatePage";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        CheckNavigatePage(Pg, 'P', HeldStoredRow());
        Pg.Close();
    end;

    // A NavigatePage, a wide cuegroup, a stored row.
    [Test]
    procedure NavigatePage_Wide_StoredRow()
    var
        Pg: TestPage "TP Cue In NavigatePage";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        CheckNavigatePage(Pg, 'W', HeldStoredRow());
        Pg.Close();
    end;

    // A NavigatePage, a plain cuegroup, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure NavigatePage_Plain_LongNumber()
    var
        Pg: TestPage "TP Cue In NavigatePage";
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        CheckNavigatePage(Pg, 'P', HeldLongNumber());
        Pg.Close();
    end;

    // A NavigatePage, a wide cuegroup, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure NavigatePage_Wide_LongNumber()
    var
        Pg: TestPage "TP Cue In NavigatePage";
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        CheckNavigatePage(Pg, 'W', HeldLongNumber());
        Pg.Close();
    end;

    // A NavigatePage, a plain cuegroup, an empty table.
    [Test]
    procedure NavigatePage_Plain_NoRow()
    var
        Pg: TestPage "TP Cue In NavigatePage";
    begin
        Initialize();
        Pg.OpenView();
        CheckNavigatePage(Pg, 'P', HeldNoRow());
        Pg.Close();
    end;

    // A NavigatePage, a wide cuegroup, an empty table.
    [Test]
    procedure NavigatePage_Wide_NoRow()
    var
        Pg: TestPage "TP Cue In NavigatePage";
    begin
        Initialize();
        Pg.OpenView();
        CheckNavigatePage(Pg, 'W', HeldNoRow());
        Pg.Close();
    end;

    // A NavigatePage, a plain cuegroup, an empty table and a filter.
    [Test]
    procedure NavigatePage_Plain_FilterOnNoRow()
    var
        Pg: TestPage "TP Cue In NavigatePage";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        CheckNavigatePage(Pg, 'P', HeldNoRow());
        Pg.Close();
    end;

    // A NavigatePage, a wide cuegroup, an empty table and a filter.
    [Test]
    procedure NavigatePage_Wide_FilterOnNoRow()
    var
        Pg: TestPage "TP Cue In NavigatePage";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        CheckNavigatePage(Pg, 'W', HeldNoRow());
        Pg.Close();
    end;

    // A NavigatePage, a plain cuegroup, a filter that took the row.
    [Test]
    procedure NavigatePage_Plain_FilterWithoutMatch()
    var
        Pg: TestPage "TP Cue In NavigatePage";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        CheckNavigatePage(Pg, 'P', HeldFilterWithoutMatch());
        Pg.Close();
    end;

    // A NavigatePage, a wide cuegroup, a filter that took the row.
    [Test]
    procedure NavigatePage_Wide_FilterWithoutMatch()
    var
        Pg: TestPage "TP Cue In NavigatePage";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        CheckNavigatePage(Pg, 'W', HeldFilterWithoutMatch());
        Pg.Close();
    end;

    // A NavigatePage, a plain cuegroup, the new row of OpenNew.
    [Test]
    procedure NavigatePage_Plain_OpenNew()
    var
        Pg: TestPage "TP Cue In NavigatePage";
    begin
        Initialize();
        Pg.OpenNew();
        CheckNavigatePage(Pg, 'P', HeldNoRow());
        Pg.Close();
    end;

    // A NavigatePage, a wide cuegroup, the new row of OpenNew.
    [Test]
    procedure NavigatePage_Wide_OpenNew()
    var
        Pg: TestPage "TP Cue In NavigatePage";
    begin
        Initialize();
        Pg.OpenNew();
        CheckNavigatePage(Pg, 'W', HeldNoRow());
        Pg.Close();
    end;

    // A NavigatePage, a plain cuegroup, an empty table opened with OpenEdit.
    [Test]
    procedure NavigatePage_Plain_NoRowOpenEdit()
    var
        Pg: TestPage "TP Cue In NavigatePage";
    begin
        Initialize();
        Pg.OpenEdit();
        CheckNavigatePage(Pg, 'P', HeldNoRow());
        Pg.Close();
    end;

    // A NavigatePage, a wide cuegroup, an empty table opened with OpenEdit.
    [Test]
    procedure NavigatePage_Wide_NoRowOpenEdit()
    var
        Pg: TestPage "TP Cue In NavigatePage";
    begin
        Initialize();
        Pg.OpenEdit();
        CheckNavigatePage(Pg, 'W', HeldNoRow());
        Pg.Close();
    end;

    // A NavigatePage, a plain cuegroup, OpenEdit and a filter that took the row.
    [Test]
    procedure NavigatePage_Plain_FilterWithoutMatchOpenEdit()
    var
        Pg: TestPage "TP Cue In NavigatePage";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenEdit();
        Pg.Filter.SetFilter("No.", 'X');
        CheckNavigatePage(Pg, 'P', HeldFilterWithoutMatch());
        Pg.Close();
    end;

    // A NavigatePage, a wide cuegroup, OpenEdit and a filter that took the row.
    [Test]
    procedure NavigatePage_Wide_FilterWithoutMatchOpenEdit()
    var
        Pg: TestPage "TP Cue In NavigatePage";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenEdit();
        Pg.Filter.SetFilter("No.", 'X');
        CheckNavigatePage(Pg, 'W', HeldFilterWithoutMatch());
        Pg.Close();
    end;

    // A NavigatePage, controls by name instead of by id, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure NavigatePage_ByName()
    var
        Pg: TestPage "TP Cue In NavigatePage";
        All, Shown: Text;
        Call: Integer;
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        for Call := 1 to 16 do begin
            Shown := 'equal';
            ClearLastError();
            if not TryNavigatePageByName(Pg, Call, Shown) then
                Shown := GetLastErrorText();
            All += Shown + ' | ';
        end;
        Pg.Close();
        Assert.AreEqual(
            '0 | ' +
            '0 | ' +
            'AssertEquals for Field: PFieldText Expected = ''Alpha'', Actual = ''0'' | ' +
            '999+ | ' +
            '1000 | ' +
            'equal | ' +
            'AssertEquals for Field: PFieldInt Expected = ''1000'', Actual = ''999+'' | ' +
            'Invalid Conversion. Source: Int32, Destination: NavBoolean. | ' +
            ' | ' +
            'equal | ' +
            'equal | ' +
            '1.50 | ' +
            '0 | ' +
            '999+ | ' +
            'AssertEquals for Field: WFieldInt Expected = ''1000'', Actual = ''999+'' | ' +
            '0 | ',
            All, 'Reads by name');
    end;

    [TryFunction]
    local procedure TryNavigatePageByName(var Pg: TestPage "TP Cue In NavigatePage"; Call: Integer; var Shown: Text)
    begin
        case Call of
            1:
                Shown := Pg.PFieldText.Value();
            2:
                Shown := Format(Pg.PFieldText.AsInteger(), 0, 9);
            3:
                Pg.PFieldText.AssertEquals('Alpha');
            4:
                Shown := Pg.PFieldInt.Value();
            5:
                Shown := Format(Pg.PFieldInt.AsInteger(), 0, 9);
            6:
                Pg.PFieldInt.AssertEquals('999+');
            7:
                Pg.PFieldInt.AssertEquals(1000);
            8:
                Shown := Format(Pg.PFieldBool.AsBoolean(), 0, 9);
            9:
                Shown := Format(Pg.PFieldDate.AsDate(), 0, 9);
            10:
                Pg.PFieldEnum.AssertEquals('999+');
            11:
                Pg.PVariableText.AssertEquals('0');
            12:
                Shown := Pg.PHideValueDec.Value();
            13:
                Shown := Pg.WFieldText.Value();
            14:
                Shown := Pg.WFieldInt.Value();
            15:
                Pg.WFieldInt.AssertEquals('1000');
            16:
                Shown := Format(Pg.WVariableText.AsInteger(), 0, 9);
        end;
    end;

    // A StandardDialog, a plain cuegroup, a stored row.
    [Test]
    procedure StandardDialog_Plain_StoredRow()
    var
        Pg: TestPage "TP Cue In StandardDialog";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        CheckStandardDialog(Pg, 'P', HeldStoredRow());
        Pg.Close();
    end;

    // A StandardDialog, a wide cuegroup, a stored row.
    [Test]
    procedure StandardDialog_Wide_StoredRow()
    var
        Pg: TestPage "TP Cue In StandardDialog";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        CheckStandardDialog(Pg, 'W', HeldStoredRow());
        Pg.Close();
    end;

    // A StandardDialog, a plain cuegroup, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure StandardDialog_Plain_LongNumber()
    var
        Pg: TestPage "TP Cue In StandardDialog";
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        CheckStandardDialog(Pg, 'P', HeldLongNumber());
        Pg.Close();
    end;

    // A StandardDialog, a wide cuegroup, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure StandardDialog_Wide_LongNumber()
    var
        Pg: TestPage "TP Cue In StandardDialog";
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        CheckStandardDialog(Pg, 'W', HeldLongNumber());
        Pg.Close();
    end;

    // A StandardDialog, a plain cuegroup, an empty table.
    [Test]
    procedure StandardDialog_Plain_NoRow()
    var
        Pg: TestPage "TP Cue In StandardDialog";
    begin
        Initialize();
        Pg.OpenView();
        CheckStandardDialog(Pg, 'P', HeldNoRow());
        Pg.Close();
    end;

    // A StandardDialog, a wide cuegroup, an empty table.
    [Test]
    procedure StandardDialog_Wide_NoRow()
    var
        Pg: TestPage "TP Cue In StandardDialog";
    begin
        Initialize();
        Pg.OpenView();
        CheckStandardDialog(Pg, 'W', HeldNoRow());
        Pg.Close();
    end;

    // A StandardDialog, a plain cuegroup, an empty table and a filter.
    [Test]
    procedure StandardDialog_Plain_FilterOnNoRow()
    var
        Pg: TestPage "TP Cue In StandardDialog";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        CheckStandardDialog(Pg, 'P', HeldNoRow());
        Pg.Close();
    end;

    // A StandardDialog, a wide cuegroup, an empty table and a filter.
    [Test]
    procedure StandardDialog_Wide_FilterOnNoRow()
    var
        Pg: TestPage "TP Cue In StandardDialog";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        CheckStandardDialog(Pg, 'W', HeldNoRow());
        Pg.Close();
    end;

    // A StandardDialog, a plain cuegroup, a filter that took the row.
    [Test]
    procedure StandardDialog_Plain_FilterWithoutMatch()
    var
        Pg: TestPage "TP Cue In StandardDialog";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        CheckStandardDialog(Pg, 'P', HeldFilterWithoutMatch());
        Pg.Close();
    end;

    // A StandardDialog, a wide cuegroup, a filter that took the row.
    [Test]
    procedure StandardDialog_Wide_FilterWithoutMatch()
    var
        Pg: TestPage "TP Cue In StandardDialog";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        CheckStandardDialog(Pg, 'W', HeldFilterWithoutMatch());
        Pg.Close();
    end;

    // A StandardDialog, a plain cuegroup, the new row of OpenNew.
    [Test]
    procedure StandardDialog_Plain_OpenNew()
    var
        Pg: TestPage "TP Cue In StandardDialog";
    begin
        Initialize();
        Pg.OpenNew();
        CheckStandardDialog(Pg, 'P', HeldNoRow());
        Pg.Close();
    end;

    // A StandardDialog, a wide cuegroup, the new row of OpenNew.
    [Test]
    procedure StandardDialog_Wide_OpenNew()
    var
        Pg: TestPage "TP Cue In StandardDialog";
    begin
        Initialize();
        Pg.OpenNew();
        CheckStandardDialog(Pg, 'W', HeldNoRow());
        Pg.Close();
    end;

    // A StandardDialog, a plain cuegroup, an empty table opened with OpenEdit.
    [Test]
    procedure StandardDialog_Plain_NoRowOpenEdit()
    var
        Pg: TestPage "TP Cue In StandardDialog";
    begin
        Initialize();
        Pg.OpenEdit();
        CheckStandardDialog(Pg, 'P', HeldNoRow());
        Pg.Close();
    end;

    // A StandardDialog, a wide cuegroup, an empty table opened with OpenEdit.
    [Test]
    procedure StandardDialog_Wide_NoRowOpenEdit()
    var
        Pg: TestPage "TP Cue In StandardDialog";
    begin
        Initialize();
        Pg.OpenEdit();
        CheckStandardDialog(Pg, 'W', HeldNoRow());
        Pg.Close();
    end;

    // A StandardDialog, a plain cuegroup, OpenEdit and a filter that took the row.
    [Test]
    procedure StandardDialog_Plain_FilterWithoutMatchOpenEdit()
    var
        Pg: TestPage "TP Cue In StandardDialog";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenEdit();
        Pg.Filter.SetFilter("No.", 'X');
        CheckStandardDialog(Pg, 'P', HeldFilterWithoutMatch());
        Pg.Close();
    end;

    // A StandardDialog, a wide cuegroup, OpenEdit and a filter that took the row.
    [Test]
    procedure StandardDialog_Wide_FilterWithoutMatchOpenEdit()
    var
        Pg: TestPage "TP Cue In StandardDialog";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenEdit();
        Pg.Filter.SetFilter("No.", 'X');
        CheckStandardDialog(Pg, 'W', HeldFilterWithoutMatch());
        Pg.Close();
    end;

    // A StandardDialog, controls by name instead of by id, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure StandardDialog_ByName()
    var
        Pg: TestPage "TP Cue In StandardDialog";
        All, Shown: Text;
        Call: Integer;
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        for Call := 1 to 16 do begin
            Shown := 'equal';
            ClearLastError();
            if not TryStandardDialogByName(Pg, Call, Shown) then
                Shown := GetLastErrorText();
            All += Shown + ' | ';
        end;
        Pg.Close();
        Assert.AreEqual(
            '0 | ' +
            '0 | ' +
            'AssertEquals for Field: PFieldText Expected = ''Alpha'', Actual = ''0'' | ' +
            '999+ | ' +
            '1000 | ' +
            'equal | ' +
            'AssertEquals for Field: PFieldInt Expected = ''1000'', Actual = ''999+'' | ' +
            'Invalid Conversion. Source: Int32, Destination: NavBoolean. | ' +
            ' | ' +
            'equal | ' +
            'equal | ' +
            '1.50 | ' +
            '0 | ' +
            '999+ | ' +
            'AssertEquals for Field: WFieldInt Expected = ''1000'', Actual = ''999+'' | ' +
            '0 | ',
            All, 'Reads by name');
    end;

    [TryFunction]
    local procedure TryStandardDialogByName(var Pg: TestPage "TP Cue In StandardDialog"; Call: Integer; var Shown: Text)
    begin
        case Call of
            1:
                Shown := Pg.PFieldText.Value();
            2:
                Shown := Format(Pg.PFieldText.AsInteger(), 0, 9);
            3:
                Pg.PFieldText.AssertEquals('Alpha');
            4:
                Shown := Pg.PFieldInt.Value();
            5:
                Shown := Format(Pg.PFieldInt.AsInteger(), 0, 9);
            6:
                Pg.PFieldInt.AssertEquals('999+');
            7:
                Pg.PFieldInt.AssertEquals(1000);
            8:
                Shown := Format(Pg.PFieldBool.AsBoolean(), 0, 9);
            9:
                Shown := Format(Pg.PFieldDate.AsDate(), 0, 9);
            10:
                Pg.PFieldEnum.AssertEquals('999+');
            11:
                Pg.PVariableText.AssertEquals('0');
            12:
                Shown := Pg.PHideValueDec.Value();
            13:
                Shown := Pg.WFieldText.Value();
            14:
                Shown := Pg.WFieldInt.Value();
            15:
                Pg.WFieldInt.AssertEquals('1000');
            16:
                Shown := Format(Pg.WVariableText.AsInteger(), 0, 9);
        end;
    end;

    // A ConfirmationDialog, a plain cuegroup, a stored row.
    [Test]
    procedure ConfirmationDialog_Plain_StoredRow()
    var
        Pg: TestPage "TP Cue In ConfirmationDialog";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        CheckConfirmationDialog(Pg, 'P', HeldStoredRow());
        Pg.Close();
    end;

    // A ConfirmationDialog, a wide cuegroup, a stored row.
    [Test]
    procedure ConfirmationDialog_Wide_StoredRow()
    var
        Pg: TestPage "TP Cue In ConfirmationDialog";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        CheckConfirmationDialog(Pg, 'W', HeldStoredRow());
        Pg.Close();
    end;

    // A ConfirmationDialog, a plain cuegroup, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure ConfirmationDialog_Plain_LongNumber()
    var
        Pg: TestPage "TP Cue In ConfirmationDialog";
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        CheckConfirmationDialog(Pg, 'P', HeldLongNumber());
        Pg.Close();
    end;

    // A ConfirmationDialog, a wide cuegroup, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure ConfirmationDialog_Wide_LongNumber()
    var
        Pg: TestPage "TP Cue In ConfirmationDialog";
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        CheckConfirmationDialog(Pg, 'W', HeldLongNumber());
        Pg.Close();
    end;

    // A ConfirmationDialog, a plain cuegroup, an empty table.
    [Test]
    procedure ConfirmationDialog_Plain_NoRow()
    var
        Pg: TestPage "TP Cue In ConfirmationDialog";
    begin
        Initialize();
        Pg.OpenView();
        CheckConfirmationDialog(Pg, 'P', HeldNoRow());
        Pg.Close();
    end;

    // A ConfirmationDialog, a wide cuegroup, an empty table.
    [Test]
    procedure ConfirmationDialog_Wide_NoRow()
    var
        Pg: TestPage "TP Cue In ConfirmationDialog";
    begin
        Initialize();
        Pg.OpenView();
        CheckConfirmationDialog(Pg, 'W', HeldNoRow());
        Pg.Close();
    end;

    // A ConfirmationDialog, a plain cuegroup, an empty table and a filter.
    [Test]
    procedure ConfirmationDialog_Plain_FilterOnNoRow()
    var
        Pg: TestPage "TP Cue In ConfirmationDialog";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        CheckConfirmationDialog(Pg, 'P', HeldNoRow());
        Pg.Close();
    end;

    // A ConfirmationDialog, a wide cuegroup, an empty table and a filter.
    [Test]
    procedure ConfirmationDialog_Wide_FilterOnNoRow()
    var
        Pg: TestPage "TP Cue In ConfirmationDialog";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        CheckConfirmationDialog(Pg, 'W', HeldNoRow());
        Pg.Close();
    end;

    // A ConfirmationDialog, a plain cuegroup, a filter that took the row.
    [Test]
    procedure ConfirmationDialog_Plain_FilterWithoutMatch()
    var
        Pg: TestPage "TP Cue In ConfirmationDialog";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        CheckConfirmationDialog(Pg, 'P', HeldFilterWithoutMatch());
        Pg.Close();
    end;

    // A ConfirmationDialog, a wide cuegroup, a filter that took the row.
    [Test]
    procedure ConfirmationDialog_Wide_FilterWithoutMatch()
    var
        Pg: TestPage "TP Cue In ConfirmationDialog";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        CheckConfirmationDialog(Pg, 'W', HeldFilterWithoutMatch());
        Pg.Close();
    end;

    // A ConfirmationDialog, a plain cuegroup, the new row of OpenNew.
    [Test]
    procedure ConfirmationDialog_Plain_OpenNew()
    var
        Pg: TestPage "TP Cue In ConfirmationDialog";
    begin
        Initialize();
        Pg.OpenNew();
        CheckConfirmationDialog(Pg, 'P', HeldNoRow());
        Pg.Close();
    end;

    // A ConfirmationDialog, a wide cuegroup, the new row of OpenNew.
    [Test]
    procedure ConfirmationDialog_Wide_OpenNew()
    var
        Pg: TestPage "TP Cue In ConfirmationDialog";
    begin
        Initialize();
        Pg.OpenNew();
        CheckConfirmationDialog(Pg, 'W', HeldNoRow());
        Pg.Close();
    end;

    // A ConfirmationDialog, a plain cuegroup, an empty table opened with OpenEdit.
    [Test]
    procedure ConfirmationDialog_Plain_NoRowOpenEdit()
    var
        Pg: TestPage "TP Cue In ConfirmationDialog";
    begin
        Initialize();
        Pg.OpenEdit();
        CheckConfirmationDialog(Pg, 'P', HeldNoRow());
        Pg.Close();
    end;

    // A ConfirmationDialog, a wide cuegroup, an empty table opened with OpenEdit.
    [Test]
    procedure ConfirmationDialog_Wide_NoRowOpenEdit()
    var
        Pg: TestPage "TP Cue In ConfirmationDialog";
    begin
        Initialize();
        Pg.OpenEdit();
        CheckConfirmationDialog(Pg, 'W', HeldNoRow());
        Pg.Close();
    end;

    // A ConfirmationDialog, a plain cuegroup, OpenEdit and a filter that took the row.
    [Test]
    procedure ConfirmationDialog_Plain_FilterWithoutMatchOpenEdit()
    var
        Pg: TestPage "TP Cue In ConfirmationDialog";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenEdit();
        Pg.Filter.SetFilter("No.", 'X');
        CheckConfirmationDialog(Pg, 'P', HeldFilterWithoutMatch());
        Pg.Close();
    end;

    // A ConfirmationDialog, a wide cuegroup, OpenEdit and a filter that took the row.
    [Test]
    procedure ConfirmationDialog_Wide_FilterWithoutMatchOpenEdit()
    var
        Pg: TestPage "TP Cue In ConfirmationDialog";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenEdit();
        Pg.Filter.SetFilter("No.", 'X');
        CheckConfirmationDialog(Pg, 'W', HeldFilterWithoutMatch());
        Pg.Close();
    end;

    // A ConfirmationDialog, controls by name instead of by id, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure ConfirmationDialog_ByName()
    var
        Pg: TestPage "TP Cue In ConfirmationDialog";
        All, Shown: Text;
        Call: Integer;
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        for Call := 1 to 16 do begin
            Shown := 'equal';
            ClearLastError();
            if not TryConfirmationDialogByName(Pg, Call, Shown) then
                Shown := GetLastErrorText();
            All += Shown + ' | ';
        end;
        Pg.Close();
        Assert.AreEqual(
            '0 | ' +
            '0 | ' +
            'AssertEquals for Field: PFieldText Expected = ''Alpha'', Actual = ''0'' | ' +
            '999+ | ' +
            '1000 | ' +
            'equal | ' +
            'AssertEquals for Field: PFieldInt Expected = ''1000'', Actual = ''999+'' | ' +
            'Invalid Conversion. Source: Int32, Destination: NavBoolean. | ' +
            ' | ' +
            'equal | ' +
            'equal | ' +
            '1.50 | ' +
            '0 | ' +
            '999+ | ' +
            'AssertEquals for Field: WFieldInt Expected = ''1000'', Actual = ''999+'' | ' +
            '0 | ',
            All, 'Reads by name');
    end;

    [TryFunction]
    local procedure TryConfirmationDialogByName(var Pg: TestPage "TP Cue In ConfirmationDialog"; Call: Integer; var Shown: Text)
    begin
        case Call of
            1:
                Shown := Pg.PFieldText.Value();
            2:
                Shown := Format(Pg.PFieldText.AsInteger(), 0, 9);
            3:
                Pg.PFieldText.AssertEquals('Alpha');
            4:
                Shown := Pg.PFieldInt.Value();
            5:
                Shown := Format(Pg.PFieldInt.AsInteger(), 0, 9);
            6:
                Pg.PFieldInt.AssertEquals('999+');
            7:
                Pg.PFieldInt.AssertEquals(1000);
            8:
                Shown := Format(Pg.PFieldBool.AsBoolean(), 0, 9);
            9:
                Shown := Format(Pg.PFieldDate.AsDate(), 0, 9);
            10:
                Pg.PFieldEnum.AssertEquals('999+');
            11:
                Pg.PVariableText.AssertEquals('0');
            12:
                Shown := Pg.PHideValueDec.Value();
            13:
                Shown := Pg.WFieldText.Value();
            14:
                Shown := Pg.WFieldInt.Value();
            15:
                Pg.WFieldInt.AssertEquals('1000');
            16:
                Shown := Format(Pg.WVariableText.AsInteger(), 0, 9);
        end;
    end;

    // A page without PageType, a plain cuegroup, a stored row.
    [Test]
    procedure NoPageType_Plain_StoredRow()
    var
        Pg: TestPage "TP Cue In NoPageType";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        CheckNoPageType(Pg, 'P', HeldStoredRow());
        Pg.Close();
    end;

    // A page without PageType, a wide cuegroup, a stored row.
    [Test]
    procedure NoPageType_Wide_StoredRow()
    var
        Pg: TestPage "TP Cue In NoPageType";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        CheckNoPageType(Pg, 'W', HeldStoredRow());
        Pg.Close();
    end;

    // A page without PageType, a plain cuegroup, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure NoPageType_Plain_LongNumber()
    var
        Pg: TestPage "TP Cue In NoPageType";
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        CheckNoPageType(Pg, 'P', HeldLongNumber());
        Pg.Close();
    end;

    // A page without PageType, a wide cuegroup, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure NoPageType_Wide_LongNumber()
    var
        Pg: TestPage "TP Cue In NoPageType";
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        CheckNoPageType(Pg, 'W', HeldLongNumber());
        Pg.Close();
    end;

    // A page without PageType, a plain cuegroup, an empty table.
    [Test]
    procedure NoPageType_Plain_NoRow()
    var
        Pg: TestPage "TP Cue In NoPageType";
    begin
        Initialize();
        Pg.OpenView();
        CheckNoPageType(Pg, 'P', HeldNoRow());
        Pg.Close();
    end;

    // A page without PageType, a wide cuegroup, an empty table.
    [Test]
    procedure NoPageType_Wide_NoRow()
    var
        Pg: TestPage "TP Cue In NoPageType";
    begin
        Initialize();
        Pg.OpenView();
        CheckNoPageType(Pg, 'W', HeldNoRow());
        Pg.Close();
    end;

    // A page without PageType, a plain cuegroup, an empty table and a filter.
    [Test]
    procedure NoPageType_Plain_FilterOnNoRow()
    var
        Pg: TestPage "TP Cue In NoPageType";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        CheckNoPageType(Pg, 'P', HeldNoRow());
        Pg.Close();
    end;

    // A page without PageType, a wide cuegroup, an empty table and a filter.
    [Test]
    procedure NoPageType_Wide_FilterOnNoRow()
    var
        Pg: TestPage "TP Cue In NoPageType";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        CheckNoPageType(Pg, 'W', HeldNoRow());
        Pg.Close();
    end;

    // A page without PageType, a plain cuegroup, a filter that took the row.
    [Test]
    procedure NoPageType_Plain_FilterWithoutMatch()
    var
        Pg: TestPage "TP Cue In NoPageType";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        CheckNoPageType(Pg, 'P', HeldFilterWithoutMatch());
        Pg.Close();
    end;

    // A page without PageType, a wide cuegroup, a filter that took the row.
    [Test]
    procedure NoPageType_Wide_FilterWithoutMatch()
    var
        Pg: TestPage "TP Cue In NoPageType";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        CheckNoPageType(Pg, 'W', HeldFilterWithoutMatch());
        Pg.Close();
    end;

    // A page without PageType, a plain cuegroup, the new row of OpenNew.
    [Test]
    procedure NoPageType_Plain_OpenNew()
    var
        Pg: TestPage "TP Cue In NoPageType";
    begin
        Initialize();
        Pg.OpenNew();
        CheckNoPageType(Pg, 'P', HeldOpenNew());
        Pg.Close();
    end;

    // A page without PageType, a wide cuegroup, the new row of OpenNew.
    [Test]
    procedure NoPageType_Wide_OpenNew()
    var
        Pg: TestPage "TP Cue In NoPageType";
    begin
        Initialize();
        Pg.OpenNew();
        CheckNoPageType(Pg, 'W', HeldOpenNew());
        Pg.Close();
    end;

    // A page without PageType, a plain cuegroup, an empty table opened with OpenEdit.
    [Test]
    procedure NoPageType_Plain_NoRowOpenEdit()
    var
        Pg: TestPage "TP Cue In NoPageType";
    begin
        Initialize();
        Pg.OpenEdit();
        CheckNoPageType(Pg, 'P', HeldNoRow());
        Pg.Close();
    end;

    // A page without PageType, a wide cuegroup, an empty table opened with OpenEdit.
    [Test]
    procedure NoPageType_Wide_NoRowOpenEdit()
    var
        Pg: TestPage "TP Cue In NoPageType";
    begin
        Initialize();
        Pg.OpenEdit();
        CheckNoPageType(Pg, 'W', HeldNoRow());
        Pg.Close();
    end;

    // A page without PageType, a plain cuegroup, OpenEdit and a filter that took the row.
    [Test]
    procedure NoPageType_Plain_FilterWithoutMatchOpenEdit()
    var
        Pg: TestPage "TP Cue In NoPageType";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenEdit();
        Pg.Filter.SetFilter("No.", 'X');
        CheckNoPageType(Pg, 'P', HeldFilterWithoutMatch());
        Pg.Close();
    end;

    // A page without PageType, a wide cuegroup, OpenEdit and a filter that took the row.
    [Test]
    procedure NoPageType_Wide_FilterWithoutMatchOpenEdit()
    var
        Pg: TestPage "TP Cue In NoPageType";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenEdit();
        Pg.Filter.SetFilter("No.", 'X');
        CheckNoPageType(Pg, 'W', HeldFilterWithoutMatch());
        Pg.Close();
    end;

    // A page without PageType, controls by name instead of by id, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure NoPageType_ByName()
    var
        Pg: TestPage "TP Cue In NoPageType";
        All, Shown: Text;
        Call: Integer;
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        for Call := 1 to 16 do begin
            Shown := 'equal';
            ClearLastError();
            if not TryNoPageTypeByName(Pg, Call, Shown) then
                Shown := GetLastErrorText();
            All += Shown + ' | ';
        end;
        Pg.Close();
        Assert.AreEqual(
            '0 | ' +
            '0 | ' +
            'AssertEquals for Field: PFieldText Expected = ''Alpha'', Actual = ''0'' | ' +
            '999+ | ' +
            '1000 | ' +
            'equal | ' +
            'AssertEquals for Field: PFieldInt Expected = ''1000'', Actual = ''999+'' | ' +
            'Invalid Conversion. Source: Int32, Destination: NavBoolean. | ' +
            ' | ' +
            'equal | ' +
            'equal | ' +
            '1.50 | ' +
            '0 | ' +
            '999+ | ' +
            'AssertEquals for Field: WFieldInt Expected = ''1000'', Actual = ''999+'' | ' +
            '0 | ',
            All, 'Reads by name');
    end;

    [TryFunction]
    local procedure TryNoPageTypeByName(var Pg: TestPage "TP Cue In NoPageType"; Call: Integer; var Shown: Text)
    begin
        case Call of
            1:
                Shown := Pg.PFieldText.Value();
            2:
                Shown := Format(Pg.PFieldText.AsInteger(), 0, 9);
            3:
                Pg.PFieldText.AssertEquals('Alpha');
            4:
                Shown := Pg.PFieldInt.Value();
            5:
                Shown := Format(Pg.PFieldInt.AsInteger(), 0, 9);
            6:
                Pg.PFieldInt.AssertEquals('999+');
            7:
                Pg.PFieldInt.AssertEquals(1000);
            8:
                Shown := Format(Pg.PFieldBool.AsBoolean(), 0, 9);
            9:
                Shown := Format(Pg.PFieldDate.AsDate(), 0, 9);
            10:
                Pg.PFieldEnum.AssertEquals('999+');
            11:
                Pg.PVariableText.AssertEquals('0');
            12:
                Shown := Pg.PHideValueDec.Value();
            13:
                Shown := Pg.WFieldText.Value();
            14:
                Shown := Pg.WFieldInt.Value();
            15:
                Pg.WFieldInt.AssertEquals('1000');
            16:
                Shown := Format(Pg.WVariableText.AsInteger(), 0, 9);
        end;
    end;

    // A CardPart, a plain cuegroup, a stored row.
    [Test]
    procedure CardPart_Plain_StoredRow()
    var
        Pg: TestPage "TP Cue In CardPart";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        CheckCardPart(Pg, 'P', HeldStoredRow());
        Pg.Close();
    end;

    // A CardPart, a wide cuegroup, a stored row.
    [Test]
    procedure CardPart_Wide_StoredRow()
    var
        Pg: TestPage "TP Cue In CardPart";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        CheckCardPart(Pg, 'W', HeldStoredRow());
        Pg.Close();
    end;

    // A CardPart, a plain cuegroup, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure CardPart_Plain_LongNumber()
    var
        Pg: TestPage "TP Cue In CardPart";
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        CheckCardPart(Pg, 'P', HeldLongNumber());
        Pg.Close();
    end;

    // A CardPart, a wide cuegroup, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure CardPart_Wide_LongNumber()
    var
        Pg: TestPage "TP Cue In CardPart";
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        CheckCardPart(Pg, 'W', HeldLongNumber());
        Pg.Close();
    end;

    // A CardPart, a plain cuegroup, an empty table.
    [Test]
    procedure CardPart_Plain_NoRow()
    var
        Pg: TestPage "TP Cue In CardPart";
    begin
        Initialize();
        Pg.OpenView();
        CheckCardPart(Pg, 'P', HeldNoRow());
        Pg.Close();
    end;

    // A CardPart, a wide cuegroup, an empty table.
    [Test]
    procedure CardPart_Wide_NoRow()
    var
        Pg: TestPage "TP Cue In CardPart";
    begin
        Initialize();
        Pg.OpenView();
        CheckCardPart(Pg, 'W', HeldNoRow());
        Pg.Close();
    end;

    // A CardPart, a plain cuegroup, an empty table and a filter.
    [Test]
    procedure CardPart_Plain_FilterOnNoRow()
    var
        Pg: TestPage "TP Cue In CardPart";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        CheckCardPart(Pg, 'P', HeldNoRow());
        Pg.Close();
    end;

    // A CardPart, a wide cuegroup, an empty table and a filter.
    [Test]
    procedure CardPart_Wide_FilterOnNoRow()
    var
        Pg: TestPage "TP Cue In CardPart";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        CheckCardPart(Pg, 'W', HeldNoRow());
        Pg.Close();
    end;

    // A CardPart, a plain cuegroup, a filter that took the row.
    [Test]
    procedure CardPart_Plain_FilterWithoutMatch()
    var
        Pg: TestPage "TP Cue In CardPart";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        CheckCardPart(Pg, 'P', HeldFilterWithoutMatch());
        Pg.Close();
    end;

    // A CardPart, a wide cuegroup, a filter that took the row.
    [Test]
    procedure CardPart_Wide_FilterWithoutMatch()
    var
        Pg: TestPage "TP Cue In CardPart";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        CheckCardPart(Pg, 'W', HeldFilterWithoutMatch());
        Pg.Close();
    end;

    // A CardPart, a plain cuegroup, the new row of OpenNew.
    [Test]
    procedure CardPart_Plain_OpenNew()
    var
        Pg: TestPage "TP Cue In CardPart";
    begin
        Initialize();
        Pg.OpenNew();
        CheckCardPart(Pg, 'P', HeldOpenNew());
        Pg.Close();
    end;

    // A CardPart, a wide cuegroup, the new row of OpenNew.
    [Test]
    procedure CardPart_Wide_OpenNew()
    var
        Pg: TestPage "TP Cue In CardPart";
    begin
        Initialize();
        Pg.OpenNew();
        CheckCardPart(Pg, 'W', HeldOpenNew());
        Pg.Close();
    end;

    // A CardPart, a plain cuegroup, an empty table opened with OpenEdit.
    [Test]
    procedure CardPart_Plain_NoRowOpenEdit()
    var
        Pg: TestPage "TP Cue In CardPart";
    begin
        Initialize();
        Pg.OpenEdit();
        CheckCardPart(Pg, 'P', HeldNoRow());
        Pg.Close();
    end;

    // A CardPart, a wide cuegroup, an empty table opened with OpenEdit.
    [Test]
    procedure CardPart_Wide_NoRowOpenEdit()
    var
        Pg: TestPage "TP Cue In CardPart";
    begin
        Initialize();
        Pg.OpenEdit();
        CheckCardPart(Pg, 'W', HeldNoRow());
        Pg.Close();
    end;

    // A CardPart, a plain cuegroup, OpenEdit and a filter that took the row.
    [Test]
    procedure CardPart_Plain_FilterWithoutMatchOpenEdit()
    var
        Pg: TestPage "TP Cue In CardPart";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenEdit();
        Pg.Filter.SetFilter("No.", 'X');
        CheckCardPart(Pg, 'P', HeldFilterWithoutMatch());
        Pg.Close();
    end;

    // A CardPart, a wide cuegroup, OpenEdit and a filter that took the row.
    [Test]
    procedure CardPart_Wide_FilterWithoutMatchOpenEdit()
    var
        Pg: TestPage "TP Cue In CardPart";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenEdit();
        Pg.Filter.SetFilter("No.", 'X');
        CheckCardPart(Pg, 'W', HeldFilterWithoutMatch());
        Pg.Close();
    end;

    // A CardPart, controls by name instead of by id, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure CardPart_ByName()
    var
        Pg: TestPage "TP Cue In CardPart";
        All, Shown: Text;
        Call: Integer;
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        for Call := 1 to 16 do begin
            Shown := 'equal';
            ClearLastError();
            if not TryCardPartByName(Pg, Call, Shown) then
                Shown := GetLastErrorText();
            All += Shown + ' | ';
        end;
        Pg.Close();
        Assert.AreEqual(
            '0 | ' +
            '0 | ' +
            'AssertEquals for Field: PFieldText Expected = ''Alpha'', Actual = ''0'' | ' +
            '999+ | ' +
            '1000 | ' +
            'equal | ' +
            'AssertEquals for Field: PFieldInt Expected = ''1000'', Actual = ''999+'' | ' +
            'Invalid Conversion. Source: Int32, Destination: NavBoolean. | ' +
            ' | ' +
            'equal | ' +
            'equal | ' +
            '1.50 | ' +
            '0 | ' +
            '999+ | ' +
            'AssertEquals for Field: WFieldInt Expected = ''1000'', Actual = ''999+'' | ' +
            '0 | ',
            All, 'Reads by name');
    end;

    [TryFunction]
    local procedure TryCardPartByName(var Pg: TestPage "TP Cue In CardPart"; Call: Integer; var Shown: Text)
    begin
        case Call of
            1:
                Shown := Pg.PFieldText.Value();
            2:
                Shown := Format(Pg.PFieldText.AsInteger(), 0, 9);
            3:
                Pg.PFieldText.AssertEquals('Alpha');
            4:
                Shown := Pg.PFieldInt.Value();
            5:
                Shown := Format(Pg.PFieldInt.AsInteger(), 0, 9);
            6:
                Pg.PFieldInt.AssertEquals('999+');
            7:
                Pg.PFieldInt.AssertEquals(1000);
            8:
                Shown := Format(Pg.PFieldBool.AsBoolean(), 0, 9);
            9:
                Shown := Format(Pg.PFieldDate.AsDate(), 0, 9);
            10:
                Pg.PFieldEnum.AssertEquals('999+');
            11:
                Pg.PVariableText.AssertEquals('0');
            12:
                Shown := Pg.PHideValueDec.Value();
            13:
                Shown := Pg.WFieldText.Value();
            14:
                Shown := Pg.WFieldInt.Value();
            15:
                Pg.WFieldInt.AssertEquals('1000');
            16:
                Shown := Format(Pg.WVariableText.AsInteger(), 0, 9);
        end;
    end;

    // A ListPart, a plain cuegroup, a stored row.
    [Test]
    procedure ListPart_Plain_StoredRow()
    var
        Pg: TestPage "TP Cue In ListPart";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        CheckListPart(Pg, 'P', HeldStoredRow());
        Pg.Close();
    end;

    // A ListPart, a wide cuegroup, a stored row.
    [Test]
    procedure ListPart_Wide_StoredRow()
    var
        Pg: TestPage "TP Cue In ListPart";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        CheckListPart(Pg, 'W', HeldStoredRow());
        Pg.Close();
    end;

    // A ListPart, a plain cuegroup, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure ListPart_Plain_LongNumber()
    var
        Pg: TestPage "TP Cue In ListPart";
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        CheckListPart(Pg, 'P', HeldLongNumber());
        Pg.Close();
    end;

    // A ListPart, a wide cuegroup, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure ListPart_Wide_LongNumber()
    var
        Pg: TestPage "TP Cue In ListPart";
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        CheckListPart(Pg, 'W', HeldLongNumber());
        Pg.Close();
    end;

    // A ListPart, a plain cuegroup, an empty table.
    [Test]
    procedure ListPart_Plain_NoRow()
    var
        Pg: TestPage "TP Cue In ListPart";
    begin
        Initialize();
        Pg.OpenView();
        CheckListPart(Pg, 'P', HeldNoRow());
        Pg.Close();
    end;

    // A ListPart, a wide cuegroup, an empty table.
    [Test]
    procedure ListPart_Wide_NoRow()
    var
        Pg: TestPage "TP Cue In ListPart";
    begin
        Initialize();
        Pg.OpenView();
        CheckListPart(Pg, 'W', HeldNoRow());
        Pg.Close();
    end;

    // A ListPart, a plain cuegroup, an empty table and a filter.
    [Test]
    procedure ListPart_Plain_FilterOnNoRow()
    var
        Pg: TestPage "TP Cue In ListPart";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        CheckListPart(Pg, 'P', HeldNoRow());
        Pg.Close();
    end;

    // A ListPart, a wide cuegroup, an empty table and a filter.
    [Test]
    procedure ListPart_Wide_FilterOnNoRow()
    var
        Pg: TestPage "TP Cue In ListPart";
    begin
        Initialize();
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        CheckListPart(Pg, 'W', HeldNoRow());
        Pg.Close();
    end;

    // A ListPart, a plain cuegroup, a filter that took the row.
    [Test]
    procedure ListPart_Plain_FilterWithoutMatch()
    var
        Pg: TestPage "TP Cue In ListPart";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        CheckListPart(Pg, 'P', HeldFilterWithoutMatch());
        Pg.Close();
    end;

    // A ListPart, a wide cuegroup, a filter that took the row.
    [Test]
    procedure ListPart_Wide_FilterWithoutMatch()
    var
        Pg: TestPage "TP Cue In ListPart";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenView();
        Pg.Filter.SetFilter("No.", 'X');
        CheckListPart(Pg, 'W', HeldFilterWithoutMatch());
        Pg.Close();
    end;

    // A ListPart, a plain cuegroup, the new row of OpenNew.
    [Test]
    procedure ListPart_Plain_OpenNew()
    var
        Pg: TestPage "TP Cue In ListPart";
    begin
        Initialize();
        Pg.OpenNew();
        CheckListPart(Pg, 'P', HeldOpenNew());
        Pg.Close();
    end;

    // A ListPart, a wide cuegroup, the new row of OpenNew.
    [Test]
    procedure ListPart_Wide_OpenNew()
    var
        Pg: TestPage "TP Cue In ListPart";
    begin
        Initialize();
        Pg.OpenNew();
        CheckListPart(Pg, 'W', HeldOpenNew());
        Pg.Close();
    end;

    // A ListPart, a plain cuegroup, an empty table opened with OpenEdit.
    [Test]
    procedure ListPart_Plain_NoRowOpenEdit()
    var
        Pg: TestPage "TP Cue In ListPart";
    begin
        Initialize();
        Pg.OpenEdit();
        CheckListPart(Pg, 'P', HeldNoRow());
        Pg.Close();
    end;

    // A ListPart, a wide cuegroup, an empty table opened with OpenEdit.
    [Test]
    procedure ListPart_Wide_NoRowOpenEdit()
    var
        Pg: TestPage "TP Cue In ListPart";
    begin
        Initialize();
        Pg.OpenEdit();
        CheckListPart(Pg, 'W', HeldNoRow());
        Pg.Close();
    end;

    // A ListPart, a plain cuegroup, OpenEdit and a filter that took the row.
    [Test]
    procedure ListPart_Plain_FilterWithoutMatchOpenEdit()
    var
        Pg: TestPage "TP Cue In ListPart";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenEdit();
        Pg.Filter.SetFilter("No.", 'X');
        CheckListPart(Pg, 'P', HeldFilterWithoutMatch());
        Pg.Close();
    end;

    // A ListPart, a wide cuegroup, OpenEdit and a filter that took the row.
    [Test]
    procedure ListPart_Wide_FilterWithoutMatchOpenEdit()
    var
        Pg: TestPage "TP Cue In ListPart";
    begin
        Initialize();
        Store(1, 'R1');
        Pg.OpenEdit();
        Pg.Filter.SetFilter("No.", 'X');
        CheckListPart(Pg, 'W', HeldFilterWithoutMatch());
        Pg.Close();
    end;

    // A ListPart, controls by name instead of by id, a stored row whose Integer and ordinals are 1000.
    [Test]
    procedure ListPart_ByName()
    var
        Pg: TestPage "TP Cue In ListPart";
        All, Shown: Text;
        Call: Integer;
    begin
        Initialize();
        Store(1000, 'R1');
        Pg.OpenView();
        for Call := 1 to 16 do begin
            Shown := 'equal';
            ClearLastError();
            if not TryListPartByName(Pg, Call, Shown) then
                Shown := GetLastErrorText();
            All += Shown + ' | ';
        end;
        Pg.Close();
        Assert.AreEqual(
            '0 | ' +
            '0 | ' +
            'AssertEquals for Field: PFieldText Expected = ''Alpha'', Actual = ''0'' | ' +
            '999+ | ' +
            '1000 | ' +
            'equal | ' +
            'AssertEquals for Field: PFieldInt Expected = ''1000'', Actual = ''999+'' | ' +
            'Invalid Conversion. Source: Int32, Destination: NavBoolean. | ' +
            ' | ' +
            'equal | ' +
            'equal | ' +
            '1.50 | ' +
            '0 | ' +
            '999+ | ' +
            'AssertEquals for Field: WFieldInt Expected = ''1000'', Actual = ''999+'' | ' +
            '0 | ',
            All, 'Reads by name');
    end;

    [TryFunction]
    local procedure TryListPartByName(var Pg: TestPage "TP Cue In ListPart"; Call: Integer; var Shown: Text)
    begin
        case Call of
            1:
                Shown := Pg.PFieldText.Value();
            2:
                Shown := Format(Pg.PFieldText.AsInteger(), 0, 9);
            3:
                Pg.PFieldText.AssertEquals('Alpha');
            4:
                Shown := Pg.PFieldInt.Value();
            5:
                Shown := Format(Pg.PFieldInt.AsInteger(), 0, 9);
            6:
                Pg.PFieldInt.AssertEquals('999+');
            7:
                Pg.PFieldInt.AssertEquals(1000);
            8:
                Shown := Format(Pg.PFieldBool.AsBoolean(), 0, 9);
            9:
                Shown := Format(Pg.PFieldDate.AsDate(), 0, 9);
            10:
                Pg.PFieldEnum.AssertEquals('999+');
            11:
                Pg.PVariableText.AssertEquals('0');
            12:
                Shown := Pg.PHideValueDec.Value();
            13:
                Shown := Pg.WFieldText.Value();
            14:
                Shown := Pg.WFieldInt.Value();
            15:
                Pg.WFieldInt.AssertEquals('1000');
            16:
                Shown := Format(Pg.WVariableText.AsInteger(), 0, 9);
        end;
    end;

    local procedure HeldStoredRowWithExtension(): Text
    begin
        exit('0|0|1|1|1|1.50|0|0|0|0|0|0|0|0|0|1|1|1|1.50|0|0|0|0|0|0|0|0|0|999+|1|1|1.50|0|0|0|0|0|0|0|0|0|1|1|1|1.50|0|0|0|0|0|0|0|0|0|1|1|1|1.50|0|0|0|0|0|0|0|0|0|1|1|1|1.50|0|0|0|0|0|0|0|1|1|1|1|1.50|1.500|0|0|0|1|1|1|1.50|0|0|0|0|0|0|0|0|0|1|1|1|1.50|0|0|0|0|0|0|0');
    end;

    local procedure HeldLongNumberWithExtension(): Text
    begin
        exit('0|0|999+|999+|999+|1.50|0|0|0|0|0|0|0|0|0|999+|999+|999+|1.50|0|0|0|0|0|0|0|0|0|999+|1|1|1.50|0|0|0|0|0|0|0|0|0|999+|999+|999+|1.50|0|0|0|0|0|0|0|0|0|999+|999+|999+|1.50|0|0|0|0|0|0|0|0|0|999+|999+|999+|1.50|0|0|0|0|0|0|0|999+|999+|999+|999+|1.50|1.500|0|0|0|999+|999+|999+|1.50|0|0|0|0|0|0|0|0|0|999+|999+|999+|1.50|0|0|0|0|0|0|0');
    end;

    local procedure HeldNoRowWithExtension(): Text
    begin
        exit('0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0');
    end;

    local procedure HeldFilterWithoutMatchWithExtension(): Text
    begin
        exit('0|0|||||0|0|0|0|0|0|0|0|0|||||0|0|0|0|0|0|0|0|0|||||0|0|0|0|0|0|0|0|0|||||0|0|0|0|0|0|0|0|0|||||0|0|0|0|0|0|0|0|0|||||0|0|0|0|0|0|0|||||||0|0|0|||||0|0|0|0|0|0|0|0|0|||||0|0|0|0|0|0|0');
    end;

    local procedure HeldOpenNewWithExtension(): Text
    begin
        exit('0|0|0|0|0|0.00|0|0|0|0|0|0|0|0|0|0|0|0|0.00|0|0|0|0|0|0|0|0|0|999+|1|1|1.50|0|0|0|0|0|0|0|0|0|0|0|0|0.00|0|0|0|0|0|0|0|0|0|0|0|0|0.00|0|0|0|0|0|0|0|0|0|0|0|0|0.00|0|0|0|0|0|0|0|0|0|0|0|0.00|0.000|0|0|0|0|0|0|0.00|0|0|0|0|0|0|0|0|0|0|0|0|0.00|0|0|0|0|0|0|0');
    end;

    local procedure HeldStoredRow(): Text
    begin
        exit('0|0|1|1|1|1.50|0|0|0|0|0|0|0|0|0|1|1|1|1.50|0|0|0|0|0|0|0|0|0|999+|1|1|1.50|0|0|0|0|0|0|0|0|0|1|1|1|1.50|0|0|0|0|0|0|0|0|0|1|1|1|1.50|0|0|0|0|0|0|0|0|0|1|1|1|1.50|0|0|0|0|0|0|0|1|1|1|1|1.50|1.500|0');
    end;

    local procedure HeldLongNumber(): Text
    begin
        exit('0|0|999+|999+|999+|1.50|0|0|0|0|0|0|0|0|0|999+|999+|999+|1.50|0|0|0|0|0|0|0|0|0|999+|1|1|1.50|0|0|0|0|0|0|0|0|0|999+|999+|999+|1.50|0|0|0|0|0|0|0|0|0|999+|999+|999+|1.50|0|0|0|0|0|0|0|0|0|999+|999+|999+|1.50|0|0|0|0|0|0|0|999+|999+|999+|999+|1.50|1.500|0');
    end;

    local procedure HeldNoRow(): Text
    begin
        exit('0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0|0');
    end;

    local procedure HeldFilterWithoutMatch(): Text
    begin
        exit('0|0|||||0|0|0|0|0|0|0|0|0|||||0|0|0|0|0|0|0|0|0|||||0|0|0|0|0|0|0|0|0|||||0|0|0|0|0|0|0|0|0|||||0|0|0|0|0|0|0|0|0|||||0|0|0|0|0|0|0|||||||0');
    end;

    local procedure HeldOpenNew(): Text
    begin
        exit('0|0|0|0|0|0.00|0|0|0|0|0|0|0|0|0|0|0|0|0.00|0|0|0|0|0|0|0|0|0|999+|1|1|1.50|0|0|0|0|0|0|0|0|0|0|0|0|0.00|0|0|0|0|0|0|0|0|0|0|0|0|0.00|0|0|0|0|0|0|0|0|0|0|0|0|0.00|0|0|0|0|0|0|0|0|0|0|0|0.00|0.000|0');
    end;

    local procedure CheckCard(var Pg: TestPage "TP Cue In Card"; Prefix: Text; Held: Text)
    var
        Ids, Names, Values: List of [Text];
        Differences, Shown, Wanted: Text;
        Call, Id, Place: Integer;
    begin
        Names := CuePlaceValues.Names(true);
        Values := Held.Split('|');
        if Prefix = 'P' then
            Ids := '83765706,1934862290,860758368,1824285000,487854120,1229640017,1348981493,688556825,1154959551,1203661594,434004866,2095066324,1090214280,30488998,1867814674,1068422500,879632404,1185851220,516658323,1397416857,1366525541,631315427,1528414266,2005806562,843509000,697660764,547256641,1101498777,335816063,415076137,300273713,860343778,2111462306,2037518464,785663312,966398609,2092547957,1484936099,1789462777,2085902234,82889474,1119754256,59771096,607927432,461667873,1641401157,1081211351,551781711,628587030,2140022574,517823292,674299624,1679983324,439601068,33937686,2028388254,1885423058,462942181,164755167,505733949,822189643,884091876,2916472,641302590,1627512882,178825521,777331815,316116767,307555191,448416703,2067376544,837535500,1666499166,20400910,1036974865,426871925,413896429,1138257545,190012791,819129498,1758214975,1622605727,89842120,45125136,61557318,1428534153,1703639825,1388815449,1979732305,752216903,393754616,543655092,1899521750,1627613706,1833945113,841825635,450467797,533180353,1332960957,1037196517,714078771,123854693,1411823539,331469940,1746058016,200288286,74173186,2023940429,2042196375,1899124705,804497557'.Split(',')
        else
            Ids := '75351873,629594009,1435286657,2108788439,772178481,1663520798,1639557538,1565613696,1738201264,494493841,1215614325,1013031331,734401799,1233055419,793074461,1743449445,511477453,2009502795,1953358010,1803037990,2054896700,851779924,1127374037,691589233,1779267161,1024239011,1036355442,624120154,1609298456,650590784,212786944,1859763353,554335635,1528678671,1996272855,1535344146,1918986326,723471148,723795856,47435593,1911476769,1172430263,947613473,121774649,1307933546,1630502282,447693064,713434776,1725033207,681767187,970060373,171966049,134017099,360617315,1627611717,354063021,1373009851,181108348,321509624,1438792090,1794156054,1629547563,853171471,1426722921,1110227347,227627368,1176621712,1638874894,1596109242,883445014,2054954943,380240155,1942426439,1387304785,479599464,1226845500,1224731398,149557290,1903504274,797609777,1073722304,843521114,2065212447,2093781863,2139892913,26938968,864697664,718630306,1828903030,1240079002,1948631313,1722540427,1960236023,2038745151,1440247128,118680236,122669706,1019512314,953952228,1030797564,1882612990,505876106,1394679798,1041047475,1008564487,904844917,470610045,1695070540,112985296,911813254,1970166474'.Split(',');
        for Place := 1 to Names.Count() do begin
            Evaluate(Id, Ids.Get(Place));
            for Call := 1 to 8 do begin
                Shown := 'equal';
                ClearLastError();
                if not TryCard(Pg, Id, Call, Shown) then
                    Shown := GetLastErrorText().Replace(', Destination', '; Destination');
                Wanted := CuePlaceValues.Answer(Values.Get(Place), Call, Prefix + Names.Get(Place));
                if Shown <> Wanted then
                    Differences += StrSubstNo('%1 %2: %3 | ', Prefix + Names.Get(Place), Call, Shown);
            end;
        end;
        Assert.AreEqual('', Differences, 'Answers other than the expected ones');
    end;

    [TryFunction]
    local procedure TryCard(var Pg: TestPage "TP Cue In Card"; Id: Integer; Call: Integer; var Shown: Text)
    begin
        case Call of
            1:
                Shown := Pg.GetField(Id).Value();
            2:
                Shown := Format(Pg.GetField(Id).AsInteger(), 0, 9);
            3:
                Shown := Format(Pg.GetField(Id).AsDecimal(), 0, 9);
            4:
                Shown := Format(Pg.GetField(Id).AsBoolean(), 0, 9);
            5:
                Shown := Format(Pg.GetField(Id).AsDate(), 0, 9);
            6:
                Shown := Format(Pg.GetField(Id).AsTime(), 0, 9);
            7:
                Pg.GetField(Id).AssertEquals('0');
            8:
                Pg.GetField(Id).AssertEquals('');
        end;
    end;

    local procedure CheckList(var Pg: TestPage "TP Cue In List"; Prefix: Text; Held: Text)
    var
        Ids, Names, Values: List of [Text];
        Differences, Shown, Wanted: Text;
        Call, Id, Place: Integer;
    begin
        Names := CuePlaceValues.Names(true);
        Values := Held.Split('|');
        if Prefix = 'P' then
            Ids := '813977071,1040941689,436483009,445044585,156368031,1474990976,1723068628,151774338,773000686,744926193,364970901,2106682893,1890857321,2059223227,857330317,1731494923,898380419,1065057205,1056123052,2085618536,1049987466,45455034,1736755365,1642742625,1197063335,1148389181,2052378688,2004336552,927853062,2034231886,684301970,340699849,826083171,952947729,477209351,1646967728,1483031468,2094517662,588419150,374885337,1418309249,1312414711,1549959649,1566825129,1032559800,664191364,1512739066,1060844602,958576087,816944563,1396190267,103407697,2133936939,770431885,1128894805,1590627363,68024613,921831594,1986766422,1620437140,1760087996,1429405285,1795275487,361068919,1168623469,1558073462,1735337618,1944187168,603346168,1937892376,1197991151,520239307,1695612967,1314248321,1180508198,1704959806,1958799596,1378993592,1901367968,105160161,373326430,646165368,1240810351,879189719,1357067521,782905130,177074382,1498308160,249125800,1186993544,387095887,1392172693,645365625,461776353,1202047098,56490082,1395926900,526521624,304811450,760800626,1855943876,50534324,663493452,1345756403,290402809,1031225093,940113277,1121384090,2109112382,1602113624,1485182140'.Split(',')
        else
            Ids := '1264315384,1267826672,485303726,802956262,933073270,117476447,1872182907,1892798183,233733617,1012343288,42627548,267211354,2087035786,179312948,1391791212,564864686,241462086,443662362,83719453,602737033,1462647867,1231693203,127961796,2033813344,1378575722,2006735610,1584521247,602475177,1839128399,234519673,1869367697,524179824,1088432772,1736817618,598860290,228593153,770808901,1713342019,1680332409,209824104,1194424976,373512434,686470726,901248278,42567615,398043419,1924623175,625082543,461796200,478358212,1206928134,2133022678,486445090,276009530,1179884852,1120631876,1651374388,624552389,852352639,1181958317,1148594155,1218070162,251149930,2054524032,511415108,490235167,64006969,1779972641,1764102455,637011601,1318834814,1816301122,1742357280,1393515280,112669903,58930475,994870205,389715815,1294793959,1220859048,857413455,1404631023,2040852710,487421314,2069137512,1105729671,473404465,1213007065,1803923921,1395798839,1209278938,332557926,1056622360,1139417432,1675285703,855423741,1891935451,1069853201,644833859,1705434101,1754504189,362556853,1860014093,1111199358,899471710,644807020,2035794188,768474301,255729465,1942136033,971773621'.Split(',');
        for Place := 1 to Names.Count() do begin
            Evaluate(Id, Ids.Get(Place));
            for Call := 1 to 8 do begin
                Shown := 'equal';
                ClearLastError();
                if not TryList(Pg, Id, Call, Shown) then
                    Shown := GetLastErrorText().Replace(', Destination', '; Destination');
                Wanted := CuePlaceValues.Answer(Values.Get(Place), Call, Prefix + Names.Get(Place));
                if Shown <> Wanted then
                    Differences += StrSubstNo('%1 %2: %3 | ', Prefix + Names.Get(Place), Call, Shown);
            end;
        end;
        Assert.AreEqual('', Differences, 'Answers other than the expected ones');
    end;

    [TryFunction]
    local procedure TryList(var Pg: TestPage "TP Cue In List"; Id: Integer; Call: Integer; var Shown: Text)
    begin
        case Call of
            1:
                Shown := Pg.GetField(Id).Value();
            2:
                Shown := Format(Pg.GetField(Id).AsInteger(), 0, 9);
            3:
                Shown := Format(Pg.GetField(Id).AsDecimal(), 0, 9);
            4:
                Shown := Format(Pg.GetField(Id).AsBoolean(), 0, 9);
            5:
                Shown := Format(Pg.GetField(Id).AsDate(), 0, 9);
            6:
                Shown := Format(Pg.GetField(Id).AsTime(), 0, 9);
            7:
                Pg.GetField(Id).AssertEquals('0');
            8:
                Pg.GetField(Id).AssertEquals('');
        end;
    end;

    local procedure CheckDocument(var Pg: TestPage "TP Cue In Document"; Prefix: Text; Held: Text)
    var
        Ids, Names, Values: List of [Text];
        Differences, Shown, Wanted: Text;
        Call, Id, Place: Integer;
    begin
        Names := CuePlaceValues.Names(false);
        Values := Held.Split('|');
        if Prefix = 'P' then
            Ids := '553344448,601386584,624236538,482142286,1921421166,1892789449,863160989,736296431,2029298951,958755408,603805100,511205474,963670450,1447281692,1330709868,1349671510,992421922,1858338542,1036345381,726353633,314609021,2137923467,1075216804,505237944,450177662,1054109682,1807296825,1444246559,127558295,1560151231,134413641,193873320,809796828,1349816742,124011814,473835401,257845229,1424788837,1288264113,469308512,1730632504,1113224410,749176210,543546290,1913189975,1666822723,1758949391,1776680473,806228176,1180915700,469870782,1452658322,964615178,1578928478,618977460,942380060,509171204,1342129027,633924457,1505208395,29360973,1558814422,1905146670,1982111144,1816870772,676667641,2039165519,775960743,185043887,1116771145,779688870,1449839386,725774952,849550376,107111609,424172419,620634533,919114607,1098112479,1575449712,2015270279,347220279,98047362,99213254,23366896'.Split(',')
        else
            Ids := '1035976105,527174449,1312002183,679508623,382671769,2029480984,1720120468,1260556874,8112662,699056441,1545747459,1626933173,2126060575,295117539,1291635899,490604077,1370114245,216254957,130882284,920830784,14524286,1278856034,395861933,770495881,767764095,1266849781,681100184,591463296,1774805346,1515058614,1658396454,1290160943,1116265909,279832265,1200047105,2094408344,238285676,1578830666,2075687354,1922356207,67437447,2067543615,2058982039,952011105,315949696,614689492,956604798,1731025938,363452943,1444561515,1079905267,613169303,2000249469,55550133,773253699,1422870411,698821965,1416558530,1492742882,1005076948,268584780,1623740291,1079024889,780943905,1555984267,422778546,2141355622,1429098536,1206407168,299963968,1345523673,59241261,2111135025,1482033175,880190546,780014186,847597076,209556176,723324232,1695834233,604755610,1087372432,426439945,1184799761,398155143'.Split(',');
        for Place := 1 to Names.Count() do begin
            Evaluate(Id, Ids.Get(Place));
            for Call := 1 to 8 do begin
                Shown := 'equal';
                ClearLastError();
                if not TryDocument(Pg, Id, Call, Shown) then
                    Shown := GetLastErrorText().Replace(', Destination', '; Destination');
                Wanted := CuePlaceValues.Answer(Values.Get(Place), Call, Prefix + Names.Get(Place));
                if Shown <> Wanted then
                    Differences += StrSubstNo('%1 %2: %3 | ', Prefix + Names.Get(Place), Call, Shown);
            end;
        end;
        Assert.AreEqual('', Differences, 'Answers other than the expected ones');
    end;

    [TryFunction]
    local procedure TryDocument(var Pg: TestPage "TP Cue In Document"; Id: Integer; Call: Integer; var Shown: Text)
    begin
        case Call of
            1:
                Shown := Pg.GetField(Id).Value();
            2:
                Shown := Format(Pg.GetField(Id).AsInteger(), 0, 9);
            3:
                Shown := Format(Pg.GetField(Id).AsDecimal(), 0, 9);
            4:
                Shown := Format(Pg.GetField(Id).AsBoolean(), 0, 9);
            5:
                Shown := Format(Pg.GetField(Id).AsDate(), 0, 9);
            6:
                Shown := Format(Pg.GetField(Id).AsTime(), 0, 9);
            7:
                Pg.GetField(Id).AssertEquals('0');
            8:
                Pg.GetField(Id).AssertEquals('');
        end;
    end;

    local procedure CheckWorksheet(var Pg: TestPage "TP Cue In Worksheet"; Prefix: Text; Held: Text)
    var
        Ids, Names, Values: List of [Text];
        Differences, Shown, Wanted: Text;
        Call, Id, Place: Integer;
    begin
        Names := CuePlaceValues.Names(false);
        Values := Held.Split('|');
        if Prefix = 'P' then
            Ids := '698892153,2016941007,1665504039,1074587183,1094546633,1669232166,1472063898,747999464,1739093672,129336121,113241347,598410021,1808657903,169986627,2114685963,1638546435,1264473525,1385166861,2013116030,1374318942,1119654252,1133877516,1243321533,413579065,1467288801,1873690293,2116079162,855397026,1035048272,1352700808,577750504,992380735,1983759195,1801618377,902266897,598410102,25930738,548000220,2086771528,1621810849,1434492409,640568095,632006519,32719919,145162174,1850511358,440564000,480911280,1553260559,878573205,1075599107,783956825,1419597699,394960037,751512691,127997477,1511917683,1069657780,1687540576,1701120222,78315970,1512525555,1142366423,398292769,24733013,39657312,2134683592,1995360218,1631312018,113895090,1031054167,2096473923,1329298191,894544665,376576976,1214835956,40219582,1960173166,1611410422,1890854359,615675752,48051170,1452978951,740200801,1481263753'.Split(',')
        else
            Ids := '587005938,174770650,958633624,74048,236562560,1784539111,104986131,1978028175,1648029609,1085994642,1128304426,1172820652,1374460688,1270470638,1040048246,462432868,185425932,2083726396,934068437,133473361,1137595267,2035646523,622490498,570629798,908361392,794642700,689610887,889523249,1279937753,1870854609,1811917623,1276209626,83560858,640503576,1206348120,1259166919,486617853,1986913061,1136783889,2124768894,1941553590,392150120,1498528944,1117930256,15283433,1471155773,1523370753,729329255,670815134,1574824442,569418268,124142304,791426348,1163382540,1981353294,1699527398,527076934,1541784765,1573476329,1820003429,1605208781,100446876,724023040,503337782,548670298,512828695,237723023,1848533945,1855516495,1189145945,853473112,1809949356,246671222,1126318506,849748359,1519952445,1160806027,1034475553,158489777,408323454,1710128425,2062829447,1473438352,916093848,1398757886'.Split(',');
        for Place := 1 to Names.Count() do begin
            Evaluate(Id, Ids.Get(Place));
            for Call := 1 to 8 do begin
                Shown := 'equal';
                ClearLastError();
                if not TryWorksheet(Pg, Id, Call, Shown) then
                    Shown := GetLastErrorText().Replace(', Destination', '; Destination');
                Wanted := CuePlaceValues.Answer(Values.Get(Place), Call, Prefix + Names.Get(Place));
                if Shown <> Wanted then
                    Differences += StrSubstNo('%1 %2: %3 | ', Prefix + Names.Get(Place), Call, Shown);
            end;
        end;
        Assert.AreEqual('', Differences, 'Answers other than the expected ones');
    end;

    [TryFunction]
    local procedure TryWorksheet(var Pg: TestPage "TP Cue In Worksheet"; Id: Integer; Call: Integer; var Shown: Text)
    begin
        case Call of
            1:
                Shown := Pg.GetField(Id).Value();
            2:
                Shown := Format(Pg.GetField(Id).AsInteger(), 0, 9);
            3:
                Shown := Format(Pg.GetField(Id).AsDecimal(), 0, 9);
            4:
                Shown := Format(Pg.GetField(Id).AsBoolean(), 0, 9);
            5:
                Shown := Format(Pg.GetField(Id).AsDate(), 0, 9);
            6:
                Shown := Format(Pg.GetField(Id).AsTime(), 0, 9);
            7:
                Pg.GetField(Id).AssertEquals('0');
            8:
                Pg.GetField(Id).AssertEquals('');
        end;
    end;

    local procedure CheckListPlus(var Pg: TestPage "TP Cue In ListPlus"; Prefix: Text; Held: Text)
    var
        Ids, Names, Values: List of [Text];
        Differences, Shown, Wanted: Text;
        Call, Id, Place: Integer;
    begin
        Names := CuePlaceValues.Names(false);
        Values := Held.Split('|');
        if Prefix = 'P' then
            Ids := '1716652178,1947074570,765724956,1042731892,775881916,294089387,1174371119,170249213,807488699,685353982,240815910,399483088,433515124,322562910,1302966890,2029532344,1665484144,67483440,1115670775,1779271965,227059935,1143955577,1131390850,1465148698,1619865084,1255096512,1520392709,1449198627,466217765,807330931,1209544203,1022800902,439235098,740128132,2124378988,372568427,722153167,1015757671,1951919901,1472575518,1911202298,907939444,1434153988,1500072820,311030277,741263425,288326125,1618979371,740950446,1072311978,605250496,824937220,471736,37593680,1901994514,842011354,411560246,2066722207,566762555,1880656089,2141402673,251500360,809945244,1038208998,137790026,2027629973,1842606461,1509076773,235528077,1461064293,1041973916,1740826072,1422838854,1912690998,573676213,1778016273,7406473,1971092915,1716027117,390923006,1071368389,1741006715,1356305324,204200076,1790688222'.Split(',')
        else
            Ids := '2128115803,802739843,640082235,1913630931,1696633685,83499098,907977606,1345010212,1018078988,273890357,1363140975,1662216455,845619901,1494359935,1640101671,934463,7627113,1641136369,494471458,770599650,738232512,378214288,374464047,1046468427,1998994973,1423590457,1885775370,657768286,1419288244,1742690844,1430331396,2142439811,1555084649,1868598709,829671757,637654230,325403950,1391695960,1016559988,2131322125,938808475,151434221,989367685,1754596861,1560415346,1632869838,1376663556,1188688260,1911673075,98153559,1738826641,1598584453,1474237231,1864572729,1104740735,353848535,1246222753,1278752576,1804369044,975405378,768223058,657664591,521783211,2066959181,349633577,458303164,1661281228,48205814,2042656382,2147333198,223543611,1015348289,726368285,878034475,1446864636,206746776,538800866,1980968622,1110842678,621401941,1908122628,1231250754,797516549,278219843,1899094635'.Split(',');
        for Place := 1 to Names.Count() do begin
            Evaluate(Id, Ids.Get(Place));
            for Call := 1 to 8 do begin
                Shown := 'equal';
                ClearLastError();
                if not TryListPlus(Pg, Id, Call, Shown) then
                    Shown := GetLastErrorText().Replace(', Destination', '; Destination');
                Wanted := CuePlaceValues.Answer(Values.Get(Place), Call, Prefix + Names.Get(Place));
                if Shown <> Wanted then
                    Differences += StrSubstNo('%1 %2: %3 | ', Prefix + Names.Get(Place), Call, Shown);
            end;
        end;
        Assert.AreEqual('', Differences, 'Answers other than the expected ones');
    end;

    [TryFunction]
    local procedure TryListPlus(var Pg: TestPage "TP Cue In ListPlus"; Id: Integer; Call: Integer; var Shown: Text)
    begin
        case Call of
            1:
                Shown := Pg.GetField(Id).Value();
            2:
                Shown := Format(Pg.GetField(Id).AsInteger(), 0, 9);
            3:
                Shown := Format(Pg.GetField(Id).AsDecimal(), 0, 9);
            4:
                Shown := Format(Pg.GetField(Id).AsBoolean(), 0, 9);
            5:
                Shown := Format(Pg.GetField(Id).AsDate(), 0, 9);
            6:
                Shown := Format(Pg.GetField(Id).AsTime(), 0, 9);
            7:
                Pg.GetField(Id).AssertEquals('0');
            8:
                Pg.GetField(Id).AssertEquals('');
        end;
    end;

    local procedure CheckNavigatePage(var Pg: TestPage "TP Cue In NavigatePage"; Prefix: Text; Held: Text)
    var
        Ids, Names, Values: List of [Text];
        Differences, Shown, Wanted: Text;
        Call, Id, Place: Integer;
    begin
        Names := CuePlaceValues.Names(false);
        Values := Held.Split('|');
        if Prefix = 'P' then
            Ids := '1838645045,1612044829,140205765,1133342931,949295301,1668514300,2000795528,533870054,1013405290,343114581,903314831,545939223,1697333997,1814819903,1814491017,215099281,1263889319,615775153,1530047856,858134116,1304557134,2138845986,1705503,2080035557,1483043363,560407207,186121732,1005297692,1742291998,646197098,648565802,1181368467,941487911,879345045,610931037,1832066260,1146920304,143982758,2110487466,970330589,67764475,647629293,1485562757,393121325,287907500,743964416,946249410,1435881250,918979437,328748873,1290881599,1423874997,171460401,120050281,1918092497,439103897,1700690879,276964526,1336384818,1159062960,1971027136,1751938433,1808784965,1628501037,1813490537,203454958,26967434,1610164124,1887171060,1144225220,1138528555,1200489041,2090356349,36950469,1689506178,592823130,1975377072,1277954292,245661572,863540293,1402892378,710985260,717297141,1696772109,1818875227'.Split(',')
        else
            Ids := '676643876,1498739028,296482794,1697967774,471204142,132521701,2103095263,1850893251,491769163,1054248220,1166845576,1715324610,1957933362,598006032,156661592,209677450,1869139042,911915170,368108921,2102200755,11017151,339824119,1931467456,703599972,2097495890,1722346142,1714964763,867156691,1350722453,2142260253,763092459,2026094324,381199096,778162198,1167294886,2122590533,917903807,1582898503,64360739,1730732508,388851884,2054443542,246073186,1936172242,1811519259,215504351,556483133,1452271797,833342692,1069564040,692051774,392992974,600168186,2106782,1697950064,637966904,692923688,998286977,1167832091,1686445193,1088400815,2139069514,1470633166,1009487460,137680520,303874437,1629250397,2102374309,828825613,6974069,1636009850,1655753370,476390140,534431764,1589086699,1123571535,200760601,706890851,736131779,2066678604,66440309,1385748491,1379436610,1155331494,231462860'.Split(',');
        for Place := 1 to Names.Count() do begin
            Evaluate(Id, Ids.Get(Place));
            for Call := 1 to 8 do begin
                Shown := 'equal';
                ClearLastError();
                if not TryNavigatePage(Pg, Id, Call, Shown) then
                    Shown := GetLastErrorText().Replace(', Destination', '; Destination');
                Wanted := CuePlaceValues.Answer(Values.Get(Place), Call, Prefix + Names.Get(Place));
                if Shown <> Wanted then
                    Differences += StrSubstNo('%1 %2: %3 | ', Prefix + Names.Get(Place), Call, Shown);
            end;
        end;
        Assert.AreEqual('', Differences, 'Answers other than the expected ones');
    end;

    [TryFunction]
    local procedure TryNavigatePage(var Pg: TestPage "TP Cue In NavigatePage"; Id: Integer; Call: Integer; var Shown: Text)
    begin
        case Call of
            1:
                Shown := Pg.GetField(Id).Value();
            2:
                Shown := Format(Pg.GetField(Id).AsInteger(), 0, 9);
            3:
                Shown := Format(Pg.GetField(Id).AsDecimal(), 0, 9);
            4:
                Shown := Format(Pg.GetField(Id).AsBoolean(), 0, 9);
            5:
                Shown := Format(Pg.GetField(Id).AsDate(), 0, 9);
            6:
                Shown := Format(Pg.GetField(Id).AsTime(), 0, 9);
            7:
                Pg.GetField(Id).AssertEquals('0');
            8:
                Pg.GetField(Id).AssertEquals('');
        end;
    end;

    local procedure CheckStandardDialog(var Pg: TestPage "TP Cue In StandardDialog"; Prefix: Text; Held: Text)
    var
        Ids, Names, Values: List of [Text];
        Differences, Shown, Wanted: Text;
        Call, Id, Place: Integer;
    begin
        Names := CuePlaceValues.Names(false);
        Values := Held.Split('|');
        if Prefix = 'P' then
            Ids := '624023684,1592935924,2061419082,108545218,365323378,1920222085,754977663,1756696355,1273167125,1148445116,888783528,1621127714,170232978,448322224,735352840,929072106,1887779778,1422413758,1129080281,1300752109,922573985,1059218775,1039453024,538224004,2006210894,961374782,1615625861,1721103309,1460368949,2043060547,1909037963,1416895852,2087906392,1628528970,1057648390,1116637157,1848343969,618521831,787616381,179203652,1996179252,19014410,1975436158,1510127282,290763835,1652855105,88861469,810814251,809357820,652902504,1176307682,1913748398,1869926938,133085822,1285144976,225161816,823902728,627058593,1857376453,1297186647,717172431,844562326,827100754,301847996,508908904,1832311323,235395261,1577299707,1485695597,1400829205,979139866,1607294010,1870245276,619892404,569694837,940785967,894631865,50020867,291240605,1114140076,462870549,1100706731,310487522,1416252858,837486228'.Split(',')
        else
            Ids := '1617000811,1802024323,1502659035,1518759565,810727781,241257572,1903804712,2073175366,629459510,1224012725,1607476975,642930039,687861427,1758681759,428314665,866023217,1355296007,2043528209,2113995504,914272260,1562657106,2106291326,54432641,1066708539,1539181507,90516729,734975332,811820668,1154863998,1233625098,1613656694,1768796467,789587591,685868021,1198359037,1914047436,1771120464,692836358,1597051830,972336643,842221093,2070259213,1345197915,1959178739,1752114124,1240279520,2146586018,1394879422,1065264499,2081241257,48968287,1448462379,971522031,1722916023,175413169,2045906055,926182753,1574569522,894156306,716834448,513982816,1309709921,173691547,39592627,629942711,950863630,2132211562,442726524,22597164,1891633892,28909045,1731564751,56464483,1130487131,942097506,875897018,214346096,110516692,746825436,1395289627,1144607482,982255668,233613163,1284850669,125634299'.Split(',');
        for Place := 1 to Names.Count() do begin
            Evaluate(Id, Ids.Get(Place));
            for Call := 1 to 8 do begin
                Shown := 'equal';
                ClearLastError();
                if not TryStandardDialog(Pg, Id, Call, Shown) then
                    Shown := GetLastErrorText().Replace(', Destination', '; Destination');
                Wanted := CuePlaceValues.Answer(Values.Get(Place), Call, Prefix + Names.Get(Place));
                if Shown <> Wanted then
                    Differences += StrSubstNo('%1 %2: %3 | ', Prefix + Names.Get(Place), Call, Shown);
            end;
        end;
        Assert.AreEqual('', Differences, 'Answers other than the expected ones');
    end;

    [TryFunction]
    local procedure TryStandardDialog(var Pg: TestPage "TP Cue In StandardDialog"; Id: Integer; Call: Integer; var Shown: Text)
    begin
        case Call of
            1:
                Shown := Pg.GetField(Id).Value();
            2:
                Shown := Format(Pg.GetField(Id).AsInteger(), 0, 9);
            3:
                Shown := Format(Pg.GetField(Id).AsDecimal(), 0, 9);
            4:
                Shown := Format(Pg.GetField(Id).AsBoolean(), 0, 9);
            5:
                Shown := Format(Pg.GetField(Id).AsDate(), 0, 9);
            6:
                Shown := Format(Pg.GetField(Id).AsTime(), 0, 9);
            7:
                Pg.GetField(Id).AssertEquals('0');
            8:
                Pg.GetField(Id).AssertEquals('');
        end;
    end;

    local procedure CheckConfirmationDialog(var Pg: TestPage "TP Cue In ConfirmationDialog"; Prefix: Text; Held: Text)
    var
        Ids, Names, Values: List of [Text];
        Differences, Shown, Wanted: Text;
        Call, Id, Place: Integer;
    begin
        Names := CuePlaceValues.Names(false);
        Values := Held.Split('|');
        if Prefix = 'P' then
            Ids := '267914165,987637869,1623984181,1879445315,849935291,1210649546,2132571594,1056586380,2081366628,463710907,1864612033,1279028823,879805517,220516945,169106825,499894543,1978883143,1708170719,1600015730,1343864658,1950450128,446959904,1800994977,1002600869,1579444493,604496503,1984748026,411915598,1619688452,328366452,1016443124,1067924275,1624644039,607134779,80049475,1493646630,6772094,429397400,1207350012,1696336131,653931829,1907182275,1738168309,100440269,1744480190,894361186,406695252,1402513356,1025358595,353812103,182562209,1605054453,951434209,1156536663,1484907697,736411527,666587759,1495111024,670579068,22194222,1569791490,1530418687,2029041733,45669821,709401209,1755338868,1821963740,101829274,378836210,1904746946,1189348949,765274351,1188457773,1754967419,1144206132,1236375480,1246922606,260229950,706598682,38848091,292829612,983605618,584579541,112573043,1150198011'.Split(',')
        else
            Ids := '95702754,815486726,1082065548,870808316,68205452,1678974715,1985425599,1279952147,371025621,827327826,1133922218,963027776,1480025084,1052214226,1470343238,1190410680,510627616,970976352,1273985543,1354101747,1512819887,1137476041,2001433742,1731001334,34718260,1926590960,791642123,71918419,77610357,910724861,1274270203,1537943926,1749813386,2116142668,33527076,2029369477,2021734911,1703363735,666568307,515105042,745527434,1616837476,1339830540,425665220,2088473045,1919049041,1371796349,1104916165,1886901118,1429276762,1601030224,1949047308,630721432,641842048,739600738,1744704074,1708775206,1969601745,1065887157,330211017,2059715583,2044029592,1838394220,1629209418,1040482746,1403595653,1509073101,2060725963,1269188163,1697007755,643023468,1995030696,1840559178,283776006,904606949,1102001503,406491623,1561488765,970388675,1040337938,362252683,1620005387,1821118884,23434020,886408018'.Split(',');
        for Place := 1 to Names.Count() do begin
            Evaluate(Id, Ids.Get(Place));
            for Call := 1 to 8 do begin
                Shown := 'equal';
                ClearLastError();
                if not TryConfirmationDialog(Pg, Id, Call, Shown) then
                    Shown := GetLastErrorText().Replace(', Destination', '; Destination');
                Wanted := CuePlaceValues.Answer(Values.Get(Place), Call, Prefix + Names.Get(Place));
                if Shown <> Wanted then
                    Differences += StrSubstNo('%1 %2: %3 | ', Prefix + Names.Get(Place), Call, Shown);
            end;
        end;
        Assert.AreEqual('', Differences, 'Answers other than the expected ones');
    end;

    [TryFunction]
    local procedure TryConfirmationDialog(var Pg: TestPage "TP Cue In ConfirmationDialog"; Id: Integer; Call: Integer; var Shown: Text)
    begin
        case Call of
            1:
                Shown := Pg.GetField(Id).Value();
            2:
                Shown := Format(Pg.GetField(Id).AsInteger(), 0, 9);
            3:
                Shown := Format(Pg.GetField(Id).AsDecimal(), 0, 9);
            4:
                Shown := Format(Pg.GetField(Id).AsBoolean(), 0, 9);
            5:
                Shown := Format(Pg.GetField(Id).AsDate(), 0, 9);
            6:
                Shown := Format(Pg.GetField(Id).AsTime(), 0, 9);
            7:
                Pg.GetField(Id).AssertEquals('0');
            8:
                Pg.GetField(Id).AssertEquals('');
        end;
    end;

    local procedure CheckNoPageType(var Pg: TestPage "TP Cue In NoPageType"; Prefix: Text; Held: Text)
    var
        Ids, Names, Values: List of [Text];
        Differences, Shown, Wanted: Text;
        Call, Id, Place: Integer;
    begin
        Names := CuePlaceValues.Names(false);
        Values := Held.Split('|');
        if Prefix = 'P' then
            Ids := '1671842139,346466179,1156298811,1865119789,1240360021,599715674,1364251270,1801283876,501862412,730164021,1633079919,2118490119,329403325,555128705,409386969,1005871423,997309847,408352271,510465502,1474879006,1507246144,626722672,1675024593,204947531,50493667,418653497,530453238,1220970402,963014580,1286417180,985897212,1686166147,861143959,10139979,373398093,1241084458,1457361874,487042728,1472833652,348556301,1573392997,421373165,1259306629,757604611,1290476402,149895986,1135537916,1458627204,600528397,1073828521,773374831,1868523397,1204298287,2134511673,944747905,1695640105,976283809,966726080,2074307988,1245344322,1281265582,387725647,934655659,1797020237,1895845079,188364220,1931220172,2001282826,6832258,1877695154,2021935045,1285287233,456429341,1171454165,1176925692,619619224,808739810,68520018,654569014,351462997,337356028,1687524418,341242885,306164925,1442820971'.Split(',')
        else
            Ids := '2122041454,1891619062,249508380,526515316,1232155580,222127189,718097455,286024451,1323705275,229080318,29123034,56790576,82701452,1922915746,746521750,1260497992,1624546192,1982005200,110733815,466206691,2018418721,139018617,918097790,1988297702,625613572,250159552,895835899,429540061,9944101,1263604595,1206684405,566527238,1439503590,1676100476,1668105324,1506170261,1790048305,1400470937,1495646237,1039625954,128436474,638000500,1704092932,1012128652,41091333,1041502399,2071091949,1349040427,1771251026,99670102,1906950976,1094876164,269467208,307532624,147494126,1207477286,141621302,178756449,296823611,1610717145,104075983,521439304,1222817692,1308147942,1911698614,1997398379,2112545405,736401883,2009950579,1191125349,1007514724,2010765016,1692777798,136797642,843615157,1365143825,262532471,78395725,2122666515,660861950,978120251,1284733051,1812578988,788584844,1334414558'.Split(',');
        for Place := 1 to Names.Count() do begin
            Evaluate(Id, Ids.Get(Place));
            for Call := 1 to 8 do begin
                Shown := 'equal';
                ClearLastError();
                if not TryNoPageType(Pg, Id, Call, Shown) then
                    Shown := GetLastErrorText().Replace(', Destination', '; Destination');
                Wanted := CuePlaceValues.Answer(Values.Get(Place), Call, Prefix + Names.Get(Place));
                if Shown <> Wanted then
                    Differences += StrSubstNo('%1 %2: %3 | ', Prefix + Names.Get(Place), Call, Shown);
            end;
        end;
        Assert.AreEqual('', Differences, 'Answers other than the expected ones');
    end;

    [TryFunction]
    local procedure TryNoPageType(var Pg: TestPage "TP Cue In NoPageType"; Id: Integer; Call: Integer; var Shown: Text)
    begin
        case Call of
            1:
                Shown := Pg.GetField(Id).Value();
            2:
                Shown := Format(Pg.GetField(Id).AsInteger(), 0, 9);
            3:
                Shown := Format(Pg.GetField(Id).AsDecimal(), 0, 9);
            4:
                Shown := Format(Pg.GetField(Id).AsBoolean(), 0, 9);
            5:
                Shown := Format(Pg.GetField(Id).AsDate(), 0, 9);
            6:
                Shown := Format(Pg.GetField(Id).AsTime(), 0, 9);
            7:
                Pg.GetField(Id).AssertEquals('0');
            8:
                Pg.GetField(Id).AssertEquals('');
        end;
    end;

    local procedure CheckCardPart(var Pg: TestPage "TP Cue In CardPart"; Prefix: Text; Held: Text)
    var
        Ids, Names, Values: List of [Text];
        Differences, Shown, Wanted: Text;
        Call, Id, Place: Integer;
    begin
        Names := CuePlaceValues.Names(false);
        Values := Held.Split('|');
        if Prefix = 'P' then
            Ids := '919299156,285940156,833514106,326613714,1956879330,499240821,1993669361,1570485939,1064859291,1092073748,890856536,1512021106,429878178,1229332608,865693672,379863738,15815538,454340910,1648416649,929503453,60308271,1784926151,892412944,397136364,1228770338,719297650,2038860213,1812259997,1599010885,325462189,749080133,209709180,1800580360,734085222,1822756886,543329749,2090967823,746154391,1138828179,460011892,526636764,50064998,226941938,1094893374,1341243221,2060601327,1811182547,1906861691,151120844,531130184,1752717714,412124222,1064028598,787067986,45676320,917850312,659940184,323205329,1798191499,459237479,248524863,55867290,6506242,1052106668,183779592,1854972821,1720270771,122809109,914346909,374082149,1583142678,545512938,530472276,712425596,1123347749,464039455,1428879817,621369555,1317380307,227426724,1906393605,437870139,1265737422,198582602,462204356'.Split(',')
        else
            Ids := '1648929435,801121363,1045727509,1837265309,829127787,1721099380,315163768,844197526,1472289830,2106341435,981543743,1648933831,369355683,91215439,1047372775,1058145377,1066706953,178375743,853328608,1107576460,1936540126,1394663054,766933905,527998197,683937389,1782447607,95283444,802560468,261500050,584902650,1801947354,41262045,1456301879,1588254075,446905171,786262916,933154720,1462605226,2049193018,1978067757,171654453,1868542173,476594837,1880009059,233904636,777012336,67877874,569628430,629378307,949670265,643264817,414907077,130999585,56318855,1387246177,1395807753,1458091345,1882652098,953644674,1931375264,1786241744,1250895473,351030549,415212157,1483196199,1258210782,1468646342,650622772,1649893956,898937036,95290309,1697958785,1368353107,619332075,526585710,260723818,309868160,1040677188,1022169900,1860813045,501459434,972280668,1619079067,1208123011,1053460597'.Split(',');
        for Place := 1 to Names.Count() do begin
            Evaluate(Id, Ids.Get(Place));
            for Call := 1 to 8 do begin
                Shown := 'equal';
                ClearLastError();
                if not TryCardPart(Pg, Id, Call, Shown) then
                    Shown := GetLastErrorText().Replace(', Destination', '; Destination');
                Wanted := CuePlaceValues.Answer(Values.Get(Place), Call, Prefix + Names.Get(Place));
                if Shown <> Wanted then
                    Differences += StrSubstNo('%1 %2: %3 | ', Prefix + Names.Get(Place), Call, Shown);
            end;
        end;
        Assert.AreEqual('', Differences, 'Answers other than the expected ones');
    end;

    [TryFunction]
    local procedure TryCardPart(var Pg: TestPage "TP Cue In CardPart"; Id: Integer; Call: Integer; var Shown: Text)
    begin
        case Call of
            1:
                Shown := Pg.GetField(Id).Value();
            2:
                Shown := Format(Pg.GetField(Id).AsInteger(), 0, 9);
            3:
                Shown := Format(Pg.GetField(Id).AsDecimal(), 0, 9);
            4:
                Shown := Format(Pg.GetField(Id).AsBoolean(), 0, 9);
            5:
                Shown := Format(Pg.GetField(Id).AsDate(), 0, 9);
            6:
                Shown := Format(Pg.GetField(Id).AsTime(), 0, 9);
            7:
                Pg.GetField(Id).AssertEquals('0');
            8:
                Pg.GetField(Id).AssertEquals('');
        end;
    end;

    local procedure CheckListPart(var Pg: TestPage "TP Cue In ListPart"; Prefix: Text; Held: Text)
    var
        Ids, Names, Values: List of [Text];
        Differences, Shown, Wanted: Text;
        Call, Id, Place: Integer;
    begin
        Names := CuePlaceValues.Names(false);
        Values := Held.Split('|');
        if Prefix = 'P' then
            Ids := '1276952311,1001846639,1743834407,1152917551,1953269561,1556072056,1045825740,310040918,465296266,871541351,2034532381,1139013035,1695497793,1423474749,1127710309,1828249523,990316059,1502337331,1445640692,1655544224,290802078,1039997566,2114454221,247570455,1808610913,309673195,2099333432,1399451872,738047170,1851062870,982493830,1926471473,308277333,303913513,2016585311,1524656328,1732384628,902928042,997352474,1761821263,1576988697,442798177,451359753,1492230081,1468675808,1516785012,687821346,779315854,903671919,1469861643,1940424083,1897172489,1286781277,657918059,1763569251,1139450709,712306285,1929669918,2088756222,1718545140,1217323628,1957758813,1575042023,2099801279,1748667477,1297054930,1225502534,315837112,1385201184,1215817056,399411975,1598942451,1267979183,262902473,1756593038,120263926,279558964,1493802768,1206108888,73011481,1665526022,842060688,1897517527,1258673649,1967379033'.Split(',')
        else
            Ids := '235321248,1923043064,2066344294,1122244178,1051889650,797791383,1859233283,1986097841,661281881,572240912,1848883892,277460222,1726910382,1679320836,537638772,1974433738,21559874,689973774,2007207429,300319489,1482973789,1186181781,93147964,1578344744,1618542430,83247634,1638950055,595526143,451821705,980771231,714306775,731676616,1616940540,501096326,703391814,1322555817,1137694259,617645125,1867644113,50550272,2145576552,1924281658,1560233458,825541970,1102132727,2085580963,1340191151,965623225,387469936,1768056724,51112542,2031251726,121649686,1629773954,691905172,973731068,577093660,1415056739,1153094327,460520235,60711981,1691464714,292092466,895846280,1785519764,817644583,680824943,1518522055,927605199,241569431,2030386490,2065849338,810113976,1550534984,1428777319,588401251,696129339,1890960753,1973688065,738520912,75566439,1570387031,1125119390,82201126,1199799856'.Split(',');
        for Place := 1 to Names.Count() do begin
            Evaluate(Id, Ids.Get(Place));
            for Call := 1 to 8 do begin
                Shown := 'equal';
                ClearLastError();
                if not TryListPart(Pg, Id, Call, Shown) then
                    Shown := GetLastErrorText().Replace(', Destination', '; Destination');
                Wanted := CuePlaceValues.Answer(Values.Get(Place), Call, Prefix + Names.Get(Place));
                if Shown <> Wanted then
                    Differences += StrSubstNo('%1 %2: %3 | ', Prefix + Names.Get(Place), Call, Shown);
            end;
        end;
        Assert.AreEqual('', Differences, 'Answers other than the expected ones');
    end;

    [TryFunction]
    local procedure TryListPart(var Pg: TestPage "TP Cue In ListPart"; Id: Integer; Call: Integer; var Shown: Text)
    begin
        case Call of
            1:
                Shown := Pg.GetField(Id).Value();
            2:
                Shown := Format(Pg.GetField(Id).AsInteger(), 0, 9);
            3:
                Shown := Format(Pg.GetField(Id).AsDecimal(), 0, 9);
            4:
                Shown := Format(Pg.GetField(Id).AsBoolean(), 0, 9);
            5:
                Shown := Format(Pg.GetField(Id).AsDate(), 0, 9);
            6:
                Shown := Format(Pg.GetField(Id).AsTime(), 0, 9);
            7:
                Pg.GetField(Id).AssertEquals('0');
            8:
                Pg.GetField(Id).AssertEquals('');
        end;
    end;
}
