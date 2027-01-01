// The session language 1031. A content that can be read gives the same rows as under 1033. The CalcFields error texts
// are German, except the text of a string that is too long, and they follow the language of each call.
// Business Central keeps the first reading of a Boolean formula for the field: every field here is read first by the
// test that asserts it. Not measured: a Boolean Yes or No content under 1031 after another field read the same text.
codeunit 97878 "QCF Language Tests"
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
        Assert.ExpectedError('Der Wert „Yes“ kann nicht in Typ Boolean ausgewertet werden.');
    end;

    [Test]
    procedure YesAndNoFirstReadUnder1031Raise()
    var
        H: Record "QCF Lang Head";
    begin
        Cells.SeedFour();
        GlobalLanguage(1031);
        asserterror H.CalcFields(L7);
        Assert.ExpectedError('Der Wert „Yes“ kann nicht in Typ Boolean ausgewertet werden.');
        asserterror H.CalcFields(L8);
        Assert.ExpectedError('Der Wert „No“ kann nicht in Typ Boolean ausgewertet werden.');
        asserterror H.CalcFields(L9);
        Assert.ExpectedError('Der Wert „No“ kann nicht in Typ Boolean ausgewertet werden.');
        asserterror H.CalcFields(L10);
        Assert.ExpectedError('Der Wert „No“ kann nicht in Typ Boolean ausgewertet werden.');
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
        Assert.ExpectedError('Der Wert „ “ kann nicht in Typ Integer ausgewertet werden.');
        asserterror H.CalcFields(L15);
        Assert.ExpectedError('Der Wert „“ kann nicht in Typ Boolean ausgewertet werden.');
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
    procedure ErrorTextsAreGermanUnder1031()
    var
        H: Record "QCF Lang Head";
    begin
        Cells.SeedFour();
        GlobalLanguage(1031);
        asserterror H.CalcFields(S1G);
        Assert.ExpectedError('Die linke Seite von ''|''-Operatoren darf nicht leer sein.');
        asserterror H.CalcFields(L1);
        Assert.ExpectedError('Nach ''<'' wird ein Wert erwartet.');
        asserterror H.CalcFields(L2);
        Assert.ExpectedError('Der Wert „abc“ kann nicht in Typ Decimal ausgewertet werden.');
        asserterror H.CalcFields(L3);
        Assert.ExpectedError('Das Format Date „2026-13-01“ stimmt nicht mit den Datumseinstellungen Ihres Geräts überein.');
        asserterror H.CalcFields(L4);
        Assert.ExpectedError('Ungültiges Format der GUID-Zeichenfolge. Das richtige Format der GUID-Zeichenfolge ist: CDEF7890-ABCD-0123-1234-567890ABCDEF, wobei 0-9 und A-F Ziffern in hexadezimaler Schreibweise darstellen.');
        asserterror H.CalcFields(L5);
        Assert.ExpectedError('Der Wert „zz“ kann nicht in Typ Boolean ausgewertet werden.');
        asserterror H.CalcFields(L6);
        Assert.ExpectedError('''zz'' ist keine Option. Die vorhandenen Optionen sind: Alpha,Beta,Gamma');
        asserterror H.CalcFields(L16);
        Assert.ExpectedError('Das Format Date „abc“ stimmt nicht mit den Datumseinstellungen Ihres Geräts überein.');
        GlobalLanguage(1033);
        asserterror H.CalcFields(L6);
        Assert.ExpectedError('''zz'' is not an option. The existing options are: Alpha,Beta,Gamma');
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
        Assert.ExpectedError('Der Wert „abc“ kann nicht in Typ Integer ausgewertet werden.');
        asserterror H.CalcFields(LW4G);
        Assert.ExpectedError('Der Wert „@1“ kann nicht in Typ Integer ausgewertet werden.');
        asserterror H.CalcFields(LC5G);
        Assert.ExpectedError('The length of the string is 11, but it must be less than or equal to 10 characters. Value: 12345678901');
        asserterror H.CalcFields(LC6G);
        Assert.ExpectedError('The length of the string is 11, but it must be less than or equal to 10 characters. Value: 12345678901');
        asserterror H.CalcFields(LT3G);
        Assert.ExpectedError('The length of the string is 11, but it must be less than or equal to 10 characters. Value: 12345678901');
        asserterror H.CalcFields(LT4G);
        Assert.ExpectedError('The length of the string is 11, but it must be less than or equal to 10 characters. Value: 12345678901');
        asserterror H.CalcFields(LO2G);
        Assert.ExpectedError('''zz'' ist keine Option. Die vorhandenen Optionen sind:  ,A,B');
        asserterror H.CalcFields(LS1G);
        Assert.ExpectedError('Eine schließende Klammer fehlt.');
        asserterror H.CalcFields(LS2G);
        Assert.ExpectedError('Es dürfen nicht beide Seiten des Bereichs (''..'') leer sein.');
        asserterror H.CalcFields(LS3G);
        Assert.ExpectedError('Die rechte Seite von ''|''-Operatoren darf nicht leer sein.');
        GlobalLanguage(1033);
        asserterror H.CalcFields(LO2G);
        Assert.ExpectedError('''zz'' is not an option. The existing options are:  ,A,B');
        asserterror H.CalcFields(LS3G);
        Assert.ExpectedError('The right side of ''|'' operators cannot be empty.');
    end;
}
