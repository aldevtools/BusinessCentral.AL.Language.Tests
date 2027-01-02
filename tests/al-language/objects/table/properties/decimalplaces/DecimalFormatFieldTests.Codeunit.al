// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-decimalplaces-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autoformattype-property
// Scope: in-scope
// Fixtures used: codeunit Assert; own objects of DecimalFormatFixtures.al; Currency 'FFD' (own row of the Base Application table:
//   rounding 0.001 / 0.0001, decimal places '3:3' amount and '4:4' unit amount)
// Probe: AL Runner issues 12466 and 12050. Each test sets one field, reads it through several calls and compares all of them in
//   one string of name=text cells, so one failure shows every cell.
// Fields of table "FFD Row" with AutoFormat and/or DecimalPlaces, by source of the value: Format (format numbers, lengths,
//   picture strings), StrSubstNo, TestPage display, FieldRef and the TestField error text.
//   Every expected value was measured on a local BC 28.5 (Linux, W1, en-US session) and generated from that result by a script.
//   BC 27 was not measured before this file.
//   Not measured: other languages, negative values for the fields of table "FFD Row", a currency with other decimal places,
//   General Ledger Setup other than the W1 default, RecordRef values of table "FFE Row", page display of table "FFE Row".
// BC versions: 27, 28, 29 by CI
codeunit 95050 "FFD Field Format Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Out: TextBuilder;

    [Test]
    procedure D3_FormatNumbers()
    var
        R: Record "FFD Row";
    begin
        Setup(R);
        R.D3 := 0;
        R.Modify();
        Cell('Zero f', Format(R.D3));
        Cell('Zero f00', Format(R.D3, 0, 0));
        Cell('Zero f01', Format(R.D3, 0, 1));
        Cell('Zero f02', Format(R.D3, 0, 2));
        Cell('Zero f09', Format(R.D3, 0, 9));
        Cell('Zero f14', Format(R.D3, 14));
        Cell('Zero f140', Format(R.D3, 14, 0));
        Cell('Zero ss', StrSubstNo('%1', R.D3));
        R.D3 := 1234.5678;
        R.Modify();
        Cell('Value f', Format(R.D3));
        Cell('Value f00', Format(R.D3, 0, 0));
        Cell('Value f01', Format(R.D3, 0, 1));
        Cell('Value f02', Format(R.D3, 0, 2));
        Cell('Value f09', Format(R.D3, 0, 9));
        Cell('Value f14', Format(R.D3, 14));
        Cell('Value f140', Format(R.D3, 14, 0));
        Cell('Value ss', StrSubstNo('%1', R.D3));
        Assert.AreEqual(
                'Zero f=0.000|' +
                'Zero f00=0.000|' +
                'Zero f01=0.000|' +
                'Zero f02=0.000|' +
                'Zero f09=0.000|' +
                'Zero f14=         0.000|' +
                'Zero f140=         0.000|' +
                'Zero ss=0.000|' +
                'Value f=1,234.568|' +
                'Value f00=1,234.568|' +
                'Value f01=1234.568|' +
                'Value f02=1234.568|' +
                'Value f09=1234.568|' +
                'Value f14=     1,234.568|' +
                'Value f140=     1,234.568|' +
                'Value ss=1,234.568|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure D3_FormatStrings()
    var
        R: Record "FFD Row";
    begin
        Setup(R);
        R.D3 := 0;
        R.Modify();
        Cell('Zero sf0', Format(R.D3, 0, '<Standard Format,0>'));
        Cell('Zero sf1', Format(R.D3, 0, '<Standard Format,1>'));
        Cell('Zero sf2', Format(R.D3, 0, '<Standard Format,2>'));
        Cell('Zero intdec', Format(R.D3, 0, '<Integer Thousand><Decimals>'));
        Cell('Zero prec33', Format(R.D3, 0, '<Precision,3:3><Standard Format,0>'));
        R.D3 := 1234.5678;
        R.Modify();
        Cell('Value sf0', Format(R.D3, 0, '<Standard Format,0>'));
        Cell('Value sf1', Format(R.D3, 0, '<Standard Format,1>'));
        Cell('Value sf2', Format(R.D3, 0, '<Standard Format,2>'));
        Cell('Value intdec', Format(R.D3, 0, '<Integer Thousand><Decimals>'));
        Cell('Value prec33', Format(R.D3, 0, '<Precision,3:3><Standard Format,0>'));
        Assert.AreEqual(
                'Zero sf0=0.000|' +
                'Zero sf1=0.000|' +
                'Zero sf2=0.000|' +
                'Zero intdec=0.000|' +
                'Zero prec33=0.000|' +
                'Value sf0=1,234.568|' +
                'Value sf1=1234.568|' +
                'Value sf2=1234.568|' +
                'Value intdec=1,234.568|' +
                'Value prec33=1,234.568|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure D3_PageDisplay()
    var
        R: Record "FFD Row";
        P: TestPage "FFD Card";
    begin
        Setup(R);
        R.D3 := 0;
        R.Modify();
        P.OpenView();
        P.GoToRecord(R);
        Cell('Zero pg', P.D3.Value);
        P.Close();
        R.D3 := 1234.5678;
        R.Modify();
        P.OpenView();
        P.GoToRecord(R);
        Cell('Value pg', P.D3.Value);
        P.Close();
        Assert.AreEqual(
                'Zero pg=0.000|' +
                'Value pg=1,234.568|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure D3_FieldRef()
    var
        R: Record "FFD Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Setup(R);
        R.D3 := 0;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(D3));
        Cell('Zero fr', Format(FR.Value));
        Cell('Zero fr9', Format(FR.Value, 0, 9));
        Cell('Zero frsf0', Format(FR.Value, 0, '<Standard Format,0>'));
        R.D3 := 1234.5678;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(D3));
        Cell('Value fr', Format(FR.Value));
        Cell('Value fr9', Format(FR.Value, 0, 9));
        Cell('Value frsf0', Format(FR.Value, 0, '<Standard Format,0>'));
        Assert.AreEqual(
                'Zero fr=0|' +
                'Zero fr9=0|' +
                'Zero frsf0=0|' +
                'Value fr=1,234.5678|' +
                'Value fr9=1234.5678|' +
                'Value frsf0=1,234.5678|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure D3_TestFieldError()
    var
        R: Record "FFD Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Setup(R);
        R.D3 := 1234.5678;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(D3));
        asserterror FR.TestField(0);
        Assert.AreEqual(
                'D3 must be equal to ''0''  in FFD Row: PK=1. Current value is ''1,234.5678''.',
            GetLastErrorText(), 'TestField error');
    end;

    [Test]
    procedure D33_FormatNumbers()
    var
        R: Record "FFD Row";
    begin
        Setup(R);
        R.D33 := 0;
        R.Modify();
        Cell('Zero f', Format(R.D33));
        Cell('Zero f00', Format(R.D33, 0, 0));
        Cell('Zero f01', Format(R.D33, 0, 1));
        Cell('Zero f02', Format(R.D33, 0, 2));
        Cell('Zero f09', Format(R.D33, 0, 9));
        Cell('Zero f14', Format(R.D33, 14));
        Cell('Zero f140', Format(R.D33, 14, 0));
        Cell('Zero ss', StrSubstNo('%1', R.D33));
        R.D33 := 1234.5678;
        R.Modify();
        Cell('Value f', Format(R.D33));
        Cell('Value f00', Format(R.D33, 0, 0));
        Cell('Value f01', Format(R.D33, 0, 1));
        Cell('Value f02', Format(R.D33, 0, 2));
        Cell('Value f09', Format(R.D33, 0, 9));
        Cell('Value f14', Format(R.D33, 14));
        Cell('Value f140', Format(R.D33, 14, 0));
        Cell('Value ss', StrSubstNo('%1', R.D33));
        Assert.AreEqual(
                'Zero f=0.000|' +
                'Zero f00=0.000|' +
                'Zero f01=0.000|' +
                'Zero f02=0.000|' +
                'Zero f09=0.000|' +
                'Zero f14=         0.000|' +
                'Zero f140=         0.000|' +
                'Zero ss=0.000|' +
                'Value f=1,234.568|' +
                'Value f00=1,234.568|' +
                'Value f01=1234.568|' +
                'Value f02=1234.568|' +
                'Value f09=1234.568|' +
                'Value f14=     1,234.568|' +
                'Value f140=     1,234.568|' +
                'Value ss=1,234.568|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure D33_FormatStrings()
    var
        R: Record "FFD Row";
    begin
        Setup(R);
        R.D33 := 0;
        R.Modify();
        Cell('Zero sf0', Format(R.D33, 0, '<Standard Format,0>'));
        Cell('Zero sf1', Format(R.D33, 0, '<Standard Format,1>'));
        Cell('Zero sf2', Format(R.D33, 0, '<Standard Format,2>'));
        Cell('Zero intdec', Format(R.D33, 0, '<Integer Thousand><Decimals>'));
        Cell('Zero prec33', Format(R.D33, 0, '<Precision,3:3><Standard Format,0>'));
        R.D33 := 1234.5678;
        R.Modify();
        Cell('Value sf0', Format(R.D33, 0, '<Standard Format,0>'));
        Cell('Value sf1', Format(R.D33, 0, '<Standard Format,1>'));
        Cell('Value sf2', Format(R.D33, 0, '<Standard Format,2>'));
        Cell('Value intdec', Format(R.D33, 0, '<Integer Thousand><Decimals>'));
        Cell('Value prec33', Format(R.D33, 0, '<Precision,3:3><Standard Format,0>'));
        Assert.AreEqual(
                'Zero sf0=0.000|' +
                'Zero sf1=0.000|' +
                'Zero sf2=0.000|' +
                'Zero intdec=0.000|' +
                'Zero prec33=0.000|' +
                'Value sf0=1,234.568|' +
                'Value sf1=1234.568|' +
                'Value sf2=1234.568|' +
                'Value intdec=1,234.568|' +
                'Value prec33=1,234.568|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure D33_PageDisplay()
    var
        R: Record "FFD Row";
        P: TestPage "FFD Card";
    begin
        Setup(R);
        R.D33 := 0;
        R.Modify();
        P.OpenView();
        P.GoToRecord(R);
        Cell('Zero pg', P.D33.Value);
        P.Close();
        R.D33 := 1234.5678;
        R.Modify();
        P.OpenView();
        P.GoToRecord(R);
        Cell('Value pg', P.D33.Value);
        P.Close();
        Assert.AreEqual(
                'Zero pg=0.000|' +
                'Value pg=1,234.568|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure D33_FieldRef()
    var
        R: Record "FFD Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Setup(R);
        R.D33 := 0;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(D33));
        Cell('Zero fr', Format(FR.Value));
        Cell('Zero fr9', Format(FR.Value, 0, 9));
        Cell('Zero frsf0', Format(FR.Value, 0, '<Standard Format,0>'));
        R.D33 := 1234.5678;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(D33));
        Cell('Value fr', Format(FR.Value));
        Cell('Value fr9', Format(FR.Value, 0, 9));
        Cell('Value frsf0', Format(FR.Value, 0, '<Standard Format,0>'));
        Assert.AreEqual(
                'Zero fr=0|' +
                'Zero fr9=0|' +
                'Zero frsf0=0|' +
                'Value fr=1,234.5678|' +
                'Value fr9=1234.5678|' +
                'Value frsf0=1,234.5678|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure D33_TestFieldError()
    var
        R: Record "FFD Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Setup(R);
        R.D33 := 1234.5678;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(D33));
        asserterror FR.TestField(0);
        Assert.AreEqual(
                'D33 must be equal to ''0''  in FFD Row: PK=1. Current value is ''1,234.5678''.',
            GetLastErrorText(), 'TestField error');
    end;

    [Test]
    procedure A1Cur_FormatNumbers()
    var
        R: Record "FFD Row";
    begin
        Setup(R);
        R.A1Cur := 0;
        R.Modify();
        Cell('Zero f', Format(R.A1Cur));
        Cell('Zero f00', Format(R.A1Cur, 0, 0));
        Cell('Zero f01', Format(R.A1Cur, 0, 1));
        Cell('Zero f02', Format(R.A1Cur, 0, 2));
        Cell('Zero f09', Format(R.A1Cur, 0, 9));
        Cell('Zero f14', Format(R.A1Cur, 14));
        Cell('Zero f140', Format(R.A1Cur, 14, 0));
        Cell('Zero ss', StrSubstNo('%1', R.A1Cur));
        R.A1Cur := 1234.5678;
        R.Modify();
        Cell('Value f', Format(R.A1Cur));
        Cell('Value f00', Format(R.A1Cur, 0, 0));
        Cell('Value f01', Format(R.A1Cur, 0, 1));
        Cell('Value f02', Format(R.A1Cur, 0, 2));
        Cell('Value f09', Format(R.A1Cur, 0, 9));
        Cell('Value f14', Format(R.A1Cur, 14));
        Cell('Value f140', Format(R.A1Cur, 14, 0));
        Cell('Value ss', StrSubstNo('%1', R.A1Cur));
        Assert.AreEqual(
                'Zero f=0.000|' +
                'Zero f00=0.000|' +
                'Zero f01=0.000|' +
                'Zero f02=0.000|' +
                'Zero f09=0.000|' +
                'Zero f14=         0.000|' +
                'Zero f140=         0.000|' +
                'Zero ss=0.000|' +
                'Value f=1,234.568|' +
                'Value f00=1,234.568|' +
                'Value f01=1234.568|' +
                'Value f02=1234.568|' +
                'Value f09=1234.568|' +
                'Value f14=     1,234.568|' +
                'Value f140=     1,234.568|' +
                'Value ss=1,234.568|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure A1Cur_FormatStrings()
    var
        R: Record "FFD Row";
    begin
        Setup(R);
        R.A1Cur := 0;
        R.Modify();
        Cell('Zero sf0', Format(R.A1Cur, 0, '<Standard Format,0>'));
        Cell('Zero sf1', Format(R.A1Cur, 0, '<Standard Format,1>'));
        Cell('Zero sf2', Format(R.A1Cur, 0, '<Standard Format,2>'));
        Cell('Zero intdec', Format(R.A1Cur, 0, '<Integer Thousand><Decimals>'));
        Cell('Zero prec33', Format(R.A1Cur, 0, '<Precision,3:3><Standard Format,0>'));
        R.A1Cur := 1234.5678;
        R.Modify();
        Cell('Value sf0', Format(R.A1Cur, 0, '<Standard Format,0>'));
        Cell('Value sf1', Format(R.A1Cur, 0, '<Standard Format,1>'));
        Cell('Value sf2', Format(R.A1Cur, 0, '<Standard Format,2>'));
        Cell('Value intdec', Format(R.A1Cur, 0, '<Integer Thousand><Decimals>'));
        Cell('Value prec33', Format(R.A1Cur, 0, '<Precision,3:3><Standard Format,0>'));
        Assert.AreEqual(
                'Zero sf0=0.000|' +
                'Zero sf1=0.000|' +
                'Zero sf2=0.000|' +
                'Zero intdec=0.000|' +
                'Zero prec33=0.000|' +
                'Value sf0=1,234.568|' +
                'Value sf1=1234.568|' +
                'Value sf2=1234.568|' +
                'Value intdec=1,234.568|' +
                'Value prec33=1,234.568|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure A1Cur_PageDisplay()
    var
        R: Record "FFD Row";
        P: TestPage "FFD Card";
    begin
        Setup(R);
        R.A1Cur := 0;
        R.Modify();
        P.OpenView();
        P.GoToRecord(R);
        Cell('Zero pg', P.A1Cur.Value);
        P.Close();
        R.A1Cur := 1234.5678;
        R.Modify();
        P.OpenView();
        P.GoToRecord(R);
        Cell('Value pg', P.A1Cur.Value);
        P.Close();
        Assert.AreEqual(
                'Zero pg=0.000|' +
                'Value pg=1,234.568|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure A1Cur_FieldRef()
    var
        R: Record "FFD Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Setup(R);
        R.A1Cur := 0;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(A1Cur));
        Cell('Zero fr', Format(FR.Value));
        Cell('Zero fr9', Format(FR.Value, 0, 9));
        Cell('Zero frsf0', Format(FR.Value, 0, '<Standard Format,0>'));
        R.A1Cur := 1234.5678;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(A1Cur));
        Cell('Value fr', Format(FR.Value));
        Cell('Value fr9', Format(FR.Value, 0, 9));
        Cell('Value frsf0', Format(FR.Value, 0, '<Standard Format,0>'));
        Assert.AreEqual(
                'Zero fr=0|' +
                'Zero fr9=0|' +
                'Zero frsf0=0|' +
                'Value fr=1,234.5678|' +
                'Value fr9=1234.5678|' +
                'Value frsf0=1,234.5678|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure A1Cur_TestFieldError()
    var
        R: Record "FFD Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Setup(R);
        R.A1Cur := 1234.5678;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(A1Cur));
        asserterror FR.TestField(0);
        Assert.AreEqual(
                'A1Cur must be equal to ''0''  in FFD Row: PK=1. Current value is ''1,234.5678''.',
            GetLastErrorText(), 'TestField error');
    end;

    [Test]
    procedure A1No_FormatNumbers()
    var
        R: Record "FFD Row";
    begin
        Setup(R);
        R.A1No := 0;
        R.Modify();
        Cell('Zero f', Format(R.A1No));
        Cell('Zero f00', Format(R.A1No, 0, 0));
        Cell('Zero f01', Format(R.A1No, 0, 1));
        Cell('Zero f02', Format(R.A1No, 0, 2));
        Cell('Zero f09', Format(R.A1No, 0, 9));
        Cell('Zero f14', Format(R.A1No, 14));
        Cell('Zero f140', Format(R.A1No, 14, 0));
        Cell('Zero ss', StrSubstNo('%1', R.A1No));
        R.A1No := 1234.5678;
        R.Modify();
        Cell('Value f', Format(R.A1No));
        Cell('Value f00', Format(R.A1No, 0, 0));
        Cell('Value f01', Format(R.A1No, 0, 1));
        Cell('Value f02', Format(R.A1No, 0, 2));
        Cell('Value f09', Format(R.A1No, 0, 9));
        Cell('Value f14', Format(R.A1No, 14));
        Cell('Value f140', Format(R.A1No, 14, 0));
        Cell('Value ss', StrSubstNo('%1', R.A1No));
        Assert.AreEqual(
                'Zero f=0.00|' +
                'Zero f00=0.00|' +
                'Zero f01=0.00|' +
                'Zero f02=0.00|' +
                'Zero f09=0.00|' +
                'Zero f14=          0.00|' +
                'Zero f140=          0.00|' +
                'Zero ss=0.00|' +
                'Value f=1,234.57|' +
                'Value f00=1,234.57|' +
                'Value f01=1234.57|' +
                'Value f02=1234.57|' +
                'Value f09=1234.57|' +
                'Value f14=      1,234.57|' +
                'Value f140=      1,234.57|' +
                'Value ss=1,234.57|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure A1No_FormatStrings()
    var
        R: Record "FFD Row";
    begin
        Setup(R);
        R.A1No := 0;
        R.Modify();
        Cell('Zero sf0', Format(R.A1No, 0, '<Standard Format,0>'));
        Cell('Zero sf1', Format(R.A1No, 0, '<Standard Format,1>'));
        Cell('Zero sf2', Format(R.A1No, 0, '<Standard Format,2>'));
        Cell('Zero intdec', Format(R.A1No, 0, '<Integer Thousand><Decimals>'));
        Cell('Zero prec33', Format(R.A1No, 0, '<Precision,3:3><Standard Format,0>'));
        R.A1No := 1234.5678;
        R.Modify();
        Cell('Value sf0', Format(R.A1No, 0, '<Standard Format,0>'));
        Cell('Value sf1', Format(R.A1No, 0, '<Standard Format,1>'));
        Cell('Value sf2', Format(R.A1No, 0, '<Standard Format,2>'));
        Cell('Value intdec', Format(R.A1No, 0, '<Integer Thousand><Decimals>'));
        Cell('Value prec33', Format(R.A1No, 0, '<Precision,3:3><Standard Format,0>'));
        Assert.AreEqual(
                'Zero sf0=0.00|' +
                'Zero sf1=0.00|' +
                'Zero sf2=0.00|' +
                'Zero intdec=0.00|' +
                'Zero prec33=0.000|' +
                'Value sf0=1,234.57|' +
                'Value sf1=1234.57|' +
                'Value sf2=1234.57|' +
                'Value intdec=1,234.57|' +
                'Value prec33=1,234.568|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure A1No_PageDisplay()
    var
        R: Record "FFD Row";
        P: TestPage "FFD Card";
    begin
        Setup(R);
        R.A1No := 0;
        R.Modify();
        P.OpenView();
        P.GoToRecord(R);
        Cell('Zero pg', P.A1No.Value);
        P.Close();
        R.A1No := 1234.5678;
        R.Modify();
        P.OpenView();
        P.GoToRecord(R);
        Cell('Value pg', P.A1No.Value);
        P.Close();
        Assert.AreEqual(
                'Zero pg=0.00|' +
                'Value pg=1,234.57|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure A1No_FieldRef()
    var
        R: Record "FFD Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Setup(R);
        R.A1No := 0;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(A1No));
        Cell('Zero fr', Format(FR.Value));
        Cell('Zero fr9', Format(FR.Value, 0, 9));
        Cell('Zero frsf0', Format(FR.Value, 0, '<Standard Format,0>'));
        R.A1No := 1234.5678;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(A1No));
        Cell('Value fr', Format(FR.Value));
        Cell('Value fr9', Format(FR.Value, 0, 9));
        Cell('Value frsf0', Format(FR.Value, 0, '<Standard Format,0>'));
        Assert.AreEqual(
                'Zero fr=0|' +
                'Zero fr9=0|' +
                'Zero frsf0=0|' +
                'Value fr=1,234.5678|' +
                'Value fr9=1234.5678|' +
                'Value frsf0=1,234.5678|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure A1No_TestFieldError()
    var
        R: Record "FFD Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Setup(R);
        R.A1No := 1234.5678;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(A1No));
        asserterror FR.TestField(0);
        Assert.AreEqual(
                'A1No must be equal to ''0''  in FFD Row: PK=1. Current value is ''1,234.5678''.',
            GetLastErrorText(), 'TestField error');
    end;

    [Test]
    procedure A1CurDp_FormatNumbers()
    var
        R: Record "FFD Row";
    begin
        Setup(R);
        R.A1CurDp := 0;
        R.Modify();
        Cell('Zero f', Format(R.A1CurDp));
        Cell('Zero f00', Format(R.A1CurDp, 0, 0));
        Cell('Zero f01', Format(R.A1CurDp, 0, 1));
        Cell('Zero f02', Format(R.A1CurDp, 0, 2));
        Cell('Zero f09', Format(R.A1CurDp, 0, 9));
        Cell('Zero f14', Format(R.A1CurDp, 14));
        Cell('Zero f140', Format(R.A1CurDp, 14, 0));
        Cell('Zero ss', StrSubstNo('%1', R.A1CurDp));
        R.A1CurDp := 1234.5678;
        R.Modify();
        Cell('Value f', Format(R.A1CurDp));
        Cell('Value f00', Format(R.A1CurDp, 0, 0));
        Cell('Value f01', Format(R.A1CurDp, 0, 1));
        Cell('Value f02', Format(R.A1CurDp, 0, 2));
        Cell('Value f09', Format(R.A1CurDp, 0, 9));
        Cell('Value f14', Format(R.A1CurDp, 14));
        Cell('Value f140', Format(R.A1CurDp, 14, 0));
        Cell('Value ss', StrSubstNo('%1', R.A1CurDp));
        Assert.AreEqual(
                'Zero f=0.000|' +
                'Zero f00=0.000|' +
                'Zero f01=0.000|' +
                'Zero f02=0.000|' +
                'Zero f09=0.000|' +
                'Zero f14=         0.000|' +
                'Zero f140=         0.000|' +
                'Zero ss=0.000|' +
                'Value f=1,234.568|' +
                'Value f00=1,234.568|' +
                'Value f01=1234.568|' +
                'Value f02=1234.568|' +
                'Value f09=1234.568|' +
                'Value f14=     1,234.568|' +
                'Value f140=     1,234.568|' +
                'Value ss=1,234.568|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure A1CurDp_FormatStrings()
    var
        R: Record "FFD Row";
    begin
        Setup(R);
        R.A1CurDp := 0;
        R.Modify();
        Cell('Zero sf0', Format(R.A1CurDp, 0, '<Standard Format,0>'));
        Cell('Zero sf1', Format(R.A1CurDp, 0, '<Standard Format,1>'));
        Cell('Zero sf2', Format(R.A1CurDp, 0, '<Standard Format,2>'));
        Cell('Zero intdec', Format(R.A1CurDp, 0, '<Integer Thousand><Decimals>'));
        Cell('Zero prec33', Format(R.A1CurDp, 0, '<Precision,3:3><Standard Format,0>'));
        R.A1CurDp := 1234.5678;
        R.Modify();
        Cell('Value sf0', Format(R.A1CurDp, 0, '<Standard Format,0>'));
        Cell('Value sf1', Format(R.A1CurDp, 0, '<Standard Format,1>'));
        Cell('Value sf2', Format(R.A1CurDp, 0, '<Standard Format,2>'));
        Cell('Value intdec', Format(R.A1CurDp, 0, '<Integer Thousand><Decimals>'));
        Cell('Value prec33', Format(R.A1CurDp, 0, '<Precision,3:3><Standard Format,0>'));
        Assert.AreEqual(
                'Zero sf0=0.000|' +
                'Zero sf1=0.000|' +
                'Zero sf2=0.000|' +
                'Zero intdec=0.000|' +
                'Zero prec33=0.000|' +
                'Value sf0=1,234.568|' +
                'Value sf1=1234.568|' +
                'Value sf2=1234.568|' +
                'Value intdec=1,234.568|' +
                'Value prec33=1,234.568|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure A1CurDp_PageDisplay()
    var
        R: Record "FFD Row";
        P: TestPage "FFD Card";
    begin
        Setup(R);
        R.A1CurDp := 0;
        R.Modify();
        P.OpenView();
        P.GoToRecord(R);
        Cell('Zero pg', P.A1CurDp.Value);
        P.Close();
        R.A1CurDp := 1234.5678;
        R.Modify();
        P.OpenView();
        P.GoToRecord(R);
        Cell('Value pg', P.A1CurDp.Value);
        P.Close();
        Assert.AreEqual(
                'Zero pg=0.000|' +
                'Value pg=1,234.568|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure A1CurDp_FieldRef()
    var
        R: Record "FFD Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Setup(R);
        R.A1CurDp := 0;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(A1CurDp));
        Cell('Zero fr', Format(FR.Value));
        Cell('Zero fr9', Format(FR.Value, 0, 9));
        Cell('Zero frsf0', Format(FR.Value, 0, '<Standard Format,0>'));
        R.A1CurDp := 1234.5678;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(A1CurDp));
        Cell('Value fr', Format(FR.Value));
        Cell('Value fr9', Format(FR.Value, 0, 9));
        Cell('Value frsf0', Format(FR.Value, 0, '<Standard Format,0>'));
        Assert.AreEqual(
                'Zero fr=0|' +
                'Zero fr9=0|' +
                'Zero frsf0=0|' +
                'Value fr=1,234.5678|' +
                'Value fr9=1234.5678|' +
                'Value frsf0=1,234.5678|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure A1CurDp_TestFieldError()
    var
        R: Record "FFD Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Setup(R);
        R.A1CurDp := 1234.5678;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(A1CurDp));
        asserterror FR.TestField(0);
        Assert.AreEqual(
                'A1CurDp must be equal to ''0''  in FFD Row: PK=1. Current value is ''1,234.5678''.',
            GetLastErrorText(), 'TestField error');
    end;

    [Test]
    procedure A1Min_FormatNumbers()
    var
        R: Record "FFD Row";
    begin
        Setup(R);
        R.A1Min := 0;
        R.Modify();
        Cell('Zero f', Format(R.A1Min));
        Cell('Zero f00', Format(R.A1Min, 0, 0));
        Cell('Zero f01', Format(R.A1Min, 0, 1));
        Cell('Zero f02', Format(R.A1Min, 0, 2));
        Cell('Zero f09', Format(R.A1Min, 0, 9));
        Cell('Zero f14', Format(R.A1Min, 14));
        Cell('Zero f140', Format(R.A1Min, 14, 0));
        Cell('Zero ss', StrSubstNo('%1', R.A1Min));
        R.A1Min := 1234.5678;
        R.Modify();
        Cell('Value f', Format(R.A1Min));
        Cell('Value f00', Format(R.A1Min, 0, 0));
        Cell('Value f01', Format(R.A1Min, 0, 1));
        Cell('Value f02', Format(R.A1Min, 0, 2));
        Cell('Value f09', Format(R.A1Min, 0, 9));
        Cell('Value f14', Format(R.A1Min, 14));
        Cell('Value f140', Format(R.A1Min, 14, 0));
        Cell('Value ss', StrSubstNo('%1', R.A1Min));
        Assert.AreEqual(
#if BC28PLUS
                'Zero f=0.00|' +
                'Zero f00=0.00|' +
                'Zero f01=0.00|' +
                'Zero f02=0.00|' +
                'Zero f09=0.00|' +
                'Zero f14=          0.00|' +
                'Zero f140=          0.00|' +
                'Zero ss=0.00|' +
                'Value f=1,234.57|' +
                'Value f00=1,234.57|' +
                'Value f01=1234.57|' +
                'Value f02=1234.57|' +
                'Value f09=1234.57|' +
                'Value f14=      1,234.57|' +
                'Value f140=      1,234.57|' +
                'Value ss=1,234.57|',
#else
                // BC 27 applies no default places for AutoFormatType 1 without an expression.
                'Zero f=0|' +
                'Zero f00=0|' +
                'Zero f01=0|' +
                'Zero f02=0|' +
                'Zero f09=0|' +
                'Zero f14=             0|' +
                'Zero f140=             0|' +
                'Zero ss=0|' +
                'Value f=1,234.5678|' +
                'Value f00=1,234.5678|' +
                'Value f01=1234.5678|' +
                'Value f02=1234.5678|' +
                'Value f09=1234.5678|' +
                'Value f14=    1,234.5678|' +
                'Value f140=    1,234.5678|' +
                'Value ss=1,234.5678|',
#endif
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure A1Min_FormatStrings()
    var
        R: Record "FFD Row";
    begin
        Setup(R);
        R.A1Min := 0;
        R.Modify();
        Cell('Zero sf0', Format(R.A1Min, 0, '<Standard Format,0>'));
        Cell('Zero sf1', Format(R.A1Min, 0, '<Standard Format,1>'));
        Cell('Zero sf2', Format(R.A1Min, 0, '<Standard Format,2>'));
        Cell('Zero intdec', Format(R.A1Min, 0, '<Integer Thousand><Decimals>'));
        Cell('Zero prec33', Format(R.A1Min, 0, '<Precision,3:3><Standard Format,0>'));
        R.A1Min := 1234.5678;
        R.Modify();
        Cell('Value sf0', Format(R.A1Min, 0, '<Standard Format,0>'));
        Cell('Value sf1', Format(R.A1Min, 0, '<Standard Format,1>'));
        Cell('Value sf2', Format(R.A1Min, 0, '<Standard Format,2>'));
        Cell('Value intdec', Format(R.A1Min, 0, '<Integer Thousand><Decimals>'));
        Cell('Value prec33', Format(R.A1Min, 0, '<Precision,3:3><Standard Format,0>'));
        Assert.AreEqual(
#if BC28PLUS
                'Zero sf0=0.00|' +
                'Zero sf1=0.00|' +
                'Zero sf2=0.00|' +
                'Zero intdec=0.00|' +
                'Zero prec33=0.000|' +
                'Value sf0=1,234.57|' +
                'Value sf1=1234.57|' +
                'Value sf2=1234.57|' +
                'Value intdec=1,234.57|' +
                'Value prec33=1,234.568|',
#else
                // BC 27 applies no default places for AutoFormatType 1 without an expression.
                'Zero sf0=0|' +
                'Zero sf1=0|' +
                'Zero sf2=0|' +
                'Zero intdec=0|' +
                'Zero prec33=0.000|' +
                'Value sf0=1,234.5678|' +
                'Value sf1=1234.5678|' +
                'Value sf2=1234.5678|' +
                'Value intdec=1,234.5678|' +
                'Value prec33=1,234.568|',
#endif
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure A1Min_PageDisplay()
    var
        R: Record "FFD Row";
        P: TestPage "FFD Card";
    begin
        Setup(R);
        R.A1Min := 0;
        R.Modify();
        P.OpenView();
        P.GoToRecord(R);
        Cell('Zero pg', P.A1Min.Value);
        P.Close();
        R.A1Min := 1234.5678;
        R.Modify();
        P.OpenView();
        P.GoToRecord(R);
        Cell('Value pg', P.A1Min.Value);
        P.Close();
        Assert.AreEqual(
                'Zero pg=0.00|' +
                'Value pg=1,234.57|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure A1Min_FieldRef()
    var
        R: Record "FFD Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Setup(R);
        R.A1Min := 0;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(A1Min));
        Cell('Zero fr', Format(FR.Value));
        Cell('Zero fr9', Format(FR.Value, 0, 9));
        Cell('Zero frsf0', Format(FR.Value, 0, '<Standard Format,0>'));
        R.A1Min := 1234.5678;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(A1Min));
        Cell('Value fr', Format(FR.Value));
        Cell('Value fr9', Format(FR.Value, 0, 9));
        Cell('Value frsf0', Format(FR.Value, 0, '<Standard Format,0>'));
        Assert.AreEqual(
                'Zero fr=0|' +
                'Zero fr9=0|' +
                'Zero frsf0=0|' +
                'Value fr=1,234.5678|' +
                'Value fr9=1234.5678|' +
                'Value frsf0=1,234.5678|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure A1Min_TestFieldError()
    var
        R: Record "FFD Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Setup(R);
        R.A1Min := 1234.5678;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(A1Min));
        asserterror FR.TestField(0);
        Assert.AreEqual(
                'A1Min must be equal to ''0''  in FFD Row: PK=1. Current value is ''1,234.5678''.',
            GetLastErrorText(), 'TestField error');
    end;

    [Test]
    procedure A2Cur_FormatNumbers()
    var
        R: Record "FFD Row";
    begin
        Setup(R);
        R.A2Cur := 0;
        R.Modify();
        Cell('Zero f', Format(R.A2Cur));
        Cell('Zero f00', Format(R.A2Cur, 0, 0));
        Cell('Zero f01', Format(R.A2Cur, 0, 1));
        Cell('Zero f02', Format(R.A2Cur, 0, 2));
        Cell('Zero f09', Format(R.A2Cur, 0, 9));
        Cell('Zero f14', Format(R.A2Cur, 14));
        Cell('Zero f140', Format(R.A2Cur, 14, 0));
        Cell('Zero ss', StrSubstNo('%1', R.A2Cur));
        R.A2Cur := 1234.5678;
        R.Modify();
        Cell('Value f', Format(R.A2Cur));
        Cell('Value f00', Format(R.A2Cur, 0, 0));
        Cell('Value f01', Format(R.A2Cur, 0, 1));
        Cell('Value f02', Format(R.A2Cur, 0, 2));
        Cell('Value f09', Format(R.A2Cur, 0, 9));
        Cell('Value f14', Format(R.A2Cur, 14));
        Cell('Value f140', Format(R.A2Cur, 14, 0));
        Cell('Value ss', StrSubstNo('%1', R.A2Cur));
        Assert.AreEqual(
                'Zero f=0.0000|' +
                'Zero f00=0.0000|' +
                'Zero f01=0.0000|' +
                'Zero f02=0.0000|' +
                'Zero f09=0.0000|' +
                'Zero f14=        0.0000|' +
                'Zero f140=        0.0000|' +
                'Zero ss=0.0000|' +
                'Value f=1,234.5678|' +
                'Value f00=1,234.5678|' +
                'Value f01=1234.5678|' +
                'Value f02=1234.5678|' +
                'Value f09=1234.5678|' +
                'Value f14=    1,234.5678|' +
                'Value f140=    1,234.5678|' +
                'Value ss=1,234.5678|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure A2Cur_FormatStrings()
    var
        R: Record "FFD Row";
    begin
        Setup(R);
        R.A2Cur := 0;
        R.Modify();
        Cell('Zero sf0', Format(R.A2Cur, 0, '<Standard Format,0>'));
        Cell('Zero sf1', Format(R.A2Cur, 0, '<Standard Format,1>'));
        Cell('Zero sf2', Format(R.A2Cur, 0, '<Standard Format,2>'));
        Cell('Zero intdec', Format(R.A2Cur, 0, '<Integer Thousand><Decimals>'));
        Cell('Zero prec33', Format(R.A2Cur, 0, '<Precision,3:3><Standard Format,0>'));
        R.A2Cur := 1234.5678;
        R.Modify();
        Cell('Value sf0', Format(R.A2Cur, 0, '<Standard Format,0>'));
        Cell('Value sf1', Format(R.A2Cur, 0, '<Standard Format,1>'));
        Cell('Value sf2', Format(R.A2Cur, 0, '<Standard Format,2>'));
        Cell('Value intdec', Format(R.A2Cur, 0, '<Integer Thousand><Decimals>'));
        Cell('Value prec33', Format(R.A2Cur, 0, '<Precision,3:3><Standard Format,0>'));
        Assert.AreEqual(
                'Zero sf0=0.0000|' +
                'Zero sf1=0.0000|' +
                'Zero sf2=0.0000|' +
                'Zero intdec=0.0000|' +
                'Zero prec33=0.000|' +
                'Value sf0=1,234.5678|' +
                'Value sf1=1234.5678|' +
                'Value sf2=1234.5678|' +
                'Value intdec=1,234.5678|' +
                'Value prec33=1,234.568|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure A2Cur_PageDisplay()
    var
        R: Record "FFD Row";
        P: TestPage "FFD Card";
    begin
        Setup(R);
        R.A2Cur := 0;
        R.Modify();
        P.OpenView();
        P.GoToRecord(R);
        Cell('Zero pg', P.A2Cur.Value);
        P.Close();
        R.A2Cur := 1234.5678;
        R.Modify();
        P.OpenView();
        P.GoToRecord(R);
        Cell('Value pg', P.A2Cur.Value);
        P.Close();
        Assert.AreEqual(
                'Zero pg=0.0000|' +
                'Value pg=1,234.5678|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure A2Cur_FieldRef()
    var
        R: Record "FFD Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Setup(R);
        R.A2Cur := 0;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(A2Cur));
        Cell('Zero fr', Format(FR.Value));
        Cell('Zero fr9', Format(FR.Value, 0, 9));
        Cell('Zero frsf0', Format(FR.Value, 0, '<Standard Format,0>'));
        R.A2Cur := 1234.5678;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(A2Cur));
        Cell('Value fr', Format(FR.Value));
        Cell('Value fr9', Format(FR.Value, 0, 9));
        Cell('Value frsf0', Format(FR.Value, 0, '<Standard Format,0>'));
        Assert.AreEqual(
                'Zero fr=0|' +
                'Zero fr9=0|' +
                'Zero frsf0=0|' +
                'Value fr=1,234.5678|' +
                'Value fr9=1234.5678|' +
                'Value frsf0=1,234.5678|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure A2Cur_TestFieldError()
    var
        R: Record "FFD Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Setup(R);
        R.A2Cur := 1234.5678;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(A2Cur));
        asserterror FR.TestField(0);
        Assert.AreEqual(
                'A2Cur must be equal to ''0''  in FFD Row: PK=1. Current value is ''1,234.5678''.',
            GetLastErrorText(), 'TestField error');
    end;

    [Test]
    procedure A2Min_FormatNumbers()
    var
        R: Record "FFD Row";
    begin
        Setup(R);
        R.A2Min := 0;
        R.Modify();
        Cell('Zero f', Format(R.A2Min));
        Cell('Zero f00', Format(R.A2Min, 0, 0));
        Cell('Zero f01', Format(R.A2Min, 0, 1));
        Cell('Zero f02', Format(R.A2Min, 0, 2));
        Cell('Zero f09', Format(R.A2Min, 0, 9));
        Cell('Zero f14', Format(R.A2Min, 14));
        Cell('Zero f140', Format(R.A2Min, 14, 0));
        Cell('Zero ss', StrSubstNo('%1', R.A2Min));
        R.A2Min := 1234.5678;
        R.Modify();
        Cell('Value f', Format(R.A2Min));
        Cell('Value f00', Format(R.A2Min, 0, 0));
        Cell('Value f01', Format(R.A2Min, 0, 1));
        Cell('Value f02', Format(R.A2Min, 0, 2));
        Cell('Value f09', Format(R.A2Min, 0, 9));
        Cell('Value f14', Format(R.A2Min, 14));
        Cell('Value f140', Format(R.A2Min, 14, 0));
        Cell('Value ss', StrSubstNo('%1', R.A2Min));
        Assert.AreEqual(
                'Zero f=0.00|' +
                'Zero f00=0.00|' +
                'Zero f01=0.00|' +
                'Zero f02=0.00|' +
                'Zero f09=0.00|' +
                'Zero f14=          0.00|' +
                'Zero f140=          0.00|' +
                'Zero ss=0.00|' +
                'Value f=1,234.5678|' +
                'Value f00=1,234.5678|' +
                'Value f01=1234.5678|' +
                'Value f02=1234.5678|' +
                'Value f09=1234.5678|' +
                'Value f14=    1,234.5678|' +
                'Value f140=    1,234.5678|' +
                'Value ss=1,234.5678|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure A2Min_FormatStrings()
    var
        R: Record "FFD Row";
    begin
        Setup(R);
        R.A2Min := 0;
        R.Modify();
        Cell('Zero sf0', Format(R.A2Min, 0, '<Standard Format,0>'));
        Cell('Zero sf1', Format(R.A2Min, 0, '<Standard Format,1>'));
        Cell('Zero sf2', Format(R.A2Min, 0, '<Standard Format,2>'));
        Cell('Zero intdec', Format(R.A2Min, 0, '<Integer Thousand><Decimals>'));
        Cell('Zero prec33', Format(R.A2Min, 0, '<Precision,3:3><Standard Format,0>'));
        R.A2Min := 1234.5678;
        R.Modify();
        Cell('Value sf0', Format(R.A2Min, 0, '<Standard Format,0>'));
        Cell('Value sf1', Format(R.A2Min, 0, '<Standard Format,1>'));
        Cell('Value sf2', Format(R.A2Min, 0, '<Standard Format,2>'));
        Cell('Value intdec', Format(R.A2Min, 0, '<Integer Thousand><Decimals>'));
        Cell('Value prec33', Format(R.A2Min, 0, '<Precision,3:3><Standard Format,0>'));
        Assert.AreEqual(
                'Zero sf0=0.00|' +
                'Zero sf1=0.00|' +
                'Zero sf2=0.00|' +
                'Zero intdec=0.00|' +
                'Zero prec33=0.000|' +
                'Value sf0=1,234.5678|' +
                'Value sf1=1234.5678|' +
                'Value sf2=1234.5678|' +
                'Value intdec=1,234.5678|' +
                'Value prec33=1,234.568|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure A2Min_PageDisplay()
    var
        R: Record "FFD Row";
        P: TestPage "FFD Card";
    begin
        Setup(R);
        R.A2Min := 0;
        R.Modify();
        P.OpenView();
        P.GoToRecord(R);
        Cell('Zero pg', P.A2Min.Value);
        P.Close();
        R.A2Min := 1234.5678;
        R.Modify();
        P.OpenView();
        P.GoToRecord(R);
        Cell('Value pg', P.A2Min.Value);
        P.Close();
        Assert.AreEqual(
                'Zero pg=0.00|' +
                'Value pg=1,234.5678|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure A2Min_FieldRef()
    var
        R: Record "FFD Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Setup(R);
        R.A2Min := 0;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(A2Min));
        Cell('Zero fr', Format(FR.Value));
        Cell('Zero fr9', Format(FR.Value, 0, 9));
        Cell('Zero frsf0', Format(FR.Value, 0, '<Standard Format,0>'));
        R.A2Min := 1234.5678;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(A2Min));
        Cell('Value fr', Format(FR.Value));
        Cell('Value fr9', Format(FR.Value, 0, 9));
        Cell('Value frsf0', Format(FR.Value, 0, '<Standard Format,0>'));
        Assert.AreEqual(
                'Zero fr=0|' +
                'Zero fr9=0|' +
                'Zero frsf0=0|' +
                'Value fr=1,234.5678|' +
                'Value fr9=1234.5678|' +
                'Value frsf0=1,234.5678|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure A2Min_TestFieldError()
    var
        R: Record "FFD Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Setup(R);
        R.A2Min := 1234.5678;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(A2Min));
        asserterror FR.TestField(0);
        Assert.AreEqual(
                'A2Min must be equal to ''0''  in FFD Row: PK=1. Current value is ''1,234.5678''.',
            GetLastErrorText(), 'TestField error');
    end;

    [Test]
    procedure A10Min_FormatNumbers()
    var
        R: Record "FFD Row";
    begin
        Setup(R);
        R.A10Min := 0;
        R.Modify();
        Cell('Zero f', Format(R.A10Min));
        Cell('Zero f00', Format(R.A10Min, 0, 0));
        Cell('Zero f01', Format(R.A10Min, 0, 1));
        Cell('Zero f02', Format(R.A10Min, 0, 2));
        Cell('Zero f09', Format(R.A10Min, 0, 9));
        Cell('Zero f14', Format(R.A10Min, 14));
        Cell('Zero f140', Format(R.A10Min, 14, 0));
        Cell('Zero ss', StrSubstNo('%1', R.A10Min));
        R.A10Min := 1234.5678;
        R.Modify();
        Cell('Value f', Format(R.A10Min));
        Cell('Value f00', Format(R.A10Min, 0, 0));
        Cell('Value f01', Format(R.A10Min, 0, 1));
        Cell('Value f02', Format(R.A10Min, 0, 2));
        Cell('Value f09', Format(R.A10Min, 0, 9));
        Cell('Value f14', Format(R.A10Min, 14));
        Cell('Value f140', Format(R.A10Min, 14, 0));
        Cell('Value ss', StrSubstNo('%1', R.A10Min));
        Assert.AreEqual(
                'Zero f=0.0000|' +
                'Zero f00=0.0000|' +
                'Zero f01=0.0000|' +
                'Zero f02=0.0000|' +
                'Zero f09=0.0000|' +
                'Zero f14=        0.0000|' +
                'Zero f140=        0.0000|' +
                'Zero ss=0.0000|' +
                'Value f=1,234.5678|' +
                'Value f00=1,234.5678|' +
                'Value f01=1234.5678|' +
                'Value f02=1234.5678|' +
                'Value f09=1234.5678|' +
                'Value f14=    1,234.5678|' +
                'Value f140=    1,234.5678|' +
                'Value ss=1,234.5678|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure A10Min_FormatStrings()
    var
        R: Record "FFD Row";
    begin
        Setup(R);
        R.A10Min := 0;
        R.Modify();
        Cell('Zero sf0', Format(R.A10Min, 0, '<Standard Format,0>'));
        Cell('Zero sf1', Format(R.A10Min, 0, '<Standard Format,1>'));
        Cell('Zero sf2', Format(R.A10Min, 0, '<Standard Format,2>'));
        Cell('Zero intdec', Format(R.A10Min, 0, '<Integer Thousand><Decimals>'));
        Cell('Zero prec33', Format(R.A10Min, 0, '<Precision,3:3><Standard Format,0>'));
        R.A10Min := 1234.5678;
        R.Modify();
        Cell('Value sf0', Format(R.A10Min, 0, '<Standard Format,0>'));
        Cell('Value sf1', Format(R.A10Min, 0, '<Standard Format,1>'));
        Cell('Value sf2', Format(R.A10Min, 0, '<Standard Format,2>'));
        Cell('Value intdec', Format(R.A10Min, 0, '<Integer Thousand><Decimals>'));
        Cell('Value prec33', Format(R.A10Min, 0, '<Precision,3:3><Standard Format,0>'));
        Assert.AreEqual(
                'Zero sf0=0.0000|' +
                'Zero sf1=0.0000|' +
                'Zero sf2=0.0000|' +
                'Zero intdec=0.0000|' +
                'Zero prec33=0.000|' +
                'Value sf0=1,234.5678|' +
                'Value sf1=1234.5678|' +
                'Value sf2=1234.5678|' +
                'Value intdec=1,234.5678|' +
                'Value prec33=1,234.568|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure A10Min_PageDisplay()
    var
        R: Record "FFD Row";
        P: TestPage "FFD Card";
    begin
        Setup(R);
        R.A10Min := 0;
        R.Modify();
        P.OpenView();
        P.GoToRecord(R);
        Cell('Zero pg', P.A10Min.Value);
        P.Close();
        R.A10Min := 1234.5678;
        R.Modify();
        P.OpenView();
        P.GoToRecord(R);
        Cell('Value pg', P.A10Min.Value);
        P.Close();
        Assert.AreEqual(
                'Zero pg=0.0000|' +
                'Value pg=1,234.5678|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure A10Min_FieldRef()
    var
        R: Record "FFD Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Setup(R);
        R.A10Min := 0;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(A10Min));
        Cell('Zero fr', Format(FR.Value));
        Cell('Zero fr9', Format(FR.Value, 0, 9));
        Cell('Zero frsf0', Format(FR.Value, 0, '<Standard Format,0>'));
        R.A10Min := 1234.5678;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(A10Min));
        Cell('Value fr', Format(FR.Value));
        Cell('Value fr9', Format(FR.Value, 0, 9));
        Cell('Value frsf0', Format(FR.Value, 0, '<Standard Format,0>'));
        Assert.AreEqual(
                'Zero fr=0|' +
                'Zero fr9=0|' +
                'Zero frsf0=0|' +
                'Value fr=1,234.5678|' +
                'Value fr9=1234.5678|' +
                'Value frsf0=1,234.5678|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure A10Min_TestFieldError()
    var
        R: Record "FFD Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Setup(R);
        R.A10Min := 1234.5678;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(A10Min));
        asserterror FR.TestField(0);
        Assert.AreEqual(
                'A10Min must be equal to ''0''  in FFD Row: PK=1. Current value is ''1,234.5678''.',
            GetLastErrorText(), 'TestField error');
    end;

    [Test]
    procedure A0Cur_FormatNumbers()
    var
        R: Record "FFD Row";
    begin
        Setup(R);
        R.A0Cur := 0;
        R.Modify();
        Cell('Zero f', Format(R.A0Cur));
        Cell('Zero f00', Format(R.A0Cur, 0, 0));
        Cell('Zero f01', Format(R.A0Cur, 0, 1));
        Cell('Zero f02', Format(R.A0Cur, 0, 2));
        Cell('Zero f09', Format(R.A0Cur, 0, 9));
        Cell('Zero f14', Format(R.A0Cur, 14));
        Cell('Zero f140', Format(R.A0Cur, 14, 0));
        Cell('Zero ss', StrSubstNo('%1', R.A0Cur));
        R.A0Cur := 1234.5678;
        R.Modify();
        Cell('Value f', Format(R.A0Cur));
        Cell('Value f00', Format(R.A0Cur, 0, 0));
        Cell('Value f01', Format(R.A0Cur, 0, 1));
        Cell('Value f02', Format(R.A0Cur, 0, 2));
        Cell('Value f09', Format(R.A0Cur, 0, 9));
        Cell('Value f14', Format(R.A0Cur, 14));
        Cell('Value f140', Format(R.A0Cur, 14, 0));
        Cell('Value ss', StrSubstNo('%1', R.A0Cur));
        Assert.AreEqual(
                'Zero f=0|' +
                'Zero f00=0|' +
                'Zero f01=0|' +
                'Zero f02=0|' +
                'Zero f09=0|' +
                'Zero f14=             0|' +
                'Zero f140=             0|' +
                'Zero ss=0|' +
                'Value f=1,234.5678|' +
                'Value f00=1,234.5678|' +
                'Value f01=1234.5678|' +
                'Value f02=1234.5678|' +
                'Value f09=1234.5678|' +
                'Value f14=    1,234.5678|' +
                'Value f140=    1,234.5678|' +
                'Value ss=1,234.5678|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure A0Cur_FormatStrings()
    var
        R: Record "FFD Row";
    begin
        Setup(R);
        R.A0Cur := 0;
        R.Modify();
        Cell('Zero sf0', Format(R.A0Cur, 0, '<Standard Format,0>'));
        Cell('Zero sf1', Format(R.A0Cur, 0, '<Standard Format,1>'));
        Cell('Zero sf2', Format(R.A0Cur, 0, '<Standard Format,2>'));
        Cell('Zero intdec', Format(R.A0Cur, 0, '<Integer Thousand><Decimals>'));
        Cell('Zero prec33', Format(R.A0Cur, 0, '<Precision,3:3><Standard Format,0>'));
        R.A0Cur := 1234.5678;
        R.Modify();
        Cell('Value sf0', Format(R.A0Cur, 0, '<Standard Format,0>'));
        Cell('Value sf1', Format(R.A0Cur, 0, '<Standard Format,1>'));
        Cell('Value sf2', Format(R.A0Cur, 0, '<Standard Format,2>'));
        Cell('Value intdec', Format(R.A0Cur, 0, '<Integer Thousand><Decimals>'));
        Cell('Value prec33', Format(R.A0Cur, 0, '<Precision,3:3><Standard Format,0>'));
        Assert.AreEqual(
                'Zero sf0=0|' +
                'Zero sf1=0|' +
                'Zero sf2=0|' +
                'Zero intdec=0|' +
                'Zero prec33=0.000|' +
                'Value sf0=1,234.5678|' +
                'Value sf1=1234.5678|' +
                'Value sf2=1234.5678|' +
                'Value intdec=1,234.5678|' +
                'Value prec33=1,234.568|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure A0Cur_PageDisplay()
    var
        R: Record "FFD Row";
        P: TestPage "FFD Card";
    begin
        Setup(R);
        R.A0Cur := 0;
        R.Modify();
        P.OpenView();
        P.GoToRecord(R);
        Cell('Zero pg', P.A0Cur.Value);
        P.Close();
        R.A0Cur := 1234.5678;
        R.Modify();
        P.OpenView();
        P.GoToRecord(R);
        Cell('Value pg', P.A0Cur.Value);
        P.Close();
        Assert.AreEqual(
                'Zero pg=0.00|' +
                'Value pg=1,234.57|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure A0Cur_FieldRef()
    var
        R: Record "FFD Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Setup(R);
        R.A0Cur := 0;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(A0Cur));
        Cell('Zero fr', Format(FR.Value));
        Cell('Zero fr9', Format(FR.Value, 0, 9));
        Cell('Zero frsf0', Format(FR.Value, 0, '<Standard Format,0>'));
        R.A0Cur := 1234.5678;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(A0Cur));
        Cell('Value fr', Format(FR.Value));
        Cell('Value fr9', Format(FR.Value, 0, 9));
        Cell('Value frsf0', Format(FR.Value, 0, '<Standard Format,0>'));
        Assert.AreEqual(
                'Zero fr=0|' +
                'Zero fr9=0|' +
                'Zero frsf0=0|' +
                'Value fr=1,234.5678|' +
                'Value fr9=1234.5678|' +
                'Value frsf0=1,234.5678|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure A0Cur_TestFieldError()
    var
        R: Record "FFD Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Setup(R);
        R.A0Cur := 1234.5678;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(A0Cur));
        asserterror FR.TestField(0);
        Assert.AreEqual(
                'A0Cur must be equal to ''0''  in FFD Row: PK=1. Current value is ''1,234.5678''.',
            GetLastErrorText(), 'TestField error');
    end;

    [Test]
    procedure A1Fld_FormatNumbers()
    var
        R: Record "FFD Row";
    begin
        Setup(R);
        R.A1Fld := 0;
        R.Modify();
        Cell('Zero f', Format(R.A1Fld));
        Cell('Zero f00', Format(R.A1Fld, 0, 0));
        Cell('Zero f01', Format(R.A1Fld, 0, 1));
        Cell('Zero f02', Format(R.A1Fld, 0, 2));
        Cell('Zero f09', Format(R.A1Fld, 0, 9));
        Cell('Zero f14', Format(R.A1Fld, 14));
        Cell('Zero f140', Format(R.A1Fld, 14, 0));
        Cell('Zero ss', StrSubstNo('%1', R.A1Fld));
        R.A1Fld := 1234.5678;
        R.Modify();
        Cell('Value f', Format(R.A1Fld));
        Cell('Value f00', Format(R.A1Fld, 0, 0));
        Cell('Value f01', Format(R.A1Fld, 0, 1));
        Cell('Value f02', Format(R.A1Fld, 0, 2));
        Cell('Value f09', Format(R.A1Fld, 0, 9));
        Cell('Value f14', Format(R.A1Fld, 14));
        Cell('Value f140', Format(R.A1Fld, 14, 0));
        Cell('Value ss', StrSubstNo('%1', R.A1Fld));
        Assert.AreEqual(
                'Zero f=0.000|' +
                'Zero f00=0.000|' +
                'Zero f01=0.000|' +
                'Zero f02=0.000|' +
                'Zero f09=0.000|' +
                'Zero f14=         0.000|' +
                'Zero f140=         0.000|' +
                'Zero ss=0.000|' +
                'Value f=1,234.568|' +
                'Value f00=1,234.568|' +
                'Value f01=1234.568|' +
                'Value f02=1234.568|' +
                'Value f09=1234.568|' +
                'Value f14=     1,234.568|' +
                'Value f140=     1,234.568|' +
                'Value ss=1,234.568|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure A1Fld_FormatStrings()
    var
        R: Record "FFD Row";
    begin
        Setup(R);
        R.A1Fld := 0;
        R.Modify();
        Cell('Zero sf0', Format(R.A1Fld, 0, '<Standard Format,0>'));
        Cell('Zero sf1', Format(R.A1Fld, 0, '<Standard Format,1>'));
        Cell('Zero sf2', Format(R.A1Fld, 0, '<Standard Format,2>'));
        Cell('Zero intdec', Format(R.A1Fld, 0, '<Integer Thousand><Decimals>'));
        Cell('Zero prec33', Format(R.A1Fld, 0, '<Precision,3:3><Standard Format,0>'));
        R.A1Fld := 1234.5678;
        R.Modify();
        Cell('Value sf0', Format(R.A1Fld, 0, '<Standard Format,0>'));
        Cell('Value sf1', Format(R.A1Fld, 0, '<Standard Format,1>'));
        Cell('Value sf2', Format(R.A1Fld, 0, '<Standard Format,2>'));
        Cell('Value intdec', Format(R.A1Fld, 0, '<Integer Thousand><Decimals>'));
        Cell('Value prec33', Format(R.A1Fld, 0, '<Precision,3:3><Standard Format,0>'));
        Assert.AreEqual(
                'Zero sf0=0.000|' +
                'Zero sf1=0.000|' +
                'Zero sf2=0.000|' +
                'Zero intdec=0.000|' +
                'Zero prec33=0.000|' +
                'Value sf0=1,234.568|' +
                'Value sf1=1234.568|' +
                'Value sf2=1234.568|' +
                'Value intdec=1,234.568|' +
                'Value prec33=1,234.568|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure A1Fld_PageDisplay()
    var
        R: Record "FFD Row";
        P: TestPage "FFD Card";
    begin
        Setup(R);
        R.A1Fld := 0;
        R.Modify();
        P.OpenView();
        P.GoToRecord(R);
        Cell('Zero pg', P.A1Fld.Value);
        P.Close();
        R.A1Fld := 1234.5678;
        R.Modify();
        P.OpenView();
        P.GoToRecord(R);
        Cell('Value pg', P.A1Fld.Value);
        P.Close();
        Assert.AreEqual(
                'Zero pg=0.000|' +
                'Value pg=1,234.568|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure A1Fld_FieldRef()
    var
        R: Record "FFD Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Setup(R);
        R.A1Fld := 0;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(A1Fld));
        Cell('Zero fr', Format(FR.Value));
        Cell('Zero fr9', Format(FR.Value, 0, 9));
        Cell('Zero frsf0', Format(FR.Value, 0, '<Standard Format,0>'));
        R.A1Fld := 1234.5678;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(A1Fld));
        Cell('Value fr', Format(FR.Value));
        Cell('Value fr9', Format(FR.Value, 0, 9));
        Cell('Value frsf0', Format(FR.Value, 0, '<Standard Format,0>'));
        Assert.AreEqual(
                'Zero fr=0|' +
                'Zero fr9=0|' +
                'Zero frsf0=0|' +
                'Value fr=1,234.5678|' +
                'Value fr9=1234.5678|' +
                'Value frsf0=1,234.5678|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure A1Fld_TestFieldError()
    var
        R: Record "FFD Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Setup(R);
        R.A1Fld := 1234.5678;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(A1Fld));
        asserterror FR.TestField(0);
        Assert.AreEqual(
                'A1Fld must be equal to ''0''  in FFD Row: PK=1. Current value is ''1,234.5678''.',
            GetLastErrorText(), 'TestField error');
    end;

    [Test]
    procedure A1Empty_FormatNumbers()
    var
        R: Record "FFD Row";
    begin
        Setup(R);
        R.A1Empty := 0;
        R.Modify();
        Cell('Zero f', Format(R.A1Empty));
        Cell('Zero f00', Format(R.A1Empty, 0, 0));
        Cell('Zero f01', Format(R.A1Empty, 0, 1));
        Cell('Zero f02', Format(R.A1Empty, 0, 2));
        Cell('Zero f09', Format(R.A1Empty, 0, 9));
        Cell('Zero f14', Format(R.A1Empty, 14));
        Cell('Zero f140', Format(R.A1Empty, 14, 0));
        Cell('Zero ss', StrSubstNo('%1', R.A1Empty));
        R.A1Empty := 1234.5678;
        R.Modify();
        Cell('Value f', Format(R.A1Empty));
        Cell('Value f00', Format(R.A1Empty, 0, 0));
        Cell('Value f01', Format(R.A1Empty, 0, 1));
        Cell('Value f02', Format(R.A1Empty, 0, 2));
        Cell('Value f09', Format(R.A1Empty, 0, 9));
        Cell('Value f14', Format(R.A1Empty, 14));
        Cell('Value f140', Format(R.A1Empty, 14, 0));
        Cell('Value ss', StrSubstNo('%1', R.A1Empty));
        Assert.AreEqual(
                'Zero f=0.00|' +
                'Zero f00=0.00|' +
                'Zero f01=0.00|' +
                'Zero f02=0.00|' +
                'Zero f09=0.00|' +
                'Zero f14=          0.00|' +
                'Zero f140=          0.00|' +
                'Zero ss=0.00|' +
                'Value f=1,234.57|' +
                'Value f00=1,234.57|' +
                'Value f01=1234.57|' +
                'Value f02=1234.57|' +
                'Value f09=1234.57|' +
                'Value f14=      1,234.57|' +
                'Value f140=      1,234.57|' +
                'Value ss=1,234.57|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure A1Empty_FormatStrings()
    var
        R: Record "FFD Row";
    begin
        Setup(R);
        R.A1Empty := 0;
        R.Modify();
        Cell('Zero sf0', Format(R.A1Empty, 0, '<Standard Format,0>'));
        Cell('Zero sf1', Format(R.A1Empty, 0, '<Standard Format,1>'));
        Cell('Zero sf2', Format(R.A1Empty, 0, '<Standard Format,2>'));
        Cell('Zero intdec', Format(R.A1Empty, 0, '<Integer Thousand><Decimals>'));
        Cell('Zero prec33', Format(R.A1Empty, 0, '<Precision,3:3><Standard Format,0>'));
        R.A1Empty := 1234.5678;
        R.Modify();
        Cell('Value sf0', Format(R.A1Empty, 0, '<Standard Format,0>'));
        Cell('Value sf1', Format(R.A1Empty, 0, '<Standard Format,1>'));
        Cell('Value sf2', Format(R.A1Empty, 0, '<Standard Format,2>'));
        Cell('Value intdec', Format(R.A1Empty, 0, '<Integer Thousand><Decimals>'));
        Cell('Value prec33', Format(R.A1Empty, 0, '<Precision,3:3><Standard Format,0>'));
        Assert.AreEqual(
                'Zero sf0=0.00|' +
                'Zero sf1=0.00|' +
                'Zero sf2=0.00|' +
                'Zero intdec=0.00|' +
                'Zero prec33=0.000|' +
                'Value sf0=1,234.57|' +
                'Value sf1=1234.57|' +
                'Value sf2=1234.57|' +
                'Value intdec=1,234.57|' +
                'Value prec33=1,234.568|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure A1Empty_PageDisplay()
    var
        R: Record "FFD Row";
        P: TestPage "FFD Card";
    begin
        Setup(R);
        R.A1Empty := 0;
        R.Modify();
        P.OpenView();
        P.GoToRecord(R);
        Cell('Zero pg', P.A1Empty.Value);
        P.Close();
        R.A1Empty := 1234.5678;
        R.Modify();
        P.OpenView();
        P.GoToRecord(R);
        Cell('Value pg', P.A1Empty.Value);
        P.Close();
        Assert.AreEqual(
                'Zero pg=0.00|' +
                'Value pg=1,234.57|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure A1Empty_FieldRef()
    var
        R: Record "FFD Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Setup(R);
        R.A1Empty := 0;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(A1Empty));
        Cell('Zero fr', Format(FR.Value));
        Cell('Zero fr9', Format(FR.Value, 0, 9));
        Cell('Zero frsf0', Format(FR.Value, 0, '<Standard Format,0>'));
        R.A1Empty := 1234.5678;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(A1Empty));
        Cell('Value fr', Format(FR.Value));
        Cell('Value fr9', Format(FR.Value, 0, 9));
        Cell('Value frsf0', Format(FR.Value, 0, '<Standard Format,0>'));
        Assert.AreEqual(
                'Zero fr=0|' +
                'Zero fr9=0|' +
                'Zero frsf0=0|' +
                'Value fr=1,234.5678|' +
                'Value fr9=1234.5678|' +
                'Value frsf0=1,234.5678|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure A1Empty_TestFieldError()
    var
        R: Record "FFD Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Setup(R);
        R.A1Empty := 1234.5678;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(A1Empty));
        asserterror FR.TestField(0);
        Assert.AreEqual(
                'A1Empty must be equal to ''0''  in FFD Row: PK=1. Current value is ''1,234.5678''.',
            GetLastErrorText(), 'TestField error');
    end;

    [Test]
    procedure XA1Cur_FormatNumbers()
    var
        R: Record "FFD Row";
    begin
        Setup(R);
        R.XA1Cur := 0;
        R.Modify();
        Cell('Zero f', Format(R.XA1Cur));
        Cell('Zero f00', Format(R.XA1Cur, 0, 0));
        Cell('Zero f01', Format(R.XA1Cur, 0, 1));
        Cell('Zero f02', Format(R.XA1Cur, 0, 2));
        Cell('Zero f09', Format(R.XA1Cur, 0, 9));
        Cell('Zero f14', Format(R.XA1Cur, 14));
        Cell('Zero f140', Format(R.XA1Cur, 14, 0));
        Cell('Zero ss', StrSubstNo('%1', R.XA1Cur));
        R.XA1Cur := 1234.5678;
        R.Modify();
        Cell('Value f', Format(R.XA1Cur));
        Cell('Value f00', Format(R.XA1Cur, 0, 0));
        Cell('Value f01', Format(R.XA1Cur, 0, 1));
        Cell('Value f02', Format(R.XA1Cur, 0, 2));
        Cell('Value f09', Format(R.XA1Cur, 0, 9));
        Cell('Value f14', Format(R.XA1Cur, 14));
        Cell('Value f140', Format(R.XA1Cur, 14, 0));
        Cell('Value ss', StrSubstNo('%1', R.XA1Cur));
        Assert.AreEqual(
                'Zero f=0.000|' +
                'Zero f00=0.000|' +
                'Zero f01=0.000|' +
                'Zero f02=0.000|' +
                'Zero f09=0.000|' +
                'Zero f14=         0.000|' +
                'Zero f140=         0.000|' +
                'Zero ss=0.000|' +
                'Value f=1,234.568|' +
                'Value f00=1,234.568|' +
                'Value f01=1234.568|' +
                'Value f02=1234.568|' +
                'Value f09=1234.568|' +
                'Value f14=     1,234.568|' +
                'Value f140=     1,234.568|' +
                'Value ss=1,234.568|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure XA1Cur_FormatStrings()
    var
        R: Record "FFD Row";
    begin
        Setup(R);
        R.XA1Cur := 0;
        R.Modify();
        Cell('Zero sf0', Format(R.XA1Cur, 0, '<Standard Format,0>'));
        Cell('Zero sf1', Format(R.XA1Cur, 0, '<Standard Format,1>'));
        Cell('Zero sf2', Format(R.XA1Cur, 0, '<Standard Format,2>'));
        Cell('Zero intdec', Format(R.XA1Cur, 0, '<Integer Thousand><Decimals>'));
        Cell('Zero prec33', Format(R.XA1Cur, 0, '<Precision,3:3><Standard Format,0>'));
        R.XA1Cur := 1234.5678;
        R.Modify();
        Cell('Value sf0', Format(R.XA1Cur, 0, '<Standard Format,0>'));
        Cell('Value sf1', Format(R.XA1Cur, 0, '<Standard Format,1>'));
        Cell('Value sf2', Format(R.XA1Cur, 0, '<Standard Format,2>'));
        Cell('Value intdec', Format(R.XA1Cur, 0, '<Integer Thousand><Decimals>'));
        Cell('Value prec33', Format(R.XA1Cur, 0, '<Precision,3:3><Standard Format,0>'));
        Assert.AreEqual(
                'Zero sf0=0.000|' +
                'Zero sf1=0.000|' +
                'Zero sf2=0.000|' +
                'Zero intdec=0.000|' +
                'Zero prec33=0.000|' +
                'Value sf0=1,234.568|' +
                'Value sf1=1234.568|' +
                'Value sf2=1234.568|' +
                'Value intdec=1,234.568|' +
                'Value prec33=1,234.568|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure XA1Cur_PageDisplay()
    var
        R: Record "FFD Row";
        P: TestPage "FFD Card";
    begin
        Setup(R);
        R.XA1Cur := 0;
        R.Modify();
        P.OpenView();
        P.GoToRecord(R);
        Cell('Zero pg', P.XA1Cur.Value);
        P.Close();
        R.XA1Cur := 1234.5678;
        R.Modify();
        P.OpenView();
        P.GoToRecord(R);
        Cell('Value pg', P.XA1Cur.Value);
        P.Close();
        Assert.AreEqual(
                'Zero pg=0.000|' +
                'Value pg=1,234.568|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure XA1Cur_FieldRef()
    var
        R: Record "FFD Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Setup(R);
        R.XA1Cur := 0;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(XA1Cur));
        Cell('Zero fr', Format(FR.Value));
        Cell('Zero fr9', Format(FR.Value, 0, 9));
        Cell('Zero frsf0', Format(FR.Value, 0, '<Standard Format,0>'));
        R.XA1Cur := 1234.5678;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(XA1Cur));
        Cell('Value fr', Format(FR.Value));
        Cell('Value fr9', Format(FR.Value, 0, 9));
        Cell('Value frsf0', Format(FR.Value, 0, '<Standard Format,0>'));
        Assert.AreEqual(
                'Zero fr=0|' +
                'Zero fr9=0|' +
                'Zero frsf0=0|' +
                'Value fr=1,234.5678|' +
                'Value fr9=1234.5678|' +
                'Value frsf0=1,234.5678|',
            Out.ToText(), 'cells');
    end;

    [Test]
    procedure XA1Cur_TestFieldError()
    var
        R: Record "FFD Row";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Setup(R);
        R.XA1Cur := 1234.5678;
        R.Modify();
        RR.GetTable(R);
        FR := RR.Field(R.FieldNo(XA1Cur));
        asserterror FR.TestField(0);
        Assert.AreEqual(
                'XA1Cur must be equal to ''0''  in FFD Row: PK=1. Current value is ''1,234.5678''.',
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
