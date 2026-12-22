// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-evaluate-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); tables 92010-92050 and enum 92010 (EvaluateRecordIdEmptyKeyValues.al); own tables 92056-92060
// Probe: written against BC 27.5, 28.5 and 29.0 (standalone app observed locally on all three); every literal asserted below is what BC produced.
// Facts: Evaluate(RecordId, '<table>: <key>') with the usual literal forms, a rejected value, an empty, a quoted empty and a quoted blank value of
//   Integer, BigInteger, Decimal, Option, Enum, Boolean, Date, Time, DateTime and Guid key fields, in a one-field key, before a Code field and
//   after a Code field, by table number and by table name. Each row: the result used (Format(R), Format(R, 0, 9), TableNo, key values, last
//   error), the result used on an R that held another RecordId, the statement in a TryFunction, and Evaluate(R, Txt, 9). Also Option keys with
//   OptionCaptionML, OptionCaption and a blank member, Integer-Integer and Integer-Integer-Code keys. Codeunit "ERK Value Forms AssertError":
//   every rejected row once more under asserterror (code, text, Format(R) after). Runner PR 10155, review round 1 (H1, H6, H7).
// Results: a rejected key text leaves R unchanged (a fresh R stays empty, an R that held 'ERK Code: P' keeps it) in every form; an empty value
//   of Integer, BigInteger, Decimal, Boolean, Guid, Option and Enum is rejected, of Date, Time and DateTime accepted as the empty value; format
//   number 9 rejects the forms that are not XML (Boolean No, Time 10:00, Decimal "1,000", ...).
// BC versions: 27, 28, 29

table 92056 "ERK Option CaptionML"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; F1; Option) { OptionMembers = Alpha,Beta; OptionCaptionML = ENU = 'First,Second'; }
    }
    keys { key(PK; F1) { Clustered = true; } }
}

table 92057 "ERK Option Caption"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; F1; Option) { OptionMembers = Alpha,Beta; OptionCaption = 'First,Second'; }
    }
    keys { key(PK; F1) { Clustered = true; } }
}

table 92058 "ERK Option Blank"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; F1; Option) { OptionMembers = " ",Alpha,Beta; }
    }
    keys { key(PK; F1) { Clustered = true; } }
}

table 92059 "ERK Integer Integer"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; F1; Integer) { }
        field(2; F2; Integer) { }
    }
    keys { key(PK; F1, F2) { Clustered = true; } }
}

table 92060 "ERK Integer Integer Code"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; F1; Integer) { }
        field(2; F2; Integer) { }
        field(3; F3; Code[20]) { }
    }
    keys { key(PK; F1, F2, F3) { Clustered = true; } }
}

