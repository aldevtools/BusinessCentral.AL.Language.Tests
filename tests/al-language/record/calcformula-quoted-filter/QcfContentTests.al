// Contents with a value or an expression, read under 1033.
codeunit 97877 "QCF Content Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cells: Codeunit "QCF Cells";

    [Test]
    procedure DecimalIntegerDateAndGuidContents()
    var
        H: Record "QCF Blank Head";
    begin
        Cells.SeedEight();
        H.CalcFields(LD1, LD2, LD3, LD4, LD5, LW1, LW2, LX1, LX2, LG1);
        Assert.AreEqual(8, H.LD1, 'LD1');
        Assert.AreEqual(16, H.LD2, 'LD2');
        Assert.AreEqual(52, H.LD3, 'LD3');
        Assert.AreEqual(223, H.LD4, 'LD4');
        Assert.AreEqual(32, H.LD5, 'LD5');
        Assert.AreEqual(204, H.LW1, 'LW1');
        Assert.AreEqual(102, H.LW2, 'LW2');
        Assert.AreEqual(146, H.LX1, 'LX1');
        Assert.AreEqual(18, H.LX2, 'LX2');
        Assert.AreEqual(146, H.LG1, 'LG1');
    end;

    [Test]
    procedure CodeTextOptionEnumAndBooleanContents()
    var
        H: Record "QCF Blank Head";
    begin
        Cells.SeedEight();
        H.CalcFields(LC1, LC2, LC3, LC4, LT1, LT2, LB2, LO1, LE1);
        Assert.AreEqual(244, H.LC1, 'LC1');
        Assert.AreEqual(95, H.LC2, 'LC2');
        Assert.AreEqual(6, H.LC3, 'LC3');
        Assert.AreEqual(2, H.LC4, 'LC4');
        Assert.AreEqual(68, H.LT1, 'LT1');
        Assert.AreEqual(130, H.LT2, 'LT2');
        Assert.AreEqual(170, H.LB2, 'LB2');
        Assert.AreEqual(146, H.LO1, 'LO1');
        Assert.AreEqual(219, H.LE1, 'LE1');
    end;

    [Test]
    procedure ContentThatCannotBeReadRaises()
    var
        H: Record "QCF Blank Head";
    begin
        Cells.SeedEight();
        asserterror H.CalcFields(LW3);
        Assert.ExpectedError('The value "abc" can''t be evaluated into type Integer.');
        asserterror H.CalcFields(LW4);
        Assert.ExpectedError('The value "@1" can''t be evaluated into type Integer.');
        asserterror H.CalcFields(LC5);
        Assert.ExpectedError('The length of the string is 11, but it must be less than or equal to 10 characters. Value: 12345678901');
        asserterror H.CalcFields(LC6);
        Assert.ExpectedError('The length of the string is 11, but it must be less than or equal to 10 characters. Value: 12345678901');
        asserterror H.CalcFields(LT3);
        Assert.ExpectedError('The length of the string is 11, but it must be less than or equal to 10 characters. Value: 12345678901');
        asserterror H.CalcFields(LT4);
        Assert.ExpectedError('The length of the string is 11, but it must be less than or equal to 10 characters. Value: 12345678901');
        asserterror H.CalcFields(LB1);
        Assert.ExpectedError('The value "Ja" can''t be evaluated into type Boolean.');
        asserterror H.CalcFields(LO2);
        Assert.ExpectedError('''zz'' is not an option. The existing options are:  ,A,B');
        asserterror H.CalcFields(LS1);
        Assert.ExpectedError('A '')'' is missing.');
        asserterror H.CalcFields(LS2);
        Assert.ExpectedError('Both sides of the range (''..'') cannot be empty.');
        asserterror H.CalcFields(LS3);
        Assert.ExpectedError('The right side of ''|'' operators cannot be empty.');

        // The same fields under 1031: the text follows the language of the call, not of the first one.
        GlobalLanguage(1031);
        asserterror H.CalcFields(LW3);
        Assert.ExpectedError('Der Wert „abc“ kann nicht in Typ Integer ausgewertet werden.');
        asserterror H.CalcFields(LO2);
        Assert.ExpectedError('''zz'' ist keine Option. Die vorhandenen Optionen sind:  ,A,B');
        asserterror H.CalcFields(LS1);
        Assert.ExpectedError('Eine schließende Klammer fehlt.');
        asserterror H.CalcFields(LS3);
        Assert.ExpectedError('Die rechte Seite von ''|''-Operatoren darf nicht leer sein.');
        GlobalLanguage(1033);
    end;
}
