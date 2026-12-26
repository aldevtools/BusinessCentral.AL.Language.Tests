// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-evaluate-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); tables 92010-92050 and enum 92010 (EvaluateRecordIdEmptyKeyValues.al)
// Probe: written against BC 27.5, 28.5 and 29.0 (standalone app observed locally on all three); every literal asserted below is what BC produced.
// Facts: Evaluate(RecordId, Txt, 9) (format number 9) with every key text of EvaluateRecordIdEmptyKeyValues.al and EvaluateRecordIdKeyErrors.al,
//   by table number and by table name. Each row: the result used (Format(R), Format(R, 0, 9), TableNo, key values of R.GetRecord(), last
//   error code and text) and the statement inside a TryFunction (TableNo, last error). Runner PR 10155, review round 1 (H7, format number 9).
// BC versions: 27, 28, 29

codeunit 92063 "ERK Format 9 Empty Values"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // Evaluate(R, Txt, 9) with the result used on a fresh R (result, Format(R), Format(R, 0, 9), TableNo, key values, last error code:text),
    // then as a statement inside a TryFunction on a fresh R (ok or err, TableNo, last error).
    local procedure Ev9(var O: Codeunit "Probe Observer"; Name: Text; Txt: Text)
    var
        R: RecordId;
        Ok: Boolean;
        E: Text;
        Res: Text;
    begin
        Clear(R);
        ClearLastError();
        Ok := Evaluate(R, Txt, 9);
        E := LastErr();
        Res := Format(Ok) + '|' + Format(R) + '|' + Format(R, 0, 9) + '|' + Format(R.TableNo()) + '|' + KeyValues(R) + '|' + E;
        Clear(R);
        ClearLastError();
        if TryStmt9(Txt, R) then
            Res += ' stmt=ok|' + Format(R.TableNo())
        else begin
            E := LastErr();
            Res += ' stmt=err|' + Format(R.TableNo()) + '|' + E;
        end;
        O.Observe(Name, Res);
    end;

    [TryFunction]
    local procedure TryStmt9(Txt: Text; var R: RecordId)
    begin
        Evaluate(R, Txt, 9);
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
    procedure RecordId_Format9_EmptyValues_Code()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num A', '92010: A');
        Ev9(O, 'num <empty>', '92010: ');
        Ev9(O, 'num ""', '92010: ""');
        Ev9(O, 'num ,', '92010: ,');
        Ev9(O, 'num " "', '92010: " "');
        Ev9(O, 'name A', 'ERK Code: A');
        Ev9(O, 'name <empty>', 'ERK Code: ');
        Ev9(O, 'name ""', 'ERK Code: ""');
        Ev9(O, 'name ,', 'ERK Code: ,');
        Ev9(O, 'name " "', 'ERK Code: " "');
        O.Expect('num A', 'Yes|ERK Code: A|ERK Code: A|92010|[A]|: stmt=ok|92010');
        O.Expect('num <empty>', 'Yes|ERK Code|ERK Code|92010|[]|: stmt=ok|92010');
        O.Expect('num ""', 'Yes|ERK Code: ""|ERK Code: ""|92010|[]|: stmt=ok|92010');
        O.Expect('num ,', 'Yes|ERK Code: ""|ERK Code: ""|92010|[]|: stmt=ok|92010');
        O.Expect('num " "', 'Yes|ERK Code: ""|ERK Code: ""|92010|[]|: stmt=ok|92010');
        O.Expect('name A', 'Yes|ERK Code: A|ERK Code: A|92010|[A]|: stmt=ok|92010');
        O.Expect('name <empty>', 'Yes|ERK Code|ERK Code|92010|[]|: stmt=ok|92010');
        O.Expect('name ""', 'Yes|ERK Code: ""|ERK Code: ""|92010|[]|: stmt=ok|92010');
        O.Expect('name ,', 'Yes|ERK Code: ""|ERK Code: ""|92010|[]|: stmt=ok|92010');
        O.Expect('name " "', 'Yes|ERK Code: ""|ERK Code: ""|92010|[]|: stmt=ok|92010');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_EmptyValues_Text()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num a', '92011: a');
        Ev9(O, 'num <empty>', '92011: ');
        Ev9(O, 'num ""', '92011: ""');
        Ev9(O, 'num ,', '92011: ,');
        Ev9(O, 'num " "', '92011: " "');
        Ev9(O, 'name a', 'ERK Text: a');
        Ev9(O, 'name <empty>', 'ERK Text: ');
        Ev9(O, 'name ""', 'ERK Text: ""');
        Ev9(O, 'name ,', 'ERK Text: ,');
        Ev9(O, 'name " "', 'ERK Text: " "');
        O.Expect('num a', 'Yes|ERK Text: a|ERK Text: a|92011|[a]|: stmt=ok|92011');
        O.Expect('num <empty>', 'Yes|ERK Text|ERK Text|92011|[]|: stmt=ok|92011');
        O.Expect('num ""', 'Yes|ERK Text: ""|ERK Text: ""|92011|[]|: stmt=ok|92011');
        O.Expect('num ,', 'Yes|ERK Text: ""|ERK Text: ""|92011|[]|: stmt=ok|92011');
        O.Expect('num " "', 'Yes|ERK Text: " "|ERK Text: " "|92011|[ ]|: stmt=ok|92011');
        O.Expect('name a', 'Yes|ERK Text: a|ERK Text: a|92011|[a]|: stmt=ok|92011');
        O.Expect('name <empty>', 'Yes|ERK Text|ERK Text|92011|[]|: stmt=ok|92011');
        O.Expect('name ""', 'Yes|ERK Text: ""|ERK Text: ""|92011|[]|: stmt=ok|92011');
        O.Expect('name ,', 'Yes|ERK Text: ""|ERK Text: ""|92011|[]|: stmt=ok|92011');
        O.Expect('name " "', 'Yes|ERK Text: " "|ERK Text: " "|92011|[ ]|: stmt=ok|92011');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_EmptyValues_Integer()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num 5', '92012: 5');
        Ev9(O, 'num <empty>', '92012: ');
        Ev9(O, 'num ""', '92012: ""');
        Ev9(O, 'num ,', '92012: ,');
        Ev9(O, 'num " "', '92012: " "');
        Ev9(O, 'name 5', 'ERK Integer: 5');
        Ev9(O, 'name <empty>', 'ERK Integer: ');
        Ev9(O, 'name ""', 'ERK Integer: ""');
        Ev9(O, 'name ,', 'ERK Integer: ,');
        Ev9(O, 'name " "', 'ERK Integer: " "');
        O.Expect('num 5', 'Yes|ERK Integer: 5|ERK Integer: 5|92012|[5]|: stmt=ok|92012');
        O.Expect('num <empty>', 'Yes|ERK Integer|ERK Integer|92012|[0]|: stmt=ok|92012');
        O.Expect('num ""', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num ,', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num " "', 'No|||0||Evaluate:The value " " can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value " " can''t be evaluated into type Integer.');
        O.Expect('name 5', 'Yes|ERK Integer: 5|ERK Integer: 5|92012|[5]|: stmt=ok|92012');
        O.Expect('name <empty>', 'Yes|ERK Integer|ERK Integer|92012|[0]|: stmt=ok|92012');
        O.Expect('name ""', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name ,', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name " "', 'No|||0||Evaluate:The value " " can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value " " can''t be evaluated into type Integer.');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_EmptyValues_BigInteger()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num 7', '92013: 7');
        Ev9(O, 'num <empty>', '92013: ');
        Ev9(O, 'num ""', '92013: ""');
        Ev9(O, 'num ,', '92013: ,');
        Ev9(O, 'num " "', '92013: " "');
        Ev9(O, 'name 7', 'ERK BigInteger: 7');
        Ev9(O, 'name <empty>', 'ERK BigInteger: ');
        Ev9(O, 'name ""', 'ERK BigInteger: ""');
        Ev9(O, 'name ,', 'ERK BigInteger: ,');
        Ev9(O, 'name " "', 'ERK BigInteger: " "');
        O.Expect('num 7', 'Yes|ERK BigInteger: 7|ERK BigInteger: 7|92013|[7]|: stmt=ok|92013');
        O.Expect('num <empty>', 'Yes|ERK BigInteger|ERK BigInteger|92013|[0]|: stmt=ok|92013');
        O.Expect('num ""', 'No|||0||Evaluate:The value "" can''t be evaluated into type BigInteger. stmt=err|0|Evaluate:The value "" can''t be evaluated into type BigInteger.');
        O.Expect('num ,', 'No|||0||Evaluate:The value "" can''t be evaluated into type BigInteger. stmt=err|0|Evaluate:The value "" can''t be evaluated into type BigInteger.');
        O.Expect('num " "', 'No|||0||Evaluate:The value " " can''t be evaluated into type BigInteger. stmt=err|0|Evaluate:The value " " can''t be evaluated into type BigInteger.');
        O.Expect('name 7', 'Yes|ERK BigInteger: 7|ERK BigInteger: 7|92013|[7]|: stmt=ok|92013');
        O.Expect('name <empty>', 'Yes|ERK BigInteger|ERK BigInteger|92013|[0]|: stmt=ok|92013');
        O.Expect('name ""', 'No|||0||Evaluate:The value "" can''t be evaluated into type BigInteger. stmt=err|0|Evaluate:The value "" can''t be evaluated into type BigInteger.');
        O.Expect('name ,', 'No|||0||Evaluate:The value "" can''t be evaluated into type BigInteger. stmt=err|0|Evaluate:The value "" can''t be evaluated into type BigInteger.');
        O.Expect('name " "', 'No|||0||Evaluate:The value " " can''t be evaluated into type BigInteger. stmt=err|0|Evaluate:The value " " can''t be evaluated into type BigInteger.');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_EmptyValues_Decimal()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num 2', '92014: 2');
        Ev9(O, 'num <empty>', '92014: ');
        Ev9(O, 'num ""', '92014: ""');
        Ev9(O, 'num ,', '92014: ,');
        Ev9(O, 'num " "', '92014: " "');
        Ev9(O, 'name 2', 'ERK Decimal: 2');
        Ev9(O, 'name <empty>', 'ERK Decimal: ');
        Ev9(O, 'name ""', 'ERK Decimal: ""');
        Ev9(O, 'name ,', 'ERK Decimal: ,');
        Ev9(O, 'name " "', 'ERK Decimal: " "');
        O.Expect('num 2', 'Yes|ERK Decimal: 2|ERK Decimal: 2|92014|[2]|: stmt=ok|92014');
        O.Expect('num <empty>', 'Yes|ERK Decimal|ERK Decimal|92014|[0]|: stmt=ok|92014');
        O.Expect('num ""', 'No|||0||Evaluate:The value "" can''t be evaluated into type Decimal. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Decimal.');
        O.Expect('num ,', 'No|||0||Evaluate:The value "" can''t be evaluated into type Decimal. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Decimal.');
        O.Expect('num " "', 'No|||0||Evaluate:The value " " can''t be evaluated into type Decimal. stmt=err|0|Evaluate:The value " " can''t be evaluated into type Decimal.');
        O.Expect('name 2', 'Yes|ERK Decimal: 2|ERK Decimal: 2|92014|[2]|: stmt=ok|92014');
        O.Expect('name <empty>', 'Yes|ERK Decimal|ERK Decimal|92014|[0]|: stmt=ok|92014');
        O.Expect('name ""', 'No|||0||Evaluate:The value "" can''t be evaluated into type Decimal. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Decimal.');
        O.Expect('name ,', 'No|||0||Evaluate:The value "" can''t be evaluated into type Decimal. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Decimal.');
        O.Expect('name " "', 'No|||0||Evaluate:The value " " can''t be evaluated into type Decimal. stmt=err|0|Evaluate:The value " " can''t be evaluated into type Decimal.');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_EmptyValues_Option()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num Beta', '92015: Beta');
        Ev9(O, 'num <empty>', '92015: ');
        Ev9(O, 'num ""', '92015: ""');
        Ev9(O, 'num ,', '92015: ,');
        Ev9(O, 'num " "', '92015: " "');
        Ev9(O, 'name Beta', 'ERK Option: Beta');
        Ev9(O, 'name <empty>', 'ERK Option: ');
        Ev9(O, 'name ""', 'ERK Option: ""');
        Ev9(O, 'name ,', 'ERK Option: ,');
        Ev9(O, 'name " "', 'ERK Option: " "');
        O.Expect('num Beta', 'Yes|ERK Option: Beta|ERK Option: 1|92015|[1]|: stmt=ok|92015');
        O.Expect('num <empty>', 'Yes|ERK Option|ERK Option|92015|[0]|: stmt=ok|92015');
        O.Expect('num ""', 'No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta stmt=err|0|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num ,', 'No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta stmt=err|0|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num " "', 'No|||0||InvalidOptionString:'' '' is not an option. The existing options are: Alpha,Beta stmt=err|0|InvalidOptionString:'' '' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name Beta', 'Yes|ERK Option: Beta|ERK Option: 1|92015|[1]|: stmt=ok|92015');
        O.Expect('name <empty>', 'Yes|ERK Option|ERK Option|92015|[0]|: stmt=ok|92015');
        O.Expect('name ""', 'No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta stmt=err|0|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name ,', 'No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta stmt=err|0|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name " "', 'No|||0||InvalidOptionString:'' '' is not an option. The existing options are: Alpha,Beta stmt=err|0|InvalidOptionString:'' '' is not an option. The existing options are: Alpha,Beta');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_EmptyValues_Enum()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num Beta', '92016: Beta');
        Ev9(O, 'num <empty>', '92016: ');
        Ev9(O, 'num ""', '92016: ""');
        Ev9(O, 'num ,', '92016: ,');
        Ev9(O, 'num " "', '92016: " "');
        Ev9(O, 'name Beta', 'ERK Enum: Beta');
        Ev9(O, 'name <empty>', 'ERK Enum: ');
        Ev9(O, 'name ""', 'ERK Enum: ""');
        Ev9(O, 'name ,', 'ERK Enum: ,');
        Ev9(O, 'name " "', 'ERK Enum: " "');
        O.Expect('num Beta', 'Yes|ERK Enum: Beta|ERK Enum: 1|92016|[1]|: stmt=ok|92016');
        O.Expect('num <empty>', 'Yes|ERK Enum|ERK Enum|92016|[0]|: stmt=ok|92016');
        O.Expect('num ""', 'No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta stmt=err|0|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num ,', 'No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta stmt=err|0|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num " "', 'No|||0||InvalidOptionString:'' '' is not an option. The existing options are: Alpha,Beta stmt=err|0|InvalidOptionString:'' '' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name Beta', 'Yes|ERK Enum: Beta|ERK Enum: 1|92016|[1]|: stmt=ok|92016');
        O.Expect('name <empty>', 'Yes|ERK Enum|ERK Enum|92016|[0]|: stmt=ok|92016');
        O.Expect('name ""', 'No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta stmt=err|0|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name ,', 'No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta stmt=err|0|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name " "', 'No|||0||InvalidOptionString:'' '' is not an option. The existing options are: Alpha,Beta stmt=err|0|InvalidOptionString:'' '' is not an option. The existing options are: Alpha,Beta');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_EmptyValues_Boolean()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num Yes', '92017: Yes');
        Ev9(O, 'num <empty>', '92017: ');
        Ev9(O, 'num ""', '92017: ""');
        Ev9(O, 'num ,', '92017: ,');
        Ev9(O, 'num " "', '92017: " "');
        Ev9(O, 'name Yes', 'ERK Boolean: Yes');
        Ev9(O, 'name <empty>', 'ERK Boolean: ');
        Ev9(O, 'name ""', 'ERK Boolean: ""');
        Ev9(O, 'name ,', 'ERK Boolean: ,');
        Ev9(O, 'name " "', 'ERK Boolean: " "');
        O.Expect('num Yes', 'No|||0||Evaluate:The value "Yes" can''t be evaluated into type Boolean. stmt=err|0|Evaluate:The value "Yes" can''t be evaluated into type Boolean.');
        O.Expect('num <empty>', 'Yes|ERK Boolean|ERK Boolean|92017|[false]|: stmt=ok|92017');
        O.Expect('num ""', 'No|||0||Evaluate:The value "" can''t be evaluated into type Boolean. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Boolean.');
        O.Expect('num ,', 'No|||0||Evaluate:The value "" can''t be evaluated into type Boolean. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Boolean.');
        O.Expect('num " "', 'No|||0||Evaluate:The value "" can''t be evaluated into type Boolean. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Boolean.');
        O.Expect('name Yes', 'No|||0||Evaluate:The value "Yes" can''t be evaluated into type Boolean. stmt=err|0|Evaluate:The value "Yes" can''t be evaluated into type Boolean.');
        O.Expect('name <empty>', 'Yes|ERK Boolean|ERK Boolean|92017|[false]|: stmt=ok|92017');
        O.Expect('name ""', 'No|||0||Evaluate:The value "" can''t be evaluated into type Boolean. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Boolean.');
        O.Expect('name ,', 'No|||0||Evaluate:The value "" can''t be evaluated into type Boolean. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Boolean.');
        O.Expect('name " "', 'No|||0||Evaluate:The value "" can''t be evaluated into type Boolean. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Boolean.');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_EmptyValues_Date()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num D', '92018: ' + Format(DMY2Date(2, 1, 2024)));
        Ev9(O, 'num <empty>', '92018: ');
        Ev9(O, 'num ""', '92018: ""');
        Ev9(O, 'num ,', '92018: ,');
        Ev9(O, 'num " "', '92018: " "');
        Ev9(O, 'name D', 'ERK Date: ' + Format(DMY2Date(2, 1, 2024)));
        Ev9(O, 'name <empty>', 'ERK Date: ');
        Ev9(O, 'name ""', 'ERK Date: ""');
        Ev9(O, 'name ,', 'ERK Date: ,');
        Ev9(O, 'name " "', 'ERK Date: " "');
        O.Expect('num D', 'No|||0||Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. stmt=err|0|Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('num <empty>', 'Yes|ERK Date|ERK Date|92018|[]|: stmt=ok|92018');
        O.Expect('num ""', 'Yes|ERK Date: ""|ERK Date: ""|92018|[]|: stmt=ok|92018');
        O.Expect('num ,', 'Yes|ERK Date: ""|ERK Date: ""|92018|[]|: stmt=ok|92018');
        O.Expect('num " "', 'Yes|ERK Date: ""|ERK Date: ""|92018|[]|: stmt=ok|92018');
        O.Expect('name D', 'No|||0||Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. stmt=err|0|Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('name <empty>', 'Yes|ERK Date|ERK Date|92018|[]|: stmt=ok|92018');
        O.Expect('name ""', 'Yes|ERK Date: ""|ERK Date: ""|92018|[]|: stmt=ok|92018');
        O.Expect('name ,', 'Yes|ERK Date: ""|ERK Date: ""|92018|[]|: stmt=ok|92018');
        O.Expect('name " "', 'Yes|ERK Date: ""|ERK Date: ""|92018|[]|: stmt=ok|92018');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_EmptyValues_Time()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num T', '92019: ' + Format(100000T));
        Ev9(O, 'num <empty>', '92019: ');
        Ev9(O, 'num ""', '92019: ""');
        Ev9(O, 'num ,', '92019: ,');
        Ev9(O, 'num " "', '92019: " "');
        Ev9(O, 'name T', 'ERK Time: ' + Format(100000T));
        Ev9(O, 'name <empty>', 'ERK Time: ');
        Ev9(O, 'name ""', 'ERK Time: ""');
        Ev9(O, 'name ,', 'ERK Time: ,');
        Ev9(O, 'name " "', 'ERK Time: " "');
        O.Expect('num T', 'No|||0||Evaluate:The value "10:00:00 AM" can''t be evaluated into type Time. stmt=err|0|Evaluate:The value "10:00:00 AM" can''t be evaluated into type Time.');
        O.Expect('num <empty>', 'Yes|ERK Time|ERK Time|92019|[]|: stmt=ok|92019');
        O.Expect('num ""', 'Yes|ERK Time: ""|ERK Time: ""|92019|[]|: stmt=ok|92019');
        O.Expect('num ,', 'Yes|ERK Time: ""|ERK Time: ""|92019|[]|: stmt=ok|92019');
        O.Expect('num " "', 'Yes|ERK Time: ""|ERK Time: ""|92019|[]|: stmt=ok|92019');
        O.Expect('name T', 'No|||0||Evaluate:The value "10:00:00 AM" can''t be evaluated into type Time. stmt=err|0|Evaluate:The value "10:00:00 AM" can''t be evaluated into type Time.');
        O.Expect('name <empty>', 'Yes|ERK Time|ERK Time|92019|[]|: stmt=ok|92019');
        O.Expect('name ""', 'Yes|ERK Time: ""|ERK Time: ""|92019|[]|: stmt=ok|92019');
        O.Expect('name ,', 'Yes|ERK Time: ""|ERK Time: ""|92019|[]|: stmt=ok|92019');
        O.Expect('name " "', 'Yes|ERK Time: ""|ERK Time: ""|92019|[]|: stmt=ok|92019');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_EmptyValues_DateTime_ByNumber()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num DT', '92020: ' + Format(CreateDateTime(DMY2Date(2, 1, 2024), 100000T)));
        Ev9(O, 'num <empty>', '92020: ');
        Ev9(O, 'num ""', '92020: ""');
        Ev9(O, 'num ,', '92020: ,');
        Ev9(O, 'num " "', '92020: " "');
        O.Expect('num DT', 'No|||0||Evaluate:The value "01/02/24 10:00 AM" can''t be evaluated into type DateTime. stmt=err|0|Evaluate:The value "01/02/24 10:00 AM" can''t be evaluated into type DateTime.');
        O.Expect('num <empty>', 'Yes|ERK DateTime|ERK DateTime|92020|[]|: stmt=ok|92020');
        O.Expect('num ""', 'Yes|ERK DateTime: ""|ERK DateTime: ""|92020|[]|: stmt=ok|92020');
        O.Expect('num ,', 'Yes|ERK DateTime: ""|ERK DateTime: ""|92020|[]|: stmt=ok|92020');
        O.Expect('num " "', 'Yes|ERK DateTime: ""|ERK DateTime: ""|92020|[]|: stmt=ok|92020');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_EmptyValues_DateTime_ByName()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'name DT', 'ERK DateTime: ' + Format(CreateDateTime(DMY2Date(2, 1, 2024), 100000T)));
        Ev9(O, 'name <empty>', 'ERK DateTime: ');
        Ev9(O, 'name ""', 'ERK DateTime: ""');
        Ev9(O, 'name ,', 'ERK DateTime: ,');
        Ev9(O, 'name " "', 'ERK DateTime: " "');
        O.Expect('name DT', 'No|||0||Evaluate:The value "01/02/24 10:00 AM" can''t be evaluated into type DateTime. stmt=err|0|Evaluate:The value "01/02/24 10:00 AM" can''t be evaluated into type DateTime.');
        O.Expect('name <empty>', 'Yes|ERK DateTime|ERK DateTime|92020|[]|: stmt=ok|92020');
        O.Expect('name ""', 'Yes|ERK DateTime: ""|ERK DateTime: ""|92020|[]|: stmt=ok|92020');
        O.Expect('name ,', 'Yes|ERK DateTime: ""|ERK DateTime: ""|92020|[]|: stmt=ok|92020');
        O.Expect('name " "', 'Yes|ERK DateTime: ""|ERK DateTime: ""|92020|[]|: stmt=ok|92020');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_EmptyValues_Guid_ByNumber()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num G', '92021: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}');
        Ev9(O, 'num <empty>', '92021: ');
        Ev9(O, 'num ""', '92021: ""');
        Ev9(O, 'num ,', '92021: ,');
        Ev9(O, 'num " "', '92021: " "');
        O.Expect('num G', 'Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92021|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: stmt=ok|92021');
        O.Expect('num <empty>', 'Yes|ERK Guid|ERK Guid|92021|[{00000000-0000-0000-0000-000000000000}]|: stmt=ok|92021');
        O.Expect('num ""', 'No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. stmt=err|0|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('num ,', 'No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. stmt=err|0|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('num " "', 'No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. stmt=err|0|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_EmptyValues_Guid_ByName()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'name G', 'ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}');
        Ev9(O, 'name <empty>', 'ERK Guid: ');
        Ev9(O, 'name ""', 'ERK Guid: ""');
        Ev9(O, 'name ,', 'ERK Guid: ,');
        Ev9(O, 'name " "', 'ERK Guid: " "');
        O.Expect('name G', 'Yes|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92021|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: stmt=ok|92021');
        O.Expect('name <empty>', 'Yes|ERK Guid|ERK Guid|92021|[{00000000-0000-0000-0000-000000000000}]|: stmt=ok|92021');
        O.Expect('name ""', 'No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. stmt=err|0|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('name ,', 'No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. stmt=err|0|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('name " "', 'No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. stmt=err|0|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_EmptyValues_TextCode()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num a,A', '92022: a,A');
        Ev9(O, 'num a,', '92022: a,');
        Ev9(O, 'num ,A', '92022: ,A');
        Ev9(O, 'num ,', '92022: ,');
        Ev9(O, 'num "",A', '92022: "",A');
        Ev9(O, 'num a,""', '92022: a,""');
        Ev9(O, 'num a,A,', '92022: a,A,');
        Ev9(O, 'name a,A', 'ERK Text Code: a,A');
        Ev9(O, 'name a,', 'ERK Text Code: a,');
        Ev9(O, 'name ,A', 'ERK Text Code: ,A');
        Ev9(O, 'name ,', 'ERK Text Code: ,');
        Ev9(O, 'name "",A', 'ERK Text Code: "",A');
        Ev9(O, 'name a,""', 'ERK Text Code: a,""');
        Ev9(O, 'name a,A,', 'ERK Text Code: a,A,');
        O.Expect('num a,A', 'Yes|ERK Text Code: a,A|ERK Text Code: a,A|92022|[a][A]|: stmt=ok|92022');
        O.Expect('num a,', 'Yes|ERK Text Code: a|ERK Text Code: a|92022|[a][]|: stmt=ok|92022');
        O.Expect('num ,A', 'Yes|ERK Text Code: "",A|ERK Text Code: "",A|92022|[][A]|: stmt=ok|92022');
        O.Expect('num ,', 'Yes|ERK Text Code: ""|ERK Text Code: ""|92022|[][]|: stmt=ok|92022');
        O.Expect('num "",A', 'Yes|ERK Text Code: "",A|ERK Text Code: "",A|92022|[][A]|: stmt=ok|92022');
        O.Expect('num a,""', 'Yes|ERK Text Code: a,""|ERK Text Code: a,""|92022|[a][]|: stmt=ok|92022');
        O.Expect('num a,A,', 'Yes|ERK Text Code: a,A|ERK Text Code: a,A|92022|[a][A]|: stmt=ok|92022');
        O.Expect('name a,A', 'Yes|ERK Text Code: a,A|ERK Text Code: a,A|92022|[a][A]|: stmt=ok|92022');
        O.Expect('name a,', 'Yes|ERK Text Code: a|ERK Text Code: a|92022|[a][]|: stmt=ok|92022');
        O.Expect('name ,A', 'Yes|ERK Text Code: "",A|ERK Text Code: "",A|92022|[][A]|: stmt=ok|92022');
        O.Expect('name ,', 'Yes|ERK Text Code: ""|ERK Text Code: ""|92022|[][]|: stmt=ok|92022');
        O.Expect('name "",A', 'Yes|ERK Text Code: "",A|ERK Text Code: "",A|92022|[][A]|: stmt=ok|92022');
        O.Expect('name a,""', 'Yes|ERK Text Code: a,""|ERK Text Code: a,""|92022|[a][]|: stmt=ok|92022');
        O.Expect('name a,A,', 'Yes|ERK Text Code: a,A|ERK Text Code: a,A|92022|[a][A]|: stmt=ok|92022');
        O.Verify();
    end;





    [Test]
    procedure RecordId_Format9_EmptyValues_IntegerCode()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num 5,A', '92023: 5,A');
        Ev9(O, 'num 5,', '92023: 5,');
        Ev9(O, 'num ,A', '92023: ,A');
        Ev9(O, 'num ,', '92023: ,');
        Ev9(O, 'num "",A', '92023: "",A');
        Ev9(O, 'num 5,""', '92023: 5,""');
        Ev9(O, 'num 5,A,', '92023: 5,A,');
        Ev9(O, 'name 5,A', 'ERK Integer Code: 5,A');
        Ev9(O, 'name 5,', 'ERK Integer Code: 5,');
        Ev9(O, 'name ,A', 'ERK Integer Code: ,A');
        Ev9(O, 'name ,', 'ERK Integer Code: ,');
        Ev9(O, 'name "",A', 'ERK Integer Code: "",A');
        Ev9(O, 'name 5,""', 'ERK Integer Code: 5,""');
        Ev9(O, 'name 5,A,', 'ERK Integer Code: 5,A,');
        O.Expect('num 5,A', 'Yes|ERK Integer Code: 5,A|ERK Integer Code: 5,A|92023|[5][A]|: stmt=ok|92023');
        O.Expect('num 5,', 'Yes|ERK Integer Code: 5|ERK Integer Code: 5|92023|[5][]|: stmt=ok|92023');
        O.Expect('num ,A', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num ,', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num "",A', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num 5,""', 'Yes|ERK Integer Code: 5,""|ERK Integer Code: 5,""|92023|[5][]|: stmt=ok|92023');
        O.Expect('num 5,A,', 'Yes|ERK Integer Code: 5,A|ERK Integer Code: 5,A|92023|[5][A]|: stmt=ok|92023');
        O.Expect('name 5,A', 'Yes|ERK Integer Code: 5,A|ERK Integer Code: 5,A|92023|[5][A]|: stmt=ok|92023');
        O.Expect('name 5,', 'Yes|ERK Integer Code: 5|ERK Integer Code: 5|92023|[5][]|: stmt=ok|92023');
        O.Expect('name ,A', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name ,', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name "",A', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name 5,""', 'Yes|ERK Integer Code: 5,""|ERK Integer Code: 5,""|92023|[5][]|: stmt=ok|92023');
        O.Expect('name 5,A,', 'Yes|ERK Integer Code: 5,A|ERK Integer Code: 5,A|92023|[5][A]|: stmt=ok|92023');
        O.Verify();
    end;





    [Test]
    procedure RecordId_Format9_EmptyValues_BigIntegerCode()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num 7,A', '92024: 7,A');
        Ev9(O, 'num 7,', '92024: 7,');
        Ev9(O, 'num ,A', '92024: ,A');
        Ev9(O, 'num ,', '92024: ,');
        Ev9(O, 'num "",A', '92024: "",A');
        Ev9(O, 'num 7,""', '92024: 7,""');
        Ev9(O, 'num 7,A,', '92024: 7,A,');
        Ev9(O, 'name 7,A', 'ERK BigInteger Code: 7,A');
        Ev9(O, 'name 7,', 'ERK BigInteger Code: 7,');
        Ev9(O, 'name ,A', 'ERK BigInteger Code: ,A');
        Ev9(O, 'name ,', 'ERK BigInteger Code: ,');
        Ev9(O, 'name "",A', 'ERK BigInteger Code: "",A');
        Ev9(O, 'name 7,""', 'ERK BigInteger Code: 7,""');
        Ev9(O, 'name 7,A,', 'ERK BigInteger Code: 7,A,');
        O.Expect('num 7,A', 'Yes|ERK BigInteger Code: 7,A|ERK BigInteger Code: 7,A|92024|[7][A]|: stmt=ok|92024');
        O.Expect('num 7,', 'Yes|ERK BigInteger Code: 7|ERK BigInteger Code: 7|92024|[7][]|: stmt=ok|92024');
        O.Expect('num ,A', 'No|||0||Evaluate:The value "" can''t be evaluated into type BigInteger. stmt=err|0|Evaluate:The value "" can''t be evaluated into type BigInteger.');
        O.Expect('num ,', 'No|||0||Evaluate:The value "" can''t be evaluated into type BigInteger. stmt=err|0|Evaluate:The value "" can''t be evaluated into type BigInteger.');
        O.Expect('num "",A', 'No|||0||Evaluate:The value "" can''t be evaluated into type BigInteger. stmt=err|0|Evaluate:The value "" can''t be evaluated into type BigInteger.');
        O.Expect('num 7,""', 'Yes|ERK BigInteger Code: 7,""|ERK BigInteger Code: 7,""|92024|[7][]|: stmt=ok|92024');
        O.Expect('num 7,A,', 'Yes|ERK BigInteger Code: 7,A|ERK BigInteger Code: 7,A|92024|[7][A]|: stmt=ok|92024');
        O.Expect('name 7,A', 'Yes|ERK BigInteger Code: 7,A|ERK BigInteger Code: 7,A|92024|[7][A]|: stmt=ok|92024');
        O.Expect('name 7,', 'Yes|ERK BigInteger Code: 7|ERK BigInteger Code: 7|92024|[7][]|: stmt=ok|92024');
        O.Expect('name ,A', 'No|||0||Evaluate:The value "" can''t be evaluated into type BigInteger. stmt=err|0|Evaluate:The value "" can''t be evaluated into type BigInteger.');
        O.Expect('name ,', 'No|||0||Evaluate:The value "" can''t be evaluated into type BigInteger. stmt=err|0|Evaluate:The value "" can''t be evaluated into type BigInteger.');
        O.Expect('name "",A', 'No|||0||Evaluate:The value "" can''t be evaluated into type BigInteger. stmt=err|0|Evaluate:The value "" can''t be evaluated into type BigInteger.');
        O.Expect('name 7,""', 'Yes|ERK BigInteger Code: 7,""|ERK BigInteger Code: 7,""|92024|[7][]|: stmt=ok|92024');
        O.Expect('name 7,A,', 'Yes|ERK BigInteger Code: 7,A|ERK BigInteger Code: 7,A|92024|[7][A]|: stmt=ok|92024');
        O.Verify();
    end;





    [Test]
    procedure RecordId_Format9_EmptyValues_DecimalCode()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num 2,A', '92025: 2,A');
        Ev9(O, 'num 2,', '92025: 2,');
        Ev9(O, 'num ,A', '92025: ,A');
        Ev9(O, 'num ,', '92025: ,');
        Ev9(O, 'num "",A', '92025: "",A');
        Ev9(O, 'num 2,""', '92025: 2,""');
        Ev9(O, 'num 2,A,', '92025: 2,A,');
        Ev9(O, 'name 2,A', 'ERK Decimal Code: 2,A');
        Ev9(O, 'name 2,', 'ERK Decimal Code: 2,');
        Ev9(O, 'name ,A', 'ERK Decimal Code: ,A');
        Ev9(O, 'name ,', 'ERK Decimal Code: ,');
        Ev9(O, 'name "",A', 'ERK Decimal Code: "",A');
        Ev9(O, 'name 2,""', 'ERK Decimal Code: 2,""');
        Ev9(O, 'name 2,A,', 'ERK Decimal Code: 2,A,');
        O.Expect('num 2,A', 'Yes|ERK Decimal Code: 2,A|ERK Decimal Code: 2,A|92025|[2][A]|: stmt=ok|92025');
        O.Expect('num 2,', 'Yes|ERK Decimal Code: 2|ERK Decimal Code: 2|92025|[2][]|: stmt=ok|92025');
        O.Expect('num ,A', 'No|||0||Evaluate:The value "" can''t be evaluated into type Decimal. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Decimal.');
        O.Expect('num ,', 'No|||0||Evaluate:The value "" can''t be evaluated into type Decimal. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Decimal.');
        O.Expect('num "",A', 'No|||0||Evaluate:The value "" can''t be evaluated into type Decimal. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Decimal.');
        O.Expect('num 2,""', 'Yes|ERK Decimal Code: 2,""|ERK Decimal Code: 2,""|92025|[2][]|: stmt=ok|92025');
        O.Expect('num 2,A,', 'Yes|ERK Decimal Code: 2,A|ERK Decimal Code: 2,A|92025|[2][A]|: stmt=ok|92025');
        O.Expect('name 2,A', 'Yes|ERK Decimal Code: 2,A|ERK Decimal Code: 2,A|92025|[2][A]|: stmt=ok|92025');
        O.Expect('name 2,', 'Yes|ERK Decimal Code: 2|ERK Decimal Code: 2|92025|[2][]|: stmt=ok|92025');
        O.Expect('name ,A', 'No|||0||Evaluate:The value "" can''t be evaluated into type Decimal. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Decimal.');
        O.Expect('name ,', 'No|||0||Evaluate:The value "" can''t be evaluated into type Decimal. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Decimal.');
        O.Expect('name "",A', 'No|||0||Evaluate:The value "" can''t be evaluated into type Decimal. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Decimal.');
        O.Expect('name 2,""', 'Yes|ERK Decimal Code: 2,""|ERK Decimal Code: 2,""|92025|[2][]|: stmt=ok|92025');
        O.Expect('name 2,A,', 'Yes|ERK Decimal Code: 2,A|ERK Decimal Code: 2,A|92025|[2][A]|: stmt=ok|92025');
        O.Verify();
    end;





    [Test]
    procedure RecordId_Format9_EmptyValues_OptionCode()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num Beta,A', '92026: Beta,A');
        Ev9(O, 'num Beta,', '92026: Beta,');
        Ev9(O, 'num ,A', '92026: ,A');
        Ev9(O, 'num ,', '92026: ,');
        Ev9(O, 'num "",A', '92026: "",A');
        Ev9(O, 'num Beta,""', '92026: Beta,""');
        Ev9(O, 'num Beta,A,', '92026: Beta,A,');
        Ev9(O, 'name Beta,A', 'ERK Option Code: Beta,A');
        Ev9(O, 'name Beta,', 'ERK Option Code: Beta,');
        Ev9(O, 'name ,A', 'ERK Option Code: ,A');
        Ev9(O, 'name ,', 'ERK Option Code: ,');
        Ev9(O, 'name "",A', 'ERK Option Code: "",A');
        Ev9(O, 'name Beta,""', 'ERK Option Code: Beta,""');
        Ev9(O, 'name Beta,A,', 'ERK Option Code: Beta,A,');
        O.Expect('num Beta,A', 'Yes|ERK Option Code: Beta,A|ERK Option Code: 1,A|92026|[1][A]|: stmt=ok|92026');
        O.Expect('num Beta,', 'Yes|ERK Option Code: Beta|ERK Option Code: 1|92026|[1][]|: stmt=ok|92026');
        O.Expect('num ,A', 'No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta stmt=err|0|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num ,', 'No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta stmt=err|0|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num "",A', 'No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta stmt=err|0|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num Beta,""', 'Yes|ERK Option Code: Beta,""|ERK Option Code: 1,""|92026|[1][]|: stmt=ok|92026');
        O.Expect('num Beta,A,', 'Yes|ERK Option Code: Beta,A|ERK Option Code: 1,A|92026|[1][A]|: stmt=ok|92026');
        O.Expect('name Beta,A', 'Yes|ERK Option Code: Beta,A|ERK Option Code: 1,A|92026|[1][A]|: stmt=ok|92026');
        O.Expect('name Beta,', 'Yes|ERK Option Code: Beta|ERK Option Code: 1|92026|[1][]|: stmt=ok|92026');
        O.Expect('name ,A', 'No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta stmt=err|0|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name ,', 'No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta stmt=err|0|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name "",A', 'No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta stmt=err|0|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name Beta,""', 'Yes|ERK Option Code: Beta,""|ERK Option Code: 1,""|92026|[1][]|: stmt=ok|92026');
        O.Expect('name Beta,A,', 'Yes|ERK Option Code: Beta,A|ERK Option Code: 1,A|92026|[1][A]|: stmt=ok|92026');
        O.Verify();
    end;





    [Test]
    procedure RecordId_Format9_EmptyValues_EnumCode()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num Beta,A', '92027: Beta,A');
        Ev9(O, 'num Beta,', '92027: Beta,');
        Ev9(O, 'num ,A', '92027: ,A');
        Ev9(O, 'num ,', '92027: ,');
        Ev9(O, 'num "",A', '92027: "",A');
        Ev9(O, 'num Beta,""', '92027: Beta,""');
        Ev9(O, 'num Beta,A,', '92027: Beta,A,');
        Ev9(O, 'name Beta,A', 'ERK Enum Code: Beta,A');
        Ev9(O, 'name Beta,', 'ERK Enum Code: Beta,');
        Ev9(O, 'name ,A', 'ERK Enum Code: ,A');
        Ev9(O, 'name ,', 'ERK Enum Code: ,');
        Ev9(O, 'name "",A', 'ERK Enum Code: "",A');
        Ev9(O, 'name Beta,""', 'ERK Enum Code: Beta,""');
        Ev9(O, 'name Beta,A,', 'ERK Enum Code: Beta,A,');
        O.Expect('num Beta,A', 'Yes|ERK Enum Code: Beta,A|ERK Enum Code: 1,A|92027|[1][A]|: stmt=ok|92027');
        O.Expect('num Beta,', 'Yes|ERK Enum Code: Beta|ERK Enum Code: 1|92027|[1][]|: stmt=ok|92027');
        O.Expect('num ,A', 'No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta stmt=err|0|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num ,', 'No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta stmt=err|0|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num "",A', 'No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta stmt=err|0|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num Beta,""', 'Yes|ERK Enum Code: Beta,""|ERK Enum Code: 1,""|92027|[1][]|: stmt=ok|92027');
        O.Expect('num Beta,A,', 'Yes|ERK Enum Code: Beta,A|ERK Enum Code: 1,A|92027|[1][A]|: stmt=ok|92027');
        O.Expect('name Beta,A', 'Yes|ERK Enum Code: Beta,A|ERK Enum Code: 1,A|92027|[1][A]|: stmt=ok|92027');
        O.Expect('name Beta,', 'Yes|ERK Enum Code: Beta|ERK Enum Code: 1|92027|[1][]|: stmt=ok|92027');
        O.Expect('name ,A', 'No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta stmt=err|0|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name ,', 'No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta stmt=err|0|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name "",A', 'No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta stmt=err|0|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name Beta,""', 'Yes|ERK Enum Code: Beta,""|ERK Enum Code: 1,""|92027|[1][]|: stmt=ok|92027');
        O.Expect('name Beta,A,', 'Yes|ERK Enum Code: Beta,A|ERK Enum Code: 1,A|92027|[1][A]|: stmt=ok|92027');
        O.Verify();
    end;





    [Test]
    procedure RecordId_Format9_EmptyValues_BooleanCode()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num Yes,A', '92028: Yes,A');
        Ev9(O, 'num Yes,', '92028: Yes,');
        Ev9(O, 'num ,A', '92028: ,A');
        Ev9(O, 'num ,', '92028: ,');
        Ev9(O, 'num "",A', '92028: "",A');
        Ev9(O, 'num Yes,""', '92028: Yes,""');
        Ev9(O, 'num Yes,A,', '92028: Yes,A,');
        Ev9(O, 'name Yes,A', 'ERK Boolean Code: Yes,A');
        Ev9(O, 'name Yes,', 'ERK Boolean Code: Yes,');
        Ev9(O, 'name ,A', 'ERK Boolean Code: ,A');
        Ev9(O, 'name ,', 'ERK Boolean Code: ,');
        Ev9(O, 'name "",A', 'ERK Boolean Code: "",A');
        Ev9(O, 'name Yes,""', 'ERK Boolean Code: Yes,""');
        Ev9(O, 'name Yes,A,', 'ERK Boolean Code: Yes,A,');
        O.Expect('num Yes,A', 'No|||0||Evaluate:The value "Yes" can''t be evaluated into type Boolean. stmt=err|0|Evaluate:The value "Yes" can''t be evaluated into type Boolean.');
        O.Expect('num Yes,', 'No|||0||Evaluate:The value "Yes" can''t be evaluated into type Boolean. stmt=err|0|Evaluate:The value "Yes" can''t be evaluated into type Boolean.');
        O.Expect('num ,A', 'No|||0||Evaluate:The value "" can''t be evaluated into type Boolean. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Boolean.');
        O.Expect('num ,', 'No|||0||Evaluate:The value "" can''t be evaluated into type Boolean. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Boolean.');
        O.Expect('num "",A', 'No|||0||Evaluate:The value "" can''t be evaluated into type Boolean. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Boolean.');
        O.Expect('num Yes,""', 'No|||0||Evaluate:The value "Yes" can''t be evaluated into type Boolean. stmt=err|0|Evaluate:The value "Yes" can''t be evaluated into type Boolean.');
        O.Expect('num Yes,A,', 'No|||0||Evaluate:The value "Yes" can''t be evaluated into type Boolean. stmt=err|0|Evaluate:The value "Yes" can''t be evaluated into type Boolean.');
        O.Expect('name Yes,A', 'No|||0||Evaluate:The value "Yes" can''t be evaluated into type Boolean. stmt=err|0|Evaluate:The value "Yes" can''t be evaluated into type Boolean.');
        O.Expect('name Yes,', 'No|||0||Evaluate:The value "Yes" can''t be evaluated into type Boolean. stmt=err|0|Evaluate:The value "Yes" can''t be evaluated into type Boolean.');
        O.Expect('name ,A', 'No|||0||Evaluate:The value "" can''t be evaluated into type Boolean. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Boolean.');
        O.Expect('name ,', 'No|||0||Evaluate:The value "" can''t be evaluated into type Boolean. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Boolean.');
        O.Expect('name "",A', 'No|||0||Evaluate:The value "" can''t be evaluated into type Boolean. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Boolean.');
        O.Expect('name Yes,""', 'No|||0||Evaluate:The value "Yes" can''t be evaluated into type Boolean. stmt=err|0|Evaluate:The value "Yes" can''t be evaluated into type Boolean.');
        O.Expect('name Yes,A,', 'No|||0||Evaluate:The value "Yes" can''t be evaluated into type Boolean. stmt=err|0|Evaluate:The value "Yes" can''t be evaluated into type Boolean.');
        O.Verify();
    end;





    [Test]
    procedure RecordId_Format9_EmptyValues_DateCode()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num D,A', '92029: ' + Format(DMY2Date(2, 1, 2024)) + ',A');
        Ev9(O, 'num D,', '92029: ' + Format(DMY2Date(2, 1, 2024)) + ',');
        Ev9(O, 'num ,A', '92029: ,A');
        Ev9(O, 'num ,', '92029: ,');
        Ev9(O, 'num "",A', '92029: "",A');
        Ev9(O, 'num D,""', '92029: ' + Format(DMY2Date(2, 1, 2024)) + ',""');
        Ev9(O, 'num D,A,', '92029: ' + Format(DMY2Date(2, 1, 2024)) + ',A,');
        Ev9(O, 'name D,A', 'ERK Date Code: ' + Format(DMY2Date(2, 1, 2024)) + ',A');
        Ev9(O, 'name D,', 'ERK Date Code: ' + Format(DMY2Date(2, 1, 2024)) + ',');
        Ev9(O, 'name ,A', 'ERK Date Code: ,A');
        Ev9(O, 'name ,', 'ERK Date Code: ,');
        Ev9(O, 'name "",A', 'ERK Date Code: "",A');
        Ev9(O, 'name D,""', 'ERK Date Code: ' + Format(DMY2Date(2, 1, 2024)) + ',""');
        Ev9(O, 'name D,A,', 'ERK Date Code: ' + Format(DMY2Date(2, 1, 2024)) + ',A,');
        O.Expect('num D,A', 'No|||0||Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. stmt=err|0|Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('num D,', 'No|||0||Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. stmt=err|0|Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('num ,A', 'Yes|ERK Date Code: "",A|ERK Date Code: "",A|92029|[][A]|: stmt=ok|92029');
        O.Expect('num ,', 'Yes|ERK Date Code: ""|ERK Date Code: ""|92029|[][]|: stmt=ok|92029');
        O.Expect('num "",A', 'Yes|ERK Date Code: "",A|ERK Date Code: "",A|92029|[][A]|: stmt=ok|92029');
        O.Expect('num D,""', 'No|||0||Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. stmt=err|0|Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('num D,A,', 'No|||0||Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. stmt=err|0|Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('name D,A', 'No|||0||Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. stmt=err|0|Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('name D,', 'No|||0||Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. stmt=err|0|Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('name ,A', 'Yes|ERK Date Code: "",A|ERK Date Code: "",A|92029|[][A]|: stmt=ok|92029');
        O.Expect('name ,', 'Yes|ERK Date Code: ""|ERK Date Code: ""|92029|[][]|: stmt=ok|92029');
        O.Expect('name "",A', 'Yes|ERK Date Code: "",A|ERK Date Code: "",A|92029|[][A]|: stmt=ok|92029');
        O.Expect('name D,""', 'No|||0||Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. stmt=err|0|Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('name D,A,', 'No|||0||Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. stmt=err|0|Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Verify();
    end;





    [Test]
    procedure RecordId_Format9_EmptyValues_TimeCode()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num T,A', '92030: ' + Format(100000T) + ',A');
        Ev9(O, 'num T,', '92030: ' + Format(100000T) + ',');
        Ev9(O, 'num ,A', '92030: ,A');
        Ev9(O, 'num ,', '92030: ,');
        Ev9(O, 'num "",A', '92030: "",A');
        Ev9(O, 'num T,""', '92030: ' + Format(100000T) + ',""');
        Ev9(O, 'num T,A,', '92030: ' + Format(100000T) + ',A,');
        Ev9(O, 'name T,A', 'ERK Time Code: ' + Format(100000T) + ',A');
        Ev9(O, 'name T,', 'ERK Time Code: ' + Format(100000T) + ',');
        Ev9(O, 'name ,A', 'ERK Time Code: ,A');
        Ev9(O, 'name ,', 'ERK Time Code: ,');
        Ev9(O, 'name "",A', 'ERK Time Code: "",A');
        Ev9(O, 'name T,""', 'ERK Time Code: ' + Format(100000T) + ',""');
        Ev9(O, 'name T,A,', 'ERK Time Code: ' + Format(100000T) + ',A,');
        O.Expect('num T,A', 'No|||0||Evaluate:The value "10:00:00 AM" can''t be evaluated into type Time. stmt=err|0|Evaluate:The value "10:00:00 AM" can''t be evaluated into type Time.');
        O.Expect('num T,', 'No|||0||Evaluate:The value "10:00:00 AM" can''t be evaluated into type Time. stmt=err|0|Evaluate:The value "10:00:00 AM" can''t be evaluated into type Time.');
        O.Expect('num ,A', 'Yes|ERK Time Code: "",A|ERK Time Code: "",A|92030|[][A]|: stmt=ok|92030');
        O.Expect('num ,', 'Yes|ERK Time Code: ""|ERK Time Code: ""|92030|[][]|: stmt=ok|92030');
        O.Expect('num "",A', 'Yes|ERK Time Code: "",A|ERK Time Code: "",A|92030|[][A]|: stmt=ok|92030');
        O.Expect('num T,""', 'No|||0||Evaluate:The value "10:00:00 AM" can''t be evaluated into type Time. stmt=err|0|Evaluate:The value "10:00:00 AM" can''t be evaluated into type Time.');
        O.Expect('num T,A,', 'No|||0||Evaluate:The value "10:00:00 AM" can''t be evaluated into type Time. stmt=err|0|Evaluate:The value "10:00:00 AM" can''t be evaluated into type Time.');
        O.Expect('name T,A', 'No|||0||Evaluate:The value "10:00:00 AM" can''t be evaluated into type Time. stmt=err|0|Evaluate:The value "10:00:00 AM" can''t be evaluated into type Time.');
        O.Expect('name T,', 'No|||0||Evaluate:The value "10:00:00 AM" can''t be evaluated into type Time. stmt=err|0|Evaluate:The value "10:00:00 AM" can''t be evaluated into type Time.');
        O.Expect('name ,A', 'Yes|ERK Time Code: "",A|ERK Time Code: "",A|92030|[][A]|: stmt=ok|92030');
        O.Expect('name ,', 'Yes|ERK Time Code: ""|ERK Time Code: ""|92030|[][]|: stmt=ok|92030');
        O.Expect('name "",A', 'Yes|ERK Time Code: "",A|ERK Time Code: "",A|92030|[][A]|: stmt=ok|92030');
        O.Expect('name T,""', 'No|||0||Evaluate:The value "10:00:00 AM" can''t be evaluated into type Time. stmt=err|0|Evaluate:The value "10:00:00 AM" can''t be evaluated into type Time.');
        O.Expect('name T,A,', 'No|||0||Evaluate:The value "10:00:00 AM" can''t be evaluated into type Time. stmt=err|0|Evaluate:The value "10:00:00 AM" can''t be evaluated into type Time.');
        O.Verify();
    end;





    [Test]
    procedure RecordId_Format9_EmptyValues_DateTimeCode_ByNumber()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num DT,A', '92031: ' + Format(CreateDateTime(DMY2Date(2, 1, 2024), 100000T)) + ',A');
        Ev9(O, 'num DT,', '92031: ' + Format(CreateDateTime(DMY2Date(2, 1, 2024), 100000T)) + ',');
        Ev9(O, 'num ,A', '92031: ,A');
        Ev9(O, 'num ,', '92031: ,');
        Ev9(O, 'num "",A', '92031: "",A');
        Ev9(O, 'num DT,""', '92031: ' + Format(CreateDateTime(DMY2Date(2, 1, 2024), 100000T)) + ',""');
        Ev9(O, 'num DT,A,', '92031: ' + Format(CreateDateTime(DMY2Date(2, 1, 2024), 100000T)) + ',A,');
        O.Expect('num DT,A', 'No|||0||Evaluate:The value "01/02/24 10:00 AM" can''t be evaluated into type DateTime. stmt=err|0|Evaluate:The value "01/02/24 10:00 AM" can''t be evaluated into type DateTime.');
        O.Expect('num DT,', 'No|||0||Evaluate:The value "01/02/24 10:00 AM" can''t be evaluated into type DateTime. stmt=err|0|Evaluate:The value "01/02/24 10:00 AM" can''t be evaluated into type DateTime.');
        O.Expect('num ,A', 'Yes|ERK DateTime Code: "",A|ERK DateTime Code: "",A|92031|[][A]|: stmt=ok|92031');
        O.Expect('num ,', 'Yes|ERK DateTime Code: ""|ERK DateTime Code: ""|92031|[][]|: stmt=ok|92031');
        O.Expect('num "",A', 'Yes|ERK DateTime Code: "",A|ERK DateTime Code: "",A|92031|[][A]|: stmt=ok|92031');
        O.Expect('num DT,""', 'No|||0||Evaluate:The value "01/02/24 10:00 AM" can''t be evaluated into type DateTime. stmt=err|0|Evaluate:The value "01/02/24 10:00 AM" can''t be evaluated into type DateTime.');
        O.Expect('num DT,A,', 'No|||0||Evaluate:The value "01/02/24 10:00 AM" can''t be evaluated into type DateTime. stmt=err|0|Evaluate:The value "01/02/24 10:00 AM" can''t be evaluated into type DateTime.');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_EmptyValues_DateTimeCode_ByName()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'name DT,A', 'ERK DateTime Code: ' + Format(CreateDateTime(DMY2Date(2, 1, 2024), 100000T)) + ',A');
        Ev9(O, 'name DT,', 'ERK DateTime Code: ' + Format(CreateDateTime(DMY2Date(2, 1, 2024), 100000T)) + ',');
        Ev9(O, 'name ,A', 'ERK DateTime Code: ,A');
        Ev9(O, 'name ,', 'ERK DateTime Code: ,');
        Ev9(O, 'name "",A', 'ERK DateTime Code: "",A');
        Ev9(O, 'name DT,""', 'ERK DateTime Code: ' + Format(CreateDateTime(DMY2Date(2, 1, 2024), 100000T)) + ',""');
        Ev9(O, 'name DT,A,', 'ERK DateTime Code: ' + Format(CreateDateTime(DMY2Date(2, 1, 2024), 100000T)) + ',A,');
        O.Expect('name DT,A', 'No|||0||Evaluate:The value "01/02/24 10:00 AM" can''t be evaluated into type DateTime. stmt=err|0|Evaluate:The value "01/02/24 10:00 AM" can''t be evaluated into type DateTime.');
        O.Expect('name DT,', 'No|||0||Evaluate:The value "01/02/24 10:00 AM" can''t be evaluated into type DateTime. stmt=err|0|Evaluate:The value "01/02/24 10:00 AM" can''t be evaluated into type DateTime.');
        O.Expect('name ,A', 'Yes|ERK DateTime Code: "",A|ERK DateTime Code: "",A|92031|[][A]|: stmt=ok|92031');
        O.Expect('name ,', 'Yes|ERK DateTime Code: ""|ERK DateTime Code: ""|92031|[][]|: stmt=ok|92031');
        O.Expect('name "",A', 'Yes|ERK DateTime Code: "",A|ERK DateTime Code: "",A|92031|[][A]|: stmt=ok|92031');
        O.Expect('name DT,""', 'No|||0||Evaluate:The value "01/02/24 10:00 AM" can''t be evaluated into type DateTime. stmt=err|0|Evaluate:The value "01/02/24 10:00 AM" can''t be evaluated into type DateTime.');
        O.Expect('name DT,A,', 'No|||0||Evaluate:The value "01/02/24 10:00 AM" can''t be evaluated into type DateTime. stmt=err|0|Evaluate:The value "01/02/24 10:00 AM" can''t be evaluated into type DateTime.');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_EmptyValues_GuidCode_ByNumber()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num G,A', '92032: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A');
        Ev9(O, 'num G,', '92032: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},');
        Ev9(O, 'num ,A', '92032: ,A');
        Ev9(O, 'num ,', '92032: ,');
        Ev9(O, 'num "",A', '92032: "",A');
        Ev9(O, 'num G,""', '92032: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},""');
        Ev9(O, 'num G,A,', '92032: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A,');
        O.Expect('num G,A', 'Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|92032|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][A]|: stmt=ok|92032');
        O.Expect('num G,', 'Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92032|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][]|: stmt=ok|92032');
        O.Expect('num ,A', 'No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. stmt=err|0|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('num ,', 'No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. stmt=err|0|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('num "",A', 'No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. stmt=err|0|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('num G,""', 'Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},""|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},""|92032|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][]|: stmt=ok|92032');
        O.Expect('num G,A,', 'Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|92032|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][A]|: stmt=ok|92032');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_EmptyValues_GuidCode_ByName()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'name G,A', 'ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A');
        Ev9(O, 'name G,', 'ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},');
        Ev9(O, 'name ,A', 'ERK Guid Code: ,A');
        Ev9(O, 'name ,', 'ERK Guid Code: ,');
        Ev9(O, 'name "",A', 'ERK Guid Code: "",A');
        Ev9(O, 'name G,""', 'ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},""');
        Ev9(O, 'name G,A,', 'ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A,');
        O.Expect('name G,A', 'Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|92032|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][A]|: stmt=ok|92032');
        O.Expect('name G,', 'Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92032|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][]|: stmt=ok|92032');
        O.Expect('name ,A', 'No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. stmt=err|0|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('name ,', 'No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. stmt=err|0|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('name "",A', 'No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. stmt=err|0|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('name G,""', 'Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},""|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},""|92032|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][]|: stmt=ok|92032');
        O.Expect('name G,A,', 'Yes|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|ERK Guid Code: {6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|92032|[{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][A]|: stmt=ok|92032');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_EmptyValues_CodeText()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num A,a', '92033: A,a');
        Ev9(O, 'num A,', '92033: A,');
        Ev9(O, 'num ,a', '92033: ,a');
        Ev9(O, 'num ,', '92033: ,');
        Ev9(O, 'num "",a', '92033: "",a');
        Ev9(O, 'num A,""', '92033: A,""');
        Ev9(O, 'num A,a,', '92033: A,a,');
        Ev9(O, 'name A,a', 'ERK Code Text: A,a');
        Ev9(O, 'name A,', 'ERK Code Text: A,');
        Ev9(O, 'name ,a', 'ERK Code Text: ,a');
        Ev9(O, 'name ,', 'ERK Code Text: ,');
        Ev9(O, 'name "",a', 'ERK Code Text: "",a');
        Ev9(O, 'name A,""', 'ERK Code Text: A,""');
        Ev9(O, 'name A,a,', 'ERK Code Text: A,a,');
        O.Expect('num A,a', 'Yes|ERK Code Text: A,a|ERK Code Text: A,a|92033|[A][a]|: stmt=ok|92033');
        O.Expect('num A,', 'Yes|ERK Code Text: A|ERK Code Text: A|92033|[A][]|: stmt=ok|92033');
        O.Expect('num ,a', 'Yes|ERK Code Text: "",a|ERK Code Text: "",a|92033|[][a]|: stmt=ok|92033');
        O.Expect('num ,', 'Yes|ERK Code Text: ""|ERK Code Text: ""|92033|[][]|: stmt=ok|92033');
        O.Expect('num "",a', 'Yes|ERK Code Text: "",a|ERK Code Text: "",a|92033|[][a]|: stmt=ok|92033');
        O.Expect('num A,""', 'Yes|ERK Code Text: A,""|ERK Code Text: A,""|92033|[A][]|: stmt=ok|92033');
        O.Expect('num A,a,', 'Yes|ERK Code Text: A,a|ERK Code Text: A,a|92033|[A][a]|: stmt=ok|92033');
        O.Expect('name A,a', 'Yes|ERK Code Text: A,a|ERK Code Text: A,a|92033|[A][a]|: stmt=ok|92033');
        O.Expect('name A,', 'Yes|ERK Code Text: A|ERK Code Text: A|92033|[A][]|: stmt=ok|92033');
        O.Expect('name ,a', 'Yes|ERK Code Text: "",a|ERK Code Text: "",a|92033|[][a]|: stmt=ok|92033');
        O.Expect('name ,', 'Yes|ERK Code Text: ""|ERK Code Text: ""|92033|[][]|: stmt=ok|92033');
        O.Expect('name "",a', 'Yes|ERK Code Text: "",a|ERK Code Text: "",a|92033|[][a]|: stmt=ok|92033');
        O.Expect('name A,""', 'Yes|ERK Code Text: A,""|ERK Code Text: A,""|92033|[A][]|: stmt=ok|92033');
        O.Expect('name A,a,', 'Yes|ERK Code Text: A,a|ERK Code Text: A,a|92033|[A][a]|: stmt=ok|92033');
        O.Verify();
    end;





    [Test]
    procedure RecordId_Format9_EmptyValues_CodeInteger()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num A,5', '92034: A,5');
        Ev9(O, 'num A,', '92034: A,');
        Ev9(O, 'num ,5', '92034: ,5');
        Ev9(O, 'num ,', '92034: ,');
        Ev9(O, 'num "",5', '92034: "",5');
        Ev9(O, 'num A,""', '92034: A,""');
        Ev9(O, 'num A,5,', '92034: A,5,');
        Ev9(O, 'name A,5', 'ERK Code Integer: A,5');
        Ev9(O, 'name A,', 'ERK Code Integer: A,');
        Ev9(O, 'name ,5', 'ERK Code Integer: ,5');
        Ev9(O, 'name ,', 'ERK Code Integer: ,');
        Ev9(O, 'name "",5', 'ERK Code Integer: "",5');
        Ev9(O, 'name A,""', 'ERK Code Integer: A,""');
        Ev9(O, 'name A,5,', 'ERK Code Integer: A,5,');
        O.Expect('num A,5', 'Yes|ERK Code Integer: A,5|ERK Code Integer: A,5|92034|[A][5]|: stmt=ok|92034');
        O.Expect('num A,', 'Yes|ERK Code Integer: A|ERK Code Integer: A|92034|[A][0]|: stmt=ok|92034');
        O.Expect('num ,5', 'Yes|ERK Code Integer: "",5|ERK Code Integer: "",5|92034|[][5]|: stmt=ok|92034');
        O.Expect('num ,', 'Yes|ERK Code Integer: ""|ERK Code Integer: ""|92034|[][0]|: stmt=ok|92034');
        O.Expect('num "",5', 'Yes|ERK Code Integer: "",5|ERK Code Integer: "",5|92034|[][5]|: stmt=ok|92034');
        O.Expect('num A,""', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num A,5,', 'Yes|ERK Code Integer: A,5|ERK Code Integer: A,5|92034|[A][5]|: stmt=ok|92034');
        O.Expect('name A,5', 'Yes|ERK Code Integer: A,5|ERK Code Integer: A,5|92034|[A][5]|: stmt=ok|92034');
        O.Expect('name A,', 'Yes|ERK Code Integer: A|ERK Code Integer: A|92034|[A][0]|: stmt=ok|92034');
        O.Expect('name ,5', 'Yes|ERK Code Integer: "",5|ERK Code Integer: "",5|92034|[][5]|: stmt=ok|92034');
        O.Expect('name ,', 'Yes|ERK Code Integer: ""|ERK Code Integer: ""|92034|[][0]|: stmt=ok|92034');
        O.Expect('name "",5', 'Yes|ERK Code Integer: "",5|ERK Code Integer: "",5|92034|[][5]|: stmt=ok|92034');
        O.Expect('name A,""', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name A,5,', 'Yes|ERK Code Integer: A,5|ERK Code Integer: A,5|92034|[A][5]|: stmt=ok|92034');
        O.Verify();
    end;





    [Test]
    procedure RecordId_Format9_EmptyValues_CodeBigInteger()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num A,7', '92035: A,7');
        Ev9(O, 'num A,', '92035: A,');
        Ev9(O, 'num ,7', '92035: ,7');
        Ev9(O, 'num ,', '92035: ,');
        Ev9(O, 'num "",7', '92035: "",7');
        Ev9(O, 'num A,""', '92035: A,""');
        Ev9(O, 'num A,7,', '92035: A,7,');
        Ev9(O, 'name A,7', 'ERK Code BigInteger: A,7');
        Ev9(O, 'name A,', 'ERK Code BigInteger: A,');
        Ev9(O, 'name ,7', 'ERK Code BigInteger: ,7');
        Ev9(O, 'name ,', 'ERK Code BigInteger: ,');
        Ev9(O, 'name "",7', 'ERK Code BigInteger: "",7');
        Ev9(O, 'name A,""', 'ERK Code BigInteger: A,""');
        Ev9(O, 'name A,7,', 'ERK Code BigInteger: A,7,');
        O.Expect('num A,7', 'Yes|ERK Code BigInteger: A,7|ERK Code BigInteger: A,7|92035|[A][7]|: stmt=ok|92035');
        O.Expect('num A,', 'Yes|ERK Code BigInteger: A|ERK Code BigInteger: A|92035|[A][0]|: stmt=ok|92035');
        O.Expect('num ,7', 'Yes|ERK Code BigInteger: "",7|ERK Code BigInteger: "",7|92035|[][7]|: stmt=ok|92035');
        O.Expect('num ,', 'Yes|ERK Code BigInteger: ""|ERK Code BigInteger: ""|92035|[][0]|: stmt=ok|92035');
        O.Expect('num "",7', 'Yes|ERK Code BigInteger: "",7|ERK Code BigInteger: "",7|92035|[][7]|: stmt=ok|92035');
        O.Expect('num A,""', 'No|||0||Evaluate:The value "" can''t be evaluated into type BigInteger. stmt=err|0|Evaluate:The value "" can''t be evaluated into type BigInteger.');
        O.Expect('num A,7,', 'Yes|ERK Code BigInteger: A,7|ERK Code BigInteger: A,7|92035|[A][7]|: stmt=ok|92035');
        O.Expect('name A,7', 'Yes|ERK Code BigInteger: A,7|ERK Code BigInteger: A,7|92035|[A][7]|: stmt=ok|92035');
        O.Expect('name A,', 'Yes|ERK Code BigInteger: A|ERK Code BigInteger: A|92035|[A][0]|: stmt=ok|92035');
        O.Expect('name ,7', 'Yes|ERK Code BigInteger: "",7|ERK Code BigInteger: "",7|92035|[][7]|: stmt=ok|92035');
        O.Expect('name ,', 'Yes|ERK Code BigInteger: ""|ERK Code BigInteger: ""|92035|[][0]|: stmt=ok|92035');
        O.Expect('name "",7', 'Yes|ERK Code BigInteger: "",7|ERK Code BigInteger: "",7|92035|[][7]|: stmt=ok|92035');
        O.Expect('name A,""', 'No|||0||Evaluate:The value "" can''t be evaluated into type BigInteger. stmt=err|0|Evaluate:The value "" can''t be evaluated into type BigInteger.');
        O.Expect('name A,7,', 'Yes|ERK Code BigInteger: A,7|ERK Code BigInteger: A,7|92035|[A][7]|: stmt=ok|92035');
        O.Verify();
    end;





    [Test]
    procedure RecordId_Format9_EmptyValues_CodeDecimal()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num A,2', '92036: A,2');
        Ev9(O, 'num A,', '92036: A,');
        Ev9(O, 'num ,2', '92036: ,2');
        Ev9(O, 'num ,', '92036: ,');
        Ev9(O, 'num "",2', '92036: "",2');
        Ev9(O, 'num A,""', '92036: A,""');
        Ev9(O, 'num A,2,', '92036: A,2,');
        Ev9(O, 'name A,2', 'ERK Code Decimal: A,2');
        Ev9(O, 'name A,', 'ERK Code Decimal: A,');
        Ev9(O, 'name ,2', 'ERK Code Decimal: ,2');
        Ev9(O, 'name ,', 'ERK Code Decimal: ,');
        Ev9(O, 'name "",2', 'ERK Code Decimal: "",2');
        Ev9(O, 'name A,""', 'ERK Code Decimal: A,""');
        Ev9(O, 'name A,2,', 'ERK Code Decimal: A,2,');
        O.Expect('num A,2', 'Yes|ERK Code Decimal: A,2|ERK Code Decimal: A,2|92036|[A][2]|: stmt=ok|92036');
        O.Expect('num A,', 'Yes|ERK Code Decimal: A|ERK Code Decimal: A|92036|[A][0]|: stmt=ok|92036');
        O.Expect('num ,2', 'Yes|ERK Code Decimal: "",2|ERK Code Decimal: "",2|92036|[][2]|: stmt=ok|92036');
        O.Expect('num ,', 'Yes|ERK Code Decimal: ""|ERK Code Decimal: ""|92036|[][0]|: stmt=ok|92036');
        O.Expect('num "",2', 'Yes|ERK Code Decimal: "",2|ERK Code Decimal: "",2|92036|[][2]|: stmt=ok|92036');
        O.Expect('num A,""', 'No|||0||Evaluate:The value "" can''t be evaluated into type Decimal. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Decimal.');
        O.Expect('num A,2,', 'Yes|ERK Code Decimal: A,2|ERK Code Decimal: A,2|92036|[A][2]|: stmt=ok|92036');
        O.Expect('name A,2', 'Yes|ERK Code Decimal: A,2|ERK Code Decimal: A,2|92036|[A][2]|: stmt=ok|92036');
        O.Expect('name A,', 'Yes|ERK Code Decimal: A|ERK Code Decimal: A|92036|[A][0]|: stmt=ok|92036');
        O.Expect('name ,2', 'Yes|ERK Code Decimal: "",2|ERK Code Decimal: "",2|92036|[][2]|: stmt=ok|92036');
        O.Expect('name ,', 'Yes|ERK Code Decimal: ""|ERK Code Decimal: ""|92036|[][0]|: stmt=ok|92036');
        O.Expect('name "",2', 'Yes|ERK Code Decimal: "",2|ERK Code Decimal: "",2|92036|[][2]|: stmt=ok|92036');
        O.Expect('name A,""', 'No|||0||Evaluate:The value "" can''t be evaluated into type Decimal. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Decimal.');
        O.Expect('name A,2,', 'Yes|ERK Code Decimal: A,2|ERK Code Decimal: A,2|92036|[A][2]|: stmt=ok|92036');
        O.Verify();
    end;





    [Test]
    procedure RecordId_Format9_EmptyValues_CodeOption()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num A,Beta', '92037: A,Beta');
        Ev9(O, 'num A,', '92037: A,');
        Ev9(O, 'num ,Beta', '92037: ,Beta');
        Ev9(O, 'num ,', '92037: ,');
        Ev9(O, 'num "",Beta', '92037: "",Beta');
        Ev9(O, 'num A,""', '92037: A,""');
        Ev9(O, 'num A,Beta,', '92037: A,Beta,');
        Ev9(O, 'name A,Beta', 'ERK Code Option: A,Beta');
        Ev9(O, 'name A,', 'ERK Code Option: A,');
        Ev9(O, 'name ,Beta', 'ERK Code Option: ,Beta');
        Ev9(O, 'name ,', 'ERK Code Option: ,');
        Ev9(O, 'name "",Beta', 'ERK Code Option: "",Beta');
        Ev9(O, 'name A,""', 'ERK Code Option: A,""');
        Ev9(O, 'name A,Beta,', 'ERK Code Option: A,Beta,');
        O.Expect('num A,Beta', 'Yes|ERK Code Option: A,Beta|ERK Code Option: A,1|92037|[A][1]|: stmt=ok|92037');
        O.Expect('num A,', 'Yes|ERK Code Option: A|ERK Code Option: A|92037|[A][0]|: stmt=ok|92037');
        O.Expect('num ,Beta', 'Yes|ERK Code Option: "",Beta|ERK Code Option: "",1|92037|[][1]|: stmt=ok|92037');
        O.Expect('num ,', 'Yes|ERK Code Option: ""|ERK Code Option: ""|92037|[][0]|: stmt=ok|92037');
        O.Expect('num "",Beta', 'Yes|ERK Code Option: "",Beta|ERK Code Option: "",1|92037|[][1]|: stmt=ok|92037');
        O.Expect('num A,""', 'No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta stmt=err|0|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num A,Beta,', 'Yes|ERK Code Option: A,Beta|ERK Code Option: A,1|92037|[A][1]|: stmt=ok|92037');
        O.Expect('name A,Beta', 'Yes|ERK Code Option: A,Beta|ERK Code Option: A,1|92037|[A][1]|: stmt=ok|92037');
        O.Expect('name A,', 'Yes|ERK Code Option: A|ERK Code Option: A|92037|[A][0]|: stmt=ok|92037');
        O.Expect('name ,Beta', 'Yes|ERK Code Option: "",Beta|ERK Code Option: "",1|92037|[][1]|: stmt=ok|92037');
        O.Expect('name ,', 'Yes|ERK Code Option: ""|ERK Code Option: ""|92037|[][0]|: stmt=ok|92037');
        O.Expect('name "",Beta', 'Yes|ERK Code Option: "",Beta|ERK Code Option: "",1|92037|[][1]|: stmt=ok|92037');
        O.Expect('name A,""', 'No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta stmt=err|0|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name A,Beta,', 'Yes|ERK Code Option: A,Beta|ERK Code Option: A,1|92037|[A][1]|: stmt=ok|92037');
        O.Verify();
    end;





    [Test]
    procedure RecordId_Format9_EmptyValues_CodeEnum()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num A,Beta', '92038: A,Beta');
        Ev9(O, 'num A,', '92038: A,');
        Ev9(O, 'num ,Beta', '92038: ,Beta');
        Ev9(O, 'num ,', '92038: ,');
        Ev9(O, 'num "",Beta', '92038: "",Beta');
        Ev9(O, 'num A,""', '92038: A,""');
        Ev9(O, 'num A,Beta,', '92038: A,Beta,');
        Ev9(O, 'name A,Beta', 'ERK Code Enum: A,Beta');
        Ev9(O, 'name A,', 'ERK Code Enum: A,');
        Ev9(O, 'name ,Beta', 'ERK Code Enum: ,Beta');
        Ev9(O, 'name ,', 'ERK Code Enum: ,');
        Ev9(O, 'name "",Beta', 'ERK Code Enum: "",Beta');
        Ev9(O, 'name A,""', 'ERK Code Enum: A,""');
        Ev9(O, 'name A,Beta,', 'ERK Code Enum: A,Beta,');
        O.Expect('num A,Beta', 'Yes|ERK Code Enum: A,Beta|ERK Code Enum: A,1|92038|[A][1]|: stmt=ok|92038');
        O.Expect('num A,', 'Yes|ERK Code Enum: A|ERK Code Enum: A|92038|[A][0]|: stmt=ok|92038');
        O.Expect('num ,Beta', 'Yes|ERK Code Enum: "",Beta|ERK Code Enum: "",1|92038|[][1]|: stmt=ok|92038');
        O.Expect('num ,', 'Yes|ERK Code Enum: ""|ERK Code Enum: ""|92038|[][0]|: stmt=ok|92038');
        O.Expect('num "",Beta', 'Yes|ERK Code Enum: "",Beta|ERK Code Enum: "",1|92038|[][1]|: stmt=ok|92038');
        O.Expect('num A,""', 'No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta stmt=err|0|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num A,Beta,', 'Yes|ERK Code Enum: A,Beta|ERK Code Enum: A,1|92038|[A][1]|: stmt=ok|92038');
        O.Expect('name A,Beta', 'Yes|ERK Code Enum: A,Beta|ERK Code Enum: A,1|92038|[A][1]|: stmt=ok|92038');
        O.Expect('name A,', 'Yes|ERK Code Enum: A|ERK Code Enum: A|92038|[A][0]|: stmt=ok|92038');
        O.Expect('name ,Beta', 'Yes|ERK Code Enum: "",Beta|ERK Code Enum: "",1|92038|[][1]|: stmt=ok|92038');
        O.Expect('name ,', 'Yes|ERK Code Enum: ""|ERK Code Enum: ""|92038|[][0]|: stmt=ok|92038');
        O.Expect('name "",Beta', 'Yes|ERK Code Enum: "",Beta|ERK Code Enum: "",1|92038|[][1]|: stmt=ok|92038');
        O.Expect('name A,""', 'No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta stmt=err|0|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name A,Beta,', 'Yes|ERK Code Enum: A,Beta|ERK Code Enum: A,1|92038|[A][1]|: stmt=ok|92038');
        O.Verify();
    end;





    [Test]
    procedure RecordId_Format9_EmptyValues_CodeBoolean()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num A,Yes', '92039: A,Yes');
        Ev9(O, 'num A,', '92039: A,');
        Ev9(O, 'num ,Yes', '92039: ,Yes');
        Ev9(O, 'num ,', '92039: ,');
        Ev9(O, 'num "",Yes', '92039: "",Yes');
        Ev9(O, 'num A,""', '92039: A,""');
        Ev9(O, 'num A,Yes,', '92039: A,Yes,');
        Ev9(O, 'name A,Yes', 'ERK Code Boolean: A,Yes');
        Ev9(O, 'name A,', 'ERK Code Boolean: A,');
        Ev9(O, 'name ,Yes', 'ERK Code Boolean: ,Yes');
        Ev9(O, 'name ,', 'ERK Code Boolean: ,');
        Ev9(O, 'name "",Yes', 'ERK Code Boolean: "",Yes');
        Ev9(O, 'name A,""', 'ERK Code Boolean: A,""');
        Ev9(O, 'name A,Yes,', 'ERK Code Boolean: A,Yes,');
        O.Expect('num A,Yes', 'No|||0||Evaluate:The value "Yes" can''t be evaluated into type Boolean. stmt=err|0|Evaluate:The value "Yes" can''t be evaluated into type Boolean.');
        O.Expect('num A,', 'Yes|ERK Code Boolean: A|ERK Code Boolean: A|92039|[A][false]|: stmt=ok|92039');
        O.Expect('num ,Yes', 'No|||0||Evaluate:The value "Yes" can''t be evaluated into type Boolean. stmt=err|0|Evaluate:The value "Yes" can''t be evaluated into type Boolean.');
        O.Expect('num ,', 'Yes|ERK Code Boolean: ""|ERK Code Boolean: ""|92039|[][false]|: stmt=ok|92039');
        O.Expect('num "",Yes', 'No|||0||Evaluate:The value "Yes" can''t be evaluated into type Boolean. stmt=err|0|Evaluate:The value "Yes" can''t be evaluated into type Boolean.');
        O.Expect('num A,""', 'No|||0||Evaluate:The value "" can''t be evaluated into type Boolean. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Boolean.');
        O.Expect('num A,Yes,', 'No|||0||Evaluate:The value "Yes" can''t be evaluated into type Boolean. stmt=err|0|Evaluate:The value "Yes" can''t be evaluated into type Boolean.');
        O.Expect('name A,Yes', 'No|||0||Evaluate:The value "Yes" can''t be evaluated into type Boolean. stmt=err|0|Evaluate:The value "Yes" can''t be evaluated into type Boolean.');
        O.Expect('name A,', 'Yes|ERK Code Boolean: A|ERK Code Boolean: A|92039|[A][false]|: stmt=ok|92039');
        O.Expect('name ,Yes', 'No|||0||Evaluate:The value "Yes" can''t be evaluated into type Boolean. stmt=err|0|Evaluate:The value "Yes" can''t be evaluated into type Boolean.');
        O.Expect('name ,', 'Yes|ERK Code Boolean: ""|ERK Code Boolean: ""|92039|[][false]|: stmt=ok|92039');
        O.Expect('name "",Yes', 'No|||0||Evaluate:The value "Yes" can''t be evaluated into type Boolean. stmt=err|0|Evaluate:The value "Yes" can''t be evaluated into type Boolean.');
        O.Expect('name A,""', 'No|||0||Evaluate:The value "" can''t be evaluated into type Boolean. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Boolean.');
        O.Expect('name A,Yes,', 'No|||0||Evaluate:The value "Yes" can''t be evaluated into type Boolean. stmt=err|0|Evaluate:The value "Yes" can''t be evaluated into type Boolean.');
        O.Verify();
    end;





    [Test]
    procedure RecordId_Format9_EmptyValues_CodeDate()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num A,D', '92040: A,' + Format(DMY2Date(2, 1, 2024)));
        Ev9(O, 'num A,', '92040: A,');
        Ev9(O, 'num ,D', '92040: ,' + Format(DMY2Date(2, 1, 2024)));
        Ev9(O, 'num ,', '92040: ,');
        Ev9(O, 'num "",D', '92040: "",' + Format(DMY2Date(2, 1, 2024)));
        Ev9(O, 'num A,""', '92040: A,""');
        Ev9(O, 'num A,D,', '92040: A,' + Format(DMY2Date(2, 1, 2024)) + ',');
        Ev9(O, 'name A,D', 'ERK Code Date: A,' + Format(DMY2Date(2, 1, 2024)));
        Ev9(O, 'name A,', 'ERK Code Date: A,');
        Ev9(O, 'name ,D', 'ERK Code Date: ,' + Format(DMY2Date(2, 1, 2024)));
        Ev9(O, 'name ,', 'ERK Code Date: ,');
        Ev9(O, 'name "",D', 'ERK Code Date: "",' + Format(DMY2Date(2, 1, 2024)));
        Ev9(O, 'name A,""', 'ERK Code Date: A,""');
        Ev9(O, 'name A,D,', 'ERK Code Date: A,' + Format(DMY2Date(2, 1, 2024)) + ',');
        O.Expect('num A,D', 'No|||0||Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. stmt=err|0|Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('num A,', 'Yes|ERK Code Date: A|ERK Code Date: A|92040|[A][]|: stmt=ok|92040');
        O.Expect('num ,D', 'No|||0||Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. stmt=err|0|Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('num ,', 'Yes|ERK Code Date: ""|ERK Code Date: ""|92040|[][]|: stmt=ok|92040');
        O.Expect('num "",D', 'No|||0||Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. stmt=err|0|Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('num A,""', 'Yes|ERK Code Date: A,""|ERK Code Date: A,""|92040|[A][]|: stmt=ok|92040');
        O.Expect('num A,D,', 'No|||0||Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. stmt=err|0|Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('name A,D', 'No|||0||Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. stmt=err|0|Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('name A,', 'Yes|ERK Code Date: A|ERK Code Date: A|92040|[A][]|: stmt=ok|92040');
        O.Expect('name ,D', 'No|||0||Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. stmt=err|0|Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('name ,', 'Yes|ERK Code Date: ""|ERK Code Date: ""|92040|[][]|: stmt=ok|92040');
        O.Expect('name "",D', 'No|||0||Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. stmt=err|0|Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('name A,""', 'Yes|ERK Code Date: A,""|ERK Code Date: A,""|92040|[A][]|: stmt=ok|92040');
        O.Expect('name A,D,', 'No|||0||Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. stmt=err|0|Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Verify();
    end;





    [Test]
    procedure RecordId_Format9_EmptyValues_CodeTime()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num A,T', '92041: A,' + Format(100000T));
        Ev9(O, 'num A,', '92041: A,');
        Ev9(O, 'num ,T', '92041: ,' + Format(100000T));
        Ev9(O, 'num ,', '92041: ,');
        Ev9(O, 'num "",T', '92041: "",' + Format(100000T));
        Ev9(O, 'num A,""', '92041: A,""');
        Ev9(O, 'num A,T,', '92041: A,' + Format(100000T) + ',');
        Ev9(O, 'name A,T', 'ERK Code Time: A,' + Format(100000T));
        Ev9(O, 'name A,', 'ERK Code Time: A,');
        Ev9(O, 'name ,T', 'ERK Code Time: ,' + Format(100000T));
        Ev9(O, 'name ,', 'ERK Code Time: ,');
        Ev9(O, 'name "",T', 'ERK Code Time: "",' + Format(100000T));
        Ev9(O, 'name A,""', 'ERK Code Time: A,""');
        Ev9(O, 'name A,T,', 'ERK Code Time: A,' + Format(100000T) + ',');
        O.Expect('num A,T', 'No|||0||Evaluate:The value "10:00:00 AM" can''t be evaluated into type Time. stmt=err|0|Evaluate:The value "10:00:00 AM" can''t be evaluated into type Time.');
        O.Expect('num A,', 'Yes|ERK Code Time: A|ERK Code Time: A|92041|[A][]|: stmt=ok|92041');
        O.Expect('num ,T', 'No|||0||Evaluate:The value "10:00:00 AM" can''t be evaluated into type Time. stmt=err|0|Evaluate:The value "10:00:00 AM" can''t be evaluated into type Time.');
        O.Expect('num ,', 'Yes|ERK Code Time: ""|ERK Code Time: ""|92041|[][]|: stmt=ok|92041');
        O.Expect('num "",T', 'No|||0||Evaluate:The value "10:00:00 AM" can''t be evaluated into type Time. stmt=err|0|Evaluate:The value "10:00:00 AM" can''t be evaluated into type Time.');
        O.Expect('num A,""', 'Yes|ERK Code Time: A,""|ERK Code Time: A,""|92041|[A][]|: stmt=ok|92041');
        O.Expect('num A,T,', 'No|||0||Evaluate:The value "10:00:00 AM" can''t be evaluated into type Time. stmt=err|0|Evaluate:The value "10:00:00 AM" can''t be evaluated into type Time.');
        O.Expect('name A,T', 'No|||0||Evaluate:The value "10:00:00 AM" can''t be evaluated into type Time. stmt=err|0|Evaluate:The value "10:00:00 AM" can''t be evaluated into type Time.');
        O.Expect('name A,', 'Yes|ERK Code Time: A|ERK Code Time: A|92041|[A][]|: stmt=ok|92041');
        O.Expect('name ,T', 'No|||0||Evaluate:The value "10:00:00 AM" can''t be evaluated into type Time. stmt=err|0|Evaluate:The value "10:00:00 AM" can''t be evaluated into type Time.');
        O.Expect('name ,', 'Yes|ERK Code Time: ""|ERK Code Time: ""|92041|[][]|: stmt=ok|92041');
        O.Expect('name "",T', 'No|||0||Evaluate:The value "10:00:00 AM" can''t be evaluated into type Time. stmt=err|0|Evaluate:The value "10:00:00 AM" can''t be evaluated into type Time.');
        O.Expect('name A,""', 'Yes|ERK Code Time: A,""|ERK Code Time: A,""|92041|[A][]|: stmt=ok|92041');
        O.Expect('name A,T,', 'No|||0||Evaluate:The value "10:00:00 AM" can''t be evaluated into type Time. stmt=err|0|Evaluate:The value "10:00:00 AM" can''t be evaluated into type Time.');
        O.Verify();
    end;





    [Test]
    procedure RecordId_Format9_EmptyValues_CodeDateTime_ByNumber()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num A,DT', '92042: A,' + Format(CreateDateTime(DMY2Date(2, 1, 2024), 100000T)));
        Ev9(O, 'num A,', '92042: A,');
        Ev9(O, 'num ,DT', '92042: ,' + Format(CreateDateTime(DMY2Date(2, 1, 2024), 100000T)));
        Ev9(O, 'num ,', '92042: ,');
        Ev9(O, 'num "",DT', '92042: "",' + Format(CreateDateTime(DMY2Date(2, 1, 2024), 100000T)));
        Ev9(O, 'num A,""', '92042: A,""');
        Ev9(O, 'num A,DT,', '92042: A,' + Format(CreateDateTime(DMY2Date(2, 1, 2024), 100000T)) + ',');
        O.Expect('num A,DT', 'No|||0||Evaluate:The value "01/02/24 10:00 AM" can''t be evaluated into type DateTime. stmt=err|0|Evaluate:The value "01/02/24 10:00 AM" can''t be evaluated into type DateTime.');
        O.Expect('num A,', 'Yes|ERK Code DateTime: A|ERK Code DateTime: A|92042|[A][]|: stmt=ok|92042');
        O.Expect('num ,DT', 'No|||0||Evaluate:The value "01/02/24 10:00 AM" can''t be evaluated into type DateTime. stmt=err|0|Evaluate:The value "01/02/24 10:00 AM" can''t be evaluated into type DateTime.');
        O.Expect('num ,', 'Yes|ERK Code DateTime: ""|ERK Code DateTime: ""|92042|[][]|: stmt=ok|92042');
        O.Expect('num "",DT', 'No|||0||Evaluate:The value "01/02/24 10:00 AM" can''t be evaluated into type DateTime. stmt=err|0|Evaluate:The value "01/02/24 10:00 AM" can''t be evaluated into type DateTime.');
        O.Expect('num A,""', 'Yes|ERK Code DateTime: A,""|ERK Code DateTime: A,""|92042|[A][]|: stmt=ok|92042');
        O.Expect('num A,DT,', 'No|||0||Evaluate:The value "01/02/24 10:00 AM" can''t be evaluated into type DateTime. stmt=err|0|Evaluate:The value "01/02/24 10:00 AM" can''t be evaluated into type DateTime.');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_EmptyValues_CodeDateTime_ByName()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'name A,DT', 'ERK Code DateTime: A,' + Format(CreateDateTime(DMY2Date(2, 1, 2024), 100000T)));
        Ev9(O, 'name A,', 'ERK Code DateTime: A,');
        Ev9(O, 'name ,DT', 'ERK Code DateTime: ,' + Format(CreateDateTime(DMY2Date(2, 1, 2024), 100000T)));
        Ev9(O, 'name ,', 'ERK Code DateTime: ,');
        Ev9(O, 'name "",DT', 'ERK Code DateTime: "",' + Format(CreateDateTime(DMY2Date(2, 1, 2024), 100000T)));
        Ev9(O, 'name A,""', 'ERK Code DateTime: A,""');
        Ev9(O, 'name A,DT,', 'ERK Code DateTime: A,' + Format(CreateDateTime(DMY2Date(2, 1, 2024), 100000T)) + ',');
        O.Expect('name A,DT', 'No|||0||Evaluate:The value "01/02/24 10:00 AM" can''t be evaluated into type DateTime. stmt=err|0|Evaluate:The value "01/02/24 10:00 AM" can''t be evaluated into type DateTime.');
        O.Expect('name A,', 'Yes|ERK Code DateTime: A|ERK Code DateTime: A|92042|[A][]|: stmt=ok|92042');
        O.Expect('name ,DT', 'No|||0||Evaluate:The value "01/02/24 10:00 AM" can''t be evaluated into type DateTime. stmt=err|0|Evaluate:The value "01/02/24 10:00 AM" can''t be evaluated into type DateTime.');
        O.Expect('name ,', 'Yes|ERK Code DateTime: ""|ERK Code DateTime: ""|92042|[][]|: stmt=ok|92042');
        O.Expect('name "",DT', 'No|||0||Evaluate:The value "01/02/24 10:00 AM" can''t be evaluated into type DateTime. stmt=err|0|Evaluate:The value "01/02/24 10:00 AM" can''t be evaluated into type DateTime.');
        O.Expect('name A,""', 'Yes|ERK Code DateTime: A,""|ERK Code DateTime: A,""|92042|[A][]|: stmt=ok|92042');
        O.Expect('name A,DT,', 'No|||0||Evaluate:The value "01/02/24 10:00 AM" can''t be evaluated into type DateTime. stmt=err|0|Evaluate:The value "01/02/24 10:00 AM" can''t be evaluated into type DateTime.');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_EmptyValues_CodeGuid_ByNumber()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num A,G', '92043: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}');
        Ev9(O, 'num A,', '92043: A,');
        Ev9(O, 'num ,G', '92043: ,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}');
        Ev9(O, 'num ,', '92043: ,');
        Ev9(O, 'num "",G', '92043: "",{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}');
        Ev9(O, 'num A,""', '92043: A,""');
        Ev9(O, 'num A,G,', '92043: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},');
        O.Expect('num A,G', 'Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92043|[A][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: stmt=ok|92043');
        O.Expect('num A,', 'Yes|ERK Code Guid: A|ERK Code Guid: A|92043|[A][{00000000-0000-0000-0000-000000000000}]|: stmt=ok|92043');
        O.Expect('num ,G', 'Yes|ERK Code Guid: "",{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: "",{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92043|[][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: stmt=ok|92043');
        O.Expect('num ,', 'Yes|ERK Code Guid: ""|ERK Code Guid: ""|92043|[][{00000000-0000-0000-0000-000000000000}]|: stmt=ok|92043');
        O.Expect('num "",G', 'Yes|ERK Code Guid: "",{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: "",{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92043|[][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: stmt=ok|92043');
        O.Expect('num A,""', 'No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. stmt=err|0|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('num A,G,', 'Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92043|[A][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: stmt=ok|92043');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_EmptyValues_CodeGuid_ByName()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'name A,G', 'ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}');
        Ev9(O, 'name A,', 'ERK Code Guid: A,');
        Ev9(O, 'name ,G', 'ERK Code Guid: ,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}');
        Ev9(O, 'name ,', 'ERK Code Guid: ,');
        Ev9(O, 'name "",G', 'ERK Code Guid: "",{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}');
        Ev9(O, 'name A,""', 'ERK Code Guid: A,""');
        Ev9(O, 'name A,G,', 'ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},');
        O.Expect('name A,G', 'Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92043|[A][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: stmt=ok|92043');
        O.Expect('name A,', 'Yes|ERK Code Guid: A|ERK Code Guid: A|92043|[A][{00000000-0000-0000-0000-000000000000}]|: stmt=ok|92043');
        O.Expect('name ,G', 'Yes|ERK Code Guid: "",{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: "",{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92043|[][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: stmt=ok|92043');
        O.Expect('name ,', 'Yes|ERK Code Guid: ""|ERK Code Guid: ""|92043|[][{00000000-0000-0000-0000-000000000000}]|: stmt=ok|92043');
        O.Expect('name "",G', 'Yes|ERK Code Guid: "",{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: "",{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92043|[][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: stmt=ok|92043');
        O.Expect('name A,""', 'No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. stmt=err|0|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('name A,G,', 'Yes|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK Code Guid: A,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92043|[A][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}]|: stmt=ok|92043');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_EmptyValues_CodeCode()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num A,A', '92044: A,A');
        Ev9(O, 'num A,', '92044: A,');
        Ev9(O, 'num ,A', '92044: ,A');
        Ev9(O, 'num ,', '92044: ,');
        Ev9(O, 'num "",A', '92044: "",A');
        Ev9(O, 'num A,""', '92044: A,""');
        Ev9(O, 'num A,A,', '92044: A,A,');
        Ev9(O, 'name A,A', 'ERK Code Code: A,A');
        Ev9(O, 'name A,', 'ERK Code Code: A,');
        Ev9(O, 'name ,A', 'ERK Code Code: ,A');
        Ev9(O, 'name ,', 'ERK Code Code: ,');
        Ev9(O, 'name "",A', 'ERK Code Code: "",A');
        Ev9(O, 'name A,""', 'ERK Code Code: A,""');
        Ev9(O, 'name A,A,', 'ERK Code Code: A,A,');
        O.Expect('num A,A', 'Yes|ERK Code Code: A,A|ERK Code Code: A,A|92044|[A][A]|: stmt=ok|92044');
        O.Expect('num A,', 'Yes|ERK Code Code: A|ERK Code Code: A|92044|[A][]|: stmt=ok|92044');
        O.Expect('num ,A', 'Yes|ERK Code Code: "",A|ERK Code Code: "",A|92044|[][A]|: stmt=ok|92044');
        O.Expect('num ,', 'Yes|ERK Code Code: ""|ERK Code Code: ""|92044|[][]|: stmt=ok|92044');
        O.Expect('num "",A', 'Yes|ERK Code Code: "",A|ERK Code Code: "",A|92044|[][A]|: stmt=ok|92044');
        O.Expect('num A,""', 'Yes|ERK Code Code: A,""|ERK Code Code: A,""|92044|[A][]|: stmt=ok|92044');
        O.Expect('num A,A,', 'Yes|ERK Code Code: A,A|ERK Code Code: A,A|92044|[A][A]|: stmt=ok|92044');
        O.Expect('name A,A', 'Yes|ERK Code Code: A,A|ERK Code Code: A,A|92044|[A][A]|: stmt=ok|92044');
        O.Expect('name A,', 'Yes|ERK Code Code: A|ERK Code Code: A|92044|[A][]|: stmt=ok|92044');
        O.Expect('name ,A', 'Yes|ERK Code Code: "",A|ERK Code Code: "",A|92044|[][A]|: stmt=ok|92044');
        O.Expect('name ,', 'Yes|ERK Code Code: ""|ERK Code Code: ""|92044|[][]|: stmt=ok|92044');
        O.Expect('name "",A', 'Yes|ERK Code Code: "",A|ERK Code Code: "",A|92044|[][A]|: stmt=ok|92044');
        O.Expect('name A,""', 'Yes|ERK Code Code: A,""|ERK Code Code: A,""|92044|[A][]|: stmt=ok|92044');
        O.Expect('name A,A,', 'Yes|ERK Code Code: A,A|ERK Code Code: A,A|92044|[A][A]|: stmt=ok|92044');
        O.Verify();
    end;





    [Test]
    procedure RecordId_Format9_EmptyValues_CCI()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num A,A,5', '92045: A,A,5');
        Ev9(O, 'num A,A,', '92045: A,A,');
        Ev9(O, 'num A,,5', '92045: A,,5');
        Ev9(O, 'num A,,', '92045: A,,');
        Ev9(O, 'num ,A,5', '92045: ,A,5');
        Ev9(O, 'num ,A,', '92045: ,A,');
        Ev9(O, 'num ,,5', '92045: ,,5');
        Ev9(O, 'num ,,', '92045: ,,');
        Ev9(O, 'num "",A,5', '92045: "",A,5');
        Ev9(O, 'num A,"",5', '92045: A,"",5');
        Ev9(O, 'num A,A,""', '92045: A,A,""');
        Ev9(O, 'num A,A,5,', '92045: A,A,5,');
        Ev9(O, 'name A,A,5', 'ERK CCI: A,A,5');
        Ev9(O, 'name A,A,', 'ERK CCI: A,A,');
        Ev9(O, 'name A,,5', 'ERK CCI: A,,5');
        Ev9(O, 'name A,,', 'ERK CCI: A,,');
        Ev9(O, 'name ,A,5', 'ERK CCI: ,A,5');
        Ev9(O, 'name ,A,', 'ERK CCI: ,A,');
        Ev9(O, 'name ,,5', 'ERK CCI: ,,5');
        Ev9(O, 'name ,,', 'ERK CCI: ,,');
        Ev9(O, 'name "",A,5', 'ERK CCI: "",A,5');
        Ev9(O, 'name A,"",5', 'ERK CCI: A,"",5');
        Ev9(O, 'name A,A,""', 'ERK CCI: A,A,""');
        Ev9(O, 'name A,A,5,', 'ERK CCI: A,A,5,');
        O.Expect('num A,A,5', 'Yes|ERK CCI: A,A,5|ERK CCI: A,A,5|92045|[A][A][5]|: stmt=ok|92045');
        O.Expect('num A,A,', 'Yes|ERK CCI: A,A|ERK CCI: A,A|92045|[A][A][0]|: stmt=ok|92045');
        O.Expect('num A,,5', 'Yes|ERK CCI: A,"",5|ERK CCI: A,"",5|92045|[A][][5]|: stmt=ok|92045');
        O.Expect('num A,,', 'Yes|ERK CCI: A,""|ERK CCI: A,""|92045|[A][][0]|: stmt=ok|92045');
        O.Expect('num ,A,5', 'Yes|ERK CCI: "",A,5|ERK CCI: "",A,5|92045|[][A][5]|: stmt=ok|92045');
        O.Expect('num ,A,', 'Yes|ERK CCI: "",A|ERK CCI: "",A|92045|[][A][0]|: stmt=ok|92045');
        O.Expect('num ,,5', 'Yes|ERK CCI: "","",5|ERK CCI: "","",5|92045|[][][5]|: stmt=ok|92045');
        O.Expect('num ,,', 'Yes|ERK CCI: "",""|ERK CCI: "",""|92045|[][][0]|: stmt=ok|92045');
        O.Expect('num "",A,5', 'Yes|ERK CCI: "",A,5|ERK CCI: "",A,5|92045|[][A][5]|: stmt=ok|92045');
        O.Expect('num A,"",5', 'Yes|ERK CCI: A,"",5|ERK CCI: A,"",5|92045|[A][][5]|: stmt=ok|92045');
        O.Expect('num A,A,""', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num A,A,5,', 'Yes|ERK CCI: A,A,5|ERK CCI: A,A,5|92045|[A][A][5]|: stmt=ok|92045');
        O.Expect('name A,A,5', 'Yes|ERK CCI: A,A,5|ERK CCI: A,A,5|92045|[A][A][5]|: stmt=ok|92045');
        O.Expect('name A,A,', 'Yes|ERK CCI: A,A|ERK CCI: A,A|92045|[A][A][0]|: stmt=ok|92045');
        O.Expect('name A,,5', 'Yes|ERK CCI: A,"",5|ERK CCI: A,"",5|92045|[A][][5]|: stmt=ok|92045');
        O.Expect('name A,,', 'Yes|ERK CCI: A,""|ERK CCI: A,""|92045|[A][][0]|: stmt=ok|92045');
        O.Expect('name ,A,5', 'Yes|ERK CCI: "",A,5|ERK CCI: "",A,5|92045|[][A][5]|: stmt=ok|92045');
        O.Expect('name ,A,', 'Yes|ERK CCI: "",A|ERK CCI: "",A|92045|[][A][0]|: stmt=ok|92045');
        O.Expect('name ,,5', 'Yes|ERK CCI: "","",5|ERK CCI: "","",5|92045|[][][5]|: stmt=ok|92045');
        O.Expect('name ,,', 'Yes|ERK CCI: "",""|ERK CCI: "",""|92045|[][][0]|: stmt=ok|92045');
        O.Expect('name "",A,5', 'Yes|ERK CCI: "",A,5|ERK CCI: "",A,5|92045|[][A][5]|: stmt=ok|92045');
        O.Expect('name A,"",5', 'Yes|ERK CCI: A,"",5|ERK CCI: A,"",5|92045|[A][][5]|: stmt=ok|92045');
        O.Expect('name A,A,""', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name A,A,5,', 'Yes|ERK CCI: A,A,5|ERK CCI: A,A,5|92045|[A][A][5]|: stmt=ok|92045');
        O.Verify();
    end;






    [Test]
    procedure RecordId_Format9_EmptyValues_ICC()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num 5,A,A', '92046: 5,A,A');
        Ev9(O, 'num 5,A,', '92046: 5,A,');
        Ev9(O, 'num 5,,A', '92046: 5,,A');
        Ev9(O, 'num 5,,', '92046: 5,,');
        Ev9(O, 'num ,A,A', '92046: ,A,A');
        Ev9(O, 'num ,A,', '92046: ,A,');
        Ev9(O, 'num ,,A', '92046: ,,A');
        Ev9(O, 'num ,,', '92046: ,,');
        Ev9(O, 'num "",A,A', '92046: "",A,A');
        Ev9(O, 'num 5,"",A', '92046: 5,"",A');
        Ev9(O, 'num 5,A,""', '92046: 5,A,""');
        Ev9(O, 'num 5,A,A,', '92046: 5,A,A,');
        Ev9(O, 'name 5,A,A', 'ERK ICC: 5,A,A');
        Ev9(O, 'name 5,A,', 'ERK ICC: 5,A,');
        Ev9(O, 'name 5,,A', 'ERK ICC: 5,,A');
        Ev9(O, 'name 5,,', 'ERK ICC: 5,,');
        Ev9(O, 'name ,A,A', 'ERK ICC: ,A,A');
        Ev9(O, 'name ,A,', 'ERK ICC: ,A,');
        Ev9(O, 'name ,,A', 'ERK ICC: ,,A');
        Ev9(O, 'name ,,', 'ERK ICC: ,,');
        Ev9(O, 'name "",A,A', 'ERK ICC: "",A,A');
        Ev9(O, 'name 5,"",A', 'ERK ICC: 5,"",A');
        Ev9(O, 'name 5,A,""', 'ERK ICC: 5,A,""');
        Ev9(O, 'name 5,A,A,', 'ERK ICC: 5,A,A,');
        O.Expect('num 5,A,A', 'Yes|ERK ICC: 5,A,A|ERK ICC: 5,A,A|92046|[5][A][A]|: stmt=ok|92046');
        O.Expect('num 5,A,', 'Yes|ERK ICC: 5,A|ERK ICC: 5,A|92046|[5][A][]|: stmt=ok|92046');
        O.Expect('num 5,,A', 'Yes|ERK ICC: 5,"",A|ERK ICC: 5,"",A|92046|[5][][A]|: stmt=ok|92046');
        O.Expect('num 5,,', 'Yes|ERK ICC: 5,""|ERK ICC: 5,""|92046|[5][][]|: stmt=ok|92046');
        O.Expect('num ,A,A', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num ,A,', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num ,,A', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num ,,', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num "",A,A', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num 5,"",A', 'Yes|ERK ICC: 5,"",A|ERK ICC: 5,"",A|92046|[5][][A]|: stmt=ok|92046');
        O.Expect('num 5,A,""', 'Yes|ERK ICC: 5,A,""|ERK ICC: 5,A,""|92046|[5][A][]|: stmt=ok|92046');
        O.Expect('num 5,A,A,', 'Yes|ERK ICC: 5,A,A|ERK ICC: 5,A,A|92046|[5][A][A]|: stmt=ok|92046');
        O.Expect('name 5,A,A', 'Yes|ERK ICC: 5,A,A|ERK ICC: 5,A,A|92046|[5][A][A]|: stmt=ok|92046');
        O.Expect('name 5,A,', 'Yes|ERK ICC: 5,A|ERK ICC: 5,A|92046|[5][A][]|: stmt=ok|92046');
        O.Expect('name 5,,A', 'Yes|ERK ICC: 5,"",A|ERK ICC: 5,"",A|92046|[5][][A]|: stmt=ok|92046');
        O.Expect('name 5,,', 'Yes|ERK ICC: 5,""|ERK ICC: 5,""|92046|[5][][]|: stmt=ok|92046');
        O.Expect('name ,A,A', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name ,A,', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name ,,A', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name ,,', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name "",A,A', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name 5,"",A', 'Yes|ERK ICC: 5,"",A|ERK ICC: 5,"",A|92046|[5][][A]|: stmt=ok|92046');
        O.Expect('name 5,A,""', 'Yes|ERK ICC: 5,A,""|ERK ICC: 5,A,""|92046|[5][A][]|: stmt=ok|92046');
        O.Expect('name 5,A,A,', 'Yes|ERK ICC: 5,A,A|ERK ICC: 5,A,A|92046|[5][A][A]|: stmt=ok|92046');
        O.Verify();
    end;






    [Test]
    procedure RecordId_Format9_EmptyValues_CIC()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num A,5,A', '92047: A,5,A');
        Ev9(O, 'num A,5,', '92047: A,5,');
        Ev9(O, 'num A,,A', '92047: A,,A');
        Ev9(O, 'num A,,', '92047: A,,');
        Ev9(O, 'num ,5,A', '92047: ,5,A');
        Ev9(O, 'num ,5,', '92047: ,5,');
        Ev9(O, 'num ,,A', '92047: ,,A');
        Ev9(O, 'num ,,', '92047: ,,');
        Ev9(O, 'num "",5,A', '92047: "",5,A');
        Ev9(O, 'num A,"",A', '92047: A,"",A');
        Ev9(O, 'num A,5,""', '92047: A,5,""');
        Ev9(O, 'num A,5,A,', '92047: A,5,A,');
        Ev9(O, 'name A,5,A', 'ERK CIC: A,5,A');
        Ev9(O, 'name A,5,', 'ERK CIC: A,5,');
        Ev9(O, 'name A,,A', 'ERK CIC: A,,A');
        Ev9(O, 'name A,,', 'ERK CIC: A,,');
        Ev9(O, 'name ,5,A', 'ERK CIC: ,5,A');
        Ev9(O, 'name ,5,', 'ERK CIC: ,5,');
        Ev9(O, 'name ,,A', 'ERK CIC: ,,A');
        Ev9(O, 'name ,,', 'ERK CIC: ,,');
        Ev9(O, 'name "",5,A', 'ERK CIC: "",5,A');
        Ev9(O, 'name A,"",A', 'ERK CIC: A,"",A');
        Ev9(O, 'name A,5,""', 'ERK CIC: A,5,""');
        Ev9(O, 'name A,5,A,', 'ERK CIC: A,5,A,');
        O.Expect('num A,5,A', 'Yes|ERK CIC: A,5,A|ERK CIC: A,5,A|92047|[A][5][A]|: stmt=ok|92047');
        O.Expect('num A,5,', 'Yes|ERK CIC: A,5|ERK CIC: A,5|92047|[A][5][]|: stmt=ok|92047');
        O.Expect('num A,,A', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num A,,', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num ,5,A', 'Yes|ERK CIC: "",5,A|ERK CIC: "",5,A|92047|[][5][A]|: stmt=ok|92047');
        O.Expect('num ,5,', 'Yes|ERK CIC: "",5|ERK CIC: "",5|92047|[][5][]|: stmt=ok|92047');
        O.Expect('num ,,A', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num ,,', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num "",5,A', 'Yes|ERK CIC: "",5,A|ERK CIC: "",5,A|92047|[][5][A]|: stmt=ok|92047');
        O.Expect('num A,"",A', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num A,5,""', 'Yes|ERK CIC: A,5,""|ERK CIC: A,5,""|92047|[A][5][]|: stmt=ok|92047');
        O.Expect('num A,5,A,', 'Yes|ERK CIC: A,5,A|ERK CIC: A,5,A|92047|[A][5][A]|: stmt=ok|92047');
        O.Expect('name A,5,A', 'Yes|ERK CIC: A,5,A|ERK CIC: A,5,A|92047|[A][5][A]|: stmt=ok|92047');
        O.Expect('name A,5,', 'Yes|ERK CIC: A,5|ERK CIC: A,5|92047|[A][5][]|: stmt=ok|92047');
        O.Expect('name A,,A', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name A,,', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name ,5,A', 'Yes|ERK CIC: "",5,A|ERK CIC: "",5,A|92047|[][5][A]|: stmt=ok|92047');
        O.Expect('name ,5,', 'Yes|ERK CIC: "",5|ERK CIC: "",5|92047|[][5][]|: stmt=ok|92047');
        O.Expect('name ,,A', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name ,,', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name "",5,A', 'Yes|ERK CIC: "",5,A|ERK CIC: "",5,A|92047|[][5][A]|: stmt=ok|92047');
        O.Expect('name A,"",A', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name A,5,""', 'Yes|ERK CIC: A,5,""|ERK CIC: A,5,""|92047|[A][5][]|: stmt=ok|92047');
        O.Expect('name A,5,A,', 'Yes|ERK CIC: A,5,A|ERK CIC: A,5,A|92047|[A][5][A]|: stmt=ok|92047');
        O.Verify();
    end;






    [Test]
    procedure RecordId_Format9_EmptyValues_CICI_ByNumber()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num A,5,A,5', '92048: A,5,A,5');
        Ev9(O, 'num A,5,A,', '92048: A,5,A,');
        Ev9(O, 'num A,5,,5', '92048: A,5,,5');
        Ev9(O, 'num A,5,,', '92048: A,5,,');
        Ev9(O, 'num A,,A,5', '92048: A,,A,5');
        Ev9(O, 'num A,,A,', '92048: A,,A,');
        Ev9(O, 'num A,,,5', '92048: A,,,5');
        Ev9(O, 'num A,,,', '92048: A,,,');
        Ev9(O, 'num ,5,A,5', '92048: ,5,A,5');
        Ev9(O, 'num ,5,A,', '92048: ,5,A,');
        Ev9(O, 'num ,5,,5', '92048: ,5,,5');
        Ev9(O, 'num ,5,,', '92048: ,5,,');
        Ev9(O, 'num ,,A,5', '92048: ,,A,5');
        Ev9(O, 'num ,,A,', '92048: ,,A,');
        Ev9(O, 'num ,,,5', '92048: ,,,5');
        Ev9(O, 'num ,,,', '92048: ,,,');
        Ev9(O, 'num "",5,A,5', '92048: "",5,A,5');
        Ev9(O, 'num A,"",A,5', '92048: A,"",A,5');
        Ev9(O, 'num A,5,"",5', '92048: A,5,"",5');
        Ev9(O, 'num A,5,A,""', '92048: A,5,A,""');
        Ev9(O, 'num A,5,A,5,', '92048: A,5,A,5,');
        O.Expect('num A,5,A,5', 'Yes|ERK CICI: A,5,A,5|ERK CICI: A,5,A,5|92048|[A][5][A][5]|: stmt=ok|92048');
        O.Expect('num A,5,A,', 'Yes|ERK CICI: A,5,A|ERK CICI: A,5,A|92048|[A][5][A][0]|: stmt=ok|92048');
        O.Expect('num A,5,,5', 'Yes|ERK CICI: A,5,"",5|ERK CICI: A,5,"",5|92048|[A][5][][5]|: stmt=ok|92048');
        O.Expect('num A,5,,', 'Yes|ERK CICI: A,5,""|ERK CICI: A,5,""|92048|[A][5][][0]|: stmt=ok|92048');
        O.Expect('num A,,A,5', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num A,,A,', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num A,,,5', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num A,,,', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num ,5,A,5', 'Yes|ERK CICI: "",5,A,5|ERK CICI: "",5,A,5|92048|[][5][A][5]|: stmt=ok|92048');
        O.Expect('num ,5,A,', 'Yes|ERK CICI: "",5,A|ERK CICI: "",5,A|92048|[][5][A][0]|: stmt=ok|92048');
        O.Expect('num ,5,,5', 'Yes|ERK CICI: "",5,"",5|ERK CICI: "",5,"",5|92048|[][5][][5]|: stmt=ok|92048');
        O.Expect('num ,5,,', 'Yes|ERK CICI: "",5,""|ERK CICI: "",5,""|92048|[][5][][0]|: stmt=ok|92048');
        O.Expect('num ,,A,5', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num ,,A,', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num ,,,5', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num ,,,', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num "",5,A,5', 'Yes|ERK CICI: "",5,A,5|ERK CICI: "",5,A,5|92048|[][5][A][5]|: stmt=ok|92048');
        O.Expect('num A,"",A,5', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num A,5,"",5', 'Yes|ERK CICI: A,5,"",5|ERK CICI: A,5,"",5|92048|[A][5][][5]|: stmt=ok|92048');
        O.Expect('num A,5,A,""', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num A,5,A,5,', 'Yes|ERK CICI: A,5,A,5|ERK CICI: A,5,A,5|92048|[A][5][A][5]|: stmt=ok|92048');
        O.Verify();
    end;






    [Test]
    procedure RecordId_Format9_EmptyValues_CICI_ByName()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'name A,5,A,5', 'ERK CICI: A,5,A,5');
        Ev9(O, 'name A,5,A,', 'ERK CICI: A,5,A,');
        Ev9(O, 'name A,5,,5', 'ERK CICI: A,5,,5');
        Ev9(O, 'name A,5,,', 'ERK CICI: A,5,,');
        Ev9(O, 'name A,,A,5', 'ERK CICI: A,,A,5');
        Ev9(O, 'name A,,A,', 'ERK CICI: A,,A,');
        Ev9(O, 'name A,,,5', 'ERK CICI: A,,,5');
        Ev9(O, 'name A,,,', 'ERK CICI: A,,,');
        Ev9(O, 'name ,5,A,5', 'ERK CICI: ,5,A,5');
        Ev9(O, 'name ,5,A,', 'ERK CICI: ,5,A,');
        Ev9(O, 'name ,5,,5', 'ERK CICI: ,5,,5');
        Ev9(O, 'name ,5,,', 'ERK CICI: ,5,,');
        Ev9(O, 'name ,,A,5', 'ERK CICI: ,,A,5');
        Ev9(O, 'name ,,A,', 'ERK CICI: ,,A,');
        Ev9(O, 'name ,,,5', 'ERK CICI: ,,,5');
        Ev9(O, 'name ,,,', 'ERK CICI: ,,,');
        Ev9(O, 'name "",5,A,5', 'ERK CICI: "",5,A,5');
        Ev9(O, 'name A,"",A,5', 'ERK CICI: A,"",A,5');
        Ev9(O, 'name A,5,"",5', 'ERK CICI: A,5,"",5');
        Ev9(O, 'name A,5,A,""', 'ERK CICI: A,5,A,""');
        Ev9(O, 'name A,5,A,5,', 'ERK CICI: A,5,A,5,');
        O.Expect('name A,5,A,5', 'Yes|ERK CICI: A,5,A,5|ERK CICI: A,5,A,5|92048|[A][5][A][5]|: stmt=ok|92048');
        O.Expect('name A,5,A,', 'Yes|ERK CICI: A,5,A|ERK CICI: A,5,A|92048|[A][5][A][0]|: stmt=ok|92048');
        O.Expect('name A,5,,5', 'Yes|ERK CICI: A,5,"",5|ERK CICI: A,5,"",5|92048|[A][5][][5]|: stmt=ok|92048');
        O.Expect('name A,5,,', 'Yes|ERK CICI: A,5,""|ERK CICI: A,5,""|92048|[A][5][][0]|: stmt=ok|92048');
        O.Expect('name A,,A,5', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name A,,A,', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name A,,,5', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name A,,,', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name ,5,A,5', 'Yes|ERK CICI: "",5,A,5|ERK CICI: "",5,A,5|92048|[][5][A][5]|: stmt=ok|92048');
        O.Expect('name ,5,A,', 'Yes|ERK CICI: "",5,A|ERK CICI: "",5,A|92048|[][5][A][0]|: stmt=ok|92048');
        O.Expect('name ,5,,5', 'Yes|ERK CICI: "",5,"",5|ERK CICI: "",5,"",5|92048|[][5][][5]|: stmt=ok|92048');
        O.Expect('name ,5,,', 'Yes|ERK CICI: "",5,""|ERK CICI: "",5,""|92048|[][5][][0]|: stmt=ok|92048');
        O.Expect('name ,,A,5', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name ,,A,', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name ,,,5', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name ,,,', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name "",5,A,5', 'Yes|ERK CICI: "",5,A,5|ERK CICI: "",5,A,5|92048|[][5][A][5]|: stmt=ok|92048');
        O.Expect('name A,"",A,5', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name A,5,"",5', 'Yes|ERK CICI: A,5,"",5|ERK CICI: A,5,"",5|92048|[A][5][][5]|: stmt=ok|92048');
        O.Expect('name A,5,A,""', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name A,5,A,5,', 'Yes|ERK CICI: A,5,A,5|ERK CICI: A,5,A,5|92048|[A][5][A][5]|: stmt=ok|92048');
        O.Verify();
    end;






    [Test]
    procedure RecordId_Format9_EmptyValues_ICIC_ByNumber()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num 5,A,5,A', '92049: 5,A,5,A');
        Ev9(O, 'num 5,A,5,', '92049: 5,A,5,');
        Ev9(O, 'num 5,A,,A', '92049: 5,A,,A');
        Ev9(O, 'num 5,A,,', '92049: 5,A,,');
        Ev9(O, 'num 5,,5,A', '92049: 5,,5,A');
        Ev9(O, 'num 5,,5,', '92049: 5,,5,');
        Ev9(O, 'num 5,,,A', '92049: 5,,,A');
        Ev9(O, 'num 5,,,', '92049: 5,,,');
        Ev9(O, 'num ,A,5,A', '92049: ,A,5,A');
        Ev9(O, 'num ,A,5,', '92049: ,A,5,');
        Ev9(O, 'num ,A,,A', '92049: ,A,,A');
        Ev9(O, 'num ,A,,', '92049: ,A,,');
        Ev9(O, 'num ,,5,A', '92049: ,,5,A');
        Ev9(O, 'num ,,5,', '92049: ,,5,');
        Ev9(O, 'num ,,,A', '92049: ,,,A');
        Ev9(O, 'num ,,,', '92049: ,,,');
        Ev9(O, 'num "",A,5,A', '92049: "",A,5,A');
        Ev9(O, 'num 5,"",5,A', '92049: 5,"",5,A');
        Ev9(O, 'num 5,A,"",A', '92049: 5,A,"",A');
        Ev9(O, 'num 5,A,5,""', '92049: 5,A,5,""');
        Ev9(O, 'num 5,A,5,A,', '92049: 5,A,5,A,');
        O.Expect('num 5,A,5,A', 'Yes|ERK ICIC: 5,A,5,A|ERK ICIC: 5,A,5,A|92049|[5][A][5][A]|: stmt=ok|92049');
        O.Expect('num 5,A,5,', 'Yes|ERK ICIC: 5,A,5|ERK ICIC: 5,A,5|92049|[5][A][5][]|: stmt=ok|92049');
        O.Expect('num 5,A,,A', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num 5,A,,', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num 5,,5,A', 'Yes|ERK ICIC: 5,"",5,A|ERK ICIC: 5,"",5,A|92049|[5][][5][A]|: stmt=ok|92049');
        O.Expect('num 5,,5,', 'Yes|ERK ICIC: 5,"",5|ERK ICIC: 5,"",5|92049|[5][][5][]|: stmt=ok|92049');
        O.Expect('num 5,,,A', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num 5,,,', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num ,A,5,A', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num ,A,5,', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num ,A,,A', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num ,A,,', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num ,,5,A', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num ,,5,', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num ,,,A', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num ,,,', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num "",A,5,A', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num 5,"",5,A', 'Yes|ERK ICIC: 5,"",5,A|ERK ICIC: 5,"",5,A|92049|[5][][5][A]|: stmt=ok|92049');
        O.Expect('num 5,A,"",A', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('num 5,A,5,""', 'Yes|ERK ICIC: 5,A,5,""|ERK ICIC: 5,A,5,""|92049|[5][A][5][]|: stmt=ok|92049');
        O.Expect('num 5,A,5,A,', 'Yes|ERK ICIC: 5,A,5,A|ERK ICIC: 5,A,5,A|92049|[5][A][5][A]|: stmt=ok|92049');
        O.Verify();
    end;






    [Test]
    procedure RecordId_Format9_EmptyValues_ICIC_ByName()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'name 5,A,5,A', 'ERK ICIC: 5,A,5,A');
        Ev9(O, 'name 5,A,5,', 'ERK ICIC: 5,A,5,');
        Ev9(O, 'name 5,A,,A', 'ERK ICIC: 5,A,,A');
        Ev9(O, 'name 5,A,,', 'ERK ICIC: 5,A,,');
        Ev9(O, 'name 5,,5,A', 'ERK ICIC: 5,,5,A');
        Ev9(O, 'name 5,,5,', 'ERK ICIC: 5,,5,');
        Ev9(O, 'name 5,,,A', 'ERK ICIC: 5,,,A');
        Ev9(O, 'name 5,,,', 'ERK ICIC: 5,,,');
        Ev9(O, 'name ,A,5,A', 'ERK ICIC: ,A,5,A');
        Ev9(O, 'name ,A,5,', 'ERK ICIC: ,A,5,');
        Ev9(O, 'name ,A,,A', 'ERK ICIC: ,A,,A');
        Ev9(O, 'name ,A,,', 'ERK ICIC: ,A,,');
        Ev9(O, 'name ,,5,A', 'ERK ICIC: ,,5,A');
        Ev9(O, 'name ,,5,', 'ERK ICIC: ,,5,');
        Ev9(O, 'name ,,,A', 'ERK ICIC: ,,,A');
        Ev9(O, 'name ,,,', 'ERK ICIC: ,,,');
        Ev9(O, 'name "",A,5,A', 'ERK ICIC: "",A,5,A');
        Ev9(O, 'name 5,"",5,A', 'ERK ICIC: 5,"",5,A');
        Ev9(O, 'name 5,A,"",A', 'ERK ICIC: 5,A,"",A');
        Ev9(O, 'name 5,A,5,""', 'ERK ICIC: 5,A,5,""');
        Ev9(O, 'name 5,A,5,A,', 'ERK ICIC: 5,A,5,A,');
        O.Expect('name 5,A,5,A', 'Yes|ERK ICIC: 5,A,5,A|ERK ICIC: 5,A,5,A|92049|[5][A][5][A]|: stmt=ok|92049');
        O.Expect('name 5,A,5,', 'Yes|ERK ICIC: 5,A,5|ERK ICIC: 5,A,5|92049|[5][A][5][]|: stmt=ok|92049');
        O.Expect('name 5,A,,A', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name 5,A,,', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name 5,,5,A', 'Yes|ERK ICIC: 5,"",5,A|ERK ICIC: 5,"",5,A|92049|[5][][5][A]|: stmt=ok|92049');
        O.Expect('name 5,,5,', 'Yes|ERK ICIC: 5,"",5|ERK ICIC: 5,"",5|92049|[5][][5][]|: stmt=ok|92049');
        O.Expect('name 5,,,A', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name 5,,,', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name ,A,5,A', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name ,A,5,', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name ,A,,A', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name ,A,,', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name ,,5,A', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name ,,5,', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name ,,,A', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name ,,,', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name "",A,5,A', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name 5,"",5,A', 'Yes|ERK ICIC: 5,"",5,A|ERK ICIC: 5,"",5,A|92049|[5][][5][A]|: stmt=ok|92049');
        O.Expect('name 5,A,"",A', 'No|||0||Evaluate:The value "" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "" can''t be evaluated into type Integer.');
        O.Expect('name 5,A,5,""', 'Yes|ERK ICIC: 5,A,5,""|ERK ICIC: 5,A,5,""|92049|[5][A][5][]|: stmt=ok|92049');
        O.Expect('name 5,A,5,A,', 'Yes|ERK ICIC: 5,A,5,A|ERK ICIC: 5,A,5,A|92049|[5][A][5][A]|: stmt=ok|92049');
        O.Verify();
    end;






    [Test]
    procedure RecordId_Format9_EmptyValues_DOGC_ByNumber()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num D,Beta,G,A', '92050: ' + Format(DMY2Date(2, 1, 2024)) + ',Beta,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A');
        Ev9(O, 'num D,Beta,G,', '92050: ' + Format(DMY2Date(2, 1, 2024)) + ',Beta,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},');
        Ev9(O, 'num D,Beta,,A', '92050: ' + Format(DMY2Date(2, 1, 2024)) + ',Beta,,A');
        Ev9(O, 'num D,Beta,,', '92050: ' + Format(DMY2Date(2, 1, 2024)) + ',Beta,,');
        Ev9(O, 'num D,,G,A', '92050: ' + Format(DMY2Date(2, 1, 2024)) + ',,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A');
        Ev9(O, 'num D,,G,', '92050: ' + Format(DMY2Date(2, 1, 2024)) + ',,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},');
        Ev9(O, 'num D,,,A', '92050: ' + Format(DMY2Date(2, 1, 2024)) + ',,,A');
        Ev9(O, 'num D,,,', '92050: ' + Format(DMY2Date(2, 1, 2024)) + ',,,');
        Ev9(O, 'num ,Beta,G,A', '92050: ,Beta,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A');
        Ev9(O, 'num ,Beta,G,', '92050: ,Beta,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},');
        Ev9(O, 'num ,Beta,,A', '92050: ,Beta,,A');
        Ev9(O, 'num ,Beta,,', '92050: ,Beta,,');
        Ev9(O, 'num ,,G,A', '92050: ,,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A');
        Ev9(O, 'num ,,G,', '92050: ,,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},');
        Ev9(O, 'num ,,,A', '92050: ,,,A');
        Ev9(O, 'num ,,,', '92050: ,,,');
        Ev9(O, 'num "",Beta,G,A', '92050: "",Beta,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A');
        Ev9(O, 'num D,"",G,A', '92050: ' + Format(DMY2Date(2, 1, 2024)) + ',"",{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A');
        Ev9(O, 'num D,Beta,"",A', '92050: ' + Format(DMY2Date(2, 1, 2024)) + ',Beta,"",A');
        Ev9(O, 'num D,Beta,G,""', '92050: ' + Format(DMY2Date(2, 1, 2024)) + ',Beta,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},""');
        Ev9(O, 'num D,Beta,G,A,', '92050: ' + Format(DMY2Date(2, 1, 2024)) + ',Beta,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A,');
        O.Expect('num D,Beta,G,A', 'No|||0||Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. stmt=err|0|Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('num D,Beta,G,', 'No|||0||Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. stmt=err|0|Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('num D,Beta,,A', 'No|||0||Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. stmt=err|0|Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('num D,Beta,,', 'No|||0||Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. stmt=err|0|Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('num D,,G,A', 'No|||0||Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. stmt=err|0|Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('num D,,G,', 'No|||0||Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. stmt=err|0|Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('num D,,,A', 'No|||0||Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. stmt=err|0|Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('num D,,,', 'No|||0||Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. stmt=err|0|Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('num ,Beta,G,A', 'Yes|ERK DOGC: "",Beta,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|ERK DOGC: "",1,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|92050|[][1][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][A]|: stmt=ok|92050');
        O.Expect('num ,Beta,G,', 'Yes|ERK DOGC: "",Beta,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK DOGC: "",1,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92050|[][1][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][]|: stmt=ok|92050');
        O.Expect('num ,Beta,,A', 'No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. stmt=err|0|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('num ,Beta,,', 'No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. stmt=err|0|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('num ,,G,A', 'No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta stmt=err|0|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num ,,G,', 'No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta stmt=err|0|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num ,,,A', 'No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta stmt=err|0|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num ,,,', 'No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta stmt=err|0|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num "",Beta,G,A', 'Yes|ERK DOGC: "",Beta,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|ERK DOGC: "",1,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|92050|[][1][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][A]|: stmt=ok|92050');
        O.Expect('num D,"",G,A', 'No|||0||Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. stmt=err|0|Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('num D,Beta,"",A', 'No|||0||Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. stmt=err|0|Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('num D,Beta,G,""', 'No|||0||Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. stmt=err|0|Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('num D,Beta,G,A,', 'No|||0||Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. stmt=err|0|Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Verify();
    end;






    [Test]
    procedure RecordId_Format9_EmptyValues_DOGC_ByName()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'name D,Beta,G,A', 'ERK DOGC: ' + Format(DMY2Date(2, 1, 2024)) + ',Beta,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A');
        Ev9(O, 'name D,Beta,G,', 'ERK DOGC: ' + Format(DMY2Date(2, 1, 2024)) + ',Beta,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},');
        Ev9(O, 'name D,Beta,,A', 'ERK DOGC: ' + Format(DMY2Date(2, 1, 2024)) + ',Beta,,A');
        Ev9(O, 'name D,Beta,,', 'ERK DOGC: ' + Format(DMY2Date(2, 1, 2024)) + ',Beta,,');
        Ev9(O, 'name D,,G,A', 'ERK DOGC: ' + Format(DMY2Date(2, 1, 2024)) + ',,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A');
        Ev9(O, 'name D,,G,', 'ERK DOGC: ' + Format(DMY2Date(2, 1, 2024)) + ',,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},');
        Ev9(O, 'name D,,,A', 'ERK DOGC: ' + Format(DMY2Date(2, 1, 2024)) + ',,,A');
        Ev9(O, 'name D,,,', 'ERK DOGC: ' + Format(DMY2Date(2, 1, 2024)) + ',,,');
        Ev9(O, 'name ,Beta,G,A', 'ERK DOGC: ,Beta,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A');
        Ev9(O, 'name ,Beta,G,', 'ERK DOGC: ,Beta,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},');
        Ev9(O, 'name ,Beta,,A', 'ERK DOGC: ,Beta,,A');
        Ev9(O, 'name ,Beta,,', 'ERK DOGC: ,Beta,,');
        Ev9(O, 'name ,,G,A', 'ERK DOGC: ,,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A');
        Ev9(O, 'name ,,G,', 'ERK DOGC: ,,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},');
        Ev9(O, 'name ,,,A', 'ERK DOGC: ,,,A');
        Ev9(O, 'name ,,,', 'ERK DOGC: ,,,');
        Ev9(O, 'name "",Beta,G,A', 'ERK DOGC: "",Beta,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A');
        Ev9(O, 'name D,"",G,A', 'ERK DOGC: ' + Format(DMY2Date(2, 1, 2024)) + ',"",{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A');
        Ev9(O, 'name D,Beta,"",A', 'ERK DOGC: ' + Format(DMY2Date(2, 1, 2024)) + ',Beta,"",A');
        Ev9(O, 'name D,Beta,G,""', 'ERK DOGC: ' + Format(DMY2Date(2, 1, 2024)) + ',Beta,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},""');
        Ev9(O, 'name D,Beta,G,A,', 'ERK DOGC: ' + Format(DMY2Date(2, 1, 2024)) + ',Beta,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A,');
        O.Expect('name D,Beta,G,A', 'No|||0||Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. stmt=err|0|Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('name D,Beta,G,', 'No|||0||Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. stmt=err|0|Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('name D,Beta,,A', 'No|||0||Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. stmt=err|0|Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('name D,Beta,,', 'No|||0||Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. stmt=err|0|Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('name D,,G,A', 'No|||0||Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. stmt=err|0|Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('name D,,G,', 'No|||0||Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. stmt=err|0|Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('name D,,,A', 'No|||0||Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. stmt=err|0|Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('name D,,,', 'No|||0||Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. stmt=err|0|Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('name ,Beta,G,A', 'Yes|ERK DOGC: "",Beta,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|ERK DOGC: "",1,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|92050|[][1][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][A]|: stmt=ok|92050');
        O.Expect('name ,Beta,G,', 'Yes|ERK DOGC: "",Beta,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|ERK DOGC: "",1,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}|92050|[][1][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][]|: stmt=ok|92050');
        O.Expect('name ,Beta,,A', 'No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. stmt=err|0|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('name ,Beta,,', 'No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. stmt=err|0|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('name ,,G,A', 'No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta stmt=err|0|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name ,,G,', 'No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta stmt=err|0|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name ,,,A', 'No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta stmt=err|0|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name ,,,', 'No|||0||InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta stmt=err|0|InvalidOptionString:'''' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name "",Beta,G,A', 'Yes|ERK DOGC: "",Beta,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|ERK DOGC: "",1,{6B1F3C2E-8D4A-4F6B-9A1E-000000000001},A|92050|[][1][{6B1F3C2E-8D4A-4F6B-9A1E-000000000001}][A]|: stmt=ok|92050');
        O.Expect('name D,"",G,A', 'No|||0||Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. stmt=err|0|Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('name D,Beta,"",A', 'No|||0||Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. stmt=err|0|Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('name D,Beta,G,""', 'No|||0||Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. stmt=err|0|Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('name D,Beta,G,A,', 'No|||0||Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. stmt=err|0|Evaluate:The format of the Date ''01/02/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Verify();
    end;





}

codeunit 92064 "ERK Format 9 Key Errors"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // Evaluate(R, Txt, 9) with the result used on a fresh R (result, Format(R), Format(R, 0, 9), TableNo, key values, last error code:text),
    // then as a statement inside a TryFunction on a fresh R (ok or err, TableNo, last error).
    local procedure Ev9(var O: Codeunit "Probe Observer"; Name: Text; Txt: Text)
    var
        R: RecordId;
        Ok: Boolean;
        E: Text;
        Res: Text;
    begin
        Clear(R);
        ClearLastError();
        Ok := Evaluate(R, Txt, 9);
        E := LastErr();
        Res := Format(Ok) + '|' + Format(R) + '|' + Format(R, 0, 9) + '|' + Format(R.TableNo()) + '|' + KeyValues(R) + '|' + E;
        Clear(R);
        ClearLastError();
        if TryStmt9(Txt, R) then
            Res += ' stmt=ok|' + Format(R.TableNo())
        else begin
            E := LastErr();
            Res += ' stmt=err|' + Format(R.TableNo()) + '|' + E;
        end;
        O.Observe(Name, Res);
    end;

    [TryFunction]
    local procedure TryStmt9(Txt: Text; var R: RecordId)
    begin
        Evaluate(R, Txt, 9);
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
    procedure RecordId_Format9_RejectedKey_1()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num Integer abc', '92012: abc');
        Ev9(O, 'name Integer abc', 'ERK Integer: abc');
        O.Expect('num Integer abc', 'No|||0||Evaluate:The value "abc" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "abc" can''t be evaluated into type Integer.');
        O.Expect('name Integer abc', 'No|||0||Evaluate:The value "abc" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "abc" can''t be evaluated into type Integer.');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_RejectedKey_2()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num Integer 1.5', '92012: 1.5');
        Ev9(O, 'name Integer 1.5', 'ERK Integer: 1.5');
        O.Expect('num Integer 1.5', 'No|||0||Evaluate:The value "1.5" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "1.5" can''t be evaluated into type Integer.');
        O.Expect('name Integer 1.5', 'No|||0||Evaluate:The value "1.5" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "1.5" can''t be evaluated into type Integer.');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_RejectedKey_3()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num Integer 7a', '92012: 7a');
        Ev9(O, 'name Integer 7a', 'ERK Integer: 7a');
        O.Expect('num Integer 7a', 'No|||0||Evaluate:The value "7a" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "7a" can''t be evaluated into type Integer.');
        O.Expect('name Integer 7a', 'No|||0||Evaluate:The value "7a" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "7a" can''t be evaluated into type Integer.');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_RejectedKey_4()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num Integer 99999999999', '92012: 99999999999');
        Ev9(O, 'name Integer 99999999999', 'ERK Integer: 99999999999');
        O.Expect('num Integer 99999999999', 'No|||0||Evaluate:The value "99999999999" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "99999999999" can''t be evaluated into type Integer.');
        O.Expect('name Integer 99999999999', 'No|||0||Evaluate:The value "99999999999" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "99999999999" can''t be evaluated into type Integer.');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_RejectedKey_5()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num Integer -', '92012: -');
        Ev9(O, 'name Integer -', 'ERK Integer: -');
        O.Expect('num Integer -', 'No|||0||Evaluate:The value "-" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "-" can''t be evaluated into type Integer.');
        O.Expect('name Integer -', 'No|||0||Evaluate:The value "-" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "-" can''t be evaluated into type Integer.');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_RejectedKey_6()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num BigInteger abc', '92013: abc');
        Ev9(O, 'name BigInteger abc', 'ERK BigInteger: abc');
        O.Expect('num BigInteger abc', 'No|||0||Evaluate:The value "abc" can''t be evaluated into type BigInteger. stmt=err|0|Evaluate:The value "abc" can''t be evaluated into type BigInteger.');
        O.Expect('name BigInteger abc', 'No|||0||Evaluate:The value "abc" can''t be evaluated into type BigInteger. stmt=err|0|Evaluate:The value "abc" can''t be evaluated into type BigInteger.');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_RejectedKey_7()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num BigInteger 99999999999999999999', '92013: 99999999999999999999');
        Ev9(O, 'name BigInteger 99999999999999999999', 'ERK BigInteger: 99999999999999999999');
        O.Expect('num BigInteger 99999999999999999999', 'No|||0||Evaluate:The value "99999999999999999999" can''t be evaluated into type BigInteger. stmt=err|0|Evaluate:The value "99999999999999999999" can''t be evaluated into type BigInteger.');
        O.Expect('name BigInteger 99999999999999999999', 'No|||0||Evaluate:The value "99999999999999999999" can''t be evaluated into type BigInteger. stmt=err|0|Evaluate:The value "99999999999999999999" can''t be evaluated into type BigInteger.');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_RejectedKey_8()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num Decimal abc', '92014: abc');
        Ev9(O, 'name Decimal abc', 'ERK Decimal: abc');
        O.Expect('num Decimal abc', 'No|||0||Evaluate:The value "abc" can''t be evaluated into type Decimal. stmt=err|0|Evaluate:The value "abc" can''t be evaluated into type Decimal.');
        O.Expect('name Decimal abc', 'No|||0||Evaluate:The value "abc" can''t be evaluated into type Decimal. stmt=err|0|Evaluate:The value "abc" can''t be evaluated into type Decimal.');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_RejectedKey_9()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num Decimal 1.2.3', '92014: 1.2.3');
        Ev9(O, 'name Decimal 1.2.3', 'ERK Decimal: 1.2.3');
        O.Expect('num Decimal 1.2.3', 'No|||0||Evaluate:The value "1.2.3" can''t be evaluated into type Decimal. stmt=err|0|Evaluate:The value "1.2.3" can''t be evaluated into type Decimal.');
        O.Expect('name Decimal 1.2.3', 'No|||0||Evaluate:The value "1.2.3" can''t be evaluated into type Decimal. stmt=err|0|Evaluate:The value "1.2.3" can''t be evaluated into type Decimal.');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_RejectedKey_10()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num Option Gamma', '92015: Gamma');
        Ev9(O, 'name Option Gamma', 'ERK Option: Gamma');
        O.Expect('num Option Gamma', 'No|||0||InvalidOptionString:''Gamma'' is not an option. The existing options are: Alpha,Beta stmt=err|0|InvalidOptionString:''Gamma'' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name Option Gamma', 'No|||0||InvalidOptionString:''Gamma'' is not an option. The existing options are: Alpha,Beta stmt=err|0|InvalidOptionString:''Gamma'' is not an option. The existing options are: Alpha,Beta');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_RejectedKey_11()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num Option 1', '92015: 1');
        Ev9(O, 'name Option 1', 'ERK Option: 1');
        O.Expect('num Option 1', 'Yes|ERK Option: Beta|ERK Option: 1|92015|[1]|: stmt=ok|92015');
        O.Expect('name Option 1', 'Yes|ERK Option: Beta|ERK Option: 1|92015|[1]|: stmt=ok|92015');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_RejectedKey_12()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num Option 5', '92015: 5');
        Ev9(O, 'name Option 5', 'ERK Option: 5');
        O.Expect('num Option 5', 'Yes|ERK Option: 5|ERK Option: 5|92015|[5]|: stmt=ok|92015');
        O.Expect('name Option 5', 'Yes|ERK Option: 5|ERK Option: 5|92015|[5]|: stmt=ok|92015');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_RejectedKey_13()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num Option beta', '92015: beta');
        Ev9(O, 'name Option beta', 'ERK Option: beta');
        O.Expect('num Option beta', 'Yes|ERK Option: Beta|ERK Option: 1|92015|[1]|: stmt=ok|92015');
        O.Expect('name Option beta', 'Yes|ERK Option: Beta|ERK Option: 1|92015|[1]|: stmt=ok|92015');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_RejectedKey_14()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num Enum Gamma', '92016: Gamma');
        Ev9(O, 'name Enum Gamma', 'ERK Enum: Gamma');
        O.Expect('num Enum Gamma', 'No|||0||InvalidOptionString:''Gamma'' is not an option. The existing options are: Alpha,Beta stmt=err|0|InvalidOptionString:''Gamma'' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name Enum Gamma', 'No|||0||InvalidOptionString:''Gamma'' is not an option. The existing options are: Alpha,Beta stmt=err|0|InvalidOptionString:''Gamma'' is not an option. The existing options are: Alpha,Beta');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_RejectedKey_15()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num Enum 1', '92016: 1');
        Ev9(O, 'name Enum 1', 'ERK Enum: 1');
        O.Expect('num Enum 1', 'Yes|ERK Enum: Beta|ERK Enum: 1|92016|[1]|: stmt=ok|92016');
        O.Expect('name Enum 1', 'Yes|ERK Enum: Beta|ERK Enum: 1|92016|[1]|: stmt=ok|92016');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_RejectedKey_16()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num Enum 5', '92016: 5');
        Ev9(O, 'name Enum 5', 'ERK Enum: 5');
        O.Expect('num Enum 5', 'Yes|ERK Enum: 5|ERK Enum: 5|92016|[5]|: stmt=ok|92016');
        O.Expect('name Enum 5', 'Yes|ERK Enum: 5|ERK Enum: 5|92016|[5]|: stmt=ok|92016');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_RejectedKey_17()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num Boolean maybe', '92017: maybe');
        Ev9(O, 'name Boolean maybe', 'ERK Boolean: maybe');
        O.Expect('num Boolean maybe', 'No|||0||Evaluate:The value "maybe" can''t be evaluated into type Boolean. stmt=err|0|Evaluate:The value "maybe" can''t be evaluated into type Boolean.');
        O.Expect('name Boolean maybe', 'No|||0||Evaluate:The value "maybe" can''t be evaluated into type Boolean. stmt=err|0|Evaluate:The value "maybe" can''t be evaluated into type Boolean.');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_RejectedKey_18()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num Boolean 1', '92017: 1');
        Ev9(O, 'name Boolean 1', 'ERK Boolean: 1');
        O.Expect('num Boolean 1', 'Yes|ERK Boolean: Yes|ERK Boolean: true|92017|[true]|: stmt=ok|92017');
        O.Expect('name Boolean 1', 'Yes|ERK Boolean: Yes|ERK Boolean: true|92017|[true]|: stmt=ok|92017');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_RejectedKey_19()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num Boolean true', '92017: true');
        Ev9(O, 'name Boolean true', 'ERK Boolean: true');
        O.Expect('num Boolean true', 'Yes|ERK Boolean: Yes|ERK Boolean: true|92017|[true]|: stmt=ok|92017');
        O.Expect('name Boolean true', 'Yes|ERK Boolean: Yes|ERK Boolean: true|92017|[true]|: stmt=ok|92017');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_RejectedKey_20()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num Date abc', '92018: abc');
        Ev9(O, 'name Date abc', 'ERK Date: abc');
        O.Expect('num Date abc', 'No|||0||Evaluate:The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. stmt=err|0|Evaluate:The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('name Date abc', 'No|||0||Evaluate:The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. stmt=err|0|Evaluate:The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_RejectedKey_21()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num Date 13/45/24', '92018: 13/45/24');
        Ev9(O, 'name Date 13/45/24', 'ERK Date: 13/45/24');
        O.Expect('num Date 13/45/24', 'No|||0||Evaluate:The format of the Date ''13/45/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. stmt=err|0|Evaluate:The format of the Date ''13/45/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('name Date 13/45/24', 'No|||0||Evaluate:The format of the Date ''13/45/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. stmt=err|0|Evaluate:The format of the Date ''13/45/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_RejectedKey_22()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num Time abc', '92019: abc');
        Ev9(O, 'name Time abc', 'ERK Time: abc');
        O.Expect('num Time abc', 'No|||0||Evaluate:The value "abc" can''t be evaluated into type Time. stmt=err|0|Evaluate:The value "abc" can''t be evaluated into type Time.');
        O.Expect('name Time abc', 'No|||0||Evaluate:The value "abc" can''t be evaluated into type Time. stmt=err|0|Evaluate:The value "abc" can''t be evaluated into type Time.');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_RejectedKey_23()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num Time 25:00:00', '92019: 25:00:00');
        Ev9(O, 'name Time 25:00:00', 'ERK Time: 25:00:00');
        O.Expect('num Time 25:00:00', 'No|||0||Evaluate:The value "25:00:00" can''t be evaluated into type Time. stmt=err|0|Evaluate:The value "25:00:00" can''t be evaluated into type Time.');
        O.Expect('name Time 25:00:00', 'No|||0||Evaluate:The value "25:00:00" can''t be evaluated into type Time. stmt=err|0|Evaluate:The value "25:00:00" can''t be evaluated into type Time.');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_RejectedKey_24()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num DateTime abc', '92020: abc');
        Ev9(O, 'name DateTime abc', 'ERK DateTime: abc');
        O.Expect('num DateTime abc', 'No|||0||Evaluate:The value "abc" can''t be evaluated into type DateTime. stmt=err|0|Evaluate:The value "abc" can''t be evaluated into type DateTime.');
        O.Expect('name DateTime abc', 'No|||0||Evaluate:The value "abc" can''t be evaluated into type DateTime. stmt=err|0|Evaluate:The value "abc" can''t be evaluated into type DateTime.');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_RejectedKey_25()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num Guid abc', '92021: abc');
        Ev9(O, 'name Guid abc', 'ERK Guid: abc');
        O.Expect('num Guid abc', 'No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. stmt=err|0|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('name Guid abc', 'No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. stmt=err|0|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_RejectedKey_26()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num Guid {6B1F3C2E}', '92021: {6B1F3C2E}');
        Ev9(O, 'name Guid {6B1F3C2E}', 'ERK Guid: {6B1F3C2E}');
        O.Expect('num Guid {6B1F3C2E}', 'No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. stmt=err|0|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('name Guid {6B1F3C2E}', 'No|||0||InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. stmt=err|0|InvalidGuidFormat:Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_RejectedKey_27()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num Code 21 chars', '92010: ABCDEFGHIJKLMNOPQRSTU');
        Ev9(O, 'name Code 21 chars', 'ERK Code: ABCDEFGHIJKLMNOPQRSTU');
        O.Expect('num Code 21 chars', 'No|||0||StringLengthExceeded:The length of the string is 21, but it must be less than or equal to 20 characters. Value: ABCDEFGHIJKLMNOPQRSTU stmt=err|0|StringLengthExceeded:The length of the string is 21, but it must be less than or equal to 20 characters. Value: ABCDEFGHIJKLMNOPQRSTU');
        O.Expect('name Code 21 chars', 'No|||0||StringLengthExceeded:The length of the string is 21, but it must be less than or equal to 20 characters. Value: ABCDEFGHIJKLMNOPQRSTU stmt=err|0|StringLengthExceeded:The length of the string is 21, but it must be less than or equal to 20 characters. Value: ABCDEFGHIJKLMNOPQRSTU');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_RejectedKey_28()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num Text 31 chars', '92011: abcdefghijklmnopqrstuvwxyz01234');
        Ev9(O, 'name Text 31 chars', 'ERK Text: abcdefghijklmnopqrstuvwxyz01234');
        O.Expect('num Text 31 chars', 'No|||0||StringLengthExceeded:The length of the string is 31, but it must be less than or equal to 30 characters. Value: abcdefghijklmnopqrstuvwxyz01234 stmt=err|0|StringLengthExceeded:The length of the string is 31, but it must be less than or equal to 30 characters. Value: abcdefghijklmnopqrstuvwxyz01234');
        O.Expect('name Text 31 chars', 'No|||0||StringLengthExceeded:The length of the string is 31, but it must be less than or equal to 30 characters. Value: abcdefghijklmnopqrstuvwxyz01234 stmt=err|0|StringLengthExceeded:The length of the string is 31, but it must be less than or equal to 30 characters. Value: abcdefghijklmnopqrstuvwxyz01234');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_RejectedKey_29()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num Code Integer A,x', '92034: A,x');
        Ev9(O, 'name Code Integer A,x', 'ERK Code Integer: A,x');
        O.Expect('num Code Integer A,x', 'No|||0||Evaluate:The value "x" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "x" can''t be evaluated into type Integer.');
        O.Expect('name Code Integer A,x', 'No|||0||Evaluate:The value "x" can''t be evaluated into type Integer. stmt=err|0|Evaluate:The value "x" can''t be evaluated into type Integer.');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_RejectedKey_30()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num Code Integer A,5,6', '92034: A,5,6');
        Ev9(O, 'name Code Integer A,5,6', 'ERK Code Integer: A,5,6');
        O.Expect('num Code Integer A,5,6', 'No|||0||Evaluate:The value "92034: A,5,6" can''t be evaluated into type RecordID. stmt=err|0|Evaluate:The value "92034: A,5,6" can''t be evaluated into type RecordID.');
        O.Expect('name Code Integer A,5,6', 'No|||0||Evaluate:The value "ERK Code Integer: A,5,6" can''t be evaluated into type RecordID. stmt=err|0|Evaluate:The value "ERK Code Integer: A,5,6" can''t be evaluated into type RecordID.');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_Quote_1()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num Code "A', '92010: "A');
        Ev9(O, 'name Code "A', 'ERK Code: "A');
        O.Expect('num Code "A', 'No|||0||Evaluate:The value "92010: "A" can''t be evaluated into type RecordID. stmt=err|0|Evaluate:The value "92010: "A" can''t be evaluated into type RecordID.');
        O.Expect('name Code "A', 'No|||0||Evaluate:The value "ERK Code: "A" can''t be evaluated into type RecordID. stmt=err|0|Evaluate:The value "ERK Code: "A" can''t be evaluated into type RecordID.');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_Quote_2()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num Code A"B', '92010: A"B');
        Ev9(O, 'name Code A"B', 'ERK Code: A"B');
        O.Expect('num Code A"B', 'Yes|ERK Code: A"B|ERK Code: A"B|92010|[A"B]|: stmt=ok|92010');
        O.Expect('name Code A"B', 'Yes|ERK Code: A"B|ERK Code: A"B|92010|[A"B]|: stmt=ok|92010');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_Quote_3()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num Code "A"B', '92010: "A"B');
        Ev9(O, 'name Code "A"B', 'ERK Code: "A"B');
        O.Expect('num Code "A"B', 'No|||0||Evaluate:The value "92010: "A"B" can''t be evaluated into type RecordID. stmt=err|0|Evaluate:The value "92010: "A"B" can''t be evaluated into type RecordID.');
        O.Expect('name Code "A"B', 'No|||0||Evaluate:The value "ERK Code: "A"B" can''t be evaluated into type RecordID. stmt=err|0|Evaluate:The value "ERK Code: "A"B" can''t be evaluated into type RecordID.');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_Quote_4()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num Code "', '92010: "');
        Ev9(O, 'name Code "', 'ERK Code: "');
        O.Expect('num Code "', 'No|||0||Evaluate:The value "92010: "" can''t be evaluated into type RecordID. stmt=err|0|Evaluate:The value "92010: "" can''t be evaluated into type RecordID.');
        O.Expect('name Code "', 'No|||0||Evaluate:The value "ERK Code: "" can''t be evaluated into type RecordID. stmt=err|0|Evaluate:The value "ERK Code: "" can''t be evaluated into type RecordID.');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_Quote_5()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num Code "A""', '92010: "A""');
        Ev9(O, 'name Code "A""', 'ERK Code: "A""');
        O.Expect('num Code "A""', 'No|||0||Evaluate:The value "92010: "A""" can''t be evaluated into type RecordID. stmt=err|0|Evaluate:The value "92010: "A""" can''t be evaluated into type RecordID.');
        O.Expect('name Code "A""', 'No|||0||Evaluate:The value "ERK Code: "A""" can''t be evaluated into type RecordID. stmt=err|0|Evaluate:The value "ERK Code: "A""" can''t be evaluated into type RecordID.');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_Quote_6()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num Integer "5', '92012: "5');
        Ev9(O, 'name Integer "5', 'ERK Integer: "5');
        O.Expect('num Integer "5', 'No|||0||Evaluate:The value "92012: "5" can''t be evaluated into type RecordID. stmt=err|0|Evaluate:The value "92012: "5" can''t be evaluated into type RecordID.');
        O.Expect('name Integer "5', 'No|||0||Evaluate:The value "ERK Integer: "5" can''t be evaluated into type RecordID. stmt=err|0|Evaluate:The value "ERK Integer: "5" can''t be evaluated into type RecordID.');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_Quote_7()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num Code Code A,"B', '92044: A,"B');
        Ev9(O, 'name Code Code A,"B', 'ERK Code Code: A,"B');
        O.Expect('num Code Code A,"B', 'No|||0||Evaluate:The value "92044: A,"B" can''t be evaluated into type RecordID. stmt=err|0|Evaluate:The value "92044: A,"B" can''t be evaluated into type RecordID.');
        O.Expect('name Code Code A,"B', 'No|||0||Evaluate:The value "ERK Code Code: A,"B" can''t be evaluated into type RecordID. stmt=err|0|Evaluate:The value "ERK Code Code: A,"B" can''t be evaluated into type RecordID.');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_Quote_8()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num Code Code "A,B', '92044: "A,B');
        Ev9(O, 'name Code Code "A,B', 'ERK Code Code: "A,B');
        O.Expect('num Code Code "A,B', 'No|||0||Evaluate:The value "92044: "A,B" can''t be evaluated into type RecordID. stmt=err|0|Evaluate:The value "92044: "A,B" can''t be evaluated into type RecordID.');
        O.Expect('name Code Code "A,B', 'No|||0||Evaluate:The value "ERK Code Code: "A,B" can''t be evaluated into type RecordID. stmt=err|0|Evaluate:The value "ERK Code Code: "A,B" can''t be evaluated into type RecordID.');
        O.Verify();
    end;




    [Test]
    procedure RecordId_Format9_Quote_9()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev9(O, 'num Code Integer "A,5', '92034: "A,5');
        Ev9(O, 'name Code Integer "A,5', 'ERK Code Integer: "A,5');
        O.Expect('num Code Integer "A,5', 'No|||0||Evaluate:The value "92034: "A,5" can''t be evaluated into type RecordID. stmt=err|0|Evaluate:The value "92034: "A,5" can''t be evaluated into type RecordID.');
        O.Expect('name Code Integer "A,5', 'No|||0||Evaluate:The value "ERK Code Integer: "A,5" can''t be evaluated into type RecordID. stmt=err|0|Evaluate:The value "ERK Code Integer: "A,5" can''t be evaluated into type RecordID.');
        O.Verify();
    end;



}
