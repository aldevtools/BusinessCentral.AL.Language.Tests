// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-decimalplaces-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autoformattype-property
// Scope: in-scope
// Fixtures used: codeunit Assert; own objects of DecimalFormatFixtures.al; Currency 'FFD' (own row of the Base Application table:
//   rounding 0.001 / 0.0001, decimal places '3:3' amount and '4:4' unit amount)
// Probe: AL Runner issues 12466 and 12050. Each test sets one field, reads it through several calls and compares all of them in
//   one string of name=text cells, so one failure shows every cell.
// Fields of table "FFE Row" by AutoFormatType, expression form and DecimalPlaces, over the values 0, -0.00004, -1234.5
//   and 1234.12345678: format numbers, StrSubstNo, format strings, and positive and negative lengths.
//   Every expected value was measured on a local BC 28.5 (Linux, W1, en-US session) and generated from that result by a script.
//   BC 27 was not measured before this file.
//   Not measured: other languages, negative values for the fields of table "FFD Row", a currency with other decimal places,
//   General Ledger Setup other than the W1 default, RecordRef values of table "FFE Row", page display of table "FFE Row".
// BC versions: 27, 28, 29 by CI
codeunit 95052 "FFE Field Format Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Out: TextBuilder;

    [Test]
    procedure A1Cur_FormatNumbers()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.A1Cur := 0;
        R.Modify();
        Cell('Zero f', Format(R.A1Cur));
        Cell('Zero f1', Format(R.A1Cur, 0, 1));
        Cell('Zero f2', Format(R.A1Cur, 0, 2));
        Cell('Zero f9', Format(R.A1Cur, 0, 9));
        Cell('Zero ss', StrSubstNo('%1', R.A1Cur));
        R.A1Cur := -0.00004;
        R.Modify();
        Cell('TinyNegative f', Format(R.A1Cur));
        Cell('TinyNegative f1', Format(R.A1Cur, 0, 1));
        Cell('TinyNegative f2', Format(R.A1Cur, 0, 2));
        Cell('TinyNegative f9', Format(R.A1Cur, 0, 9));
        Cell('TinyNegative ss', StrSubstNo('%1', R.A1Cur));
        R.A1Cur := -1234.5;
        R.Modify();
        Cell('Negative f', Format(R.A1Cur));
        Cell('Negative f1', Format(R.A1Cur, 0, 1));
        Cell('Negative f2', Format(R.A1Cur, 0, 2));
        Cell('Negative f9', Format(R.A1Cur, 0, 9));
        Cell('Negative ss', StrSubstNo('%1', R.A1Cur));
        R.A1Cur := 1234.12345678;
        R.Modify();
        Cell('Positive f', Format(R.A1Cur));
        Cell('Positive f1', Format(R.A1Cur, 0, 1));
        Cell('Positive f2', Format(R.A1Cur, 0, 2));
        Cell('Positive f9', Format(R.A1Cur, 0, 9));
        Cell('Positive ss', StrSubstNo('%1', R.A1Cur));
        Assert.AreEqual(
                'Zero f=0.000|' +
                'Zero f1=0.000|' +
                'Zero f2=0.000|' +
                'Zero f9=0.000|' +
                'Zero ss=0.000|' +
                'TinyNegative f=-0.000|' +
                'TinyNegative f1=-0.000|' +
                'TinyNegative f2=-0.000|' +
                'TinyNegative f9=-0.000|' +
                'TinyNegative ss=-0.000|' +
                'Negative f=-1,234.500|' +
                'Negative f1=-1234.500|' +
                'Negative f2=-1234.500|' +
                'Negative f9=-1234.500|' +
                'Negative ss=-1,234.500|' +
                'Positive f=1,234.123|' +
                'Positive f1=1234.123|' +
                'Positive f2=1234.123|' +
                'Positive f9=1234.123|' +
                'Positive ss=1,234.123|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure A1Cur_FormatStrings()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.A1Cur := 0;
        R.Modify();
        Cell('Zero sf0', Format(R.A1Cur, 0, '<Standard Format,0>'));
        Cell('Zero sf1', Format(R.A1Cur, 0, '<Standard Format,1>'));
        Cell('Zero sf2', Format(R.A1Cur, 0, '<Standard Format,2>'));
        Cell('Zero sign', Format(R.A1Cur, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('Zero intdec3', Format(R.A1Cur, 0, '<Integer><Decimals,3>'));
        R.A1Cur := -0.00004;
        R.Modify();
        Cell('TinyNegative sf0', Format(R.A1Cur, 0, '<Standard Format,0>'));
        Cell('TinyNegative sf1', Format(R.A1Cur, 0, '<Standard Format,1>'));
        Cell('TinyNegative sf2', Format(R.A1Cur, 0, '<Standard Format,2>'));
        Cell('TinyNegative sign', Format(R.A1Cur, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('TinyNegative intdec3', Format(R.A1Cur, 0, '<Integer><Decimals,3>'));
        R.A1Cur := -1234.5;
        R.Modify();
        Cell('Negative sf0', Format(R.A1Cur, 0, '<Standard Format,0>'));
        Cell('Negative sf1', Format(R.A1Cur, 0, '<Standard Format,1>'));
        Cell('Negative sf2', Format(R.A1Cur, 0, '<Standard Format,2>'));
        Cell('Negative sign', Format(R.A1Cur, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('Negative intdec3', Format(R.A1Cur, 0, '<Integer><Decimals,3>'));
        R.A1Cur := 1234.12345678;
        R.Modify();
        Cell('Positive sf0', Format(R.A1Cur, 0, '<Standard Format,0>'));
        Cell('Positive sf1', Format(R.A1Cur, 0, '<Standard Format,1>'));
        Cell('Positive sf2', Format(R.A1Cur, 0, '<Standard Format,2>'));
        Cell('Positive sign', Format(R.A1Cur, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('Positive intdec3', Format(R.A1Cur, 0, '<Integer><Decimals,3>'));
        Assert.AreEqual(
                'Zero sf0=0.000|' +
                'Zero sf1=0.000|' +
                'Zero sf2=0.000|' +
                'Zero sign=0.000|' +
                'Zero intdec3=0.00|' +
                'TinyNegative sf0=-0.000|' +
                'TinyNegative sf1=-0.000|' +
                'TinyNegative sf2=-0.000|' +
                'TinyNegative sign=-0.000|' +
                'TinyNegative intdec3=0.00|' +
                'Negative sf0=-1,234.500|' +
                'Negative sf1=-1234.500|' +
                'Negative sf2=-1234.500|' +
                'Negative sign=-1,234.500|' +
                'Negative intdec3=1234.50|' +
                'Positive sf0=1,234.123|' +
                'Positive sf1=1234.123|' +
                'Positive sf2=1234.123|' +
                'Positive sign=1,234.123|' +
                'Positive intdec3=1234***|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure A1Cur_Lengths()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.A1Cur := 0;
        R.Modify();
        Cell('Zero len3', Format(R.A1Cur, 3));
        Cell('Zero lenm14', Format(R.A1Cur, -14));
        Cell('Zero len14n2', Format(R.A1Cur, 14, 2));
        Cell('Zero len14n9', Format(R.A1Cur, 14, 9));
        R.A1Cur := -0.00004;
        R.Modify();
        Cell('TinyNegative len3', Format(R.A1Cur, 3));
        Cell('TinyNegative lenm14', Format(R.A1Cur, -14));
        Cell('TinyNegative len14n2', Format(R.A1Cur, 14, 2));
        Cell('TinyNegative len14n9', Format(R.A1Cur, 14, 9));
        R.A1Cur := -1234.5;
        R.Modify();
        Cell('Negative len3', Format(R.A1Cur, 3));
        Cell('Negative lenm14', Format(R.A1Cur, -14));
        Cell('Negative len14n2', Format(R.A1Cur, 14, 2));
        Cell('Negative len14n9', Format(R.A1Cur, 14, 9));
        R.A1Cur := 1234.12345678;
        R.Modify();
        Cell('Positive len3', Format(R.A1Cur, 3));
        Cell('Positive lenm14', Format(R.A1Cur, -14));
        Cell('Positive len14n2', Format(R.A1Cur, 14, 2));
        Cell('Positive len14n9', Format(R.A1Cur, 14, 9));
        Assert.AreEqual(
                'Zero len3=0.0|' +
                'Zero lenm14=0.000|' +
                'Zero len14n2=         0.000|' +
                'Zero len14n9=         0.000|' +
                'TinyNegative len3=-0.|' +
                'TinyNegative lenm14=-0.000|' +
                'TinyNegative len14n2=        -0.000|' +
                'TinyNegative len14n9=        -0.000|' +
                'Negative len3=-1,|' +
                'Negative lenm14=-1,234.500|' +
                'Negative len14n2=     -1234.500|' +
                'Negative len14n9=     -1234.500|' +
                'Positive len3=1,2|' +
                'Positive lenm14=1,234.123|' +
                'Positive len14n2=      1234.123|' +
                'Positive len14n9=      1234.123|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure U1_FormatNumbers()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.U1 := 0;
        R.Modify();
        Cell('Zero f', Format(R.U1));
        Cell('Zero f1', Format(R.U1, 0, 1));
        Cell('Zero f2', Format(R.U1, 0, 2));
        Cell('Zero f9', Format(R.U1, 0, 9));
        Cell('Zero ss', StrSubstNo('%1', R.U1));
        R.U1 := -0.00004;
        R.Modify();
        Cell('TinyNegative f', Format(R.U1));
        Cell('TinyNegative f1', Format(R.U1, 0, 1));
        Cell('TinyNegative f2', Format(R.U1, 0, 2));
        Cell('TinyNegative f9', Format(R.U1, 0, 9));
        Cell('TinyNegative ss', StrSubstNo('%1', R.U1));
        R.U1 := -1234.5;
        R.Modify();
        Cell('Negative f', Format(R.U1));
        Cell('Negative f1', Format(R.U1, 0, 1));
        Cell('Negative f2', Format(R.U1, 0, 2));
        Cell('Negative f9', Format(R.U1, 0, 9));
        Cell('Negative ss', StrSubstNo('%1', R.U1));
        R.U1 := 1234.12345678;
        R.Modify();
        Cell('Positive f', Format(R.U1));
        Cell('Positive f1', Format(R.U1, 0, 1));
        Cell('Positive f2', Format(R.U1, 0, 2));
        Cell('Positive f9', Format(R.U1, 0, 9));
        Cell('Positive ss', StrSubstNo('%1', R.U1));
        Assert.AreEqual(
#if BC28PLUS
                'Zero f=0.00|' +
                'Zero f1=0.00|' +
                'Zero f2=0.00|' +
                'Zero f9=0.00|' +
                'Zero ss=0.00|' +
                'TinyNegative f=-0.00|' +
                'TinyNegative f1=-0.00|' +
                'TinyNegative f2=-0.00|' +
                'TinyNegative f9=-0.00|' +
                'TinyNegative ss=-0.00|' +
                'Negative f=-1,234.50|' +
                'Negative f1=-1234.50|' +
                'Negative f2=-1234.50|' +
                'Negative f9=-1234.50|' +
                'Negative ss=-1,234.50|' +
                'Positive f=1,234.12|' +
                'Positive f1=1234.12|' +
                'Positive f2=1234.12|' +
                'Positive f9=1234.12|' +
                'Positive ss=1,234.12|',
#else
                // BC 27 applies no default places for AutoFormatType 1 without an expression.
                'Zero f=0|' +
                'Zero f1=0|' +
                'Zero f2=0|' +
                'Zero f9=0|' +
                'Zero ss=0|' +
                'TinyNegative f=-0.00004|' +
                'TinyNegative f1=-0.00004|' +
                'TinyNegative f2=-0.00004|' +
                'TinyNegative f9=-0.00004|' +
                'TinyNegative ss=-0.00004|' +
                'Negative f=-1,234.5|' +
                'Negative f1=-1234.5|' +
                'Negative f2=-1234.5|' +
                'Negative f9=-1234.5|' +
                'Negative ss=-1,234.5|' +
                'Positive f=1,234.12345678|' +
                'Positive f1=1234.12345678|' +
                'Positive f2=1234.12345678|' +
                'Positive f9=1234.12345678|' +
                'Positive ss=1,234.12345678|',
#endif
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure U1_FormatStrings()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.U1 := 0;
        R.Modify();
        Cell('Zero sf0', Format(R.U1, 0, '<Standard Format,0>'));
        Cell('Zero sf1', Format(R.U1, 0, '<Standard Format,1>'));
        Cell('Zero sf2', Format(R.U1, 0, '<Standard Format,2>'));
        Cell('Zero sign', Format(R.U1, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('Zero intdec3', Format(R.U1, 0, '<Integer><Decimals,3>'));
        R.U1 := -0.00004;
        R.Modify();
        Cell('TinyNegative sf0', Format(R.U1, 0, '<Standard Format,0>'));
        Cell('TinyNegative sf1', Format(R.U1, 0, '<Standard Format,1>'));
        Cell('TinyNegative sf2', Format(R.U1, 0, '<Standard Format,2>'));
        Cell('TinyNegative sign', Format(R.U1, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('TinyNegative intdec3', Format(R.U1, 0, '<Integer><Decimals,3>'));
        R.U1 := -1234.5;
        R.Modify();
        Cell('Negative sf0', Format(R.U1, 0, '<Standard Format,0>'));
        Cell('Negative sf1', Format(R.U1, 0, '<Standard Format,1>'));
        Cell('Negative sf2', Format(R.U1, 0, '<Standard Format,2>'));
        Cell('Negative sign', Format(R.U1, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('Negative intdec3', Format(R.U1, 0, '<Integer><Decimals,3>'));
        R.U1 := 1234.12345678;
        R.Modify();
        Cell('Positive sf0', Format(R.U1, 0, '<Standard Format,0>'));
        Cell('Positive sf1', Format(R.U1, 0, '<Standard Format,1>'));
        Cell('Positive sf2', Format(R.U1, 0, '<Standard Format,2>'));
        Cell('Positive sign', Format(R.U1, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('Positive intdec3', Format(R.U1, 0, '<Integer><Decimals,3>'));
        Assert.AreEqual(
#if BC28PLUS
                'Zero sf0=0.00|' +
                'Zero sf1=0.00|' +
                'Zero sf2=0.00|' +
                'Zero sign=0.00|' +
                'Zero intdec3=0.00|' +
                'TinyNegative sf0=-0.00|' +
                'TinyNegative sf1=-0.00|' +
                'TinyNegative sf2=-0.00|' +
                'TinyNegative sign=-0.00|' +
                'TinyNegative intdec3=0.00|' +
                'Negative sf0=-1,234.50|' +
                'Negative sf1=-1234.50|' +
                'Negative sf2=-1234.50|' +
                'Negative sign=-1,234.50|' +
                'Negative intdec3=1234.50|' +
                'Positive sf0=1,234.12|' +
                'Positive sf1=1234.12|' +
                'Positive sf2=1234.12|' +
                'Positive sign=1,234.12|' +
                'Positive intdec3=1234.12|',
#else
                // BC 27 applies no default places for AutoFormatType 1 without an expression.
                'Zero sf0=0|' +
                'Zero sf1=0|' +
                'Zero sf2=0|' +
                'Zero sign=0|' +
                'Zero intdec3=0.00|' +
                'TinyNegative sf0=-0.00004|' +
                'TinyNegative sf1=-0.00004|' +
                'TinyNegative sf2=-0.00004|' +
                'TinyNegative sign=-0.00004|' +
                'TinyNegative intdec3=0***|' +
                'Negative sf0=-1,234.5|' +
                'Negative sf1=-1234.5|' +
                'Negative sf2=-1234.5|' +
                'Negative sign=-1,234.5|' +
                'Negative intdec3=1234.50|' +
                'Positive sf0=1,234.12345678|' +
                'Positive sf1=1234.12345678|' +
                'Positive sf2=1234.12345678|' +
                'Positive sign=1,234.12345678|' +
                'Positive intdec3=1234***|',
#endif
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure U1_Lengths()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.U1 := 0;
        R.Modify();
        Cell('Zero len3', Format(R.U1, 3));
        Cell('Zero lenm14', Format(R.U1, -14));
        Cell('Zero len14n2', Format(R.U1, 14, 2));
        Cell('Zero len14n9', Format(R.U1, 14, 9));
        R.U1 := -0.00004;
        R.Modify();
        Cell('TinyNegative len3', Format(R.U1, 3));
        Cell('TinyNegative lenm14', Format(R.U1, -14));
        Cell('TinyNegative len14n2', Format(R.U1, 14, 2));
        Cell('TinyNegative len14n9', Format(R.U1, 14, 9));
        R.U1 := -1234.5;
        R.Modify();
        Cell('Negative len3', Format(R.U1, 3));
        Cell('Negative lenm14', Format(R.U1, -14));
        Cell('Negative len14n2', Format(R.U1, 14, 2));
        Cell('Negative len14n9', Format(R.U1, 14, 9));
        R.U1 := 1234.12345678;
        R.Modify();
        Cell('Positive len3', Format(R.U1, 3));
        Cell('Positive lenm14', Format(R.U1, -14));
        Cell('Positive len14n2', Format(R.U1, 14, 2));
        Cell('Positive len14n9', Format(R.U1, 14, 9));
        Assert.AreEqual(
#if BC28PLUS
                'Zero len3=0.0|' +
                'Zero lenm14=0.00|' +
                'Zero len14n2=          0.00|' +
                'Zero len14n9=          0.00|' +
                'TinyNegative len3=-0.|' +
                'TinyNegative lenm14=-0.00|' +
                'TinyNegative len14n2=         -0.00|' +
                'TinyNegative len14n9=         -0.00|' +
                'Negative len3=-1,|' +
                'Negative lenm14=-1,234.50|' +
                'Negative len14n2=      -1234.50|' +
                'Negative len14n9=      -1234.50|' +
                'Positive len3=1,2|' +
                'Positive lenm14=1,234.12|' +
                'Positive len14n2=       1234.12|' +
                'Positive len14n9=       1234.12|',
#else
                // BC 27 applies no default places for AutoFormatType 1 without an expression.
                'Zero len3=  0|' +
                'Zero lenm14=0|' +
                'Zero len14n2=             0|' +
                'Zero len14n9=             0|' +
                'TinyNegative len3=-0.|' +
                'TinyNegative lenm14=-0.00004|' +
                'TinyNegative len14n2=      -0.00004|' +
                'TinyNegative len14n9=      -0.00004|' +
                'Negative len3=-1,|' +
                'Negative lenm14=-1,234.5|' +
                'Negative len14n2=       -1234.5|' +
                'Negative len14n9=       -1234.5|' +
                'Positive len3=1,2|' +
                'Positive lenm14=1,234.12345678|' +
                'Positive len14n2= 1234.12345678|' +
                'Positive len14n9= 1234.12345678|',
#endif
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure U2_FormatNumbers()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.U2 := 0;
        R.Modify();
        Cell('Zero f', Format(R.U2));
        Cell('Zero f1', Format(R.U2, 0, 1));
        Cell('Zero f2', Format(R.U2, 0, 2));
        Cell('Zero f9', Format(R.U2, 0, 9));
        Cell('Zero ss', StrSubstNo('%1', R.U2));
        R.U2 := -0.00004;
        R.Modify();
        Cell('TinyNegative f', Format(R.U2));
        Cell('TinyNegative f1', Format(R.U2, 0, 1));
        Cell('TinyNegative f2', Format(R.U2, 0, 2));
        Cell('TinyNegative f9', Format(R.U2, 0, 9));
        Cell('TinyNegative ss', StrSubstNo('%1', R.U2));
        R.U2 := -1234.5;
        R.Modify();
        Cell('Negative f', Format(R.U2));
        Cell('Negative f1', Format(R.U2, 0, 1));
        Cell('Negative f2', Format(R.U2, 0, 2));
        Cell('Negative f9', Format(R.U2, 0, 9));
        Cell('Negative ss', StrSubstNo('%1', R.U2));
        R.U2 := 1234.12345678;
        R.Modify();
        Cell('Positive f', Format(R.U2));
        Cell('Positive f1', Format(R.U2, 0, 1));
        Cell('Positive f2', Format(R.U2, 0, 2));
        Cell('Positive f9', Format(R.U2, 0, 9));
        Cell('Positive ss', StrSubstNo('%1', R.U2));
        Assert.AreEqual(
                'Zero f=0.00|' +
                'Zero f1=0.00|' +
                'Zero f2=0.00|' +
                'Zero f9=0.00|' +
                'Zero ss=0.00|' +
                'TinyNegative f=-0.00004|' +
                'TinyNegative f1=-0.00004|' +
                'TinyNegative f2=-0.00004|' +
                'TinyNegative f9=-0.00004|' +
                'TinyNegative ss=-0.00004|' +
                'Negative f=-1,234.50|' +
                'Negative f1=-1234.50|' +
                'Negative f2=-1234.50|' +
                'Negative f9=-1234.50|' +
                'Negative ss=-1,234.50|' +
                'Positive f=1,234.12346|' +
                'Positive f1=1234.12346|' +
                'Positive f2=1234.12346|' +
                'Positive f9=1234.12346|' +
                'Positive ss=1,234.12346|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure U2_FormatStrings()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.U2 := 0;
        R.Modify();
        Cell('Zero sf0', Format(R.U2, 0, '<Standard Format,0>'));
        Cell('Zero sf1', Format(R.U2, 0, '<Standard Format,1>'));
        Cell('Zero sf2', Format(R.U2, 0, '<Standard Format,2>'));
        Cell('Zero sign', Format(R.U2, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('Zero intdec3', Format(R.U2, 0, '<Integer><Decimals,3>'));
        R.U2 := -0.00004;
        R.Modify();
        Cell('TinyNegative sf0', Format(R.U2, 0, '<Standard Format,0>'));
        Cell('TinyNegative sf1', Format(R.U2, 0, '<Standard Format,1>'));
        Cell('TinyNegative sf2', Format(R.U2, 0, '<Standard Format,2>'));
        Cell('TinyNegative sign', Format(R.U2, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('TinyNegative intdec3', Format(R.U2, 0, '<Integer><Decimals,3>'));
        R.U2 := -1234.5;
        R.Modify();
        Cell('Negative sf0', Format(R.U2, 0, '<Standard Format,0>'));
        Cell('Negative sf1', Format(R.U2, 0, '<Standard Format,1>'));
        Cell('Negative sf2', Format(R.U2, 0, '<Standard Format,2>'));
        Cell('Negative sign', Format(R.U2, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('Negative intdec3', Format(R.U2, 0, '<Integer><Decimals,3>'));
        R.U2 := 1234.12345678;
        R.Modify();
        Cell('Positive sf0', Format(R.U2, 0, '<Standard Format,0>'));
        Cell('Positive sf1', Format(R.U2, 0, '<Standard Format,1>'));
        Cell('Positive sf2', Format(R.U2, 0, '<Standard Format,2>'));
        Cell('Positive sign', Format(R.U2, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('Positive intdec3', Format(R.U2, 0, '<Integer><Decimals,3>'));
        Assert.AreEqual(
                'Zero sf0=0.00|' +
                'Zero sf1=0.00|' +
                'Zero sf2=0.00|' +
                'Zero sign=0.00|' +
                'Zero intdec3=0.00|' +
                'TinyNegative sf0=-0.00004|' +
                'TinyNegative sf1=-0.00004|' +
                'TinyNegative sf2=-0.00004|' +
                'TinyNegative sign=-0.00004|' +
                'TinyNegative intdec3=0***|' +
                'Negative sf0=-1,234.50|' +
                'Negative sf1=-1234.50|' +
                'Negative sf2=-1234.50|' +
                'Negative sign=-1,234.50|' +
                'Negative intdec3=1234.50|' +
                'Positive sf0=1,234.12346|' +
                'Positive sf1=1234.12346|' +
                'Positive sf2=1234.12346|' +
                'Positive sign=1,234.12346|' +
                'Positive intdec3=1234***|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure U2_Lengths()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.U2 := 0;
        R.Modify();
        Cell('Zero len3', Format(R.U2, 3));
        Cell('Zero lenm14', Format(R.U2, -14));
        Cell('Zero len14n2', Format(R.U2, 14, 2));
        Cell('Zero len14n9', Format(R.U2, 14, 9));
        R.U2 := -0.00004;
        R.Modify();
        Cell('TinyNegative len3', Format(R.U2, 3));
        Cell('TinyNegative lenm14', Format(R.U2, -14));
        Cell('TinyNegative len14n2', Format(R.U2, 14, 2));
        Cell('TinyNegative len14n9', Format(R.U2, 14, 9));
        R.U2 := -1234.5;
        R.Modify();
        Cell('Negative len3', Format(R.U2, 3));
        Cell('Negative lenm14', Format(R.U2, -14));
        Cell('Negative len14n2', Format(R.U2, 14, 2));
        Cell('Negative len14n9', Format(R.U2, 14, 9));
        R.U2 := 1234.12345678;
        R.Modify();
        Cell('Positive len3', Format(R.U2, 3));
        Cell('Positive lenm14', Format(R.U2, -14));
        Cell('Positive len14n2', Format(R.U2, 14, 2));
        Cell('Positive len14n9', Format(R.U2, 14, 9));
        Assert.AreEqual(
                'Zero len3=0.0|' +
                'Zero lenm14=0.00|' +
                'Zero len14n2=          0.00|' +
                'Zero len14n9=          0.00|' +
                'TinyNegative len3=-0.|' +
                'TinyNegative lenm14=-0.00004|' +
                'TinyNegative len14n2=      -0.00004|' +
                'TinyNegative len14n9=      -0.00004|' +
                'Negative len3=-1,|' +
                'Negative lenm14=-1,234.50|' +
                'Negative len14n2=      -1234.50|' +
                'Negative len14n9=      -1234.50|' +
                'Positive len3=1,2|' +
                'Positive lenm14=1,234.12346|' +
                'Positive len14n2=    1234.12346|' +
                'Positive len14n9=    1234.12346|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure U2Dp_FormatNumbers()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.U2Dp := 0;
        R.Modify();
        Cell('Zero f', Format(R.U2Dp));
        Cell('Zero f1', Format(R.U2Dp, 0, 1));
        Cell('Zero f2', Format(R.U2Dp, 0, 2));
        Cell('Zero f9', Format(R.U2Dp, 0, 9));
        Cell('Zero ss', StrSubstNo('%1', R.U2Dp));
        R.U2Dp := -0.00004;
        R.Modify();
        Cell('TinyNegative f', Format(R.U2Dp));
        Cell('TinyNegative f1', Format(R.U2Dp, 0, 1));
        Cell('TinyNegative f2', Format(R.U2Dp, 0, 2));
        Cell('TinyNegative f9', Format(R.U2Dp, 0, 9));
        Cell('TinyNegative ss', StrSubstNo('%1', R.U2Dp));
        R.U2Dp := -1234.5;
        R.Modify();
        Cell('Negative f', Format(R.U2Dp));
        Cell('Negative f1', Format(R.U2Dp, 0, 1));
        Cell('Negative f2', Format(R.U2Dp, 0, 2));
        Cell('Negative f9', Format(R.U2Dp, 0, 9));
        Cell('Negative ss', StrSubstNo('%1', R.U2Dp));
        R.U2Dp := 1234.12345678;
        R.Modify();
        Cell('Positive f', Format(R.U2Dp));
        Cell('Positive f1', Format(R.U2Dp, 0, 1));
        Cell('Positive f2', Format(R.U2Dp, 0, 2));
        Cell('Positive f9', Format(R.U2Dp, 0, 9));
        Cell('Positive ss', StrSubstNo('%1', R.U2Dp));
        Assert.AreEqual(
                'Zero f=0.00|' +
                'Zero f1=0.00|' +
                'Zero f2=0.00|' +
                'Zero f9=0.00|' +
                'Zero ss=0.00|' +
                'TinyNegative f=-0.00004|' +
                'TinyNegative f1=-0.00004|' +
                'TinyNegative f2=-0.00004|' +
                'TinyNegative f9=-0.00004|' +
                'TinyNegative ss=-0.00004|' +
                'Negative f=-1,234.50|' +
                'Negative f1=-1234.50|' +
                'Negative f2=-1234.50|' +
                'Negative f9=-1234.50|' +
                'Negative ss=-1,234.50|' +
                'Positive f=1,234.12346|' +
                'Positive f1=1234.12346|' +
                'Positive f2=1234.12346|' +
                'Positive f9=1234.12346|' +
                'Positive ss=1,234.12346|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure U2Dp_FormatStrings()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.U2Dp := 0;
        R.Modify();
        Cell('Zero sf0', Format(R.U2Dp, 0, '<Standard Format,0>'));
        Cell('Zero sf1', Format(R.U2Dp, 0, '<Standard Format,1>'));
        Cell('Zero sf2', Format(R.U2Dp, 0, '<Standard Format,2>'));
        Cell('Zero sign', Format(R.U2Dp, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('Zero intdec3', Format(R.U2Dp, 0, '<Integer><Decimals,3>'));
        R.U2Dp := -0.00004;
        R.Modify();
        Cell('TinyNegative sf0', Format(R.U2Dp, 0, '<Standard Format,0>'));
        Cell('TinyNegative sf1', Format(R.U2Dp, 0, '<Standard Format,1>'));
        Cell('TinyNegative sf2', Format(R.U2Dp, 0, '<Standard Format,2>'));
        Cell('TinyNegative sign', Format(R.U2Dp, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('TinyNegative intdec3', Format(R.U2Dp, 0, '<Integer><Decimals,3>'));
        R.U2Dp := -1234.5;
        R.Modify();
        Cell('Negative sf0', Format(R.U2Dp, 0, '<Standard Format,0>'));
        Cell('Negative sf1', Format(R.U2Dp, 0, '<Standard Format,1>'));
        Cell('Negative sf2', Format(R.U2Dp, 0, '<Standard Format,2>'));
        Cell('Negative sign', Format(R.U2Dp, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('Negative intdec3', Format(R.U2Dp, 0, '<Integer><Decimals,3>'));
        R.U2Dp := 1234.12345678;
        R.Modify();
        Cell('Positive sf0', Format(R.U2Dp, 0, '<Standard Format,0>'));
        Cell('Positive sf1', Format(R.U2Dp, 0, '<Standard Format,1>'));
        Cell('Positive sf2', Format(R.U2Dp, 0, '<Standard Format,2>'));
        Cell('Positive sign', Format(R.U2Dp, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('Positive intdec3', Format(R.U2Dp, 0, '<Integer><Decimals,3>'));
        Assert.AreEqual(
                'Zero sf0=0.00|' +
                'Zero sf1=0.00|' +
                'Zero sf2=0.00|' +
                'Zero sign=0.00|' +
                'Zero intdec3=0.00|' +
                'TinyNegative sf0=-0.00004|' +
                'TinyNegative sf1=-0.00004|' +
                'TinyNegative sf2=-0.00004|' +
                'TinyNegative sign=-0.00004|' +
                'TinyNegative intdec3=0***|' +
                'Negative sf0=-1,234.50|' +
                'Negative sf1=-1234.50|' +
                'Negative sf2=-1234.50|' +
                'Negative sign=-1,234.50|' +
                'Negative intdec3=1234.50|' +
                'Positive sf0=1,234.12346|' +
                'Positive sf1=1234.12346|' +
                'Positive sf2=1234.12346|' +
                'Positive sign=1,234.12346|' +
                'Positive intdec3=1234***|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure U2Dp_Lengths()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.U2Dp := 0;
        R.Modify();
        Cell('Zero len3', Format(R.U2Dp, 3));
        Cell('Zero lenm14', Format(R.U2Dp, -14));
        Cell('Zero len14n2', Format(R.U2Dp, 14, 2));
        Cell('Zero len14n9', Format(R.U2Dp, 14, 9));
        R.U2Dp := -0.00004;
        R.Modify();
        Cell('TinyNegative len3', Format(R.U2Dp, 3));
        Cell('TinyNegative lenm14', Format(R.U2Dp, -14));
        Cell('TinyNegative len14n2', Format(R.U2Dp, 14, 2));
        Cell('TinyNegative len14n9', Format(R.U2Dp, 14, 9));
        R.U2Dp := -1234.5;
        R.Modify();
        Cell('Negative len3', Format(R.U2Dp, 3));
        Cell('Negative lenm14', Format(R.U2Dp, -14));
        Cell('Negative len14n2', Format(R.U2Dp, 14, 2));
        Cell('Negative len14n9', Format(R.U2Dp, 14, 9));
        R.U2Dp := 1234.12345678;
        R.Modify();
        Cell('Positive len3', Format(R.U2Dp, 3));
        Cell('Positive lenm14', Format(R.U2Dp, -14));
        Cell('Positive len14n2', Format(R.U2Dp, 14, 2));
        Cell('Positive len14n9', Format(R.U2Dp, 14, 9));
        Assert.AreEqual(
                'Zero len3=0.0|' +
                'Zero lenm14=0.00|' +
                'Zero len14n2=          0.00|' +
                'Zero len14n9=          0.00|' +
                'TinyNegative len3=-0.|' +
                'TinyNegative lenm14=-0.00004|' +
                'TinyNegative len14n2=      -0.00004|' +
                'TinyNegative len14n9=      -0.00004|' +
                'Negative len3=-1,|' +
                'Negative lenm14=-1,234.50|' +
                'Negative len14n2=      -1234.50|' +
                'Negative len14n9=      -1234.50|' +
                'Positive len3=1,2|' +
                'Positive lenm14=1,234.12346|' +
                'Positive len14n2=    1234.12346|' +
                'Positive len14n9=    1234.12346|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure C2Dp_FormatNumbers()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.C2Dp := 0;
        R.Modify();
        Cell('Zero f', Format(R.C2Dp));
        Cell('Zero f1', Format(R.C2Dp, 0, 1));
        Cell('Zero f2', Format(R.C2Dp, 0, 2));
        Cell('Zero f9', Format(R.C2Dp, 0, 9));
        Cell('Zero ss', StrSubstNo('%1', R.C2Dp));
        R.C2Dp := -0.00004;
        R.Modify();
        Cell('TinyNegative f', Format(R.C2Dp));
        Cell('TinyNegative f1', Format(R.C2Dp, 0, 1));
        Cell('TinyNegative f2', Format(R.C2Dp, 0, 2));
        Cell('TinyNegative f9', Format(R.C2Dp, 0, 9));
        Cell('TinyNegative ss', StrSubstNo('%1', R.C2Dp));
        R.C2Dp := -1234.5;
        R.Modify();
        Cell('Negative f', Format(R.C2Dp));
        Cell('Negative f1', Format(R.C2Dp, 0, 1));
        Cell('Negative f2', Format(R.C2Dp, 0, 2));
        Cell('Negative f9', Format(R.C2Dp, 0, 9));
        Cell('Negative ss', StrSubstNo('%1', R.C2Dp));
        R.C2Dp := 1234.12345678;
        R.Modify();
        Cell('Positive f', Format(R.C2Dp));
        Cell('Positive f1', Format(R.C2Dp, 0, 1));
        Cell('Positive f2', Format(R.C2Dp, 0, 2));
        Cell('Positive f9', Format(R.C2Dp, 0, 9));
        Cell('Positive ss', StrSubstNo('%1', R.C2Dp));
        Assert.AreEqual(
                'Zero f=0.0000|' +
                'Zero f1=0.0000|' +
                'Zero f2=0.0000|' +
                'Zero f9=0.0000|' +
                'Zero ss=0.0000|' +
                'TinyNegative f=-0.0000|' +
                'TinyNegative f1=-0.0000|' +
                'TinyNegative f2=-0.0000|' +
                'TinyNegative f9=-0.0000|' +
                'TinyNegative ss=-0.0000|' +
                'Negative f=-1,234.5000|' +
                'Negative f1=-1234.5000|' +
                'Negative f2=-1234.5000|' +
                'Negative f9=-1234.5000|' +
                'Negative ss=-1,234.5000|' +
                'Positive f=1,234.1235|' +
                'Positive f1=1234.1235|' +
                'Positive f2=1234.1235|' +
                'Positive f9=1234.1235|' +
                'Positive ss=1,234.1235|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure C2Dp_FormatStrings()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.C2Dp := 0;
        R.Modify();
        Cell('Zero sf0', Format(R.C2Dp, 0, '<Standard Format,0>'));
        Cell('Zero sf1', Format(R.C2Dp, 0, '<Standard Format,1>'));
        Cell('Zero sf2', Format(R.C2Dp, 0, '<Standard Format,2>'));
        Cell('Zero sign', Format(R.C2Dp, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('Zero intdec3', Format(R.C2Dp, 0, '<Integer><Decimals,3>'));
        R.C2Dp := -0.00004;
        R.Modify();
        Cell('TinyNegative sf0', Format(R.C2Dp, 0, '<Standard Format,0>'));
        Cell('TinyNegative sf1', Format(R.C2Dp, 0, '<Standard Format,1>'));
        Cell('TinyNegative sf2', Format(R.C2Dp, 0, '<Standard Format,2>'));
        Cell('TinyNegative sign', Format(R.C2Dp, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('TinyNegative intdec3', Format(R.C2Dp, 0, '<Integer><Decimals,3>'));
        R.C2Dp := -1234.5;
        R.Modify();
        Cell('Negative sf0', Format(R.C2Dp, 0, '<Standard Format,0>'));
        Cell('Negative sf1', Format(R.C2Dp, 0, '<Standard Format,1>'));
        Cell('Negative sf2', Format(R.C2Dp, 0, '<Standard Format,2>'));
        Cell('Negative sign', Format(R.C2Dp, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('Negative intdec3', Format(R.C2Dp, 0, '<Integer><Decimals,3>'));
        R.C2Dp := 1234.12345678;
        R.Modify();
        Cell('Positive sf0', Format(R.C2Dp, 0, '<Standard Format,0>'));
        Cell('Positive sf1', Format(R.C2Dp, 0, '<Standard Format,1>'));
        Cell('Positive sf2', Format(R.C2Dp, 0, '<Standard Format,2>'));
        Cell('Positive sign', Format(R.C2Dp, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('Positive intdec3', Format(R.C2Dp, 0, '<Integer><Decimals,3>'));
        Assert.AreEqual(
                'Zero sf0=0.0000|' +
                'Zero sf1=0.0000|' +
                'Zero sf2=0.0000|' +
                'Zero sign=0.0000|' +
                'Zero intdec3=0.00|' +
                'TinyNegative sf0=-0.0000|' +
                'TinyNegative sf1=-0.0000|' +
                'TinyNegative sf2=-0.0000|' +
                'TinyNegative sign=-0.0000|' +
                'TinyNegative intdec3=0.00|' +
                'Negative sf0=-1,234.5000|' +
                'Negative sf1=-1234.5000|' +
                'Negative sf2=-1234.5000|' +
                'Negative sign=-1,234.5000|' +
                'Negative intdec3=1234.50|' +
                'Positive sf0=1,234.1235|' +
                'Positive sf1=1234.1235|' +
                'Positive sf2=1234.1235|' +
                'Positive sign=1,234.1235|' +
                'Positive intdec3=1234***|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure C2Dp_Lengths()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.C2Dp := 0;
        R.Modify();
        Cell('Zero len3', Format(R.C2Dp, 3));
        Cell('Zero lenm14', Format(R.C2Dp, -14));
        Cell('Zero len14n2', Format(R.C2Dp, 14, 2));
        Cell('Zero len14n9', Format(R.C2Dp, 14, 9));
        R.C2Dp := -0.00004;
        R.Modify();
        Cell('TinyNegative len3', Format(R.C2Dp, 3));
        Cell('TinyNegative lenm14', Format(R.C2Dp, -14));
        Cell('TinyNegative len14n2', Format(R.C2Dp, 14, 2));
        Cell('TinyNegative len14n9', Format(R.C2Dp, 14, 9));
        R.C2Dp := -1234.5;
        R.Modify();
        Cell('Negative len3', Format(R.C2Dp, 3));
        Cell('Negative lenm14', Format(R.C2Dp, -14));
        Cell('Negative len14n2', Format(R.C2Dp, 14, 2));
        Cell('Negative len14n9', Format(R.C2Dp, 14, 9));
        R.C2Dp := 1234.12345678;
        R.Modify();
        Cell('Positive len3', Format(R.C2Dp, 3));
        Cell('Positive lenm14', Format(R.C2Dp, -14));
        Cell('Positive len14n2', Format(R.C2Dp, 14, 2));
        Cell('Positive len14n9', Format(R.C2Dp, 14, 9));
        Assert.AreEqual(
                'Zero len3=0.0|' +
                'Zero lenm14=0.0000|' +
                'Zero len14n2=        0.0000|' +
                'Zero len14n9=        0.0000|' +
                'TinyNegative len3=-0.|' +
                'TinyNegative lenm14=-0.0000|' +
                'TinyNegative len14n2=       -0.0000|' +
                'TinyNegative len14n9=       -0.0000|' +
                'Negative len3=-1,|' +
                'Negative lenm14=-1,234.5000|' +
                'Negative len14n2=    -1234.5000|' +
                'Negative len14n9=    -1234.5000|' +
                'Positive len3=1,2|' +
                'Positive lenm14=1,234.1235|' +
                'Positive len14n2=     1234.1235|' +
                'Positive len14n9=     1234.1235|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure C2Min_FormatNumbers()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.C2Min := 0;
        R.Modify();
        Cell('Zero f', Format(R.C2Min));
        Cell('Zero f1', Format(R.C2Min, 0, 1));
        Cell('Zero f2', Format(R.C2Min, 0, 2));
        Cell('Zero f9', Format(R.C2Min, 0, 9));
        Cell('Zero ss', StrSubstNo('%1', R.C2Min));
        R.C2Min := -0.00004;
        R.Modify();
        Cell('TinyNegative f', Format(R.C2Min));
        Cell('TinyNegative f1', Format(R.C2Min, 0, 1));
        Cell('TinyNegative f2', Format(R.C2Min, 0, 2));
        Cell('TinyNegative f9', Format(R.C2Min, 0, 9));
        Cell('TinyNegative ss', StrSubstNo('%1', R.C2Min));
        R.C2Min := -1234.5;
        R.Modify();
        Cell('Negative f', Format(R.C2Min));
        Cell('Negative f1', Format(R.C2Min, 0, 1));
        Cell('Negative f2', Format(R.C2Min, 0, 2));
        Cell('Negative f9', Format(R.C2Min, 0, 9));
        Cell('Negative ss', StrSubstNo('%1', R.C2Min));
        R.C2Min := 1234.12345678;
        R.Modify();
        Cell('Positive f', Format(R.C2Min));
        Cell('Positive f1', Format(R.C2Min, 0, 1));
        Cell('Positive f2', Format(R.C2Min, 0, 2));
        Cell('Positive f9', Format(R.C2Min, 0, 9));
        Cell('Positive ss', StrSubstNo('%1', R.C2Min));
        Assert.AreEqual(
                'Zero f=0.0000|' +
                'Zero f1=0.0000|' +
                'Zero f2=0.0000|' +
                'Zero f9=0.0000|' +
                'Zero ss=0.0000|' +
                'TinyNegative f=-0.0000|' +
                'TinyNegative f1=-0.0000|' +
                'TinyNegative f2=-0.0000|' +
                'TinyNegative f9=-0.0000|' +
                'TinyNegative ss=-0.0000|' +
                'Negative f=-1,234.5000|' +
                'Negative f1=-1234.5000|' +
                'Negative f2=-1234.5000|' +
                'Negative f9=-1234.5000|' +
                'Negative ss=-1,234.5000|' +
                'Positive f=1,234.1235|' +
                'Positive f1=1234.1235|' +
                'Positive f2=1234.1235|' +
                'Positive f9=1234.1235|' +
                'Positive ss=1,234.1235|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure C2Min_FormatStrings()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.C2Min := 0;
        R.Modify();
        Cell('Zero sf0', Format(R.C2Min, 0, '<Standard Format,0>'));
        Cell('Zero sf1', Format(R.C2Min, 0, '<Standard Format,1>'));
        Cell('Zero sf2', Format(R.C2Min, 0, '<Standard Format,2>'));
        Cell('Zero sign', Format(R.C2Min, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('Zero intdec3', Format(R.C2Min, 0, '<Integer><Decimals,3>'));
        R.C2Min := -0.00004;
        R.Modify();
        Cell('TinyNegative sf0', Format(R.C2Min, 0, '<Standard Format,0>'));
        Cell('TinyNegative sf1', Format(R.C2Min, 0, '<Standard Format,1>'));
        Cell('TinyNegative sf2', Format(R.C2Min, 0, '<Standard Format,2>'));
        Cell('TinyNegative sign', Format(R.C2Min, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('TinyNegative intdec3', Format(R.C2Min, 0, '<Integer><Decimals,3>'));
        R.C2Min := -1234.5;
        R.Modify();
        Cell('Negative sf0', Format(R.C2Min, 0, '<Standard Format,0>'));
        Cell('Negative sf1', Format(R.C2Min, 0, '<Standard Format,1>'));
        Cell('Negative sf2', Format(R.C2Min, 0, '<Standard Format,2>'));
        Cell('Negative sign', Format(R.C2Min, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('Negative intdec3', Format(R.C2Min, 0, '<Integer><Decimals,3>'));
        R.C2Min := 1234.12345678;
        R.Modify();
        Cell('Positive sf0', Format(R.C2Min, 0, '<Standard Format,0>'));
        Cell('Positive sf1', Format(R.C2Min, 0, '<Standard Format,1>'));
        Cell('Positive sf2', Format(R.C2Min, 0, '<Standard Format,2>'));
        Cell('Positive sign', Format(R.C2Min, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('Positive intdec3', Format(R.C2Min, 0, '<Integer><Decimals,3>'));
        Assert.AreEqual(
                'Zero sf0=0.0000|' +
                'Zero sf1=0.0000|' +
                'Zero sf2=0.0000|' +
                'Zero sign=0.0000|' +
                'Zero intdec3=0.00|' +
                'TinyNegative sf0=-0.0000|' +
                'TinyNegative sf1=-0.0000|' +
                'TinyNegative sf2=-0.0000|' +
                'TinyNegative sign=-0.0000|' +
                'TinyNegative intdec3=0.00|' +
                'Negative sf0=-1,234.5000|' +
                'Negative sf1=-1234.5000|' +
                'Negative sf2=-1234.5000|' +
                'Negative sign=-1,234.5000|' +
                'Negative intdec3=1234.50|' +
                'Positive sf0=1,234.1235|' +
                'Positive sf1=1234.1235|' +
                'Positive sf2=1234.1235|' +
                'Positive sign=1,234.1235|' +
                'Positive intdec3=1234***|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure C2Min_Lengths()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.C2Min := 0;
        R.Modify();
        Cell('Zero len3', Format(R.C2Min, 3));
        Cell('Zero lenm14', Format(R.C2Min, -14));
        Cell('Zero len14n2', Format(R.C2Min, 14, 2));
        Cell('Zero len14n9', Format(R.C2Min, 14, 9));
        R.C2Min := -0.00004;
        R.Modify();
        Cell('TinyNegative len3', Format(R.C2Min, 3));
        Cell('TinyNegative lenm14', Format(R.C2Min, -14));
        Cell('TinyNegative len14n2', Format(R.C2Min, 14, 2));
        Cell('TinyNegative len14n9', Format(R.C2Min, 14, 9));
        R.C2Min := -1234.5;
        R.Modify();
        Cell('Negative len3', Format(R.C2Min, 3));
        Cell('Negative lenm14', Format(R.C2Min, -14));
        Cell('Negative len14n2', Format(R.C2Min, 14, 2));
        Cell('Negative len14n9', Format(R.C2Min, 14, 9));
        R.C2Min := 1234.12345678;
        R.Modify();
        Cell('Positive len3', Format(R.C2Min, 3));
        Cell('Positive lenm14', Format(R.C2Min, -14));
        Cell('Positive len14n2', Format(R.C2Min, 14, 2));
        Cell('Positive len14n9', Format(R.C2Min, 14, 9));
        Assert.AreEqual(
                'Zero len3=0.0|' +
                'Zero lenm14=0.0000|' +
                'Zero len14n2=        0.0000|' +
                'Zero len14n9=        0.0000|' +
                'TinyNegative len3=-0.|' +
                'TinyNegative lenm14=-0.0000|' +
                'TinyNegative len14n2=       -0.0000|' +
                'TinyNegative len14n9=       -0.0000|' +
                'Negative len3=-1,|' +
                'Negative lenm14=-1,234.5000|' +
                'Negative len14n2=    -1234.5000|' +
                'Negative len14n9=    -1234.5000|' +
                'Positive len3=1,2|' +
                'Positive lenm14=1,234.1235|' +
                'Positive len14n2=     1234.1235|' +
                'Positive len14n9=     1234.1235|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure C1Min_FormatNumbers()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.C1Min := 0;
        R.Modify();
        Cell('Zero f', Format(R.C1Min));
        Cell('Zero f1', Format(R.C1Min, 0, 1));
        Cell('Zero f2', Format(R.C1Min, 0, 2));
        Cell('Zero f9', Format(R.C1Min, 0, 9));
        Cell('Zero ss', StrSubstNo('%1', R.C1Min));
        R.C1Min := -0.00004;
        R.Modify();
        Cell('TinyNegative f', Format(R.C1Min));
        Cell('TinyNegative f1', Format(R.C1Min, 0, 1));
        Cell('TinyNegative f2', Format(R.C1Min, 0, 2));
        Cell('TinyNegative f9', Format(R.C1Min, 0, 9));
        Cell('TinyNegative ss', StrSubstNo('%1', R.C1Min));
        R.C1Min := -1234.5;
        R.Modify();
        Cell('Negative f', Format(R.C1Min));
        Cell('Negative f1', Format(R.C1Min, 0, 1));
        Cell('Negative f2', Format(R.C1Min, 0, 2));
        Cell('Negative f9', Format(R.C1Min, 0, 9));
        Cell('Negative ss', StrSubstNo('%1', R.C1Min));
        R.C1Min := 1234.12345678;
        R.Modify();
        Cell('Positive f', Format(R.C1Min));
        Cell('Positive f1', Format(R.C1Min, 0, 1));
        Cell('Positive f2', Format(R.C1Min, 0, 2));
        Cell('Positive f9', Format(R.C1Min, 0, 9));
        Cell('Positive ss', StrSubstNo('%1', R.C1Min));
        Assert.AreEqual(
                'Zero f=0.000|' +
                'Zero f1=0.000|' +
                'Zero f2=0.000|' +
                'Zero f9=0.000|' +
                'Zero ss=0.000|' +
                'TinyNegative f=-0.000|' +
                'TinyNegative f1=-0.000|' +
                'TinyNegative f2=-0.000|' +
                'TinyNegative f9=-0.000|' +
                'TinyNegative ss=-0.000|' +
                'Negative f=-1,234.500|' +
                'Negative f1=-1234.500|' +
                'Negative f2=-1234.500|' +
                'Negative f9=-1234.500|' +
                'Negative ss=-1,234.500|' +
                'Positive f=1,234.123|' +
                'Positive f1=1234.123|' +
                'Positive f2=1234.123|' +
                'Positive f9=1234.123|' +
                'Positive ss=1,234.123|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure C1Min_FormatStrings()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.C1Min := 0;
        R.Modify();
        Cell('Zero sf0', Format(R.C1Min, 0, '<Standard Format,0>'));
        Cell('Zero sf1', Format(R.C1Min, 0, '<Standard Format,1>'));
        Cell('Zero sf2', Format(R.C1Min, 0, '<Standard Format,2>'));
        Cell('Zero sign', Format(R.C1Min, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('Zero intdec3', Format(R.C1Min, 0, '<Integer><Decimals,3>'));
        R.C1Min := -0.00004;
        R.Modify();
        Cell('TinyNegative sf0', Format(R.C1Min, 0, '<Standard Format,0>'));
        Cell('TinyNegative sf1', Format(R.C1Min, 0, '<Standard Format,1>'));
        Cell('TinyNegative sf2', Format(R.C1Min, 0, '<Standard Format,2>'));
        Cell('TinyNegative sign', Format(R.C1Min, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('TinyNegative intdec3', Format(R.C1Min, 0, '<Integer><Decimals,3>'));
        R.C1Min := -1234.5;
        R.Modify();
        Cell('Negative sf0', Format(R.C1Min, 0, '<Standard Format,0>'));
        Cell('Negative sf1', Format(R.C1Min, 0, '<Standard Format,1>'));
        Cell('Negative sf2', Format(R.C1Min, 0, '<Standard Format,2>'));
        Cell('Negative sign', Format(R.C1Min, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('Negative intdec3', Format(R.C1Min, 0, '<Integer><Decimals,3>'));
        R.C1Min := 1234.12345678;
        R.Modify();
        Cell('Positive sf0', Format(R.C1Min, 0, '<Standard Format,0>'));
        Cell('Positive sf1', Format(R.C1Min, 0, '<Standard Format,1>'));
        Cell('Positive sf2', Format(R.C1Min, 0, '<Standard Format,2>'));
        Cell('Positive sign', Format(R.C1Min, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('Positive intdec3', Format(R.C1Min, 0, '<Integer><Decimals,3>'));
        Assert.AreEqual(
                'Zero sf0=0.000|' +
                'Zero sf1=0.000|' +
                'Zero sf2=0.000|' +
                'Zero sign=0.000|' +
                'Zero intdec3=0.00|' +
                'TinyNegative sf0=-0.000|' +
                'TinyNegative sf1=-0.000|' +
                'TinyNegative sf2=-0.000|' +
                'TinyNegative sign=-0.000|' +
                'TinyNegative intdec3=0.00|' +
                'Negative sf0=-1,234.500|' +
                'Negative sf1=-1234.500|' +
                'Negative sf2=-1234.500|' +
                'Negative sign=-1,234.500|' +
                'Negative intdec3=1234.50|' +
                'Positive sf0=1,234.123|' +
                'Positive sf1=1234.123|' +
                'Positive sf2=1234.123|' +
                'Positive sign=1,234.123|' +
                'Positive intdec3=1234***|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure C1Min_Lengths()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.C1Min := 0;
        R.Modify();
        Cell('Zero len3', Format(R.C1Min, 3));
        Cell('Zero lenm14', Format(R.C1Min, -14));
        Cell('Zero len14n2', Format(R.C1Min, 14, 2));
        Cell('Zero len14n9', Format(R.C1Min, 14, 9));
        R.C1Min := -0.00004;
        R.Modify();
        Cell('TinyNegative len3', Format(R.C1Min, 3));
        Cell('TinyNegative lenm14', Format(R.C1Min, -14));
        Cell('TinyNegative len14n2', Format(R.C1Min, 14, 2));
        Cell('TinyNegative len14n9', Format(R.C1Min, 14, 9));
        R.C1Min := -1234.5;
        R.Modify();
        Cell('Negative len3', Format(R.C1Min, 3));
        Cell('Negative lenm14', Format(R.C1Min, -14));
        Cell('Negative len14n2', Format(R.C1Min, 14, 2));
        Cell('Negative len14n9', Format(R.C1Min, 14, 9));
        R.C1Min := 1234.12345678;
        R.Modify();
        Cell('Positive len3', Format(R.C1Min, 3));
        Cell('Positive lenm14', Format(R.C1Min, -14));
        Cell('Positive len14n2', Format(R.C1Min, 14, 2));
        Cell('Positive len14n9', Format(R.C1Min, 14, 9));
        Assert.AreEqual(
                'Zero len3=0.0|' +
                'Zero lenm14=0.000|' +
                'Zero len14n2=         0.000|' +
                'Zero len14n9=         0.000|' +
                'TinyNegative len3=-0.|' +
                'TinyNegative lenm14=-0.000|' +
                'TinyNegative len14n2=        -0.000|' +
                'TinyNegative len14n9=        -0.000|' +
                'Negative len3=-1,|' +
                'Negative lenm14=-1,234.500|' +
                'Negative len14n2=     -1234.500|' +
                'Negative len14n9=     -1234.500|' +
                'Positive len3=1,2|' +
                'Positive lenm14=1,234.123|' +
                'Positive len14n2=      1234.123|' +
                'Positive len14n9=      1234.123|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure T10Dp_FormatNumbers()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.T10Dp := 0;
        R.Modify();
        Cell('Zero f', Format(R.T10Dp));
        Cell('Zero f1', Format(R.T10Dp, 0, 1));
        Cell('Zero f2', Format(R.T10Dp, 0, 2));
        Cell('Zero f9', Format(R.T10Dp, 0, 9));
        Cell('Zero ss', StrSubstNo('%1', R.T10Dp));
        R.T10Dp := -0.00004;
        R.Modify();
        Cell('TinyNegative f', Format(R.T10Dp));
        Cell('TinyNegative f1', Format(R.T10Dp, 0, 1));
        Cell('TinyNegative f2', Format(R.T10Dp, 0, 2));
        Cell('TinyNegative f9', Format(R.T10Dp, 0, 9));
        Cell('TinyNegative ss', StrSubstNo('%1', R.T10Dp));
        R.T10Dp := -1234.5;
        R.Modify();
        Cell('Negative f', Format(R.T10Dp));
        Cell('Negative f1', Format(R.T10Dp, 0, 1));
        Cell('Negative f2', Format(R.T10Dp, 0, 2));
        Cell('Negative f9', Format(R.T10Dp, 0, 9));
        Cell('Negative ss', StrSubstNo('%1', R.T10Dp));
        R.T10Dp := 1234.12345678;
        R.Modify();
        Cell('Positive f', Format(R.T10Dp));
        Cell('Positive f1', Format(R.T10Dp, 0, 1));
        Cell('Positive f2', Format(R.T10Dp, 0, 2));
        Cell('Positive f9', Format(R.T10Dp, 0, 9));
        Cell('Positive ss', StrSubstNo('%1', R.T10Dp));
        Assert.AreEqual(
                'Zero f=0.0000|' +
                'Zero f1=0.0000|' +
                'Zero f2=0.0000|' +
                'Zero f9=0.0000|' +
                'Zero ss=0.0000|' +
                'TinyNegative f=-0.0000|' +
                'TinyNegative f1=-0.0000|' +
                'TinyNegative f2=-0.0000|' +
                'TinyNegative f9=-0.0000|' +
                'TinyNegative ss=-0.0000|' +
                'Negative f=-1,234.5000|' +
                'Negative f1=-1234.5000|' +
                'Negative f2=-1234.5000|' +
                'Negative f9=-1234.5000|' +
                'Negative ss=-1,234.5000|' +
                'Positive f=1,234.1235|' +
                'Positive f1=1234.1235|' +
                'Positive f2=1234.1235|' +
                'Positive f9=1234.1235|' +
                'Positive ss=1,234.1235|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure T10Dp_FormatStrings()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.T10Dp := 0;
        R.Modify();
        Cell('Zero sf0', Format(R.T10Dp, 0, '<Standard Format,0>'));
        Cell('Zero sf1', Format(R.T10Dp, 0, '<Standard Format,1>'));
        Cell('Zero sf2', Format(R.T10Dp, 0, '<Standard Format,2>'));
        Cell('Zero sign', Format(R.T10Dp, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('Zero intdec3', Format(R.T10Dp, 0, '<Integer><Decimals,3>'));
        R.T10Dp := -0.00004;
        R.Modify();
        Cell('TinyNegative sf0', Format(R.T10Dp, 0, '<Standard Format,0>'));
        Cell('TinyNegative sf1', Format(R.T10Dp, 0, '<Standard Format,1>'));
        Cell('TinyNegative sf2', Format(R.T10Dp, 0, '<Standard Format,2>'));
        Cell('TinyNegative sign', Format(R.T10Dp, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('TinyNegative intdec3', Format(R.T10Dp, 0, '<Integer><Decimals,3>'));
        R.T10Dp := -1234.5;
        R.Modify();
        Cell('Negative sf0', Format(R.T10Dp, 0, '<Standard Format,0>'));
        Cell('Negative sf1', Format(R.T10Dp, 0, '<Standard Format,1>'));
        Cell('Negative sf2', Format(R.T10Dp, 0, '<Standard Format,2>'));
        Cell('Negative sign', Format(R.T10Dp, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('Negative intdec3', Format(R.T10Dp, 0, '<Integer><Decimals,3>'));
        R.T10Dp := 1234.12345678;
        R.Modify();
        Cell('Positive sf0', Format(R.T10Dp, 0, '<Standard Format,0>'));
        Cell('Positive sf1', Format(R.T10Dp, 0, '<Standard Format,1>'));
        Cell('Positive sf2', Format(R.T10Dp, 0, '<Standard Format,2>'));
        Cell('Positive sign', Format(R.T10Dp, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('Positive intdec3', Format(R.T10Dp, 0, '<Integer><Decimals,3>'));
        Assert.AreEqual(
                'Zero sf0=0.0000|' +
                'Zero sf1=0.0000|' +
                'Zero sf2=0.0000|' +
                'Zero sign=0.0000|' +
                'Zero intdec3=0.00|' +
                'TinyNegative sf0=-0.0000|' +
                'TinyNegative sf1=-0.0000|' +
                'TinyNegative sf2=-0.0000|' +
                'TinyNegative sign=-0.0000|' +
                'TinyNegative intdec3=0.00|' +
                'Negative sf0=-1,234.5000|' +
                'Negative sf1=-1234.5000|' +
                'Negative sf2=-1234.5000|' +
                'Negative sign=-1,234.5000|' +
                'Negative intdec3=1234.50|' +
                'Positive sf0=1,234.1235|' +
                'Positive sf1=1234.1235|' +
                'Positive sf2=1234.1235|' +
                'Positive sign=1,234.1235|' +
                'Positive intdec3=1234***|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure T10Dp_Lengths()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.T10Dp := 0;
        R.Modify();
        Cell('Zero len3', Format(R.T10Dp, 3));
        Cell('Zero lenm14', Format(R.T10Dp, -14));
        Cell('Zero len14n2', Format(R.T10Dp, 14, 2));
        Cell('Zero len14n9', Format(R.T10Dp, 14, 9));
        R.T10Dp := -0.00004;
        R.Modify();
        Cell('TinyNegative len3', Format(R.T10Dp, 3));
        Cell('TinyNegative lenm14', Format(R.T10Dp, -14));
        Cell('TinyNegative len14n2', Format(R.T10Dp, 14, 2));
        Cell('TinyNegative len14n9', Format(R.T10Dp, 14, 9));
        R.T10Dp := -1234.5;
        R.Modify();
        Cell('Negative len3', Format(R.T10Dp, 3));
        Cell('Negative lenm14', Format(R.T10Dp, -14));
        Cell('Negative len14n2', Format(R.T10Dp, 14, 2));
        Cell('Negative len14n9', Format(R.T10Dp, 14, 9));
        R.T10Dp := 1234.12345678;
        R.Modify();
        Cell('Positive len3', Format(R.T10Dp, 3));
        Cell('Positive lenm14', Format(R.T10Dp, -14));
        Cell('Positive len14n2', Format(R.T10Dp, 14, 2));
        Cell('Positive len14n9', Format(R.T10Dp, 14, 9));
        Assert.AreEqual(
                'Zero len3=0.0|' +
                'Zero lenm14=0.0000|' +
                'Zero len14n2=        0.0000|' +
                'Zero len14n9=        0.0000|' +
                'TinyNegative len3=-0.|' +
                'TinyNegative lenm14=-0.0000|' +
                'TinyNegative len14n2=       -0.0000|' +
                'TinyNegative len14n9=       -0.0000|' +
                'Negative len3=-1,|' +
                'Negative lenm14=-1,234.5000|' +
                'Negative len14n2=    -1234.5000|' +
                'Negative len14n9=    -1234.5000|' +
                'Positive len3=1,2|' +
                'Positive lenm14=1,234.1235|' +
                'Positive len14n2=     1234.1235|' +
                'Positive len14n9=     1234.1235|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure P1_FormatNumbers()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.P1 := 0;
        R.Modify();
        Cell('Zero f', Format(R.P1));
        Cell('Zero f1', Format(R.P1, 0, 1));
        Cell('Zero f2', Format(R.P1, 0, 2));
        Cell('Zero f9', Format(R.P1, 0, 9));
        Cell('Zero ss', StrSubstNo('%1', R.P1));
        R.P1 := -0.00004;
        R.Modify();
        Cell('TinyNegative f', Format(R.P1));
        Cell('TinyNegative f1', Format(R.P1, 0, 1));
        Cell('TinyNegative f2', Format(R.P1, 0, 2));
        Cell('TinyNegative f9', Format(R.P1, 0, 9));
        Cell('TinyNegative ss', StrSubstNo('%1', R.P1));
        R.P1 := -1234.5;
        R.Modify();
        Cell('Negative f', Format(R.P1));
        Cell('Negative f1', Format(R.P1, 0, 1));
        Cell('Negative f2', Format(R.P1, 0, 2));
        Cell('Negative f9', Format(R.P1, 0, 9));
        Cell('Negative ss', StrSubstNo('%1', R.P1));
        R.P1 := 1234.12345678;
        R.Modify();
        Cell('Positive f', Format(R.P1));
        Cell('Positive f1', Format(R.P1, 0, 1));
        Cell('Positive f2', Format(R.P1, 0, 2));
        Cell('Positive f9', Format(R.P1, 0, 9));
        Cell('Positive ss', StrSubstNo('%1', R.P1));
        Assert.AreEqual(
                'Zero f=0.000|' +
                'Zero f1=0.000|' +
                'Zero f2=0.000|' +
                'Zero f9=0.000|' +
                'Zero ss=0.000|' +
                'TinyNegative f=-0.000|' +
                'TinyNegative f1=-0.000|' +
                'TinyNegative f2=-0.000|' +
                'TinyNegative f9=-0.000|' +
                'TinyNegative ss=-0.000|' +
                'Negative f=-1,234.500|' +
                'Negative f1=-1234.500|' +
                'Negative f2=-1234.500|' +
                'Negative f9=-1234.500|' +
                'Negative ss=-1,234.500|' +
                'Positive f=1,234.123|' +
                'Positive f1=1234.123|' +
                'Positive f2=1234.123|' +
                'Positive f9=1234.123|' +
                'Positive ss=1,234.123|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure P1_FormatStrings()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.P1 := 0;
        R.Modify();
        Cell('Zero sf0', Format(R.P1, 0, '<Standard Format,0>'));
        Cell('Zero sf1', Format(R.P1, 0, '<Standard Format,1>'));
        Cell('Zero sf2', Format(R.P1, 0, '<Standard Format,2>'));
        Cell('Zero sign', Format(R.P1, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('Zero intdec3', Format(R.P1, 0, '<Integer><Decimals,3>'));
        R.P1 := -0.00004;
        R.Modify();
        Cell('TinyNegative sf0', Format(R.P1, 0, '<Standard Format,0>'));
        Cell('TinyNegative sf1', Format(R.P1, 0, '<Standard Format,1>'));
        Cell('TinyNegative sf2', Format(R.P1, 0, '<Standard Format,2>'));
        Cell('TinyNegative sign', Format(R.P1, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('TinyNegative intdec3', Format(R.P1, 0, '<Integer><Decimals,3>'));
        R.P1 := -1234.5;
        R.Modify();
        Cell('Negative sf0', Format(R.P1, 0, '<Standard Format,0>'));
        Cell('Negative sf1', Format(R.P1, 0, '<Standard Format,1>'));
        Cell('Negative sf2', Format(R.P1, 0, '<Standard Format,2>'));
        Cell('Negative sign', Format(R.P1, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('Negative intdec3', Format(R.P1, 0, '<Integer><Decimals,3>'));
        R.P1 := 1234.12345678;
        R.Modify();
        Cell('Positive sf0', Format(R.P1, 0, '<Standard Format,0>'));
        Cell('Positive sf1', Format(R.P1, 0, '<Standard Format,1>'));
        Cell('Positive sf2', Format(R.P1, 0, '<Standard Format,2>'));
        Cell('Positive sign', Format(R.P1, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('Positive intdec3', Format(R.P1, 0, '<Integer><Decimals,3>'));
        Assert.AreEqual(
                'Zero sf0=0.000|' +
                'Zero sf1=0.000|' +
                'Zero sf2=0.000|' +
                'Zero sign=0.000|' +
                'Zero intdec3=0.00|' +
                'TinyNegative sf0=-0.000|' +
                'TinyNegative sf1=-0.000|' +
                'TinyNegative sf2=-0.000|' +
                'TinyNegative sign=-0.000|' +
                'TinyNegative intdec3=0.00|' +
                'Negative sf0=-1,234.500|' +
                'Negative sf1=-1234.500|' +
                'Negative sf2=-1234.500|' +
                'Negative sign=-1,234.500|' +
                'Negative intdec3=1234.50|' +
                'Positive sf0=1,234.123|' +
                'Positive sf1=1234.123|' +
                'Positive sf2=1234.123|' +
                'Positive sign=1,234.123|' +
                'Positive intdec3=1234***|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure P1_Lengths()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.P1 := 0;
        R.Modify();
        Cell('Zero len3', Format(R.P1, 3));
        Cell('Zero lenm14', Format(R.P1, -14));
        Cell('Zero len14n2', Format(R.P1, 14, 2));
        Cell('Zero len14n9', Format(R.P1, 14, 9));
        R.P1 := -0.00004;
        R.Modify();
        Cell('TinyNegative len3', Format(R.P1, 3));
        Cell('TinyNegative lenm14', Format(R.P1, -14));
        Cell('TinyNegative len14n2', Format(R.P1, 14, 2));
        Cell('TinyNegative len14n9', Format(R.P1, 14, 9));
        R.P1 := -1234.5;
        R.Modify();
        Cell('Negative len3', Format(R.P1, 3));
        Cell('Negative lenm14', Format(R.P1, -14));
        Cell('Negative len14n2', Format(R.P1, 14, 2));
        Cell('Negative len14n9', Format(R.P1, 14, 9));
        R.P1 := 1234.12345678;
        R.Modify();
        Cell('Positive len3', Format(R.P1, 3));
        Cell('Positive lenm14', Format(R.P1, -14));
        Cell('Positive len14n2', Format(R.P1, 14, 2));
        Cell('Positive len14n9', Format(R.P1, 14, 9));
        Assert.AreEqual(
                'Zero len3=0.0|' +
                'Zero lenm14=0.000|' +
                'Zero len14n2=         0.000|' +
                'Zero len14n9=         0.000|' +
                'TinyNegative len3=-0.|' +
                'TinyNegative lenm14=-0.000|' +
                'TinyNegative len14n2=        -0.000|' +
                'TinyNegative len14n9=        -0.000|' +
                'Negative len3=-1,|' +
                'Negative lenm14=-1,234.500|' +
                'Negative len14n2=     -1234.500|' +
                'Negative len14n9=     -1234.500|' +
                'Positive len3=1,2|' +
                'Positive lenm14=1,234.123|' +
                'Positive len14n2=      1234.123|' +
                'Positive len14n9=      1234.123|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure P2_FormatNumbers()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.P2 := 0;
        R.Modify();
        Cell('Zero f', Format(R.P2));
        Cell('Zero f1', Format(R.P2, 0, 1));
        Cell('Zero f2', Format(R.P2, 0, 2));
        Cell('Zero f9', Format(R.P2, 0, 9));
        Cell('Zero ss', StrSubstNo('%1', R.P2));
        R.P2 := -0.00004;
        R.Modify();
        Cell('TinyNegative f', Format(R.P2));
        Cell('TinyNegative f1', Format(R.P2, 0, 1));
        Cell('TinyNegative f2', Format(R.P2, 0, 2));
        Cell('TinyNegative f9', Format(R.P2, 0, 9));
        Cell('TinyNegative ss', StrSubstNo('%1', R.P2));
        R.P2 := -1234.5;
        R.Modify();
        Cell('Negative f', Format(R.P2));
        Cell('Negative f1', Format(R.P2, 0, 1));
        Cell('Negative f2', Format(R.P2, 0, 2));
        Cell('Negative f9', Format(R.P2, 0, 9));
        Cell('Negative ss', StrSubstNo('%1', R.P2));
        R.P2 := 1234.12345678;
        R.Modify();
        Cell('Positive f', Format(R.P2));
        Cell('Positive f1', Format(R.P2, 0, 1));
        Cell('Positive f2', Format(R.P2, 0, 2));
        Cell('Positive f9', Format(R.P2, 0, 9));
        Cell('Positive ss', StrSubstNo('%1', R.P2));
        Assert.AreEqual(
                'Zero f=0.0000|' +
                'Zero f1=0.0000|' +
                'Zero f2=0.0000|' +
                'Zero f9=0.0000|' +
                'Zero ss=0.0000|' +
                'TinyNegative f=-0.0000|' +
                'TinyNegative f1=-0.0000|' +
                'TinyNegative f2=-0.0000|' +
                'TinyNegative f9=-0.0000|' +
                'TinyNegative ss=-0.0000|' +
                'Negative f=-1,234.5000|' +
                'Negative f1=-1234.5000|' +
                'Negative f2=-1234.5000|' +
                'Negative f9=-1234.5000|' +
                'Negative ss=-1,234.5000|' +
                'Positive f=1,234.1235|' +
                'Positive f1=1234.1235|' +
                'Positive f2=1234.1235|' +
                'Positive f9=1234.1235|' +
                'Positive ss=1,234.1235|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure P2_FormatStrings()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.P2 := 0;
        R.Modify();
        Cell('Zero sf0', Format(R.P2, 0, '<Standard Format,0>'));
        Cell('Zero sf1', Format(R.P2, 0, '<Standard Format,1>'));
        Cell('Zero sf2', Format(R.P2, 0, '<Standard Format,2>'));
        Cell('Zero sign', Format(R.P2, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('Zero intdec3', Format(R.P2, 0, '<Integer><Decimals,3>'));
        R.P2 := -0.00004;
        R.Modify();
        Cell('TinyNegative sf0', Format(R.P2, 0, '<Standard Format,0>'));
        Cell('TinyNegative sf1', Format(R.P2, 0, '<Standard Format,1>'));
        Cell('TinyNegative sf2', Format(R.P2, 0, '<Standard Format,2>'));
        Cell('TinyNegative sign', Format(R.P2, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('TinyNegative intdec3', Format(R.P2, 0, '<Integer><Decimals,3>'));
        R.P2 := -1234.5;
        R.Modify();
        Cell('Negative sf0', Format(R.P2, 0, '<Standard Format,0>'));
        Cell('Negative sf1', Format(R.P2, 0, '<Standard Format,1>'));
        Cell('Negative sf2', Format(R.P2, 0, '<Standard Format,2>'));
        Cell('Negative sign', Format(R.P2, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('Negative intdec3', Format(R.P2, 0, '<Integer><Decimals,3>'));
        R.P2 := 1234.12345678;
        R.Modify();
        Cell('Positive sf0', Format(R.P2, 0, '<Standard Format,0>'));
        Cell('Positive sf1', Format(R.P2, 0, '<Standard Format,1>'));
        Cell('Positive sf2', Format(R.P2, 0, '<Standard Format,2>'));
        Cell('Positive sign', Format(R.P2, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('Positive intdec3', Format(R.P2, 0, '<Integer><Decimals,3>'));
        Assert.AreEqual(
                'Zero sf0=0.0000|' +
                'Zero sf1=0.0000|' +
                'Zero sf2=0.0000|' +
                'Zero sign=0.0000|' +
                'Zero intdec3=0.00|' +
                'TinyNegative sf0=-0.0000|' +
                'TinyNegative sf1=-0.0000|' +
                'TinyNegative sf2=-0.0000|' +
                'TinyNegative sign=-0.0000|' +
                'TinyNegative intdec3=0.00|' +
                'Negative sf0=-1,234.5000|' +
                'Negative sf1=-1234.5000|' +
                'Negative sf2=-1234.5000|' +
                'Negative sign=-1,234.5000|' +
                'Negative intdec3=1234.50|' +
                'Positive sf0=1,234.1235|' +
                'Positive sf1=1234.1235|' +
                'Positive sf2=1234.1235|' +
                'Positive sign=1,234.1235|' +
                'Positive intdec3=1234***|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure P2_Lengths()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.P2 := 0;
        R.Modify();
        Cell('Zero len3', Format(R.P2, 3));
        Cell('Zero lenm14', Format(R.P2, -14));
        Cell('Zero len14n2', Format(R.P2, 14, 2));
        Cell('Zero len14n9', Format(R.P2, 14, 9));
        R.P2 := -0.00004;
        R.Modify();
        Cell('TinyNegative len3', Format(R.P2, 3));
        Cell('TinyNegative lenm14', Format(R.P2, -14));
        Cell('TinyNegative len14n2', Format(R.P2, 14, 2));
        Cell('TinyNegative len14n9', Format(R.P2, 14, 9));
        R.P2 := -1234.5;
        R.Modify();
        Cell('Negative len3', Format(R.P2, 3));
        Cell('Negative lenm14', Format(R.P2, -14));
        Cell('Negative len14n2', Format(R.P2, 14, 2));
        Cell('Negative len14n9', Format(R.P2, 14, 9));
        R.P2 := 1234.12345678;
        R.Modify();
        Cell('Positive len3', Format(R.P2, 3));
        Cell('Positive lenm14', Format(R.P2, -14));
        Cell('Positive len14n2', Format(R.P2, 14, 2));
        Cell('Positive len14n9', Format(R.P2, 14, 9));
        Assert.AreEqual(
                'Zero len3=0.0|' +
                'Zero lenm14=0.0000|' +
                'Zero len14n2=        0.0000|' +
                'Zero len14n9=        0.0000|' +
                'TinyNegative len3=-0.|' +
                'TinyNegative lenm14=-0.0000|' +
                'TinyNegative len14n2=       -0.0000|' +
                'TinyNegative len14n9=       -0.0000|' +
                'Negative len3=-1,|' +
                'Negative lenm14=-1,234.5000|' +
                'Negative len14n2=    -1234.5000|' +
                'Negative len14n9=    -1234.5000|' +
                'Positive len3=1,2|' +
                'Positive lenm14=1,234.1235|' +
                'Positive len14n2=     1234.1235|' +
                'Positive len14n9=     1234.1235|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure P10_FormatNumbers()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.P10 := 0;
        R.Modify();
        Cell('Zero f', Format(R.P10));
        Cell('Zero f1', Format(R.P10, 0, 1));
        Cell('Zero f2', Format(R.P10, 0, 2));
        Cell('Zero f9', Format(R.P10, 0, 9));
        Cell('Zero ss', StrSubstNo('%1', R.P10));
        R.P10 := -0.00004;
        R.Modify();
        Cell('TinyNegative f', Format(R.P10));
        Cell('TinyNegative f1', Format(R.P10, 0, 1));
        Cell('TinyNegative f2', Format(R.P10, 0, 2));
        Cell('TinyNegative f9', Format(R.P10, 0, 9));
        Cell('TinyNegative ss', StrSubstNo('%1', R.P10));
        R.P10 := -1234.5;
        R.Modify();
        Cell('Negative f', Format(R.P10));
        Cell('Negative f1', Format(R.P10, 0, 1));
        Cell('Negative f2', Format(R.P10, 0, 2));
        Cell('Negative f9', Format(R.P10, 0, 9));
        Cell('Negative ss', StrSubstNo('%1', R.P10));
        R.P10 := 1234.12345678;
        R.Modify();
        Cell('Positive f', Format(R.P10));
        Cell('Positive f1', Format(R.P10, 0, 1));
        Cell('Positive f2', Format(R.P10, 0, 2));
        Cell('Positive f9', Format(R.P10, 0, 9));
        Cell('Positive ss', StrSubstNo('%1', R.P10));
        Assert.AreEqual(
                'Zero f=0.0000|' +
                'Zero f1=0.0000|' +
                'Zero f2=0.0000|' +
                'Zero f9=0.0000|' +
                'Zero ss=0.0000|' +
                'TinyNegative f=-0.0000|' +
                'TinyNegative f1=-0.0000|' +
                'TinyNegative f2=-0.0000|' +
                'TinyNegative f9=-0.0000|' +
                'TinyNegative ss=-0.0000|' +
                'Negative f=-1,234.5000|' +
                'Negative f1=-1234.5000|' +
                'Negative f2=-1234.5000|' +
                'Negative f9=-1234.5000|' +
                'Negative ss=-1,234.5000|' +
                'Positive f=1,234.1235|' +
                'Positive f1=1234.1235|' +
                'Positive f2=1234.1235|' +
                'Positive f9=1234.1235|' +
                'Positive ss=1,234.1235|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure P10_FormatStrings()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.P10 := 0;
        R.Modify();
        Cell('Zero sf0', Format(R.P10, 0, '<Standard Format,0>'));
        Cell('Zero sf1', Format(R.P10, 0, '<Standard Format,1>'));
        Cell('Zero sf2', Format(R.P10, 0, '<Standard Format,2>'));
        Cell('Zero sign', Format(R.P10, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('Zero intdec3', Format(R.P10, 0, '<Integer><Decimals,3>'));
        R.P10 := -0.00004;
        R.Modify();
        Cell('TinyNegative sf0', Format(R.P10, 0, '<Standard Format,0>'));
        Cell('TinyNegative sf1', Format(R.P10, 0, '<Standard Format,1>'));
        Cell('TinyNegative sf2', Format(R.P10, 0, '<Standard Format,2>'));
        Cell('TinyNegative sign', Format(R.P10, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('TinyNegative intdec3', Format(R.P10, 0, '<Integer><Decimals,3>'));
        R.P10 := -1234.5;
        R.Modify();
        Cell('Negative sf0', Format(R.P10, 0, '<Standard Format,0>'));
        Cell('Negative sf1', Format(R.P10, 0, '<Standard Format,1>'));
        Cell('Negative sf2', Format(R.P10, 0, '<Standard Format,2>'));
        Cell('Negative sign', Format(R.P10, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('Negative intdec3', Format(R.P10, 0, '<Integer><Decimals,3>'));
        R.P10 := 1234.12345678;
        R.Modify();
        Cell('Positive sf0', Format(R.P10, 0, '<Standard Format,0>'));
        Cell('Positive sf1', Format(R.P10, 0, '<Standard Format,1>'));
        Cell('Positive sf2', Format(R.P10, 0, '<Standard Format,2>'));
        Cell('Positive sign', Format(R.P10, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('Positive intdec3', Format(R.P10, 0, '<Integer><Decimals,3>'));
        Assert.AreEqual(
                'Zero sf0=0.0000|' +
                'Zero sf1=0.0000|' +
                'Zero sf2=0.0000|' +
                'Zero sign=0.0000|' +
                'Zero intdec3=0.00|' +
                'TinyNegative sf0=-0.0000|' +
                'TinyNegative sf1=-0.0000|' +
                'TinyNegative sf2=-0.0000|' +
                'TinyNegative sign=-0.0000|' +
                'TinyNegative intdec3=0.00|' +
                'Negative sf0=-1,234.5000|' +
                'Negative sf1=-1234.5000|' +
                'Negative sf2=-1234.5000|' +
                'Negative sign=-1,234.5000|' +
                'Negative intdec3=1234.50|' +
                'Positive sf0=1,234.1235|' +
                'Positive sf1=1234.1235|' +
                'Positive sf2=1234.1235|' +
                'Positive sign=1,234.1235|' +
                'Positive intdec3=1234***|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure P10_Lengths()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.P10 := 0;
        R.Modify();
        Cell('Zero len3', Format(R.P10, 3));
        Cell('Zero lenm14', Format(R.P10, -14));
        Cell('Zero len14n2', Format(R.P10, 14, 2));
        Cell('Zero len14n9', Format(R.P10, 14, 9));
        R.P10 := -0.00004;
        R.Modify();
        Cell('TinyNegative len3', Format(R.P10, 3));
        Cell('TinyNegative lenm14', Format(R.P10, -14));
        Cell('TinyNegative len14n2', Format(R.P10, 14, 2));
        Cell('TinyNegative len14n9', Format(R.P10, 14, 9));
        R.P10 := -1234.5;
        R.Modify();
        Cell('Negative len3', Format(R.P10, 3));
        Cell('Negative lenm14', Format(R.P10, -14));
        Cell('Negative len14n2', Format(R.P10, 14, 2));
        Cell('Negative len14n9', Format(R.P10, 14, 9));
        R.P10 := 1234.12345678;
        R.Modify();
        Cell('Positive len3', Format(R.P10, 3));
        Cell('Positive lenm14', Format(R.P10, -14));
        Cell('Positive len14n2', Format(R.P10, 14, 2));
        Cell('Positive len14n9', Format(R.P10, 14, 9));
        Assert.AreEqual(
                'Zero len3=0.0|' +
                'Zero lenm14=0.0000|' +
                'Zero len14n2=        0.0000|' +
                'Zero len14n9=        0.0000|' +
                'TinyNegative len3=-0.|' +
                'TinyNegative lenm14=-0.0000|' +
                'TinyNegative len14n2=       -0.0000|' +
                'TinyNegative len14n9=       -0.0000|' +
                'Negative len3=-1,|' +
                'Negative lenm14=-1,234.5000|' +
                'Negative len14n2=    -1234.5000|' +
                'Negative len14n9=    -1234.5000|' +
                'Positive len3=1,2|' +
                'Positive lenm14=1,234.1235|' +
                'Positive len14n2=     1234.1235|' +
                'Positive len14n9=     1234.1235|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure B1_FormatNumbers()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.B1 := 0;
        R.Modify();
        Cell('Zero f', Format(R.B1));
        Cell('Zero f1', Format(R.B1, 0, 1));
        Cell('Zero f2', Format(R.B1, 0, 2));
        Cell('Zero f9', Format(R.B1, 0, 9));
        Cell('Zero ss', StrSubstNo('%1', R.B1));
        R.B1 := -0.00004;
        R.Modify();
        Cell('TinyNegative f', Format(R.B1));
        Cell('TinyNegative f1', Format(R.B1, 0, 1));
        Cell('TinyNegative f2', Format(R.B1, 0, 2));
        Cell('TinyNegative f9', Format(R.B1, 0, 9));
        Cell('TinyNegative ss', StrSubstNo('%1', R.B1));
        R.B1 := -1234.5;
        R.Modify();
        Cell('Negative f', Format(R.B1));
        Cell('Negative f1', Format(R.B1, 0, 1));
        Cell('Negative f2', Format(R.B1, 0, 2));
        Cell('Negative f9', Format(R.B1, 0, 9));
        Cell('Negative ss', StrSubstNo('%1', R.B1));
        R.B1 := 1234.12345678;
        R.Modify();
        Cell('Positive f', Format(R.B1));
        Cell('Positive f1', Format(R.B1, 0, 1));
        Cell('Positive f2', Format(R.B1, 0, 2));
        Cell('Positive f9', Format(R.B1, 0, 9));
        Cell('Positive ss', StrSubstNo('%1', R.B1));
        Assert.AreEqual(
                'Zero f=0.00|' +
                'Zero f1=0.00|' +
                'Zero f2=0.00|' +
                'Zero f9=0.00|' +
                'Zero ss=0.00|' +
                'TinyNegative f=-0.00|' +
                'TinyNegative f1=-0.00|' +
                'TinyNegative f2=-0.00|' +
                'TinyNegative f9=-0.00|' +
                'TinyNegative ss=-0.00|' +
                'Negative f=-1,234.50|' +
                'Negative f1=-1234.50|' +
                'Negative f2=-1234.50|' +
                'Negative f9=-1234.50|' +
                'Negative ss=-1,234.50|' +
                'Positive f=1,234.12|' +
                'Positive f1=1234.12|' +
                'Positive f2=1234.12|' +
                'Positive f9=1234.12|' +
                'Positive ss=1,234.12|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure B1_FormatStrings()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.B1 := 0;
        R.Modify();
        Cell('Zero sf0', Format(R.B1, 0, '<Standard Format,0>'));
        Cell('Zero sf1', Format(R.B1, 0, '<Standard Format,1>'));
        Cell('Zero sf2', Format(R.B1, 0, '<Standard Format,2>'));
        Cell('Zero sign', Format(R.B1, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('Zero intdec3', Format(R.B1, 0, '<Integer><Decimals,3>'));
        R.B1 := -0.00004;
        R.Modify();
        Cell('TinyNegative sf0', Format(R.B1, 0, '<Standard Format,0>'));
        Cell('TinyNegative sf1', Format(R.B1, 0, '<Standard Format,1>'));
        Cell('TinyNegative sf2', Format(R.B1, 0, '<Standard Format,2>'));
        Cell('TinyNegative sign', Format(R.B1, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('TinyNegative intdec3', Format(R.B1, 0, '<Integer><Decimals,3>'));
        R.B1 := -1234.5;
        R.Modify();
        Cell('Negative sf0', Format(R.B1, 0, '<Standard Format,0>'));
        Cell('Negative sf1', Format(R.B1, 0, '<Standard Format,1>'));
        Cell('Negative sf2', Format(R.B1, 0, '<Standard Format,2>'));
        Cell('Negative sign', Format(R.B1, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('Negative intdec3', Format(R.B1, 0, '<Integer><Decimals,3>'));
        R.B1 := 1234.12345678;
        R.Modify();
        Cell('Positive sf0', Format(R.B1, 0, '<Standard Format,0>'));
        Cell('Positive sf1', Format(R.B1, 0, '<Standard Format,1>'));
        Cell('Positive sf2', Format(R.B1, 0, '<Standard Format,2>'));
        Cell('Positive sign', Format(R.B1, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('Positive intdec3', Format(R.B1, 0, '<Integer><Decimals,3>'));
        Assert.AreEqual(
                'Zero sf0=0.00|' +
                'Zero sf1=0.00|' +
                'Zero sf2=0.00|' +
                'Zero sign=0.00|' +
                'Zero intdec3=0.00|' +
                'TinyNegative sf0=-0.00|' +
                'TinyNegative sf1=-0.00|' +
                'TinyNegative sf2=-0.00|' +
                'TinyNegative sign=-0.00|' +
                'TinyNegative intdec3=0.00|' +
                'Negative sf0=-1,234.50|' +
                'Negative sf1=-1234.50|' +
                'Negative sf2=-1234.50|' +
                'Negative sign=-1,234.50|' +
                'Negative intdec3=1234.50|' +
                'Positive sf0=1,234.12|' +
                'Positive sf1=1234.12|' +
                'Positive sf2=1234.12|' +
                'Positive sign=1,234.12|' +
                'Positive intdec3=1234.12|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure B1_Lengths()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.B1 := 0;
        R.Modify();
        Cell('Zero len3', Format(R.B1, 3));
        Cell('Zero lenm14', Format(R.B1, -14));
        Cell('Zero len14n2', Format(R.B1, 14, 2));
        Cell('Zero len14n9', Format(R.B1, 14, 9));
        R.B1 := -0.00004;
        R.Modify();
        Cell('TinyNegative len3', Format(R.B1, 3));
        Cell('TinyNegative lenm14', Format(R.B1, -14));
        Cell('TinyNegative len14n2', Format(R.B1, 14, 2));
        Cell('TinyNegative len14n9', Format(R.B1, 14, 9));
        R.B1 := -1234.5;
        R.Modify();
        Cell('Negative len3', Format(R.B1, 3));
        Cell('Negative lenm14', Format(R.B1, -14));
        Cell('Negative len14n2', Format(R.B1, 14, 2));
        Cell('Negative len14n9', Format(R.B1, 14, 9));
        R.B1 := 1234.12345678;
        R.Modify();
        Cell('Positive len3', Format(R.B1, 3));
        Cell('Positive lenm14', Format(R.B1, -14));
        Cell('Positive len14n2', Format(R.B1, 14, 2));
        Cell('Positive len14n9', Format(R.B1, 14, 9));
        Assert.AreEqual(
                'Zero len3=0.0|' +
                'Zero lenm14=0.00|' +
                'Zero len14n2=          0.00|' +
                'Zero len14n9=          0.00|' +
                'TinyNegative len3=-0.|' +
                'TinyNegative lenm14=-0.00|' +
                'TinyNegative len14n2=         -0.00|' +
                'TinyNegative len14n9=         -0.00|' +
                'Negative len3=-1,|' +
                'Negative lenm14=-1,234.50|' +
                'Negative len14n2=      -1234.50|' +
                'Negative len14n9=      -1234.50|' +
                'Positive len3=1,2|' +
                'Positive lenm14=1,234.12|' +
                'Positive len14n2=       1234.12|' +
                'Positive len14n9=       1234.12|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure T4_FormatNumbers()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.T4 := 0;
        R.Modify();
        Cell('Zero f', Format(R.T4));
        Cell('Zero f1', Format(R.T4, 0, 1));
        Cell('Zero f2', Format(R.T4, 0, 2));
        Cell('Zero f9', Format(R.T4, 0, 9));
        Cell('Zero ss', StrSubstNo('%1', R.T4));
        R.T4 := -0.00004;
        R.Modify();
        Cell('TinyNegative f', Format(R.T4));
        Cell('TinyNegative f1', Format(R.T4, 0, 1));
        Cell('TinyNegative f2', Format(R.T4, 0, 2));
        Cell('TinyNegative f9', Format(R.T4, 0, 9));
        Cell('TinyNegative ss', StrSubstNo('%1', R.T4));
        R.T4 := -1234.5;
        R.Modify();
        Cell('Negative f', Format(R.T4));
        Cell('Negative f1', Format(R.T4, 0, 1));
        Cell('Negative f2', Format(R.T4, 0, 2));
        Cell('Negative f9', Format(R.T4, 0, 9));
        Cell('Negative ss', StrSubstNo('%1', R.T4));
        R.T4 := 1234.12345678;
        R.Modify();
        Cell('Positive f', Format(R.T4));
        Cell('Positive f1', Format(R.T4, 0, 1));
        Cell('Positive f2', Format(R.T4, 0, 2));
        Cell('Positive f9', Format(R.T4, 0, 9));
        Cell('Positive ss', StrSubstNo('%1', R.T4));
        Assert.AreEqual(
                'Zero f=0.000|' +
                'Zero f1=0.000|' +
                'Zero f2=0.000|' +
                'Zero f9=0.000|' +
                'Zero ss=0.000|' +
                'TinyNegative f=-0.000|' +
                'TinyNegative f1=-0.000|' +
                'TinyNegative f2=-0.000|' +
                'TinyNegative f9=-0.000|' +
                'TinyNegative ss=-0.000|' +
                'Negative f=-1,234.500|' +
                'Negative f1=-1234.500|' +
                'Negative f2=-1234.500|' +
                'Negative f9=-1234.500|' +
                'Negative ss=-1,234.500|' +
                'Positive f=1,234.123|' +
                'Positive f1=1234.123|' +
                'Positive f2=1234.123|' +
                'Positive f9=1234.123|' +
                'Positive ss=1,234.123|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure T4_FormatStrings()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.T4 := 0;
        R.Modify();
        Cell('Zero sf0', Format(R.T4, 0, '<Standard Format,0>'));
        Cell('Zero sf1', Format(R.T4, 0, '<Standard Format,1>'));
        Cell('Zero sf2', Format(R.T4, 0, '<Standard Format,2>'));
        Cell('Zero sign', Format(R.T4, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('Zero intdec3', Format(R.T4, 0, '<Integer><Decimals,3>'));
        R.T4 := -0.00004;
        R.Modify();
        Cell('TinyNegative sf0', Format(R.T4, 0, '<Standard Format,0>'));
        Cell('TinyNegative sf1', Format(R.T4, 0, '<Standard Format,1>'));
        Cell('TinyNegative sf2', Format(R.T4, 0, '<Standard Format,2>'));
        Cell('TinyNegative sign', Format(R.T4, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('TinyNegative intdec3', Format(R.T4, 0, '<Integer><Decimals,3>'));
        R.T4 := -1234.5;
        R.Modify();
        Cell('Negative sf0', Format(R.T4, 0, '<Standard Format,0>'));
        Cell('Negative sf1', Format(R.T4, 0, '<Standard Format,1>'));
        Cell('Negative sf2', Format(R.T4, 0, '<Standard Format,2>'));
        Cell('Negative sign', Format(R.T4, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('Negative intdec3', Format(R.T4, 0, '<Integer><Decimals,3>'));
        R.T4 := 1234.12345678;
        R.Modify();
        Cell('Positive sf0', Format(R.T4, 0, '<Standard Format,0>'));
        Cell('Positive sf1', Format(R.T4, 0, '<Standard Format,1>'));
        Cell('Positive sf2', Format(R.T4, 0, '<Standard Format,2>'));
        Cell('Positive sign', Format(R.T4, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('Positive intdec3', Format(R.T4, 0, '<Integer><Decimals,3>'));
        Assert.AreEqual(
                'Zero sf0=0.000|' +
                'Zero sf1=0.000|' +
                'Zero sf2=0.000|' +
                'Zero sign=0.000|' +
                'Zero intdec3=0.00|' +
                'TinyNegative sf0=-0.000|' +
                'TinyNegative sf1=-0.000|' +
                'TinyNegative sf2=-0.000|' +
                'TinyNegative sign=-0.000|' +
                'TinyNegative intdec3=0.00|' +
                'Negative sf0=-1,234.500|' +
                'Negative sf1=-1234.500|' +
                'Negative sf2=-1234.500|' +
                'Negative sign=-1,234.500|' +
                'Negative intdec3=1234.50|' +
                'Positive sf0=1,234.123|' +
                'Positive sf1=1234.123|' +
                'Positive sf2=1234.123|' +
                'Positive sign=1,234.123|' +
                'Positive intdec3=1234***|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure T4_Lengths()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.T4 := 0;
        R.Modify();
        Cell('Zero len3', Format(R.T4, 3));
        Cell('Zero lenm14', Format(R.T4, -14));
        Cell('Zero len14n2', Format(R.T4, 14, 2));
        Cell('Zero len14n9', Format(R.T4, 14, 9));
        R.T4 := -0.00004;
        R.Modify();
        Cell('TinyNegative len3', Format(R.T4, 3));
        Cell('TinyNegative lenm14', Format(R.T4, -14));
        Cell('TinyNegative len14n2', Format(R.T4, 14, 2));
        Cell('TinyNegative len14n9', Format(R.T4, 14, 9));
        R.T4 := -1234.5;
        R.Modify();
        Cell('Negative len3', Format(R.T4, 3));
        Cell('Negative lenm14', Format(R.T4, -14));
        Cell('Negative len14n2', Format(R.T4, 14, 2));
        Cell('Negative len14n9', Format(R.T4, 14, 9));
        R.T4 := 1234.12345678;
        R.Modify();
        Cell('Positive len3', Format(R.T4, 3));
        Cell('Positive lenm14', Format(R.T4, -14));
        Cell('Positive len14n2', Format(R.T4, 14, 2));
        Cell('Positive len14n9', Format(R.T4, 14, 9));
        Assert.AreEqual(
                'Zero len3=0.0|' +
                'Zero lenm14=0.000|' +
                'Zero len14n2=         0.000|' +
                'Zero len14n9=         0.000|' +
                'TinyNegative len3=-0.|' +
                'TinyNegative lenm14=-0.000|' +
                'TinyNegative len14n2=        -0.000|' +
                'TinyNegative len14n9=        -0.000|' +
                'Negative len3=-1,|' +
                'Negative lenm14=-1,234.500|' +
                'Negative len14n2=     -1234.500|' +
                'Negative len14n9=     -1234.500|' +
                'Positive len3=1,2|' +
                'Positive lenm14=1,234.123|' +
                'Positive len14n2=      1234.123|' +
                'Positive len14n9=      1234.123|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure T5_FormatNumbers()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.T5 := 0;
        R.Modify();
        Cell('Zero f', Format(R.T5));
        Cell('Zero f1', Format(R.T5, 0, 1));
        Cell('Zero f2', Format(R.T5, 0, 2));
        Cell('Zero f9', Format(R.T5, 0, 9));
        Cell('Zero ss', StrSubstNo('%1', R.T5));
        R.T5 := -0.00004;
        R.Modify();
        Cell('TinyNegative f', Format(R.T5));
        Cell('TinyNegative f1', Format(R.T5, 0, 1));
        Cell('TinyNegative f2', Format(R.T5, 0, 2));
        Cell('TinyNegative f9', Format(R.T5, 0, 9));
        Cell('TinyNegative ss', StrSubstNo('%1', R.T5));
        R.T5 := -1234.5;
        R.Modify();
        Cell('Negative f', Format(R.T5));
        Cell('Negative f1', Format(R.T5, 0, 1));
        Cell('Negative f2', Format(R.T5, 0, 2));
        Cell('Negative f9', Format(R.T5, 0, 9));
        Cell('Negative ss', StrSubstNo('%1', R.T5));
        R.T5 := 1234.12345678;
        R.Modify();
        Cell('Positive f', Format(R.T5));
        Cell('Positive f1', Format(R.T5, 0, 1));
        Cell('Positive f2', Format(R.T5, 0, 2));
        Cell('Positive f9', Format(R.T5, 0, 9));
        Cell('Positive ss', StrSubstNo('%1', R.T5));
        Assert.AreEqual(
                'Zero f=0.00|' +
                'Zero f1=0.00|' +
                'Zero f2=0.00|' +
                'Zero f9=0.00|' +
                'Zero ss=0.00|' +
                'TinyNegative f=-0.00004|' +
                'TinyNegative f1=-0.00004|' +
                'TinyNegative f2=-0.00004|' +
                'TinyNegative f9=-0.00004|' +
                'TinyNegative ss=-0.00004|' +
                'Negative f=-1,234.50|' +
                'Negative f1=-1234.50|' +
                'Negative f2=-1234.50|' +
                'Negative f9=-1234.50|' +
                'Negative ss=-1,234.50|' +
                'Positive f=1,234.12346|' +
                'Positive f1=1234.12346|' +
                'Positive f2=1234.12346|' +
                'Positive f9=1234.12346|' +
                'Positive ss=1,234.12346|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure T5_FormatStrings()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.T5 := 0;
        R.Modify();
        Cell('Zero sf0', Format(R.T5, 0, '<Standard Format,0>'));
        Cell('Zero sf1', Format(R.T5, 0, '<Standard Format,1>'));
        Cell('Zero sf2', Format(R.T5, 0, '<Standard Format,2>'));
        Cell('Zero sign', Format(R.T5, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('Zero intdec3', Format(R.T5, 0, '<Integer><Decimals,3>'));
        R.T5 := -0.00004;
        R.Modify();
        Cell('TinyNegative sf0', Format(R.T5, 0, '<Standard Format,0>'));
        Cell('TinyNegative sf1', Format(R.T5, 0, '<Standard Format,1>'));
        Cell('TinyNegative sf2', Format(R.T5, 0, '<Standard Format,2>'));
        Cell('TinyNegative sign', Format(R.T5, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('TinyNegative intdec3', Format(R.T5, 0, '<Integer><Decimals,3>'));
        R.T5 := -1234.5;
        R.Modify();
        Cell('Negative sf0', Format(R.T5, 0, '<Standard Format,0>'));
        Cell('Negative sf1', Format(R.T5, 0, '<Standard Format,1>'));
        Cell('Negative sf2', Format(R.T5, 0, '<Standard Format,2>'));
        Cell('Negative sign', Format(R.T5, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('Negative intdec3', Format(R.T5, 0, '<Integer><Decimals,3>'));
        R.T5 := 1234.12345678;
        R.Modify();
        Cell('Positive sf0', Format(R.T5, 0, '<Standard Format,0>'));
        Cell('Positive sf1', Format(R.T5, 0, '<Standard Format,1>'));
        Cell('Positive sf2', Format(R.T5, 0, '<Standard Format,2>'));
        Cell('Positive sign', Format(R.T5, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('Positive intdec3', Format(R.T5, 0, '<Integer><Decimals,3>'));
        Assert.AreEqual(
                'Zero sf0=0.00|' +
                'Zero sf1=0.00|' +
                'Zero sf2=0.00|' +
                'Zero sign=0.00|' +
                'Zero intdec3=0.00|' +
                'TinyNegative sf0=-0.00004|' +
                'TinyNegative sf1=-0.00004|' +
                'TinyNegative sf2=-0.00004|' +
                'TinyNegative sign=-0.00004|' +
                'TinyNegative intdec3=0***|' +
                'Negative sf0=-1,234.50|' +
                'Negative sf1=-1234.50|' +
                'Negative sf2=-1234.50|' +
                'Negative sign=-1,234.50|' +
                'Negative intdec3=1234.50|' +
                'Positive sf0=1,234.12346|' +
                'Positive sf1=1234.12346|' +
                'Positive sf2=1234.12346|' +
                'Positive sign=1,234.12346|' +
                'Positive intdec3=1234***|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure T5_Lengths()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.T5 := 0;
        R.Modify();
        Cell('Zero len3', Format(R.T5, 3));
        Cell('Zero lenm14', Format(R.T5, -14));
        Cell('Zero len14n2', Format(R.T5, 14, 2));
        Cell('Zero len14n9', Format(R.T5, 14, 9));
        R.T5 := -0.00004;
        R.Modify();
        Cell('TinyNegative len3', Format(R.T5, 3));
        Cell('TinyNegative lenm14', Format(R.T5, -14));
        Cell('TinyNegative len14n2', Format(R.T5, 14, 2));
        Cell('TinyNegative len14n9', Format(R.T5, 14, 9));
        R.T5 := -1234.5;
        R.Modify();
        Cell('Negative len3', Format(R.T5, 3));
        Cell('Negative lenm14', Format(R.T5, -14));
        Cell('Negative len14n2', Format(R.T5, 14, 2));
        Cell('Negative len14n9', Format(R.T5, 14, 9));
        R.T5 := 1234.12345678;
        R.Modify();
        Cell('Positive len3', Format(R.T5, 3));
        Cell('Positive lenm14', Format(R.T5, -14));
        Cell('Positive len14n2', Format(R.T5, 14, 2));
        Cell('Positive len14n9', Format(R.T5, 14, 9));
        Assert.AreEqual(
                'Zero len3=0.0|' +
                'Zero lenm14=0.00|' +
                'Zero len14n2=          0.00|' +
                'Zero len14n9=          0.00|' +
                'TinyNegative len3=-0.|' +
                'TinyNegative lenm14=-0.00004|' +
                'TinyNegative len14n2=      -0.00004|' +
                'TinyNegative len14n9=      -0.00004|' +
                'Negative len3=-1,|' +
                'Negative lenm14=-1,234.50|' +
                'Negative len14n2=      -1234.50|' +
                'Negative len14n9=      -1234.50|' +
                'Positive len3=1,2|' +
                'Positive lenm14=1,234.12346|' +
                'Positive len14n2=    1234.12346|' +
                'Positive len14n9=    1234.12346|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure F2_FormatNumbers()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.F2 := 0;
        R.Modify();
        Cell('Zero f', Format(R.F2));
        Cell('Zero f1', Format(R.F2, 0, 1));
        Cell('Zero f2', Format(R.F2, 0, 2));
        Cell('Zero f9', Format(R.F2, 0, 9));
        Cell('Zero ss', StrSubstNo('%1', R.F2));
        R.F2 := -0.00004;
        R.Modify();
        Cell('TinyNegative f', Format(R.F2));
        Cell('TinyNegative f1', Format(R.F2, 0, 1));
        Cell('TinyNegative f2', Format(R.F2, 0, 2));
        Cell('TinyNegative f9', Format(R.F2, 0, 9));
        Cell('TinyNegative ss', StrSubstNo('%1', R.F2));
        R.F2 := -1234.5;
        R.Modify();
        Cell('Negative f', Format(R.F2));
        Cell('Negative f1', Format(R.F2, 0, 1));
        Cell('Negative f2', Format(R.F2, 0, 2));
        Cell('Negative f9', Format(R.F2, 0, 9));
        Cell('Negative ss', StrSubstNo('%1', R.F2));
        R.F2 := 1234.12345678;
        R.Modify();
        Cell('Positive f', Format(R.F2));
        Cell('Positive f1', Format(R.F2, 0, 1));
        Cell('Positive f2', Format(R.F2, 0, 2));
        Cell('Positive f9', Format(R.F2, 0, 9));
        Cell('Positive ss', StrSubstNo('%1', R.F2));
        Assert.AreEqual(
                'Zero f=0.0000|' +
                'Zero f1=0.0000|' +
                'Zero f2=0.0000|' +
                'Zero f9=0.0000|' +
                'Zero ss=0.0000|' +
                'TinyNegative f=-0.0000|' +
                'TinyNegative f1=-0.0000|' +
                'TinyNegative f2=-0.0000|' +
                'TinyNegative f9=-0.0000|' +
                'TinyNegative ss=-0.0000|' +
                'Negative f=-1,234.5000|' +
                'Negative f1=-1234.5000|' +
                'Negative f2=-1234.5000|' +
                'Negative f9=-1234.5000|' +
                'Negative ss=-1,234.5000|' +
                'Positive f=1,234.1235|' +
                'Positive f1=1234.1235|' +
                'Positive f2=1234.1235|' +
                'Positive f9=1234.1235|' +
                'Positive ss=1,234.1235|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure F2_FormatStrings()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.F2 := 0;
        R.Modify();
        Cell('Zero sf0', Format(R.F2, 0, '<Standard Format,0>'));
        Cell('Zero sf1', Format(R.F2, 0, '<Standard Format,1>'));
        Cell('Zero sf2', Format(R.F2, 0, '<Standard Format,2>'));
        Cell('Zero sign', Format(R.F2, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('Zero intdec3', Format(R.F2, 0, '<Integer><Decimals,3>'));
        R.F2 := -0.00004;
        R.Modify();
        Cell('TinyNegative sf0', Format(R.F2, 0, '<Standard Format,0>'));
        Cell('TinyNegative sf1', Format(R.F2, 0, '<Standard Format,1>'));
        Cell('TinyNegative sf2', Format(R.F2, 0, '<Standard Format,2>'));
        Cell('TinyNegative sign', Format(R.F2, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('TinyNegative intdec3', Format(R.F2, 0, '<Integer><Decimals,3>'));
        R.F2 := -1234.5;
        R.Modify();
        Cell('Negative sf0', Format(R.F2, 0, '<Standard Format,0>'));
        Cell('Negative sf1', Format(R.F2, 0, '<Standard Format,1>'));
        Cell('Negative sf2', Format(R.F2, 0, '<Standard Format,2>'));
        Cell('Negative sign', Format(R.F2, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('Negative intdec3', Format(R.F2, 0, '<Integer><Decimals,3>'));
        R.F2 := 1234.12345678;
        R.Modify();
        Cell('Positive sf0', Format(R.F2, 0, '<Standard Format,0>'));
        Cell('Positive sf1', Format(R.F2, 0, '<Standard Format,1>'));
        Cell('Positive sf2', Format(R.F2, 0, '<Standard Format,2>'));
        Cell('Positive sign', Format(R.F2, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('Positive intdec3', Format(R.F2, 0, '<Integer><Decimals,3>'));
        Assert.AreEqual(
                'Zero sf0=0.0000|' +
                'Zero sf1=0.0000|' +
                'Zero sf2=0.0000|' +
                'Zero sign=0.0000|' +
                'Zero intdec3=0.00|' +
                'TinyNegative sf0=-0.0000|' +
                'TinyNegative sf1=-0.0000|' +
                'TinyNegative sf2=-0.0000|' +
                'TinyNegative sign=-0.0000|' +
                'TinyNegative intdec3=0.00|' +
                'Negative sf0=-1,234.5000|' +
                'Negative sf1=-1234.5000|' +
                'Negative sf2=-1234.5000|' +
                'Negative sign=-1,234.5000|' +
                'Negative intdec3=1234.50|' +
                'Positive sf0=1,234.1235|' +
                'Positive sf1=1234.1235|' +
                'Positive sf2=1234.1235|' +
                'Positive sign=1,234.1235|' +
                'Positive intdec3=1234***|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure F2_Lengths()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.F2 := 0;
        R.Modify();
        Cell('Zero len3', Format(R.F2, 3));
        Cell('Zero lenm14', Format(R.F2, -14));
        Cell('Zero len14n2', Format(R.F2, 14, 2));
        Cell('Zero len14n9', Format(R.F2, 14, 9));
        R.F2 := -0.00004;
        R.Modify();
        Cell('TinyNegative len3', Format(R.F2, 3));
        Cell('TinyNegative lenm14', Format(R.F2, -14));
        Cell('TinyNegative len14n2', Format(R.F2, 14, 2));
        Cell('TinyNegative len14n9', Format(R.F2, 14, 9));
        R.F2 := -1234.5;
        R.Modify();
        Cell('Negative len3', Format(R.F2, 3));
        Cell('Negative lenm14', Format(R.F2, -14));
        Cell('Negative len14n2', Format(R.F2, 14, 2));
        Cell('Negative len14n9', Format(R.F2, 14, 9));
        R.F2 := 1234.12345678;
        R.Modify();
        Cell('Positive len3', Format(R.F2, 3));
        Cell('Positive lenm14', Format(R.F2, -14));
        Cell('Positive len14n2', Format(R.F2, 14, 2));
        Cell('Positive len14n9', Format(R.F2, 14, 9));
        Assert.AreEqual(
                'Zero len3=0.0|' +
                'Zero lenm14=0.0000|' +
                'Zero len14n2=        0.0000|' +
                'Zero len14n9=        0.0000|' +
                'TinyNegative len3=-0.|' +
                'TinyNegative lenm14=-0.0000|' +
                'TinyNegative len14n2=       -0.0000|' +
                'TinyNegative len14n9=       -0.0000|' +
                'Negative len3=-1,|' +
                'Negative lenm14=-1,234.5000|' +
                'Negative len14n2=    -1234.5000|' +
                'Negative len14n9=    -1234.5000|' +
                'Positive len3=1,2|' +
                'Positive lenm14=1,234.1235|' +
                'Positive len14n2=     1234.1235|' +
                'Positive len14n9=     1234.1235|',
            Out.ToText(), 'cells');
    end;

    local procedure Cell(Name: Text; Value: Text)
    begin
        Out.Append(Name + '=' + Value + '|');
    end;

    local procedure Setup(var R: Record "FFE Row")
    var
        Currency: Record Currency;
    begin
        Out.Clear();
        if not Currency.Get('FFD') then begin
            Currency.Init();
            Currency.Code := 'FFD';
            Currency.Insert();
        end;
        Currency."Amount Rounding Precision" := 0.001;
        Currency."Unit-Amount Rounding Precision" := 0.0001;
        Currency."Amount Decimal Places" := '3:3';
        Currency."Unit-Amount Decimal Places" := '4:4';
        Currency.Modify();
        R.DeleteAll();
        R.Init();
        R.PK := 1;
        R.Code1 := 'FFD';
        R.Insert();
    end;
}
