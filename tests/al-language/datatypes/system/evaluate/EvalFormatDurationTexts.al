// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-evaluate-method
// Scope: in-scope
// Fixtures used: Assert (60021).
// Probe: Evaluate of a text into a Duration with format numbers 0, 1, 2 and 9: numbers with blanks, words, and number pairs.
//   Measured on BC 28.5; every literal asserted is what that run produced.
// A cell is 'T:' or 'F:' (the result of Evaluate) and the milliseconds in the variable after the call. It starts at 7.
// Culture: session language 1033, set by each test and restored.
// Not measured: other session languages; units 7 and 8 of the pair text.
// BC versions: 28.5 measured (27 and 29 by CI)

codeunit 62039 "Eval Format Duration Texts"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        SavedLanguage: Integer;

    [Test]
    procedure NumberIsHoursAndSurroundingBlanksAreIgnored()
    begin
        BeginLanguage();
        Check012('7', 'T:25200000');
        Check012('  7 ', 'T:25200000');
        Check012('7 ', 'T:25200000');
        Check012(' 7', 'T:25200000');
        EndLanguage();
    end;

    [Test]
    procedure NumberWithFractionAndBlanks()
    begin
        BeginLanguage();
        Check012(' 1.5 ', 'T:5400000');
        Check012('1.5 ', 'T:5400000');
        EndLanguage();
    end;

    [Test]
    procedure NegativeNumber()
    begin
        BeginLanguage();
        Check012(' -3', 'T:-10800000');
        Check012('-3 ', 'T:-10800000');
        Check012('-1.5', 'T:-5400000');
        Check012(' -1.5 ', 'T:-5400000');
        Check012('- 3', 'T:-10800000');
        EndLanguage();
    end;

    [Test]
    procedure NumberWithPlusSignOrCommaRejected()
    begin
        BeginLanguage();
        CheckAll('+3', 'F:7');
        CheckAll('-1,5', 'F:7');
        CheckAll('1,234', 'F:7');
        EndLanguage();
    end;

    [Test]
    procedure BlanksOnlyIsZero()
    begin
        BeginLanguage();
        Check012('   ', 'T:0');
        EndLanguage();
    end;

    [Test]
    procedure BlankNumbersRejectedByFormat9()
    begin
        BeginLanguage();
        Check(9, '7', 'F:7');
        Check(9, '  7 ', 'F:7');
        Check(9, '7 ', 'F:7');
        Check(9, ' 7', 'F:7');
        Check(9, ' 1.5 ', 'F:7');
        Check(9, '1.5 ', 'F:7');
        Check(9, ' -3', 'F:7');
        Check(9, '-3 ', 'F:7');
        Check(9, '-1.5', 'F:7');
        Check(9, ' -1.5 ', 'F:7');
        Check(9, '- 3', 'F:7');
        Check(9, '   ', 'F:7');
        EndLanguage();
    end;

    [Test]
    procedure WordsReadByFormat0And1()
    begin
        BeginLanguage();
        Check01('1h', 'T:3600000');
        Check01('1.5h', 'T:5400000');
        Check01('2days 4hours', 'T:187200000');
        Check01('  2h', 'T:7200000');
        Check01('1.5 days', 'T:129600000');
        Check01('1 sec', 'T:1000');
        EndLanguage();
    end;

    [Test]
    procedure NegativeWordsReadByFormat0And1()
    begin
        BeginLanguage();
        Check01('-1 second', 'T:-1000');
        Check01('- 2 hours', 'T:-7200000');
        EndLanguage();
    end;

    [Test]
    procedure WordsWithTrailingBlankRejected()
    begin
        BeginLanguage();
        CheckAll(' 2 hours ', 'F:7');
        CheckAll('2h ', 'F:7');
        EndLanguage();
    end;

    [Test]
    procedure UnknownWordsRejected()
    begin
        BeginLanguage();
        CheckAll('1 week', 'F:7');
        CheckAll('1 ms', 'F:7');
        CheckAll('2 hours abc', 'F:7');
        CheckAll('abc', 'F:7');
        EndLanguage();
    end;

    [Test]
    procedure WordsRejectedByFormat2And9()
    begin
        BeginLanguage();
        Check29('1h', 'F:7');
        Check29('1.5h', 'F:7');
        Check29('2days 4hours', 'F:7');
        Check29('  2h', 'F:7');
        Check29('1.5 days', 'F:7');
        Check29('1 sec', 'F:7');
        Check29('-1 second', 'F:7');
        Check29('- 2 hours', 'F:7');
        EndLanguage();
    end;

    [Test]
    procedure TwoNumbersAreDaysAndHoursForFormat0And1()
    begin
        BeginLanguage();
        Check01('1 0', 'T:86400000');
        Check01('1 1', 'T:90000000');
        Check01('1 2', 'T:93600000');
        Check01('1 3', 'T:97200000');
        Check01('1 4', 'T:100800000');
        Check01('1 5', 'T:104400000');
        Check01('2 4', 'T:187200000');
        Check01('1 6', 'T:108000000');
        Check01('1 9', 'T:118800000');
        Check01('0 1', 'T:3600000');
        EndLanguage();
    end;

    [Test]
    procedure TwoNumbersWithFractionForFormat0And1()
    begin
        BeginLanguage();
        Check01('1.5 3', 'T:140400000');
        EndLanguage();
    end;

    [Test]
    procedure TwoNumbersWithExtraBlanksForFormat0And1()
    begin
        BeginLanguage();
        Check01('1  4', 'T:100800000');
        Check01(' 1 4 ', 'T:100800000');
        Check01('1 4 ', 'T:100800000');
        EndLanguage();
    end;

    [Test]
    procedure TwoNumbersWithLeadingMinusForFormat0And1()
    begin
        BeginLanguage();
        Check01('-1 4', 'T:-100800000');
        Check01('-1 5', 'T:-104400000');
        Check01('- 1 4', 'T:-100800000');
        EndLanguage();
    end;

    [Test]
    procedure MoreThanTwoNumbersRejectedByFormat0And1()
    begin
        BeginLanguage();
        Check01('1 0 2 3', 'F:7');
        Check01('1 0 2 3 3 5 4 7', 'F:7');
        Check01('2 3 1 0', 'F:7');
        Check01('1 0 2', 'F:7');
        Check01('-1 4 1 6', 'F:7');
        Check01('-1 1 2 3', 'F:7');
        Check01('-1 0 2 3 3 5 4 7 5 9', 'F:7');
        Check01('1 6 2 3', 'F:7');
        EndLanguage();
    end;

    [Test]
    procedure PairFormat2ReadsValueAndUnit()
    begin
        BeginLanguage();
        Check(2, '1 0', 'T:86400000');
        Check(2, '1 1', 'T:86400000');
        Check(2, '1 2', 'T:3600000');
        Check(2, '1 3', 'T:3600000');
        Check(2, '1 4', 'T:60000');
        Check(2, '1 5', 'T:60000');
        Check(2, '2 4', 'T:120000');
        Check(2, '1 6', 'T:1000');
        Check(2, '1 9', 'T:1');
        Check(2, '0 1', 'T:0');
        EndLanguage();
    end;

    [Test]
    procedure PairFormat2AddsSeveralPairs()
    begin
        BeginLanguage();
        Check(2, '1 0 2 3', 'T:93600000');
        Check(2, '1 0 2 3 3 5 4 7', 'T:93784000');
        Check(2, '1 6 2 3', 'T:7201000');
        EndLanguage();
    end;

    [Test]
    procedure PairFormat2AcceptsAnyUnitOrder()
    begin
        BeginLanguage();
        Check(2, '2 3 1 0', 'T:93600000');
        EndLanguage();
    end;

    [Test]
    procedure PairFormat2RejectsRepeatedUnit()
    begin
        BeginLanguage();
        CheckAll('3 5 2 4', 'F:7');
        CheckAll('1 0 1 0', 'F:7');
        CheckAll('-1 4 1 5', 'F:7');
        EndLanguage();
    end;

    [Test]
    procedure PairFormat2OddCountReadsLastValueAsHours()
    begin
        BeginLanguage();
        Check(2, '1 0 2', 'T:93600000');
        EndLanguage();
    end;

    [Test]
    procedure PairFormat2ReadsFractionValue()
    begin
        BeginLanguage();
        Check(2, '1.5 3', 'T:5400000');
        EndLanguage();
    end;

    [Test]
    procedure PairFormat2AcceptsDoubleBlankInside()
    begin
        BeginLanguage();
        Check(2, '1  4', 'T:60000');
        EndLanguage();
    end;

    [Test]
    procedure PairFormat2RejectsOuterBlanks()
    begin
        BeginLanguage();
        Check(2, ' 1 4 ', 'F:7');
        Check(2, '1 4 ', 'F:7');
        EndLanguage();
    end;

    [Test]
    procedure PairFormat2LeadingMinusNegatesTheWhole()
    begin
        BeginLanguage();
        Check(2, '-1 4', 'T:-60000');
        Check(2, '-1 5', 'T:-60000');
        Check(2, '- 1 4', 'T:-60000');
        Check(2, '-1 4 1 6', 'T:-61000');
        Check(2, '-1 1 2 3', 'T:-93600000');
        Check(2, '-1 0 2 3 3 5 4 7 5 9', 'T:-93784005');
        EndLanguage();
    end;

    [Test]
    procedure SecondMinusSignRejected()
    begin
        BeginLanguage();
        CheckAll('1 -1', 'F:7');
        CheckAll('-1 1 -2 3', 'F:7');
        CheckAll('1 3 -1 4', 'F:7');
        EndLanguage();
    end;

    [Test]
    procedure NumberPairsRejectedByFormat9()
    begin
        BeginLanguage();
        Check(9, '1 0', 'F:7');
        Check(9, '1 1', 'F:7');
        Check(9, '1 2', 'F:7');
        Check(9, '1 3', 'F:7');
        Check(9, '1 4', 'F:7');
        Check(9, '1 5', 'F:7');
        Check(9, '2 4', 'F:7');
        Check(9, '1 6', 'F:7');
        Check(9, '1 9', 'F:7');
        Check(9, '0 1', 'F:7');
        Check(9, '1.5 3', 'F:7');
        Check(9, '1  4', 'F:7');
        Check(9, ' 1 4 ', 'F:7');
        Check(9, '1 4 ', 'F:7');
        Check(9, '-1 4', 'F:7');
        Check(9, '-1 5', 'F:7');
        Check(9, '- 1 4', 'F:7');
        Check(9, '1 0 2 3', 'F:7');
        Check(9, '1 0 2 3 3 5 4 7', 'F:7');
        Check(9, '2 3 1 0', 'F:7');
        Check(9, '1 0 2', 'F:7');
        Check(9, '-1 4 1 6', 'F:7');
        Check(9, '-1 1 2 3', 'F:7');
        Check(9, '-1 0 2 3 3 5 4 7 5 9', 'F:7');
        Check(9, '1 6 2 3', 'F:7');
        EndLanguage();
    end;

    local procedure Check(FormatNo: Integer; Input: Text; Expected: Text)
    var
        Value: Duration;
        Big: BigInteger;
        Actual: Text;
    begin
        Value := 7;
        if Evaluate(Value, Input, FormatNo) then
            Actual := 'T:'
        else
            Actual := 'F:';
        Big := Value;
        Actual += Format(Big, 0, 9);
        Assert.AreEqual(Expected, Actual, StrSubstNo('[%1] format %2', Input, FormatNo));
    end;

    local procedure Check01(Input: Text; Expected: Text)
    begin
        Check(0, Input, Expected);
        Check(1, Input, Expected);
    end;

    local procedure Check012(Input: Text; Expected: Text)
    begin
        Check01(Input, Expected);
        Check(2, Input, Expected);
    end;

    local procedure Check29(Input: Text; Expected: Text)
    begin
        Check(2, Input, Expected);
        Check(9, Input, Expected);
    end;

    local procedure CheckAll(Input: Text; Expected: Text)
    begin
        Check012(Input, Expected);
        Check(9, Input, Expected);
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
}
