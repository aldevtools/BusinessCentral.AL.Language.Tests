// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-evaluate-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own tables 92010-92050, enum 92010
// Probe: written against BC 27.5, 28.5 and 29.0 (standalone app observed locally on all three); every literal asserted below is what BC produced.
// Facts: Evaluate(RecordId, '<table>: <key>') with empty and quoted empty key values, by table number and by table name, on keys of one field of
//   every key field type (Code, Text, Integer, BigInteger, Decimal, Option, Enum, Boolean, Date, Time, DateTime, Guid), of two fields (each type
//   before and after a Code field), of three fields (CCI, ICC, CIC) and of four fields (CICI, ICIC, DOGC). Each key: every pattern of empty values,
//   a quoted empty value in each position, one value too many. Each row: the result, Format(R), Format(R, 0, 9), TableNo and the key values of
//   R.GetRecord(). Runner issue 10128, section 2.
// BC versions: 27, 28, 29

enum 92010 "ERK Kind"
{
    Extensible = true;
    value(0; Alpha) { }
    value(1; Beta) { }
}

table 92010 "ERK Code"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; F1; Code[20]) { }
    }
    keys { key(PK; F1) { Clustered = true; } }
}

table 92011 "ERK Text"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; F1; Text[30]) { }
    }
    keys { key(PK; F1) { Clustered = true; } }
}

table 92012 "ERK Integer"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; F1; Integer) { }
    }
    keys { key(PK; F1) { Clustered = true; } }
}

table 92013 "ERK BigInteger"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; F1; BigInteger) { }
    }
    keys { key(PK; F1) { Clustered = true; } }
}

table 92014 "ERK Decimal"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; F1; Decimal) { }
    }
    keys { key(PK; F1) { Clustered = true; } }
}

table 92015 "ERK Option"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; F1; Option) { OptionMembers = Alpha,Beta; }
    }
    keys { key(PK; F1) { Clustered = true; } }
}

table 92016 "ERK Enum"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; F1; Enum "ERK Kind") { }
    }
    keys { key(PK; F1) { Clustered = true; } }
}

table 92017 "ERK Boolean"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; F1; Boolean) { }
    }
    keys { key(PK; F1) { Clustered = true; } }
}

table 92018 "ERK Date"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; F1; Date) { }
    }
    keys { key(PK; F1) { Clustered = true; } }
}

table 92019 "ERK Time"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; F1; Time) { }
    }
    keys { key(PK; F1) { Clustered = true; } }
}

table 92020 "ERK DateTime"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; F1; DateTime) { }
    }
    keys { key(PK; F1) { Clustered = true; } }
}

table 92021 "ERK Guid"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; F1; Guid) { }
    }
    keys { key(PK; F1) { Clustered = true; } }
}

table 92022 "ERK Text Code"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; F1; Text[30]) { }
        field(2; F2; Code[20]) { }
    }
    keys { key(PK; F1, F2) { Clustered = true; } }
}

table 92023 "ERK Integer Code"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; F1; Integer) { }
        field(2; F2; Code[20]) { }
    }
    keys { key(PK; F1, F2) { Clustered = true; } }
}

table 92024 "ERK BigInteger Code"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; F1; BigInteger) { }
        field(2; F2; Code[20]) { }
    }
    keys { key(PK; F1, F2) { Clustered = true; } }
}

table 92025 "ERK Decimal Code"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; F1; Decimal) { }
        field(2; F2; Code[20]) { }
    }
    keys { key(PK; F1, F2) { Clustered = true; } }
}

table 92026 "ERK Option Code"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; F1; Option) { OptionMembers = Alpha,Beta; }
        field(2; F2; Code[20]) { }
    }
    keys { key(PK; F1, F2) { Clustered = true; } }
}

table 92027 "ERK Enum Code"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; F1; Enum "ERK Kind") { }
        field(2; F2; Code[20]) { }
    }
    keys { key(PK; F1, F2) { Clustered = true; } }
}

table 92028 "ERK Boolean Code"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; F1; Boolean) { }
        field(2; F2; Code[20]) { }
    }
    keys { key(PK; F1, F2) { Clustered = true; } }
}

table 92029 "ERK Date Code"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; F1; Date) { }
        field(2; F2; Code[20]) { }
    }
    keys { key(PK; F1, F2) { Clustered = true; } }
}

table 92030 "ERK Time Code"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; F1; Time) { }
        field(2; F2; Code[20]) { }
    }
    keys { key(PK; F1, F2) { Clustered = true; } }
}

table 92031 "ERK DateTime Code"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; F1; DateTime) { }
        field(2; F2; Code[20]) { }
    }
    keys { key(PK; F1, F2) { Clustered = true; } }
}

table 92032 "ERK Guid Code"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; F1; Guid) { }
        field(2; F2; Code[20]) { }
    }
    keys { key(PK; F1, F2) { Clustered = true; } }
}

table 92033 "ERK Code Text"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; F1; Code[20]) { }
        field(2; F2; Text[30]) { }
    }
    keys { key(PK; F1, F2) { Clustered = true; } }
}

table 92034 "ERK Code Integer"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; F1; Code[20]) { }
        field(2; F2; Integer) { }
    }
    keys { key(PK; F1, F2) { Clustered = true; } }
}

table 92035 "ERK Code BigInteger"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; F1; Code[20]) { }
        field(2; F2; BigInteger) { }
    }
    keys { key(PK; F1, F2) { Clustered = true; } }
}

table 92036 "ERK Code Decimal"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; F1; Code[20]) { }
        field(2; F2; Decimal) { }
    }
    keys { key(PK; F1, F2) { Clustered = true; } }
}

table 92037 "ERK Code Option"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; F1; Code[20]) { }
        field(2; F2; Option) { OptionMembers = Alpha,Beta; }
    }
    keys { key(PK; F1, F2) { Clustered = true; } }
}

table 92038 "ERK Code Enum"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; F1; Code[20]) { }
        field(2; F2; Enum "ERK Kind") { }
    }
    keys { key(PK; F1, F2) { Clustered = true; } }
}

table 92039 "ERK Code Boolean"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; F1; Code[20]) { }
        field(2; F2; Boolean) { }
    }
    keys { key(PK; F1, F2) { Clustered = true; } }
}

table 92040 "ERK Code Date"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; F1; Code[20]) { }
        field(2; F2; Date) { }
    }
    keys { key(PK; F1, F2) { Clustered = true; } }
}

table 92041 "ERK Code Time"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; F1; Code[20]) { }
        field(2; F2; Time) { }
    }
    keys { key(PK; F1, F2) { Clustered = true; } }
}

table 92042 "ERK Code DateTime"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; F1; Code[20]) { }
        field(2; F2; DateTime) { }
    }
    keys { key(PK; F1, F2) { Clustered = true; } }
}

table 92043 "ERK Code Guid"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; F1; Code[20]) { }
        field(2; F2; Guid) { }
    }
    keys { key(PK; F1, F2) { Clustered = true; } }
}

table 92044 "ERK Code Code"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; F1; Code[20]) { }
        field(2; F2; Code[20]) { }
    }
    keys { key(PK; F1, F2) { Clustered = true; } }
}

table 92045 "ERK CCI"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; F1; Code[20]) { }
        field(2; F2; Code[20]) { }
        field(3; F3; Integer) { }
    }
    keys { key(PK; F1, F2, F3) { Clustered = true; } }
}

table 92046 "ERK ICC"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; F1; Integer) { }
        field(2; F2; Code[20]) { }
        field(3; F3; Code[20]) { }
    }
    keys { key(PK; F1, F2, F3) { Clustered = true; } }
}

table 92047 "ERK CIC"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; F1; Code[20]) { }
        field(2; F2; Integer) { }
        field(3; F3; Code[20]) { }
    }
    keys { key(PK; F1, F2, F3) { Clustered = true; } }
}

table 92048 "ERK CICI"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; F1; Code[20]) { }
        field(2; F2; Integer) { }
        field(3; F3; Code[20]) { }
        field(4; F4; Integer) { }
    }
    keys { key(PK; F1, F2, F3, F4) { Clustered = true; } }
}

table 92049 "ERK ICIC"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; F1; Integer) { }
        field(2; F2; Code[20]) { }
        field(3; F3; Integer) { }
        field(4; F4; Code[20]) { }
    }
    keys { key(PK; F1, F2, F3, F4) { Clustered = true; } }
}

table 92050 "ERK DOGC"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; F1; Date) { }
        field(2; F2; Option) { OptionMembers = Alpha,Beta; }
        field(3; F3; Guid) { }
        field(4; F4; Code[20]) { }
    }
    keys { key(PK; F1, F2, F3, F4) { Clustered = true; } }
}

