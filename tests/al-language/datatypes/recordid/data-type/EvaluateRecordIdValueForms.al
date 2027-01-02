// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-evaluate-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); tables 92010-92050 and enum 92010 (EvaluateRecordIdEmptyKeyValues.al); own tables 92056-92070
// Probe: written against BC 27.5, 28.5 and 29.0 (standalone app observed locally on all three); every literal asserted below is what BC produced.
// Facts: Evaluate(RecordId, '<table>: <key>') with the usual literal forms, a rejected value, an empty, a quoted empty and a quoted blank value of
//   Integer, BigInteger, Decimal, Option, Enum, Boolean, Date, Time, DateTime and Guid key fields, in a one-field key, before a Code field and
//   after a Code field, by table number and by table name. Each row: the result used (Format(R), Format(R, 0, 9), TableNo, key values, last
//   error), the result used on an R that held another RecordId, the statement in a TryFunction, and Evaluate(R, Txt, 9). Also Option keys with
//   OptionCaptionML, OptionCaption and a blank member, Integer-Integer and Integer-Integer-Code keys. Codeunit "ERK Value Forms AssertError":
//   every rejected row once more under asserterror (code, text, Format(R) after). Runner PR 10155, review round 1 (H1, H6, H7).
//   The `Blanks` tests: blanks around a value, outside and inside quotes, and blanks alone, for each of the twelve kinds as the only key value,
//   before and after a Code value; the `More` and `Tabs` tests: ten blanks, blanks alone as the whole key text, rejected values with blanks
//   around them, and tabs. The tests named after a key layout: ten more layouts of two to four fields (Enum-Code-Integer, three
//   Integer fields, Guid-Integer and others), each with full, short, empty, rejected and blank values (Runner PR 12015, review round 1).
// Results: a rejected key text leaves R unchanged (a fresh R stays empty, an R that held 'ERK Code: P' keeps it) in every form; an empty value
//   of Integer, BigInteger, Decimal, Boolean, Guid, Option and Enum is rejected, of Date, Time and DateTime accepted as the empty value; format
//   number 9 rejects the forms that are not XML (Boolean No, Time 10:00, Decimal "1,000", ...).
//   Blanks around a value that is not quoted are dropped in every kind and place; blanks alone read as `""` in their place, also in the last
//   one, and as no key values when they are the whole key text of a one-field key. A tab counts like a blank. The same text reads by the same rules in every key layout.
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





    local procedure Initialize()
    var
        Cleanup: Codeunit ALTFixtureCleanup;
    begin
        Cleanup.Initialize();
    end;

    [Test]
    procedure RecordId_Blanks_Code_One()
    // CLAIM: what Evaluate gives for a Code value with blanks around it, outside and inside quotes, as the only key value, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num  A', '92010:  A');
        Row(O, 'num A ', '92010: A ');
        Row(O, 'num   A  ', '92010:   A  ');
        Row(O, 'num  "A"', '92010:  "A"');
        Row(O, 'num " A "', '92010: " A "');
        Row(O, 'name  A', 'ERK Code:  A');
        Row(O, 'name A ', 'ERK Code: A ');
        Row(O, 'name   A  ', 'ERK Code:   A  ');
        Row(O, 'name  "A"', 'ERK Code:  "A"');
        Row(O, 'name " A "', 'ERK Code: " A "');
        O.Expect('num  A', 'used=Yes|ERK Code: A|ERK Code: A|92010|[A]|: prior=Yes|ERK Code: A stmt=ok|ERK Code: A xml=Yes|ERK Code: A|ERK Code: A|[A]|:');
        O.Expect('num A ', 'used=Yes|ERK Code: A|ERK Code: A|92010|[A]|: prior=Yes|ERK Code: A stmt=ok|ERK Code: A xml=Yes|ERK Code: A|ERK Code: A|[A]|:');
        O.Expect('num   A  ', 'used=Yes|ERK Code: A|ERK Code: A|92010|[A]|: prior=Yes|ERK Code: A stmt=ok|ERK Code: A xml=Yes|ERK Code: A|ERK Code: A|[A]|:');
        O.Expect('num  "A"', 'used=Yes|ERK Code: A|ERK Code: A|92010|[A]|: prior=Yes|ERK Code: A stmt=ok|ERK Code: A xml=Yes|ERK Code: A|ERK Code: A|[A]|:');
        O.Expect('num " A "', 'used=Yes|ERK Code: A|ERK Code: A|92010|[A]|: prior=Yes|ERK Code: A stmt=ok|ERK Code: A xml=Yes|ERK Code: A|ERK Code: A|[A]|:');
        O.Expect('name  A', 'used=Yes|ERK Code: A|ERK Code: A|92010|[A]|: prior=Yes|ERK Code: A stmt=ok|ERK Code: A xml=Yes|ERK Code: A|ERK Code: A|[A]|:');
        O.Expect('name A ', 'used=Yes|ERK Code: A|ERK Code: A|92010|[A]|: prior=Yes|ERK Code: A stmt=ok|ERK Code: A xml=Yes|ERK Code: A|ERK Code: A|[A]|:');
        O.Expect('name   A  ', 'used=Yes|ERK Code: A|ERK Code: A|92010|[A]|: prior=Yes|ERK Code: A stmt=ok|ERK Code: A xml=Yes|ERK Code: A|ERK Code: A|[A]|:');
        O.Expect('name  "A"', 'used=Yes|ERK Code: A|ERK Code: A|92010|[A]|: prior=Yes|ERK Code: A stmt=ok|ERK Code: A xml=Yes|ERK Code: A|ERK Code: A|[A]|:');
        O.Expect('name " A "', 'used=Yes|ERK Code: A|ERK Code: A|92010|[A]|: prior=Yes|ERK Code: A stmt=ok|ERK Code: A xml=Yes|ERK Code: A|ERK Code: A|[A]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Blanks_Text_One()
    // CLAIM: what Evaluate gives for a Text value with blanks around it, outside and inside quotes, as the only key value, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num  ab', '92011:  ab');
        Row(O, 'num ab ', '92011: ab ');
        Row(O, 'num   ab  ', '92011:   ab  ');
        Row(O, 'num  "ab"', '92011:  "ab"');
        Row(O, 'num " ab "', '92011: " ab "');
        Row(O, 'name  ab', 'ERK Text:  ab');
        Row(O, 'name ab ', 'ERK Text: ab ');
        Row(O, 'name   ab  ', 'ERK Text:   ab  ');
        Row(O, 'name  "ab"', 'ERK Text:  "ab"');
        Row(O, 'name " ab "', 'ERK Text: " ab "');
        O.Expect('num  ab', 'used=Yes|ERK Text: ab|ERK Text: ab|92011|[ab]|: prior=Yes|ERK Text: ab stmt=ok|ERK Text: ab xml=Yes|ERK Text: ab|ERK Text: ab|[ab]|:');
        O.Expect('num ab ', 'used=Yes|ERK Text: ab|ERK Text: ab|92011|[ab]|: prior=Yes|ERK Text: ab stmt=ok|ERK Text: ab xml=Yes|ERK Text: ab|ERK Text: ab|[ab]|:');
        O.Expect('num   ab  ', 'used=Yes|ERK Text: ab|ERK Text: ab|92011|[ab]|: prior=Yes|ERK Text: ab stmt=ok|ERK Text: ab xml=Yes|ERK Text: ab|ERK Text: ab|[ab]|:');
        O.Expect('num  "ab"', 'used=Yes|ERK Text: ab|ERK Text: ab|92011|[ab]|: prior=Yes|ERK Text: ab stmt=ok|ERK Text: ab xml=Yes|ERK Text: ab|ERK Text: ab|[ab]|:');
        O.Expect('num " ab "', 'used=Yes|ERK Text: " ab "|ERK Text: " ab "|92011|[ ab ]|: prior=Yes|ERK Text: " ab " stmt=ok|ERK Text: " ab " xml=Yes|ERK Text: " ab "|ERK Text: " ab "|[ ab ]|:');
        O.Expect('name  ab', 'used=Yes|ERK Text: ab|ERK Text: ab|92011|[ab]|: prior=Yes|ERK Text: ab stmt=ok|ERK Text: ab xml=Yes|ERK Text: ab|ERK Text: ab|[ab]|:');
        O.Expect('name ab ', 'used=Yes|ERK Text: ab|ERK Text: ab|92011|[ab]|: prior=Yes|ERK Text: ab stmt=ok|ERK Text: ab xml=Yes|ERK Text: ab|ERK Text: ab|[ab]|:');
        O.Expect('name   ab  ', 'used=Yes|ERK Text: ab|ERK Text: ab|92011|[ab]|: prior=Yes|ERK Text: ab stmt=ok|ERK Text: ab xml=Yes|ERK Text: ab|ERK Text: ab|[ab]|:');
        O.Expect('name  "ab"', 'used=Yes|ERK Text: ab|ERK Text: ab|92011|[ab]|: prior=Yes|ERK Text: ab stmt=ok|ERK Text: ab xml=Yes|ERK Text: ab|ERK Text: ab|[ab]|:');
        O.Expect('name " ab "', 'used=Yes|ERK Text: " ab "|ERK Text: " ab "|92011|[ ab ]|: prior=Yes|ERK Text: " ab " stmt=ok|ERK Text: " ab " xml=Yes|ERK Text: " ab "|ERK Text: " ab "|[ ab ]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Blanks_Integer_One()
    // CLAIM: what Evaluate gives for a Integer value with blanks around it, outside and inside quotes, as the only key value, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num  5', '92012:  5');
        Row(O, 'num 5 ', '92012: 5 ');
        Row(O, 'num   5  ', '92012:   5  ');
        Row(O, 'num  "5"', '92012:  "5"');
        Row(O, 'num " 5 "', '92012: " 5 "');
        Row(O, 'name  5', 'ERK Integer:  5');
        Row(O, 'name 5 ', 'ERK Integer: 5 ');
        Row(O, 'name   5  ', 'ERK Integer:   5  ');
        Row(O, 'name  "5"', 'ERK Integer:  "5"');
        Row(O, 'name " 5 "', 'ERK Integer: " 5 "');
        O.Expect('num  5', 'used=Yes|ERK Integer: 5|ERK Integer: 5|92012|[5]|: prior=Yes|ERK Integer: 5 stmt=ok|ERK Integer: 5 xml=Yes|ERK Integer: 5|ERK Integer: 5|[5]|:');
        O.Expect('num 5 ', 'used=Yes|ERK Integer: 5|ERK Integer: 5|92012|[5]|: prior=Yes|ERK Integer: 5 stmt=ok|ERK Integer: 5 xml=Yes|ERK Integer: 5|ERK Integer: 5|[5]|:');
        O.Expect('num   5  ', 'used=Yes|ERK Integer: 5|ERK Integer: 5|92012|[5]|: prior=Yes|ERK Integer: 5 stmt=ok|ERK Integer: 5 xml=Yes|ERK Integer: 5|ERK Integer: 5|[5]|:');
        O.Expect('num  "5"', 'used=Yes|ERK Integer: 5|ERK Integer: 5|92012|[5]|: prior=Yes|ERK Integer: 5 stmt=ok|ERK Integer: 5 xml=Yes|ERK Integer: 5|ERK Integer: 5|[5]|:');
        O.Expect('num " 5 "', 'used=Yes|ERK Integer: 5|ERK Integer: 5|92012|[5]|: prior=Yes|ERK Integer: 5 stmt=ok|ERK Integer: 5 xml=Yes|ERK Integer: 5|ERK Integer: 5|[5]|:');
        O.Expect('name  5', 'used=Yes|ERK Integer: 5|ERK Integer: 5|92012|[5]|: prior=Yes|ERK Integer: 5 stmt=ok|ERK Integer: 5 xml=Yes|ERK Integer: 5|ERK Integer: 5|[5]|:');
        O.Expect('name 5 ', 'used=Yes|ERK Integer: 5|ERK Integer: 5|92012|[5]|: prior=Yes|ERK Integer: 5 stmt=ok|ERK Integer: 5 xml=Yes|ERK Integer: 5|ERK Integer: 5|[5]|:');
        O.Expect('name   5  ', 'used=Yes|ERK Integer: 5|ERK Integer: 5|92012|[5]|: prior=Yes|ERK Integer: 5 stmt=ok|ERK Integer: 5 xml=Yes|ERK Integer: 5|ERK Integer: 5|[5]|:');
        O.Expect('name  "5"', 'used=Yes|ERK Integer: 5|ERK Integer: 5|92012|[5]|: prior=Yes|ERK Integer: 5 stmt=ok|ERK Integer: 5 xml=Yes|ERK Integer: 5|ERK Integer: 5|[5]|:');
        O.Expect('name " 5 "', 'used=Yes|ERK Integer: 5|ERK Integer: 5|92012|[5]|: prior=Yes|ERK Integer: 5 stmt=ok|ERK Integer: 5 xml=Yes|ERK Integer: 5|ERK Integer: 5|[5]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Blanks_BigInteger_One()
    // CLAIM: what Evaluate gives for a BigInteger value with blanks around it, outside and inside quotes, as the only key value, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num  5', '92013:  5');
        Row(O, 'num 5 ', '92013: 5 ');
        Row(O, 'num   5  ', '92013:   5  ');
        Row(O, 'num  "5"', '92013:  "5"');
        Row(O, 'num " 5 "', '92013: " 5 "');
        Row(O, 'name  5', 'ERK BigInteger:  5');
        Row(O, 'name 5 ', 'ERK BigInteger: 5 ');
        Row(O, 'name   5  ', 'ERK BigInteger:   5  ');
        Row(O, 'name  "5"', 'ERK BigInteger:  "5"');
        Row(O, 'name " 5 "', 'ERK BigInteger: " 5 "');
        O.Expect('num  5', 'used=Yes|ERK BigInteger: 5|ERK BigInteger: 5|92013|[5]|: prior=Yes|ERK BigInteger: 5 stmt=ok|ERK BigInteger: 5 xml=Yes|ERK BigInteger: 5|ERK BigInteger: 5|[5]|:');
        O.Expect('num 5 ', 'used=Yes|ERK BigInteger: 5|ERK BigInteger: 5|92013|[5]|: prior=Yes|ERK BigInteger: 5 stmt=ok|ERK BigInteger: 5 xml=Yes|ERK BigInteger: 5|ERK BigInteger: 5|[5]|:');
        O.Expect('num   5  ', 'used=Yes|ERK BigInteger: 5|ERK BigInteger: 5|92013|[5]|: prior=Yes|ERK BigInteger: 5 stmt=ok|ERK BigInteger: 5 xml=Yes|ERK BigInteger: 5|ERK BigInteger: 5|[5]|:');
        O.Expect('num  "5"', 'used=Yes|ERK BigInteger: 5|ERK BigInteger: 5|92013|[5]|: prior=Yes|ERK BigInteger: 5 stmt=ok|ERK BigInteger: 5 xml=Yes|ERK BigInteger: 5|ERK BigInteger: 5|[5]|:');
        O.Expect('num " 5 "', 'used=Yes|ERK BigInteger: 5|ERK BigInteger: 5|92013|[5]|: prior=Yes|ERK BigInteger: 5 stmt=ok|ERK BigInteger: 5 xml=Yes|ERK BigInteger: 5|ERK BigInteger: 5|[5]|:');
        O.Expect('name  5', 'used=Yes|ERK BigInteger: 5|ERK BigInteger: 5|92013|[5]|: prior=Yes|ERK BigInteger: 5 stmt=ok|ERK BigInteger: 5 xml=Yes|ERK BigInteger: 5|ERK BigInteger: 5|[5]|:');
        O.Expect('name 5 ', 'used=Yes|ERK BigInteger: 5|ERK BigInteger: 5|92013|[5]|: prior=Yes|ERK BigInteger: 5 stmt=ok|ERK BigInteger: 5 xml=Yes|ERK BigInteger: 5|ERK BigInteger: 5|[5]|:');
        O.Expect('name   5  ', 'used=Yes|ERK BigInteger: 5|ERK BigInteger: 5|92013|[5]|: prior=Yes|ERK BigInteger: 5 stmt=ok|ERK BigInteger: 5 xml=Yes|ERK BigInteger: 5|ERK BigInteger: 5|[5]|:');
        O.Expect('name  "5"', 'used=Yes|ERK BigInteger: 5|ERK BigInteger: 5|92013|[5]|: prior=Yes|ERK BigInteger: 5 stmt=ok|ERK BigInteger: 5 xml=Yes|ERK BigInteger: 5|ERK BigInteger: 5|[5]|:');
        O.Expect('name " 5 "', 'used=Yes|ERK BigInteger: 5|ERK BigInteger: 5|92013|[5]|: prior=Yes|ERK BigInteger: 5 stmt=ok|ERK BigInteger: 5 xml=Yes|ERK BigInteger: 5|ERK BigInteger: 5|[5]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Blanks_Decimal_One()
    // CLAIM: what Evaluate gives for a Decimal value with blanks around it, outside and inside quotes, as the only key value, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num  1.5', '92014:  1.5');
        Row(O, 'num 1.5 ', '92014: 1.5 ');
        Row(O, 'num   1.5  ', '92014:   1.5  ');
        Row(O, 'num  "1.5"', '92014:  "1.5"');
        Row(O, 'num " 1.5 "', '92014: " 1.5 "');
        Row(O, 'name  1.5', 'ERK Decimal:  1.5');
        Row(O, 'name 1.5 ', 'ERK Decimal: 1.5 ');
        Row(O, 'name   1.5  ', 'ERK Decimal:   1.5  ');
        Row(O, 'name  "1.5"', 'ERK Decimal:  "1.5"');
        Row(O, 'name " 1.5 "', 'ERK Decimal: " 1.5 "');
        O.Expect('num  1.5', 'used=Yes|ERK Decimal: 1.5|ERK Decimal: 1.5|92014|[1.5]|: prior=Yes|ERK Decimal: 1.5 stmt=ok|ERK Decimal: 1.5 xml=Yes|ERK Decimal: 1.5|ERK Decimal: 1.5|[1.5]|:');
        O.Expect('num 1.5 ', 'used=Yes|ERK Decimal: 1.5|ERK Decimal: 1.5|92014|[1.5]|: prior=Yes|ERK Decimal: 1.5 stmt=ok|ERK Decimal: 1.5 xml=Yes|ERK Decimal: 1.5|ERK Decimal: 1.5|[1.5]|:');
        O.Expect('num   1.5  ', 'used=Yes|ERK Decimal: 1.5|ERK Decimal: 1.5|92014|[1.5]|: prior=Yes|ERK Decimal: 1.5 stmt=ok|ERK Decimal: 1.5 xml=Yes|ERK Decimal: 1.5|ERK Decimal: 1.5|[1.5]|:');
        O.Expect('num  "1.5"', 'used=Yes|ERK Decimal: 1.5|ERK Decimal: 1.5|92014|[1.5]|: prior=Yes|ERK Decimal: 1.5 stmt=ok|ERK Decimal: 1.5 xml=Yes|ERK Decimal: 1.5|ERK Decimal: 1.5|[1.5]|:');
        O.Expect('num " 1.5 "', 'used=Yes|ERK Decimal: 1.5|ERK Decimal: 1.5|92014|[1.5]|: prior=Yes|ERK Decimal: 1.5 stmt=ok|ERK Decimal: 1.5 xml=Yes|ERK Decimal: 1.5|ERK Decimal: 1.5|[1.5]|:');
        O.Expect('name  1.5', 'used=Yes|ERK Decimal: 1.5|ERK Decimal: 1.5|92014|[1.5]|: prior=Yes|ERK Decimal: 1.5 stmt=ok|ERK Decimal: 1.5 xml=Yes|ERK Decimal: 1.5|ERK Decimal: 1.5|[1.5]|:');
        O.Expect('name 1.5 ', 'used=Yes|ERK Decimal: 1.5|ERK Decimal: 1.5|92014|[1.5]|: prior=Yes|ERK Decimal: 1.5 stmt=ok|ERK Decimal: 1.5 xml=Yes|ERK Decimal: 1.5|ERK Decimal: 1.5|[1.5]|:');
        O.Expect('name   1.5  ', 'used=Yes|ERK Decimal: 1.5|ERK Decimal: 1.5|92014|[1.5]|: prior=Yes|ERK Decimal: 1.5 stmt=ok|ERK Decimal: 1.5 xml=Yes|ERK Decimal: 1.5|ERK Decimal: 1.5|[1.5]|:');
        O.Expect('name  "1.5"', 'used=Yes|ERK Decimal: 1.5|ERK Decimal: 1.5|92014|[1.5]|: prior=Yes|ERK Decimal: 1.5 stmt=ok|ERK Decimal: 1.5 xml=Yes|ERK Decimal: 1.5|ERK Decimal: 1.5|[1.5]|:');
        O.Expect('name " 1.5 "', 'used=Yes|ERK Decimal: 1.5|ERK Decimal: 1.5|92014|[1.5]|: prior=Yes|ERK Decimal: 1.5 stmt=ok|ERK Decimal: 1.5 xml=Yes|ERK Decimal: 1.5|ERK Decimal: 1.5|[1.5]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Blanks_Option_One()
    // CLAIM: what Evaluate gives for a Option value with blanks around it, outside and inside quotes, as the only key value, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num  Beta', '92015:  Beta');
        Row(O, 'num Beta ', '92015: Beta ');
        Row(O, 'num   Beta  ', '92015:   Beta  ');
        Row(O, 'num  "Beta"', '92015:  "Beta"');
        Row(O, 'num " Beta "', '92015: " Beta "');
        Row(O, 'num  1 ', '92015:  1 ');
        Row(O, 'name  Beta', 'ERK Option:  Beta');
        Row(O, 'name Beta ', 'ERK Option: Beta ');
        Row(O, 'name   Beta  ', 'ERK Option:   Beta  ');
        Row(O, 'name  "Beta"', 'ERK Option:  "Beta"');
        Row(O, 'name " Beta "', 'ERK Option: " Beta "');
        Row(O, 'name  1 ', 'ERK Option:  1 ');
        O.Expect('num  Beta', 'used=Yes|ERK Option: Beta|ERK Option: 1|92015|[1]|: prior=Yes|ERK Option: Beta stmt=ok|ERK Option: Beta xml=Yes|ERK Option: Beta|ERK Option: 1|[1]|:');
        O.Expect('num Beta ', 'used=Yes|ERK Option: Beta|ERK Option: 1|92015|[1]|: prior=Yes|ERK Option: Beta stmt=ok|ERK Option: Beta xml=Yes|ERK Option: Beta|ERK Option: 1|[1]|:');
        O.Expect('num   Beta  ', 'used=Yes|ERK Option: Beta|ERK Option: 1|92015|[1]|: prior=Yes|ERK Option: Beta stmt=ok|ERK Option: Beta xml=Yes|ERK Option: Beta|ERK Option: 1|[1]|:');
        O.Expect('num  "Beta"', 'used=Yes|ERK Option: Beta|ERK Option: 1|92015|[1]|: prior=Yes|ERK Option: Beta stmt=ok|ERK Option: Beta xml=Yes|ERK Option: Beta|ERK Option: 1|[1]|:');
        O.Expect('num " Beta "', 'used=Yes|ERK Option: Beta|ERK Option: 1|92015|[1]|: prior=Yes|ERK Option: Beta stmt=ok|ERK Option: Beta xml=Yes|ERK Option: Beta|ERK Option: 1|[1]|:');
        O.Expect('num  1 ', 'used=Yes|ERK Option: Beta|ERK Option: 1|92015|[1]|: prior=Yes|ERK Option: Beta stmt=ok|ERK Option: Beta xml=Yes|ERK Option: Beta|ERK Option: 1|[1]|:');
        O.Expect('name  Beta', 'used=Yes|ERK Option: Beta|ERK Option: 1|92015|[1]|: prior=Yes|ERK Option: Beta stmt=ok|ERK Option: Beta xml=Yes|ERK Option: Beta|ERK Option: 1|[1]|:');
        O.Expect('name Beta ', 'used=Yes|ERK Option: Beta|ERK Option: 1|92015|[1]|: prior=Yes|ERK Option: Beta stmt=ok|ERK Option: Beta xml=Yes|ERK Option: Beta|ERK Option: 1|[1]|:');
        O.Expect('name   Beta  ', 'used=Yes|ERK Option: Beta|ERK Option: 1|92015|[1]|: prior=Yes|ERK Option: Beta stmt=ok|ERK Option: Beta xml=Yes|ERK Option: Beta|ERK Option: 1|[1]|:');
        O.Expect('name  "Beta"', 'used=Yes|ERK Option: Beta|ERK Option: 1|92015|[1]|: prior=Yes|ERK Option: Beta stmt=ok|ERK Option: Beta xml=Yes|ERK Option: Beta|ERK Option: 1|[1]|:');
        O.Expect('name " Beta "', 'used=Yes|ERK Option: Beta|ERK Option: 1|92015|[1]|: prior=Yes|ERK Option: Beta stmt=ok|ERK Option: Beta xml=Yes|ERK Option: Beta|ERK Option: 1|[1]|:');
        O.Expect('name  1 ', 'used=Yes|ERK Option: Beta|ERK Option: 1|92015|[1]|: prior=Yes|ERK Option: Beta stmt=ok|ERK Option: Beta xml=Yes|ERK Option: Beta|ERK Option: 1|[1]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Blanks_Enum_One()
    // CLAIM: what Evaluate gives for a Enum value with blanks around it, outside and inside quotes, as the only key value, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num  Beta', '92016:  Beta');
        Row(O, 'num Beta ', '92016: Beta ');
        Row(O, 'num   Beta  ', '92016:   Beta  ');
        Row(O, 'num  "Beta"', '92016:  "Beta"');
        Row(O, 'num " Beta "', '92016: " Beta "');
        Row(O, 'num  1 ', '92016:  1 ');
        Row(O, 'name  Beta', 'ERK Enum:  Beta');
        Row(O, 'name Beta ', 'ERK Enum: Beta ');
        Row(O, 'name   Beta  ', 'ERK Enum:   Beta  ');
        Row(O, 'name  "Beta"', 'ERK Enum:  "Beta"');
        Row(O, 'name " Beta "', 'ERK Enum: " Beta "');
        Row(O, 'name  1 ', 'ERK Enum:  1 ');
        O.Expect('num  Beta', 'used=Yes|ERK Enum: Beta|ERK Enum: 1|92016|[1]|: prior=Yes|ERK Enum: Beta stmt=ok|ERK Enum: Beta xml=Yes|ERK Enum: Beta|ERK Enum: 1|[1]|:');
        O.Expect('num Beta ', 'used=Yes|ERK Enum: Beta|ERK Enum: 1|92016|[1]|: prior=Yes|ERK Enum: Beta stmt=ok|ERK Enum: Beta xml=Yes|ERK Enum: Beta|ERK Enum: 1|[1]|:');
        O.Expect('num   Beta  ', 'used=Yes|ERK Enum: Beta|ERK Enum: 1|92016|[1]|: prior=Yes|ERK Enum: Beta stmt=ok|ERK Enum: Beta xml=Yes|ERK Enum: Beta|ERK Enum: 1|[1]|:');
        O.Expect('num  "Beta"', 'used=Yes|ERK Enum: Beta|ERK Enum: 1|92016|[1]|: prior=Yes|ERK Enum: Beta stmt=ok|ERK Enum: Beta xml=Yes|ERK Enum: Beta|ERK Enum: 1|[1]|:');
        O.Expect('num " Beta "', 'used=Yes|ERK Enum: Beta|ERK Enum: 1|92016|[1]|: prior=Yes|ERK Enum: Beta stmt=ok|ERK Enum: Beta xml=Yes|ERK Enum: Beta|ERK Enum: 1|[1]|:');
        O.Expect('num  1 ', 'used=Yes|ERK Enum: Beta|ERK Enum: 1|92016|[1]|: prior=Yes|ERK Enum: Beta stmt=ok|ERK Enum: Beta xml=Yes|ERK Enum: Beta|ERK Enum: 1|[1]|:');
        O.Expect('name  Beta', 'used=Yes|ERK Enum: Beta|ERK Enum: 1|92016|[1]|: prior=Yes|ERK Enum: Beta stmt=ok|ERK Enum: Beta xml=Yes|ERK Enum: Beta|ERK Enum: 1|[1]|:');
        O.Expect('name Beta ', 'used=Yes|ERK Enum: Beta|ERK Enum: 1|92016|[1]|: prior=Yes|ERK Enum: Beta stmt=ok|ERK Enum: Beta xml=Yes|ERK Enum: Beta|ERK Enum: 1|[1]|:');
        O.Expect('name   Beta  ', 'used=Yes|ERK Enum: Beta|ERK Enum: 1|92016|[1]|: prior=Yes|ERK Enum: Beta stmt=ok|ERK Enum: Beta xml=Yes|ERK Enum: Beta|ERK Enum: 1|[1]|:');
        O.Expect('name  "Beta"', 'used=Yes|ERK Enum: Beta|ERK Enum: 1|92016|[1]|: prior=Yes|ERK Enum: Beta stmt=ok|ERK Enum: Beta xml=Yes|ERK Enum: Beta|ERK Enum: 1|[1]|:');
        O.Expect('name " Beta "', 'used=Yes|ERK Enum: Beta|ERK Enum: 1|92016|[1]|: prior=Yes|ERK Enum: Beta stmt=ok|ERK Enum: Beta xml=Yes|ERK Enum: Beta|ERK Enum: 1|[1]|:');
        O.Expect('name  1 ', 'used=Yes|ERK Enum: Beta|ERK Enum: 1|92016|[1]|: prior=Yes|ERK Enum: Beta stmt=ok|ERK Enum: Beta xml=Yes|ERK Enum: Beta|ERK Enum: 1|[1]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Blanks_Boolean_One()
    // CLAIM: what Evaluate gives for a Boolean value with blanks around it, outside and inside quotes, as the only key value, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num  true', '92017:  true');
        Row(O, 'num true ', '92017: true ');
        Row(O, 'num   true  ', '92017:   true  ');
        Row(O, 'num  "true"', '92017:  "true"');
        Row(O, 'num " true "', '92017: " true "');
        Row(O, 'name  true', 'ERK Boolean:  true');
        Row(O, 'name true ', 'ERK Boolean: true ');
        Row(O, 'name   true  ', 'ERK Boolean:   true  ');
        Row(O, 'name  "true"', 'ERK Boolean:  "true"');
        Row(O, 'name " true "', 'ERK Boolean: " true "');
        O.Expect('num  true', 'used=Yes|ERK Boolean: Yes|ERK Boolean: true|92017|[true]|: prior=Yes|ERK Boolean: Yes stmt=ok|ERK Boolean: Yes xml=Yes|ERK Boolean: Yes|ERK Boolean: true|[true]|:');
        O.Expect('num true ', 'used=Yes|ERK Boolean: Yes|ERK Boolean: true|92017|[true]|: prior=Yes|ERK Boolean: Yes stmt=ok|ERK Boolean: Yes xml=Yes|ERK Boolean: Yes|ERK Boolean: true|[true]|:');
        O.Expect('num   true  ', 'used=Yes|ERK Boolean: Yes|ERK Boolean: true|92017|[true]|: prior=Yes|ERK Boolean: Yes stmt=ok|ERK Boolean: Yes xml=Yes|ERK Boolean: Yes|ERK Boolean: true|[true]|:');
        O.Expect('num  "true"', 'used=Yes|ERK Boolean: Yes|ERK Boolean: true|92017|[true]|: prior=Yes|ERK Boolean: Yes stmt=ok|ERK Boolean: Yes xml=Yes|ERK Boolean: Yes|ERK Boolean: true|[true]|:');
        O.Expect('num " true "', 'used=Yes|ERK Boolean: Yes|ERK Boolean: true|92017|[true]|: prior=Yes|ERK Boolean: Yes stmt=ok|ERK Boolean: Yes xml=Yes|ERK Boolean: Yes|ERK Boolean: true|[true]|:');
        O.Expect('name  true', 'used=Yes|ERK Boolean: Yes|ERK Boolean: true|92017|[true]|: prior=Yes|ERK Boolean: Yes stmt=ok|ERK Boolean: Yes xml=Yes|ERK Boolean: Yes|ERK Boolean: true|[true]|:');
        O.Expect('name true ', 'used=Yes|ERK Boolean: Yes|ERK Boolean: true|92017|[true]|: prior=Yes|ERK Boolean: Yes stmt=ok|ERK Boolean: Yes xml=Yes|ERK Boolean: Yes|ERK Boolean: true|[true]|:');
        O.Expect('name   true  ', 'used=Yes|ERK Boolean: Yes|ERK Boolean: true|92017|[true]|: prior=Yes|ERK Boolean: Yes stmt=ok|ERK Boolean: Yes xml=Yes|ERK Boolean: Yes|ERK Boolean: true|[true]|:');
        O.Expect('name  "true"', 'used=Yes|ERK Boolean: Yes|ERK Boolean: true|92017|[true]|: prior=Yes|ERK Boolean: Yes stmt=ok|ERK Boolean: Yes xml=Yes|ERK Boolean: Yes|ERK Boolean: true|[true]|:');
        O.Expect('name " true "', 'used=Yes|ERK Boolean: Yes|ERK Boolean: true|92017|[true]|: prior=Yes|ERK Boolean: Yes stmt=ok|ERK Boolean: Yes xml=Yes|ERK Boolean: Yes|ERK Boolean: true|[true]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Blanks_Date_One()
    // CLAIM: what Evaluate gives for a Date value with blanks around it, outside and inside quotes, as the only key value, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num  2024-01-02', '92018:  2024-01-02');
        Row(O, 'num 2024-01-02 ', '92018: 2024-01-02 ');
        Row(O, 'num   2024-01-02  ', '92018:   2024-01-02  ');
        Row(O, 'num  "2024-01-02"', '92018:  "2024-01-02"');
        Row(O, 'num " 2024-01-02 "', '92018: " 2024-01-02 "');
        Row(O, 'name  2024-01-02', 'ERK Date:  2024-01-02');
        Row(O, 'name 2024-01-02 ', 'ERK Date: 2024-01-02 ');
        Row(O, 'name   2024-01-02  ', 'ERK Date:   2024-01-02  ');
        Row(O, 'name  "2024-01-02"', 'ERK Date:  "2024-01-02"');
        Row(O, 'name " 2024-01-02 "', 'ERK Date: " 2024-01-02 "');
        O.Expect('num  2024-01-02', 'used=Yes|ERK Date: 01/02/24|ERK Date: 2024-01-02|92018|[2024-01-02]|: prior=Yes|ERK Date: 01/02/24 stmt=ok|ERK Date: 01/02/24 xml=Yes|ERK Date: 01/02/24|ERK Date: 2024-01-02|[2024-01-02]|:');
        O.Expect('num 2024-01-02 ', 'used=Yes|ERK Date: 01/02/24|ERK Date: 2024-01-02|92018|[2024-01-02]|: prior=Yes|ERK Date: 01/02/24 stmt=ok|ERK Date: 01/02/24 xml=Yes|ERK Date: 01/02/24|ERK Date: 2024-01-02|[2024-01-02]|:');
        O.Expect('num   2024-01-02  ', 'used=Yes|ERK Date: 01/02/24|ERK Date: 2024-01-02|92018|[2024-01-02]|: prior=Yes|ERK Date: 01/02/24 stmt=ok|ERK Date: 01/02/24 xml=Yes|ERK Date: 01/02/24|ERK Date: 2024-01-02|[2024-01-02]|:');
        O.Expect('num  "2024-01-02"', 'used=Yes|ERK Date: 01/02/24|ERK Date: 2024-01-02|92018|[2024-01-02]|: prior=Yes|ERK Date: 01/02/24 stmt=ok|ERK Date: 01/02/24 xml=Yes|ERK Date: 01/02/24|ERK Date: 2024-01-02|[2024-01-02]|:');
        O.Expect('num " 2024-01-02 "', 'used=Yes|ERK Date: 01/02/24|ERK Date: 2024-01-02|92018|[2024-01-02]|: prior=Yes|ERK Date: 01/02/24 stmt=ok|ERK Date: 01/02/24 xml=Yes|ERK Date: 01/02/24|ERK Date: 2024-01-02|[2024-01-02]|:');
        O.Expect('name  2024-01-02', 'used=Yes|ERK Date: 01/02/24|ERK Date: 2024-01-02|92018|[2024-01-02]|: prior=Yes|ERK Date: 01/02/24 stmt=ok|ERK Date: 01/02/24 xml=Yes|ERK Date: 01/02/24|ERK Date: 2024-01-02|[2024-01-02]|:');
        O.Expect('name 2024-01-02 ', 'used=Yes|ERK Date: 01/02/24|ERK Date: 2024-01-02|92018|[2024-01-02]|: prior=Yes|ERK Date: 01/02/24 stmt=ok|ERK Date: 01/02/24 xml=Yes|ERK Date: 01/02/24|ERK Date: 2024-01-02|[2024-01-02]|:');
        O.Expect('name   2024-01-02  ', 'used=Yes|ERK Date: 01/02/24|ERK Date: 2024-01-02|92018|[2024-01-02]|: prior=Yes|ERK Date: 01/02/24 stmt=ok|ERK Date: 01/02/24 xml=Yes|ERK Date: 01/02/24|ERK Date: 2024-01-02|[2024-01-02]|:');
        O.Expect('name  "2024-01-02"', 'used=Yes|ERK Date: 01/02/24|ERK Date: 2024-01-02|92018|[2024-01-02]|: prior=Yes|ERK Date: 01/02/24 stmt=ok|ERK Date: 01/02/24 xml=Yes|ERK Date: 01/02/24|ERK Date: 2024-01-02|[2024-01-02]|:');
        O.Expect('name " 2024-01-02 "', 'used=Yes|ERK Date: 01/02/24|ERK Date: 2024-01-02|92018|[2024-01-02]|: prior=Yes|ERK Date: 01/02/24 stmt=ok|ERK Date: 01/02/24 xml=Yes|ERK Date: 01/02/24|ERK Date: 2024-01-02|[2024-01-02]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Blanks_Time_One()
    // CLAIM: what Evaluate gives for a Time value with blanks around it, outside and inside quotes, as the only key value, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num  10:00:00', '92019:  10:00:00');
        Row(O, 'num 10:00:00 ', '92019: 10:00:00 ');
        Row(O, 'num   10:00:00  ', '92019:   10:00:00  ');
        Row(O, 'num  "10:00:00"', '92019:  "10:00:00"');
        Row(O, 'num " 10:00:00 "', '92019: " 10:00:00 "');
        Row(O, 'name  10:00:00', 'ERK Time:  10:00:00');
        Row(O, 'name 10:00:00 ', 'ERK Time: 10:00:00 ');
        Row(O, 'name   10:00:00  ', 'ERK Time:   10:00:00  ');
        Row(O, 'name  "10:00:00"', 'ERK Time:  "10:00:00"');
        Row(O, 'name " 10:00:00 "', 'ERK Time: " 10:00:00 "');
        O.Expect('num  10:00:00', 'used=Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|92019|[10:00:00]|: prior=Yes|ERK Time: 10:00:00 AM stmt=ok|ERK Time: 10:00:00 AM xml=Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|[10:00:00]|:');
        O.Expect('num 10:00:00 ', 'used=Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|92019|[10:00:00]|: prior=Yes|ERK Time: 10:00:00 AM stmt=ok|ERK Time: 10:00:00 AM xml=Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|[10:00:00]|:');
        O.Expect('num   10:00:00  ', 'used=Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|92019|[10:00:00]|: prior=Yes|ERK Time: 10:00:00 AM stmt=ok|ERK Time: 10:00:00 AM xml=Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|[10:00:00]|:');
        O.Expect('num  "10:00:00"', 'used=Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|92019|[10:00:00]|: prior=Yes|ERK Time: 10:00:00 AM stmt=ok|ERK Time: 10:00:00 AM xml=Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|[10:00:00]|:');
        O.Expect('num " 10:00:00 "', 'used=Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|92019|[10:00:00]|: prior=Yes|ERK Time: 10:00:00 AM stmt=ok|ERK Time: 10:00:00 AM xml=Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|[10:00:00]|:');
        O.Expect('name  10:00:00', 'used=Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|92019|[10:00:00]|: prior=Yes|ERK Time: 10:00:00 AM stmt=ok|ERK Time: 10:00:00 AM xml=Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|[10:00:00]|:');
        O.Expect('name 10:00:00 ', 'used=Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|92019|[10:00:00]|: prior=Yes|ERK Time: 10:00:00 AM stmt=ok|ERK Time: 10:00:00 AM xml=Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|[10:00:00]|:');
        O.Expect('name   10:00:00  ', 'used=Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|92019|[10:00:00]|: prior=Yes|ERK Time: 10:00:00 AM stmt=ok|ERK Time: 10:00:00 AM xml=Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|[10:00:00]|:');
        O.Expect('name  "10:00:00"', 'used=Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|92019|[10:00:00]|: prior=Yes|ERK Time: 10:00:00 AM stmt=ok|ERK Time: 10:00:00 AM xml=Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|[10:00:00]|:');
        O.Expect('name " 10:00:00 "', 'used=Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|92019|[10:00:00]|: prior=Yes|ERK Time: 10:00:00 AM stmt=ok|ERK Time: 10:00:00 AM xml=Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|[10:00:00]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Blanks_DateTime_One()
    // CLAIM: what Evaluate gives for a DateTime value with blanks around it, outside and inside quotes, as the only key value, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num  2024-01-02T10:00:00Z', '92020:  2024-01-02T10:00:00Z');
        Row(O, 'num 2024-01-02T10:00:00Z ', '92020: 2024-01-02T10:00:00Z ');
        Row(O, 'num   2024-01-02T10:00:00Z  ', '92020:   2024-01-02T10:00:00Z  ');
        Row(O, 'num  "2024-01-02T10:00:00Z"', '92020:  "2024-01-02T10:00:00Z"');
        Row(O, 'num " 2024-01-02T10:00:00Z "', '92020: " 2024-01-02T10:00:00Z "');
        Row(O, 'name  2024-01-02T10:00:00Z', 'ERK DateTime:  2024-01-02T10:00:00Z');
        Row(O, 'name 2024-01-02T10:00:00Z ', 'ERK DateTime: 2024-01-02T10:00:00Z ');
        Row(O, 'name   2024-01-02T10:00:00Z  ', 'ERK DateTime:   2024-01-02T10:00:00Z  ');
        Row(O, 'name  "2024-01-02T10:00:00Z"', 'ERK DateTime:  "2024-01-02T10:00:00Z"');
        Row(O, 'name " 2024-01-02T10:00:00Z "', 'ERK DateTime: " 2024-01-02T10:00:00Z "');
        O.Expect('num  2024-01-02T10:00:00Z', 'used=Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|92020|[2024-01-02T10:00:00Z]|: prior=Yes|ERK DateTime: 01/02/24 10:00 AM stmt=ok|ERK DateTime: 01/02/24 10:00 AM xml=Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|[2024-01-02T10:00:00Z]|:');
        O.Expect('num 2024-01-02T10:00:00Z ', 'used=Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|92020|[2024-01-02T10:00:00Z]|: prior=Yes|ERK DateTime: 01/02/24 10:00 AM stmt=ok|ERK DateTime: 01/02/24 10:00 AM xml=Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|[2024-01-02T10:00:00Z]|:');
        O.Expect('num   2024-01-02T10:00:00Z  ', 'used=Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|92020|[2024-01-02T10:00:00Z]|: prior=Yes|ERK DateTime: 01/02/24 10:00 AM stmt=ok|ERK DateTime: 01/02/24 10:00 AM xml=Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|[2024-01-02T10:00:00Z]|:');
        O.Expect('num  "2024-01-02T10:00:00Z"', 'used=Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|92020|[2024-01-02T10:00:00Z]|: prior=Yes|ERK DateTime: 01/02/24 10:00 AM stmt=ok|ERK DateTime: 01/02/24 10:00 AM xml=Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|[2024-01-02T10:00:00Z]|:');
        O.Expect('num " 2024-01-02T10:00:00Z "', 'used=Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|92020|[2024-01-02T10:00:00Z]|: prior=Yes|ERK DateTime: 01/02/24 10:00 AM stmt=ok|ERK DateTime: 01/02/24 10:00 AM xml=Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|[2024-01-02T10:00:00Z]|:');
        O.Expect('name  2024-01-02T10:00:00Z', 'used=Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|92020|[2024-01-02T10:00:00Z]|: prior=Yes|ERK DateTime: 01/02/24 10:00 AM stmt=ok|ERK DateTime: 01/02/24 10:00 AM xml=Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|[2024-01-02T10:00:00Z]|:');
        O.Expect('name 2024-01-02T10:00:00Z ', 'used=Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|92020|[2024-01-02T10:00:00Z]|: prior=Yes|ERK DateTime: 01/02/24 10:00 AM stmt=ok|ERK DateTime: 01/02/24 10:00 AM xml=Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|[2024-01-02T10:00:00Z]|:');
        O.Expect('name   2024-01-02T10:00:00Z  ', 'used=Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|92020|[2024-01-02T10:00:00Z]|: prior=Yes|ERK DateTime: 01/02/24 10:00 AM stmt=ok|ERK DateTime: 01/02/24 10:00 AM xml=Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|[2024-01-02T10:00:00Z]|:');
        O.Expect('name  "2024-01-02T10:00:00Z"', 'used=Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|92020|[2024-01-02T10:00:00Z]|: prior=Yes|ERK DateTime: 01/02/24 10:00 AM stmt=ok|ERK DateTime: 01/02/24 10:00 AM xml=Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|[2024-01-02T10:00:00Z]|:');
        O.Expect('name " 2024-01-02T10:00:00Z "', 'used=Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|92020|[2024-01-02T10:00:00Z]|: prior=Yes|ERK DateTime: 01/02/24 10:00 AM stmt=ok|ERK DateTime: 01/02/24 10:00 AM xml=Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|[2024-01-02T10:00:00Z]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Blanks_Guid_One()
    // CLAIM: what Evaluate gives for a Guid value with blanks around it, outside and inside quotes, as the only key value, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num  {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}', '92021:  {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}');
        Row(O, 'num {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} ', '92021: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} ');
        Row(O, 'num   {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}  ', '92021:   {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}  ');
        Row(O, 'num  "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}"', '92021:  "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}"');
        Row(O, 'num " {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} "', '92021: " {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} "');
        Row(O, 'name  {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}', 'ERK Guid:  {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}');
        Row(O, 'name {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} ', 'ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} ');
        Row(O, 'name   {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}  ', 'ERK Guid:   {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}  ');
        Row(O, 'name  "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}"', 'ERK Guid:  "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}"');
        Row(O, 'name " {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} "', 'ERK Guid: " {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} "');
        O.Expect('num  {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}', 'used=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92021|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: prior=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|:');
        O.Expect('num {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} ', 'used=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92021|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: prior=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|:');
        O.Expect('num   {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}  ', 'used=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92021|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: prior=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|:');
        O.Expect('num  "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}"', 'used=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92021|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: prior=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|:');
        O.Expect('num " {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} "', 'used=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92021|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: prior=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|:');
        O.Expect('name  {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}', 'used=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92021|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: prior=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|:');
        O.Expect('name {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} ', 'used=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92021|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: prior=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|:');
        O.Expect('name   {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}  ', 'used=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92021|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: prior=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|:');
        O.Expect('name  "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}"', 'used=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92021|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: prior=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|:');
        O.Expect('name " {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} "', 'used=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92021|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: prior=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Blanks_Text_Before()
    // CLAIM: what Evaluate gives for a Text value with blanks around it, and for blanks alone, before a Code value, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num  ab ,A', '92022:  ab ,A');
        Row(O, 'num ab , A ', '92022: ab , A ');
        Row(O, 'num  ,A', '92022:  ,A');
        Row(O, 'num  "ab",A', '92022:  "ab",A');
        Row(O, 'name  ab ,A', 'ERK Text Code:  ab ,A');
        Row(O, 'name ab , A ', 'ERK Text Code: ab , A ');
        Row(O, 'name  ,A', 'ERK Text Code:  ,A');
        Row(O, 'name  "ab",A', 'ERK Text Code:  "ab",A');
        O.Expect('num  ab ,A', 'used=Yes|ERK Text Code: ab,A|ERK Text Code: ab,A|92022|[ab][A]|: prior=Yes|ERK Text Code: ab,A stmt=ok|ERK Text Code: ab,A xml=Yes|ERK Text Code: ab,A|ERK Text Code: ab,A|[ab][A]|:');
        O.Expect('num ab , A ', 'used=Yes|ERK Text Code: ab,A|ERK Text Code: ab,A|92022|[ab][A]|: prior=Yes|ERK Text Code: ab,A stmt=ok|ERK Text Code: ab,A xml=Yes|ERK Text Code: ab,A|ERK Text Code: ab,A|[ab][A]|:');
        O.Expect('num  ,A', 'used=Yes|ERK Text Code: "",A|ERK Text Code: "",A|92022|[][A]|: prior=Yes|ERK Text Code: "",A stmt=ok|ERK Text Code: "",A xml=Yes|ERK Text Code: "",A|ERK Text Code: "",A|[][A]|:');
        O.Expect('num  "ab",A', 'used=Yes|ERK Text Code: ab,A|ERK Text Code: ab,A|92022|[ab][A]|: prior=Yes|ERK Text Code: ab,A stmt=ok|ERK Text Code: ab,A xml=Yes|ERK Text Code: ab,A|ERK Text Code: ab,A|[ab][A]|:');
        O.Expect('name  ab ,A', 'used=Yes|ERK Text Code: ab,A|ERK Text Code: ab,A|92022|[ab][A]|: prior=Yes|ERK Text Code: ab,A stmt=ok|ERK Text Code: ab,A xml=Yes|ERK Text Code: ab,A|ERK Text Code: ab,A|[ab][A]|:');
        O.Expect('name ab , A ', 'used=Yes|ERK Text Code: ab,A|ERK Text Code: ab,A|92022|[ab][A]|: prior=Yes|ERK Text Code: ab,A stmt=ok|ERK Text Code: ab,A xml=Yes|ERK Text Code: ab,A|ERK Text Code: ab,A|[ab][A]|:');
        O.Expect('name  ,A', 'used=Yes|ERK Text Code: "",A|ERK Text Code: "",A|92022|[][A]|: prior=Yes|ERK Text Code: "",A stmt=ok|ERK Text Code: "",A xml=Yes|ERK Text Code: "",A|ERK Text Code: "",A|[][A]|:');
        O.Expect('name  "ab",A', 'used=Yes|ERK Text Code: ab,A|ERK Text Code: ab,A|92022|[ab][A]|: prior=Yes|ERK Text Code: ab,A stmt=ok|ERK Text Code: ab,A xml=Yes|ERK Text Code: ab,A|ERK Text Code: ab,A|[ab][A]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Blanks_Text_After()
    // CLAIM: what Evaluate gives for a Text value with blanks around it, and for blanks alone, after a Code value, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num A, ab ', '92033: A, ab ');
        Row(O, 'num  A ,ab', '92033:  A ,ab');
        Row(O, 'num A, ', '92033: A, ');
        Row(O, 'num A, "ab"', '92033: A, "ab"');
        Row(O, 'name A, ab ', 'ERK Code Text: A, ab ');
        Row(O, 'name  A ,ab', 'ERK Code Text:  A ,ab');
        Row(O, 'name A, ', 'ERK Code Text: A, ');
        Row(O, 'name A, "ab"', 'ERK Code Text: A, "ab"');
        O.Expect('num A, ab ', 'used=Yes|ERK Code Text: A,ab|ERK Code Text: A,ab|92033|[A][ab]|: prior=Yes|ERK Code Text: A,ab stmt=ok|ERK Code Text: A,ab xml=Yes|ERK Code Text: A,ab|ERK Code Text: A,ab|[A][ab]|:');
        O.Expect('num  A ,ab', 'used=Yes|ERK Code Text: A,ab|ERK Code Text: A,ab|92033|[A][ab]|: prior=Yes|ERK Code Text: A,ab stmt=ok|ERK Code Text: A,ab xml=Yes|ERK Code Text: A,ab|ERK Code Text: A,ab|[A][ab]|:');
        O.Expect('num A, ', 'used=Yes|ERK Code Text: A,""|ERK Code Text: A,""|92033|[A][]|: prior=Yes|ERK Code Text: A,"" stmt=ok|ERK Code Text: A,"" xml=Yes|ERK Code Text: A,""|ERK Code Text: A,""|[A][]|:');
        O.Expect('num A, "ab"', 'used=Yes|ERK Code Text: A,ab|ERK Code Text: A,ab|92033|[A][ab]|: prior=Yes|ERK Code Text: A,ab stmt=ok|ERK Code Text: A,ab xml=Yes|ERK Code Text: A,ab|ERK Code Text: A,ab|[A][ab]|:');
        O.Expect('name A, ab ', 'used=Yes|ERK Code Text: A,ab|ERK Code Text: A,ab|92033|[A][ab]|: prior=Yes|ERK Code Text: A,ab stmt=ok|ERK Code Text: A,ab xml=Yes|ERK Code Text: A,ab|ERK Code Text: A,ab|[A][ab]|:');
        O.Expect('name  A ,ab', 'used=Yes|ERK Code Text: A,ab|ERK Code Text: A,ab|92033|[A][ab]|: prior=Yes|ERK Code Text: A,ab stmt=ok|ERK Code Text: A,ab xml=Yes|ERK Code Text: A,ab|ERK Code Text: A,ab|[A][ab]|:');
        O.Expect('name A, ', 'used=Yes|ERK Code Text: A,""|ERK Code Text: A,""|92033|[A][]|: prior=Yes|ERK Code Text: A,"" stmt=ok|ERK Code Text: A,"" xml=Yes|ERK Code Text: A,""|ERK Code Text: A,""|[A][]|:');
        O.Expect('name A, "ab"', 'used=Yes|ERK Code Text: A,ab|ERK Code Text: A,ab|92033|[A][ab]|: prior=Yes|ERK Code Text: A,ab stmt=ok|ERK Code Text: A,ab xml=Yes|ERK Code Text: A,ab|ERK Code Text: A,ab|[A][ab]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Blanks_Integer_Before()
    // CLAIM: what Evaluate gives for a Integer value with blanks around it, and for blanks alone, before a Code value, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num  5 ,A', '92023:  5 ,A');
        Row(O, 'num 5 , A ', '92023: 5 , A ');
        Row(O, 'num  ,A', '92023:  ,A');
        Row(O, 'num  "5",A', '92023:  "5",A');
        Row(O, 'name  5 ,A', 'ERK Integer Code:  5 ,A');
        Row(O, 'name 5 , A ', 'ERK Integer Code: 5 , A ');
        Row(O, 'name  ,A', 'ERK Integer Code:  ,A');
        Row(O, 'name  "5",A', 'ERK Integer Code:  "5",A');
        O.Expect('num  5 ,A', 'used=Yes|ERK Integer Code: 5,A|ERK Integer Code: 5,A|92023|[5][A]|: prior=Yes|ERK Integer Code: 5,A stmt=ok|ERK Integer Code: 5,A xml=Yes|ERK Integer Code: 5,A|ERK Integer Code: 5,A|[5][A]|:');
        O.Expect('num 5 , A ', 'used=Yes|ERK Integer Code: 5,A|ERK Integer Code: 5,A|92023|[5][A]|: prior=Yes|ERK Integer Code: 5,A stmt=ok|ERK Integer Code: 5,A xml=Yes|ERK Integer Code: 5,A|ERK Integer Code: 5,A|[5][A]|:');
        O.Expect('num  ,A', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num  "5",A', 'used=Yes|ERK Integer Code: 5,A|ERK Integer Code: 5,A|92023|[5][A]|: prior=Yes|ERK Integer Code: 5,A stmt=ok|ERK Integer Code: 5,A xml=Yes|ERK Integer Code: 5,A|ERK Integer Code: 5,A|[5][A]|:');
        O.Expect('name  5 ,A', 'used=Yes|ERK Integer Code: 5,A|ERK Integer Code: 5,A|92023|[5][A]|: prior=Yes|ERK Integer Code: 5,A stmt=ok|ERK Integer Code: 5,A xml=Yes|ERK Integer Code: 5,A|ERK Integer Code: 5,A|[5][A]|:');
        O.Expect('name 5 , A ', 'used=Yes|ERK Integer Code: 5,A|ERK Integer Code: 5,A|92023|[5][A]|: prior=Yes|ERK Integer Code: 5,A stmt=ok|ERK Integer Code: 5,A xml=Yes|ERK Integer Code: 5,A|ERK Integer Code: 5,A|[5][A]|:');
        O.Expect('name  ,A', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name  "5",A', 'used=Yes|ERK Integer Code: 5,A|ERK Integer Code: 5,A|92023|[5][A]|: prior=Yes|ERK Integer Code: 5,A stmt=ok|ERK Integer Code: 5,A xml=Yes|ERK Integer Code: 5,A|ERK Integer Code: 5,A|[5][A]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Blanks_Integer_After()
    // CLAIM: what Evaluate gives for a Integer value with blanks around it, and for blanks alone, after a Code value, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num A, 5 ', '92034: A, 5 ');
        Row(O, 'num  A ,5', '92034:  A ,5');
        Row(O, 'num A, ', '92034: A, ');
        Row(O, 'num A, "5"', '92034: A, "5"');
        Row(O, 'name A, 5 ', 'ERK Code Integer: A, 5 ');
        Row(O, 'name  A ,5', 'ERK Code Integer:  A ,5');
        Row(O, 'name A, ', 'ERK Code Integer: A, ');
        Row(O, 'name A, "5"', 'ERK Code Integer: A, "5"');
        O.Expect('num A, 5 ', 'used=Yes|ERK Code Integer: A,5|ERK Code Integer: A,5|92034|[A][5]|: prior=Yes|ERK Code Integer: A,5 stmt=ok|ERK Code Integer: A,5 xml=Yes|ERK Code Integer: A,5|ERK Code Integer: A,5|[A][5]|:');
        O.Expect('num  A ,5', 'used=Yes|ERK Code Integer: A,5|ERK Code Integer: A,5|92034|[A][5]|: prior=Yes|ERK Code Integer: A,5 stmt=ok|ERK Code Integer: A,5 xml=Yes|ERK Code Integer: A,5|ERK Code Integer: A,5|[A][5]|:');
        O.Expect('num A, ', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num A, "5"', 'used=Yes|ERK Code Integer: A,5|ERK Code Integer: A,5|92034|[A][5]|: prior=Yes|ERK Code Integer: A,5 stmt=ok|ERK Code Integer: A,5 xml=Yes|ERK Code Integer: A,5|ERK Code Integer: A,5|[A][5]|:');
        O.Expect('name A, 5 ', 'used=Yes|ERK Code Integer: A,5|ERK Code Integer: A,5|92034|[A][5]|: prior=Yes|ERK Code Integer: A,5 stmt=ok|ERK Code Integer: A,5 xml=Yes|ERK Code Integer: A,5|ERK Code Integer: A,5|[A][5]|:');
        O.Expect('name  A ,5', 'used=Yes|ERK Code Integer: A,5|ERK Code Integer: A,5|92034|[A][5]|: prior=Yes|ERK Code Integer: A,5 stmt=ok|ERK Code Integer: A,5 xml=Yes|ERK Code Integer: A,5|ERK Code Integer: A,5|[A][5]|:');
        O.Expect('name A, ', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name A, "5"', 'used=Yes|ERK Code Integer: A,5|ERK Code Integer: A,5|92034|[A][5]|: prior=Yes|ERK Code Integer: A,5 stmt=ok|ERK Code Integer: A,5 xml=Yes|ERK Code Integer: A,5|ERK Code Integer: A,5|[A][5]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Blanks_BigInteger_Before()
    // CLAIM: what Evaluate gives for a BigInteger value with blanks around it, and for blanks alone, before a Code value, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num  5 ,A', '92024:  5 ,A');
        Row(O, 'num 5 , A ', '92024: 5 , A ');
        Row(O, 'num  ,A', '92024:  ,A');
        Row(O, 'num  "5",A', '92024:  "5",A');
        Row(O, 'name  5 ,A', 'ERK BigInteger Code:  5 ,A');
        Row(O, 'name 5 , A ', 'ERK BigInteger Code: 5 , A ');
        Row(O, 'name  ,A', 'ERK BigInteger Code:  ,A');
        Row(O, 'name  "5",A', 'ERK BigInteger Code:  "5",A');
        O.Expect('num  5 ,A', 'used=Yes|ERK BigInteger Code: 5,A|ERK BigInteger Code: 5,A|92024|[5][A]|: prior=Yes|ERK BigInteger Code: 5,A stmt=ok|ERK BigInteger Code: 5,A xml=Yes|ERK BigInteger Code: 5,A|ERK BigInteger Code: 5,A|[5][A]|:');
        O.Expect('num 5 , A ', 'used=Yes|ERK BigInteger Code: 5,A|ERK BigInteger Code: 5,A|92024|[5][A]|: prior=Yes|ERK BigInteger Code: 5,A stmt=ok|ERK BigInteger Code: 5,A xml=Yes|ERK BigInteger Code: 5,A|ERK BigInteger Code: 5,A|[5][A]|:');
        O.Expect('num  ,A', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type BigInteger. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type BigInteger. xml=No||||Evaluate:The value "" can''t be evaluated into type BigInteger.');
        O.Expect('num  "5",A', 'used=Yes|ERK BigInteger Code: 5,A|ERK BigInteger Code: 5,A|92024|[5][A]|: prior=Yes|ERK BigInteger Code: 5,A stmt=ok|ERK BigInteger Code: 5,A xml=Yes|ERK BigInteger Code: 5,A|ERK BigInteger Code: 5,A|[5][A]|:');
        O.Expect('name  5 ,A', 'used=Yes|ERK BigInteger Code: 5,A|ERK BigInteger Code: 5,A|92024|[5][A]|: prior=Yes|ERK BigInteger Code: 5,A stmt=ok|ERK BigInteger Code: 5,A xml=Yes|ERK BigInteger Code: 5,A|ERK BigInteger Code: 5,A|[5][A]|:');
        O.Expect('name 5 , A ', 'used=Yes|ERK BigInteger Code: 5,A|ERK BigInteger Code: 5,A|92024|[5][A]|: prior=Yes|ERK BigInteger Code: 5,A stmt=ok|ERK BigInteger Code: 5,A xml=Yes|ERK BigInteger Code: 5,A|ERK BigInteger Code: 5,A|[5][A]|:');
        O.Expect('name  ,A', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type BigInteger. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type BigInteger. xml=No||||Evaluate:The value "" can''t be evaluated into type BigInteger.');
        O.Expect('name  "5",A', 'used=Yes|ERK BigInteger Code: 5,A|ERK BigInteger Code: 5,A|92024|[5][A]|: prior=Yes|ERK BigInteger Code: 5,A stmt=ok|ERK BigInteger Code: 5,A xml=Yes|ERK BigInteger Code: 5,A|ERK BigInteger Code: 5,A|[5][A]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Blanks_BigInteger_After()
    // CLAIM: what Evaluate gives for a BigInteger value with blanks around it, and for blanks alone, after a Code value, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num A, 5 ', '92035: A, 5 ');
        Row(O, 'num  A ,5', '92035:  A ,5');
        Row(O, 'num A, ', '92035: A, ');
        Row(O, 'num A, "5"', '92035: A, "5"');
        Row(O, 'name A, 5 ', 'ERK Code BigInteger: A, 5 ');
        Row(O, 'name  A ,5', 'ERK Code BigInteger:  A ,5');
        Row(O, 'name A, ', 'ERK Code BigInteger: A, ');
        Row(O, 'name A, "5"', 'ERK Code BigInteger: A, "5"');
        O.Expect('num A, 5 ', 'used=Yes|ERK Code BigInteger: A,5|ERK Code BigInteger: A,5|92035|[A][5]|: prior=Yes|ERK Code BigInteger: A,5 stmt=ok|ERK Code BigInteger: A,5 xml=Yes|ERK Code BigInteger: A,5|ERK Code BigInteger: A,5|[A][5]|:');
        O.Expect('num  A ,5', 'used=Yes|ERK Code BigInteger: A,5|ERK Code BigInteger: A,5|92035|[A][5]|: prior=Yes|ERK Code BigInteger: A,5 stmt=ok|ERK Code BigInteger: A,5 xml=Yes|ERK Code BigInteger: A,5|ERK Code BigInteger: A,5|[A][5]|:');
        O.Expect('num A, ', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type BigInteger. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type BigInteger. xml=No||||Evaluate:The value "" can''t be evaluated into type BigInteger.');
        O.Expect('num A, "5"', 'used=Yes|ERK Code BigInteger: A,5|ERK Code BigInteger: A,5|92035|[A][5]|: prior=Yes|ERK Code BigInteger: A,5 stmt=ok|ERK Code BigInteger: A,5 xml=Yes|ERK Code BigInteger: A,5|ERK Code BigInteger: A,5|[A][5]|:');
        O.Expect('name A, 5 ', 'used=Yes|ERK Code BigInteger: A,5|ERK Code BigInteger: A,5|92035|[A][5]|: prior=Yes|ERK Code BigInteger: A,5 stmt=ok|ERK Code BigInteger: A,5 xml=Yes|ERK Code BigInteger: A,5|ERK Code BigInteger: A,5|[A][5]|:');
        O.Expect('name  A ,5', 'used=Yes|ERK Code BigInteger: A,5|ERK Code BigInteger: A,5|92035|[A][5]|: prior=Yes|ERK Code BigInteger: A,5 stmt=ok|ERK Code BigInteger: A,5 xml=Yes|ERK Code BigInteger: A,5|ERK Code BigInteger: A,5|[A][5]|:');
        O.Expect('name A, ', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type BigInteger. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type BigInteger. xml=No||||Evaluate:The value "" can''t be evaluated into type BigInteger.');
        O.Expect('name A, "5"', 'used=Yes|ERK Code BigInteger: A,5|ERK Code BigInteger: A,5|92035|[A][5]|: prior=Yes|ERK Code BigInteger: A,5 stmt=ok|ERK Code BigInteger: A,5 xml=Yes|ERK Code BigInteger: A,5|ERK Code BigInteger: A,5|[A][5]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Blanks_Decimal_Before()
    // CLAIM: what Evaluate gives for a Decimal value with blanks around it, and for blanks alone, before a Code value, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num  1.5 ,A', '92025:  1.5 ,A');
        Row(O, 'num 1.5 , A ', '92025: 1.5 , A ');
        Row(O, 'num  ,A', '92025:  ,A');
        Row(O, 'num  "1.5",A', '92025:  "1.5",A');
        Row(O, 'name  1.5 ,A', 'ERK Decimal Code:  1.5 ,A');
        Row(O, 'name 1.5 , A ', 'ERK Decimal Code: 1.5 , A ');
        Row(O, 'name  ,A', 'ERK Decimal Code:  ,A');
        Row(O, 'name  "1.5",A', 'ERK Decimal Code:  "1.5",A');
        O.Expect('num  1.5 ,A', 'used=Yes|ERK Decimal Code: 1.5,A|ERK Decimal Code: 1.5,A|92025|[1.5][A]|: prior=Yes|ERK Decimal Code: 1.5,A stmt=ok|ERK Decimal Code: 1.5,A xml=Yes|ERK Decimal Code: 1.5,A|ERK Decimal Code: 1.5,A|[1.5][A]|:');
        O.Expect('num 1.5 , A ', 'used=Yes|ERK Decimal Code: 1.5,A|ERK Decimal Code: 1.5,A|92025|[1.5][A]|: prior=Yes|ERK Decimal Code: 1.5,A stmt=ok|ERK Decimal Code: 1.5,A xml=Yes|ERK Decimal Code: 1.5,A|ERK Decimal Code: 1.5,A|[1.5][A]|:');
        O.Expect('num  ,A', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Decimal. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Decimal. xml=No||||Evaluate:The value "" can''t be evaluated into type Decimal.');
        O.Expect('num  "1.5",A', 'used=Yes|ERK Decimal Code: 1.5,A|ERK Decimal Code: 1.5,A|92025|[1.5][A]|: prior=Yes|ERK Decimal Code: 1.5,A stmt=ok|ERK Decimal Code: 1.5,A xml=Yes|ERK Decimal Code: 1.5,A|ERK Decimal Code: 1.5,A|[1.5][A]|:');
        O.Expect('name  1.5 ,A', 'used=Yes|ERK Decimal Code: 1.5,A|ERK Decimal Code: 1.5,A|92025|[1.5][A]|: prior=Yes|ERK Decimal Code: 1.5,A stmt=ok|ERK Decimal Code: 1.5,A xml=Yes|ERK Decimal Code: 1.5,A|ERK Decimal Code: 1.5,A|[1.5][A]|:');
        O.Expect('name 1.5 , A ', 'used=Yes|ERK Decimal Code: 1.5,A|ERK Decimal Code: 1.5,A|92025|[1.5][A]|: prior=Yes|ERK Decimal Code: 1.5,A stmt=ok|ERK Decimal Code: 1.5,A xml=Yes|ERK Decimal Code: 1.5,A|ERK Decimal Code: 1.5,A|[1.5][A]|:');
        O.Expect('name  ,A', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Decimal. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Decimal. xml=No||||Evaluate:The value "" can''t be evaluated into type Decimal.');
        O.Expect('name  "1.5",A', 'used=Yes|ERK Decimal Code: 1.5,A|ERK Decimal Code: 1.5,A|92025|[1.5][A]|: prior=Yes|ERK Decimal Code: 1.5,A stmt=ok|ERK Decimal Code: 1.5,A xml=Yes|ERK Decimal Code: 1.5,A|ERK Decimal Code: 1.5,A|[1.5][A]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Blanks_Decimal_After()
    // CLAIM: what Evaluate gives for a Decimal value with blanks around it, and for blanks alone, after a Code value, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num A, 1.5 ', '92036: A, 1.5 ');
        Row(O, 'num  A ,1.5', '92036:  A ,1.5');
        Row(O, 'num A, ', '92036: A, ');
        Row(O, 'num A, "1.5"', '92036: A, "1.5"');
        Row(O, 'name A, 1.5 ', 'ERK Code Decimal: A, 1.5 ');
        Row(O, 'name  A ,1.5', 'ERK Code Decimal:  A ,1.5');
        Row(O, 'name A, ', 'ERK Code Decimal: A, ');
        Row(O, 'name A, "1.5"', 'ERK Code Decimal: A, "1.5"');
        O.Expect('num A, 1.5 ', 'used=Yes|ERK Code Decimal: A,1.5|ERK Code Decimal: A,1.5|92036|[A][1.5]|: prior=Yes|ERK Code Decimal: A,1.5 stmt=ok|ERK Code Decimal: A,1.5 xml=Yes|ERK Code Decimal: A,1.5|ERK Code Decimal: A,1.5|[A][1.5]|:');
        O.Expect('num  A ,1.5', 'used=Yes|ERK Code Decimal: A,1.5|ERK Code Decimal: A,1.5|92036|[A][1.5]|: prior=Yes|ERK Code Decimal: A,1.5 stmt=ok|ERK Code Decimal: A,1.5 xml=Yes|ERK Code Decimal: A,1.5|ERK Code Decimal: A,1.5|[A][1.5]|:');
        O.Expect('num A, ', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Decimal. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Decimal. xml=No||||Evaluate:The value "" can''t be evaluated into type Decimal.');
        O.Expect('num A, "1.5"', 'used=Yes|ERK Code Decimal: A,1.5|ERK Code Decimal: A,1.5|92036|[A][1.5]|: prior=Yes|ERK Code Decimal: A,1.5 stmt=ok|ERK Code Decimal: A,1.5 xml=Yes|ERK Code Decimal: A,1.5|ERK Code Decimal: A,1.5|[A][1.5]|:');
        O.Expect('name A, 1.5 ', 'used=Yes|ERK Code Decimal: A,1.5|ERK Code Decimal: A,1.5|92036|[A][1.5]|: prior=Yes|ERK Code Decimal: A,1.5 stmt=ok|ERK Code Decimal: A,1.5 xml=Yes|ERK Code Decimal: A,1.5|ERK Code Decimal: A,1.5|[A][1.5]|:');
        O.Expect('name  A ,1.5', 'used=Yes|ERK Code Decimal: A,1.5|ERK Code Decimal: A,1.5|92036|[A][1.5]|: prior=Yes|ERK Code Decimal: A,1.5 stmt=ok|ERK Code Decimal: A,1.5 xml=Yes|ERK Code Decimal: A,1.5|ERK Code Decimal: A,1.5|[A][1.5]|:');
        O.Expect('name A, ', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Decimal. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Decimal. xml=No||||Evaluate:The value "" can''t be evaluated into type Decimal.');
        O.Expect('name A, "1.5"', 'used=Yes|ERK Code Decimal: A,1.5|ERK Code Decimal: A,1.5|92036|[A][1.5]|: prior=Yes|ERK Code Decimal: A,1.5 stmt=ok|ERK Code Decimal: A,1.5 xml=Yes|ERK Code Decimal: A,1.5|ERK Code Decimal: A,1.5|[A][1.5]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Blanks_Option_Before()
    // CLAIM: what Evaluate gives for a Option value with blanks around it, and for blanks alone, before a Code value, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num  Beta ,A', '92026:  Beta ,A');
        Row(O, 'num Beta , A ', '92026: Beta , A ');
        Row(O, 'num  ,A', '92026:  ,A');
        Row(O, 'num  "Beta",A', '92026:  "Beta",A');
        Row(O, 'name  Beta ,A', 'ERK Option Code:  Beta ,A');
        Row(O, 'name Beta , A ', 'ERK Option Code: Beta , A ');
        Row(O, 'name  ,A', 'ERK Option Code:  ,A');
        Row(O, 'name  "Beta",A', 'ERK Option Code:  "Beta",A');
        O.Expect('num  Beta ,A', 'used=Yes|ERK Option Code: Beta,A|ERK Option Code: 1,A|92026|[1][A]|: prior=Yes|ERK Option Code: Beta,A stmt=ok|ERK Option Code: Beta,A xml=Yes|ERK Option Code: Beta,A|ERK Option Code: 1,A|[1][A]|:');
        O.Expect('num Beta , A ', 'used=Yes|ERK Option Code: Beta,A|ERK Option Code: 1,A|92026|[1][A]|: prior=Yes|ERK Option Code: Beta,A stmt=ok|ERK Option Code: Beta,A xml=Yes|ERK Option Code: Beta,A|ERK Option Code: 1,A|[1][A]|:');
        O.Expect('num  ,A', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num  "Beta",A', 'used=Yes|ERK Option Code: Beta,A|ERK Option Code: 1,A|92026|[1][A]|: prior=Yes|ERK Option Code: Beta,A stmt=ok|ERK Option Code: Beta,A xml=Yes|ERK Option Code: Beta,A|ERK Option Code: 1,A|[1][A]|:');
        O.Expect('name  Beta ,A', 'used=Yes|ERK Option Code: Beta,A|ERK Option Code: 1,A|92026|[1][A]|: prior=Yes|ERK Option Code: Beta,A stmt=ok|ERK Option Code: Beta,A xml=Yes|ERK Option Code: Beta,A|ERK Option Code: 1,A|[1][A]|:');
        O.Expect('name Beta , A ', 'used=Yes|ERK Option Code: Beta,A|ERK Option Code: 1,A|92026|[1][A]|: prior=Yes|ERK Option Code: Beta,A stmt=ok|ERK Option Code: Beta,A xml=Yes|ERK Option Code: Beta,A|ERK Option Code: 1,A|[1][A]|:');
        O.Expect('name  ,A', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name  "Beta",A', 'used=Yes|ERK Option Code: Beta,A|ERK Option Code: 1,A|92026|[1][A]|: prior=Yes|ERK Option Code: Beta,A stmt=ok|ERK Option Code: Beta,A xml=Yes|ERK Option Code: Beta,A|ERK Option Code: 1,A|[1][A]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Blanks_Option_After()
    // CLAIM: what Evaluate gives for a Option value with blanks around it, and for blanks alone, after a Code value, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num A, Beta ', '92037: A, Beta ');
        Row(O, 'num  A ,Beta', '92037:  A ,Beta');
        Row(O, 'num A, ', '92037: A, ');
        Row(O, 'num A, "Beta"', '92037: A, "Beta"');
        Row(O, 'name A, Beta ', 'ERK Code Option: A, Beta ');
        Row(O, 'name  A ,Beta', 'ERK Code Option:  A ,Beta');
        Row(O, 'name A, ', 'ERK Code Option: A, ');
        Row(O, 'name A, "Beta"', 'ERK Code Option: A, "Beta"');
        O.Expect('num A, Beta ', 'used=Yes|ERK Code Option: A,Beta|ERK Code Option: A,1|92037|[A][1]|: prior=Yes|ERK Code Option: A,Beta stmt=ok|ERK Code Option: A,Beta xml=Yes|ERK Code Option: A,Beta|ERK Code Option: A,1|[A][1]|:');
        O.Expect('num  A ,Beta', 'used=Yes|ERK Code Option: A,Beta|ERK Code Option: A,1|92037|[A][1]|: prior=Yes|ERK Code Option: A,Beta stmt=ok|ERK Code Option: A,Beta xml=Yes|ERK Code Option: A,Beta|ERK Code Option: A,1|[A][1]|:');
        O.Expect('num A, ', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num A, "Beta"', 'used=Yes|ERK Code Option: A,Beta|ERK Code Option: A,1|92037|[A][1]|: prior=Yes|ERK Code Option: A,Beta stmt=ok|ERK Code Option: A,Beta xml=Yes|ERK Code Option: A,Beta|ERK Code Option: A,1|[A][1]|:');
        O.Expect('name A, Beta ', 'used=Yes|ERK Code Option: A,Beta|ERK Code Option: A,1|92037|[A][1]|: prior=Yes|ERK Code Option: A,Beta stmt=ok|ERK Code Option: A,Beta xml=Yes|ERK Code Option: A,Beta|ERK Code Option: A,1|[A][1]|:');
        O.Expect('name  A ,Beta', 'used=Yes|ERK Code Option: A,Beta|ERK Code Option: A,1|92037|[A][1]|: prior=Yes|ERK Code Option: A,Beta stmt=ok|ERK Code Option: A,Beta xml=Yes|ERK Code Option: A,Beta|ERK Code Option: A,1|[A][1]|:');
        O.Expect('name A, ', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name A, "Beta"', 'used=Yes|ERK Code Option: A,Beta|ERK Code Option: A,1|92037|[A][1]|: prior=Yes|ERK Code Option: A,Beta stmt=ok|ERK Code Option: A,Beta xml=Yes|ERK Code Option: A,Beta|ERK Code Option: A,1|[A][1]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Blanks_Enum_Before()
    // CLAIM: what Evaluate gives for a Enum value with blanks around it, and for blanks alone, before a Code value, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num  Beta ,A', '92027:  Beta ,A');
        Row(O, 'num Beta , A ', '92027: Beta , A ');
        Row(O, 'num  ,A', '92027:  ,A');
        Row(O, 'num  "Beta",A', '92027:  "Beta",A');
        Row(O, 'name  Beta ,A', 'ERK Enum Code:  Beta ,A');
        Row(O, 'name Beta , A ', 'ERK Enum Code: Beta , A ');
        Row(O, 'name  ,A', 'ERK Enum Code:  ,A');
        Row(O, 'name  "Beta",A', 'ERK Enum Code:  "Beta",A');
        O.Expect('num  Beta ,A', 'used=Yes|ERK Enum Code: Beta,A|ERK Enum Code: 1,A|92027|[1][A]|: prior=Yes|ERK Enum Code: Beta,A stmt=ok|ERK Enum Code: Beta,A xml=Yes|ERK Enum Code: Beta,A|ERK Enum Code: 1,A|[1][A]|:');
        O.Expect('num Beta , A ', 'used=Yes|ERK Enum Code: Beta,A|ERK Enum Code: 1,A|92027|[1][A]|: prior=Yes|ERK Enum Code: Beta,A stmt=ok|ERK Enum Code: Beta,A xml=Yes|ERK Enum Code: Beta,A|ERK Enum Code: 1,A|[1][A]|:');
        O.Expect('num  ,A', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num  "Beta",A', 'used=Yes|ERK Enum Code: Beta,A|ERK Enum Code: 1,A|92027|[1][A]|: prior=Yes|ERK Enum Code: Beta,A stmt=ok|ERK Enum Code: Beta,A xml=Yes|ERK Enum Code: Beta,A|ERK Enum Code: 1,A|[1][A]|:');
        O.Expect('name  Beta ,A', 'used=Yes|ERK Enum Code: Beta,A|ERK Enum Code: 1,A|92027|[1][A]|: prior=Yes|ERK Enum Code: Beta,A stmt=ok|ERK Enum Code: Beta,A xml=Yes|ERK Enum Code: Beta,A|ERK Enum Code: 1,A|[1][A]|:');
        O.Expect('name Beta , A ', 'used=Yes|ERK Enum Code: Beta,A|ERK Enum Code: 1,A|92027|[1][A]|: prior=Yes|ERK Enum Code: Beta,A stmt=ok|ERK Enum Code: Beta,A xml=Yes|ERK Enum Code: Beta,A|ERK Enum Code: 1,A|[1][A]|:');
        O.Expect('name  ,A', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name  "Beta",A', 'used=Yes|ERK Enum Code: Beta,A|ERK Enum Code: 1,A|92027|[1][A]|: prior=Yes|ERK Enum Code: Beta,A stmt=ok|ERK Enum Code: Beta,A xml=Yes|ERK Enum Code: Beta,A|ERK Enum Code: 1,A|[1][A]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Blanks_Enum_After()
    // CLAIM: what Evaluate gives for a Enum value with blanks around it, and for blanks alone, after a Code value, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num A, Beta ', '92038: A, Beta ');
        Row(O, 'num  A ,Beta', '92038:  A ,Beta');
        Row(O, 'num A, ', '92038: A, ');
        Row(O, 'num A, "Beta"', '92038: A, "Beta"');
        Row(O, 'name A, Beta ', 'ERK Code Enum: A, Beta ');
        Row(O, 'name  A ,Beta', 'ERK Code Enum:  A ,Beta');
        Row(O, 'name A, ', 'ERK Code Enum: A, ');
        Row(O, 'name A, "Beta"', 'ERK Code Enum: A, "Beta"');
        O.Expect('num A, Beta ', 'used=Yes|ERK Code Enum: A,Beta|ERK Code Enum: A,1|92038|[A][1]|: prior=Yes|ERK Code Enum: A,Beta stmt=ok|ERK Code Enum: A,Beta xml=Yes|ERK Code Enum: A,Beta|ERK Code Enum: A,1|[A][1]|:');
        O.Expect('num  A ,Beta', 'used=Yes|ERK Code Enum: A,Beta|ERK Code Enum: A,1|92038|[A][1]|: prior=Yes|ERK Code Enum: A,Beta stmt=ok|ERK Code Enum: A,Beta xml=Yes|ERK Code Enum: A,Beta|ERK Code Enum: A,1|[A][1]|:');
        O.Expect('num A, ', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num A, "Beta"', 'used=Yes|ERK Code Enum: A,Beta|ERK Code Enum: A,1|92038|[A][1]|: prior=Yes|ERK Code Enum: A,Beta stmt=ok|ERK Code Enum: A,Beta xml=Yes|ERK Code Enum: A,Beta|ERK Code Enum: A,1|[A][1]|:');
        O.Expect('name A, Beta ', 'used=Yes|ERK Code Enum: A,Beta|ERK Code Enum: A,1|92038|[A][1]|: prior=Yes|ERK Code Enum: A,Beta stmt=ok|ERK Code Enum: A,Beta xml=Yes|ERK Code Enum: A,Beta|ERK Code Enum: A,1|[A][1]|:');
        O.Expect('name  A ,Beta', 'used=Yes|ERK Code Enum: A,Beta|ERK Code Enum: A,1|92038|[A][1]|: prior=Yes|ERK Code Enum: A,Beta stmt=ok|ERK Code Enum: A,Beta xml=Yes|ERK Code Enum: A,Beta|ERK Code Enum: A,1|[A][1]|:');
        O.Expect('name A, ', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name A, "Beta"', 'used=Yes|ERK Code Enum: A,Beta|ERK Code Enum: A,1|92038|[A][1]|: prior=Yes|ERK Code Enum: A,Beta stmt=ok|ERK Code Enum: A,Beta xml=Yes|ERK Code Enum: A,Beta|ERK Code Enum: A,1|[A][1]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Blanks_Boolean_Before()
    // CLAIM: what Evaluate gives for a Boolean value with blanks around it, and for blanks alone, before a Code value, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num  true ,A', '92028:  true ,A');
        Row(O, 'num true , A ', '92028: true , A ');
        Row(O, 'num  ,A', '92028:  ,A');
        Row(O, 'num  "true",A', '92028:  "true",A');
        Row(O, 'name  true ,A', 'ERK Boolean Code:  true ,A');
        Row(O, 'name true , A ', 'ERK Boolean Code: true , A ');
        Row(O, 'name  ,A', 'ERK Boolean Code:  ,A');
        Row(O, 'name  "true",A', 'ERK Boolean Code:  "true",A');
        O.Expect('num  true ,A', 'used=Yes|ERK Boolean Code: Yes,A|ERK Boolean Code: true,A|92028|[true][A]|: prior=Yes|ERK Boolean Code: Yes,A stmt=ok|ERK Boolean Code: Yes,A xml=Yes|ERK Boolean Code: Yes,A|ERK Boolean Code: true,A|[true][A]|:');
        O.Expect('num true , A ', 'used=Yes|ERK Boolean Code: Yes,A|ERK Boolean Code: true,A|92028|[true][A]|: prior=Yes|ERK Boolean Code: Yes,A stmt=ok|ERK Boolean Code: Yes,A xml=Yes|ERK Boolean Code: Yes,A|ERK Boolean Code: true,A|[true][A]|:');
        O.Expect('num  ,A', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Boolean. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Boolean. xml=No||||Evaluate:The value "" can''t be evaluated into type Boolean.');
        O.Expect('num  "true",A', 'used=Yes|ERK Boolean Code: Yes,A|ERK Boolean Code: true,A|92028|[true][A]|: prior=Yes|ERK Boolean Code: Yes,A stmt=ok|ERK Boolean Code: Yes,A xml=Yes|ERK Boolean Code: Yes,A|ERK Boolean Code: true,A|[true][A]|:');
        O.Expect('name  true ,A', 'used=Yes|ERK Boolean Code: Yes,A|ERK Boolean Code: true,A|92028|[true][A]|: prior=Yes|ERK Boolean Code: Yes,A stmt=ok|ERK Boolean Code: Yes,A xml=Yes|ERK Boolean Code: Yes,A|ERK Boolean Code: true,A|[true][A]|:');
        O.Expect('name true , A ', 'used=Yes|ERK Boolean Code: Yes,A|ERK Boolean Code: true,A|92028|[true][A]|: prior=Yes|ERK Boolean Code: Yes,A stmt=ok|ERK Boolean Code: Yes,A xml=Yes|ERK Boolean Code: Yes,A|ERK Boolean Code: true,A|[true][A]|:');
        O.Expect('name  ,A', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Boolean. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Boolean. xml=No||||Evaluate:The value "" can''t be evaluated into type Boolean.');
        O.Expect('name  "true",A', 'used=Yes|ERK Boolean Code: Yes,A|ERK Boolean Code: true,A|92028|[true][A]|: prior=Yes|ERK Boolean Code: Yes,A stmt=ok|ERK Boolean Code: Yes,A xml=Yes|ERK Boolean Code: Yes,A|ERK Boolean Code: true,A|[true][A]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Blanks_Boolean_After()
    // CLAIM: what Evaluate gives for a Boolean value with blanks around it, and for blanks alone, after a Code value, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num A, true ', '92039: A, true ');
        Row(O, 'num  A ,true', '92039:  A ,true');
        Row(O, 'num A, ', '92039: A, ');
        Row(O, 'num A, "true"', '92039: A, "true"');
        Row(O, 'name A, true ', 'ERK Code Boolean: A, true ');
        Row(O, 'name  A ,true', 'ERK Code Boolean:  A ,true');
        Row(O, 'name A, ', 'ERK Code Boolean: A, ');
        Row(O, 'name A, "true"', 'ERK Code Boolean: A, "true"');
        O.Expect('num A, true ', 'used=Yes|ERK Code Boolean: A,Yes|ERK Code Boolean: A,true|92039|[A][true]|: prior=Yes|ERK Code Boolean: A,Yes stmt=ok|ERK Code Boolean: A,Yes xml=Yes|ERK Code Boolean: A,Yes|ERK Code Boolean: A,true|[A][true]|:');
        O.Expect('num  A ,true', 'used=Yes|ERK Code Boolean: A,Yes|ERK Code Boolean: A,true|92039|[A][true]|: prior=Yes|ERK Code Boolean: A,Yes stmt=ok|ERK Code Boolean: A,Yes xml=Yes|ERK Code Boolean: A,Yes|ERK Code Boolean: A,true|[A][true]|:');
        O.Expect('num A, ', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Boolean. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Boolean. xml=No||||Evaluate:The value "" can''t be evaluated into type Boolean.');
        O.Expect('num A, "true"', 'used=Yes|ERK Code Boolean: A,Yes|ERK Code Boolean: A,true|92039|[A][true]|: prior=Yes|ERK Code Boolean: A,Yes stmt=ok|ERK Code Boolean: A,Yes xml=Yes|ERK Code Boolean: A,Yes|ERK Code Boolean: A,true|[A][true]|:');
        O.Expect('name A, true ', 'used=Yes|ERK Code Boolean: A,Yes|ERK Code Boolean: A,true|92039|[A][true]|: prior=Yes|ERK Code Boolean: A,Yes stmt=ok|ERK Code Boolean: A,Yes xml=Yes|ERK Code Boolean: A,Yes|ERK Code Boolean: A,true|[A][true]|:');
        O.Expect('name  A ,true', 'used=Yes|ERK Code Boolean: A,Yes|ERK Code Boolean: A,true|92039|[A][true]|: prior=Yes|ERK Code Boolean: A,Yes stmt=ok|ERK Code Boolean: A,Yes xml=Yes|ERK Code Boolean: A,Yes|ERK Code Boolean: A,true|[A][true]|:');
        O.Expect('name A, ', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Boolean. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Boolean. xml=No||||Evaluate:The value "" can''t be evaluated into type Boolean.');
        O.Expect('name A, "true"', 'used=Yes|ERK Code Boolean: A,Yes|ERK Code Boolean: A,true|92039|[A][true]|: prior=Yes|ERK Code Boolean: A,Yes stmt=ok|ERK Code Boolean: A,Yes xml=Yes|ERK Code Boolean: A,Yes|ERK Code Boolean: A,true|[A][true]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Blanks_Date_Before()
    // CLAIM: what Evaluate gives for a Date value with blanks around it, and for blanks alone, before a Code value, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num  2024-01-02 ,A', '92029:  2024-01-02 ,A');
        Row(O, 'num 2024-01-02 , A ', '92029: 2024-01-02 , A ');
        Row(O, 'num  ,A', '92029:  ,A');
        Row(O, 'num  "2024-01-02",A', '92029:  "2024-01-02",A');
        Row(O, 'name  2024-01-02 ,A', 'ERK Date Code:  2024-01-02 ,A');
        Row(O, 'name 2024-01-02 , A ', 'ERK Date Code: 2024-01-02 , A ');
        Row(O, 'name  ,A', 'ERK Date Code:  ,A');
        Row(O, 'name  "2024-01-02",A', 'ERK Date Code:  "2024-01-02",A');
        O.Expect('num  2024-01-02 ,A', 'used=Yes|ERK Date Code: 01/02/24,A|ERK Date Code: 2024-01-02,A|92029|[2024-01-02][A]|: prior=Yes|ERK Date Code: 01/02/24,A stmt=ok|ERK Date Code: 01/02/24,A xml=Yes|ERK Date Code: 01/02/24,A|ERK Date Code: 2024-01-02,A|[2024-01-02][A]|:');
        O.Expect('num 2024-01-02 , A ', 'used=Yes|ERK Date Code: 01/02/24,A|ERK Date Code: 2024-01-02,A|92029|[2024-01-02][A]|: prior=Yes|ERK Date Code: 01/02/24,A stmt=ok|ERK Date Code: 01/02/24,A xml=Yes|ERK Date Code: 01/02/24,A|ERK Date Code: 2024-01-02,A|[2024-01-02][A]|:');
        O.Expect('num  ,A', 'used=Yes|ERK Date Code: "",A|ERK Date Code: "",A|92029|[][A]|: prior=Yes|ERK Date Code: "",A stmt=ok|ERK Date Code: "",A xml=Yes|ERK Date Code: "",A|ERK Date Code: "",A|[][A]|:');
        O.Expect('num  "2024-01-02",A', 'used=Yes|ERK Date Code: 01/02/24,A|ERK Date Code: 2024-01-02,A|92029|[2024-01-02][A]|: prior=Yes|ERK Date Code: 01/02/24,A stmt=ok|ERK Date Code: 01/02/24,A xml=Yes|ERK Date Code: 01/02/24,A|ERK Date Code: 2024-01-02,A|[2024-01-02][A]|:');
        O.Expect('name  2024-01-02 ,A', 'used=Yes|ERK Date Code: 01/02/24,A|ERK Date Code: 2024-01-02,A|92029|[2024-01-02][A]|: prior=Yes|ERK Date Code: 01/02/24,A stmt=ok|ERK Date Code: 01/02/24,A xml=Yes|ERK Date Code: 01/02/24,A|ERK Date Code: 2024-01-02,A|[2024-01-02][A]|:');
        O.Expect('name 2024-01-02 , A ', 'used=Yes|ERK Date Code: 01/02/24,A|ERK Date Code: 2024-01-02,A|92029|[2024-01-02][A]|: prior=Yes|ERK Date Code: 01/02/24,A stmt=ok|ERK Date Code: 01/02/24,A xml=Yes|ERK Date Code: 01/02/24,A|ERK Date Code: 2024-01-02,A|[2024-01-02][A]|:');
        O.Expect('name  ,A', 'used=Yes|ERK Date Code: "",A|ERK Date Code: "",A|92029|[][A]|: prior=Yes|ERK Date Code: "",A stmt=ok|ERK Date Code: "",A xml=Yes|ERK Date Code: "",A|ERK Date Code: "",A|[][A]|:');
        O.Expect('name  "2024-01-02",A', 'used=Yes|ERK Date Code: 01/02/24,A|ERK Date Code: 2024-01-02,A|92029|[2024-01-02][A]|: prior=Yes|ERK Date Code: 01/02/24,A stmt=ok|ERK Date Code: 01/02/24,A xml=Yes|ERK Date Code: 01/02/24,A|ERK Date Code: 2024-01-02,A|[2024-01-02][A]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Blanks_Date_After()
    // CLAIM: what Evaluate gives for a Date value with blanks around it, and for blanks alone, after a Code value, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num A, 2024-01-02 ', '92040: A, 2024-01-02 ');
        Row(O, 'num  A ,2024-01-02', '92040:  A ,2024-01-02');
        Row(O, 'num A, ', '92040: A, ');
        Row(O, 'num A, "2024-01-02"', '92040: A, "2024-01-02"');
        Row(O, 'name A, 2024-01-02 ', 'ERK Code Date: A, 2024-01-02 ');
        Row(O, 'name  A ,2024-01-02', 'ERK Code Date:  A ,2024-01-02');
        Row(O, 'name A, ', 'ERK Code Date: A, ');
        Row(O, 'name A, "2024-01-02"', 'ERK Code Date: A, "2024-01-02"');
        O.Expect('num A, 2024-01-02 ', 'used=Yes|ERK Code Date: A,01/02/24|ERK Code Date: A,2024-01-02|92040|[A][2024-01-02]|: prior=Yes|ERK Code Date: A,01/02/24 stmt=ok|ERK Code Date: A,01/02/24 xml=Yes|ERK Code Date: A,01/02/24|ERK Code Date: A,2024-01-02|[A][2024-01-02]|:');
        O.Expect('num  A ,2024-01-02', 'used=Yes|ERK Code Date: A,01/02/24|ERK Code Date: A,2024-01-02|92040|[A][2024-01-02]|: prior=Yes|ERK Code Date: A,01/02/24 stmt=ok|ERK Code Date: A,01/02/24 xml=Yes|ERK Code Date: A,01/02/24|ERK Code Date: A,2024-01-02|[A][2024-01-02]|:');
        O.Expect('num A, ', 'used=Yes|ERK Code Date: A,""|ERK Code Date: A,""|92040|[A][]|: prior=Yes|ERK Code Date: A,"" stmt=ok|ERK Code Date: A,"" xml=Yes|ERK Code Date: A,""|ERK Code Date: A,""|[A][]|:');
        O.Expect('num A, "2024-01-02"', 'used=Yes|ERK Code Date: A,01/02/24|ERK Code Date: A,2024-01-02|92040|[A][2024-01-02]|: prior=Yes|ERK Code Date: A,01/02/24 stmt=ok|ERK Code Date: A,01/02/24 xml=Yes|ERK Code Date: A,01/02/24|ERK Code Date: A,2024-01-02|[A][2024-01-02]|:');
        O.Expect('name A, 2024-01-02 ', 'used=Yes|ERK Code Date: A,01/02/24|ERK Code Date: A,2024-01-02|92040|[A][2024-01-02]|: prior=Yes|ERK Code Date: A,01/02/24 stmt=ok|ERK Code Date: A,01/02/24 xml=Yes|ERK Code Date: A,01/02/24|ERK Code Date: A,2024-01-02|[A][2024-01-02]|:');
        O.Expect('name  A ,2024-01-02', 'used=Yes|ERK Code Date: A,01/02/24|ERK Code Date: A,2024-01-02|92040|[A][2024-01-02]|: prior=Yes|ERK Code Date: A,01/02/24 stmt=ok|ERK Code Date: A,01/02/24 xml=Yes|ERK Code Date: A,01/02/24|ERK Code Date: A,2024-01-02|[A][2024-01-02]|:');
        O.Expect('name A, ', 'used=Yes|ERK Code Date: A,""|ERK Code Date: A,""|92040|[A][]|: prior=Yes|ERK Code Date: A,"" stmt=ok|ERK Code Date: A,"" xml=Yes|ERK Code Date: A,""|ERK Code Date: A,""|[A][]|:');
        O.Expect('name A, "2024-01-02"', 'used=Yes|ERK Code Date: A,01/02/24|ERK Code Date: A,2024-01-02|92040|[A][2024-01-02]|: prior=Yes|ERK Code Date: A,01/02/24 stmt=ok|ERK Code Date: A,01/02/24 xml=Yes|ERK Code Date: A,01/02/24|ERK Code Date: A,2024-01-02|[A][2024-01-02]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Blanks_Time_Before()
    // CLAIM: what Evaluate gives for a Time value with blanks around it, and for blanks alone, before a Code value, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num  10:00:00 ,A', '92030:  10:00:00 ,A');
        Row(O, 'num 10:00:00 , A ', '92030: 10:00:00 , A ');
        Row(O, 'num  ,A', '92030:  ,A');
        Row(O, 'num  "10:00:00",A', '92030:  "10:00:00",A');
        Row(O, 'name  10:00:00 ,A', 'ERK Time Code:  10:00:00 ,A');
        Row(O, 'name 10:00:00 , A ', 'ERK Time Code: 10:00:00 , A ');
        Row(O, 'name  ,A', 'ERK Time Code:  ,A');
        Row(O, 'name  "10:00:00",A', 'ERK Time Code:  "10:00:00",A');
        O.Expect('num  10:00:00 ,A', 'used=Yes|ERK Time Code: 10:00:00 AM,A|ERK Time Code: 10:00:00,A|92030|[10:00:00][A]|: prior=Yes|ERK Time Code: 10:00:00 AM,A stmt=ok|ERK Time Code: 10:00:00 AM,A xml=Yes|ERK Time Code: 10:00:00 AM,A|ERK Time Code: 10:00:00,A|[10:00:00][A]|:');
        O.Expect('num 10:00:00 , A ', 'used=Yes|ERK Time Code: 10:00:00 AM,A|ERK Time Code: 10:00:00,A|92030|[10:00:00][A]|: prior=Yes|ERK Time Code: 10:00:00 AM,A stmt=ok|ERK Time Code: 10:00:00 AM,A xml=Yes|ERK Time Code: 10:00:00 AM,A|ERK Time Code: 10:00:00,A|[10:00:00][A]|:');
        O.Expect('num  ,A', 'used=Yes|ERK Time Code: "",A|ERK Time Code: "",A|92030|[][A]|: prior=Yes|ERK Time Code: "",A stmt=ok|ERK Time Code: "",A xml=Yes|ERK Time Code: "",A|ERK Time Code: "",A|[][A]|:');
        O.Expect('num  "10:00:00",A', 'used=Yes|ERK Time Code: 10:00:00 AM,A|ERK Time Code: 10:00:00,A|92030|[10:00:00][A]|: prior=Yes|ERK Time Code: 10:00:00 AM,A stmt=ok|ERK Time Code: 10:00:00 AM,A xml=Yes|ERK Time Code: 10:00:00 AM,A|ERK Time Code: 10:00:00,A|[10:00:00][A]|:');
        O.Expect('name  10:00:00 ,A', 'used=Yes|ERK Time Code: 10:00:00 AM,A|ERK Time Code: 10:00:00,A|92030|[10:00:00][A]|: prior=Yes|ERK Time Code: 10:00:00 AM,A stmt=ok|ERK Time Code: 10:00:00 AM,A xml=Yes|ERK Time Code: 10:00:00 AM,A|ERK Time Code: 10:00:00,A|[10:00:00][A]|:');
        O.Expect('name 10:00:00 , A ', 'used=Yes|ERK Time Code: 10:00:00 AM,A|ERK Time Code: 10:00:00,A|92030|[10:00:00][A]|: prior=Yes|ERK Time Code: 10:00:00 AM,A stmt=ok|ERK Time Code: 10:00:00 AM,A xml=Yes|ERK Time Code: 10:00:00 AM,A|ERK Time Code: 10:00:00,A|[10:00:00][A]|:');
        O.Expect('name  ,A', 'used=Yes|ERK Time Code: "",A|ERK Time Code: "",A|92030|[][A]|: prior=Yes|ERK Time Code: "",A stmt=ok|ERK Time Code: "",A xml=Yes|ERK Time Code: "",A|ERK Time Code: "",A|[][A]|:');
        O.Expect('name  "10:00:00",A', 'used=Yes|ERK Time Code: 10:00:00 AM,A|ERK Time Code: 10:00:00,A|92030|[10:00:00][A]|: prior=Yes|ERK Time Code: 10:00:00 AM,A stmt=ok|ERK Time Code: 10:00:00 AM,A xml=Yes|ERK Time Code: 10:00:00 AM,A|ERK Time Code: 10:00:00,A|[10:00:00][A]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Blanks_Time_After()
    // CLAIM: what Evaluate gives for a Time value with blanks around it, and for blanks alone, after a Code value, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num A, 10:00:00 ', '92041: A, 10:00:00 ');
        Row(O, 'num  A ,10:00:00', '92041:  A ,10:00:00');
        Row(O, 'num A, ', '92041: A, ');
        Row(O, 'num A, "10:00:00"', '92041: A, "10:00:00"');
        Row(O, 'name A, 10:00:00 ', 'ERK Code Time: A, 10:00:00 ');
        Row(O, 'name  A ,10:00:00', 'ERK Code Time:  A ,10:00:00');
        Row(O, 'name A, ', 'ERK Code Time: A, ');
        Row(O, 'name A, "10:00:00"', 'ERK Code Time: A, "10:00:00"');
        O.Expect('num A, 10:00:00 ', 'used=Yes|ERK Code Time: A,10:00:00 AM|ERK Code Time: A,10:00:00|92041|[A][10:00:00]|: prior=Yes|ERK Code Time: A,10:00:00 AM stmt=ok|ERK Code Time: A,10:00:00 AM xml=Yes|ERK Code Time: A,10:00:00 AM|ERK Code Time: A,10:00:00|[A][10:00:00]|:');
        O.Expect('num  A ,10:00:00', 'used=Yes|ERK Code Time: A,10:00:00 AM|ERK Code Time: A,10:00:00|92041|[A][10:00:00]|: prior=Yes|ERK Code Time: A,10:00:00 AM stmt=ok|ERK Code Time: A,10:00:00 AM xml=Yes|ERK Code Time: A,10:00:00 AM|ERK Code Time: A,10:00:00|[A][10:00:00]|:');
        O.Expect('num A, ', 'used=Yes|ERK Code Time: A,""|ERK Code Time: A,""|92041|[A][]|: prior=Yes|ERK Code Time: A,"" stmt=ok|ERK Code Time: A,"" xml=Yes|ERK Code Time: A,""|ERK Code Time: A,""|[A][]|:');
        O.Expect('num A, "10:00:00"', 'used=Yes|ERK Code Time: A,10:00:00 AM|ERK Code Time: A,10:00:00|92041|[A][10:00:00]|: prior=Yes|ERK Code Time: A,10:00:00 AM stmt=ok|ERK Code Time: A,10:00:00 AM xml=Yes|ERK Code Time: A,10:00:00 AM|ERK Code Time: A,10:00:00|[A][10:00:00]|:');
        O.Expect('name A, 10:00:00 ', 'used=Yes|ERK Code Time: A,10:00:00 AM|ERK Code Time: A,10:00:00|92041|[A][10:00:00]|: prior=Yes|ERK Code Time: A,10:00:00 AM stmt=ok|ERK Code Time: A,10:00:00 AM xml=Yes|ERK Code Time: A,10:00:00 AM|ERK Code Time: A,10:00:00|[A][10:00:00]|:');
        O.Expect('name  A ,10:00:00', 'used=Yes|ERK Code Time: A,10:00:00 AM|ERK Code Time: A,10:00:00|92041|[A][10:00:00]|: prior=Yes|ERK Code Time: A,10:00:00 AM stmt=ok|ERK Code Time: A,10:00:00 AM xml=Yes|ERK Code Time: A,10:00:00 AM|ERK Code Time: A,10:00:00|[A][10:00:00]|:');
        O.Expect('name A, ', 'used=Yes|ERK Code Time: A,""|ERK Code Time: A,""|92041|[A][]|: prior=Yes|ERK Code Time: A,"" stmt=ok|ERK Code Time: A,"" xml=Yes|ERK Code Time: A,""|ERK Code Time: A,""|[A][]|:');
        O.Expect('name A, "10:00:00"', 'used=Yes|ERK Code Time: A,10:00:00 AM|ERK Code Time: A,10:00:00|92041|[A][10:00:00]|: prior=Yes|ERK Code Time: A,10:00:00 AM stmt=ok|ERK Code Time: A,10:00:00 AM xml=Yes|ERK Code Time: A,10:00:00 AM|ERK Code Time: A,10:00:00|[A][10:00:00]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Blanks_DateTime_Before()
    // CLAIM: what Evaluate gives for a DateTime value with blanks around it, and for blanks alone, before a Code value, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num  2024-01-02T10:00:00Z ,A', '92031:  2024-01-02T10:00:00Z ,A');
        Row(O, 'num 2024-01-02T10:00:00Z , A ', '92031: 2024-01-02T10:00:00Z , A ');
        Row(O, 'num  ,A', '92031:  ,A');
        Row(O, 'num  "2024-01-02T10:00:00Z",A', '92031:  "2024-01-02T10:00:00Z",A');
        Row(O, 'name  2024-01-02T10:00:00Z ,A', 'ERK DateTime Code:  2024-01-02T10:00:00Z ,A');
        Row(O, 'name 2024-01-02T10:00:00Z , A ', 'ERK DateTime Code: 2024-01-02T10:00:00Z , A ');
        Row(O, 'name  ,A', 'ERK DateTime Code:  ,A');
        Row(O, 'name  "2024-01-02T10:00:00Z",A', 'ERK DateTime Code:  "2024-01-02T10:00:00Z",A');
        O.Expect('num  2024-01-02T10:00:00Z ,A', 'used=Yes|ERK DateTime Code: 01/02/24 10:00 AM,A|ERK DateTime Code: 2024-01-02T10:00:00Z,A|92031|[2024-01-02T10:00:00Z][A]|: prior=Yes|ERK DateTime Code: 01/02/24 10:00 AM,A stmt=ok|ERK DateTime Code: 01/02/24 10:00 AM,A xml=Yes|ERK DateTime Code: 01/02/24 10:00 AM,A|ERK DateTime Code: 2024-01-02T10:00:00Z,A|[2024-01-02T10:00:00Z][A]|:');
        O.Expect('num 2024-01-02T10:00:00Z , A ', 'used=Yes|ERK DateTime Code: 01/02/24 10:00 AM,A|ERK DateTime Code: 2024-01-02T10:00:00Z,A|92031|[2024-01-02T10:00:00Z][A]|: prior=Yes|ERK DateTime Code: 01/02/24 10:00 AM,A stmt=ok|ERK DateTime Code: 01/02/24 10:00 AM,A xml=Yes|ERK DateTime Code: 01/02/24 10:00 AM,A|ERK DateTime Code: 2024-01-02T10:00:00Z,A|[2024-01-02T10:00:00Z][A]|:');
        O.Expect('num  ,A', 'used=Yes|ERK DateTime Code: "",A|ERK DateTime Code: "",A|92031|[][A]|: prior=Yes|ERK DateTime Code: "",A stmt=ok|ERK DateTime Code: "",A xml=Yes|ERK DateTime Code: "",A|ERK DateTime Code: "",A|[][A]|:');
        O.Expect('num  "2024-01-02T10:00:00Z",A', 'used=Yes|ERK DateTime Code: 01/02/24 10:00 AM,A|ERK DateTime Code: 2024-01-02T10:00:00Z,A|92031|[2024-01-02T10:00:00Z][A]|: prior=Yes|ERK DateTime Code: 01/02/24 10:00 AM,A stmt=ok|ERK DateTime Code: 01/02/24 10:00 AM,A xml=Yes|ERK DateTime Code: 01/02/24 10:00 AM,A|ERK DateTime Code: 2024-01-02T10:00:00Z,A|[2024-01-02T10:00:00Z][A]|:');
        O.Expect('name  2024-01-02T10:00:00Z ,A', 'used=Yes|ERK DateTime Code: 01/02/24 10:00 AM,A|ERK DateTime Code: 2024-01-02T10:00:00Z,A|92031|[2024-01-02T10:00:00Z][A]|: prior=Yes|ERK DateTime Code: 01/02/24 10:00 AM,A stmt=ok|ERK DateTime Code: 01/02/24 10:00 AM,A xml=Yes|ERK DateTime Code: 01/02/24 10:00 AM,A|ERK DateTime Code: 2024-01-02T10:00:00Z,A|[2024-01-02T10:00:00Z][A]|:');
        O.Expect('name 2024-01-02T10:00:00Z , A ', 'used=Yes|ERK DateTime Code: 01/02/24 10:00 AM,A|ERK DateTime Code: 2024-01-02T10:00:00Z,A|92031|[2024-01-02T10:00:00Z][A]|: prior=Yes|ERK DateTime Code: 01/02/24 10:00 AM,A stmt=ok|ERK DateTime Code: 01/02/24 10:00 AM,A xml=Yes|ERK DateTime Code: 01/02/24 10:00 AM,A|ERK DateTime Code: 2024-01-02T10:00:00Z,A|[2024-01-02T10:00:00Z][A]|:');
        O.Expect('name  ,A', 'used=Yes|ERK DateTime Code: "",A|ERK DateTime Code: "",A|92031|[][A]|: prior=Yes|ERK DateTime Code: "",A stmt=ok|ERK DateTime Code: "",A xml=Yes|ERK DateTime Code: "",A|ERK DateTime Code: "",A|[][A]|:');
        O.Expect('name  "2024-01-02T10:00:00Z",A', 'used=Yes|ERK DateTime Code: 01/02/24 10:00 AM,A|ERK DateTime Code: 2024-01-02T10:00:00Z,A|92031|[2024-01-02T10:00:00Z][A]|: prior=Yes|ERK DateTime Code: 01/02/24 10:00 AM,A stmt=ok|ERK DateTime Code: 01/02/24 10:00 AM,A xml=Yes|ERK DateTime Code: 01/02/24 10:00 AM,A|ERK DateTime Code: 2024-01-02T10:00:00Z,A|[2024-01-02T10:00:00Z][A]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Blanks_DateTime_After()
    // CLAIM: what Evaluate gives for a DateTime value with blanks around it, and for blanks alone, after a Code value, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num A, 2024-01-02T10:00:00Z ', '92042: A, 2024-01-02T10:00:00Z ');
        Row(O, 'num  A ,2024-01-02T10:00:00Z', '92042:  A ,2024-01-02T10:00:00Z');
        Row(O, 'num A, ', '92042: A, ');
        Row(O, 'num A, "2024-01-02T10:00:00Z"', '92042: A, "2024-01-02T10:00:00Z"');
        Row(O, 'name A, 2024-01-02T10:00:00Z ', 'ERK Code DateTime: A, 2024-01-02T10:00:00Z ');
        Row(O, 'name  A ,2024-01-02T10:00:00Z', 'ERK Code DateTime:  A ,2024-01-02T10:00:00Z');
        Row(O, 'name A, ', 'ERK Code DateTime: A, ');
        Row(O, 'name A, "2024-01-02T10:00:00Z"', 'ERK Code DateTime: A, "2024-01-02T10:00:00Z"');
        O.Expect('num A, 2024-01-02T10:00:00Z ', 'used=Yes|ERK Code DateTime: A,01/02/24 10:00 AM|ERK Code DateTime: A,2024-01-02T10:00:00Z|92042|[A][2024-01-02T10:00:00Z]|: prior=Yes|ERK Code DateTime: A,01/02/24 10:00 AM stmt=ok|ERK Code DateTime: A,01/02/24 10:00 AM xml=Yes|ERK Code DateTime: A,01/02/24 10:00 AM|ERK Code DateTime: A,2024-01-02T10:00:00Z|[A][2024-01-02T10:00:00Z]|:');
        O.Expect('num  A ,2024-01-02T10:00:00Z', 'used=Yes|ERK Code DateTime: A,01/02/24 10:00 AM|ERK Code DateTime: A,2024-01-02T10:00:00Z|92042|[A][2024-01-02T10:00:00Z]|: prior=Yes|ERK Code DateTime: A,01/02/24 10:00 AM stmt=ok|ERK Code DateTime: A,01/02/24 10:00 AM xml=Yes|ERK Code DateTime: A,01/02/24 10:00 AM|ERK Code DateTime: A,2024-01-02T10:00:00Z|[A][2024-01-02T10:00:00Z]|:');
        O.Expect('num A, ', 'used=Yes|ERK Code DateTime: A,""|ERK Code DateTime: A,""|92042|[A][]|: prior=Yes|ERK Code DateTime: A,"" stmt=ok|ERK Code DateTime: A,"" xml=Yes|ERK Code DateTime: A,""|ERK Code DateTime: A,""|[A][]|:');
        O.Expect('num A, "2024-01-02T10:00:00Z"', 'used=Yes|ERK Code DateTime: A,01/02/24 10:00 AM|ERK Code DateTime: A,2024-01-02T10:00:00Z|92042|[A][2024-01-02T10:00:00Z]|: prior=Yes|ERK Code DateTime: A,01/02/24 10:00 AM stmt=ok|ERK Code DateTime: A,01/02/24 10:00 AM xml=Yes|ERK Code DateTime: A,01/02/24 10:00 AM|ERK Code DateTime: A,2024-01-02T10:00:00Z|[A][2024-01-02T10:00:00Z]|:');
        O.Expect('name A, 2024-01-02T10:00:00Z ', 'used=Yes|ERK Code DateTime: A,01/02/24 10:00 AM|ERK Code DateTime: A,2024-01-02T10:00:00Z|92042|[A][2024-01-02T10:00:00Z]|: prior=Yes|ERK Code DateTime: A,01/02/24 10:00 AM stmt=ok|ERK Code DateTime: A,01/02/24 10:00 AM xml=Yes|ERK Code DateTime: A,01/02/24 10:00 AM|ERK Code DateTime: A,2024-01-02T10:00:00Z|[A][2024-01-02T10:00:00Z]|:');
        O.Expect('name  A ,2024-01-02T10:00:00Z', 'used=Yes|ERK Code DateTime: A,01/02/24 10:00 AM|ERK Code DateTime: A,2024-01-02T10:00:00Z|92042|[A][2024-01-02T10:00:00Z]|: prior=Yes|ERK Code DateTime: A,01/02/24 10:00 AM stmt=ok|ERK Code DateTime: A,01/02/24 10:00 AM xml=Yes|ERK Code DateTime: A,01/02/24 10:00 AM|ERK Code DateTime: A,2024-01-02T10:00:00Z|[A][2024-01-02T10:00:00Z]|:');
        O.Expect('name A, ', 'used=Yes|ERK Code DateTime: A,""|ERK Code DateTime: A,""|92042|[A][]|: prior=Yes|ERK Code DateTime: A,"" stmt=ok|ERK Code DateTime: A,"" xml=Yes|ERK Code DateTime: A,""|ERK Code DateTime: A,""|[A][]|:');
        O.Expect('name A, "2024-01-02T10:00:00Z"', 'used=Yes|ERK Code DateTime: A,01/02/24 10:00 AM|ERK Code DateTime: A,2024-01-02T10:00:00Z|92042|[A][2024-01-02T10:00:00Z]|: prior=Yes|ERK Code DateTime: A,01/02/24 10:00 AM stmt=ok|ERK Code DateTime: A,01/02/24 10:00 AM xml=Yes|ERK Code DateTime: A,01/02/24 10:00 AM|ERK Code DateTime: A,2024-01-02T10:00:00Z|[A][2024-01-02T10:00:00Z]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Blanks_Guid_Before()
    // CLAIM: what Evaluate gives for a Guid value with blanks around it, and for blanks alone, before a Code value, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num  {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} ,A', '92032:  {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} ,A');
        Row(O, 'num {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} , A ', '92032: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} , A ');
        Row(O, 'num  ,A', '92032:  ,A');
        Row(O, 'num  "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}",A', '92032:  "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}",A');
        Row(O, 'name  {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} ,A', 'ERK Guid Code:  {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} ,A');
        Row(O, 'name {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} , A ', 'ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} , A ');
        Row(O, 'name  ,A', 'ERK Guid Code:  ,A');
        Row(O, 'name  "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}",A', 'ERK Guid Code:  "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}",A');
        O.Expect('num  {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} ,A', 'used=Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|92032|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][A]|: prior=Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A stmt=ok|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A xml=Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][A]|:');
        O.Expect('num {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} , A ', 'used=Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|92032|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][A]|: prior=Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A stmt=ok|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A xml=Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][A]|:');
        O.Expect('num  ,A', 'used=No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. xml=No||||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('num  "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}",A', 'used=Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|92032|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][A]|: prior=Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A stmt=ok|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A xml=Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][A]|:');
        O.Expect('name  {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} ,A', 'used=Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|92032|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][A]|: prior=Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A stmt=ok|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A xml=Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][A]|:');
        O.Expect('name {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} , A ', 'used=Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|92032|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][A]|: prior=Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A stmt=ok|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A xml=Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][A]|:');
        O.Expect('name  ,A', 'used=No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. xml=No||||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('name  "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}",A', 'used=Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|92032|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][A]|: prior=Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A stmt=ok|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A xml=Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][A]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Blanks_Guid_After()
    // CLAIM: what Evaluate gives for a Guid value with blanks around it, and for blanks alone, after a Code value, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num A, {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} ', '92043: A, {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} ');
        Row(O, 'num  A ,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}', '92043:  A ,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}');
        Row(O, 'num A, ', '92043: A, ');
        Row(O, 'num A, "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}"', '92043: A, "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}"');
        Row(O, 'name A, {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} ', 'ERK Code Guid: A, {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} ');
        Row(O, 'name  A ,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}', 'ERK Code Guid:  A ,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}');
        Row(O, 'name A, ', 'ERK Code Guid: A, ');
        Row(O, 'name A, "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}"', 'ERK Code Guid: A, "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}"');
        O.Expect('num A, {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} ', 'used=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92043|[A][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: prior=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[A][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|:');
        O.Expect('num  A ,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}', 'used=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92043|[A][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: prior=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[A][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|:');
        O.Expect('num A, ', 'used=No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. xml=No||||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('num A, "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}"', 'used=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92043|[A][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: prior=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[A][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|:');
        O.Expect('name A, {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} ', 'used=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92043|[A][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: prior=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[A][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|:');
        O.Expect('name  A ,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}', 'used=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92043|[A][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: prior=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[A][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|:');
        O.Expect('name A, ', 'used=No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. xml=No||||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('name A, "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}"', 'used=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92043|[A][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: prior=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[A][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_EnumCodeInteger_Values()
    // CLAIM: what Evaluate gives for all values, quoted values and fewer values than fields, for a key of the fields Enum, Code, Integer, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num Beta,A,5', '92061: Beta,A,5');
        Row(O, 'num "Beta","A","5"', '92061: "Beta","A","5"');
        Row(O, 'num Beta', '92061: Beta');
        Row(O, 'num Beta,A', '92061: Beta,A');
        Row(O, 'name Beta,A,5', 'ERK Enum Code Integer: Beta,A,5');
        Row(O, 'name "Beta","A","5"', 'ERK Enum Code Integer: "Beta","A","5"');
        Row(O, 'name Beta', 'ERK Enum Code Integer: Beta');
        Row(O, 'name Beta,A', 'ERK Enum Code Integer: Beta,A');
        O.Expect('num Beta,A,5', 'used=Yes|ERK Enum Code Integer: Beta,A,5|ERK Enum Code Integer: 1,A,5|92061|[1][A][5]|: prior=Yes|ERK Enum Code Integer: Beta,A,5 stmt=ok|ERK Enum Code Integer: Beta,A,5 xml=Yes|ERK Enum Code Integer: Beta,A,5|ERK Enum Code Integer: 1,A,5|[1][A][5]|:');
        O.Expect('num "Beta","A","5"', 'used=Yes|ERK Enum Code Integer: Beta,A,5|ERK Enum Code Integer: 1,A,5|92061|[1][A][5]|: prior=Yes|ERK Enum Code Integer: Beta,A,5 stmt=ok|ERK Enum Code Integer: Beta,A,5 xml=Yes|ERK Enum Code Integer: Beta,A,5|ERK Enum Code Integer: 1,A,5|[1][A][5]|:');
        O.Expect('num Beta', 'used=Yes|ERK Enum Code Integer: Beta|ERK Enum Code Integer: 1|92061|[1][][0]|: prior=Yes|ERK Enum Code Integer: Beta stmt=ok|ERK Enum Code Integer: Beta xml=Yes|ERK Enum Code Integer: Beta|ERK Enum Code Integer: 1|[1][][0]|:');
        O.Expect('num Beta,A', 'used=Yes|ERK Enum Code Integer: Beta,A|ERK Enum Code Integer: 1,A|92061|[1][A][0]|: prior=Yes|ERK Enum Code Integer: Beta,A stmt=ok|ERK Enum Code Integer: Beta,A xml=Yes|ERK Enum Code Integer: Beta,A|ERK Enum Code Integer: 1,A|[1][A][0]|:');
        O.Expect('name Beta,A,5', 'used=Yes|ERK Enum Code Integer: Beta,A,5|ERK Enum Code Integer: 1,A,5|92061|[1][A][5]|: prior=Yes|ERK Enum Code Integer: Beta,A,5 stmt=ok|ERK Enum Code Integer: Beta,A,5 xml=Yes|ERK Enum Code Integer: Beta,A,5|ERK Enum Code Integer: 1,A,5|[1][A][5]|:');
        O.Expect('name "Beta","A","5"', 'used=Yes|ERK Enum Code Integer: Beta,A,5|ERK Enum Code Integer: 1,A,5|92061|[1][A][5]|: prior=Yes|ERK Enum Code Integer: Beta,A,5 stmt=ok|ERK Enum Code Integer: Beta,A,5 xml=Yes|ERK Enum Code Integer: Beta,A,5|ERK Enum Code Integer: 1,A,5|[1][A][5]|:');
        O.Expect('name Beta', 'used=Yes|ERK Enum Code Integer: Beta|ERK Enum Code Integer: 1|92061|[1][][0]|: prior=Yes|ERK Enum Code Integer: Beta stmt=ok|ERK Enum Code Integer: Beta xml=Yes|ERK Enum Code Integer: Beta|ERK Enum Code Integer: 1|[1][][0]|:');
        O.Expect('name Beta,A', 'used=Yes|ERK Enum Code Integer: Beta,A|ERK Enum Code Integer: 1,A|92061|[1][A][0]|: prior=Yes|ERK Enum Code Integer: Beta,A stmt=ok|ERK Enum Code Integer: Beta,A xml=Yes|ERK Enum Code Integer: Beta,A|ERK Enum Code Integer: 1,A|[1][A][0]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_EnumCodeInteger_EmptyValues()
    // CLAIM: what Evaluate gives for an empty value in each place, not quoted and quoted, for a key of the fields Enum, Code, Integer, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num ,A,5', '92061: ,A,5');
        Row(O, 'num Beta,,5', '92061: Beta,,5');
        Row(O, 'num Beta,A,', '92061: Beta,A,');
        Row(O, 'num ,,', '92061: ,,');
        Row(O, 'num "",A,5', '92061: "",A,5');
        Row(O, 'num Beta,"",5', '92061: Beta,"",5');
        Row(O, 'num Beta,A,""', '92061: Beta,A,""');
        Row(O, 'name ,A,5', 'ERK Enum Code Integer: ,A,5');
        Row(O, 'name Beta,,5', 'ERK Enum Code Integer: Beta,,5');
        Row(O, 'name Beta,A,', 'ERK Enum Code Integer: Beta,A,');
        Row(O, 'name ,,', 'ERK Enum Code Integer: ,,');
        Row(O, 'name "",A,5', 'ERK Enum Code Integer: "",A,5');
        Row(O, 'name Beta,"",5', 'ERK Enum Code Integer: Beta,"",5');
        Row(O, 'name Beta,A,""', 'ERK Enum Code Integer: Beta,A,""');
        O.Expect('num ,A,5', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num Beta,,5', 'used=Yes|ERK Enum Code Integer: Beta,"",5|ERK Enum Code Integer: 1,"",5|92061|[1][][5]|: prior=Yes|ERK Enum Code Integer: Beta,"",5 stmt=ok|ERK Enum Code Integer: Beta,"",5 xml=Yes|ERK Enum Code Integer: Beta,"",5|ERK Enum Code Integer: 1,"",5|[1][][5]|:');
        O.Expect('num Beta,A,', 'used=Yes|ERK Enum Code Integer: Beta,A|ERK Enum Code Integer: 1,A|92061|[1][A][0]|: prior=Yes|ERK Enum Code Integer: Beta,A stmt=ok|ERK Enum Code Integer: Beta,A xml=Yes|ERK Enum Code Integer: Beta,A|ERK Enum Code Integer: 1,A|[1][A][0]|:');
        O.Expect('num ,,', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num "",A,5', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num Beta,"",5', 'used=Yes|ERK Enum Code Integer: Beta,"",5|ERK Enum Code Integer: 1,"",5|92061|[1][][5]|: prior=Yes|ERK Enum Code Integer: Beta,"",5 stmt=ok|ERK Enum Code Integer: Beta,"",5 xml=Yes|ERK Enum Code Integer: Beta,"",5|ERK Enum Code Integer: 1,"",5|[1][][5]|:');
        O.Expect('num Beta,A,""', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name ,A,5', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name Beta,,5', 'used=Yes|ERK Enum Code Integer: Beta,"",5|ERK Enum Code Integer: 1,"",5|92061|[1][][5]|: prior=Yes|ERK Enum Code Integer: Beta,"",5 stmt=ok|ERK Enum Code Integer: Beta,"",5 xml=Yes|ERK Enum Code Integer: Beta,"",5|ERK Enum Code Integer: 1,"",5|[1][][5]|:');
        O.Expect('name Beta,A,', 'used=Yes|ERK Enum Code Integer: Beta,A|ERK Enum Code Integer: 1,A|92061|[1][A][0]|: prior=Yes|ERK Enum Code Integer: Beta,A stmt=ok|ERK Enum Code Integer: Beta,A xml=Yes|ERK Enum Code Integer: Beta,A|ERK Enum Code Integer: 1,A|[1][A][0]|:');
        O.Expect('name ,,', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name "",A,5', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name Beta,"",5', 'used=Yes|ERK Enum Code Integer: Beta,"",5|ERK Enum Code Integer: 1,"",5|92061|[1][][5]|: prior=Yes|ERK Enum Code Integer: Beta,"",5 stmt=ok|ERK Enum Code Integer: Beta,"",5 xml=Yes|ERK Enum Code Integer: Beta,"",5|ERK Enum Code Integer: 1,"",5|[1][][5]|:');
        O.Expect('name Beta,A,""', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Verify();
    end;

    [Test]
    procedure RecordId_EnumCodeInteger_Rejected()
    // CLAIM: what Evaluate gives for one value too many, a value that is none of its type in each place, an open quote and characters after a quote, for a key of the fields Enum, Code, Integer, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num Beta,A,5,B', '92061: Beta,A,5,B');
        Row(O, 'num Beta,A,5,', '92061: Beta,A,5,');
        Row(O, 'num abc,A,5', '92061: abc,A,5');
        Row(O, 'num Beta,abc,5', '92061: Beta,abc,5');
        Row(O, 'num Beta,A,abc', '92061: Beta,A,abc');
        Row(O, 'num Beta,A,"5', '92061: Beta,A,"5');
        Row(O, 'num Beta,A,"5"x', '92061: Beta,A,"5"x');
        Row(O, 'num "Beta,A,5', '92061: "Beta,A,5');
        Row(O, 'name Beta,A,5,B', 'ERK Enum Code Integer: Beta,A,5,B');
        Row(O, 'name Beta,A,5,', 'ERK Enum Code Integer: Beta,A,5,');
        Row(O, 'name abc,A,5', 'ERK Enum Code Integer: abc,A,5');
        Row(O, 'name Beta,abc,5', 'ERK Enum Code Integer: Beta,abc,5');
        Row(O, 'name Beta,A,abc', 'ERK Enum Code Integer: Beta,A,abc');
        Row(O, 'name Beta,A,"5', 'ERK Enum Code Integer: Beta,A,"5');
        Row(O, 'name Beta,A,"5"x', 'ERK Enum Code Integer: Beta,A,"5"x');
        Row(O, 'name "Beta,A,5', 'ERK Enum Code Integer: "Beta,A,5');
        O.Expect('num Beta,A,5,B', 'used=No|||0||Evaluate:The value "92061: Beta,A,5,B" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "92061: Beta,A,5,B" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "92061: Beta,A,5,B" can''t be evaluated into type RecordID.');
        O.Expect('num Beta,A,5,', 'used=Yes|ERK Enum Code Integer: Beta,A,5|ERK Enum Code Integer: 1,A,5|92061|[1][A][5]|: prior=Yes|ERK Enum Code Integer: Beta,A,5 stmt=ok|ERK Enum Code Integer: Beta,A,5 xml=Yes|ERK Enum Code Integer: Beta,A,5|ERK Enum Code Integer: 1,A,5|[1][A][5]|:');
        O.Expect('num abc,A,5', 'used=No|||0||InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num Beta,abc,5', 'used=Yes|ERK Enum Code Integer: Beta,ABC,5|ERK Enum Code Integer: 1,ABC,5|92061|[1][ABC][5]|: prior=Yes|ERK Enum Code Integer: Beta,ABC,5 stmt=ok|ERK Enum Code Integer: Beta,ABC,5 xml=Yes|ERK Enum Code Integer: Beta,ABC,5|ERK Enum Code Integer: 1,ABC,5|[1][ABC][5]|:');
        O.Expect('num Beta,A,abc', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Integer.');
        O.Expect('num Beta,A,"5', 'used=No|||0||Evaluate:The value "92061: Beta,A,"5" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "92061: Beta,A,"5" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "92061: Beta,A,"5" can''t be evaluated into type RecordID.');
        O.Expect('num Beta,A,"5"x', 'used=No|||0||Evaluate:The value "92061: Beta,A,"5"x" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "92061: Beta,A,"5"x" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "92061: Beta,A,"5"x" can''t be evaluated into type RecordID.');
        O.Expect('num "Beta,A,5', 'used=No|||0||Evaluate:The value "92061: "Beta,A,5" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "92061: "Beta,A,5" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "92061: "Beta,A,5" can''t be evaluated into type RecordID.');
        O.Expect('name Beta,A,5,B', 'used=No|||0||Evaluate:The value "ERK Enum Code Integer: Beta,A,5,B" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "ERK Enum Code Integer: Beta,A,5,B" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "ERK Enum Code Integer: Beta,A,5,B" can''t be evaluated into type RecordID.');
        O.Expect('name Beta,A,5,', 'used=Yes|ERK Enum Code Integer: Beta,A,5|ERK Enum Code Integer: 1,A,5|92061|[1][A][5]|: prior=Yes|ERK Enum Code Integer: Beta,A,5 stmt=ok|ERK Enum Code Integer: Beta,A,5 xml=Yes|ERK Enum Code Integer: Beta,A,5|ERK Enum Code Integer: 1,A,5|[1][A][5]|:');
        O.Expect('name abc,A,5', 'used=No|||0||InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name Beta,abc,5', 'used=Yes|ERK Enum Code Integer: Beta,ABC,5|ERK Enum Code Integer: 1,ABC,5|92061|[1][ABC][5]|: prior=Yes|ERK Enum Code Integer: Beta,ABC,5 stmt=ok|ERK Enum Code Integer: Beta,ABC,5 xml=Yes|ERK Enum Code Integer: Beta,ABC,5|ERK Enum Code Integer: 1,ABC,5|[1][ABC][5]|:');
        O.Expect('name Beta,A,abc', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Integer.');
        O.Expect('name Beta,A,"5', 'used=No|||0||Evaluate:The value "ERK Enum Code Integer: Beta,A,"5" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "ERK Enum Code Integer: Beta,A,"5" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "ERK Enum Code Integer: Beta,A,"5" can''t be evaluated into type RecordID.');
        O.Expect('name Beta,A,"5"x', 'used=No|||0||Evaluate:The value "ERK Enum Code Integer: Beta,A,"5"x" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "ERK Enum Code Integer: Beta,A,"5"x" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "ERK Enum Code Integer: Beta,A,"5"x" can''t be evaluated into type RecordID.');
        O.Expect('name "Beta,A,5', 'used=No|||0||Evaluate:The value "ERK Enum Code Integer: "Beta,A,5" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "ERK Enum Code Integer: "Beta,A,5" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "ERK Enum Code Integer: "Beta,A,5" can''t be evaluated into type RecordID.');
        O.Verify();
    end;

    [Test]
    procedure RecordId_EnumCodeInteger_Blanks()
    // CLAIM: what Evaluate gives for blanks around every value and blanks alone in each place, for a key of the fields Enum, Code, Integer, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num  Beta , A , 5 ', '92061:  Beta , A , 5 ');
        Row(O, 'num  ,A,5', '92061:  ,A,5');
        Row(O, 'num Beta, ,5', '92061: Beta, ,5');
        Row(O, 'num Beta,A, ', '92061: Beta,A, ');
        Row(O, 'num  "Beta", "A", "5"', '92061:  "Beta", "A", "5"');
        Row(O, 'name  Beta , A , 5 ', 'ERK Enum Code Integer:  Beta , A , 5 ');
        Row(O, 'name  ,A,5', 'ERK Enum Code Integer:  ,A,5');
        Row(O, 'name Beta, ,5', 'ERK Enum Code Integer: Beta, ,5');
        Row(O, 'name Beta,A, ', 'ERK Enum Code Integer: Beta,A, ');
        Row(O, 'name  "Beta", "A", "5"', 'ERK Enum Code Integer:  "Beta", "A", "5"');
        O.Expect('num  Beta , A , 5 ', 'used=Yes|ERK Enum Code Integer: Beta,A,5|ERK Enum Code Integer: 1,A,5|92061|[1][A][5]|: prior=Yes|ERK Enum Code Integer: Beta,A,5 stmt=ok|ERK Enum Code Integer: Beta,A,5 xml=Yes|ERK Enum Code Integer: Beta,A,5|ERK Enum Code Integer: 1,A,5|[1][A][5]|:');
        O.Expect('num  ,A,5', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num Beta, ,5', 'used=Yes|ERK Enum Code Integer: Beta,"",5|ERK Enum Code Integer: 1,"",5|92061|[1][][5]|: prior=Yes|ERK Enum Code Integer: Beta,"",5 stmt=ok|ERK Enum Code Integer: Beta,"",5 xml=Yes|ERK Enum Code Integer: Beta,"",5|ERK Enum Code Integer: 1,"",5|[1][][5]|:');
        O.Expect('num Beta,A, ', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num  "Beta", "A", "5"', 'used=Yes|ERK Enum Code Integer: Beta,A,5|ERK Enum Code Integer: 1,A,5|92061|[1][A][5]|: prior=Yes|ERK Enum Code Integer: Beta,A,5 stmt=ok|ERK Enum Code Integer: Beta,A,5 xml=Yes|ERK Enum Code Integer: Beta,A,5|ERK Enum Code Integer: 1,A,5|[1][A][5]|:');
        O.Expect('name  Beta , A , 5 ', 'used=Yes|ERK Enum Code Integer: Beta,A,5|ERK Enum Code Integer: 1,A,5|92061|[1][A][5]|: prior=Yes|ERK Enum Code Integer: Beta,A,5 stmt=ok|ERK Enum Code Integer: Beta,A,5 xml=Yes|ERK Enum Code Integer: Beta,A,5|ERK Enum Code Integer: 1,A,5|[1][A][5]|:');
        O.Expect('name  ,A,5', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name Beta, ,5', 'used=Yes|ERK Enum Code Integer: Beta,"",5|ERK Enum Code Integer: 1,"",5|92061|[1][][5]|: prior=Yes|ERK Enum Code Integer: Beta,"",5 stmt=ok|ERK Enum Code Integer: Beta,"",5 xml=Yes|ERK Enum Code Integer: Beta,"",5|ERK Enum Code Integer: 1,"",5|[1][][5]|:');
        O.Expect('name Beta,A, ', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name  "Beta", "A", "5"', 'used=Yes|ERK Enum Code Integer: Beta,A,5|ERK Enum Code Integer: 1,A,5|92061|[1][A][5]|: prior=Yes|ERK Enum Code Integer: Beta,A,5 stmt=ok|ERK Enum Code Integer: Beta,A,5 xml=Yes|ERK Enum Code Integer: Beta,A,5|ERK Enum Code Integer: 1,A,5|[1][A][5]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_OptionCodeInteger_Values()
    // CLAIM: what Evaluate gives for all values, quoted values and fewer values than fields, for a key of the fields Option, Code, Integer, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num Beta,A,5', '92062: Beta,A,5');
        Row(O, 'num "Beta","A","5"', '92062: "Beta","A","5"');
        Row(O, 'num Beta', '92062: Beta');
        Row(O, 'num Beta,A', '92062: Beta,A');
        Row(O, 'name Beta,A,5', 'ERK Option Code Integer: Beta,A,5');
        Row(O, 'name "Beta","A","5"', 'ERK Option Code Integer: "Beta","A","5"');
        Row(O, 'name Beta', 'ERK Option Code Integer: Beta');
        Row(O, 'name Beta,A', 'ERK Option Code Integer: Beta,A');
        O.Expect('num Beta,A,5', 'used=Yes|ERK Option Code Integer: Beta,A,5|ERK Option Code Integer: 1,A,5|92062|[1][A][5]|: prior=Yes|ERK Option Code Integer: Beta,A,5 stmt=ok|ERK Option Code Integer: Beta,A,5 xml=Yes|ERK Option Code Integer: Beta,A,5|ERK Option Code Integer: 1,A,5|[1][A][5]|:');
        O.Expect('num "Beta","A","5"', 'used=Yes|ERK Option Code Integer: Beta,A,5|ERK Option Code Integer: 1,A,5|92062|[1][A][5]|: prior=Yes|ERK Option Code Integer: Beta,A,5 stmt=ok|ERK Option Code Integer: Beta,A,5 xml=Yes|ERK Option Code Integer: Beta,A,5|ERK Option Code Integer: 1,A,5|[1][A][5]|:');
        O.Expect('num Beta', 'used=Yes|ERK Option Code Integer: Beta|ERK Option Code Integer: 1|92062|[1][][0]|: prior=Yes|ERK Option Code Integer: Beta stmt=ok|ERK Option Code Integer: Beta xml=Yes|ERK Option Code Integer: Beta|ERK Option Code Integer: 1|[1][][0]|:');
        O.Expect('num Beta,A', 'used=Yes|ERK Option Code Integer: Beta,A|ERK Option Code Integer: 1,A|92062|[1][A][0]|: prior=Yes|ERK Option Code Integer: Beta,A stmt=ok|ERK Option Code Integer: Beta,A xml=Yes|ERK Option Code Integer: Beta,A|ERK Option Code Integer: 1,A|[1][A][0]|:');
        O.Expect('name Beta,A,5', 'used=Yes|ERK Option Code Integer: Beta,A,5|ERK Option Code Integer: 1,A,5|92062|[1][A][5]|: prior=Yes|ERK Option Code Integer: Beta,A,5 stmt=ok|ERK Option Code Integer: Beta,A,5 xml=Yes|ERK Option Code Integer: Beta,A,5|ERK Option Code Integer: 1,A,5|[1][A][5]|:');
        O.Expect('name "Beta","A","5"', 'used=Yes|ERK Option Code Integer: Beta,A,5|ERK Option Code Integer: 1,A,5|92062|[1][A][5]|: prior=Yes|ERK Option Code Integer: Beta,A,5 stmt=ok|ERK Option Code Integer: Beta,A,5 xml=Yes|ERK Option Code Integer: Beta,A,5|ERK Option Code Integer: 1,A,5|[1][A][5]|:');
        O.Expect('name Beta', 'used=Yes|ERK Option Code Integer: Beta|ERK Option Code Integer: 1|92062|[1][][0]|: prior=Yes|ERK Option Code Integer: Beta stmt=ok|ERK Option Code Integer: Beta xml=Yes|ERK Option Code Integer: Beta|ERK Option Code Integer: 1|[1][][0]|:');
        O.Expect('name Beta,A', 'used=Yes|ERK Option Code Integer: Beta,A|ERK Option Code Integer: 1,A|92062|[1][A][0]|: prior=Yes|ERK Option Code Integer: Beta,A stmt=ok|ERK Option Code Integer: Beta,A xml=Yes|ERK Option Code Integer: Beta,A|ERK Option Code Integer: 1,A|[1][A][0]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_OptionCodeInteger_EmptyValues()
    // CLAIM: what Evaluate gives for an empty value in each place, not quoted and quoted, for a key of the fields Option, Code, Integer, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num ,A,5', '92062: ,A,5');
        Row(O, 'num Beta,,5', '92062: Beta,,5');
        Row(O, 'num Beta,A,', '92062: Beta,A,');
        Row(O, 'num ,,', '92062: ,,');
        Row(O, 'num "",A,5', '92062: "",A,5');
        Row(O, 'num Beta,"",5', '92062: Beta,"",5');
        Row(O, 'num Beta,A,""', '92062: Beta,A,""');
        Row(O, 'name ,A,5', 'ERK Option Code Integer: ,A,5');
        Row(O, 'name Beta,,5', 'ERK Option Code Integer: Beta,,5');
        Row(O, 'name Beta,A,', 'ERK Option Code Integer: Beta,A,');
        Row(O, 'name ,,', 'ERK Option Code Integer: ,,');
        Row(O, 'name "",A,5', 'ERK Option Code Integer: "",A,5');
        Row(O, 'name Beta,"",5', 'ERK Option Code Integer: Beta,"",5');
        Row(O, 'name Beta,A,""', 'ERK Option Code Integer: Beta,A,""');
        O.Expect('num ,A,5', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num Beta,,5', 'used=Yes|ERK Option Code Integer: Beta,"",5|ERK Option Code Integer: 1,"",5|92062|[1][][5]|: prior=Yes|ERK Option Code Integer: Beta,"",5 stmt=ok|ERK Option Code Integer: Beta,"",5 xml=Yes|ERK Option Code Integer: Beta,"",5|ERK Option Code Integer: 1,"",5|[1][][5]|:');
        O.Expect('num Beta,A,', 'used=Yes|ERK Option Code Integer: Beta,A|ERK Option Code Integer: 1,A|92062|[1][A][0]|: prior=Yes|ERK Option Code Integer: Beta,A stmt=ok|ERK Option Code Integer: Beta,A xml=Yes|ERK Option Code Integer: Beta,A|ERK Option Code Integer: 1,A|[1][A][0]|:');
        O.Expect('num ,,', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num "",A,5', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num Beta,"",5', 'used=Yes|ERK Option Code Integer: Beta,"",5|ERK Option Code Integer: 1,"",5|92062|[1][][5]|: prior=Yes|ERK Option Code Integer: Beta,"",5 stmt=ok|ERK Option Code Integer: Beta,"",5 xml=Yes|ERK Option Code Integer: Beta,"",5|ERK Option Code Integer: 1,"",5|[1][][5]|:');
        O.Expect('num Beta,A,""', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name ,A,5', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name Beta,,5', 'used=Yes|ERK Option Code Integer: Beta,"",5|ERK Option Code Integer: 1,"",5|92062|[1][][5]|: prior=Yes|ERK Option Code Integer: Beta,"",5 stmt=ok|ERK Option Code Integer: Beta,"",5 xml=Yes|ERK Option Code Integer: Beta,"",5|ERK Option Code Integer: 1,"",5|[1][][5]|:');
        O.Expect('name Beta,A,', 'used=Yes|ERK Option Code Integer: Beta,A|ERK Option Code Integer: 1,A|92062|[1][A][0]|: prior=Yes|ERK Option Code Integer: Beta,A stmt=ok|ERK Option Code Integer: Beta,A xml=Yes|ERK Option Code Integer: Beta,A|ERK Option Code Integer: 1,A|[1][A][0]|:');
        O.Expect('name ,,', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name "",A,5', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name Beta,"",5', 'used=Yes|ERK Option Code Integer: Beta,"",5|ERK Option Code Integer: 1,"",5|92062|[1][][5]|: prior=Yes|ERK Option Code Integer: Beta,"",5 stmt=ok|ERK Option Code Integer: Beta,"",5 xml=Yes|ERK Option Code Integer: Beta,"",5|ERK Option Code Integer: 1,"",5|[1][][5]|:');
        O.Expect('name Beta,A,""', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Verify();
    end;

    [Test]
    procedure RecordId_OptionCodeInteger_Rejected()
    // CLAIM: what Evaluate gives for one value too many, a value that is none of its type in each place, an open quote and characters after a quote, for a key of the fields Option, Code, Integer, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num Beta,A,5,B', '92062: Beta,A,5,B');
        Row(O, 'num Beta,A,5,', '92062: Beta,A,5,');
        Row(O, 'num abc,A,5', '92062: abc,A,5');
        Row(O, 'num Beta,abc,5', '92062: Beta,abc,5');
        Row(O, 'num Beta,A,abc', '92062: Beta,A,abc');
        Row(O, 'num Beta,A,"5', '92062: Beta,A,"5');
        Row(O, 'num Beta,A,"5"x', '92062: Beta,A,"5"x');
        Row(O, 'num "Beta,A,5', '92062: "Beta,A,5');
        Row(O, 'name Beta,A,5,B', 'ERK Option Code Integer: Beta,A,5,B');
        Row(O, 'name Beta,A,5,', 'ERK Option Code Integer: Beta,A,5,');
        Row(O, 'name abc,A,5', 'ERK Option Code Integer: abc,A,5');
        Row(O, 'name Beta,abc,5', 'ERK Option Code Integer: Beta,abc,5');
        Row(O, 'name Beta,A,abc', 'ERK Option Code Integer: Beta,A,abc');
        Row(O, 'name Beta,A,"5', 'ERK Option Code Integer: Beta,A,"5');
        Row(O, 'name Beta,A,"5"x', 'ERK Option Code Integer: Beta,A,"5"x');
        Row(O, 'name "Beta,A,5', 'ERK Option Code Integer: "Beta,A,5');
        O.Expect('num Beta,A,5,B', 'used=No|||0||Evaluate:The value "92062: Beta,A,5,B" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "92062: Beta,A,5,B" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "92062: Beta,A,5,B" can''t be evaluated into type RecordID.');
        O.Expect('num Beta,A,5,', 'used=Yes|ERK Option Code Integer: Beta,A,5|ERK Option Code Integer: 1,A,5|92062|[1][A][5]|: prior=Yes|ERK Option Code Integer: Beta,A,5 stmt=ok|ERK Option Code Integer: Beta,A,5 xml=Yes|ERK Option Code Integer: Beta,A,5|ERK Option Code Integer: 1,A,5|[1][A][5]|:');
        O.Expect('num abc,A,5', 'used=No|||0||InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num Beta,abc,5', 'used=Yes|ERK Option Code Integer: Beta,ABC,5|ERK Option Code Integer: 1,ABC,5|92062|[1][ABC][5]|: prior=Yes|ERK Option Code Integer: Beta,ABC,5 stmt=ok|ERK Option Code Integer: Beta,ABC,5 xml=Yes|ERK Option Code Integer: Beta,ABC,5|ERK Option Code Integer: 1,ABC,5|[1][ABC][5]|:');
        O.Expect('num Beta,A,abc', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Integer.');
        O.Expect('num Beta,A,"5', 'used=No|||0||Evaluate:The value "92062: Beta,A,"5" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "92062: Beta,A,"5" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "92062: Beta,A,"5" can''t be evaluated into type RecordID.');
        O.Expect('num Beta,A,"5"x', 'used=No|||0||Evaluate:The value "92062: Beta,A,"5"x" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "92062: Beta,A,"5"x" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "92062: Beta,A,"5"x" can''t be evaluated into type RecordID.');
        O.Expect('num "Beta,A,5', 'used=No|||0||Evaluate:The value "92062: "Beta,A,5" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "92062: "Beta,A,5" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "92062: "Beta,A,5" can''t be evaluated into type RecordID.');
        O.Expect('name Beta,A,5,B', 'used=No|||0||Evaluate:The value "ERK Option Code Integer: Beta,A,5,B" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "ERK Option Code Integer: Beta,A,5,B" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "ERK Option Code Integer: Beta,A,5,B" can''t be evaluated into type RecordID.');
        O.Expect('name Beta,A,5,', 'used=Yes|ERK Option Code Integer: Beta,A,5|ERK Option Code Integer: 1,A,5|92062|[1][A][5]|: prior=Yes|ERK Option Code Integer: Beta,A,5 stmt=ok|ERK Option Code Integer: Beta,A,5 xml=Yes|ERK Option Code Integer: Beta,A,5|ERK Option Code Integer: 1,A,5|[1][A][5]|:');
        O.Expect('name abc,A,5', 'used=No|||0||InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name Beta,abc,5', 'used=Yes|ERK Option Code Integer: Beta,ABC,5|ERK Option Code Integer: 1,ABC,5|92062|[1][ABC][5]|: prior=Yes|ERK Option Code Integer: Beta,ABC,5 stmt=ok|ERK Option Code Integer: Beta,ABC,5 xml=Yes|ERK Option Code Integer: Beta,ABC,5|ERK Option Code Integer: 1,ABC,5|[1][ABC][5]|:');
        O.Expect('name Beta,A,abc', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Integer.');
        O.Expect('name Beta,A,"5', 'used=No|||0||Evaluate:The value "ERK Option Code Integer: Beta,A,"5" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "ERK Option Code Integer: Beta,A,"5" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "ERK Option Code Integer: Beta,A,"5" can''t be evaluated into type RecordID.');
        O.Expect('name Beta,A,"5"x', 'used=No|||0||Evaluate:The value "ERK Option Code Integer: Beta,A,"5"x" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "ERK Option Code Integer: Beta,A,"5"x" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "ERK Option Code Integer: Beta,A,"5"x" can''t be evaluated into type RecordID.');
        O.Expect('name "Beta,A,5', 'used=No|||0||Evaluate:The value "ERK Option Code Integer: "Beta,A,5" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "ERK Option Code Integer: "Beta,A,5" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "ERK Option Code Integer: "Beta,A,5" can''t be evaluated into type RecordID.');
        O.Verify();
    end;

    [Test]
    procedure RecordId_OptionCodeInteger_Blanks()
    // CLAIM: what Evaluate gives for blanks around every value and blanks alone in each place, for a key of the fields Option, Code, Integer, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num  Beta , A , 5 ', '92062:  Beta , A , 5 ');
        Row(O, 'num  ,A,5', '92062:  ,A,5');
        Row(O, 'num Beta, ,5', '92062: Beta, ,5');
        Row(O, 'num Beta,A, ', '92062: Beta,A, ');
        Row(O, 'num  "Beta", "A", "5"', '92062:  "Beta", "A", "5"');
        Row(O, 'name  Beta , A , 5 ', 'ERK Option Code Integer:  Beta , A , 5 ');
        Row(O, 'name  ,A,5', 'ERK Option Code Integer:  ,A,5');
        Row(O, 'name Beta, ,5', 'ERK Option Code Integer: Beta, ,5');
        Row(O, 'name Beta,A, ', 'ERK Option Code Integer: Beta,A, ');
        Row(O, 'name  "Beta", "A", "5"', 'ERK Option Code Integer:  "Beta", "A", "5"');
        O.Expect('num  Beta , A , 5 ', 'used=Yes|ERK Option Code Integer: Beta,A,5|ERK Option Code Integer: 1,A,5|92062|[1][A][5]|: prior=Yes|ERK Option Code Integer: Beta,A,5 stmt=ok|ERK Option Code Integer: Beta,A,5 xml=Yes|ERK Option Code Integer: Beta,A,5|ERK Option Code Integer: 1,A,5|[1][A][5]|:');
        O.Expect('num  ,A,5', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num Beta, ,5', 'used=Yes|ERK Option Code Integer: Beta,"",5|ERK Option Code Integer: 1,"",5|92062|[1][][5]|: prior=Yes|ERK Option Code Integer: Beta,"",5 stmt=ok|ERK Option Code Integer: Beta,"",5 xml=Yes|ERK Option Code Integer: Beta,"",5|ERK Option Code Integer: 1,"",5|[1][][5]|:');
        O.Expect('num Beta,A, ', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num  "Beta", "A", "5"', 'used=Yes|ERK Option Code Integer: Beta,A,5|ERK Option Code Integer: 1,A,5|92062|[1][A][5]|: prior=Yes|ERK Option Code Integer: Beta,A,5 stmt=ok|ERK Option Code Integer: Beta,A,5 xml=Yes|ERK Option Code Integer: Beta,A,5|ERK Option Code Integer: 1,A,5|[1][A][5]|:');
        O.Expect('name  Beta , A , 5 ', 'used=Yes|ERK Option Code Integer: Beta,A,5|ERK Option Code Integer: 1,A,5|92062|[1][A][5]|: prior=Yes|ERK Option Code Integer: Beta,A,5 stmt=ok|ERK Option Code Integer: Beta,A,5 xml=Yes|ERK Option Code Integer: Beta,A,5|ERK Option Code Integer: 1,A,5|[1][A][5]|:');
        O.Expect('name  ,A,5', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name Beta, ,5', 'used=Yes|ERK Option Code Integer: Beta,"",5|ERK Option Code Integer: 1,"",5|92062|[1][][5]|: prior=Yes|ERK Option Code Integer: Beta,"",5 stmt=ok|ERK Option Code Integer: Beta,"",5 xml=Yes|ERK Option Code Integer: Beta,"",5|ERK Option Code Integer: 1,"",5|[1][][5]|:');
        O.Expect('name Beta,A, ', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name  "Beta", "A", "5"', 'used=Yes|ERK Option Code Integer: Beta,A,5|ERK Option Code Integer: 1,A,5|92062|[1][A][5]|: prior=Yes|ERK Option Code Integer: Beta,A,5 stmt=ok|ERK Option Code Integer: Beta,A,5 xml=Yes|ERK Option Code Integer: Beta,A,5|ERK Option Code Integer: 1,A,5|[1][A][5]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_ThreeIntegers_Values()
    // CLAIM: what Evaluate gives for all values, quoted values and fewer values than fields, for a key of the fields Integer, Integer, Integer, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num 5,5,5', '92063: 5,5,5');
        Row(O, 'num "5","5","5"', '92063: "5","5","5"');
        Row(O, 'num 5', '92063: 5');
        Row(O, 'num 5,5', '92063: 5,5');
        Row(O, 'name 5,5,5', 'ERK Three Integers: 5,5,5');
        Row(O, 'name "5","5","5"', 'ERK Three Integers: "5","5","5"');
        Row(O, 'name 5', 'ERK Three Integers: 5');
        Row(O, 'name 5,5', 'ERK Three Integers: 5,5');
        O.Expect('num 5,5,5', 'used=Yes|ERK Three Integers: 5,5,5|ERK Three Integers: 5,5,5|92063|[5][5][5]|: prior=Yes|ERK Three Integers: 5,5,5 stmt=ok|ERK Three Integers: 5,5,5 xml=Yes|ERK Three Integers: 5,5,5|ERK Three Integers: 5,5,5|[5][5][5]|:');
        O.Expect('num "5","5","5"', 'used=Yes|ERK Three Integers: 5,5,5|ERK Three Integers: 5,5,5|92063|[5][5][5]|: prior=Yes|ERK Three Integers: 5,5,5 stmt=ok|ERK Three Integers: 5,5,5 xml=Yes|ERK Three Integers: 5,5,5|ERK Three Integers: 5,5,5|[5][5][5]|:');
        O.Expect('num 5', 'used=Yes|ERK Three Integers: 5|ERK Three Integers: 5|92063|[5][0][0]|: prior=Yes|ERK Three Integers: 5 stmt=ok|ERK Three Integers: 5 xml=Yes|ERK Three Integers: 5|ERK Three Integers: 5|[5][0][0]|:');
        O.Expect('num 5,5', 'used=Yes|ERK Three Integers: 5,5|ERK Three Integers: 5,5|92063|[5][5][0]|: prior=Yes|ERK Three Integers: 5,5 stmt=ok|ERK Three Integers: 5,5 xml=Yes|ERK Three Integers: 5,5|ERK Three Integers: 5,5|[5][5][0]|:');
        O.Expect('name 5,5,5', 'used=Yes|ERK Three Integers: 5,5,5|ERK Three Integers: 5,5,5|92063|[5][5][5]|: prior=Yes|ERK Three Integers: 5,5,5 stmt=ok|ERK Three Integers: 5,5,5 xml=Yes|ERK Three Integers: 5,5,5|ERK Three Integers: 5,5,5|[5][5][5]|:');
        O.Expect('name "5","5","5"', 'used=Yes|ERK Three Integers: 5,5,5|ERK Three Integers: 5,5,5|92063|[5][5][5]|: prior=Yes|ERK Three Integers: 5,5,5 stmt=ok|ERK Three Integers: 5,5,5 xml=Yes|ERK Three Integers: 5,5,5|ERK Three Integers: 5,5,5|[5][5][5]|:');
        O.Expect('name 5', 'used=Yes|ERK Three Integers: 5|ERK Three Integers: 5|92063|[5][0][0]|: prior=Yes|ERK Three Integers: 5 stmt=ok|ERK Three Integers: 5 xml=Yes|ERK Three Integers: 5|ERK Three Integers: 5|[5][0][0]|:');
        O.Expect('name 5,5', 'used=Yes|ERK Three Integers: 5,5|ERK Three Integers: 5,5|92063|[5][5][0]|: prior=Yes|ERK Three Integers: 5,5 stmt=ok|ERK Three Integers: 5,5 xml=Yes|ERK Three Integers: 5,5|ERK Three Integers: 5,5|[5][5][0]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_ThreeIntegers_EmptyValues()
    // CLAIM: what Evaluate gives for an empty value in each place, not quoted and quoted, for a key of the fields Integer, Integer, Integer, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num ,5,5', '92063: ,5,5');
        Row(O, 'num 5,,5', '92063: 5,,5');
        Row(O, 'num 5,5,', '92063: 5,5,');
        Row(O, 'num ,,', '92063: ,,');
        Row(O, 'num "",5,5', '92063: "",5,5');
        Row(O, 'num 5,"",5', '92063: 5,"",5');
        Row(O, 'num 5,5,""', '92063: 5,5,""');
        Row(O, 'name ,5,5', 'ERK Three Integers: ,5,5');
        Row(O, 'name 5,,5', 'ERK Three Integers: 5,,5');
        Row(O, 'name 5,5,', 'ERK Three Integers: 5,5,');
        Row(O, 'name ,,', 'ERK Three Integers: ,,');
        Row(O, 'name "",5,5', 'ERK Three Integers: "",5,5');
        Row(O, 'name 5,"",5', 'ERK Three Integers: 5,"",5');
        Row(O, 'name 5,5,""', 'ERK Three Integers: 5,5,""');
        O.Expect('num ,5,5', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num 5,,5', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num 5,5,', 'used=Yes|ERK Three Integers: 5,5|ERK Three Integers: 5,5|92063|[5][5][0]|: prior=Yes|ERK Three Integers: 5,5 stmt=ok|ERK Three Integers: 5,5 xml=Yes|ERK Three Integers: 5,5|ERK Three Integers: 5,5|[5][5][0]|:');
        O.Expect('num ,,', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num "",5,5', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num 5,"",5', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num 5,5,""', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name ,5,5', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name 5,,5', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name 5,5,', 'used=Yes|ERK Three Integers: 5,5|ERK Three Integers: 5,5|92063|[5][5][0]|: prior=Yes|ERK Three Integers: 5,5 stmt=ok|ERK Three Integers: 5,5 xml=Yes|ERK Three Integers: 5,5|ERK Three Integers: 5,5|[5][5][0]|:');
        O.Expect('name ,,', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name "",5,5', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name 5,"",5', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name 5,5,""', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Verify();
    end;

    [Test]
    procedure RecordId_ThreeIntegers_Rejected()
    // CLAIM: what Evaluate gives for one value too many, a value that is none of its type in each place, an open quote and characters after a quote, for a key of the fields Integer, Integer, Integer, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num 5,5,5,B', '92063: 5,5,5,B');
        Row(O, 'num 5,5,5,', '92063: 5,5,5,');
        Row(O, 'num abc,5,5', '92063: abc,5,5');
        Row(O, 'num 5,abc,5', '92063: 5,abc,5');
        Row(O, 'num 5,5,abc', '92063: 5,5,abc');
        Row(O, 'num 5,5,"5', '92063: 5,5,"5');
        Row(O, 'num 5,5,"5"x', '92063: 5,5,"5"x');
        Row(O, 'num "5,5,5', '92063: "5,5,5');
        Row(O, 'name 5,5,5,B', 'ERK Three Integers: 5,5,5,B');
        Row(O, 'name 5,5,5,', 'ERK Three Integers: 5,5,5,');
        Row(O, 'name abc,5,5', 'ERK Three Integers: abc,5,5');
        Row(O, 'name 5,abc,5', 'ERK Three Integers: 5,abc,5');
        Row(O, 'name 5,5,abc', 'ERK Three Integers: 5,5,abc');
        Row(O, 'name 5,5,"5', 'ERK Three Integers: 5,5,"5');
        Row(O, 'name 5,5,"5"x', 'ERK Three Integers: 5,5,"5"x');
        Row(O, 'name "5,5,5', 'ERK Three Integers: "5,5,5');
        O.Expect('num 5,5,5,B', 'used=No|||0||Evaluate:The value "92063: 5,5,5,B" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "92063: 5,5,5,B" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "92063: 5,5,5,B" can''t be evaluated into type RecordID.');
        O.Expect('num 5,5,5,', 'used=Yes|ERK Three Integers: 5,5,5|ERK Three Integers: 5,5,5|92063|[5][5][5]|: prior=Yes|ERK Three Integers: 5,5,5 stmt=ok|ERK Three Integers: 5,5,5 xml=Yes|ERK Three Integers: 5,5,5|ERK Three Integers: 5,5,5|[5][5][5]|:');
        O.Expect('num abc,5,5', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Integer.');
        O.Expect('num 5,abc,5', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Integer.');
        O.Expect('num 5,5,abc', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Integer.');
        O.Expect('num 5,5,"5', 'used=No|||0||Evaluate:The value "92063: 5,5,"5" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "92063: 5,5,"5" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "92063: 5,5,"5" can''t be evaluated into type RecordID.');
        O.Expect('num 5,5,"5"x', 'used=No|||0||Evaluate:The value "92063: 5,5,"5"x" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "92063: 5,5,"5"x" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "92063: 5,5,"5"x" can''t be evaluated into type RecordID.');
        O.Expect('num "5,5,5', 'used=No|||0||Evaluate:The value "92063: "5,5,5" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "92063: "5,5,5" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "92063: "5,5,5" can''t be evaluated into type RecordID.');
        O.Expect('name 5,5,5,B', 'used=No|||0||Evaluate:The value "ERK Three Integers: 5,5,5,B" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "ERK Three Integers: 5,5,5,B" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "ERK Three Integers: 5,5,5,B" can''t be evaluated into type RecordID.');
        O.Expect('name 5,5,5,', 'used=Yes|ERK Three Integers: 5,5,5|ERK Three Integers: 5,5,5|92063|[5][5][5]|: prior=Yes|ERK Three Integers: 5,5,5 stmt=ok|ERK Three Integers: 5,5,5 xml=Yes|ERK Three Integers: 5,5,5|ERK Three Integers: 5,5,5|[5][5][5]|:');
        O.Expect('name abc,5,5', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Integer.');
        O.Expect('name 5,abc,5', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Integer.');
        O.Expect('name 5,5,abc', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Integer.');
        O.Expect('name 5,5,"5', 'used=No|||0||Evaluate:The value "ERK Three Integers: 5,5,"5" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "ERK Three Integers: 5,5,"5" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "ERK Three Integers: 5,5,"5" can''t be evaluated into type RecordID.');
        O.Expect('name 5,5,"5"x', 'used=No|||0||Evaluate:The value "ERK Three Integers: 5,5,"5"x" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "ERK Three Integers: 5,5,"5"x" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "ERK Three Integers: 5,5,"5"x" can''t be evaluated into type RecordID.');
        O.Expect('name "5,5,5', 'used=No|||0||Evaluate:The value "ERK Three Integers: "5,5,5" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "ERK Three Integers: "5,5,5" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "ERK Three Integers: "5,5,5" can''t be evaluated into type RecordID.');
        O.Verify();
    end;

    [Test]
    procedure RecordId_ThreeIntegers_Blanks()
    // CLAIM: what Evaluate gives for blanks around every value and blanks alone in each place, for a key of the fields Integer, Integer, Integer, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num  5 , 5 , 5 ', '92063:  5 , 5 , 5 ');
        Row(O, 'num  ,5,5', '92063:  ,5,5');
        Row(O, 'num 5, ,5', '92063: 5, ,5');
        Row(O, 'num 5,5, ', '92063: 5,5, ');
        Row(O, 'num  "5", "5", "5"', '92063:  "5", "5", "5"');
        Row(O, 'name  5 , 5 , 5 ', 'ERK Three Integers:  5 , 5 , 5 ');
        Row(O, 'name  ,5,5', 'ERK Three Integers:  ,5,5');
        Row(O, 'name 5, ,5', 'ERK Three Integers: 5, ,5');
        Row(O, 'name 5,5, ', 'ERK Three Integers: 5,5, ');
        Row(O, 'name  "5", "5", "5"', 'ERK Three Integers:  "5", "5", "5"');
        O.Expect('num  5 , 5 , 5 ', 'used=Yes|ERK Three Integers: 5,5,5|ERK Three Integers: 5,5,5|92063|[5][5][5]|: prior=Yes|ERK Three Integers: 5,5,5 stmt=ok|ERK Three Integers: 5,5,5 xml=Yes|ERK Three Integers: 5,5,5|ERK Three Integers: 5,5,5|[5][5][5]|:');
        O.Expect('num  ,5,5', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num 5, ,5', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num 5,5, ', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num  "5", "5", "5"', 'used=Yes|ERK Three Integers: 5,5,5|ERK Three Integers: 5,5,5|92063|[5][5][5]|: prior=Yes|ERK Three Integers: 5,5,5 stmt=ok|ERK Three Integers: 5,5,5 xml=Yes|ERK Three Integers: 5,5,5|ERK Three Integers: 5,5,5|[5][5][5]|:');
        O.Expect('name  5 , 5 , 5 ', 'used=Yes|ERK Three Integers: 5,5,5|ERK Three Integers: 5,5,5|92063|[5][5][5]|: prior=Yes|ERK Three Integers: 5,5,5 stmt=ok|ERK Three Integers: 5,5,5 xml=Yes|ERK Three Integers: 5,5,5|ERK Three Integers: 5,5,5|[5][5][5]|:');
        O.Expect('name  ,5,5', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name 5, ,5', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name 5,5, ', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name  "5", "5", "5"', 'used=Yes|ERK Three Integers: 5,5,5|ERK Three Integers: 5,5,5|92063|[5][5][5]|: prior=Yes|ERK Three Integers: 5,5,5 stmt=ok|ERK Three Integers: 5,5,5 xml=Yes|ERK Three Integers: 5,5,5|ERK Three Integers: 5,5,5|[5][5][5]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_GuidInteger_Values()
    // CLAIM: what Evaluate gives for all values, quoted values and fewer values than fields, for a key of the fields Guid, Integer, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5', '92064: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5');
        Row(O, 'num "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}","5"', '92064: "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}","5"');
        Row(O, 'num {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}', '92064: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}');
        Row(O, 'name {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5', 'ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5');
        Row(O, 'name "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}","5"', 'ERK Guid Integer: "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}","5"');
        Row(O, 'name {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}', 'ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}');
        O.Expect('num {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5', 'used=Yes|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5|92064|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][5]|: prior=Yes|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5 stmt=ok|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5 xml=Yes|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][5]|:');
        O.Expect('num "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}","5"', 'used=Yes|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5|92064|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][5]|: prior=Yes|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5 stmt=ok|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5 xml=Yes|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][5]|:');
        O.Expect('num {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}', 'used=Yes|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92064|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][0]|: prior=Yes|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][0]|:');
        O.Expect('name {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5', 'used=Yes|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5|92064|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][5]|: prior=Yes|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5 stmt=ok|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5 xml=Yes|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][5]|:');
        O.Expect('name "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}","5"', 'used=Yes|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5|92064|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][5]|: prior=Yes|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5 stmt=ok|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5 xml=Yes|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][5]|:');
        O.Expect('name {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}', 'used=Yes|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92064|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][0]|: prior=Yes|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][0]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_GuidInteger_EmptyValues()
    // CLAIM: what Evaluate gives for an empty value in each place, not quoted and quoted, for a key of the fields Guid, Integer, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num ,5', '92064: ,5');
        Row(O, 'num {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},', '92064: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},');
        Row(O, 'num ,', '92064: ,');
        Row(O, 'num "",5', '92064: "",5');
        Row(O, 'num {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},""', '92064: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},""');
        Row(O, 'name ,5', 'ERK Guid Integer: ,5');
        Row(O, 'name {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},', 'ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},');
        Row(O, 'name ,', 'ERK Guid Integer: ,');
        Row(O, 'name "",5', 'ERK Guid Integer: "",5');
        Row(O, 'name {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},""', 'ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},""');
        O.Expect('num ,5', 'used=No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. xml=No||||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('num {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},', 'used=Yes|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92064|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][0]|: prior=Yes|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][0]|:');
        O.Expect('num ,', 'used=No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. xml=No||||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('num "",5', 'used=No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. xml=No||||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('num {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},""', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name ,5', 'used=No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. xml=No||||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('name {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},', 'used=Yes|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92064|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][0]|: prior=Yes|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][0]|:');
        O.Expect('name ,', 'used=No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. xml=No||||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('name "",5', 'used=No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. xml=No||||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('name {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},""', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Verify();
    end;

    [Test]
    procedure RecordId_GuidInteger_Rejected()
    // CLAIM: what Evaluate gives for one value too many, a value that is none of its type in each place, an open quote and characters after a quote, for a key of the fields Guid, Integer, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5,B', '92064: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5,B');
        Row(O, 'num {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5,', '92064: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5,');
        Row(O, 'num abc,5', '92064: abc,5');
        Row(O, 'num {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},abc', '92064: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},abc');
        Row(O, 'num {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},"5', '92064: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},"5');
        Row(O, 'num {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},"5"x', '92064: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},"5"x');
        Row(O, 'num "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5', '92064: "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5');
        Row(O, 'name {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5,B', 'ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5,B');
        Row(O, 'name {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5,', 'ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5,');
        Row(O, 'name abc,5', 'ERK Guid Integer: abc,5');
        Row(O, 'name {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},abc', 'ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},abc');
        Row(O, 'name {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},"5', 'ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},"5');
        Row(O, 'name {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},"5"x', 'ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},"5"x');
        Row(O, 'name "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5', 'ERK Guid Integer: "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5');
        O.Expect('num {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5,B', 'used=No|||0||Evaluate:The value "92064: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5,B" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "92064: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5,B" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "92064: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5,B" can''t be evaluated into type RecordID.');
        O.Expect('num {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5,', 'used=Yes|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5|92064|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][5]|: prior=Yes|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5 stmt=ok|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5 xml=Yes|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][5]|:');
        O.Expect('num abc,5', 'used=No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. xml=No||||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('num {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},abc', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Integer.');
        O.Expect('num {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},"5', 'used=No|||0||Evaluate:The value "92064: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},"5" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "92064: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},"5" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "92064: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},"5" can''t be evaluated into type RecordID.');
        O.Expect('num {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},"5"x', 'used=No|||0||Evaluate:The value "92064: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},"5"x" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "92064: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},"5"x" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "92064: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},"5"x" can''t be evaluated into type RecordID.');
        O.Expect('num "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5', 'used=No|||0||Evaluate:The value "92064: "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "92064: "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "92064: "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5" can''t be evaluated into type RecordID.');
        O.Expect('name {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5,B', 'used=No|||0||Evaluate:The value "ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5,B" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5,B" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5,B" can''t be evaluated into type RecordID.');
        O.Expect('name {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5,', 'used=Yes|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5|92064|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][5]|: prior=Yes|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5 stmt=ok|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5 xml=Yes|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][5]|:');
        O.Expect('name abc,5', 'used=No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. xml=No||||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('name {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},abc', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Integer.');
        O.Expect('name {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},"5', 'used=No|||0||Evaluate:The value "ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},"5" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},"5" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},"5" can''t be evaluated into type RecordID.');
        O.Expect('name {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},"5"x', 'used=No|||0||Evaluate:The value "ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},"5"x" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},"5"x" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},"5"x" can''t be evaluated into type RecordID.');
        O.Expect('name "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5', 'used=No|||0||Evaluate:The value "ERK Guid Integer: "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "ERK Guid Integer: "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "ERK Guid Integer: "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5" can''t be evaluated into type RecordID.');
        O.Verify();
    end;

    [Test]
    procedure RecordId_GuidInteger_Blanks()
    // CLAIM: what Evaluate gives for blanks around every value and blanks alone in each place, for a key of the fields Guid, Integer, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num  {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} , 5 ', '92064:  {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} , 5 ');
        Row(O, 'num  ,5', '92064:  ,5');
        Row(O, 'num {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}, ', '92064: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}, ');
        Row(O, 'num  "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}", "5"', '92064:  "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}", "5"');
        Row(O, 'name  {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} , 5 ', 'ERK Guid Integer:  {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} , 5 ');
        Row(O, 'name  ,5', 'ERK Guid Integer:  ,5');
        Row(O, 'name {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}, ', 'ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}, ');
        Row(O, 'name  "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}", "5"', 'ERK Guid Integer:  "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}", "5"');
        O.Expect('num  {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} , 5 ', 'used=Yes|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5|92064|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][5]|: prior=Yes|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5 stmt=ok|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5 xml=Yes|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][5]|:');
        O.Expect('num  ,5', 'used=No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. xml=No||||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('num {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}, ', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num  "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}", "5"', 'used=Yes|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5|92064|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][5]|: prior=Yes|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5 stmt=ok|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5 xml=Yes|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][5]|:');
        O.Expect('name  {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} , 5 ', 'used=Yes|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5|92064|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][5]|: prior=Yes|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5 stmt=ok|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5 xml=Yes|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][5]|:');
        O.Expect('name  ,5', 'used=No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. xml=No||||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('name {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}, ', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name  "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}", "5"', 'used=Yes|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5|92064|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][5]|: prior=Yes|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5 stmt=ok|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5 xml=Yes|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5|ERK Guid Integer: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},5|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][5]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_OptionInteger_Values()
    // CLAIM: what Evaluate gives for all values, quoted values and fewer values than fields, for a key of the fields Option, Integer, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num Beta,5', '92065: Beta,5');
        Row(O, 'num "Beta","5"', '92065: "Beta","5"');
        Row(O, 'num Beta', '92065: Beta');
        Row(O, 'name Beta,5', 'ERK Option Integer: Beta,5');
        Row(O, 'name "Beta","5"', 'ERK Option Integer: "Beta","5"');
        Row(O, 'name Beta', 'ERK Option Integer: Beta');
        O.Expect('num Beta,5', 'used=Yes|ERK Option Integer: Beta,5|ERK Option Integer: 1,5|92065|[1][5]|: prior=Yes|ERK Option Integer: Beta,5 stmt=ok|ERK Option Integer: Beta,5 xml=Yes|ERK Option Integer: Beta,5|ERK Option Integer: 1,5|[1][5]|:');
        O.Expect('num "Beta","5"', 'used=Yes|ERK Option Integer: Beta,5|ERK Option Integer: 1,5|92065|[1][5]|: prior=Yes|ERK Option Integer: Beta,5 stmt=ok|ERK Option Integer: Beta,5 xml=Yes|ERK Option Integer: Beta,5|ERK Option Integer: 1,5|[1][5]|:');
        O.Expect('num Beta', 'used=Yes|ERK Option Integer: Beta|ERK Option Integer: 1|92065|[1][0]|: prior=Yes|ERK Option Integer: Beta stmt=ok|ERK Option Integer: Beta xml=Yes|ERK Option Integer: Beta|ERK Option Integer: 1|[1][0]|:');
        O.Expect('name Beta,5', 'used=Yes|ERK Option Integer: Beta,5|ERK Option Integer: 1,5|92065|[1][5]|: prior=Yes|ERK Option Integer: Beta,5 stmt=ok|ERK Option Integer: Beta,5 xml=Yes|ERK Option Integer: Beta,5|ERK Option Integer: 1,5|[1][5]|:');
        O.Expect('name "Beta","5"', 'used=Yes|ERK Option Integer: Beta,5|ERK Option Integer: 1,5|92065|[1][5]|: prior=Yes|ERK Option Integer: Beta,5 stmt=ok|ERK Option Integer: Beta,5 xml=Yes|ERK Option Integer: Beta,5|ERK Option Integer: 1,5|[1][5]|:');
        O.Expect('name Beta', 'used=Yes|ERK Option Integer: Beta|ERK Option Integer: 1|92065|[1][0]|: prior=Yes|ERK Option Integer: Beta stmt=ok|ERK Option Integer: Beta xml=Yes|ERK Option Integer: Beta|ERK Option Integer: 1|[1][0]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_OptionInteger_EmptyValues()
    // CLAIM: what Evaluate gives for an empty value in each place, not quoted and quoted, for a key of the fields Option, Integer, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num ,5', '92065: ,5');
        Row(O, 'num Beta,', '92065: Beta,');
        Row(O, 'num ,', '92065: ,');
        Row(O, 'num "",5', '92065: "",5');
        Row(O, 'num Beta,""', '92065: Beta,""');
        Row(O, 'name ,5', 'ERK Option Integer: ,5');
        Row(O, 'name Beta,', 'ERK Option Integer: Beta,');
        Row(O, 'name ,', 'ERK Option Integer: ,');
        Row(O, 'name "",5', 'ERK Option Integer: "",5');
        Row(O, 'name Beta,""', 'ERK Option Integer: Beta,""');
        O.Expect('num ,5', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num Beta,', 'used=Yes|ERK Option Integer: Beta|ERK Option Integer: 1|92065|[1][0]|: prior=Yes|ERK Option Integer: Beta stmt=ok|ERK Option Integer: Beta xml=Yes|ERK Option Integer: Beta|ERK Option Integer: 1|[1][0]|:');
        O.Expect('num ,', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num "",5', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num Beta,""', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name ,5', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name Beta,', 'used=Yes|ERK Option Integer: Beta|ERK Option Integer: 1|92065|[1][0]|: prior=Yes|ERK Option Integer: Beta stmt=ok|ERK Option Integer: Beta xml=Yes|ERK Option Integer: Beta|ERK Option Integer: 1|[1][0]|:');
        O.Expect('name ,', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name "",5', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name Beta,""', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Verify();
    end;

    [Test]
    procedure RecordId_OptionInteger_Rejected()
    // CLAIM: what Evaluate gives for one value too many, a value that is none of its type in each place, an open quote and characters after a quote, for a key of the fields Option, Integer, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num Beta,5,B', '92065: Beta,5,B');
        Row(O, 'num Beta,5,', '92065: Beta,5,');
        Row(O, 'num abc,5', '92065: abc,5');
        Row(O, 'num Beta,abc', '92065: Beta,abc');
        Row(O, 'num Beta,"5', '92065: Beta,"5');
        Row(O, 'num Beta,"5"x', '92065: Beta,"5"x');
        Row(O, 'num "Beta,5', '92065: "Beta,5');
        Row(O, 'name Beta,5,B', 'ERK Option Integer: Beta,5,B');
        Row(O, 'name Beta,5,', 'ERK Option Integer: Beta,5,');
        Row(O, 'name abc,5', 'ERK Option Integer: abc,5');
        Row(O, 'name Beta,abc', 'ERK Option Integer: Beta,abc');
        Row(O, 'name Beta,"5', 'ERK Option Integer: Beta,"5');
        Row(O, 'name Beta,"5"x', 'ERK Option Integer: Beta,"5"x');
        Row(O, 'name "Beta,5', 'ERK Option Integer: "Beta,5');
        O.Expect('num Beta,5,B', 'used=No|||0||Evaluate:The value "92065: Beta,5,B" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "92065: Beta,5,B" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "92065: Beta,5,B" can''t be evaluated into type RecordID.');
        O.Expect('num Beta,5,', 'used=Yes|ERK Option Integer: Beta,5|ERK Option Integer: 1,5|92065|[1][5]|: prior=Yes|ERK Option Integer: Beta,5 stmt=ok|ERK Option Integer: Beta,5 xml=Yes|ERK Option Integer: Beta,5|ERK Option Integer: 1,5|[1][5]|:');
        O.Expect('num abc,5', 'used=No|||0||InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num Beta,abc', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Integer.');
        O.Expect('num Beta,"5', 'used=No|||0||Evaluate:The value "92065: Beta,"5" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "92065: Beta,"5" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "92065: Beta,"5" can''t be evaluated into type RecordID.');
        O.Expect('num Beta,"5"x', 'used=No|||0||Evaluate:The value "92065: Beta,"5"x" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "92065: Beta,"5"x" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "92065: Beta,"5"x" can''t be evaluated into type RecordID.');
        O.Expect('num "Beta,5', 'used=No|||0||Evaluate:The value "92065: "Beta,5" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "92065: "Beta,5" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "92065: "Beta,5" can''t be evaluated into type RecordID.');
        O.Expect('name Beta,5,B', 'used=No|||0||Evaluate:The value "ERK Option Integer: Beta,5,B" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "ERK Option Integer: Beta,5,B" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "ERK Option Integer: Beta,5,B" can''t be evaluated into type RecordID.');
        O.Expect('name Beta,5,', 'used=Yes|ERK Option Integer: Beta,5|ERK Option Integer: 1,5|92065|[1][5]|: prior=Yes|ERK Option Integer: Beta,5 stmt=ok|ERK Option Integer: Beta,5 xml=Yes|ERK Option Integer: Beta,5|ERK Option Integer: 1,5|[1][5]|:');
        O.Expect('name abc,5', 'used=No|||0||InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name Beta,abc', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Integer.');
        O.Expect('name Beta,"5', 'used=No|||0||Evaluate:The value "ERK Option Integer: Beta,"5" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "ERK Option Integer: Beta,"5" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "ERK Option Integer: Beta,"5" can''t be evaluated into type RecordID.');
        O.Expect('name Beta,"5"x', 'used=No|||0||Evaluate:The value "ERK Option Integer: Beta,"5"x" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "ERK Option Integer: Beta,"5"x" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "ERK Option Integer: Beta,"5"x" can''t be evaluated into type RecordID.');
        O.Expect('name "Beta,5', 'used=No|||0||Evaluate:The value "ERK Option Integer: "Beta,5" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "ERK Option Integer: "Beta,5" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "ERK Option Integer: "Beta,5" can''t be evaluated into type RecordID.');
        O.Verify();
    end;

    [Test]
    procedure RecordId_OptionInteger_Blanks()
    // CLAIM: what Evaluate gives for blanks around every value and blanks alone in each place, for a key of the fields Option, Integer, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num  Beta , 5 ', '92065:  Beta , 5 ');
        Row(O, 'num  ,5', '92065:  ,5');
        Row(O, 'num Beta, ', '92065: Beta, ');
        Row(O, 'num  "Beta", "5"', '92065:  "Beta", "5"');
        Row(O, 'name  Beta , 5 ', 'ERK Option Integer:  Beta , 5 ');
        Row(O, 'name  ,5', 'ERK Option Integer:  ,5');
        Row(O, 'name Beta, ', 'ERK Option Integer: Beta, ');
        Row(O, 'name  "Beta", "5"', 'ERK Option Integer:  "Beta", "5"');
        O.Expect('num  Beta , 5 ', 'used=Yes|ERK Option Integer: Beta,5|ERK Option Integer: 1,5|92065|[1][5]|: prior=Yes|ERK Option Integer: Beta,5 stmt=ok|ERK Option Integer: Beta,5 xml=Yes|ERK Option Integer: Beta,5|ERK Option Integer: 1,5|[1][5]|:');
        O.Expect('num  ,5', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num Beta, ', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num  "Beta", "5"', 'used=Yes|ERK Option Integer: Beta,5|ERK Option Integer: 1,5|92065|[1][5]|: prior=Yes|ERK Option Integer: Beta,5 stmt=ok|ERK Option Integer: Beta,5 xml=Yes|ERK Option Integer: Beta,5|ERK Option Integer: 1,5|[1][5]|:');
        O.Expect('name  Beta , 5 ', 'used=Yes|ERK Option Integer: Beta,5|ERK Option Integer: 1,5|92065|[1][5]|: prior=Yes|ERK Option Integer: Beta,5 stmt=ok|ERK Option Integer: Beta,5 xml=Yes|ERK Option Integer: Beta,5|ERK Option Integer: 1,5|[1][5]|:');
        O.Expect('name  ,5', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name Beta, ', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name  "Beta", "5"', 'used=Yes|ERK Option Integer: Beta,5|ERK Option Integer: 1,5|92065|[1][5]|: prior=Yes|ERK Option Integer: Beta,5 stmt=ok|ERK Option Integer: Beta,5 xml=Yes|ERK Option Integer: Beta,5|ERK Option Integer: 1,5|[1][5]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_EnumInteger_Values()
    // CLAIM: what Evaluate gives for all values, quoted values and fewer values than fields, for a key of the fields Enum, Integer, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num Beta,5', '92066: Beta,5');
        Row(O, 'num "Beta","5"', '92066: "Beta","5"');
        Row(O, 'num Beta', '92066: Beta');
        Row(O, 'name Beta,5', 'ERK Enum Integer: Beta,5');
        Row(O, 'name "Beta","5"', 'ERK Enum Integer: "Beta","5"');
        Row(O, 'name Beta', 'ERK Enum Integer: Beta');
        O.Expect('num Beta,5', 'used=Yes|ERK Enum Integer: Beta,5|ERK Enum Integer: 1,5|92066|[1][5]|: prior=Yes|ERK Enum Integer: Beta,5 stmt=ok|ERK Enum Integer: Beta,5 xml=Yes|ERK Enum Integer: Beta,5|ERK Enum Integer: 1,5|[1][5]|:');
        O.Expect('num "Beta","5"', 'used=Yes|ERK Enum Integer: Beta,5|ERK Enum Integer: 1,5|92066|[1][5]|: prior=Yes|ERK Enum Integer: Beta,5 stmt=ok|ERK Enum Integer: Beta,5 xml=Yes|ERK Enum Integer: Beta,5|ERK Enum Integer: 1,5|[1][5]|:');
        O.Expect('num Beta', 'used=Yes|ERK Enum Integer: Beta|ERK Enum Integer: 1|92066|[1][0]|: prior=Yes|ERK Enum Integer: Beta stmt=ok|ERK Enum Integer: Beta xml=Yes|ERK Enum Integer: Beta|ERK Enum Integer: 1|[1][0]|:');
        O.Expect('name Beta,5', 'used=Yes|ERK Enum Integer: Beta,5|ERK Enum Integer: 1,5|92066|[1][5]|: prior=Yes|ERK Enum Integer: Beta,5 stmt=ok|ERK Enum Integer: Beta,5 xml=Yes|ERK Enum Integer: Beta,5|ERK Enum Integer: 1,5|[1][5]|:');
        O.Expect('name "Beta","5"', 'used=Yes|ERK Enum Integer: Beta,5|ERK Enum Integer: 1,5|92066|[1][5]|: prior=Yes|ERK Enum Integer: Beta,5 stmt=ok|ERK Enum Integer: Beta,5 xml=Yes|ERK Enum Integer: Beta,5|ERK Enum Integer: 1,5|[1][5]|:');
        O.Expect('name Beta', 'used=Yes|ERK Enum Integer: Beta|ERK Enum Integer: 1|92066|[1][0]|: prior=Yes|ERK Enum Integer: Beta stmt=ok|ERK Enum Integer: Beta xml=Yes|ERK Enum Integer: Beta|ERK Enum Integer: 1|[1][0]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_EnumInteger_EmptyValues()
    // CLAIM: what Evaluate gives for an empty value in each place, not quoted and quoted, for a key of the fields Enum, Integer, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num ,5', '92066: ,5');
        Row(O, 'num Beta,', '92066: Beta,');
        Row(O, 'num ,', '92066: ,');
        Row(O, 'num "",5', '92066: "",5');
        Row(O, 'num Beta,""', '92066: Beta,""');
        Row(O, 'name ,5', 'ERK Enum Integer: ,5');
        Row(O, 'name Beta,', 'ERK Enum Integer: Beta,');
        Row(O, 'name ,', 'ERK Enum Integer: ,');
        Row(O, 'name "",5', 'ERK Enum Integer: "",5');
        Row(O, 'name Beta,""', 'ERK Enum Integer: Beta,""');
        O.Expect('num ,5', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num Beta,', 'used=Yes|ERK Enum Integer: Beta|ERK Enum Integer: 1|92066|[1][0]|: prior=Yes|ERK Enum Integer: Beta stmt=ok|ERK Enum Integer: Beta xml=Yes|ERK Enum Integer: Beta|ERK Enum Integer: 1|[1][0]|:');
        O.Expect('num ,', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num "",5', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num Beta,""', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name ,5', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name Beta,', 'used=Yes|ERK Enum Integer: Beta|ERK Enum Integer: 1|92066|[1][0]|: prior=Yes|ERK Enum Integer: Beta stmt=ok|ERK Enum Integer: Beta xml=Yes|ERK Enum Integer: Beta|ERK Enum Integer: 1|[1][0]|:');
        O.Expect('name ,', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name "",5', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name Beta,""', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Verify();
    end;

    [Test]
    procedure RecordId_EnumInteger_Rejected()
    // CLAIM: what Evaluate gives for one value too many, a value that is none of its type in each place, an open quote and characters after a quote, for a key of the fields Enum, Integer, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num Beta,5,B', '92066: Beta,5,B');
        Row(O, 'num Beta,5,', '92066: Beta,5,');
        Row(O, 'num abc,5', '92066: abc,5');
        Row(O, 'num Beta,abc', '92066: Beta,abc');
        Row(O, 'num Beta,"5', '92066: Beta,"5');
        Row(O, 'num Beta,"5"x', '92066: Beta,"5"x');
        Row(O, 'num "Beta,5', '92066: "Beta,5');
        Row(O, 'name Beta,5,B', 'ERK Enum Integer: Beta,5,B');
        Row(O, 'name Beta,5,', 'ERK Enum Integer: Beta,5,');
        Row(O, 'name abc,5', 'ERK Enum Integer: abc,5');
        Row(O, 'name Beta,abc', 'ERK Enum Integer: Beta,abc');
        Row(O, 'name Beta,"5', 'ERK Enum Integer: Beta,"5');
        Row(O, 'name Beta,"5"x', 'ERK Enum Integer: Beta,"5"x');
        Row(O, 'name "Beta,5', 'ERK Enum Integer: "Beta,5');
        O.Expect('num Beta,5,B', 'used=No|||0||Evaluate:The value "92066: Beta,5,B" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "92066: Beta,5,B" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "92066: Beta,5,B" can''t be evaluated into type RecordID.');
        O.Expect('num Beta,5,', 'used=Yes|ERK Enum Integer: Beta,5|ERK Enum Integer: 1,5|92066|[1][5]|: prior=Yes|ERK Enum Integer: Beta,5 stmt=ok|ERK Enum Integer: Beta,5 xml=Yes|ERK Enum Integer: Beta,5|ERK Enum Integer: 1,5|[1][5]|:');
        O.Expect('num abc,5', 'used=No|||0||InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num Beta,abc', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Integer.');
        O.Expect('num Beta,"5', 'used=No|||0||Evaluate:The value "92066: Beta,"5" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "92066: Beta,"5" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "92066: Beta,"5" can''t be evaluated into type RecordID.');
        O.Expect('num Beta,"5"x', 'used=No|||0||Evaluate:The value "92066: Beta,"5"x" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "92066: Beta,"5"x" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "92066: Beta,"5"x" can''t be evaluated into type RecordID.');
        O.Expect('num "Beta,5', 'used=No|||0||Evaluate:The value "92066: "Beta,5" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "92066: "Beta,5" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "92066: "Beta,5" can''t be evaluated into type RecordID.');
        O.Expect('name Beta,5,B', 'used=No|||0||Evaluate:The value "ERK Enum Integer: Beta,5,B" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "ERK Enum Integer: Beta,5,B" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "ERK Enum Integer: Beta,5,B" can''t be evaluated into type RecordID.');
        O.Expect('name Beta,5,', 'used=Yes|ERK Enum Integer: Beta,5|ERK Enum Integer: 1,5|92066|[1][5]|: prior=Yes|ERK Enum Integer: Beta,5 stmt=ok|ERK Enum Integer: Beta,5 xml=Yes|ERK Enum Integer: Beta,5|ERK Enum Integer: 1,5|[1][5]|:');
        O.Expect('name abc,5', 'used=No|||0||InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name Beta,abc', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Integer.');
        O.Expect('name Beta,"5', 'used=No|||0||Evaluate:The value "ERK Enum Integer: Beta,"5" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "ERK Enum Integer: Beta,"5" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "ERK Enum Integer: Beta,"5" can''t be evaluated into type RecordID.');
        O.Expect('name Beta,"5"x', 'used=No|||0||Evaluate:The value "ERK Enum Integer: Beta,"5"x" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "ERK Enum Integer: Beta,"5"x" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "ERK Enum Integer: Beta,"5"x" can''t be evaluated into type RecordID.');
        O.Expect('name "Beta,5', 'used=No|||0||Evaluate:The value "ERK Enum Integer: "Beta,5" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "ERK Enum Integer: "Beta,5" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "ERK Enum Integer: "Beta,5" can''t be evaluated into type RecordID.');
        O.Verify();
    end;

    [Test]
    procedure RecordId_EnumInteger_Blanks()
    // CLAIM: what Evaluate gives for blanks around every value and blanks alone in each place, for a key of the fields Enum, Integer, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num  Beta , 5 ', '92066:  Beta , 5 ');
        Row(O, 'num  ,5', '92066:  ,5');
        Row(O, 'num Beta, ', '92066: Beta, ');
        Row(O, 'num  "Beta", "5"', '92066:  "Beta", "5"');
        Row(O, 'name  Beta , 5 ', 'ERK Enum Integer:  Beta , 5 ');
        Row(O, 'name  ,5', 'ERK Enum Integer:  ,5');
        Row(O, 'name Beta, ', 'ERK Enum Integer: Beta, ');
        Row(O, 'name  "Beta", "5"', 'ERK Enum Integer:  "Beta", "5"');
        O.Expect('num  Beta , 5 ', 'used=Yes|ERK Enum Integer: Beta,5|ERK Enum Integer: 1,5|92066|[1][5]|: prior=Yes|ERK Enum Integer: Beta,5 stmt=ok|ERK Enum Integer: Beta,5 xml=Yes|ERK Enum Integer: Beta,5|ERK Enum Integer: 1,5|[1][5]|:');
        O.Expect('num  ,5', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num Beta, ', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num  "Beta", "5"', 'used=Yes|ERK Enum Integer: Beta,5|ERK Enum Integer: 1,5|92066|[1][5]|: prior=Yes|ERK Enum Integer: Beta,5 stmt=ok|ERK Enum Integer: Beta,5 xml=Yes|ERK Enum Integer: Beta,5|ERK Enum Integer: 1,5|[1][5]|:');
        O.Expect('name  Beta , 5 ', 'used=Yes|ERK Enum Integer: Beta,5|ERK Enum Integer: 1,5|92066|[1][5]|: prior=Yes|ERK Enum Integer: Beta,5 stmt=ok|ERK Enum Integer: Beta,5 xml=Yes|ERK Enum Integer: Beta,5|ERK Enum Integer: 1,5|[1][5]|:');
        O.Expect('name  ,5', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name Beta, ', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name  "Beta", "5"', 'used=Yes|ERK Enum Integer: Beta,5|ERK Enum Integer: 1,5|92066|[1][5]|: prior=Yes|ERK Enum Integer: Beta,5 stmt=ok|ERK Enum Integer: Beta,5 xml=Yes|ERK Enum Integer: Beta,5|ERK Enum Integer: 1,5|[1][5]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_ThreeCodesInteger_Values()
    // CLAIM: what Evaluate gives for all values, quoted values and fewer values than fields, for a key of the fields Code, Code, Code, Integer, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num A,A,A,5', '92067: A,A,A,5');
        Row(O, 'num "A","A","A","5"', '92067: "A","A","A","5"');
        Row(O, 'num A', '92067: A');
        Row(O, 'num A,A', '92067: A,A');
        Row(O, 'num A,A,A', '92067: A,A,A');
        Row(O, 'name A,A,A,5', 'ERK Three Codes Integer: A,A,A,5');
        Row(O, 'name "A","A","A","5"', 'ERK Three Codes Integer: "A","A","A","5"');
        Row(O, 'name A', 'ERK Three Codes Integer: A');
        Row(O, 'name A,A', 'ERK Three Codes Integer: A,A');
        Row(O, 'name A,A,A', 'ERK Three Codes Integer: A,A,A');
        O.Expect('num A,A,A,5', 'used=Yes|ERK Three Codes Integer: A,A,A,5|ERK Three Codes Integer: A,A,A,5|92067|[A][A][A][5]|: prior=Yes|ERK Three Codes Integer: A,A,A,5 stmt=ok|ERK Three Codes Integer: A,A,A,5 xml=Yes|ERK Three Codes Integer: A,A,A,5|ERK Three Codes Integer: A,A,A,5|[A][A][A][5]|:');
        O.Expect('num "A","A","A","5"', 'used=Yes|ERK Three Codes Integer: A,A,A,5|ERK Three Codes Integer: A,A,A,5|92067|[A][A][A][5]|: prior=Yes|ERK Three Codes Integer: A,A,A,5 stmt=ok|ERK Three Codes Integer: A,A,A,5 xml=Yes|ERK Three Codes Integer: A,A,A,5|ERK Three Codes Integer: A,A,A,5|[A][A][A][5]|:');
        O.Expect('num A', 'used=Yes|ERK Three Codes Integer: A|ERK Three Codes Integer: A|92067|[A][][][0]|: prior=Yes|ERK Three Codes Integer: A stmt=ok|ERK Three Codes Integer: A xml=Yes|ERK Three Codes Integer: A|ERK Three Codes Integer: A|[A][][][0]|:');
        O.Expect('num A,A', 'used=Yes|ERK Three Codes Integer: A,A|ERK Three Codes Integer: A,A|92067|[A][A][][0]|: prior=Yes|ERK Three Codes Integer: A,A stmt=ok|ERK Three Codes Integer: A,A xml=Yes|ERK Three Codes Integer: A,A|ERK Three Codes Integer: A,A|[A][A][][0]|:');
        O.Expect('num A,A,A', 'used=Yes|ERK Three Codes Integer: A,A,A|ERK Three Codes Integer: A,A,A|92067|[A][A][A][0]|: prior=Yes|ERK Three Codes Integer: A,A,A stmt=ok|ERK Three Codes Integer: A,A,A xml=Yes|ERK Three Codes Integer: A,A,A|ERK Three Codes Integer: A,A,A|[A][A][A][0]|:');
        O.Expect('name A,A,A,5', 'used=Yes|ERK Three Codes Integer: A,A,A,5|ERK Three Codes Integer: A,A,A,5|92067|[A][A][A][5]|: prior=Yes|ERK Three Codes Integer: A,A,A,5 stmt=ok|ERK Three Codes Integer: A,A,A,5 xml=Yes|ERK Three Codes Integer: A,A,A,5|ERK Three Codes Integer: A,A,A,5|[A][A][A][5]|:');
        O.Expect('name "A","A","A","5"', 'used=Yes|ERK Three Codes Integer: A,A,A,5|ERK Three Codes Integer: A,A,A,5|92067|[A][A][A][5]|: prior=Yes|ERK Three Codes Integer: A,A,A,5 stmt=ok|ERK Three Codes Integer: A,A,A,5 xml=Yes|ERK Three Codes Integer: A,A,A,5|ERK Three Codes Integer: A,A,A,5|[A][A][A][5]|:');
        O.Expect('name A', 'used=Yes|ERK Three Codes Integer: A|ERK Three Codes Integer: A|92067|[A][][][0]|: prior=Yes|ERK Three Codes Integer: A stmt=ok|ERK Three Codes Integer: A xml=Yes|ERK Three Codes Integer: A|ERK Three Codes Integer: A|[A][][][0]|:');
        O.Expect('name A,A', 'used=Yes|ERK Three Codes Integer: A,A|ERK Three Codes Integer: A,A|92067|[A][A][][0]|: prior=Yes|ERK Three Codes Integer: A,A stmt=ok|ERK Three Codes Integer: A,A xml=Yes|ERK Three Codes Integer: A,A|ERK Three Codes Integer: A,A|[A][A][][0]|:');
        O.Expect('name A,A,A', 'used=Yes|ERK Three Codes Integer: A,A,A|ERK Three Codes Integer: A,A,A|92067|[A][A][A][0]|: prior=Yes|ERK Three Codes Integer: A,A,A stmt=ok|ERK Three Codes Integer: A,A,A xml=Yes|ERK Three Codes Integer: A,A,A|ERK Three Codes Integer: A,A,A|[A][A][A][0]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_ThreeCodesInteger_EmptyValues()
    // CLAIM: what Evaluate gives for an empty value in each place, not quoted and quoted, for a key of the fields Code, Code, Code, Integer, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num ,A,A,5', '92067: ,A,A,5');
        Row(O, 'num A,,A,5', '92067: A,,A,5');
        Row(O, 'num A,A,,5', '92067: A,A,,5');
        Row(O, 'num A,A,A,', '92067: A,A,A,');
        Row(O, 'num ,,,', '92067: ,,,');
        Row(O, 'num "",A,A,5', '92067: "",A,A,5');
        Row(O, 'num A,"",A,5', '92067: A,"",A,5');
        Row(O, 'num A,A,"",5', '92067: A,A,"",5');
        Row(O, 'num A,A,A,""', '92067: A,A,A,""');
        Row(O, 'name ,A,A,5', 'ERK Three Codes Integer: ,A,A,5');
        Row(O, 'name A,,A,5', 'ERK Three Codes Integer: A,,A,5');
        Row(O, 'name A,A,,5', 'ERK Three Codes Integer: A,A,,5');
        Row(O, 'name A,A,A,', 'ERK Three Codes Integer: A,A,A,');
        Row(O, 'name ,,,', 'ERK Three Codes Integer: ,,,');
        Row(O, 'name "",A,A,5', 'ERK Three Codes Integer: "",A,A,5');
        Row(O, 'name A,"",A,5', 'ERK Three Codes Integer: A,"",A,5');
        Row(O, 'name A,A,"",5', 'ERK Three Codes Integer: A,A,"",5');
        Row(O, 'name A,A,A,""', 'ERK Three Codes Integer: A,A,A,""');
        O.Expect('num ,A,A,5', 'used=Yes|ERK Three Codes Integer: "",A,A,5|ERK Three Codes Integer: "",A,A,5|92067|[][A][A][5]|: prior=Yes|ERK Three Codes Integer: "",A,A,5 stmt=ok|ERK Three Codes Integer: "",A,A,5 xml=Yes|ERK Three Codes Integer: "",A,A,5|ERK Three Codes Integer: "",A,A,5|[][A][A][5]|:');
        O.Expect('num A,,A,5', 'used=Yes|ERK Three Codes Integer: A,"",A,5|ERK Three Codes Integer: A,"",A,5|92067|[A][][A][5]|: prior=Yes|ERK Three Codes Integer: A,"",A,5 stmt=ok|ERK Three Codes Integer: A,"",A,5 xml=Yes|ERK Three Codes Integer: A,"",A,5|ERK Three Codes Integer: A,"",A,5|[A][][A][5]|:');
        O.Expect('num A,A,,5', 'used=Yes|ERK Three Codes Integer: A,A,"",5|ERK Three Codes Integer: A,A,"",5|92067|[A][A][][5]|: prior=Yes|ERK Three Codes Integer: A,A,"",5 stmt=ok|ERK Three Codes Integer: A,A,"",5 xml=Yes|ERK Three Codes Integer: A,A,"",5|ERK Three Codes Integer: A,A,"",5|[A][A][][5]|:');
        O.Expect('num A,A,A,', 'used=Yes|ERK Three Codes Integer: A,A,A|ERK Three Codes Integer: A,A,A|92067|[A][A][A][0]|: prior=Yes|ERK Three Codes Integer: A,A,A stmt=ok|ERK Three Codes Integer: A,A,A xml=Yes|ERK Three Codes Integer: A,A,A|ERK Three Codes Integer: A,A,A|[A][A][A][0]|:');
        O.Expect('num ,,,', 'used=Yes|ERK Three Codes Integer: "","",""|ERK Three Codes Integer: "","",""|92067|[][][][0]|: prior=Yes|ERK Three Codes Integer: "","","" stmt=ok|ERK Three Codes Integer: "","","" xml=Yes|ERK Three Codes Integer: "","",""|ERK Three Codes Integer: "","",""|[][][][0]|:');
        O.Expect('num "",A,A,5', 'used=Yes|ERK Three Codes Integer: "",A,A,5|ERK Three Codes Integer: "",A,A,5|92067|[][A][A][5]|: prior=Yes|ERK Three Codes Integer: "",A,A,5 stmt=ok|ERK Three Codes Integer: "",A,A,5 xml=Yes|ERK Three Codes Integer: "",A,A,5|ERK Three Codes Integer: "",A,A,5|[][A][A][5]|:');
        O.Expect('num A,"",A,5', 'used=Yes|ERK Three Codes Integer: A,"",A,5|ERK Three Codes Integer: A,"",A,5|92067|[A][][A][5]|: prior=Yes|ERK Three Codes Integer: A,"",A,5 stmt=ok|ERK Three Codes Integer: A,"",A,5 xml=Yes|ERK Three Codes Integer: A,"",A,5|ERK Three Codes Integer: A,"",A,5|[A][][A][5]|:');
        O.Expect('num A,A,"",5', 'used=Yes|ERK Three Codes Integer: A,A,"",5|ERK Three Codes Integer: A,A,"",5|92067|[A][A][][5]|: prior=Yes|ERK Three Codes Integer: A,A,"",5 stmt=ok|ERK Three Codes Integer: A,A,"",5 xml=Yes|ERK Three Codes Integer: A,A,"",5|ERK Three Codes Integer: A,A,"",5|[A][A][][5]|:');
        O.Expect('num A,A,A,""', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name ,A,A,5', 'used=Yes|ERK Three Codes Integer: "",A,A,5|ERK Three Codes Integer: "",A,A,5|92067|[][A][A][5]|: prior=Yes|ERK Three Codes Integer: "",A,A,5 stmt=ok|ERK Three Codes Integer: "",A,A,5 xml=Yes|ERK Three Codes Integer: "",A,A,5|ERK Three Codes Integer: "",A,A,5|[][A][A][5]|:');
        O.Expect('name A,,A,5', 'used=Yes|ERK Three Codes Integer: A,"",A,5|ERK Three Codes Integer: A,"",A,5|92067|[A][][A][5]|: prior=Yes|ERK Three Codes Integer: A,"",A,5 stmt=ok|ERK Three Codes Integer: A,"",A,5 xml=Yes|ERK Three Codes Integer: A,"",A,5|ERK Three Codes Integer: A,"",A,5|[A][][A][5]|:');
        O.Expect('name A,A,,5', 'used=Yes|ERK Three Codes Integer: A,A,"",5|ERK Three Codes Integer: A,A,"",5|92067|[A][A][][5]|: prior=Yes|ERK Three Codes Integer: A,A,"",5 stmt=ok|ERK Three Codes Integer: A,A,"",5 xml=Yes|ERK Three Codes Integer: A,A,"",5|ERK Three Codes Integer: A,A,"",5|[A][A][][5]|:');
        O.Expect('name A,A,A,', 'used=Yes|ERK Three Codes Integer: A,A,A|ERK Three Codes Integer: A,A,A|92067|[A][A][A][0]|: prior=Yes|ERK Three Codes Integer: A,A,A stmt=ok|ERK Three Codes Integer: A,A,A xml=Yes|ERK Three Codes Integer: A,A,A|ERK Three Codes Integer: A,A,A|[A][A][A][0]|:');
        O.Expect('name ,,,', 'used=Yes|ERK Three Codes Integer: "","",""|ERK Three Codes Integer: "","",""|92067|[][][][0]|: prior=Yes|ERK Three Codes Integer: "","","" stmt=ok|ERK Three Codes Integer: "","","" xml=Yes|ERK Three Codes Integer: "","",""|ERK Three Codes Integer: "","",""|[][][][0]|:');
        O.Expect('name "",A,A,5', 'used=Yes|ERK Three Codes Integer: "",A,A,5|ERK Three Codes Integer: "",A,A,5|92067|[][A][A][5]|: prior=Yes|ERK Three Codes Integer: "",A,A,5 stmt=ok|ERK Three Codes Integer: "",A,A,5 xml=Yes|ERK Three Codes Integer: "",A,A,5|ERK Three Codes Integer: "",A,A,5|[][A][A][5]|:');
        O.Expect('name A,"",A,5', 'used=Yes|ERK Three Codes Integer: A,"",A,5|ERK Three Codes Integer: A,"",A,5|92067|[A][][A][5]|: prior=Yes|ERK Three Codes Integer: A,"",A,5 stmt=ok|ERK Three Codes Integer: A,"",A,5 xml=Yes|ERK Three Codes Integer: A,"",A,5|ERK Three Codes Integer: A,"",A,5|[A][][A][5]|:');
        O.Expect('name A,A,"",5', 'used=Yes|ERK Three Codes Integer: A,A,"",5|ERK Three Codes Integer: A,A,"",5|92067|[A][A][][5]|: prior=Yes|ERK Three Codes Integer: A,A,"",5 stmt=ok|ERK Three Codes Integer: A,A,"",5 xml=Yes|ERK Three Codes Integer: A,A,"",5|ERK Three Codes Integer: A,A,"",5|[A][A][][5]|:');
        O.Expect('name A,A,A,""', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Verify();
    end;

    [Test]
    procedure RecordId_ThreeCodesInteger_Rejected()
    // CLAIM: what Evaluate gives for one value too many, a value that is none of its type in each place, an open quote and characters after a quote, for a key of the fields Code, Code, Code, Integer, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num A,A,A,5,B', '92067: A,A,A,5,B');
        Row(O, 'num A,A,A,5,', '92067: A,A,A,5,');
        Row(O, 'num abc,A,A,5', '92067: abc,A,A,5');
        Row(O, 'num A,abc,A,5', '92067: A,abc,A,5');
        Row(O, 'num A,A,abc,5', '92067: A,A,abc,5');
        Row(O, 'num A,A,A,abc', '92067: A,A,A,abc');
        Row(O, 'num A,A,A,"5', '92067: A,A,A,"5');
        Row(O, 'num A,A,A,"5"x', '92067: A,A,A,"5"x');
        Row(O, 'num "A,A,A,5', '92067: "A,A,A,5');
        Row(O, 'name A,A,A,5,B', 'ERK Three Codes Integer: A,A,A,5,B');
        Row(O, 'name A,A,A,5,', 'ERK Three Codes Integer: A,A,A,5,');
        Row(O, 'name abc,A,A,5', 'ERK Three Codes Integer: abc,A,A,5');
        Row(O, 'name A,abc,A,5', 'ERK Three Codes Integer: A,abc,A,5');
        Row(O, 'name A,A,abc,5', 'ERK Three Codes Integer: A,A,abc,5');
        Row(O, 'name A,A,A,abc', 'ERK Three Codes Integer: A,A,A,abc');
        Row(O, 'name A,A,A,"5', 'ERK Three Codes Integer: A,A,A,"5');
        Row(O, 'name A,A,A,"5"x', 'ERK Three Codes Integer: A,A,A,"5"x');
        Row(O, 'name "A,A,A,5', 'ERK Three Codes Integer: "A,A,A,5');
        O.Expect('num A,A,A,5,B', 'used=No|||0||Evaluate:The value "92067: A,A,A,5,B" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "92067: A,A,A,5,B" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "92067: A,A,A,5,B" can''t be evaluated into type RecordID.');
        O.Expect('num A,A,A,5,', 'used=Yes|ERK Three Codes Integer: A,A,A,5|ERK Three Codes Integer: A,A,A,5|92067|[A][A][A][5]|: prior=Yes|ERK Three Codes Integer: A,A,A,5 stmt=ok|ERK Three Codes Integer: A,A,A,5 xml=Yes|ERK Three Codes Integer: A,A,A,5|ERK Three Codes Integer: A,A,A,5|[A][A][A][5]|:');
        O.Expect('num abc,A,A,5', 'used=Yes|ERK Three Codes Integer: ABC,A,A,5|ERK Three Codes Integer: ABC,A,A,5|92067|[ABC][A][A][5]|: prior=Yes|ERK Three Codes Integer: ABC,A,A,5 stmt=ok|ERK Three Codes Integer: ABC,A,A,5 xml=Yes|ERK Three Codes Integer: ABC,A,A,5|ERK Three Codes Integer: ABC,A,A,5|[ABC][A][A][5]|:');
        O.Expect('num A,abc,A,5', 'used=Yes|ERK Three Codes Integer: A,ABC,A,5|ERK Three Codes Integer: A,ABC,A,5|92067|[A][ABC][A][5]|: prior=Yes|ERK Three Codes Integer: A,ABC,A,5 stmt=ok|ERK Three Codes Integer: A,ABC,A,5 xml=Yes|ERK Three Codes Integer: A,ABC,A,5|ERK Three Codes Integer: A,ABC,A,5|[A][ABC][A][5]|:');
        O.Expect('num A,A,abc,5', 'used=Yes|ERK Three Codes Integer: A,A,ABC,5|ERK Three Codes Integer: A,A,ABC,5|92067|[A][A][ABC][5]|: prior=Yes|ERK Three Codes Integer: A,A,ABC,5 stmt=ok|ERK Three Codes Integer: A,A,ABC,5 xml=Yes|ERK Three Codes Integer: A,A,ABC,5|ERK Three Codes Integer: A,A,ABC,5|[A][A][ABC][5]|:');
        O.Expect('num A,A,A,abc', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Integer.');
        O.Expect('num A,A,A,"5', 'used=No|||0||Evaluate:The value "92067: A,A,A,"5" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "92067: A,A,A,"5" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "92067: A,A,A,"5" can''t be evaluated into type RecordID.');
        O.Expect('num A,A,A,"5"x', 'used=No|||0||Evaluate:The value "92067: A,A,A,"5"x" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "92067: A,A,A,"5"x" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "92067: A,A,A,"5"x" can''t be evaluated into type RecordID.');
        O.Expect('num "A,A,A,5', 'used=No|||0||Evaluate:The value "92067: "A,A,A,5" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "92067: "A,A,A,5" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "92067: "A,A,A,5" can''t be evaluated into type RecordID.');
        O.Expect('name A,A,A,5,B', 'used=No|||0||Evaluate:The value "ERK Three Codes Integer: A,A,A,5,B" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "ERK Three Codes Integer: A,A,A,5,B" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "ERK Three Codes Integer: A,A,A,5,B" can''t be evaluated into type RecordID.');
        O.Expect('name A,A,A,5,', 'used=Yes|ERK Three Codes Integer: A,A,A,5|ERK Three Codes Integer: A,A,A,5|92067|[A][A][A][5]|: prior=Yes|ERK Three Codes Integer: A,A,A,5 stmt=ok|ERK Three Codes Integer: A,A,A,5 xml=Yes|ERK Three Codes Integer: A,A,A,5|ERK Three Codes Integer: A,A,A,5|[A][A][A][5]|:');
        O.Expect('name abc,A,A,5', 'used=Yes|ERK Three Codes Integer: ABC,A,A,5|ERK Three Codes Integer: ABC,A,A,5|92067|[ABC][A][A][5]|: prior=Yes|ERK Three Codes Integer: ABC,A,A,5 stmt=ok|ERK Three Codes Integer: ABC,A,A,5 xml=Yes|ERK Three Codes Integer: ABC,A,A,5|ERK Three Codes Integer: ABC,A,A,5|[ABC][A][A][5]|:');
        O.Expect('name A,abc,A,5', 'used=Yes|ERK Three Codes Integer: A,ABC,A,5|ERK Three Codes Integer: A,ABC,A,5|92067|[A][ABC][A][5]|: prior=Yes|ERK Three Codes Integer: A,ABC,A,5 stmt=ok|ERK Three Codes Integer: A,ABC,A,5 xml=Yes|ERK Three Codes Integer: A,ABC,A,5|ERK Three Codes Integer: A,ABC,A,5|[A][ABC][A][5]|:');
        O.Expect('name A,A,abc,5', 'used=Yes|ERK Three Codes Integer: A,A,ABC,5|ERK Three Codes Integer: A,A,ABC,5|92067|[A][A][ABC][5]|: prior=Yes|ERK Three Codes Integer: A,A,ABC,5 stmt=ok|ERK Three Codes Integer: A,A,ABC,5 xml=Yes|ERK Three Codes Integer: A,A,ABC,5|ERK Three Codes Integer: A,A,ABC,5|[A][A][ABC][5]|:');
        O.Expect('name A,A,A,abc', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Integer.');
        O.Expect('name A,A,A,"5', 'used=No|||0||Evaluate:The value "ERK Three Codes Integer: A,A,A,"5" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "ERK Three Codes Integer: A,A,A,"5" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "ERK Three Codes Integer: A,A,A,"5" can''t be evaluated into type RecordID.');
        O.Expect('name A,A,A,"5"x', 'used=No|||0||Evaluate:The value "ERK Three Codes Integer: A,A,A,"5"x" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "ERK Three Codes Integer: A,A,A,"5"x" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "ERK Three Codes Integer: A,A,A,"5"x" can''t be evaluated into type RecordID.');
        O.Expect('name "A,A,A,5', 'used=No|||0||Evaluate:The value "ERK Three Codes Integer: "A,A,A,5" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "ERK Three Codes Integer: "A,A,A,5" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "ERK Three Codes Integer: "A,A,A,5" can''t be evaluated into type RecordID.');
        O.Verify();
    end;

    [Test]
    procedure RecordId_ThreeCodesInteger_Blanks()
    // CLAIM: what Evaluate gives for blanks around every value and blanks alone in each place, for a key of the fields Code, Code, Code, Integer, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num  A , A , A , 5 ', '92067:  A , A , A , 5 ');
        Row(O, 'num  ,A,A,5', '92067:  ,A,A,5');
        Row(O, 'num A, ,A,5', '92067: A, ,A,5');
        Row(O, 'num A,A, ,5', '92067: A,A, ,5');
        Row(O, 'num A,A,A, ', '92067: A,A,A, ');
        Row(O, 'num  "A", "A", "A", "5"', '92067:  "A", "A", "A", "5"');
        Row(O, 'name  A , A , A , 5 ', 'ERK Three Codes Integer:  A , A , A , 5 ');
        Row(O, 'name  ,A,A,5', 'ERK Three Codes Integer:  ,A,A,5');
        Row(O, 'name A, ,A,5', 'ERK Three Codes Integer: A, ,A,5');
        Row(O, 'name A,A, ,5', 'ERK Three Codes Integer: A,A, ,5');
        Row(O, 'name A,A,A, ', 'ERK Three Codes Integer: A,A,A, ');
        Row(O, 'name  "A", "A", "A", "5"', 'ERK Three Codes Integer:  "A", "A", "A", "5"');
        O.Expect('num  A , A , A , 5 ', 'used=Yes|ERK Three Codes Integer: A,A,A,5|ERK Three Codes Integer: A,A,A,5|92067|[A][A][A][5]|: prior=Yes|ERK Three Codes Integer: A,A,A,5 stmt=ok|ERK Three Codes Integer: A,A,A,5 xml=Yes|ERK Three Codes Integer: A,A,A,5|ERK Three Codes Integer: A,A,A,5|[A][A][A][5]|:');
        O.Expect('num  ,A,A,5', 'used=Yes|ERK Three Codes Integer: "",A,A,5|ERK Three Codes Integer: "",A,A,5|92067|[][A][A][5]|: prior=Yes|ERK Three Codes Integer: "",A,A,5 stmt=ok|ERK Three Codes Integer: "",A,A,5 xml=Yes|ERK Three Codes Integer: "",A,A,5|ERK Three Codes Integer: "",A,A,5|[][A][A][5]|:');
        O.Expect('num A, ,A,5', 'used=Yes|ERK Three Codes Integer: A,"",A,5|ERK Three Codes Integer: A,"",A,5|92067|[A][][A][5]|: prior=Yes|ERK Three Codes Integer: A,"",A,5 stmt=ok|ERK Three Codes Integer: A,"",A,5 xml=Yes|ERK Three Codes Integer: A,"",A,5|ERK Three Codes Integer: A,"",A,5|[A][][A][5]|:');
        O.Expect('num A,A, ,5', 'used=Yes|ERK Three Codes Integer: A,A,"",5|ERK Three Codes Integer: A,A,"",5|92067|[A][A][][5]|: prior=Yes|ERK Three Codes Integer: A,A,"",5 stmt=ok|ERK Three Codes Integer: A,A,"",5 xml=Yes|ERK Three Codes Integer: A,A,"",5|ERK Three Codes Integer: A,A,"",5|[A][A][][5]|:');
        O.Expect('num A,A,A, ', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num  "A", "A", "A", "5"', 'used=Yes|ERK Three Codes Integer: A,A,A,5|ERK Three Codes Integer: A,A,A,5|92067|[A][A][A][5]|: prior=Yes|ERK Three Codes Integer: A,A,A,5 stmt=ok|ERK Three Codes Integer: A,A,A,5 xml=Yes|ERK Three Codes Integer: A,A,A,5|ERK Three Codes Integer: A,A,A,5|[A][A][A][5]|:');
        O.Expect('name  A , A , A , 5 ', 'used=Yes|ERK Three Codes Integer: A,A,A,5|ERK Three Codes Integer: A,A,A,5|92067|[A][A][A][5]|: prior=Yes|ERK Three Codes Integer: A,A,A,5 stmt=ok|ERK Three Codes Integer: A,A,A,5 xml=Yes|ERK Three Codes Integer: A,A,A,5|ERK Three Codes Integer: A,A,A,5|[A][A][A][5]|:');
        O.Expect('name  ,A,A,5', 'used=Yes|ERK Three Codes Integer: "",A,A,5|ERK Three Codes Integer: "",A,A,5|92067|[][A][A][5]|: prior=Yes|ERK Three Codes Integer: "",A,A,5 stmt=ok|ERK Three Codes Integer: "",A,A,5 xml=Yes|ERK Three Codes Integer: "",A,A,5|ERK Three Codes Integer: "",A,A,5|[][A][A][5]|:');
        O.Expect('name A, ,A,5', 'used=Yes|ERK Three Codes Integer: A,"",A,5|ERK Three Codes Integer: A,"",A,5|92067|[A][][A][5]|: prior=Yes|ERK Three Codes Integer: A,"",A,5 stmt=ok|ERK Three Codes Integer: A,"",A,5 xml=Yes|ERK Three Codes Integer: A,"",A,5|ERK Three Codes Integer: A,"",A,5|[A][][A][5]|:');
        O.Expect('name A,A, ,5', 'used=Yes|ERK Three Codes Integer: A,A,"",5|ERK Three Codes Integer: A,A,"",5|92067|[A][A][][5]|: prior=Yes|ERK Three Codes Integer: A,A,"",5 stmt=ok|ERK Three Codes Integer: A,A,"",5 xml=Yes|ERK Three Codes Integer: A,A,"",5|ERK Three Codes Integer: A,A,"",5|[A][A][][5]|:');
        O.Expect('name A,A,A, ', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name  "A", "A", "A", "5"', 'used=Yes|ERK Three Codes Integer: A,A,A,5|ERK Three Codes Integer: A,A,A,5|92067|[A][A][A][5]|: prior=Yes|ERK Three Codes Integer: A,A,A,5 stmt=ok|ERK Three Codes Integer: A,A,A,5 xml=Yes|ERK Three Codes Integer: A,A,A,5|ERK Three Codes Integer: A,A,A,5|[A][A][A][5]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_TwoTexts_Values()
    // CLAIM: what Evaluate gives for all values, quoted values and fewer values than fields, for a key of the fields Text, Text, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num ab,ab', '92068: ab,ab');
        Row(O, 'num "ab","ab"', '92068: "ab","ab"');
        Row(O, 'num ab', '92068: ab');
        Row(O, 'name ab,ab', 'ERK Text Text: ab,ab');
        Row(O, 'name "ab","ab"', 'ERK Text Text: "ab","ab"');
        Row(O, 'name ab', 'ERK Text Text: ab');
        O.Expect('num ab,ab', 'used=Yes|ERK Text Text: ab,ab|ERK Text Text: ab,ab|92068|[ab][ab]|: prior=Yes|ERK Text Text: ab,ab stmt=ok|ERK Text Text: ab,ab xml=Yes|ERK Text Text: ab,ab|ERK Text Text: ab,ab|[ab][ab]|:');
        O.Expect('num "ab","ab"', 'used=Yes|ERK Text Text: ab,ab|ERK Text Text: ab,ab|92068|[ab][ab]|: prior=Yes|ERK Text Text: ab,ab stmt=ok|ERK Text Text: ab,ab xml=Yes|ERK Text Text: ab,ab|ERK Text Text: ab,ab|[ab][ab]|:');
        O.Expect('num ab', 'used=Yes|ERK Text Text: ab|ERK Text Text: ab|92068|[ab][]|: prior=Yes|ERK Text Text: ab stmt=ok|ERK Text Text: ab xml=Yes|ERK Text Text: ab|ERK Text Text: ab|[ab][]|:');
        O.Expect('name ab,ab', 'used=Yes|ERK Text Text: ab,ab|ERK Text Text: ab,ab|92068|[ab][ab]|: prior=Yes|ERK Text Text: ab,ab stmt=ok|ERK Text Text: ab,ab xml=Yes|ERK Text Text: ab,ab|ERK Text Text: ab,ab|[ab][ab]|:');
        O.Expect('name "ab","ab"', 'used=Yes|ERK Text Text: ab,ab|ERK Text Text: ab,ab|92068|[ab][ab]|: prior=Yes|ERK Text Text: ab,ab stmt=ok|ERK Text Text: ab,ab xml=Yes|ERK Text Text: ab,ab|ERK Text Text: ab,ab|[ab][ab]|:');
        O.Expect('name ab', 'used=Yes|ERK Text Text: ab|ERK Text Text: ab|92068|[ab][]|: prior=Yes|ERK Text Text: ab stmt=ok|ERK Text Text: ab xml=Yes|ERK Text Text: ab|ERK Text Text: ab|[ab][]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_TwoTexts_EmptyValues()
    // CLAIM: what Evaluate gives for an empty value in each place, not quoted and quoted, for a key of the fields Text, Text, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num ,ab', '92068: ,ab');
        Row(O, 'num ab,', '92068: ab,');
        Row(O, 'num ,', '92068: ,');
        Row(O, 'num "",ab', '92068: "",ab');
        Row(O, 'num ab,""', '92068: ab,""');
        Row(O, 'name ,ab', 'ERK Text Text: ,ab');
        Row(O, 'name ab,', 'ERK Text Text: ab,');
        Row(O, 'name ,', 'ERK Text Text: ,');
        Row(O, 'name "",ab', 'ERK Text Text: "",ab');
        Row(O, 'name ab,""', 'ERK Text Text: ab,""');
        O.Expect('num ,ab', 'used=Yes|ERK Text Text: "",ab|ERK Text Text: "",ab|92068|[][ab]|: prior=Yes|ERK Text Text: "",ab stmt=ok|ERK Text Text: "",ab xml=Yes|ERK Text Text: "",ab|ERK Text Text: "",ab|[][ab]|:');
        O.Expect('num ab,', 'used=Yes|ERK Text Text: ab|ERK Text Text: ab|92068|[ab][]|: prior=Yes|ERK Text Text: ab stmt=ok|ERK Text Text: ab xml=Yes|ERK Text Text: ab|ERK Text Text: ab|[ab][]|:');
        O.Expect('num ,', 'used=Yes|ERK Text Text: ""|ERK Text Text: ""|92068|[][]|: prior=Yes|ERK Text Text: "" stmt=ok|ERK Text Text: "" xml=Yes|ERK Text Text: ""|ERK Text Text: ""|[][]|:');
        O.Expect('num "",ab', 'used=Yes|ERK Text Text: "",ab|ERK Text Text: "",ab|92068|[][ab]|: prior=Yes|ERK Text Text: "",ab stmt=ok|ERK Text Text: "",ab xml=Yes|ERK Text Text: "",ab|ERK Text Text: "",ab|[][ab]|:');
        O.Expect('num ab,""', 'used=Yes|ERK Text Text: ab,""|ERK Text Text: ab,""|92068|[ab][]|: prior=Yes|ERK Text Text: ab,"" stmt=ok|ERK Text Text: ab,"" xml=Yes|ERK Text Text: ab,""|ERK Text Text: ab,""|[ab][]|:');
        O.Expect('name ,ab', 'used=Yes|ERK Text Text: "",ab|ERK Text Text: "",ab|92068|[][ab]|: prior=Yes|ERK Text Text: "",ab stmt=ok|ERK Text Text: "",ab xml=Yes|ERK Text Text: "",ab|ERK Text Text: "",ab|[][ab]|:');
        O.Expect('name ab,', 'used=Yes|ERK Text Text: ab|ERK Text Text: ab|92068|[ab][]|: prior=Yes|ERK Text Text: ab stmt=ok|ERK Text Text: ab xml=Yes|ERK Text Text: ab|ERK Text Text: ab|[ab][]|:');
        O.Expect('name ,', 'used=Yes|ERK Text Text: ""|ERK Text Text: ""|92068|[][]|: prior=Yes|ERK Text Text: "" stmt=ok|ERK Text Text: "" xml=Yes|ERK Text Text: ""|ERK Text Text: ""|[][]|:');
        O.Expect('name "",ab', 'used=Yes|ERK Text Text: "",ab|ERK Text Text: "",ab|92068|[][ab]|: prior=Yes|ERK Text Text: "",ab stmt=ok|ERK Text Text: "",ab xml=Yes|ERK Text Text: "",ab|ERK Text Text: "",ab|[][ab]|:');
        O.Expect('name ab,""', 'used=Yes|ERK Text Text: ab,""|ERK Text Text: ab,""|92068|[ab][]|: prior=Yes|ERK Text Text: ab,"" stmt=ok|ERK Text Text: ab,"" xml=Yes|ERK Text Text: ab,""|ERK Text Text: ab,""|[ab][]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_TwoTexts_Rejected()
    // CLAIM: what Evaluate gives for one value too many, a value that is none of its type in each place, an open quote and characters after a quote, for a key of the fields Text, Text, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num ab,ab,B', '92068: ab,ab,B');
        Row(O, 'num ab,ab,', '92068: ab,ab,');
        Row(O, 'num abc,ab', '92068: abc,ab');
        Row(O, 'num ab,abc', '92068: ab,abc');
        Row(O, 'num ab,"ab', '92068: ab,"ab');
        Row(O, 'num ab,"ab"x', '92068: ab,"ab"x');
        Row(O, 'num "ab,ab', '92068: "ab,ab');
        Row(O, 'name ab,ab,B', 'ERK Text Text: ab,ab,B');
        Row(O, 'name ab,ab,', 'ERK Text Text: ab,ab,');
        Row(O, 'name abc,ab', 'ERK Text Text: abc,ab');
        Row(O, 'name ab,abc', 'ERK Text Text: ab,abc');
        Row(O, 'name ab,"ab', 'ERK Text Text: ab,"ab');
        Row(O, 'name ab,"ab"x', 'ERK Text Text: ab,"ab"x');
        Row(O, 'name "ab,ab', 'ERK Text Text: "ab,ab');
        O.Expect('num ab,ab,B', 'used=No|||0||Evaluate:The value "92068: ab,ab,B" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "92068: ab,ab,B" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "92068: ab,ab,B" can''t be evaluated into type RecordID.');
        O.Expect('num ab,ab,', 'used=Yes|ERK Text Text: ab,ab|ERK Text Text: ab,ab|92068|[ab][ab]|: prior=Yes|ERK Text Text: ab,ab stmt=ok|ERK Text Text: ab,ab xml=Yes|ERK Text Text: ab,ab|ERK Text Text: ab,ab|[ab][ab]|:');
        O.Expect('num abc,ab', 'used=Yes|ERK Text Text: abc,ab|ERK Text Text: abc,ab|92068|[abc][ab]|: prior=Yes|ERK Text Text: abc,ab stmt=ok|ERK Text Text: abc,ab xml=Yes|ERK Text Text: abc,ab|ERK Text Text: abc,ab|[abc][ab]|:');
        O.Expect('num ab,abc', 'used=Yes|ERK Text Text: ab,abc|ERK Text Text: ab,abc|92068|[ab][abc]|: prior=Yes|ERK Text Text: ab,abc stmt=ok|ERK Text Text: ab,abc xml=Yes|ERK Text Text: ab,abc|ERK Text Text: ab,abc|[ab][abc]|:');
        O.Expect('num ab,"ab', 'used=No|||0||Evaluate:The value "92068: ab,"ab" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "92068: ab,"ab" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "92068: ab,"ab" can''t be evaluated into type RecordID.');
        O.Expect('num ab,"ab"x', 'used=No|||0||Evaluate:The value "92068: ab,"ab"x" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "92068: ab,"ab"x" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "92068: ab,"ab"x" can''t be evaluated into type RecordID.');
        O.Expect('num "ab,ab', 'used=No|||0||Evaluate:The value "92068: "ab,ab" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "92068: "ab,ab" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "92068: "ab,ab" can''t be evaluated into type RecordID.');
        O.Expect('name ab,ab,B', 'used=No|||0||Evaluate:The value "ERK Text Text: ab,ab,B" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "ERK Text Text: ab,ab,B" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "ERK Text Text: ab,ab,B" can''t be evaluated into type RecordID.');
        O.Expect('name ab,ab,', 'used=Yes|ERK Text Text: ab,ab|ERK Text Text: ab,ab|92068|[ab][ab]|: prior=Yes|ERK Text Text: ab,ab stmt=ok|ERK Text Text: ab,ab xml=Yes|ERK Text Text: ab,ab|ERK Text Text: ab,ab|[ab][ab]|:');
        O.Expect('name abc,ab', 'used=Yes|ERK Text Text: abc,ab|ERK Text Text: abc,ab|92068|[abc][ab]|: prior=Yes|ERK Text Text: abc,ab stmt=ok|ERK Text Text: abc,ab xml=Yes|ERK Text Text: abc,ab|ERK Text Text: abc,ab|[abc][ab]|:');
        O.Expect('name ab,abc', 'used=Yes|ERK Text Text: ab,abc|ERK Text Text: ab,abc|92068|[ab][abc]|: prior=Yes|ERK Text Text: ab,abc stmt=ok|ERK Text Text: ab,abc xml=Yes|ERK Text Text: ab,abc|ERK Text Text: ab,abc|[ab][abc]|:');
        O.Expect('name ab,"ab', 'used=No|||0||Evaluate:The value "ERK Text Text: ab,"ab" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "ERK Text Text: ab,"ab" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "ERK Text Text: ab,"ab" can''t be evaluated into type RecordID.');
        O.Expect('name ab,"ab"x', 'used=No|||0||Evaluate:The value "ERK Text Text: ab,"ab"x" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "ERK Text Text: ab,"ab"x" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "ERK Text Text: ab,"ab"x" can''t be evaluated into type RecordID.');
        O.Expect('name "ab,ab', 'used=No|||0||Evaluate:The value "ERK Text Text: "ab,ab" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "ERK Text Text: "ab,ab" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "ERK Text Text: "ab,ab" can''t be evaluated into type RecordID.');
        O.Verify();
    end;

    [Test]
    procedure RecordId_TwoTexts_Blanks()
    // CLAIM: what Evaluate gives for blanks around every value and blanks alone in each place, for a key of the fields Text, Text, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num  ab , ab ', '92068:  ab , ab ');
        Row(O, 'num  ,ab', '92068:  ,ab');
        Row(O, 'num ab, ', '92068: ab, ');
        Row(O, 'num  "ab", "ab"', '92068:  "ab", "ab"');
        Row(O, 'name  ab , ab ', 'ERK Text Text:  ab , ab ');
        Row(O, 'name  ,ab', 'ERK Text Text:  ,ab');
        Row(O, 'name ab, ', 'ERK Text Text: ab, ');
        Row(O, 'name  "ab", "ab"', 'ERK Text Text:  "ab", "ab"');
        O.Expect('num  ab , ab ', 'used=Yes|ERK Text Text: ab,ab|ERK Text Text: ab,ab|92068|[ab][ab]|: prior=Yes|ERK Text Text: ab,ab stmt=ok|ERK Text Text: ab,ab xml=Yes|ERK Text Text: ab,ab|ERK Text Text: ab,ab|[ab][ab]|:');
        O.Expect('num  ,ab', 'used=Yes|ERK Text Text: "",ab|ERK Text Text: "",ab|92068|[][ab]|: prior=Yes|ERK Text Text: "",ab stmt=ok|ERK Text Text: "",ab xml=Yes|ERK Text Text: "",ab|ERK Text Text: "",ab|[][ab]|:');
        O.Expect('num ab, ', 'used=Yes|ERK Text Text: ab,""|ERK Text Text: ab,""|92068|[ab][]|: prior=Yes|ERK Text Text: ab,"" stmt=ok|ERK Text Text: ab,"" xml=Yes|ERK Text Text: ab,""|ERK Text Text: ab,""|[ab][]|:');
        O.Expect('num  "ab", "ab"', 'used=Yes|ERK Text Text: ab,ab|ERK Text Text: ab,ab|92068|[ab][ab]|: prior=Yes|ERK Text Text: ab,ab stmt=ok|ERK Text Text: ab,ab xml=Yes|ERK Text Text: ab,ab|ERK Text Text: ab,ab|[ab][ab]|:');
        O.Expect('name  ab , ab ', 'used=Yes|ERK Text Text: ab,ab|ERK Text Text: ab,ab|92068|[ab][ab]|: prior=Yes|ERK Text Text: ab,ab stmt=ok|ERK Text Text: ab,ab xml=Yes|ERK Text Text: ab,ab|ERK Text Text: ab,ab|[ab][ab]|:');
        O.Expect('name  ,ab', 'used=Yes|ERK Text Text: "",ab|ERK Text Text: "",ab|92068|[][ab]|: prior=Yes|ERK Text Text: "",ab stmt=ok|ERK Text Text: "",ab xml=Yes|ERK Text Text: "",ab|ERK Text Text: "",ab|[][ab]|:');
        O.Expect('name ab, ', 'used=Yes|ERK Text Text: ab,""|ERK Text Text: ab,""|92068|[ab][]|: prior=Yes|ERK Text Text: ab,"" stmt=ok|ERK Text Text: ab,"" xml=Yes|ERK Text Text: ab,""|ERK Text Text: ab,""|[ab][]|:');
        O.Expect('name  "ab", "ab"', 'used=Yes|ERK Text Text: ab,ab|ERK Text Text: ab,ab|92068|[ab][ab]|: prior=Yes|ERK Text Text: ab,ab stmt=ok|ERK Text Text: ab,ab xml=Yes|ERK Text Text: ab,ab|ERK Text Text: ab,ab|[ab][ab]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_IntegerDate_Values()
    // CLAIM: what Evaluate gives for all values, quoted values and fewer values than fields, for a key of the fields Integer, Date, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num 5,2024-01-02', '92069: 5,2024-01-02');
        Row(O, 'num "5","2024-01-02"', '92069: "5","2024-01-02"');
        Row(O, 'num 5', '92069: 5');
        Row(O, 'name 5,2024-01-02', 'ERK Integer Date: 5,2024-01-02');
        Row(O, 'name "5","2024-01-02"', 'ERK Integer Date: "5","2024-01-02"');
        Row(O, 'name 5', 'ERK Integer Date: 5');
        O.Expect('num 5,2024-01-02', 'used=Yes|ERK Integer Date: 5,01/02/24|ERK Integer Date: 5,2024-01-02|92069|[5][2024-01-02]|: prior=Yes|ERK Integer Date: 5,01/02/24 stmt=ok|ERK Integer Date: 5,01/02/24 xml=Yes|ERK Integer Date: 5,01/02/24|ERK Integer Date: 5,2024-01-02|[5][2024-01-02]|:');
        O.Expect('num "5","2024-01-02"', 'used=Yes|ERK Integer Date: 5,01/02/24|ERK Integer Date: 5,2024-01-02|92069|[5][2024-01-02]|: prior=Yes|ERK Integer Date: 5,01/02/24 stmt=ok|ERK Integer Date: 5,01/02/24 xml=Yes|ERK Integer Date: 5,01/02/24|ERK Integer Date: 5,2024-01-02|[5][2024-01-02]|:');
        O.Expect('num 5', 'used=Yes|ERK Integer Date: 5|ERK Integer Date: 5|92069|[5][]|: prior=Yes|ERK Integer Date: 5 stmt=ok|ERK Integer Date: 5 xml=Yes|ERK Integer Date: 5|ERK Integer Date: 5|[5][]|:');
        O.Expect('name 5,2024-01-02', 'used=Yes|ERK Integer Date: 5,01/02/24|ERK Integer Date: 5,2024-01-02|92069|[5][2024-01-02]|: prior=Yes|ERK Integer Date: 5,01/02/24 stmt=ok|ERK Integer Date: 5,01/02/24 xml=Yes|ERK Integer Date: 5,01/02/24|ERK Integer Date: 5,2024-01-02|[5][2024-01-02]|:');
        O.Expect('name "5","2024-01-02"', 'used=Yes|ERK Integer Date: 5,01/02/24|ERK Integer Date: 5,2024-01-02|92069|[5][2024-01-02]|: prior=Yes|ERK Integer Date: 5,01/02/24 stmt=ok|ERK Integer Date: 5,01/02/24 xml=Yes|ERK Integer Date: 5,01/02/24|ERK Integer Date: 5,2024-01-02|[5][2024-01-02]|:');
        O.Expect('name 5', 'used=Yes|ERK Integer Date: 5|ERK Integer Date: 5|92069|[5][]|: prior=Yes|ERK Integer Date: 5 stmt=ok|ERK Integer Date: 5 xml=Yes|ERK Integer Date: 5|ERK Integer Date: 5|[5][]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_IntegerDate_EmptyValues()
    // CLAIM: what Evaluate gives for an empty value in each place, not quoted and quoted, for a key of the fields Integer, Date, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num ,2024-01-02', '92069: ,2024-01-02');
        Row(O, 'num 5,', '92069: 5,');
        Row(O, 'num ,', '92069: ,');
        Row(O, 'num "",2024-01-02', '92069: "",2024-01-02');
        Row(O, 'num 5,""', '92069: 5,""');
        Row(O, 'name ,2024-01-02', 'ERK Integer Date: ,2024-01-02');
        Row(O, 'name 5,', 'ERK Integer Date: 5,');
        Row(O, 'name ,', 'ERK Integer Date: ,');
        Row(O, 'name "",2024-01-02', 'ERK Integer Date: "",2024-01-02');
        Row(O, 'name 5,""', 'ERK Integer Date: 5,""');
        O.Expect('num ,2024-01-02', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num 5,', 'used=Yes|ERK Integer Date: 5|ERK Integer Date: 5|92069|[5][]|: prior=Yes|ERK Integer Date: 5 stmt=ok|ERK Integer Date: 5 xml=Yes|ERK Integer Date: 5|ERK Integer Date: 5|[5][]|:');
        O.Expect('num ,', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num "",2024-01-02', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num 5,""', 'used=Yes|ERK Integer Date: 5,""|ERK Integer Date: 5,""|92069|[5][]|: prior=Yes|ERK Integer Date: 5,"" stmt=ok|ERK Integer Date: 5,"" xml=Yes|ERK Integer Date: 5,""|ERK Integer Date: 5,""|[5][]|:');
        O.Expect('name ,2024-01-02', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name 5,', 'used=Yes|ERK Integer Date: 5|ERK Integer Date: 5|92069|[5][]|: prior=Yes|ERK Integer Date: 5 stmt=ok|ERK Integer Date: 5 xml=Yes|ERK Integer Date: 5|ERK Integer Date: 5|[5][]|:');
        O.Expect('name ,', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name "",2024-01-02', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name 5,""', 'used=Yes|ERK Integer Date: 5,""|ERK Integer Date: 5,""|92069|[5][]|: prior=Yes|ERK Integer Date: 5,"" stmt=ok|ERK Integer Date: 5,"" xml=Yes|ERK Integer Date: 5,""|ERK Integer Date: 5,""|[5][]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_IntegerDate_Rejected()
    // CLAIM: what Evaluate gives for one value too many, a value that is none of its type in each place, an open quote and characters after a quote, for a key of the fields Integer, Date, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num 5,2024-01-02,B', '92069: 5,2024-01-02,B');
        Row(O, 'num 5,2024-01-02,', '92069: 5,2024-01-02,');
        Row(O, 'num abc,2024-01-02', '92069: abc,2024-01-02');
        Row(O, 'num 5,abc', '92069: 5,abc');
        Row(O, 'num 5,"2024-01-02', '92069: 5,"2024-01-02');
        Row(O, 'num 5,"2024-01-02"x', '92069: 5,"2024-01-02"x');
        Row(O, 'num "5,2024-01-02', '92069: "5,2024-01-02');
        Row(O, 'name 5,2024-01-02,B', 'ERK Integer Date: 5,2024-01-02,B');
        Row(O, 'name 5,2024-01-02,', 'ERK Integer Date: 5,2024-01-02,');
        Row(O, 'name abc,2024-01-02', 'ERK Integer Date: abc,2024-01-02');
        Row(O, 'name 5,abc', 'ERK Integer Date: 5,abc');
        Row(O, 'name 5,"2024-01-02', 'ERK Integer Date: 5,"2024-01-02');
        Row(O, 'name 5,"2024-01-02"x', 'ERK Integer Date: 5,"2024-01-02"x');
        Row(O, 'name "5,2024-01-02', 'ERK Integer Date: "5,2024-01-02');
        O.Expect('num 5,2024-01-02,B', 'used=No|||0||Evaluate:The value "92069: 5,2024-01-02,B" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "92069: 5,2024-01-02,B" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "92069: 5,2024-01-02,B" can''t be evaluated into type RecordID.');
        O.Expect('num 5,2024-01-02,', 'used=Yes|ERK Integer Date: 5,01/02/24|ERK Integer Date: 5,2024-01-02|92069|[5][2024-01-02]|: prior=Yes|ERK Integer Date: 5,01/02/24 stmt=ok|ERK Integer Date: 5,01/02/24 xml=Yes|ERK Integer Date: 5,01/02/24|ERK Integer Date: 5,2024-01-02|[5][2024-01-02]|:');
        O.Expect('num abc,2024-01-02', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Integer.');
        O.Expect('num 5,abc', 'used=No|||0||Evaluate:The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. xml=No||||Evaluate:The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('num 5,"2024-01-02', 'used=No|||0||Evaluate:The value "92069: 5,"2024-01-02" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "92069: 5,"2024-01-02" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "92069: 5,"2024-01-02" can''t be evaluated into type RecordID.');
        O.Expect('num 5,"2024-01-02"x', 'used=No|||0||Evaluate:The value "92069: 5,"2024-01-02"x" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "92069: 5,"2024-01-02"x" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "92069: 5,"2024-01-02"x" can''t be evaluated into type RecordID.');
        O.Expect('num "5,2024-01-02', 'used=No|||0||Evaluate:The value "92069: "5,2024-01-02" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "92069: "5,2024-01-02" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "92069: "5,2024-01-02" can''t be evaluated into type RecordID.');
        O.Expect('name 5,2024-01-02,B', 'used=No|||0||Evaluate:The value "ERK Integer Date: 5,2024-01-02,B" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "ERK Integer Date: 5,2024-01-02,B" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "ERK Integer Date: 5,2024-01-02,B" can''t be evaluated into type RecordID.');
        O.Expect('name 5,2024-01-02,', 'used=Yes|ERK Integer Date: 5,01/02/24|ERK Integer Date: 5,2024-01-02|92069|[5][2024-01-02]|: prior=Yes|ERK Integer Date: 5,01/02/24 stmt=ok|ERK Integer Date: 5,01/02/24 xml=Yes|ERK Integer Date: 5,01/02/24|ERK Integer Date: 5,2024-01-02|[5][2024-01-02]|:');
        O.Expect('name abc,2024-01-02', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Integer.');
        O.Expect('name 5,abc', 'used=No|||0||Evaluate:The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. xml=No||||Evaluate:The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('name 5,"2024-01-02', 'used=No|||0||Evaluate:The value "ERK Integer Date: 5,"2024-01-02" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "ERK Integer Date: 5,"2024-01-02" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "ERK Integer Date: 5,"2024-01-02" can''t be evaluated into type RecordID.');
        O.Expect('name 5,"2024-01-02"x', 'used=No|||0||Evaluate:The value "ERK Integer Date: 5,"2024-01-02"x" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "ERK Integer Date: 5,"2024-01-02"x" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "ERK Integer Date: 5,"2024-01-02"x" can''t be evaluated into type RecordID.');
        O.Expect('name "5,2024-01-02', 'used=No|||0||Evaluate:The value "ERK Integer Date: "5,2024-01-02" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "ERK Integer Date: "5,2024-01-02" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "ERK Integer Date: "5,2024-01-02" can''t be evaluated into type RecordID.');
        O.Verify();
    end;

    [Test]
    procedure RecordId_IntegerDate_Blanks()
    // CLAIM: what Evaluate gives for blanks around every value and blanks alone in each place, for a key of the fields Integer, Date, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num  5 , 2024-01-02 ', '92069:  5 , 2024-01-02 ');
        Row(O, 'num  ,2024-01-02', '92069:  ,2024-01-02');
        Row(O, 'num 5, ', '92069: 5, ');
        Row(O, 'num  "5", "2024-01-02"', '92069:  "5", "2024-01-02"');
        Row(O, 'name  5 , 2024-01-02 ', 'ERK Integer Date:  5 , 2024-01-02 ');
        Row(O, 'name  ,2024-01-02', 'ERK Integer Date:  ,2024-01-02');
        Row(O, 'name 5, ', 'ERK Integer Date: 5, ');
        Row(O, 'name  "5", "2024-01-02"', 'ERK Integer Date:  "5", "2024-01-02"');
        O.Expect('num  5 , 2024-01-02 ', 'used=Yes|ERK Integer Date: 5,01/02/24|ERK Integer Date: 5,2024-01-02|92069|[5][2024-01-02]|: prior=Yes|ERK Integer Date: 5,01/02/24 stmt=ok|ERK Integer Date: 5,01/02/24 xml=Yes|ERK Integer Date: 5,01/02/24|ERK Integer Date: 5,2024-01-02|[5][2024-01-02]|:');
        O.Expect('num  ,2024-01-02', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num 5, ', 'used=Yes|ERK Integer Date: 5,""|ERK Integer Date: 5,""|92069|[5][]|: prior=Yes|ERK Integer Date: 5,"" stmt=ok|ERK Integer Date: 5,"" xml=Yes|ERK Integer Date: 5,""|ERK Integer Date: 5,""|[5][]|:');
        O.Expect('num  "5", "2024-01-02"', 'used=Yes|ERK Integer Date: 5,01/02/24|ERK Integer Date: 5,2024-01-02|92069|[5][2024-01-02]|: prior=Yes|ERK Integer Date: 5,01/02/24 stmt=ok|ERK Integer Date: 5,01/02/24 xml=Yes|ERK Integer Date: 5,01/02/24|ERK Integer Date: 5,2024-01-02|[5][2024-01-02]|:');
        O.Expect('name  5 , 2024-01-02 ', 'used=Yes|ERK Integer Date: 5,01/02/24|ERK Integer Date: 5,2024-01-02|92069|[5][2024-01-02]|: prior=Yes|ERK Integer Date: 5,01/02/24 stmt=ok|ERK Integer Date: 5,01/02/24 xml=Yes|ERK Integer Date: 5,01/02/24|ERK Integer Date: 5,2024-01-02|[5][2024-01-02]|:');
        O.Expect('name  ,2024-01-02', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name 5, ', 'used=Yes|ERK Integer Date: 5,""|ERK Integer Date: 5,""|92069|[5][]|: prior=Yes|ERK Integer Date: 5,"" stmt=ok|ERK Integer Date: 5,"" xml=Yes|ERK Integer Date: 5,""|ERK Integer Date: 5,""|[5][]|:');
        O.Expect('name  "5", "2024-01-02"', 'used=Yes|ERK Integer Date: 5,01/02/24|ERK Integer Date: 5,2024-01-02|92069|[5][2024-01-02]|: prior=Yes|ERK Integer Date: 5,01/02/24 stmt=ok|ERK Integer Date: 5,01/02/24 xml=Yes|ERK Integer Date: 5,01/02/24|ERK Integer Date: 5,2024-01-02|[5][2024-01-02]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_TwoIntegersText_Values()
    // CLAIM: what Evaluate gives for all values, quoted values and fewer values than fields, for a key of the fields Integer, Integer, Text, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num 5,5,ab', '92070: 5,5,ab');
        Row(O, 'num "5","5","ab"', '92070: "5","5","ab"');
        Row(O, 'num 5', '92070: 5');
        Row(O, 'num 5,5', '92070: 5,5');
        Row(O, 'name 5,5,ab', 'ERK Integer Integer Text: 5,5,ab');
        Row(O, 'name "5","5","ab"', 'ERK Integer Integer Text: "5","5","ab"');
        Row(O, 'name 5', 'ERK Integer Integer Text: 5');
        Row(O, 'name 5,5', 'ERK Integer Integer Text: 5,5');
        O.Expect('num 5,5,ab', 'used=Yes|ERK Integer Integer Text: 5,5,ab|ERK Integer Integer Text: 5,5,ab|92070|[5][5][ab]|: prior=Yes|ERK Integer Integer Text: 5,5,ab stmt=ok|ERK Integer Integer Text: 5,5,ab xml=Yes|ERK Integer Integer Text: 5,5,ab|ERK Integer Integer Text: 5,5,ab|[5][5][ab]|:');
        O.Expect('num "5","5","ab"', 'used=Yes|ERK Integer Integer Text: 5,5,ab|ERK Integer Integer Text: 5,5,ab|92070|[5][5][ab]|: prior=Yes|ERK Integer Integer Text: 5,5,ab stmt=ok|ERK Integer Integer Text: 5,5,ab xml=Yes|ERK Integer Integer Text: 5,5,ab|ERK Integer Integer Text: 5,5,ab|[5][5][ab]|:');
        O.Expect('num 5', 'used=Yes|ERK Integer Integer Text: 5|ERK Integer Integer Text: 5|92070|[5][0][]|: prior=Yes|ERK Integer Integer Text: 5 stmt=ok|ERK Integer Integer Text: 5 xml=Yes|ERK Integer Integer Text: 5|ERK Integer Integer Text: 5|[5][0][]|:');
        O.Expect('num 5,5', 'used=Yes|ERK Integer Integer Text: 5,5|ERK Integer Integer Text: 5,5|92070|[5][5][]|: prior=Yes|ERK Integer Integer Text: 5,5 stmt=ok|ERK Integer Integer Text: 5,5 xml=Yes|ERK Integer Integer Text: 5,5|ERK Integer Integer Text: 5,5|[5][5][]|:');
        O.Expect('name 5,5,ab', 'used=Yes|ERK Integer Integer Text: 5,5,ab|ERK Integer Integer Text: 5,5,ab|92070|[5][5][ab]|: prior=Yes|ERK Integer Integer Text: 5,5,ab stmt=ok|ERK Integer Integer Text: 5,5,ab xml=Yes|ERK Integer Integer Text: 5,5,ab|ERK Integer Integer Text: 5,5,ab|[5][5][ab]|:');
        O.Expect('name "5","5","ab"', 'used=Yes|ERK Integer Integer Text: 5,5,ab|ERK Integer Integer Text: 5,5,ab|92070|[5][5][ab]|: prior=Yes|ERK Integer Integer Text: 5,5,ab stmt=ok|ERK Integer Integer Text: 5,5,ab xml=Yes|ERK Integer Integer Text: 5,5,ab|ERK Integer Integer Text: 5,5,ab|[5][5][ab]|:');
        O.Expect('name 5', 'used=Yes|ERK Integer Integer Text: 5|ERK Integer Integer Text: 5|92070|[5][0][]|: prior=Yes|ERK Integer Integer Text: 5 stmt=ok|ERK Integer Integer Text: 5 xml=Yes|ERK Integer Integer Text: 5|ERK Integer Integer Text: 5|[5][0][]|:');
        O.Expect('name 5,5', 'used=Yes|ERK Integer Integer Text: 5,5|ERK Integer Integer Text: 5,5|92070|[5][5][]|: prior=Yes|ERK Integer Integer Text: 5,5 stmt=ok|ERK Integer Integer Text: 5,5 xml=Yes|ERK Integer Integer Text: 5,5|ERK Integer Integer Text: 5,5|[5][5][]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_TwoIntegersText_EmptyValues()
    // CLAIM: what Evaluate gives for an empty value in each place, not quoted and quoted, for a key of the fields Integer, Integer, Text, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num ,5,ab', '92070: ,5,ab');
        Row(O, 'num 5,,ab', '92070: 5,,ab');
        Row(O, 'num 5,5,', '92070: 5,5,');
        Row(O, 'num ,,', '92070: ,,');
        Row(O, 'num "",5,ab', '92070: "",5,ab');
        Row(O, 'num 5,"",ab', '92070: 5,"",ab');
        Row(O, 'num 5,5,""', '92070: 5,5,""');
        Row(O, 'name ,5,ab', 'ERK Integer Integer Text: ,5,ab');
        Row(O, 'name 5,,ab', 'ERK Integer Integer Text: 5,,ab');
        Row(O, 'name 5,5,', 'ERK Integer Integer Text: 5,5,');
        Row(O, 'name ,,', 'ERK Integer Integer Text: ,,');
        Row(O, 'name "",5,ab', 'ERK Integer Integer Text: "",5,ab');
        Row(O, 'name 5,"",ab', 'ERK Integer Integer Text: 5,"",ab');
        Row(O, 'name 5,5,""', 'ERK Integer Integer Text: 5,5,""');
        O.Expect('num ,5,ab', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num 5,,ab', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num 5,5,', 'used=Yes|ERK Integer Integer Text: 5,5|ERK Integer Integer Text: 5,5|92070|[5][5][]|: prior=Yes|ERK Integer Integer Text: 5,5 stmt=ok|ERK Integer Integer Text: 5,5 xml=Yes|ERK Integer Integer Text: 5,5|ERK Integer Integer Text: 5,5|[5][5][]|:');
        O.Expect('num ,,', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num "",5,ab', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num 5,"",ab', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num 5,5,""', 'used=Yes|ERK Integer Integer Text: 5,5,""|ERK Integer Integer Text: 5,5,""|92070|[5][5][]|: prior=Yes|ERK Integer Integer Text: 5,5,"" stmt=ok|ERK Integer Integer Text: 5,5,"" xml=Yes|ERK Integer Integer Text: 5,5,""|ERK Integer Integer Text: 5,5,""|[5][5][]|:');
        O.Expect('name ,5,ab', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name 5,,ab', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name 5,5,', 'used=Yes|ERK Integer Integer Text: 5,5|ERK Integer Integer Text: 5,5|92070|[5][5][]|: prior=Yes|ERK Integer Integer Text: 5,5 stmt=ok|ERK Integer Integer Text: 5,5 xml=Yes|ERK Integer Integer Text: 5,5|ERK Integer Integer Text: 5,5|[5][5][]|:');
        O.Expect('name ,,', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name "",5,ab', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name 5,"",ab', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name 5,5,""', 'used=Yes|ERK Integer Integer Text: 5,5,""|ERK Integer Integer Text: 5,5,""|92070|[5][5][]|: prior=Yes|ERK Integer Integer Text: 5,5,"" stmt=ok|ERK Integer Integer Text: 5,5,"" xml=Yes|ERK Integer Integer Text: 5,5,""|ERK Integer Integer Text: 5,5,""|[5][5][]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_TwoIntegersText_Rejected()
    // CLAIM: what Evaluate gives for one value too many, a value that is none of its type in each place, an open quote and characters after a quote, for a key of the fields Integer, Integer, Text, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num 5,5,ab,B', '92070: 5,5,ab,B');
        Row(O, 'num 5,5,ab,', '92070: 5,5,ab,');
        Row(O, 'num abc,5,ab', '92070: abc,5,ab');
        Row(O, 'num 5,abc,ab', '92070: 5,abc,ab');
        Row(O, 'num 5,5,abc', '92070: 5,5,abc');
        Row(O, 'num 5,5,"ab', '92070: 5,5,"ab');
        Row(O, 'num 5,5,"ab"x', '92070: 5,5,"ab"x');
        Row(O, 'num "5,5,ab', '92070: "5,5,ab');
        Row(O, 'name 5,5,ab,B', 'ERK Integer Integer Text: 5,5,ab,B');
        Row(O, 'name 5,5,ab,', 'ERK Integer Integer Text: 5,5,ab,');
        Row(O, 'name abc,5,ab', 'ERK Integer Integer Text: abc,5,ab');
        Row(O, 'name 5,abc,ab', 'ERK Integer Integer Text: 5,abc,ab');
        Row(O, 'name 5,5,abc', 'ERK Integer Integer Text: 5,5,abc');
        Row(O, 'name 5,5,"ab', 'ERK Integer Integer Text: 5,5,"ab');
        Row(O, 'name 5,5,"ab"x', 'ERK Integer Integer Text: 5,5,"ab"x');
        Row(O, 'name "5,5,ab', 'ERK Integer Integer Text: "5,5,ab');
        O.Expect('num 5,5,ab,B', 'used=No|||0||Evaluate:The value "92070: 5,5,ab,B" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "92070: 5,5,ab,B" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "92070: 5,5,ab,B" can''t be evaluated into type RecordID.');
        O.Expect('num 5,5,ab,', 'used=Yes|ERK Integer Integer Text: 5,5,ab|ERK Integer Integer Text: 5,5,ab|92070|[5][5][ab]|: prior=Yes|ERK Integer Integer Text: 5,5,ab stmt=ok|ERK Integer Integer Text: 5,5,ab xml=Yes|ERK Integer Integer Text: 5,5,ab|ERK Integer Integer Text: 5,5,ab|[5][5][ab]|:');
        O.Expect('num abc,5,ab', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Integer.');
        O.Expect('num 5,abc,ab', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Integer.');
        O.Expect('num 5,5,abc', 'used=Yes|ERK Integer Integer Text: 5,5,abc|ERK Integer Integer Text: 5,5,abc|92070|[5][5][abc]|: prior=Yes|ERK Integer Integer Text: 5,5,abc stmt=ok|ERK Integer Integer Text: 5,5,abc xml=Yes|ERK Integer Integer Text: 5,5,abc|ERK Integer Integer Text: 5,5,abc|[5][5][abc]|:');
        O.Expect('num 5,5,"ab', 'used=No|||0||Evaluate:The value "92070: 5,5,"ab" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "92070: 5,5,"ab" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "92070: 5,5,"ab" can''t be evaluated into type RecordID.');
        O.Expect('num 5,5,"ab"x', 'used=No|||0||Evaluate:The value "92070: 5,5,"ab"x" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "92070: 5,5,"ab"x" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "92070: 5,5,"ab"x" can''t be evaluated into type RecordID.');
        O.Expect('num "5,5,ab', 'used=No|||0||Evaluate:The value "92070: "5,5,ab" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "92070: "5,5,ab" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "92070: "5,5,ab" can''t be evaluated into type RecordID.');
        O.Expect('name 5,5,ab,B', 'used=No|||0||Evaluate:The value "ERK Integer Integer Text: 5,5,ab,B" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "ERK Integer Integer Text: 5,5,ab,B" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "ERK Integer Integer Text: 5,5,ab,B" can''t be evaluated into type RecordID.');
        O.Expect('name 5,5,ab,', 'used=Yes|ERK Integer Integer Text: 5,5,ab|ERK Integer Integer Text: 5,5,ab|92070|[5][5][ab]|: prior=Yes|ERK Integer Integer Text: 5,5,ab stmt=ok|ERK Integer Integer Text: 5,5,ab xml=Yes|ERK Integer Integer Text: 5,5,ab|ERK Integer Integer Text: 5,5,ab|[5][5][ab]|:');
        O.Expect('name abc,5,ab', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Integer.');
        O.Expect('name 5,abc,ab', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Integer.');
        O.Expect('name 5,5,abc', 'used=Yes|ERK Integer Integer Text: 5,5,abc|ERK Integer Integer Text: 5,5,abc|92070|[5][5][abc]|: prior=Yes|ERK Integer Integer Text: 5,5,abc stmt=ok|ERK Integer Integer Text: 5,5,abc xml=Yes|ERK Integer Integer Text: 5,5,abc|ERK Integer Integer Text: 5,5,abc|[5][5][abc]|:');
        O.Expect('name 5,5,"ab', 'used=No|||0||Evaluate:The value "ERK Integer Integer Text: 5,5,"ab" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "ERK Integer Integer Text: 5,5,"ab" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "ERK Integer Integer Text: 5,5,"ab" can''t be evaluated into type RecordID.');
        O.Expect('name 5,5,"ab"x', 'used=No|||0||Evaluate:The value "ERK Integer Integer Text: 5,5,"ab"x" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "ERK Integer Integer Text: 5,5,"ab"x" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "ERK Integer Integer Text: 5,5,"ab"x" can''t be evaluated into type RecordID.');
        O.Expect('name "5,5,ab', 'used=No|||0||Evaluate:The value "ERK Integer Integer Text: "5,5,ab" can''t be evaluated into type RecordID. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "ERK Integer Integer Text: "5,5,ab" can''t be evaluated into type RecordID. xml=No||||Evaluate:The value "ERK Integer Integer Text: "5,5,ab" can''t be evaluated into type RecordID.');
        O.Verify();
    end;

    [Test]
    procedure RecordId_TwoIntegersText_Blanks()
    // CLAIM: what Evaluate gives for blanks around every value and blanks alone in each place, for a key of the fields Integer, Integer, Text, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num  5 , 5 , ab ', '92070:  5 , 5 , ab ');
        Row(O, 'num  ,5,ab', '92070:  ,5,ab');
        Row(O, 'num 5, ,ab', '92070: 5, ,ab');
        Row(O, 'num 5,5, ', '92070: 5,5, ');
        Row(O, 'num  "5", "5", "ab"', '92070:  "5", "5", "ab"');
        Row(O, 'name  5 , 5 , ab ', 'ERK Integer Integer Text:  5 , 5 , ab ');
        Row(O, 'name  ,5,ab', 'ERK Integer Integer Text:  ,5,ab');
        Row(O, 'name 5, ,ab', 'ERK Integer Integer Text: 5, ,ab');
        Row(O, 'name 5,5, ', 'ERK Integer Integer Text: 5,5, ');
        Row(O, 'name  "5", "5", "ab"', 'ERK Integer Integer Text:  "5", "5", "ab"');
        O.Expect('num  5 , 5 , ab ', 'used=Yes|ERK Integer Integer Text: 5,5,ab|ERK Integer Integer Text: 5,5,ab|92070|[5][5][ab]|: prior=Yes|ERK Integer Integer Text: 5,5,ab stmt=ok|ERK Integer Integer Text: 5,5,ab xml=Yes|ERK Integer Integer Text: 5,5,ab|ERK Integer Integer Text: 5,5,ab|[5][5][ab]|:');
        O.Expect('num  ,5,ab', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num 5, ,ab', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num 5,5, ', 'used=Yes|ERK Integer Integer Text: 5,5,""|ERK Integer Integer Text: 5,5,""|92070|[5][5][]|: prior=Yes|ERK Integer Integer Text: 5,5,"" stmt=ok|ERK Integer Integer Text: 5,5,"" xml=Yes|ERK Integer Integer Text: 5,5,""|ERK Integer Integer Text: 5,5,""|[5][5][]|:');
        O.Expect('num  "5", "5", "ab"', 'used=Yes|ERK Integer Integer Text: 5,5,ab|ERK Integer Integer Text: 5,5,ab|92070|[5][5][ab]|: prior=Yes|ERK Integer Integer Text: 5,5,ab stmt=ok|ERK Integer Integer Text: 5,5,ab xml=Yes|ERK Integer Integer Text: 5,5,ab|ERK Integer Integer Text: 5,5,ab|[5][5][ab]|:');
        O.Expect('name  5 , 5 , ab ', 'used=Yes|ERK Integer Integer Text: 5,5,ab|ERK Integer Integer Text: 5,5,ab|92070|[5][5][ab]|: prior=Yes|ERK Integer Integer Text: 5,5,ab stmt=ok|ERK Integer Integer Text: 5,5,ab xml=Yes|ERK Integer Integer Text: 5,5,ab|ERK Integer Integer Text: 5,5,ab|[5][5][ab]|:');
        O.Expect('name  ,5,ab', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name 5, ,ab', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name 5,5, ', 'used=Yes|ERK Integer Integer Text: 5,5,""|ERK Integer Integer Text: 5,5,""|92070|[5][5][]|: prior=Yes|ERK Integer Integer Text: 5,5,"" stmt=ok|ERK Integer Integer Text: 5,5,"" xml=Yes|ERK Integer Integer Text: 5,5,""|ERK Integer Integer Text: 5,5,""|[5][5][]|:');
        O.Expect('name  "5", "5", "ab"', 'used=Yes|ERK Integer Integer Text: 5,5,ab|ERK Integer Integer Text: 5,5,ab|92070|[5][5][ab]|: prior=Yes|ERK Integer Integer Text: 5,5,ab stmt=ok|ERK Integer Integer Text: 5,5,ab xml=Yes|ERK Integer Integer Text: 5,5,ab|ERK Integer Integer Text: 5,5,ab|[5][5][ab]|:');
        O.Verify();
    end;

    local procedure Tab(): Text
    var
        C: Char;
    begin
        C := 9;
        exit(Format(C));
    end;

    [Test]
    procedure RecordId_Blanks_Code_More()
    // CLAIM: what Evaluate gives for ten blanks around a Code value, for a key text of blanks alone, and for a rejected value with blanks around it, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num           A          ', '92010:           A          ');
        Row(O, 'num  ', '92010:  ');
        Row(O, 'num           ', '92010:           ');
        Row(O, 'num   ABCDEFGHIJKLMNOPQRSTU  ', '92010:   ABCDEFGHIJKLMNOPQRSTU  ');
        Row(O, 'num  "ABCDEFGHIJKLMNOPQRSTU" ', '92010:  "ABCDEFGHIJKLMNOPQRSTU" ');
        Row(O, 'num " ABCDEFGHIJKLMNOPQRSTU "', '92010: " ABCDEFGHIJKLMNOPQRSTU "');
        Row(O, 'name           A          ', 'ERK Code:           A          ');
        Row(O, 'name  ', 'ERK Code:  ');
        Row(O, 'name           ', 'ERK Code:           ');
        Row(O, 'name   ABCDEFGHIJKLMNOPQRSTU  ', 'ERK Code:   ABCDEFGHIJKLMNOPQRSTU  ');
        Row(O, 'name  "ABCDEFGHIJKLMNOPQRSTU" ', 'ERK Code:  "ABCDEFGHIJKLMNOPQRSTU" ');
        Row(O, 'name " ABCDEFGHIJKLMNOPQRSTU "', 'ERK Code: " ABCDEFGHIJKLMNOPQRSTU "');
        O.Expect('num           A          ', 'used=Yes|ERK Code: A|ERK Code: A|92010|[A]|: prior=Yes|ERK Code: A stmt=ok|ERK Code: A xml=Yes|ERK Code: A|ERK Code: A|[A]|:');
        O.Expect('num  ', 'used=Yes|ERK Code|ERK Code|92010|[]|: prior=Yes|ERK Code stmt=ok|ERK Code xml=Yes|ERK Code|ERK Code|[]|:');
        O.Expect('num           ', 'used=Yes|ERK Code|ERK Code|92010|[]|: prior=Yes|ERK Code stmt=ok|ERK Code xml=Yes|ERK Code|ERK Code|[]|:');
        O.Expect('num   ABCDEFGHIJKLMNOPQRSTU  ', 'used=No|||0||StringLengthExceeded:The length of the string is 21, but it must be less than or equal to 20 characters. Value: ABCDEFGHIJKLMNOPQRSTU prior=No|ERK Code: P stmt=err|ERK Code: P|StringLengthExceeded:The length of the string is 21, but it must be less than or equal to 20 characters. Value: ABCDEFGHIJKLMNOPQRSTU xml=No||||StringLengthExceeded:The length of the string is 21, but it must be less than or equal to 20 characters. Value: ABCDEFGHIJKLMNOPQRSTU');
        O.Expect('num  "ABCDEFGHIJKLMNOPQRSTU" ', 'used=No|||0||StringLengthExceeded:The length of the string is 21, but it must be less than or equal to 20 characters. Value: ABCDEFGHIJKLMNOPQRSTU prior=No|ERK Code: P stmt=err|ERK Code: P|StringLengthExceeded:The length of the string is 21, but it must be less than or equal to 20 characters. Value: ABCDEFGHIJKLMNOPQRSTU xml=No||||StringLengthExceeded:The length of the string is 21, but it must be less than or equal to 20 characters. Value: ABCDEFGHIJKLMNOPQRSTU');
        O.Expect('num " ABCDEFGHIJKLMNOPQRSTU "', 'used=No|||0||StringLengthExceeded:The length of the string is 21, but it must be less than or equal to 20 characters. Value: ABCDEFGHIJKLMNOPQRSTU prior=No|ERK Code: P stmt=err|ERK Code: P|StringLengthExceeded:The length of the string is 21, but it must be less than or equal to 20 characters. Value: ABCDEFGHIJKLMNOPQRSTU xml=No||||StringLengthExceeded:The length of the string is 21, but it must be less than or equal to 20 characters. Value: ABCDEFGHIJKLMNOPQRSTU');
        O.Expect('name           A          ', 'used=Yes|ERK Code: A|ERK Code: A|92010|[A]|: prior=Yes|ERK Code: A stmt=ok|ERK Code: A xml=Yes|ERK Code: A|ERK Code: A|[A]|:');
        O.Expect('name  ', 'used=Yes|ERK Code|ERK Code|92010|[]|: prior=Yes|ERK Code stmt=ok|ERK Code xml=Yes|ERK Code|ERK Code|[]|:');
        O.Expect('name           ', 'used=Yes|ERK Code|ERK Code|92010|[]|: prior=Yes|ERK Code stmt=ok|ERK Code xml=Yes|ERK Code|ERK Code|[]|:');
        O.Expect('name   ABCDEFGHIJKLMNOPQRSTU  ', 'used=No|||0||StringLengthExceeded:The length of the string is 21, but it must be less than or equal to 20 characters. Value: ABCDEFGHIJKLMNOPQRSTU prior=No|ERK Code: P stmt=err|ERK Code: P|StringLengthExceeded:The length of the string is 21, but it must be less than or equal to 20 characters. Value: ABCDEFGHIJKLMNOPQRSTU xml=No||||StringLengthExceeded:The length of the string is 21, but it must be less than or equal to 20 characters. Value: ABCDEFGHIJKLMNOPQRSTU');
        O.Expect('name  "ABCDEFGHIJKLMNOPQRSTU" ', 'used=No|||0||StringLengthExceeded:The length of the string is 21, but it must be less than or equal to 20 characters. Value: ABCDEFGHIJKLMNOPQRSTU prior=No|ERK Code: P stmt=err|ERK Code: P|StringLengthExceeded:The length of the string is 21, but it must be less than or equal to 20 characters. Value: ABCDEFGHIJKLMNOPQRSTU xml=No||||StringLengthExceeded:The length of the string is 21, but it must be less than or equal to 20 characters. Value: ABCDEFGHIJKLMNOPQRSTU');
        O.Expect('name " ABCDEFGHIJKLMNOPQRSTU "', 'used=No|||0||StringLengthExceeded:The length of the string is 21, but it must be less than or equal to 20 characters. Value: ABCDEFGHIJKLMNOPQRSTU prior=No|ERK Code: P stmt=err|ERK Code: P|StringLengthExceeded:The length of the string is 21, but it must be less than or equal to 20 characters. Value: ABCDEFGHIJKLMNOPQRSTU xml=No||||StringLengthExceeded:The length of the string is 21, but it must be less than or equal to 20 characters. Value: ABCDEFGHIJKLMNOPQRSTU');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Tabs_Code()
    // CLAIM: what Evaluate gives for a tab beside a Code value, outside and inside quotes, and for a tab alone, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num {TAB}A', '92010: ' + Tab() + 'A');
        Row(O, 'num A{TAB}', '92010: A' + Tab());
        Row(O, 'num {TAB}"A"', '92010: ' + Tab() + '"A"');
        Row(O, 'num "A"{TAB}', '92010: "A"' + Tab());
        Row(O, 'num "{TAB}A{TAB}"', '92010: "' + Tab() + 'A' + Tab() + '"');
        Row(O, 'num {TAB}', '92010: ' + Tab());
        Row(O, 'name {TAB}A', 'ERK Code: ' + Tab() + 'A');
        Row(O, 'name A{TAB}', 'ERK Code: A' + Tab());
        Row(O, 'name {TAB}"A"', 'ERK Code: ' + Tab() + '"A"');
        Row(O, 'name "A"{TAB}', 'ERK Code: "A"' + Tab());
        Row(O, 'name "{TAB}A{TAB}"', 'ERK Code: "' + Tab() + 'A' + Tab() + '"');
        Row(O, 'name {TAB}', 'ERK Code: ' + Tab());
        O.Expect('num {TAB}A', 'used=Yes|ERK Code: A|ERK Code: A|92010|[A]|: prior=Yes|ERK Code: A stmt=ok|ERK Code: A xml=Yes|ERK Code: A|ERK Code: A|[A]|:');
        O.Expect('num A{TAB}', 'used=Yes|ERK Code: A|ERK Code: A|92010|[A]|: prior=Yes|ERK Code: A stmt=ok|ERK Code: A xml=Yes|ERK Code: A|ERK Code: A|[A]|:');
        O.Expect('num {TAB}"A"', 'used=Yes|ERK Code: A|ERK Code: A|92010|[A]|: prior=Yes|ERK Code: A stmt=ok|ERK Code: A xml=Yes|ERK Code: A|ERK Code: A|[A]|:');
        O.Expect('num "A"{TAB}', 'used=Yes|ERK Code: A|ERK Code: A|92010|[A]|: prior=Yes|ERK Code: A stmt=ok|ERK Code: A xml=Yes|ERK Code: A|ERK Code: A|[A]|:');
        O.Expect('num "{TAB}A{TAB}"', 'used=Yes|ERK Code: A|ERK Code: A|92010|[A]|: prior=Yes|ERK Code: A stmt=ok|ERK Code: A xml=Yes|ERK Code: A|ERK Code: A|[A]|:');
        O.Expect('num {TAB}', 'used=Yes|ERK Code|ERK Code|92010|[]|: prior=Yes|ERK Code stmt=ok|ERK Code xml=Yes|ERK Code|ERK Code|[]|:');
        O.Expect('name {TAB}A', 'used=Yes|ERK Code: A|ERK Code: A|92010|[A]|: prior=Yes|ERK Code: A stmt=ok|ERK Code: A xml=Yes|ERK Code: A|ERK Code: A|[A]|:');
        O.Expect('name A{TAB}', 'used=Yes|ERK Code: A|ERK Code: A|92010|[A]|: prior=Yes|ERK Code: A stmt=ok|ERK Code: A xml=Yes|ERK Code: A|ERK Code: A|[A]|:');
        O.Expect('name {TAB}"A"', 'used=Yes|ERK Code: A|ERK Code: A|92010|[A]|: prior=Yes|ERK Code: A stmt=ok|ERK Code: A xml=Yes|ERK Code: A|ERK Code: A|[A]|:');
        O.Expect('name "A"{TAB}', 'used=Yes|ERK Code: A|ERK Code: A|92010|[A]|: prior=Yes|ERK Code: A stmt=ok|ERK Code: A xml=Yes|ERK Code: A|ERK Code: A|[A]|:');
        O.Expect('name "{TAB}A{TAB}"', 'used=Yes|ERK Code: A|ERK Code: A|92010|[A]|: prior=Yes|ERK Code: A stmt=ok|ERK Code: A xml=Yes|ERK Code: A|ERK Code: A|[A]|:');
        O.Expect('name {TAB}', 'used=Yes|ERK Code|ERK Code|92010|[]|: prior=Yes|ERK Code stmt=ok|ERK Code xml=Yes|ERK Code|ERK Code|[]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Blanks_Text_More()
    // CLAIM: what Evaluate gives for ten blanks around a Text value, for a key text of blanks alone, and for a rejected value with blanks around it, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num           ab          ', '92011:           ab          ');
        Row(O, 'num  ', '92011:  ');
        Row(O, 'num           ', '92011:           ');
        Row(O, 'num   ABCDEFGHIJKLMNOPQRSTU  ', '92011:   ABCDEFGHIJKLMNOPQRSTU  ');
        Row(O, 'num  "ABCDEFGHIJKLMNOPQRSTU" ', '92011:  "ABCDEFGHIJKLMNOPQRSTU" ');
        Row(O, 'num " ABCDEFGHIJKLMNOPQRSTU "', '92011: " ABCDEFGHIJKLMNOPQRSTU "');
        Row(O, 'num two A, ABCDEFGHIJKLMNOPQRSTU ', '92033: A, ABCDEFGHIJKLMNOPQRSTU ');
        Row(O, 'num two A,          ab          ', '92033: A,          ab          ');
        Row(O, 'num two A,          ', '92033: A,          ');
        Row(O, 'name           ab          ', 'ERK Text:           ab          ');
        Row(O, 'name  ', 'ERK Text:  ');
        Row(O, 'name           ', 'ERK Text:           ');
        Row(O, 'name   ABCDEFGHIJKLMNOPQRSTU  ', 'ERK Text:   ABCDEFGHIJKLMNOPQRSTU  ');
        Row(O, 'name  "ABCDEFGHIJKLMNOPQRSTU" ', 'ERK Text:  "ABCDEFGHIJKLMNOPQRSTU" ');
        Row(O, 'name " ABCDEFGHIJKLMNOPQRSTU "', 'ERK Text: " ABCDEFGHIJKLMNOPQRSTU "');
        Row(O, 'name two A, ABCDEFGHIJKLMNOPQRSTU ', 'ERK Code Text: A, ABCDEFGHIJKLMNOPQRSTU ');
        Row(O, 'name two A,          ab          ', 'ERK Code Text: A,          ab          ');
        Row(O, 'name two A,          ', 'ERK Code Text: A,          ');
        O.Expect('num           ab          ', 'used=Yes|ERK Text: ab|ERK Text: ab|92011|[ab]|: prior=Yes|ERK Text: ab stmt=ok|ERK Text: ab xml=Yes|ERK Text: ab|ERK Text: ab|[ab]|:');
        O.Expect('num  ', 'used=Yes|ERK Text|ERK Text|92011|[]|: prior=Yes|ERK Text stmt=ok|ERK Text xml=Yes|ERK Text|ERK Text|[]|:');
        O.Expect('num           ', 'used=Yes|ERK Text|ERK Text|92011|[]|: prior=Yes|ERK Text stmt=ok|ERK Text xml=Yes|ERK Text|ERK Text|[]|:');
        O.Expect('num   ABCDEFGHIJKLMNOPQRSTU  ', 'used=Yes|ERK Text: ABCDEFGHIJKLMNOPQRSTU|ERK Text: ABCDEFGHIJKLMNOPQRSTU|92011|[ABCDEFGHIJKLMNOPQRSTU]|: prior=Yes|ERK Text: ABCDEFGHIJKLMNOPQRSTU stmt=ok|ERK Text: ABCDEFGHIJKLMNOPQRSTU xml=Yes|ERK Text: ABCDEFGHIJKLMNOPQRSTU|ERK Text: ABCDEFGHIJKLMNOPQRSTU|[ABCDEFGHIJKLMNOPQRSTU]|:');
        O.Expect('num  "ABCDEFGHIJKLMNOPQRSTU" ', 'used=Yes|ERK Text: ABCDEFGHIJKLMNOPQRSTU|ERK Text: ABCDEFGHIJKLMNOPQRSTU|92011|[ABCDEFGHIJKLMNOPQRSTU]|: prior=Yes|ERK Text: ABCDEFGHIJKLMNOPQRSTU stmt=ok|ERK Text: ABCDEFGHIJKLMNOPQRSTU xml=Yes|ERK Text: ABCDEFGHIJKLMNOPQRSTU|ERK Text: ABCDEFGHIJKLMNOPQRSTU|[ABCDEFGHIJKLMNOPQRSTU]|:');
        O.Expect('num " ABCDEFGHIJKLMNOPQRSTU "', 'used=Yes|ERK Text: " ABCDEFGHIJKLMNOPQRSTU "|ERK Text: " ABCDEFGHIJKLMNOPQRSTU "|92011|[ ABCDEFGHIJKLMNOPQRSTU ]|: prior=Yes|ERK Text: " ABCDEFGHIJKLMNOPQRSTU " stmt=ok|ERK Text: " ABCDEFGHIJKLMNOPQRSTU " xml=Yes|ERK Text: " ABCDEFGHIJKLMNOPQRSTU "|ERK Text: " ABCDEFGHIJKLMNOPQRSTU "|[ ABCDEFGHIJKLMNOPQRSTU ]|:');
        O.Expect('num two A, ABCDEFGHIJKLMNOPQRSTU ', 'used=Yes|ERK Code Text: A,ABCDEFGHIJKLMNOPQRSTU|ERK Code Text: A,ABCDEFGHIJKLMNOPQRSTU|92033|[A][ABCDEFGHIJKLMNOPQRSTU]|: prior=Yes|ERK Code Text: A,ABCDEFGHIJKLMNOPQRSTU stmt=ok|ERK Code Text: A,ABCDEFGHIJKLMNOPQRSTU xml=Yes|ERK Code Text: A,ABCDEFGHIJKLMNOPQRSTU|ERK Code Text: A,ABCDEFGHIJKLMNOPQRSTU|[A][ABCDEFGHIJKLMNOPQRSTU]|:');
        O.Expect('num two A,          ab          ', 'used=Yes|ERK Code Text: A,ab|ERK Code Text: A,ab|92033|[A][ab]|: prior=Yes|ERK Code Text: A,ab stmt=ok|ERK Code Text: A,ab xml=Yes|ERK Code Text: A,ab|ERK Code Text: A,ab|[A][ab]|:');
        O.Expect('num two A,          ', 'used=Yes|ERK Code Text: A,""|ERK Code Text: A,""|92033|[A][]|: prior=Yes|ERK Code Text: A,"" stmt=ok|ERK Code Text: A,"" xml=Yes|ERK Code Text: A,""|ERK Code Text: A,""|[A][]|:');
        O.Expect('name           ab          ', 'used=Yes|ERK Text: ab|ERK Text: ab|92011|[ab]|: prior=Yes|ERK Text: ab stmt=ok|ERK Text: ab xml=Yes|ERK Text: ab|ERK Text: ab|[ab]|:');
        O.Expect('name  ', 'used=Yes|ERK Text|ERK Text|92011|[]|: prior=Yes|ERK Text stmt=ok|ERK Text xml=Yes|ERK Text|ERK Text|[]|:');
        O.Expect('name           ', 'used=Yes|ERK Text|ERK Text|92011|[]|: prior=Yes|ERK Text stmt=ok|ERK Text xml=Yes|ERK Text|ERK Text|[]|:');
        O.Expect('name   ABCDEFGHIJKLMNOPQRSTU  ', 'used=Yes|ERK Text: ABCDEFGHIJKLMNOPQRSTU|ERK Text: ABCDEFGHIJKLMNOPQRSTU|92011|[ABCDEFGHIJKLMNOPQRSTU]|: prior=Yes|ERK Text: ABCDEFGHIJKLMNOPQRSTU stmt=ok|ERK Text: ABCDEFGHIJKLMNOPQRSTU xml=Yes|ERK Text: ABCDEFGHIJKLMNOPQRSTU|ERK Text: ABCDEFGHIJKLMNOPQRSTU|[ABCDEFGHIJKLMNOPQRSTU]|:');
        O.Expect('name  "ABCDEFGHIJKLMNOPQRSTU" ', 'used=Yes|ERK Text: ABCDEFGHIJKLMNOPQRSTU|ERK Text: ABCDEFGHIJKLMNOPQRSTU|92011|[ABCDEFGHIJKLMNOPQRSTU]|: prior=Yes|ERK Text: ABCDEFGHIJKLMNOPQRSTU stmt=ok|ERK Text: ABCDEFGHIJKLMNOPQRSTU xml=Yes|ERK Text: ABCDEFGHIJKLMNOPQRSTU|ERK Text: ABCDEFGHIJKLMNOPQRSTU|[ABCDEFGHIJKLMNOPQRSTU]|:');
        O.Expect('name " ABCDEFGHIJKLMNOPQRSTU "', 'used=Yes|ERK Text: " ABCDEFGHIJKLMNOPQRSTU "|ERK Text: " ABCDEFGHIJKLMNOPQRSTU "|92011|[ ABCDEFGHIJKLMNOPQRSTU ]|: prior=Yes|ERK Text: " ABCDEFGHIJKLMNOPQRSTU " stmt=ok|ERK Text: " ABCDEFGHIJKLMNOPQRSTU " xml=Yes|ERK Text: " ABCDEFGHIJKLMNOPQRSTU "|ERK Text: " ABCDEFGHIJKLMNOPQRSTU "|[ ABCDEFGHIJKLMNOPQRSTU ]|:');
        O.Expect('name two A, ABCDEFGHIJKLMNOPQRSTU ', 'used=Yes|ERK Code Text: A,ABCDEFGHIJKLMNOPQRSTU|ERK Code Text: A,ABCDEFGHIJKLMNOPQRSTU|92033|[A][ABCDEFGHIJKLMNOPQRSTU]|: prior=Yes|ERK Code Text: A,ABCDEFGHIJKLMNOPQRSTU stmt=ok|ERK Code Text: A,ABCDEFGHIJKLMNOPQRSTU xml=Yes|ERK Code Text: A,ABCDEFGHIJKLMNOPQRSTU|ERK Code Text: A,ABCDEFGHIJKLMNOPQRSTU|[A][ABCDEFGHIJKLMNOPQRSTU]|:');
        O.Expect('name two A,          ab          ', 'used=Yes|ERK Code Text: A,ab|ERK Code Text: A,ab|92033|[A][ab]|: prior=Yes|ERK Code Text: A,ab stmt=ok|ERK Code Text: A,ab xml=Yes|ERK Code Text: A,ab|ERK Code Text: A,ab|[A][ab]|:');
        O.Expect('name two A,          ', 'used=Yes|ERK Code Text: A,""|ERK Code Text: A,""|92033|[A][]|: prior=Yes|ERK Code Text: A,"" stmt=ok|ERK Code Text: A,"" xml=Yes|ERK Code Text: A,""|ERK Code Text: A,""|[A][]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Tabs_Text()
    // CLAIM: what Evaluate gives for a tab beside a Text value, outside and inside quotes, and for a tab alone, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num {TAB}ab', '92011: ' + Tab() + 'ab');
        Row(O, 'num ab{TAB}', '92011: ab' + Tab());
        Row(O, 'num {TAB}"ab"', '92011: ' + Tab() + '"ab"');
        Row(O, 'num "ab"{TAB}', '92011: "ab"' + Tab());
        Row(O, 'num "{TAB}ab{TAB}"', '92011: "' + Tab() + 'ab' + Tab() + '"');
        Row(O, 'num {TAB}', '92011: ' + Tab());
        Row(O, 'num two A,{TAB}ab', '92033: A,' + Tab() + 'ab');
        Row(O, 'num two A{TAB},ab', '92033: A' + Tab() + ',ab');
        Row(O, 'name {TAB}ab', 'ERK Text: ' + Tab() + 'ab');
        Row(O, 'name ab{TAB}', 'ERK Text: ab' + Tab());
        Row(O, 'name {TAB}"ab"', 'ERK Text: ' + Tab() + '"ab"');
        Row(O, 'name "ab"{TAB}', 'ERK Text: "ab"' + Tab());
        Row(O, 'name "{TAB}ab{TAB}"', 'ERK Text: "' + Tab() + 'ab' + Tab() + '"');
        Row(O, 'name {TAB}', 'ERK Text: ' + Tab());
        Row(O, 'name two A,{TAB}ab', 'ERK Code Text: A,' + Tab() + 'ab');
        Row(O, 'name two A{TAB},ab', 'ERK Code Text: A' + Tab() + ',ab');
        O.Expect('num {TAB}ab', 'used=Yes|ERK Text: ab|ERK Text: ab|92011|[ab]|: prior=Yes|ERK Text: ab stmt=ok|ERK Text: ab xml=Yes|ERK Text: ab|ERK Text: ab|[ab]|:');
        O.Expect('num ab{TAB}', 'used=Yes|ERK Text: ab|ERK Text: ab|92011|[ab]|: prior=Yes|ERK Text: ab stmt=ok|ERK Text: ab xml=Yes|ERK Text: ab|ERK Text: ab|[ab]|:');
        O.Expect('num {TAB}"ab"', 'used=Yes|ERK Text: ab|ERK Text: ab|92011|[ab]|: prior=Yes|ERK Text: ab stmt=ok|ERK Text: ab xml=Yes|ERK Text: ab|ERK Text: ab|[ab]|:');
        O.Expect('num "ab"{TAB}', 'used=Yes|ERK Text: ab|ERK Text: ab|92011|[ab]|: prior=Yes|ERK Text: ab stmt=ok|ERK Text: ab xml=Yes|ERK Text: ab|ERK Text: ab|[ab]|:');
        O.Expect('num "{TAB}ab{TAB}"', 'used=Yes|ERK Text: \tab\t|ERK Text: \tab\t|92011|[\tab\t]|: prior=Yes|ERK Text: \tab\t stmt=ok|ERK Text: \tab\t xml=Yes|ERK Text: \tab\t|ERK Text: \tab\t|[\tab\t]|:');
        O.Expect('num {TAB}', 'used=Yes|ERK Text|ERK Text|92011|[]|: prior=Yes|ERK Text stmt=ok|ERK Text xml=Yes|ERK Text|ERK Text|[]|:');
        O.Expect('num two A,{TAB}ab', 'used=Yes|ERK Code Text: A,ab|ERK Code Text: A,ab|92033|[A][ab]|: prior=Yes|ERK Code Text: A,ab stmt=ok|ERK Code Text: A,ab xml=Yes|ERK Code Text: A,ab|ERK Code Text: A,ab|[A][ab]|:');
        O.Expect('num two A{TAB},ab', 'used=Yes|ERK Code Text: A,ab|ERK Code Text: A,ab|92033|[A][ab]|: prior=Yes|ERK Code Text: A,ab stmt=ok|ERK Code Text: A,ab xml=Yes|ERK Code Text: A,ab|ERK Code Text: A,ab|[A][ab]|:');
        O.Expect('name {TAB}ab', 'used=Yes|ERK Text: ab|ERK Text: ab|92011|[ab]|: prior=Yes|ERK Text: ab stmt=ok|ERK Text: ab xml=Yes|ERK Text: ab|ERK Text: ab|[ab]|:');
        O.Expect('name ab{TAB}', 'used=Yes|ERK Text: ab|ERK Text: ab|92011|[ab]|: prior=Yes|ERK Text: ab stmt=ok|ERK Text: ab xml=Yes|ERK Text: ab|ERK Text: ab|[ab]|:');
        O.Expect('name {TAB}"ab"', 'used=Yes|ERK Text: ab|ERK Text: ab|92011|[ab]|: prior=Yes|ERK Text: ab stmt=ok|ERK Text: ab xml=Yes|ERK Text: ab|ERK Text: ab|[ab]|:');
        O.Expect('name "ab"{TAB}', 'used=Yes|ERK Text: ab|ERK Text: ab|92011|[ab]|: prior=Yes|ERK Text: ab stmt=ok|ERK Text: ab xml=Yes|ERK Text: ab|ERK Text: ab|[ab]|:');
        O.Expect('name "{TAB}ab{TAB}"', 'used=Yes|ERK Text: \tab\t|ERK Text: \tab\t|92011|[\tab\t]|: prior=Yes|ERK Text: \tab\t stmt=ok|ERK Text: \tab\t xml=Yes|ERK Text: \tab\t|ERK Text: \tab\t|[\tab\t]|:');
        O.Expect('name {TAB}', 'used=Yes|ERK Text|ERK Text|92011|[]|: prior=Yes|ERK Text stmt=ok|ERK Text xml=Yes|ERK Text|ERK Text|[]|:');
        O.Expect('name two A,{TAB}ab', 'used=Yes|ERK Code Text: A,ab|ERK Code Text: A,ab|92033|[A][ab]|: prior=Yes|ERK Code Text: A,ab stmt=ok|ERK Code Text: A,ab xml=Yes|ERK Code Text: A,ab|ERK Code Text: A,ab|[A][ab]|:');
        O.Expect('name two A{TAB},ab', 'used=Yes|ERK Code Text: A,ab|ERK Code Text: A,ab|92033|[A][ab]|: prior=Yes|ERK Code Text: A,ab stmt=ok|ERK Code Text: A,ab xml=Yes|ERK Code Text: A,ab|ERK Code Text: A,ab|[A][ab]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Blanks_Integer_More()
    // CLAIM: what Evaluate gives for ten blanks around a Integer value, for a key text of blanks alone, and for a rejected value with blanks around it, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num           5          ', '92012:           5          ');
        Row(O, 'num  ', '92012:  ');
        Row(O, 'num           ', '92012:           ');
        Row(O, 'num   abc  ', '92012:   abc  ');
        Row(O, 'num  "abc" ', '92012:  "abc" ');
        Row(O, 'num " abc "', '92012: " abc "');
        Row(O, 'num two A, abc ', '92034: A, abc ');
        Row(O, 'num two A,          5          ', '92034: A,          5          ');
        Row(O, 'num two A,          ', '92034: A,          ');
        Row(O, 'name           5          ', 'ERK Integer:           5          ');
        Row(O, 'name  ', 'ERK Integer:  ');
        Row(O, 'name           ', 'ERK Integer:           ');
        Row(O, 'name   abc  ', 'ERK Integer:   abc  ');
        Row(O, 'name  "abc" ', 'ERK Integer:  "abc" ');
        Row(O, 'name " abc "', 'ERK Integer: " abc "');
        Row(O, 'name two A, abc ', 'ERK Code Integer: A, abc ');
        Row(O, 'name two A,          5          ', 'ERK Code Integer: A,          5          ');
        Row(O, 'name two A,          ', 'ERK Code Integer: A,          ');
        O.Expect('num           5          ', 'used=Yes|ERK Integer: 5|ERK Integer: 5|92012|[5]|: prior=Yes|ERK Integer: 5 stmt=ok|ERK Integer: 5 xml=Yes|ERK Integer: 5|ERK Integer: 5|[5]|:');
        O.Expect('num  ', 'used=Yes|ERK Integer|ERK Integer|92012|[0]|: prior=Yes|ERK Integer stmt=ok|ERK Integer xml=Yes|ERK Integer|ERK Integer|[0]|:');
        O.Expect('num           ', 'used=Yes|ERK Integer|ERK Integer|92012|[0]|: prior=Yes|ERK Integer stmt=ok|ERK Integer xml=Yes|ERK Integer|ERK Integer|[0]|:');
        O.Expect('num   abc  ', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Integer.');
        O.Expect('num  "abc" ', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Integer.');
        O.Expect('num " abc "', 'used=No|||0||Evaluate:The value " abc " can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value " abc " can''t be evaluated into type Integer. xml=No||||Evaluate:The value " abc " can''t be evaluated into type Integer.');
        O.Expect('num two A, abc ', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Integer.');
        O.Expect('num two A,          5          ', 'used=Yes|ERK Code Integer: A,5|ERK Code Integer: A,5|92034|[A][5]|: prior=Yes|ERK Code Integer: A,5 stmt=ok|ERK Code Integer: A,5 xml=Yes|ERK Code Integer: A,5|ERK Code Integer: A,5|[A][5]|:');
        O.Expect('num two A,          ', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name           5          ', 'used=Yes|ERK Integer: 5|ERK Integer: 5|92012|[5]|: prior=Yes|ERK Integer: 5 stmt=ok|ERK Integer: 5 xml=Yes|ERK Integer: 5|ERK Integer: 5|[5]|:');
        O.Expect('name  ', 'used=Yes|ERK Integer|ERK Integer|92012|[0]|: prior=Yes|ERK Integer stmt=ok|ERK Integer xml=Yes|ERK Integer|ERK Integer|[0]|:');
        O.Expect('name           ', 'used=Yes|ERK Integer|ERK Integer|92012|[0]|: prior=Yes|ERK Integer stmt=ok|ERK Integer xml=Yes|ERK Integer|ERK Integer|[0]|:');
        O.Expect('name   abc  ', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Integer.');
        O.Expect('name  "abc" ', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Integer.');
        O.Expect('name " abc "', 'used=No|||0||Evaluate:The value " abc " can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value " abc " can''t be evaluated into type Integer. xml=No||||Evaluate:The value " abc " can''t be evaluated into type Integer.');
        O.Expect('name two A, abc ', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Integer.');
        O.Expect('name two A,          5          ', 'used=Yes|ERK Code Integer: A,5|ERK Code Integer: A,5|92034|[A][5]|: prior=Yes|ERK Code Integer: A,5 stmt=ok|ERK Code Integer: A,5 xml=Yes|ERK Code Integer: A,5|ERK Code Integer: A,5|[A][5]|:');
        O.Expect('name two A,          ', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Integer. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Integer. xml=No||||Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Tabs_Integer()
    // CLAIM: what Evaluate gives for a tab beside a Integer value, outside and inside quotes, and for a tab alone, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num {TAB}5', '92012: ' + Tab() + '5');
        Row(O, 'num 5{TAB}', '92012: 5' + Tab());
        Row(O, 'num {TAB}"5"', '92012: ' + Tab() + '"5"');
        Row(O, 'num "5"{TAB}', '92012: "5"' + Tab());
        Row(O, 'num "{TAB}5{TAB}"', '92012: "' + Tab() + '5' + Tab() + '"');
        Row(O, 'num {TAB}', '92012: ' + Tab());
        Row(O, 'num two A,{TAB}5', '92034: A,' + Tab() + '5');
        Row(O, 'num two A{TAB},5', '92034: A' + Tab() + ',5');
        Row(O, 'name {TAB}5', 'ERK Integer: ' + Tab() + '5');
        Row(O, 'name 5{TAB}', 'ERK Integer: 5' + Tab());
        Row(O, 'name {TAB}"5"', 'ERK Integer: ' + Tab() + '"5"');
        Row(O, 'name "5"{TAB}', 'ERK Integer: "5"' + Tab());
        Row(O, 'name "{TAB}5{TAB}"', 'ERK Integer: "' + Tab() + '5' + Tab() + '"');
        Row(O, 'name {TAB}', 'ERK Integer: ' + Tab());
        Row(O, 'name two A,{TAB}5', 'ERK Code Integer: A,' + Tab() + '5');
        Row(O, 'name two A{TAB},5', 'ERK Code Integer: A' + Tab() + ',5');
        O.Expect('num {TAB}5', 'used=Yes|ERK Integer: 5|ERK Integer: 5|92012|[5]|: prior=Yes|ERK Integer: 5 stmt=ok|ERK Integer: 5 xml=Yes|ERK Integer: 5|ERK Integer: 5|[5]|:');
        O.Expect('num 5{TAB}', 'used=Yes|ERK Integer: 5|ERK Integer: 5|92012|[5]|: prior=Yes|ERK Integer: 5 stmt=ok|ERK Integer: 5 xml=Yes|ERK Integer: 5|ERK Integer: 5|[5]|:');
        O.Expect('num {TAB}"5"', 'used=Yes|ERK Integer: 5|ERK Integer: 5|92012|[5]|: prior=Yes|ERK Integer: 5 stmt=ok|ERK Integer: 5 xml=Yes|ERK Integer: 5|ERK Integer: 5|[5]|:');
        O.Expect('num "5"{TAB}', 'used=Yes|ERK Integer: 5|ERK Integer: 5|92012|[5]|: prior=Yes|ERK Integer: 5 stmt=ok|ERK Integer: 5 xml=Yes|ERK Integer: 5|ERK Integer: 5|[5]|:');
        O.Expect('num "{TAB}5{TAB}"', 'used=Yes|ERK Integer: 5|ERK Integer: 5|92012|[5]|: prior=Yes|ERK Integer: 5 stmt=ok|ERK Integer: 5 xml=Yes|ERK Integer: 5|ERK Integer: 5|[5]|:');
        O.Expect('num {TAB}', 'used=Yes|ERK Integer|ERK Integer|92012|[0]|: prior=Yes|ERK Integer stmt=ok|ERK Integer xml=Yes|ERK Integer|ERK Integer|[0]|:');
        O.Expect('num two A,{TAB}5', 'used=Yes|ERK Code Integer: A,5|ERK Code Integer: A,5|92034|[A][5]|: prior=Yes|ERK Code Integer: A,5 stmt=ok|ERK Code Integer: A,5 xml=Yes|ERK Code Integer: A,5|ERK Code Integer: A,5|[A][5]|:');
        O.Expect('num two A{TAB},5', 'used=Yes|ERK Code Integer: A,5|ERK Code Integer: A,5|92034|[A][5]|: prior=Yes|ERK Code Integer: A,5 stmt=ok|ERK Code Integer: A,5 xml=Yes|ERK Code Integer: A,5|ERK Code Integer: A,5|[A][5]|:');
        O.Expect('name {TAB}5', 'used=Yes|ERK Integer: 5|ERK Integer: 5|92012|[5]|: prior=Yes|ERK Integer: 5 stmt=ok|ERK Integer: 5 xml=Yes|ERK Integer: 5|ERK Integer: 5|[5]|:');
        O.Expect('name 5{TAB}', 'used=Yes|ERK Integer: 5|ERK Integer: 5|92012|[5]|: prior=Yes|ERK Integer: 5 stmt=ok|ERK Integer: 5 xml=Yes|ERK Integer: 5|ERK Integer: 5|[5]|:');
        O.Expect('name {TAB}"5"', 'used=Yes|ERK Integer: 5|ERK Integer: 5|92012|[5]|: prior=Yes|ERK Integer: 5 stmt=ok|ERK Integer: 5 xml=Yes|ERK Integer: 5|ERK Integer: 5|[5]|:');
        O.Expect('name "5"{TAB}', 'used=Yes|ERK Integer: 5|ERK Integer: 5|92012|[5]|: prior=Yes|ERK Integer: 5 stmt=ok|ERK Integer: 5 xml=Yes|ERK Integer: 5|ERK Integer: 5|[5]|:');
        O.Expect('name "{TAB}5{TAB}"', 'used=Yes|ERK Integer: 5|ERK Integer: 5|92012|[5]|: prior=Yes|ERK Integer: 5 stmt=ok|ERK Integer: 5 xml=Yes|ERK Integer: 5|ERK Integer: 5|[5]|:');
        O.Expect('name {TAB}', 'used=Yes|ERK Integer|ERK Integer|92012|[0]|: prior=Yes|ERK Integer stmt=ok|ERK Integer xml=Yes|ERK Integer|ERK Integer|[0]|:');
        O.Expect('name two A,{TAB}5', 'used=Yes|ERK Code Integer: A,5|ERK Code Integer: A,5|92034|[A][5]|: prior=Yes|ERK Code Integer: A,5 stmt=ok|ERK Code Integer: A,5 xml=Yes|ERK Code Integer: A,5|ERK Code Integer: A,5|[A][5]|:');
        O.Expect('name two A{TAB},5', 'used=Yes|ERK Code Integer: A,5|ERK Code Integer: A,5|92034|[A][5]|: prior=Yes|ERK Code Integer: A,5 stmt=ok|ERK Code Integer: A,5 xml=Yes|ERK Code Integer: A,5|ERK Code Integer: A,5|[A][5]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Blanks_BigInteger_More()
    // CLAIM: what Evaluate gives for ten blanks around a BigInteger value, for a key text of blanks alone, and for a rejected value with blanks around it, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num           5          ', '92013:           5          ');
        Row(O, 'num  ', '92013:  ');
        Row(O, 'num           ', '92013:           ');
        Row(O, 'num   abc  ', '92013:   abc  ');
        Row(O, 'num  "abc" ', '92013:  "abc" ');
        Row(O, 'num " abc "', '92013: " abc "');
        Row(O, 'num two A, abc ', '92035: A, abc ');
        Row(O, 'num two A,          5          ', '92035: A,          5          ');
        Row(O, 'num two A,          ', '92035: A,          ');
        Row(O, 'name           5          ', 'ERK BigInteger:           5          ');
        Row(O, 'name  ', 'ERK BigInteger:  ');
        Row(O, 'name           ', 'ERK BigInteger:           ');
        Row(O, 'name   abc  ', 'ERK BigInteger:   abc  ');
        Row(O, 'name  "abc" ', 'ERK BigInteger:  "abc" ');
        Row(O, 'name " abc "', 'ERK BigInteger: " abc "');
        Row(O, 'name two A, abc ', 'ERK Code BigInteger: A, abc ');
        Row(O, 'name two A,          5          ', 'ERK Code BigInteger: A,          5          ');
        Row(O, 'name two A,          ', 'ERK Code BigInteger: A,          ');
        O.Expect('num           5          ', 'used=Yes|ERK BigInteger: 5|ERK BigInteger: 5|92013|[5]|: prior=Yes|ERK BigInteger: 5 stmt=ok|ERK BigInteger: 5 xml=Yes|ERK BigInteger: 5|ERK BigInteger: 5|[5]|:');
        O.Expect('num  ', 'used=Yes|ERK BigInteger|ERK BigInteger|92013|[0]|: prior=Yes|ERK BigInteger stmt=ok|ERK BigInteger xml=Yes|ERK BigInteger|ERK BigInteger|[0]|:');
        O.Expect('num           ', 'used=Yes|ERK BigInteger|ERK BigInteger|92013|[0]|: prior=Yes|ERK BigInteger stmt=ok|ERK BigInteger xml=Yes|ERK BigInteger|ERK BigInteger|[0]|:');
        O.Expect('num   abc  ', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type BigInteger. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type BigInteger. xml=No||||Evaluate:The value "abc" can''t be evaluated into type BigInteger.');
        O.Expect('num  "abc" ', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type BigInteger. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type BigInteger. xml=No||||Evaluate:The value "abc" can''t be evaluated into type BigInteger.');
        O.Expect('num " abc "', 'used=No|||0||Evaluate:The value " abc " can''t be evaluated into type BigInteger. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value " abc " can''t be evaluated into type BigInteger. xml=No||||Evaluate:The value " abc " can''t be evaluated into type BigInteger.');
        O.Expect('num two A, abc ', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type BigInteger. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type BigInteger. xml=No||||Evaluate:The value "abc" can''t be evaluated into type BigInteger.');
        O.Expect('num two A,          5          ', 'used=Yes|ERK Code BigInteger: A,5|ERK Code BigInteger: A,5|92035|[A][5]|: prior=Yes|ERK Code BigInteger: A,5 stmt=ok|ERK Code BigInteger: A,5 xml=Yes|ERK Code BigInteger: A,5|ERK Code BigInteger: A,5|[A][5]|:');
        O.Expect('num two A,          ', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type BigInteger. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type BigInteger. xml=No||||Evaluate:The value "" can''t be evaluated into type BigInteger.');
        O.Expect('name           5          ', 'used=Yes|ERK BigInteger: 5|ERK BigInteger: 5|92013|[5]|: prior=Yes|ERK BigInteger: 5 stmt=ok|ERK BigInteger: 5 xml=Yes|ERK BigInteger: 5|ERK BigInteger: 5|[5]|:');
        O.Expect('name  ', 'used=Yes|ERK BigInteger|ERK BigInteger|92013|[0]|: prior=Yes|ERK BigInteger stmt=ok|ERK BigInteger xml=Yes|ERK BigInteger|ERK BigInteger|[0]|:');
        O.Expect('name           ', 'used=Yes|ERK BigInteger|ERK BigInteger|92013|[0]|: prior=Yes|ERK BigInteger stmt=ok|ERK BigInteger xml=Yes|ERK BigInteger|ERK BigInteger|[0]|:');
        O.Expect('name   abc  ', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type BigInteger. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type BigInteger. xml=No||||Evaluate:The value "abc" can''t be evaluated into type BigInteger.');
        O.Expect('name  "abc" ', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type BigInteger. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type BigInteger. xml=No||||Evaluate:The value "abc" can''t be evaluated into type BigInteger.');
        O.Expect('name " abc "', 'used=No|||0||Evaluate:The value " abc " can''t be evaluated into type BigInteger. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value " abc " can''t be evaluated into type BigInteger. xml=No||||Evaluate:The value " abc " can''t be evaluated into type BigInteger.');
        O.Expect('name two A, abc ', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type BigInteger. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type BigInteger. xml=No||||Evaluate:The value "abc" can''t be evaluated into type BigInteger.');
        O.Expect('name two A,          5          ', 'used=Yes|ERK Code BigInteger: A,5|ERK Code BigInteger: A,5|92035|[A][5]|: prior=Yes|ERK Code BigInteger: A,5 stmt=ok|ERK Code BigInteger: A,5 xml=Yes|ERK Code BigInteger: A,5|ERK Code BigInteger: A,5|[A][5]|:');
        O.Expect('name two A,          ', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type BigInteger. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type BigInteger. xml=No||||Evaluate:The value "" can''t be evaluated into type BigInteger.');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Tabs_BigInteger()
    // CLAIM: what Evaluate gives for a tab beside a BigInteger value, outside and inside quotes, and for a tab alone, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num {TAB}5', '92013: ' + Tab() + '5');
        Row(O, 'num 5{TAB}', '92013: 5' + Tab());
        Row(O, 'num {TAB}"5"', '92013: ' + Tab() + '"5"');
        Row(O, 'num "5"{TAB}', '92013: "5"' + Tab());
        Row(O, 'num "{TAB}5{TAB}"', '92013: "' + Tab() + '5' + Tab() + '"');
        Row(O, 'num {TAB}', '92013: ' + Tab());
        Row(O, 'num two A,{TAB}5', '92035: A,' + Tab() + '5');
        Row(O, 'num two A{TAB},5', '92035: A' + Tab() + ',5');
        Row(O, 'name {TAB}5', 'ERK BigInteger: ' + Tab() + '5');
        Row(O, 'name 5{TAB}', 'ERK BigInteger: 5' + Tab());
        Row(O, 'name {TAB}"5"', 'ERK BigInteger: ' + Tab() + '"5"');
        Row(O, 'name "5"{TAB}', 'ERK BigInteger: "5"' + Tab());
        Row(O, 'name "{TAB}5{TAB}"', 'ERK BigInteger: "' + Tab() + '5' + Tab() + '"');
        Row(O, 'name {TAB}', 'ERK BigInteger: ' + Tab());
        Row(O, 'name two A,{TAB}5', 'ERK Code BigInteger: A,' + Tab() + '5');
        Row(O, 'name two A{TAB},5', 'ERK Code BigInteger: A' + Tab() + ',5');
        O.Expect('num {TAB}5', 'used=Yes|ERK BigInteger: 5|ERK BigInteger: 5|92013|[5]|: prior=Yes|ERK BigInteger: 5 stmt=ok|ERK BigInteger: 5 xml=Yes|ERK BigInteger: 5|ERK BigInteger: 5|[5]|:');
        O.Expect('num 5{TAB}', 'used=Yes|ERK BigInteger: 5|ERK BigInteger: 5|92013|[5]|: prior=Yes|ERK BigInteger: 5 stmt=ok|ERK BigInteger: 5 xml=Yes|ERK BigInteger: 5|ERK BigInteger: 5|[5]|:');
        O.Expect('num {TAB}"5"', 'used=Yes|ERK BigInteger: 5|ERK BigInteger: 5|92013|[5]|: prior=Yes|ERK BigInteger: 5 stmt=ok|ERK BigInteger: 5 xml=Yes|ERK BigInteger: 5|ERK BigInteger: 5|[5]|:');
        O.Expect('num "5"{TAB}', 'used=Yes|ERK BigInteger: 5|ERK BigInteger: 5|92013|[5]|: prior=Yes|ERK BigInteger: 5 stmt=ok|ERK BigInteger: 5 xml=Yes|ERK BigInteger: 5|ERK BigInteger: 5|[5]|:');
        O.Expect('num "{TAB}5{TAB}"', 'used=Yes|ERK BigInteger: 5|ERK BigInteger: 5|92013|[5]|: prior=Yes|ERK BigInteger: 5 stmt=ok|ERK BigInteger: 5 xml=Yes|ERK BigInteger: 5|ERK BigInteger: 5|[5]|:');
        O.Expect('num {TAB}', 'used=Yes|ERK BigInteger|ERK BigInteger|92013|[0]|: prior=Yes|ERK BigInteger stmt=ok|ERK BigInteger xml=Yes|ERK BigInteger|ERK BigInteger|[0]|:');
        O.Expect('num two A,{TAB}5', 'used=Yes|ERK Code BigInteger: A,5|ERK Code BigInteger: A,5|92035|[A][5]|: prior=Yes|ERK Code BigInteger: A,5 stmt=ok|ERK Code BigInteger: A,5 xml=Yes|ERK Code BigInteger: A,5|ERK Code BigInteger: A,5|[A][5]|:');
        O.Expect('num two A{TAB},5', 'used=Yes|ERK Code BigInteger: A,5|ERK Code BigInteger: A,5|92035|[A][5]|: prior=Yes|ERK Code BigInteger: A,5 stmt=ok|ERK Code BigInteger: A,5 xml=Yes|ERK Code BigInteger: A,5|ERK Code BigInteger: A,5|[A][5]|:');
        O.Expect('name {TAB}5', 'used=Yes|ERK BigInteger: 5|ERK BigInteger: 5|92013|[5]|: prior=Yes|ERK BigInteger: 5 stmt=ok|ERK BigInteger: 5 xml=Yes|ERK BigInteger: 5|ERK BigInteger: 5|[5]|:');
        O.Expect('name 5{TAB}', 'used=Yes|ERK BigInteger: 5|ERK BigInteger: 5|92013|[5]|: prior=Yes|ERK BigInteger: 5 stmt=ok|ERK BigInteger: 5 xml=Yes|ERK BigInteger: 5|ERK BigInteger: 5|[5]|:');
        O.Expect('name {TAB}"5"', 'used=Yes|ERK BigInteger: 5|ERK BigInteger: 5|92013|[5]|: prior=Yes|ERK BigInteger: 5 stmt=ok|ERK BigInteger: 5 xml=Yes|ERK BigInteger: 5|ERK BigInteger: 5|[5]|:');
        O.Expect('name "5"{TAB}', 'used=Yes|ERK BigInteger: 5|ERK BigInteger: 5|92013|[5]|: prior=Yes|ERK BigInteger: 5 stmt=ok|ERK BigInteger: 5 xml=Yes|ERK BigInteger: 5|ERK BigInteger: 5|[5]|:');
        O.Expect('name "{TAB}5{TAB}"', 'used=Yes|ERK BigInteger: 5|ERK BigInteger: 5|92013|[5]|: prior=Yes|ERK BigInteger: 5 stmt=ok|ERK BigInteger: 5 xml=Yes|ERK BigInteger: 5|ERK BigInteger: 5|[5]|:');
        O.Expect('name {TAB}', 'used=Yes|ERK BigInteger|ERK BigInteger|92013|[0]|: prior=Yes|ERK BigInteger stmt=ok|ERK BigInteger xml=Yes|ERK BigInteger|ERK BigInteger|[0]|:');
        O.Expect('name two A,{TAB}5', 'used=Yes|ERK Code BigInteger: A,5|ERK Code BigInteger: A,5|92035|[A][5]|: prior=Yes|ERK Code BigInteger: A,5 stmt=ok|ERK Code BigInteger: A,5 xml=Yes|ERK Code BigInteger: A,5|ERK Code BigInteger: A,5|[A][5]|:');
        O.Expect('name two A{TAB},5', 'used=Yes|ERK Code BigInteger: A,5|ERK Code BigInteger: A,5|92035|[A][5]|: prior=Yes|ERK Code BigInteger: A,5 stmt=ok|ERK Code BigInteger: A,5 xml=Yes|ERK Code BigInteger: A,5|ERK Code BigInteger: A,5|[A][5]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Blanks_Decimal_More()
    // CLAIM: what Evaluate gives for ten blanks around a Decimal value, for a key text of blanks alone, and for a rejected value with blanks around it, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num           1.5          ', '92014:           1.5          ');
        Row(O, 'num  ', '92014:  ');
        Row(O, 'num           ', '92014:           ');
        Row(O, 'num   abc  ', '92014:   abc  ');
        Row(O, 'num  "abc" ', '92014:  "abc" ');
        Row(O, 'num " abc "', '92014: " abc "');
        Row(O, 'num two A, abc ', '92036: A, abc ');
        Row(O, 'num two A,          1.5          ', '92036: A,          1.5          ');
        Row(O, 'num two A,          ', '92036: A,          ');
        Row(O, 'name           1.5          ', 'ERK Decimal:           1.5          ');
        Row(O, 'name  ', 'ERK Decimal:  ');
        Row(O, 'name           ', 'ERK Decimal:           ');
        Row(O, 'name   abc  ', 'ERK Decimal:   abc  ');
        Row(O, 'name  "abc" ', 'ERK Decimal:  "abc" ');
        Row(O, 'name " abc "', 'ERK Decimal: " abc "');
        Row(O, 'name two A, abc ', 'ERK Code Decimal: A, abc ');
        Row(O, 'name two A,          1.5          ', 'ERK Code Decimal: A,          1.5          ');
        Row(O, 'name two A,          ', 'ERK Code Decimal: A,          ');
        O.Expect('num           1.5          ', 'used=Yes|ERK Decimal: 1.5|ERK Decimal: 1.5|92014|[1.5]|: prior=Yes|ERK Decimal: 1.5 stmt=ok|ERK Decimal: 1.5 xml=Yes|ERK Decimal: 1.5|ERK Decimal: 1.5|[1.5]|:');
        O.Expect('num  ', 'used=Yes|ERK Decimal|ERK Decimal|92014|[0]|: prior=Yes|ERK Decimal stmt=ok|ERK Decimal xml=Yes|ERK Decimal|ERK Decimal|[0]|:');
        O.Expect('num           ', 'used=Yes|ERK Decimal|ERK Decimal|92014|[0]|: prior=Yes|ERK Decimal stmt=ok|ERK Decimal xml=Yes|ERK Decimal|ERK Decimal|[0]|:');
        O.Expect('num   abc  ', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Decimal. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Decimal. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Decimal.');
        O.Expect('num  "abc" ', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Decimal. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Decimal. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Decimal.');
        O.Expect('num " abc "', 'used=No|||0||Evaluate:The value " abc " can''t be evaluated into type Decimal. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value " abc " can''t be evaluated into type Decimal. xml=No||||Evaluate:The value " abc " can''t be evaluated into type Decimal.');
        O.Expect('num two A, abc ', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Decimal. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Decimal. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Decimal.');
        O.Expect('num two A,          1.5          ', 'used=Yes|ERK Code Decimal: A,1.5|ERK Code Decimal: A,1.5|92036|[A][1.5]|: prior=Yes|ERK Code Decimal: A,1.5 stmt=ok|ERK Code Decimal: A,1.5 xml=Yes|ERK Code Decimal: A,1.5|ERK Code Decimal: A,1.5|[A][1.5]|:');
        O.Expect('num two A,          ', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Decimal. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Decimal. xml=No||||Evaluate:The value "" can''t be evaluated into type Decimal.');
        O.Expect('name           1.5          ', 'used=Yes|ERK Decimal: 1.5|ERK Decimal: 1.5|92014|[1.5]|: prior=Yes|ERK Decimal: 1.5 stmt=ok|ERK Decimal: 1.5 xml=Yes|ERK Decimal: 1.5|ERK Decimal: 1.5|[1.5]|:');
        O.Expect('name  ', 'used=Yes|ERK Decimal|ERK Decimal|92014|[0]|: prior=Yes|ERK Decimal stmt=ok|ERK Decimal xml=Yes|ERK Decimal|ERK Decimal|[0]|:');
        O.Expect('name           ', 'used=Yes|ERK Decimal|ERK Decimal|92014|[0]|: prior=Yes|ERK Decimal stmt=ok|ERK Decimal xml=Yes|ERK Decimal|ERK Decimal|[0]|:');
        O.Expect('name   abc  ', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Decimal. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Decimal. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Decimal.');
        O.Expect('name  "abc" ', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Decimal. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Decimal. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Decimal.');
        O.Expect('name " abc "', 'used=No|||0||Evaluate:The value " abc " can''t be evaluated into type Decimal. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value " abc " can''t be evaluated into type Decimal. xml=No||||Evaluate:The value " abc " can''t be evaluated into type Decimal.');
        O.Expect('name two A, abc ', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Decimal. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Decimal. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Decimal.');
        O.Expect('name two A,          1.5          ', 'used=Yes|ERK Code Decimal: A,1.5|ERK Code Decimal: A,1.5|92036|[A][1.5]|: prior=Yes|ERK Code Decimal: A,1.5 stmt=ok|ERK Code Decimal: A,1.5 xml=Yes|ERK Code Decimal: A,1.5|ERK Code Decimal: A,1.5|[A][1.5]|:');
        O.Expect('name two A,          ', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Decimal. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Decimal. xml=No||||Evaluate:The value "" can''t be evaluated into type Decimal.');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Tabs_Decimal()
    // CLAIM: what Evaluate gives for a tab beside a Decimal value, outside and inside quotes, and for a tab alone, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num {TAB}1.5', '92014: ' + Tab() + '1.5');
        Row(O, 'num 1.5{TAB}', '92014: 1.5' + Tab());
        Row(O, 'num {TAB}"1.5"', '92014: ' + Tab() + '"1.5"');
        Row(O, 'num "1.5"{TAB}', '92014: "1.5"' + Tab());
        Row(O, 'num "{TAB}1.5{TAB}"', '92014: "' + Tab() + '1.5' + Tab() + '"');
        Row(O, 'num {TAB}', '92014: ' + Tab());
        Row(O, 'num two A,{TAB}1.5', '92036: A,' + Tab() + '1.5');
        Row(O, 'num two A{TAB},1.5', '92036: A' + Tab() + ',1.5');
        Row(O, 'name {TAB}1.5', 'ERK Decimal: ' + Tab() + '1.5');
        Row(O, 'name 1.5{TAB}', 'ERK Decimal: 1.5' + Tab());
        Row(O, 'name {TAB}"1.5"', 'ERK Decimal: ' + Tab() + '"1.5"');
        Row(O, 'name "1.5"{TAB}', 'ERK Decimal: "1.5"' + Tab());
        Row(O, 'name "{TAB}1.5{TAB}"', 'ERK Decimal: "' + Tab() + '1.5' + Tab() + '"');
        Row(O, 'name {TAB}', 'ERK Decimal: ' + Tab());
        Row(O, 'name two A,{TAB}1.5', 'ERK Code Decimal: A,' + Tab() + '1.5');
        Row(O, 'name two A{TAB},1.5', 'ERK Code Decimal: A' + Tab() + ',1.5');
        O.Expect('num {TAB}1.5', 'used=Yes|ERK Decimal: 1.5|ERK Decimal: 1.5|92014|[1.5]|: prior=Yes|ERK Decimal: 1.5 stmt=ok|ERK Decimal: 1.5 xml=Yes|ERK Decimal: 1.5|ERK Decimal: 1.5|[1.5]|:');
        O.Expect('num 1.5{TAB}', 'used=Yes|ERK Decimal: 1.5|ERK Decimal: 1.5|92014|[1.5]|: prior=Yes|ERK Decimal: 1.5 stmt=ok|ERK Decimal: 1.5 xml=Yes|ERK Decimal: 1.5|ERK Decimal: 1.5|[1.5]|:');
        O.Expect('num {TAB}"1.5"', 'used=Yes|ERK Decimal: 1.5|ERK Decimal: 1.5|92014|[1.5]|: prior=Yes|ERK Decimal: 1.5 stmt=ok|ERK Decimal: 1.5 xml=Yes|ERK Decimal: 1.5|ERK Decimal: 1.5|[1.5]|:');
        O.Expect('num "1.5"{TAB}', 'used=Yes|ERK Decimal: 1.5|ERK Decimal: 1.5|92014|[1.5]|: prior=Yes|ERK Decimal: 1.5 stmt=ok|ERK Decimal: 1.5 xml=Yes|ERK Decimal: 1.5|ERK Decimal: 1.5|[1.5]|:');
        O.Expect('num "{TAB}1.5{TAB}"', 'used=Yes|ERK Decimal: 1.5|ERK Decimal: 1.5|92014|[1.5]|: prior=Yes|ERK Decimal: 1.5 stmt=ok|ERK Decimal: 1.5 xml=Yes|ERK Decimal: 1.5|ERK Decimal: 1.5|[1.5]|:');
        O.Expect('num {TAB}', 'used=Yes|ERK Decimal|ERK Decimal|92014|[0]|: prior=Yes|ERK Decimal stmt=ok|ERK Decimal xml=Yes|ERK Decimal|ERK Decimal|[0]|:');
        O.Expect('num two A,{TAB}1.5', 'used=Yes|ERK Code Decimal: A,1.5|ERK Code Decimal: A,1.5|92036|[A][1.5]|: prior=Yes|ERK Code Decimal: A,1.5 stmt=ok|ERK Code Decimal: A,1.5 xml=Yes|ERK Code Decimal: A,1.5|ERK Code Decimal: A,1.5|[A][1.5]|:');
        O.Expect('num two A{TAB},1.5', 'used=Yes|ERK Code Decimal: A,1.5|ERK Code Decimal: A,1.5|92036|[A][1.5]|: prior=Yes|ERK Code Decimal: A,1.5 stmt=ok|ERK Code Decimal: A,1.5 xml=Yes|ERK Code Decimal: A,1.5|ERK Code Decimal: A,1.5|[A][1.5]|:');
        O.Expect('name {TAB}1.5', 'used=Yes|ERK Decimal: 1.5|ERK Decimal: 1.5|92014|[1.5]|: prior=Yes|ERK Decimal: 1.5 stmt=ok|ERK Decimal: 1.5 xml=Yes|ERK Decimal: 1.5|ERK Decimal: 1.5|[1.5]|:');
        O.Expect('name 1.5{TAB}', 'used=Yes|ERK Decimal: 1.5|ERK Decimal: 1.5|92014|[1.5]|: prior=Yes|ERK Decimal: 1.5 stmt=ok|ERK Decimal: 1.5 xml=Yes|ERK Decimal: 1.5|ERK Decimal: 1.5|[1.5]|:');
        O.Expect('name {TAB}"1.5"', 'used=Yes|ERK Decimal: 1.5|ERK Decimal: 1.5|92014|[1.5]|: prior=Yes|ERK Decimal: 1.5 stmt=ok|ERK Decimal: 1.5 xml=Yes|ERK Decimal: 1.5|ERK Decimal: 1.5|[1.5]|:');
        O.Expect('name "1.5"{TAB}', 'used=Yes|ERK Decimal: 1.5|ERK Decimal: 1.5|92014|[1.5]|: prior=Yes|ERK Decimal: 1.5 stmt=ok|ERK Decimal: 1.5 xml=Yes|ERK Decimal: 1.5|ERK Decimal: 1.5|[1.5]|:');
        O.Expect('name "{TAB}1.5{TAB}"', 'used=Yes|ERK Decimal: 1.5|ERK Decimal: 1.5|92014|[1.5]|: prior=Yes|ERK Decimal: 1.5 stmt=ok|ERK Decimal: 1.5 xml=Yes|ERK Decimal: 1.5|ERK Decimal: 1.5|[1.5]|:');
        O.Expect('name {TAB}', 'used=Yes|ERK Decimal|ERK Decimal|92014|[0]|: prior=Yes|ERK Decimal stmt=ok|ERK Decimal xml=Yes|ERK Decimal|ERK Decimal|[0]|:');
        O.Expect('name two A,{TAB}1.5', 'used=Yes|ERK Code Decimal: A,1.5|ERK Code Decimal: A,1.5|92036|[A][1.5]|: prior=Yes|ERK Code Decimal: A,1.5 stmt=ok|ERK Code Decimal: A,1.5 xml=Yes|ERK Code Decimal: A,1.5|ERK Code Decimal: A,1.5|[A][1.5]|:');
        O.Expect('name two A{TAB},1.5', 'used=Yes|ERK Code Decimal: A,1.5|ERK Code Decimal: A,1.5|92036|[A][1.5]|: prior=Yes|ERK Code Decimal: A,1.5 stmt=ok|ERK Code Decimal: A,1.5 xml=Yes|ERK Code Decimal: A,1.5|ERK Code Decimal: A,1.5|[A][1.5]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Blanks_Option_More()
    // CLAIM: what Evaluate gives for ten blanks around a Option value, for a key text of blanks alone, and for a rejected value with blanks around it, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num           Beta          ', '92015:           Beta          ');
        Row(O, 'num  ', '92015:  ');
        Row(O, 'num           ', '92015:           ');
        Row(O, 'num   abc  ', '92015:   abc  ');
        Row(O, 'num  "abc" ', '92015:  "abc" ');
        Row(O, 'num " abc "', '92015: " abc "');
        Row(O, 'num two A, abc ', '92037: A, abc ');
        Row(O, 'num two A,          Beta          ', '92037: A,          Beta          ');
        Row(O, 'num two A,          ', '92037: A,          ');
        Row(O, 'name           Beta          ', 'ERK Option:           Beta          ');
        Row(O, 'name  ', 'ERK Option:  ');
        Row(O, 'name           ', 'ERK Option:           ');
        Row(O, 'name   abc  ', 'ERK Option:   abc  ');
        Row(O, 'name  "abc" ', 'ERK Option:  "abc" ');
        Row(O, 'name " abc "', 'ERK Option: " abc "');
        Row(O, 'name two A, abc ', 'ERK Code Option: A, abc ');
        Row(O, 'name two A,          Beta          ', 'ERK Code Option: A,          Beta          ');
        Row(O, 'name two A,          ', 'ERK Code Option: A,          ');
        O.Expect('num           Beta          ', 'used=Yes|ERK Option: Beta|ERK Option: 1|92015|[1]|: prior=Yes|ERK Option: Beta stmt=ok|ERK Option: Beta xml=Yes|ERK Option: Beta|ERK Option: 1|[1]|:');
        O.Expect('num  ', 'used=Yes|ERK Option|ERK Option|92015|[0]|: prior=Yes|ERK Option stmt=ok|ERK Option xml=Yes|ERK Option|ERK Option|[0]|:');
        O.Expect('num           ', 'used=Yes|ERK Option|ERK Option|92015|[0]|: prior=Yes|ERK Option stmt=ok|ERK Option xml=Yes|ERK Option|ERK Option|[0]|:');
        O.Expect('num   abc  ', 'used=No|||0||InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num  "abc" ', 'used=No|||0||InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num " abc "', 'used=No|||0||InvalidOptionString:'' abc '' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'' abc '' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'' abc '' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num two A, abc ', 'used=No|||0||InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num two A,          Beta          ', 'used=Yes|ERK Code Option: A,Beta|ERK Code Option: A,1|92037|[A][1]|: prior=Yes|ERK Code Option: A,Beta stmt=ok|ERK Code Option: A,Beta xml=Yes|ERK Code Option: A,Beta|ERK Code Option: A,1|[A][1]|:');
        O.Expect('num two A,          ', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name           Beta          ', 'used=Yes|ERK Option: Beta|ERK Option: 1|92015|[1]|: prior=Yes|ERK Option: Beta stmt=ok|ERK Option: Beta xml=Yes|ERK Option: Beta|ERK Option: 1|[1]|:');
        O.Expect('name  ', 'used=Yes|ERK Option|ERK Option|92015|[0]|: prior=Yes|ERK Option stmt=ok|ERK Option xml=Yes|ERK Option|ERK Option|[0]|:');
        O.Expect('name           ', 'used=Yes|ERK Option|ERK Option|92015|[0]|: prior=Yes|ERK Option stmt=ok|ERK Option xml=Yes|ERK Option|ERK Option|[0]|:');
        O.Expect('name   abc  ', 'used=No|||0||InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name  "abc" ', 'used=No|||0||InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name " abc "', 'used=No|||0||InvalidOptionString:'' abc '' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'' abc '' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'' abc '' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name two A, abc ', 'used=No|||0||InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name two A,          Beta          ', 'used=Yes|ERK Code Option: A,Beta|ERK Code Option: A,1|92037|[A][1]|: prior=Yes|ERK Code Option: A,Beta stmt=ok|ERK Code Option: A,Beta xml=Yes|ERK Code Option: A,Beta|ERK Code Option: A,1|[A][1]|:');
        O.Expect('name two A,          ', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Tabs_Option()
    // CLAIM: what Evaluate gives for a tab beside a Option value, outside and inside quotes, and for a tab alone, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num {TAB}Beta', '92015: ' + Tab() + 'Beta');
        Row(O, 'num Beta{TAB}', '92015: Beta' + Tab());
        Row(O, 'num {TAB}"Beta"', '92015: ' + Tab() + '"Beta"');
        Row(O, 'num "Beta"{TAB}', '92015: "Beta"' + Tab());
        Row(O, 'num "{TAB}Beta{TAB}"', '92015: "' + Tab() + 'Beta' + Tab() + '"');
        Row(O, 'num {TAB}', '92015: ' + Tab());
        Row(O, 'num two A,{TAB}Beta', '92037: A,' + Tab() + 'Beta');
        Row(O, 'num two A{TAB},Beta', '92037: A' + Tab() + ',Beta');
        Row(O, 'name {TAB}Beta', 'ERK Option: ' + Tab() + 'Beta');
        Row(O, 'name Beta{TAB}', 'ERK Option: Beta' + Tab());
        Row(O, 'name {TAB}"Beta"', 'ERK Option: ' + Tab() + '"Beta"');
        Row(O, 'name "Beta"{TAB}', 'ERK Option: "Beta"' + Tab());
        Row(O, 'name "{TAB}Beta{TAB}"', 'ERK Option: "' + Tab() + 'Beta' + Tab() + '"');
        Row(O, 'name {TAB}', 'ERK Option: ' + Tab());
        Row(O, 'name two A,{TAB}Beta', 'ERK Code Option: A,' + Tab() + 'Beta');
        Row(O, 'name two A{TAB},Beta', 'ERK Code Option: A' + Tab() + ',Beta');
        O.Expect('num {TAB}Beta', 'used=Yes|ERK Option: Beta|ERK Option: 1|92015|[1]|: prior=Yes|ERK Option: Beta stmt=ok|ERK Option: Beta xml=Yes|ERK Option: Beta|ERK Option: 1|[1]|:');
        O.Expect('num Beta{TAB}', 'used=Yes|ERK Option: Beta|ERK Option: 1|92015|[1]|: prior=Yes|ERK Option: Beta stmt=ok|ERK Option: Beta xml=Yes|ERK Option: Beta|ERK Option: 1|[1]|:');
        O.Expect('num {TAB}"Beta"', 'used=Yes|ERK Option: Beta|ERK Option: 1|92015|[1]|: prior=Yes|ERK Option: Beta stmt=ok|ERK Option: Beta xml=Yes|ERK Option: Beta|ERK Option: 1|[1]|:');
        O.Expect('num "Beta"{TAB}', 'used=Yes|ERK Option: Beta|ERK Option: 1|92015|[1]|: prior=Yes|ERK Option: Beta stmt=ok|ERK Option: Beta xml=Yes|ERK Option: Beta|ERK Option: 1|[1]|:');
        O.Expect('num "{TAB}Beta{TAB}"', 'used=Yes|ERK Option: Beta|ERK Option: 1|92015|[1]|: prior=Yes|ERK Option: Beta stmt=ok|ERK Option: Beta xml=Yes|ERK Option: Beta|ERK Option: 1|[1]|:');
        O.Expect('num {TAB}', 'used=Yes|ERK Option|ERK Option|92015|[0]|: prior=Yes|ERK Option stmt=ok|ERK Option xml=Yes|ERK Option|ERK Option|[0]|:');
        O.Expect('num two A,{TAB}Beta', 'used=Yes|ERK Code Option: A,Beta|ERK Code Option: A,1|92037|[A][1]|: prior=Yes|ERK Code Option: A,Beta stmt=ok|ERK Code Option: A,Beta xml=Yes|ERK Code Option: A,Beta|ERK Code Option: A,1|[A][1]|:');
        O.Expect('num two A{TAB},Beta', 'used=Yes|ERK Code Option: A,Beta|ERK Code Option: A,1|92037|[A][1]|: prior=Yes|ERK Code Option: A,Beta stmt=ok|ERK Code Option: A,Beta xml=Yes|ERK Code Option: A,Beta|ERK Code Option: A,1|[A][1]|:');
        O.Expect('name {TAB}Beta', 'used=Yes|ERK Option: Beta|ERK Option: 1|92015|[1]|: prior=Yes|ERK Option: Beta stmt=ok|ERK Option: Beta xml=Yes|ERK Option: Beta|ERK Option: 1|[1]|:');
        O.Expect('name Beta{TAB}', 'used=Yes|ERK Option: Beta|ERK Option: 1|92015|[1]|: prior=Yes|ERK Option: Beta stmt=ok|ERK Option: Beta xml=Yes|ERK Option: Beta|ERK Option: 1|[1]|:');
        O.Expect('name {TAB}"Beta"', 'used=Yes|ERK Option: Beta|ERK Option: 1|92015|[1]|: prior=Yes|ERK Option: Beta stmt=ok|ERK Option: Beta xml=Yes|ERK Option: Beta|ERK Option: 1|[1]|:');
        O.Expect('name "Beta"{TAB}', 'used=Yes|ERK Option: Beta|ERK Option: 1|92015|[1]|: prior=Yes|ERK Option: Beta stmt=ok|ERK Option: Beta xml=Yes|ERK Option: Beta|ERK Option: 1|[1]|:');
        O.Expect('name "{TAB}Beta{TAB}"', 'used=Yes|ERK Option: Beta|ERK Option: 1|92015|[1]|: prior=Yes|ERK Option: Beta stmt=ok|ERK Option: Beta xml=Yes|ERK Option: Beta|ERK Option: 1|[1]|:');
        O.Expect('name {TAB}', 'used=Yes|ERK Option|ERK Option|92015|[0]|: prior=Yes|ERK Option stmt=ok|ERK Option xml=Yes|ERK Option|ERK Option|[0]|:');
        O.Expect('name two A,{TAB}Beta', 'used=Yes|ERK Code Option: A,Beta|ERK Code Option: A,1|92037|[A][1]|: prior=Yes|ERK Code Option: A,Beta stmt=ok|ERK Code Option: A,Beta xml=Yes|ERK Code Option: A,Beta|ERK Code Option: A,1|[A][1]|:');
        O.Expect('name two A{TAB},Beta', 'used=Yes|ERK Code Option: A,Beta|ERK Code Option: A,1|92037|[A][1]|: prior=Yes|ERK Code Option: A,Beta stmt=ok|ERK Code Option: A,Beta xml=Yes|ERK Code Option: A,Beta|ERK Code Option: A,1|[A][1]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Blanks_Enum_More()
    // CLAIM: what Evaluate gives for ten blanks around a Enum value, for a key text of blanks alone, and for a rejected value with blanks around it, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num           Beta          ', '92016:           Beta          ');
        Row(O, 'num  ', '92016:  ');
        Row(O, 'num           ', '92016:           ');
        Row(O, 'num   abc  ', '92016:   abc  ');
        Row(O, 'num  "abc" ', '92016:  "abc" ');
        Row(O, 'num " abc "', '92016: " abc "');
        Row(O, 'num two A, abc ', '92038: A, abc ');
        Row(O, 'num two A,          Beta          ', '92038: A,          Beta          ');
        Row(O, 'num two A,          ', '92038: A,          ');
        Row(O, 'name           Beta          ', 'ERK Enum:           Beta          ');
        Row(O, 'name  ', 'ERK Enum:  ');
        Row(O, 'name           ', 'ERK Enum:           ');
        Row(O, 'name   abc  ', 'ERK Enum:   abc  ');
        Row(O, 'name  "abc" ', 'ERK Enum:  "abc" ');
        Row(O, 'name " abc "', 'ERK Enum: " abc "');
        Row(O, 'name two A, abc ', 'ERK Code Enum: A, abc ');
        Row(O, 'name two A,          Beta          ', 'ERK Code Enum: A,          Beta          ');
        Row(O, 'name two A,          ', 'ERK Code Enum: A,          ');
        O.Expect('num           Beta          ', 'used=Yes|ERK Enum: Beta|ERK Enum: 1|92016|[1]|: prior=Yes|ERK Enum: Beta stmt=ok|ERK Enum: Beta xml=Yes|ERK Enum: Beta|ERK Enum: 1|[1]|:');
        O.Expect('num  ', 'used=Yes|ERK Enum|ERK Enum|92016|[0]|: prior=Yes|ERK Enum stmt=ok|ERK Enum xml=Yes|ERK Enum|ERK Enum|[0]|:');
        O.Expect('num           ', 'used=Yes|ERK Enum|ERK Enum|92016|[0]|: prior=Yes|ERK Enum stmt=ok|ERK Enum xml=Yes|ERK Enum|ERK Enum|[0]|:');
        O.Expect('num   abc  ', 'used=No|||0||InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num  "abc" ', 'used=No|||0||InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num " abc "', 'used=No|||0||InvalidOptionString:'' abc '' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'' abc '' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'' abc '' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num two A, abc ', 'used=No|||0||InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num two A,          Beta          ', 'used=Yes|ERK Code Enum: A,Beta|ERK Code Enum: A,1|92038|[A][1]|: prior=Yes|ERK Code Enum: A,Beta stmt=ok|ERK Code Enum: A,Beta xml=Yes|ERK Code Enum: A,Beta|ERK Code Enum: A,1|[A][1]|:');
        O.Expect('num two A,          ', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name           Beta          ', 'used=Yes|ERK Enum: Beta|ERK Enum: 1|92016|[1]|: prior=Yes|ERK Enum: Beta stmt=ok|ERK Enum: Beta xml=Yes|ERK Enum: Beta|ERK Enum: 1|[1]|:');
        O.Expect('name  ', 'used=Yes|ERK Enum|ERK Enum|92016|[0]|: prior=Yes|ERK Enum stmt=ok|ERK Enum xml=Yes|ERK Enum|ERK Enum|[0]|:');
        O.Expect('name           ', 'used=Yes|ERK Enum|ERK Enum|92016|[0]|: prior=Yes|ERK Enum stmt=ok|ERK Enum xml=Yes|ERK Enum|ERK Enum|[0]|:');
        O.Expect('name   abc  ', 'used=No|||0||InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name  "abc" ', 'used=No|||0||InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name " abc "', 'used=No|||0||InvalidOptionString:'' abc '' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'' abc '' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'' abc '' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name two A, abc ', 'used=No|||0||InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:''abc'' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name two A,          Beta          ', 'used=Yes|ERK Code Enum: A,Beta|ERK Code Enum: A,1|92038|[A][1]|: prior=Yes|ERK Code Enum: A,Beta stmt=ok|ERK Code Enum: A,Beta xml=Yes|ERK Code Enum: A,Beta|ERK Code Enum: A,1|[A][1]|:');
        O.Expect('name two A,          ', 'used=No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta xml=No||||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Tabs_Enum()
    // CLAIM: what Evaluate gives for a tab beside a Enum value, outside and inside quotes, and for a tab alone, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num {TAB}Beta', '92016: ' + Tab() + 'Beta');
        Row(O, 'num Beta{TAB}', '92016: Beta' + Tab());
        Row(O, 'num {TAB}"Beta"', '92016: ' + Tab() + '"Beta"');
        Row(O, 'num "Beta"{TAB}', '92016: "Beta"' + Tab());
        Row(O, 'num "{TAB}Beta{TAB}"', '92016: "' + Tab() + 'Beta' + Tab() + '"');
        Row(O, 'num {TAB}', '92016: ' + Tab());
        Row(O, 'num two A,{TAB}Beta', '92038: A,' + Tab() + 'Beta');
        Row(O, 'num two A{TAB},Beta', '92038: A' + Tab() + ',Beta');
        Row(O, 'name {TAB}Beta', 'ERK Enum: ' + Tab() + 'Beta');
        Row(O, 'name Beta{TAB}', 'ERK Enum: Beta' + Tab());
        Row(O, 'name {TAB}"Beta"', 'ERK Enum: ' + Tab() + '"Beta"');
        Row(O, 'name "Beta"{TAB}', 'ERK Enum: "Beta"' + Tab());
        Row(O, 'name "{TAB}Beta{TAB}"', 'ERK Enum: "' + Tab() + 'Beta' + Tab() + '"');
        Row(O, 'name {TAB}', 'ERK Enum: ' + Tab());
        Row(O, 'name two A,{TAB}Beta', 'ERK Code Enum: A,' + Tab() + 'Beta');
        Row(O, 'name two A{TAB},Beta', 'ERK Code Enum: A' + Tab() + ',Beta');
        O.Expect('num {TAB}Beta', 'used=Yes|ERK Enum: Beta|ERK Enum: 1|92016|[1]|: prior=Yes|ERK Enum: Beta stmt=ok|ERK Enum: Beta xml=Yes|ERK Enum: Beta|ERK Enum: 1|[1]|:');
        O.Expect('num Beta{TAB}', 'used=Yes|ERK Enum: Beta|ERK Enum: 1|92016|[1]|: prior=Yes|ERK Enum: Beta stmt=ok|ERK Enum: Beta xml=Yes|ERK Enum: Beta|ERK Enum: 1|[1]|:');
        O.Expect('num {TAB}"Beta"', 'used=Yes|ERK Enum: Beta|ERK Enum: 1|92016|[1]|: prior=Yes|ERK Enum: Beta stmt=ok|ERK Enum: Beta xml=Yes|ERK Enum: Beta|ERK Enum: 1|[1]|:');
        O.Expect('num "Beta"{TAB}', 'used=Yes|ERK Enum: Beta|ERK Enum: 1|92016|[1]|: prior=Yes|ERK Enum: Beta stmt=ok|ERK Enum: Beta xml=Yes|ERK Enum: Beta|ERK Enum: 1|[1]|:');
        O.Expect('num "{TAB}Beta{TAB}"', 'used=Yes|ERK Enum: Beta|ERK Enum: 1|92016|[1]|: prior=Yes|ERK Enum: Beta stmt=ok|ERK Enum: Beta xml=Yes|ERK Enum: Beta|ERK Enum: 1|[1]|:');
        O.Expect('num {TAB}', 'used=Yes|ERK Enum|ERK Enum|92016|[0]|: prior=Yes|ERK Enum stmt=ok|ERK Enum xml=Yes|ERK Enum|ERK Enum|[0]|:');
        O.Expect('num two A,{TAB}Beta', 'used=Yes|ERK Code Enum: A,Beta|ERK Code Enum: A,1|92038|[A][1]|: prior=Yes|ERK Code Enum: A,Beta stmt=ok|ERK Code Enum: A,Beta xml=Yes|ERK Code Enum: A,Beta|ERK Code Enum: A,1|[A][1]|:');
        O.Expect('num two A{TAB},Beta', 'used=Yes|ERK Code Enum: A,Beta|ERK Code Enum: A,1|92038|[A][1]|: prior=Yes|ERK Code Enum: A,Beta stmt=ok|ERK Code Enum: A,Beta xml=Yes|ERK Code Enum: A,Beta|ERK Code Enum: A,1|[A][1]|:');
        O.Expect('name {TAB}Beta', 'used=Yes|ERK Enum: Beta|ERK Enum: 1|92016|[1]|: prior=Yes|ERK Enum: Beta stmt=ok|ERK Enum: Beta xml=Yes|ERK Enum: Beta|ERK Enum: 1|[1]|:');
        O.Expect('name Beta{TAB}', 'used=Yes|ERK Enum: Beta|ERK Enum: 1|92016|[1]|: prior=Yes|ERK Enum: Beta stmt=ok|ERK Enum: Beta xml=Yes|ERK Enum: Beta|ERK Enum: 1|[1]|:');
        O.Expect('name {TAB}"Beta"', 'used=Yes|ERK Enum: Beta|ERK Enum: 1|92016|[1]|: prior=Yes|ERK Enum: Beta stmt=ok|ERK Enum: Beta xml=Yes|ERK Enum: Beta|ERK Enum: 1|[1]|:');
        O.Expect('name "Beta"{TAB}', 'used=Yes|ERK Enum: Beta|ERK Enum: 1|92016|[1]|: prior=Yes|ERK Enum: Beta stmt=ok|ERK Enum: Beta xml=Yes|ERK Enum: Beta|ERK Enum: 1|[1]|:');
        O.Expect('name "{TAB}Beta{TAB}"', 'used=Yes|ERK Enum: Beta|ERK Enum: 1|92016|[1]|: prior=Yes|ERK Enum: Beta stmt=ok|ERK Enum: Beta xml=Yes|ERK Enum: Beta|ERK Enum: 1|[1]|:');
        O.Expect('name {TAB}', 'used=Yes|ERK Enum|ERK Enum|92016|[0]|: prior=Yes|ERK Enum stmt=ok|ERK Enum xml=Yes|ERK Enum|ERK Enum|[0]|:');
        O.Expect('name two A,{TAB}Beta', 'used=Yes|ERK Code Enum: A,Beta|ERK Code Enum: A,1|92038|[A][1]|: prior=Yes|ERK Code Enum: A,Beta stmt=ok|ERK Code Enum: A,Beta xml=Yes|ERK Code Enum: A,Beta|ERK Code Enum: A,1|[A][1]|:');
        O.Expect('name two A{TAB},Beta', 'used=Yes|ERK Code Enum: A,Beta|ERK Code Enum: A,1|92038|[A][1]|: prior=Yes|ERK Code Enum: A,Beta stmt=ok|ERK Code Enum: A,Beta xml=Yes|ERK Code Enum: A,Beta|ERK Code Enum: A,1|[A][1]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Blanks_Boolean_More()
    // CLAIM: what Evaluate gives for ten blanks around a Boolean value, for a key text of blanks alone, and for a rejected value with blanks around it, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num           true          ', '92017:           true          ');
        Row(O, 'num  ', '92017:  ');
        Row(O, 'num           ', '92017:           ');
        Row(O, 'num   abc  ', '92017:   abc  ');
        Row(O, 'num  "abc" ', '92017:  "abc" ');
        Row(O, 'num " abc "', '92017: " abc "');
        Row(O, 'num two A, abc ', '92039: A, abc ');
        Row(O, 'num two A,          true          ', '92039: A,          true          ');
        Row(O, 'num two A,          ', '92039: A,          ');
        Row(O, 'name           true          ', 'ERK Boolean:           true          ');
        Row(O, 'name  ', 'ERK Boolean:  ');
        Row(O, 'name           ', 'ERK Boolean:           ');
        Row(O, 'name   abc  ', 'ERK Boolean:   abc  ');
        Row(O, 'name  "abc" ', 'ERK Boolean:  "abc" ');
        Row(O, 'name " abc "', 'ERK Boolean: " abc "');
        Row(O, 'name two A, abc ', 'ERK Code Boolean: A, abc ');
        Row(O, 'name two A,          true          ', 'ERK Code Boolean: A,          true          ');
        Row(O, 'name two A,          ', 'ERK Code Boolean: A,          ');
        O.Expect('num           true          ', 'used=Yes|ERK Boolean: Yes|ERK Boolean: true|92017|[true]|: prior=Yes|ERK Boolean: Yes stmt=ok|ERK Boolean: Yes xml=Yes|ERK Boolean: Yes|ERK Boolean: true|[true]|:');
        O.Expect('num  ', 'used=Yes|ERK Boolean|ERK Boolean|92017|[false]|: prior=Yes|ERK Boolean stmt=ok|ERK Boolean xml=Yes|ERK Boolean|ERK Boolean|[false]|:');
        O.Expect('num           ', 'used=Yes|ERK Boolean|ERK Boolean|92017|[false]|: prior=Yes|ERK Boolean stmt=ok|ERK Boolean xml=Yes|ERK Boolean|ERK Boolean|[false]|:');
        O.Expect('num   abc  ', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Boolean. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Boolean. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Boolean.');
        O.Expect('num  "abc" ', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Boolean. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Boolean. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Boolean.');
        O.Expect('num " abc "', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Boolean. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Boolean. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Boolean.');
        O.Expect('num two A, abc ', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Boolean. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Boolean. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Boolean.');
        O.Expect('num two A,          true          ', 'used=Yes|ERK Code Boolean: A,Yes|ERK Code Boolean: A,true|92039|[A][true]|: prior=Yes|ERK Code Boolean: A,Yes stmt=ok|ERK Code Boolean: A,Yes xml=Yes|ERK Code Boolean: A,Yes|ERK Code Boolean: A,true|[A][true]|:');
        O.Expect('num two A,          ', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Boolean. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Boolean. xml=No||||Evaluate:The value "" can''t be evaluated into type Boolean.');
        O.Expect('name           true          ', 'used=Yes|ERK Boolean: Yes|ERK Boolean: true|92017|[true]|: prior=Yes|ERK Boolean: Yes stmt=ok|ERK Boolean: Yes xml=Yes|ERK Boolean: Yes|ERK Boolean: true|[true]|:');
        O.Expect('name  ', 'used=Yes|ERK Boolean|ERK Boolean|92017|[false]|: prior=Yes|ERK Boolean stmt=ok|ERK Boolean xml=Yes|ERK Boolean|ERK Boolean|[false]|:');
        O.Expect('name           ', 'used=Yes|ERK Boolean|ERK Boolean|92017|[false]|: prior=Yes|ERK Boolean stmt=ok|ERK Boolean xml=Yes|ERK Boolean|ERK Boolean|[false]|:');
        O.Expect('name   abc  ', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Boolean. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Boolean. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Boolean.');
        O.Expect('name  "abc" ', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Boolean. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Boolean. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Boolean.');
        O.Expect('name " abc "', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Boolean. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Boolean. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Boolean.');
        O.Expect('name two A, abc ', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Boolean. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Boolean. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Boolean.');
        O.Expect('name two A,          true          ', 'used=Yes|ERK Code Boolean: A,Yes|ERK Code Boolean: A,true|92039|[A][true]|: prior=Yes|ERK Code Boolean: A,Yes stmt=ok|ERK Code Boolean: A,Yes xml=Yes|ERK Code Boolean: A,Yes|ERK Code Boolean: A,true|[A][true]|:');
        O.Expect('name two A,          ', 'used=No|||0||Evaluate:The value "" can''t be evaluated into type Boolean. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "" can''t be evaluated into type Boolean. xml=No||||Evaluate:The value "" can''t be evaluated into type Boolean.');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Tabs_Boolean()
    // CLAIM: what Evaluate gives for a tab beside a Boolean value, outside and inside quotes, and for a tab alone, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num {TAB}true', '92017: ' + Tab() + 'true');
        Row(O, 'num true{TAB}', '92017: true' + Tab());
        Row(O, 'num {TAB}"true"', '92017: ' + Tab() + '"true"');
        Row(O, 'num "true"{TAB}', '92017: "true"' + Tab());
        Row(O, 'num "{TAB}true{TAB}"', '92017: "' + Tab() + 'true' + Tab() + '"');
        Row(O, 'num {TAB}', '92017: ' + Tab());
        Row(O, 'num two A,{TAB}true', '92039: A,' + Tab() + 'true');
        Row(O, 'num two A{TAB},true', '92039: A' + Tab() + ',true');
        Row(O, 'name {TAB}true', 'ERK Boolean: ' + Tab() + 'true');
        Row(O, 'name true{TAB}', 'ERK Boolean: true' + Tab());
        Row(O, 'name {TAB}"true"', 'ERK Boolean: ' + Tab() + '"true"');
        Row(O, 'name "true"{TAB}', 'ERK Boolean: "true"' + Tab());
        Row(O, 'name "{TAB}true{TAB}"', 'ERK Boolean: "' + Tab() + 'true' + Tab() + '"');
        Row(O, 'name {TAB}', 'ERK Boolean: ' + Tab());
        Row(O, 'name two A,{TAB}true', 'ERK Code Boolean: A,' + Tab() + 'true');
        Row(O, 'name two A{TAB},true', 'ERK Code Boolean: A' + Tab() + ',true');
        O.Expect('num {TAB}true', 'used=Yes|ERK Boolean: Yes|ERK Boolean: true|92017|[true]|: prior=Yes|ERK Boolean: Yes stmt=ok|ERK Boolean: Yes xml=Yes|ERK Boolean: Yes|ERK Boolean: true|[true]|:');
        O.Expect('num true{TAB}', 'used=Yes|ERK Boolean: Yes|ERK Boolean: true|92017|[true]|: prior=Yes|ERK Boolean: Yes stmt=ok|ERK Boolean: Yes xml=Yes|ERK Boolean: Yes|ERK Boolean: true|[true]|:');
        O.Expect('num {TAB}"true"', 'used=Yes|ERK Boolean: Yes|ERK Boolean: true|92017|[true]|: prior=Yes|ERK Boolean: Yes stmt=ok|ERK Boolean: Yes xml=Yes|ERK Boolean: Yes|ERK Boolean: true|[true]|:');
        O.Expect('num "true"{TAB}', 'used=Yes|ERK Boolean: Yes|ERK Boolean: true|92017|[true]|: prior=Yes|ERK Boolean: Yes stmt=ok|ERK Boolean: Yes xml=Yes|ERK Boolean: Yes|ERK Boolean: true|[true]|:');
        O.Expect('num "{TAB}true{TAB}"', 'used=Yes|ERK Boolean: Yes|ERK Boolean: true|92017|[true]|: prior=Yes|ERK Boolean: Yes stmt=ok|ERK Boolean: Yes xml=Yes|ERK Boolean: Yes|ERK Boolean: true|[true]|:');
        O.Expect('num {TAB}', 'used=Yes|ERK Boolean|ERK Boolean|92017|[false]|: prior=Yes|ERK Boolean stmt=ok|ERK Boolean xml=Yes|ERK Boolean|ERK Boolean|[false]|:');
        O.Expect('num two A,{TAB}true', 'used=Yes|ERK Code Boolean: A,Yes|ERK Code Boolean: A,true|92039|[A][true]|: prior=Yes|ERK Code Boolean: A,Yes stmt=ok|ERK Code Boolean: A,Yes xml=Yes|ERK Code Boolean: A,Yes|ERK Code Boolean: A,true|[A][true]|:');
        O.Expect('num two A{TAB},true', 'used=Yes|ERK Code Boolean: A,Yes|ERK Code Boolean: A,true|92039|[A][true]|: prior=Yes|ERK Code Boolean: A,Yes stmt=ok|ERK Code Boolean: A,Yes xml=Yes|ERK Code Boolean: A,Yes|ERK Code Boolean: A,true|[A][true]|:');
        O.Expect('name {TAB}true', 'used=Yes|ERK Boolean: Yes|ERK Boolean: true|92017|[true]|: prior=Yes|ERK Boolean: Yes stmt=ok|ERK Boolean: Yes xml=Yes|ERK Boolean: Yes|ERK Boolean: true|[true]|:');
        O.Expect('name true{TAB}', 'used=Yes|ERK Boolean: Yes|ERK Boolean: true|92017|[true]|: prior=Yes|ERK Boolean: Yes stmt=ok|ERK Boolean: Yes xml=Yes|ERK Boolean: Yes|ERK Boolean: true|[true]|:');
        O.Expect('name {TAB}"true"', 'used=Yes|ERK Boolean: Yes|ERK Boolean: true|92017|[true]|: prior=Yes|ERK Boolean: Yes stmt=ok|ERK Boolean: Yes xml=Yes|ERK Boolean: Yes|ERK Boolean: true|[true]|:');
        O.Expect('name "true"{TAB}', 'used=Yes|ERK Boolean: Yes|ERK Boolean: true|92017|[true]|: prior=Yes|ERK Boolean: Yes stmt=ok|ERK Boolean: Yes xml=Yes|ERK Boolean: Yes|ERK Boolean: true|[true]|:');
        O.Expect('name "{TAB}true{TAB}"', 'used=Yes|ERK Boolean: Yes|ERK Boolean: true|92017|[true]|: prior=Yes|ERK Boolean: Yes stmt=ok|ERK Boolean: Yes xml=Yes|ERK Boolean: Yes|ERK Boolean: true|[true]|:');
        O.Expect('name {TAB}', 'used=Yes|ERK Boolean|ERK Boolean|92017|[false]|: prior=Yes|ERK Boolean stmt=ok|ERK Boolean xml=Yes|ERK Boolean|ERK Boolean|[false]|:');
        O.Expect('name two A,{TAB}true', 'used=Yes|ERK Code Boolean: A,Yes|ERK Code Boolean: A,true|92039|[A][true]|: prior=Yes|ERK Code Boolean: A,Yes stmt=ok|ERK Code Boolean: A,Yes xml=Yes|ERK Code Boolean: A,Yes|ERK Code Boolean: A,true|[A][true]|:');
        O.Expect('name two A{TAB},true', 'used=Yes|ERK Code Boolean: A,Yes|ERK Code Boolean: A,true|92039|[A][true]|: prior=Yes|ERK Code Boolean: A,Yes stmt=ok|ERK Code Boolean: A,Yes xml=Yes|ERK Code Boolean: A,Yes|ERK Code Boolean: A,true|[A][true]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Blanks_Date_More()
    // CLAIM: what Evaluate gives for ten blanks around a Date value, for a key text of blanks alone, and for a rejected value with blanks around it, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num           2024-01-02          ', '92018:           2024-01-02          ');
        Row(O, 'num  ', '92018:  ');
        Row(O, 'num           ', '92018:           ');
        Row(O, 'num   abc  ', '92018:   abc  ');
        Row(O, 'num  "abc" ', '92018:  "abc" ');
        Row(O, 'num " abc "', '92018: " abc "');
        Row(O, 'num two A, abc ', '92040: A, abc ');
        Row(O, 'num two A,          2024-01-02          ', '92040: A,          2024-01-02          ');
        Row(O, 'num two A,          ', '92040: A,          ');
        Row(O, 'name           2024-01-02          ', 'ERK Date:           2024-01-02          ');
        Row(O, 'name  ', 'ERK Date:  ');
        Row(O, 'name           ', 'ERK Date:           ');
        Row(O, 'name   abc  ', 'ERK Date:   abc  ');
        Row(O, 'name  "abc" ', 'ERK Date:  "abc" ');
        Row(O, 'name " abc "', 'ERK Date: " abc "');
        Row(O, 'name two A, abc ', 'ERK Code Date: A, abc ');
        Row(O, 'name two A,          2024-01-02          ', 'ERK Code Date: A,          2024-01-02          ');
        Row(O, 'name two A,          ', 'ERK Code Date: A,          ');
        O.Expect('num           2024-01-02          ', 'used=Yes|ERK Date: 01/02/24|ERK Date: 2024-01-02|92018|[2024-01-02]|: prior=Yes|ERK Date: 01/02/24 stmt=ok|ERK Date: 01/02/24 xml=Yes|ERK Date: 01/02/24|ERK Date: 2024-01-02|[2024-01-02]|:');
        O.Expect('num  ', 'used=Yes|ERK Date|ERK Date|92018|[]|: prior=Yes|ERK Date stmt=ok|ERK Date xml=Yes|ERK Date|ERK Date|[]|:');
        O.Expect('num           ', 'used=Yes|ERK Date|ERK Date|92018|[]|: prior=Yes|ERK Date stmt=ok|ERK Date xml=Yes|ERK Date|ERK Date|[]|:');
        O.Expect('num   abc  ', 'used=No|||0||Evaluate:The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. xml=No||||Evaluate:The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('num  "abc" ', 'used=No|||0||Evaluate:The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. xml=No||||Evaluate:The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('num " abc "', 'used=No|||0||Evaluate:The format of the Date '' abc '' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The format of the Date '' abc '' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. xml=No||||Evaluate:The format of the Date '' abc '' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('num two A, abc ', 'used=No|||0||Evaluate:The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. xml=No||||Evaluate:The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('num two A,          2024-01-02          ', 'used=Yes|ERK Code Date: A,01/02/24|ERK Code Date: A,2024-01-02|92040|[A][2024-01-02]|: prior=Yes|ERK Code Date: A,01/02/24 stmt=ok|ERK Code Date: A,01/02/24 xml=Yes|ERK Code Date: A,01/02/24|ERK Code Date: A,2024-01-02|[A][2024-01-02]|:');
        O.Expect('num two A,          ', 'used=Yes|ERK Code Date: A,""|ERK Code Date: A,""|92040|[A][]|: prior=Yes|ERK Code Date: A,"" stmt=ok|ERK Code Date: A,"" xml=Yes|ERK Code Date: A,""|ERK Code Date: A,""|[A][]|:');
        O.Expect('name           2024-01-02          ', 'used=Yes|ERK Date: 01/02/24|ERK Date: 2024-01-02|92018|[2024-01-02]|: prior=Yes|ERK Date: 01/02/24 stmt=ok|ERK Date: 01/02/24 xml=Yes|ERK Date: 01/02/24|ERK Date: 2024-01-02|[2024-01-02]|:');
        O.Expect('name  ', 'used=Yes|ERK Date|ERK Date|92018|[]|: prior=Yes|ERK Date stmt=ok|ERK Date xml=Yes|ERK Date|ERK Date|[]|:');
        O.Expect('name           ', 'used=Yes|ERK Date|ERK Date|92018|[]|: prior=Yes|ERK Date stmt=ok|ERK Date xml=Yes|ERK Date|ERK Date|[]|:');
        O.Expect('name   abc  ', 'used=No|||0||Evaluate:The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. xml=No||||Evaluate:The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('name  "abc" ', 'used=No|||0||Evaluate:The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. xml=No||||Evaluate:The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('name " abc "', 'used=No|||0||Evaluate:The format of the Date '' abc '' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The format of the Date '' abc '' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. xml=No||||Evaluate:The format of the Date '' abc '' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('name two A, abc ', 'used=No|||0||Evaluate:The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. xml=No||||Evaluate:The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('name two A,          2024-01-02          ', 'used=Yes|ERK Code Date: A,01/02/24|ERK Code Date: A,2024-01-02|92040|[A][2024-01-02]|: prior=Yes|ERK Code Date: A,01/02/24 stmt=ok|ERK Code Date: A,01/02/24 xml=Yes|ERK Code Date: A,01/02/24|ERK Code Date: A,2024-01-02|[A][2024-01-02]|:');
        O.Expect('name two A,          ', 'used=Yes|ERK Code Date: A,""|ERK Code Date: A,""|92040|[A][]|: prior=Yes|ERK Code Date: A,"" stmt=ok|ERK Code Date: A,"" xml=Yes|ERK Code Date: A,""|ERK Code Date: A,""|[A][]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Tabs_Date()
    // CLAIM: what Evaluate gives for a tab beside a Date value, outside and inside quotes, and for a tab alone, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num {TAB}2024-01-02', '92018: ' + Tab() + '2024-01-02');
        Row(O, 'num 2024-01-02{TAB}', '92018: 2024-01-02' + Tab());
        Row(O, 'num {TAB}"2024-01-02"', '92018: ' + Tab() + '"2024-01-02"');
        Row(O, 'num "2024-01-02"{TAB}', '92018: "2024-01-02"' + Tab());
        Row(O, 'num "{TAB}2024-01-02{TAB}"', '92018: "' + Tab() + '2024-01-02' + Tab() + '"');
        Row(O, 'num {TAB}', '92018: ' + Tab());
        Row(O, 'num two A,{TAB}2024-01-02', '92040: A,' + Tab() + '2024-01-02');
        Row(O, 'num two A{TAB},2024-01-02', '92040: A' + Tab() + ',2024-01-02');
        Row(O, 'name {TAB}2024-01-02', 'ERK Date: ' + Tab() + '2024-01-02');
        Row(O, 'name 2024-01-02{TAB}', 'ERK Date: 2024-01-02' + Tab());
        Row(O, 'name {TAB}"2024-01-02"', 'ERK Date: ' + Tab() + '"2024-01-02"');
        Row(O, 'name "2024-01-02"{TAB}', 'ERK Date: "2024-01-02"' + Tab());
        Row(O, 'name "{TAB}2024-01-02{TAB}"', 'ERK Date: "' + Tab() + '2024-01-02' + Tab() + '"');
        Row(O, 'name {TAB}', 'ERK Date: ' + Tab());
        Row(O, 'name two A,{TAB}2024-01-02', 'ERK Code Date: A,' + Tab() + '2024-01-02');
        Row(O, 'name two A{TAB},2024-01-02', 'ERK Code Date: A' + Tab() + ',2024-01-02');
        O.Expect('num {TAB}2024-01-02', 'used=Yes|ERK Date: 01/02/24|ERK Date: 2024-01-02|92018|[2024-01-02]|: prior=Yes|ERK Date: 01/02/24 stmt=ok|ERK Date: 01/02/24 xml=Yes|ERK Date: 01/02/24|ERK Date: 2024-01-02|[2024-01-02]|:');
        O.Expect('num 2024-01-02{TAB}', 'used=Yes|ERK Date: 01/02/24|ERK Date: 2024-01-02|92018|[2024-01-02]|: prior=Yes|ERK Date: 01/02/24 stmt=ok|ERK Date: 01/02/24 xml=Yes|ERK Date: 01/02/24|ERK Date: 2024-01-02|[2024-01-02]|:');
        O.Expect('num {TAB}"2024-01-02"', 'used=Yes|ERK Date: 01/02/24|ERK Date: 2024-01-02|92018|[2024-01-02]|: prior=Yes|ERK Date: 01/02/24 stmt=ok|ERK Date: 01/02/24 xml=Yes|ERK Date: 01/02/24|ERK Date: 2024-01-02|[2024-01-02]|:');
        O.Expect('num "2024-01-02"{TAB}', 'used=Yes|ERK Date: 01/02/24|ERK Date: 2024-01-02|92018|[2024-01-02]|: prior=Yes|ERK Date: 01/02/24 stmt=ok|ERK Date: 01/02/24 xml=Yes|ERK Date: 01/02/24|ERK Date: 2024-01-02|[2024-01-02]|:');
        O.Expect('num "{TAB}2024-01-02{TAB}"', 'used=Yes|ERK Date: 01/02/24|ERK Date: 2024-01-02|92018|[2024-01-02]|: prior=Yes|ERK Date: 01/02/24 stmt=ok|ERK Date: 01/02/24 xml=Yes|ERK Date: 01/02/24|ERK Date: 2024-01-02|[2024-01-02]|:');
        O.Expect('num {TAB}', 'used=Yes|ERK Date|ERK Date|92018|[]|: prior=Yes|ERK Date stmt=ok|ERK Date xml=Yes|ERK Date|ERK Date|[]|:');
        O.Expect('num two A,{TAB}2024-01-02', 'used=Yes|ERK Code Date: A,01/02/24|ERK Code Date: A,2024-01-02|92040|[A][2024-01-02]|: prior=Yes|ERK Code Date: A,01/02/24 stmt=ok|ERK Code Date: A,01/02/24 xml=Yes|ERK Code Date: A,01/02/24|ERK Code Date: A,2024-01-02|[A][2024-01-02]|:');
        O.Expect('num two A{TAB},2024-01-02', 'used=Yes|ERK Code Date: A,01/02/24|ERK Code Date: A,2024-01-02|92040|[A][2024-01-02]|: prior=Yes|ERK Code Date: A,01/02/24 stmt=ok|ERK Code Date: A,01/02/24 xml=Yes|ERK Code Date: A,01/02/24|ERK Code Date: A,2024-01-02|[A][2024-01-02]|:');
        O.Expect('name {TAB}2024-01-02', 'used=Yes|ERK Date: 01/02/24|ERK Date: 2024-01-02|92018|[2024-01-02]|: prior=Yes|ERK Date: 01/02/24 stmt=ok|ERK Date: 01/02/24 xml=Yes|ERK Date: 01/02/24|ERK Date: 2024-01-02|[2024-01-02]|:');
        O.Expect('name 2024-01-02{TAB}', 'used=Yes|ERK Date: 01/02/24|ERK Date: 2024-01-02|92018|[2024-01-02]|: prior=Yes|ERK Date: 01/02/24 stmt=ok|ERK Date: 01/02/24 xml=Yes|ERK Date: 01/02/24|ERK Date: 2024-01-02|[2024-01-02]|:');
        O.Expect('name {TAB}"2024-01-02"', 'used=Yes|ERK Date: 01/02/24|ERK Date: 2024-01-02|92018|[2024-01-02]|: prior=Yes|ERK Date: 01/02/24 stmt=ok|ERK Date: 01/02/24 xml=Yes|ERK Date: 01/02/24|ERK Date: 2024-01-02|[2024-01-02]|:');
        O.Expect('name "2024-01-02"{TAB}', 'used=Yes|ERK Date: 01/02/24|ERK Date: 2024-01-02|92018|[2024-01-02]|: prior=Yes|ERK Date: 01/02/24 stmt=ok|ERK Date: 01/02/24 xml=Yes|ERK Date: 01/02/24|ERK Date: 2024-01-02|[2024-01-02]|:');
        O.Expect('name "{TAB}2024-01-02{TAB}"', 'used=Yes|ERK Date: 01/02/24|ERK Date: 2024-01-02|92018|[2024-01-02]|: prior=Yes|ERK Date: 01/02/24 stmt=ok|ERK Date: 01/02/24 xml=Yes|ERK Date: 01/02/24|ERK Date: 2024-01-02|[2024-01-02]|:');
        O.Expect('name {TAB}', 'used=Yes|ERK Date|ERK Date|92018|[]|: prior=Yes|ERK Date stmt=ok|ERK Date xml=Yes|ERK Date|ERK Date|[]|:');
        O.Expect('name two A,{TAB}2024-01-02', 'used=Yes|ERK Code Date: A,01/02/24|ERK Code Date: A,2024-01-02|92040|[A][2024-01-02]|: prior=Yes|ERK Code Date: A,01/02/24 stmt=ok|ERK Code Date: A,01/02/24 xml=Yes|ERK Code Date: A,01/02/24|ERK Code Date: A,2024-01-02|[A][2024-01-02]|:');
        O.Expect('name two A{TAB},2024-01-02', 'used=Yes|ERK Code Date: A,01/02/24|ERK Code Date: A,2024-01-02|92040|[A][2024-01-02]|: prior=Yes|ERK Code Date: A,01/02/24 stmt=ok|ERK Code Date: A,01/02/24 xml=Yes|ERK Code Date: A,01/02/24|ERK Code Date: A,2024-01-02|[A][2024-01-02]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Blanks_Time_More()
    // CLAIM: what Evaluate gives for ten blanks around a Time value, for a key text of blanks alone, and for a rejected value with blanks around it, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num           10:00:00          ', '92019:           10:00:00          ');
        Row(O, 'num  ', '92019:  ');
        Row(O, 'num           ', '92019:           ');
        Row(O, 'num   abc  ', '92019:   abc  ');
        Row(O, 'num  "abc" ', '92019:  "abc" ');
        Row(O, 'num " abc "', '92019: " abc "');
        Row(O, 'num two A, abc ', '92041: A, abc ');
        Row(O, 'num two A,          10:00:00          ', '92041: A,          10:00:00          ');
        Row(O, 'num two A,          ', '92041: A,          ');
        Row(O, 'name           10:00:00          ', 'ERK Time:           10:00:00          ');
        Row(O, 'name  ', 'ERK Time:  ');
        Row(O, 'name           ', 'ERK Time:           ');
        Row(O, 'name   abc  ', 'ERK Time:   abc  ');
        Row(O, 'name  "abc" ', 'ERK Time:  "abc" ');
        Row(O, 'name " abc "', 'ERK Time: " abc "');
        Row(O, 'name two A, abc ', 'ERK Code Time: A, abc ');
        Row(O, 'name two A,          10:00:00          ', 'ERK Code Time: A,          10:00:00          ');
        Row(O, 'name two A,          ', 'ERK Code Time: A,          ');
        O.Expect('num           10:00:00          ', 'used=Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|92019|[10:00:00]|: prior=Yes|ERK Time: 10:00:00 AM stmt=ok|ERK Time: 10:00:00 AM xml=Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|[10:00:00]|:');
        O.Expect('num  ', 'used=Yes|ERK Time|ERK Time|92019|[]|: prior=Yes|ERK Time stmt=ok|ERK Time xml=Yes|ERK Time|ERK Time|[]|:');
        O.Expect('num           ', 'used=Yes|ERK Time|ERK Time|92019|[]|: prior=Yes|ERK Time stmt=ok|ERK Time xml=Yes|ERK Time|ERK Time|[]|:');
        O.Expect('num   abc  ', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Time. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Time. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Time.');
        O.Expect('num  "abc" ', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Time. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Time. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Time.');
        O.Expect('num " abc "', 'used=No|||0||Evaluate:The value " abc " can''t be evaluated into type Time. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value " abc " can''t be evaluated into type Time. xml=No||||Evaluate:The value " abc " can''t be evaluated into type Time.');
        O.Expect('num two A, abc ', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Time. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Time. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Time.');
        O.Expect('num two A,          10:00:00          ', 'used=Yes|ERK Code Time: A,10:00:00 AM|ERK Code Time: A,10:00:00|92041|[A][10:00:00]|: prior=Yes|ERK Code Time: A,10:00:00 AM stmt=ok|ERK Code Time: A,10:00:00 AM xml=Yes|ERK Code Time: A,10:00:00 AM|ERK Code Time: A,10:00:00|[A][10:00:00]|:');
        O.Expect('num two A,          ', 'used=Yes|ERK Code Time: A,""|ERK Code Time: A,""|92041|[A][]|: prior=Yes|ERK Code Time: A,"" stmt=ok|ERK Code Time: A,"" xml=Yes|ERK Code Time: A,""|ERK Code Time: A,""|[A][]|:');
        O.Expect('name           10:00:00          ', 'used=Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|92019|[10:00:00]|: prior=Yes|ERK Time: 10:00:00 AM stmt=ok|ERK Time: 10:00:00 AM xml=Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|[10:00:00]|:');
        O.Expect('name  ', 'used=Yes|ERK Time|ERK Time|92019|[]|: prior=Yes|ERK Time stmt=ok|ERK Time xml=Yes|ERK Time|ERK Time|[]|:');
        O.Expect('name           ', 'used=Yes|ERK Time|ERK Time|92019|[]|: prior=Yes|ERK Time stmt=ok|ERK Time xml=Yes|ERK Time|ERK Time|[]|:');
        O.Expect('name   abc  ', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Time. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Time. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Time.');
        O.Expect('name  "abc" ', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Time. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Time. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Time.');
        O.Expect('name " abc "', 'used=No|||0||Evaluate:The value " abc " can''t be evaluated into type Time. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value " abc " can''t be evaluated into type Time. xml=No||||Evaluate:The value " abc " can''t be evaluated into type Time.');
        O.Expect('name two A, abc ', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type Time. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type Time. xml=No||||Evaluate:The value "abc" can''t be evaluated into type Time.');
        O.Expect('name two A,          10:00:00          ', 'used=Yes|ERK Code Time: A,10:00:00 AM|ERK Code Time: A,10:00:00|92041|[A][10:00:00]|: prior=Yes|ERK Code Time: A,10:00:00 AM stmt=ok|ERK Code Time: A,10:00:00 AM xml=Yes|ERK Code Time: A,10:00:00 AM|ERK Code Time: A,10:00:00|[A][10:00:00]|:');
        O.Expect('name two A,          ', 'used=Yes|ERK Code Time: A,""|ERK Code Time: A,""|92041|[A][]|: prior=Yes|ERK Code Time: A,"" stmt=ok|ERK Code Time: A,"" xml=Yes|ERK Code Time: A,""|ERK Code Time: A,""|[A][]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Tabs_Time()
    // CLAIM: what Evaluate gives for a tab beside a Time value, outside and inside quotes, and for a tab alone, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num {TAB}10:00:00', '92019: ' + Tab() + '10:00:00');
        Row(O, 'num 10:00:00{TAB}', '92019: 10:00:00' + Tab());
        Row(O, 'num {TAB}"10:00:00"', '92019: ' + Tab() + '"10:00:00"');
        Row(O, 'num "10:00:00"{TAB}', '92019: "10:00:00"' + Tab());
        Row(O, 'num "{TAB}10:00:00{TAB}"', '92019: "' + Tab() + '10:00:00' + Tab() + '"');
        Row(O, 'num {TAB}', '92019: ' + Tab());
        Row(O, 'num two A,{TAB}10:00:00', '92041: A,' + Tab() + '10:00:00');
        Row(O, 'num two A{TAB},10:00:00', '92041: A' + Tab() + ',10:00:00');
        Row(O, 'name {TAB}10:00:00', 'ERK Time: ' + Tab() + '10:00:00');
        Row(O, 'name 10:00:00{TAB}', 'ERK Time: 10:00:00' + Tab());
        Row(O, 'name {TAB}"10:00:00"', 'ERK Time: ' + Tab() + '"10:00:00"');
        Row(O, 'name "10:00:00"{TAB}', 'ERK Time: "10:00:00"' + Tab());
        Row(O, 'name "{TAB}10:00:00{TAB}"', 'ERK Time: "' + Tab() + '10:00:00' + Tab() + '"');
        Row(O, 'name {TAB}', 'ERK Time: ' + Tab());
        Row(O, 'name two A,{TAB}10:00:00', 'ERK Code Time: A,' + Tab() + '10:00:00');
        Row(O, 'name two A{TAB},10:00:00', 'ERK Code Time: A' + Tab() + ',10:00:00');
        O.Expect('num {TAB}10:00:00', 'used=Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|92019|[10:00:00]|: prior=Yes|ERK Time: 10:00:00 AM stmt=ok|ERK Time: 10:00:00 AM xml=Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|[10:00:00]|:');
        O.Expect('num 10:00:00{TAB}', 'used=Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|92019|[10:00:00]|: prior=Yes|ERK Time: 10:00:00 AM stmt=ok|ERK Time: 10:00:00 AM xml=Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|[10:00:00]|:');
        O.Expect('num {TAB}"10:00:00"', 'used=Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|92019|[10:00:00]|: prior=Yes|ERK Time: 10:00:00 AM stmt=ok|ERK Time: 10:00:00 AM xml=Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|[10:00:00]|:');
        O.Expect('num "10:00:00"{TAB}', 'used=Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|92019|[10:00:00]|: prior=Yes|ERK Time: 10:00:00 AM stmt=ok|ERK Time: 10:00:00 AM xml=Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|[10:00:00]|:');
        O.Expect('num "{TAB}10:00:00{TAB}"', 'used=Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|92019|[10:00:00]|: prior=Yes|ERK Time: 10:00:00 AM stmt=ok|ERK Time: 10:00:00 AM xml=Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|[10:00:00]|:');
        O.Expect('num {TAB}', 'used=Yes|ERK Time|ERK Time|92019|[]|: prior=Yes|ERK Time stmt=ok|ERK Time xml=Yes|ERK Time|ERK Time|[]|:');
        O.Expect('num two A,{TAB}10:00:00', 'used=Yes|ERK Code Time: A,10:00:00 AM|ERK Code Time: A,10:00:00|92041|[A][10:00:00]|: prior=Yes|ERK Code Time: A,10:00:00 AM stmt=ok|ERK Code Time: A,10:00:00 AM xml=Yes|ERK Code Time: A,10:00:00 AM|ERK Code Time: A,10:00:00|[A][10:00:00]|:');
        O.Expect('num two A{TAB},10:00:00', 'used=Yes|ERK Code Time: A,10:00:00 AM|ERK Code Time: A,10:00:00|92041|[A][10:00:00]|: prior=Yes|ERK Code Time: A,10:00:00 AM stmt=ok|ERK Code Time: A,10:00:00 AM xml=Yes|ERK Code Time: A,10:00:00 AM|ERK Code Time: A,10:00:00|[A][10:00:00]|:');
        O.Expect('name {TAB}10:00:00', 'used=Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|92019|[10:00:00]|: prior=Yes|ERK Time: 10:00:00 AM stmt=ok|ERK Time: 10:00:00 AM xml=Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|[10:00:00]|:');
        O.Expect('name 10:00:00{TAB}', 'used=Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|92019|[10:00:00]|: prior=Yes|ERK Time: 10:00:00 AM stmt=ok|ERK Time: 10:00:00 AM xml=Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|[10:00:00]|:');
        O.Expect('name {TAB}"10:00:00"', 'used=Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|92019|[10:00:00]|: prior=Yes|ERK Time: 10:00:00 AM stmt=ok|ERK Time: 10:00:00 AM xml=Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|[10:00:00]|:');
        O.Expect('name "10:00:00"{TAB}', 'used=Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|92019|[10:00:00]|: prior=Yes|ERK Time: 10:00:00 AM stmt=ok|ERK Time: 10:00:00 AM xml=Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|[10:00:00]|:');
        O.Expect('name "{TAB}10:00:00{TAB}"', 'used=Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|92019|[10:00:00]|: prior=Yes|ERK Time: 10:00:00 AM stmt=ok|ERK Time: 10:00:00 AM xml=Yes|ERK Time: 10:00:00 AM|ERK Time: 10:00:00|[10:00:00]|:');
        O.Expect('name {TAB}', 'used=Yes|ERK Time|ERK Time|92019|[]|: prior=Yes|ERK Time stmt=ok|ERK Time xml=Yes|ERK Time|ERK Time|[]|:');
        O.Expect('name two A,{TAB}10:00:00', 'used=Yes|ERK Code Time: A,10:00:00 AM|ERK Code Time: A,10:00:00|92041|[A][10:00:00]|: prior=Yes|ERK Code Time: A,10:00:00 AM stmt=ok|ERK Code Time: A,10:00:00 AM xml=Yes|ERK Code Time: A,10:00:00 AM|ERK Code Time: A,10:00:00|[A][10:00:00]|:');
        O.Expect('name two A{TAB},10:00:00', 'used=Yes|ERK Code Time: A,10:00:00 AM|ERK Code Time: A,10:00:00|92041|[A][10:00:00]|: prior=Yes|ERK Code Time: A,10:00:00 AM stmt=ok|ERK Code Time: A,10:00:00 AM xml=Yes|ERK Code Time: A,10:00:00 AM|ERK Code Time: A,10:00:00|[A][10:00:00]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Blanks_DateTime_More()
    // CLAIM: what Evaluate gives for ten blanks around a DateTime value, for a key text of blanks alone, and for a rejected value with blanks around it, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num           2024-01-02T10:00:00Z          ', '92020:           2024-01-02T10:00:00Z          ');
        Row(O, 'num  ', '92020:  ');
        Row(O, 'num           ', '92020:           ');
        Row(O, 'num   abc  ', '92020:   abc  ');
        Row(O, 'num  "abc" ', '92020:  "abc" ');
        Row(O, 'num " abc "', '92020: " abc "');
        Row(O, 'num two A, abc ', '92042: A, abc ');
        Row(O, 'num two A,          2024-01-02T10:00:00Z          ', '92042: A,          2024-01-02T10:00:00Z          ');
        Row(O, 'num two A,          ', '92042: A,          ');
        Row(O, 'name           2024-01-02T10:00:00Z          ', 'ERK DateTime:           2024-01-02T10:00:00Z          ');
        Row(O, 'name  ', 'ERK DateTime:  ');
        Row(O, 'name           ', 'ERK DateTime:           ');
        Row(O, 'name   abc  ', 'ERK DateTime:   abc  ');
        Row(O, 'name  "abc" ', 'ERK DateTime:  "abc" ');
        Row(O, 'name " abc "', 'ERK DateTime: " abc "');
        Row(O, 'name two A, abc ', 'ERK Code DateTime: A, abc ');
        Row(O, 'name two A,          2024-01-02T10:00:00Z          ', 'ERK Code DateTime: A,          2024-01-02T10:00:00Z          ');
        Row(O, 'name two A,          ', 'ERK Code DateTime: A,          ');
        O.Expect('num           2024-01-02T10:00:00Z          ', 'used=Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|92020|[2024-01-02T10:00:00Z]|: prior=Yes|ERK DateTime: 01/02/24 10:00 AM stmt=ok|ERK DateTime: 01/02/24 10:00 AM xml=Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|[2024-01-02T10:00:00Z]|:');
        O.Expect('num  ', 'used=Yes|ERK DateTime|ERK DateTime|92020|[]|: prior=Yes|ERK DateTime stmt=ok|ERK DateTime xml=Yes|ERK DateTime|ERK DateTime|[]|:');
        O.Expect('num           ', 'used=Yes|ERK DateTime|ERK DateTime|92020|[]|: prior=Yes|ERK DateTime stmt=ok|ERK DateTime xml=Yes|ERK DateTime|ERK DateTime|[]|:');
        O.Expect('num   abc  ', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type DateTime. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type DateTime. xml=No||||Evaluate:The value "abc" can''t be evaluated into type DateTime.');
        O.Expect('num  "abc" ', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type DateTime. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type DateTime. xml=No||||Evaluate:The value "abc" can''t be evaluated into type DateTime.');
        O.Expect('num " abc "', 'used=No|||0||Evaluate:The value " abc " can''t be evaluated into type DateTime. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value " abc " can''t be evaluated into type DateTime. xml=No||||Evaluate:The value " abc " can''t be evaluated into type DateTime.');
        O.Expect('num two A, abc ', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type DateTime. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type DateTime. xml=No||||Evaluate:The value "abc" can''t be evaluated into type DateTime.');
        O.Expect('num two A,          2024-01-02T10:00:00Z          ', 'used=Yes|ERK Code DateTime: A,01/02/24 10:00 AM|ERK Code DateTime: A,2024-01-02T10:00:00Z|92042|[A][2024-01-02T10:00:00Z]|: prior=Yes|ERK Code DateTime: A,01/02/24 10:00 AM stmt=ok|ERK Code DateTime: A,01/02/24 10:00 AM xml=Yes|ERK Code DateTime: A,01/02/24 10:00 AM|ERK Code DateTime: A,2024-01-02T10:00:00Z|[A][2024-01-02T10:00:00Z]|:');
        O.Expect('num two A,          ', 'used=Yes|ERK Code DateTime: A,""|ERK Code DateTime: A,""|92042|[A][]|: prior=Yes|ERK Code DateTime: A,"" stmt=ok|ERK Code DateTime: A,"" xml=Yes|ERK Code DateTime: A,""|ERK Code DateTime: A,""|[A][]|:');
        O.Expect('name           2024-01-02T10:00:00Z          ', 'used=Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|92020|[2024-01-02T10:00:00Z]|: prior=Yes|ERK DateTime: 01/02/24 10:00 AM stmt=ok|ERK DateTime: 01/02/24 10:00 AM xml=Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|[2024-01-02T10:00:00Z]|:');
        O.Expect('name  ', 'used=Yes|ERK DateTime|ERK DateTime|92020|[]|: prior=Yes|ERK DateTime stmt=ok|ERK DateTime xml=Yes|ERK DateTime|ERK DateTime|[]|:');
        O.Expect('name           ', 'used=Yes|ERK DateTime|ERK DateTime|92020|[]|: prior=Yes|ERK DateTime stmt=ok|ERK DateTime xml=Yes|ERK DateTime|ERK DateTime|[]|:');
        O.Expect('name   abc  ', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type DateTime. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type DateTime. xml=No||||Evaluate:The value "abc" can''t be evaluated into type DateTime.');
        O.Expect('name  "abc" ', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type DateTime. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type DateTime. xml=No||||Evaluate:The value "abc" can''t be evaluated into type DateTime.');
        O.Expect('name " abc "', 'used=No|||0||Evaluate:The value " abc " can''t be evaluated into type DateTime. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value " abc " can''t be evaluated into type DateTime. xml=No||||Evaluate:The value " abc " can''t be evaluated into type DateTime.');
        O.Expect('name two A, abc ', 'used=No|||0||Evaluate:The value "abc" can''t be evaluated into type DateTime. prior=No|ERK Code: P stmt=err|ERK Code: P|Evaluate:The value "abc" can''t be evaluated into type DateTime. xml=No||||Evaluate:The value "abc" can''t be evaluated into type DateTime.');
        O.Expect('name two A,          2024-01-02T10:00:00Z          ', 'used=Yes|ERK Code DateTime: A,01/02/24 10:00 AM|ERK Code DateTime: A,2024-01-02T10:00:00Z|92042|[A][2024-01-02T10:00:00Z]|: prior=Yes|ERK Code DateTime: A,01/02/24 10:00 AM stmt=ok|ERK Code DateTime: A,01/02/24 10:00 AM xml=Yes|ERK Code DateTime: A,01/02/24 10:00 AM|ERK Code DateTime: A,2024-01-02T10:00:00Z|[A][2024-01-02T10:00:00Z]|:');
        O.Expect('name two A,          ', 'used=Yes|ERK Code DateTime: A,""|ERK Code DateTime: A,""|92042|[A][]|: prior=Yes|ERK Code DateTime: A,"" stmt=ok|ERK Code DateTime: A,"" xml=Yes|ERK Code DateTime: A,""|ERK Code DateTime: A,""|[A][]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Tabs_DateTime()
    // CLAIM: what Evaluate gives for a tab beside a DateTime value, outside and inside quotes, and for a tab alone, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num {TAB}2024-01-02T10:00:00Z', '92020: ' + Tab() + '2024-01-02T10:00:00Z');
        Row(O, 'num 2024-01-02T10:00:00Z{TAB}', '92020: 2024-01-02T10:00:00Z' + Tab());
        Row(O, 'num {TAB}"2024-01-02T10:00:00Z"', '92020: ' + Tab() + '"2024-01-02T10:00:00Z"');
        Row(O, 'num "2024-01-02T10:00:00Z"{TAB}', '92020: "2024-01-02T10:00:00Z"' + Tab());
        Row(O, 'num "{TAB}2024-01-02T10:00:00Z{TAB}"', '92020: "' + Tab() + '2024-01-02T10:00:00Z' + Tab() + '"');
        Row(O, 'num {TAB}', '92020: ' + Tab());
        Row(O, 'num two A,{TAB}2024-01-02T10:00:00Z', '92042: A,' + Tab() + '2024-01-02T10:00:00Z');
        Row(O, 'num two A{TAB},2024-01-02T10:00:00Z', '92042: A' + Tab() + ',2024-01-02T10:00:00Z');
        Row(O, 'name {TAB}2024-01-02T10:00:00Z', 'ERK DateTime: ' + Tab() + '2024-01-02T10:00:00Z');
        Row(O, 'name 2024-01-02T10:00:00Z{TAB}', 'ERK DateTime: 2024-01-02T10:00:00Z' + Tab());
        Row(O, 'name {TAB}"2024-01-02T10:00:00Z"', 'ERK DateTime: ' + Tab() + '"2024-01-02T10:00:00Z"');
        Row(O, 'name "2024-01-02T10:00:00Z"{TAB}', 'ERK DateTime: "2024-01-02T10:00:00Z"' + Tab());
        Row(O, 'name "{TAB}2024-01-02T10:00:00Z{TAB}"', 'ERK DateTime: "' + Tab() + '2024-01-02T10:00:00Z' + Tab() + '"');
        Row(O, 'name {TAB}', 'ERK DateTime: ' + Tab());
        Row(O, 'name two A,{TAB}2024-01-02T10:00:00Z', 'ERK Code DateTime: A,' + Tab() + '2024-01-02T10:00:00Z');
        Row(O, 'name two A{TAB},2024-01-02T10:00:00Z', 'ERK Code DateTime: A' + Tab() + ',2024-01-02T10:00:00Z');
        O.Expect('num {TAB}2024-01-02T10:00:00Z', 'used=Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|92020|[2024-01-02T10:00:00Z]|: prior=Yes|ERK DateTime: 01/02/24 10:00 AM stmt=ok|ERK DateTime: 01/02/24 10:00 AM xml=Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|[2024-01-02T10:00:00Z]|:');
        O.Expect('num 2024-01-02T10:00:00Z{TAB}', 'used=Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|92020|[2024-01-02T10:00:00Z]|: prior=Yes|ERK DateTime: 01/02/24 10:00 AM stmt=ok|ERK DateTime: 01/02/24 10:00 AM xml=Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|[2024-01-02T10:00:00Z]|:');
        O.Expect('num {TAB}"2024-01-02T10:00:00Z"', 'used=Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|92020|[2024-01-02T10:00:00Z]|: prior=Yes|ERK DateTime: 01/02/24 10:00 AM stmt=ok|ERK DateTime: 01/02/24 10:00 AM xml=Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|[2024-01-02T10:00:00Z]|:');
        O.Expect('num "2024-01-02T10:00:00Z"{TAB}', 'used=Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|92020|[2024-01-02T10:00:00Z]|: prior=Yes|ERK DateTime: 01/02/24 10:00 AM stmt=ok|ERK DateTime: 01/02/24 10:00 AM xml=Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|[2024-01-02T10:00:00Z]|:');
        O.Expect('num "{TAB}2024-01-02T10:00:00Z{TAB}"', 'used=Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|92020|[2024-01-02T10:00:00Z]|: prior=Yes|ERK DateTime: 01/02/24 10:00 AM stmt=ok|ERK DateTime: 01/02/24 10:00 AM xml=Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|[2024-01-02T10:00:00Z]|:');
        O.Expect('num {TAB}', 'used=Yes|ERK DateTime|ERK DateTime|92020|[]|: prior=Yes|ERK DateTime stmt=ok|ERK DateTime xml=Yes|ERK DateTime|ERK DateTime|[]|:');
        O.Expect('num two A,{TAB}2024-01-02T10:00:00Z', 'used=Yes|ERK Code DateTime: A,01/02/24 10:00 AM|ERK Code DateTime: A,2024-01-02T10:00:00Z|92042|[A][2024-01-02T10:00:00Z]|: prior=Yes|ERK Code DateTime: A,01/02/24 10:00 AM stmt=ok|ERK Code DateTime: A,01/02/24 10:00 AM xml=Yes|ERK Code DateTime: A,01/02/24 10:00 AM|ERK Code DateTime: A,2024-01-02T10:00:00Z|[A][2024-01-02T10:00:00Z]|:');
        O.Expect('num two A{TAB},2024-01-02T10:00:00Z', 'used=Yes|ERK Code DateTime: A,01/02/24 10:00 AM|ERK Code DateTime: A,2024-01-02T10:00:00Z|92042|[A][2024-01-02T10:00:00Z]|: prior=Yes|ERK Code DateTime: A,01/02/24 10:00 AM stmt=ok|ERK Code DateTime: A,01/02/24 10:00 AM xml=Yes|ERK Code DateTime: A,01/02/24 10:00 AM|ERK Code DateTime: A,2024-01-02T10:00:00Z|[A][2024-01-02T10:00:00Z]|:');
        O.Expect('name {TAB}2024-01-02T10:00:00Z', 'used=Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|92020|[2024-01-02T10:00:00Z]|: prior=Yes|ERK DateTime: 01/02/24 10:00 AM stmt=ok|ERK DateTime: 01/02/24 10:00 AM xml=Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|[2024-01-02T10:00:00Z]|:');
        O.Expect('name 2024-01-02T10:00:00Z{TAB}', 'used=Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|92020|[2024-01-02T10:00:00Z]|: prior=Yes|ERK DateTime: 01/02/24 10:00 AM stmt=ok|ERK DateTime: 01/02/24 10:00 AM xml=Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|[2024-01-02T10:00:00Z]|:');
        O.Expect('name {TAB}"2024-01-02T10:00:00Z"', 'used=Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|92020|[2024-01-02T10:00:00Z]|: prior=Yes|ERK DateTime: 01/02/24 10:00 AM stmt=ok|ERK DateTime: 01/02/24 10:00 AM xml=Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|[2024-01-02T10:00:00Z]|:');
        O.Expect('name "2024-01-02T10:00:00Z"{TAB}', 'used=Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|92020|[2024-01-02T10:00:00Z]|: prior=Yes|ERK DateTime: 01/02/24 10:00 AM stmt=ok|ERK DateTime: 01/02/24 10:00 AM xml=Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|[2024-01-02T10:00:00Z]|:');
        O.Expect('name "{TAB}2024-01-02T10:00:00Z{TAB}"', 'used=Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|92020|[2024-01-02T10:00:00Z]|: prior=Yes|ERK DateTime: 01/02/24 10:00 AM stmt=ok|ERK DateTime: 01/02/24 10:00 AM xml=Yes|ERK DateTime: 01/02/24 10:00 AM|ERK DateTime: 2024-01-02T10:00:00Z|[2024-01-02T10:00:00Z]|:');
        O.Expect('name {TAB}', 'used=Yes|ERK DateTime|ERK DateTime|92020|[]|: prior=Yes|ERK DateTime stmt=ok|ERK DateTime xml=Yes|ERK DateTime|ERK DateTime|[]|:');
        O.Expect('name two A,{TAB}2024-01-02T10:00:00Z', 'used=Yes|ERK Code DateTime: A,01/02/24 10:00 AM|ERK Code DateTime: A,2024-01-02T10:00:00Z|92042|[A][2024-01-02T10:00:00Z]|: prior=Yes|ERK Code DateTime: A,01/02/24 10:00 AM stmt=ok|ERK Code DateTime: A,01/02/24 10:00 AM xml=Yes|ERK Code DateTime: A,01/02/24 10:00 AM|ERK Code DateTime: A,2024-01-02T10:00:00Z|[A][2024-01-02T10:00:00Z]|:');
        O.Expect('name two A{TAB},2024-01-02T10:00:00Z', 'used=Yes|ERK Code DateTime: A,01/02/24 10:00 AM|ERK Code DateTime: A,2024-01-02T10:00:00Z|92042|[A][2024-01-02T10:00:00Z]|: prior=Yes|ERK Code DateTime: A,01/02/24 10:00 AM stmt=ok|ERK Code DateTime: A,01/02/24 10:00 AM xml=Yes|ERK Code DateTime: A,01/02/24 10:00 AM|ERK Code DateTime: A,2024-01-02T10:00:00Z|[A][2024-01-02T10:00:00Z]|:');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Blanks_Guid_More()
    // CLAIM: what Evaluate gives for ten blanks around a Guid value, for a key text of blanks alone, and for a rejected value with blanks around it, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num           {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}          ', '92021:           {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}          ');
        Row(O, 'num  ', '92021:  ');
        Row(O, 'num           ', '92021:           ');
        Row(O, 'num   abc  ', '92021:   abc  ');
        Row(O, 'num  "abc" ', '92021:  "abc" ');
        Row(O, 'num " abc "', '92021: " abc "');
        Row(O, 'num two A, abc ', '92043: A, abc ');
        Row(O, 'num two A,          {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}          ', '92043: A,          {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}          ');
        Row(O, 'num two A,          ', '92043: A,          ');
        Row(O, 'name           {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}          ', 'ERK Guid:           {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}          ');
        Row(O, 'name  ', 'ERK Guid:  ');
        Row(O, 'name           ', 'ERK Guid:           ');
        Row(O, 'name   abc  ', 'ERK Guid:   abc  ');
        Row(O, 'name  "abc" ', 'ERK Guid:  "abc" ');
        Row(O, 'name " abc "', 'ERK Guid: " abc "');
        Row(O, 'name two A, abc ', 'ERK Code Guid: A, abc ');
        Row(O, 'name two A,          {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}          ', 'ERK Code Guid: A,          {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}          ');
        Row(O, 'name two A,          ', 'ERK Code Guid: A,          ');
        O.Expect('num           {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}          ', 'used=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92021|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: prior=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|:');
        O.Expect('num  ', 'used=Yes|ERK Guid|ERK Guid|92021|[{00000000-0000-0000-0000-000000000000}]|: prior=Yes|ERK Guid stmt=ok|ERK Guid xml=Yes|ERK Guid|ERK Guid|[{00000000-0000-0000-0000-000000000000}]|:');
        O.Expect('num           ', 'used=Yes|ERK Guid|ERK Guid|92021|[{00000000-0000-0000-0000-000000000000}]|: prior=Yes|ERK Guid stmt=ok|ERK Guid xml=Yes|ERK Guid|ERK Guid|[{00000000-0000-0000-0000-000000000000}]|:');
        O.Expect('num   abc  ', 'used=No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. xml=No||||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('num  "abc" ', 'used=No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. xml=No||||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('num " abc "', 'used=No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. xml=No||||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('num two A, abc ', 'used=No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. xml=No||||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('num two A,          {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}          ', 'used=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92043|[A][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: prior=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[A][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|:');
        O.Expect('num two A,          ', 'used=No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. xml=No||||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('name           {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}          ', 'used=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92021|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: prior=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|:');
        O.Expect('name  ', 'used=Yes|ERK Guid|ERK Guid|92021|[{00000000-0000-0000-0000-000000000000}]|: prior=Yes|ERK Guid stmt=ok|ERK Guid xml=Yes|ERK Guid|ERK Guid|[{00000000-0000-0000-0000-000000000000}]|:');
        O.Expect('name           ', 'used=Yes|ERK Guid|ERK Guid|92021|[{00000000-0000-0000-0000-000000000000}]|: prior=Yes|ERK Guid stmt=ok|ERK Guid xml=Yes|ERK Guid|ERK Guid|[{00000000-0000-0000-0000-000000000000}]|:');
        O.Expect('name   abc  ', 'used=No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. xml=No||||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('name  "abc" ', 'used=No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. xml=No||||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('name " abc "', 'used=No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. xml=No||||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('name two A, abc ', 'used=No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. xml=No||||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('name two A,          {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}          ', 'used=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92043|[A][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: prior=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[A][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|:');
        O.Expect('name two A,          ', 'used=No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. prior=No|ERK Code: P stmt=err|ERK Code: P|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. xml=No||||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Tabs_Guid()
    // CLAIM: what Evaluate gives for a tab beside a Guid value, outside and inside quotes, and for a tab alone, by table number and by table name.
    var
        O: Codeunit "Probe Observer";
    begin
        Initialize();
        Row(O, 'num {TAB}{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}', '92021: ' + Tab() + '{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}');
        Row(O, 'num {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}{TAB}', '92021: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}' + Tab());
        Row(O, 'num {TAB}"{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}"', '92021: ' + Tab() + '"{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}"');
        Row(O, 'num "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}"{TAB}', '92021: "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}"' + Tab());
        Row(O, 'num "{TAB}{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}{TAB}"', '92021: "' + Tab() + '{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}' + Tab() + '"');
        Row(O, 'num {TAB}', '92021: ' + Tab());
        Row(O, 'num two A,{TAB}{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}', '92043: A,' + Tab() + '{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}');
        Row(O, 'num two A{TAB},{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}', '92043: A' + Tab() + ',{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}');
        Row(O, 'name {TAB}{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}', 'ERK Guid: ' + Tab() + '{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}');
        Row(O, 'name {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}{TAB}', 'ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}' + Tab());
        Row(O, 'name {TAB}"{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}"', 'ERK Guid: ' + Tab() + '"{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}"');
        Row(O, 'name "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}"{TAB}', 'ERK Guid: "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}"' + Tab());
        Row(O, 'name "{TAB}{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}{TAB}"', 'ERK Guid: "' + Tab() + '{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}' + Tab() + '"');
        Row(O, 'name {TAB}', 'ERK Guid: ' + Tab());
        Row(O, 'name two A,{TAB}{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}', 'ERK Code Guid: A,' + Tab() + '{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}');
        Row(O, 'name two A{TAB},{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}', 'ERK Code Guid: A' + Tab() + ',{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}');
        O.Expect('num {TAB}{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}', 'used=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92021|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: prior=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|:');
        O.Expect('num {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}{TAB}', 'used=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92021|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: prior=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|:');
        O.Expect('num {TAB}"{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}"', 'used=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92021|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: prior=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|:');
        O.Expect('num "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}"{TAB}', 'used=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92021|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: prior=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|:');
        O.Expect('num "{TAB}{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}{TAB}"', 'used=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92021|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: prior=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|:');
        O.Expect('num {TAB}', 'used=Yes|ERK Guid|ERK Guid|92021|[{00000000-0000-0000-0000-000000000000}]|: prior=Yes|ERK Guid stmt=ok|ERK Guid xml=Yes|ERK Guid|ERK Guid|[{00000000-0000-0000-0000-000000000000}]|:');
        O.Expect('num two A,{TAB}{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}', 'used=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92043|[A][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: prior=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[A][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|:');
        O.Expect('num two A{TAB},{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}', 'used=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92043|[A][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: prior=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[A][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|:');
        O.Expect('name {TAB}{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}', 'used=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92021|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: prior=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|:');
        O.Expect('name {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}{TAB}', 'used=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92021|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: prior=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|:');
        O.Expect('name {TAB}"{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}"', 'used=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92021|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: prior=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|:');
        O.Expect('name "{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}"{TAB}', 'used=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92021|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: prior=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|:');
        O.Expect('name "{TAB}{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}{TAB}"', 'used=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92021|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: prior=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|:');
        O.Expect('name {TAB}', 'used=Yes|ERK Guid|ERK Guid|92021|[{00000000-0000-0000-0000-000000000000}]|: prior=Yes|ERK Guid stmt=ok|ERK Guid xml=Yes|ERK Guid|ERK Guid|[{00000000-0000-0000-0000-000000000000}]|:');
        O.Expect('name two A,{TAB}{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}', 'used=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92043|[A][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: prior=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[A][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|:');
        O.Expect('name two A{TAB},{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}', 'used=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92043|[A][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: prior=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001} stmt=ok|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001} xml=Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|[A][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|:');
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

// local object: the layout of the primary key is what the tests above check.
table 92061 "ERK Enum Code Integer"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; F1; Enum "ERK Kind") { }
        field(2; F2; Code[20]) { }
        field(3; F3; Integer) { }
    }
    keys { key(PK; F1, F2, F3) { Clustered = true; } }
}

// local object: the layout of the primary key is what the tests above check.
table 92062 "ERK Option Code Integer"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; F1; Option) { OptionMembers = Alpha,Beta; }
        field(2; F2; Code[20]) { }
        field(3; F3; Integer) { }
    }
    keys { key(PK; F1, F2, F3) { Clustered = true; } }
}

// local object: the layout of the primary key is what the tests above check.
table 92063 "ERK Three Integers"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; F1; Integer) { }
        field(2; F2; Integer) { }
        field(3; F3; Integer) { }
    }
    keys { key(PK; F1, F2, F3) { Clustered = true; } }
}

// local object: the layout of the primary key is what the tests above check.
table 92064 "ERK Guid Integer"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; F1; Guid) { }
        field(2; F2; Integer) { }
    }
    keys { key(PK; F1, F2) { Clustered = true; } }
}

// local object: the layout of the primary key is what the tests above check.
table 92065 "ERK Option Integer"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; F1; Option) { OptionMembers = Alpha,Beta; }
        field(2; F2; Integer) { }
    }
    keys { key(PK; F1, F2) { Clustered = true; } }
}

// local object: the layout of the primary key is what the tests above check.
table 92066 "ERK Enum Integer"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; F1; Enum "ERK Kind") { }
        field(2; F2; Integer) { }
    }
    keys { key(PK; F1, F2) { Clustered = true; } }
}

// local object: the layout of the primary key is what the tests above check.
table 92067 "ERK Three Codes Integer"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; F1; Code[20]) { }
        field(2; F2; Code[20]) { }
        field(3; F3; Code[20]) { }
        field(4; F4; Integer) { }
    }
    keys { key(PK; F1, F2, F3, F4) { Clustered = true; } }
}

// local object: the layout of the primary key is what the tests above check.
table 92068 "ERK Text Text"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; F1; Text[20]) { }
        field(2; F2; Text[20]) { }
    }
    keys { key(PK; F1, F2) { Clustered = true; } }
}

// local object: the layout of the primary key is what the tests above check.
table 92069 "ERK Integer Date"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; F1; Integer) { }
        field(2; F2; Date) { }
    }
    keys { key(PK; F1, F2) { Clustered = true; } }
}

// local object: the layout of the primary key is what the tests above check.
table 92070 "ERK Integer Integer Text"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; F1; Integer) { }
        field(2; F2; Integer) { }
        field(3; F3; Text[20]) { }
    }
    keys { key(PK; F1, F2, F3) { Clustered = true; } }
}
