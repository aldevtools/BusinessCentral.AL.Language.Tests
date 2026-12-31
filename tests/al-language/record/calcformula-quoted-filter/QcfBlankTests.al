// A content of blanks only is one value for each field type, and outer blanks of any other content are dropped.
// Every step seeds again, because asserterror rolls the rows back.
codeunit 97934 "QCF Blank Text Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cells: Codeunit "QCF Cells";

    [Test]
    procedure BlankAndOuterBlanksOnCode()
    var
        H: Record "QCF Blank Head";
    begin
        Cells.SeedEight();
        H.CalcFields(BC1, BC2, BC3, BC4, BC5, BC6, BC7);
        Assert.AreEqual(1, H.BC1, 'BC1');
        Assert.AreEqual(1, H.BC2, 'BC2');
        Assert.AreEqual(2, H.BC3, 'BC3');
        Assert.AreEqual(2, H.BC4, 'BC4');
        Assert.AreEqual(1, H.BC5, 'BC5');
        Assert.AreEqual(6, H.BC6, 'BC6');
        Assert.AreEqual(244, H.BC7, 'BC7');
    end;

    [Test]
    procedure BlankAndOuterBlanksOnText()
    var
        H: Record "QCF Blank Head";
    begin
        Cells.SeedEight();
        H.CalcFields(BT1, BT2, BT3, BT4, BT5, BT6, BT7, BT8);
        Assert.AreEqual(9, H.BT1, 'BT1');
        Assert.AreEqual(9, H.BT2, 'BT2');
        Assert.AreEqual(18, H.BT3, 'BT3');
        Assert.AreEqual(18, H.BT4, 'BT4');
        Assert.AreEqual(9, H.BT5, 'BT5');
        Assert.AreEqual(22, H.BT6, 'BT6');
        Assert.AreEqual(68, H.BT7, 'BT7');
        Assert.AreEqual(18, H.BT8, 'BT8');
    end;

    [Test]
    procedure BlankAndOuterBlanksOnIntegerDecimalDateBooleanAndGuid()
    var
        H: Record "QCF Blank Head";
    begin
        Cells.SeedEight();
        H.CalcFields(BW2, BW3, BD2, BX1, BX2, BB2, BG2);
        Assert.AreEqual(34, H.BW2, 'BW2');
        Assert.AreEqual(34, H.BW3, 'BW3');
        Assert.AreEqual(130, H.BD2, 'BD2');
        Assert.AreEqual(73, H.BX1, 'BX1');
        Assert.AreEqual(73, H.BX2, 'BX2');
        Assert.AreEqual(170, H.BB2, 'BB2');
        Assert.AreEqual(146, H.BG2, 'BG2');
    end;

    [Test]
    procedure BlankThatIsNoValueRaises()
    var
        H: Record "QCF Blank Head";
    begin
        Cells.SeedEight();
        asserterror H.CalcFields(BW1);
        Assert.ExpectedError('The value " " can''t be evaluated into type Integer.');
        Cells.SeedEight();
        asserterror H.CalcFields(BW4);
        Assert.ExpectedError('The value "" can''t be evaluated into type Integer.');
        Cells.SeedEight();
        asserterror H.CalcFields(BD1);
        Assert.ExpectedError('The value " " can''t be evaluated into type Decimal.');
        Cells.SeedEight();
        asserterror H.CalcFields(BD3);
        Assert.ExpectedError('The value "" can''t be evaluated into type Decimal.');
        Cells.SeedEight();
        asserterror H.CalcFields(BB1);
        Assert.ExpectedError('The value "" can''t be evaluated into type Boolean.');
        Cells.SeedEight();
        asserterror H.CalcFields(BG1);
        Assert.ExpectedError('Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
    end;

    [Test]
    procedure BlankAndOuterBlanksOnOptionAndEnum()
    var
        H: Record "QCF Blank Head";
    begin
        Cells.SeedEight();
        H.CalcFields(BO1, BO2, BO3, BO4, BO7, BP2, BP3, BE1, BE2, BE3, BE4, BF2, BF3);
        Assert.AreEqual(73, H.BO1, 'BO1');
        Assert.AreEqual(146, H.BO2, 'BO2');
        Assert.AreEqual(146, H.BO3, 'BO3');
        Assert.AreEqual(73, H.BO4, 'BO4');
        Assert.AreEqual(73, H.BO7, 'BO7');
        Assert.AreEqual(146, H.BP2, 'BP2');
        Assert.AreEqual(146, H.BP3, 'BP3');
        Assert.AreEqual(73, H.BE1, 'BE1');
        Assert.AreEqual(146, H.BE2, 'BE2');
        Assert.AreEqual(146, H.BE3, 'BE3');
        Assert.AreEqual(73, H.BE4, 'BE4');
        Assert.AreEqual(146, H.BF2, 'BF2');
        Assert.AreEqual(146, H.BF3, 'BF3');
    end;

    [Test]
    procedure BlankOnOptionAndEnumWithoutABlankMemberRaises()
    var
        H: Record "QCF Blank Head";
    begin
        Cells.SeedEight();
        asserterror H.CalcFields(BP1);
        Assert.ExpectedError(''' '' is not an option. The existing options are: Alpha,Beta,Gamma');
        Cells.SeedEight();
        asserterror H.CalcFields(BP4);
        Assert.ExpectedError(''''' is not an option. The existing options are: Alpha,Beta,Gamma');
        Cells.SeedEight();
        asserterror H.CalcFields(BQ1);
        Assert.ExpectedError(''' '' is not an option. The existing options are: ,A,B');
        Cells.SeedEight();
        asserterror H.CalcFields(BQ2);
        Assert.ExpectedError(''''' is not an option. The existing options are: ,A,B');
        Cells.SeedEight();
        asserterror H.CalcFields(BF1);
        Assert.ExpectedError(''' '' is not an option. The existing options are: Alpha,Beta,Gamma');
        Cells.SeedEight();
        asserterror H.CalcFields(BF4);
        Assert.ExpectedError(''''' is not an option. The existing options are: Alpha,Beta,Gamma');
    end;

    [Test]
    procedure OuterBlanksKeepTheOperatorErrorsOnOptionAndEnum()
    var
        H: Record "QCF Blank Head";
    begin
        Cells.SeedEight();
        asserterror H.CalcFields(BO5);
        Assert.ExpectedError('The left side of ''|'' operators cannot be empty.');
        Cells.SeedEight();
        asserterror H.CalcFields(BO6);
        Assert.ExpectedError('A value is expected after the ''<>''.');
        Cells.SeedEight();
        asserterror H.CalcFields(BE5);
        Assert.ExpectedError('The left side of ''|'' operators cannot be empty.');
    end;
}