codeunit 92052 "ERK Empty Values A"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // Evaluate's result, Format(R), Format(R, 0, 9), TableNo and the key values of R.GetRecord() (Format(value, 0, 9) of each key field, in brackets).
    local procedure Ev(var O: Codeunit "Probe Observer"; Name: Text; Txt: Text)
    var
        R: RecordId;
        Ok: Boolean;
    begin
        Clear(R);
        Ok := Evaluate(R, Txt);
        O.Observe(Name, Format(Ok) + '|' + Format(R) + '|' + Format(R, 0, 9) + '|' + Format(R.TableNo()) + '|' + KeyValues(R));
    end;

    local procedure KeyValues(R: RecordId): Text
    var
        RR: RecordRef;
        KR: KeyRef;
        i: Integer;
        T: Text;
    begin
        if R.TableNo() = 0 then
            exit('');
        ClearLastError();
        if not TryGetRecord(R, RR) then
            exit('getrecord err:' + GetLastErrorCode());
        KR := RR.KeyIndex(1);
        for i := 1 to KR.FieldCount() do
            T += '[' + Format(KR.FieldIndex(i).Value, 0, 9) + ']';
        exit(T);
    end;

    [TryFunction]
    local procedure TryGetRecord(R: RecordId; var RR: RecordRef)
    begin
        RR := R.GetRecord();
    end;

    [Test]
    procedure RecordId_EmptyValues_Code()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'num A', '92010: A');
        Ev(O, 'num <empty>', '92010: ');
        Ev(O, 'num ""', '92010: ""');
        Ev(O, 'num ,', '92010: ,');
        Ev(O, 'num " "', '92010: " "');
        Ev(O, 'name A', 'ERK Code: A');
        Ev(O, 'name <empty>', 'ERK Code: ');
        Ev(O, 'name ""', 'ERK Code: ""');
        Ev(O, 'name ,', 'ERK Code: ,');
        Ev(O, 'name " "', 'ERK Code: " "');
        O.Expect('num A', 'Yes|ERK Code: A|ERK Code: A|92010|[A]');
        O.Expect('num <empty>', 'Yes|ERK Code|ERK Code|92010|[]');
        O.Expect('num ""', 'Yes|ERK Code: ""|ERK Code: ""|92010|[]');
        O.Expect('num ,', 'Yes|ERK Code: ""|ERK Code: ""|92010|[]');
        O.Expect('num " "', 'Yes|ERK Code: ""|ERK Code: ""|92010|[]');
        O.Expect('name A', 'Yes|ERK Code: A|ERK Code: A|92010|[A]');
        O.Expect('name <empty>', 'Yes|ERK Code|ERK Code|92010|[]');
        O.Expect('name ""', 'Yes|ERK Code: ""|ERK Code: ""|92010|[]');
        O.Expect('name ,', 'Yes|ERK Code: ""|ERK Code: ""|92010|[]');
        O.Expect('name " "', 'Yes|ERK Code: ""|ERK Code: ""|92010|[]');
        O.Verify();
    end;

    [Test]
    procedure RecordId_EmptyValues_Text()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'num a', '92011: a');
        Ev(O, 'num <empty>', '92011: ');
        Ev(O, 'num ""', '92011: ""');
        Ev(O, 'num ,', '92011: ,');
        Ev(O, 'num " "', '92011: " "');
        Ev(O, 'name a', 'ERK Text: a');
        Ev(O, 'name <empty>', 'ERK Text: ');
        Ev(O, 'name ""', 'ERK Text: ""');
        Ev(O, 'name ,', 'ERK Text: ,');
        Ev(O, 'name " "', 'ERK Text: " "');
        O.Expect('num a', 'Yes|ERK Text: a|ERK Text: a|92011|[a]');
        O.Expect('num <empty>', 'Yes|ERK Text|ERK Text|92011|[]');
        O.Expect('num ""', 'Yes|ERK Text: ""|ERK Text: ""|92011|[]');
        O.Expect('num ,', 'Yes|ERK Text: ""|ERK Text: ""|92011|[]');
        O.Expect('num " "', 'Yes|ERK Text: " "|ERK Text: " "|92011|[ ]');
        O.Expect('name a', 'Yes|ERK Text: a|ERK Text: a|92011|[a]');
        O.Expect('name <empty>', 'Yes|ERK Text|ERK Text|92011|[]');
        O.Expect('name ""', 'Yes|ERK Text: ""|ERK Text: ""|92011|[]');
        O.Expect('name ,', 'Yes|ERK Text: ""|ERK Text: ""|92011|[]');
        O.Expect('name " "', 'Yes|ERK Text: " "|ERK Text: " "|92011|[ ]');
        O.Verify();
    end;

    [Test]
    procedure RecordId_EmptyValues_Integer()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'num 5', '92012: 5');
        Ev(O, 'num <empty>', '92012: ');
        Ev(O, 'num ""', '92012: ""');
        Ev(O, 'num ,', '92012: ,');
        Ev(O, 'num " "', '92012: " "');
        Ev(O, 'name 5', 'ERK Integer: 5');
        Ev(O, 'name <empty>', 'ERK Integer: ');
        Ev(O, 'name ""', 'ERK Integer: ""');
        Ev(O, 'name ,', 'ERK Integer: ,');
        Ev(O, 'name " "', 'ERK Integer: " "');
        O.Expect('num 5', 'Yes|ERK Integer: 5|ERK Integer: 5|92012|[5]');
        O.Expect('num <empty>', 'Yes|ERK Integer|ERK Integer|92012|[0]');
        O.Expect('num ""', 'No|||0|');
        O.Expect('num ,', 'No|||0|');
        O.Expect('num " "', 'No|||0|');
        O.Expect('name 5', 'Yes|ERK Integer: 5|ERK Integer: 5|92012|[5]');
        O.Expect('name <empty>', 'Yes|ERK Integer|ERK Integer|92012|[0]');
        O.Expect('name ""', 'No|||0|');
        O.Expect('name ,', 'No|||0|');
        O.Expect('name " "', 'No|||0|');
        O.Verify();
    end;

    [Test]
    procedure RecordId_EmptyValues_BigInteger()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'num 7', '92013: 7');
        Ev(O, 'num <empty>', '92013: ');
        Ev(O, 'num ""', '92013: ""');
        Ev(O, 'num ,', '92013: ,');
        Ev(O, 'num " "', '92013: " "');
        Ev(O, 'name 7', 'ERK BigInteger: 7');
        Ev(O, 'name <empty>', 'ERK BigInteger: ');
        Ev(O, 'name ""', 'ERK BigInteger: ""');
        Ev(O, 'name ,', 'ERK BigInteger: ,');
        Ev(O, 'name " "', 'ERK BigInteger: " "');
        O.Expect('num 7', 'Yes|ERK BigInteger: 7|ERK BigInteger: 7|92013|[7]');
        O.Expect('num <empty>', 'Yes|ERK BigInteger|ERK BigInteger|92013|[0]');
        O.Expect('num ""', 'No|||0|');
        O.Expect('num ,', 'No|||0|');
        O.Expect('num " "', 'No|||0|');
        O.Expect('name 7', 'Yes|ERK BigInteger: 7|ERK BigInteger: 7|92013|[7]');
        O.Expect('name <empty>', 'Yes|ERK BigInteger|ERK BigInteger|92013|[0]');
        O.Expect('name ""', 'No|||0|');
        O.Expect('name ,', 'No|||0|');
        O.Expect('name " "', 'No|||0|');
        O.Verify();
    end;

    [Test]
    procedure RecordId_EmptyValues_Decimal()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'num 2', '92014: 2');
        Ev(O, 'num <empty>', '92014: ');
        Ev(O, 'num ""', '92014: ""');
        Ev(O, 'num ,', '92014: ,');
        Ev(O, 'num " "', '92014: " "');
        Ev(O, 'name 2', 'ERK Decimal: 2');
        Ev(O, 'name <empty>', 'ERK Decimal: ');
        Ev(O, 'name ""', 'ERK Decimal: ""');
        Ev(O, 'name ,', 'ERK Decimal: ,');
        Ev(O, 'name " "', 'ERK Decimal: " "');
        O.Expect('num 2', 'Yes|ERK Decimal: 2|ERK Decimal: 2|92014|[2]');
        O.Expect('num <empty>', 'Yes|ERK Decimal|ERK Decimal|92014|[0]');
        O.Expect('num ""', 'No|||0|');
        O.Expect('num ,', 'No|||0|');
        O.Expect('num " "', 'No|||0|');
        O.Expect('name 2', 'Yes|ERK Decimal: 2|ERK Decimal: 2|92014|[2]');
        O.Expect('name <empty>', 'Yes|ERK Decimal|ERK Decimal|92014|[0]');
        O.Expect('name ""', 'No|||0|');
        O.Expect('name ,', 'No|||0|');
        O.Expect('name " "', 'No|||0|');
        O.Verify();
    end;

    [Test]
    procedure RecordId_EmptyValues_Option()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'num Beta', '92015: Beta');
        Ev(O, 'num <empty>', '92015: ');
        Ev(O, 'num ""', '92015: ""');
        Ev(O, 'num ,', '92015: ,');
        Ev(O, 'num " "', '92015: " "');
        Ev(O, 'name Beta', 'ERK Option: Beta');
        Ev(O, 'name <empty>', 'ERK Option: ');
        Ev(O, 'name ""', 'ERK Option: ""');
        Ev(O, 'name ,', 'ERK Option: ,');
        Ev(O, 'name " "', 'ERK Option: " "');
        O.Expect('num Beta', 'Yes|ERK Option: Beta|ERK Option: 1|92015|[1]');
        O.Expect('num <empty>', 'Yes|ERK Option|ERK Option|92015|[0]');
        O.Expect('num ""', 'No|||0|');
        O.Expect('num ,', 'No|||0|');
        O.Expect('num " "', 'No|||0|');
        O.Expect('name Beta', 'Yes|ERK Option: Beta|ERK Option: 1|92015|[1]');
        O.Expect('name <empty>', 'Yes|ERK Option|ERK Option|92015|[0]');
        O.Expect('name ""', 'No|||0|');
        O.Expect('name ,', 'No|||0|');
        O.Expect('name " "', 'No|||0|');
        O.Verify();
    end;

    [Test]
    procedure RecordId_EmptyValues_Enum()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'num Beta', '92016: Beta');
        Ev(O, 'num <empty>', '92016: ');
        Ev(O, 'num ""', '92016: ""');
        Ev(O, 'num ,', '92016: ,');
        Ev(O, 'num " "', '92016: " "');
        Ev(O, 'name Beta', 'ERK Enum: Beta');
        Ev(O, 'name <empty>', 'ERK Enum: ');
        Ev(O, 'name ""', 'ERK Enum: ""');
        Ev(O, 'name ,', 'ERK Enum: ,');
        Ev(O, 'name " "', 'ERK Enum: " "');
        O.Expect('num Beta', 'Yes|ERK Enum: Beta|ERK Enum: 1|92016|[1]');
        O.Expect('num <empty>', 'Yes|ERK Enum|ERK Enum|92016|[0]');
        O.Expect('num ""', 'No|||0|');
        O.Expect('num ,', 'No|||0|');
        O.Expect('num " "', 'No|||0|');
        O.Expect('name Beta', 'Yes|ERK Enum: Beta|ERK Enum: 1|92016|[1]');
        O.Expect('name <empty>', 'Yes|ERK Enum|ERK Enum|92016|[0]');
        O.Expect('name ""', 'No|||0|');
        O.Expect('name ,', 'No|||0|');
        O.Expect('name " "', 'No|||0|');
        O.Verify();
    end;

    [Test]
    procedure RecordId_EmptyValues_Boolean()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'num Yes', '92017: Yes');
        Ev(O, 'num <empty>', '92017: ');
        Ev(O, 'num ""', '92017: ""');
        Ev(O, 'num ,', '92017: ,');
        Ev(O, 'num " "', '92017: " "');
        Ev(O, 'name Yes', 'ERK Boolean: Yes');
        Ev(O, 'name <empty>', 'ERK Boolean: ');
        Ev(O, 'name ""', 'ERK Boolean: ""');
        Ev(O, 'name ,', 'ERK Boolean: ,');
        Ev(O, 'name " "', 'ERK Boolean: " "');
        O.Expect('num Yes', 'Yes|ERK Boolean: Yes|ERK Boolean: true|92017|[true]');
        O.Expect('num <empty>', 'Yes|ERK Boolean|ERK Boolean|92017|[false]');
        O.Expect('num ""', 'No|||0|');
        O.Expect('num ,', 'No|||0|');
        O.Expect('num " "', 'No|||0|');
        O.Expect('name Yes', 'Yes|ERK Boolean: Yes|ERK Boolean: true|92017|[true]');
        O.Expect('name <empty>', 'Yes|ERK Boolean|ERK Boolean|92017|[false]');
        O.Expect('name ""', 'No|||0|');
        O.Expect('name ,', 'No|||0|');
        O.Expect('name " "', 'No|||0|');
        O.Verify();
    end;

    [Test]
    procedure RecordId_EmptyValues_Date()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'num D', '92018: ' + Format(DMY2Date(2, 1, 2024)));
        Ev(O, 'num <empty>', '92018: ');
        Ev(O, 'num ""', '92018: ""');
        Ev(O, 'num ,', '92018: ,');
        Ev(O, 'num " "', '92018: " "');
        Ev(O, 'name D', 'ERK Date: ' + Format(DMY2Date(2, 1, 2024)));
        Ev(O, 'name <empty>', 'ERK Date: ');
        Ev(O, 'name ""', 'ERK Date: ""');
        Ev(O, 'name ,', 'ERK Date: ,');
        Ev(O, 'name " "', 'ERK Date: " "');
        O.Expect('num D', 'Yes|ERK Date: 01/02/24|ERK Date: 2024-01-02|92018|[2024-01-02]');
        O.Expect('num <empty>', 'Yes|ERK Date|ERK Date|92018|[]');
        O.Expect('num ""', 'Yes|ERK Date: ""|ERK Date: ""|92018|[]');
        O.Expect('num ,', 'Yes|ERK Date: ""|ERK Date: ""|92018|[]');
        O.Expect('num " "', 'Yes|ERK Date: ""|ERK Date: ""|92018|[]');
        O.Expect('name D', 'Yes|ERK Date: 01/02/24|ERK Date: 2024-01-02|92018|[2024-01-02]');
        O.Expect('name <empty>', 'Yes|ERK Date|ERK Date|92018|[]');
        O.Expect('name ""', 'Yes|ERK Date: ""|ERK Date: ""|92018|[]');
        O.Expect('name ,', 'Yes|ERK Date: ""|ERK Date: ""|92018|[]');
        O.Expect('name " "', 'Yes|ERK Date: ""|ERK Date: ""|92018|[]');
        O.Verify();
    end;

    [Test]
    procedure RecordId_EmptyValues_Time()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'num T', '92019: ' + Format(100000T));
        Ev(O, 'num <empty>', '92019: ');
        Ev(O, 'num ""', '92019: ""');
        Ev(O, 'num ,', '92019: ,');
        Ev(O, 'num " "', '92019: " "');
        Ev(O, 'name T', 'ERK Time: ' + Format(100000T));
        Ev(O, 'name <empty>', 'ERK Time: ');
        Ev(O, 'name ""', 'ERK Time: ""');
        Ev(O, 'name ,', 'ERK Time: ,');
        Ev(O, 'name " "', 'ERK Time: " "');
        O.Expect('num T', 'Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|92019|[10:00:00]');
        O.Expect('num <empty>', 'Yes|ERK Time|ERK Time|92019|[]');
        O.Expect('num ""', 'Yes|ERK Time: ""|ERK Time: ""|92019|[]');
        O.Expect('num ,', 'Yes|ERK Time: ""|ERK Time: ""|92019|[]');
        O.Expect('num " "', 'Yes|ERK Time: ""|ERK Time: ""|92019|[]');
        O.Expect('name T', 'Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|92019|[10:00:00]');
        O.Expect('name <empty>', 'Yes|ERK Time|ERK Time|92019|[]');
        O.Expect('name ""', 'Yes|ERK Time: ""|ERK Time: ""|92019|[]');
        O.Expect('name ,', 'Yes|ERK Time: ""|ERK Time: ""|92019|[]');
        O.Expect('name " "', 'Yes|ERK Time: ""|ERK Time: ""|92019|[]');
        O.Verify();
    end;

    [Test]
    procedure RecordId_EmptyValues_DateTime_ByNumber()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'num DT', '92020: ' + Format(CreateDateTime(DMY2Date(2, 1, 2024), 100000T)));
        Ev(O, 'num <empty>', '92020: ');
        Ev(O, 'num ""', '92020: ""');
        Ev(O, 'num ,', '92020: ,');
        Ev(O, 'num " "', '92020: " "');
        O.Expect('num DT', 'Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|92020|[2024-01-02T10:00:00Z]');
        O.Expect('num <empty>', 'Yes|ERK DateTime|ERK DateTime|92020|[]');
        O.Expect('num ""', 'Yes|ERK DateTime: ""|ERK DateTime: ""|92020|[]');
        O.Expect('num ,', 'Yes|ERK DateTime: ""|ERK DateTime: ""|92020|[]');
        O.Expect('num " "', 'Yes|ERK DateTime: ""|ERK DateTime: ""|92020|[]');
        O.Verify();
    end;

    [Test]
    procedure RecordId_EmptyValues_DateTime_ByName()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'name DT', 'ERK DateTime: ' + Format(CreateDateTime(DMY2Date(2, 1, 2024), 100000T)));
        Ev(O, 'name <empty>', 'ERK DateTime: ');
        Ev(O, 'name ""', 'ERK DateTime: ""');
        Ev(O, 'name ,', 'ERK DateTime: ,');
        Ev(O, 'name " "', 'ERK DateTime: " "');
        O.Expect('name DT', 'Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|92020|[2024-01-02T10:00:00Z]');
        O.Expect('name <empty>', 'Yes|ERK DateTime|ERK DateTime|92020|[]');
        O.Expect('name ""', 'Yes|ERK DateTime: ""|ERK DateTime: ""|92020|[]');
        O.Expect('name ,', 'Yes|ERK DateTime: ""|ERK DateTime: ""|92020|[]');
        O.Expect('name " "', 'Yes|ERK DateTime: ""|ERK DateTime: ""|92020|[]');
        O.Verify();
    end;

    [Test]
    procedure RecordId_EmptyValues_Guid_ByNumber()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'num G', '92021: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}');
        Ev(O, 'num <empty>', '92021: ');
        Ev(O, 'num ""', '92021: ""');
        Ev(O, 'num ,', '92021: ,');
        Ev(O, 'num " "', '92021: " "');
        O.Expect('num G', 'Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92021|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]');
        O.Expect('num <empty>', 'Yes|ERK Guid|ERK Guid|92021|[{00000000-0000-0000-0000-000000000000}]');
        O.Expect('num ""', 'No|||0|');
        O.Expect('num ,', 'No|||0|');
        O.Expect('num " "', 'No|||0|');
        O.Verify();
    end;

    [Test]
    procedure RecordId_EmptyValues_Guid_ByName()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'name G', 'ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}');
        Ev(O, 'name <empty>', 'ERK Guid: ');
        Ev(O, 'name ""', 'ERK Guid: ""');
        Ev(O, 'name ,', 'ERK Guid: ,');
        Ev(O, 'name " "', 'ERK Guid: " "');
        O.Expect('name G', 'Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92021|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]');
        O.Expect('name <empty>', 'Yes|ERK Guid|ERK Guid|92021|[{00000000-0000-0000-0000-000000000000}]');
        O.Expect('name ""', 'No|||0|');
        O.Expect('name ,', 'No|||0|');
        O.Expect('name " "', 'No|||0|');
        O.Verify();
    end;

    [Test]
    procedure RecordId_EmptyValues_TextCode()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'num a,A', '92022: a,A');
        Ev(O, 'num a,', '92022: a,');
        Ev(O, 'num ,A', '92022: ,A');
        Ev(O, 'num ,', '92022: ,');
        Ev(O, 'num "",A', '92022: "",A');
        Ev(O, 'num a,""', '92022: a,""');
        Ev(O, 'num a,A,', '92022: a,A,');
        Ev(O, 'name a,A', 'ERK Text Code: a,A');
        Ev(O, 'name a,', 'ERK Text Code: a,');
        Ev(O, 'name ,A', 'ERK Text Code: ,A');
        Ev(O, 'name ,', 'ERK Text Code: ,');
        Ev(O, 'name "",A', 'ERK Text Code: "",A');
        Ev(O, 'name a,""', 'ERK Text Code: a,""');
        Ev(O, 'name a,A,', 'ERK Text Code: a,A,');
        O.Expect('num a,A', 'Yes|ERK Text Code: a,A|ERK Text Code: a,A|92022|[a][A]');
        O.Expect('num a,', 'Yes|ERK Text Code: a|ERK Text Code: a|92022|[a][]');
        O.Expect('num ,A', 'Yes|ERK Text Code: "",A|ERK Text Code: "",A|92022|[][A]');
        O.Expect('num ,', 'Yes|ERK Text Code: ""|ERK Text Code: ""|92022|[][]');
        O.Expect('num "",A', 'Yes|ERK Text Code: "",A|ERK Text Code: "",A|92022|[][A]');
        O.Expect('num a,""', 'Yes|ERK Text Code: a,""|ERK Text Code: a,""|92022|[a][]');
        O.Expect('num a,A,', 'Yes|ERK Text Code: a,A|ERK Text Code: a,A|92022|[a][A]');
        O.Expect('name a,A', 'Yes|ERK Text Code: a,A|ERK Text Code: a,A|92022|[a][A]');
        O.Expect('name a,', 'Yes|ERK Text Code: a|ERK Text Code: a|92022|[a][]');
        O.Expect('name ,A', 'Yes|ERK Text Code: "",A|ERK Text Code: "",A|92022|[][A]');
        O.Expect('name ,', 'Yes|ERK Text Code: ""|ERK Text Code: ""|92022|[][]');
        O.Expect('name "",A', 'Yes|ERK Text Code: "",A|ERK Text Code: "",A|92022|[][A]');
        O.Expect('name a,""', 'Yes|ERK Text Code: a,""|ERK Text Code: a,""|92022|[a][]');
        O.Expect('name a,A,', 'Yes|ERK Text Code: a,A|ERK Text Code: a,A|92022|[a][A]');
        O.Verify();
    end;

    [Test]
    procedure RecordId_EmptyValues_IntegerCode()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'num 5,A', '92023: 5,A');
        Ev(O, 'num 5,', '92023: 5,');
        Ev(O, 'num ,A', '92023: ,A');
        Ev(O, 'num ,', '92023: ,');
        Ev(O, 'num "",A', '92023: "",A');
        Ev(O, 'num 5,""', '92023: 5,""');
        Ev(O, 'num 5,A,', '92023: 5,A,');
        Ev(O, 'name 5,A', 'ERK Integer Code: 5,A');
        Ev(O, 'name 5,', 'ERK Integer Code: 5,');
        Ev(O, 'name ,A', 'ERK Integer Code: ,A');
        Ev(O, 'name ,', 'ERK Integer Code: ,');
        Ev(O, 'name "",A', 'ERK Integer Code: "",A');
        Ev(O, 'name 5,""', 'ERK Integer Code: 5,""');
        Ev(O, 'name 5,A,', 'ERK Integer Code: 5,A,');
        O.Expect('num 5,A', 'Yes|ERK Integer Code: 5,A|ERK Integer Code: 5,A|92023|[5][A]');
        O.Expect('num 5,', 'Yes|ERK Integer Code: 5|ERK Integer Code: 5|92023|[5][]');
        O.Expect('num ,A', 'No|||0|');
        O.Expect('num ,', 'No|||0|');
        O.Expect('num "",A', 'No|||0|');
        O.Expect('num 5,""', 'Yes|ERK Integer Code: 5,""|ERK Integer Code: 5,""|92023|[5][]');
        O.Expect('num 5,A,', 'Yes|ERK Integer Code: 5,A|ERK Integer Code: 5,A|92023|[5][A]');
        O.Expect('name 5,A', 'Yes|ERK Integer Code: 5,A|ERK Integer Code: 5,A|92023|[5][A]');
        O.Expect('name 5,', 'Yes|ERK Integer Code: 5|ERK Integer Code: 5|92023|[5][]');
        O.Expect('name ,A', 'No|||0|');
        O.Expect('name ,', 'No|||0|');
        O.Expect('name "",A', 'No|||0|');
        O.Expect('name 5,""', 'Yes|ERK Integer Code: 5,""|ERK Integer Code: 5,""|92023|[5][]');
        O.Expect('name 5,A,', 'Yes|ERK Integer Code: 5,A|ERK Integer Code: 5,A|92023|[5][A]');
        O.Verify();
    end;

    [Test]
    procedure RecordId_EmptyValues_BigIntegerCode()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'num 7,A', '92024: 7,A');
        Ev(O, 'num 7,', '92024: 7,');
        Ev(O, 'num ,A', '92024: ,A');
        Ev(O, 'num ,', '92024: ,');
        Ev(O, 'num "",A', '92024: "",A');
        Ev(O, 'num 7,""', '92024: 7,""');
        Ev(O, 'num 7,A,', '92024: 7,A,');
        Ev(O, 'name 7,A', 'ERK BigInteger Code: 7,A');
        Ev(O, 'name 7,', 'ERK BigInteger Code: 7,');
        Ev(O, 'name ,A', 'ERK BigInteger Code: ,A');
        Ev(O, 'name ,', 'ERK BigInteger Code: ,');
        Ev(O, 'name "",A', 'ERK BigInteger Code: "",A');
        Ev(O, 'name 7,""', 'ERK BigInteger Code: 7,""');
        Ev(O, 'name 7,A,', 'ERK BigInteger Code: 7,A,');
        O.Expect('num 7,A', 'Yes|ERK BigInteger Code: 7,A|ERK BigInteger Code: 7,A|92024|[7][A]');
        O.Expect('num 7,', 'Yes|ERK BigInteger Code: 7|ERK BigInteger Code: 7|92024|[7][]');
        O.Expect('num ,A', 'No|||0|');
        O.Expect('num ,', 'No|||0|');
        O.Expect('num "",A', 'No|||0|');
        O.Expect('num 7,""', 'Yes|ERK BigInteger Code: 7,""|ERK BigInteger Code: 7,""|92024|[7][]');
        O.Expect('num 7,A,', 'Yes|ERK BigInteger Code: 7,A|ERK BigInteger Code: 7,A|92024|[7][A]');
        O.Expect('name 7,A', 'Yes|ERK BigInteger Code: 7,A|ERK BigInteger Code: 7,A|92024|[7][A]');
        O.Expect('name 7,', 'Yes|ERK BigInteger Code: 7|ERK BigInteger Code: 7|92024|[7][]');
        O.Expect('name ,A', 'No|||0|');
        O.Expect('name ,', 'No|||0|');
        O.Expect('name "",A', 'No|||0|');
        O.Expect('name 7,""', 'Yes|ERK BigInteger Code: 7,""|ERK BigInteger Code: 7,""|92024|[7][]');
        O.Expect('name 7,A,', 'Yes|ERK BigInteger Code: 7,A|ERK BigInteger Code: 7,A|92024|[7][A]');
        O.Verify();
    end;

    [Test]
    procedure RecordId_EmptyValues_DecimalCode()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'num 2,A', '92025: 2,A');
        Ev(O, 'num 2,', '92025: 2,');
        Ev(O, 'num ,A', '92025: ,A');
        Ev(O, 'num ,', '92025: ,');
        Ev(O, 'num "",A', '92025: "",A');
        Ev(O, 'num 2,""', '92025: 2,""');
        Ev(O, 'num 2,A,', '92025: 2,A,');
        Ev(O, 'name 2,A', 'ERK Decimal Code: 2,A');
        Ev(O, 'name 2,', 'ERK Decimal Code: 2,');
        Ev(O, 'name ,A', 'ERK Decimal Code: ,A');
        Ev(O, 'name ,', 'ERK Decimal Code: ,');
        Ev(O, 'name "",A', 'ERK Decimal Code: "",A');
        Ev(O, 'name 2,""', 'ERK Decimal Code: 2,""');
        Ev(O, 'name 2,A,', 'ERK Decimal Code: 2,A,');
        O.Expect('num 2,A', 'Yes|ERK Decimal Code: 2,A|ERK Decimal Code: 2,A|92025|[2][A]');
        O.Expect('num 2,', 'Yes|ERK Decimal Code: 2|ERK Decimal Code: 2|92025|[2][]');
        O.Expect('num ,A', 'No|||0|');
        O.Expect('num ,', 'No|||0|');
        O.Expect('num "",A', 'No|||0|');
        O.Expect('num 2,""', 'Yes|ERK Decimal Code: 2,""|ERK Decimal Code: 2,""|92025|[2][]');
        O.Expect('num 2,A,', 'Yes|ERK Decimal Code: 2,A|ERK Decimal Code: 2,A|92025|[2][A]');
        O.Expect('name 2,A', 'Yes|ERK Decimal Code: 2,A|ERK Decimal Code: 2,A|92025|[2][A]');
        O.Expect('name 2,', 'Yes|ERK Decimal Code: 2|ERK Decimal Code: 2|92025|[2][]');
        O.Expect('name ,A', 'No|||0|');
        O.Expect('name ,', 'No|||0|');
        O.Expect('name "",A', 'No|||0|');
        O.Expect('name 2,""', 'Yes|ERK Decimal Code: 2,""|ERK Decimal Code: 2,""|92025|[2][]');
        O.Expect('name 2,A,', 'Yes|ERK Decimal Code: 2,A|ERK Decimal Code: 2,A|92025|[2][A]');
        O.Verify();
    end;

    [Test]
    procedure RecordId_EmptyValues_OptionCode()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'num Beta,A', '92026: Beta,A');
        Ev(O, 'num Beta,', '92026: Beta,');
        Ev(O, 'num ,A', '92026: ,A');
        Ev(O, 'num ,', '92026: ,');
        Ev(O, 'num "",A', '92026: "",A');
        Ev(O, 'num Beta,""', '92026: Beta,""');
        Ev(O, 'num Beta,A,', '92026: Beta,A,');
        Ev(O, 'name Beta,A', 'ERK Option Code: Beta,A');
        Ev(O, 'name Beta,', 'ERK Option Code: Beta,');
        Ev(O, 'name ,A', 'ERK Option Code: ,A');
        Ev(O, 'name ,', 'ERK Option Code: ,');
        Ev(O, 'name "",A', 'ERK Option Code: "",A');
        Ev(O, 'name Beta,""', 'ERK Option Code: Beta,""');
        Ev(O, 'name Beta,A,', 'ERK Option Code: Beta,A,');
        O.Expect('num Beta,A', 'Yes|ERK Option Code: Beta,A|ERK Option Code: 1,A|92026|[1][A]');
        O.Expect('num Beta,', 'Yes|ERK Option Code: Beta|ERK Option Code: 1|92026|[1][]');
        O.Expect('num ,A', 'No|||0|');
        O.Expect('num ,', 'No|||0|');
        O.Expect('num "",A', 'No|||0|');
        O.Expect('num Beta,""', 'Yes|ERK Option Code: Beta,""|ERK Option Code: 1,""|92026|[1][]');
        O.Expect('num Beta,A,', 'Yes|ERK Option Code: Beta,A|ERK Option Code: 1,A|92026|[1][A]');
        O.Expect('name Beta,A', 'Yes|ERK Option Code: Beta,A|ERK Option Code: 1,A|92026|[1][A]');
        O.Expect('name Beta,', 'Yes|ERK Option Code: Beta|ERK Option Code: 1|92026|[1][]');
        O.Expect('name ,A', 'No|||0|');
        O.Expect('name ,', 'No|||0|');
        O.Expect('name "",A', 'No|||0|');
        O.Expect('name Beta,""', 'Yes|ERK Option Code: Beta,""|ERK Option Code: 1,""|92026|[1][]');
        O.Expect('name Beta,A,', 'Yes|ERK Option Code: Beta,A|ERK Option Code: 1,A|92026|[1][A]');
        O.Verify();
    end;

    [Test]
    procedure RecordId_EmptyValues_EnumCode()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'num Beta,A', '92027: Beta,A');
        Ev(O, 'num Beta,', '92027: Beta,');
        Ev(O, 'num ,A', '92027: ,A');
        Ev(O, 'num ,', '92027: ,');
        Ev(O, 'num "",A', '92027: "",A');
        Ev(O, 'num Beta,""', '92027: Beta,""');
        Ev(O, 'num Beta,A,', '92027: Beta,A,');
        Ev(O, 'name Beta,A', 'ERK Enum Code: Beta,A');
        Ev(O, 'name Beta,', 'ERK Enum Code: Beta,');
        Ev(O, 'name ,A', 'ERK Enum Code: ,A');
        Ev(O, 'name ,', 'ERK Enum Code: ,');
        Ev(O, 'name "",A', 'ERK Enum Code: "",A');
        Ev(O, 'name Beta,""', 'ERK Enum Code: Beta,""');
        Ev(O, 'name Beta,A,', 'ERK Enum Code: Beta,A,');
        O.Expect('num Beta,A', 'Yes|ERK Enum Code: Beta,A|ERK Enum Code: 1,A|92027|[1][A]');
        O.Expect('num Beta,', 'Yes|ERK Enum Code: Beta|ERK Enum Code: 1|92027|[1][]');
        O.Expect('num ,A', 'No|||0|');
        O.Expect('num ,', 'No|||0|');
        O.Expect('num "",A', 'No|||0|');
        O.Expect('num Beta,""', 'Yes|ERK Enum Code: Beta,""|ERK Enum Code: 1,""|92027|[1][]');
        O.Expect('num Beta,A,', 'Yes|ERK Enum Code: Beta,A|ERK Enum Code: 1,A|92027|[1][A]');
        O.Expect('name Beta,A', 'Yes|ERK Enum Code: Beta,A|ERK Enum Code: 1,A|92027|[1][A]');
        O.Expect('name Beta,', 'Yes|ERK Enum Code: Beta|ERK Enum Code: 1|92027|[1][]');
        O.Expect('name ,A', 'No|||0|');
        O.Expect('name ,', 'No|||0|');
        O.Expect('name "",A', 'No|||0|');
        O.Expect('name Beta,""', 'Yes|ERK Enum Code: Beta,""|ERK Enum Code: 1,""|92027|[1][]');
        O.Expect('name Beta,A,', 'Yes|ERK Enum Code: Beta,A|ERK Enum Code: 1,A|92027|[1][A]');
        O.Verify();
    end;

    [Test]
    procedure RecordId_EmptyValues_BooleanCode()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'num Yes,A', '92028: Yes,A');
        Ev(O, 'num Yes,', '92028: Yes,');
        Ev(O, 'num ,A', '92028: ,A');
        Ev(O, 'num ,', '92028: ,');
        Ev(O, 'num "",A', '92028: "",A');
        Ev(O, 'num Yes,""', '92028: Yes,""');
        Ev(O, 'num Yes,A,', '92028: Yes,A,');
        Ev(O, 'name Yes,A', 'ERK Boolean Code: Yes,A');
        Ev(O, 'name Yes,', 'ERK Boolean Code: Yes,');
        Ev(O, 'name ,A', 'ERK Boolean Code: ,A');
        Ev(O, 'name ,', 'ERK Boolean Code: ,');
        Ev(O, 'name "",A', 'ERK Boolean Code: "",A');
        Ev(O, 'name Yes,""', 'ERK Boolean Code: Yes,""');
        Ev(O, 'name Yes,A,', 'ERK Boolean Code: Yes,A,');
        O.Expect('num Yes,A', 'Yes|ERK Boolean Code: Yes,A|ERK Boolean Code: true,A|92028|[true][A]');
        O.Expect('num Yes,', 'Yes|ERK Boolean Code: Yes|ERK Boolean Code: true|92028|[true][]');
        O.Expect('num ,A', 'No|||0|');
        O.Expect('num ,', 'No|||0|');
        O.Expect('num "",A', 'No|||0|');
        O.Expect('num Yes,""', 'Yes|ERK Boolean Code: Yes,""|ERK Boolean Code: true,""|92028|[true][]');
        O.Expect('num Yes,A,', 'Yes|ERK Boolean Code: Yes,A|ERK Boolean Code: true,A|92028|[true][A]');
        O.Expect('name Yes,A', 'Yes|ERK Boolean Code: Yes,A|ERK Boolean Code: true,A|92028|[true][A]');
        O.Expect('name Yes,', 'Yes|ERK Boolean Code: Yes|ERK Boolean Code: true|92028|[true][]');
        O.Expect('name ,A', 'No|||0|');
        O.Expect('name ,', 'No|||0|');
        O.Expect('name "",A', 'No|||0|');
        O.Expect('name Yes,""', 'Yes|ERK Boolean Code: Yes,""|ERK Boolean Code: true,""|92028|[true][]');
        O.Expect('name Yes,A,', 'Yes|ERK Boolean Code: Yes,A|ERK Boolean Code: true,A|92028|[true][A]');
        O.Verify();
    end;

    [Test]
    procedure RecordId_EmptyValues_DateCode()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'num D,A', '92029: ' + Format(DMY2Date(2, 1, 2024)) + ',A');
        Ev(O, 'num D,', '92029: ' + Format(DMY2Date(2, 1, 2024)) + ',');
        Ev(O, 'num ,A', '92029: ,A');
        Ev(O, 'num ,', '92029: ,');
        Ev(O, 'num "",A', '92029: "",A');
        Ev(O, 'num D,""', '92029: ' + Format(DMY2Date(2, 1, 2024)) + ',""');
        Ev(O, 'num D,A,', '92029: ' + Format(DMY2Date(2, 1, 2024)) + ',A,');
        Ev(O, 'name D,A', 'ERK Date Code: ' + Format(DMY2Date(2, 1, 2024)) + ',A');
        Ev(O, 'name D,', 'ERK Date Code: ' + Format(DMY2Date(2, 1, 2024)) + ',');
        Ev(O, 'name ,A', 'ERK Date Code: ,A');
        Ev(O, 'name ,', 'ERK Date Code: ,');
        Ev(O, 'name "",A', 'ERK Date Code: "",A');
        Ev(O, 'name D,""', 'ERK Date Code: ' + Format(DMY2Date(2, 1, 2024)) + ',""');
        Ev(O, 'name D,A,', 'ERK Date Code: ' + Format(DMY2Date(2, 1, 2024)) + ',A,');
        O.Expect('num D,A', 'Yes|ERK Date Code: 01/02/24,A|ERK Date Code: 2024-01-02,A|92029|[2024-01-02][A]');
        O.Expect('num D,', 'Yes|ERK Date Code: 01/02/24|ERK Date Code: 2024-01-02|92029|[2024-01-02][]');
        O.Expect('num ,A', 'Yes|ERK Date Code: "",A|ERK Date Code: "",A|92029|[][A]');
        O.Expect('num ,', 'Yes|ERK Date Code: ""|ERK Date Code: ""|92029|[][]');
        O.Expect('num "",A', 'Yes|ERK Date Code: "",A|ERK Date Code: "",A|92029|[][A]');
        O.Expect('num D,""', 'Yes|ERK Date Code: 01/02/24,""|ERK Date Code: 2024-01-02,""|92029|[2024-01-02][]');
        O.Expect('num D,A,', 'Yes|ERK Date Code: 01/02/24,A|ERK Date Code: 2024-01-02,A|92029|[2024-01-02][A]');
        O.Expect('name D,A', 'Yes|ERK Date Code: 01/02/24,A|ERK Date Code: 2024-01-02,A|92029|[2024-01-02][A]');
        O.Expect('name D,', 'Yes|ERK Date Code: 01/02/24|ERK Date Code: 2024-01-02|92029|[2024-01-02][]');
        O.Expect('name ,A', 'Yes|ERK Date Code: "",A|ERK Date Code: "",A|92029|[][A]');
        O.Expect('name ,', 'Yes|ERK Date Code: ""|ERK Date Code: ""|92029|[][]');
        O.Expect('name "",A', 'Yes|ERK Date Code: "",A|ERK Date Code: "",A|92029|[][A]');
        O.Expect('name D,""', 'Yes|ERK Date Code: 01/02/24,""|ERK Date Code: 2024-01-02,""|92029|[2024-01-02][]');
        O.Expect('name D,A,', 'Yes|ERK Date Code: 01/02/24,A|ERK Date Code: 2024-01-02,A|92029|[2024-01-02][A]');
        O.Verify();
    end;

    [Test]
    procedure RecordId_EmptyValues_TimeCode()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'num T,A', '92030: ' + Format(100000T) + ',A');
        Ev(O, 'num T,', '92030: ' + Format(100000T) + ',');
        Ev(O, 'num ,A', '92030: ,A');
        Ev(O, 'num ,', '92030: ,');
        Ev(O, 'num "",A', '92030: "",A');
        Ev(O, 'num T,""', '92030: ' + Format(100000T) + ',""');
        Ev(O, 'num T,A,', '92030: ' + Format(100000T) + ',A,');
        Ev(O, 'name T,A', 'ERK Time Code: ' + Format(100000T) + ',A');
        Ev(O, 'name T,', 'ERK Time Code: ' + Format(100000T) + ',');
        Ev(O, 'name ,A', 'ERK Time Code: ,A');
        Ev(O, 'name ,', 'ERK Time Code: ,');
        Ev(O, 'name "",A', 'ERK Time Code: "",A');
        Ev(O, 'name T,""', 'ERK Time Code: ' + Format(100000T) + ',""');
        Ev(O, 'name T,A,', 'ERK Time Code: ' + Format(100000T) + ',A,');
        O.Expect('num T,A', 'Yes|ERK Time Code: 10:00:00 AM,A|ERK Time Code: 10:00:00,A|92030|[10:00:00][A]');
        O.Expect('num T,', 'Yes|ERK Time Code: 10:00:00 AM|ERK Time Code: 10:00:00|92030|[10:00:00][]');
        O.Expect('num ,A', 'Yes|ERK Time Code: "",A|ERK Time Code: "",A|92030|[][A]');
        O.Expect('num ,', 'Yes|ERK Time Code: ""|ERK Time Code: ""|92030|[][]');
        O.Expect('num "",A', 'Yes|ERK Time Code: "",A|ERK Time Code: "",A|92030|[][A]');
        O.Expect('num T,""', 'Yes|ERK Time Code: 10:00:00 AM,""|ERK Time Code: 10:00:00,""|92030|[10:00:00][]');
        O.Expect('num T,A,', 'Yes|ERK Time Code: 10:00:00 AM,A|ERK Time Code: 10:00:00,A|92030|[10:00:00][A]');
        O.Expect('name T,A', 'Yes|ERK Time Code: 10:00:00 AM,A|ERK Time Code: 10:00:00,A|92030|[10:00:00][A]');
        O.Expect('name T,', 'Yes|ERK Time Code: 10:00:00 AM|ERK Time Code: 10:00:00|92030|[10:00:00][]');
        O.Expect('name ,A', 'Yes|ERK Time Code: "",A|ERK Time Code: "",A|92030|[][A]');
        O.Expect('name ,', 'Yes|ERK Time Code: ""|ERK Time Code: ""|92030|[][]');
        O.Expect('name "",A', 'Yes|ERK Time Code: "",A|ERK Time Code: "",A|92030|[][A]');
        O.Expect('name T,""', 'Yes|ERK Time Code: 10:00:00 AM,""|ERK Time Code: 10:00:00,""|92030|[10:00:00][]');
        O.Expect('name T,A,', 'Yes|ERK Time Code: 10:00:00 AM,A|ERK Time Code: 10:00:00,A|92030|[10:00:00][A]');
        O.Verify();
    end;

    [Test]
    procedure RecordId_EmptyValues_DateTimeCode_ByNumber()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'num DT,A', '92031: ' + Format(CreateDateTime(DMY2Date(2, 1, 2024), 100000T)) + ',A');
        Ev(O, 'num DT,', '92031: ' + Format(CreateDateTime(DMY2Date(2, 1, 2024), 100000T)) + ',');
        Ev(O, 'num ,A', '92031: ,A');
        Ev(O, 'num ,', '92031: ,');
        Ev(O, 'num "",A', '92031: "",A');
        Ev(O, 'num DT,""', '92031: ' + Format(CreateDateTime(DMY2Date(2, 1, 2024), 100000T)) + ',""');
        Ev(O, 'num DT,A,', '92031: ' + Format(CreateDateTime(DMY2Date(2, 1, 2024), 100000T)) + ',A,');
        O.Expect('num DT,A', 'Yes|ERK DateTime Code: 01/02/24 10:00 AM,A|ERK DateTime Code: 2024-01-02T10:00:00Z,A|92031|[2024-01-02T10:00:00Z][A]');
        O.Expect('num DT,', 'Yes|ERK DateTime Code: 01/02/24 10:00 AM|ERK DateTime Code: 2024-01-02T10:00:00Z|92031|[2024-01-02T10:00:00Z][]');
        O.Expect('num ,A', 'Yes|ERK DateTime Code: "",A|ERK DateTime Code: "",A|92031|[][A]');
        O.Expect('num ,', 'Yes|ERK DateTime Code: ""|ERK DateTime Code: ""|92031|[][]');
        O.Expect('num "",A', 'Yes|ERK DateTime Code: "",A|ERK DateTime Code: "",A|92031|[][A]');
        O.Expect('num DT,""', 'Yes|ERK DateTime Code: 01/02/24 10:00 AM,""|ERK DateTime Code: 2024-01-02T10:00:00Z,""|92031|[2024-01-02T10:00:00Z][]');
        O.Expect('num DT,A,', 'Yes|ERK DateTime Code: 01/02/24 10:00 AM,A|ERK DateTime Code: 2024-01-02T10:00:00Z,A|92031|[2024-01-02T10:00:00Z][A]');
        O.Verify();
    end;

    [Test]
    procedure RecordId_EmptyValues_DateTimeCode_ByName()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'name DT,A', 'ERK DateTime Code: ' + Format(CreateDateTime(DMY2Date(2, 1, 2024), 100000T)) + ',A');
        Ev(O, 'name DT,', 'ERK DateTime Code: ' + Format(CreateDateTime(DMY2Date(2, 1, 2024), 100000T)) + ',');
        Ev(O, 'name ,A', 'ERK DateTime Code: ,A');
        Ev(O, 'name ,', 'ERK DateTime Code: ,');
        Ev(O, 'name "",A', 'ERK DateTime Code: "",A');
        Ev(O, 'name DT,""', 'ERK DateTime Code: ' + Format(CreateDateTime(DMY2Date(2, 1, 2024), 100000T)) + ',""');
        Ev(O, 'name DT,A,', 'ERK DateTime Code: ' + Format(CreateDateTime(DMY2Date(2, 1, 2024), 100000T)) + ',A,');
        O.Expect('name DT,A', 'Yes|ERK DateTime Code: 01/02/24 10:00 AM,A|ERK DateTime Code: 2024-01-02T10:00:00Z,A|92031|[2024-01-02T10:00:00Z][A]');
        O.Expect('name DT,', 'Yes|ERK DateTime Code: 01/02/24 10:00 AM|ERK DateTime Code: 2024-01-02T10:00:00Z|92031|[2024-01-02T10:00:00Z][]');
        O.Expect('name ,A', 'Yes|ERK DateTime Code: "",A|ERK DateTime Code: "",A|92031|[][A]');
        O.Expect('name ,', 'Yes|ERK DateTime Code: ""|ERK DateTime Code: ""|92031|[][]');
        O.Expect('name "",A', 'Yes|ERK DateTime Code: "",A|ERK DateTime Code: "",A|92031|[][A]');
        O.Expect('name DT,""', 'Yes|ERK DateTime Code: 01/02/24 10:00 AM,""|ERK DateTime Code: 2024-01-02T10:00:00Z,""|92031|[2024-01-02T10:00:00Z][]');
        O.Expect('name DT,A,', 'Yes|ERK DateTime Code: 01/02/24 10:00 AM,A|ERK DateTime Code: 2024-01-02T10:00:00Z,A|92031|[2024-01-02T10:00:00Z][A]');
        O.Verify();
    end;

    [Test]
    procedure RecordId_EmptyValues_GuidCode_ByNumber()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'num G,A', '92032: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A');
        Ev(O, 'num G,', '92032: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},');
        Ev(O, 'num ,A', '92032: ,A');
        Ev(O, 'num ,', '92032: ,');
        Ev(O, 'num "",A', '92032: "",A');
        Ev(O, 'num G,""', '92032: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},""');
        Ev(O, 'num G,A,', '92032: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A,');
        O.Expect('num G,A', 'Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|92032|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][A]');
        O.Expect('num G,', 'Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92032|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][]');
        O.Expect('num ,A', 'No|||0|');
        O.Expect('num ,', 'No|||0|');
        O.Expect('num "",A', 'No|||0|');
        O.Expect('num G,""', 'Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},""|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},""|92032|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][]');
        O.Expect('num G,A,', 'Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|92032|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][A]');
        O.Verify();
    end;

    [Test]
    procedure RecordId_EmptyValues_GuidCode_ByName()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'name G,A', 'ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A');
        Ev(O, 'name G,', 'ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},');
        Ev(O, 'name ,A', 'ERK Guid Code: ,A');
        Ev(O, 'name ,', 'ERK Guid Code: ,');
        Ev(O, 'name "",A', 'ERK Guid Code: "",A');
        Ev(O, 'name G,""', 'ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},""');
        Ev(O, 'name G,A,', 'ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A,');
        O.Expect('name G,A', 'Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|92032|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][A]');
        O.Expect('name G,', 'Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92032|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][]');
        O.Expect('name ,A', 'No|||0|');
        O.Expect('name ,', 'No|||0|');
        O.Expect('name "",A', 'No|||0|');
        O.Expect('name G,""', 'Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},""|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},""|92032|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][]');
        O.Expect('name G,A,', 'Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|92032|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][A]');
        O.Verify();
    end;
}

