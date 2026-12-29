// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-evaluate-method
// Scope: in-scope
// Fixtures used: Assert (60021), table 62010 "Eval Fmt Num Row", enum 62010 "Eval Fmt Num Enum".
// Probe: Evaluate(Variable, Text, Number) with format numbers 1 and 2, measured on BC 28.5 beside 0 and 9. Every literal asserted
//   below is what that run produced; other BC versions are checked by the corpus CI.
// Facts: format numbers 1 and 2 give the same return value, variable and statement error as format number 0, for every type and text
//   here. One exception: a Duration with format number 2 rejects the word text ('2 hours') and reads the text Format(x, 0, 2) writes,
//   which format numbers 0 and 1 reject. Every variable starts with a value that is not the default.
// Culture: session language 1033, set by each test and restored.
// Not measured: other session languages; format numbers 3 to 8 and above 9; format number 0 is not asserted here; the Date texts
//   't' and 'w' and the Time text 't' (they depend on the current day and time).
// BC versions: 28.5 measured (27 and 29 by CI)

codeunit 62010 "Eval Format Numbers"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        SavedLanguage: Integer;

    [Test]
    procedure IntegerFormat1SameAsFormat0()
    begin
        CheckInteger(1);
    end;

    [Test]
    procedure IntegerFormat2SameAsFormat0()
    begin
        CheckInteger(2);
    end;

    [Test]
    procedure BigIntegerFormat1SameAsFormat0()
    begin
        CheckBigInteger(1);
    end;

    [Test]
    procedure BigIntegerFormat2SameAsFormat0()
    begin
        CheckBigInteger(2);
    end;

    [Test]
    procedure DecimalFormat1SameAsFormat0()
    begin
        CheckDecimal(1);
    end;

    [Test]
    procedure DecimalFormat2SameAsFormat0()
    begin
        CheckDecimal(2);
    end;

    [Test]
    procedure BooleanFormat1SameAsFormat0()
    begin
        CheckBoolean(1);
    end;

    [Test]
    procedure BooleanFormat2SameAsFormat0()
    begin
        CheckBoolean(2);
    end;

    [Test]
    procedure DateFormat1SameAsFormat0()
    begin
        CheckDate(1);
    end;

    [Test]
    procedure DateFormat2SameAsFormat0()
    begin
        CheckDate(2);
    end;

    [Test]
    procedure TimeFormat1SameAsFormat0()
    begin
        CheckTime(1);
    end;

    [Test]
    procedure TimeFormat2SameAsFormat0()
    begin
        CheckTime(2);
    end;

    [Test]
    procedure DateTimeFormat1SameAsFormat0()
    begin
        CheckDateTime(1);
    end;

    [Test]
    procedure DateTimeFormat2SameAsFormat0()
    begin
        CheckDateTime(2);
    end;

    [Test]
    procedure DurationFormat1SameAsFormat0()
    begin
        BeginLanguage();
        Dur(1, '1 day 2 hours 3 minutes 4 seconds 5 milliseconds', true, '93784005');
        Dur(1, '1 0 2 3 3 5 4 7 5 9', false, '7');
        Dur(1, 'P1DT2H3M4.005S', false, '7');
        Dur(1, '2 hours', true, '7200000');
        Dur(1, '2h', true, '7200000');
        Dur(1, '1d 2h', true, '93600000');
        Dur(1, '5000', true, '18000000000');
        Dur(1, '-5000', true, '-18000000000');
        Dur(1, '1,5', false, '7');
        Dur(1, 'Name', false, '7');
        Dur(1, '', true, '0');
        Dur(1, '-1 minute 1 second', true, '-61000');
        Dur(1, '-1 4 1 6', false, '7');
        Dur(1, '-P0DT0H1M1.0S', false, '7');
        Dur(1, '90 minutes', true, '5400000');
        Dur(1, '5 seconds', true, '5000');
        Dur(1, '1 hour', true, '3600000');
        Dur(1, '3 days', true, '259200000');
        Dur(1, '2 HOURS', true, '7200000');
        Dur(1, '1 day 2 hours', true, '93600000');
        Dur(1, '100 milliseconds', true, '100');
        Dur(1, '1:30', false, '7');
        Dur(1, '1.5', true, '5400000');
        CheckDurationError(1);
        EndLanguage();
    end;

    [Test]
    procedure DurationFormat2ReadsItsOwnText()
    begin
        BeginLanguage();
        Dur(2, '1 day 2 hours 3 minutes 4 seconds 5 milliseconds', false, '7');
        Dur(2, '1 0 2 3 3 5 4 7 5 9', true, '93784005');
        Dur(2, 'P1DT2H3M4.005S', false, '7');
        Dur(2, '2 hours', false, '7');
        Dur(2, '2h', false, '7');
        Dur(2, '1d 2h', false, '7');
        Dur(2, '5000', true, '18000000000');
        Dur(2, '-5000', true, '-18000000000');
        Dur(2, '1,5', false, '7');
        Dur(2, 'Name', false, '7');
        Dur(2, '', true, '0');
        Dur(2, '-1 minute 1 second', false, '7');
        Dur(2, '-1 4 1 6', true, '-61000');
        Dur(2, '-P0DT0H1M1.0S', false, '7');
        Dur(2, '90 minutes', false, '7');
        Dur(2, '5 seconds', false, '7');
        Dur(2, '1 hour', false, '7');
        Dur(2, '3 days', false, '7');
        Dur(2, '2 HOURS', false, '7');
        Dur(2, '1 day 2 hours', false, '7');
        Dur(2, '100 milliseconds', false, '7');
        Dur(2, '1:30', false, '7');
        Dur(2, '1.5', true, '5400000');
        CheckDurationError(2);
        EndLanguage();
    end;

    [Test]
    procedure OptionFormat1SameAsFormat0()
    begin
        CheckOption(1);
    end;

    [Test]
    procedure OptionFormat2SameAsFormat0()
    begin
        CheckOption(2);
    end;

    [Test]
    procedure EnumFormat1SameAsFormat0()
    begin
        CheckEnum(1);
    end;

    [Test]
    procedure EnumFormat2SameAsFormat0()
    begin
        CheckEnum(2);
    end;

    [Test]
    procedure GuidFormat1SameAsFormat0()
    begin
        CheckGuid(1);
    end;

    [Test]
    procedure GuidFormat2SameAsFormat0()
    begin
        CheckGuid(2);
    end;

    [Test]
    procedure DateFormulaFormat1SameAsFormat0()
    begin
        CheckDateFormula(1);
    end;

    [Test]
    procedure DateFormulaFormat2SameAsFormat0()
    begin
        CheckDateFormula(2);
    end;

    [Test]
    procedure CodeFormat1SameAsFormat0()
    begin
        CheckCode(1);
    end;

    [Test]
    procedure CodeFormat2SameAsFormat0()
    begin
        CheckCode(2);
    end;

    [Test]
    procedure TextFormat1SameAsFormat0()
    begin
        CheckText(1);
    end;

    [Test]
    procedure TextFormat2SameAsFormat0()
    begin
        CheckText(2);
    end;

    [Test]
    procedure RecordIdFormat1SameAsFormat0()
    begin
        CheckRecordId(1);
    end;

    [Test]
    procedure RecordIdFormat2SameAsFormat0()
    begin
        CheckRecordId(2);
    end;

    [Test]
    procedure CharFormat1SameAsFormat0()
    begin
        CheckChar(1);
    end;

    [Test]
    procedure CharFormat2SameAsFormat0()
    begin
        CheckChar(2);
    end;

    [Test]
    procedure ByteFormat1SameAsFormat0()
    begin
        CheckByte(1);
    end;

    [Test]
    procedure ByteFormat2SameAsFormat0()
    begin
        CheckByte(2);
    end;

    local procedure BeginLanguage()
    begin
        SavedLanguage := GlobalLanguage();
        GlobalLanguage(1033);
    end;

    local procedure EndLanguage()
    begin
        GlobalLanguage(SavedLanguage);
    end;

    local procedure Check(F: Integer; Txt: Text; ExpectedOk: Boolean; Expected: Text; ActualOk: Boolean; Actual: Text)
    begin
        Assert.AreEqual(ExpectedOk, ActualOk, StrSubstNo('Return value of Evaluate of [%1] with format number %2', Txt, F));
        Assert.AreEqual(Expected, Actual, StrSubstNo('Variable after Evaluate of [%1] with format number %2', Txt, F));
    end;

    local procedure CheckError(F: Integer; Txt: Text; Succeeded: Boolean; ExpectedCode: Text; ExpectedText: Text)
    begin
        Assert.IsFalse(Succeeded, StrSubstNo('Evaluate statement of [%1] with format number %2 must fail', Txt, F));
        Assert.AreEqual(ExpectedCode, GetLastErrorCode(), StrSubstNo('Error code for [%1] with format number %2', Txt, F));
        Assert.AreEqual(ExpectedText, GetLastErrorText(), StrSubstNo('Error text for [%1] with format number %2', Txt, F));
        ClearLastError();
    end;

    // Integer

    local procedure CheckInteger(F: Integer)
    begin
        BeginLanguage();
        Int(F, '1234567', true, '1234567');
        Int(F, '18', true, '18');
        Int(F, '-18', true, '-18');
        Int(F, '+18', true, '18');
        Int(F, '18-', true, '-18');
        Int(F, ' 18 ', true, '18');
        Int(F, '1,000', true, '1000');
        Int(F, '1.000', true, '1');
        Int(F, '1 000', false, '7');
        Int(F, '1.5', false, '7');
        Int(F, '(18)', true, '-18');
        Int(F, 'Name', false, '7');
        Int(F, '', false, '7');
        Int(F, '-1234567', true, '-1234567');
        Int(F, '<18>', false, '7');
        Int(F, '2147483648', false, '7');
        CheckError(F, 'Name', TryInt(F), 'Evaluate', 'The value "Name" can''t be evaluated into type Integer.');
        EndLanguage();
    end;

    local procedure Int(F: Integer; Txt: Text; ExpectedOk: Boolean; Expected: Text)
    var
        V: Integer;
        Ok: Boolean;
    begin
        V := 7;
        Ok := Evaluate(V, Txt, F);
        Check(F, Txt, ExpectedOk, Expected, Ok, Format(V, 0, 9));
    end;

    [TryFunction]
    local procedure TryInt(F: Integer)
    var
        V: Integer;
    begin
        Evaluate(V, 'Name', F);
    end;

    // BigInteger

    local procedure CheckBigInteger(F: Integer)
    begin
        BeginLanguage();
        Big(F, '-12345678901', true, '-12345678901');
        Big(F, '18', true, '18');
        Big(F, '18-', true, '-18');
        Big(F, '1,000', true, '1000');
        Big(F, '1.000', true, '1');
        Big(F, '1.5', false, '7');
        Big(F, 'Name', false, '7');
        Big(F, '', false, '7');
        CheckError(F, 'Name', TryBig(F), 'Evaluate', 'The value "Name" can''t be evaluated into type BigInteger.');
        EndLanguage();
    end;

    local procedure Big(F: Integer; Txt: Text; ExpectedOk: Boolean; Expected: Text)
    var
        V: BigInteger;
        Ok: Boolean;
    begin
        V := 7;
        Ok := Evaluate(V, Txt, F);
        Check(F, Txt, ExpectedOk, Expected, Ok, Format(V, 0, 9));
    end;

    [TryFunction]
    local procedure TryBig(F: Integer)
    var
        V: BigInteger;
    begin
        Evaluate(V, 'Name', F);
    end;

    // Decimal

    local procedure CheckDecimal(F: Integer)
    begin
        BeginLanguage();
        Dec(F, '-1,234,567.5', true, '-1234567.5');
        Dec(F, '-1234567.5', true, '-1234567.5');
        Dec(F, '1.5', true, '1.5');
        Dec(F, '1,5', true, '15');
        Dec(F, '1,000.5', true, '1000.5');
        Dec(F, '1.000,5', false, '7');
        Dec(F, '18-', true, '-18');
        Dec(F, '+1.5', true, '1.5');
        Dec(F, ' 1.5 ', true, '1.5');
        Dec(F, '1 000', false, '7');
        Dec(F, '1E3', true, '1000');
        Dec(F, '.5', true, '0.5');
        Dec(F, 'Name', false, '7');
        Dec(F, '', false, '7');
        CheckError(F, 'Name', TryDec(F), 'Evaluate', 'The value "Name" can''t be evaluated into type Decimal.');
        EndLanguage();
    end;

    local procedure Dec(F: Integer; Txt: Text; ExpectedOk: Boolean; Expected: Text)
    var
        V: Decimal;
        Ok: Boolean;
    begin
        V := 7;
        Ok := Evaluate(V, Txt, F);
        Check(F, Txt, ExpectedOk, Expected, Ok, Format(V, 0, 9));
    end;

    [TryFunction]
    local procedure TryDec(F: Integer)
    var
        V: Decimal;
    begin
        Evaluate(V, 'Name', F);
    end;

    // Boolean

    local procedure CheckBoolean(F: Integer)
    begin
        BeginLanguage();
        Bool(F, 'Yes', true, 'true');
        Bool(F, '1', true, 'true');
        Bool(F, 'true', true, 'true');
        Bool(F, 'No', true, 'false');
        Bool(F, 'false', true, 'false');
        Bool(F, 'FALSE', true, 'false');
        Bool(F, '0', true, 'false');
        Bool(F, 'y', true, 'true');
        Bool(F, 'n', true, 'false');
        Bool(F, 'T', true, 'true');
        Bool(F, 'F', true, 'false');
        Bool(F, 'Name', false, 'true');
        Bool(F, '', false, 'true');
        CheckError(F, 'Name', TryBool(F), 'Evaluate', 'The value "Name" can''t be evaluated into type Boolean.');
        EndLanguage();
    end;

    local procedure Bool(F: Integer; Txt: Text; ExpectedOk: Boolean; Expected: Text)
    var
        V: Boolean;
        Ok: Boolean;
    begin
        V := true;
        Ok := Evaluate(V, Txt, F);
        Check(F, Txt, ExpectedOk, Expected, Ok, Format(V, 0, 9));
    end;

    [TryFunction]
    local procedure TryBool(F: Integer)
    var
        V: Boolean;
    begin
        Evaluate(V, 'Name', F);
    end;

    // Date

    local procedure CheckDate(F: Integer)
    begin
        BeginLanguage();
        Dat(F, '03/07/26', true, '2026-03-07');
        Dat(F, '030726D', true, '2026-03-07');
        Dat(F, '2026-03-07', true, '2026-03-07');
        Dat(F, '3/7/2026', true, '2026-03-07');
        Dat(F, '7.3.26', true, '2026-07-03');
        Dat(F, '030726', true, '2026-03-07');
        Dat(F, 'C030726D', true, '2026-03-07');
        Dat(F, '31/12/26', false, '2001-01-01');
        Dat(F, 'Name', false, '2001-01-01');
        Dat(F, '', true, '');
        Dat(F, 'C12/31/26', true, '2026-12-31');
        Dat(F, '123126CD', true, '2026-12-31');
        Dat(F, '2026-12-31', true, '2026-12-31');
        CheckError(F, 'Name', TryDate(F), 'Evaluate', 'The format of the Date ''Name'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        EndLanguage();
    end;

    local procedure Dat(F: Integer; Txt: Text; ExpectedOk: Boolean; Expected: Text)
    var
        V: Date;
        Ok: Boolean;
    begin
        V := 20010101D;
        Ok := Evaluate(V, Txt, F);
        Check(F, Txt, ExpectedOk, Expected, Ok, Format(V, 0, 9));
    end;

    [TryFunction]
    local procedure TryDate(F: Integer)
    var
        V: Date;
    begin
        Evaluate(V, 'Name', F);
    end;

    // Time

    local procedure CheckTime(F: Integer)
    begin
        BeginLanguage();
        Tim(F, ' 1:45:01 PM', true, '13:45:01');
        Tim(F, ' 1:45:01.5 PM', true, '13:45:01.5');
        Tim(F, '134501.5T', false, '01:01:01');
        Tim(F, '13:45:01.5', true, '13:45:01.5');
        Tim(F, '13:45', true, '13:45:00');
        Tim(F, '1:45 PM', true, '13:45:00');
        Tim(F, '134501', true, '13:45:01');
        Tim(F, '25:00', false, '01:01:01');
        Tim(F, 'Name', false, '01:01:01');
        Tim(F, '', true, '');
        CheckError(F, 'Name', TryTime(F), 'Evaluate', 'The value "Name" can''t be evaluated into type Time.');
        EndLanguage();
    end;

    local procedure Tim(F: Integer; Txt: Text; ExpectedOk: Boolean; Expected: Text)
    var
        V: Time;
        Ok: Boolean;
    begin
        V := 010101T;
        Ok := Evaluate(V, Txt, F);
        Check(F, Txt, ExpectedOk, Expected, Ok, Format(V, 0, 9));
    end;

    [TryFunction]
    local procedure TryTime(F: Integer)
    var
        V: Time;
    begin
        Evaluate(V, 'Name', F);
    end;

    // DateTime: texts without a time zone are compared with CreateDateTime, so the server's time zone does not matter.

    local procedure CheckDateTime(F: Integer)
    var
        Start: Text;
    begin
        BeginLanguage();
        Start := LocalStamp(20010101D, 010101T);
        Stamp(F, '03/07/26 01:45 PM', true, LocalStamp(20260307D, 134500T));
        Stamp(F, '03/07/26 01:45:01.5 PM', true, LocalStamp(20260307D, 134501.5T));
        Stamp(F, '2026-03-07T13:45:01.5Z', true, '2026-03-07T13:45:01.5Z');
        Stamp(F, '3/7/2026 1:45 PM', true, LocalStamp(20260307D, 134500T));
        Stamp(F, '030726 134501', true, LocalStamp(20260307D, 134501T));
        Stamp(F, '2026-03-07T13:45:01Z', true, '2026-03-07T13:45:01Z');
        Stamp(F, '3/7/2026', true, LocalStamp(20260307D, 000000T));
        Stamp(F, 'Name', false, Start);
        Stamp(F, '', true, '');
        CheckError(F, 'Name', TryDateTime(F), 'Evaluate', 'The value "Name" can''t be evaluated into type DateTime.');
        EndLanguage();
    end;

    local procedure LocalStamp(D: Date; T: Time): Text
    begin
        exit(Format(CreateDateTime(D, T), 0, 9));
    end;

    local procedure Stamp(F: Integer; Txt: Text; ExpectedOk: Boolean; Expected: Text)
    var
        V: DateTime;
        Ok: Boolean;
    begin
        V := CreateDateTime(20010101D, 010101T);
        Ok := Evaluate(V, Txt, F);
        Check(F, Txt, ExpectedOk, Expected, Ok, Format(V, 0, 9));
    end;

    [TryFunction]
    local procedure TryDateTime(F: Integer)
    var
        V: DateTime;
    begin
        Evaluate(V, 'Name', F);
    end;

    // Duration: the variable is compared as its number of milliseconds.

    local procedure Dur(F: Integer; Txt: Text; ExpectedOk: Boolean; Expected: Text)
    var
        V: Duration;
        Ok: Boolean;
    begin
        V := 7;
        Ok := Evaluate(V, Txt, F);
        Check(F, Txt, ExpectedOk, Expected, Ok, Format(V / 1, 0, 9));
    end;

    local procedure CheckDurationError(F: Integer)
    begin
        CheckError(F, 'Name', TryDuration(F), 'Evaluate', 'The value "Name" can''t be evaluated into type Duration.');
    end;

    [TryFunction]
    local procedure TryDuration(F: Integer)
    var
        V: Duration;
    begin
        Evaluate(V, 'Name', F);
    end;

    // Option: the variable is compared as its number.

    local procedure CheckOption(F: Integer)
    begin
        BeginLanguage();
        Opt(F, 'Gamma Delta', true, '2');
        Opt(F, '2', true, '2');
        Opt(F, 'beta', true, '1');
        Opt(F, 'Gam', false, '1');
        Opt(F, '0', true, '0');
        Opt(F, '3', true, '3');
        Opt(F, '-1', false, '1');
        Opt(F, ' 1 ', true, '1');
        Opt(F, '1,0', false, '1');
        Opt(F, 'Name', false, '1');
        Opt(F, ' ', false, '1');
        Opt(F, '', false, '1');
        CheckError(F, 'Name', TryOption(F), 'InvalidOptionString', '''Name'' is not an option. The existing options are: Alpha,Beta');
        EndLanguage();
    end;

    local procedure Opt(F: Integer; Txt: Text; ExpectedOk: Boolean; Expected: Text)
    var
        V: Option Alpha,Beta,"Gamma Delta";
        Ok: Boolean;
    begin
        V := V::Beta;
        Ok := Evaluate(V, Txt, F);
        Check(F, Txt, ExpectedOk, Expected, Ok, Format(V, 0, 2));
    end;

    [TryFunction]
    local procedure TryOption(F: Integer)
    var
        V: Option Alpha,Beta;
    begin
        Evaluate(V, 'Name', F);
    end;

    // Enum: the variable is compared as its ordinal.

    local procedure CheckEnum(F: Integer)
    begin
        BeginLanguage();
        Enm(F, 'Fifth Caption', true, '5');
        Enm(F, '5', true, '5');
        Enm(F, 'Fifth Value', true, '5');
        Enm(F, 'second', true, '1');
        Enm(F, 'Sec', false, '1');
        Enm(F, '0', true, '0');
        Enm(F, '1', true, '1');
        Enm(F, '2', true, '2');
        Enm(F, '-1', false, '1');
        Enm(F, 'Name', false, '1');
        Enm(F, ' ', false, '1');
        Enm(F, '', false, '1');
        CheckError(F, 'Name', TryEnum(F), 'InvalidOptionString', '''Name'' is not an option. The existing options are: First Caption,Second Caption,Fifth Caption');
        EndLanguage();
    end;

    local procedure Enm(F: Integer; Txt: Text; ExpectedOk: Boolean; Expected: Text)
    var
        V: Enum "Eval Fmt Num Enum";
        Ok: Boolean;
    begin
        V := V::Second;
        Ok := Evaluate(V, Txt, F);
        Check(F, Txt, ExpectedOk, Expected, Ok, Format(V.AsInteger()));
    end;

    [TryFunction]
    local procedure TryEnum(F: Integer)
    var
        V: Enum "Eval Fmt Num Enum";
    begin
        Evaluate(V, 'Name', F);
    end;

    // Guid: the variable is compared by the first ten characters of its text.

    local procedure CheckGuid(F: Integer)
    begin
        BeginLanguage();
        Gui(F, '{8A4F2C1D-0B3E-4C5A-9D6F-1234567890AB}', true, '{8A4F2C1D-');
        Gui(F, '8a4f2c1d-0b3e-4c5a-9d6f-1234567890ab', true, '{8A4F2C1D-');
        Gui(F, '{8A4F}', false, '{11111111-');
        Gui(F, '0', false, '{11111111-');
        Gui(F, 'Name', false, '{11111111-');
        Gui(F, '', false, '{11111111-');
        CheckError(F, 'Name', TryGuid(F), 'InvalidGuidFormat', 'Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        EndLanguage();
    end;

    local procedure Gui(F: Integer; Txt: Text; ExpectedOk: Boolean; Expected: Text)
    var
        V: Guid;
        Ok: Boolean;
    begin
        Evaluate(V, '{11111111-1111-1111-1111-111111111111}');
        Ok := Evaluate(V, Txt, F);
        Check(F, Txt, ExpectedOk, Expected, Ok, CopyStr(Format(V), 1, 10));
    end;

    [TryFunction]
    local procedure TryGuid(F: Integer)
    var
        V: Guid;
    begin
        Evaluate(V, 'Name', F);
    end;

    // DateFormula

    local procedure CheckDateFormula(F: Integer)
    begin
        BeginLanguage();
        Frm(F, '1M+CW-2D', true, '<1M+CW-2D>');
        Frm(F, '<1M+CW-2D>', true, '<1M+CW-2D>');
        Frm(F, '1D', true, '<1D>');
        Frm(F, '<1D>', true, '<1D>');
        Frm(F, '+1d', true, '<+1D>');
        Frm(F, '1X', false, '<7D>');
        Frm(F, '5', false, '<7D>');
        Frm(F, 'Name', false, '<7D>');
        Frm(F, '', true, '<>');
        CheckError(F, 'Name', TryDateFormula(F), 'Evaluate', 'The date formula ''NAME'' should include a time unit.\\Time units can be: D,WD,W,M,Q, or Y.\C, meaning current time unit based on date, can be specified as a prefix to the time unit.');
        EndLanguage();
    end;

    local procedure Frm(F: Integer; Txt: Text; ExpectedOk: Boolean; Expected: Text)
    var
        V: DateFormula;
        Ok: Boolean;
    begin
        Evaluate(V, '<7D>');
        Ok := Evaluate(V, Txt, F);
        Check(F, Txt, ExpectedOk, Expected, Ok, Format(V, 0, 2));
    end;

    [TryFunction]
    local procedure TryDateFormula(F: Integer)
    var
        V: DateFormula;
    begin
        Evaluate(V, 'Name', F);
    end;

    // Code

    local procedure CheckCode(F: Integer)
    begin
        BeginLanguage();
        Cod(F, 'abc', true, '<ABC>');
        Cod(F, ' abc ', true, '<ABC>');
        Cod(F, '12345678901234567890', true, '<12345678901234567890>');
        Cod(F, '123456789012345678901', false, '<START>');
        Cod(F, '1,000', true, '<1,000>');
        Cod(F, '18-', true, '<18->');
        Cod(F, '', true, '<>');
        CheckError(F, 'Name', TryCode(F), 'StringLengthExceeded', 'The length of the string is 4, but it must be less than or equal to 3 characters. Value: Name');
        EndLanguage();
    end;

    local procedure Cod(F: Integer; Txt: Text; ExpectedOk: Boolean; Expected: Text)
    var
        V: Code[20];
        Ok: Boolean;
    begin
        V := 'START';
        Ok := Evaluate(V, Txt, F);
        Check(F, Txt, ExpectedOk, Expected, Ok, '<' + V + '>');
    end;

    [TryFunction]
    local procedure TryCode(F: Integer)
    var
        V: Code[3];
    begin
        Evaluate(V, 'Name', F);
    end;

    // Text

    local procedure CheckText(F: Integer)
    begin
        BeginLanguage();
        Str(F, 'abc', true, '<abc>');
        Str(F, ' abc ', true, '< abc >');
        Str(F, '12345678901234567890', true, '<12345678901234567890>');
        Str(F, '123456789012345678901', false, '<start>');
        Str(F, '1,000', true, '<1,000>');
        Str(F, '18-', true, '<18->');
        Str(F, '', true, '<>');
        CheckError(F, 'Name', TryText(F), 'StringLengthExceeded', 'The length of the string is 4, but it must be less than or equal to 3 characters. Value: Name');
        EndLanguage();
    end;

    local procedure Str(F: Integer; Txt: Text; ExpectedOk: Boolean; Expected: Text)
    var
        V: Text[20];
        Ok: Boolean;
    begin
        V := 'start';
        Ok := Evaluate(V, Txt, F);
        Check(F, Txt, ExpectedOk, Expected, Ok, '<' + V + '>');
    end;

    [TryFunction]
    local procedure TryText(F: Integer)
    var
        V: Text[3];
    begin
        Evaluate(V, 'Name', F);
    end;

    // RecordId

    local procedure CheckRecordId(F: Integer)
    var
        Row: Record "Eval Fmt Num Row";
        V: RecordId;
        V0: RecordId;
        Expected: Text;
        Ok: Boolean;
        Ok0: Boolean;
    begin
        BeginLanguage();
        Row.Id := 'ABC';
        Expected := Format(Row.RecordId());
        Rid(F, 'Eval Fmt Num Row: ABC', true, Expected);
        Rid(F, '62010: ABC', true, Expected);
        Rid(F, '', true, '');

        // 'Name' is read as the start of a table name, so which table it finds depends on the installed tables:
        // the answer is compared with format number 0 in the same run.
        Row.Id := 'START';
        V := Row.RecordId();
        V0 := Row.RecordId();
        Ok0 := Evaluate(V0, 'Name', 0);
        Ok := Evaluate(V, 'Name', F);
        Assert.IsTrue(Ok, StrSubstNo('Return value of Evaluate of [Name] with format number %1', F));
        Check(F, 'Name', Ok0, Format(V0), Ok, Format(V));

        CheckError(F, 'Zzz', TryRecordId(F), 'Evaluate', 'The value "Zzz" can''t be evaluated into type RecordID.');
        EndLanguage();
    end;

    local procedure Rid(F: Integer; Txt: Text; ExpectedOk: Boolean; Expected: Text)
    var
        Row: Record "Eval Fmt Num Row";
        V: RecordId;
        Ok: Boolean;
    begin
        Row.Id := 'START';
        V := Row.RecordId();
        Ok := Evaluate(V, Txt, F);
        Check(F, Txt, ExpectedOk, Expected, Ok, Format(V));
    end;

    [TryFunction]
    local procedure TryRecordId(F: Integer)
    var
        V: RecordId;
    begin
        Evaluate(V, 'Zzz', F);
    end;

    // Char: the variable is compared as its number.

    local procedure CheckChar(F: Integer)
    begin
        BeginLanguage();
        Chr(F, 'A', true, '65');
        Chr(F, ' ', true, '32');
        Chr(F, 'AB', false, '120');
        Chr(F, '65', false, '120');
        Chr(F, '7', true, '55');
        Chr(F, '18-', false, '120');
        Chr(F, '1,0', false, '120');
        Chr(F, '', false, '120');
        CheckError(F, 'Name', TryChar(F), 'Evaluate', 'The value "Name" can''t be evaluated into type Char.');
        EndLanguage();
    end;

    local procedure Chr(F: Integer; Txt: Text; ExpectedOk: Boolean; Expected: Text)
    var
        V: Char;
        N: Integer;
        Ok: Boolean;
    begin
        V := 120;
        Ok := Evaluate(V, Txt, F);
        N := V;
        Check(F, Txt, ExpectedOk, Expected, Ok, Format(N));
    end;

    [TryFunction]
    local procedure TryChar(F: Integer)
    var
        V: Char;
    begin
        Evaluate(V, 'Name', F);
    end;

    // Byte: the variable is compared as its number.

    local procedure CheckByte(F: Integer)
    begin
        BeginLanguage();
        Byt(F, 'A', true, '65');
        Byt(F, '65', false, '7');
        Byt(F, '18-', false, '7');
        Byt(F, '1,0', false, '7');
        Byt(F, '255', false, '7');
        Byt(F, '256', false, '7');
        Byt(F, '-1', false, '7');
        Byt(F, 'Name', false, '7');
        Byt(F, '', false, '7');
        CheckError(F, 'Name', TryByte(F), 'Evaluate', 'The value "Name" can''t be evaluated into type Byte.');
        EndLanguage();
    end;

    local procedure Byt(F: Integer; Txt: Text; ExpectedOk: Boolean; Expected: Text)
    var
        V: Byte;
        N: Integer;
        Ok: Boolean;
    begin
        V := 7;
        Ok := Evaluate(V, Txt, F);
        N := V;
        Check(F, Txt, ExpectedOk, Expected, Ok, Format(N));
    end;

    [TryFunction]
    local procedure TryByte(F: Integer)
    var
        V: Byte;
    begin
        Evaluate(V, 'Name', F);
    end;
}