codeunit 92061 "ERK Value Forms"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // One key text, five forms: the result used on a fresh R (result, Format(R), Format(R, 0, 9), TableNo, key values, last error code:text);
    // the result used on an R that held 'ERK Code: P' (result, Format(R)); the statement inside a TryFunction on an R that held 'ERK Code: P'
    // (ok or err, Format(R), last error); and Evaluate(R, Txt, 9) with the result used on a fresh R.
    local procedure Row(var O: Codeunit "Probe Observer"; Name: Text; Txt: Text)
    var
        R: RecordId;
        Ok: Boolean;
        E: Text;
        Res: Text;
    begin
        Clear(R);
        ClearLastError();
        Ok := Evaluate(R, Txt);
        E := LastErr();
        Res := 'used=' + Format(Ok) + '|' + Format(R) + '|' + Format(R, 0, 9) + '|' + Format(R.TableNo()) + '|' + KeyValues(R) + '|' + E;
        Evaluate(R, 'ERK Code: P');
        ClearLastError();
        Ok := Evaluate(R, Txt);
        Res += ' prior=' + Format(Ok) + '|' + Format(R);
        Evaluate(R, 'ERK Code: P');
        ClearLastError();
        if TryStmt(Txt, R) then
            Res += ' stmt=ok|' + Format(R)
        else begin
            E := LastErr();
            Res += ' stmt=err|' + Format(R) + '|' + E;
        end;
        Clear(R);
        ClearLastError();
        Ok := Evaluate(R, Txt, 9);
        E := LastErr();
        Res += ' xml=' + Format(Ok) + '|' + Format(R) + '|' + Format(R, 0, 9) + '|' + KeyValues(R) + '|' + E;
        O.Observe(Name, Res);
    end;

    [TryFunction]
    local procedure TryStmt(Txt: Text; var R: RecordId)
    begin
        Evaluate(R, Txt);
    end;

    // The key values of R.GetRecord(): Format(value, 0, 9) of each key field, in brackets.
    local procedure KeyValues(R: RecordId): Text
    var
        RR: RecordRef;
        KR: KeyRef;
        i: Integer;
        T: Text;
    begin
        if R.TableNo() = 0 then
            exit('');
        if not TryGetRecord(R, RR) then
            exit('getrecord failed');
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

    local procedure LastErr(): Text
    begin
        exit(GetLastErrorCode() + ':' + GetLastErrorText());
    end;

    [Test]
    procedure RecordId_ValueForms_Integer_One()
    var
        O: Codeunit "Probe Observer";
    begin
        Row(O, 'num -7', '92012: -7');
        Row(O, 'num +5', '92012: +5');
        Row(O, 'num 1.5', '92012: 1.5');
        Row(O, 'num "5"', '92012: "5"');
        Row(O, 'num abc', '92012: abc');
        Row(O, 'num <empty>', '92012: ');
        Row(O, 'num ""', '92012: ""');
        Row(O, 'num " "', '92012: " "');
        Row(O, 'name -7', 'ERK Integer: -7');
        Row(O, 'name +5', 'ERK Integer: +5');
        Row(O, 'name 1.5', 'ERK Integer: 1.5');
        Row(O, 'name "5"', 'ERK Integer: "5"');
        Row(O, 'name abc', 'ERK Integer: abc');
        Row(O, 'name <empty>', 'ERK Integer: ');
        Row(O, 'name ""', 'ERK Integer: ""');
        Row(O, 'name " "', 'ERK Integer: " "');
        O.Expect('num -7', 'used=Yes|ERK Integer: -7|ERK Integer: -7|92012|[-7]|: prior=Yes|ERK Integer: -7 stmt=ok|ERK Integer: -7 xml=Yes|ERK Integer: -7|ERK Integer: -7|[-7]|:');
        O.Expect('num +5', 'used=Yes|ERK Integer: 5|ERK Integer: 5|92012|[5]|: prior=Yes|ERK Integer: 5 stmt=ok|ERK Integer: 5 xml=Yes|ERK Integer: 5|ERK Integer: 5|[5]|:');
        O.Expect('num 1.5', 'used=No|||0||Evaluate:The value "1.5" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "1.5" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "1.5" can''t be evaluated into type Integer.');
        O.Expect('num "5"', 'used=Yes|ERK Integer: 5|ERK Integer: 5|92012|[5]|: prior=Yes|ERK Integer: 5 stmt=ok|ERK Integer: 5 xml=Yes|ERK Integer: 5|ERK Integer: 5|[5]|:');
        O.Expect('num abc', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Integer.');
        O.Expect('num <empty>', 'used=Yes|ERK Integer|ERK Integer|92012|[0]|: prior=Yes|ERK Integer stmt=ok|ERK Integer xml=Yes|ERK Integer|ERK Integer|[0]|:');
        O.Expect('num ""', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num " "', 'used=No|||0||Evaluate:The value " " can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value " " can''t be evaluated into type Integer. xml=No||||Evaluate:The value " " can''t be evaluated into type Integer.');
        O.Expect('name -7', 'used=Yes|ERK Integer: -7|ERK Integer: -7|92012|[-7]|: prior=Yes|ERK Integer: -7 stmt=ok|ERK Integer: -7 xml=Yes|ERK Integer: -7|ERK Integer: -7|[-7]|:');
        O.Expect('name +5', 'used=Yes|ERK Integer: 5|ERK Integer: 5|92012|[5]|: prior=Yes|ERK Integer: 5 stmt=ok|ERK Integer: 5 xml=Yes|ERK Integer: 5|ERK Integer: 5|[5]|:');
        O.Expect('name 1.5', 'used=No|||0||Evaluate:The value "1.5" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "1.5" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "1.5" can''t be evaluated into type Integer.');
        O.Expect('name "5"', 'used=Yes|ERK Integer: 5|ERK Integer: 5|92012|[5]|: prior=Yes|ERK Integer: 5 stmt=ok|ERK Integer: 5 xml=Yes|ERK Integer: 5|ERK Integer: 5|[5]|:');
        O.Expect('name abc', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Integer.');
        O.Expect('name <empty>', 'used=Yes|ERK Integer|ERK Integer|92012|[0]|: prior=Yes|ERK Integer stmt=ok|ERK Integer xml=Yes|ERK Integer|ERK Integer|[0]|:');
        O.Expect('name ""', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name " "', 'used=No|||0||Evaluate:The value " " can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value " " can''t be evaluated into type Integer. xml=No||||Evaluate:The value " " can''t be evaluated into type Integer.');
        O.Verify();
    end;







    [Test]
    procedure RecordId_ValueForms_Integer_Before()
    var
        O: Codeunit "Probe Observer";
    begin
        Row(O, 'num -7,A', '92023: -7,A');
        Row(O, 'num +5,A', '92023: +5,A');
        Row(O, 'num 1.5,A', '92023: 1.5,A');
        Row(O, 'num "5",A', '92023: "5",A');
        Row(O, 'num abc,A', '92023: abc,A');
        Row(O, 'num ,A', '92023: ,A');
        Row(O, 'num "",A', '92023: "",A');
        Row(O, 'num " ",A', '92023: " ",A');
        Row(O, 'name -7,A', 'ERK Integer Code: -7,A');
        Row(O, 'name +5,A', 'ERK Integer Code: +5,A');
        Row(O, 'name 1.5,A', 'ERK Integer Code: 1.5,A');
        Row(O, 'name "5",A', 'ERK Integer Code: "5",A');
        Row(O, 'name abc,A', 'ERK Integer Code: abc,A');
        Row(O, 'name ,A', 'ERK Integer Code: ,A');
        Row(O, 'name "",A', 'ERK Integer Code: "",A');
        Row(O, 'name " ",A', 'ERK Integer Code: " ",A');
        O.Expect('num -7,A', 'used=Yes|ERK Integer Code: -7,A|ERK Integer Code: -7,A|92023|[-7][A]|: prior=Yes|ERK Integer Code: -7,A stmt=ok|ERK Integer Code: -7,A xml=Yes|ERK Integer Code: -7,A|ERK Integer Code: -7,A|[-7][A]|:');
        O.Expect('num +5,A', 'used=Yes|ERK Integer Code: 5,A|ERK Integer Code: 5,A|92023|[5][A]|: prior=Yes|ERK Integer Code: 5,A stmt=ok|ERK Integer Code: 5,A xml=Yes|ERK Integer Code: 5,A|ERK Integer Code: 5,A|[5][A]|:');
        O.Expect('num 1.5,A', 'used=No|||0||Evaluate:The value "1.5" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "1.5" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "1.5" can''t be evaluated into type Integer.');
        O.Expect('num "5",A', 'used=Yes|ERK Integer Code: 5,A|ERK Integer Code: 5,A|92023|[5][A]|: prior=Yes|ERK Integer Code: 5,A stmt=ok|ERK Integer Code: 5,A xml=Yes|ERK Integer Code: 5,A|ERK Integer Code: 5,A|[5][A]|:');
        O.Expect('num abc,A', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Integer.');
        O.Expect('num ,A', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num "",A', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num " ",A', 'used=No|||0||Evaluate:The value " " can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value " " can''t be evaluated into type Integer. xml=No||||Evaluate:The value " " can''t be evaluated into type Integer.');
        O.Expect('name -7,A', 'used=Yes|ERK Integer Code: -7,A|ERK Integer Code: -7,A|92023|[-7][A]|: prior=Yes|ERK Integer Code: -7,A stmt=ok|ERK Integer Code: -7,A xml=Yes|ERK Integer Code: -7,A|ERK Integer Code: -7,A|[-7][A]|:');
        O.Expect('name +5,A', 'used=Yes|ERK Integer Code: 5,A|ERK Integer Code: 5,A|92023|[5][A]|: prior=Yes|ERK Integer Code: 5,A stmt=ok|ERK Integer Code: 5,A xml=Yes|ERK Integer Code: 5,A|ERK Integer Code: 5,A|[5][A]|:');
        O.Expect('name 1.5,A', 'used=No|||0||Evaluate:The value "1.5" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "1.5" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "1.5" can''t be evaluated into type Integer.');
        O.Expect('name "5",A', 'used=Yes|ERK Integer Code: 5,A|ERK Integer Code: 5,A|92023|[5][A]|: prior=Yes|ERK Integer Code: 5,A stmt=ok|ERK Integer Code: 5,A xml=Yes|ERK Integer Code: 5,A|ERK Integer Code: 5,A|[5][A]|:');
        O.Expect('name abc,A', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Integer.');
        O.Expect('name ,A', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name "",A', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name " ",A', 'used=No|||0||Evaluate:The value " " can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value " " can''t be evaluated into type Integer. xml=No||||Evaluate:The value " " can''t be evaluated into type Integer.');
        O.Verify();
    end;







    [Test]
    procedure RecordId_ValueForms_Integer_After()
    var
        O: Codeunit "Probe Observer";
    begin
        Row(O, 'num A,-7', '92034: A,-7');
        Row(O, 'num A,+5', '92034: A,+5');
        Row(O, 'num A,1.5', '92034: A,1.5');
        Row(O, 'num A,"5"', '92034: A,"5"');
        Row(O, 'num A,abc', '92034: A,abc');
        Row(O, 'num A,', '92034: A,');
        Row(O, 'num A,""', '92034: A,""');
        Row(O, 'num A," "', '92034: A," "');
        Row(O, 'name A,-7', 'ERK Code Integer: A,-7');
        Row(O, 'name A,+5', 'ERK Code Integer: A,+5');
        Row(O, 'name A,1.5', 'ERK Code Integer: A,1.5');
        Row(O, 'name A,"5"', 'ERK Code Integer: A,"5"');
        Row(O, 'name A,abc', 'ERK Code Integer: A,abc');
        Row(O, 'name A,', 'ERK Code Integer: A,');
        Row(O, 'name A,""', 'ERK Code Integer: A,""');
        Row(O, 'name A," "', 'ERK Code Integer: A," "');
        O.Expect('num A,-7', 'used=Yes|ERK Code Integer: A,-7|ERK Code Integer: A,-7|92034|[A][-7]|: prior=Yes|ERK Code Integer: A,-7 stmt=ok|ERK Code Integer: A,-7 xml=Yes|ERK Code Integer: A,-7|ERK Code Integer: A,-7|[A][-7]|:');
        O.Expect('num A,+5', 'used=Yes|ERK Code Integer: A,5|ERK Code Integer: A,5|92034|[A][5]|: prior=Yes|ERK Code Integer: A,5 stmt=ok|ERK Code Integer: A,5 xml=Yes|ERK Code Integer: A,5|ERK Code Integer: A,5|[A][5]|:');
        O.Expect('num A,1.5', 'used=No|||0||Evaluate:The value "1.5" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "1.5" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "1.5" can''t be evaluated into type Integer.');
        O.Expect('num A,"5"', 'used=Yes|ERK Code Integer: A,5|ERK Code Integer: A,5|92034|[A][5]|: prior=Yes|ERK Code Integer: A,5 stmt=ok|ERK Code Integer: A,5 xml=Yes|ERK Code Integer: A,5|ERK Code Integer: A,5|[A][5]|:');
        O.Expect('num A,abc', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Integer.');
        O.Expect('num A,', 'used=Yes|ERK Code Integer: A|ERK Code Integer: A|92034|[A][0]|: prior=Yes|ERK Code Integer: A stmt=ok|ERK Code Integer: A xml=Yes|ERK Code Integer: A|ERK Code Integer: A|[A][0]|:');
        O.Expect('num A,""', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num A," "', 'used=No|||0||Evaluate:The value " " can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value " " can''t be evaluated into type Integer. xml=No||||Evaluate:The value " " can''t be evaluated into type Integer.');
        O.Expect('name A,-7', 'used=Yes|ERK Code Integer: A,-7|ERK Code Integer: A,-7|92034|[A][-7]|: prior=Yes|ERK Code Integer: A,-7 stmt=ok|ERK Code Integer: A,-7 xml=Yes|ERK Code Integer: A,-7|ERK Code Integer: A,-7|[A][-7]|:');
        O.Expect('name A,+5', 'used=Yes|ERK Code Integer: A,5|ERK Code Integer: A,5|92034|[A][5]|: prior=Yes|ERK Code Integer: A,5 stmt=ok|ERK Code Integer: A,5 xml=Yes|ERK Code Integer: A,5|ERK Code Integer: A,5|[A][5]|:');
        O.Expect('name A,1.5', 'used=No|||0||Evaluate:The value "1.5" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "1.5" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "1.5" can''t be evaluated into type Integer.');
        O.Expect('name A,"5"', 'used=Yes|ERK Code Integer: A,5|ERK Code Integer: A,5|92034|[A][5]|: prior=Yes|ERK Code Integer: A,5 stmt=ok|ERK Code Integer: A,5 xml=Yes|ERK Code Integer: A,5|ERK Code Integer: A,5|[A][5]|:');
        O.Expect('name A,abc', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Integer.');
        O.Expect('name A,', 'used=Yes|ERK Code Integer: A|ERK Code Integer: A|92034|[A][0]|: prior=Yes|ERK Code Integer: A stmt=ok|ERK Code Integer: A xml=Yes|ERK Code Integer: A|ERK Code Integer: A|[A][0]|:');
        O.Expect('name A,""', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name A," "', 'used=No|||0||Evaluate:The value " " can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value " " can''t be evaluated into type Integer. xml=No||||Evaluate:The value " " can''t be evaluated into type Integer.');
        O.Verify();
    end;







    [Test]
    procedure RecordId_ValueForms_BigInteger_One()
    var
        O: Codeunit "Probe Observer";
    begin
        Row(O, 'num -7', '92013: -7');
        Row(O, 'num 123456789012', '92013: 123456789012');
        Row(O, 'num "5"', '92013: "5"');
        Row(O, 'num 1.5', '92013: 1.5');
        Row(O, 'num abc', '92013: abc');
        Row(O, 'num <empty>', '92013: ');
        Row(O, 'num ""', '92013: ""');
        Row(O, 'num " "', '92013: " "');
        Row(O, 'name -7', 'ERK BigInteger: -7');
        Row(O, 'name 123456789012', 'ERK BigInteger: 123456789012');
        Row(O, 'name "5"', 'ERK BigInteger: "5"');
        Row(O, 'name 1.5', 'ERK BigInteger: 1.5');
        Row(O, 'name abc', 'ERK BigInteger: abc');
        Row(O, 'name <empty>', 'ERK BigInteger: ');
        Row(O, 'name ""', 'ERK BigInteger: ""');
        Row(O, 'name " "', 'ERK BigInteger: " "');
        O.Expect('num -7', 'used=Yes|ERK BigInteger: -7|ERK BigInteger: -7|92013|[-7]|: prior=Yes|ERK BigInteger: -7 stmt=ok|ERK BigInteger: -7 xml=Yes|ERK BigInteger: -7|ERK BigInteger: -7|[-7]|:');
        O.Expect('num 123456789012', 'used=Yes|ERK BigInteger: 123456789012|ERK BigInteger: 123456789012|92013|[123456789012]|: prior=Yes|ERK BigInteger: 123456789012 stmt=ok|ERK BigInteger: 123456789012 xml=Yes|ERK BigInteger: 123456789012|ERK BigInteger: 123456789012|[123456789012]|:');
        O.Expect('num "5"', 'used=Yes|ERK BigInteger: 5|ERK BigInteger: 5|92013|[5]|: prior=Yes|ERK BigInteger: 5 stmt=ok|ERK BigInteger: 5 xml=Yes|ERK BigInteger: 5|ERK BigInteger: 5|[5]|:');
        O.Expect('num 1.5', 'used=No|||0||Evaluate:The value "1.5" can''t be evaluated into type BigInteger. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "1.5" can''t be evaluated into type BigInteger. xml=No||||Evaluate:The value "1.5" can''t be evaluated into type BigInteger.');
        O.Expect('num abc', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type BigInteger. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type BigInteger. xml=No||||Evaluate:The value "abc" can''t be evaluated into type BigInteger.');
        O.Expect('num <empty>', 'used=Yes|ERK BigInteger|ERK BigInteger|92013|[0]|: prior=Yes|ERK BigInteger stmt=ok|ERK BigInteger xml=Yes|ERK BigInteger|ERK BigInteger|[0]|:');
        O.Expect('num ""', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type BigInteger. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type BigInteger. xml=No||||Evaluate:The value "" can''t be evaluated into type BigInteger.');
        O.Expect('num " "', 'used=No|||0||Evaluate:The value " " can''t be evaluated into type BigInteger. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value " " can''t be evaluated into type BigInteger. xml=No||||Evaluate:The value " " can''t be evaluated into type BigInteger.');
        O.Expect('name -7', 'used=Yes|ERK BigInteger: -7|ERK BigInteger: -7|92013|[-7]|: prior=Yes|ERK BigInteger: -7 stmt=ok|ERK BigInteger: -7 xml=Yes|ERK BigInteger: -7|ERK BigInteger: -7|[-7]|:');
        O.Expect('name 123456789012', 'used=Yes|ERK BigInteger: 123456789012|ERK BigInteger: 123456789012|92013|[123456789012]|: prior=Yes|ERK BigInteger: 123456789012 stmt=ok|ERK BigInteger: 123456789012 xml=Yes|ERK BigInteger: 123456789012|ERK BigInteger: 123456789012|[123456789012]|:');
        O.Expect('name "5"', 'used=Yes|ERK BigInteger: 5|ERK BigInteger: 5|92013|[5]|: prior=Yes|ERK BigInteger: 5 stmt=ok|ERK BigInteger: 5 xml=Yes|ERK BigInteger: 5|ERK BigInteger: 5|[5]|:');
        O.Expect('name 1.5', 'used=No|||0||Evaluate:The value "1.5" can''t be evaluated into type BigInteger. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "1.5" can''t be evaluated into type BigInteger. xml=No||||Evaluate:The value "1.5" can''t be evaluated into type BigInteger.');
        O.Expect('name abc', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type BigInteger. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type BigInteger. xml=No||||Evaluate:The value "abc" can''t be evaluated into type BigInteger.');
        O.Expect('name <empty>', 'used=Yes|ERK BigInteger|ERK BigInteger|92013|[0]|: prior=Yes|ERK BigInteger stmt=ok|ERK BigInteger xml=Yes|ERK BigInteger|ERK BigInteger|[0]|:');
        O.Expect('name ""', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type BigInteger. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type BigInteger. xml=No||||Evaluate:The value "" can''t be evaluated into type BigInteger.');
        O.Expect('name " "', 'used=No|||0||Evaluate:The value " " can''t be evaluated into type BigInteger. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value " " can''t be evaluated into type BigInteger. xml=No||||Evaluate:The value " " can''t be evaluated into type BigInteger.');
        O.Verify();
    end;







    [Test]
    procedure RecordId_ValueForms_BigInteger_Before()
    var
        O: Codeunit "Probe Observer";
    begin
        Row(O, 'num -7,A', '92024: -7,A');
        Row(O, 'num 123456789012,A', '92024: 123456789012,A');
        Row(O, 'num "5",A', '92024: "5",A');
        Row(O, 'num 1.5,A', '92024: 1.5,A');
        Row(O, 'num abc,A', '92024: abc,A');
        Row(O, 'num ,A', '92024: ,A');
        Row(O, 'num "",A', '92024: "",A');
        Row(O, 'num " ",A', '92024: " ",A');
        Row(O, 'name -7,A', 'ERK BigInteger Code: -7,A');
        Row(O, 'name 123456789012,A', 'ERK BigInteger Code: 123456789012,A');
        Row(O, 'name "5",A', 'ERK BigInteger Code: "5",A');
        Row(O, 'name 1.5,A', 'ERK BigInteger Code: 1.5,A');
        Row(O, 'name abc,A', 'ERK BigInteger Code: abc,A');
        Row(O, 'name ,A', 'ERK BigInteger Code: ,A');
        Row(O, 'name "",A', 'ERK BigInteger Code: "",A');
        Row(O, 'name " ",A', 'ERK BigInteger Code: " ",A');
        O.Expect('num -7,A', 'used=Yes|ERK BigInteger Code: -7,A|ERK BigInteger Code: -7,A|92024|[-7][A]|: prior=Yes|ERK BigInteger Code: -7,A stmt=ok|ERK BigInteger Code: -7,A xml=Yes|ERK BigInteger Code: -7,A|ERK BigInteger Code: -7,A|[-7][A]|:');
        O.Expect('num 123456789012,A', 'used=Yes|ERK BigInteger Code: 123456789012,A|ERK BigInteger Code: 123456789012,A|92024|[123456789012][A]|: prior=Yes|ERK BigInteger Code: 123456789012,A stmt=ok|ERK BigInteger Code: 123456789012,A xml=Yes|ERK BigInteger Code: 123456789012,A|ERK BigInteger Code: 123456789012,A|[123456789012][A]|:');
        O.Expect('num "5",A', 'used=Yes|ERK BigInteger Code: 5,A|ERK BigInteger Code: 5,A|92024|[5][A]|: prior=Yes|ERK BigInteger Code: 5,A stmt=ok|ERK BigInteger Code: 5,A xml=Yes|ERK BigInteger Code: 5,A|ERK BigInteger Code: 5,A|[5][A]|:');
        O.Expect('num 1.5,A', 'used=No|||0||Evaluate:The value "1.5" can''t be evaluated into type BigInteger. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "1.5" can''t be evaluated into type BigInteger. xml=No||||Evaluate:The value "1.5" can''t be evaluated into type BigInteger.');
        O.Expect('num abc,A', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type BigInteger. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type BigInteger. xml=No||||Evaluate:The value "abc" can''t be evaluated into type BigInteger.');
        O.Expect('num ,A', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type BigInteger. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type BigInteger. xml=No||||Evaluate:The value "" can''t be evaluated into type BigInteger.');
        O.Expect('num "",A', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type BigInteger. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type BigInteger. xml=No||||Evaluate:The value "" can''t be evaluated into type BigInteger.');
        O.Expect('num " ",A', 'used=No|||0||Evaluate:The value " " can''t be evaluated into type BigInteger. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value " " can''t be evaluated into type BigInteger. xml=No||||Evaluate:The value " " can''t be evaluated into type BigInteger.');
        O.Expect('name -7,A', 'used=Yes|ERK BigInteger Code: -7,A|ERK BigInteger Code: -7,A|92024|[-7][A]|: prior=Yes|ERK BigInteger Code: -7,A stmt=ok|ERK BigInteger Code: -7,A xml=Yes|ERK BigInteger Code: -7,A|ERK BigInteger Code: -7,A|[-7][A]|:');
        O.Expect('name 123456789012,A', 'used=Yes|ERK BigInteger Code: 123456789012,A|ERK BigInteger Code: 123456789012,A|92024|[123456789012][A]|: prior=Yes|ERK BigInteger Code: 123456789012,A stmt=ok|ERK BigInteger Code: 123456789012,A xml=Yes|ERK BigInteger Code: 123456789012,A|ERK BigInteger Code: 123456789012,A|[123456789012][A]|:');
        O.Expect('name "5",A', 'used=Yes|ERK BigInteger Code: 5,A|ERK BigInteger Code: 5,A|92024|[5][A]|: prior=Yes|ERK BigInteger Code: 5,A stmt=ok|ERK BigInteger Code: 5,A xml=Yes|ERK BigInteger Code: 5,A|ERK BigInteger Code: 5,A|[5][A]|:');
        O.Expect('name 1.5,A', 'used=No|||0||Evaluate:The value "1.5" can''t be evaluated into type BigInteger. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "1.5" can''t be evaluated into type BigInteger. xml=No||||Evaluate:The value "1.5" can''t be evaluated into type BigInteger.');
        O.Expect('name abc,A', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type BigInteger. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type BigInteger. xml=No||||Evaluate:The value "abc" can''t be evaluated into type BigInteger.');
        O.Expect('name ,A', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type BigInteger. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type BigInteger. xml=No||||Evaluate:The value "" can''t be evaluated into type BigInteger.');
        O.Expect('name "",A', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type BigInteger. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type BigInteger. xml=No||||Evaluate:The value "" can''t be evaluated into type BigInteger.');
        O.Expect('name " ",A', 'used=No|||0||Evaluate:The value " " can''t be evaluated into type BigInteger. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value " " can''t be evaluated into type BigInteger. xml=No||||Evaluate:The value " " can''t be evaluated into type BigInteger.');
        O.Verify();
    end;







    [Test]
    procedure RecordId_ValueForms_BigInteger_After()
    var
        O: Codeunit "Probe Observer";
    begin
        Row(O, 'num A,-7', '92035: A,-7');
        Row(O, 'num A,123456789012', '92035: A,123456789012');
        Row(O, 'num A,"5"', '92035: A,"5"');
        Row(O, 'num A,1.5', '92035: A,1.5');
        Row(O, 'num A,abc', '92035: A,abc');
        Row(O, 'num A,', '92035: A,');
        Row(O, 'num A,""', '92035: A,""');
        Row(O, 'num A," "', '92035: A," "');
        Row(O, 'name A,-7', 'ERK Code BigInteger: A,-7');
        Row(O, 'name A,123456789012', 'ERK Code BigInteger: A,123456789012');
        Row(O, 'name A,"5"', 'ERK Code BigInteger: A,"5"');
        Row(O, 'name A,1.5', 'ERK Code BigInteger: A,1.5');
        Row(O, 'name A,abc', 'ERK Code BigInteger: A,abc');
        Row(O, 'name A,', 'ERK Code BigInteger: A,');
        Row(O, 'name A,""', 'ERK Code BigInteger: A,""');
        Row(O, 'name A," "', 'ERK Code BigInteger: A," "');
        O.Expect('num A,-7', 'used=Yes|ERK Code BigInteger: A,-7|ERK Code BigInteger: A,-7|92035|[A][-7]|: prior=Yes|ERK Code BigInteger: A,-7 stmt=ok|ERK Code BigInteger: A,-7 xml=Yes|ERK Code BigInteger: A,-7|ERK Code BigInteger: A,-7|[A][-7]|:');
        O.Expect('num A,123456789012', 'used=Yes|ERK Code BigInteger: A,123456789012|ERK Code BigInteger: A,123456789012|92035|[A][123456789012]|: prior=Yes|ERK Code BigInteger: A,123456789012 stmt=ok|ERK Code BigInteger: A,123456789012 xml=Yes|ERK Code BigInteger: A,123456789012|ERK Code BigInteger: A,123456789012|[A][123456789012]|:');
        O.Expect('num A,"5"', 'used=Yes|ERK Code BigInteger: A,5|ERK Code BigInteger: A,5|92035|[A][5]|: prior=Yes|ERK Code BigInteger: A,5 stmt=ok|ERK Code BigInteger: A,5 xml=Yes|ERK Code BigInteger: A,5|ERK Code BigInteger: A,5|[A][5]|:');
        O.Expect('num A,1.5', 'used=No|||0||Evaluate:The value "1.5" can''t be evaluated into type BigInteger. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "1.5" can''t be evaluated into type BigInteger. xml=No||||Evaluate:The value "1.5" can''t be evaluated into type BigInteger.');
        O.Expect('num A,abc', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type BigInteger. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type BigInteger. xml=No||||Evaluate:The value "abc" can''t be evaluated into type BigInteger.');
        O.Expect('num A,', 'used=Yes|ERK Code BigInteger: A|ERK Code BigInteger: A|92035|[A][0]|: prior=Yes|ERK Code BigInteger: A stmt=ok|ERK Code BigInteger: A xml=Yes|ERK Code BigInteger: A|ERK Code BigInteger: A|[A][0]|:');
        O.Expect('num A,""', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type BigInteger. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type BigInteger. xml=No||||Evaluate:The value "" can''t be evaluated into type BigInteger.');
        O.Expect('num A," "', 'used=No|||0||Evaluate:The value " " can''t be evaluated into type BigInteger. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value " " can''t be evaluated into type BigInteger. xml=No||||Evaluate:The value " " can''t be evaluated into type BigInteger.');
        O.Expect('name A,-7', 'used=Yes|ERK Code BigInteger: A,-7|ERK Code BigInteger: A,-7|92035|[A][-7]|: prior=Yes|ERK Code BigInteger: A,-7 stmt=ok|ERK Code BigInteger: A,-7 xml=Yes|ERK Code BigInteger: A,-7|ERK Code BigInteger: A,-7|[A][-7]|:');
        O.Expect('name A,123456789012', 'used=Yes|ERK Code BigInteger: A,123456789012|ERK Code BigInteger: A,123456789012|92035|[A][123456789012]|: prior=Yes|ERK Code BigInteger: A,123456789012 stmt=ok|ERK Code BigInteger: A,123456789012 xml=Yes|ERK Code BigInteger: A,123456789012|ERK Code BigInteger: A,123456789012|[A][123456789012]|:');
        O.Expect('name A,"5"', 'used=Yes|ERK Code BigInteger: A,5|ERK Code BigInteger: A,5|92035|[A][5]|: prior=Yes|ERK Code BigInteger: A,5 stmt=ok|ERK Code BigInteger: A,5 xml=Yes|ERK Code BigInteger: A,5|ERK Code BigInteger: A,5|[A][5]|:');
        O.Expect('name A,1.5', 'used=No|||0||Evaluate:The value "1.5" can''t be evaluated into type BigInteger. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "1.5" can''t be evaluated into type BigInteger. xml=No||||Evaluate:The value "1.5" can''t be evaluated into type BigInteger.');
        O.Expect('name A,abc', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type BigInteger. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type BigInteger. xml=No||||Evaluate:The value "abc" can''t be evaluated into type BigInteger.');
        O.Expect('name A,', 'used=Yes|ERK Code BigInteger: A|ERK Code BigInteger: A|92035|[A][0]|: prior=Yes|ERK Code BigInteger: A stmt=ok|ERK Code BigInteger: A xml=Yes|ERK Code BigInteger: A|ERK Code BigInteger: A|[A][0]|:');
        O.Expect('name A,""', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type BigInteger. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type BigInteger. xml=No||||Evaluate:The value "" can''t be evaluated into type BigInteger.');
        O.Expect('name A," "', 'used=No|||0||Evaluate:The value " " can''t be evaluated into type BigInteger. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value " " can''t be evaluated into type BigInteger. xml=No||||Evaluate:The value " " can''t be evaluated into type BigInteger.');
        O.Verify();
    end;







    [Test]
    procedure RecordId_ValueForms_Decimal_One()
    var
        O: Codeunit "Probe Observer";
    begin
        Row(O, 'num 1.5', '92014: 1.5');
        Row(O, 'num -2', '92014: -2');
        Row(O, 'num 1E2', '92014: 1E2');
        Row(O, 'num 0.5', '92014: 0.5');
        Row(O, 'num "1.5"', '92014: "1.5"');
        Row(O, 'num "1,000"', '92014: "1,000"');
        Row(O, 'num 1.2.3', '92014: 1.2.3');
        Row(O, 'num abc', '92014: abc');
        Row(O, 'num "1.5', '92014: "1.5');
        Row(O, 'num "1.5"x', '92014: "1.5"x');
        Row(O, 'num <empty>', '92014: ');
        Row(O, 'num ""', '92014: ""');
        Row(O, 'num " "', '92014: " "');
        Row(O, 'name 1.5', 'ERK Decimal: 1.5');
        Row(O, 'name -2', 'ERK Decimal: -2');
        Row(O, 'name 1E2', 'ERK Decimal: 1E2');
        Row(O, 'name 0.5', 'ERK Decimal: 0.5');
        Row(O, 'name "1.5"', 'ERK Decimal: "1.5"');
        Row(O, 'name "1,000"', 'ERK Decimal: "1,000"');
        Row(O, 'name 1.2.3', 'ERK Decimal: 1.2.3');
        Row(O, 'name abc', 'ERK Decimal: abc');
        Row(O, 'name "1.5', 'ERK Decimal: "1.5');
        Row(O, 'name "1.5"x', 'ERK Decimal: "1.5"x');
        Row(O, 'name <empty>', 'ERK Decimal: ');
        Row(O, 'name ""', 'ERK Decimal: ""');
        Row(O, 'name " "', 'ERK Decimal: " "');
        O.Expect('num 1.5', 'used=Yes|ERK Decimal: 1.5|ERK Decimal: 1.5|92014|[1.5]|: prior=Yes|ERK Decimal: 1.5 stmt=ok|ERK Decimal: 1.5 xml=Yes|ERK Decimal: 1.5|ERK Decimal: 1.5|[1.5]|:');
        O.Expect('num -2', 'used=Yes|ERK Decimal: -2|ERK Decimal: -2|92014|[-2]|: prior=Yes|ERK Decimal: -2 stmt=ok|ERK Decimal: -2 xml=Yes|ERK Decimal: -2|ERK Decimal: -2|[-2]|:');
        O.Expect('num 1E2', 'used=Yes|ERK Decimal: 100|ERK Decimal: 100|92014|[100]|: prior=Yes|ERK Decimal: 100 stmt=ok|ERK Decimal: 100 xml=Yes|ERK Decimal: 100|ERK Decimal: 100|[100]|:');
        O.Expect('num 0.5', 'used=Yes|ERK Decimal: 0.5|ERK Decimal: 0.5|92014|[0.5]|: prior=Yes|ERK Decimal: 0.5 stmt=ok|ERK Decimal: 0.5 xml=Yes|ERK Decimal: 0.5|ERK Decimal: 0.5|[0.5]|:');
        O.Expect('num "1.5"', 'used=Yes|ERK Decimal: 1.5|ERK Decimal: 1.5|92014|[1.5]|: prior=Yes|ERK Decimal: 1.5 stmt=ok|ERK Decimal: 1.5 xml=Yes|ERK Decimal: 1.5|ERK Decimal: 1.5|[1.5]|:');
        O.Expect('num "1,000"', 'used=Yes|ERK Decimal: "1,000"|ERK Decimal: 1000|92014|[1000]|: prior=Yes|ERK Decimal: "1,000" stmt=ok|ERK Decimal: "1,000" xml=No||||Evaluate:The value "1,000" can''t be evaluated into type Decimal.');
        O.Expect('num 1.2.3', 'used=No|||0||Evaluate:The value "1.2.3" can''t be evaluated into type Decimal. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "1.2.3" can''t be evaluated into type Decimal. xml=No||||Evaluate:The value "1.2.3" can''t be evaluated into type Decimal.');
        O.Expect('num abc', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Decimal. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Decimal. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Decimal.');
        O.Expect('num "1.5', 'used=No|||0||Evaluate:The value "92014: "1.5" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "92014: "1.5" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "92014: "1.5" can''t be evaluated into type RecordID.');
        O.Expect('num "1.5"x', 'used=No|||0||Evaluate:The value "92014: "1.5"x" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "92014: "1.5"x" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "92014: "1.5"x" can''t be evaluated into type RecordID.');
        O.Expect('num <empty>', 'used=Yes|ERK Decimal|ERK Decimal|92014|[0]|: prior=Yes|ERK Decimal stmt=ok|ERK Decimal xml=Yes|ERK Decimal|ERK Decimal|[0]|:');
        O.Expect('num ""', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Decimal. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Decimal. xml=No||||Evaluate:The value "" can''t be evaluated into type Decimal.');
        O.Expect('num " "', 'used=No|||0||Evaluate:The value " " can''t be evaluated into type Decimal. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value " " can''t be evaluated into type Decimal. xml=No||||Evaluate:The value " " can''t be evaluated into type Decimal.');
        O.Expect('name 1.5', 'used=Yes|ERK Decimal: 1.5|ERK Decimal: 1.5|92014|[1.5]|: prior=Yes|ERK Decimal: 1.5 stmt=ok|ERK Decimal: 1.5 xml=Yes|ERK Decimal: 1.5|ERK Decimal: 1.5|[1.5]|:');
        O.Expect('name -2', 'used=Yes|ERK Decimal: -2|ERK Decimal: -2|92014|[-2]|: prior=Yes|ERK Decimal: -2 stmt=ok|ERK Decimal: -2 xml=Yes|ERK Decimal: -2|ERK Decimal: -2|[-2]|:');
        O.Expect('name 1E2', 'used=Yes|ERK Decimal: 100|ERK Decimal: 100|92014|[100]|: prior=Yes|ERK Decimal: 100 stmt=ok|ERK Decimal: 100 xml=Yes|ERK Decimal: 100|ERK Decimal: 100|[100]|:');
        O.Expect('name 0.5', 'used=Yes|ERK Decimal: 0.5|ERK Decimal: 0.5|92014|[0.5]|: prior=Yes|ERK Decimal: 0.5 stmt=ok|ERK Decimal: 0.5 xml=Yes|ERK Decimal: 0.5|ERK Decimal: 0.5|[0.5]|:');
        O.Expect('name "1.5"', 'used=Yes|ERK Decimal: 1.5|ERK Decimal: 1.5|92014|[1.5]|: prior=Yes|ERK Decimal: 1.5 stmt=ok|ERK Decimal: 1.5 xml=Yes|ERK Decimal: 1.5|ERK Decimal: 1.5|[1.5]|:');
        O.Expect('name "1,000"', 'used=Yes|ERK Decimal: "1,000"|ERK Decimal: 1000|92014|[1000]|: prior=Yes|ERK Decimal: "1,000" stmt=ok|ERK Decimal: "1,000" xml=No||||Evaluate:The value "1,000" can''t be evaluated into type Decimal.');
        O.Expect('name 1.2.3', 'used=No|||0||Evaluate:The value "1.2.3" can''t be evaluated into type Decimal. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "1.2.3" can''t be evaluated into type Decimal. xml=No||||Evaluate:The value "1.2.3" can''t be evaluated into type Decimal.');
        O.Expect('name abc', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Decimal. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Decimal. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Decimal.');
        O.Expect('name "1.5', 'used=No|||0||Evaluate:The value "ERK Decimal: "1.5" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "ERK Decimal: "1.5" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "ERK Decimal: "1.5" can''t be evaluated into type RecordID.');
        O.Expect('name "1.5"x', 'used=No|||0||Evaluate:The value "ERK Decimal: "1.5"x" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "ERK Decimal: "1.5"x" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "ERK Decimal: "1.5"x" can''t be evaluated into type RecordID.');
        O.Expect('name <empty>', 'used=Yes|ERK Decimal|ERK Decimal|92014|[0]|: prior=Yes|ERK Decimal stmt=ok|ERK Decimal xml=Yes|ERK Decimal|ERK Decimal|[0]|:');
        O.Expect('name ""', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Decimal. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Decimal. xml=No||||Evaluate:The value "" can''t be evaluated into type Decimal.');
        O.Expect('name " "', 'used=No|||0||Evaluate:The value " " can''t be evaluated into type Decimal. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value " " can''t be evaluated into type Decimal. xml=No||||Evaluate:The value " " can''t be evaluated into type Decimal.');
        O.Verify();
    end;










    [Test]
    procedure RecordId_ValueForms_Decimal_Before()
    var
        O: Codeunit "Probe Observer";
    begin
        Row(O, 'num 1.5,A', '92025: 1.5,A');
        Row(O, 'num -2,A', '92025: -2,A');
        Row(O, 'num 1E2,A', '92025: 1E2,A');
        Row(O, 'num 0.5,A', '92025: 0.5,A');
        Row(O, 'num "1.5",A', '92025: "1.5",A');
        Row(O, 'num "1,000",A', '92025: "1,000",A');
        Row(O, 'num 1.2.3,A', '92025: 1.2.3,A');
        Row(O, 'num abc,A', '92025: abc,A');
        Row(O, 'num "1.5,A', '92025: "1.5,A');
        Row(O, 'num "1.5"x,A', '92025: "1.5"x,A');
        Row(O, 'num ,A', '92025: ,A');
        Row(O, 'num "",A', '92025: "",A');
        Row(O, 'num " ",A', '92025: " ",A');
        Row(O, 'name 1.5,A', 'ERK Decimal Code: 1.5,A');
        Row(O, 'name -2,A', 'ERK Decimal Code: -2,A');
        Row(O, 'name 1E2,A', 'ERK Decimal Code: 1E2,A');
        Row(O, 'name 0.5,A', 'ERK Decimal Code: 0.5,A');
        Row(O, 'name "1.5",A', 'ERK Decimal Code: "1.5",A');
        Row(O, 'name "1,000",A', 'ERK Decimal Code: "1,000",A');
        Row(O, 'name 1.2.3,A', 'ERK Decimal Code: 1.2.3,A');
        Row(O, 'name abc,A', 'ERK Decimal Code: abc,A');
        Row(O, 'name "1.5,A', 'ERK Decimal Code: "1.5,A');
        Row(O, 'name "1.5"x,A', 'ERK Decimal Code: "1.5"x,A');
        Row(O, 'name ,A', 'ERK Decimal Code: ,A');
        Row(O, 'name "",A', 'ERK Decimal Code: "",A');
        Row(O, 'name " ",A', 'ERK Decimal Code: " ",A');
        O.Expect('num 1.5,A', 'used=Yes|ERK Decimal Code: 1.5,A|ERK Decimal Code: 1.5,A|92025|[1.5][A]|: prior=Yes|ERK Decimal Code: 1.5,A stmt=ok|ERK Decimal Code: 1.5,A xml=Yes|ERK Decimal Code: 1.5,A|ERK Decimal Code: 1.5,A|[1.5][A]|:');
        O.Expect('num -2,A', 'used=Yes|ERK Decimal Code: -2,A|ERK Decimal Code: -2,A|92025|[-2][A]|: prior=Yes|ERK Decimal Code: -2,A stmt=ok|ERK Decimal Code: -2,A xml=Yes|ERK Decimal Code: -2,A|ERK Decimal Code: -2,A|[-2][A]|:');
        O.Expect('num 1E2,A', 'used=Yes|ERK Decimal Code: 100,A|ERK Decimal Code: 100,A|92025|[100][A]|: prior=Yes|ERK Decimal Code: 100,A stmt=ok|ERK Decimal Code: 100,A xml=Yes|ERK Decimal Code: 100,A|ERK Decimal Code: 100,A|[100][A]|:');
        O.Expect('num 0.5,A', 'used=Yes|ERK Decimal Code: 0.5,A|ERK Decimal Code: 0.5,A|92025|[0.5][A]|: prior=Yes|ERK Decimal Code: 0.5,A stmt=ok|ERK Decimal Code: 0.5,A xml=Yes|ERK Decimal Code: 0.5,A|ERK Decimal Code: 0.5,A|[0.5][A]|:');
        O.Expect('num "1.5",A', 'used=Yes|ERK Decimal Code: 1.5,A|ERK Decimal Code: 1.5,A|92025|[1.5][A]|: prior=Yes|ERK Decimal Code: 1.5,A stmt=ok|ERK Decimal Code: 1.5,A xml=Yes|ERK Decimal Code: 1.5,A|ERK Decimal Code: 1.5,A|[1.5][A]|:');
        O.Expect('num "1,000",A', 'used=Yes|ERK Decimal Code: "1,000",A|ERK Decimal Code: 1000,A|92025|[1000][A]|: prior=Yes|ERK Decimal Code: "1,000",A stmt=ok|ERK Decimal Code: "1,000",A xml=No||||Evaluate:The value "1,000" can''t be evaluated into type Decimal.');
        O.Expect('num 1.2.3,A', 'used=No|||0||Evaluate:The value "1.2.3" can''t be evaluated into type Decimal. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "1.2.3" can''t be evaluated into type Decimal. xml=No||||Evaluate:The value "1.2.3" can''t be evaluated into type Decimal.');
        O.Expect('num abc,A', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Decimal. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Decimal. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Decimal.');
        O.Expect('num "1.5,A', 'used=No|||0||Evaluate:The value "92025: "1.5,A" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "92025: "1.5,A" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "92025: "1.5,A" can''t be evaluated into type RecordID.');
        O.Expect('num "1.5"x,A', 'used=No|||0||Evaluate:The value "92025: "1.5"x,A" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "92025: "1.5"x,A" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "92025: "1.5"x,A" can''t be evaluated into type RecordID.');
        O.Expect('num ,A', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Decimal. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Decimal. xml=No||||Evaluate:The value "" can''t be evaluated into type Decimal.');
        O.Expect('num "",A', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Decimal. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Decimal. xml=No||||Evaluate:The value "" can''t be evaluated into type Decimal.');
        O.Expect('num " ",A', 'used=No|||0||Evaluate:The value " " can''t be evaluated into type Decimal. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value " " can''t be evaluated into type Decimal. xml=No||||Evaluate:The value " " can''t be evaluated into type Decimal.');
        O.Expect('name 1.5,A', 'used=Yes|ERK Decimal Code: 1.5,A|ERK Decimal Code: 1.5,A|92025|[1.5][A]|: prior=Yes|ERK Decimal Code: 1.5,A stmt=ok|ERK Decimal Code: 1.5,A xml=Yes|ERK Decimal Code: 1.5,A|ERK Decimal Code: 1.5,A|[1.5][A]|:');
        O.Expect('name -2,A', 'used=Yes|ERK Decimal Code: -2,A|ERK Decimal Code: -2,A|92025|[-2][A]|: prior=Yes|ERK Decimal Code: -2,A stmt=ok|ERK Decimal Code: -2,A xml=Yes|ERK Decimal Code: -2,A|ERK Decimal Code: -2,A|[-2][A]|:');
        O.Expect('name 1E2,A', 'used=Yes|ERK Decimal Code: 100,A|ERK Decimal Code: 100,A|92025|[100][A]|: prior=Yes|ERK Decimal Code: 100,A stmt=ok|ERK Decimal Code: 100,A xml=Yes|ERK Decimal Code: 100,A|ERK Decimal Code: 100,A|[100][A]|:');
        O.Expect('name 0.5,A', 'used=Yes|ERK Decimal Code: 0.5,A|ERK Decimal Code: 0.5,A|92025|[0.5][A]|: prior=Yes|ERK Decimal Code: 0.5,A stmt=ok|ERK Decimal Code: 0.5,A xml=Yes|ERK Decimal Code: 0.5,A|ERK Decimal Code: 0.5,A|[0.5][A]|:');
        O.Expect('name "1.5",A', 'used=Yes|ERK Decimal Code: 1.5,A|ERK Decimal Code: 1.5,A|92025|[1.5][A]|: prior=Yes|ERK Decimal Code: 1.5,A stmt=ok|ERK Decimal Code: 1.5,A xml=Yes|ERK Decimal Code: 1.5,A|ERK Decimal Code: 1.5,A|[1.5][A]|:');
        O.Expect('name "1,000",A', 'used=Yes|ERK Decimal Code: "1,000",A|ERK Decimal Code: 1000,A|92025|[1000][A]|: prior=Yes|ERK Decimal Code: "1,000",A stmt=ok|ERK Decimal Code: "1,000",A xml=No||||Evaluate:The value "1,000" can''t be evaluated into type Decimal.');
        O.Expect('name 1.2.3,A', 'used=No|||0||Evaluate:The value "1.2.3" can''t be evaluated into type Decimal. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "1.2.3" can''t be evaluated into type Decimal. xml=No||||Evaluate:The value "1.2.3" can''t be evaluated into type Decimal.');
        O.Expect('name abc,A', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Decimal. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Decimal. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Decimal.');
        O.Expect('name "1.5,A', 'used=No|||0||Evaluate:The value "ERK Decimal Code: "1.5,A" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "ERK Decimal Code: "1.5,A" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "ERK Decimal Code: "1.5,A" can''t be evaluated into type RecordID.');
        O.Expect('name "1.5"x,A', 'used=No|||0||Evaluate:The value "ERK Decimal Code: "1.5"x,A" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "ERK Decimal Code: "1.5"x,A" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "ERK Decimal Code: "1.5"x,A" can''t be evaluated into type RecordID.');
        O.Expect('name ,A', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Decimal. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Decimal. xml=No||||Evaluate:The value "" can''t be evaluated into type Decimal.');
        O.Expect('name "",A', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Decimal. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Decimal. xml=No||||Evaluate:The value "" can''t be evaluated into type Decimal.');
        O.Expect('name " ",A', 'used=No|||0||Evaluate:The value " " can''t be evaluated into type Decimal. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value " " can''t be evaluated into type Decimal. xml=No||||Evaluate:The value " " can''t be evaluated into type Decimal.');
        O.Verify();
    end;










    [Test]
    procedure RecordId_ValueForms_Decimal_After()
    var
        O: Codeunit "Probe Observer";
    begin
        Row(O, 'num A,1.5', '92036: A,1.5');
        Row(O, 'num A,-2', '92036: A,-2');
        Row(O, 'num A,1E2', '92036: A,1E2');
        Row(O, 'num A,0.5', '92036: A,0.5');
        Row(O, 'num A,"1.5"', '92036: A,"1.5"');
        Row(O, 'num A,"1,000"', '92036: A,"1,000"');
        Row(O, 'num A,1.2.3', '92036: A,1.2.3');
        Row(O, 'num A,abc', '92036: A,abc');
        Row(O, 'num A,"1.5', '92036: A,"1.5');
        Row(O, 'num A,"1.5"x', '92036: A,"1.5"x');
        Row(O, 'num A,', '92036: A,');
        Row(O, 'num A,""', '92036: A,""');
        Row(O, 'num A," "', '92036: A," "');
        Row(O, 'name A,1.5', 'ERK Code Decimal: A,1.5');
        Row(O, 'name A,-2', 'ERK Code Decimal: A,-2');
        Row(O, 'name A,1E2', 'ERK Code Decimal: A,1E2');
        Row(O, 'name A,0.5', 'ERK Code Decimal: A,0.5');
        Row(O, 'name A,"1.5"', 'ERK Code Decimal: A,"1.5"');
        Row(O, 'name A,"1,000"', 'ERK Code Decimal: A,"1,000"');
        Row(O, 'name A,1.2.3', 'ERK Code Decimal: A,1.2.3');
        Row(O, 'name A,abc', 'ERK Code Decimal: A,abc');
        Row(O, 'name A,"1.5', 'ERK Code Decimal: A,"1.5');
        Row(O, 'name A,"1.5"x', 'ERK Code Decimal: A,"1.5"x');
        Row(O, 'name A,', 'ERK Code Decimal: A,');
        Row(O, 'name A,""', 'ERK Code Decimal: A,""');
        Row(O, 'name A," "', 'ERK Code Decimal: A," "');
        O.Expect('num A,1.5', 'used=Yes|ERK Code Decimal: A,1.5|ERK Code Decimal: A,1.5|92036|[A][1.5]|: prior=Yes|ERK Code Decimal: A,1.5 stmt=ok|ERK Code Decimal: A,1.5 xml=Yes|ERK Code Decimal: A,1.5|ERK Code Decimal: A,1.5|[A][1.5]|:');
        O.Expect('num A,-2', 'used=Yes|ERK Code Decimal: A,-2|ERK Code Decimal: A,-2|92036|[A][-2]|: prior=Yes|ERK Code Decimal: A,-2 stmt=ok|ERK Code Decimal: A,-2 xml=Yes|ERK Code Decimal: A,-2|ERK Code Decimal: A,-2|[A][-2]|:');
        O.Expect('num A,1E2', 'used=Yes|ERK Code Decimal: A,100|ERK Code Decimal: A,100|92036|[A][100]|: prior=Yes|ERK Code Decimal: A,100 stmt=ok|ERK Code Decimal: A,100 xml=Yes|ERK Code Decimal: A,100|ERK Code Decimal: A,100|[A][100]|:');
        O.Expect('num A,0.5', 'used=Yes|ERK Code Decimal: A,0.5|ERK Code Decimal: A,0.5|92036|[A][0.5]|: prior=Yes|ERK Code Decimal: A,0.5 stmt=ok|ERK Code Decimal: A,0.5 xml=Yes|ERK Code Decimal: A,0.5|ERK Code Decimal: A,0.5|[A][0.5]|:');
        O.Expect('num A,"1.5"', 'used=Yes|ERK Code Decimal: A,1.5|ERK Code Decimal: A,1.5|92036|[A][1.5]|: prior=Yes|ERK Code Decimal: A,1.5 stmt=ok|ERK Code Decimal: A,1.5 xml=Yes|ERK Code Decimal: A,1.5|ERK Code Decimal: A,1.5|[A][1.5]|:');
        O.Expect('num A,"1,000"', 'used=Yes|ERK Code Decimal: A,"1,000"|ERK Code Decimal: A,1000|92036|[A][1000]|: prior=Yes|ERK Code Decimal: A,"1,000" stmt=ok|ERK Code Decimal: A,"1,000" xml=No||||Evaluate:The value "1,000" can''t be evaluated into type Decimal.');
        O.Expect('num A,1.2.3', 'used=No|||0||Evaluate:The value "1.2.3" can''t be evaluated into type Decimal. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "1.2.3" can''t be evaluated into type Decimal. xml=No||||Evaluate:The value "1.2.3" can''t be evaluated into type Decimal.');
        O.Expect('num A,abc', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Decimal. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Decimal. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Decimal.');
        O.Expect('num A,"1.5', 'used=No|||0||Evaluate:The value "92036: A,"1.5" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "92036: A,"1.5" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "92036: A,"1.5" can''t be evaluated into type RecordID.');
        O.Expect('num A,"1.5"x', 'used=No|||0||Evaluate:The value "92036: A,"1.5"x" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "92036: A,"1.5"x" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "92036: A,"1.5"x" can''t be evaluated into type RecordID.');
        O.Expect('num A,', 'used=Yes|ERK Code Decimal: A|ERK Code Decimal: A|92036|[A][0]|: prior=Yes|ERK Code Decimal: A stmt=ok|ERK Code Decimal: A xml=Yes|ERK Code Decimal: A|ERK Code Decimal: A|[A][0]|:');
        O.Expect('num A,""', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Decimal. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Decimal. xml=No||||Evaluate:The value "" can''t be evaluated into type Decimal.');
        O.Expect('num A," "', 'used=No|||0||Evaluate:The value " " can''t be evaluated into type Decimal. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value " " can''t be evaluated into type Decimal. xml=No||||Evaluate:The value " " can''t be evaluated into type Decimal.');
        O.Expect('name A,1.5', 'used=Yes|ERK Code Decimal: A,1.5|ERK Code Decimal: A,1.5|92036|[A][1.5]|: prior=Yes|ERK Code Decimal: A,1.5 stmt=ok|ERK Code Decimal: A,1.5 xml=Yes|ERK Code Decimal: A,1.5|ERK Code Decimal: A,1.5|[A][1.5]|:');
        O.Expect('name A,-2', 'used=Yes|ERK Code Decimal: A,-2|ERK Code Decimal: A,-2|92036|[A][-2]|: prior=Yes|ERK Code Decimal: A,-2 stmt=ok|ERK Code Decimal: A,-2 xml=Yes|ERK Code Decimal: A,-2|ERK Code Decimal: A,-2|[A][-2]|:');
        O.Expect('name A,1E2', 'used=Yes|ERK Code Decimal: A,100|ERK Code Decimal: A,100|92036|[A][100]|: prior=Yes|ERK Code Decimal: A,100 stmt=ok|ERK Code Decimal: A,100 xml=Yes|ERK Code Decimal: A,100|ERK Code Decimal: A,100|[A][100]|:');
        O.Expect('name A,0.5', 'used=Yes|ERK Code Decimal: A,0.5|ERK Code Decimal: A,0.5|92036|[A][0.5]|: prior=Yes|ERK Code Decimal: A,0.5 stmt=ok|ERK Code Decimal: A,0.5 xml=Yes|ERK Code Decimal: A,0.5|ERK Code Decimal: A,0.5|[A][0.5]|:');
        O.Expect('name A,"1.5"', 'used=Yes|ERK Code Decimal: A,1.5|ERK Code Decimal: A,1.5|92036|[A][1.5]|: prior=Yes|ERK Code Decimal: A,1.5 stmt=ok|ERK Code Decimal: A,1.5 xml=Yes|ERK Code Decimal: A,1.5|ERK Code Decimal: A,1.5|[A][1.5]|:');
        O.Expect('name A,"1,000"', 'used=Yes|ERK Code Decimal: A,"1,000"|ERK Code Decimal: A,1000|92036|[A][1000]|: prior=Yes|ERK Code Decimal: A,"1,000" stmt=ok|ERK Code Decimal: A,"1,000" xml=No||||Evaluate:The value "1,000" can''t be evaluated into type Decimal.');
        O.Expect('name A,1.2.3', 'used=No|||0||Evaluate:The value "1.2.3" can''t be evaluated into type Decimal. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "1.2.3" can''t be evaluated into type Decimal. xml=No||||Evaluate:The value "1.2.3" can''t be evaluated into type Decimal.');
        O.Expect('name A,abc', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Decimal. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Decimal. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Decimal.');
        O.Expect('name A,"1.5', 'used=No|||0||Evaluate:The value "ERK Code Decimal: A,"1.5" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "ERK Code Decimal: A,"1.5" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "ERK Code Decimal: A,"1.5" can''t be evaluated into type RecordID.');
        O.Expect('name A,"1.5"x', 'used=No|||0||Evaluate:The value "ERK Code Decimal: A,"1.5"x" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "ERK Code Decimal: A,"1.5"x" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "ERK Code Decimal: A,"1.5"x" can''t be evaluated into type RecordID.');
        O.Expect('name A,', 'used=Yes|ERK Code Decimal: A|ERK Code Decimal: A|92036|[A][0]|: prior=Yes|ERK Code Decimal: A stmt=ok|ERK Code Decimal: A xml=Yes|ERK Code Decimal: A|ERK Code Decimal: A|[A][0]|:');
        O.Expect('name A,""', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Decimal. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Decimal. xml=No||||Evaluate:The value "" can''t be evaluated into type Decimal.');
        O.Expect('name A," "', 'used=No|||0||Evaluate:The value " " can''t be evaluated into type Decimal. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value " " can''t be evaluated into type Decimal. xml=No||||Evaluate:The value " " can''t be evaluated into type Decimal.');
        O.Verify();
    end;










    [Test]
    procedure RecordId_ValueForms_Option_One()
    var
        O: Codeunit "Probe Observer";
    begin
        Row(O, 'num Beta', '92015: Beta');
        Row(O, 'num 1', '92015: 1');
        Row(O, 'num "Beta"', '92015: "Beta"');
        Row(O, 'num beta', '92015: beta');
        Row(O, 'num Gamma', '92015: Gamma');
        Row(O, 'num <empty>', '92015: ');
        Row(O, 'num ""', '92015: ""');
        Row(O, 'num " "', '92015: " "');
        Row(O, 'name Beta', 'ERK Option: Beta');
        Row(O, 'name 1', 'ERK Option: 1');
        Row(O, 'name "Beta"', 'ERK Option: "Beta"');
        Row(O, 'name beta', 'ERK Option: beta');
        Row(O, 'name Gamma', 'ERK Option: Gamma');
        Row(O, 'name <empty>', 'ERK Option: ');
        Row(O, 'name ""', 'ERK Option: ""');
        Row(O, 'name " "', 'ERK Option: " "');
        O.Expect('num Beta', 'used=Yes|ERK Option: Beta|ERK Option: 1|92015|[1]|: prior=Yes|ERK Option: Beta stmt=ok|ERK Option: Beta xml=Yes|ERK Option: Beta|ERK Option: 1|[1]|:');
        O.Expect('num 1', 'used=Yes|ERK Option: Beta|ERK Option: 1|92015|[1]|: prior=Yes|ERK Option: Beta stmt=ok|ERK Option: Beta xml=Yes|ERK Option: Beta|ERK Option: 1|[1]|:');
        O.Expect('num "Beta"', 'used=Yes|ERK Option: Beta|ERK Option: 1|92015|[1]|: prior=Yes|ERK Option: Beta stmt=ok|ERK Option: Beta xml=Yes|ERK Option: Beta|ERK Option: 1|[1]|:');
        O.Expect('num beta', 'used=Yes|ERK Option: Beta|ERK Option: 1|92015|[1]|: prior=Yes|ERK Option: Beta stmt=ok|ERK Option: Beta xml=Yes|ERK Option: Beta|ERK Option: 1|[1]|:');
        O.Expect('num Gamma', 'used=No|||0||InvalidOptionString:''Gamma'' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:''Gamma'' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:''Gamma'' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num <empty>', 'used=Yes|ERK Option|ERK Option|92015|[0]|: prior=Yes|ERK Option stmt=ok|ERK Option xml=Yes|ERK Option|ERK Option|[0]|:');
        O.Expect('num ""', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num " "', 'used=No|||0||InvalidOptionString:'' '' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'' '' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'' '' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name Beta', 'used=Yes|ERK Option: Beta|ERK Option: 1|92015|[1]|: prior=Yes|ERK Option: Beta stmt=ok|ERK Option: Beta xml=Yes|ERK Option: Beta|ERK Option: 1|[1]|:');
        O.Expect('name 1', 'used=Yes|ERK Option: Beta|ERK Option: 1|92015|[1]|: prior=Yes|ERK Option: Beta stmt=ok|ERK Option: Beta xml=Yes|ERK Option: Beta|ERK Option: 1|[1]|:');
        O.Expect('name "Beta"', 'used=Yes|ERK Option: Beta|ERK Option: 1|92015|[1]|: prior=Yes|ERK Option: Beta stmt=ok|ERK Option: Beta xml=Yes|ERK Option: Beta|ERK Option: 1|[1]|:');
        O.Expect('name beta', 'used=Yes|ERK Option: Beta|ERK Option: 1|92015|[1]|: prior=Yes|ERK Option: Beta stmt=ok|ERK Option: Beta xml=Yes|ERK Option: Beta|ERK Option: 1|[1]|:');
        O.Expect('name Gamma', 'used=No|||0||InvalidOptionString:''Gamma'' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:''Gamma'' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:''Gamma'' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name <empty>', 'used=Yes|ERK Option|ERK Option|92015|[0]|: prior=Yes|ERK Option stmt=ok|ERK Option xml=Yes|ERK Option|ERK Option|[0]|:');
        O.Expect('name ""', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name " "', 'used=No|||0||InvalidOptionString:'' '' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'' '' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'' '' is not an option. The existing options are: Alpha,Beta');
        O.Verify();
    end;







    [Test]
    procedure RecordId_ValueForms_Option_Before()
    var
        O: Codeunit "Probe Observer";
    begin
        Row(O, 'num Beta,A', '92026: Beta,A');
        Row(O, 'num 1,A', '92026: 1,A');
        Row(O, 'num "Beta",A', '92026: "Beta",A');
        Row(O, 'num beta,A', '92026: beta,A');
        Row(O, 'num Gamma,A', '92026: Gamma,A');
        Row(O, 'num ,A', '92026: ,A');
        Row(O, 'num "",A', '92026: "",A');
        Row(O, 'num " ",A', '92026: " ",A');
        Row(O, 'name Beta,A', 'ERK Option Code: Beta,A');
        Row(O, 'name 1,A', 'ERK Option Code: 1,A');
        Row(O, 'name "Beta",A', 'ERK Option Code: "Beta",A');
        Row(O, 'name beta,A', 'ERK Option Code: beta,A');
        Row(O, 'name Gamma,A', 'ERK Option Code: Gamma,A');
        Row(O, 'name ,A', 'ERK Option Code: ,A');
        Row(O, 'name "",A', 'ERK Option Code: "",A');
        Row(O, 'name " ",A', 'ERK Option Code: " ",A');
        O.Expect('num Beta,A', 'used=Yes|ERK Option Code: Beta,A|ERK Option Code: 1,A|92026|[1][A]|: prior=Yes|ERK Option Code: Beta,A stmt=ok|ERK Option Code: Beta,A xml=Yes|ERK Option Code: Beta,A|ERK Option Code: 1,A|[1][A]|:');
        O.Expect('num 1,A', 'used=Yes|ERK Option Code: Beta,A|ERK Option Code: 1,A|92026|[1][A]|: prior=Yes|ERK Option Code: Beta,A stmt=ok|ERK Option Code: Beta,A xml=Yes|ERK Option Code: Beta,A|ERK Option Code: 1,A|[1][A]|:');
        O.Expect('num "Beta",A', 'used=Yes|ERK Option Code: Beta,A|ERK Option Code: 1,A|92026|[1][A]|: prior=Yes|ERK Option Code: Beta,A stmt=ok|ERK Option Code: Beta,A xml=Yes|ERK Option Code: Beta,A|ERK Option Code: 1,A|[1][A]|:');
        O.Expect('num beta,A', 'used=Yes|ERK Option Code: Beta,A|ERK Option Code: 1,A|92026|[1][A]|: prior=Yes|ERK Option Code: Beta,A stmt=ok|ERK Option Code: Beta,A xml=Yes|ERK Option Code: Beta,A|ERK Option Code: 1,A|[1][A]|:');
        O.Expect('num Gamma,A', 'used=No|||0||InvalidOptionString:''Gamma'' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:''Gamma'' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:''Gamma'' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num ,A', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num "",A', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num " ",A', 'used=No|||0||InvalidOptionString:'' '' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'' '' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'' '' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name Beta,A', 'used=Yes|ERK Option Code: Beta,A|ERK Option Code: 1,A|92026|[1][A]|: prior=Yes|ERK Option Code: Beta,A stmt=ok|ERK Option Code: Beta,A xml=Yes|ERK Option Code: Beta,A|ERK Option Code: 1,A|[1][A]|:');
        O.Expect('name 1,A', 'used=Yes|ERK Option Code: Beta,A|ERK Option Code: 1,A|92026|[1][A]|: prior=Yes|ERK Option Code: Beta,A stmt=ok|ERK Option Code: Beta,A xml=Yes|ERK Option Code: Beta,A|ERK Option Code: 1,A|[1][A]|:');
        O.Expect('name "Beta",A', 'used=Yes|ERK Option Code: Beta,A|ERK Option Code: 1,A|92026|[1][A]|: prior=Yes|ERK Option Code: Beta,A stmt=ok|ERK Option Code: Beta,A xml=Yes|ERK Option Code: Beta,A|ERK Option Code: 1,A|[1][A]|:');
        O.Expect('name beta,A', 'used=Yes|ERK Option Code: Beta,A|ERK Option Code: 1,A|92026|[1][A]|: prior=Yes|ERK Option Code: Beta,A stmt=ok|ERK Option Code: Beta,A xml=Yes|ERK Option Code: Beta,A|ERK Option Code: 1,A|[1][A]|:');
        O.Expect('name Gamma,A', 'used=No|||0||InvalidOptionString:''Gamma'' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:''Gamma'' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:''Gamma'' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name ,A', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name "",A', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name " ",A', 'used=No|||0||InvalidOptionString:'' '' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'' '' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'' '' is not an option. The existing options are: Alpha,Beta');
        O.Verify();
    end;







    [Test]
    procedure RecordId_ValueForms_Option_After()
    var
        O: Codeunit "Probe Observer";
    begin
        Row(O, 'num A,Beta', '92037: A,Beta');
        Row(O, 'num A,1', '92037: A,1');
        Row(O, 'num A,"Beta"', '92037: A,"Beta"');
        Row(O, 'num A,beta', '92037: A,beta');
        Row(O, 'num A,Gamma', '92037: A,Gamma');
        Row(O, 'num A,', '92037: A,');
        Row(O, 'num A,""', '92037: A,""');
        Row(O, 'num A," "', '92037: A," "');
        Row(O, 'name A,Beta', 'ERK Code Option: A,Beta');
        Row(O, 'name A,1', 'ERK Code Option: A,1');
        Row(O, 'name A,"Beta"', 'ERK Code Option: A,"Beta"');
        Row(O, 'name A,beta', 'ERK Code Option: A,beta');
        Row(O, 'name A,Gamma', 'ERK Code Option: A,Gamma');
        Row(O, 'name A,', 'ERK Code Option: A,');
        Row(O, 'name A,""', 'ERK Code Option: A,""');
        Row(O, 'name A," "', 'ERK Code Option: A," "');
        O.Expect('num A,Beta', 'used=Yes|ERK Code Option: A,Beta|ERK Code Option: A,1|92037|[A][1]|: prior=Yes|ERK Code Option: A,Beta stmt=ok|ERK Code Option: A,Beta xml=Yes|ERK Code Option: A,Beta|ERK Code Option: A,1|[A][1]|:');
        O.Expect('num A,1', 'used=Yes|ERK Code Option: A,Beta|ERK Code Option: A,1|92037|[A][1]|: prior=Yes|ERK Code Option: A,Beta stmt=ok|ERK Code Option: A,Beta xml=Yes|ERK Code Option: A,Beta|ERK Code Option: A,1|[A][1]|:');
        O.Expect('num A,"Beta"', 'used=Yes|ERK Code Option: A,Beta|ERK Code Option: A,1|92037|[A][1]|: prior=Yes|ERK Code Option: A,Beta stmt=ok|ERK Code Option: A,Beta xml=Yes|ERK Code Option: A,Beta|ERK Code Option: A,1|[A][1]|:');
        O.Expect('num A,beta', 'used=Yes|ERK Code Option: A,Beta|ERK Code Option: A,1|92037|[A][1]|: prior=Yes|ERK Code Option: A,Beta stmt=ok|ERK Code Option: A,Beta xml=Yes|ERK Code Option: A,Beta|ERK Code Option: A,1|[A][1]|:');
        O.Expect('num A,Gamma', 'used=No|||0||InvalidOptionString:''Gamma'' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:''Gamma'' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:''Gamma'' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num A,', 'used=Yes|ERK Code Option: A|ERK Code Option: A|92037|[A][0]|: prior=Yes|ERK Code Option: A stmt=ok|ERK Code Option: A xml=Yes|ERK Code Option: A|ERK Code Option: A|[A][0]|:');
        O.Expect('num A,""', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num A," "', 'used=No|||0||InvalidOptionString:'' '' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'' '' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'' '' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name A,Beta', 'used=Yes|ERK Code Option: A,Beta|ERK Code Option: A,1|92037|[A][1]|: prior=Yes|ERK Code Option: A,Beta stmt=ok|ERK Code Option: A,Beta xml=Yes|ERK Code Option: A,Beta|ERK Code Option: A,1|[A][1]|:');
        O.Expect('name A,1', 'used=Yes|ERK Code Option: A,Beta|ERK Code Option: A,1|92037|[A][1]|: prior=Yes|ERK Code Option: A,Beta stmt=ok|ERK Code Option: A,Beta xml=Yes|ERK Code Option: A,Beta|ERK Code Option: A,1|[A][1]|:');
        O.Expect('name A,"Beta"', 'used=Yes|ERK Code Option: A,Beta|ERK Code Option: A,1|92037|[A][1]|: prior=Yes|ERK Code Option: A,Beta stmt=ok|ERK Code Option: A,Beta xml=Yes|ERK Code Option: A,Beta|ERK Code Option: A,1|[A][1]|:');
        O.Expect('name A,beta', 'used=Yes|ERK Code Option: A,Beta|ERK Code Option: A,1|92037|[A][1]|: prior=Yes|ERK Code Option: A,Beta stmt=ok|ERK Code Option: A,Beta xml=Yes|ERK Code Option: A,Beta|ERK Code Option: A,1|[A][1]|:');
        O.Expect('name A,Gamma', 'used=No|||0||InvalidOptionString:''Gamma'' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:''Gamma'' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:''Gamma'' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name A,', 'used=Yes|ERK Code Option: A|ERK Code Option: A|92037|[A][0]|: prior=Yes|ERK Code Option: A stmt=ok|ERK Code Option: A xml=Yes|ERK Code Option: A|ERK Code Option: A|[A][0]|:');
        O.Expect('name A,""', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name A," "', 'used=No|||0||InvalidOptionString:'' '' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'' '' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'' '' is not an option. The existing options are: Alpha,Beta');
        O.Verify();
    end;







    [Test]
    procedure RecordId_ValueForms_Enum_One()
    var
        O: Codeunit "Probe Observer";
    begin
        Row(O, 'num Beta', '92016: Beta');
        Row(O, 'num 1', '92016: 1');
        Row(O, 'num "Beta"', '92016: "Beta"');
        Row(O, 'num beta', '92016: beta');
        Row(O, 'num Gamma', '92016: Gamma');
        Row(O, 'num <empty>', '92016: ');
        Row(O, 'num ""', '92016: ""');
        Row(O, 'num " "', '92016: " "');
        Row(O, 'name Beta', 'ERK Enum: Beta');
        Row(O, 'name 1', 'ERK Enum: 1');
        Row(O, 'name "Beta"', 'ERK Enum: "Beta"');
        Row(O, 'name beta', 'ERK Enum: beta');
        Row(O, 'name Gamma', 'ERK Enum: Gamma');
        Row(O, 'name <empty>', 'ERK Enum: ');
        Row(O, 'name ""', 'ERK Enum: ""');
        Row(O, 'name " "', 'ERK Enum: " "');
        O.Expect('num Beta', 'used=Yes|ERK Enum: Beta|ERK Enum: 1|92016|[1]|: prior=Yes|ERK Enum: Beta stmt=ok|ERK Enum: Beta xml=Yes|ERK Enum: Beta|ERK Enum: 1|[1]|:');
        O.Expect('num 1', 'used=Yes|ERK Enum: Beta|ERK Enum: 1|92016|[1]|: prior=Yes|ERK Enum: Beta stmt=ok|ERK Enum: Beta xml=Yes|ERK Enum: Beta|ERK Enum: 1|[1]|:');
        O.Expect('num "Beta"', 'used=Yes|ERK Enum: Beta|ERK Enum: 1|92016|[1]|: prior=Yes|ERK Enum: Beta stmt=ok|ERK Enum: Beta xml=Yes|ERK Enum: Beta|ERK Enum: 1|[1]|:');
        O.Expect('num beta', 'used=Yes|ERK Enum: Beta|ERK Enum: 1|92016|[1]|: prior=Yes|ERK Enum: Beta stmt=ok|ERK Enum: Beta xml=Yes|ERK Enum: Beta|ERK Enum: 1|[1]|:');
        O.Expect('num Gamma', 'used=No|||0||InvalidOptionString:''Gamma'' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:''Gamma'' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:''Gamma'' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num <empty>', 'used=Yes|ERK Enum|ERK Enum|92016|[0]|: prior=Yes|ERK Enum stmt=ok|ERK Enum xml=Yes|ERK Enum|ERK Enum|[0]|:');
        O.Expect('num ""', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num " "', 'used=No|||0||InvalidOptionString:'' '' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'' '' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'' '' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name Beta', 'used=Yes|ERK Enum: Beta|ERK Enum: 1|92016|[1]|: prior=Yes|ERK Enum: Beta stmt=ok|ERK Enum: Beta xml=Yes|ERK Enum: Beta|ERK Enum: 1|[1]|:');
        O.Expect('name 1', 'used=Yes|ERK Enum: Beta|ERK Enum: 1|92016|[1]|: prior=Yes|ERK Enum: Beta stmt=ok|ERK Enum: Beta xml=Yes|ERK Enum: Beta|ERK Enum: 1|[1]|:');
        O.Expect('name "Beta"', 'used=Yes|ERK Enum: Beta|ERK Enum: 1|92016|[1]|: prior=Yes|ERK Enum: Beta stmt=ok|ERK Enum: Beta xml=Yes|ERK Enum: Beta|ERK Enum: 1|[1]|:');
        O.Expect('name beta', 'used=Yes|ERK Enum: Beta|ERK Enum: 1|92016|[1]|: prior=Yes|ERK Enum: Beta stmt=ok|ERK Enum: Beta xml=Yes|ERK Enum: Beta|ERK Enum: 1|[1]|:');
        O.Expect('name Gamma', 'used=No|||0||InvalidOptionString:''Gamma'' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:''Gamma'' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:''Gamma'' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name <empty>', 'used=Yes|ERK Enum|ERK Enum|92016|[0]|: prior=Yes|ERK Enum stmt=ok|ERK Enum xml=Yes|ERK Enum|ERK Enum|[0]|:');
        O.Expect('name ""', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name " "', 'used=No|||0||InvalidOptionString:'' '' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'' '' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'' '' is not an option. The existing options are: Alpha,Beta');
        O.Verify();
    end;







    [Test]
    procedure RecordId_ValueForms_Enum_Before()
    var
        O: Codeunit "Probe Observer";
    begin
        Row(O, 'num Beta,A', '92027: Beta,A');
        Row(O, 'num 1,A', '92027: 1,A');
        Row(O, 'num "Beta",A', '92027: "Beta",A');
        Row(O, 'num beta,A', '92027: beta,A');
        Row(O, 'num Gamma,A', '92027: Gamma,A');
        Row(O, 'num ,A', '92027: ,A');
        Row(O, 'num "",A', '92027: "",A');
        Row(O, 'num " ",A', '92027: " ",A');
        Row(O, 'name Beta,A', 'ERK Enum Code: Beta,A');
        Row(O, 'name 1,A', 'ERK Enum Code: 1,A');
        Row(O, 'name "Beta",A', 'ERK Enum Code: "Beta",A');
        Row(O, 'name beta,A', 'ERK Enum Code: beta,A');
        Row(O, 'name Gamma,A', 'ERK Enum Code: Gamma,A');
        Row(O, 'name ,A', 'ERK Enum Code: ,A');
        Row(O, 'name "",A', 'ERK Enum Code: "",A');
        Row(O, 'name " ",A', 'ERK Enum Code: " ",A');
        O.Expect('num Beta,A', 'used=Yes|ERK Enum Code: Beta,A|ERK Enum Code: 1,A|92027|[1][A]|: prior=Yes|ERK Enum Code: Beta,A stmt=ok|ERK Enum Code: Beta,A xml=Yes|ERK Enum Code: Beta,A|ERK Enum Code: 1,A|[1][A]|:');
        O.Expect('num 1,A', 'used=Yes|ERK Enum Code: Beta,A|ERK Enum Code: 1,A|92027|[1][A]|: prior=Yes|ERK Enum Code: Beta,A stmt=ok|ERK Enum Code: Beta,A xml=Yes|ERK Enum Code: Beta,A|ERK Enum Code: 1,A|[1][A]|:');
        O.Expect('num "Beta",A', 'used=Yes|ERK Enum Code: Beta,A|ERK Enum Code: 1,A|92027|[1][A]|: prior=Yes|ERK Enum Code: Beta,A stmt=ok|ERK Enum Code: Beta,A xml=Yes|ERK Enum Code: Beta,A|ERK Enum Code: 1,A|[1][A]|:');
        O.Expect('num beta,A', 'used=Yes|ERK Enum Code: Beta,A|ERK Enum Code: 1,A|92027|[1][A]|: prior=Yes|ERK Enum Code: Beta,A stmt=ok|ERK Enum Code: Beta,A xml=Yes|ERK Enum Code: Beta,A|ERK Enum Code: 1,A|[1][A]|:');
        O.Expect('num Gamma,A', 'used=No|||0||InvalidOptionString:''Gamma'' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:''Gamma'' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:''Gamma'' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num ,A', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num "",A', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num " ",A', 'used=No|||0||InvalidOptionString:'' '' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'' '' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'' '' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name Beta,A', 'used=Yes|ERK Enum Code: Beta,A|ERK Enum Code: 1,A|92027|[1][A]|: prior=Yes|ERK Enum Code: Beta,A stmt=ok|ERK Enum Code: Beta,A xml=Yes|ERK Enum Code: Beta,A|ERK Enum Code: 1,A|[1][A]|:');
        O.Expect('name 1,A', 'used=Yes|ERK Enum Code: Beta,A|ERK Enum Code: 1,A|92027|[1][A]|: prior=Yes|ERK Enum Code: Beta,A stmt=ok|ERK Enum Code: Beta,A xml=Yes|ERK Enum Code: Beta,A|ERK Enum Code: 1,A|[1][A]|:');
        O.Expect('name "Beta",A', 'used=Yes|ERK Enum Code: Beta,A|ERK Enum Code: 1,A|92027|[1][A]|: prior=Yes|ERK Enum Code: Beta,A stmt=ok|ERK Enum Code: Beta,A xml=Yes|ERK Enum Code: Beta,A|ERK Enum Code: 1,A|[1][A]|:');
        O.Expect('name beta,A', 'used=Yes|ERK Enum Code: Beta,A|ERK Enum Code: 1,A|92027|[1][A]|: prior=Yes|ERK Enum Code: Beta,A stmt=ok|ERK Enum Code: Beta,A xml=Yes|ERK Enum Code: Beta,A|ERK Enum Code: 1,A|[1][A]|:');
        O.Expect('name Gamma,A', 'used=No|||0||InvalidOptionString:''Gamma'' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:''Gamma'' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:''Gamma'' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name ,A', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name "",A', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name " ",A', 'used=No|||0||InvalidOptionString:'' '' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'' '' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'' '' is not an option. The existing options are: Alpha,Beta');
        O.Verify();
    end;







    [Test]
    procedure RecordId_ValueForms_Enum_After()
    var
        O: Codeunit "Probe Observer";
    begin
        Row(O, 'num A,Beta', '92038: A,Beta');
        Row(O, 'num A,1', '92038: A,1');
        Row(O, 'num A,"Beta"', '92038: A,"Beta"');
        Row(O, 'num A,beta', '92038: A,beta');
        Row(O, 'num A,Gamma', '92038: A,Gamma');
        Row(O, 'num A,', '92038: A,');
        Row(O, 'num A,""', '92038: A,""');
        Row(O, 'num A," "', '92038: A," "');
        Row(O, 'name A,Beta', 'ERK Code Enum: A,Beta');
        Row(O, 'name A,1', 'ERK Code Enum: A,1');
        Row(O, 'name A,"Beta"', 'ERK Code Enum: A,"Beta"');
        Row(O, 'name A,beta', 'ERK Code Enum: A,beta');
        Row(O, 'name A,Gamma', 'ERK Code Enum: A,Gamma');
        Row(O, 'name A,', 'ERK Code Enum: A,');
        Row(O, 'name A,""', 'ERK Code Enum: A,""');
        Row(O, 'name A," "', 'ERK Code Enum: A," "');
        O.Expect('num A,Beta', 'used=Yes|ERK Code Enum: A,Beta|ERK Code Enum: A,1|92038|[A][1]|: prior=Yes|ERK Code Enum: A,Beta stmt=ok|ERK Code Enum: A,Beta xml=Yes|ERK Code Enum: A,Beta|ERK Code Enum: A,1|[A][1]|:');
        O.Expect('num A,1', 'used=Yes|ERK Code Enum: A,Beta|ERK Code Enum: A,1|92038|[A][1]|: prior=Yes|ERK Code Enum: A,Beta stmt=ok|ERK Code Enum: A,Beta xml=Yes|ERK Code Enum: A,Beta|ERK Code Enum: A,1|[A][1]|:');
        O.Expect('num A,"Beta"', 'used=Yes|ERK Code Enum: A,Beta|ERK Code Enum: A,1|92038|[A][1]|: prior=Yes|ERK Code Enum: A,Beta stmt=ok|ERK Code Enum: A,Beta xml=Yes|ERK Code Enum: A,Beta|ERK Code Enum: A,1|[A][1]|:');
        O.Expect('num A,beta', 'used=Yes|ERK Code Enum: A,Beta|ERK Code Enum: A,1|92038|[A][1]|: prior=Yes|ERK Code Enum: A,Beta stmt=ok|ERK Code Enum: A,Beta xml=Yes|ERK Code Enum: A,Beta|ERK Code Enum: A,1|[A][1]|:');
        O.Expect('num A,Gamma', 'used=No|||0||InvalidOptionString:''Gamma'' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:''Gamma'' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:''Gamma'' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num A,', 'used=Yes|ERK Code Enum: A|ERK Code Enum: A|92038|[A][0]|: prior=Yes|ERK Code Enum: A stmt=ok|ERK Code Enum: A xml=Yes|ERK Code Enum: A|ERK Code Enum: A|[A][0]|:');
        O.Expect('num A,""', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num A," "', 'used=No|||0||InvalidOptionString:'' '' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'' '' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'' '' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name A,Beta', 'used=Yes|ERK Code Enum: A,Beta|ERK Code Enum: A,1|92038|[A][1]|: prior=Yes|ERK Code Enum: A,Beta stmt=ok|ERK Code Enum: A,Beta xml=Yes|ERK Code Enum: A,Beta|ERK Code Enum: A,1|[A][1]|:');
        O.Expect('name A,1', 'used=Yes|ERK Code Enum: A,Beta|ERK Code Enum: A,1|92038|[A][1]|: prior=Yes|ERK Code Enum: A,Beta stmt=ok|ERK Code Enum: A,Beta xml=Yes|ERK Code Enum: A,Beta|ERK Code Enum: A,1|[A][1]|:');
        O.Expect('name A,"Beta"', 'used=Yes|ERK Code Enum: A,Beta|ERK Code Enum: A,1|92038|[A][1]|: prior=Yes|ERK Code Enum: A,Beta stmt=ok|ERK Code Enum: A,Beta xml=Yes|ERK Code Enum: A,Beta|ERK Code Enum: A,1|[A][1]|:');
        O.Expect('name A,beta', 'used=Yes|ERK Code Enum: A,Beta|ERK Code Enum: A,1|92038|[A][1]|: prior=Yes|ERK Code Enum: A,Beta stmt=ok|ERK Code Enum: A,Beta xml=Yes|ERK Code Enum: A,Beta|ERK Code Enum: A,1|[A][1]|:');
        O.Expect('name A,Gamma', 'used=No|||0||InvalidOptionString:''Gamma'' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:''Gamma'' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:''Gamma'' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name A,', 'used=Yes|ERK Code Enum: A|ERK Code Enum: A|92038|[A][0]|: prior=Yes|ERK Code Enum: A stmt=ok|ERK Code Enum: A xml=Yes|ERK Code Enum: A|ERK Code Enum: A|[A][0]|:');
        O.Expect('name A,""', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name A," "', 'used=No|||0||InvalidOptionString:'' '' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'' '' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'' '' is not an option. The existing options are: Alpha,Beta');
        O.Verify();
    end;







    [Test]
    procedure RecordId_ValueForms_Boolean_One()
    var
        O: Codeunit "Probe Observer";
    begin
        Row(O, 'num Yes', '92017: Yes');
        Row(O, 'num No', '92017: No');
        Row(O, 'num true', '92017: true');
        Row(O, 'num false', '92017: false');
        Row(O, 'num 0', '92017: 0');
        Row(O, 'num 1', '92017: 1');
        Row(O, 'num yes', '92017: yes');
        Row(O, 'num "No"', '92017: "No"');
        Row(O, 'num maybe', '92017: maybe');
        Row(O, 'num <empty>', '92017: ');
        Row(O, 'num ""', '92017: ""');
        Row(O, 'num " "', '92017: " "');
        Row(O, 'name Yes', 'ERK Boolean: Yes');
        Row(O, 'name No', 'ERK Boolean: No');
        Row(O, 'name true', 'ERK Boolean: true');
        Row(O, 'name false', 'ERK Boolean: false');
        Row(O, 'name 0', 'ERK Boolean: 0');
        Row(O, 'name 1', 'ERK Boolean: 1');
        Row(O, 'name yes', 'ERK Boolean: yes');
        Row(O, 'name "No"', 'ERK Boolean: "No"');
        Row(O, 'name maybe', 'ERK Boolean: maybe');
        Row(O, 'name <empty>', 'ERK Boolean: ');
        Row(O, 'name ""', 'ERK Boolean: ""');
        Row(O, 'name " "', 'ERK Boolean: " "');
        O.Expect('num Yes', 'used=Yes|ERK Boolean: Yes|ERK Boolean: true|92017|[true]|: prior=Yes|ERK Boolean: Yes stmt=ok|ERK Boolean: Yes xml=No||||Evaluate:The value "Yes" can''t be evaluated into type Boolean.');
        O.Expect('num No', 'used=Yes|ERK Boolean: No|ERK Boolean: false|92017|[false]|: prior=Yes|ERK Boolean: No stmt=ok|ERK Boolean: No xml=No||||Evaluate:The value "No" can''t be evaluated into type Boolean.');
        O.Expect('num true', 'used=Yes|ERK Boolean: Yes|ERK Boolean: true|92017|[true]|: prior=Yes|ERK Boolean: Yes stmt=ok|ERK Boolean: Yes xml=Yes|ERK Boolean: Yes|ERK Boolean: true|[true]|:');
        O.Expect('num false', 'used=Yes|ERK Boolean: No|ERK Boolean: false|92017|[false]|: prior=Yes|ERK Boolean: No stmt=ok|ERK Boolean: No xml=Yes|ERK Boolean: No|ERK Boolean: false|[false]|:');
        O.Expect('num 0', 'used=Yes|ERK Boolean: No|ERK Boolean: false|92017|[false]|: prior=Yes|ERK Boolean: No stmt=ok|ERK Boolean: No xml=Yes|ERK Boolean: No|ERK Boolean: false|[false]|:');
        O.Expect('num 1', 'used=Yes|ERK Boolean: Yes|ERK Boolean: true|92017|[true]|: prior=Yes|ERK Boolean: Yes stmt=ok|ERK Boolean: Yes xml=Yes|ERK Boolean: Yes|ERK Boolean: true|[true]|:');
        O.Expect('num yes', 'used=Yes|ERK Boolean: Yes|ERK Boolean: true|92017|[true]|: prior=Yes|ERK Boolean: Yes stmt=ok|ERK Boolean: Yes xml=No||||Evaluate:The value "yes" can''t be evaluated into type Boolean.');
        O.Expect('num "No"', 'used=Yes|ERK Boolean: No|ERK Boolean: false|92017|[false]|: prior=Yes|ERK Boolean: No stmt=ok|ERK Boolean: No xml=No||||Evaluate:The value "No" can''t be evaluated into type Boolean.');
        O.Expect('num maybe', 'used=No|||0||Evaluate:The value "maybe" can''t be evaluated into type Boolean. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "maybe" can''t be evaluated into type Boolean. xml=No||||Evaluate:The value "maybe" can''t be evaluated into type Boolean.');
        O.Expect('num <empty>', 'used=Yes|ERK Boolean|ERK Boolean|92017|[false]|: prior=Yes|ERK Boolean stmt=ok|ERK Boolean xml=Yes|ERK Boolean|ERK Boolean|[false]|:');
        O.Expect('num ""', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Boolean. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Boolean. xml=No||||Evaluate:The value "" can''t be evaluated into type Boolean.');
        O.Expect('num " "', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Boolean. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Boolean. xml=No||||Evaluate:The value "" can''t be evaluated into type Boolean.');
        O.Expect('name Yes', 'used=Yes|ERK Boolean: Yes|ERK Boolean: true|92017|[true]|: prior=Yes|ERK Boolean: Yes stmt=ok|ERK Boolean: Yes xml=No||||Evaluate:The value "Yes" can''t be evaluated into type Boolean.');
        O.Expect('name No', 'used=Yes|ERK Boolean: No|ERK Boolean: false|92017|[false]|: prior=Yes|ERK Boolean: No stmt=ok|ERK Boolean: No xml=No||||Evaluate:The value "No" can''t be evaluated into type Boolean.');
        O.Expect('name true', 'used=Yes|ERK Boolean: Yes|ERK Boolean: true|92017|[true]|: prior=Yes|ERK Boolean: Yes stmt=ok|ERK Boolean: Yes xml=Yes|ERK Boolean: Yes|ERK Boolean: true|[true]|:');
        O.Expect('name false', 'used=Yes|ERK Boolean: No|ERK Boolean: false|92017|[false]|: prior=Yes|ERK Boolean: No stmt=ok|ERK Boolean: No xml=Yes|ERK Boolean: No|ERK Boolean: false|[false]|:');
        O.Expect('name 0', 'used=Yes|ERK Boolean: No|ERK Boolean: false|92017|[false]|: prior=Yes|ERK Boolean: No stmt=ok|ERK Boolean: No xml=Yes|ERK Boolean: No|ERK Boolean: false|[false]|:');
        O.Expect('name 1', 'used=Yes|ERK Boolean: Yes|ERK Boolean: true|92017|[true]|: prior=Yes|ERK Boolean: Yes stmt=ok|ERK Boolean: Yes xml=Yes|ERK Boolean: Yes|ERK Boolean: true|[true]|:');
        O.Expect('name yes', 'used=Yes|ERK Boolean: Yes|ERK Boolean: true|92017|[true]|: prior=Yes|ERK Boolean: Yes stmt=ok|ERK Boolean: Yes xml=No||||Evaluate:The value "yes" can''t be evaluated into type Boolean.');
        O.Expect('name "No"', 'used=Yes|ERK Boolean: No|ERK Boolean: false|92017|[false]|: prior=Yes|ERK Boolean: No stmt=ok|ERK Boolean: No xml=No||||Evaluate:The value "No" can''t be evaluated into type Boolean.');
        O.Expect('name maybe', 'used=No|||0||Evaluate:The value "maybe" can''t be evaluated into type Boolean. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "maybe" can''t be evaluated into type Boolean. xml=No||||Evaluate:The value "maybe" can''t be evaluated into type Boolean.');
        O.Expect('name <empty>', 'used=Yes|ERK Boolean|ERK Boolean|92017|[false]|: prior=Yes|ERK Boolean stmt=ok|ERK Boolean xml=Yes|ERK Boolean|ERK Boolean|[false]|:');
        O.Expect('name ""', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Boolean. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Boolean. xml=No||||Evaluate:The value "" can''t be evaluated into type Boolean.');
        O.Expect('name " "', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Boolean. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Boolean. xml=No||||Evaluate:The value "" can''t be evaluated into type Boolean.');
        O.Verify();
    end;









    [Test]
    procedure RecordId_ValueForms_Boolean_Before()
    var
        O: Codeunit "Probe Observer";
    begin
        Row(O, 'num Yes,A', '92028: Yes,A');
        Row(O, 'num No,A', '92028: No,A');
        Row(O, 'num true,A', '92028: true,A');
        Row(O, 'num false,A', '92028: false,A');
        Row(O, 'num 0,A', '92028: 0,A');
        Row(O, 'num 1,A', '92028: 1,A');
        Row(O, 'num yes,A', '92028: yes,A');
        Row(O, 'num "No",A', '92028: "No",A');
        Row(O, 'num maybe,A', '92028: maybe,A');
        Row(O, 'num ,A', '92028: ,A');
        Row(O, 'num "",A', '92028: "",A');
        Row(O, 'num " ",A', '92028: " ",A');
        Row(O, 'name Yes,A', 'ERK Boolean Code: Yes,A');
        Row(O, 'name No,A', 'ERK Boolean Code: No,A');
        Row(O, 'name true,A', 'ERK Boolean Code: true,A');
        Row(O, 'name false,A', 'ERK Boolean Code: false,A');
        Row(O, 'name 0,A', 'ERK Boolean Code: 0,A');
        Row(O, 'name 1,A', 'ERK Boolean Code: 1,A');
        Row(O, 'name yes,A', 'ERK Boolean Code: yes,A');
        Row(O, 'name "No",A', 'ERK Boolean Code: "No",A');
        Row(O, 'name maybe,A', 'ERK Boolean Code: maybe,A');
        Row(O, 'name ,A', 'ERK Boolean Code: ,A');
        Row(O, 'name "",A', 'ERK Boolean Code: "",A');
        Row(O, 'name " ",A', 'ERK Boolean Code: " ",A');
        O.Expect('num Yes,A', 'used=Yes|ERK Boolean Code: Yes,A|ERK Boolean Code: true,A|92028|[true][A]|: prior=Yes|ERK Boolean Code: Yes,A stmt=ok|ERK Boolean Code: Yes,A xml=No||||Evaluate:The value "Yes" can''t be evaluated into type Boolean.');
        O.Expect('num No,A', 'used=Yes|ERK Boolean Code: No,A|ERK Boolean Code: false,A|92028|[false][A]|: prior=Yes|ERK Boolean Code: No,A stmt=ok|ERK Boolean Code: No,A xml=No||||Evaluate:The value "No" can''t be evaluated into type Boolean.');
        O.Expect('num true,A', 'used=Yes|ERK Boolean Code: Yes,A|ERK Boolean Code: true,A|92028|[true][A]|: prior=Yes|ERK Boolean Code: Yes,A stmt=ok|ERK Boolean Code: Yes,A xml=Yes|ERK Boolean Code: Yes,A|ERK Boolean Code: true,A|[true][A]|:');
        O.Expect('num false,A', 'used=Yes|ERK Boolean Code: No,A|ERK Boolean Code: false,A|92028|[false][A]|: prior=Yes|ERK Boolean Code: No,A stmt=ok|ERK Boolean Code: No,A xml=Yes|ERK Boolean Code: No,A|ERK Boolean Code: false,A|[false][A]|:');
        O.Expect('num 0,A', 'used=Yes|ERK Boolean Code: No,A|ERK Boolean Code: false,A|92028|[false][A]|: prior=Yes|ERK Boolean Code: No,A stmt=ok|ERK Boolean Code: No,A xml=Yes|ERK Boolean Code: No,A|ERK Boolean Code: false,A|[false][A]|:');
        O.Expect('num 1,A', 'used=Yes|ERK Boolean Code: Yes,A|ERK Boolean Code: true,A|92028|[true][A]|: prior=Yes|ERK Boolean Code: Yes,A stmt=ok|ERK Boolean Code: Yes,A xml=Yes|ERK Boolean Code: Yes,A|ERK Boolean Code: true,A|[true][A]|:');
        O.Expect('num yes,A', 'used=Yes|ERK Boolean Code: Yes,A|ERK Boolean Code: true,A|92028|[true][A]|: prior=Yes|ERK Boolean Code: Yes,A stmt=ok|ERK Boolean Code: Yes,A xml=No||||Evaluate:The value "yes" can''t be evaluated into type Boolean.');
        O.Expect('num "No",A', 'used=Yes|ERK Boolean Code: No,A|ERK Boolean Code: false,A|92028|[false][A]|: prior=Yes|ERK Boolean Code: No,A stmt=ok|ERK Boolean Code: No,A xml=No||||Evaluate:The value "No" can''t be evaluated into type Boolean.');
        O.Expect('num maybe,A', 'used=No|||0||Evaluate:The value "maybe" can''t be evaluated into type Boolean. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "maybe" can''t be evaluated into type Boolean. xml=No||||Evaluate:The value "maybe" can''t be evaluated into type Boolean.');
        O.Expect('num ,A', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Boolean. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Boolean. xml=No||||Evaluate:The value "" can''t be evaluated into type Boolean.');
        O.Expect('num "",A', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Boolean. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Boolean. xml=No||||Evaluate:The value "" can''t be evaluated into type Boolean.');
        O.Expect('num " ",A', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Boolean. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Boolean. xml=No||||Evaluate:The value "" can''t be evaluated into type Boolean.');
        O.Expect('name Yes,A', 'used=Yes|ERK Boolean Code: Yes,A|ERK Boolean Code: true,A|92028|[true][A]|: prior=Yes|ERK Boolean Code: Yes,A stmt=ok|ERK Boolean Code: Yes,A xml=No||||Evaluate:The value "Yes" can''t be evaluated into type Boolean.');
        O.Expect('name No,A', 'used=Yes|ERK Boolean Code: No,A|ERK Boolean Code: false,A|92028|[false][A]|: prior=Yes|ERK Boolean Code: No,A stmt=ok|ERK Boolean Code: No,A xml=No||||Evaluate:The value "No" can''t be evaluated into type Boolean.');
        O.Expect('name true,A', 'used=Yes|ERK Boolean Code: Yes,A|ERK Boolean Code: true,A|92028|[true][A]|: prior=Yes|ERK Boolean Code: Yes,A stmt=ok|ERK Boolean Code: Yes,A xml=Yes|ERK Boolean Code: Yes,A|ERK Boolean Code: true,A|[true][A]|:');
        O.Expect('name false,A', 'used=Yes|ERK Boolean Code: No,A|ERK Boolean Code: false,A|92028|[false][A]|: prior=Yes|ERK Boolean Code: No,A stmt=ok|ERK Boolean Code: No,A xml=Yes|ERK Boolean Code: No,A|ERK Boolean Code: false,A|[false][A]|:');
        O.Expect('name 0,A', 'used=Yes|ERK Boolean Code: No,A|ERK Boolean Code: false,A|92028|[false][A]|: prior=Yes|ERK Boolean Code: No,A stmt=ok|ERK Boolean Code: No,A xml=Yes|ERK Boolean Code: No,A|ERK Boolean Code: false,A|[false][A]|:');
        O.Expect('name 1,A', 'used=Yes|ERK Boolean Code: Yes,A|ERK Boolean Code: true,A|92028|[true][A]|: prior=Yes|ERK Boolean Code: Yes,A stmt=ok|ERK Boolean Code: Yes,A xml=Yes|ERK Boolean Code: Yes,A|ERK Boolean Code: true,A|[true][A]|:');
        O.Expect('name yes,A', 'used=Yes|ERK Boolean Code: Yes,A|ERK Boolean Code: true,A|92028|[true][A]|: prior=Yes|ERK Boolean Code: Yes,A stmt=ok|ERK Boolean Code: Yes,A xml=No||||Evaluate:The value "yes" can''t be evaluated into type Boolean.');
        O.Expect('name "No",A', 'used=Yes|ERK Boolean Code: No,A|ERK Boolean Code: false,A|92028|[false][A]|: prior=Yes|ERK Boolean Code: No,A stmt=ok|ERK Boolean Code: No,A xml=No||||Evaluate:The value "No" can''t be evaluated into type Boolean.');
        O.Expect('name maybe,A', 'used=No|||0||Evaluate:The value "maybe" can''t be evaluated into type Boolean. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "maybe" can''t be evaluated into type Boolean. xml=No||||Evaluate:The value "maybe" can''t be evaluated into type Boolean.');
        O.Expect('name ,A', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Boolean. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Boolean. xml=No||||Evaluate:The value "" can''t be evaluated into type Boolean.');
        O.Expect('name "",A', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Boolean. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Boolean. xml=No||||Evaluate:The value "" can''t be evaluated into type Boolean.');
        O.Expect('name " ",A', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Boolean. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Boolean. xml=No||||Evaluate:The value "" can''t be evaluated into type Boolean.');
        O.Verify();
    end;









    [Test]
    procedure RecordId_ValueForms_Boolean_After()
    var
        O: Codeunit "Probe Observer";
    begin
        Row(O, 'num A,Yes', '92039: A,Yes');
        Row(O, 'num A,No', '92039: A,No');
        Row(O, 'num A,true', '92039: A,true');
        Row(O, 'num A,false', '92039: A,false');
        Row(O, 'num A,0', '92039: A,0');
        Row(O, 'num A,1', '92039: A,1');
        Row(O, 'num A,yes', '92039: A,yes');
        Row(O, 'num A,"No"', '92039: A,"No"');
        Row(O, 'num A,maybe', '92039: A,maybe');
        Row(O, 'num A,', '92039: A,');
        Row(O, 'num A,""', '92039: A,""');
        Row(O, 'num A," "', '92039: A," "');
        Row(O, 'name A,Yes', 'ERK Code Boolean: A,Yes');
        Row(O, 'name A,No', 'ERK Code Boolean: A,No');
        Row(O, 'name A,true', 'ERK Code Boolean: A,true');
        Row(O, 'name A,false', 'ERK Code Boolean: A,false');
        Row(O, 'name A,0', 'ERK Code Boolean: A,0');
        Row(O, 'name A,1', 'ERK Code Boolean: A,1');
        Row(O, 'name A,yes', 'ERK Code Boolean: A,yes');
        Row(O, 'name A,"No"', 'ERK Code Boolean: A,"No"');
        Row(O, 'name A,maybe', 'ERK Code Boolean: A,maybe');
        Row(O, 'name A,', 'ERK Code Boolean: A,');
        Row(O, 'name A,""', 'ERK Code Boolean: A,""');
        Row(O, 'name A," "', 'ERK Code Boolean: A," "');
        O.Expect('num A,Yes', 'used=Yes|ERK Code Boolean: A,Yes|ERK Code Boolean: A,true|92039|[A][true]|: prior=Yes|ERK Code Boolean: A,Yes stmt=ok|ERK Code Boolean: A,Yes xml=No||||Evaluate:The value "Yes" can''t be evaluated into type Boolean.');
        O.Expect('num A,No', 'used=Yes|ERK Code Boolean: A,No|ERK Code Boolean: A,false|92039|[A][false]|: prior=Yes|ERK Code Boolean: A,No stmt=ok|ERK Code Boolean: A,No xml=No||||Evaluate:The value "No" can''t be evaluated into type Boolean.');
        O.Expect('num A,true', 'used=Yes|ERK Code Boolean: A,Yes|ERK Code Boolean: A,true|92039|[A][true]|: prior=Yes|ERK Code Boolean: A,Yes stmt=ok|ERK Code Boolean: A,Yes xml=Yes|ERK Code Boolean: A,Yes|ERK Code Boolean: A,true|[A][true]|:');
        O.Expect('num A,false', 'used=Yes|ERK Code Boolean: A,No|ERK Code Boolean: A,false|92039|[A][false]|: prior=Yes|ERK Code Boolean: A,No stmt=ok|ERK Code Boolean: A,No xml=Yes|ERK Code Boolean: A,No|ERK Code Boolean: A,false|[A][false]|:');
        O.Expect('num A,0', 'used=Yes|ERK Code Boolean: A,No|ERK Code Boolean: A,false|92039|[A][false]|: prior=Yes|ERK Code Boolean: A,No stmt=ok|ERK Code Boolean: A,No xml=Yes|ERK Code Boolean: A,No|ERK Code Boolean: A,false|[A][false]|:');
        O.Expect('num A,1', 'used=Yes|ERK Code Boolean: A,Yes|ERK Code Boolean: A,true|92039|[A][true]|: prior=Yes|ERK Code Boolean: A,Yes stmt=ok|ERK Code Boolean: A,Yes xml=Yes|ERK Code Boolean: A,Yes|ERK Code Boolean: A,true|[A][true]|:');
        O.Expect('num A,yes', 'used=Yes|ERK Code Boolean: A,Yes|ERK Code Boolean: A,true|92039|[A][true]|: prior=Yes|ERK Code Boolean: A,Yes stmt=ok|ERK Code Boolean: A,Yes xml=No||||Evaluate:The value "yes" can''t be evaluated into type Boolean.');
        O.Expect('num A,"No"', 'used=Yes|ERK Code Boolean: A,No|ERK Code Boolean: A,false|92039|[A][false]|: prior=Yes|ERK Code Boolean: A,No stmt=ok|ERK Code Boolean: A,No xml=No||||Evaluate:The value "No" can''t be evaluated into type Boolean.');
        O.Expect('num A,maybe', 'used=No|||0||Evaluate:The value "maybe" can''t be evaluated into type Boolean. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "maybe" can''t be evaluated into type Boolean. xml=No||||Evaluate:The value "maybe" can''t be evaluated into type Boolean.');
        O.Expect('num A,', 'used=Yes|ERK Code Boolean: A|ERK Code Boolean: A|92039|[A][false]|: prior=Yes|ERK Code Boolean: A stmt=ok|ERK Code Boolean: A xml=Yes|ERK Code Boolean: A|ERK Code Boolean: A|[A][false]|:');
        O.Expect('num A,""', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Boolean. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Boolean. xml=No||||Evaluate:The value "" can''t be evaluated into type Boolean.');
        O.Expect('num A," "', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Boolean. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Boolean. xml=No||||Evaluate:The value "" can''t be evaluated into type Boolean.');
        O.Expect('name A,Yes', 'used=Yes|ERK Code Boolean: A,Yes|ERK Code Boolean: A,true|92039|[A][true]|: prior=Yes|ERK Code Boolean: A,Yes stmt=ok|ERK Code Boolean: A,Yes xml=No||||Evaluate:The value "Yes" can''t be evaluated into type Boolean.');
        O.Expect('name A,No', 'used=Yes|ERK Code Boolean: A,No|ERK Code Boolean: A,false|92039|[A][false]|: prior=Yes|ERK Code Boolean: A,No stmt=ok|ERK Code Boolean: A,No xml=No||||Evaluate:The value "No" can''t be evaluated into type Boolean.');
        O.Expect('name A,true', 'used=Yes|ERK Code Boolean: A,Yes|ERK Code Boolean: A,true|92039|[A][true]|: prior=Yes|ERK Code Boolean: A,Yes stmt=ok|ERK Code Boolean: A,Yes xml=Yes|ERK Code Boolean: A,Yes|ERK Code Boolean: A,true|[A][true]|:');
        O.Expect('name A,false', 'used=Yes|ERK Code Boolean: A,No|ERK Code Boolean: A,false|92039|[A][false]|: prior=Yes|ERK Code Boolean: A,No stmt=ok|ERK Code Boolean: A,No xml=Yes|ERK Code Boolean: A,No|ERK Code Boolean: A,false|[A][false]|:');
        O.Expect('name A,0', 'used=Yes|ERK Code Boolean: A,No|ERK Code Boolean: A,false|92039|[A][false]|: prior=Yes|ERK Code Boolean: A,No stmt=ok|ERK Code Boolean: A,No xml=Yes|ERK Code Boolean: A,No|ERK Code Boolean: A,false|[A][false]|:');
        O.Expect('name A,1', 'used=Yes|ERK Code Boolean: A,Yes|ERK Code Boolean: A,true|92039|[A][true]|: prior=Yes|ERK Code Boolean: A,Yes stmt=ok|ERK Code Boolean: A,Yes xml=Yes|ERK Code Boolean: A,Yes|ERK Code Boolean: A,true|[A][true]|:');
        O.Expect('name A,yes', 'used=Yes|ERK Code Boolean: A,Yes|ERK Code Boolean: A,true|92039|[A][true]|: prior=Yes|ERK Code Boolean: A,Yes stmt=ok|ERK Code Boolean: A,Yes xml=No||||Evaluate:The value "yes" can''t be evaluated into type Boolean.');
        O.Expect('name A,"No"', 'used=Yes|ERK Code Boolean: A,No|ERK Code Boolean: A,false|92039|[A][false]|: prior=Yes|ERK Code Boolean: A,No stmt=ok|ERK Code Boolean: A,No xml=No||||Evaluate:The value "No" can''t be evaluated into type Boolean.');
        O.Expect('name A,maybe', 'used=No|||0||Evaluate:The value "maybe" can''t be evaluated into type Boolean. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "maybe" can''t be evaluated into type Boolean. xml=No||||Evaluate:The value "maybe" can''t be evaluated into type Boolean.');
        O.Expect('name A,', 'used=Yes|ERK Code Boolean: A|ERK Code Boolean: A|92039|[A][false]|: prior=Yes|ERK Code Boolean: A stmt=ok|ERK Code Boolean: A xml=Yes|ERK Code Boolean: A|ERK Code Boolean: A|[A][false]|:');
        O.Expect('name A,""', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Boolean. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Boolean. xml=No||||Evaluate:The value "" can''t be evaluated into type Boolean.');
        O.Expect('name A," "', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Boolean. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Boolean. xml=No||||Evaluate:The value "" can''t be evaluated into type Boolean.');
        O.Verify();
    end;









    [Test]
    procedure RecordId_ValueForms_Date_One()
    var
        O: Codeunit "Probe Observer";
    begin
        Row(O, 'num 20240102', '92018: 20240102');
        Row(O, 'num 2024-01-02', '92018: 2024-01-02');
        Row(O, 'num 01/02/24', '92018: 01/02/24');
        Row(O, 'num "01/02/24"', '92018: "01/02/24"');
        Row(O, 'num abc', '92018: abc');
        Row(O, 'num "20240102', '92018: "20240102');
        Row(O, 'num "20240102"x', '92018: "20240102"x');
        Row(O, 'num <empty>', '92018: ');
        Row(O, 'num ""', '92018: ""');
        Row(O, 'num " "', '92018: " "');
        Row(O, 'name 20240102', 'ERK Date: 20240102');
        Row(O, 'name 2024-01-02', 'ERK Date: 2024-01-02');
        Row(O, 'name 01/02/24', 'ERK Date: 01/02/24');
        Row(O, 'name "01/02/24"', 'ERK Date: "01/02/24"');
        Row(O, 'name abc', 'ERK Date: abc');
        Row(O, 'name "20240102', 'ERK Date: "20240102');
        Row(O, 'name "20240102"x', 'ERK Date: "20240102"x');
        Row(O, 'name <empty>', 'ERK Date: ');
        Row(O, 'name ""', 'ERK Date: ""');
        Row(O, 'name " "', 'ERK Date: " "');
        O.Expect('num 20240102', 'used=No|||0||Evaluate:The format of the Date ''20240102'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The format of the Date ''20240102'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. xml=No||||Evaluate:The format of the Date ''20240102'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('num 2024-01-02', 'used=Yes|ERK Date: 01/02/24|ERK Date: 2024-01-02|92018|[2024-01-02]|: prior=Yes|ERK Date: 01/02/24 stmt=ok|ERK Date: 01/02/24 xml=Yes|ERK Date: 01/02/24|ERK Date: 2024-01-02|[2024-01-02]|:');
        O.Expect('num 01/02/24', 'used=Yes|ERK Date: 01/02/24|ERK Date: 2024-01-02|92018|[2024-01-02]|: prior=Yes|ERK Date: 01/02/24 stmt=ok|ERK Date: 01/02/24 xml=No||||Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('num "01/02/24"', 'used=Yes|ERK Date: 01/02/24|ERK Date: 2024-01-02|92018|[2024-01-02]|: prior=Yes|ERK Date: 01/02/24 stmt=ok|ERK Date: 01/02/24 xml=No||||Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('num abc', 'used=No|||0||Evaluate:The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. xml=No||||Evaluate:The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('num "20240102', 'used=No|||0||Evaluate:The value "92018: "20240102" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "92018: "20240102" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "92018: "20240102" can''t be evaluated into type RecordID.');
        O.Expect('num "20240102"x', 'used=No|||0||Evaluate:The value "92018: "20240102"x" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "92018: "20240102"x" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "92018: "20240102"x" can''t be evaluated into type RecordID.');
        O.Expect('num <empty>', 'used=Yes|ERK Date|ERK Date|92018|[]|: prior=Yes|ERK Date stmt=ok|ERK Date xml=Yes|ERK Date|ERK Date|[]|:');
        O.Expect('num ""', 'used=Yes|ERK Date: ""|ERK Date: ""|92018|[]|: prior=Yes|ERK Date: "" stmt=ok|ERK Date: "" xml=Yes|ERK Date: ""|ERK Date: ""|[]|:');
        O.Expect('num " "', 'used=Yes|ERK Date: ""|ERK Date: ""|92018|[]|: prior=Yes|ERK Date: "" stmt=ok|ERK Date: "" xml=Yes|ERK Date: ""|ERK Date: ""|[]|:');
        O.Expect('name 20240102', 'used=No|||0||Evaluate:The format of the Date ''20240102'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The format of the Date ''20240102'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. xml=No||||Evaluate:The format of the Date ''20240102'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('name 2024-01-02', 'used=Yes|ERK Date: 01/02/24|ERK Date: 2024-01-02|92018|[2024-01-02]|: prior=Yes|ERK Date: 01/02/24 stmt=ok|ERK Date: 01/02/24 xml=Yes|ERK Date: 01/02/24|ERK Date: 2024-01-02|[2024-01-02]|:');
        O.Expect('name 01/02/24', 'used=Yes|ERK Date: 01/02/24|ERK Date: 2024-01-02|92018|[2024-01-02]|: prior=Yes|ERK Date: 01/02/24 stmt=ok|ERK Date: 01/02/24 xml=No||||Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('name "01/02/24"', 'used=Yes|ERK Date: 01/02/24|ERK Date: 2024-01-02|92018|[2024-01-02]|: prior=Yes|ERK Date: 01/02/24 stmt=ok|ERK Date: 01/02/24 xml=No||||Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('name abc', 'used=No|||0||Evaluate:The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. xml=No||||Evaluate:The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('name "20240102', 'used=No|||0||Evaluate:The value "ERK Date: "20240102" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "ERK Date: "20240102" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "ERK Date: "20240102" can''t be evaluated into type RecordID.');
        O.Expect('name "20240102"x', 'used=No|||0||Evaluate:The value "ERK Date: "20240102"x" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "ERK Date: "20240102"x" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "ERK Date: "20240102"x" can''t be evaluated into type RecordID.');
        O.Expect('name <empty>', 'used=Yes|ERK Date|ERK Date|92018|[]|: prior=Yes|ERK Date stmt=ok|ERK Date xml=Yes|ERK Date|ERK Date|[]|:');
        O.Expect('name ""', 'used=Yes|ERK Date: ""|ERK Date: ""|92018|[]|: prior=Yes|ERK Date: "" stmt=ok|ERK Date: "" xml=Yes|ERK Date: ""|ERK Date: ""|[]|:');
        O.Expect('name " "', 'used=Yes|ERK Date: ""|ERK Date: ""|92018|[]|: prior=Yes|ERK Date: "" stmt=ok|ERK Date: "" xml=Yes|ERK Date: ""|ERK Date: ""|[]|:');
        O.Verify();
    end;








    [Test]
    procedure RecordId_ValueForms_Date_Before()
    var
        O: Codeunit "Probe Observer";
    begin
        Row(O, 'num 20240102,A', '92029: 20240102,A');
        Row(O, 'num 2024-01-02,A', '92029: 2024-01-02,A');
        Row(O, 'num 01/02/24,A', '92029: 01/02/24,A');
        Row(O, 'num "01/02/24",A', '92029: "01/02/24",A');
        Row(O, 'num abc,A', '92029: abc,A');
        Row(O, 'num "20240102,A', '92029: "20240102,A');
        Row(O, 'num "20240102"x,A', '92029: "20240102"x,A');
        Row(O, 'num ,A', '92029: ,A');
        Row(O, 'num "",A', '92029: "",A');
        Row(O, 'num " ",A', '92029: " ",A');
        Row(O, 'name 20240102,A', 'ERK Date Code: 20240102,A');
        Row(O, 'name 2024-01-02,A', 'ERK Date Code: 2024-01-02,A');
        Row(O, 'name 01/02/24,A', 'ERK Date Code: 01/02/24,A');
        Row(O, 'name "01/02/24",A', 'ERK Date Code: "01/02/24",A');
        Row(O, 'name abc,A', 'ERK Date Code: abc,A');
        Row(O, 'name "20240102,A', 'ERK Date Code: "20240102,A');
        Row(O, 'name "20240102"x,A', 'ERK Date Code: "20240102"x,A');
        Row(O, 'name ,A', 'ERK Date Code: ,A');
        Row(O, 'name "",A', 'ERK Date Code: "",A');
        Row(O, 'name " ",A', 'ERK Date Code: " ",A');
        O.Expect('num 20240102,A', 'used=No|||0||Evaluate:The format of the Date ''20240102'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The format of the Date ''20240102'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. xml=No||||Evaluate:The format of the Date ''20240102'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('num 2024-01-02,A', 'used=Yes|ERK Date Code: 01/02/24,A|ERK Date Code: 2024-01-02,A|92029|[2024-01-02][A]|: prior=Yes|ERK Date Code: 01/02/24,A stmt=ok|ERK Date Code: 01/02/24,A xml=Yes|ERK Date Code: 01/02/24,A|ERK Date Code: 2024-01-02,A|[2024-01-02][A]|:');
        O.Expect('num 01/02/24,A', 'used=Yes|ERK Date Code: 01/02/24,A|ERK Date Code: 2024-01-02,A|92029|[2024-01-02][A]|: prior=Yes|ERK Date Code: 01/02/24,A stmt=ok|ERK Date Code: 01/02/24,A xml=No||||Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('num "01/02/24",A', 'used=Yes|ERK Date Code: 01/02/24,A|ERK Date Code: 2024-01-02,A|92029|[2024-01-02][A]|: prior=Yes|ERK Date Code: 01/02/24,A stmt=ok|ERK Date Code: 01/02/24,A xml=No||||Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('num abc,A', 'used=No|||0||Evaluate:The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. xml=No||||Evaluate:The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('num "20240102,A', 'used=No|||0||Evaluate:The value "92029: "20240102,A" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "92029: "20240102,A" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "92029: "20240102,A" can''t be evaluated into type RecordID.');
        O.Expect('num "20240102"x,A', 'used=No|||0||Evaluate:The value "92029: "20240102"x,A" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "92029: "20240102"x,A" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "92029: "20240102"x,A" can''t be evaluated into type RecordID.');
        O.Expect('num ,A', 'used=Yes|ERK Date Code: "",A|ERK Date Code: "",A|92029|[][A]|: prior=Yes|ERK Date Code: "",A stmt=ok|ERK Date Code: "",A xml=Yes|ERK Date Code: "",A|ERK Date Code: "",A|[][A]|:');
        O.Expect('num "",A', 'used=Yes|ERK Date Code: "",A|ERK Date Code: "",A|92029|[][A]|: prior=Yes|ERK Date Code: "",A stmt=ok|ERK Date Code: "",A xml=Yes|ERK Date Code: "",A|ERK Date Code: "",A|[][A]|:');
        O.Expect('num " ",A', 'used=Yes|ERK Date Code: "",A|ERK Date Code: "",A|92029|[][A]|: prior=Yes|ERK Date Code: "",A stmt=ok|ERK Date Code: "",A xml=Yes|ERK Date Code: "",A|ERK Date Code: "",A|[][A]|:');
        O.Expect('name 20240102,A', 'used=No|||0||Evaluate:The format of the Date ''20240102'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The format of the Date ''20240102'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. xml=No||||Evaluate:The format of the Date ''20240102'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('name 2024-01-02,A', 'used=Yes|ERK Date Code: 01/02/24,A|ERK Date Code: 2024-01-02,A|92029|[2024-01-02][A]|: prior=Yes|ERK Date Code: 01/02/24,A stmt=ok|ERK Date Code: 01/02/24,A xml=Yes|ERK Date Code: 01/02/24,A|ERK Date Code: 2024-01-02,A|[2024-01-02][A]|:');
        O.Expect('name 01/02/24,A', 'used=Yes|ERK Date Code: 01/02/24,A|ERK Date Code: 2024-01-02,A|92029|[2024-01-02][A]|: prior=Yes|ERK Date Code: 01/02/24,A stmt=ok|ERK Date Code: 01/02/24,A xml=No||||Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('name "01/02/24",A', 'used=Yes|ERK Date Code: 01/02/24,A|ERK Date Code: 2024-01-02,A|92029|[2024-01-02][A]|: prior=Yes|ERK Date Code: 01/02/24,A stmt=ok|ERK Date Code: 01/02/24,A xml=No||||Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('name abc,A', 'used=No|||0||Evaluate:The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. xml=No||||Evaluate:The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('name "20240102,A', 'used=No|||0||Evaluate:The value "ERK Date Code: "20240102,A" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "ERK Date Code: "20240102,A" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "ERK Date Code: "20240102,A" can''t be evaluated into type RecordID.');
        O.Expect('name "20240102"x,A', 'used=No|||0||Evaluate:The value "ERK Date Code: "20240102"x,A" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "ERK Date Code: "20240102"x,A" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "ERK Date Code: "20240102"x,A" can''t be evaluated into type RecordID.');
        O.Expect('name ,A', 'used=Yes|ERK Date Code: "",A|ERK Date Code: "",A|92029|[][A]|: prior=Yes|ERK Date Code: "",A stmt=ok|ERK Date Code: "",A xml=Yes|ERK Date Code: "",A|ERK Date Code: "",A|[][A]|:');
        O.Expect('name "",A', 'used=Yes|ERK Date Code: "",A|ERK Date Code: "",A|92029|[][A]|: prior=Yes|ERK Date Code: "",A stmt=ok|ERK Date Code: "",A xml=Yes|ERK Date Code: "",A|ERK Date Code: "",A|[][A]|:');
        O.Expect('name " ",A', 'used=Yes|ERK Date Code: "",A|ERK Date Code: "",A|92029|[][A]|: prior=Yes|ERK Date Code: "",A stmt=ok|ERK Date Code: "",A xml=Yes|ERK Date Code: "",A|ERK Date Code: "",A|[][A]|:');
        O.Verify();
    end;








    [Test]
    procedure RecordId_ValueForms_Date_After()
    var
        O: Codeunit "Probe Observer";
    begin
        Row(O, 'num A,20240102', '92040: A,20240102');
        Row(O, 'num A,2024-01-02', '92040: A,2024-01-02');
        Row(O, 'num A,01/02/24', '92040: A,01/02/24');
        Row(O, 'num A,"01/02/24"', '92040: A,"01/02/24"');
        Row(O, 'num A,abc', '92040: A,abc');
        Row(O, 'num A,"20240102', '92040: A,"20240102');
        Row(O, 'num A,"20240102"x', '92040: A,"20240102"x');
        Row(O, 'num A,', '92040: A,');
        Row(O, 'num A,""', '92040: A,""');
        Row(O, 'num A," "', '92040: A," "');
        Row(O, 'name A,20240102', 'ERK Code Date: A,20240102');
        Row(O, 'name A,2024-01-02', 'ERK Code Date: A,2024-01-02');
        Row(O, 'name A,01/02/24', 'ERK Code Date: A,01/02/24');
        Row(O, 'name A,"01/02/24"', 'ERK Code Date: A,"01/02/24"');
        Row(O, 'name A,abc', 'ERK Code Date: A,abc');
        Row(O, 'name A,"20240102', 'ERK Code Date: A,"20240102');
        Row(O, 'name A,"20240102"x', 'ERK Code Date: A,"20240102"x');
        Row(O, 'name A,', 'ERK Code Date: A,');
        Row(O, 'name A,""', 'ERK Code Date: A,""');
        Row(O, 'name A," "', 'ERK Code Date: A," "');
        O.Expect('num A,20240102', 'used=No|||0||Evaluate:The format of the Date ''20240102'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The format of the Date ''20240102'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. xml=No||||Evaluate:The format of the Date ''20240102'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('num A,2024-01-02', 'used=Yes|ERK Code Date: A,01/02/24|ERK Code Date: A,2024-01-02|92040|[A][2024-01-02]|: prior=Yes|ERK Code Date: A,01/02/24 stmt=ok|ERK Code Date: A,01/02/24 xml=Yes|ERK Code Date: A,01/02/24|ERK Code Date: A,2024-01-02|[A][2024-01-02]|:');
        O.Expect('num A,01/02/24', 'used=Yes|ERK Code Date: A,01/02/24|ERK Code Date: A,2024-01-02|92040|[A][2024-01-02]|: prior=Yes|ERK Code Date: A,01/02/24 stmt=ok|ERK Code Date: A,01/02/24 xml=No||||Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('num A,"01/02/24"', 'used=Yes|ERK Code Date: A,01/02/24|ERK Code Date: A,2024-01-02|92040|[A][2024-01-02]|: prior=Yes|ERK Code Date: A,01/02/24 stmt=ok|ERK Code Date: A,01/02/24 xml=No||||Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('num A,abc', 'used=No|||0||Evaluate:The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. xml=No||||Evaluate:The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('num A,"20240102', 'used=No|||0||Evaluate:The value "92040: A,"20240102" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "92040: A,"20240102" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "92040: A,"20240102" can''t be evaluated into type RecordID.');
        O.Expect('num A,"20240102"x', 'used=No|||0||Evaluate:The value "92040: A,"20240102"x" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "92040: A,"20240102"x" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "92040: A,"20240102"x" can''t be evaluated into type RecordID.');
        O.Expect('num A,', 'used=Yes|ERK Code Date: A|ERK Code Date: A|92040|[A][]|: prior=Yes|ERK Code Date: A stmt=ok|ERK Code Date: A xml=Yes|ERK Code Date: A|ERK Code Date: A|[A][]|:');
        O.Expect('num A,""', 'used=Yes|ERK Code Date: A,""|ERK Code Date: A,""|92040|[A][]|: prior=Yes|ERK Code Date: A,"" stmt=ok|ERK Code Date: A,"" xml=Yes|ERK Code Date: A,""|ERK Code Date: A,""|[A][]|:');
        O.Expect('num A," "', 'used=Yes|ERK Code Date: A,""|ERK Code Date: A,""|92040|[A][]|: prior=Yes|ERK Code Date: A,"" stmt=ok|ERK Code Date: A,"" xml=Yes|ERK Code Date: A,""|ERK Code Date: A,""|[A][]|:');
        O.Expect('name A,20240102', 'used=No|||0||Evaluate:The format of the Date ''20240102'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The format of the Date ''20240102'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. xml=No||||Evaluate:The format of the Date ''20240102'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('name A,2024-01-02', 'used=Yes|ERK Code Date: A,01/02/24|ERK Code Date: A,2024-01-02|92040|[A][2024-01-02]|: prior=Yes|ERK Code Date: A,01/02/24 stmt=ok|ERK Code Date: A,01/02/24 xml=Yes|ERK Code Date: A,01/02/24|ERK Code Date: A,2024-01-02|[A][2024-01-02]|:');
        O.Expect('name A,01/02/24', 'used=Yes|ERK Code Date: A,01/02/24|ERK Code Date: A,2024-01-02|92040|[A][2024-01-02]|: prior=Yes|ERK Code Date: A,01/02/24 stmt=ok|ERK Code Date: A,01/02/24 xml=No||||Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('name A,"01/02/24"', 'used=Yes|ERK Code Date: A,01/02/24|ERK Code Date: A,2024-01-02|92040|[A][2024-01-02]|: prior=Yes|ERK Code Date: A,01/02/24 stmt=ok|ERK Code Date: A,01/02/24 xml=No||||Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('name A,abc', 'used=No|||0||Evaluate:The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. xml=No||||Evaluate:The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('name A,"20240102', 'used=No|||0||Evaluate:The value "ERK Code Date: A,"20240102" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "ERK Code Date: A,"20240102" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "ERK Code Date: A,"20240102" can''t be evaluated into type RecordID.');
        O.Expect('name A,"20240102"x', 'used=No|||0||Evaluate:The value "ERK Code Date: A,"20240102"x" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "ERK Code Date: A,"20240102"x" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "ERK Code Date: A,"20240102"x" can''t be evaluated into type RecordID.');
        O.Expect('name A,', 'used=Yes|ERK Code Date: A|ERK Code Date: A|92040|[A][]|: prior=Yes|ERK Code Date: A stmt=ok|ERK Code Date: A xml=Yes|ERK Code Date: A|ERK Code Date: A|[A][]|:');
        O.Expect('name A,""', 'used=Yes|ERK Code Date: A,""|ERK Code Date: A,""|92040|[A][]|: prior=Yes|ERK Code Date: A,"" stmt=ok|ERK Code Date: A,"" xml=Yes|ERK Code Date: A,""|ERK Code Date: A,""|[A][]|:');
        O.Expect('name A," "', 'used=Yes|ERK Code Date: A,""|ERK Code Date: A,""|92040|[A][]|: prior=Yes|ERK Code Date: A,"" stmt=ok|ERK Code Date: A,"" xml=Yes|ERK Code Date: A,""|ERK Code Date: A,""|[A][]|:');
        O.Verify();
    end;








    [Test]
    procedure RecordId_ValueForms_Time_One()
    var
        O: Codeunit "Probe Observer";
    begin
        Row(O, 'num 10:00', '92019: 10:00');
        Row(O, 'num 100000', '92019: 100000');
        Row(O, 'num 10:00:00', '92019: 10:00:00');
        Row(O, 'num 10:00:00 AM', '92019: 10:00:00 AM');
        Row(O, 'num "10:00"', '92019: "10:00"');
        Row(O, 'num 25:00', '92019: 25:00');
        Row(O, 'num abc', '92019: abc');
        Row(O, 'num <empty>', '92019: ');
        Row(O, 'num ""', '92019: ""');
        Row(O, 'num " "', '92019: " "');
        Row(O, 'name 10:00', 'ERK Time: 10:00');
        Row(O, 'name 100000', 'ERK Time: 100000');
        Row(O, 'name 10:00:00', 'ERK Time: 10:00:00');
        Row(O, 'name 10:00:00 AM', 'ERK Time: 10:00:00 AM');
        Row(O, 'name "10:00"', 'ERK Time: "10:00"');
        Row(O, 'name 25:00', 'ERK Time: 25:00');
        Row(O, 'name abc', 'ERK Time: abc');
        Row(O, 'name <empty>', 'ERK Time: ');
        Row(O, 'name ""', 'ERK Time: ""');
        Row(O, 'name " "', 'ERK Time: " "');
        O.Expect('num 10:00', 'used=Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|92019|[10:00:00]|: prior=Yes|ERK Time: 10:00:00 AM stmt=ok|ERK Time: 10:00:00 AM xml=No||||Evaluate:The value "10:00" can''t be evaluated into type Time.');
        O.Expect('num 100000', 'used=Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|92019|[10:00:00]|: prior=Yes|ERK Time: 10:00:00 AM stmt=ok|ERK Time: 10:00:00 AM xml=No||||Evaluate:The value "100000" can''t be evaluated into type Time.');
        O.Expect('num 10:00:00', 'used=Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|92019|[10:00:00]|: prior=Yes|ERK Time: 10:00:00 AM stmt=ok|ERK Time: 10:00:00 AM xml=Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|[10:00:00]|:');
        O.Expect('num 10:00:00 AM', 'used=Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|92019|[10:00:00]|: prior=Yes|ERK Time: 10:00:00 AM stmt=ok|ERK Time: 10:00:00 AM xml=No||||Evaluate:The value "10:00:00 AM" can''t be evaluated into type Time.');
        O.Expect('num "10:00"', 'used=Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|92019|[10:00:00]|: prior=Yes|ERK Time: 10:00:00 AM stmt=ok|ERK Time: 10:00:00 AM xml=No||||Evaluate:The value "10:00" can''t be evaluated into type Time.');
        O.Expect('num 25:00', 'used=No|||0||Evaluate:The value "25:00" can''t be evaluated into type Time. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "25:00" can''t be evaluated into type Time. xml=No||||Evaluate:The value "25:00" can''t be evaluated into type Time.');
        O.Expect('num abc', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Time. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Time. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Time.');
        O.Expect('num <empty>', 'used=Yes|ERK Time|ERK Time|92019|[]|: prior=Yes|ERK Time stmt=ok|ERK Time xml=Yes|ERK Time|ERK Time|[]|:');
        O.Expect('num ""', 'used=Yes|ERK Time: ""|ERK Time: ""|92019|[]|: prior=Yes|ERK Time: "" stmt=ok|ERK Time: "" xml=Yes|ERK Time: ""|ERK Time: ""|[]|:');
        O.Expect('num " "', 'used=Yes|ERK Time: ""|ERK Time: ""|92019|[]|: prior=Yes|ERK Time: "" stmt=ok|ERK Time: "" xml=Yes|ERK Time: ""|ERK Time: ""|[]|:');
        O.Expect('name 10:00', 'used=Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|92019|[10:00:00]|: prior=Yes|ERK Time: 10:00:00 AM stmt=ok|ERK Time: 10:00:00 AM xml=No||||Evaluate:The value "10:00" can''t be evaluated into type Time.');
        O.Expect('name 100000', 'used=Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|92019|[10:00:00]|: prior=Yes|ERK Time: 10:00:00 AM stmt=ok|ERK Time: 10:00:00 AM xml=No||||Evaluate:The value "100000" can''t be evaluated into type Time.');
        O.Expect('name 10:00:00', 'used=Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|92019|[10:00:00]|: prior=Yes|ERK Time: 10:00:00 AM stmt=ok|ERK Time: 10:00:00 AM xml=Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|[10:00:00]|:');
        O.Expect('name 10:00:00 AM', 'used=Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|92019|[10:00:00]|: prior=Yes|ERK Time: 10:00:00 AM stmt=ok|ERK Time: 10:00:00 AM xml=No||||Evaluate:The value "10:00:00 AM" can''t be evaluated into type Time.');
        O.Expect('name "10:00"', 'used=Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|92019|[10:00:00]|: prior=Yes|ERK Time: 10:00:00 AM stmt=ok|ERK Time: 10:00:00 AM xml=No||||Evaluate:The value "10:00" can''t be evaluated into type Time.');
        O.Expect('name 25:00', 'used=No|||0||Evaluate:The value "25:00" can''t be evaluated into type Time. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "25:00" can''t be evaluated into type Time. xml=No||||Evaluate:The value "25:00" can''t be evaluated into type Time.');
        O.Expect('name abc', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Time. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Time. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Time.');
        O.Expect('name <empty>', 'used=Yes|ERK Time|ERK Time|92019|[]|: prior=Yes|ERK Time stmt=ok|ERK Time xml=Yes|ERK Time|ERK Time|[]|:');
        O.Expect('name ""', 'used=Yes|ERK Time: ""|ERK Time: ""|92019|[]|: prior=Yes|ERK Time: "" stmt=ok|ERK Time: "" xml=Yes|ERK Time: ""|ERK Time: ""|[]|:');
        O.Expect('name " "', 'used=Yes|ERK Time: ""|ERK Time: ""|92019|[]|: prior=Yes|ERK Time: "" stmt=ok|ERK Time: "" xml=Yes|ERK Time: ""|ERK Time: ""|[]|:');
        O.Verify();
    end;








    [Test]
    procedure RecordId_ValueForms_Time_Before()
    var
        O: Codeunit "Probe Observer";
    begin
        Row(O, 'num 10:00,A', '92030: 10:00,A');
        Row(O, 'num 100000,A', '92030: 100000,A');
        Row(O, 'num 10:00:00,A', '92030: 10:00:00,A');
        Row(O, 'num 10:00:00 AM,A', '92030: 10:00:00 AM,A');
        Row(O, 'num "10:00",A', '92030: "10:00",A');
        Row(O, 'num 25:00,A', '92030: 25:00,A');
        Row(O, 'num abc,A', '92030: abc,A');
        Row(O, 'num ,A', '92030: ,A');
        Row(O, 'num "",A', '92030: "",A');
        Row(O, 'num " ",A', '92030: " ",A');
        Row(O, 'name 10:00,A', 'ERK Time Code: 10:00,A');
        Row(O, 'name 100000,A', 'ERK Time Code: 100000,A');
        Row(O, 'name 10:00:00,A', 'ERK Time Code: 10:00:00,A');
        Row(O, 'name 10:00:00 AM,A', 'ERK Time Code: 10:00:00 AM,A');
        Row(O, 'name "10:00",A', 'ERK Time Code: "10:00",A');
        Row(O, 'name 25:00,A', 'ERK Time Code: 25:00,A');
        Row(O, 'name abc,A', 'ERK Time Code: abc,A');
        Row(O, 'name ,A', 'ERK Time Code: ,A');
        Row(O, 'name "",A', 'ERK Time Code: "",A');
        Row(O, 'name " ",A', 'ERK Time Code: " ",A');
        O.Expect('num 10:00,A', 'used=Yes|ERK Time Code: 10:00:00 AM,A|ERK Time Code: 10:00:00,A|92030|[10:00:00][A]|: prior=Yes|ERK Time Code: 10:00:00 AM,A stmt=ok|ERK Time Code: 10:00:00 AM,A xml=No||||Evaluate:The value "10:00" can''t be evaluated into type Time.');
        O.Expect('num 100000,A', 'used=Yes|ERK Time Code: 10:00:00 AM,A|ERK Time Code: 10:00:00,A|92030|[10:00:00][A]|: prior=Yes|ERK Time Code: 10:00:00 AM,A stmt=ok|ERK Time Code: 10:00:00 AM,A xml=No||||Evaluate:The value "100000" can''t be evaluated into type Time.');
        O.Expect('num 10:00:00,A', 'used=Yes|ERK Time Code: 10:00:00 AM,A|ERK Time Code: 10:00:00,A|92030|[10:00:00][A]|: prior=Yes|ERK Time Code: 10:00:00 AM,A stmt=ok|ERK Time Code: 10:00:00 AM,A xml=Yes|ERK Time Code: 10:00:00 AM,A|ERK Time Code: 10:00:00,A|[10:00:00][A]|:');
        O.Expect('num 10:00:00 AM,A', 'used=Yes|ERK Time Code: 10:00:00 AM,A|ERK Time Code: 10:00:00,A|92030|[10:00:00][A]|: prior=Yes|ERK Time Code: 10:00:00 AM,A stmt=ok|ERK Time Code: 10:00:00 AM,A xml=No||||Evaluate:The value "10:00:00 AM" can''t be evaluated into type Time.');
        O.Expect('num "10:00",A', 'used=Yes|ERK Time Code: 10:00:00 AM,A|ERK Time Code: 10:00:00,A|92030|[10:00:00][A]|: prior=Yes|ERK Time Code: 10:00:00 AM,A stmt=ok|ERK Time Code: 10:00:00 AM,A xml=No||||Evaluate:The value "10:00" can''t be evaluated into type Time.');
        O.Expect('num 25:00,A', 'used=No|||0||Evaluate:The value "25:00" can''t be evaluated into type Time. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "25:00" can''t be evaluated into type Time. xml=No||||Evaluate:The value "25:00" can''t be evaluated into type Time.');
        O.Expect('num abc,A', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Time. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Time. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Time.');
        O.Expect('num ,A', 'used=Yes|ERK Time Code: "",A|ERK Time Code: "",A|92030|[][A]|: prior=Yes|ERK Time Code: "",A stmt=ok|ERK Time Code: "",A xml=Yes|ERK Time Code: "",A|ERK Time Code: "",A|[][A]|:');
        O.Expect('num "",A', 'used=Yes|ERK Time Code: "",A|ERK Time Code: "",A|92030|[][A]|: prior=Yes|ERK Time Code: "",A stmt=ok|ERK Time Code: "",A xml=Yes|ERK Time Code: "",A|ERK Time Code: "",A|[][A]|:');
        O.Expect('num " ",A', 'used=Yes|ERK Time Code: "",A|ERK Time Code: "",A|92030|[][A]|: prior=Yes|ERK Time Code: "",A stmt=ok|ERK Time Code: "",A xml=Yes|ERK Time Code: "",A|ERK Time Code: "",A|[][A]|:');
        O.Expect('name 10:00,A', 'used=Yes|ERK Time Code: 10:00:00 AM,A|ERK Time Code: 10:00:00,A|92030|[10:00:00][A]|: prior=Yes|ERK Time Code: 10:00:00 AM,A stmt=ok|ERK Time Code: 10:00:00 AM,A xml=No||||Evaluate:The value "10:00" can''t be evaluated into type Time.');
        O.Expect('name 100000,A', 'used=Yes|ERK Time Code: 10:00:00 AM,A|ERK Time Code: 10:00:00,A|92030|[10:00:00][A]|: prior=Yes|ERK Time Code: 10:00:00 AM,A stmt=ok|ERK Time Code: 10:00:00 AM,A xml=No||||Evaluate:The value "100000" can''t be evaluated into type Time.');
        O.Expect('name 10:00:00,A', 'used=Yes|ERK Time Code: 10:00:00 AM,A|ERK Time Code: 10:00:00,A|92030|[10:00:00][A]|: prior=Yes|ERK Time Code: 10:00:00 AM,A stmt=ok|ERK Time Code: 10:00:00 AM,A xml=Yes|ERK Time Code: 10:00:00 AM,A|ERK Time Code: 10:00:00,A|[10:00:00][A]|:');
        O.Expect('name 10:00:00 AM,A', 'used=Yes|ERK Time Code: 10:00:00 AM,A|ERK Time Code: 10:00:00,A|92030|[10:00:00][A]|: prior=Yes|ERK Time Code: 10:00:00 AM,A stmt=ok|ERK Time Code: 10:00:00 AM,A xml=No||||Evaluate:The value "10:00:00 AM" can''t be evaluated into type Time.');
        O.Expect('name "10:00",A', 'used=Yes|ERK Time Code: 10:00:00 AM,A|ERK Time Code: 10:00:00,A|92030|[10:00:00][A]|: prior=Yes|ERK Time Code: 10:00:00 AM,A stmt=ok|ERK Time Code: 10:00:00 AM,A xml=No||||Evaluate:The value "10:00" can''t be evaluated into type Time.');
        O.Expect('name 25:00,A', 'used=No|||0||Evaluate:The value "25:00" can''t be evaluated into type Time. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "25:00" can''t be evaluated into type Time. xml=No||||Evaluate:The value "25:00" can''t be evaluated into type Time.');
        O.Expect('name abc,A', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Time. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Time. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Time.');
        O.Expect('name ,A', 'used=Yes|ERK Time Code: "",A|ERK Time Code: "",A|92030|[][A]|: prior=Yes|ERK Time Code: "",A stmt=ok|ERK Time Code: "",A xml=Yes|ERK Time Code: "",A|ERK Time Code: "",A|[][A]|:');
        O.Expect('name "",A', 'used=Yes|ERK Time Code: "",A|ERK Time Code: "",A|92030|[][A]|: prior=Yes|ERK Time Code: "",A stmt=ok|ERK Time Code: "",A xml=Yes|ERK Time Code: "",A|ERK Time Code: "",A|[][A]|:');
        O.Expect('name " ",A', 'used=Yes|ERK Time Code: "",A|ERK Time Code: "",A|92030|[][A]|: prior=Yes|ERK Time Code: "",A stmt=ok|ERK Time Code: "",A xml=Yes|ERK Time Code: "",A|ERK Time Code: "",A|[][A]|:');
        O.Verify();
    end;








    [Test]
    procedure RecordId_ValueForms_Time_After()
    var
        O: Codeunit "Probe Observer";
    begin
        Row(O, 'num A,10:00', '92041: A,10:00');
        Row(O, 'num A,100000', '92041: A,100000');
        Row(O, 'num A,10:00:00', '92041: A,10:00:00');
        Row(O, 'num A,10:00:00 AM', '92041: A,10:00:00 AM');
        Row(O, 'num A,"10:00"', '92041: A,"10:00"');
        Row(O, 'num A,25:00', '92041: A,25:00');
        Row(O, 'num A,abc', '92041: A,abc');
        Row(O, 'num A,', '92041: A,');
        Row(O, 'num A,""', '92041: A,""');
        Row(O, 'num A," "', '92041: A," "');
        Row(O, 'name A,10:00', 'ERK Code Time: A,10:00');
        Row(O, 'name A,100000', 'ERK Code Time: A,100000');
        Row(O, 'name A,10:00:00', 'ERK Code Time: A,10:00:00');
        Row(O, 'name A,10:00:00 AM', 'ERK Code Time: A,10:00:00 AM');
        Row(O, 'name A,"10:00"', 'ERK Code Time: A,"10:00"');
        Row(O, 'name A,25:00', 'ERK Code Time: A,25:00');
        Row(O, 'name A,abc', 'ERK Code Time: A,abc');
        Row(O, 'name A,', 'ERK Code Time: A,');
        Row(O, 'name A,""', 'ERK Code Time: A,""');
        Row(O, 'name A," "', 'ERK Code Time: A," "');
        O.Expect('num A,10:00', 'used=Yes|ERK Code Time: A,10:00:00 AM|ERK Code Time: A,10:00:00|92041|[A][10:00:00]|: prior=Yes|ERK Code Time: A,10:00:00 AM stmt=ok|ERK Code Time: A,10:00:00 AM xml=No||||Evaluate:The value "10:00" can''t be evaluated into type Time.');
        O.Expect('num A,100000', 'used=Yes|ERK Code Time: A,10:00:00 AM|ERK Code Time: A,10:00:00|92041|[A][10:00:00]|: prior=Yes|ERK Code Time: A,10:00:00 AM stmt=ok|ERK Code Time: A,10:00:00 AM xml=No||||Evaluate:The value "100000" can''t be evaluated into type Time.');
        O.Expect('num A,10:00:00', 'used=Yes|ERK Code Time: A,10:00:00 AM|ERK Code Time: A,10:00:00|92041|[A][10:00:00]|: prior=Yes|ERK Code Time: A,10:00:00 AM stmt=ok|ERK Code Time: A,10:00:00 AM xml=Yes|ERK Code Time: A,10:00:00 AM|ERK Code Time: A,10:00:00|[A][10:00:00]|:');
        O.Expect('num A,10:00:00 AM', 'used=Yes|ERK Code Time: A,10:00:00 AM|ERK Code Time: A,10:00:00|92041|[A][10:00:00]|: prior=Yes|ERK Code Time: A,10:00:00 AM stmt=ok|ERK Code Time: A,10:00:00 AM xml=No||||Evaluate:The value "10:00:00 AM" can''t be evaluated into type Time.');
        O.Expect('num A,"10:00"', 'used=Yes|ERK Code Time: A,10:00:00 AM|ERK Code Time: A,10:00:00|92041|[A][10:00:00]|: prior=Yes|ERK Code Time: A,10:00:00 AM stmt=ok|ERK Code Time: A,10:00:00 AM xml=No||||Evaluate:The value "10:00" can''t be evaluated into type Time.');
        O.Expect('num A,25:00', 'used=No|||0||Evaluate:The value "25:00" can''t be evaluated into type Time. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "25:00" can''t be evaluated into type Time. xml=No||||Evaluate:The value "25:00" can''t be evaluated into type Time.');
        O.Expect('num A,abc', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Time. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Time. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Time.');
        O.Expect('num A,', 'used=Yes|ERK Code Time: A|ERK Code Time: A|92041|[A][]|: prior=Yes|ERK Code Time: A stmt=ok|ERK Code Time: A xml=Yes|ERK Code Time: A|ERK Code Time: A|[A][]|:');
        O.Expect('num A,""', 'used=Yes|ERK Code Time: A,""|ERK Code Time: A,""|92041|[A][]|: prior=Yes|ERK Code Time: A,"" stmt=ok|ERK Code Time: A,"" xml=Yes|ERK Code Time: A,""|ERK Code Time: A,""|[A][]|:');
        O.Expect('num A," "', 'used=Yes|ERK Code Time: A,""|ERK Code Time: A,""|92041|[A][]|: prior=Yes|ERK Code Time: A,"" stmt=ok|ERK Code Time: A,"" xml=Yes|ERK Code Time: A,""|ERK Code Time: A,""|[A][]|:');
        O.Expect('name A,10:00', 'used=Yes|ERK Code Time: A,10:00:00 AM|ERK Code Time: A,10:00:00|92041|[A][10:00:00]|: prior=Yes|ERK Code Time: A,10:00:00 AM stmt=ok|ERK Code Time: A,10:00:00 AM xml=No||||Evaluate:The value "10:00" can''t be evaluated into type Time.');
        O.Expect('name A,100000', 'used=Yes|ERK Code Time: A,10:00:00 AM|ERK Code Time: A,10:00:00|92041|[A][10:00:00]|: prior=Yes|ERK Code Time: A,10:00:00 AM stmt=ok|ERK Code Time: A,10:00:00 AM xml=No||||Evaluate:The value "100000" can''t be evaluated into type Time.');
        O.Expect('name A,10:00:00', 'used=Yes|ERK Code Time: A,10:00:00 AM|ERK Code Time: A,10:00:00|92041|[A][10:00:00]|: prior=Yes|ERK Code Time: A,10:00:00 AM stmt=ok|ERK Code Time: A,10:00:00 AM xml=Yes|ERK Code Time: A,10:00:00 AM|ERK Code Time: A,10:00:00|[A][10:00:00]|:');
        O.Expect('name A,10:00:00 AM', 'used=Yes|ERK Code Time: A,10:00:00 AM|ERK Code Time: A,10:00:00|92041|[A][10:00:00]|: prior=Yes|ERK Code Time: A,10:00:00 AM stmt=ok|ERK Code Time: A,10:00:00 AM xml=No||||Evaluate:The value "10:00:00 AM" can''t be evaluated into type Time.');
        O.Expect('name A,"10:00"', 'used=Yes|ERK Code Time: A,10:00:00 AM|ERK Code Time: A,10:00:00|92041|[A][10:00:00]|: prior=Yes|ERK Code Time: A,10:00:00 AM stmt=ok|ERK Code Time: A,10:00:00 AM xml=No||||Evaluate:The value "10:00" can''t be evaluated into type Time.');
        O.Expect('name A,25:00', 'used=No|||0||Evaluate:The value "25:00" can''t be evaluated into type Time. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "25:00" can''t be evaluated into type Time. xml=No||||Evaluate:The value "25:00" can''t be evaluated into type Time.');
        O.Expect('name A,abc', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Time. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Time. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Time.');
        O.Expect('name A,', 'used=Yes|ERK Code Time: A|ERK Code Time: A|92041|[A][]|: prior=Yes|ERK Code Time: A stmt=ok|ERK Code Time: A xml=Yes|ERK Code Time: A|ERK Code Time: A|[A][]|:');
        O.Expect('name A,""', 'used=Yes|ERK Code Time: A,""|ERK Code Time: A,""|92041|[A][]|: prior=Yes|ERK Code Time: A,"" stmt=ok|ERK Code Time: A,"" xml=Yes|ERK Code Time: A,""|ERK Code Time: A,""|[A][]|:');
        O.Expect('name A," "', 'used=Yes|ERK Code Time: A,""|ERK Code Time: A,""|92041|[A][]|: prior=Yes|ERK Code Time: A,"" stmt=ok|ERK Code Time: A,"" xml=Yes|ERK Code Time: A,""|ERK Code Time: A,""|[A][]|:');
        O.Verify();
    end;








    [Test]
    procedure RecordId_ValueForms_DateTime_One()
    var
        O: Codeunit "Probe Observer";
    begin
        Row(O, 'num 2024-01-02T10:00:00Z', '92020: 2024-01-02T10:00:00Z');
        Row(O, 'num 2024-01-02T10:00:00', '92020: 2024-01-02T10:00:00');
        Row(O, 'num "2024-01-02T10:00:00Z"', '92020: "2024-01-02T10:00:00Z"');
        Row(O, 'num 01/02/24 10:00 AM', '92020: 01/02/24 10:00 AM');
        Row(O, 'num abc', '92020: abc');
        Row(O, 'num <empty>', '92020: ');
        Row(O, 'num ""', '92020: ""');
        Row(O, 'num " "', '92020: " "');
        Row(O, 'name 2024-01-02T10:00:00Z', 'ERK DateTime: 2024-01-02T10:00:00Z');
        Row(O, 'name 2024-01-02T10:00:00', 'ERK DateTime: 2024-01-02T10:00:00');
        Row(O, 'name "2024-01-02T10:00:00Z"', 'ERK DateTime: "2024-01-02T10:00:00Z"');
        Row(O, 'name 01/02/24 10:00 AM', 'ERK DateTime: 01/02/24 10:00 AM');
        Row(O, 'name abc', 'ERK DateTime: abc');
        Row(O, 'name <empty>', 'ERK DateTime: ');
        Row(O, 'name ""', 'ERK DateTime: ""');
        Row(O, 'name " "', 'ERK DateTime: " "');
        O.Expect('num 2024-01-02T10:00:00Z', 'used=Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|92020|[2024-01-02T10:00:00Z]|: prior=Yes|ERK DateTime: 01/02/24 10:00 AM stmt=ok|ERK DateTime: 01/02/24 10:00 AM xml=Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|[2024-01-02T10:00:00Z]|:');
        O.Expect('num 2024-01-02T10:00:00', 'used=No|||0||DateInvalid:The date is not valid. prior=No|ERK Code: P stmt=err|ERK Code: P|DateInvalid:The date is not valid. xml=Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|[2024-01-02T10:00:00Z]|:');
        O.Expect('num "2024-01-02T10:00:00Z"', 'used=Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|92020|[2024-01-02T10:00:00Z]|: prior=Yes|ERK DateTime: 01/02/24 10:00 AM stmt=ok|ERK DateTime: 01/02/24 10:00 AM xml=Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|[2024-01-02T10:00:00Z]|:');
        O.Expect('num 01/02/24 10:00 AM', 'used=Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|92020|[2024-01-02T10:00:00Z]|: prior=Yes|ERK DateTime: 01/02/24 10:00 AM stmt=ok|ERK DateTime: 01/02/24 10:00 AM xml=No||||Evaluate:The value "01/02/24 10:00 AM" can''t be evaluated into type DateTime.');
        O.Expect('num abc', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type DateTime. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type DateTime. xml=No||||Evaluate:The value "abc" can''t be evaluated into type DateTime.');
        O.Expect('num <empty>', 'used=Yes|ERK DateTime|ERK DateTime|92020|[]|: prior=Yes|ERK DateTime stmt=ok|ERK DateTime xml=Yes|ERK DateTime|ERK DateTime|[]|:');
        O.Expect('num ""', 'used=Yes|ERK DateTime: ""|ERK DateTime: ""|92020|[]|: prior=Yes|ERK DateTime: "" stmt=ok|ERK DateTime: "" xml=Yes|ERK DateTime: ""|ERK DateTime: ""|[]|:');
        O.Expect('num " "', 'used=Yes|ERK DateTime: ""|ERK DateTime: ""|92020|[]|: prior=Yes|ERK DateTime: "" stmt=ok|ERK DateTime: "" xml=Yes|ERK DateTime: ""|ERK DateTime: ""|[]|:');
        O.Expect('name 2024-01-02T10:00:00Z', 'used=Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|92020|[2024-01-02T10:00:00Z]|: prior=Yes|ERK DateTime: 01/02/24 10:00 AM stmt=ok|ERK DateTime: 01/02/24 10:00 AM xml=Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|[2024-01-02T10:00:00Z]|:');
        O.Expect('name 2024-01-02T10:00:00', 'used=No|||0||DateInvalid:The date is not valid. prior=No|ERK Code: P stmt=err|ERK Code: P|DateInvalid:The date is not valid. xml=Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|[2024-01-02T10:00:00Z]|:');
        O.Expect('name "2024-01-02T10:00:00Z"', 'used=Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|92020|[2024-01-02T10:00:00Z]|: prior=Yes|ERK DateTime: 01/02/24 10:00 AM stmt=ok|ERK DateTime: 01/02/24 10:00 AM xml=Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|[2024-01-02T10:00:00Z]|:');
        O.Expect('name 01/02/24 10:00 AM', 'used=Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|92020|[2024-01-02T10:00:00Z]|: prior=Yes|ERK DateTime: 01/02/24 10:00 AM stmt=ok|ERK DateTime: 01/02/24 10:00 AM xml=No||||Evaluate:The value "01/02/24 10:00 AM" can''t be evaluated into type DateTime.');
        O.Expect('name abc', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type DateTime. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type DateTime. xml=No||||Evaluate:The value "abc" can''t be evaluated into type DateTime.');
        O.Expect('name <empty>', 'used=Yes|ERK DateTime|ERK DateTime|92020|[]|: prior=Yes|ERK DateTime stmt=ok|ERK DateTime xml=Yes|ERK DateTime|ERK DateTime|[]|:');
        O.Expect('name ""', 'used=Yes|ERK DateTime: ""|ERK DateTime: ""|92020|[]|: prior=Yes|ERK DateTime: "" stmt=ok|ERK DateTime: "" xml=Yes|ERK DateTime: ""|ERK DateTime: ""|[]|:');
        O.Expect('name " "', 'used=Yes|ERK DateTime: ""|ERK DateTime: ""|92020|[]|: prior=Yes|ERK DateTime: "" stmt=ok|ERK DateTime: "" xml=Yes|ERK DateTime: ""|ERK DateTime: ""|[]|:');
        O.Verify();
    end;







    [Test]
    procedure RecordId_ValueForms_DateTime_Before()
    var
        O: Codeunit "Probe Observer";
    begin
        Row(O, 'num 2024-01-02T10:00:00Z,A', '92031: 2024-01-02T10:00:00Z,A');
        Row(O, 'num 2024-01-02T10:00:00,A', '92031: 2024-01-02T10:00:00,A');
        Row(O, 'num "2024-01-02T10:00:00Z",A', '92031: "2024-01-02T10:00:00Z",A');
        Row(O, 'num 01/02/24 10:00 AM,A', '92031: 01/02/24 10:00 AM,A');
        Row(O, 'num abc,A', '92031: abc,A');
        Row(O, 'num ,A', '92031: ,A');
        Row(O, 'num "",A', '92031: "",A');
        Row(O, 'num " ",A', '92031: " ",A');
        Row(O, 'name 2024-01-02T10:00:00Z,A', 'ERK DateTime Code: 2024-01-02T10:00:00Z,A');
        Row(O, 'name 2024-01-02T10:00:00,A', 'ERK DateTime Code: 2024-01-02T10:00:00,A');
        Row(O, 'name "2024-01-02T10:00:00Z",A', 'ERK DateTime Code: "2024-01-02T10:00:00Z",A');
        Row(O, 'name 01/02/24 10:00 AM,A', 'ERK DateTime Code: 01/02/24 10:00 AM,A');
        Row(O, 'name abc,A', 'ERK DateTime Code: abc,A');
        Row(O, 'name ,A', 'ERK DateTime Code: ,A');
        Row(O, 'name "",A', 'ERK DateTime Code: "",A');
        Row(O, 'name " ",A', 'ERK DateTime Code: " ",A');
        O.Expect('num 2024-01-02T10:00:00Z,A', 'used=Yes|ERK DateTime Code: 01/02/24 10:00 AM,A|ERK DateTime Code: 2024-01-02T10:00:00Z,A|92031|[2024-01-02T10:00:00Z][A]|: prior=Yes|ERK DateTime Code: 01/02/24 10:00 AM,A stmt=ok|ERK DateTime Code: 01/02/24 10:00 AM,A xml=Yes|ERK DateTime Code: 01/02/24 10:00 AM,A|ERK DateTime Code: 2024-01-02T10:00:00Z,A|[2024-01-02T10:00:00Z][A]|:');
        O.Expect('num 2024-01-02T10:00:00,A', 'used=No|||0||DateInvalid:The date is not valid. prior=No|ERK Code: P stmt=err|ERK Code: P|DateInvalid:The date is not valid. xml=Yes|ERK DateTime Code: 01/02/24 10:00 AM,A|ERK DateTime Code: 2024-01-02T10:00:00Z,A|[2024-01-02T10:00:00Z][A]|:');
        O.Expect('num "2024-01-02T10:00:00Z",A', 'used=Yes|ERK DateTime Code: 01/02/24 10:00 AM,A|ERK DateTime Code: 2024-01-02T10:00:00Z,A|92031|[2024-01-02T10:00:00Z][A]|: prior=Yes|ERK DateTime Code: 01/02/24 10:00 AM,A stmt=ok|ERK DateTime Code: 01/02/24 10:00 AM,A xml=Yes|ERK DateTime Code: 01/02/24 10:00 AM,A|ERK DateTime Code: 2024-01-02T10:00:00Z,A|[2024-01-02T10:00:00Z][A]|:');
        O.Expect('num 01/02/24 10:00 AM,A', 'used=Yes|ERK DateTime Code: 01/02/24 10:00 AM,A|ERK DateTime Code: 2024-01-02T10:00:00Z,A|92031|[2024-01-02T10:00:00Z][A]|: prior=Yes|ERK DateTime Code: 01/02/24 10:00 AM,A stmt=ok|ERK DateTime Code: 01/02/24 10:00 AM,A xml=No||||Evaluate:The value "01/02/24 10:00 AM" can''t be evaluated into type DateTime.');
        O.Expect('num abc,A', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type DateTime. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type DateTime. xml=No||||Evaluate:The value "abc" can''t be evaluated into type DateTime.');
        O.Expect('num ,A', 'used=Yes|ERK DateTime Code: "",A|ERK DateTime Code: "",A|92031|[][A]|: prior=Yes|ERK DateTime Code: "",A stmt=ok|ERK DateTime Code: "",A xml=Yes|ERK DateTime Code: "",A|ERK DateTime Code: "",A|[][A]|:');
        O.Expect('num "",A', 'used=Yes|ERK DateTime Code: "",A|ERK DateTime Code: "",A|92031|[][A]|: prior=Yes|ERK DateTime Code: "",A stmt=ok|ERK DateTime Code: "",A xml=Yes|ERK DateTime Code: "",A|ERK DateTime Code: "",A|[][A]|:');
        O.Expect('num " ",A', 'used=Yes|ERK DateTime Code: "",A|ERK DateTime Code: "",A|92031|[][A]|: prior=Yes|ERK DateTime Code: "",A stmt=ok|ERK DateTime Code: "",A xml=Yes|ERK DateTime Code: "",A|ERK DateTime Code: "",A|[][A]|:');
        O.Expect('name 2024-01-02T10:00:00Z,A', 'used=Yes|ERK DateTime Code: 01/02/24 10:00 AM,A|ERK DateTime Code: 2024-01-02T10:00:00Z,A|92031|[2024-01-02T10:00:00Z][A]|: prior=Yes|ERK DateTime Code: 01/02/24 10:00 AM,A stmt=ok|ERK DateTime Code: 01/02/24 10:00 AM,A xml=Yes|ERK DateTime Code: 01/02/24 10:00 AM,A|ERK DateTime Code: 2024-01-02T10:00:00Z,A|[2024-01-02T10:00:00Z][A]|:');
        O.Expect('name 2024-01-02T10:00:00,A', 'used=No|||0||DateInvalid:The date is not valid. prior=No|ERK Code: P stmt=err|ERK Code: P|DateInvalid:The date is not valid. xml=Yes|ERK DateTime Code: 01/02/24 10:00 AM,A|ERK DateTime Code: 2024-01-02T10:00:00Z,A|[2024-01-02T10:00:00Z][A]|:');
        O.Expect('name "2024-01-02T10:00:00Z",A', 'used=Yes|ERK DateTime Code: 01/02/24 10:00 AM,A|ERK DateTime Code: 2024-01-02T10:00:00Z,A|92031|[2024-01-02T10:00:00Z][A]|: prior=Yes|ERK DateTime Code: 01/02/24 10:00 AM,A stmt=ok|ERK DateTime Code: 01/02/24 10:00 AM,A xml=Yes|ERK DateTime Code: 01/02/24 10:00 AM,A|ERK DateTime Code: 2024-01-02T10:00:00Z,A|[2024-01-02T10:00:00Z][A]|:');
        O.Expect('name 01/02/24 10:00 AM,A', 'used=Yes|ERK DateTime Code: 01/02/24 10:00 AM,A|ERK DateTime Code: 2024-01-02T10:00:00Z,A|92031|[2024-01-02T10:00:00Z][A]|: prior=Yes|ERK DateTime Code: 01/02/24 10:00 AM,A stmt=ok|ERK DateTime Code: 01/02/24 10:00 AM,A xml=No||||Evaluate:The value "01/02/24 10:00 AM" can''t be evaluated into type DateTime.');
        O.Expect('name abc,A', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type DateTime. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type DateTime. xml=No||||Evaluate:The value "abc" can''t be evaluated into type DateTime.');
        O.Expect('name ,A', 'used=Yes|ERK DateTime Code: "",A|ERK DateTime Code: "",A|92031|[][A]|: prior=Yes|ERK DateTime Code: "",A stmt=ok|ERK DateTime Code: "",A xml=Yes|ERK DateTime Code: "",A|ERK DateTime Code: "",A|[][A]|:');
        O.Expect('name "",A', 'used=Yes|ERK DateTime Code: "",A|ERK DateTime Code: "",A|92031|[][A]|: prior=Yes|ERK DateTime Code: "",A stmt=ok|ERK DateTime Code: "",A xml=Yes|ERK DateTime Code: "",A|ERK DateTime Code: "",A|[][A]|:');
        O.Expect('name " ",A', 'used=Yes|ERK DateTime Code: "",A|ERK DateTime Code: "",A|92031|[][A]|: prior=Yes|ERK DateTime Code: "",A stmt=ok|ERK DateTime Code: "",A xml=Yes|ERK DateTime Code: "",A|ERK DateTime Code: "",A|[][A]|:');
        O.Verify();
    end;







    [Test]
    procedure RecordId_ValueForms_DateTime_After()
    var
        O: Codeunit "Probe Observer";
    begin
        Row(O, 'num A,2024-01-02T10:00:00Z', '92042: A,2024-01-02T10:00:00Z');
        Row(O, 'num A,2024-01-02T10:00:00', '92042: A,2024-01-02T10:00:00');
        Row(O, 'num A,"2024-01-02T10:00:00Z"', '92042: A,"2024-01-02T10:00:00Z"');
        Row(O, 'num A,01/02/24 10:00 AM', '92042: A,01/02/24 10:00 AM');
        Row(O, 'num A,abc', '92042: A,abc');
        Row(O, 'num A,', '92042: A,');
        Row(O, 'num A,""', '92042: A,""');
        Row(O, 'num A," "', '92042: A," "');
        Row(O, 'name A,2024-01-02T10:00:00Z', 'ERK Code DateTime: A,2024-01-02T10:00:00Z');
        Row(O, 'name A,2024-01-02T10:00:00', 'ERK Code DateTime: A,2024-01-02T10:00:00');
        Row(O, 'name A,"2024-01-02T10:00:00Z"', 'ERK Code DateTime: A,"2024-01-02T10:00:00Z"');
        Row(O, 'name A,01/02/24 10:00 AM', 'ERK Code DateTime: A,01/02/24 10:00 AM');
        Row(O, 'name A,abc', 'ERK Code DateTime: A,abc');
        Row(O, 'name A,', 'ERK Code DateTime: A,');
        Row(O, 'name A,""', 'ERK Code DateTime: A,""');
        Row(O, 'name A," "', 'ERK Code DateTime: A," "');
        O.Expect('num A,2024-01-02T10:00:00Z', 'used=Yes|ERK Code DateTime: A,01/02/24 10:00 AM|ERK Code DateTime: A,2024-01-02T10:00:00Z|92042|[A][2024-01-02T10:00:00Z]|: prior=Yes|ERK Code DateTime: A,01/02/24 10:00 AM stmt=ok|ERK Code DateTime: A,01/02/24 10:00 AM xml=Yes|ERK Code DateTime: A,01/02/24 10:00 AM|ERK Code DateTime: A,2024-01-02T10:00:00Z|[A][2024-01-02T10:00:00Z]|:');
        O.Expect('num A,2024-01-02T10:00:00', 'used=No|||0||DateInvalid:The date is not valid. prior=No|ERK Code: P stmt=err|ERK Code: P|DateInvalid:The date is not valid. xml=Yes|ERK Code DateTime: A,01/02/24 10:00 AM|ERK Code DateTime: A,2024-01-02T10:00:00Z|[A][2024-01-02T10:00:00Z]|:');
        O.Expect('num A,"2024-01-02T10:00:00Z"', 'used=Yes|ERK Code DateTime: A,01/02/24 10:00 AM|ERK Code DateTime: A,2024-01-02T10:00:00Z|92042|[A][2024-01-02T10:00:00Z]|: prior=Yes|ERK Code DateTime: A,01/02/24 10:00 AM stmt=ok|ERK Code DateTime: A,01/02/24 10:00 AM xml=Yes|ERK Code DateTime: A,01/02/24 10:00 AM|ERK Code DateTime: A,2024-01-02T10:00:00Z|[A][2024-01-02T10:00:00Z]|:');
        O.Expect('num A,01/02/24 10:00 AM', 'used=Yes|ERK Code DateTime: A,01/02/24 10:00 AM|ERK Code DateTime: A,2024-01-02T10:00:00Z|92042|[A][2024-01-02T10:00:00Z]|: prior=Yes|ERK Code DateTime: A,01/02/24 10:00 AM stmt=ok|ERK Code DateTime: A,01/02/24 10:00 AM xml=No||||Evaluate:The value "01/02/24 10:00 AM" can''t be evaluated into type DateTime.');
        O.Expect('num A,abc', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type DateTime. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type DateTime. xml=No||||Evaluate:The value "abc" can''t be evaluated into type DateTime.');
        O.Expect('num A,', 'used=Yes|ERK Code DateTime: A|ERK Code DateTime: A|92042|[A][]|: prior=Yes|ERK Code DateTime: A stmt=ok|ERK Code DateTime: A xml=Yes|ERK Code DateTime: A|ERK Code DateTime: A|[A][]|:');
        O.Expect('num A,""', 'used=Yes|ERK Code DateTime: A,""|ERK Code DateTime: A,""|92042|[A][]|: prior=Yes|ERK Code DateTime: A,"" stmt=ok|ERK Code DateTime: A,"" xml=Yes|ERK Code DateTime: A,""|ERK Code DateTime: A,""|[A][]|:');
        O.Expect('num A," "', 'used=Yes|ERK Code DateTime: A,""|ERK Code DateTime: A,""|92042|[A][]|: prior=Yes|ERK Code DateTime: A,"" stmt=ok|ERK Code DateTime: A,"" xml=Yes|ERK Code DateTime: A,""|ERK Code DateTime: A,""|[A][]|:');
        O.Expect('name A,2024-01-02T10:00:00Z', 'used=Yes|ERK Code DateTime: A,01/02/24 10:00 AM|ERK Code DateTime: A,2024-01-02T10:00:00Z|92042|[A][2024-01-02T10:00:00Z]|: prior=Yes|ERK Code DateTime: A,01/02/24 10:00 AM stmt=ok|ERK Code DateTime: A,01/02/24 10:00 AM xml=Yes|ERK Code DateTime: A,01/02/24 10:00 AM|ERK Code DateTime: A,2024-01-02T10:00:00Z|[A][2024-01-02T10:00:00Z]|:');
        O.Expect('name A,2024-01-02T10:00:00', 'used=No|||0||DateInvalid:The date is not valid. prior=No|ERK Code: P stmt=err|ERK Code: P|DateInvalid:The date is not valid. xml=Yes|ERK Code DateTime: A,01/02/24 10:00 AM|ERK Code DateTime: A,2024-01-02T10:00:00Z|[A][2024-01-02T10:00:00Z]|:');
        O.Expect('name A,"2024-01-02T10:00:00Z"', 'used=Yes|ERK Code DateTime: A,01/02/24 10:00 AM|ERK Code DateTime: A,2024-01-02T10:00:00Z|92042|[A][2024-01-02T10:00:00Z]|: prior=Yes|ERK Code DateTime: A,01/02/24 10:00 AM stmt=ok|ERK Code DateTime: A,01/02/24 10:00 AM xml=Yes|ERK Code DateTime: A,01/02/24 10:00 AM|ERK Code DateTime: A,2024-01-02T10:00:00Z|[A][2024-01-02T10:00:00Z]|:');
        O.Expect('name A,01/02/24 10:00 AM', 'used=Yes|ERK Code DateTime: A,01/02/24 10:00 AM|ERK Code DateTime: A,2024-01-02T10:00:00Z|92042|[A][2024-01-02T10:00:00Z]|: prior=Yes|ERK Code DateTime: A,01/02/24 10:00 AM stmt=ok|ERK Code DateTime: A,01/02/24 10:00 AM xml=No||||Evaluate:The value "01/02/24 10:00 AM" can''t be evaluated into type DateTime.');
        O.Expect('name A,abc', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type DateTime. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type DateTime. xml=No||||Evaluate:The value "abc" can''t be evaluated into type DateTime.');
        O.Expect('name A,', 'used=Yes|ERK Code DateTime: A|ERK Code DateTime: A|92042|[A][]|: prior=Yes|ERK Code DateTime: A stmt=ok|ERK Code DateTime: A xml=Yes|ERK Code DateTime: A|ERK Code DateTime: A|[A][]|:');
        O.Expect('name A,""', 'used=Yes|ERK Code DateTime: A,""|ERK Code DateTime: A,""|92042|[A][]|: prior=Yes|ERK Code DateTime: A,"" stmt=ok|ERK Code DateTime: A,"" xml=Yes|ERK Code DateTime: A,""|ERK Code DateTime: A,""|[A][]|:');
        O.Expect('name A," "', 'used=Yes|ERK Code DateTime: A,""|ERK Code DateTime: A,""|92042|[A][]|: prior=Yes|ERK Code DateTime: A,"" stmt=ok|ERK Code DateTime: A,"" xml=Yes|ERK Code DateTime: A,""|ERK Code DateTime: A,""|[A][]|:');
        O.Verify();
    end;







    [Test]
    procedure RecordId_ValueForms_Guid_One()
    var
        O: Codeunit "Probe Observer";
    begin
        Row(O, 'num {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}', '92021: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}');
        Row(O, 'num 6b1f3c2e-8d4a-4f6b-9a1e-000000000001', '92021: 6b1f3c2e-8d4a-4f6b-9a1e-000000000001');
        Row(O, 'num {6b1f3c2e-8d4a-4f6b-9a1e-000000000001}', '92021: {6b1f3c2e-8d4a-4f6b-9a1e-000000000001}');
        Row(O, 'num 6B1F3C2E8D4A4F6B9A1E000000000001', '92021: 6B1F3C2E8D4A4F6B9A1E000000000001');
        Row(O, 'num "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}"', '92021: "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}"');
        Row(O, 'num abc', '92021: abc');
        Row(O, 'num <empty>', '92021: ');
        Row(O, 'num ""', '92021: ""');
        Row(O, 'num " "', '92021: " "');
        Row(O, 'name {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}', 'ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}');
        Row(O, 'name 6b1f3c2e-8d4a-4f6b-9a1e-000000000001', 'ERK Guid: 6b1f3c2e-8d4a-4f6b-9a1e-000000000001');
        Row(O, 'name {6b1f3c2e-8d4a-4f6b-9a1e-000000000001}', 'ERK Guid: {6b1f3c2e-8d4a-4f6b-9a1e-000000000001}');
        Row(O, 'name 6B1F3C2E8D4A4F6B9A1E000000000001', 'ERK Guid: 6B1F3C2E8D4A4F6B9A1E000000000001');
        Row(O, 'name "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}"', 'ERK Guid: "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}"');
        Row(O, 'name abc', 'ERK Guid: abc');
        Row(O, 'name <empty>', 'ERK Guid: ');
        Row(O, 'name ""', 'ERK Guid: ""');
        Row(O, 'name " "', 'ERK Guid: " "');
        O.Expect('num {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}', 'used=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92021|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: prior=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|:');
        O.Expect('num 6b1f3c2e-8d4a-4f6b-9a1e-000000000001', 'used=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92021|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: prior=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|:');
        O.Expect('num {6b1f3c2e-8d4a-4f6b-9a1e-000000000001}', 'used=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92021|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: prior=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|:');
        O.Expect('num 6B1F3C2E8D4A4F6B9A1E000000000001', 'used=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92021|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: prior=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|:');
        O.Expect('num "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}"', 'used=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92021|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: prior=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|:');
        O.Expect('num abc', 'used=No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. xml=No||||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('num <empty>', 'used=Yes|ERK Guid|ERK Guid|92021|[{00000000-0000-0000-0000-000000000000}]|: prior=Yes|ERK Guid stmt=ok|ERK Guid xml=Yes|ERK Guid|ERK Guid|[{00000000-0000-0000-0000-000000000000}]|:');
        O.Expect('num ""', 'used=No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. xml=No||||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('num " "', 'used=No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. xml=No||||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('name {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}', 'used=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92021|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: prior=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|:');
        O.Expect('name 6b1f3c2e-8d4a-4f6b-9a1e-000000000001', 'used=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92021|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: prior=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|:');
        O.Expect('name {6b1f3c2e-8d4a-4f6b-9a1e-000000000001}', 'used=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92021|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: prior=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|:');
        O.Expect('name 6B1F3C2E8D4A4F6B9A1E000000000001', 'used=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92021|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: prior=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|:');
        O.Expect('name "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}"', 'used=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92021|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: prior=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|:');
        O.Expect('name abc', 'used=No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. xml=No||||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('name <empty>', 'used=Yes|ERK Guid|ERK Guid|92021|[{00000000-0000-0000-0000-000000000000}]|: prior=Yes|ERK Guid stmt=ok|ERK Guid xml=Yes|ERK Guid|ERK Guid|[{00000000-0000-0000-0000-000000000000}]|:');
        O.Expect('name ""', 'used=No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. xml=No||||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('name " "', 'used=No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. xml=No||||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Verify();
    end;








    [Test]
    procedure RecordId_ValueForms_Guid_Before()
    var
        O: Codeunit "Probe Observer";
    begin
        Row(O, 'num {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A', '92032: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A');
        Row(O, 'num 6b1f3c2e-8d4a-4f6b-9a1e-000000000001,A', '92032: 6b1f3c2e-8d4a-4f6b-9a1e-000000000001,A');
        Row(O, 'num {6b1f3c2e-8d4a-4f6b-9a1e-000000000001},A', '92032: {6b1f3c2e-8d4a-4f6b-9a1e-000000000001},A');
        Row(O, 'num 6B1F3C2E8D4A4F6B9A1E000000000001,A', '92032: 6B1F3C2E8D4A4F6B9A1E000000000001,A');
        Row(O, 'num "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}",A', '92032: "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}",A');
        Row(O, 'num abc,A', '92032: abc,A');
        Row(O, 'num ,A', '92032: ,A');
        Row(O, 'num "",A', '92032: "",A');
        Row(O, 'num " ",A', '92032: " ",A');
        Row(O, 'name {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A', 'ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A');
        Row(O, 'name 6b1f3c2e-8d4a-4f6b-9a1e-000000000001,A', 'ERK Guid Code: 6b1f3c2e-8d4a-4f6b-9a1e-000000000001,A');
        Row(O, 'name {6b1f3c2e-8d4a-4f6b-9a1e-000000000001},A', 'ERK Guid Code: {6b1f3c2e-8d4a-4f6b-9a1e-000000000001},A');
        Row(O, 'name 6B1F3C2E8D4A4F6B9A1E000000000001,A', 'ERK Guid Code: 6B1F3C2E8D4A4F6B9A1E000000000001,A');
        Row(O, 'name "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}",A', 'ERK Guid Code: "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}",A');
        Row(O, 'name abc,A', 'ERK Guid Code: abc,A');
        Row(O, 'name ,A', 'ERK Guid Code: ,A');
        Row(O, 'name "",A', 'ERK Guid Code: "",A');
        Row(O, 'name " ",A', 'ERK Guid Code: " ",A');
        O.Expect('num {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A', 'used=Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|92032|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][A]|: prior=Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A stmt=ok|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A xml=Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][A]|:');
        O.Expect('num 6b1f3c2e-8d4a-4f6b-9a1e-000000000001,A', 'used=Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|92032|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][A]|: prior=Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A stmt=ok|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A xml=Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][A]|:');
        O.Expect('num {6b1f3c2e-8d4a-4f6b-9a1e-000000000001},A', 'used=Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|92032|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][A]|: prior=Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A stmt=ok|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A xml=Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][A]|:');
        O.Expect('num 6B1F3C2E8D4A4F6B9A1E000000000001,A', 'used=Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|92032|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][A]|: prior=Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A stmt=ok|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A xml=Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][A]|:');
        O.Expect('num "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}",A', 'used=Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|92032|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][A]|: prior=Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A stmt=ok|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A xml=Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][A]|:');
        O.Expect('num abc,A', 'used=No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. xml=No||||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('num ,A', 'used=No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. xml=No||||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('num "",A', 'used=No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. xml=No||||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('num " ",A', 'used=No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. xml=No||||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('name {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A', 'used=Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|92032|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][A]|: prior=Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A stmt=ok|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A xml=Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][A]|:');
        O.Expect('name 6b1f3c2e-8d4a-4f6b-9a1e-000000000001,A', 'used=Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|92032|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][A]|: prior=Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A stmt=ok|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A xml=Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][A]|:');
        O.Expect('name {6b1f3c2e-8d4a-4f6b-9a1e-000000000001},A', 'used=Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|92032|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][A]|: prior=Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A stmt=ok|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A xml=Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][A]|:');
        O.Expect('name 6B1F3C2E8D4A4F6B9A1E000000000001,A', 'used=Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|92032|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][A]|: prior=Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A stmt=ok|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A xml=Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][A]|:');
        O.Expect('name "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}",A', 'used=Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|92032|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][A]|: prior=Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A stmt=ok|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A xml=Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][A]|:');
        O.Expect('name abc,A', 'used=No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. xml=No||||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('name ,A', 'used=No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. xml=No||||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('name "",A', 'used=No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. xml=No||||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('name " ",A', 'used=No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. xml=No||||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Verify();
    end;








    [Test]
    procedure RecordId_ValueForms_Guid_After()
    var
        O: Codeunit "Probe Observer";
    begin
        Row(O, 'num A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}', '92043: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}');
        Row(O, 'num A,6b1f3c2e-8d4a-4f6b-9a1e-000000000001', '92043: A,6b1f3c2e-8d4a-4f6b-9a1e-000000000001');
        Row(O, 'num A,{6b1f3c2e-8d4a-4f6b-9a1e-000000000001}', '92043: A,{6b1f3c2e-8d4a-4f6b-9a1e-000000000001}');
        Row(O, 'num A,6B1F3C2E8D4A4F6B9A1E000000000001', '92043: A,6B1F3C2E8D4A4F6B9A1E000000000001');
        Row(O, 'num A,"{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}"', '92043: A,"{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}"');
        Row(O, 'num A,abc', '92043: A,abc');
        Row(O, 'num A,', '92043: A,');
        Row(O, 'num A,""', '92043: A,""');
        Row(O, 'num A," "', '92043: A," "');
        Row(O, 'name A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}', 'ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}');
        Row(O, 'name A,6b1f3c2e-8d4a-4f6b-9a1e-000000000001', 'ERK Code Guid: A,6b1f3c2e-8d4a-4f6b-9a1e-000000000001');
        Row(O, 'name A,{6b1f3c2e-8d4a-4f6b-9a1e-000000000001}', 'ERK Code Guid: A,{6b1f3c2e-8d4a-4f6b-9a1e-000000000001}');
        Row(O, 'name A,6B1F3C2E8D4A4F6B9A1E000000000001', 'ERK Code Guid: A,6B1F3C2E8D4A4F6B9A1E000000000001');
        Row(O, 'name A,"{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}"', 'ERK Code Guid: A,"{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}"');
        Row(O, 'name A,abc', 'ERK Code Guid: A,abc');
        Row(O, 'name A,', 'ERK Code Guid: A,');
        Row(O, 'name A,""', 'ERK Code Guid: A,""');
        Row(O, 'name A," "', 'ERK Code Guid: A," "');
        O.Expect('num A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}', 'used=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92043|[A][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: prior=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[A][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|:');
        O.Expect('num A,6b1f3c2e-8d4a-4f6b-9a1e-000000000001', 'used=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92043|[A][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: prior=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[A][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|:');
        O.Expect('num A,{6b1f3c2e-8d4a-4f6b-9a1e-000000000001}', 'used=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92043|[A][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: prior=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[A][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|:');
        O.Expect('num A,6B1F3C2E8D4A4F6B9A1E000000000001', 'used=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92043|[A][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: prior=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[A][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|:');
        O.Expect('num A,"{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}"', 'used=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92043|[A][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: prior=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[A][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|:');
        O.Expect('num A,abc', 'used=No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. xml=No||||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('num A,', 'used=Yes|ERK Code Guid: A|ERK Code Guid: A|92043|[A][{00000000-0000-0000-0000-000000000000}]|: prior=Yes|ERK Code Guid: A stmt=ok|ERK Code Guid: A xml=Yes|ERK Code Guid: A|ERK Code Guid: A|[A][{00000000-0000-0000-0000-000000000000}]|:');
        O.Expect('num A,""', 'used=No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. xml=No||||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('num A," "', 'used=No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. xml=No||||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('name A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}', 'used=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92043|[A][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: prior=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[A][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|:');
        O.Expect('name A,6b1f3c2e-8d4a-4f6b-9a1e-000000000001', 'used=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92043|[A][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: prior=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[A][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|:');
        O.Expect('name A,{6b1f3c2e-8d4a-4f6b-9a1e-000000000001}', 'used=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92043|[A][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: prior=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[A][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|:');
        O.Expect('name A,6B1F3C2E8D4A4F6B9A1E000000000001', 'used=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92043|[A][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: prior=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[A][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|:');
        O.Expect('name A,"{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}"', 'used=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92043|[A][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: prior=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[A][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|:');
        O.Expect('name A,abc', 'used=No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. xml=No||||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('name A,', 'used=Yes|ERK Code Guid: A|ERK Code Guid: A|92043|[A][{00000000-0000-0000-0000-000000000000}]|: prior=Yes|ERK Code Guid: A stmt=ok|ERK Code Guid: A xml=Yes|ERK Code Guid: A|ERK Code Guid: A|[A][{00000000-0000-0000-0000-000000000000}]|:');
        O.Expect('name A,""', 'used=No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. xml=No||||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('name A," "', 'used=No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. xml=No||||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Verify();
    end;








    [Test]
    procedure RecordId_ValueForms_OptionCaptionML()
    var
        O: Codeunit "Probe Observer";
    begin
        Row(O, 'num Beta', '92056: Beta');
        Row(O, 'num Second', '92056: Second');
        Row(O, 'num 1', '92056: 1');
        Row(O, 'num "Beta"', '92056: "Beta"');
        Row(O, 'num Gamma', '92056: Gamma');
        Row(O, 'num <empty>', '92056: ');
        Row(O, 'num ""', '92056: ""');
        Row(O, 'num " "', '92056: " "');
        Row(O, 'name Beta', 'ERK Option CaptionML: Beta');
        Row(O, 'name Second', 'ERK Option CaptionML: Second');
        Row(O, 'name 1', 'ERK Option CaptionML: 1');
        Row(O, 'name "Beta"', 'ERK Option CaptionML: "Beta"');
        Row(O, 'name Gamma', 'ERK Option CaptionML: Gamma');
        Row(O, 'name <empty>', 'ERK Option CaptionML: ');
        Row(O, 'name ""', 'ERK Option CaptionML: ""');
        Row(O, 'name " "', 'ERK Option CaptionML: " "');
        O.Expect('num Beta', 'used=Yes|ERK Option CaptionML: Second|ERK Option CaptionML: 1|92056|[1]|: prior=Yes|ERK Option CaptionML: Second stmt=ok|ERK Option CaptionML: Second xml=Yes|ERK Option CaptionML: Second|ERK Option CaptionML: 1|[1]|:');
        O.Expect('num Second', 'used=Yes|ERK Option CaptionML: Second|ERK Option CaptionML: 1|92056|[1]|: prior=Yes|ERK Option CaptionML: Second stmt=ok|ERK Option CaptionML: Second xml=Yes|ERK Option CaptionML: Second|ERK Option CaptionML: 1|[1]|:');
        O.Expect('num 1', 'used=Yes|ERK Option CaptionML: Second|ERK Option CaptionML: 1|92056|[1]|: prior=Yes|ERK Option CaptionML: Second stmt=ok|ERK Option CaptionML: Second xml=Yes|ERK Option CaptionML: Second|ERK Option CaptionML: 1|[1]|:');
        O.Expect('num "Beta"', 'used=Yes|ERK Option CaptionML: Second|ERK Option CaptionML: 1|92056|[1]|: prior=Yes|ERK Option CaptionML: Second stmt=ok|ERK Option CaptionML: Second xml=Yes|ERK Option CaptionML: Second|ERK Option CaptionML: 1|[1]|:');
        O.Expect('num Gamma', 'used=No|||0||InvalidOptionString:''Gamma'' is not an option. The existing options are: First,Second prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:''Gamma'' is not an option. The existing options are: First,Second xml=No||||InvalidOptionString:''Gamma'' is not an option. The existing options are: First,Second');
        O.Expect('num <empty>', 'used=Yes|ERK Option CaptionML|ERK Option CaptionML|92056|[0]|: prior=Yes|ERK Option CaptionML stmt=ok|ERK Option CaptionML xml=Yes|ERK Option CaptionML|ERK Option CaptionML|[0]|:');
        O.Expect('num ""', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: First,Second prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: First,Second xml=No||||InvalidOptionString:'''' is not an option. The existing options are: First,Second');
        O.Expect('num " "', 'used=No|||0||InvalidOptionString:'' '' is not an option. The existing options are: First,Second prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'' '' is not an option. The existing options are: First,Second xml=No||||InvalidOptionString:'' '' is not an option. The existing options are: First,Second');
        O.Expect('name Beta', 'used=Yes|ERK Option CaptionML: Second|ERK Option CaptionML: 1|92056|[1]|: prior=Yes|ERK Option CaptionML: Second stmt=ok|ERK Option CaptionML: Second xml=Yes|ERK Option CaptionML: Second|ERK Option CaptionML: 1|[1]|:');
        O.Expect('name Second', 'used=Yes|ERK Option CaptionML: Second|ERK Option CaptionML: 1|92056|[1]|: prior=Yes|ERK Option CaptionML: Second stmt=ok|ERK Option CaptionML: Second xml=Yes|ERK Option CaptionML: Second|ERK Option CaptionML: 1|[1]|:');
        O.Expect('name 1', 'used=Yes|ERK Option CaptionML: Second|ERK Option CaptionML: 1|92056|[1]|: prior=Yes|ERK Option CaptionML: Second stmt=ok|ERK Option CaptionML: Second xml=Yes|ERK Option CaptionML: Second|ERK Option CaptionML: 1|[1]|:');
        O.Expect('name "Beta"', 'used=Yes|ERK Option CaptionML: Second|ERK Option CaptionML: 1|92056|[1]|: prior=Yes|ERK Option CaptionML: Second stmt=ok|ERK Option CaptionML: Second xml=Yes|ERK Option CaptionML: Second|ERK Option CaptionML: 1|[1]|:');
        O.Expect('name Gamma', 'used=No|||0||InvalidOptionString:''Gamma'' is not an option. The existing options are: First,Second prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:''Gamma'' is not an option. The existing options are: First,Second xml=No||||InvalidOptionString:''Gamma'' is not an option. The existing options are: First,Second');
        O.Expect('name <empty>', 'used=Yes|ERK Option CaptionML|ERK Option CaptionML|92056|[0]|: prior=Yes|ERK Option CaptionML stmt=ok|ERK Option CaptionML xml=Yes|ERK Option CaptionML|ERK Option CaptionML|[0]|:');
        O.Expect('name ""', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: First,Second prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: First,Second xml=No||||InvalidOptionString:'''' is not an option. The existing options are: First,Second');
        O.Expect('name " "', 'used=No|||0||InvalidOptionString:'' '' is not an option. The existing options are: First,Second prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'' '' is not an option. The existing options are: First,Second xml=No||||InvalidOptionString:'' '' is not an option. The existing options are: First,Second');
        O.Verify();
    end;







    [Test]
    procedure RecordId_ValueForms_OptionCaption()
    var
        O: Codeunit "Probe Observer";
    begin
        Row(O, 'num Beta', '92057: Beta');
        Row(O, 'num Second', '92057: Second');
        Row(O, 'num 1', '92057: 1');
        Row(O, 'num "Beta"', '92057: "Beta"');
        Row(O, 'num Gamma', '92057: Gamma');
        Row(O, 'num <empty>', '92057: ');
        Row(O, 'num ""', '92057: ""');
        Row(O, 'num " "', '92057: " "');
        Row(O, 'name Beta', 'ERK Option Caption: Beta');
        Row(O, 'name Second', 'ERK Option Caption: Second');
        Row(O, 'name 1', 'ERK Option Caption: 1');
        Row(O, 'name "Beta"', 'ERK Option Caption: "Beta"');
        Row(O, 'name Gamma', 'ERK Option Caption: Gamma');
        Row(O, 'name <empty>', 'ERK Option Caption: ');
        Row(O, 'name ""', 'ERK Option Caption: ""');
        Row(O, 'name " "', 'ERK Option Caption: " "');
        O.Expect('num Beta', 'used=Yes|ERK Option Caption: Second|ERK Option Caption: 1|92057|[1]|: prior=Yes|ERK Option Caption: Second stmt=ok|ERK Option Caption: Second xml=Yes|ERK Option Caption: Second|ERK Option Caption: 1|[1]|:');
        O.Expect('num Second', 'used=Yes|ERK Option Caption: Second|ERK Option Caption: 1|92057|[1]|: prior=Yes|ERK Option Caption: Second stmt=ok|ERK Option Caption: Second xml=Yes|ERK Option Caption: Second|ERK Option Caption: 1|[1]|:');
        O.Expect('num 1', 'used=Yes|ERK Option Caption: Second|ERK Option Caption: 1|92057|[1]|: prior=Yes|ERK Option Caption: Second stmt=ok|ERK Option Caption: Second xml=Yes|ERK Option Caption: Second|ERK Option Caption: 1|[1]|:');
        O.Expect('num "Beta"', 'used=Yes|ERK Option Caption: Second|ERK Option Caption: 1|92057|[1]|: prior=Yes|ERK Option Caption: Second stmt=ok|ERK Option Caption: Second xml=Yes|ERK Option Caption: Second|ERK Option Caption: 1|[1]|:');
        O.Expect('num Gamma', 'used=No|||0||InvalidOptionString:''Gamma'' is not an option. The existing options are: First,Second prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:''Gamma'' is not an option. The existing options are: First,Second xml=No||||InvalidOptionString:''Gamma'' is not an option. The existing options are: First,Second');
        O.Expect('num <empty>', 'used=Yes|ERK Option Caption|ERK Option Caption|92057|[0]|: prior=Yes|ERK Option Caption stmt=ok|ERK Option Caption xml=Yes|ERK Option Caption|ERK Option Caption|[0]|:');
        O.Expect('num ""', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: First,Second prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: First,Second xml=No||||InvalidOptionString:'''' is not an option. The existing options are: First,Second');
        O.Expect('num " "', 'used=No|||0||InvalidOptionString:'' '' is not an option. The existing options are: First,Second prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'' '' is not an option. The existing options are: First,Second xml=No||||InvalidOptionString:'' '' is not an option. The existing options are: First,Second');
        O.Expect('name Beta', 'used=Yes|ERK Option Caption: Second|ERK Option Caption: 1|92057|[1]|: prior=Yes|ERK Option Caption: Second stmt=ok|ERK Option Caption: Second xml=Yes|ERK Option Caption: Second|ERK Option Caption: 1|[1]|:');
        O.Expect('name Second', 'used=Yes|ERK Option Caption: Second|ERK Option Caption: 1|92057|[1]|: prior=Yes|ERK Option Caption: Second stmt=ok|ERK Option Caption: Second xml=Yes|ERK Option Caption: Second|ERK Option Caption: 1|[1]|:');
        O.Expect('name 1', 'used=Yes|ERK Option Caption: Second|ERK Option Caption: 1|92057|[1]|: prior=Yes|ERK Option Caption: Second stmt=ok|ERK Option Caption: Second xml=Yes|ERK Option Caption: Second|ERK Option Caption: 1|[1]|:');
        O.Expect('name "Beta"', 'used=Yes|ERK Option Caption: Second|ERK Option Caption: 1|92057|[1]|: prior=Yes|ERK Option Caption: Second stmt=ok|ERK Option Caption: Second xml=Yes|ERK Option Caption: Second|ERK Option Caption: 1|[1]|:');
        O.Expect('name Gamma', 'used=No|||0||InvalidOptionString:''Gamma'' is not an option. The existing options are: First,Second prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:''Gamma'' is not an option. The existing options are: First,Second xml=No||||InvalidOptionString:''Gamma'' is not an option. The existing options are: First,Second');
        O.Expect('name <empty>', 'used=Yes|ERK Option Caption|ERK Option Caption|92057|[0]|: prior=Yes|ERK Option Caption stmt=ok|ERK Option Caption xml=Yes|ERK Option Caption|ERK Option Caption|[0]|:');
        O.Expect('name ""', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: First,Second prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: First,Second xml=No||||InvalidOptionString:'''' is not an option. The existing options are: First,Second');
        O.Expect('name " "', 'used=No|||0||InvalidOptionString:'' '' is not an option. The existing options are: First,Second prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'' '' is not an option. The existing options are: First,Second xml=No||||InvalidOptionString:'' '' is not an option. The existing options are: First,Second');
        O.Verify();
    end;







    [Test]
    procedure RecordId_ValueForms_OptionBlank()
    var
        O: Codeunit "Probe Observer";
    begin
        Row(O, 'num Alpha', '92058: Alpha');
        Row(O, 'num  ', '92058:  ');
        Row(O, 'num " "', '92058: " "');
        Row(O, 'num <empty>', '92058: ');
        Row(O, 'num ""', '92058: ""');
        Row(O, 'num 0', '92058: 0');
        Row(O, 'num 1', '92058: 1');
        Row(O, 'name Alpha', 'ERK Option Blank: Alpha');
        Row(O, 'name  ', 'ERK Option Blank:  ');
        Row(O, 'name " "', 'ERK Option Blank: " "');
        Row(O, 'name <empty>', 'ERK Option Blank: ');
        Row(O, 'name ""', 'ERK Option Blank: ""');
        Row(O, 'name 0', 'ERK Option Blank: 0');
        Row(O, 'name 1', 'ERK Option Blank: 1');
        O.Expect('num Alpha', 'used=Yes|ERK Option Blank: Alpha|ERK Option Blank: 1|92058|[1]|: prior=Yes|ERK Option Blank: Alpha stmt=ok|ERK Option Blank: Alpha xml=Yes|ERK Option Blank: Alpha|ERK Option Blank: 1|[1]|:');
        O.Expect('num  ', 'used=Yes|ERK Option Blank|ERK Option Blank|92058|[0]|: prior=Yes|ERK Option Blank stmt=ok|ERK Option Blank xml=Yes|ERK Option Blank|ERK Option Blank|[0]|:');
        O.Expect('num " "', 'used=Yes|ERK Option Blank: " "|ERK Option Blank: 0|92058|[0]|: prior=Yes|ERK Option Blank: " " stmt=ok|ERK Option Blank: " " xml=Yes|ERK Option Blank: " "|ERK Option Blank: 0|[0]|:');
        O.Expect('num <empty>', 'used=Yes|ERK Option Blank|ERK Option Blank|92058|[0]|: prior=Yes|ERK Option Blank stmt=ok|ERK Option Blank xml=Yes|ERK Option Blank|ERK Option Blank|[0]|:');
        O.Expect('num ""', 'used=Yes|ERK Option Blank: " "|ERK Option Blank: 0|92058|[0]|: prior=Yes|ERK Option Blank: " " stmt=ok|ERK Option Blank: " " xml=Yes|ERK Option Blank: " "|ERK Option Blank: 0|[0]|:');
        O.Expect('num 0', 'used=Yes|ERK Option Blank: " "|ERK Option Blank: 0|92058|[0]|: prior=Yes|ERK Option Blank: " " stmt=ok|ERK Option Blank: " " xml=Yes|ERK Option Blank: " "|ERK Option Blank: 0|[0]|:');
        O.Expect('num 1', 'used=Yes|ERK Option Blank: Alpha|ERK Option Blank: 1|92058|[1]|: prior=Yes|ERK Option Blank: Alpha stmt=ok|ERK Option Blank: Alpha xml=Yes|ERK Option Blank: Alpha|ERK Option Blank: 1|[1]|:');
        O.Expect('name Alpha', 'used=Yes|ERK Option Blank: Alpha|ERK Option Blank: 1|92058|[1]|: prior=Yes|ERK Option Blank: Alpha stmt=ok|ERK Option Blank: Alpha xml=Yes|ERK Option Blank: Alpha|ERK Option Blank: 1|[1]|:');
        O.Expect('name  ', 'used=Yes|ERK Option Blank|ERK Option Blank|92058|[0]|: prior=Yes|ERK Option Blank stmt=ok|ERK Option Blank xml=Yes|ERK Option Blank|ERK Option Blank|[0]|:');
        O.Expect('name " "', 'used=Yes|ERK Option Blank: " "|ERK Option Blank: 0|92058|[0]|: prior=Yes|ERK Option Blank: " " stmt=ok|ERK Option Blank: " " xml=Yes|ERK Option Blank: " "|ERK Option Blank: 0|[0]|:');
        O.Expect('name <empty>', 'used=Yes|ERK Option Blank|ERK Option Blank|92058|[0]|: prior=Yes|ERK Option Blank stmt=ok|ERK Option Blank xml=Yes|ERK Option Blank|ERK Option Blank|[0]|:');
        O.Expect('name ""', 'used=Yes|ERK Option Blank: " "|ERK Option Blank: 0|92058|[0]|: prior=Yes|ERK Option Blank: " " stmt=ok|ERK Option Blank: " " xml=Yes|ERK Option Blank: " "|ERK Option Blank: 0|[0]|:');
        O.Expect('name 0', 'used=Yes|ERK Option Blank: " "|ERK Option Blank: 0|92058|[0]|: prior=Yes|ERK Option Blank: " " stmt=ok|ERK Option Blank: " " xml=Yes|ERK Option Blank: " "|ERK Option Blank: 0|[0]|:');
        O.Expect('name 1', 'used=Yes|ERK Option Blank: Alpha|ERK Option Blank: 1|92058|[1]|: prior=Yes|ERK Option Blank: Alpha stmt=ok|ERK Option Blank: Alpha xml=Yes|ERK Option Blank: Alpha|ERK Option Blank: 1|[1]|:');
        O.Verify();
    end;






    [Test]
    procedure RecordId_ValueForms_IntegerInteger()
    var
        O: Codeunit "Probe Observer";
    begin
        Row(O, 'num 1,2', '92059: 1,2');
        Row(O, 'num -1,-2', '92059: -1,-2');
        Row(O, 'num ,2', '92059: ,2');
        Row(O, 'num 1,', '92059: 1,');
        Row(O, 'num "",2', '92059: "",2');
        Row(O, 'num 1,2,3', '92059: 1,2,3');
        Row(O, 'num 1', '92059: 1');
        Row(O, 'name 1,2', 'ERK Integer Integer: 1,2');
        Row(O, 'name -1,-2', 'ERK Integer Integer: -1,-2');
        Row(O, 'name ,2', 'ERK Integer Integer: ,2');
        Row(O, 'name 1,', 'ERK Integer Integer: 1,');
        Row(O, 'name "",2', 'ERK Integer Integer: "",2');
        Row(O, 'name 1,2,3', 'ERK Integer Integer: 1,2,3');
        Row(O, 'name 1', 'ERK Integer Integer: 1');
        O.Expect('num 1,2', 'used=Yes|ERK Integer Integer: 1,2|ERK Integer Integer: 1,2|92059|[1][2]|: prior=Yes|ERK Integer Integer: 1,2 stmt=ok|ERK Integer Integer: 1,2 xml=Yes|ERK Integer Integer: 1,2|ERK Integer Integer: 1,2|[1][2]|:');
        O.Expect('num -1,-2', 'used=Yes|ERK Integer Integer: -1,-2|ERK Integer Integer: -1,-2|92059|[-1][-2]|: prior=Yes|ERK Integer Integer: -1,-2 stmt=ok|ERK Integer Integer: -1,-2 xml=Yes|ERK Integer Integer: -1,-2|ERK Integer Integer: -1,-2|[-1][-2]|:');
        O.Expect('num ,2', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num 1,', 'used=Yes|ERK Integer Integer: 1|ERK Integer Integer: 1|92059|[1][0]|: prior=Yes|ERK Integer Integer: 1 stmt=ok|ERK Integer Integer: 1 xml=Yes|ERK Integer Integer: 1|ERK Integer Integer: 1|[1][0]|:');
        O.Expect('num "",2', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num 1,2,3', 'used=No|||0||Evaluate:The value "92059: 1,2,3" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "92059: 1,2,3" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "92059: 1,2,3" can''t be evaluated into type RecordID.');
        O.Expect('num 1', 'used=Yes|ERK Integer Integer: 1|ERK Integer Integer: 1|92059|[1][0]|: prior=Yes|ERK Integer Integer: 1 stmt=ok|ERK Integer Integer: 1 xml=Yes|ERK Integer Integer: 1|ERK Integer Integer: 1|[1][0]|:');
        O.Expect('name 1,2', 'used=Yes|ERK Integer Integer: 1,2|ERK Integer Integer: 1,2|92059|[1][2]|: prior=Yes|ERK Integer Integer: 1,2 stmt=ok|ERK Integer Integer: 1,2 xml=Yes|ERK Integer Integer: 1,2|ERK Integer Integer: 1,2|[1][2]|:');
        O.Expect('name -1,-2', 'used=Yes|ERK Integer Integer: -1,-2|ERK Integer Integer: -1,-2|92059|[-1][-2]|: prior=Yes|ERK Integer Integer: -1,-2 stmt=ok|ERK Integer Integer: -1,-2 xml=Yes|ERK Integer Integer: -1,-2|ERK Integer Integer: -1,-2|[-1][-2]|:');
        O.Expect('name ,2', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name 1,', 'used=Yes|ERK Integer Integer: 1|ERK Integer Integer: 1|92059|[1][0]|: prior=Yes|ERK Integer Integer: 1 stmt=ok|ERK Integer Integer: 1 xml=Yes|ERK Integer Integer: 1|ERK Integer Integer: 1|[1][0]|:');
        O.Expect('name "",2', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name 1,2,3', 'used=No|||0||Evaluate:The value "ERK Integer Integer: 1,2,3" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "ERK Integer Integer: 1,2,3" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "ERK Integer Integer: 1,2,3" can''t be evaluated into type RecordID.');
        O.Expect('name 1', 'used=Yes|ERK Integer Integer: 1|ERK Integer Integer: 1|92059|[1][0]|: prior=Yes|ERK Integer Integer: 1 stmt=ok|ERK Integer Integer: 1 xml=Yes|ERK Integer Integer: 1|ERK Integer Integer: 1|[1][0]|:');
        O.Verify();
    end;






    [Test]
    procedure RecordId_ValueForms_IntegerIntegerCode()
    var
        O: Codeunit "Probe Observer";
    begin
        Row(O, 'num 1,2,A', '92060: 1,2,A');
        Row(O, 'num ,,A', '92060: ,,A');
        Row(O, 'num 1,2', '92060: 1,2');
        Row(O, 'num 1,"",A', '92060: 1,"",A');
        Row(O, 'num "1",2,A', '92060: "1",2,A');
        Row(O, 'name 1,2,A', 'ERK Integer Integer Code: 1,2,A');
        Row(O, 'name ,,A', 'ERK Integer Integer Code: ,,A');
        Row(O, 'name 1,2', 'ERK Integer Integer Code: 1,2');
        Row(O, 'name 1,"",A', 'ERK Integer Integer Code: 1,"",A');
        Row(O, 'name "1",2,A', 'ERK Integer Integer Code: "1",2,A');
        O.Expect('num 1,2,A', 'used=Yes|ERK Integer Integer Code: 1,2,A|ERK Integer Integer Code: 1,2,A|92060|[1][2][A]|: prior=Yes|ERK Integer Integer Code: 1,2,A stmt=ok|ERK Integer Integer Code: 1,2,A xml=Yes|ERK Integer Integer Code: 1,2,A|ERK Integer Integer Code: 1,2,A|[1][2][A]|:');
        O.Expect('num ,,A', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num 1,2', 'used=Yes|ERK Integer Integer Code: 1,2|ERK Integer Integer Code: 1,2|92060|[1][2][]|: prior=Yes|ERK Integer Integer Code: 1,2 stmt=ok|ERK Integer Integer Code: 1,2 xml=Yes|ERK Integer Integer Code: 1,2|ERK Integer Integer Code: 1,2|[1][2][]|:');
        O.Expect('num 1,"",A', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num "1",2,A', 'used=Yes|ERK Integer Integer Code: 1,2,A|ERK Integer Integer Code: 1,2,A|92060|[1][2][A]|: prior=Yes|ERK Integer Integer Code: 1,2,A stmt=ok|ERK Integer Integer Code: 1,2,A xml=Yes|ERK Integer Integer Code: 1,2,A|ERK Integer Integer Code: 1,2,A|[1][2][A]|:');
        O.Expect('name 1,2,A', 'used=Yes|ERK Integer Integer Code: 1,2,A|ERK Integer Integer Code: 1,2,A|92060|[1][2][A]|: prior=Yes|ERK Integer Integer Code: 1,2,A stmt=ok|ERK Integer Integer Code: 1,2,A xml=Yes|ERK Integer Integer Code: 1,2,A|ERK Integer Integer Code: 1,2,A|[1][2][A]|:');
        O.Expect('name ,,A', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name 1,2', 'used=Yes|ERK Integer Integer Code: 1,2|ERK Integer Integer Code: 1,2|92060|[1][2][]|: prior=Yes|ERK Integer Integer Code: 1,2 stmt=ok|ERK Integer Integer Code: 1,2 xml=Yes|ERK Integer Integer Code: 1,2|ERK Integer Integer Code: 1,2|[1][2][]|:');
        O.Expect('name 1,"",A', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name "1",2,A', 'used=Yes|ERK Integer Integer Code: 1,2,A|ERK Integer Integer Code: 1,2,A|92060|[1][2][A]|: prior=Yes|ERK Integer Integer Code: 1,2,A stmt=ok|ERK Integer Integer Code: 1,2,A xml=Yes|ERK Integer Integer Code: 1,2,A|ERK Integer Integer Code: 1,2,A|[1][2][A]|:');
        O.Verify();
    end;




}

codeunit 92062 "ERK Value Forms AssertError"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // asserterror Evaluate(R, Txt) on an R that held 'ERK Code: P': last error code and text, Format(R) after, call stack not empty.
    local procedure AsErr(var O: Codeunit "Probe Observer"; Name: Text; Txt: Text)
    var
        R: RecordId;
    begin
        Evaluate(R, 'ERK Code: P');
        ClearLastError();
        asserterror Evaluate(R, Txt);
        O.Observe(Name, GetLastErrorCode() + '|' + GetLastErrorText() + '|' + Format(R) + '|' + Format(GetLastErrorCallStack() <> ''));
    end;

    [Test]
    procedure RecordId_AssertError_Integer_One()
    var
        O: Codeunit "Probe Observer";
    begin
        AsErr(O, 'num 1.5', '92012: 1.5');
        AsErr(O, 'num abc', '92012: abc');
        AsErr(O, 'num ""', '92012: ""');
        AsErr(O, 'num " "', '92012: " "');
        AsErr(O, 'name 1.5', 'ERK Integer: 1.5');
        AsErr(O, 'name abc', 'ERK Integer: abc');
        AsErr(O, 'name ""', 'ERK Integer: ""');
        AsErr(O, 'name " "', 'ERK Integer: " "');
        O.Expect('num 1.5', 'Evaluate|The value "1.5" can''t be evaluated into type Integer.|ERK Code: P|Yes');
        O.Expect('num abc', 'Evaluate|The value "abc" can''t be evaluated into type Integer.|ERK Code: P|Yes');
        O.Expect('num ""', 'Evaluate|The value "" can''t be evaluated into type Integer.|ERK Code: P|Yes');
        O.Expect('num " "', 'Evaluate|The value " " can''t be evaluated into type Integer.|ERK Code: P|Yes');
        O.Expect('name 1.5', 'Evaluate|The value "1.5" can''t be evaluated into type Integer.|ERK Code: P|Yes');
        O.Expect('name abc', 'Evaluate|The value "abc" can''t be evaluated into type Integer.|ERK Code: P|Yes');
        O.Expect('name ""', 'Evaluate|The value "" can''t be evaluated into type Integer.|ERK Code: P|Yes');
        O.Expect('name " "', 'Evaluate|The value " " can''t be evaluated into type Integer.|ERK Code: P|Yes');
        O.Verify();
    end;



    [Test]
    procedure RecordId_AssertError_Integer_Before()
    var
        O: Codeunit "Probe Observer";
    begin
        AsErr(O, 'num 1.5,A', '92023: 1.5,A');
        AsErr(O, 'num abc,A', '92023: abc,A');
        AsErr(O, 'num ,A', '92023: ,A');
        AsErr(O, 'num "",A', '92023: "",A');
        AsErr(O, 'num " ",A', '92023: " ",A');
        AsErr(O, 'name 1.5,A', 'ERK Integer Code: 1.5,A');
        AsErr(O, 'name abc,A', 'ERK Integer Code: abc,A');
        AsErr(O, 'name ,A', 'ERK Integer Code: ,A');
        AsErr(O, 'name "",A', 'ERK Integer Code: "",A');
        AsErr(O, 'name " ",A', 'ERK Integer Code: " ",A');
        O.Expect('num 1.5,A', 'Evaluate|The value "1.5" can''t be evaluated into type Integer.|ERK Code: P|Yes');
        O.Expect('num abc,A', 'Evaluate|The value "abc" can''t be evaluated into type Integer.|ERK Code: P|Yes');
        O.Expect('num ,A', 'Evaluate|The value "" can''t be evaluated into type Integer.|ERK Code: P|Yes');
        O.Expect('num "",A', 'Evaluate|The value "" can''t be evaluated into type Integer.|ERK Code: P|Yes');
        O.Expect('num " ",A', 'Evaluate|The value " " can''t be evaluated into type Integer.|ERK Code: P|Yes');
        O.Expect('name 1.5,A', 'Evaluate|The value "1.5" can''t be evaluated into type Integer.|ERK Code: P|Yes');
        O.Expect('name abc,A', 'Evaluate|The value "abc" can''t be evaluated into type Integer.|ERK Code: P|Yes');
        O.Expect('name ,A', 'Evaluate|The value "" can''t be evaluated into type Integer.|ERK Code: P|Yes');
        O.Expect('name "",A', 'Evaluate|The value "" can''t be evaluated into type Integer.|ERK Code: P|Yes');
        O.Expect('name " ",A', 'Evaluate|The value " " can''t be evaluated into type Integer.|ERK Code: P|Yes');
        O.Verify();
    end;



    [Test]
    procedure RecordId_AssertError_Integer_After()
    var
        O: Codeunit "Probe Observer";
    begin
        AsErr(O, 'num A,1.5', '92034: A,1.5');
        AsErr(O, 'num A,abc', '92034: A,abc');
        AsErr(O, 'num A,""', '92034: A,""');
        AsErr(O, 'num A," "', '92034: A," "');
        AsErr(O, 'name A,1.5', 'ERK Code Integer: A,1.5');
        AsErr(O, 'name A,abc', 'ERK Code Integer: A,abc');
        AsErr(O, 'name A,""', 'ERK Code Integer: A,""');
        AsErr(O, 'name A," "', 'ERK Code Integer: A," "');
        O.Expect('num A,1.5', 'Evaluate|The value "1.5" can''t be evaluated into type Integer.|ERK Code: P|Yes');
        O.Expect('num A,abc', 'Evaluate|The value "abc" can''t be evaluated into type Integer.|ERK Code: P|Yes');
        O.Expect('num A,""', 'Evaluate|The value "" can''t be evaluated into type Integer.|ERK Code: P|Yes');
        O.Expect('num A," "', 'Evaluate|The value " " can''t be evaluated into type Integer.|ERK Code: P|Yes');
        O.Expect('name A,1.5', 'Evaluate|The value "1.5" can''t be evaluated into type Integer.|ERK Code: P|Yes');
        O.Expect('name A,abc', 'Evaluate|The value "abc" can''t be evaluated into type Integer.|ERK Code: P|Yes');
        O.Expect('name A,""', 'Evaluate|The value "" can''t be evaluated into type Integer.|ERK Code: P|Yes');
        O.Expect('name A," "', 'Evaluate|The value " " can''t be evaluated into type Integer.|ERK Code: P|Yes');
        O.Verify();
    end;



    [Test]
    procedure RecordId_AssertError_BigInteger_One()
    var
        O: Codeunit "Probe Observer";
    begin
        AsErr(O, 'num 1.5', '92013: 1.5');
        AsErr(O, 'num abc', '92013: abc');
        AsErr(O, 'num ""', '92013: ""');
        AsErr(O, 'num " "', '92013: " "');
        AsErr(O, 'name 1.5', 'ERK BigInteger: 1.5');
        AsErr(O, 'name abc', 'ERK BigInteger: abc');
        AsErr(O, 'name ""', 'ERK BigInteger: ""');
        AsErr(O, 'name " "', 'ERK BigInteger: " "');
        O.Expect('num 1.5', 'Evaluate|The value "1.5" can''t be evaluated into type BigInteger.|ERK Code: P|Yes');
        O.Expect('num abc', 'Evaluate|The value "abc" can''t be evaluated into type BigInteger.|ERK Code: P|Yes');
        O.Expect('num ""', 'Evaluate|The value "" can''t be evaluated into type BigInteger.|ERK Code: P|Yes');
        O.Expect('num " "', 'Evaluate|The value " " can''t be evaluated into type BigInteger.|ERK Code: P|Yes');
        O.Expect('name 1.5', 'Evaluate|The value "1.5" can''t be evaluated into type BigInteger.|ERK Code: P|Yes');
        O.Expect('name abc', 'Evaluate|The value "abc" can''t be evaluated into type BigInteger.|ERK Code: P|Yes');
        O.Expect('name ""', 'Evaluate|The value "" can''t be evaluated into type BigInteger.|ERK Code: P|Yes');
        O.Expect('name " "', 'Evaluate|The value " " can''t be evaluated into type BigInteger.|ERK Code: P|Yes');
        O.Verify();
    end;



    [Test]
    procedure RecordId_AssertError_BigInteger_Before()
    var
        O: Codeunit "Probe Observer";
    begin
        AsErr(O, 'num 1.5,A', '92024: 1.5,A');
        AsErr(O, 'num abc,A', '92024: abc,A');
        AsErr(O, 'num ,A', '92024: ,A');
        AsErr(O, 'num "",A', '92024: "",A');
        AsErr(O, 'num " ",A', '92024: " ",A');
        AsErr(O, 'name 1.5,A', 'ERK BigInteger Code: 1.5,A');
        AsErr(O, 'name abc,A', 'ERK BigInteger Code: abc,A');
        AsErr(O, 'name ,A', 'ERK BigInteger Code: ,A');
        AsErr(O, 'name "",A', 'ERK BigInteger Code: "",A');
        AsErr(O, 'name " ",A', 'ERK BigInteger Code: " ",A');
        O.Expect('num 1.5,A', 'Evaluate|The value "1.5" can''t be evaluated into type BigInteger.|ERK Code: P|Yes');
        O.Expect('num abc,A', 'Evaluate|The value "abc" can''t be evaluated into type BigInteger.|ERK Code: P|Yes');
        O.Expect('num ,A', 'Evaluate|The value "" can''t be evaluated into type BigInteger.|ERK Code: P|Yes');
        O.Expect('num "",A', 'Evaluate|The value "" can''t be evaluated into type BigInteger.|ERK Code: P|Yes');
        O.Expect('num " ",A', 'Evaluate|The value " " can''t be evaluated into type BigInteger.|ERK Code: P|Yes');
        O.Expect('name 1.5,A', 'Evaluate|The value "1.5" can''t be evaluated into type BigInteger.|ERK Code: P|Yes');
        O.Expect('name abc,A', 'Evaluate|The value "abc" can''t be evaluated into type BigInteger.|ERK Code: P|Yes');
        O.Expect('name ,A', 'Evaluate|The value "" can''t be evaluated into type BigInteger.|ERK Code: P|Yes');
        O.Expect('name "",A', 'Evaluate|The value "" can''t be evaluated into type BigInteger.|ERK Code: P|Yes');
        O.Expect('name " ",A', 'Evaluate|The value " " can''t be evaluated into type BigInteger.|ERK Code: P|Yes');
        O.Verify();
    end;



    [Test]
    procedure RecordId_AssertError_BigInteger_After()
    var
        O: Codeunit "Probe Observer";
    begin
        AsErr(O, 'num A,1.5', '92035: A,1.5');
        AsErr(O, 'num A,abc', '92035: A,abc');
        AsErr(O, 'num A,""', '92035: A,""');
        AsErr(O, 'num A," "', '92035: A," "');
        AsErr(O, 'name A,1.5', 'ERK Code BigInteger: A,1.5');
        AsErr(O, 'name A,abc', 'ERK Code BigInteger: A,abc');
        AsErr(O, 'name A,""', 'ERK Code BigInteger: A,""');
        AsErr(O, 'name A," "', 'ERK Code BigInteger: A," "');
        O.Expect('num A,1.5', 'Evaluate|The value "1.5" can''t be evaluated into type BigInteger.|ERK Code: P|Yes');
        O.Expect('num A,abc', 'Evaluate|The value "abc" can''t be evaluated into type BigInteger.|ERK Code: P|Yes');
        O.Expect('num A,""', 'Evaluate|The value "" can''t be evaluated into type BigInteger.|ERK Code: P|Yes');
        O.Expect('num A," "', 'Evaluate|The value " " can''t be evaluated into type BigInteger.|ERK Code: P|Yes');
        O.Expect('name A,1.5', 'Evaluate|The value "1.5" can''t be evaluated into type BigInteger.|ERK Code: P|Yes');
        O.Expect('name A,abc', 'Evaluate|The value "abc" can''t be evaluated into type BigInteger.|ERK Code: P|Yes');
        O.Expect('name A,""', 'Evaluate|The value "" can''t be evaluated into type BigInteger.|ERK Code: P|Yes');
        O.Expect('name A," "', 'Evaluate|The value " " can''t be evaluated into type BigInteger.|ERK Code: P|Yes');
        O.Verify();
    end;



    [Test]
    procedure RecordId_AssertError_Decimal_One()
    var
        O: Codeunit "Probe Observer";
    begin
        AsErr(O, 'num 1.2.3', '92014: 1.2.3');
        AsErr(O, 'num abc', '92014: abc');
        AsErr(O, 'num "1.5', '92014: "1.5');
        AsErr(O, 'num "1.5"x', '92014: "1.5"x');
        AsErr(O, 'num ""', '92014: ""');
        AsErr(O, 'num " "', '92014: " "');
        AsErr(O, 'name 1.2.3', 'ERK Decimal: 1.2.3');
        AsErr(O, 'name abc', 'ERK Decimal: abc');
        AsErr(O, 'name "1.5', 'ERK Decimal: "1.5');
        AsErr(O, 'name "1.5"x', 'ERK Decimal: "1.5"x');
        AsErr(O, 'name ""', 'ERK Decimal: ""');
        AsErr(O, 'name " "', 'ERK Decimal: " "');
        O.Expect('num 1.2.3', 'Evaluate|The value "1.2.3" can''t be evaluated into type Decimal.|ERK Code: P|Yes');
        O.Expect('num abc', 'Evaluate|The value "abc" can''t be evaluated into type Decimal.|ERK Code: P|Yes');
        O.Expect('num "1.5', 'Evaluate|The value "92014: "1.5" can''t be evaluated into type RecordID.|ERK Code: P|Yes');
        O.Expect('num "1.5"x', 'Evaluate|The value "92014: "1.5"x" can''t be evaluated into type RecordID.|ERK Code: P|Yes');
        O.Expect('num ""', 'Evaluate|The value "" can''t be evaluated into type Decimal.|ERK Code: P|Yes');
        O.Expect('num " "', 'Evaluate|The value " " can''t be evaluated into type Decimal.|ERK Code: P|Yes');
        O.Expect('name 1.2.3', 'Evaluate|The value "1.2.3" can''t be evaluated into type Decimal.|ERK Code: P|Yes');
        O.Expect('name abc', 'Evaluate|The value "abc" can''t be evaluated into type Decimal.|ERK Code: P|Yes');
        O.Expect('name "1.5', 'Evaluate|The value "ERK Decimal: "1.5" can''t be evaluated into type RecordID.|ERK Code: P|Yes');
        O.Expect('name "1.5"x', 'Evaluate|The value "ERK Decimal: "1.5"x" can''t be evaluated into type RecordID.|ERK Code: P|Yes');
        O.Expect('name ""', 'Evaluate|The value "" can''t be evaluated into type Decimal.|ERK Code: P|Yes');
        O.Expect('name " "', 'Evaluate|The value " " can''t be evaluated into type Decimal.|ERK Code: P|Yes');
        O.Verify();
    end;




    [Test]
    procedure RecordId_AssertError_Decimal_Before()
    var
        O: Codeunit "Probe Observer";
    begin
        AsErr(O, 'num 1.2.3,A', '92025: 1.2.3,A');
        AsErr(O, 'num abc,A', '92025: abc,A');
        AsErr(O, 'num "1.5,A', '92025: "1.5,A');
        AsErr(O, 'num "1.5"x,A', '92025: "1.5"x,A');
        AsErr(O, 'num ,A', '92025: ,A');
        AsErr(O, 'num "",A', '92025: "",A');
        AsErr(O, 'num " ",A', '92025: " ",A');
        AsErr(O, 'name 1.2.3,A', 'ERK Decimal Code: 1.2.3,A');
        AsErr(O, 'name abc,A', 'ERK Decimal Code: abc,A');
        AsErr(O, 'name "1.5,A', 'ERK Decimal Code: "1.5,A');
        AsErr(O, 'name "1.5"x,A', 'ERK Decimal Code: "1.5"x,A');
        AsErr(O, 'name ,A', 'ERK Decimal Code: ,A');
        AsErr(O, 'name "",A', 'ERK Decimal Code: "",A');
        AsErr(O, 'name " ",A', 'ERK Decimal Code: " ",A');
        O.Expect('num 1.2.3,A', 'Evaluate|The value "1.2.3" can''t be evaluated into type Decimal.|ERK Code: P|Yes');
        O.Expect('num abc,A', 'Evaluate|The value "abc" can''t be evaluated into type Decimal.|ERK Code: P|Yes');
        O.Expect('num "1.5,A', 'Evaluate|The value "92025: "1.5,A" can''t be evaluated into type RecordID.|ERK Code: P|Yes');
        O.Expect('num "1.5"x,A', 'Evaluate|The value "92025: "1.5"x,A" can''t be evaluated into type RecordID.|ERK Code: P|Yes');
        O.Expect('num ,A', 'Evaluate|The value "" can''t be evaluated into type Decimal.|ERK Code: P|Yes');
        O.Expect('num "",A', 'Evaluate|The value "" can''t be evaluated into type Decimal.|ERK Code: P|Yes');
        O.Expect('num " ",A', 'Evaluate|The value " " can''t be evaluated into type Decimal.|ERK Code: P|Yes');
        O.Expect('name 1.2.3,A', 'Evaluate|The value "1.2.3" can''t be evaluated into type Decimal.|ERK Code: P|Yes');
        O.Expect('name abc,A', 'Evaluate|The value "abc" can''t be evaluated into type Decimal.|ERK Code: P|Yes');
        O.Expect('name "1.5,A', 'Evaluate|The value "ERK Decimal Code: "1.5,A" can''t be evaluated into type RecordID.|ERK Code: P|Yes');
        O.Expect('name "1.5"x,A', 'Evaluate|The value "ERK Decimal Code: "1.5"x,A" can''t be evaluated into type RecordID.|ERK Code: P|Yes');
        O.Expect('name ,A', 'Evaluate|The value "" can''t be evaluated into type Decimal.|ERK Code: P|Yes');
        O.Expect('name "",A', 'Evaluate|The value "" can''t be evaluated into type Decimal.|ERK Code: P|Yes');
        O.Expect('name " ",A', 'Evaluate|The value " " can''t be evaluated into type Decimal.|ERK Code: P|Yes');
        O.Verify();
    end;




    [Test]
    procedure RecordId_AssertError_Decimal_After()
    var
        O: Codeunit "Probe Observer";
    begin
        AsErr(O, 'num A,1.2.3', '92036: A,1.2.3');
        AsErr(O, 'num A,abc', '92036: A,abc');
        AsErr(O, 'num A,"1.5', '92036: A,"1.5');
        AsErr(O, 'num A,"1.5"x', '92036: A,"1.5"x');
        AsErr(O, 'num A,""', '92036: A,""');
        AsErr(O, 'num A," "', '92036: A," "');
        AsErr(O, 'name A,1.2.3', 'ERK Code Decimal: A,1.2.3');
        AsErr(O, 'name A,abc', 'ERK Code Decimal: A,abc');
        AsErr(O, 'name A,"1.5', 'ERK Code Decimal: A,"1.5');
        AsErr(O, 'name A,"1.5"x', 'ERK Code Decimal: A,"1.5"x');
        AsErr(O, 'name A,""', 'ERK Code Decimal: A,""');
        AsErr(O, 'name A," "', 'ERK Code Decimal: A," "');
        O.Expect('num A,1.2.3', 'Evaluate|The value "1.2.3" can''t be evaluated into type Decimal.|ERK Code: P|Yes');
        O.Expect('num A,abc', 'Evaluate|The value "abc" can''t be evaluated into type Decimal.|ERK Code: P|Yes');
        O.Expect('num A,"1.5', 'Evaluate|The value "92036: A,"1.5" can''t be evaluated into type RecordID.|ERK Code: P|Yes');
        O.Expect('num A,"1.5"x', 'Evaluate|The value "92036: A,"1.5"x" can''t be evaluated into type RecordID.|ERK Code: P|Yes');
        O.Expect('num A,""', 'Evaluate|The value "" can''t be evaluated into type Decimal.|ERK Code: P|Yes');
        O.Expect('num A," "', 'Evaluate|The value " " can''t be evaluated into type Decimal.|ERK Code: P|Yes');
        O.Expect('name A,1.2.3', 'Evaluate|The value "1.2.3" can''t be evaluated into type Decimal.|ERK Code: P|Yes');
        O.Expect('name A,abc', 'Evaluate|The value "abc" can''t be evaluated into type Decimal.|ERK Code: P|Yes');
        O.Expect('name A,"1.5', 'Evaluate|The value "ERK Code Decimal: A,"1.5" can''t be evaluated into type RecordID.|ERK Code: P|Yes');
        O.Expect('name A,"1.5"x', 'Evaluate|The value "ERK Code Decimal: A,"1.5"x" can''t be evaluated into type RecordID.|ERK Code: P|Yes');
        O.Expect('name A,""', 'Evaluate|The value "" can''t be evaluated into type Decimal.|ERK Code: P|Yes');
        O.Expect('name A," "', 'Evaluate|The value " " can''t be evaluated into type Decimal.|ERK Code: P|Yes');
        O.Verify();
    end;




    [Test]
    procedure RecordId_AssertError_Option_One()
    var
        O: Codeunit "Probe Observer";
    begin
        AsErr(O, 'num Gamma', '92015: Gamma');
        AsErr(O, 'num ""', '92015: ""');
        AsErr(O, 'num " "', '92015: " "');
        AsErr(O, 'name Gamma', 'ERK Option: Gamma');
        AsErr(O, 'name ""', 'ERK Option: ""');
        AsErr(O, 'name " "', 'ERK Option: " "');
        O.Expect('num Gamma', 'InvalidOptionString|''Gamma'' is not an option. The existing options are: Alpha,Beta|ERK Code: P|Yes');
        O.Expect('num ""', 'InvalidOptionString|'''' is not an option. The existing options are: Alpha,Beta|ERK Code: P|Yes');
        O.Expect('num " "', 'InvalidOptionString|'' '' is not an option. The existing options are: Alpha,Beta|ERK Code: P|Yes');
        O.Expect('name Gamma', 'InvalidOptionString|''Gamma'' is not an option. The existing options are: Alpha,Beta|ERK Code: P|Yes');
        O.Expect('name ""', 'InvalidOptionString|'''' is not an option. The existing options are: Alpha,Beta|ERK Code: P|Yes');
        O.Expect('name " "', 'InvalidOptionString|'' '' is not an option. The existing options are: Alpha,Beta|ERK Code: P|Yes');
        O.Verify();
    end;



    [Test]
    procedure RecordId_AssertError_Option_Before()
    var
        O: Codeunit "Probe Observer";
    begin
        AsErr(O, 'num Gamma,A', '92026: Gamma,A');
        AsErr(O, 'num ,A', '92026: ,A');
        AsErr(O, 'num "",A', '92026: "",A');
        AsErr(O, 'num " ",A', '92026: " ",A');
        AsErr(O, 'name Gamma,A', 'ERK Option Code: Gamma,A');
        AsErr(O, 'name ,A', 'ERK Option Code: ,A');
        AsErr(O, 'name "",A', 'ERK Option Code: "",A');
        AsErr(O, 'name " ",A', 'ERK Option Code: " ",A');
        O.Expect('num Gamma,A', 'InvalidOptionString|''Gamma'' is not an option. The existing options are: Alpha,Beta|ERK Code: P|Yes');
        O.Expect('num ,A', 'InvalidOptionString|'''' is not an option. The existing options are: Alpha,Beta|ERK Code: P|Yes');
        O.Expect('num "",A', 'InvalidOptionString|'''' is not an option. The existing options are: Alpha,Beta|ERK Code: P|Yes');
        O.Expect('num " ",A', 'InvalidOptionString|'' '' is not an option. The existing options are: Alpha,Beta|ERK Code: P|Yes');
        O.Expect('name Gamma,A', 'InvalidOptionString|''Gamma'' is not an option. The existing options are: Alpha,Beta|ERK Code: P|Yes');
        O.Expect('name ,A', 'InvalidOptionString|'''' is not an option. The existing options are: Alpha,Beta|ERK Code: P|Yes');
        O.Expect('name "",A', 'InvalidOptionString|'''' is not an option. The existing options are: Alpha,Beta|ERK Code: P|Yes');
        O.Expect('name " ",A', 'InvalidOptionString|'' '' is not an option. The existing options are: Alpha,Beta|ERK Code: P|Yes');
        O.Verify();
    end;



    [Test]
    procedure RecordId_AssertError_Option_After()
    var
        O: Codeunit "Probe Observer";
    begin
        AsErr(O, 'num A,Gamma', '92037: A,Gamma');
        AsErr(O, 'num A,""', '92037: A,""');
        AsErr(O, 'num A," "', '92037: A," "');
        AsErr(O, 'name A,Gamma', 'ERK Code Option: A,Gamma');
        AsErr(O, 'name A,""', 'ERK Code Option: A,""');
        AsErr(O, 'name A," "', 'ERK Code Option: A," "');
        O.Expect('num A,Gamma', 'InvalidOptionString|''Gamma'' is not an option. The existing options are: Alpha,Beta|ERK Code: P|Yes');
        O.Expect('num A,""', 'InvalidOptionString|'''' is not an option. The existing options are: Alpha,Beta|ERK Code: P|Yes');
        O.Expect('num A," "', 'InvalidOptionString|'' '' is not an option. The existing options are: Alpha,Beta|ERK Code: P|Yes');
        O.Expect('name A,Gamma', 'InvalidOptionString|''Gamma'' is not an option. The existing options are: Alpha,Beta|ERK Code: P|Yes');
        O.Expect('name A,""', 'InvalidOptionString|'''' is not an option. The existing options are: Alpha,Beta|ERK Code: P|Yes');
        O.Expect('name A," "', 'InvalidOptionString|'' '' is not an option. The existing options are: Alpha,Beta|ERK Code: P|Yes');
        O.Verify();
    end;



    [Test]
    procedure RecordId_AssertError_Enum_One()
    var
        O: Codeunit "Probe Observer";
    begin
        AsErr(O, 'num Gamma', '92016: Gamma');
        AsErr(O, 'num ""', '92016: ""');
        AsErr(O, 'num " "', '92016: " "');
        AsErr(O, 'name Gamma', 'ERK Enum: Gamma');
        AsErr(O, 'name ""', 'ERK Enum: ""');
        AsErr(O, 'name " "', 'ERK Enum: " "');
        O.Expect('num Gamma', 'InvalidOptionString|''Gamma'' is not an option. The existing options are: Alpha,Beta|ERK Code: P|Yes');
        O.Expect('num ""', 'InvalidOptionString|'''' is not an option. The existing options are: Alpha,Beta|ERK Code: P|Yes');
        O.Expect('num " "', 'InvalidOptionString|'' '' is not an option. The existing options are: Alpha,Beta|ERK Code: P|Yes');
        O.Expect('name Gamma', 'InvalidOptionString|''Gamma'' is not an option. The existing options are: Alpha,Beta|ERK Code: P|Yes');
        O.Expect('name ""', 'InvalidOptionString|'''' is not an option. The existing options are: Alpha,Beta|ERK Code: P|Yes');
        O.Expect('name " "', 'InvalidOptionString|'' '' is not an option. The existing options are: Alpha,Beta|ERK Code: P|Yes');
        O.Verify();
    end;



    [Test]
    procedure RecordId_AssertError_Enum_Before()
    var
        O: Codeunit "Probe Observer";
    begin
        AsErr(O, 'num Gamma,A', '92027: Gamma,A');
        AsErr(O, 'num ,A', '92027: ,A');
        AsErr(O, 'num "",A', '92027: "",A');
        AsErr(O, 'num " ",A', '92027: " ",A');
        AsErr(O, 'name Gamma,A', 'ERK Enum Code: Gamma,A');
        AsErr(O, 'name ,A', 'ERK Enum Code: ,A');
        AsErr(O, 'name "",A', 'ERK Enum Code: "",A');
        AsErr(O, 'name " ",A', 'ERK Enum Code: " ",A');
        O.Expect('num Gamma,A', 'InvalidOptionString|''Gamma'' is not an option. The existing options are: Alpha,Beta|ERK Code: P|Yes');
        O.Expect('num ,A', 'InvalidOptionString|'''' is not an option. The existing options are: Alpha,Beta|ERK Code: P|Yes');
        O.Expect('num "",A', 'InvalidOptionString|'''' is not an option. The existing options are: Alpha,Beta|ERK Code: P|Yes');
        O.Expect('num " ",A', 'InvalidOptionString|'' '' is not an option. The existing options are: Alpha,Beta|ERK Code: P|Yes');
        O.Expect('name Gamma,A', 'InvalidOptionString|''Gamma'' is not an option. The existing options are: Alpha,Beta|ERK Code: P|Yes');
        O.Expect('name ,A', 'InvalidOptionString|'''' is not an option. The existing options are: Alpha,Beta|ERK Code: P|Yes');
        O.Expect('name "",A', 'InvalidOptionString|'''' is not an option. The existing options are: Alpha,Beta|ERK Code: P|Yes');
        O.Expect('name " ",A', 'InvalidOptionString|'' '' is not an option. The existing options are: Alpha,Beta|ERK Code: P|Yes');
        O.Verify();
    end;



    [Test]
    procedure RecordId_AssertError_Enum_After()
    var
        O: Codeunit "Probe Observer";
    begin
        AsErr(O, 'num A,Gamma', '92038: A,Gamma');
        AsErr(O, 'num A,""', '92038: A,""');
        AsErr(O, 'num A," "', '92038: A," "');
        AsErr(O, 'name A,Gamma', 'ERK Code Enum: A,Gamma');
        AsErr(O, 'name A,""', 'ERK Code Enum: A,""');
        AsErr(O, 'name A," "', 'ERK Code Enum: A," "');
        O.Expect('num A,Gamma', 'InvalidOptionString|''Gamma'' is not an option. The existing options are: Alpha,Beta|ERK Code: P|Yes');
        O.Expect('num A,""', 'InvalidOptionString|'''' is not an option. The existing options are: Alpha,Beta|ERK Code: P|Yes');
        O.Expect('num A," "', 'InvalidOptionString|'' '' is not an option. The existing options are: Alpha,Beta|ERK Code: P|Yes');
        O.Expect('name A,Gamma', 'InvalidOptionString|''Gamma'' is not an option. The existing options are: Alpha,Beta|ERK Code: P|Yes');
        O.Expect('name A,""', 'InvalidOptionString|'''' is not an option. The existing options are: Alpha,Beta|ERK Code: P|Yes');
        O.Expect('name A," "', 'InvalidOptionString|'' '' is not an option. The existing options are: Alpha,Beta|ERK Code: P|Yes');
        O.Verify();
    end;



    [Test]
    procedure RecordId_AssertError_Boolean_One()
    var
        O: Codeunit "Probe Observer";
    begin
        AsErr(O, 'num maybe', '92017: maybe');
        AsErr(O, 'num ""', '92017: ""');
        AsErr(O, 'num " "', '92017: " "');
        AsErr(O, 'name maybe', 'ERK Boolean: maybe');
        AsErr(O, 'name ""', 'ERK Boolean: ""');
        AsErr(O, 'name " "', 'ERK Boolean: " "');
        O.Expect('num maybe', 'Evaluate|The value "maybe" can''t be evaluated into type Boolean.|ERK Code: P|Yes');
        O.Expect('num ""', 'Evaluate|The value "" can''t be evaluated into type Boolean.|ERK Code: P|Yes');
        O.Expect('num " "', 'Evaluate|The value "" can''t be evaluated into type Boolean.|ERK Code: P|Yes');
        O.Expect('name maybe', 'Evaluate|The value "maybe" can''t be evaluated into type Boolean.|ERK Code: P|Yes');
        O.Expect('name ""', 'Evaluate|The value "" can''t be evaluated into type Boolean.|ERK Code: P|Yes');
        O.Expect('name " "', 'Evaluate|The value "" can''t be evaluated into type Boolean.|ERK Code: P|Yes');
        O.Verify();
    end;



    [Test]
    procedure RecordId_AssertError_Boolean_Before()
    var
        O: Codeunit "Probe Observer";
    begin
        AsErr(O, 'num maybe,A', '92028: maybe,A');
        AsErr(O, 'num ,A', '92028: ,A');
        AsErr(O, 'num "",A', '92028: "",A');
        AsErr(O, 'num " ",A', '92028: " ",A');
        AsErr(O, 'name maybe,A', 'ERK Boolean Code: maybe,A');
        AsErr(O, 'name ,A', 'ERK Boolean Code: ,A');
        AsErr(O, 'name "",A', 'ERK Boolean Code: "",A');
        AsErr(O, 'name " ",A', 'ERK Boolean Code: " ",A');
        O.Expect('num maybe,A', 'Evaluate|The value "maybe" can''t be evaluated into type Boolean.|ERK Code: P|Yes');
        O.Expect('num ,A', 'Evaluate|The value "" can''t be evaluated into type Boolean.|ERK Code: P|Yes');
        O.Expect('num "",A', 'Evaluate|The value "" can''t be evaluated into type Boolean.|ERK Code: P|Yes');
        O.Expect('num " ",A', 'Evaluate|The value "" can''t be evaluated into type Boolean.|ERK Code: P|Yes');
        O.Expect('name maybe,A', 'Evaluate|The value "maybe" can''t be evaluated into type Boolean.|ERK Code: P|Yes');
        O.Expect('name ,A', 'Evaluate|The value "" can''t be evaluated into type Boolean.|ERK Code: P|Yes');
        O.Expect('name "",A', 'Evaluate|The value "" can''t be evaluated into type Boolean.|ERK Code: P|Yes');
        O.Expect('name " ",A', 'Evaluate|The value "" can''t be evaluated into type Boolean.|ERK Code: P|Yes');
        O.Verify();
    end;



    [Test]
    procedure RecordId_AssertError_Boolean_After()
    var
        O: Codeunit "Probe Observer";
    begin
        AsErr(O, 'num A,maybe', '92039: A,maybe');
        AsErr(O, 'num A,""', '92039: A,""');
        AsErr(O, 'num A," "', '92039: A," "');
        AsErr(O, 'name A,maybe', 'ERK Code Boolean: A,maybe');
        AsErr(O, 'name A,""', 'ERK Code Boolean: A,""');
        AsErr(O, 'name A," "', 'ERK Code Boolean: A," "');
        O.Expect('num A,maybe', 'Evaluate|The value "maybe" can''t be evaluated into type Boolean.|ERK Code: P|Yes');
        O.Expect('num A,""', 'Evaluate|The value "" can''t be evaluated into type Boolean.|ERK Code: P|Yes');
        O.Expect('num A," "', 'Evaluate|The value "" can''t be evaluated into type Boolean.|ERK Code: P|Yes');
        O.Expect('name A,maybe', 'Evaluate|The value "maybe" can''t be evaluated into type Boolean.|ERK Code: P|Yes');
        O.Expect('name A,""', 'Evaluate|The value "" can''t be evaluated into type Boolean.|ERK Code: P|Yes');
        O.Expect('name A," "', 'Evaluate|The value "" can''t be evaluated into type Boolean.|ERK Code: P|Yes');
        O.Verify();
    end;



    [Test]
    procedure RecordId_AssertError_Date_One()
    var
        O: Codeunit "Probe Observer";
    begin
        AsErr(O, 'num 20240102', '92018: 20240102');
        AsErr(O, 'num abc', '92018: abc');
        AsErr(O, 'num "20240102', '92018: "20240102');
        AsErr(O, 'num "20240102"x', '92018: "20240102"x');
        AsErr(O, 'name 20240102', 'ERK Date: 20240102');
        AsErr(O, 'name abc', 'ERK Date: abc');
        AsErr(O, 'name "20240102', 'ERK Date: "20240102');
        AsErr(O, 'name "20240102"x', 'ERK Date: "20240102"x');
        O.Expect('num 20240102', 'Evaluate|The format of the Date ''20240102'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|ERK Code: P|Yes');
        O.Expect('num abc', 'Evaluate|The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|ERK Code: P|Yes');
        O.Expect('num "20240102', 'Evaluate|The value "92018: "20240102" can''t be evaluated into type RecordID.|ERK Code: P|Yes');
        O.Expect('num "20240102"x', 'Evaluate|The value "92018: "20240102"x" can''t be evaluated into type RecordID.|ERK Code: P|Yes');
        O.Expect('name 20240102', 'Evaluate|The format of the Date ''20240102'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|ERK Code: P|Yes');
        O.Expect('name abc', 'Evaluate|The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|ERK Code: P|Yes');
        O.Expect('name "20240102', 'Evaluate|The value "ERK Date: "20240102" can''t be evaluated into type RecordID.|ERK Code: P|Yes');
        O.Expect('name "20240102"x', 'Evaluate|The value "ERK Date: "20240102"x" can''t be evaluated into type RecordID.|ERK Code: P|Yes');
        O.Verify();
    end;



    [Test]
    procedure RecordId_AssertError_Date_Before()
    var
        O: Codeunit "Probe Observer";
    begin
        AsErr(O, 'num 20240102,A', '92029: 20240102,A');
        AsErr(O, 'num abc,A', '92029: abc,A');
        AsErr(O, 'num "20240102,A', '92029: "20240102,A');
        AsErr(O, 'num "20240102"x,A', '92029: "20240102"x,A');
        AsErr(O, 'name 20240102,A', 'ERK Date Code: 20240102,A');
        AsErr(O, 'name abc,A', 'ERK Date Code: abc,A');
        AsErr(O, 'name "20240102,A', 'ERK Date Code: "20240102,A');
        AsErr(O, 'name "20240102"x,A', 'ERK Date Code: "20240102"x,A');
        O.Expect('num 20240102,A', 'Evaluate|The format of the Date ''20240102'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|ERK Code: P|Yes');
        O.Expect('num abc,A', 'Evaluate|The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|ERK Code: P|Yes');
        O.Expect('num "20240102,A', 'Evaluate|The value "92029: "20240102,A" can''t be evaluated into type RecordID.|ERK Code: P|Yes');
        O.Expect('num "20240102"x,A', 'Evaluate|The value "92029: "20240102"x,A" can''t be evaluated into type RecordID.|ERK Code: P|Yes');
        O.Expect('name 20240102,A', 'Evaluate|The format of the Date ''20240102'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|ERK Code: P|Yes');
        O.Expect('name abc,A', 'Evaluate|The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|ERK Code: P|Yes');
        O.Expect('name "20240102,A', 'Evaluate|The value "ERK Date Code: "20240102,A" can''t be evaluated into type RecordID.|ERK Code: P|Yes');
        O.Expect('name "20240102"x,A', 'Evaluate|The value "ERK Date Code: "20240102"x,A" can''t be evaluated into type RecordID.|ERK Code: P|Yes');
        O.Verify();
    end;



    [Test]
    procedure RecordId_AssertError_Date_After()
    var
        O: Codeunit "Probe Observer";
    begin
        AsErr(O, 'num A,20240102', '92040: A,20240102');
        AsErr(O, 'num A,abc', '92040: A,abc');
        AsErr(O, 'num A,"20240102', '92040: A,"20240102');
        AsErr(O, 'num A,"20240102"x', '92040: A,"20240102"x');
        AsErr(O, 'name A,20240102', 'ERK Code Date: A,20240102');
        AsErr(O, 'name A,abc', 'ERK Code Date: A,abc');
        AsErr(O, 'name A,"20240102', 'ERK Code Date: A,"20240102');
        AsErr(O, 'name A,"20240102"x', 'ERK Code Date: A,"20240102"x');
        O.Expect('num A,20240102', 'Evaluate|The format of the Date ''20240102'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|ERK Code: P|Yes');
        O.Expect('num A,abc', 'Evaluate|The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|ERK Code: P|Yes');
        O.Expect('num A,"20240102', 'Evaluate|The value "92040: A,"20240102" can''t be evaluated into type RecordID.|ERK Code: P|Yes');
        O.Expect('num A,"20240102"x', 'Evaluate|The value "92040: A,"20240102"x" can''t be evaluated into type RecordID.|ERK Code: P|Yes');
        O.Expect('name A,20240102', 'Evaluate|The format of the Date ''20240102'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|ERK Code: P|Yes');
        O.Expect('name A,abc', 'Evaluate|The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|ERK Code: P|Yes');
        O.Expect('name A,"20240102', 'Evaluate|The value "ERK Code Date: A,"20240102" can''t be evaluated into type RecordID.|ERK Code: P|Yes');
        O.Expect('name A,"20240102"x', 'Evaluate|The value "ERK Code Date: A,"20240102"x" can''t be evaluated into type RecordID.|ERK Code: P|Yes');
        O.Verify();
    end;



    [Test]
    procedure RecordId_AssertError_Time_One()
    var
        O: Codeunit "Probe Observer";
    begin
        AsErr(O, 'num 25:00', '92019: 25:00');
        AsErr(O, 'num abc', '92019: abc');
        AsErr(O, 'name 25:00', 'ERK Time: 25:00');
        AsErr(O, 'name abc', 'ERK Time: abc');
        O.Expect('num 25:00', 'Evaluate|The value "25:00" can''t be evaluated into type Time.|ERK Code: P|Yes');
        O.Expect('num abc', 'Evaluate|The value "abc" can''t be evaluated into type Time.|ERK Code: P|Yes');
        O.Expect('name 25:00', 'Evaluate|The value "25:00" can''t be evaluated into type Time.|ERK Code: P|Yes');
        O.Expect('name abc', 'Evaluate|The value "abc" can''t be evaluated into type Time.|ERK Code: P|Yes');
        O.Verify();
    end;



    [Test]
    procedure RecordId_AssertError_Time_Before()
    var
        O: Codeunit "Probe Observer";
    begin
        AsErr(O, 'num 25:00,A', '92030: 25:00,A');
        AsErr(O, 'num abc,A', '92030: abc,A');
        AsErr(O, 'name 25:00,A', 'ERK Time Code: 25:00,A');
        AsErr(O, 'name abc,A', 'ERK Time Code: abc,A');
        O.Expect('num 25:00,A', 'Evaluate|The value "25:00" can''t be evaluated into type Time.|ERK Code: P|Yes');
        O.Expect('num abc,A', 'Evaluate|The value "abc" can''t be evaluated into type Time.|ERK Code: P|Yes');
        O.Expect('name 25:00,A', 'Evaluate|The value "25:00" can''t be evaluated into type Time.|ERK Code: P|Yes');
        O.Expect('name abc,A', 'Evaluate|The value "abc" can''t be evaluated into type Time.|ERK Code: P|Yes');
        O.Verify();
    end;



    [Test]
    procedure RecordId_AssertError_Time_After()
    var
        O: Codeunit "Probe Observer";
    begin
        AsErr(O, 'num A,25:00', '92041: A,25:00');
        AsErr(O, 'num A,abc', '92041: A,abc');
        AsErr(O, 'name A,25:00', 'ERK Code Time: A,25:00');
        AsErr(O, 'name A,abc', 'ERK Code Time: A,abc');
        O.Expect('num A,25:00', 'Evaluate|The value "25:00" can''t be evaluated into type Time.|ERK Code: P|Yes');
        O.Expect('num A,abc', 'Evaluate|The value "abc" can''t be evaluated into type Time.|ERK Code: P|Yes');
        O.Expect('name A,25:00', 'Evaluate|The value "25:00" can''t be evaluated into type Time.|ERK Code: P|Yes');
        O.Expect('name A,abc', 'Evaluate|The value "abc" can''t be evaluated into type Time.|ERK Code: P|Yes');
        O.Verify();
    end;



    [Test]
    procedure RecordId_AssertError_DateTime_One()
    var
        O: Codeunit "Probe Observer";
    begin
        AsErr(O, 'num 2024-01-02T10:00:00', '92020: 2024-01-02T10:00:00');
        AsErr(O, 'num abc', '92020: abc');
        AsErr(O, 'name 2024-01-02T10:00:00', 'ERK DateTime: 2024-01-02T10:00:00');
        AsErr(O, 'name abc', 'ERK DateTime: abc');
        O.Expect('num 2024-01-02T10:00:00', 'DateInvalid|The date is not valid.|ERK Code: P|Yes');
        O.Expect('num abc', 'Evaluate|The value "abc" can''t be evaluated into type DateTime.|ERK Code: P|Yes');
        O.Expect('name 2024-01-02T10:00:00', 'DateInvalid|The date is not valid.|ERK Code: P|Yes');
        O.Expect('name abc', 'Evaluate|The value "abc" can''t be evaluated into type DateTime.|ERK Code: P|Yes');
        O.Verify();
    end;



    [Test]
    procedure RecordId_AssertError_DateTime_Before()
    var
        O: Codeunit "Probe Observer";
    begin
        AsErr(O, 'num 2024-01-02T10:00:00,A', '92031: 2024-01-02T10:00:00,A');
        AsErr(O, 'num abc,A', '92031: abc,A');
        AsErr(O, 'name 2024-01-02T10:00:00,A', 'ERK DateTime Code: 2024-01-02T10:00:00,A');
        AsErr(O, 'name abc,A', 'ERK DateTime Code: abc,A');
        O.Expect('num 2024-01-02T10:00:00,A', 'DateInvalid|The date is not valid.|ERK Code: P|Yes');
        O.Expect('num abc,A', 'Evaluate|The value "abc" can''t be evaluated into type DateTime.|ERK Code: P|Yes');
        O.Expect('name 2024-01-02T10:00:00,A', 'DateInvalid|The date is not valid.|ERK Code: P|Yes');
        O.Expect('name abc,A', 'Evaluate|The value "abc" can''t be evaluated into type DateTime.|ERK Code: P|Yes');
        O.Verify();
    end;



    [Test]
    procedure RecordId_AssertError_DateTime_After()
    var
        O: Codeunit "Probe Observer";
    begin
        AsErr(O, 'num A,2024-01-02T10:00:00', '92042: A,2024-01-02T10:00:00');
        AsErr(O, 'num A,abc', '92042: A,abc');
        AsErr(O, 'name A,2024-01-02T10:00:00', 'ERK Code DateTime: A,2024-01-02T10:00:00');
        AsErr(O, 'name A,abc', 'ERK Code DateTime: A,abc');
        O.Expect('num A,2024-01-02T10:00:00', 'DateInvalid|The date is not valid.|ERK Code: P|Yes');
        O.Expect('num A,abc', 'Evaluate|The value "abc" can''t be evaluated into type DateTime.|ERK Code: P|Yes');
        O.Expect('name A,2024-01-02T10:00:00', 'DateInvalid|The date is not valid.|ERK Code: P|Yes');
        O.Expect('name A,abc', 'Evaluate|The value "abc" can''t be evaluated into type DateTime.|ERK Code: P|Yes');
        O.Verify();
    end;



    [Test]
    procedure RecordId_AssertError_Guid_One()
    var
        O: Codeunit "Probe Observer";
    begin
        AsErr(O, 'num abc', '92021: abc');
        AsErr(O, 'num ""', '92021: ""');
        AsErr(O, 'num " "', '92021: " "');
        AsErr(O, 'name abc', 'ERK Guid: abc');
        AsErr(O, 'name ""', 'ERK Guid: ""');
        AsErr(O, 'name " "', 'ERK Guid: " "');
        O.Expect('num abc', 'InvalidGuidFormat|Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|ERK Code: P|Yes');
        O.Expect('num ""', 'InvalidGuidFormat|Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|ERK Code: P|Yes');
        O.Expect('num " "', 'InvalidGuidFormat|Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|ERK Code: P|Yes');
        O.Expect('name abc', 'InvalidGuidFormat|Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|ERK Code: P|Yes');
        O.Expect('name ""', 'InvalidGuidFormat|Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|ERK Code: P|Yes');
        O.Expect('name " "', 'InvalidGuidFormat|Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|ERK Code: P|Yes');
        O.Verify();
    end;



    [Test]
    procedure RecordId_AssertError_Guid_Before()
    var
        O: Codeunit "Probe Observer";
    begin
        AsErr(O, 'num abc,A', '92032: abc,A');
        AsErr(O, 'num ,A', '92032: ,A');
        AsErr(O, 'num "",A', '92032: "",A');
        AsErr(O, 'num " ",A', '92032: " ",A');
        AsErr(O, 'name abc,A', 'ERK Guid Code: abc,A');
        AsErr(O, 'name ,A', 'ERK Guid Code: ,A');
        AsErr(O, 'name "",A', 'ERK Guid Code: "",A');
        AsErr(O, 'name " ",A', 'ERK Guid Code: " ",A');
        O.Expect('num abc,A', 'InvalidGuidFormat|Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|ERK Code: P|Yes');
        O.Expect('num ,A', 'InvalidGuidFormat|Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|ERK Code: P|Yes');
        O.Expect('num "",A', 'InvalidGuidFormat|Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|ERK Code: P|Yes');
        O.Expect('num " ",A', 'InvalidGuidFormat|Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|ERK Code: P|Yes');
        O.Expect('name abc,A', 'InvalidGuidFormat|Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|ERK Code: P|Yes');
        O.Expect('name ,A', 'InvalidGuidFormat|Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|ERK Code: P|Yes');
        O.Expect('name "",A', 'InvalidGuidFormat|Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|ERK Code: P|Yes');
        O.Expect('name " ",A', 'InvalidGuidFormat|Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|ERK Code: P|Yes');
        O.Verify();
    end;



    [Test]
    procedure RecordId_AssertError_Guid_After()
    var
        O: Codeunit "Probe Observer";
    begin
        AsErr(O, 'num A,abc', '92043: A,abc');
        AsErr(O, 'num A,""', '92043: A,""');
        AsErr(O, 'num A," "', '92043: A," "');
        AsErr(O, 'name A,abc', 'ERK Code Guid: A,abc');
        AsErr(O, 'name A,""', 'ERK Code Guid: A,""');
        AsErr(O, 'name A," "', 'ERK Code Guid: A," "');
        O.Expect('num A,abc', 'InvalidGuidFormat|Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|ERK Code: P|Yes');
        O.Expect('num A,""', 'InvalidGuidFormat|Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|ERK Code: P|Yes');
        O.Expect('num A," "', 'InvalidGuidFormat|Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|ERK Code: P|Yes');
        O.Expect('name A,abc', 'InvalidGuidFormat|Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|ERK Code: P|Yes');
        O.Expect('name A,""', 'InvalidGuidFormat|Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|ERK Code: P|Yes');
        O.Expect('name A," "', 'InvalidGuidFormat|Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|ERK Code: P|Yes');
        O.Verify();
    end;



    [Test]
    procedure RecordId_AssertError_OptionCaptionML()
    var
        O: Codeunit "Probe Observer";
    begin
        AsErr(O, 'num Gamma', '92056: Gamma');
        AsErr(O, 'num ""', '92056: ""');
        AsErr(O, 'num " "', '92056: " "');
        AsErr(O, 'name Gamma', 'ERK Option CaptionML: Gamma');
        AsErr(O, 'name ""', 'ERK Option CaptionML: ""');
        AsErr(O, 'name " "', 'ERK Option CaptionML: " "');
        O.Expect('num Gamma', 'InvalidOptionString|''Gamma'' is not an option. The existing options are: First,Second|ERK Code: P|Yes');
        O.Expect('num ""', 'InvalidOptionString|'''' is not an option. The existing options are: First,Second|ERK Code: P|Yes');
        O.Expect('num " "', 'InvalidOptionString|'' '' is not an option. The existing options are: First,Second|ERK Code: P|Yes');
        O.Expect('name Gamma', 'InvalidOptionString|''Gamma'' is not an option. The existing options are: First,Second|ERK Code: P|Yes');
        O.Expect('name ""', 'InvalidOptionString|'''' is not an option. The existing options are: First,Second|ERK Code: P|Yes');
        O.Expect('name " "', 'InvalidOptionString|'' '' is not an option. The existing options are: First,Second|ERK Code: P|Yes');
        O.Verify();
    end;



    [Test]
    procedure RecordId_AssertError_OptionCaption()
    var
        O: Codeunit "Probe Observer";
    begin
        AsErr(O, 'num Gamma', '92057: Gamma');
        AsErr(O, 'num ""', '92057: ""');
        AsErr(O, 'num " "', '92057: " "');
        AsErr(O, 'name Gamma', 'ERK Option Caption: Gamma');
        AsErr(O, 'name ""', 'ERK Option Caption: ""');
        AsErr(O, 'name " "', 'ERK Option Caption: " "');
        O.Expect('num Gamma', 'InvalidOptionString|''Gamma'' is not an option. The existing options are: First,Second|ERK Code: P|Yes');
        O.Expect('num ""', 'InvalidOptionString|'''' is not an option. The existing options are: First,Second|ERK Code: P|Yes');
        O.Expect('num " "', 'InvalidOptionString|'' '' is not an option. The existing options are: First,Second|ERK Code: P|Yes');
        O.Expect('name Gamma', 'InvalidOptionString|''Gamma'' is not an option. The existing options are: First,Second|ERK Code: P|Yes');
        O.Expect('name ""', 'InvalidOptionString|'''' is not an option. The existing options are: First,Second|ERK Code: P|Yes');
        O.Expect('name " "', 'InvalidOptionString|'' '' is not an option. The existing options are: First,Second|ERK Code: P|Yes');
        O.Verify();
    end;



    [Test]
    procedure RecordId_AssertError_IntegerInteger()
    var
        O: Codeunit "Probe Observer";
    begin
        AsErr(O, 'num ,2', '92059: ,2');
        AsErr(O, 'num "",2', '92059: "",2');
        AsErr(O, 'num 1,2,3', '92059: 1,2,3');
        AsErr(O, 'name ,2', 'ERK Integer Integer: ,2');
        AsErr(O, 'name "",2', 'ERK Integer Integer: "",2');
        AsErr(O, 'name 1,2,3', 'ERK Integer Integer: 1,2,3');
        O.Expect('num ,2', 'Evaluate|The value "" can''t be evaluated into type Integer.|ERK Code: P|Yes');
        O.Expect('num "",2', 'Evaluate|The value "" can''t be evaluated into type Integer.|ERK Code: P|Yes');
        O.Expect('num 1,2,3', 'Evaluate|The value "92059: 1,2,3" can''t be evaluated into type RecordID.|ERK Code: P|Yes');
        O.Expect('name ,2', 'Evaluate|The value "" can''t be evaluated into type Integer.|ERK Code: P|Yes');
        O.Expect('name "",2', 'Evaluate|The value "" can''t be evaluated into type Integer.|ERK Code: P|Yes');
        O.Expect('name 1,2,3', 'Evaluate|The value "ERK Integer Integer: 1,2,3" can''t be evaluated into type RecordID.|ERK Code: P|Yes');
        O.Verify();
    end;



    [Test]
    procedure RecordId_AssertError_IntegerIntegerCode()
    var
        O: Codeunit "Probe Observer";
    begin
        AsErr(O, 'num ,,A', '92060: ,,A');
        AsErr(O, 'num 1,"",A', '92060: 1,"",A');
        AsErr(O, 'name ,,A', 'ERK Integer Integer Code: ,,A');
        AsErr(O, 'name 1,"",A', 'ERK Integer Integer Code: 1,"",A');
        O.Expect('num ,,A', 'Evaluate|The value "" can''t be evaluated into type Integer.|ERK Code: P|Yes');
        O.Expect('num 1,"",A', 'Evaluate|The value "" can''t be evaluated into type Integer.|ERK Code: P|Yes');
        O.Expect('name ,,A', 'Evaluate|The value "" can''t be evaluated into type Integer.|ERK Code: P|Yes');
        O.Expect('name 1,"",A', 'Evaluate|The value "" can''t be evaluated into type Integer.|ERK Code: P|Yes');
        O.Verify();
    end;


}
