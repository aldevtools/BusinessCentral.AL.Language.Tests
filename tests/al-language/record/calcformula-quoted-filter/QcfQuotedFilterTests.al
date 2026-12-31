// A CalcFormula constant written as one quoted text, filter('...'): Business Central reads the text as a filter
// expression on the source field's type. Every row has its own bit in W, so a sum names the rows that matched.
// Not measured: apps other than a test app, TestPage drill-down on the FlowField (the client method is not
// supported in a test), Time, DateTime, BigInteger, Duration and DateFormula source fields.
codeunit 97803 "QCF Quoted Filter Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;

    local procedure Row(No: Code[20]; V: Text; T: Text; D: Decimal; W: Integer; DT: Date; O: Integer; G: Text)
    var
        R: Record "QCF Row";
    begin
        R."No." := No;
        R.C := V;
        R.T := T;
        R.D := D;
        R.W := W;
        R.DT := DT;
        R.O := O;
        if G <> '' then
            Evaluate(R.G, G);
        R.Insert();
    end;

    local procedure Seed(var H: Record "QCF Head")
    var
        R: Record "QCF Row";
    begin
        R.DeleteAll();
        H.DeleteAll();
        Row('R01', 'A', 'A', 1, 1, 20260101D, 0, '{11111111-1111-1111-1111-111111111111}');
        Row('R02', 'A.1', 'A.1', 1.5, 2, 20260115D, 1, '{22222222-2222-2222-2222-222222222222}');
        Row('R03', 'A1', 'A1', 2, 4, 20260201D, 2, '{ABCDEF00-0000-0000-0000-000000000000}');
        Row('R04', 'AB', 'AB', 2.5, 8, 20260215D, 1, '');
        Row('R05', 'AC', 'AC', 3, 16, 20260301D, 0, '');
        Row('R06', 'B', 'B', 0, 32, 0D, 0, '');
        Row('R07', 'E', 'E', 0, 64, 0D, 0, '');
        Row('R08', 'A''B', 'A''B', 0, 128, 0D, 0, '');
        Row('R09', '''A.1''', '''A.1''', 0, 256, 0D, 0, '');
        Row('R10', 'A.1..AB', 'A.1..AB', 0, 512, 0D, 0, '');
        Row('R11', '', '', 0, 1024, 0D, 0, '');
        Row('R12', 'A.*', 'A.*', 0, 2048, 0D, 0, '');
        Row('R13', 'A.X', 'A.X', 0, 4096, 0D, 0, '');
        Row('R14', '<AB', '<AB', 0, 8192, 0D, 0, '');
        Row('R15', '(A|B)', '(A|B)', 0, 16384, 0D, 0, '');
        Row('R16', '@A.1', '@A.1', 0, 32768, 0D, 0, '');
        Row('R17', '=A.1', '=A.1', 0, 65536, 0D, 0, '');
        Row('R18', 'Z9', 'a.1', 0, 131072, 0D, 0, '');
        H."No." := 'H';
        H.Insert();
    end;

    [Test]
    procedure RangeWildcardAndOperatorsInTheQuotedTextFilterCode()
    var
        H: Record "QCF Head";
    begin
        Seed(H);
        H.CalcFields(CRange, CStar, CPar, CAnd, CQuote);

        Assert.AreEqual(4878, H.CRange, 'A.1..AB');
        Assert.AreEqual(6658, H.CStar, 'A.*');
        Assert.AreEqual(33, H.CPar, '(A|B)');
        Assert.AreEqual(6807, H.CAnd, 'A*&<>AB');
        Assert.AreEqual(128, H.CQuote, 'a single quote inside the text is a character');
    end;

    [Test]
    procedure CaseAtSignAndEmptyTextOnCodeAndText()
    var
        H: Record "QCF Head";
    begin
        Seed(H);
        H.CalcFields(CLower, TLower, TAt, CEmpty);

        Assert.AreEqual(4878, H.CLower, 'a Code field ignores case');
        Assert.AreEqual(135942, H.TLower, 'a Text field compares case');
        Assert.AreEqual(131074, H.TAt, '@ ignores case');
        Assert.AreEqual(1024, H.CEmpty, 'an empty text keeps the blank row');
    end;

    [Test]
    procedure OtherTypesReadTheTextWithTheFieldType()
    var
        H: Record "QCF Head";
    begin
        Seed(H);
        H.CalcFields(IRange, DGreater, DateEmpty, GGreater);

        Assert.AreEqual(28, H.IRange, 'Integer range with blanks');
        Assert.AreEqual(24, H.DGreater, 'Decimal >2');
        Assert.AreEqual(262112, H.DateEmpty, 'an empty text is the blank date');
        Assert.AreEqual(2, H.GGreater, 'Guid order');
    end;

    [Test]
    procedure OptionValuesByNameCaptionAndOrdinal()
    var
        H: Record "QCF Head";
    begin
        Seed(H);
        H.CalcFields(OName, OCaption, OOrdinal, OUnlisted);

        Assert.AreEqual(10, H.OName, 'member name');
        Assert.AreEqual(10, H.OCaption, 'caption');
        Assert.AreEqual(10, H.OOrdinal, 'ordinal');
        Assert.AreEqual(0, H.OUnlisted, 'an ordinal that no member has keeps no row');
    end;

    [Test]
    procedure TextThatIsNoValueOfTheFieldTypeRaisesAtCalcFields()
    var
        H: Record "QCF Head";
    begin
        // Each asserterror rolls the rows back, so every step seeds again.
        Seed(H);
        asserterror H.CalcFields(BadInteger);
        Assert.ExpectedError('The value "abc" can''t be evaluated into type Integer.');
        Seed(H);
        asserterror H.CalcFields(BadWildcard);
        Assert.ExpectedError('The value "2*" can''t be evaluated into type Decimal.');
        Seed(H);
        asserterror H.CalcFields(BadEmpty);
        Assert.ExpectedError('The value "" can''t be evaluated into type Integer.');
        Seed(H);
        asserterror H.CalcFields(BadOption);
        Assert.ExpectedError('''Zzz'' is not an option. The existing options are: First,Second,Third');
    end;

    [Test]
    procedure AtBeforeOneValueOnOptionAndDateRaises()
    var
        H: Record "QCF Head";
    begin
        Seed(H);
        asserterror H.CalcFields(AtOption);
        Assert.ExpectedError('''@beta'' is not an option. The existing options are: First,Second,Third');
        Seed(H);
        asserterror H.CalcFields(AtDate);
        Assert.ExpectedError('The format of the Date ''@2026-02-01'' does not match your device''s date settings.');
    end;

    [Test]
    procedure UnclosedParenthesisAndImpossibleDateRaise()
    var
        H: Record "QCF Head";
    begin
        Seed(H);
        asserterror H.CalcFields(OpenParCode);
        Assert.ExpectedError('A '')'' is missing.');
        Seed(H);
        asserterror H.CalcFields(OpenParInteger);
        Assert.ExpectedError('A '')'' is missing.');
        Seed(H);
        asserterror H.CalcFields(MonthThirteen);
        Assert.ExpectedError('The format of the Date ''2026-13-01'' does not match your device''s date settings.');
    end;

    [Test]
    procedure TooLongAndMalformedTextRaises()
    var
        H: Record "QCF Head";
    begin
        Seed(H);
        asserterror H.CalcFields(TooLong);
        Assert.ExpectedError('The length of the string is 21, but it must be less than or equal to 20 characters. Value: ABCDEFGHIJ0123456789X');
        Seed(H);
        asserterror H.CalcFields(OpenBar);
        Assert.ExpectedError('The right side of ''|'' operators cannot be empty.');
    end;

    [Test]
    procedure EveryFormulaMethodReadsTheQuotedText()
    var
        H: Record "QCF Head";
    begin
        Seed(H);
        H.CalcFields(Total, Rows, Any, AnyNone, Mean, Lowest, Highest, First);

        Assert.AreEqual(4878, H.Total, 'sum');
        Assert.AreEqual(6, H.Rows, 'count');
        Assert.IsTrue(H.Any, 'exist: no row holds the text, the range has rows');
        Assert.IsFalse(H.AnyNone, 'exist: the range has no rows');
        Assert.AreEqual(813, H.Mean, 'average');
        Assert.AreEqual(2, H.Lowest, 'min');
        Assert.AreEqual(4096, H.Highest, 'max');
        Assert.AreEqual('A.1', H.First, 'lookup');
    end;

    [Test]
    procedure FilterOnTheFlowFieldAndSetAutoCalcFields()
    var
        H: Record "QCF Head";
    begin
        Seed(H);
        H.SetRange(Total, 4878);
        Assert.AreEqual(1, H.Count(), 'the filter on the FlowField sees the value');
        H.SetFilter(Total, '>4878');
        Assert.AreEqual(0, H.Count(), 'no larger value');

        H.Reset();
        H.SetAutoCalcFields(Total);
        H.FindFirst();
        Assert.AreEqual(4878, H.Total, 'SetAutoCalcFields');
    end;

    [Test]
    procedure ValidateOfTheSumFlowFieldUsesTheLowestPermittedValue()
    var
        H: Record "QCF Head";
        S: Record "QCF Src";
    begin
        S.DeleteAll();
        H.Validate(VRange, 7);
        S.FindFirst();
        Assert.AreEqual('A.1', S.C, 'lower end of the range');

        S.DeleteAll();
        H.Validate(VOr, 7);
        S.FindFirst();
        Assert.AreEqual('A.1', S.C, 'lowest alternative, written last');

        S.DeleteAll();
        H.Validate(VOrReverse, 7);
        S.FindFirst();
        Assert.AreEqual('A.1', S.C, 'lowest alternative, written first');
    end;

    local procedure SourceRow(V: Code[20]; A: Decimal)
    var
        S: Record "QCF Src";
    begin
        S.DeleteAll();
        S."Entry No." := 1;
        S.C := V;
        S.Amount := A;
        S.Insert();
    end;

    [Test]
    procedure ValidateOnAWildcardRaisesOnlyWhenTheValueChanges()
    var
        H: Record "QCF Head";
        S: Record "QCF Src";
    begin
        // A matching row already sums to the validated value: no error, and the rows stay as they are.
        SourceRow('A.1', 7);
        H.Validate(VStar, 7);
        Assert.AreEqual(7, H.VStar, 'same value');
        Assert.AreEqual(1, S.Count(), 'no row added');
        S.FindFirst();
        Assert.AreEqual(7, S.Amount, 'row unchanged');

        SourceRow('A.1', 3);
        asserterror H.Validate(VStar, 7);
        Assert.ExpectedError('The expression ''A.*'' must be a single value or an inclusive range of permitted values such as A..Z.');

        // A row outside the filter does not count.
        SourceRow('AB', 7);
        asserterror H.Validate(VStar, 7);
        Assert.ExpectedError('The expression ''A.*'' must be a single value or an inclusive range of permitted values such as A..Z.');
    end;
}
