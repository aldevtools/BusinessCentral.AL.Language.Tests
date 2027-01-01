// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-decimalplaces-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autoformattype-property
// Scope: in-scope
// Fixtures used: Library Assert; own objects of DecimalFormatFixtures.al; Currency 'FFD' (own row of the Base Application table:
//   rounding 0.001 / 0.0001, decimal places '3:3' amount and '4:4' unit amount)
// Probe: AL Runner issues 12466 and 12050. Each test sets one field, reads it through several calls and compares all of them in
//   one string of name=text cells, so one failure shows every cell.
// Table "FFE Row", DecimalPlaces = 3 : (open maximum): one test per value and calls group, lengths included.
//   Whether BC 27 pads as BC 28.5 does is what this codeunit answers.
//   Every expected value was measured on a local BC 28.5 (Linux, W1, en-US session) and generated from that result by a script.
//   BC 27 was not measured before this file.
//   Not measured: other languages, negative values for the fields of table "FFD Row", a currency with other decimal places,
//   General Ledger Setup other than the W1 default, RecordRef values of table "FFE Row", page display of table "FFE Row".
// BC versions: 27, 28, 29 by CI
codeunit 88423 "FFE Open Max Places Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit "Library Assert";
        Out: TextBuilder;

    [Test]
    procedure D3Min_OpenMax_Zero_FormatNumbers()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.D3Min := 0;
        R.Modify();
        Cell('f', Format(R.D3Min));
        Cell('f1', Format(R.D3Min, 0, 1));
        Cell('f2', Format(R.D3Min, 0, 2));
        Cell('f9', Format(R.D3Min, 0, 9));
        Cell('ss', StrSubstNo('%1', R.D3Min));
        Assert.AreEqual(
                'f=0.000|' +
                'f1=0.000|' +
                'f2=0.000|' +
                'f9=0.000|' +
                'ss=0.000|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure D3Min_OpenMax_TinyNegative_FormatNumbers()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.D3Min := -0.00004;
        R.Modify();
        Cell('f', Format(R.D3Min));
        Cell('f1', Format(R.D3Min, 0, 1));
        Cell('f2', Format(R.D3Min, 0, 2));
        Cell('f9', Format(R.D3Min, 0, 9));
        Cell('ss', StrSubstNo('%1', R.D3Min));
        Assert.AreEqual(
                'f=-0.00004|' +
                'f1=-0.00004|' +
                'f2=-0.00004|' +
                'f9=-0.00004|' +
                'ss=-0.00004|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure D3Min_OpenMax_Negative_FormatNumbers()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.D3Min := -1234.5;
        R.Modify();
        Cell('f', Format(R.D3Min));
        Cell('f1', Format(R.D3Min, 0, 1));
        Cell('f2', Format(R.D3Min, 0, 2));
        Cell('f9', Format(R.D3Min, 0, 9));
        Cell('ss', StrSubstNo('%1', R.D3Min));
        Assert.AreEqual(
                'f=-1,234.500|' +
                'f1=-1234.500|' +
                'f2=-1234.500|' +
                'f9=-1234.500|' +
                'ss=-1,234.500|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure D3Min_OpenMax_Positive_FormatNumbers()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.D3Min := 1234.12345678;
        R.Modify();
        Cell('f', Format(R.D3Min));
        Cell('f1', Format(R.D3Min, 0, 1));
        Cell('f2', Format(R.D3Min, 0, 2));
        Cell('f9', Format(R.D3Min, 0, 9));
        Cell('ss', StrSubstNo('%1', R.D3Min));
        Assert.AreEqual(
                'f=1,234.12345678|' +
                'f1=1234.12345678|' +
                'f2=1234.12345678|' +
                'f9=1234.12345678|' +
                'ss=1,234.12345678|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure D3Min_OpenMax_Zero_FormatStrings()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.D3Min := 0;
        R.Modify();
        Cell('sf0', Format(R.D3Min, 0, '<Standard Format,0>'));
        Cell('sf1', Format(R.D3Min, 0, '<Standard Format,1>'));
        Cell('sf2', Format(R.D3Min, 0, '<Standard Format,2>'));
        Cell('sign', Format(R.D3Min, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('intdec3', Format(R.D3Min, 0, '<Integer><Decimals,3>'));
        Assert.AreEqual(
                'sf0=0.000|' +
                'sf1=0.000|' +
                'sf2=0.000|' +
                'sign=0.000|' +
                'intdec3=0.00|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure D3Min_OpenMax_TinyNegative_FormatStrings()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.D3Min := -0.00004;
        R.Modify();
        Cell('sf0', Format(R.D3Min, 0, '<Standard Format,0>'));
        Cell('sf1', Format(R.D3Min, 0, '<Standard Format,1>'));
        Cell('sf2', Format(R.D3Min, 0, '<Standard Format,2>'));
        Cell('sign', Format(R.D3Min, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('intdec3', Format(R.D3Min, 0, '<Integer><Decimals,3>'));
        Assert.AreEqual(
                'sf0=-0.00004|' +
                'sf1=-0.00004|' +
                'sf2=-0.00004|' +
                'sign=-0.00004|' +
                'intdec3=0***|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure D3Min_OpenMax_Negative_FormatStrings()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.D3Min := -1234.5;
        R.Modify();
        Cell('sf0', Format(R.D3Min, 0, '<Standard Format,0>'));
        Cell('sf1', Format(R.D3Min, 0, '<Standard Format,1>'));
        Cell('sf2', Format(R.D3Min, 0, '<Standard Format,2>'));
        Cell('sign', Format(R.D3Min, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('intdec3', Format(R.D3Min, 0, '<Integer><Decimals,3>'));
        Assert.AreEqual(
                'sf0=-1,234.500|' +
                'sf1=-1234.500|' +
                'sf2=-1234.500|' +
                'sign=-1,234.500|' +
                'intdec3=1234.50|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure D3Min_OpenMax_Positive_FormatStrings()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.D3Min := 1234.12345678;
        R.Modify();
        Cell('sf0', Format(R.D3Min, 0, '<Standard Format,0>'));
        Cell('sf1', Format(R.D3Min, 0, '<Standard Format,1>'));
        Cell('sf2', Format(R.D3Min, 0, '<Standard Format,2>'));
        Cell('sign', Format(R.D3Min, 0, '<Sign><Integer Thousand><Decimals>'));
        Cell('intdec3', Format(R.D3Min, 0, '<Integer><Decimals,3>'));
        Assert.AreEqual(
                'sf0=1,234.12345678|' +
                'sf1=1234.12345678|' +
                'sf2=1234.12345678|' +
                'sign=1,234.12345678|' +
                'intdec3=1234***|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure D3Min_OpenMax_Zero_Lengths()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.D3Min := 0;
        R.Modify();
        Cell('len3', Format(R.D3Min, 3));
        Cell('lenm14', Format(R.D3Min, -14));
        Cell('len14n2', Format(R.D3Min, 14, 2));
        Cell('len14n9', Format(R.D3Min, 14, 9));
        Assert.AreEqual(
                'len3=0.0|' +
                'lenm14=0.000|' +
                'len14n2=         0.000|' +
                'len14n9=         0.000|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure D3Min_OpenMax_TinyNegative_Lengths()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.D3Min := -0.00004;
        R.Modify();
        Cell('len3', Format(R.D3Min, 3));
        Cell('lenm14', Format(R.D3Min, -14));
        Cell('len14n2', Format(R.D3Min, 14, 2));
        Cell('len14n9', Format(R.D3Min, 14, 9));
        Assert.AreEqual(
                'len3=-0.|' +
                'lenm14=-0.00004|' +
                'len14n2=      -0.00004|' +
                'len14n9=      -0.00004|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure D3Min_OpenMax_Negative_Lengths()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.D3Min := -1234.5;
        R.Modify();
        Cell('len3', Format(R.D3Min, 3));
        Cell('lenm14', Format(R.D3Min, -14));
        Cell('len14n2', Format(R.D3Min, 14, 2));
        Cell('len14n9', Format(R.D3Min, 14, 9));
        Assert.AreEqual(
                'len3=-1,|' +
                'lenm14=-1,234.500|' +
                'len14n2=     -1234.500|' +
                'len14n9=     -1234.500|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure D3Min_OpenMax_Positive_Lengths()
    var
        R: Record "FFE Row";
    begin
        Setup(R);
        R.D3Min := 1234.12345678;
        R.Modify();
        Cell('len3', Format(R.D3Min, 3));
        Cell('lenm14', Format(R.D3Min, -14));
        Cell('len14n2', Format(R.D3Min, 14, 2));
        Cell('len14n9', Format(R.D3Min, 14, 9));
        Assert.AreEqual(
                'len3=1,2|' +
                'lenm14=1,234.12345678|' +
                'len14n2= 1234.12345678|' +
                'len14n9= 1234.12345678|',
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
