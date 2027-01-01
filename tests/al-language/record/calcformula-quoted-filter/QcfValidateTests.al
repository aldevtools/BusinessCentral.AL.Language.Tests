// Validate of a sum FlowField: the row it writes, or the error, by the content of the quoted filter.
// Each step starts with an empty source table.
codeunit 97879 "QCF Validate Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cells: Codeunit "QCF Cells";

    local procedure Made(Cell: Text; C: Code[10]; T: Text[10]; W: Integer; DT: Date)
    var
        R: Record "QCF Cell";
    begin
        Assert.AreEqual(1, R.Count(), Cell + ' rows');
        R.FindFirst();
        Assert.AreEqual(C, R.C, Cell + ' C');
        Assert.AreEqual(T, R.T, Cell + ' T');
        Assert.AreEqual(W, R.W, Cell + ' W');
        Assert.AreEqual(DT, R.DT, Cell + ' DT');
        Cells.Start();
    end;

    local procedure Refused(Expression: Text)
    begin
        Assert.ExpectedError('Cannot validate FlowField. The expression ''' + Expression + ''' must be a single value or an inclusive range of permitted values such as A..Z.');
    end;

    [Test]
    procedure TextSourceWritesAValue()
    var
        H: Record "QCF Check";
    begin
        Cells.Start();
        H.Validate(VT1, 7);
        Made('VT1', '', 'AB', 0, 0D);
        H.Validate(VT2, 7);
        Made('VT2', '', 'A', 0, 0D);
        H.Validate(VT3, 7);
        Made('VT3', '', 'B', 0, 0D);
        H.Validate(VT4, 7);
        Made('VT4', '', 'B', 0, 0D);
        H.Validate(VT5, 7);
        Made('VT5', '', 'B', 0, 0D);
        H.Validate(VT6, 7);
        Made('VT6', '', 'B', 0, 0D);
        H.Validate(VT7, 7);
        Made('VT7', '', 'A', 0, 0D);
        H.Validate(VT15, 7);
        Made('VT15', '', 'B', 0, 0D);
        H.Validate(VT16, 7);
        Made('VT16', '', 'A', 0, 0D);
        H.Validate(VT17, 7);
        Made('VT17', '', '', 0, 0D);
        H.Validate(VT18, 7);
        Made('VT18', '', ' ', 0, 0D);
        H.Validate(VT19, 7);
        Made('VT19', '', 'A', 0, 0D);
        H.Validate(VT20, 7);
        Made('VT20', '', 'A', 0, 0D);
        H.Validate(VT22, 7);
        Made('VT22', '', 'A.1', 0, 0D);
        H.Validate(VT23, 7);
        Made('VT23', '', 'A', 0, 0D);
        H.Validate(VT24, 7);
        Made('VT24', '', 'A', 0, 0D);
    end;

    [Test]
    procedure TextSourceRefuses()
    var
        H: Record "QCF Check";
    begin
        Cells.Start();
        asserterror H.Validate(VT8, 7);
        Refused('<>B');
        asserterror H.Validate(VT9, 7);
        Refused('>B');
        asserterror H.Validate(VT10, 7);
        Refused('<B');
        asserterror H.Validate(VT11, 7);
        Refused('A&B');
        asserterror H.Validate(VT12, 7);
        Refused('A*');
        asserterror H.Validate(VT13, 7);
        Refused('A?');
        asserterror H.Validate(VT14, 7);
        Refused('@ab');
        asserterror H.Validate(VT21, 7);
        Refused('<>''''');
        asserterror H.Validate(VT25, 7);
        Assert.ExpectedError('The length of the string is 11, but it must be less than or equal to 10 characters. Value: 12345678901');
    end;

    [Test]
    procedure CodeSource()
    var
        H: Record "QCF Check";
    begin
        Cells.Start();
        H.Validate(VC2, 7);
        Made('VC2', 'B', '', 0, 0D);
        H.Validate(VC3, 7);
        Made('VC3', 'B', '', 0, 0D);
        H.Validate(VC4, 7);
        Made('VC4', 'A', '', 0, 0D);
        H.Validate(VC6, 7);
        Made('VC6', '', '', 0, 0D);
        H.Validate(VC7, 7);
        Made('VC7', 'A', '', 0, 0D);
        H.Validate(VC8, 7);
        Made('VC8', 'A.1', '', 0, 0D);
        asserterror H.Validate(VC1, 7);
        Refused('>B');
        asserterror H.Validate(VC5, 7);
        Refused('@AB');
        asserterror H.Validate(VC9, 7);
        Refused('<B');
    end;

    [Test]
    procedure IntegerAndDateSources()
    var
        H: Record "QCF Check";
    begin
        Cells.Start();
        H.Validate(VW2, 7);
        Made('VW2', '', '', 1, 0D);
        H.Validate(VW3, 7);
        Made('VW3', '', '', 1, 0D);
        H.Validate(VW5, 7);
        Made('VW5', '', '', 2, 0D);
        H.Validate(VX1, 7);
        Made('VX1', '', '', 0, 20260201D);
        H.Validate(VX2, 7);
        Made('VX2', '', '', 0, 20260201D);
        asserterror H.Validate(VW1, 7);
        Refused('>1');
        asserterror H.Validate(VW4, 7);
        Assert.ExpectedError('The value " " can''t be evaluated into type Integer.');
    end;

    [Test]
    procedure AlternativesAndConditionsTogether()
    var
        H: Record "QCF Check";
    begin
        Cells.Start();
        H.Validate(V1, 7);
        Made('V1', '', 'A', 0, 0D);
        H.Validate(V2, 7);
        Made('V2', '', 'C', 0, 0D);
        H.Validate(V4, 7);
        Made('V4', '', 'B', 0, 0D);
        H.Validate(V5, 7);
        Made('V5', '', 'A', 0, 0D);
        H.Validate(V7, 7);
        Made('V7', '', 'A', 0, 0D);
        H.Validate(V12, 7);
        Made('V12', 'A', '', 0, 0D);
        H.Validate(V13, 7);
        Made('V13', 'A', '', 0, 0D);
        H.Validate(V15, 7);
        Made('V15', '', '', 1, 0D);
        H.Validate(V16, 7);
        Made('V16', '', '', 1, 0D);
        asserterror H.Validate(V3, 7);
        Refused('>A&<C');
        asserterror H.Validate(V6, 7);
        Refused('A*|B');
        asserterror H.Validate(V8, 7);
        Refused('>=C&<=A');
        asserterror H.Validate(V11, 7);
        Refused('A&B');
        asserterror H.Validate(V14, 7);
        Refused('1&2');
    end;

    [Test]
    procedure Under1031TheValueIsTheSameAndTheRefusalIsGerman()
    var
        H: Record "QCF Check";
    begin
        Cells.Start();
        GlobalLanguage(1031);
        H.Validate(V18, 7);
        GlobalLanguage(1033);
        Made('V18', '', 'A', 0, 0D);

        GlobalLanguage(1031);
        asserterror H.Validate(V17, 7);
        GlobalLanguage(1033);
        Assert.ExpectedError('Das FlowField konnte nicht überprüft werden. Bei dem Ausdruck ''A*'' muss es sich um einen einzelnen Wert oder um einen Inklusivbereich zulässiger Werte (beispielsweise ''A..Z'') handeln.');
    end;
}
