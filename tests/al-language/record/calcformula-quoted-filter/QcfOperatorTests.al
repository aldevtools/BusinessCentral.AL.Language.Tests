// A lone operator, also with outer blanks, raises for every field type. An empty side of '|' or '&' raises.
codeunit 97935 "QCF Lone Operator Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cells: Codeunit "QCF Cells";

    [Test]
    procedure LoneOperatorOnCodeAndText()
    var
        H: Record "QCF Blank Head";
        O: Record "QCF Oper Head";
    begin
        Cells.SeedEight();
        asserterror H.CalcFields(XC1);
        Assert.ExpectedError('A value is expected after the ''<''.');
        asserterror H.CalcFields(XC2);
        Assert.ExpectedError('A value is expected after the ''<=''.');
        asserterror H.CalcFields(XC3);
        Assert.ExpectedError('A value is expected after the ''=''.');
        asserterror H.CalcFields(XC4);
        Assert.ExpectedError('A value is expected after the ''>''.');
        asserterror H.CalcFields(XC6);
        Assert.ExpectedError('A value is expected after the ''>=''.');
        asserterror H.CalcFields(XC7);
        Assert.ExpectedError('A value is expected after the ''<>''.');
        asserterror H.CalcFields(XT1);
        Assert.ExpectedError('A value is expected after the ''<''.');
        asserterror H.CalcFields(XT2);
        Assert.ExpectedError('A value is expected after the ''<=''.');
        asserterror H.CalcFields(XT3);
        Assert.ExpectedError('A value is expected after the ''=''.');
        asserterror H.CalcFields(XT4);
        Assert.ExpectedError('A value is expected after the ''>''.');
        asserterror O.CalcFields(T5);
        Assert.ExpectedError('A value is expected after the ''>=''.');
        asserterror O.CalcFields(T6);
        Assert.ExpectedError('A value is expected after the ''<>''.');
        asserterror O.CalcFields(P1);
        Assert.ExpectedError('A value is expected after the ''<''.');
    end;

    [Test]
    procedure LoneOperatorOnIntegerAndDecimal()
    var
        H: Record "QCF Blank Head";
        O: Record "QCF Oper Head";
    begin
        Cells.SeedEight();
        asserterror H.CalcFields(XW2);
        Assert.ExpectedError('A value is expected after the ''<''.');
        asserterror H.CalcFields(XW3);
        Assert.ExpectedError('A value is expected after the ''=''.');
        asserterror H.CalcFields(XW4);
        Assert.ExpectedError('A value is expected after the ''<>''.');
        asserterror H.CalcFields(XD3);
        Assert.ExpectedError('A value is expected after the ''>''.');
        asserterror O.CalcFields(W2);
        Assert.ExpectedError('A value is expected after the ''<=''.');
        asserterror O.CalcFields(W4);
        Assert.ExpectedError('A value is expected after the ''>''.');
        asserterror O.CalcFields(W5);
        Assert.ExpectedError('A value is expected after the ''>=''.');
        asserterror O.CalcFields(P2);
        Assert.ExpectedError('A value is expected after the ''>''.');
        asserterror O.CalcFields(D1);
        Assert.ExpectedError('A value is expected after the ''<''.');
        asserterror O.CalcFields(D2);
        Assert.ExpectedError('A value is expected after the ''<=''.');
        asserterror O.CalcFields(D3);
        Assert.ExpectedError('A value is expected after the ''=''.');
        asserterror O.CalcFields(D5);
        Assert.ExpectedError('A value is expected after the ''>=''.');
        asserterror O.CalcFields(D6);
        Assert.ExpectedError('A value is expected after the ''<>''.');
    end;

    [Test]
    procedure LoneOperatorOnOptionAndEnum()
    var
        H: Record "QCF Blank Head";
        O: Record "QCF Oper Head";
    begin
        Cells.SeedEight();
        asserterror H.CalcFields(XO1);
        Assert.ExpectedError('A value is expected after the ''=''.');
        asserterror H.CalcFields(XO2);
        Assert.ExpectedError('A value is expected after the ''<>''.');
        asserterror O.CalcFields(O1);
        Assert.ExpectedError('A value is expected after the ''<''.');
        asserterror O.CalcFields(O2);
        Assert.ExpectedError('A value is expected after the ''<=''.');
        asserterror O.CalcFields(O4);
        Assert.ExpectedError('A value is expected after the ''>''.');
        asserterror O.CalcFields(O5);
        Assert.ExpectedError('A value is expected after the ''>=''.');
        asserterror O.CalcFields(E1);
        Assert.ExpectedError('A value is expected after the ''<''.');
        asserterror O.CalcFields(E2);
        Assert.ExpectedError('A value is expected after the ''<=''.');
        asserterror O.CalcFields(E3);
        Assert.ExpectedError('A value is expected after the ''=''.');
        asserterror O.CalcFields(E4);
        Assert.ExpectedError('A value is expected after the ''>''.');
        asserterror O.CalcFields(E5);
        Assert.ExpectedError('A value is expected after the ''>=''.');
        asserterror O.CalcFields(E6);
        Assert.ExpectedError('A value is expected after the ''<>''.');
    end;

    [Test]
    procedure LoneOperatorOnDateBooleanAndGuid()
    var
        O: Record "QCF Oper Head";
    begin
        Cells.SeedFour();
        asserterror O.CalcFields(X1);
        Assert.ExpectedError('A value is expected after the ''<''.');
        asserterror O.CalcFields(X2);
        Assert.ExpectedError('A value is expected after the ''<=''.');
        asserterror O.CalcFields(X3);
        Assert.ExpectedError('A value is expected after the ''=''.');
        asserterror O.CalcFields(X4);
        Assert.ExpectedError('A value is expected after the ''>''.');
        asserterror O.CalcFields(X5);
        Assert.ExpectedError('A value is expected after the ''>=''.');
        asserterror O.CalcFields(X6);
        Assert.ExpectedError('A value is expected after the ''<>''.');
        asserterror O.CalcFields(B1);
        Assert.ExpectedError('A value is expected after the ''<''.');
        asserterror O.CalcFields(B2);
        Assert.ExpectedError('A value is expected after the ''<=''.');
        asserterror O.CalcFields(B3);
        Assert.ExpectedError('A value is expected after the ''=''.');
        asserterror O.CalcFields(B4);
        Assert.ExpectedError('A value is expected after the ''>''.');
        asserterror O.CalcFields(B5);
        Assert.ExpectedError('A value is expected after the ''>=''.');
        asserterror O.CalcFields(B6);
        Assert.ExpectedError('A value is expected after the ''<>''.');
        asserterror O.CalcFields(G1);
        Assert.ExpectedError('A value is expected after the ''<''.');
        asserterror O.CalcFields(G2);
        Assert.ExpectedError('A value is expected after the ''<=''.');
        asserterror O.CalcFields(G3);
        Assert.ExpectedError('A value is expected after the ''=''.');
        asserterror O.CalcFields(G4);
        Assert.ExpectedError('A value is expected after the ''>''.');
        asserterror O.CalcFields(G5);
        Assert.ExpectedError('A value is expected after the ''>=''.');
        asserterror O.CalcFields(G6);
        Assert.ExpectedError('A value is expected after the ''<>''.');
    end;

    [Test]
    procedure AtSignAloneAndBeforeADecimal()
    var
        H: Record "QCF Blank Head";
    begin
        Cells.SeedEight();
        H.CalcFields(XC5);
        Assert.AreEqual(1, H.XC5, 'XC5');
        asserterror H.CalcFields(XW1);
        Assert.ExpectedError('The value "@" can''t be evaluated into type Integer.');
        asserterror H.CalcFields(XD1);
        Assert.ExpectedError('The value "@" can''t be evaluated into type Decimal.');
        asserterror H.CalcFields(XD2);
        Assert.ExpectedError('The value "@1.5" can''t be evaluated into type Decimal.');
    end;

    [Test]
    procedure EmptySideRaises()
    var
        O: Record "QCF Oper Head";
    begin
        Cells.SeedFour();
        asserterror O.CalcFields(S1);
        Assert.ExpectedError('The left side of ''|'' operators cannot be empty.');
        asserterror O.CalcFields(S2);
        Assert.ExpectedError('The left side of ''&'' operators cannot be empty.');
        asserterror O.CalcFields(S3);
        Assert.ExpectedError('The right side of ''|'' operators cannot be empty.');
        asserterror O.CalcFields(S4);
        Assert.ExpectedError('The right side of ''|'' operators cannot be empty.');
        asserterror O.CalcFields(S5);
        Assert.ExpectedError('The left side of ''|'' operators cannot be empty.');
        asserterror O.CalcFields(S6);
        Assert.ExpectedError('The left side of ''&'' operators cannot be empty.');
        asserterror O.CalcFields(S7);
        Assert.ExpectedError('The left side of ''|'' operators cannot be empty.');
        asserterror O.CalcFields(S8);
        Assert.ExpectedError('The left side of ''|'' operators cannot be empty.');
        asserterror O.CalcFields(S9);
        Assert.ExpectedError('The left side of ''&'' operators cannot be empty.');
    end;
}
