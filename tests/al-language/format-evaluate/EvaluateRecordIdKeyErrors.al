// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-evaluate-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); tables 92010-92050 (EvaluateRecordIdEmptyKeyValues.al)
// Probe: written against BC 27.5, 28.5 and 29.0 (standalone app observed locally on all three); every literal asserted below is what BC produced.
// Facts: Evaluate(RecordId, '<table>: <key>') with a key text the table rejects (wrong type, out of range, too long, too many values) and with an
//   unclosed or stray quote, by table number and by table name: with the result used (result, Format(R), last error code and text) and as a
//   statement (error code and text). For the unclosed quote also asserterror and the frames of this codeunit in the error call stack.
//   Runner issue 10128, sections 3 and 4.
// BC versions: 27, 28, 29

codeunit 92054 "ERK Key Errors"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // The result used: Evaluate's result, Format(R) and the last error code and text it leaves (the last error is cleared first).
    local procedure Used(var O: Codeunit "Probe Observer"; Name: Text; Txt: Text)
    var
        R: RecordId;
        Ok: Boolean;
    begin
        Clear(R);
        ClearLastError();
        Ok := Evaluate(R, Txt);
        O.Observe(Name + ' used', Format(Ok) + '|' + Format(R) + '|' + GetLastErrorCode() + '|' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryStmt(Txt: Text; var R: RecordId)
    begin
        Evaluate(R, Txt);
    end;

    // The statement form (inside a TryFunction): ok and Format(R), or the error code and text.
    local procedure Stmt(var O: Codeunit "Probe Observer"; Name: Text; Txt: Text)
    var
        R: RecordId;
    begin
        Clear(R);
        ClearLastError();
        if TryStmt(Txt, R) then
            O.Observe(Name + ' stmt', 'ok|' + Format(R))
        else
            O.Observe(Name + ' stmt', 'err:' + GetLastErrorCode() + '|' + GetLastErrorText() + '|' + Format(R.TableNo()));
    end;

    // The frames of this codeunit in the last error call stack, each cut before " - " (the app name and version).
    local procedure OwnFrames(): Text
    var
        Stack: Text;
        Frame: Text;
        Result: Text;
        Lf: Text[1];
        Cr: Text[1];
    begin
        Lf[1] := 10;
        Cr[1] := 13;
        Stack := GetLastErrorCallStack().Replace(Cr, '\').Replace(Lf, '\');
        foreach Frame in Stack.Split('\') do
            if StrPos(Frame, '(CodeUnit 92054)') > 0 then begin
                if StrPos(Frame, ' - ') > 0 then
                    Frame := CopyStr(Frame, 1, StrPos(Frame, ' - ') - 1);
                if Result <> '' then
                    Result += ' / ';
                Result += Frame;
            end;
        exit(Result);
    end;

    [Test]
    procedure RecordId_RejectedKey_1()
    var
        O: Codeunit "Probe Observer";
    begin
        Used(O, 'num Integer abc', '92012: abc');
        Stmt(O, 'num Integer abc', '92012: abc');
        Used(O, 'name Integer abc', 'ERK Integer: abc');
        Stmt(O, 'name Integer abc', 'ERK Integer: abc');
        O.Expect('num Integer abc used', 'No||Evaluate|The value "abc" can''t be evaluated into type Integer.');
        O.Expect('num Integer abc stmt', 'err:Evaluate|The value "abc" can''t be evaluated into type Integer.|0');
        O.Expect('name Integer abc used', 'No||Evaluate|The value "abc" can''t be evaluated into type Integer.');
        O.Expect('name Integer abc stmt', 'err:Evaluate|The value "abc" can''t be evaluated into type Integer.|0');
        O.Verify();
    end;

    [Test]
    procedure RecordId_RejectedKey_2()
    var
        O: Codeunit "Probe Observer";
    begin
        Used(O, 'num Integer 1.5', '92012: 1.5');
        Stmt(O, 'num Integer 1.5', '92012: 1.5');
        Used(O, 'name Integer 1.5', 'ERK Integer: 1.5');
        Stmt(O, 'name Integer 1.5', 'ERK Integer: 1.5');
        O.Expect('num Integer 1.5 used', 'No||Evaluate|The value "1.5" can''t be evaluated into type Integer.');
        O.Expect('num Integer 1.5 stmt', 'err:Evaluate|The value "1.5" can''t be evaluated into type Integer.|0');
        O.Expect('name Integer 1.5 used', 'No||Evaluate|The value "1.5" can''t be evaluated into type Integer.');
        O.Expect('name Integer 1.5 stmt', 'err:Evaluate|The value "1.5" can''t be evaluated into type Integer.|0');
        O.Verify();
    end;

    [Test]
    procedure RecordId_RejectedKey_3()
    var
        O: Codeunit "Probe Observer";
    begin
        Used(O, 'num Integer 7a', '92012: 7a');
        Stmt(O, 'num Integer 7a', '92012: 7a');
        Used(O, 'name Integer 7a', 'ERK Integer: 7a');
        Stmt(O, 'name Integer 7a', 'ERK Integer: 7a');
        O.Expect('num Integer 7a used', 'No||Evaluate|The value "7a" can''t be evaluated into type Integer.');
        O.Expect('num Integer 7a stmt', 'err:Evaluate|The value "7a" can''t be evaluated into type Integer.|0');
        O.Expect('name Integer 7a used', 'No||Evaluate|The value "7a" can''t be evaluated into type Integer.');
        O.Expect('name Integer 7a stmt', 'err:Evaluate|The value "7a" can''t be evaluated into type Integer.|0');
        O.Verify();
    end;

    [Test]
    procedure RecordId_RejectedKey_4()
    var
        O: Codeunit "Probe Observer";
    begin
        Used(O, 'num Integer 99999999999', '92012: 99999999999');
        Stmt(O, 'num Integer 99999999999', '92012: 99999999999');
        Used(O, 'name Integer 99999999999', 'ERK Integer: 99999999999');
        Stmt(O, 'name Integer 99999999999', 'ERK Integer: 99999999999');
        O.Expect('num Integer 99999999999 used', 'No||Evaluate|The value "99999999999" can''t be evaluated into type Integer.');
        O.Expect('num Integer 99999999999 stmt', 'err:Evaluate|The value "99999999999" can''t be evaluated into type Integer.|0');
        O.Expect('name Integer 99999999999 used', 'No||Evaluate|The value "99999999999" can''t be evaluated into type Integer.');
        O.Expect('name Integer 99999999999 stmt', 'err:Evaluate|The value "99999999999" can''t be evaluated into type Integer.|0');
        O.Verify();
    end;

    [Test]
    procedure RecordId_RejectedKey_5()
    var
        O: Codeunit "Probe Observer";
    begin
        Used(O, 'num Integer -', '92012: -');
        Stmt(O, 'num Integer -', '92012: -');
        Used(O, 'name Integer -', 'ERK Integer: -');
        Stmt(O, 'name Integer -', 'ERK Integer: -');
        O.Expect('num Integer - used', 'No||Evaluate|The value "-" can''t be evaluated into type Integer.');
        O.Expect('num Integer - stmt', 'err:Evaluate|The value "-" can''t be evaluated into type Integer.|0');
        O.Expect('name Integer - used', 'No||Evaluate|The value "-" can''t be evaluated into type Integer.');
        O.Expect('name Integer - stmt', 'err:Evaluate|The value "-" can''t be evaluated into type Integer.|0');
        O.Verify();
    end;

    [Test]
    procedure RecordId_RejectedKey_6()
    var
        O: Codeunit "Probe Observer";
    begin
        Used(O, 'num BigInteger abc', '92013: abc');
        Stmt(O, 'num BigInteger abc', '92013: abc');
        Used(O, 'name BigInteger abc', 'ERK BigInteger: abc');
        Stmt(O, 'name BigInteger abc', 'ERK BigInteger: abc');
        O.Expect('num BigInteger abc used', 'No||Evaluate|The value "abc" can''t be evaluated into type BigInteger.');
        O.Expect('num BigInteger abc stmt', 'err:Evaluate|The value "abc" can''t be evaluated into type BigInteger.|0');
        O.Expect('name BigInteger abc used', 'No||Evaluate|The value "abc" can''t be evaluated into type BigInteger.');
        O.Expect('name BigInteger abc stmt', 'err:Evaluate|The value "abc" can''t be evaluated into type BigInteger.|0');
        O.Verify();
    end;

    [Test]
    procedure RecordId_RejectedKey_7()
    var
        O: Codeunit "Probe Observer";
    begin
        Used(O, 'num BigInteger 99999999999999999999', '92013: 99999999999999999999');
        Stmt(O, 'num BigInteger 99999999999999999999', '92013: 99999999999999999999');
        Used(O, 'name BigInteger 99999999999999999999', 'ERK BigInteger: 99999999999999999999');
        Stmt(O, 'name BigInteger 99999999999999999999', 'ERK BigInteger: 99999999999999999999');
        O.Expect('num BigInteger 99999999999999999999 used', 'No||Evaluate|The value "99999999999999999999" can''t be evaluated into type BigInteger.');
        O.Expect('num BigInteger 99999999999999999999 stmt', 'err:Evaluate|The value "99999999999999999999" can''t be evaluated into type BigInteger.|0');
        O.Expect('name BigInteger 99999999999999999999 used', 'No||Evaluate|The value "99999999999999999999" can''t be evaluated into type BigInteger.');
        O.Expect('name BigInteger 99999999999999999999 stmt', 'err:Evaluate|The value "99999999999999999999" can''t be evaluated into type BigInteger.|0');
        O.Verify();
    end;

    [Test]
    procedure RecordId_RejectedKey_8()
    var
        O: Codeunit "Probe Observer";
    begin
        Used(O, 'num Decimal abc', '92014: abc');
        Stmt(O, 'num Decimal abc', '92014: abc');
        Used(O, 'name Decimal abc', 'ERK Decimal: abc');
        Stmt(O, 'name Decimal abc', 'ERK Decimal: abc');
        O.Expect('num Decimal abc used', 'No||Evaluate|The value "abc" can''t be evaluated into type Decimal.');
        O.Expect('num Decimal abc stmt', 'err:Evaluate|The value "abc" can''t be evaluated into type Decimal.|0');
        O.Expect('name Decimal abc used', 'No||Evaluate|The value "abc" can''t be evaluated into type Decimal.');
        O.Expect('name Decimal abc stmt', 'err:Evaluate|The value "abc" can''t be evaluated into type Decimal.|0');
        O.Verify();
    end;

    [Test]
    procedure RecordId_RejectedKey_9()
    var
        O: Codeunit "Probe Observer";
    begin
        Used(O, 'num Decimal 1.2.3', '92014: 1.2.3');
        Stmt(O, 'num Decimal 1.2.3', '92014: 1.2.3');
        Used(O, 'name Decimal 1.2.3', 'ERK Decimal: 1.2.3');
        Stmt(O, 'name Decimal 1.2.3', 'ERK Decimal: 1.2.3');
        O.Expect('num Decimal 1.2.3 used', 'No||Evaluate|The value "1.2.3" can''t be evaluated into type Decimal.');
        O.Expect('num Decimal 1.2.3 stmt', 'err:Evaluate|The value "1.2.3" can''t be evaluated into type Decimal.|0');
        O.Expect('name Decimal 1.2.3 used', 'No||Evaluate|The value "1.2.3" can''t be evaluated into type Decimal.');
        O.Expect('name Decimal 1.2.3 stmt', 'err:Evaluate|The value "1.2.3" can''t be evaluated into type Decimal.|0');
        O.Verify();
    end;

    [Test]
    procedure RecordId_RejectedKey_10()
    var
        O: Codeunit "Probe Observer";
    begin
        Used(O, 'num Option Gamma', '92015: Gamma');
        Stmt(O, 'num Option Gamma', '92015: Gamma');
        Used(O, 'name Option Gamma', 'ERK Option: Gamma');
        Stmt(O, 'name Option Gamma', 'ERK Option: Gamma');
        O.Expect('num Option Gamma used', 'No||InvalidOptionString|''Gamma'' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num Option Gamma stmt', 'err:InvalidOptionString|''Gamma'' is not an option. The existing options are: Alpha,Beta|0');
        O.Expect('name Option Gamma used', 'No||InvalidOptionString|''Gamma'' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name Option Gamma stmt', 'err:InvalidOptionString|''Gamma'' is not an option. The existing options are: Alpha,Beta|0');
        O.Verify();
    end;

    [Test]
    procedure RecordId_RejectedKey_11()
    var
        O: Codeunit "Probe Observer";
    begin
        Used(O, 'num Option 1', '92015: 1');
        Stmt(O, 'num Option 1', '92015: 1');
        Used(O, 'name Option 1', 'ERK Option: 1');
        Stmt(O, 'name Option 1', 'ERK Option: 1');
        O.Expect('num Option 1 used', 'Yes|ERK Option: Beta||');
        O.Expect('num Option 1 stmt', 'ok|ERK Option: Beta');
        O.Expect('name Option 1 used', 'Yes|ERK Option: Beta||');
        O.Expect('name Option 1 stmt', 'ok|ERK Option: Beta');
        O.Verify();
    end;

    [Test]
    procedure RecordId_RejectedKey_12()
    var
        O: Codeunit "Probe Observer";
    begin
        Used(O, 'num Option 5', '92015: 5');
        Stmt(O, 'num Option 5', '92015: 5');
        Used(O, 'name Option 5', 'ERK Option: 5');
        Stmt(O, 'name Option 5', 'ERK Option: 5');
        O.Expect('num Option 5 used', 'Yes|ERK Option: 5||');
        O.Expect('num Option 5 stmt', 'ok|ERK Option: 5');
        O.Expect('name Option 5 used', 'Yes|ERK Option: 5||');
        O.Expect('name Option 5 stmt', 'ok|ERK Option: 5');
        O.Verify();
    end;

    [Test]
    procedure RecordId_RejectedKey_13()
    var
        O: Codeunit "Probe Observer";
    begin
        Used(O, 'num Option beta', '92015: beta');
        Stmt(O, 'num Option beta', '92015: beta');
        Used(O, 'name Option beta', 'ERK Option: beta');
        Stmt(O, 'name Option beta', 'ERK Option: beta');
        O.Expect('num Option beta used', 'Yes|ERK Option: Beta||');
        O.Expect('num Option beta stmt', 'ok|ERK Option: Beta');
        O.Expect('name Option beta used', 'Yes|ERK Option: Beta||');
        O.Expect('name Option beta stmt', 'ok|ERK Option: Beta');
        O.Verify();
    end;

    [Test]
    procedure RecordId_RejectedKey_14()
    var
        O: Codeunit "Probe Observer";
    begin
        Used(O, 'num Enum Gamma', '92016: Gamma');
        Stmt(O, 'num Enum Gamma', '92016: Gamma');
        Used(O, 'name Enum Gamma', 'ERK Enum: Gamma');
        Stmt(O, 'name Enum Gamma', 'ERK Enum: Gamma');
        O.Expect('num Enum Gamma used', 'No||InvalidOptionString|''Gamma'' is not an option. The existing options are: Alpha,Beta');
        O.Expect('num Enum Gamma stmt', 'err:InvalidOptionString|''Gamma'' is not an option. The existing options are: Alpha,Beta|0');
        O.Expect('name Enum Gamma used', 'No||InvalidOptionString|''Gamma'' is not an option. The existing options are: Alpha,Beta');
        O.Expect('name Enum Gamma stmt', 'err:InvalidOptionString|''Gamma'' is not an option. The existing options are: Alpha,Beta|0');
        O.Verify();
    end;

    [Test]
    procedure RecordId_RejectedKey_15()
    var
        O: Codeunit "Probe Observer";
    begin
        Used(O, 'num Enum 1', '92016: 1');
        Stmt(O, 'num Enum 1', '92016: 1');
        Used(O, 'name Enum 1', 'ERK Enum: 1');
        Stmt(O, 'name Enum 1', 'ERK Enum: 1');
        O.Expect('num Enum 1 used', 'Yes|ERK Enum: Beta||');
        O.Expect('num Enum 1 stmt', 'ok|ERK Enum: Beta');
        O.Expect('name Enum 1 used', 'Yes|ERK Enum: Beta||');
        O.Expect('name Enum 1 stmt', 'ok|ERK Enum: Beta');
        O.Verify();
    end;

    [Test]
    procedure RecordId_RejectedKey_16()
    var
        O: Codeunit "Probe Observer";
    begin
        Used(O, 'num Enum 5', '92016: 5');
        Stmt(O, 'num Enum 5', '92016: 5');
        Used(O, 'name Enum 5', 'ERK Enum: 5');
        Stmt(O, 'name Enum 5', 'ERK Enum: 5');
        O.Expect('num Enum 5 used', 'Yes|ERK Enum: 5||');
        O.Expect('num Enum 5 stmt', 'ok|ERK Enum: 5');
        O.Expect('name Enum 5 used', 'Yes|ERK Enum: 5||');
        O.Expect('name Enum 5 stmt', 'ok|ERK Enum: 5');
        O.Verify();
    end;

    [Test]
    procedure RecordId_RejectedKey_17()
    var
        O: Codeunit "Probe Observer";
    begin
        Used(O, 'num Boolean maybe', '92017: maybe');
        Stmt(O, 'num Boolean maybe', '92017: maybe');
        Used(O, 'name Boolean maybe', 'ERK Boolean: maybe');
        Stmt(O, 'name Boolean maybe', 'ERK Boolean: maybe');
        O.Expect('num Boolean maybe used', 'No||Evaluate|The value "maybe" can''t be evaluated into type Boolean.');
        O.Expect('num Boolean maybe stmt', 'err:Evaluate|The value "maybe" can''t be evaluated into type Boolean.|0');
        O.Expect('name Boolean maybe used', 'No||Evaluate|The value "maybe" can''t be evaluated into type Boolean.');
        O.Expect('name Boolean maybe stmt', 'err:Evaluate|The value "maybe" can''t be evaluated into type Boolean.|0');
        O.Verify();
    end;

    [Test]
    procedure RecordId_RejectedKey_18()
    var
        O: Codeunit "Probe Observer";
    begin
        Used(O, 'num Boolean 1', '92017: 1');
        Stmt(O, 'num Boolean 1', '92017: 1');
        Used(O, 'name Boolean 1', 'ERK Boolean: 1');
        Stmt(O, 'name Boolean 1', 'ERK Boolean: 1');
        O.Expect('num Boolean 1 used', 'Yes|ERK Boolean: Yes||');
        O.Expect('num Boolean 1 stmt', 'ok|ERK Boolean: Yes');
        O.Expect('name Boolean 1 used', 'Yes|ERK Boolean: Yes||');
        O.Expect('name Boolean 1 stmt', 'ok|ERK Boolean: Yes');
        O.Verify();
    end;

    [Test]
    procedure RecordId_RejectedKey_19()
    var
        O: Codeunit "Probe Observer";
    begin
        Used(O, 'num Boolean true', '92017: true');
        Stmt(O, 'num Boolean true', '92017: true');
        Used(O, 'name Boolean true', 'ERK Boolean: true');
        Stmt(O, 'name Boolean true', 'ERK Boolean: true');
        O.Expect('num Boolean true used', 'Yes|ERK Boolean: Yes||');
        O.Expect('num Boolean true stmt', 'ok|ERK Boolean: Yes');
        O.Expect('name Boolean true used', 'Yes|ERK Boolean: Yes||');
        O.Expect('name Boolean true stmt', 'ok|ERK Boolean: Yes');
        O.Verify();
    end;

    [Test]
    procedure RecordId_RejectedKey_20()
    var
        O: Codeunit "Probe Observer";
    begin
        Used(O, 'num Date abc', '92018: abc');
        Stmt(O, 'num Date abc', '92018: abc');
        Used(O, 'name Date abc', 'ERK Date: abc');
        Stmt(O, 'name Date abc', 'ERK Date: abc');
        O.Expect('num Date abc used', 'No||Evaluate|The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('num Date abc stmt', 'err:Evaluate|The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|0');
        O.Expect('name Date abc used', 'No||Evaluate|The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('name Date abc stmt', 'err:Evaluate|The format of the Date ''abc'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|0');
        O.Verify();
    end;

    [Test]
    procedure RecordId_RejectedKey_21()
    var
        O: Codeunit "Probe Observer";
    begin
        Used(O, 'num Date 13/45/24', '92018: 13/45/24');
        Stmt(O, 'num Date 13/45/24', '92018: 13/45/24');
        Used(O, 'name Date 13/45/24', 'ERK Date: 13/45/24');
        Stmt(O, 'name Date 13/45/24', 'ERK Date: 13/45/24');
        O.Expect('num Date 13/45/24 used', 'No||Evaluate|The format of the Date ''13/45/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('num Date 13/45/24 stmt', 'err:Evaluate|The format of the Date ''13/45/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|0');
        O.Expect('name Date 13/45/24 used', 'No||Evaluate|The format of the Date ''13/45/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        O.Expect('name Date 13/45/24 stmt', 'err:Evaluate|The format of the Date ''13/45/24'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|0');
        O.Verify();
    end;

    [Test]
    procedure RecordId_RejectedKey_22()
    var
        O: Codeunit "Probe Observer";
    begin
        Used(O, 'num Time abc', '92019: abc');
        Stmt(O, 'num Time abc', '92019: abc');
        Used(O, 'name Time abc', 'ERK Time: abc');
        Stmt(O, 'name Time abc', 'ERK Time: abc');
        O.Expect('num Time abc used', 'No||Evaluate|The value "abc" can''t be evaluated into type Time.');
        O.Expect('num Time abc stmt', 'err:Evaluate|The value "abc" can''t be evaluated into type Time.|0');
        O.Expect('name Time abc used', 'No||Evaluate|The value "abc" can''t be evaluated into type Time.');
        O.Expect('name Time abc stmt', 'err:Evaluate|The value "abc" can''t be evaluated into type Time.|0');
        O.Verify();
    end;

    [Test]
    procedure RecordId_RejectedKey_23()
    var
        O: Codeunit "Probe Observer";
    begin
        Used(O, 'num Time 25:00:00', '92019: 25:00:00');
        Stmt(O, 'num Time 25:00:00', '92019: 25:00:00');
        Used(O, 'name Time 25:00:00', 'ERK Time: 25:00:00');
        Stmt(O, 'name Time 25:00:00', 'ERK Time: 25:00:00');
        O.Expect('num Time 25:00:00 used', 'No||Evaluate|The value "25:00:00" can''t be evaluated into type Time.');
        O.Expect('num Time 25:00:00 stmt', 'err:Evaluate|The value "25:00:00" can''t be evaluated into type Time.|0');
        O.Expect('name Time 25:00:00 used', 'No||Evaluate|The value "25:00:00" can''t be evaluated into type Time.');
        O.Expect('name Time 25:00:00 stmt', 'err:Evaluate|The value "25:00:00" can''t be evaluated into type Time.|0');
        O.Verify();
    end;

    [Test]
    procedure RecordId_RejectedKey_24()
    var
        O: Codeunit "Probe Observer";
    begin
        Used(O, 'num DateTime abc', '92020: abc');
        Stmt(O, 'num DateTime abc', '92020: abc');
        Used(O, 'name DateTime abc', 'ERK DateTime: abc');
        Stmt(O, 'name DateTime abc', 'ERK DateTime: abc');
        O.Expect('num DateTime abc used', 'No||Evaluate|The value "abc" can''t be evaluated into type DateTime.');
        O.Expect('num DateTime abc stmt', 'err:Evaluate|The value "abc" can''t be evaluated into type DateTime.|0');
        O.Expect('name DateTime abc used', 'No||Evaluate|The value "abc" can''t be evaluated into type DateTime.');
        O.Expect('name DateTime abc stmt', 'err:Evaluate|The value "abc" can''t be evaluated into type DateTime.|0');
        O.Verify();
    end;

    [Test]
    procedure RecordId_RejectedKey_25()
    var
        O: Codeunit "Probe Observer";
    begin
        Used(O, 'num Guid abc', '92021: abc');
        Stmt(O, 'num Guid abc', '92021: abc');
        Used(O, 'name Guid abc', 'ERK Guid: abc');
        Stmt(O, 'name Guid abc', 'ERK Guid: abc');
        O.Expect('num Guid abc used', 'No||InvalidGuidFormat|Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('num Guid abc stmt', 'err:InvalidGuidFormat|Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|0');
        O.Expect('name Guid abc used', 'No||InvalidGuidFormat|Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('name Guid abc stmt', 'err:InvalidGuidFormat|Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|0');
        O.Verify();
    end;

    [Test]
    procedure RecordId_RejectedKey_26()
    var
        O: Codeunit "Probe Observer";
    begin
        Used(O, 'num Guid {6B1F3C2E}', '92021: {6B1F3C2E}');
        Stmt(O, 'num Guid {6B1F3C2E}', '92021: {6B1F3C2E}');
        Used(O, 'name Guid {6B1F3C2E}', 'ERK Guid: {6B1F3C2E}');
        Stmt(O, 'name Guid {6B1F3C2E}', 'ERK Guid: {6B1F3C2E}');
        O.Expect('num Guid {6B1F3C2E} used', 'No||InvalidGuidFormat|Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('num Guid {6B1F3C2E} stmt', 'err:InvalidGuidFormat|Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|0');
        O.Expect('name Guid {6B1F3C2E} used', 'No||InvalidGuidFormat|Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        O.Expect('name Guid {6B1F3C2E} stmt', 'err:InvalidGuidFormat|Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|0');
        O.Verify();
    end;

    [Test]
    procedure RecordId_RejectedKey_27()
    var
        O: Codeunit "Probe Observer";
    begin
        Used(O, 'num Code 21 chars', '92010: ABCDEFGHIJKLMNOPQRSTU');
        Stmt(O, 'num Code 21 chars', '92010: ABCDEFGHIJKLMNOPQRSTU');
        Used(O, 'name Code 21 chars', 'ERK Code: ABCDEFGHIJKLMNOPQRSTU');
        Stmt(O, 'name Code 21 chars', 'ERK Code: ABCDEFGHIJKLMNOPQRSTU');
        O.Expect('num Code 21 chars used', 'No||StringLengthExceeded|The length of the string is 21, but it must be less than or equal to 20 characters. Value: ABCDEFGHIJKLMNOPQRSTU');
        O.Expect('num Code 21 chars stmt', 'err:StringLengthExceeded|The length of the string is 21, but it must be less than or equal to 20 characters. Value: ABCDEFGHIJKLMNOPQRSTU|0');
        O.Expect('name Code 21 chars used', 'No||StringLengthExceeded|The length of the string is 21, but it must be less than or equal to 20 characters. Value: ABCDEFGHIJKLMNOPQRSTU');
        O.Expect('name Code 21 chars stmt', 'err:StringLengthExceeded|The length of the string is 21, but it must be less than or equal to 20 characters. Value: ABCDEFGHIJKLMNOPQRSTU|0');
        O.Verify();
    end;

    [Test]
    procedure RecordId_RejectedKey_28()
    var
        O: Codeunit "Probe Observer";
    begin
        Used(O, 'num Text 31 chars', '92011: abcdefghijklmnopqrstuvwxyz01234');
        Stmt(O, 'num Text 31 chars', '92011: abcdefghijklmnopqrstuvwxyz01234');
        Used(O, 'name Text 31 chars', 'ERK Text: abcdefghijklmnopqrstuvwxyz01234');
        Stmt(O, 'name Text 31 chars', 'ERK Text: abcdefghijklmnopqrstuvwxyz01234');
        O.Expect('num Text 31 chars used', 'No||StringLengthExceeded|The length of the string is 31, but it must be less than or equal to 30 characters. Value: abcdefghijklmnopqrstuvwxyz01234');
        O.Expect('num Text 31 chars stmt', 'err:StringLengthExceeded|The length of the string is 31, but it must be less than or equal to 30 characters. Value: abcdefghijklmnopqrstuvwxyz01234|0');
        O.Expect('name Text 31 chars used', 'No||StringLengthExceeded|The length of the string is 31, but it must be less than or equal to 30 characters. Value: abcdefghijklmnopqrstuvwxyz01234');
        O.Expect('name Text 31 chars stmt', 'err:StringLengthExceeded|The length of the string is 31, but it must be less than or equal to 30 characters. Value: abcdefghijklmnopqrstuvwxyz01234|0');
        O.Verify();
    end;

    [Test]
    procedure RecordId_RejectedKey_29()
    var
        O: Codeunit "Probe Observer";
    begin
        Used(O, 'num Code Integer A,x', '92034: A,x');
        Stmt(O, 'num Code Integer A,x', '92034: A,x');
        Used(O, 'name Code Integer A,x', 'ERK Code Integer: A,x');
        Stmt(O, 'name Code Integer A,x', 'ERK Code Integer: A,x');
        O.Expect('num Code Integer A,x used', 'No||Evaluate|The value "x" can''t be evaluated into type Integer.');
        O.Expect('num Code Integer A,x stmt', 'err:Evaluate|The value "x" can''t be evaluated into type Integer.|0');
        O.Expect('name Code Integer A,x used', 'No||Evaluate|The value "x" can''t be evaluated into type Integer.');
        O.Expect('name Code Integer A,x stmt', 'err:Evaluate|The value "x" can''t be evaluated into type Integer.|0');
        O.Verify();
    end;

    [Test]
    procedure RecordId_RejectedKey_30()
    var
        O: Codeunit "Probe Observer";
    begin
        Used(O, 'num Code Integer A,5,6', '92034: A,5,6');
        Stmt(O, 'num Code Integer A,5,6', '92034: A,5,6');
        Used(O, 'name Code Integer A,5,6', 'ERK Code Integer: A,5,6');
        Stmt(O, 'name Code Integer A,5,6', 'ERK Code Integer: A,5,6');
        O.Expect('num Code Integer A,5,6 used', 'No||Evaluate|The value "92034: A,5,6" can''t be evaluated into type RecordID.');
        O.Expect('num Code Integer A,5,6 stmt', 'err:Evaluate|The value "92034: A,5,6" can''t be evaluated into type RecordID.|0');
        O.Expect('name Code Integer A,5,6 used', 'No||Evaluate|The value "ERK Code Integer: A,5,6" can''t be evaluated into type RecordID.');
        O.Expect('name Code Integer A,5,6 stmt', 'err:Evaluate|The value "ERK Code Integer: A,5,6" can''t be evaluated into type RecordID.|0');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Quote_1()
    var
        O: Codeunit "Probe Observer";
    begin
        Used(O, 'num Code "A', '92010: "A');
        Stmt(O, 'num Code "A', '92010: "A');
        Used(O, 'name Code "A', 'ERK Code: "A');
        Stmt(O, 'name Code "A', 'ERK Code: "A');
        O.Expect('num Code "A used', 'No||Evaluate|The value "92010: "A" can''t be evaluated into type RecordID.');
        O.Expect('num Code "A stmt', 'err:Evaluate|The value "92010: "A" can''t be evaluated into type RecordID.|0');
        O.Expect('name Code "A used', 'No||Evaluate|The value "ERK Code: "A" can''t be evaluated into type RecordID.');
        O.Expect('name Code "A stmt', 'err:Evaluate|The value "ERK Code: "A" can''t be evaluated into type RecordID.|0');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Quote_2()
    var
        O: Codeunit "Probe Observer";
    begin
        Used(O, 'num Code A"B', '92010: A"B');
        Stmt(O, 'num Code A"B', '92010: A"B');
        Used(O, 'name Code A"B', 'ERK Code: A"B');
        Stmt(O, 'name Code A"B', 'ERK Code: A"B');
        O.Expect('num Code A"B used', 'Yes|ERK Code: A"B||');
        O.Expect('num Code A"B stmt', 'ok|ERK Code: A"B');
        O.Expect('name Code A"B used', 'Yes|ERK Code: A"B||');
        O.Expect('name Code A"B stmt', 'ok|ERK Code: A"B');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Quote_3()
    var
        O: Codeunit "Probe Observer";
    begin
        Used(O, 'num Code "A"B', '92010: "A"B');
        Stmt(O, 'num Code "A"B', '92010: "A"B');
        Used(O, 'name Code "A"B', 'ERK Code: "A"B');
        Stmt(O, 'name Code "A"B', 'ERK Code: "A"B');
        O.Expect('num Code "A"B used', 'No||Evaluate|The value "92010: "A"B" can''t be evaluated into type RecordID.');
        O.Expect('num Code "A"B stmt', 'err:Evaluate|The value "92010: "A"B" can''t be evaluated into type RecordID.|0');
        O.Expect('name Code "A"B used', 'No||Evaluate|The value "ERK Code: "A"B" can''t be evaluated into type RecordID.');
        O.Expect('name Code "A"B stmt', 'err:Evaluate|The value "ERK Code: "A"B" can''t be evaluated into type RecordID.|0');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Quote_4()
    var
        O: Codeunit "Probe Observer";
    begin
        Used(O, 'num Code "', '92010: "');
        Stmt(O, 'num Code "', '92010: "');
        Used(O, 'name Code "', 'ERK Code: "');
        Stmt(O, 'name Code "', 'ERK Code: "');
        O.Expect('num Code " used', 'No||Evaluate|The value "92010: "" can''t be evaluated into type RecordID.');
        O.Expect('num Code " stmt', 'err:Evaluate|The value "92010: "" can''t be evaluated into type RecordID.|0');
        O.Expect('name Code " used', 'No||Evaluate|The value "ERK Code: "" can''t be evaluated into type RecordID.');
        O.Expect('name Code " stmt', 'err:Evaluate|The value "ERK Code: "" can''t be evaluated into type RecordID.|0');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Quote_5()
    var
        O: Codeunit "Probe Observer";
    begin
        Used(O, 'num Code "A""', '92010: "A""');
        Stmt(O, 'num Code "A""', '92010: "A""');
        Used(O, 'name Code "A""', 'ERK Code: "A""');
        Stmt(O, 'name Code "A""', 'ERK Code: "A""');
        O.Expect('num Code "A"" used', 'No||Evaluate|The value "92010: "A""" can''t be evaluated into type RecordID.');
        O.Expect('num Code "A"" stmt', 'err:Evaluate|The value "92010: "A""" can''t be evaluated into type RecordID.|0');
        O.Expect('name Code "A"" used', 'No||Evaluate|The value "ERK Code: "A""" can''t be evaluated into type RecordID.');
        O.Expect('name Code "A"" stmt', 'err:Evaluate|The value "ERK Code: "A""" can''t be evaluated into type RecordID.|0');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Quote_6()
    var
        O: Codeunit "Probe Observer";
    begin
        Used(O, 'num Integer "5', '92012: "5');
        Stmt(O, 'num Integer "5', '92012: "5');
        Used(O, 'name Integer "5', 'ERK Integer: "5');
        Stmt(O, 'name Integer "5', 'ERK Integer: "5');
        O.Expect('num Integer "5 used', 'No||Evaluate|The value "92012: "5" can''t be evaluated into type RecordID.');
        O.Expect('num Integer "5 stmt', 'err:Evaluate|The value "92012: "5" can''t be evaluated into type RecordID.|0');
        O.Expect('name Integer "5 used', 'No||Evaluate|The value "ERK Integer: "5" can''t be evaluated into type RecordID.');
        O.Expect('name Integer "5 stmt', 'err:Evaluate|The value "ERK Integer: "5" can''t be evaluated into type RecordID.|0');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Quote_7()
    var
        O: Codeunit "Probe Observer";
    begin
        Used(O, 'num Code Code A,"B', '92044: A,"B');
        Stmt(O, 'num Code Code A,"B', '92044: A,"B');
        Used(O, 'name Code Code A,"B', 'ERK Code Code: A,"B');
        Stmt(O, 'name Code Code A,"B', 'ERK Code Code: A,"B');
        O.Expect('num Code Code A,"B used', 'No||Evaluate|The value "92044: A,"B" can''t be evaluated into type RecordID.');
        O.Expect('num Code Code A,"B stmt', 'err:Evaluate|The value "92044: A,"B" can''t be evaluated into type RecordID.|0');
        O.Expect('name Code Code A,"B used', 'No||Evaluate|The value "ERK Code Code: A,"B" can''t be evaluated into type RecordID.');
        O.Expect('name Code Code A,"B stmt', 'err:Evaluate|The value "ERK Code Code: A,"B" can''t be evaluated into type RecordID.|0');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Quote_8()
    var
        O: Codeunit "Probe Observer";
    begin
        Used(O, 'num Code Code "A,B', '92044: "A,B');
        Stmt(O, 'num Code Code "A,B', '92044: "A,B');
        Used(O, 'name Code Code "A,B', 'ERK Code Code: "A,B');
        Stmt(O, 'name Code Code "A,B', 'ERK Code Code: "A,B');
        O.Expect('num Code Code "A,B used', 'No||Evaluate|The value "92044: "A,B" can''t be evaluated into type RecordID.');
        O.Expect('num Code Code "A,B stmt', 'err:Evaluate|The value "92044: "A,B" can''t be evaluated into type RecordID.|0');
        O.Expect('name Code Code "A,B used', 'No||Evaluate|The value "ERK Code Code: "A,B" can''t be evaluated into type RecordID.');
        O.Expect('name Code Code "A,B stmt', 'err:Evaluate|The value "ERK Code Code: "A,B" can''t be evaluated into type RecordID.|0');
        O.Verify();
    end;

    [Test]
    procedure RecordId_Quote_9()
    var
        O: Codeunit "Probe Observer";
    begin
        Used(O, 'num Code Integer "A,5', '92034: "A,5');
        Stmt(O, 'num Code Integer "A,5', '92034: "A,5');
        Used(O, 'name Code Integer "A,5', 'ERK Code Integer: "A,5');
        Stmt(O, 'name Code Integer "A,5', 'ERK Code Integer: "A,5');
        O.Expect('num Code Integer "A,5 used', 'No||Evaluate|The value "92034: "A,5" can''t be evaluated into type RecordID.');
        O.Expect('num Code Integer "A,5 stmt', 'err:Evaluate|The value "92034: "A,5" can''t be evaluated into type RecordID.|0');
        O.Expect('name Code Integer "A,5 used', 'No||Evaluate|The value "ERK Code Integer: "A,5" can''t be evaluated into type RecordID.');
        O.Expect('name Code Integer "A,5 stmt', 'err:Evaluate|The value "ERK Code Integer: "A,5" can''t be evaluated into type RecordID.|0');
        O.Verify();
    end;

    [Test]
    procedure RecordId_UnclosedQuote_Number_AssertError()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
    begin
        ClearLastError();
        asserterror Evaluate(R, '92010: "A');
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
        O.Observe('own frames', OwnFrames());
        O.Observe('R after', Format(R.TableNo()));
        O.Expect('code', 'Evaluate');
        O.Expect('text', 'The value "92010: "A" can''t be evaluated into type RecordID.');
        O.Expect('own frames', '"ERK Key Errors"(CodeUnit 92054).RecordId_UnclosedQuote_Number_AssertError line 6');
        O.Expect('R after', '0');
        O.Verify();
    end;

    [Test]
    procedure RecordId_UnclosedQuote_Name_AssertError()
    var
        O: Codeunit "Probe Observer";
        R: RecordId;
    begin
        ClearLastError();
        asserterror Evaluate(R, 'ERK Code: "A');
        O.Observe('code', GetLastErrorCode());
        O.Observe('text', GetLastErrorText());
        O.Observe('own frames', OwnFrames());
        O.Observe('R after', Format(R.TableNo()));
        O.Expect('code', 'Evaluate');
        O.Expect('text', 'The value "ERK Code: "A" can''t be evaluated into type RecordID.');
        O.Expect('own frames', '"ERK Key Errors"(CodeUnit 92054).RecordId_UnclosedQuote_Name_AssertError line 6');
        O.Expect('R after', '0');
        O.Verify();
    end;
}