codeunit 92053 "ERK Empty Values B"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // Evaluate's result, Format(R), Format(R, 0, 9), TableNo and the key values of R.GetRecord() (Format(value, 0, 9) of each key field, in brackets).
    local procedure Ev(var O: Codeunit "Probe Observer"; Name: Text; Txt: Text)
    var
        R: RecordId;
        Ok: Boolean;
    begin
        Clear(R);
        Ok := Evaluate(R, Txt);
        O.Observe(Name, Format(Ok) + '|' + Format(R) + '|' + Format(R, 0, 9) + '|' + Format(R.TableNo()) + '|' + KeyValues(R));
    end;

    local procedure KeyValues(R: RecordId): Text
    var
        RR: RecordRef;
        KR: KeyRef;
        i: Integer;
        T: Text;
    begin
        if R.TableNo() = 0 then
            exit('');
        ClearLastError();
        if not TryGetRecord(R, RR) then
            exit('getrecord err:' + GetLastErrorCode());
        KR := RR.KeyIndex(1);
        for i := 1 to KR.FieldCount() do
            T += '[' + Format(KR.FieldIndex(i).Value, 0, 9) + ']';
        exit(T);
    end;

    [TryFunction]
    local procedure TryGetRecord(R: RecordId; var RR: RecordRef)
    begin
        RR := R.GetRecord();
    end;

    [Test]
    procedure RecordId_EmptyValues_CodeText()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'num A,a', '92033: A,a');
        Ev(O, 'num A,', '92033: A,');
        Ev(O, 'num ,a', '92033: ,a');
        Ev(O, 'num ,', '92033: ,');
        Ev(O, 'num "",a', '92033: "",a');
        Ev(O, 'num A,""', '92033: A,""');
        Ev(O, 'num A,a,', '92033: A,a,');
        Ev(O, 'name A,a', 'ERK Code Text: A,a');
        Ev(O, 'name A,', 'ERK Code Text: A,');
        Ev(O, 'name ,a', 'ERK Code Text: ,a');
        Ev(O, 'name ,', 'ERK Code Text: ,');
        Ev(O, 'name "",a', 'ERK Code Text: "",a');
        Ev(O, 'name A,""', 'ERK Code Text: A,""');
        Ev(O, 'name A,a,', 'ERK Code Text: A,a,');
        O.Expect('num A,a', 'Yes|ERK Code Text: A,a|ERK Code Text: A,a|92033|[A][a]');
        O.Expect('num A,', 'Yes|ERK Code Text: A|ERK Code Text: A|92033|[A][]');
        O.Expect('num ,a', 'Yes|ERK Code Text: "",a|ERK Code Text: "",a|92033|[][a]');
        O.Expect('num ,', 'Yes|ERK Code Text: ""|ERK Code Text: ""|92033|[][]');
        O.Expect('num "",a', 'Yes|ERK Code Text: "",a|ERK Code Text: "",a|92033|[][a]');
        O.Expect('num A,""', 'Yes|ERK Code Text: A,""|ERK Code Text: A,""|92033|[A][]');
        O.Expect('num A,a,', 'Yes|ERK Code Text: A,a|ERK Code Text: A,a|92033|[A][a]');
        O.Expect('name A,a', 'Yes|ERK Code Text: A,a|ERK Code Text: A,a|92033|[A][a]');
        O.Expect('name A,', 'Yes|ERK Code Text: A|ERK Code Text: A|92033|[A][]');
        O.Expect('name ,a', 'Yes|ERK Code Text: "",a|ERK Code Text: "",a|92033|[][a]');
        O.Expect('name ,', 'Yes|ERK Code Text: ""|ERK Code Text: ""|92033|[][]');
        O.Expect('name "",a', 'Yes|ERK Code Text: "",a|ERK Code Text: "",a|92033|[][a]');
        O.Expect('name A,""', 'Yes|ERK Code Text: A,""|ERK Code Text: A,""|92033|[A][]');
        O.Expect('name A,a,', 'Yes|ERK Code Text: A,a|ERK Code Text: A,a|92033|[A][a]');
        O.Verify();
    end;

    [Test]
    procedure RecordId_EmptyValues_CodeInteger()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'num A,5', '92034: A,5');
        Ev(O, 'num A,', '92034: A,');
        Ev(O, 'num ,5', '92034: ,5');
        Ev(O, 'num ,', '92034: ,');
        Ev(O, 'num "",5', '92034: "",5');
        Ev(O, 'num A,""', '92034: A,""');
        Ev(O, 'num A,5,', '92034: A,5,');
        Ev(O, 'name A,5', 'ERK Code Integer: A,5');
        Ev(O, 'name A,', 'ERK Code Integer: A,');
        Ev(O, 'name ,5', 'ERK Code Integer: ,5');
        Ev(O, 'name ,', 'ERK Code Integer: ,');
        Ev(O, 'name "",5', 'ERK Code Integer: "",5');
        Ev(O, 'name A,""', 'ERK Code Integer: A,""');
        Ev(O, 'name A,5,', 'ERK Code Integer: A,5,');
        O.Expect('num A,5', 'Yes|ERK Code Integer: A,5|ERK Code Integer: A,5|92034|[A][5]');
        O.Expect('num A,', 'Yes|ERK Code Integer: A|ERK Code Integer: A|92034|[A][0]');
        O.Expect('num ,5', 'Yes|ERK Code Integer: "",5|ERK Code Integer: "",5|92034|[][5]');
        O.Expect('num ,', 'Yes|ERK Code Integer: ""|ERK Code Integer: ""|92034|[][0]');
        O.Expect('num "",5', 'Yes|ERK Code Integer: "",5|ERK Code Integer: "",5|92034|[][5]');
        O.Expect('num A,""', 'No|||0|');
        O.Expect('num A,5,', 'Yes|ERK Code Integer: A,5|ERK Code Integer: A,5|92034|[A][5]');
        O.Expect('name A,5', 'Yes|ERK Code Integer: A,5|ERK Code Integer: A,5|92034|[A][5]');
        O.Expect('name A,', 'Yes|ERK Code Integer: A|ERK Code Integer: A|92034|[A][0]');
        O.Expect('name ,5', 'Yes|ERK Code Integer: "",5|ERK Code Integer: "",5|92034|[][5]');
        O.Expect('name ,', 'Yes|ERK Code Integer: ""|ERK Code Integer: ""|92034|[][0]');
        O.Expect('name "",5', 'Yes|ERK Code Integer: "",5|ERK Code Integer: "",5|92034|[][5]');
        O.Expect('name A,""', 'No|||0|');
        O.Expect('name A,5,', 'Yes|ERK Code Integer: A,5|ERK Code Integer: A,5|92034|[A][5]');
        O.Verify();
    end;

    [Test]
    procedure RecordId_EmptyValues_CodeBigInteger()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'num A,7', '92035: A,7');
        Ev(O, 'num A,', '92035: A,');
        Ev(O, 'num ,7', '92035: ,7');
        Ev(O, 'num ,', '92035: ,');
        Ev(O, 'num "",7', '92035: "",7');
        Ev(O, 'num A,""', '92035: A,""');
        Ev(O, 'num A,7,', '92035: A,7,');
        Ev(O, 'name A,7', 'ERK Code BigInteger: A,7');
        Ev(O, 'name A,', 'ERK Code BigInteger: A,');
        Ev(O, 'name ,7', 'ERK Code BigInteger: ,7');
        Ev(O, 'name ,', 'ERK Code BigInteger: ,');
        Ev(O, 'name "",7', 'ERK Code BigInteger: "",7');
        Ev(O, 'name A,""', 'ERK Code BigInteger: A,""');
        Ev(O, 'name A,7,', 'ERK Code BigInteger: A,7,');
        O.Expect('num A,7', 'Yes|ERK Code BigInteger: A,7|ERK Code BigInteger: A,7|92035|[A][7]');
        O.Expect('num A,', 'Yes|ERK Code BigInteger: A|ERK Code BigInteger: A|92035|[A][0]');
        O.Expect('num ,7', 'Yes|ERK Code BigInteger: "",7|ERK Code BigInteger: "",7|92035|[][7]');
        O.Expect('num ,', 'Yes|ERK Code BigInteger: ""|ERK Code BigInteger: ""|92035|[][0]');
        O.Expect('num "",7', 'Yes|ERK Code BigInteger: "",7|ERK Code BigInteger: "",7|92035|[][7]');
        O.Expect('num A,""', 'No|||0|');
        O.Expect('num A,7,', 'Yes|ERK Code BigInteger: A,7|ERK Code BigInteger: A,7|92035|[A][7]');
        O.Expect('name A,7', 'Yes|ERK Code BigInteger: A,7|ERK Code BigInteger: A,7|92035|[A][7]');
        O.Expect('name A,', 'Yes|ERK Code BigInteger: A|ERK Code BigInteger: A|92035|[A][0]');
        O.Expect('name ,7', 'Yes|ERK Code BigInteger: "",7|ERK Code BigInteger: "",7|92035|[][7]');
        O.Expect('name ,', 'Yes|ERK Code BigInteger: ""|ERK Code BigInteger: ""|92035|[][0]');
        O.Expect('name "",7', 'Yes|ERK Code BigInteger: "",7|ERK Code BigInteger: "",7|92035|[][7]');
        O.Expect('name A,""', 'No|||0|');
        O.Expect('name A,7,', 'Yes|ERK Code BigInteger: A,7|ERK Code BigInteger: A,7|92035|[A][7]');
        O.Verify();
    end;

    [Test]
    procedure RecordId_EmptyValues_CodeDecimal()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'num A,2', '92036: A,2');
        Ev(O, 'num A,', '92036: A,');
        Ev(O, 'num ,2', '92036: ,2');
        Ev(O, 'num ,', '92036: ,');
        Ev(O, 'num "",2', '92036: "",2');
        Ev(O, 'num A,""', '92036: A,""');
        Ev(O, 'num A,2,', '92036: A,2,');
        Ev(O, 'name A,2', 'ERK Code Decimal: A,2');
        Ev(O, 'name A,', 'ERK Code Decimal: A,');
        Ev(O, 'name ,2', 'ERK Code Decimal: ,2');
        Ev(O, 'name ,', 'ERK Code Decimal: ,');
        Ev(O, 'name "",2', 'ERK Code Decimal: "",2');
        Ev(O, 'name A,""', 'ERK Code Decimal: A,""');
        Ev(O, 'name A,2,', 'ERK Code Decimal: A,2,');
        O.Expect('num A,2', 'Yes|ERK Code Decimal: A,2|ERK Code Decimal: A,2|92036|[A][2]');
        O.Expect('num A,', 'Yes|ERK Code Decimal: A|ERK Code Decimal: A|92036|[A][0]');
        O.Expect('num ,2', 'Yes|ERK Code Decimal: "",2|ERK Code Decimal: "",2|92036|[][2]');
        O.Expect('num ,', 'Yes|ERK Code Decimal: ""|ERK Code Decimal: ""|92036|[][0]');
        O.Expect('num "",2', 'Yes|ERK Code Decimal: "",2|ERK Code Decimal: "",2|92036|[][2]');
        O.Expect('num A,""', 'No|||0|');
        O.Expect('num A,2,', 'Yes|ERK Code Decimal: A,2|ERK Code Decimal: A,2|92036|[A][2]');
        O.Expect('name A,2', 'Yes|ERK Code Decimal: A,2|ERK Code Decimal: A,2|92036|[A][2]');
        O.Expect('name A,', 'Yes|ERK Code Decimal: A|ERK Code Decimal: A|92036|[A][0]');
        O.Expect('name ,2', 'Yes|ERK Code Decimal: "",2|ERK Code Decimal: "",2|92036|[][2]');
        O.Expect('name ,', 'Yes|ERK Code Decimal: ""|ERK Code Decimal: ""|92036|[][0]');
        O.Expect('name "",2', 'Yes|ERK Code Decimal: "",2|ERK Code Decimal: "",2|92036|[][2]');
        O.Expect('name A,""', 'No|||0|');
        O.Expect('name A,2,', 'Yes|ERK Code Decimal: A,2|ERK Code Decimal: A,2|92036|[A][2]');
        O.Verify();
    end;

    [Test]
    procedure RecordId_EmptyValues_CodeOption()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'num A,Beta', '92037: A,Beta');
        Ev(O, 'num A,', '92037: A,');
        Ev(O, 'num ,Beta', '92037: ,Beta');
        Ev(O, 'num ,', '92037: ,');
        Ev(O, 'num "",Beta', '92037: "",Beta');
        Ev(O, 'num A,""', '92037: A,""');
        Ev(O, 'num A,Beta,', '92037: A,Beta,');
        Ev(O, 'name A,Beta', 'ERK Code Option: A,Beta');
        Ev(O, 'name A,', 'ERK Code Option: A,');
        Ev(O, 'name ,Beta', 'ERK Code Option: ,Beta');
        Ev(O, 'name ,', 'ERK Code Option: ,');
        Ev(O, 'name "",Beta', 'ERK Code Option: "",Beta');
        Ev(O, 'name A,""', 'ERK Code Option: A,""');
        Ev(O, 'name A,Beta,', 'ERK Code Option: A,Beta,');
        O.Expect('num A,Beta', 'Yes|ERK Code Option: A,Beta|ERK Code Option: A,1|92037|[A][1]');
        O.Expect('num A,', 'Yes|ERK Code Option: A|ERK Code Option: A|92037|[A][0]');
        O.Expect('num ,Beta', 'Yes|ERK Code Option: "",Beta|ERK Code Option: "",1|92037|[][1]');
        O.Expect('num ,', 'Yes|ERK Code Option: ""|ERK Code Option: ""|92037|[][0]');
        O.Expect('num "",Beta', 'Yes|ERK Code Option: "",Beta|ERK Code Option: "",1|92037|[][1]');
        O.Expect('num A,""', 'No|||0|');
        O.Expect('num A,Beta,', 'Yes|ERK Code Option: A,Beta|ERK Code Option: A,1|92037|[A][1]');
        O.Expect('name A,Beta', 'Yes|ERK Code Option: A,Beta|ERK Code Option: A,1|92037|[A][1]');
        O.Expect('name A,', 'Yes|ERK Code Option: A|ERK Code Option: A|92037|[A][0]');
        O.Expect('name ,Beta', 'Yes|ERK Code Option: "",Beta|ERK Code Option: "",1|92037|[][1]');
        O.Expect('name ,', 'Yes|ERK Code Option: ""|ERK Code Option: ""|92037|[][0]');
        O.Expect('name "",Beta', 'Yes|ERK Code Option: "",Beta|ERK Code Option: "",1|92037|[][1]');
        O.Expect('name A,""', 'No|||0|');
        O.Expect('name A,Beta,', 'Yes|ERK Code Option: A,Beta|ERK Code Option: A,1|92037|[A][1]');
        O.Verify();
    end;

    [Test]
    procedure RecordId_EmptyValues_CodeEnum()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'num A,Beta', '92038: A,Beta');
        Ev(O, 'num A,', '92038: A,');
        Ev(O, 'num ,Beta', '92038: ,Beta');
        Ev(O, 'num ,', '92038: ,');
        Ev(O, 'num "",Beta', '92038: "",Beta');
        Ev(O, 'num A,""', '92038: A,""');
        Ev(O, 'num A,Beta,', '92038: A,Beta,');
        Ev(O, 'name A,Beta', 'ERK Code Enum: A,Beta');
        Ev(O, 'name A,', 'ERK Code Enum: A,');
        Ev(O, 'name ,Beta', 'ERK Code Enum: ,Beta');
        Ev(O, 'name ,', 'ERK Code Enum: ,');
        Ev(O, 'name "",Beta', 'ERK Code Enum: "",Beta');
        Ev(O, 'name A,""', 'ERK Code Enum: A,""');
        Ev(O, 'name A,Beta,', 'ERK Code Enum: A,Beta,');
        O.Expect('num A,Beta', 'Yes|ERK Code Enum: A,Beta|ERK Code Enum: A,1|92038|[A][1]');
        O.Expect('num A,', 'Yes|ERK Code Enum: A|ERK Code Enum: A|92038|[A][0]');
        O.Expect('num ,Beta', 'Yes|ERK Code Enum: "",Beta|ERK Code Enum: "",1|92038|[][1]');
        O.Expect('num ,', 'Yes|ERK Code Enum: ""|ERK Code Enum: ""|92038|[][0]');
        O.Expect('num "",Beta', 'Yes|ERK Code Enum: "",Beta|ERK Code Enum: "",1|92038|[][1]');
        O.Expect('num A,""', 'No|||0|');
        O.Expect('num A,Beta,', 'Yes|ERK Code Enum: A,Beta|ERK Code Enum: A,1|92038|[A][1]');
        O.Expect('name A,Beta', 'Yes|ERK Code Enum: A,Beta|ERK Code Enum: A,1|92038|[A][1]');
        O.Expect('name A,', 'Yes|ERK Code Enum: A|ERK Code Enum: A|92038|[A][0]');
        O.Expect('name ,Beta', 'Yes|ERK Code Enum: "",Beta|ERK Code Enum: "",1|92038|[][1]');
        O.Expect('name ,', 'Yes|ERK Code Enum: ""|ERK Code Enum: ""|92038|[][0]');
        O.Expect('name "",Beta', 'Yes|ERK Code Enum: "",Beta|ERK Code Enum: "",1|92038|[][1]');
        O.Expect('name A,""', 'No|||0|');
        O.Expect('name A,Beta,', 'Yes|ERK Code Enum: A,Beta|ERK Code Enum: A,1|92038|[A][1]');
        O.Verify();
    end;

    [Test]
    procedure RecordId_EmptyValues_CodeBoolean()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'num A,Yes', '92039: A,Yes');
        Ev(O, 'num A,', '92039: A,');
        Ev(O, 'num ,Yes', '92039: ,Yes');
        Ev(O, 'num ,', '92039: ,');
        Ev(O, 'num "",Yes', '92039: "",Yes');
        Ev(O, 'num A,""', '92039: A,""');
        Ev(O, 'num A,Yes,', '92039: A,Yes,');
        Ev(O, 'name A,Yes', 'ERK Code Boolean: A,Yes');
        Ev(O, 'name A,', 'ERK Code Boolean: A,');
        Ev(O, 'name ,Yes', 'ERK Code Boolean: ,Yes');
        Ev(O, 'name ,', 'ERK Code Boolean: ,');
        Ev(O, 'name "",Yes', 'ERK Code Boolean: "",Yes');
        Ev(O, 'name A,""', 'ERK Code Boolean: A,""');
        Ev(O, 'name A,Yes,', 'ERK Code Boolean: A,Yes,');
        O.Expect('num A,Yes', 'Yes|ERK Code Boolean: A,Yes|ERK Code Boolean: A,true|92039|[A][true]');
        O.Expect('num A,', 'Yes|ERK Code Boolean: A|ERK Code Boolean: A|92039|[A][false]');
        O.Expect('num ,Yes', 'Yes|ERK Code Boolean: "",Yes|ERK Code Boolean: "",true|92039|[][true]');
        O.Expect('num ,', 'Yes|ERK Code Boolean: ""|ERK Code Boolean: ""|92039|[][false]');
        O.Expect('num "",Yes', 'Yes|ERK Code Boolean: "",Yes|ERK Code Boolean: "",true|92039|[][true]');
        O.Expect('num A,""', 'No|||0|');
        O.Expect('num A,Yes,', 'Yes|ERK Code Boolean: A,Yes|ERK Code Boolean: A,true|92039|[A][true]');
        O.Expect('name A,Yes', 'Yes|ERK Code Boolean: A,Yes|ERK Code Boolean: A,true|92039|[A][true]');
        O.Expect('name A,', 'Yes|ERK Code Boolean: A|ERK Code Boolean: A|92039|[A][false]');
        O.Expect('name ,Yes', 'Yes|ERK Code Boolean: "",Yes|ERK Code Boolean: "",true|92039|[][true]');
        O.Expect('name ,', 'Yes|ERK Code Boolean: ""|ERK Code Boolean: ""|92039|[][false]');
        O.Expect('name "",Yes', 'Yes|ERK Code Boolean: "",Yes|ERK Code Boolean: "",true|92039|[][true]');
        O.Expect('name A,""', 'No|||0|');
        O.Expect('name A,Yes,', 'Yes|ERK Code Boolean: A,Yes|ERK Code Boolean: A,true|92039|[A][true]');
        O.Verify();
    end;

    [Test]
    procedure RecordId_EmptyValues_CodeDate()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'num A,D', '92040: A,' + Format(DMY2Date(2, 1, 2024)));
        Ev(O, 'num A,', '92040: A,');
        Ev(O, 'num ,D', '92040: ,' + Format(DMY2Date(2, 1, 2024)));
        Ev(O, 'num ,', '92040: ,');
        Ev(O, 'num "",D', '92040: "",' + Format(DMY2Date(2, 1, 2024)));
        Ev(O, 'num A,""', '92040: A,""');
        Ev(O, 'num A,D,', '92040: A,' + Format(DMY2Date(2, 1, 2024)) + ',');
        Ev(O, 'name A,D', 'ERK Code Date: A,' + Format(DMY2Date(2, 1, 2024)));
        Ev(O, 'name A,', 'ERK Code Date: A,');
        Ev(O, 'name ,D', 'ERK Code Date: ,' + Format(DMY2Date(2, 1, 2024)));
        Ev(O, 'name ,', 'ERK Code Date: ,');
        Ev(O, 'name "",D', 'ERK Code Date: "",' + Format(DMY2Date(2, 1, 2024)));
        Ev(O, 'name A,""', 'ERK Code Date: A,""');
        Ev(O, 'name A,D,', 'ERK Code Date: A,' + Format(DMY2Date(2, 1, 2024)) + ',');
        O.Expect('num A,D', 'Yes|ERK Code Date: A,01/02/24|ERK Code Date: A,2024-01-02|92040|[A][2024-01-02]');
        O.Expect('num A,', 'Yes|ERK Code Date: A|ERK Code Date: A|92040|[A][]');
        O.Expect('num ,D', 'Yes|ERK Code Date: "",01/02/24|ERK Code Date: "",2024-01-02|92040|[][2024-01-02]');
        O.Expect('num ,', 'Yes|ERK Code Date: ""|ERK Code Date: ""|92040|[][]');
        O.Expect('num "",D', 'Yes|ERK Code Date: "",01/02/24|ERK Code Date: "",2024-01-02|92040|[][2024-01-02]');
        O.Expect('num A,""', 'Yes|ERK Code Date: A,""|ERK Code Date: A,""|92040|[A][]');
        O.Expect('num A,D,', 'Yes|ERK Code Date: A,01/02/24|ERK Code Date: A,2024-01-02|92040|[A][2024-01-02]');
        O.Expect('name A,D', 'Yes|ERK Code Date: A,01/02/24|ERK Code Date: A,2024-01-02|92040|[A][2024-01-02]');
        O.Expect('name A,', 'Yes|ERK Code Date: A|ERK Code Date: A|92040|[A][]');
        O.Expect('name ,D', 'Yes|ERK Code Date: "",01/02/24|ERK Code Date: "",2024-01-02|92040|[][2024-01-02]');
        O.Expect('name ,', 'Yes|ERK Code Date: ""|ERK Code Date: ""|92040|[][]');
        O.Expect('name "",D', 'Yes|ERK Code Date: "",01/02/24|ERK Code Date: "",2024-01-02|92040|[][2024-01-02]');
        O.Expect('name A,""', 'Yes|ERK Code Date: A,""|ERK Code Date: A,""|92040|[A][]');
        O.Expect('name A,D,', 'Yes|ERK Code Date: A,01/02/24|ERK Code Date: A,2024-01-02|92040|[A][2024-01-02]');
        O.Verify();
    end;

    [Test]
    procedure RecordId_EmptyValues_CodeTime()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'num A,T', '92041: A,' + Format(100000T));
        Ev(O, 'num A,', '92041: A,');
        Ev(O, 'num ,T', '92041: ,' + Format(100000T));
        Ev(O, 'num ,', '92041: ,');
        Ev(O, 'num "",T', '92041: "",' + Format(100000T));
        Ev(O, 'num A,""', '92041: A,""');
        Ev(O, 'num A,T,', '92041: A,' + Format(100000T) + ',');
        Ev(O, 'name A,T', 'ERK Code Time: A,' + Format(100000T));
        Ev(O, 'name A,', 'ERK Code Time: A,');
        Ev(O, 'name ,T', 'ERK Code Time: ,' + Format(100000T));
        Ev(O, 'name ,', 'ERK Code Time: ,');
        Ev(O, 'name "",T', 'ERK Code Time: "",' + Format(100000T));
        Ev(O, 'name A,""', 'ERK Code Time: A,""');
        Ev(O, 'name A,T,', 'ERK Code Time: A,' + Format(100000T) + ',');
        O.Expect('num A,T', 'Yes|ERK Code Time: A,10:00:00 AM|ERK Code Time: A,10:00:00|92041|[A][10:00:00]');
        O.Expect('num A,', 'Yes|ERK Code Time: A|ERK Code Time: A|92041|[A][]');
        O.Expect('num ,T', 'Yes|ERK Code Time: "",10:00:00 AM|ERK Code Time: "",10:00:00|92041|[][10:00:00]');
        O.Expect('num ,', 'Yes|ERK Code Time: ""|ERK Code Time: ""|92041|[][]');
        O.Expect('num "",T', 'Yes|ERK Code Time: "",10:00:00 AM|ERK Code Time: "",10:00:00|92041|[][10:00:00]');
        O.Expect('num A,""', 'Yes|ERK Code Time: A,""|ERK Code Time: A,""|92041|[A][]');
        O.Expect('num A,T,', 'Yes|ERK Code Time: A,10:00:00 AM|ERK Code Time: A,10:00:00|92041|[A][10:00:00]');
        O.Expect('name A,T', 'Yes|ERK Code Time: A,10:00:00 AM|ERK Code Time: A,10:00:00|92041|[A][10:00:00]');
        O.Expect('name A,', 'Yes|ERK Code Time: A|ERK Code Time: A|92041|[A][]');
        O.Expect('name ,T', 'Yes|ERK Code Time: "",10:00:00 AM|ERK Code Time: "",10:00:00|92041|[][10:00:00]');
        O.Expect('name ,', 'Yes|ERK Code Time: ""|ERK Code Time: ""|92041|[][]');
        O.Expect('name "",T', 'Yes|ERK Code Time: "",10:00:00 AM|ERK Code Time: "",10:00:00|92041|[][10:00:00]');
        O.Expect('name A,""', 'Yes|ERK Code Time: A,""|ERK Code Time: A,""|92041|[A][]');
        O.Expect('name A,T,', 'Yes|ERK Code Time: A,10:00:00 AM|ERK Code Time: A,10:00:00|92041|[A][10:00:00]');
        O.Verify();
    end;

    [Test]
    procedure RecordId_EmptyValues_CodeDateTime_ByNumber()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'num A,DT', '92042: A,' + Format(CreateDateTime(DMY2Date(2, 1, 2024), 100000T)));
        Ev(O, 'num A,', '92042: A,');
        Ev(O, 'num ,DT', '92042: ,' + Format(CreateDateTime(DMY2Date(2, 1, 2024), 100000T)));
        Ev(O, 'num ,', '92042: ,');
        Ev(O, 'num "",DT', '92042: "",' + Format(CreateDateTime(DMY2Date(2, 1, 2024), 100000T)));
        Ev(O, 'num A,""', '92042: A,""');
        Ev(O, 'num A,DT,', '92042: A,' + Format(CreateDateTime(DMY2Date(2, 1, 2024), 100000T)) + ',');
        O.Expect('num A,DT', 'Yes|ERK Code DateTime: A,01/02/24 10:00 AM|ERK Code DateTime: A,2024-01-02T10:00:00Z|92042|[A][2024-01-02T10:00:00Z]');
        O.Expect('num A,', 'Yes|ERK Code DateTime: A|ERK Code DateTime: A|92042|[A][]');
        O.Expect('num ,DT', 'Yes|ERK Code DateTime: "",01/02/24 10:00 AM|ERK Code DateTime: "",2024-01-02T10:00:00Z|92042|[][2024-01-02T10:00:00Z]');
        O.Expect('num ,', 'Yes|ERK Code DateTime: ""|ERK Code DateTime: ""|92042|[][]');
        O.Expect('num "",DT', 'Yes|ERK Code DateTime: "",01/02/24 10:00 AM|ERK Code DateTime: "",2024-01-02T10:00:00Z|92042|[][2024-01-02T10:00:00Z]');
        O.Expect('num A,""', 'Yes|ERK Code DateTime: A,""|ERK Code DateTime: A,""|92042|[A][]');
        O.Expect('num A,DT,', 'Yes|ERK Code DateTime: A,01/02/24 10:00 AM|ERK Code DateTime: A,2024-01-02T10:00:00Z|92042|[A][2024-01-02T10:00:00Z]');
        O.Verify();
    end;

    [Test]
    procedure RecordId_EmptyValues_CodeDateTime_ByName()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'name A,DT', 'ERK Code DateTime: A,' + Format(CreateDateTime(DMY2Date(2, 1, 2024), 100000T)));
        Ev(O, 'name A,', 'ERK Code DateTime: A,');
        Ev(O, 'name ,DT', 'ERK Code DateTime: ,' + Format(CreateDateTime(DMY2Date(2, 1, 2024), 100000T)));
        Ev(O, 'name ,', 'ERK Code DateTime: ,');
        Ev(O, 'name "",DT', 'ERK Code DateTime: "",' + Format(CreateDateTime(DMY2Date(2, 1, 2024), 100000T)));
        Ev(O, 'name A,""', 'ERK Code DateTime: A,""');
        Ev(O, 'name A,DT,', 'ERK Code DateTime: A,' + Format(CreateDateTime(DMY2Date(2, 1, 2024), 100000T)) + ',');
        O.Expect('name A,DT', 'Yes|ERK Code DateTime: A,01/02/24 10:00 AM|ERK Code DateTime: A,2024-01-02T10:00:00Z|92042|[A][2024-01-02T10:00:00Z]');
        O.Expect('name A,', 'Yes|ERK Code DateTime: A|ERK Code DateTime: A|92042|[A][]');
        O.Expect('name ,DT', 'Yes|ERK Code DateTime: "",01/02/24 10:00 AM|ERK Code DateTime: "",2024-01-02T10:00:00Z|92042|[][2024-01-02T10:00:00Z]');
        O.Expect('name ,', 'Yes|ERK Code DateTime: ""|ERK Code DateTime: ""|92042|[][]');
        O.Expect('name "",DT', 'Yes|ERK Code DateTime: "",01/02/24 10:00 AM|ERK Code DateTime: "",2024-01-02T10:00:00Z|92042|[][2024-01-02T10:00:00Z]');
        O.Expect('name A,""', 'Yes|ERK Code DateTime: A,""|ERK Code DateTime: A,""|92042|[A][]');
        O.Expect('name A,DT,', 'Yes|ERK Code DateTime: A,01/02/24 10:00 AM|ERK Code DateTime: A,2024-01-02T10:00:00Z|92042|[A][2024-01-02T10:00:00Z]');
        O.Verify();
    end;

    [Test]
    procedure RecordId_EmptyValues_CodeGuid_ByNumber()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'num A,G', '92043: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}');
        Ev(O, 'num A,', '92043: A,');
        Ev(O, 'num ,G', '92043: ,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}');
        Ev(O, 'num ,', '92043: ,');
        Ev(O, 'num "",G', '92043: "",{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}');
        Ev(O, 'num A,""', '92043: A,""');
        Ev(O, 'num A,G,', '92043: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},');
        O.Expect('num A,G', 'Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92043|[A][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]');
        O.Expect('num A,', 'Yes|ERK Code Guid: A|ERK Code Guid: A|92043|[A][{00000000-0000-0000-0000-000000000000}]');
        O.Expect('num ,G', 'Yes|ERK Code Guid: "",{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: "",{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92043|[][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]');
        O.Expect('num ,', 'Yes|ERK Code Guid: ""|ERK Code Guid: ""|92043|[][{00000000-0000-0000-0000-000000000000}]');
        O.Expect('num "",G', 'Yes|ERK Code Guid: "",{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: "",{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92043|[][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]');
        O.Expect('num A,""', 'No|||0|');
        O.Expect('num A,G,', 'Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92043|[A][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]');
        O.Verify();
    end;

    [Test]
    procedure RecordId_EmptyValues_CodeGuid_ByName()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'name A,G', 'ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}');
        Ev(O, 'name A,', 'ERK Code Guid: A,');
        Ev(O, 'name ,G', 'ERK Code Guid: ,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}');
        Ev(O, 'name ,', 'ERK Code Guid: ,');
        Ev(O, 'name "",G', 'ERK Code Guid: "",{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}');
        Ev(O, 'name A,""', 'ERK Code Guid: A,""');
        Ev(O, 'name A,G,', 'ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},');
        O.Expect('name A,G', 'Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92043|[A][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]');
        O.Expect('name A,', 'Yes|ERK Code Guid: A|ERK Code Guid: A|92043|[A][{00000000-0000-0000-0000-000000000000}]');
        O.Expect('name ,G', 'Yes|ERK Code Guid: "",{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: "",{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92043|[][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]');
        O.Expect('name ,', 'Yes|ERK Code Guid: ""|ERK Code Guid: ""|92043|[][{00000000-0000-0000-0000-000000000000}]');
        O.Expect('name "",G', 'Yes|ERK Code Guid: "",{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: "",{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92043|[][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]');
        O.Expect('name A,""', 'No|||0|');
        O.Expect('name A,G,', 'Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92043|[A][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]');
        O.Verify();
    end;

    [Test]
    procedure RecordId_EmptyValues_CodeCode()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'num A,A', '92044: A,A');
        Ev(O, 'num A,', '92044: A,');
        Ev(O, 'num ,A', '92044: ,A');
        Ev(O, 'num ,', '92044: ,');
        Ev(O, 'num "",A', '92044: "",A');
        Ev(O, 'num A,""', '92044: A,""');
        Ev(O, 'num A,A,', '92044: A,A,');
        Ev(O, 'name A,A', 'ERK Code Code: A,A');
        Ev(O, 'name A,', 'ERK Code Code: A,');
        Ev(O, 'name ,A', 'ERK Code Code: ,A');
        Ev(O, 'name ,', 'ERK Code Code: ,');
        Ev(O, 'name "",A', 'ERK Code Code: "",A');
        Ev(O, 'name A,""', 'ERK Code Code: A,""');
        Ev(O, 'name A,A,', 'ERK Code Code: A,A,');
        O.Expect('num A,A', 'Yes|ERK Code Code: A,A|ERK Code Code: A,A|92044|[A][A]');
        O.Expect('num A,', 'Yes|ERK Code Code: A|ERK Code Code: A|92044|[A][]');
        O.Expect('num ,A', 'Yes|ERK Code Code: "",A|ERK Code Code: "",A|92044|[][A]');
        O.Expect('num ,', 'Yes|ERK Code Code: ""|ERK Code Code: ""|92044|[][]');
        O.Expect('num "",A', 'Yes|ERK Code Code: "",A|ERK Code Code: "",A|92044|[][A]');
        O.Expect('num A,""', 'Yes|ERK Code Code: A,""|ERK Code Code: A,""|92044|[A][]');
        O.Expect('num A,A,', 'Yes|ERK Code Code: A,A|ERK Code Code: A,A|92044|[A][A]');
        O.Expect('name A,A', 'Yes|ERK Code Code: A,A|ERK Code Code: A,A|92044|[A][A]');
        O.Expect('name A,', 'Yes|ERK Code Code: A|ERK Code Code: A|92044|[A][]');
        O.Expect('name ,A', 'Yes|ERK Code Code: "",A|ERK Code Code: "",A|92044|[][A]');
        O.Expect('name ,', 'Yes|ERK Code Code: ""|ERK Code Code: ""|92044|[][]');
        O.Expect('name "",A', 'Yes|ERK Code Code: "",A|ERK Code Code: "",A|92044|[][A]');
        O.Expect('name A,""', 'Yes|ERK Code Code: A,""|ERK Code Code: A,""|92044|[A][]');
        O.Expect('name A,A,', 'Yes|ERK Code Code: A,A|ERK Code Code: A,A|92044|[A][A]');
        O.Verify();
    end;

    [Test]
    procedure RecordId_EmptyValues_CCI()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'num A,A,5', '92045: A,A,5');
        Ev(O, 'num A,A,', '92045: A,A,');
        Ev(O, 'num A,,5', '92045: A,,5');
        Ev(O, 'num A,,', '92045: A,,');
        Ev(O, 'num ,A,5', '92045: ,A,5');
        Ev(O, 'num ,A,', '92045: ,A,');
        Ev(O, 'num ,,5', '92045: ,,5');
        Ev(O, 'num ,,', '92045: ,,');
        Ev(O, 'num "",A,5', '92045: "",A,5');
        Ev(O, 'num A,"",5', '92045: A,"",5');
        Ev(O, 'num A,A,""', '92045: A,A,""');
        Ev(O, 'num A,A,5,', '92045: A,A,5,');
        Ev(O, 'name A,A,5', 'ERK CCI: A,A,5');
        Ev(O, 'name A,A,', 'ERK CCI: A,A,');
        Ev(O, 'name A,,5', 'ERK CCI: A,,5');
        Ev(O, 'name A,,', 'ERK CCI: A,,');
        Ev(O, 'name ,A,5', 'ERK CCI: ,A,5');
        Ev(O, 'name ,A,', 'ERK CCI: ,A,');
        Ev(O, 'name ,,5', 'ERK CCI: ,,5');
        Ev(O, 'name ,,', 'ERK CCI: ,,');
        Ev(O, 'name "",A,5', 'ERK CCI: "",A,5');
        Ev(O, 'name A,"",5', 'ERK CCI: A,"",5');
        Ev(O, 'name A,A,""', 'ERK CCI: A,A,""');
        Ev(O, 'name A,A,5,', 'ERK CCI: A,A,5,');
        O.Expect('num A,A,5', 'Yes|ERK CCI: A,A,5|ERK CCI: A,A,5|92045|[A][A][5]');
        O.Expect('num A,A,', 'Yes|ERK CCI: A,A|ERK CCI: A,A|92045|[A][A][0]');
        O.Expect('num A,,5', 'Yes|ERK CCI: A,"",5|ERK CCI: A,"",5|92045|[A][][5]');
        O.Expect('num A,,', 'Yes|ERK CCI: A,""|ERK CCI: A,""|92045|[A][][0]');
        O.Expect('num ,A,5', 'Yes|ERK CCI: "",A,5|ERK CCI: "",A,5|92045|[][A][5]');
        O.Expect('num ,A,', 'Yes|ERK CCI: "",A|ERK CCI: "",A|92045|[][A][0]');
        O.Expect('num ,,5', 'Yes|ERK CCI: "","",5|ERK CCI: "","",5|92045|[][][5]');
        O.Expect('num ,,', 'Yes|ERK CCI: "",""|ERK CCI: "",""|92045|[][][0]');
        O.Expect('num "",A,5', 'Yes|ERK CCI: "",A,5|ERK CCI: "",A,5|92045|[][A][5]');
        O.Expect('num A,"",5', 'Yes|ERK CCI: A,"",5|ERK CCI: A,"",5|92045|[A][][5]');
        O.Expect('num A,A,""', 'No|||0|');
        O.Expect('num A,A,5,', 'Yes|ERK CCI: A,A,5|ERK CCI: A,A,5|92045|[A][A][5]');
        O.Expect('name A,A,5', 'Yes|ERK CCI: A,A,5|ERK CCI: A,A,5|92045|[A][A][5]');
        O.Expect('name A,A,', 'Yes|ERK CCI: A,A|ERK CCI: A,A|92045|[A][A][0]');
        O.Expect('name A,,5', 'Yes|ERK CCI: A,"",5|ERK CCI: A,"",5|92045|[A][][5]');
        O.Expect('name A,,', 'Yes|ERK CCI: A,""|ERK CCI: A,""|92045|[A][][0]');
        O.Expect('name ,A,5', 'Yes|ERK CCI: "",A,5|ERK CCI: "",A,5|92045|[][A][5]');
        O.Expect('name ,A,', 'Yes|ERK CCI: "",A|ERK CCI: "",A|92045|[][A][0]');
        O.Expect('name ,,5', 'Yes|ERK CCI: "","",5|ERK CCI: "","",5|92045|[][][5]');
        O.Expect('name ,,', 'Yes|ERK CCI: "",""|ERK CCI: "",""|92045|[][][0]');
        O.Expect('name "",A,5', 'Yes|ERK CCI: "",A,5|ERK CCI: "",A,5|92045|[][A][5]');
        O.Expect('name A,"",5', 'Yes|ERK CCI: A,"",5|ERK CCI: A,"",5|92045|[A][][5]');
        O.Expect('name A,A,""', 'No|||0|');
        O.Expect('name A,A,5,', 'Yes|ERK CCI: A,A,5|ERK CCI: A,A,5|92045|[A][A][5]');
        O.Verify();
    end;

    [Test]
    procedure RecordId_EmptyValues_ICC()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'num 5,A,A', '92046: 5,A,A');
        Ev(O, 'num 5,A,', '92046: 5,A,');
        Ev(O, 'num 5,,A', '92046: 5,,A');
        Ev(O, 'num 5,,', '92046: 5,,');
        Ev(O, 'num ,A,A', '92046: ,A,A');
        Ev(O, 'num ,A,', '92046: ,A,');
        Ev(O, 'num ,,A', '92046: ,,A');
        Ev(O, 'num ,,', '92046: ,,');
        Ev(O, 'num "",A,A', '92046: "",A,A');
        Ev(O, 'num 5,"",A', '92046: 5,"",A');
        Ev(O, 'num 5,A,""', '92046: 5,A,""');
        Ev(O, 'num 5,A,A,', '92046: 5,A,A,');
        Ev(O, 'name 5,A,A', 'ERK ICC: 5,A,A');
        Ev(O, 'name 5,A,', 'ERK ICC: 5,A,');
        Ev(O, 'name 5,,A', 'ERK ICC: 5,,A');
        Ev(O, 'name 5,,', 'ERK ICC: 5,,');
        Ev(O, 'name ,A,A', 'ERK ICC: ,A,A');
        Ev(O, 'name ,A,', 'ERK ICC: ,A,');
        Ev(O, 'name ,,A', 'ERK ICC: ,,A');
        Ev(O, 'name ,,', 'ERK ICC: ,,');
        Ev(O, 'name "",A,A', 'ERK ICC: "",A,A');
        Ev(O, 'name 5,"",A', 'ERK ICC: 5,"",A');
        Ev(O, 'name 5,A,""', 'ERK ICC: 5,A,""');
        Ev(O, 'name 5,A,A,', 'ERK ICC: 5,A,A,');
        O.Expect('num 5,A,A', 'Yes|ERK ICC: 5,A,A|ERK ICC: 5,A,A|92046|[5][A][A]');
        O.Expect('num 5,A,', 'Yes|ERK ICC: 5,A|ERK ICC: 5,A|92046|[5][A][]');
        O.Expect('num 5,,A', 'Yes|ERK ICC: 5,"",A|ERK ICC: 5,"",A|92046|[5][][A]');
        O.Expect('num 5,,', 'Yes|ERK ICC: 5,""|ERK ICC: 5,""|92046|[5][][]');
        O.Expect('num ,A,A', 'No|||0|');
        O.Expect('num ,A,', 'No|||0|');
        O.Expect('num ,,A', 'No|||0|');
        O.Expect('num ,,', 'No|||0|');
        O.Expect('num "",A,A', 'No|||0|');
        O.Expect('num 5,"",A', 'Yes|ERK ICC: 5,"",A|ERK ICC: 5,"",A|92046|[5][][A]');
        O.Expect('num 5,A,""', 'Yes|ERK ICC: 5,A,""|ERK ICC: 5,A,""|92046|[5][A][]');
        O.Expect('num 5,A,A,', 'Yes|ERK ICC: 5,A,A|ERK ICC: 5,A,A|92046|[5][A][A]');
        O.Expect('name 5,A,A', 'Yes|ERK ICC: 5,A,A|ERK ICC: 5,A,A|92046|[5][A][A]');
        O.Expect('name 5,A,', 'Yes|ERK ICC: 5,A|ERK ICC: 5,A|92046|[5][A][]');
        O.Expect('name 5,,A', 'Yes|ERK ICC: 5,"",A|ERK ICC: 5,"",A|92046|[5][][A]');
        O.Expect('name 5,,', 'Yes|ERK ICC: 5,""|ERK ICC: 5,""|92046|[5][][]');
        O.Expect('name ,A,A', 'No|||0|');
        O.Expect('name ,A,', 'No|||0|');
        O.Expect('name ,,A', 'No|||0|');
        O.Expect('name ,,', 'No|||0|');
        O.Expect('name "",A,A', 'No|||0|');
        O.Expect('name 5,"",A', 'Yes|ERK ICC: 5,"",A|ERK ICC: 5,"",A|92046|[5][][A]');
        O.Expect('name 5,A,""', 'Yes|ERK ICC: 5,A,""|ERK ICC: 5,A,""|92046|[5][A][]');
        O.Expect('name 5,A,A,', 'Yes|ERK ICC: 5,A,A|ERK ICC: 5,A,A|92046|[5][A][A]');
        O.Verify();
    end;

    [Test]
    procedure RecordId_EmptyValues_CIC()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'num A,5,A', '92047: A,5,A');
        Ev(O, 'num A,5,', '92047: A,5,');
        Ev(O, 'num A,,A', '92047: A,,A');
        Ev(O, 'num A,,', '92047: A,,');
        Ev(O, 'num ,5,A', '92047: ,5,A');
        Ev(O, 'num ,5,', '92047: ,5,');
        Ev(O, 'num ,,A', '92047: ,,A');
        Ev(O, 'num ,,', '92047: ,,');
        Ev(O, 'num "",5,A', '92047: "",5,A');
        Ev(O, 'num A,"",A', '92047: A,"",A');
        Ev(O, 'num A,5,""', '92047: A,5,""');
        Ev(O, 'num A,5,A,', '92047: A,5,A,');
        Ev(O, 'name A,5,A', 'ERK CIC: A,5,A');
        Ev(O, 'name A,5,', 'ERK CIC: A,5,');
        Ev(O, 'name A,,A', 'ERK CIC: A,,A');
        Ev(O, 'name A,,', 'ERK CIC: A,,');
        Ev(O, 'name ,5,A', 'ERK CIC: ,5,A');
        Ev(O, 'name ,5,', 'ERK CIC: ,5,');
        Ev(O, 'name ,,A', 'ERK CIC: ,,A');
        Ev(O, 'name ,,', 'ERK CIC: ,,');
        Ev(O, 'name "",5,A', 'ERK CIC: "",5,A');
        Ev(O, 'name A,"",A', 'ERK CIC: A,"",A');
        Ev(O, 'name A,5,""', 'ERK CIC: A,5,""');
        Ev(O, 'name A,5,A,', 'ERK CIC: A,5,A,');
        O.Expect('num A,5,A', 'Yes|ERK CIC: A,5,A|ERK CIC: A,5,A|92047|[A][5][A]');
        O.Expect('num A,5,', 'Yes|ERK CIC: A,5|ERK CIC: A,5|92047|[A][5][]');
        O.Expect('num A,,A', 'No|||0|');
        O.Expect('num A,,', 'No|||0|');
        O.Expect('num ,5,A', 'Yes|ERK CIC: "",5,A|ERK CIC: "",5,A|92047|[][5][A]');
        O.Expect('num ,5,', 'Yes|ERK CIC: "",5|ERK CIC: "",5|92047|[][5][]');
        O.Expect('num ,,A', 'No|||0|');
        O.Expect('num ,,', 'No|||0|');
        O.Expect('num "",5,A', 'Yes|ERK CIC: "",5,A|ERK CIC: "",5,A|92047|[][5][A]');
        O.Expect('num A,"",A', 'No|||0|');
        O.Expect('num A,5,""', 'Yes|ERK CIC: A,5,""|ERK CIC: A,5,""|92047|[A][5][]');
        O.Expect('num A,5,A,', 'Yes|ERK CIC: A,5,A|ERK CIC: A,5,A|92047|[A][5][A]');
        O.Expect('name A,5,A', 'Yes|ERK CIC: A,5,A|ERK CIC: A,5,A|92047|[A][5][A]');
        O.Expect('name A,5,', 'Yes|ERK CIC: A,5|ERK CIC: A,5|92047|[A][5][]');
        O.Expect('name A,,A', 'No|||0|');
        O.Expect('name A,,', 'No|||0|');
        O.Expect('name ,5,A', 'Yes|ERK CIC: "",5,A|ERK CIC: "",5,A|92047|[][5][A]');
        O.Expect('name ,5,', 'Yes|ERK CIC: "",5|ERK CIC: "",5|92047|[][5][]');
        O.Expect('name ,,A', 'No|||0|');
        O.Expect('name ,,', 'No|||0|');
        O.Expect('name "",5,A', 'Yes|ERK CIC: "",5,A|ERK CIC: "",5,A|92047|[][5][A]');
        O.Expect('name A,"",A', 'No|||0|');
        O.Expect('name A,5,""', 'Yes|ERK CIC: A,5,""|ERK CIC: A,5,""|92047|[A][5][]');
        O.Expect('name A,5,A,', 'Yes|ERK CIC: A,5,A|ERK CIC: A,5,A|92047|[A][5][A]');
        O.Verify();
    end;

    [Test]
    procedure RecordId_EmptyValues_CICI_ByNumber()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'num A,5,A,5', '92048: A,5,A,5');
        Ev(O, 'num A,5,A,', '92048: A,5,A,');
        Ev(O, 'num A,5,,5', '92048: A,5,,5');
        Ev(O, 'num A,5,,', '92048: A,5,,');
        Ev(O, 'num A,,A,5', '92048: A,,A,5');
        Ev(O, 'num A,,A,', '92048: A,,A,');
        Ev(O, 'num A,,,5', '92048: A,,,5');
        Ev(O, 'num A,,,', '92048: A,,,');
        Ev(O, 'num ,5,A,5', '92048: ,5,A,5');
        Ev(O, 'num ,5,A,', '92048: ,5,A,');
        Ev(O, 'num ,5,,5', '92048: ,5,,5');
        Ev(O, 'num ,5,,', '92048: ,5,,');
        Ev(O, 'num ,,A,5', '92048: ,,A,5');
        Ev(O, 'num ,,A,', '92048: ,,A,');
        Ev(O, 'num ,,,5', '92048: ,,,5');
        Ev(O, 'num ,,,', '92048: ,,,');
        Ev(O, 'num "",5,A,5', '92048: "",5,A,5');
        Ev(O, 'num A,"",A,5', '92048: A,"",A,5');
        Ev(O, 'num A,5,"",5', '92048: A,5,"",5');
        Ev(O, 'num A,5,A,""', '92048: A,5,A,""');
        Ev(O, 'num A,5,A,5,', '92048: A,5,A,5,');
        O.Expect('num A,5,A,5', 'Yes|ERK CICI: A,5,A,5|ERK CICI: A,5,A,5|92048|[A][5][A][5]');
        O.Expect('num A,5,A,', 'Yes|ERK CICI: A,5,A|ERK CICI: A,5,A|92048|[A][5][A][0]');
        O.Expect('num A,5,,5', 'Yes|ERK CICI: A,5,"",5|ERK CICI: A,5,"",5|92048|[A][5][][5]');
        O.Expect('num A,5,,', 'Yes|ERK CICI: A,5,""|ERK CICI: A,5,""|92048|[A][5][][0]');
        O.Expect('num A,,A,5', 'No|||0|');
        O.Expect('num A,,A,', 'No|||0|');
        O.Expect('num A,,,5', 'No|||0|');
        O.Expect('num A,,,', 'No|||0|');
        O.Expect('num ,5,A,5', 'Yes|ERK CICI: "",5,A,5|ERK CICI: "",5,A,5|92048|[][5][A][5]');
        O.Expect('num ,5,A,', 'Yes|ERK CICI: "",5,A|ERK CICI: "",5,A|92048|[][5][A][0]');
        O.Expect('num ,5,,5', 'Yes|ERK CICI: "",5,"",5|ERK CICI: "",5,"",5|92048|[][5][][5]');
        O.Expect('num ,5,,', 'Yes|ERK CICI: "",5,""|ERK CICI: "",5,""|92048|[][5][][0]');
        O.Expect('num ,,A,5', 'No|||0|');
        O.Expect('num ,,A,', 'No|||0|');
        O.Expect('num ,,,5', 'No|||0|');
        O.Expect('num ,,,', 'No|||0|');
        O.Expect('num "",5,A,5', 'Yes|ERK CICI: "",5,A,5|ERK CICI: "",5,A,5|92048|[][5][A][5]');
        O.Expect('num A,"",A,5', 'No|||0|');
        O.Expect('num A,5,"",5', 'Yes|ERK CICI: A,5,"",5|ERK CICI: A,5,"",5|92048|[A][5][][5]');
        O.Expect('num A,5,A,""', 'No|||0|');
        O.Expect('num A,5,A,5,', 'Yes|ERK CICI: A,5,A,5|ERK CICI: A,5,A,5|92048|[A][5][A][5]');
        O.Verify();
    end;

    [Test]
    procedure RecordId_EmptyValues_CICI_ByName()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'name A,5,A,5', 'ERK CICI: A,5,A,5');
        Ev(O, 'name A,5,A,', 'ERK CICI: A,5,A,');
        Ev(O, 'name A,5,,5', 'ERK CICI: A,5,,5');
        Ev(O, 'name A,5,,', 'ERK CICI: A,5,,');
        Ev(O, 'name A,,A,5', 'ERK CICI: A,,A,5');
        Ev(O, 'name A,,A,', 'ERK CICI: A,,A,');
        Ev(O, 'name A,,,5', 'ERK CICI: A,,,5');
        Ev(O, 'name A,,,', 'ERK CICI: A,,,');
        Ev(O, 'name ,5,A,5', 'ERK CICI: ,5,A,5');
        Ev(O, 'name ,5,A,', 'ERK CICI: ,5,A,');
        Ev(O, 'name ,5,,5', 'ERK CICI: ,5,,5');
        Ev(O, 'name ,5,,', 'ERK CICI: ,5,,');
        Ev(O, 'name ,,A,5', 'ERK CICI: ,,A,5');
        Ev(O, 'name ,,A,', 'ERK CICI: ,,A,');
        Ev(O, 'name ,,,5', 'ERK CICI: ,,,5');
        Ev(O, 'name ,,,', 'ERK CICI: ,,,');
        Ev(O, 'name "",5,A,5', 'ERK CICI: "",5,A,5');
        Ev(O, 'name A,"",A,5', 'ERK CICI: A,"",A,5');
        Ev(O, 'name A,5,"",5', 'ERK CICI: A,5,"",5');
        Ev(O, 'name A,5,A,""', 'ERK CICI: A,5,A,""');
        Ev(O, 'name A,5,A,5,', 'ERK CICI: A,5,A,5,');
        O.Expect('name A,5,A,5', 'Yes|ERK CICI: A,5,A,5|ERK CICI: A,5,A,5|92048|[A][5][A][5]');
        O.Expect('name A,5,A,', 'Yes|ERK CICI: A,5,A|ERK CICI: A,5,A|92048|[A][5][A][0]');
        O.Expect('name A,5,,5', 'Yes|ERK CICI: A,5,"",5|ERK CICI: A,5,"",5|92048|[A][5][][5]');
        O.Expect('name A,5,,', 'Yes|ERK CICI: A,5,""|ERK CICI: A,5,""|92048|[A][5][][0]');
        O.Expect('name A,,A,5', 'No|||0|');
        O.Expect('name A,,A,', 'No|||0|');
        O.Expect('name A,,,5', 'No|||0|');
        O.Expect('name A,,,', 'No|||0|');
        O.Expect('name ,5,A,5', 'Yes|ERK CICI: "",5,A,5|ERK CICI: "",5,A,5|92048|[][5][A][5]');
        O.Expect('name ,5,A,', 'Yes|ERK CICI: "",5,A|ERK CICI: "",5,A|92048|[][5][A][0]');
        O.Expect('name ,5,,5', 'Yes|ERK CICI: "",5,"",5|ERK CICI: "",5,"",5|92048|[][5][][5]');
        O.Expect('name ,5,,', 'Yes|ERK CICI: "",5,""|ERK CICI: "",5,""|92048|[][5][][0]');
        O.Expect('name ,,A,5', 'No|||0|');
        O.Expect('name ,,A,', 'No|||0|');
        O.Expect('name ,,,5', 'No|||0|');
        O.Expect('name ,,,', 'No|||0|');
        O.Expect('name "",5,A,5', 'Yes|ERK CICI: "",5,A,5|ERK CICI: "",5,A,5|92048|[][5][A][5]');
        O.Expect('name A,"",A,5', 'No|||0|');
        O.Expect('name A,5,"",5', 'Yes|ERK CICI: A,5,"",5|ERK CICI: A,5,"",5|92048|[A][5][][5]');
        O.Expect('name A,5,A,""', 'No|||0|');
        O.Expect('name A,5,A,5,', 'Yes|ERK CICI: A,5,A,5|ERK CICI: A,5,A,5|92048|[A][5][A][5]');
        O.Verify();
    end;

    [Test]
    procedure RecordId_EmptyValues_ICIC_ByNumber()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'num 5,A,5,A', '92049: 5,A,5,A');
        Ev(O, 'num 5,A,5,', '92049: 5,A,5,');
        Ev(O, 'num 5,A,,A', '92049: 5,A,,A');
        Ev(O, 'num 5,A,,', '92049: 5,A,,');
        Ev(O, 'num 5,,5,A', '92049: 5,,5,A');
        Ev(O, 'num 5,,5,', '92049: 5,,5,');
        Ev(O, 'num 5,,,A', '92049: 5,,,A');
        Ev(O, 'num 5,,,', '92049: 5,,,');
        Ev(O, 'num ,A,5,A', '92049: ,A,5,A');
        Ev(O, 'num ,A,5,', '92049: ,A,5,');
        Ev(O, 'num ,A,,A', '92049: ,A,,A');
        Ev(O, 'num ,A,,', '92049: ,A,,');
        Ev(O, 'num ,,5,A', '92049: ,,5,A');
        Ev(O, 'num ,,5,', '92049: ,,5,');
        Ev(O, 'num ,,,A', '92049: ,,,A');
        Ev(O, 'num ,,,', '92049: ,,,');
        Ev(O, 'num "",A,5,A', '92049: "",A,5,A');
        Ev(O, 'num 5,"",5,A', '92049: 5,"",5,A');
        Ev(O, 'num 5,A,"",A', '92049: 5,A,"",A');
        Ev(O, 'num 5,A,5,""', '92049: 5,A,5,""');
        Ev(O, 'num 5,A,5,A,', '92049: 5,A,5,A,');
        O.Expect('num 5,A,5,A', 'Yes|ERK ICIC: 5,A,5,A|ERK ICIC: 5,A,5,A|92049|[5][A][5][A]');
        O.Expect('num 5,A,5,', 'Yes|ERK ICIC: 5,A,5|ERK ICIC: 5,A,5|92049|[5][A][5][]');
        O.Expect('num 5,A,,A', 'No|||0|');
        O.Expect('num 5,A,,', 'No|||0|');
        O.Expect('num 5,,5,A', 'Yes|ERK ICIC: 5,"",5,A|ERK ICIC: 5,"",5,A|92049|[5][][5][A]');
        O.Expect('num 5,,5,', 'Yes|ERK ICIC: 5,"",5|ERK ICIC: 5,"",5|92049|[5][][5][]');
        O.Expect('num 5,,,A', 'No|||0|');
        O.Expect('num 5,,,', 'No|||0|');
        O.Expect('num ,A,5,A', 'No|||0|');
        O.Expect('num ,A,5,', 'No|||0|');
        O.Expect('num ,A,,A', 'No|||0|');
        O.Expect('num ,A,,', 'No|||0|');
        O.Expect('num ,,5,A', 'No|||0|');
        O.Expect('num ,,5,', 'No|||0|');
        O.Expect('num ,,,A', 'No|||0|');
        O.Expect('num ,,,', 'No|||0|');
        O.Expect('num "",A,5,A', 'No|||0|');
        O.Expect('num 5,"",5,A', 'Yes|ERK ICIC: 5,"",5,A|ERK ICIC: 5,"",5,A|92049|[5][][5][A]');
        O.Expect('num 5,A,"",A', 'No|||0|');
        O.Expect('num 5,A,5,""', 'Yes|ERK ICIC: 5,A,5,""|ERK ICIC: 5,A,5,""|92049|[5][A][5][]');
        O.Expect('num 5,A,5,A,', 'Yes|ERK ICIC: 5,A,5,A|ERK ICIC: 5,A,5,A|92049|[5][A][5][A]');
        O.Verify();
    end;

    [Test]
    procedure RecordId_EmptyValues_ICIC_ByName()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'name 5,A,5,A', 'ERK ICIC: 5,A,5,A');
        Ev(O, 'name 5,A,5,', 'ERK ICIC: 5,A,5,');
        Ev(O, 'name 5,A,,A', 'ERK ICIC: 5,A,,A');
        Ev(O, 'name 5,A,,', 'ERK ICIC: 5,A,,');
        Ev(O, 'name 5,,5,A', 'ERK ICIC: 5,,5,A');
        Ev(O, 'name 5,,5,', 'ERK ICIC: 5,,5,');
        Ev(O, 'name 5,,,A', 'ERK ICIC: 5,,,A');
        Ev(O, 'name 5,,,', 'ERK ICIC: 5,,,');
        Ev(O, 'name ,A,5,A', 'ERK ICIC: ,A,5,A');
        Ev(O, 'name ,A,5,', 'ERK ICIC: ,A,5,');
        Ev(O, 'name ,A,,A', 'ERK ICIC: ,A,,A');
        Ev(O, 'name ,A,,', 'ERK ICIC: ,A,,');
        Ev(O, 'name ,,5,A', 'ERK ICIC: ,,5,A');
        Ev(O, 'name ,,5,', 'ERK ICIC: ,,5,');
        Ev(O, 'name ,,,A', 'ERK ICIC: ,,,A');
        Ev(O, 'name ,,,', 'ERK ICIC: ,,,');
        Ev(O, 'name "",A,5,A', 'ERK ICIC: "",A,5,A');
        Ev(O, 'name 5,"",5,A', 'ERK ICIC: 5,"",5,A');
        Ev(O, 'name 5,A,"",A', 'ERK ICIC: 5,A,"",A');
        Ev(O, 'name 5,A,5,""', 'ERK ICIC: 5,A,5,""');
        Ev(O, 'name 5,A,5,A,', 'ERK ICIC: 5,A,5,A,');
        O.Expect('name 5,A,5,A', 'Yes|ERK ICIC: 5,A,5,A|ERK ICIC: 5,A,5,A|92049|[5][A][5][A]');
        O.Expect('name 5,A,5,', 'Yes|ERK ICIC: 5,A,5|ERK ICIC: 5,A,5|92049|[5][A][5][]');
        O.Expect('name 5,A,,A', 'No|||0|');
        O.Expect('name 5,A,,', 'No|||0|');
        O.Expect('name 5,,5,A', 'Yes|ERK ICIC: 5,"",5,A|ERK ICIC: 5,"",5,A|92049|[5][][5][A]');
        O.Expect('name 5,,5,', 'Yes|ERK ICIC: 5,"",5|ERK ICIC: 5,"",5|92049|[5][][5][]');
        O.Expect('name 5,,,A', 'No|||0|');
        O.Expect('name 5,,,', 'No|||0|');
        O.Expect('name ,A,5,A', 'No|||0|');
        O.Expect('name ,A,5,', 'No|||0|');
        O.Expect('name ,A,,A', 'No|||0|');
        O.Expect('name ,A,,', 'No|||0|');
        O.Expect('name ,,5,A', 'No|||0|');
        O.Expect('name ,,5,', 'No|||0|');
        O.Expect('name ,,,A', 'No|||0|');
        O.Expect('name ,,,', 'No|||0|');
        O.Expect('name "",A,5,A', 'No|||0|');
        O.Expect('name 5,"",5,A', 'Yes|ERK ICIC: 5,"",5,A|ERK ICIC: 5,"",5,A|92049|[5][][5][A]');
        O.Expect('name 5,A,"",A', 'No|||0|');
        O.Expect('name 5,A,5,""', 'Yes|ERK ICIC: 5,A,5,""|ERK ICIC: 5,A,5,""|92049|[5][A][5][]');
        O.Expect('name 5,A,5,A,', 'Yes|ERK ICIC: 5,A,5,A|ERK ICIC: 5,A,5,A|92049|[5][A][5][A]');
        O.Verify();
    end;

    [Test]
    procedure RecordId_EmptyValues_DOGC_ByNumber()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'num D,Beta,G,A', '92050: ' + Format(DMY2Date(2, 1, 2024)) + ',Beta,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A');
        Ev(O, 'num D,Beta,G,', '92050: ' + Format(DMY2Date(2, 1, 2024)) + ',Beta,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},');
        Ev(O, 'num D,Beta,,A', '92050: ' + Format(DMY2Date(2, 1, 2024)) + ',Beta,,A');
        Ev(O, 'num D,Beta,,', '92050: ' + Format(DMY2Date(2, 1, 2024)) + ',Beta,,');
        Ev(O, 'num D,,G,A', '92050: ' + Format(DMY2Date(2, 1, 2024)) + ',,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A');
        Ev(O, 'num D,,G,', '92050: ' + Format(DMY2Date(2, 1, 2024)) + ',,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},');
        Ev(O, 'num D,,,A', '92050: ' + Format(DMY2Date(2, 1, 2024)) + ',,,A');
        Ev(O, 'num D,,,', '92050: ' + Format(DMY2Date(2, 1, 2024)) + ',,,');
        Ev(O, 'num ,Beta,G,A', '92050: ,Beta,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A');
        Ev(O, 'num ,Beta,G,', '92050: ,Beta,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},');
        Ev(O, 'num ,Beta,,A', '92050: ,Beta,,A');
        Ev(O, 'num ,Beta,,', '92050: ,Beta,,');
        Ev(O, 'num ,,G,A', '92050: ,,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A');
        Ev(O, 'num ,,G,', '92050: ,,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},');
        Ev(O, 'num ,,,A', '92050: ,,,A');
        Ev(O, 'num ,,,', '92050: ,,,');
        Ev(O, 'num "",Beta,G,A', '92050: "",Beta,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A');
        Ev(O, 'num D,"",G,A', '92050: ' + Format(DMY2Date(2, 1, 2024)) + ',"",{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A');
        Ev(O, 'num D,Beta,"",A', '92050: ' + Format(DMY2Date(2, 1, 2024)) + ',Beta,"",A');
        Ev(O, 'num D,Beta,G,""', '92050: ' + Format(DMY2Date(2, 1, 2024)) + ',Beta,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},""');
        Ev(O, 'num D,Beta,G,A,', '92050: ' + Format(DMY2Date(2, 1, 2024)) + ',Beta,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A,');
        O.Expect('num D,Beta,G,A', 'Yes|ERK DOGC: 01/02/24,Beta,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|ERK DOGC: 2024-01-02,1,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|92050|[2024-01-02][1][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][A]');
        O.Expect('num D,Beta,G,', 'Yes|ERK DOGC: 01/02/24,Beta,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK DOGC: 2024-01-02,1,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92050|[2024-01-02][1][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][]');
        O.Expect('num D,Beta,,A', 'No|||0|');
        O.Expect('num D,Beta,,', 'No|||0|');
        O.Expect('num D,,G,A', 'No|||0|');
        O.Expect('num D,,G,', 'No|||0|');
        O.Expect('num D,,,A', 'No|||0|');
        O.Expect('num D,,,', 'No|||0|');
        O.Expect('num ,Beta,G,A', 'Yes|ERK DOGC: "",Beta,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|ERK DOGC: "",1,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|92050|[][1][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][A]');
        O.Expect('num ,Beta,G,', 'Yes|ERK DOGC: "",Beta,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK DOGC: "",1,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92050|[][1][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][]');
        O.Expect('num ,Beta,,A', 'No|||0|');
        O.Expect('num ,Beta,,', 'No|||0|');
        O.Expect('num ,,G,A', 'No|||0|');
        O.Expect('num ,,G,', 'No|||0|');
        O.Expect('num ,,,A', 'No|||0|');
        O.Expect('num ,,,', 'No|||0|');
        O.Expect('num "",Beta,G,A', 'Yes|ERK DOGC: "",Beta,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|ERK DOGC: "",1,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|92050|[][1][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][A]');
        O.Expect('num D,"",G,A', 'No|||0|');
        O.Expect('num D,Beta,"",A', 'No|||0|');
        O.Expect('num D,Beta,G,""', 'Yes|ERK DOGC: 01/02/24,Beta,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},""|ERK DOGC: 2024-01-02,1,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},""|92050|[2024-01-02][1][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][]');
        O.Expect('num D,Beta,G,A,', 'Yes|ERK DOGC: 01/02/24,Beta,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|ERK DOGC: 2024-01-02,1,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|92050|[2024-01-02][1][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][A]');
        O.Verify();
    end;

    [Test]
    procedure RecordId_EmptyValues_DOGC_ByName()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'name D,Beta,G,A', 'ERK DOGC: ' + Format(DMY2Date(2, 1, 2024)) + ',Beta,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A');
        Ev(O, 'name D,Beta,G,', 'ERK DOGC: ' + Format(DMY2Date(2, 1, 2024)) + ',Beta,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},');
        Ev(O, 'name D,Beta,,A', 'ERK DOGC: ' + Format(DMY2Date(2, 1, 2024)) + ',Beta,,A');
        Ev(O, 'name D,Beta,,', 'ERK DOGC: ' + Format(DMY2Date(2, 1, 2024)) + ',Beta,,');
        Ev(O, 'name D,,G,A', 'ERK DOGC: ' + Format(DMY2Date(2, 1, 2024)) + ',,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A');
        Ev(O, 'name D,,G,', 'ERK DOGC: ' + Format(DMY2Date(2, 1, 2024)) + ',,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},');
        Ev(O, 'name D,,,A', 'ERK DOGC: ' + Format(DMY2Date(2, 1, 2024)) + ',,,A');
        Ev(O, 'name D,,,', 'ERK DOGC: ' + Format(DMY2Date(2, 1, 2024)) + ',,,');
        Ev(O, 'name ,Beta,G,A', 'ERK DOGC: ,Beta,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A');
        Ev(O, 'name ,Beta,G,', 'ERK DOGC: ,Beta,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},');
        Ev(O, 'name ,Beta,,A', 'ERK DOGC: ,Beta,,A');
        Ev(O, 'name ,Beta,,', 'ERK DOGC: ,Beta,,');
        Ev(O, 'name ,,G,A', 'ERK DOGC: ,,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A');
        Ev(O, 'name ,,G,', 'ERK DOGC: ,,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},');
        Ev(O, 'name ,,,A', 'ERK DOGC: ,,,A');
        Ev(O, 'name ,,,', 'ERK DOGC: ,,,');
        Ev(O, 'name "",Beta,G,A', 'ERK DOGC: "",Beta,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A');
        Ev(O, 'name D,"",G,A', 'ERK DOGC: ' + Format(DMY2Date(2, 1, 2024)) + ',"",{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A');
        Ev(O, 'name D,Beta,"",A', 'ERK DOGC: ' + Format(DMY2Date(2, 1, 2024)) + ',Beta,"",A');
        Ev(O, 'name D,Beta,G,""', 'ERK DOGC: ' + Format(DMY2Date(2, 1, 2024)) + ',Beta,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},""');
        Ev(O, 'name D,Beta,G,A,', 'ERK DOGC: ' + Format(DMY2Date(2, 1, 2024)) + ',Beta,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A,');
        O.Expect('name D,Beta,G,A', 'Yes|ERK DOGC: 01/02/24,Beta,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|ERK DOGC: 2024-01-02,1,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|92050|[2024-01-02][1][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][A]');
        O.Expect('name D,Beta,G,', 'Yes|ERK DOGC: 01/02/24,Beta,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK DOGC: 2024-01-02,1,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92050|[2024-01-02][1][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][]');
        O.Expect('name D,Beta,,A', 'No|||0|');
        O.Expect('name D,Beta,,', 'No|||0|');
        O.Expect('name D,,G,A', 'No|||0|');
        O.Expect('name D,,G,', 'No|||0|');
        O.Expect('name D,,,A', 'No|||0|');
        O.Expect('name D,,,', 'No|||0|');
        O.Expect('name ,Beta,G,A', 'Yes|ERK DOGC: "",Beta,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|ERK DOGC: "",1,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|92050|[][1][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][A]');
        O.Expect('name ,Beta,G,', 'Yes|ERK DOGC: "",Beta,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK DOGC: "",1,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92050|[][1][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][]');
        O.Expect('name ,Beta,,A', 'No|||0|');
        O.Expect('name ,Beta,,', 'No|||0|');
        O.Expect('name ,,G,A', 'No|||0|');
        O.Expect('name ,,G,', 'No|||0|');
        O.Expect('name ,,,A', 'No|||0|');
        O.Expect('name ,,,', 'No|||0|');
        O.Expect('name "",Beta,G,A', 'Yes|ERK DOGC: "",Beta,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|ERK DOGC: "",1,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|92050|[][1][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][A]');
        O.Expect('name D,"",G,A', 'No|||0|');
        O.Expect('name D,Beta,"",A', 'No|||0|');
        O.Expect('name D,Beta,G,""', 'Yes|ERK DOGC: 01/02/24,Beta,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},""|ERK DOGC: 2024-01-02,1,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},""|92050|[2024-01-02][1][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][]');
        O.Expect('name D,Beta,G,A,', 'Yes|ERK DOGC: 01/02/24,Beta,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|ERK DOGC: 2024-01-02,1,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|92050|[2024-01-02][1][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][A]');
        O.Verify();
    end;
}
