// CalcFormula filter('...'): Validate of a sum FlowField on a Text and a Date source, and filter('') on each field type
// read with CalcFields, with SetAutoCalcFields and by Validate.
// BC documentation: CalcFormula property. Scope: Cloud. Fixtures: QcgTables.al.
// Probe: written against BC 28.5, session language 1033.
// Facts: Validate writes a new source row with the value it takes from the filter, or raises. A '!' is no operator.
// filter('') raises on Integer, Decimal, Boolean, Guid and on an option or enum without a blank member.
// Not measured: session languages other than 1033, BigInteger, DateTime and Time sources, temporary records, a source
// table that already holds rows at Validate, a value that does not change at Validate, Ascii and count formulas.
codeunit 97411 "QCG Quoted Filter Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;

    local procedure Empty()
    var
        R: Record "QCG Row";
        H: Record "QCG Head";
    begin
        GlobalLanguage(1033);
        R.DeleteAll();
        H.DeleteAll();
    end;

    // Eight source rows, Amount one bit for each, and one head row. A sum names the rows that matched.
    local procedure Seed()
    var
        H: Record "QCG Head";
    begin
        Empty();
        Row(1, '', '', 0, 0, 0, 0D, false, '{00000000-0000-0000-0000-000000000000}');
        Row(2, 'A', 'A', 1, 1, 1, 20260201D, true, '{00000000-0000-0000-0000-000000000001}');
        Row(3, 'B', 'B', 2, 2, 2, 20260102D, false, '{00000000-0000-0000-0000-000000000002}');
        Row(4, '10', ' ', 3, 1.5, 0, 0D, true, '{00000000-0000-0000-0000-000000000000}');
        Row(5, 'A1', 'A ', 0, 15, 1, 20260201D, false, '{00000000-0000-0000-0000-000000000001}');
        Row(6, 'ZZ', ' A', 1, 1000.5, 2, 20260102D, true, '{00000000-0000-0000-0000-000000000002}');
        Row(7, 'AB', 'AB', 2, 0, 0, 0D, false, '{00000000-0000-0000-0000-000000000000}');
        Row(8, 'C', 'a', 3, 1, 1, 20260301D, true, '{00000000-0000-0000-0000-000000000001}');
        H."No." := 1;
        H.Insert();
    end;

    local procedure Row(Id: Integer; C: Code[10]; T: Text[10]; W: Integer; D: Decimal; O: Integer; DT: Date; B: Boolean; G: Text)
    var
        R: Record "QCG Row";
    begin
        R.Id := Id;
        R.C := C;
        R.T := T;
        R.W := W;
        R.D := D;
        R.OB := O;
        R.ONB := O;
        R.EN := Enum::"QCG Member".FromInteger(O mod 3);
        R.DT := DT;
        R.B := B;
        R.G := G;
        R.Amount := Power(2, Id - 1);
        R.Insert();
    end;

    // The one row Validate wrote: the named Text and Date values, every other field at its blank.
    local procedure Made(Cell: Text; T: Text[10]; DT: Date)
    var
        R: Record "QCG Row";
        NoGuid: Guid;
    begin
        Assert.AreEqual(1, R.Count(), Cell + ' rows');
        R.FindFirst();
        Assert.AreEqual(1, R.Id, Cell + ' Id');
        Assert.AreEqual('', R.C, Cell + ' C');
        Assert.AreEqual(T, R.T, Cell + ' T');
        Assert.AreEqual(0, R.W, Cell + ' W');
        Assert.AreEqual(0, R.D, Cell + ' D');
        Assert.AreEqual(false, R.B, Cell + ' B');
        Assert.AreEqual(NoGuid, R.G, Cell + ' G');
        Assert.AreEqual(DT, R.DT, Cell + ' DT');
        Assert.AreEqual(0, R.OB, Cell + ' OB');
        Assert.AreEqual(0, R.ONB, Cell + ' ONB');
        Assert.AreEqual(0, R.EN.AsInteger(), Cell + ' EN');
        Assert.AreEqual(7, R.Amount, Cell + ' Amount');
        Empty();
    end;

    local procedure Refused(Expression: Text)
    begin
        Assert.ExpectedError('Cannot validate FlowField. The expression ''' + Expression + ''' must be a single value or an inclusive range of permitted values such as A..Z.');
    end;

    // The one row Validate wrote for a Code source.
    local procedure MadeCode(Cell: Text; C: Code[10])
    var
        R: Record "QCG Row";
    begin
        Assert.AreEqual(1, R.Count(), Cell + ' rows');
        R.FindFirst();
        Assert.AreEqual(C, R.C, Cell + ' C');
        Assert.AreEqual('', R.T, Cell + ' T');
        Empty();
    end;

    // Lowest in the order of the filter bounds: letters before case and a hyphen ignored, not by code point.
    [Test]
    procedure ValidateTakesTheLowestValueInKeyOrder()
    var
        H: Record "QCG Head";
    begin
        Empty();
        H.Validate(KT01, 7);
        Made('C|b', 'b', 0D);
        H.Validate(KT02, 7);
        Made('b|C', 'b', 0D);
        H.Validate(KT03, 7);
        Made('a|B', 'a', 0D);
        H.Validate(KT04, 7);
        Made('D..E|..b', 'b', 0D);
        H.Validate(KT05, 7);
        Made('b..D', 'b', 0D);
        H.Validate(KT06, 7);
        Made('a..C&<>a', 'C', 0D);
        H.Validate(KT07, 7);
        Made('a..C&<>B', 'a', 0D);
        H.Validate(KT08, 7);
        Made('>=b&<=C', 'b', 0D);
        H.Validate(KT09, 7);
        Made('<=C&>=b', 'b', 0D);
        H.Validate(KT10, 7);
        Made('a..C&B..D', 'B', 0D);
        H.Validate(KT11, 7);
        Made('a|>B', 'a', 0D);
        H.Validate(KT12, 7);
        Made('>B|a', 'a', 0D);
        H.Validate(KT13, 7);
        Made('<a|B', 'B', 0D);
        H.Validate(KT14, 7);
        Made('c|B|a', 'a', 0D);
        H.Validate(KT15, 7);
        Made('C..D|a|B', 'a', 0D);
        H.Validate(KT16, 7);
        Made('B|1', '1', 0D);
        H.Validate(KT17, 7);
        Made('9|10', '10', 0D);
        H.Validate(KT18, 7);
        Made('A-B|AA', 'AA', 0D);
        H.Validate(KT19, 7);
        Made('A-B|AC', 'A-B', 0D);
        H.Validate(KT20, 7);
        Made('z|ä', 'ä', 0D);
        H.Validate(KT21, 7);
        Made('ä|B', 'ä', 0D);
        H.Validate(KT22, 7);
        Made('a|A', 'a', 0D);
        asserterror H.Validate(KT23, 7);
        Refused('>a&<C');
        asserterror H.Validate(KT24, 7);
        Refused('>=C&<=b');
        asserterror H.Validate(KT25, 7);
        Refused('b&C');
        asserterror H.Validate(KT26, 7);
        Refused('a&A');
        asserterror H.Validate(KT27, 7);
        Refused('b*|C');
        H.Validate(KC01, 7);
        MadeCode('Code C|b', 'B');
        H.Validate(KC02, 7);
        MadeCode('Code a|B', 'A');
        H.Validate(KC03, 7);
        MadeCode('Code A-B|AA', 'AA');
        H.Validate(KC04, 7);
        MadeCode('Code A-B|AC', 'A-B');
        H.Validate(KC05, 7);
        MadeCode('Code z|ä', 'Ä');
        H.Validate(KC06, 7);
        MadeCode('Code ä|B', 'Ä');
        H.Validate(KC07, 7);
        MadeCode('Code 9|10', '10');
        H.SetFilter(KFilter, 'A-B|AA');
        H.Validate(KFlow, 7);
        MadeCode('FlowFilter A-B|AA', 'AA');
        Clear(H);
        H.SetFilter(KFilter, 'z|ä');
        H.Validate(KFlow, 7);
        MadeCode('FlowFilter z|ä', 'Ä');
        Clear(H);
        H.SetFilter(KFilter, 'ä|B');
        H.Validate(KFlow, 7);
        MadeCode('FlowFilter ä|B', 'Ä');
    end;

    [Test]
    procedure ValidateIgnoresAValueLeftOutBelowTheRange()
    var
        H: Record "QCG Head";
    begin
        Empty();
        H.Validate(KB01, 7);
        Made('A..C&<>a', 'A', 0D);
        H.Validate(KB02, 7);
        MadeCode('b..C&<>A', 'B');
    end;

    [Test]
    procedure ValidateOpenBelowUnionGivesTheUpperBound()
    var
        H: Record "QCG Head";
    begin
        Empty();
        H.Validate(OQ1, 7);
        MadeCode('quoted ..A-B|AB', 'A-B');
        H.Validate(OQ2, 7);
        MadeCode('quoted AB|..A-B', 'A-B');
        H.Validate(OU1, 7);
        MadeCode('unquoted ..A-B|AB', 'A-B');
        H.Validate(OU2, 7);
        MadeCode('unquoted AB|..A-B', 'A-B');
        H.SetFilter(KFilter, '..A-B|AB');
        H.Validate(KFlow, 7);
        MadeCode('FlowFilter ..A-B|AB', 'A-B');
        Clear(H);
        H.SetFilter(KFilter, 'AB|..A-B');
        H.Validate(KFlow, 7);
        MadeCode('FlowFilter AB|..A-B', 'A-B');
    end;

    [Test]
    procedure ValidateOpenUnderBoundBelowAHyphenValue()
    var
        H: Record "QCG Head";
    begin
        Empty();
        H.Validate(HQ, 7);
        MadeCode('quoted ..AB|A-B', 'AB');
        H.Validate(HU, 7);
        MadeCode('unquoted ..AB|A-B', 'AB');
        H.SetFilter(KFilter, '..AB|A-B');
        H.Validate(KFlow, 7);
        MadeCode('FlowFilter ..AB|A-B', 'AB');
    end;

    [Test]
    procedure ValidateKeepsTheLowerBoundUnderAValueAboveTheRange()
    var
        H: Record "QCG Head";
    begin
        Empty();
        H.Validate(AQ, 7);
        MadeCode('quoted A..AB&<>A-B', 'A');
        H.Validate(AU, 7);
        MadeCode('unquoted A..AB&<>A-B', 'A');
        H.SetFilter(KFilter, 'A..AB&<>A-B');
        H.Validate(KFlow, 7);
        MadeCode('FlowFilter A..AB&<>A-B', 'A');
    end;

    [Test]
    procedure ValidateIgnoresAValueLeftOutBelowTheRangeOnEveryPath()
    var
        H: Record "QCG Head";
    begin
        Empty();
        H.Validate(LQ, 7);
        MadeCode('quoted A-B..AC&<>AB', 'A-B');
        H.Validate(LU, 7);
        MadeCode('unquoted A-B..AC&<>AB', 'A-B');
        H.SetFilter(KFilter, 'A-B..AC&<>AB');
        H.Validate(KFlow, 7);
        MadeCode('FlowFilter A-B..AC&<>AB', 'A-B');
    end;

    [Test]
    procedure TextSourceWritesAValue()
    var
        H: Record "QCG Head";
    begin
        Empty();
        H.Validate(VA1, 7);
        Made('VA1', 'A', 0D);
        H.Validate(VA4, 7);
        Made('VA4', '!AB', 0D);
        H.Validate(VA8, 7);
        Made('VA8', 'A', 0D);
        H.Validate(VA9, 7);
        Made('VA9', 'C', 0D);
        H.Validate(VA10, 7);
        Made('VA10', 'C', 0D);
        H.Validate(VA11, 7);
        Made('VA11', 'AB', 0D);
        H.Validate(VA12, 7);
        Made('VA12', 'A', 0D);
        H.Validate(VA13, 7);
        Made('VA13', 'B', 0D);
        H.Validate(VA16, 7);
        Made('VA16', 'A', 0D);
    end;

    [Test]
    procedure TextSourceRefuses()
    var
        H: Record "QCG Head";
    begin
        Empty();
        asserterror H.Validate(VA2, 7);
        Refused('<>AB');
        asserterror H.Validate(VA3, 7);
        Assert.ExpectedError('A value is expected after the ''<>''.');
        asserterror H.Validate(VA5, 7);
        Refused('!A*');
        asserterror H.Validate(VA6, 7);
        Refused('<>A*');
        asserterror H.Validate(VA7, 7);
        Refused('<>A&<>B');
        asserterror H.Validate(VA14, 7);
        Refused('B|<>X');
        asserterror H.Validate(VA15, 7);
        Refused('<>X|B');
    end;

    [Test]
    procedure ExclamationMarkIsNoOperator()
    var
        H: Record "QCG Head";
    begin
        Seed();
        H.CalcFields(CA4, CA5);
        Assert.AreEqual(0, H.CA4, 'CA4');
        Assert.AreEqual(0, H.CA5, 'CA5');
    end;

    [Test]
    procedure DateSourceWritesTheLowestDate()
    var
        H: Record "QCG Head";
    begin
        Empty();
        H.Validate(DX1, 7);
        Made('DX1', '', 20260201D);
        H.Validate(DX2, 7);
        Made('DX2', '', 20260201D);
        H.Validate(DX3, 7);
        Made('DX3', '', 20260201D);
    end;

    [Test]
    procedure EmptyContentValidateWrites()
    var
        H: Record "QCG Head";
    begin
        Empty();
        H.Validate(EDT, 7);
        Made('EDT', '', 0D);
        H.Validate(EOB, 7);
        Made('EOB', '', 0D);
        H.Validate(EC, 7);
        Made('EC', '', 0D);
    end;

    [Test]
    procedure EmptyContentValidateRaises()
    var
        H: Record "QCG Head";
    begin
        Empty();
        asserterror H.Validate(EW, 7);
        Assert.ExpectedError('The value "" can''t be evaluated into type Integer.');
        asserterror H.Validate(ED, 7);
        Assert.ExpectedError('The value "" can''t be evaluated into type Decimal.');
        asserterror H.Validate(EB, 7);
        Assert.ExpectedError('The value "" can''t be evaluated into type Boolean.');
        asserterror H.Validate(EG, 7);
        Assert.ExpectedError('Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        asserterror H.Validate(EONB, 7);
        Assert.ExpectedError(''''' is not an option. The existing options are: Alpha,Beta,Gamma');
        asserterror H.Validate(EEN, 7);
        Assert.ExpectedError(''''' is not an option. The existing options are: Alpha,Beta,Gamma');
    end;

    // Each cell has its own record variable: SetAutoCalcFields adds to the fields already named on it.
    [Test]
    procedure EmptyContentAutoCalcRaises()
    var
        HW: Record "QCG Head";
        HD: Record "QCG Head";
        HB: Record "QCG Head";
        HG: Record "QCG Head";
        HONB: Record "QCG Head";
        HEN: Record "QCG Head";
    begin
        Seed();
        HW.SetAutoCalcFields(AW);
        asserterror HW.Get(1);
        Assert.ExpectedError('The value "" can''t be evaluated into type Integer.');
        Seed();
        HD.SetAutoCalcFields(AD);
        asserterror HD.Get(1);
        Assert.ExpectedError('The value "" can''t be evaluated into type Decimal.');
        Seed();
        HB.SetAutoCalcFields(AB);
        asserterror HB.Get(1);
        Assert.ExpectedError('The value "" can''t be evaluated into type Boolean.');
        Seed();
        HG.SetAutoCalcFields(AG);
        asserterror HG.Get(1);
        Assert.ExpectedError('Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        Seed();
        HONB.SetAutoCalcFields(AONB);
        asserterror HONB.Get(1);
        Assert.ExpectedError(''''' is not an option. The existing options are: Alpha,Beta,Gamma');
        Seed();
        HEN.SetAutoCalcFields(AEN);
        asserterror HEN.Get(1);
        Assert.ExpectedError(''''' is not an option. The existing options are: Alpha,Beta,Gamma');
    end;

    [Test]
    procedure EmptyContentAutoCalcReads()
    var
        HDT: Record "QCG Head";
        HOB: Record "QCG Head";
        HC: Record "QCG Head";
        HT: Record "QCG Head";
    begin
        Seed();
        HDT.SetAutoCalcFields(ADT);
        HDT.Get(1);
        Assert.AreEqual(73, HDT.ADT, 'ADT');
        HOB.SetAutoCalcFields(AOB);
        HOB.Get(1);
        Assert.AreEqual(73, HOB.AOB, 'AOB');
        HC.SetAutoCalcFields(AC);
        HC.Get(1);
        Assert.AreEqual(1, HC.AC, 'AC');
        HT.SetAutoCalcFields(AT);
        HT.Get(1);
        Assert.AreEqual(9, HT.AT, 'AT');
    end;

    [Test]
    procedure EmptyContentCalcFieldsRaises()
    var
        H: Record "QCG Head";
    begin
        Seed();
        asserterror H.CalcFields(CB);
        Assert.ExpectedError('The value "" can''t be evaluated into type Boolean.');
        Seed();
        asserterror H.CalcFields(CG);
        Assert.ExpectedError('Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
    end;
}
