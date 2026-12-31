// The session language 1031. A content is read as under 1033, and the CalcFields error texts stay English.
// Business Central keeps the first reading of a Boolean formula for the field: every field here is read first by the
// test that asserts it. Not measured: a Boolean Yes or No content under 1031 after another field read the same text.
codeunit 97937 "QCF Language Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cells: Codeunit "QCF Cells";

    [Test]
    procedure DecimalAndDateContentsUnder1031()
    var
        H: Record "QCF Lang Head";
    begin
        Cells.SeedThree();
        GlobalLanguage(1031);
        H.CalcFields(D1, D2, D3, D4, X1, X2);
        GlobalLanguage(1033);
        Assert.AreEqual(2, H.D1, 'D1');
        Assert.AreEqual(4, H.D2, 'D2');
        Assert.AreEqual(4, H.D3, 'D3');
        Assert.AreEqual(7, H.D4, 'D4');
        Assert.AreEqual(2, H.X1, 'X1');
        Assert.AreEqual(2, H.X2, 'X2');
    end;

    [Test]
    procedure TheFirstReadingOfAFormulaIsKept()
    var
        H: Record "QCF Lang Head";
        First: Decimal;
    begin
        Cells.SeedThree();
        H.CalcFields(B1);
        First := H.B1;
        GlobalLanguage(1031);
        H.CalcFields(B1);
        GlobalLanguage(1033);
        Assert.AreEqual(2, First, 'B1 under 1033');
        Assert.AreEqual(2, H.B1, 'B1 under 1031');

        GlobalLanguage(1031);
        H.CalcFields(B2);
        First := H.B2;
        GlobalLanguage(1033);
        H.CalcFields(B2);
        Assert.AreEqual(2, First, 'B2 under 1031');
        Assert.AreEqual(2, H.B2, 'B2 under 1033');

        GlobalLanguage(1031);
        H.CalcFields(E1);
        First := H.E1;
        GlobalLanguage(1033);
        H.CalcFields(E1);
        Assert.AreEqual(2, First, 'E1 under 1031');
        Assert.AreEqual(2, H.E1, 'E1 under 1033');

        GlobalLanguage(1031);
        H.CalcFields(E2);
        First := H.E2;
        GlobalLanguage(1033);
        H.CalcFields(E2);
        Assert.AreEqual(4, First, 'E2 under 1031');
        Assert.AreEqual(4, H.E2, 'E2 under 1033');
    end;

    [Test]
    procedure EqualsYesFirstReadUnder1031Raises()
    var
        H: Record "QCF Lang Head";
    begin
        Cells.SeedThree();
        GlobalLanguage(1031);
        asserterror H.CalcFields(B3);
        GlobalLanguage(1033);
        Assert.ExpectedError('The value "Yes" can''t be evaluated into type Boolean.');
    end;

    [Test]
    procedure YesAndNoFirstReadUnder1031Raise()
    var
        H: Record "QCF Lang Head";
    begin
        Cells.SeedFour();
        GlobalLanguage(1031);
        asserterror H.CalcFields(L7);
        Assert.ExpectedError('The value "Yes" can''t be evaluated into type Boolean.');
        asserterror H.CalcFields(L8);
        Assert.ExpectedError('The value "No" can''t be evaluated into type Boolean.');
        asserterror H.CalcFields(L9);
        Assert.ExpectedError('The value "No" can''t be evaluated into type Boolean.');
        asserterror H.CalcFields(L10);
        Assert.ExpectedError('The value "No" can''t be evaluated into type Boolean.');
        GlobalLanguage(1033);
    end;

    [Test]
    procedure BlankThatIsNoValueRaisesUnder1031()
    var
        H: Record "QCF Lang Head";
    begin
        Cells.SeedFour();
        GlobalLanguage(1031);
        asserterror H.CalcFields(L14);
        Assert.ExpectedError('The value " " can''t be evaluated into type Integer.');
        asserterror H.CalcFields(L15);
        Assert.ExpectedError('The value "" can''t be evaluated into type Boolean.');
        GlobalLanguage(1033);
    end;

    [Test]
    procedure BlankContentValuesUnder1031()
    var
        H: Record "QCF Lang Head";
    begin
        Cells.SeedFour();
        GlobalLanguage(1031);
        H.CalcFields(L11, L12, L13);
        GlobalLanguage(1033);
        Assert.AreEqual(1, H.L11, 'L11');
        Assert.AreEqual(2, H.L12, 'L12');
        Assert.AreEqual(9, H.L13, 'L13');
    end;

    [Test]
    procedure ErrorTextsStayEnglishUnder1031()
    var
        H: Record "QCF Lang Head";
    begin
        Cells.SeedFour();
        GlobalLanguage(1031);
        asserterror H.CalcFields(S1G);
        Assert.ExpectedError('The left side of ''|'' operators cannot be empty.');
        asserterror H.CalcFields(L1);
        Assert.ExpectedError('A value is expected after the ''<''.');
        asserterror H.CalcFields(L2);
        Assert.ExpectedError('The value "abc" can''t be evaluated into type Decimal.');
        asserterror H.CalcFields(L3);
        Assert.ExpectedError('The format of the Date ''2026-13-01'' does not match your device''s date settings.');
        asserterror H.CalcFields(L4);
        Assert.ExpectedError('Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.');
        asserterror H.CalcFields(L5);
        Assert.ExpectedError('The value "zz" can''t be evaluated into type Boolean.');
        asserterror H.CalcFields(L6);
        Assert.ExpectedError('''zz'' is not an option. The existing options are: Alpha,Beta,Gamma');
        asserterror H.CalcFields(L16);
        Assert.ExpectedError('The format of the Date ''abc'' does not match your device''s date settings.');
        GlobalLanguage(1033);
    end;

    [Test]
    procedure ContentValuesUnder1031()
    var
        H: Record "QCF Lang Head";
    begin
        Cells.SeedEight();
        GlobalLanguage(1031);
        H.CalcFields(LD5G, LW1G, LW2G, LC1G, LC2G, LC3G, LC4G, LT1G, LT2G, LX1G, LO1G, LE1G, LG1G);
        GlobalLanguage(1033);
        Assert.AreEqual(32, H.LD5G, 'LD5G');
        Assert.AreEqual(204, H.LW1G, 'LW1G');
        Assert.AreEqual(102, H.LW2G, 'LW2G');
        Assert.AreEqual(244, H.LC1G, 'LC1G');
        Assert.AreEqual(95, H.LC2G, 'LC2G');
        Assert.AreEqual(6, H.LC3G, 'LC3G');
        Assert.AreEqual(2, H.LC4G, 'LC4G');
        Assert.AreEqual(68, H.LT1G, 'LT1G');
        Assert.AreEqual(130, H.LT2G, 'LT2G');
        Assert.AreEqual(146, H.LX1G, 'LX1G');
        Assert.AreEqual(146, H.LO1G, 'LO1G');
        Assert.AreEqual(219, H.LE1G, 'LE1G');
        Assert.AreEqual(146, H.LG1G, 'LG1G');
    end;

    [Test]
    procedure ContentErrorsUnder1031()
    var
        H: Record "QCF Lang Head";
    begin
        Cells.SeedEight();
        GlobalLanguage(1031);
        asserterror H.CalcFields(LW3G);
        Assert.ExpectedError('The value "abc" can''t be evaluated into type Integer.');
        asserterror H.CalcFields(LW4G);
        Assert.ExpectedError('The value "@1" can''t be evaluated into type Integer.');
        asserterror H.CalcFields(LC5G);
        Assert.ExpectedError('The length of the string is 11, but it must be less than or equal to 10 characters. Value: 12345678901');
        asserterror H.CalcFields(LC6G);
        Assert.ExpectedError('The length of the string is 11, but it must be less than or equal to 10 characters. Value: 12345678901');
        asserterror H.CalcFields(LT3G);
        Assert.ExpectedError('The length of the string is 11, but it must be less than or equal to 10 characters. Value: 12345678901');
        asserterror H.CalcFields(LT4G);
        Assert.ExpectedError('The length of the string is 11, but it must be less than or equal to 10 characters. Value: 12345678901');
        asserterror H.CalcFields(LO2G);
        Assert.ExpectedError('''zz'' is not an option. The existing options are: ,A,B');
        asserterror H.CalcFields(LS1G);
        Assert.ExpectedError('A '')'' is missing.');
        asserterror H.CalcFields(LS2G);
        Assert.ExpectedError('Both sides of the range (''..'') cannot be empty.');
        asserterror H.CalcFields(LS3G);
        Assert.ExpectedError('The right side of ''|'' operators cannot be empty.');
        GlobalLanguage(1033);
    end;
}
