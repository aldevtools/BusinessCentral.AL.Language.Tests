// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-decimalplaces-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autoformattype-property
// Scope: in-scope
// Fixtures used: Library Assert; own objects of DecimalFormatFixtures.al; Currency 'FFD' (own row of the Base Application table:
//   rounding 0.001 / 0.0001, decimal places '3:3' amount and '4:4' unit amount)
// Probe: AL Runner issues 12466 and 12050. Each test sets one field, reads it through several calls and compares all of them in
//   one string of name=text cells, so one failure shows every cell.
// Fields with DecimalPlaces = n : (open maximum) and no AutoFormat of their own, one test per value, calls group and field.
//   BC 28.5 pads to the minimum places (0 with 3 : shows 0.000). Whether BC 27 does the same is what this codeunit answers.
//   Every expected value was measured on a local BC 28.5 (Linux, W1, en-US session) and generated from that result by a script.
//   BC 27 was not measured before this file.
//   Not measured: other languages, negative values for the fields of table "FFD Row", a currency with other decimal places,
//   General Ledger Setup other than the W1 default, RecordRef values of table "FFE Row", page display of table "FFE Row".
// BC versions: 27, 28, 29 by CI
codeunit 88421 "FFD Open Max Places Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit "Library Assert";
        Out: TextBuilder;

    [Test]
    procedure D3Min_OpenMax_Zero_FormatNumbers()
    var
        R: Record "FFD Row";
    begin
        Setup(R);
        R.D3Min := 0;
        R.Modify();
        Cell('f', Format(R.D3Min));
        Cell('f00', Format(R.D3Min, 0, 0));
        Cell('f01', Format(R.D3Min, 0, 1));
        Cell('f02', Format(R.D3Min, 0, 2));
        Cell('f09', Format(R.D3Min, 0, 9));
        Cell('f14', Format(R.D3Min, 14));
        Cell('f140', Format(R.D3Min, 14, 0));
        Cell('ss', StrSubstNo('%1', R.D3Min));
        Assert.AreEqual(
                'f=0.000|' +
                'f00=0.000|' +
                'f01=0.000|' +
                'f02=0.000|' +
                'f09=0.000|' +
                'f14=         0.000|' +
                'f140=         0.000|' +
                'ss=0.000|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure D3Min_OpenMax_Value_FormatNumbers()
    var
        R: Record "FFD Row";
    begin
        Setup(R);
        R.D3Min := 1234.5678;
        R.Modify();
        Cell('f', Format(R.D3Min));
        Cell('f00', Format(R.D3Min, 0, 0));
        Cell('f01', Format(R.D3Min, 0, 1));
        Cell('f02', Format(R.D3Min, 0, 2));
        Cell('f09', Format(R.D3Min, 0, 9));
        Cell('f14', Format(R.D3Min, 14));
        Cell('f140', Format(R.D3Min, 14, 0));
        Cell('ss', StrSubstNo('%1', R.D3Min));
        Assert.AreEqual(
                'f=1,234.5678|' +
                'f00=1,234.5678|' +
                'f01=1234.5678|' +
                'f02=1234.5678|' +
                'f09=1234.5678|' +
                'f14=    1,234.5678|' +
                'f140=    1,234.5678|' +
                'ss=1,234.5678|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure D3Min_OpenMax_Zero_FormatStrings()
    var
        R: Record "FFD Row";
    begin
        Setup(R);
        R.D3Min := 0;
        R.Modify();
        Cell('sf0', Format(R.D3Min, 0, '<Standard Format,0>'));
        Cell('sf1', Format(R.D3Min, 0, '<Standard Format,1>'));
        Cell('sf2', Format(R.D3Min, 0, '<Standard Format,2>'));
        Cell('intdec', Format(R.D3Min, 0, '<Integer Thousand><Decimals>'));
        Cell('prec33', Format(R.D3Min, 0, '<Precision,3:3><Standard Format,0>'));
        Assert.AreEqual(
                'sf0=0.000|' +
                'sf1=0.000|' +
                'sf2=0.000|' +
                'intdec=0.000|' +
                'prec33=0.000|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure D3Min_OpenMax_Value_FormatStrings()
    var
        R: Record "FFD Row";
    begin
        Setup(R);
        R.D3Min := 1234.5678;
        R.Modify();
        Cell('sf0', Format(R.D3Min, 0, '<Standard Format,0>'));
        Cell('sf1', Format(R.D3Min, 0, '<Standard Format,1>'));
        Cell('sf2', Format(R.D3Min, 0, '<Standard Format,2>'));
        Cell('intdec', Format(R.D3Min, 0, '<Integer Thousand><Decimals>'));
        Cell('prec33', Format(R.D3Min, 0, '<Precision,3:3><Standard Format,0>'));
        Assert.AreEqual(
                'sf0=1,234.5678|' +
                'sf1=1234.5678|' +
                'sf2=1234.5678|' +
                'intdec=1,234.5678|' +
                'prec33=1,234.568|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure D3Min_OpenMax_Zero_PageDisplay()
    var
        R: Record "FFD Row";
        P: TestPage "FFD Card";
    begin
        Setup(R);
        R.D3Min := 0;
        R.Modify();
        P.OpenView();
        P.GoToRecord(R);
        Cell('pg', P.D3Min.Value);
        P.Close();
        Assert.AreEqual(
                'pg=0.000|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure D3Min_OpenMax_Value_PageDisplay()
    var
        R: Record "FFD Row";
        P: TestPage "FFD Card";
    begin
        Setup(R);
        R.D3Min := 1234.5678;
        R.Modify();
        P.OpenView();
        P.GoToRecord(R);
        Cell('pg', P.D3Min.Value);
        P.Close();
        Assert.AreEqual(
                'pg=1,234.568|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure D3Min_OpenMax_Zero_FieldRef()
    var
        R: Record "FFD Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Setup(R);
        R.D3Min := 0;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(D3Min));
        Cell('fr', Format(FR.Value));
        Cell('fr9', Format(FR.Value, 0, 9));
        Cell('frsf0', Format(FR.Value, 0, '<Standard Format,0>'));
        Assert.AreEqual(
                'fr=0|' +
                'fr9=0|' +
                'frsf0=0|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure D3Min_OpenMax_Value_FieldRef()
    var
        R: Record "FFD Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Setup(R);
        R.D3Min := 1234.5678;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(D3Min));
        Cell('fr', Format(FR.Value));
        Cell('fr9', Format(FR.Value, 0, 9));
        Cell('frsf0', Format(FR.Value, 0, '<Standard Format,0>'));
        Assert.AreEqual(
                'fr=1,234.5678|' +
                'fr9=1234.5678|' +
                'frsf0=1,234.5678|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure D3Min_OpenMax_TestFieldError()
    var
        R: Record "FFD Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Setup(R);
        R.D3Min := 1234.5678;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(D3Min));
        asserterror FR.TestField(0);
        Assert.AreEqual(
                'D3Min must be equal to ''0''  in FFD Row: PK=1. Current value is ''1,234.5678''.',
            GetLastErrorText(), 'TestField error');
    end;

    [Test]
    procedure DMax5_OpenMax_Zero_FormatNumbers()
    var
        R: Record "FFD Row";
    begin
        Setup(R);
        R.DMax5 := 0;
        R.Modify();
        Cell('f', Format(R.DMax5));
        Cell('f00', Format(R.DMax5, 0, 0));
        Cell('f01', Format(R.DMax5, 0, 1));
        Cell('f02', Format(R.DMax5, 0, 2));
        Cell('f09', Format(R.DMax5, 0, 9));
        Cell('f14', Format(R.DMax5, 14));
        Cell('f140', Format(R.DMax5, 14, 0));
        Cell('ss', StrSubstNo('%1', R.DMax5));
        Assert.AreEqual(
                'f=0.00000|' +
                'f00=0.00000|' +
                'f01=0.00000|' +
                'f02=0.00000|' +
                'f09=0.00000|' +
                'f14=       0.00000|' +
                'f140=       0.00000|' +
                'ss=0.00000|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure DMax5_OpenMax_Value_FormatNumbers()
    var
        R: Record "FFD Row";
    begin
        Setup(R);
        R.DMax5 := 1234.5678;
        R.Modify();
        Cell('f', Format(R.DMax5));
        Cell('f00', Format(R.DMax5, 0, 0));
        Cell('f01', Format(R.DMax5, 0, 1));
        Cell('f02', Format(R.DMax5, 0, 2));
        Cell('f09', Format(R.DMax5, 0, 9));
        Cell('f14', Format(R.DMax5, 14));
        Cell('f140', Format(R.DMax5, 14, 0));
        Cell('ss', StrSubstNo('%1', R.DMax5));
        Assert.AreEqual(
                'f=1,234.56780|' +
                'f00=1,234.56780|' +
                'f01=1234.56780|' +
                'f02=1234.56780|' +
                'f09=1234.56780|' +
                'f14=   1,234.56780|' +
                'f140=   1,234.56780|' +
                'ss=1,234.56780|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure DMax5_OpenMax_Zero_FormatStrings()
    var
        R: Record "FFD Row";
    begin
        Setup(R);
        R.DMax5 := 0;
        R.Modify();
        Cell('sf0', Format(R.DMax5, 0, '<Standard Format,0>'));
        Cell('sf1', Format(R.DMax5, 0, '<Standard Format,1>'));
        Cell('sf2', Format(R.DMax5, 0, '<Standard Format,2>'));
        Cell('intdec', Format(R.DMax5, 0, '<Integer Thousand><Decimals>'));
        Cell('prec33', Format(R.DMax5, 0, '<Precision,3:3><Standard Format,0>'));
        Assert.AreEqual(
                'sf0=0.00000|' +
                'sf1=0.00000|' +
                'sf2=0.00000|' +
                'intdec=0.00000|' +
                'prec33=0.000|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure DMax5_OpenMax_Value_FormatStrings()
    var
        R: Record "FFD Row";
    begin
        Setup(R);
        R.DMax5 := 1234.5678;
        R.Modify();
        Cell('sf0', Format(R.DMax5, 0, '<Standard Format,0>'));
        Cell('sf1', Format(R.DMax5, 0, '<Standard Format,1>'));
        Cell('sf2', Format(R.DMax5, 0, '<Standard Format,2>'));
        Cell('intdec', Format(R.DMax5, 0, '<Integer Thousand><Decimals>'));
        Cell('prec33', Format(R.DMax5, 0, '<Precision,3:3><Standard Format,0>'));
        Assert.AreEqual(
                'sf0=1,234.56780|' +
                'sf1=1234.56780|' +
                'sf2=1234.56780|' +
                'intdec=1,234.56780|' +
                'prec33=1,234.568|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure DMax5_OpenMax_Zero_PageDisplay()
    var
        R: Record "FFD Row";
        P: TestPage "FFD Card";
    begin
        Setup(R);
        R.DMax5 := 0;
        R.Modify();
        P.OpenView();
        P.GoToRecord(R);
        Cell('pg', P.DMax5.Value);
        P.Close();
        Assert.AreEqual(
                'pg=0.00000|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure DMax5_OpenMax_Value_PageDisplay()
    var
        R: Record "FFD Row";
        P: TestPage "FFD Card";
    begin
        Setup(R);
        R.DMax5 := 1234.5678;
        R.Modify();
        P.OpenView();
        P.GoToRecord(R);
        Cell('pg', P.DMax5.Value);
        P.Close();
        Assert.AreEqual(
                'pg=1,234.56780|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure DMax5_OpenMax_Zero_FieldRef()
    var
        R: Record "FFD Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Setup(R);
        R.DMax5 := 0;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(DMax5));
        Cell('fr', Format(FR.Value));
        Cell('fr9', Format(FR.Value, 0, 9));
        Cell('frsf0', Format(FR.Value, 0, '<Standard Format,0>'));
        Assert.AreEqual(
                'fr=0|' +
                'fr9=0|' +
                'frsf0=0|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure DMax5_OpenMax_Value_FieldRef()
    var
        R: Record "FFD Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Setup(R);
        R.DMax5 := 1234.5678;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(DMax5));
        Cell('fr', Format(FR.Value));
        Cell('fr9', Format(FR.Value, 0, 9));
        Cell('frsf0', Format(FR.Value, 0, '<Standard Format,0>'));
        Assert.AreEqual(
                'fr=1,234.5678|' +
                'fr9=1234.5678|' +
                'frsf0=1,234.5678|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure DMax5_OpenMax_TestFieldError()
    var
        R: Record "FFD Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Setup(R);
        R.DMax5 := 1234.5678;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(DMax5));
        asserterror FR.TestField(0);
        Assert.AreEqual(
                'DMax5 must be equal to ''0''  in FFD Row: PK=1. Current value is ''1,234.5678''.',
            GetLastErrorText(), 'TestField error');
    end;

    [Test]
    procedure D1Min_OpenMax_Zero_FormatNumbers()
    var
        R: Record "FFD Row";
    begin
        Setup(R);
        R.D1Min := 0;
        R.Modify();
        Cell('f', Format(R.D1Min));
        Cell('f00', Format(R.D1Min, 0, 0));
        Cell('f01', Format(R.D1Min, 0, 1));
        Cell('f02', Format(R.D1Min, 0, 2));
        Cell('f09', Format(R.D1Min, 0, 9));
        Cell('f14', Format(R.D1Min, 14));
        Cell('f140', Format(R.D1Min, 14, 0));
        Cell('ss', StrSubstNo('%1', R.D1Min));
        Assert.AreEqual(
                'f=0.0|' +
                'f00=0.0|' +
                'f01=0.0|' +
                'f02=0.0|' +
                'f09=0.0|' +
                'f14=           0.0|' +
                'f140=           0.0|' +
                'ss=0.0|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure D1Min_OpenMax_Value_FormatNumbers()
    var
        R: Record "FFD Row";
    begin
        Setup(R);
        R.D1Min := 1234.5678;
        R.Modify();
        Cell('f', Format(R.D1Min));
        Cell('f00', Format(R.D1Min, 0, 0));
        Cell('f01', Format(R.D1Min, 0, 1));
        Cell('f02', Format(R.D1Min, 0, 2));
        Cell('f09', Format(R.D1Min, 0, 9));
        Cell('f14', Format(R.D1Min, 14));
        Cell('f140', Format(R.D1Min, 14, 0));
        Cell('ss', StrSubstNo('%1', R.D1Min));
        Assert.AreEqual(
                'f=1,234.5678|' +
                'f00=1,234.5678|' +
                'f01=1234.5678|' +
                'f02=1234.5678|' +
                'f09=1234.5678|' +
                'f14=    1,234.5678|' +
                'f140=    1,234.5678|' +
                'ss=1,234.5678|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure D1Min_OpenMax_Zero_FormatStrings()
    var
        R: Record "FFD Row";
    begin
        Setup(R);
        R.D1Min := 0;
        R.Modify();
        Cell('sf0', Format(R.D1Min, 0, '<Standard Format,0>'));
        Cell('sf1', Format(R.D1Min, 0, '<Standard Format,1>'));
        Cell('sf2', Format(R.D1Min, 0, '<Standard Format,2>'));
        Cell('intdec', Format(R.D1Min, 0, '<Integer Thousand><Decimals>'));
        Cell('prec33', Format(R.D1Min, 0, '<Precision,3:3><Standard Format,0>'));
        Assert.AreEqual(
                'sf0=0.0|' +
                'sf1=0.0|' +
                'sf2=0.0|' +
                'intdec=0.0|' +
                'prec33=0.000|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure D1Min_OpenMax_Value_FormatStrings()
    var
        R: Record "FFD Row";
    begin
        Setup(R);
        R.D1Min := 1234.5678;
        R.Modify();
        Cell('sf0', Format(R.D1Min, 0, '<Standard Format,0>'));
        Cell('sf1', Format(R.D1Min, 0, '<Standard Format,1>'));
        Cell('sf2', Format(R.D1Min, 0, '<Standard Format,2>'));
        Cell('intdec', Format(R.D1Min, 0, '<Integer Thousand><Decimals>'));
        Cell('prec33', Format(R.D1Min, 0, '<Precision,3:3><Standard Format,0>'));
        Assert.AreEqual(
                'sf0=1,234.5678|' +
                'sf1=1234.5678|' +
                'sf2=1234.5678|' +
                'intdec=1,234.5678|' +
                'prec33=1,234.568|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure D1Min_OpenMax_Zero_PageDisplay()
    var
        R: Record "FFD Row";
        P: TestPage "FFD Card";
    begin
        Setup(R);
        R.D1Min := 0;
        R.Modify();
        P.OpenView();
        P.GoToRecord(R);
        Cell('pg', P.D1Min.Value);
        P.Close();
        Assert.AreEqual(
                'pg=0.0|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure D1Min_OpenMax_Value_PageDisplay()
    var
        R: Record "FFD Row";
        P: TestPage "FFD Card";
    begin
        Setup(R);
        R.D1Min := 1234.5678;
        R.Modify();
        P.OpenView();
        P.GoToRecord(R);
        Cell('pg', P.D1Min.Value);
        P.Close();
        Assert.AreEqual(
                'pg=1,234.6|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure D1Min_OpenMax_Zero_FieldRef()
    var
        R: Record "FFD Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Setup(R);
        R.D1Min := 0;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(D1Min));
        Cell('fr', Format(FR.Value));
        Cell('fr9', Format(FR.Value, 0, 9));
        Cell('frsf0', Format(FR.Value, 0, '<Standard Format,0>'));
        Assert.AreEqual(
                'fr=0|' +
                'fr9=0|' +
                'frsf0=0|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure D1Min_OpenMax_Value_FieldRef()
    var
        R: Record "FFD Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Setup(R);
        R.D1Min := 1234.5678;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(D1Min));
        Cell('fr', Format(FR.Value));
        Cell('fr9', Format(FR.Value, 0, 9));
        Cell('frsf0', Format(FR.Value, 0, '<Standard Format,0>'));
        Assert.AreEqual(
                'fr=1,234.5678|' +
                'fr9=1234.5678|' +
                'frsf0=1,234.5678|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure D1Min_OpenMax_TestFieldError()
    var
        R: Record "FFD Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Setup(R);
        R.D1Min := 1234.5678;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(D1Min));
        asserterror FR.TestField(0);
        Assert.AreEqual(
                'D1Min must be equal to ''0''  in FFD Row: PK=1. Current value is ''1,234.5678''.',
            GetLastErrorText(), 'TestField error');
    end;

    [Test]
    procedure DMax0_OpenMax_Zero_FormatNumbers()
    var
        R: Record "FFD Row";
    begin
        Setup(R);
        R.DMax0 := 0;
        R.Modify();
        Cell('f', Format(R.DMax0));
        Cell('f00', Format(R.DMax0, 0, 0));
        Cell('f01', Format(R.DMax0, 0, 1));
        Cell('f02', Format(R.DMax0, 0, 2));
        Cell('f09', Format(R.DMax0, 0, 9));
        Cell('f14', Format(R.DMax0, 14));
        Cell('f140', Format(R.DMax0, 14, 0));
        Cell('ss', StrSubstNo('%1', R.DMax0));
        Assert.AreEqual(
                'f=0|' +
                'f00=0|' +
                'f01=0|' +
                'f02=0|' +
                'f09=0|' +
                'f14=             0|' +
                'f140=             0|' +
                'ss=0|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure DMax0_OpenMax_Value_FormatNumbers()
    var
        R: Record "FFD Row";
    begin
        Setup(R);
        R.DMax0 := 1234.5678;
        R.Modify();
        Cell('f', Format(R.DMax0));
        Cell('f00', Format(R.DMax0, 0, 0));
        Cell('f01', Format(R.DMax0, 0, 1));
        Cell('f02', Format(R.DMax0, 0, 2));
        Cell('f09', Format(R.DMax0, 0, 9));
        Cell('f14', Format(R.DMax0, 14));
        Cell('f140', Format(R.DMax0, 14, 0));
        Cell('ss', StrSubstNo('%1', R.DMax0));
        Assert.AreEqual(
                'f=1,234.5678|' +
                'f00=1,234.5678|' +
                'f01=1234.5678|' +
                'f02=1234.5678|' +
                'f09=1234.5678|' +
                'f14=    1,234.5678|' +
                'f140=    1,234.5678|' +
                'ss=1,234.5678|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure DMax0_OpenMax_Zero_FormatStrings()
    var
        R: Record "FFD Row";
    begin
        Setup(R);
        R.DMax0 := 0;
        R.Modify();
        Cell('sf0', Format(R.DMax0, 0, '<Standard Format,0>'));
        Cell('sf1', Format(R.DMax0, 0, '<Standard Format,1>'));
        Cell('sf2', Format(R.DMax0, 0, '<Standard Format,2>'));
        Cell('intdec', Format(R.DMax0, 0, '<Integer Thousand><Decimals>'));
        Cell('prec33', Format(R.DMax0, 0, '<Precision,3:3><Standard Format,0>'));
        Assert.AreEqual(
                'sf0=0|' +
                'sf1=0|' +
                'sf2=0|' +
                'intdec=0|' +
                'prec33=0.000|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure DMax0_OpenMax_Value_FormatStrings()
    var
        R: Record "FFD Row";
    begin
        Setup(R);
        R.DMax0 := 1234.5678;
        R.Modify();
        Cell('sf0', Format(R.DMax0, 0, '<Standard Format,0>'));
        Cell('sf1', Format(R.DMax0, 0, '<Standard Format,1>'));
        Cell('sf2', Format(R.DMax0, 0, '<Standard Format,2>'));
        Cell('intdec', Format(R.DMax0, 0, '<Integer Thousand><Decimals>'));
        Cell('prec33', Format(R.DMax0, 0, '<Precision,3:3><Standard Format,0>'));
        Assert.AreEqual(
                'sf0=1,234.5678|' +
                'sf1=1234.5678|' +
                'sf2=1234.5678|' +
                'intdec=1,234.5678|' +
                'prec33=1,234.568|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure DMax0_OpenMax_Zero_PageDisplay()
    var
        R: Record "FFD Row";
        P: TestPage "FFD Card";
    begin
        Setup(R);
        R.DMax0 := 0;
        R.Modify();
        P.OpenView();
        P.GoToRecord(R);
        Cell('pg', P.DMax0.Value);
        P.Close();
        Assert.AreEqual(
                'pg=0|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure DMax0_OpenMax_Value_PageDisplay()
    var
        R: Record "FFD Row";
        P: TestPage "FFD Card";
    begin
        Setup(R);
        R.DMax0 := 1234.5678;
        R.Modify();
        P.OpenView();
        P.GoToRecord(R);
        Cell('pg', P.DMax0.Value);
        P.Close();
        Assert.AreEqual(
                'pg=1,235|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure DMax0_OpenMax_Zero_FieldRef()
    var
        R: Record "FFD Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Setup(R);
        R.DMax0 := 0;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(DMax0));
        Cell('fr', Format(FR.Value));
        Cell('fr9', Format(FR.Value, 0, 9));
        Cell('frsf0', Format(FR.Value, 0, '<Standard Format,0>'));
        Assert.AreEqual(
                'fr=0|' +
                'fr9=0|' +
                'frsf0=0|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure DMax0_OpenMax_Value_FieldRef()
    var
        R: Record "FFD Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Setup(R);
        R.DMax0 := 1234.5678;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(DMax0));
        Cell('fr', Format(FR.Value));
        Cell('fr9', Format(FR.Value, 0, 9));
        Cell('frsf0', Format(FR.Value, 0, '<Standard Format,0>'));
        Assert.AreEqual(
                'fr=1,234.5678|' +
                'fr9=1234.5678|' +
                'frsf0=1,234.5678|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure DMax0_OpenMax_TestFieldError()
    var
        R: Record "FFD Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Setup(R);
        R.DMax0 := 1234.5678;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(DMax0));
        asserterror FR.TestField(0);
        Assert.AreEqual(
                'DMax0 must be equal to ''0''  in FFD Row: PK=1. Current value is ''1,234.5678''.',
            GetLastErrorText(), 'TestField error');
    end;

    [Test]
    procedure A0Min_OpenMax_Zero_FormatNumbers()
    var
        R: Record "FFD Row";
    begin
        Setup(R);
        R.A0Min := 0;
        R.Modify();
        Cell('f', Format(R.A0Min));
        Cell('f00', Format(R.A0Min, 0, 0));
        Cell('f01', Format(R.A0Min, 0, 1));
        Cell('f02', Format(R.A0Min, 0, 2));
        Cell('f09', Format(R.A0Min, 0, 9));
        Cell('f14', Format(R.A0Min, 14));
        Cell('f140', Format(R.A0Min, 14, 0));
        Cell('ss', StrSubstNo('%1', R.A0Min));
        Assert.AreEqual(
                'f=0.000|' +
                'f00=0.000|' +
                'f01=0.000|' +
                'f02=0.000|' +
                'f09=0.000|' +
                'f14=         0.000|' +
                'f140=         0.000|' +
                'ss=0.000|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure A0Min_OpenMax_Value_FormatNumbers()
    var
        R: Record "FFD Row";
    begin
        Setup(R);
        R.A0Min := 1234.5678;
        R.Modify();
        Cell('f', Format(R.A0Min));
        Cell('f00', Format(R.A0Min, 0, 0));
        Cell('f01', Format(R.A0Min, 0, 1));
        Cell('f02', Format(R.A0Min, 0, 2));
        Cell('f09', Format(R.A0Min, 0, 9));
        Cell('f14', Format(R.A0Min, 14));
        Cell('f140', Format(R.A0Min, 14, 0));
        Cell('ss', StrSubstNo('%1', R.A0Min));
        Assert.AreEqual(
                'f=1,234.5678|' +
                'f00=1,234.5678|' +
                'f01=1234.5678|' +
                'f02=1234.5678|' +
                'f09=1234.5678|' +
                'f14=    1,234.5678|' +
                'f140=    1,234.5678|' +
                'ss=1,234.5678|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure A0Min_OpenMax_Zero_FormatStrings()
    var
        R: Record "FFD Row";
    begin
        Setup(R);
        R.A0Min := 0;
        R.Modify();
        Cell('sf0', Format(R.A0Min, 0, '<Standard Format,0>'));
        Cell('sf1', Format(R.A0Min, 0, '<Standard Format,1>'));
        Cell('sf2', Format(R.A0Min, 0, '<Standard Format,2>'));
        Cell('intdec', Format(R.A0Min, 0, '<Integer Thousand><Decimals>'));
        Cell('prec33', Format(R.A0Min, 0, '<Precision,3:3><Standard Format,0>'));
        Assert.AreEqual(
                'sf0=0.000|' +
                'sf1=0.000|' +
                'sf2=0.000|' +
                'intdec=0.000|' +
                'prec33=0.000|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure A0Min_OpenMax_Value_FormatStrings()
    var
        R: Record "FFD Row";
    begin
        Setup(R);
        R.A0Min := 1234.5678;
        R.Modify();
        Cell('sf0', Format(R.A0Min, 0, '<Standard Format,0>'));
        Cell('sf1', Format(R.A0Min, 0, '<Standard Format,1>'));
        Cell('sf2', Format(R.A0Min, 0, '<Standard Format,2>'));
        Cell('intdec', Format(R.A0Min, 0, '<Integer Thousand><Decimals>'));
        Cell('prec33', Format(R.A0Min, 0, '<Precision,3:3><Standard Format,0>'));
        Assert.AreEqual(
                'sf0=1,234.5678|' +
                'sf1=1234.5678|' +
                'sf2=1234.5678|' +
                'intdec=1,234.5678|' +
                'prec33=1,234.568|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure A0Min_OpenMax_Zero_PageDisplay()
    var
        R: Record "FFD Row";
        P: TestPage "FFD Card";
    begin
        Setup(R);
        R.A0Min := 0;
        R.Modify();
        P.OpenView();
        P.GoToRecord(R);
        Cell('pg', P.A0Min.Value);
        P.Close();
        Assert.AreEqual(
                'pg=0.000|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure A0Min_OpenMax_Value_PageDisplay()
    var
        R: Record "FFD Row";
        P: TestPage "FFD Card";
    begin
        Setup(R);
        R.A0Min := 1234.5678;
        R.Modify();
        P.OpenView();
        P.GoToRecord(R);
        Cell('pg', P.A0Min.Value);
        P.Close();
        Assert.AreEqual(
                'pg=1,234.568|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure A0Min_OpenMax_Zero_FieldRef()
    var
        R: Record "FFD Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Setup(R);
        R.A0Min := 0;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(A0Min));
        Cell('fr', Format(FR.Value));
        Cell('fr9', Format(FR.Value, 0, 9));
        Cell('frsf0', Format(FR.Value, 0, '<Standard Format,0>'));
        Assert.AreEqual(
                'fr=0|' +
                'fr9=0|' +
                'frsf0=0|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure A0Min_OpenMax_Value_FieldRef()
    var
        R: Record "FFD Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Setup(R);
        R.A0Min := 1234.5678;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(A0Min));
        Cell('fr', Format(FR.Value));
        Cell('fr9', Format(FR.Value, 0, 9));
        Cell('frsf0', Format(FR.Value, 0, '<Standard Format,0>'));
        Assert.AreEqual(
                'fr=1,234.5678|' +
                'fr9=1234.5678|' +
                'frsf0=1,234.5678|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure A0Min_OpenMax_TestFieldError()
    var
        R: Record "FFD Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Setup(R);
        R.A0Min := 1234.5678;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(A0Min));
        asserterror FR.TestField(0);
        Assert.AreEqual(
                'A0Min must be equal to ''0''  in FFD Row: PK=1. Current value is ''1,234.5678''.',
            GetLastErrorText(), 'TestField error');
    end;

    [Test]
    procedure X3Min_OpenMax_Zero_FormatNumbers()
    var
        R: Record "FFD Row";
    begin
        Setup(R);
        R.X3Min := 0;
        R.Modify();
        Cell('f', Format(R.X3Min));
        Cell('f00', Format(R.X3Min, 0, 0));
        Cell('f01', Format(R.X3Min, 0, 1));
        Cell('f02', Format(R.X3Min, 0, 2));
        Cell('f09', Format(R.X3Min, 0, 9));
        Cell('f14', Format(R.X3Min, 14));
        Cell('f140', Format(R.X3Min, 14, 0));
        Cell('ss', StrSubstNo('%1', R.X3Min));
        Assert.AreEqual(
                'f=0.000|' +
                'f00=0.000|' +
                'f01=0.000|' +
                'f02=0.000|' +
                'f09=0.000|' +
                'f14=         0.000|' +
                'f140=         0.000|' +
                'ss=0.000|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure X3Min_OpenMax_Value_FormatNumbers()
    var
        R: Record "FFD Row";
    begin
        Setup(R);
        R.X3Min := 1234.5678;
        R.Modify();
        Cell('f', Format(R.X3Min));
        Cell('f00', Format(R.X3Min, 0, 0));
        Cell('f01', Format(R.X3Min, 0, 1));
        Cell('f02', Format(R.X3Min, 0, 2));
        Cell('f09', Format(R.X3Min, 0, 9));
        Cell('f14', Format(R.X3Min, 14));
        Cell('f140', Format(R.X3Min, 14, 0));
        Cell('ss', StrSubstNo('%1', R.X3Min));
        Assert.AreEqual(
                'f=1,234.5678|' +
                'f00=1,234.5678|' +
                'f01=1234.5678|' +
                'f02=1234.5678|' +
                'f09=1234.5678|' +
                'f14=    1,234.5678|' +
                'f140=    1,234.5678|' +
                'ss=1,234.5678|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure X3Min_OpenMax_Zero_FormatStrings()
    var
        R: Record "FFD Row";
    begin
        Setup(R);
        R.X3Min := 0;
        R.Modify();
        Cell('sf0', Format(R.X3Min, 0, '<Standard Format,0>'));
        Cell('sf1', Format(R.X3Min, 0, '<Standard Format,1>'));
        Cell('sf2', Format(R.X3Min, 0, '<Standard Format,2>'));
        Cell('intdec', Format(R.X3Min, 0, '<Integer Thousand><Decimals>'));
        Cell('prec33', Format(R.X3Min, 0, '<Precision,3:3><Standard Format,0>'));
        Assert.AreEqual(
                'sf0=0.000|' +
                'sf1=0.000|' +
                'sf2=0.000|' +
                'intdec=0.000|' +
                'prec33=0.000|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure X3Min_OpenMax_Value_FormatStrings()
    var
        R: Record "FFD Row";
    begin
        Setup(R);
        R.X3Min := 1234.5678;
        R.Modify();
        Cell('sf0', Format(R.X3Min, 0, '<Standard Format,0>'));
        Cell('sf1', Format(R.X3Min, 0, '<Standard Format,1>'));
        Cell('sf2', Format(R.X3Min, 0, '<Standard Format,2>'));
        Cell('intdec', Format(R.X3Min, 0, '<Integer Thousand><Decimals>'));
        Cell('prec33', Format(R.X3Min, 0, '<Precision,3:3><Standard Format,0>'));
        Assert.AreEqual(
                'sf0=1,234.5678|' +
                'sf1=1234.5678|' +
                'sf2=1234.5678|' +
                'intdec=1,234.5678|' +
                'prec33=1,234.568|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure X3Min_OpenMax_Zero_PageDisplay()
    var
        R: Record "FFD Row";
        P: TestPage "FFD Card";
    begin
        Setup(R);
        R.X3Min := 0;
        R.Modify();
        P.OpenView();
        P.GoToRecord(R);
        Cell('pg', P.X3Min.Value);
        P.Close();
        Assert.AreEqual(
                'pg=0.000|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure X3Min_OpenMax_Value_PageDisplay()
    var
        R: Record "FFD Row";
        P: TestPage "FFD Card";
    begin
        Setup(R);
        R.X3Min := 1234.5678;
        R.Modify();
        P.OpenView();
        P.GoToRecord(R);
        Cell('pg', P.X3Min.Value);
        P.Close();
        Assert.AreEqual(
                'pg=1,234.568|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure X3Min_OpenMax_Zero_FieldRef()
    var
        R: Record "FFD Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Setup(R);
        R.X3Min := 0;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(X3Min));
        Cell('fr', Format(FR.Value));
        Cell('fr9', Format(FR.Value, 0, 9));
        Cell('frsf0', Format(FR.Value, 0, '<Standard Format,0>'));
        Assert.AreEqual(
                'fr=0|' +
                'fr9=0|' +
                'frsf0=0|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure X3Min_OpenMax_Value_FieldRef()
    var
        R: Record "FFD Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Setup(R);
        R.X3Min := 1234.5678;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(X3Min));
        Cell('fr', Format(FR.Value));
        Cell('fr9', Format(FR.Value, 0, 9));
        Cell('frsf0', Format(FR.Value, 0, '<Standard Format,0>'));
        Assert.AreEqual(
                'fr=1,234.5678|' +
                'fr9=1234.5678|' +
                'frsf0=1,234.5678|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure X3Min_OpenMax_TestFieldError()
    var
        R: Record "FFD Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Setup(R);
        R.X3Min := 1234.5678;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(X3Min));
        asserterror FR.TestField(0);
        Assert.AreEqual(
                'X3Min must be equal to ''0''  in FFD Row: PK=1. Current value is ''1,234.5678''.',
            GetLastErrorText(), 'TestField error');
    end;

    local procedure Cell(Name: Text; Value: Text)
    begin
        Out.Append(Name + '=' + Value + '|');
    end;

    local procedure Setup(var R: Record "FFD Row")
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
