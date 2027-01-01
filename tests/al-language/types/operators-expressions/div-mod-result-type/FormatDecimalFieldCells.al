// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-format-joker-integer-integer-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against a local BC 28.5 and 29.0 service tier. The corpus CI matrix confirms.
// The N_ tests take the lengths 3, -3, 1 and -1 of 1234.5: a negative length cuts a longer text like a positive one, in every
// format, and pads none.
// BC versions: 27, 28, 29 (the AutoFormatType 1 settings on 28 and 29 only: below, BC rounds no amount field)
// Probe for al-runner issue 10643 (pull request 10661): single cells of Format of a Decimal field over its DecimalPlaces and
// AutoFormat properties, each axis value of the matrix in FormatDecimalFieldMatrix.al at least once (more value, length and
// format choices than that file has). A length is derived from the text of the same format without a length. The last tests
// are the exact shapes two al-runner tests need: DecimalPlaces 2:2 with format number 2 and <Standard Format,0> in the
// lengths 3, -3 and 20, and AutoFormatType 10 without an expression beside DecimalPlaces 3:4.
table 66269 "LT DMR Fld Cells"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; AF10_P0; Decimal) { AutoFormatType = 10; AutoFormatExpression = '<Precision,0:0>'; }
        field(3; AF11_P0; Decimal) { AutoFormatType = 11; AutoFormatExpression = '<Precision,0:0>'; }
        field(4; AF1_P1; Decimal) { AutoFormatType = 1; AutoFormatExpression = '<Precision,1:1><Standard Format,0>'; }
        field(5; DP10o; Decimal) { DecimalPlaces = 10:; }
        field(6; AF2_Om; Decimal) { AutoFormatType = 2; }
        field(7; AF10_In_DP; Decimal) { AutoFormatType = 10; AutoFormatExpression = '<Integer>'; DecimalPlaces = 3 : 4; }
        field(8; AF11_De_DP; Decimal) { AutoFormatType = 11; AutoFormatExpression = '<Decimals>'; DecimalPlaces = 3 : 4; }
        field(9; AF0_Om; Decimal) { AutoFormatType = 0; }
        field(10; AF0_Bl_DP; Decimal) { AutoFormatType = 0; AutoFormatExpression = ''; DecimalPlaces = 3 : 4; }
        field(11; AF1_Om_DP; Decimal) { AutoFormatType = 1; DecimalPlaces = 3 : 4; }
        field(12; AF2_Bl_DP; Decimal) { AutoFormatType = 2; AutoFormatExpression = ''; DecimalPlaces = 3 : 4; }
        field(13; DP1o; Decimal) { DecimalPlaces = 1:; }
        field(14; DP2o; Decimal) { DecimalPlaces = 2:; }
        field(15; AF2_P1; Decimal) { AutoFormatType = 2; AutoFormatExpression = '<Precision,1:1><Standard Format,0>'; }
        field(16; DP3o; Decimal) { DecimalPlaces = 3:; }
        field(17; NoDP; Decimal) {  }
        field(18; AF10_Om; Decimal) { AutoFormatType = 10; }
        field(19; AF10_Bl_DP; Decimal) { AutoFormatType = 10; AutoFormatExpression = ''; DecimalPlaces = 3 : 4; }
        field(20; DP0o; Decimal) { DecimalPlaces = 0:; }
        field(21; AF10_P1; Decimal) { AutoFormatType = 10; AutoFormatExpression = '<Precision,1:1><Standard Format,0>'; }
        field(22; AF11_Om; Decimal) { AutoFormatType = 11; }
        field(23; AF0_P1; Decimal) { AutoFormatType = 0; AutoFormatExpression = '<Precision,1:1><Standard Format,0>'; }
        field(24; AF10_P2_DP; Decimal) { AutoFormatType = 10; AutoFormatExpression = '<Precision,2:2><Standard Format,0>'; DecimalPlaces = 3 : 4; }
        field(25; AF11_Bl; Decimal) { AutoFormatType = 11; AutoFormatExpression = ''; }
        field(26; AF11_In; Decimal) { AutoFormatType = 11; AutoFormatExpression = '<Integer>'; }
        field(27; AF11_ID_DP; Decimal) { AutoFormatType = 11; AutoFormatExpression = '<Integer><Decimals>'; DecimalPlaces = 3 : 4; }
        field(28; AF1_Bl; Decimal) { AutoFormatType = 1; AutoFormatExpression = ''; }
        field(29; AF1_P2_DP; Decimal) { AutoFormatType = 1; AutoFormatExpression = '<Precision,2:2><Standard Format,0>'; DecimalPlaces = 3 : 4; }
        field(30; AF2_P2; Decimal) { AutoFormatType = 2; AutoFormatExpression = '<Precision,2:2><Standard Format,0>'; }
        field(31; AF1_P0_DP; Decimal) { AutoFormatType = 1; AutoFormatExpression = '<Precision,0:0>'; DecimalPlaces = 3 : 4; }
        field(32; AF2_P0_DP; Decimal) { AutoFormatType = 2; AutoFormatExpression = '<Precision,0:0>'; DecimalPlaces = 3 : 4; }
        field(33; AF0_P2_DP; Decimal) { AutoFormatType = 0; AutoFormatExpression = '<Precision,2:2><Standard Format,0>'; DecimalPlaces = 3 : 4; }
        field(34; AF11_P1; Decimal) { AutoFormatType = 11; AutoFormatExpression = '<Precision,1:1><Standard Format,0>'; }
        field(35; AF11_P2; Decimal) { AutoFormatType = 11; AutoFormatExpression = '<Precision,2:2><Standard Format,0>'; }
        field(36; AF10_De; Decimal) { AutoFormatType = 10; AutoFormatExpression = '<Decimals>'; }
        field(37; AF10_Om_DP; Decimal) { AutoFormatType = 10; DecimalPlaces = 3 : 4; }
        field(38; AF10_ID; Decimal) { AutoFormatType = 10; AutoFormatExpression = '<Integer><Decimals>'; }
        field(39; AF11_Om_DP; Decimal) { AutoFormatType = 11; DecimalPlaces = 3 : 4; }
        field(40; AF1_In; Decimal) { AutoFormatType = 1; AutoFormatExpression = '<Integer>'; }
        field(41; AF1_De; Decimal) { AutoFormatType = 1; AutoFormatExpression = '<Decimals>'; }
        field(42; AF1_ID; Decimal) { AutoFormatType = 1; AutoFormatExpression = '<Integer><Decimals>'; }
        field(43; AF1_Cu; Decimal) { AutoFormatType = 1; AutoFormatExpression = 'USD'; }
        field(44; AF2_Om_DP; Decimal) { AutoFormatType = 2; DecimalPlaces = 3 : 4; }
        field(45; AF2_In; Decimal) { AutoFormatType = 2; AutoFormatExpression = '<Integer>'; }
        field(46; AF2_De; Decimal) { AutoFormatType = 2; AutoFormatExpression = '<Decimals>'; }
        field(47; AF2_ID; Decimal) { AutoFormatType = 2; AutoFormatExpression = '<Integer><Decimals>'; }
        field(48; AF2_Cu; Decimal) { AutoFormatType = 2; AutoFormatExpression = 'USD'; }
        field(49; AF0_P0; Decimal) { AutoFormatType = 0; AutoFormatExpression = '<Precision,0:0>'; }
        field(50; AF0_In; Decimal) { AutoFormatType = 0; AutoFormatExpression = '<Integer>'; }
        field(51; AF0_De; Decimal) { AutoFormatType = 0; AutoFormatExpression = '<Decimals>'; }
        field(52; AF0_ID; Decimal) { AutoFormatType = 0; AutoFormatExpression = '<Integer><Decimals>'; }
        field(53; AF1_Om; Decimal) { AutoFormatType = 1; }
        field(54; DP2_2; Decimal) { DecimalPlaces = 2 : 2; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 90899 "LT DMR Format Fld Cells"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure C_AF10_P0()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF10_P0 := 5;
        Observer.Observe('c1', '[' + Format(Rec.AF10_P0) + ']');
        Observer.Expect('c1', '[]');
        Observer.Verify();
    end;

    [Test]
    procedure C_AF11_P0()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF11_P0 := 1.5;
        Observer.Observe('c1', '[' + Format(Rec.AF11_P0, 0, '<Decimals>') + ']');
        Observer.Expect('c1', '[]');
        Observer.Verify();
    end;

#if BC28PLUS
    [Test]
    procedure C_AF1_P1()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF1_P1 := 1234.5678;
        Observer.Observe('c1', '[' + Format(Rec.AF1_P1, StrLen(Format(Rec.AF1_P1, 0, '<Integer><Decimals>')) - 1, '<Integer><Decimals>') + ']');
        Observer.Expect('c1', '[1234.5]');
        Observer.Verify();
    end;
#endif

    [Test]
    procedure C_DP10o()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.DP10o := 0.00001;
        Observer.Observe('c1', '[' + Format(Rec.DP10o, -(StrLen(Format(Rec.DP10o, 0)) + 1)) + ']');
        Rec.DP10o := 5;
        Observer.Observe('c2', '[' + Format(Rec.DP10o, StrLen(Format(Rec.DP10o, 0, '<Precision,2:2><Standard Format,0>')) + 1, '<Precision,2:2><Standard Format,0>') + ']');
        Observer.Expect('c1', '[0.0000100000]');
        Observer.Expect('c2', '[ 5.00]');
        Observer.Verify();
    end;

    [Test]
    procedure C_AF2_Om()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF2_Om := 0;
        Observer.Observe('c1', '[' + Format(Rec.AF2_Om, StrLen(Format(Rec.AF2_Om, 0, 0)) + 1, 0) + ']');
        Rec.AF2_Om := 5;
        Observer.Observe('c2', '[' + Format(Rec.AF2_Om, 0, '<Integer>') + ']');
        Observer.Expect('c1', '[ 0.00]');
        Observer.Expect('c2', '[5]');
        Observer.Verify();
    end;

    [Test]
    procedure C_AF10_In_DP()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF10_In_DP := -1234.5678;
        Observer.Observe('c1', '[' + Format(Rec.AF10_In_DP, StrLen(Format(Rec.AF10_In_DP, 0, 1)) - 1, 1) + ']');
        Observer.Expect('c1', '[123]');
        Observer.Verify();
    end;

    [Test]
    procedure C_AF11_De_DP()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF11_De_DP := 5;
        Observer.Observe('c1', '[' + Format(Rec.AF11_De_DP, 0, 2) + ']');
        Observer.Expect('c1', '[]');
        Observer.Verify();
    end;

    [Test]
    procedure C_AF0_Om()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF0_Om := 5;
        Observer.Observe('c1', '[' + Format(Rec.AF0_Om, -(StrLen(Format(Rec.AF0_Om, 0, 9)) + 1), 9) + ']');
        Observer.Expect('c1', '[5]');
        Observer.Verify();
    end;

    [Test]
    procedure C_AF0_Bl_DP()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF0_Bl_DP := 5;
        Observer.Observe('c1', '[' + Format(Rec.AF0_Bl_DP, -(StrLen(Format(Rec.AF0_Bl_DP, 0, '<Integer>')) + 1), '<Integer>') + ']');
        Observer.Expect('c1', '[5]');
        Observer.Verify();
    end;

#if BC28PLUS
    [Test]
    procedure C_AF1_Om_DP()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF1_Om_DP := 5;
        Observer.Observe('c1', '[' + Format(Rec.AF1_Om_DP, StrLen(Format(Rec.AF1_Om_DP, 0, '<Precision,2:2><Standard Format,0>')) - 1, '<Precision,2:2><Standard Format,0>') + ']');
        Rec.AF1_Om_DP := 5;
        Observer.Observe('c2', '[' + Format(Rec.AF1_Om_DP, StrLen(Format(Rec.AF1_Om_DP, 0)) - 1) + ']');
        Observer.Expect('c1', '[5.0]');
        Observer.Expect('c2', '[5.0]');
        Observer.Verify();
    end;
#endif

    [Test]
    procedure C_AF2_Bl_DP()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF2_Bl_DP := 5;
        Observer.Observe('c1', '[' + Format(Rec.AF2_Bl_DP, StrLen(Format(Rec.AF2_Bl_DP, 0, '<Integer Thousand>')) + 1, '<Integer Thousand>') + ']');
        Observer.Expect('c1', '[ 5]');
        Observer.Verify();
    end;

    [Test]
    procedure C_DP1o()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.DP1o := 5;
        Observer.Observe('c1', '[' + Format(Rec.DP1o, StrLen(Format(Rec.DP1o, 0, '<Sign><Integer Thousand><Decimals>')) - 1, '<Sign><Integer Thousand><Decimals>') + ']');
        Rec.DP1o := 5;
        Observer.Observe('c2', '[' + Format(Rec.DP1o, StrLen(Format(Rec.DP1o, 0)) - 1) + ']');
        Observer.Expect('c1', '[5.]');
        Observer.Expect('c2', '[5.]');
        Observer.Verify();
    end;

    [Test]
    procedure C_DP2o()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.DP2o := 5;
        Observer.Observe('c1', '[' + Format(Rec.DP2o, StrLen(Format(Rec.DP2o, 0, '<Standard Format,0>')) - 1, '<Standard Format,0>') + ']');
        Rec.DP2o := 5;
        Observer.Observe('c2', '[' + Format(Rec.DP2o, StrLen(Format(Rec.DP2o, 0)) - 1) + ']');
        Observer.Expect('c1', '[5.0]');
        Observer.Expect('c2', '[5.0]');
        Observer.Verify();
    end;

    [Test]
    procedure C_AF2_P1()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF2_P1 := 5;
        Observer.Observe('c1', '[' + Format(Rec.AF2_P1, StrLen(Format(Rec.AF2_P1, 0, '<Standard Format,1>')) - 1, '<Standard Format,1>') + ']');
        Observer.Expect('c1', '[5.0]');
        Observer.Verify();
    end;

    [Test]
    procedure C_DP3o()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.DP3o := 5;
        Observer.Observe('c1', '[' + Format(Rec.DP3o, StrLen(Format(Rec.DP3o, 0, '<Standard Format,9>')) - 1, '<Standard Format,9>') + ']');
        Rec.DP3o := 5;
        Observer.Observe('c2', '[' + Format(Rec.DP3o, StrLen(Format(Rec.DP3o, 0)) - 1) + ']');
        Observer.Expect('c1', '[5.00]');
        Observer.Expect('c2', '[5.00]');
        Observer.Verify();
    end;

    [Test]
    procedure C_NoDP()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.NoDP := 5;
        Observer.Observe('c1', '[' + Format(Rec.NoDP, StrLen(Format(Rec.NoDP, 0, '<Integer>.<Decimals>')) - 1, '<Integer>.<Decimals>') + ']');
        Rec.NoDP := 5;
        Observer.Observe('c2', '[' + Format(Rec.NoDP) + ']');
        Observer.Expect('c1', '[5]');
        Observer.Expect('c2', '[5]');
        Observer.Verify();
    end;

    [Test]
    procedure C_AF10_Om()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF10_Om := 5;
        Observer.Observe('c1', '[' + Format(Rec.AF10_Om, 0) + ']');
        Rec.AF10_Om := 5;
        Observer.Observe('c2', '[' + Format(Rec.AF10_Om, 0, '<Standard Format,1>') + ']');
        Observer.Expect('c1', '[5]');
        Observer.Expect('c2', '[5]');
        Observer.Verify();
    end;

    [Test]
    procedure C_AF10_Bl_DP()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF10_Bl_DP := 5;
        Observer.Observe('c1', '[' + Format(Rec.AF10_Bl_DP, 0, 0) + ']');
#if BC29PLUS
        Observer.Expect('c1', '[5.000]');
#else
        Observer.Expect('c1', '[5]');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure C_DP0o()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.DP0o := 5;
        Observer.Observe('c1', '[' + Format(Rec.DP0o, StrLen(Format(Rec.DP0o, 0, '<Integer Thousand><Decimals,3>')) - 1, '<Integer Thousand><Decimals,3>') + ']');
        Rec.DP0o := 5;
        Observer.Observe('c2', '[' + Format(Rec.DP0o) + ']');
        Observer.Expect('c1', '[5.0]');
        Observer.Expect('c2', '[5]');
        Observer.Verify();
    end;

    [Test]
    procedure C_AF10_P1()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF10_P1 := 5;
        Observer.Observe('c1', '[' + Format(Rec.AF10_P1, 0, '<Precision,2:2><Standard Format,0>') + ']');
        Observer.Expect('c1', '[5.00]');
        Observer.Verify();
    end;

    [Test]
    procedure C_AF11_Om()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF11_Om := 5;
        Observer.Observe('c1', '[' + Format(Rec.AF11_Om, StrLen(Format(Rec.AF11_Om, 0, 9)) + 1, 9) + ']');
        Observer.Expect('c1', '[ 5]');
        Observer.Verify();
    end;

    [Test]
    procedure C_AF0_P1()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF0_P1 := 5;
        Observer.Observe('c1', '[' + Format(Rec.AF0_P1, 0, '<Decimals>') + ']');
        Observer.Expect('c1', '[]');
        Observer.Verify();
    end;

    [Test]
    procedure C_AF10_P2_DP()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF10_P2_DP := 5;
        Observer.Observe('c1', '[' + Format(Rec.AF10_P2_DP, 0, '<Integer>') + ']');
        Observer.Expect('c1', '[5]');
        Observer.Verify();
    end;

    [Test]
    procedure C_AF11_Bl()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF11_Bl := 5;
        Observer.Observe('c1', '[' + Format(Rec.AF11_Bl, 0, '<Integer Thousand>') + ']');
        Observer.Expect('c1', '[5]');
        Observer.Verify();
    end;

    [Test]
    procedure C_AF11_In()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF11_In := 5;
        Observer.Observe('c1', '[' + Format(Rec.AF11_In, StrLen(Format(Rec.AF11_In, 0)) - 1) + ']');
        Observer.Expect('c1', '[5]');
        Observer.Verify();
    end;

    [Test]
    procedure C_AF11_ID_DP()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF11_ID_DP := 5;
        Observer.Observe('c1', '[' + Format(Rec.AF11_ID_DP, 0, '<Integer><Decimals>') + ']');
        Observer.Expect('c1', '[5]');
        Observer.Verify();
    end;

#if BC28PLUS
    [Test]
    procedure C_AF1_Bl()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF1_Bl := 5;
        Observer.Observe('c1', '[' + Format(Rec.AF1_Bl, StrLen(Format(Rec.AF1_Bl, 0, 0)) - 1, 0) + ']');
        Observer.Expect('c1', '[5.0]');
        Observer.Verify();
    end;
#endif

#if BC28PLUS
    [Test]
    procedure C_AF1_P2_DP()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF1_P2_DP := 5;
        Observer.Observe('c1', '[' + Format(Rec.AF1_P2_DP, StrLen(Format(Rec.AF1_P2_DP, 0, 1)) - 1, 1) + ']');
        Observer.Expect('c1', '[5.0]');
        Observer.Verify();
    end;
#endif

    [Test]
    procedure C_AF2_P2()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF2_P2 := 5;
        Observer.Observe('c1', '[' + Format(Rec.AF2_P2, StrLen(Format(Rec.AF2_P2, 0, 2)) - 1, 2) + ']');
        Observer.Expect('c1', '[5.0]');
        Observer.Verify();
    end;

#if BC28PLUS
    [Test]
    procedure C_AF1_P0_DP()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF1_P0_DP := 5;
        Observer.Observe('c1', '[' + Format(Rec.AF1_P0_DP, -(StrLen(Format(Rec.AF1_P0_DP, 0, '<Precision,2:2><Standard Format,0>')) + 1), '<Precision,2:2><Standard Format,0>') + ']');
        Observer.Expect('c1', '[5.00]');
        Observer.Verify();
    end;
#endif

    [Test]
    procedure C_AF2_P0_DP()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF2_P0_DP := 5;
        Observer.Observe('c1', '[' + Format(Rec.AF2_P0_DP) + ']');
        Observer.Expect('c1', '[5.00]');
        Observer.Verify();
    end;

    [Test]
    procedure C_AF0_P2_DP()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF0_P2_DP := 5;
        Observer.Observe('c1', '[' + Format(Rec.AF0_P2_DP, -(StrLen(Format(Rec.AF0_P2_DP, 0, 0)) + 1), 0) + ']');
        Observer.Expect('c1', '[5.000]');
        Observer.Verify();
    end;

    [Test]
    procedure C_AF11_P1()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF11_P1 := 5;
        Observer.Observe('c1', '[' + Format(Rec.AF11_P1, StrLen(Format(Rec.AF11_P1, 0, '<Sign><Integer Thousand><Decimals>')) - 1, '<Sign><Integer Thousand><Decimals>') + ']');
        Observer.Expect('c1', '[5.]');
        Observer.Verify();
    end;

    [Test]
    procedure C_AF11_P2()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF11_P2 := 5;
        Observer.Observe('c1', '[' + Format(Rec.AF11_P2, StrLen(Format(Rec.AF11_P2, 0, '<Standard Format,0>')) - 1, '<Standard Format,0>') + ']');
        Observer.Expect('c1', '[5.0]');
        Observer.Verify();
    end;

    [Test]
    procedure C_AF10_De()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF10_De := 5;
        Observer.Observe('c1', '[' + Format(Rec.AF10_De, StrLen(Format(Rec.AF10_De, 0)) + 1) + ']');
        Observer.Expect('c1', '[ ]');
        Observer.Verify();
    end;

    [Test]
    procedure C_AF10_Om_DP()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF10_Om_DP := 5;
        Observer.Observe('c1', '[' + Format(Rec.AF10_Om_DP, 0, '<Standard Format,9>') + ']');
#if BC29PLUS
        Observer.Expect('c1', '[5.000]');
#else
        Observer.Expect('c1', '[5]');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure C_AF10_ID()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF10_ID := 5;
        Observer.Observe('c1', '[' + Format(Rec.AF10_ID, StrLen(Format(Rec.AF10_ID, 0, '<Integer>.<Decimals>')) - 1, '<Integer>.<Decimals>') + ']');
        Observer.Expect('c1', '[5]');
        Observer.Verify();
    end;

    [Test]
    procedure C_AF11_Om_DP()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF11_Om_DP := 5;
        Observer.Observe('c1', '[' + Format(Rec.AF11_Om_DP, StrLen(Format(Rec.AF11_Om_DP, 0, '<Integer Thousand><Decimals,3>')) - 1, '<Integer Thousand><Decimals,3>') + ']');
        Rec.AF11_Om_DP := 5;
        Observer.Observe('c2', '[' + Format(Rec.AF11_Om_DP) + ']');
        Observer.Expect('c1', '[5.0]');
#if BC29PLUS
        Observer.Expect('c2', '[5.000]');
#else
        Observer.Expect('c2', '[5]');
#endif
        Observer.Verify();
    end;

#if BC28PLUS
    [Test]
    procedure C_AF1_In()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF1_In := 5;
        Observer.Observe('c1', '[' + Format(Rec.AF1_In, StrLen(Format(Rec.AF1_In, 0, '<Integer><Decimals>')) - 1, '<Integer><Decimals>') + ']');
        Observer.Expect('c1', '[5.0]');
        Observer.Verify();
    end;
#endif

#if BC28PLUS
    [Test]
    procedure C_AF1_De()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF1_De := 5;
        Observer.Observe('c1', '[' + Format(Rec.AF1_De, StrLen(Format(Rec.AF1_De, 0, '<Integer><Decimals>')) - 1, '<Integer><Decimals>') + ']');
        Observer.Expect('c1', '[5.0]');
        Observer.Verify();
    end;
#endif

#if BC28PLUS
    [Test]
    procedure C_AF1_ID()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF1_ID := 5;
        Observer.Observe('c1', '[' + Format(Rec.AF1_ID, StrLen(Format(Rec.AF1_ID, 0, '<Integer><Decimals>')) - 1, '<Integer><Decimals>') + ']');
        Observer.Expect('c1', '[5.0]');
        Observer.Verify();
    end;
#endif

#if BC28PLUS
    [Test]
    procedure C_AF1_Cu()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF1_Cu := 5;
        Observer.Observe('c1', '[' + Format(Rec.AF1_Cu, StrLen(Format(Rec.AF1_Cu, 0, '<Integer><Decimals>')) - 1, '<Integer><Decimals>') + ']');
        Observer.Expect('c1', '[5.0]');
        Observer.Verify();
    end;
#endif

    [Test]
    procedure C_AF2_Om_DP()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF2_Om_DP := 5;
        Observer.Observe('c1', '[' + Format(Rec.AF2_Om_DP, StrLen(Format(Rec.AF2_Om_DP, 0, '<Integer><Decimals>')) - 1, '<Integer><Decimals>') + ']');
        Rec.AF2_Om_DP := 5;
        Observer.Observe('c2', '[' + Format(Rec.AF2_Om_DP, 0) + ']');
        Observer.Expect('c1', '[5.0]');
        Observer.Expect('c2', '[5.00]');
        Observer.Verify();
    end;

    [Test]
    procedure C_AF2_In()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF2_In := 5;
        Observer.Observe('c1', '[' + Format(Rec.AF2_In, StrLen(Format(Rec.AF2_In, 0, '<Integer><Decimals>')) - 1, '<Integer><Decimals>') + ']');
        Observer.Expect('c1', '[5.0]');
        Observer.Verify();
    end;

    [Test]
    procedure C_AF2_De()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF2_De := 5;
        Observer.Observe('c1', '[' + Format(Rec.AF2_De, StrLen(Format(Rec.AF2_De, 0, '<Integer><Decimals>')) - 1, '<Integer><Decimals>') + ']');
        Observer.Expect('c1', '[5.0]');
        Observer.Verify();
    end;

    [Test]
    procedure C_AF2_ID()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF2_ID := 5;
        Observer.Observe('c1', '[' + Format(Rec.AF2_ID, StrLen(Format(Rec.AF2_ID, 0, '<Integer><Decimals>')) - 1, '<Integer><Decimals>') + ']');
        Observer.Expect('c1', '[5.0]');
        Observer.Verify();
    end;

    [Test]
    procedure C_AF2_Cu()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF2_Cu := 5;
        Observer.Observe('c1', '[' + Format(Rec.AF2_Cu, StrLen(Format(Rec.AF2_Cu, 0, '<Integer><Decimals>')) - 1, '<Integer><Decimals>') + ']');
        Observer.Expect('c1', '[5.0]');
        Observer.Verify();
    end;

    [Test]
    procedure C_AF0_P0()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF0_P0 := 5;
        Observer.Observe('c1', '[' + Format(Rec.AF0_P0, 0, '<Decimals>') + ']');
        Observer.Expect('c1', '[]');
        Observer.Verify();
    end;

    [Test]
    procedure C_AF0_In()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF0_In := 5;
        Observer.Observe('c1', '[' + Format(Rec.AF0_In, 0, '<Decimals>') + ']');
        Observer.Expect('c1', '[]');
        Observer.Verify();
    end;

    [Test]
    procedure C_AF0_De()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF0_De := 5;
        Observer.Observe('c1', '[' + Format(Rec.AF0_De, 0, '<Decimals>') + ']');
        Observer.Expect('c1', '[]');
        Observer.Verify();
    end;

    [Test]
    procedure C_AF0_ID()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF0_ID := 5;
        Observer.Observe('c1', '[' + Format(Rec.AF0_ID, 0, '<Decimals>') + ']');
        Observer.Expect('c1', '[]');
        Observer.Verify();
    end;

#if BC28PLUS
    [Test]
    procedure C_AF1_Om()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF1_Om := 5;
        Observer.Observe('c1', '[' + Format(Rec.AF1_Om, 0, '<Integer>') + ']');
        Rec.AF1_Om := 5;
        Observer.Observe('c2', '[' + Format(Rec.AF1_Om, StrLen(Format(Rec.AF1_Om, 0)) - 1) + ']');
        Observer.Expect('c1', '[5]');
        Observer.Expect('c2', '[5.0]');
        Observer.Verify();
    end;
#endif

    [Test]
    procedure X_DP2_2_Number2()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.DP2_2 := 1234.5;
        Observer.Observe('len3', '[' + Format(Rec.DP2_2, 3, 2) + ']');
        Observer.Observe('lenNeg3', '[' + Format(Rec.DP2_2, -3, 2) + ']');
        Observer.Observe('len20', '[' + Format(Rec.DP2_2, 20, 2) + ']');
        Observer.Expect('len3', '[123]');
        Observer.Expect('lenNeg3', '[123]');
        Observer.Expect('len20', '[             1234.50]');
        Observer.Verify();
    end;

    [Test]
    procedure X_DP2_2_StandardFormat0()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.DP2_2 := 1234.5;
        Observer.Observe('len3', '[' + Format(Rec.DP2_2, 3, '<Standard Format,0>') + ']');
        Observer.Observe('lenNeg3', '[' + Format(Rec.DP2_2, -3, '<Standard Format,0>') + ']');
        Observer.Observe('len20', '[' + Format(Rec.DP2_2, 20, '<Standard Format,0>') + ']');
        Observer.Expect('len3', '[1,2]');
        Observer.Expect('lenNeg3', '[1,2]');
        Observer.Expect('len20', '[            1,234.50]');
        Observer.Verify();
    end;

    [Test]
    procedure X_AF10_Om_DP_Half()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF10_Om_DP := 0.5;
        Observer.Observe('f00', '[' + Format(Rec.AF10_Om_DP, 0, 0) + ']');
        Observer.Observe('f59', '[' + Format(Rec.AF10_Om_DP, 5, 9) + ']');
#if BC29PLUS
        Observer.Expect('f00', '[0.500]');
#else
        Observer.Expect('f00', '[0.5]');
#endif
#if BC29PLUS
        Observer.Expect('f59', '[0.500]');
#else
        Observer.Expect('f59', '[  0.5]');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure X_AF10_Om_DP_Zero()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF10_Om_DP := 0;
        Observer.Observe('f00', '[' + Format(Rec.AF10_Om_DP, 0, 0) + ']');
        Observer.Observe('f59', '[' + Format(Rec.AF10_Om_DP, 5, 9) + ']');
#if BC29PLUS
        Observer.Expect('f00', '[0.000]');
#else
        Observer.Expect('f00', '[0]');
#endif
#if BC29PLUS
        Observer.Expect('f59', '[0.000]');
#else
        Observer.Expect('f59', '[    0]');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure N_DP2_2_Om()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.DP2_2 := 1234.5;
        Observer.Observe('len3', '[' + Format(Rec.DP2_2, 3) + ']');
        Observer.Observe('lenNeg3', '[' + Format(Rec.DP2_2, -3) + ']');
        Observer.Observe('len1', '[' + Format(Rec.DP2_2, 1) + ']');
        Observer.Observe('lenNeg1', '[' + Format(Rec.DP2_2, -1) + ']');
        Observer.Expect('len3', '[1,2]');
        Observer.Expect('lenNeg3', '[1,2]');
        Observer.Expect('len1', '[1]');
        Observer.Expect('lenNeg1', '[1]');
        Observer.Verify();
    end;

    [Test]
    procedure N_DP2_2_F0()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.DP2_2 := 1234.5;
        Observer.Observe('len3', '[' + Format(Rec.DP2_2, 3, 0) + ']');
        Observer.Observe('lenNeg3', '[' + Format(Rec.DP2_2, -3, 0) + ']');
        Observer.Observe('len1', '[' + Format(Rec.DP2_2, 1, 0) + ']');
        Observer.Observe('lenNeg1', '[' + Format(Rec.DP2_2, -1, 0) + ']');
        Observer.Expect('len3', '[1,2]');
        Observer.Expect('lenNeg3', '[1,2]');
        Observer.Expect('len1', '[1]');
        Observer.Expect('lenNeg1', '[1]');
        Observer.Verify();
    end;

    [Test]
    procedure N_DP2_2_F1()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.DP2_2 := 1234.5;
        Observer.Observe('len3', '[' + Format(Rec.DP2_2, 3, 1) + ']');
        Observer.Observe('lenNeg3', '[' + Format(Rec.DP2_2, -3, 1) + ']');
        Observer.Observe('len1', '[' + Format(Rec.DP2_2, 1, 1) + ']');
        Observer.Observe('lenNeg1', '[' + Format(Rec.DP2_2, -1, 1) + ']');
        Observer.Expect('len3', '[123]');
        Observer.Expect('lenNeg3', '[123]');
        Observer.Expect('len1', '[1]');
        Observer.Expect('lenNeg1', '[1]');
        Observer.Verify();
    end;

    [Test]
    procedure N_DP2_2_F2()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.DP2_2 := 1234.5;
        Observer.Observe('len3', '[' + Format(Rec.DP2_2, 3, 2) + ']');
        Observer.Observe('lenNeg3', '[' + Format(Rec.DP2_2, -3, 2) + ']');
        Observer.Observe('len1', '[' + Format(Rec.DP2_2, 1, 2) + ']');
        Observer.Observe('lenNeg1', '[' + Format(Rec.DP2_2, -1, 2) + ']');
        Observer.Expect('len3', '[123]');
        Observer.Expect('lenNeg3', '[123]');
        Observer.Expect('len1', '[1]');
        Observer.Expect('lenNeg1', '[1]');
        Observer.Verify();
    end;

    [Test]
    procedure N_DP2_2_F9()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.DP2_2 := 1234.5;
        Observer.Observe('len3', '[' + Format(Rec.DP2_2, 3, 9) + ']');
        Observer.Observe('lenNeg3', '[' + Format(Rec.DP2_2, -3, 9) + ']');
        Observer.Observe('len1', '[' + Format(Rec.DP2_2, 1, 9) + ']');
        Observer.Observe('lenNeg1', '[' + Format(Rec.DP2_2, -1, 9) + ']');
        Observer.Expect('len3', '[123]');
        Observer.Expect('lenNeg3', '[123]');
        Observer.Expect('len1', '[1]');
        Observer.Expect('lenNeg1', '[1]');
        Observer.Verify();
    end;

    [Test]
    procedure N_DP2_2_SP()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.DP2_2 := 1234.5;
        Observer.Observe('len3', '[' + Format(Rec.DP2_2, 3, '<Precision,2:2><Standard Format,0>') + ']');
        Observer.Observe('lenNeg3', '[' + Format(Rec.DP2_2, -3, '<Precision,2:2><Standard Format,0>') + ']');
        Observer.Observe('len1', '[' + Format(Rec.DP2_2, 1, '<Precision,2:2><Standard Format,0>') + ']');
        Observer.Observe('lenNeg1', '[' + Format(Rec.DP2_2, -1, '<Precision,2:2><Standard Format,0>') + ']');
        Observer.Expect('len3', '[1,2]');
        Observer.Expect('lenNeg3', '[1,2]');
        Observer.Expect('len1', '[1]');
        Observer.Expect('lenNeg1', '[1]');
        Observer.Verify();
    end;

    [Test]
    procedure N_DP2_2_S0()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.DP2_2 := 1234.5;
        Observer.Observe('len3', '[' + Format(Rec.DP2_2, 3, '<Integer>') + ']');
        Observer.Observe('lenNeg3', '[' + Format(Rec.DP2_2, -3, '<Integer>') + ']');
        Observer.Observe('len1', '[' + Format(Rec.DP2_2, 1, '<Integer>') + ']');
        Observer.Observe('lenNeg1', '[' + Format(Rec.DP2_2, -1, '<Integer>') + ']');
        Observer.Expect('len3', '[123]');
        Observer.Expect('lenNeg3', '[123]');
        Observer.Expect('len1', '[1]');
        Observer.Expect('lenNeg1', '[1]');
        Observer.Verify();
    end;

    [Test]
    procedure N_DP2_2_S1()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.DP2_2 := 1234.5;
        Observer.Observe('len3', '[' + Format(Rec.DP2_2, 3, '<Integer Thousand>') + ']');
        Observer.Observe('lenNeg3', '[' + Format(Rec.DP2_2, -3, '<Integer Thousand>') + ']');
        Observer.Observe('len1', '[' + Format(Rec.DP2_2, 1, '<Integer Thousand>') + ']');
        Observer.Observe('lenNeg1', '[' + Format(Rec.DP2_2, -1, '<Integer Thousand>') + ']');
        Observer.Expect('len3', '[1,2]');
        Observer.Expect('lenNeg3', '[1,2]');
        Observer.Expect('len1', '[1]');
        Observer.Expect('lenNeg1', '[1]');
        Observer.Verify();
    end;

    [Test]
    procedure N_DP2_2_S2()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.DP2_2 := 1234.5;
        Observer.Observe('len3', '[' + Format(Rec.DP2_2, 3, '<Decimals>') + ']');
        Observer.Observe('lenNeg3', '[' + Format(Rec.DP2_2, -3, '<Decimals>') + ']');
        Observer.Observe('len1', '[' + Format(Rec.DP2_2, 1, '<Decimals>') + ']');
        Observer.Observe('lenNeg1', '[' + Format(Rec.DP2_2, -1, '<Decimals>') + ']');
        Observer.Expect('len3', '[.50]');
        Observer.Expect('lenNeg3', '[.50]');
        Observer.Expect('len1', '[.]');
        Observer.Expect('lenNeg1', '[.]');
        Observer.Verify();
    end;

    [Test]
    procedure N_DP2_2_S3()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.DP2_2 := 1234.5;
        Observer.Observe('len3', '[' + Format(Rec.DP2_2, 3, '<Integer><Decimals>') + ']');
        Observer.Observe('lenNeg3', '[' + Format(Rec.DP2_2, -3, '<Integer><Decimals>') + ']');
        Observer.Observe('len1', '[' + Format(Rec.DP2_2, 1, '<Integer><Decimals>') + ']');
        Observer.Observe('lenNeg1', '[' + Format(Rec.DP2_2, -1, '<Integer><Decimals>') + ']');
        Observer.Expect('len3', '[123]');
        Observer.Expect('lenNeg3', '[123]');
        Observer.Expect('len1', '[1]');
        Observer.Expect('lenNeg1', '[1]');
        Observer.Verify();
    end;

    [Test]
    procedure N_DP2_2_S4()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.DP2_2 := 1234.5;
        Observer.Observe('len3', '[' + Format(Rec.DP2_2, 3, '<Sign><Integer Thousand><Decimals>') + ']');
        Observer.Observe('lenNeg3', '[' + Format(Rec.DP2_2, -3, '<Sign><Integer Thousand><Decimals>') + ']');
        Observer.Observe('len1', '[' + Format(Rec.DP2_2, 1, '<Sign><Integer Thousand><Decimals>') + ']');
        Observer.Observe('lenNeg1', '[' + Format(Rec.DP2_2, -1, '<Sign><Integer Thousand><Decimals>') + ']');
        Observer.Expect('len3', '[1,2]');
        Observer.Expect('lenNeg3', '[1,2]');
        Observer.Expect('len1', '[1]');
        Observer.Expect('lenNeg1', '[1]');
        Observer.Verify();
    end;

    [Test]
    procedure N_DP2_2_S5()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.DP2_2 := 1234.5;
        Observer.Observe('len3', '[' + Format(Rec.DP2_2, 3, '<Standard Format,0>') + ']');
        Observer.Observe('lenNeg3', '[' + Format(Rec.DP2_2, -3, '<Standard Format,0>') + ']');
        Observer.Observe('len1', '[' + Format(Rec.DP2_2, 1, '<Standard Format,0>') + ']');
        Observer.Observe('lenNeg1', '[' + Format(Rec.DP2_2, -1, '<Standard Format,0>') + ']');
        Observer.Expect('len3', '[1,2]');
        Observer.Expect('lenNeg3', '[1,2]');
        Observer.Expect('len1', '[1]');
        Observer.Expect('lenNeg1', '[1]');
        Observer.Verify();
    end;

    [Test]
    procedure N_DP2_2_S6()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.DP2_2 := 1234.5;
        Observer.Observe('len3', '[' + Format(Rec.DP2_2, 3, '<Standard Format,1>') + ']');
        Observer.Observe('lenNeg3', '[' + Format(Rec.DP2_2, -3, '<Standard Format,1>') + ']');
        Observer.Observe('len1', '[' + Format(Rec.DP2_2, 1, '<Standard Format,1>') + ']');
        Observer.Observe('lenNeg1', '[' + Format(Rec.DP2_2, -1, '<Standard Format,1>') + ']');
        Observer.Expect('len3', '[123]');
        Observer.Expect('lenNeg3', '[123]');
        Observer.Expect('len1', '[1]');
        Observer.Expect('lenNeg1', '[1]');
        Observer.Verify();
    end;

    [Test]
    procedure N_DP2_2_S7()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.DP2_2 := 1234.5;
        Observer.Observe('len3', '[' + Format(Rec.DP2_2, 3, '<Standard Format,9>') + ']');
        Observer.Observe('lenNeg3', '[' + Format(Rec.DP2_2, -3, '<Standard Format,9>') + ']');
        Observer.Observe('len1', '[' + Format(Rec.DP2_2, 1, '<Standard Format,9>') + ']');
        Observer.Observe('lenNeg1', '[' + Format(Rec.DP2_2, -1, '<Standard Format,9>') + ']');
        Observer.Expect('len3', '[123]');
        Observer.Expect('lenNeg3', '[123]');
        Observer.Expect('len1', '[1]');
        Observer.Expect('lenNeg1', '[1]');
        Observer.Verify();
    end;

    [Test]
    procedure N_DP2_2_S8()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.DP2_2 := 1234.5;
        Observer.Observe('len3', '[' + Format(Rec.DP2_2, 3, '<Integer Thousand><Decimals,3>') + ']');
        Observer.Observe('lenNeg3', '[' + Format(Rec.DP2_2, -3, '<Integer Thousand><Decimals,3>') + ']');
        Observer.Observe('len1', '[' + Format(Rec.DP2_2, 1, '<Integer Thousand><Decimals,3>') + ']');
        Observer.Observe('lenNeg1', '[' + Format(Rec.DP2_2, -1, '<Integer Thousand><Decimals,3>') + ']');
        Observer.Expect('len3', '[1,2]');
        Observer.Expect('lenNeg3', '[1,2]');
        Observer.Expect('len1', '[1]');
        Observer.Expect('lenNeg1', '[1]');
        Observer.Verify();
    end;

    [Test]
    procedure N_DP2_2_S9()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.DP2_2 := 1234.5;
        Observer.Observe('len3', '[' + Format(Rec.DP2_2, 3, '<Integer>.<Decimals>') + ']');
        Observer.Observe('lenNeg3', '[' + Format(Rec.DP2_2, -3, '<Integer>.<Decimals>') + ']');
        Observer.Observe('len1', '[' + Format(Rec.DP2_2, 1, '<Integer>.<Decimals>') + ']');
        Observer.Observe('lenNeg1', '[' + Format(Rec.DP2_2, -1, '<Integer>.<Decimals>') + ']');
        Observer.Expect('len3', '[123]');
        Observer.Expect('lenNeg3', '[123]');
        Observer.Expect('len1', '[1]');
        Observer.Expect('lenNeg1', '[1]');
        Observer.Verify();
    end;

    [Test]
    procedure N_NoDP_Om()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.NoDP := 1234.5;
        Observer.Observe('len3', '[' + Format(Rec.NoDP, 3) + ']');
        Observer.Observe('lenNeg3', '[' + Format(Rec.NoDP, -3) + ']');
        Observer.Observe('len1', '[' + Format(Rec.NoDP, 1) + ']');
        Observer.Observe('lenNeg1', '[' + Format(Rec.NoDP, -1) + ']');
        Observer.Expect('len3', '[1,2]');
        Observer.Expect('lenNeg3', '[1,2]');
        Observer.Expect('len1', '[1]');
        Observer.Expect('lenNeg1', '[1]');
        Observer.Verify();
    end;

    [Test]
    procedure N_NoDP_F0()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.NoDP := 1234.5;
        Observer.Observe('len3', '[' + Format(Rec.NoDP, 3, 0) + ']');
        Observer.Observe('lenNeg3', '[' + Format(Rec.NoDP, -3, 0) + ']');
        Observer.Observe('len1', '[' + Format(Rec.NoDP, 1, 0) + ']');
        Observer.Observe('lenNeg1', '[' + Format(Rec.NoDP, -1, 0) + ']');
        Observer.Expect('len3', '[1,2]');
        Observer.Expect('lenNeg3', '[1,2]');
        Observer.Expect('len1', '[1]');
        Observer.Expect('lenNeg1', '[1]');
        Observer.Verify();
    end;

    [Test]
    procedure N_NoDP_F1()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.NoDP := 1234.5;
        Observer.Observe('len3', '[' + Format(Rec.NoDP, 3, 1) + ']');
        Observer.Observe('lenNeg3', '[' + Format(Rec.NoDP, -3, 1) + ']');
        Observer.Observe('len1', '[' + Format(Rec.NoDP, 1, 1) + ']');
        Observer.Observe('lenNeg1', '[' + Format(Rec.NoDP, -1, 1) + ']');
        Observer.Expect('len3', '[123]');
        Observer.Expect('lenNeg3', '[123]');
        Observer.Expect('len1', '[1]');
        Observer.Expect('lenNeg1', '[1]');
        Observer.Verify();
    end;

    [Test]
    procedure N_NoDP_F2()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.NoDP := 1234.5;
        Observer.Observe('len3', '[' + Format(Rec.NoDP, 3, 2) + ']');
        Observer.Observe('lenNeg3', '[' + Format(Rec.NoDP, -3, 2) + ']');
        Observer.Observe('len1', '[' + Format(Rec.NoDP, 1, 2) + ']');
        Observer.Observe('lenNeg1', '[' + Format(Rec.NoDP, -1, 2) + ']');
        Observer.Expect('len3', '[123]');
        Observer.Expect('lenNeg3', '[123]');
        Observer.Expect('len1', '[1]');
        Observer.Expect('lenNeg1', '[1]');
        Observer.Verify();
    end;

    [Test]
    procedure N_NoDP_F9()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.NoDP := 1234.5;
        Observer.Observe('len3', '[' + Format(Rec.NoDP, 3, 9) + ']');
        Observer.Observe('lenNeg3', '[' + Format(Rec.NoDP, -3, 9) + ']');
        Observer.Observe('len1', '[' + Format(Rec.NoDP, 1, 9) + ']');
        Observer.Observe('lenNeg1', '[' + Format(Rec.NoDP, -1, 9) + ']');
        Observer.Expect('len3', '[123]');
        Observer.Expect('lenNeg3', '[123]');
        Observer.Expect('len1', '[1]');
        Observer.Expect('lenNeg1', '[1]');
        Observer.Verify();
    end;

    [Test]
    procedure N_NoDP_SP()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.NoDP := 1234.5;
        Observer.Observe('len3', '[' + Format(Rec.NoDP, 3, '<Precision,2:2><Standard Format,0>') + ']');
        Observer.Observe('lenNeg3', '[' + Format(Rec.NoDP, -3, '<Precision,2:2><Standard Format,0>') + ']');
        Observer.Observe('len1', '[' + Format(Rec.NoDP, 1, '<Precision,2:2><Standard Format,0>') + ']');
        Observer.Observe('lenNeg1', '[' + Format(Rec.NoDP, -1, '<Precision,2:2><Standard Format,0>') + ']');
        Observer.Expect('len3', '[1,2]');
        Observer.Expect('lenNeg3', '[1,2]');
        Observer.Expect('len1', '[1]');
        Observer.Expect('lenNeg1', '[1]');
        Observer.Verify();
    end;

    [Test]
    procedure N_NoDP_S0()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.NoDP := 1234.5;
        Observer.Observe('len3', '[' + Format(Rec.NoDP, 3, '<Integer>') + ']');
        Observer.Observe('lenNeg3', '[' + Format(Rec.NoDP, -3, '<Integer>') + ']');
        Observer.Observe('len1', '[' + Format(Rec.NoDP, 1, '<Integer>') + ']');
        Observer.Observe('lenNeg1', '[' + Format(Rec.NoDP, -1, '<Integer>') + ']');
        Observer.Expect('len3', '[123]');
        Observer.Expect('lenNeg3', '[123]');
        Observer.Expect('len1', '[1]');
        Observer.Expect('lenNeg1', '[1]');
        Observer.Verify();
    end;

    [Test]
    procedure N_NoDP_S1()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.NoDP := 1234.5;
        Observer.Observe('len3', '[' + Format(Rec.NoDP, 3, '<Integer Thousand>') + ']');
        Observer.Observe('lenNeg3', '[' + Format(Rec.NoDP, -3, '<Integer Thousand>') + ']');
        Observer.Observe('len1', '[' + Format(Rec.NoDP, 1, '<Integer Thousand>') + ']');
        Observer.Observe('lenNeg1', '[' + Format(Rec.NoDP, -1, '<Integer Thousand>') + ']');
        Observer.Expect('len3', '[1,2]');
        Observer.Expect('lenNeg3', '[1,2]');
        Observer.Expect('len1', '[1]');
        Observer.Expect('lenNeg1', '[1]');
        Observer.Verify();
    end;

    [Test]
    procedure N_NoDP_S2()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.NoDP := 1234.5;
        Observer.Observe('len3', '[' + Format(Rec.NoDP, 3, '<Decimals>') + ']');
        Observer.Observe('lenNeg3', '[' + Format(Rec.NoDP, -3, '<Decimals>') + ']');
        Observer.Observe('len1', '[' + Format(Rec.NoDP, 1, '<Decimals>') + ']');
        Observer.Observe('lenNeg1', '[' + Format(Rec.NoDP, -1, '<Decimals>') + ']');
        Observer.Expect('len3', '[ .5]');
        Observer.Expect('lenNeg3', '[.5]');
        Observer.Expect('len1', '[.]');
        Observer.Expect('lenNeg1', '[.]');
        Observer.Verify();
    end;

    [Test]
    procedure N_NoDP_S3()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.NoDP := 1234.5;
        Observer.Observe('len3', '[' + Format(Rec.NoDP, 3, '<Integer><Decimals>') + ']');
        Observer.Observe('lenNeg3', '[' + Format(Rec.NoDP, -3, '<Integer><Decimals>') + ']');
        Observer.Observe('len1', '[' + Format(Rec.NoDP, 1, '<Integer><Decimals>') + ']');
        Observer.Observe('lenNeg1', '[' + Format(Rec.NoDP, -1, '<Integer><Decimals>') + ']');
        Observer.Expect('len3', '[123]');
        Observer.Expect('lenNeg3', '[123]');
        Observer.Expect('len1', '[1]');
        Observer.Expect('lenNeg1', '[1]');
        Observer.Verify();
    end;

    [Test]
    procedure N_NoDP_S4()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.NoDP := 1234.5;
        Observer.Observe('len3', '[' + Format(Rec.NoDP, 3, '<Sign><Integer Thousand><Decimals>') + ']');
        Observer.Observe('lenNeg3', '[' + Format(Rec.NoDP, -3, '<Sign><Integer Thousand><Decimals>') + ']');
        Observer.Observe('len1', '[' + Format(Rec.NoDP, 1, '<Sign><Integer Thousand><Decimals>') + ']');
        Observer.Observe('lenNeg1', '[' + Format(Rec.NoDP, -1, '<Sign><Integer Thousand><Decimals>') + ']');
        Observer.Expect('len3', '[1,2]');
        Observer.Expect('lenNeg3', '[1,2]');
        Observer.Expect('len1', '[1]');
        Observer.Expect('lenNeg1', '[1]');
        Observer.Verify();
    end;

    [Test]
    procedure N_NoDP_S5()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.NoDP := 1234.5;
        Observer.Observe('len3', '[' + Format(Rec.NoDP, 3, '<Standard Format,0>') + ']');
        Observer.Observe('lenNeg3', '[' + Format(Rec.NoDP, -3, '<Standard Format,0>') + ']');
        Observer.Observe('len1', '[' + Format(Rec.NoDP, 1, '<Standard Format,0>') + ']');
        Observer.Observe('lenNeg1', '[' + Format(Rec.NoDP, -1, '<Standard Format,0>') + ']');
        Observer.Expect('len3', '[1,2]');
        Observer.Expect('lenNeg3', '[1,2]');
        Observer.Expect('len1', '[1]');
        Observer.Expect('lenNeg1', '[1]');
        Observer.Verify();
    end;

    [Test]
    procedure N_NoDP_S6()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.NoDP := 1234.5;
        Observer.Observe('len3', '[' + Format(Rec.NoDP, 3, '<Standard Format,1>') + ']');
        Observer.Observe('lenNeg3', '[' + Format(Rec.NoDP, -3, '<Standard Format,1>') + ']');
        Observer.Observe('len1', '[' + Format(Rec.NoDP, 1, '<Standard Format,1>') + ']');
        Observer.Observe('lenNeg1', '[' + Format(Rec.NoDP, -1, '<Standard Format,1>') + ']');
        Observer.Expect('len3', '[123]');
        Observer.Expect('lenNeg3', '[123]');
        Observer.Expect('len1', '[1]');
        Observer.Expect('lenNeg1', '[1]');
        Observer.Verify();
    end;

    [Test]
    procedure N_NoDP_S7()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.NoDP := 1234.5;
        Observer.Observe('len3', '[' + Format(Rec.NoDP, 3, '<Standard Format,9>') + ']');
        Observer.Observe('lenNeg3', '[' + Format(Rec.NoDP, -3, '<Standard Format,9>') + ']');
        Observer.Observe('len1', '[' + Format(Rec.NoDP, 1, '<Standard Format,9>') + ']');
        Observer.Observe('lenNeg1', '[' + Format(Rec.NoDP, -1, '<Standard Format,9>') + ']');
        Observer.Expect('len3', '[123]');
        Observer.Expect('lenNeg3', '[123]');
        Observer.Expect('len1', '[1]');
        Observer.Expect('lenNeg1', '[1]');
        Observer.Verify();
    end;

    [Test]
    procedure N_NoDP_S8()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.NoDP := 1234.5;
        Observer.Observe('len3', '[' + Format(Rec.NoDP, 3, '<Integer Thousand><Decimals,3>') + ']');
        Observer.Observe('lenNeg3', '[' + Format(Rec.NoDP, -3, '<Integer Thousand><Decimals,3>') + ']');
        Observer.Observe('len1', '[' + Format(Rec.NoDP, 1, '<Integer Thousand><Decimals,3>') + ']');
        Observer.Observe('lenNeg1', '[' + Format(Rec.NoDP, -1, '<Integer Thousand><Decimals,3>') + ']');
        Observer.Expect('len3', '[1,2]');
        Observer.Expect('lenNeg3', '[1,2]');
        Observer.Expect('len1', '[1]');
        Observer.Expect('lenNeg1', '[1]');
        Observer.Verify();
    end;

    [Test]
    procedure N_NoDP_S9()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.NoDP := 1234.5;
        Observer.Observe('len3', '[' + Format(Rec.NoDP, 3, '<Integer>.<Decimals>') + ']');
        Observer.Observe('lenNeg3', '[' + Format(Rec.NoDP, -3, '<Integer>.<Decimals>') + ']');
        Observer.Observe('len1', '[' + Format(Rec.NoDP, 1, '<Integer>.<Decimals>') + ']');
        Observer.Observe('lenNeg1', '[' + Format(Rec.NoDP, -1, '<Integer>.<Decimals>') + ']');
        Observer.Expect('len3', '[123]');
        Observer.Expect('lenNeg3', '[123]');
        Observer.Expect('len1', '[1]');
        Observer.Expect('lenNeg1', '[1]');
        Observer.Verify();
    end;

    [Test]
    procedure N_AF10_P2_Om()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF10_P2_DP := 1234.5;
        Observer.Observe('len3', '[' + Format(Rec.AF10_P2_DP, 3) + ']');
        Observer.Observe('lenNeg3', '[' + Format(Rec.AF10_P2_DP, -3) + ']');
        Observer.Observe('len1', '[' + Format(Rec.AF10_P2_DP, 1) + ']');
        Observer.Observe('lenNeg1', '[' + Format(Rec.AF10_P2_DP, -1) + ']');
        Observer.Expect('len3', '[1,2]');
        Observer.Expect('lenNeg3', '[1,2]');
        Observer.Expect('len1', '[1]');
        Observer.Expect('lenNeg1', '[1]');
        Observer.Verify();
    end;

    [Test]
    procedure N_AF10_P2_F0()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF10_P2_DP := 1234.5;
        Observer.Observe('len3', '[' + Format(Rec.AF10_P2_DP, 3, 0) + ']');
        Observer.Observe('lenNeg3', '[' + Format(Rec.AF10_P2_DP, -3, 0) + ']');
        Observer.Observe('len1', '[' + Format(Rec.AF10_P2_DP, 1, 0) + ']');
        Observer.Observe('lenNeg1', '[' + Format(Rec.AF10_P2_DP, -1, 0) + ']');
        Observer.Expect('len3', '[1,2]');
        Observer.Expect('lenNeg3', '[1,2]');
        Observer.Expect('len1', '[1]');
        Observer.Expect('lenNeg1', '[1]');
        Observer.Verify();
    end;

    [Test]
    procedure N_AF10_P2_F1()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF10_P2_DP := 1234.5;
        Observer.Observe('len3', '[' + Format(Rec.AF10_P2_DP, 3, 1) + ']');
        Observer.Observe('lenNeg3', '[' + Format(Rec.AF10_P2_DP, -3, 1) + ']');
        Observer.Observe('len1', '[' + Format(Rec.AF10_P2_DP, 1, 1) + ']');
        Observer.Observe('lenNeg1', '[' + Format(Rec.AF10_P2_DP, -1, 1) + ']');
        Observer.Expect('len3', '[123]');
        Observer.Expect('lenNeg3', '[123]');
        Observer.Expect('len1', '[1]');
        Observer.Expect('lenNeg1', '[1]');
        Observer.Verify();
    end;

    [Test]
    procedure N_AF10_P2_F2()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF10_P2_DP := 1234.5;
        Observer.Observe('len3', '[' + Format(Rec.AF10_P2_DP, 3, 2) + ']');
        Observer.Observe('lenNeg3', '[' + Format(Rec.AF10_P2_DP, -3, 2) + ']');
        Observer.Observe('len1', '[' + Format(Rec.AF10_P2_DP, 1, 2) + ']');
        Observer.Observe('lenNeg1', '[' + Format(Rec.AF10_P2_DP, -1, 2) + ']');
        Observer.Expect('len3', '[123]');
        Observer.Expect('lenNeg3', '[123]');
        Observer.Expect('len1', '[1]');
        Observer.Expect('lenNeg1', '[1]');
        Observer.Verify();
    end;

    [Test]
    procedure N_AF10_P2_F9()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF10_P2_DP := 1234.5;
        Observer.Observe('len3', '[' + Format(Rec.AF10_P2_DP, 3, 9) + ']');
        Observer.Observe('lenNeg3', '[' + Format(Rec.AF10_P2_DP, -3, 9) + ']');
        Observer.Observe('len1', '[' + Format(Rec.AF10_P2_DP, 1, 9) + ']');
        Observer.Observe('lenNeg1', '[' + Format(Rec.AF10_P2_DP, -1, 9) + ']');
        Observer.Expect('len3', '[123]');
        Observer.Expect('lenNeg3', '[123]');
        Observer.Expect('len1', '[1]');
        Observer.Expect('lenNeg1', '[1]');
        Observer.Verify();
    end;

    [Test]
    procedure N_AF10_P2_SP()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF10_P2_DP := 1234.5;
        Observer.Observe('len3', '[' + Format(Rec.AF10_P2_DP, 3, '<Precision,2:2><Standard Format,0>') + ']');
        Observer.Observe('lenNeg3', '[' + Format(Rec.AF10_P2_DP, -3, '<Precision,2:2><Standard Format,0>') + ']');
        Observer.Observe('len1', '[' + Format(Rec.AF10_P2_DP, 1, '<Precision,2:2><Standard Format,0>') + ']');
        Observer.Observe('lenNeg1', '[' + Format(Rec.AF10_P2_DP, -1, '<Precision,2:2><Standard Format,0>') + ']');
        Observer.Expect('len3', '[1,2]');
        Observer.Expect('lenNeg3', '[1,2]');
        Observer.Expect('len1', '[1]');
        Observer.Expect('lenNeg1', '[1]');
        Observer.Verify();
    end;

    [Test]
    procedure N_AF10_P2_S0()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF10_P2_DP := 1234.5;
        Observer.Observe('len3', '[' + Format(Rec.AF10_P2_DP, 3, '<Integer>') + ']');
        Observer.Observe('lenNeg3', '[' + Format(Rec.AF10_P2_DP, -3, '<Integer>') + ']');
        Observer.Observe('len1', '[' + Format(Rec.AF10_P2_DP, 1, '<Integer>') + ']');
        Observer.Observe('lenNeg1', '[' + Format(Rec.AF10_P2_DP, -1, '<Integer>') + ']');
        Observer.Expect('len3', '[123]');
        Observer.Expect('lenNeg3', '[123]');
        Observer.Expect('len1', '[1]');
        Observer.Expect('lenNeg1', '[1]');
        Observer.Verify();
    end;

    [Test]
    procedure N_AF10_P2_S1()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF10_P2_DP := 1234.5;
        Observer.Observe('len3', '[' + Format(Rec.AF10_P2_DP, 3, '<Integer Thousand>') + ']');
        Observer.Observe('lenNeg3', '[' + Format(Rec.AF10_P2_DP, -3, '<Integer Thousand>') + ']');
        Observer.Observe('len1', '[' + Format(Rec.AF10_P2_DP, 1, '<Integer Thousand>') + ']');
        Observer.Observe('lenNeg1', '[' + Format(Rec.AF10_P2_DP, -1, '<Integer Thousand>') + ']');
        Observer.Expect('len3', '[1,2]');
        Observer.Expect('lenNeg3', '[1,2]');
        Observer.Expect('len1', '[1]');
        Observer.Expect('lenNeg1', '[1]');
        Observer.Verify();
    end;

    [Test]
    procedure N_AF10_P2_S2()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF10_P2_DP := 1234.5;
        Observer.Observe('len3', '[' + Format(Rec.AF10_P2_DP, 3, '<Decimals>') + ']');
        Observer.Observe('lenNeg3', '[' + Format(Rec.AF10_P2_DP, -3, '<Decimals>') + ']');
        Observer.Observe('len1', '[' + Format(Rec.AF10_P2_DP, 1, '<Decimals>') + ']');
        Observer.Observe('lenNeg1', '[' + Format(Rec.AF10_P2_DP, -1, '<Decimals>') + ']');
        Observer.Expect('len3', '[.50]');
        Observer.Expect('lenNeg3', '[.50]');
        Observer.Expect('len1', '[.]');
        Observer.Expect('lenNeg1', '[.]');
        Observer.Verify();
    end;

    [Test]
    procedure N_AF10_P2_S3()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF10_P2_DP := 1234.5;
        Observer.Observe('len3', '[' + Format(Rec.AF10_P2_DP, 3, '<Integer><Decimals>') + ']');
        Observer.Observe('lenNeg3', '[' + Format(Rec.AF10_P2_DP, -3, '<Integer><Decimals>') + ']');
        Observer.Observe('len1', '[' + Format(Rec.AF10_P2_DP, 1, '<Integer><Decimals>') + ']');
        Observer.Observe('lenNeg1', '[' + Format(Rec.AF10_P2_DP, -1, '<Integer><Decimals>') + ']');
        Observer.Expect('len3', '[123]');
        Observer.Expect('lenNeg3', '[123]');
        Observer.Expect('len1', '[1]');
        Observer.Expect('lenNeg1', '[1]');
        Observer.Verify();
    end;

    [Test]
    procedure N_AF10_P2_S4()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF10_P2_DP := 1234.5;
        Observer.Observe('len3', '[' + Format(Rec.AF10_P2_DP, 3, '<Sign><Integer Thousand><Decimals>') + ']');
        Observer.Observe('lenNeg3', '[' + Format(Rec.AF10_P2_DP, -3, '<Sign><Integer Thousand><Decimals>') + ']');
        Observer.Observe('len1', '[' + Format(Rec.AF10_P2_DP, 1, '<Sign><Integer Thousand><Decimals>') + ']');
        Observer.Observe('lenNeg1', '[' + Format(Rec.AF10_P2_DP, -1, '<Sign><Integer Thousand><Decimals>') + ']');
        Observer.Expect('len3', '[1,2]');
        Observer.Expect('lenNeg3', '[1,2]');
        Observer.Expect('len1', '[1]');
        Observer.Expect('lenNeg1', '[1]');
        Observer.Verify();
    end;

    [Test]
    procedure N_AF10_P2_S5()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF10_P2_DP := 1234.5;
        Observer.Observe('len3', '[' + Format(Rec.AF10_P2_DP, 3, '<Standard Format,0>') + ']');
        Observer.Observe('lenNeg3', '[' + Format(Rec.AF10_P2_DP, -3, '<Standard Format,0>') + ']');
        Observer.Observe('len1', '[' + Format(Rec.AF10_P2_DP, 1, '<Standard Format,0>') + ']');
        Observer.Observe('lenNeg1', '[' + Format(Rec.AF10_P2_DP, -1, '<Standard Format,0>') + ']');
        Observer.Expect('len3', '[1,2]');
        Observer.Expect('lenNeg3', '[1,2]');
        Observer.Expect('len1', '[1]');
        Observer.Expect('lenNeg1', '[1]');
        Observer.Verify();
    end;

    [Test]
    procedure N_AF10_P2_S6()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF10_P2_DP := 1234.5;
        Observer.Observe('len3', '[' + Format(Rec.AF10_P2_DP, 3, '<Standard Format,1>') + ']');
        Observer.Observe('lenNeg3', '[' + Format(Rec.AF10_P2_DP, -3, '<Standard Format,1>') + ']');
        Observer.Observe('len1', '[' + Format(Rec.AF10_P2_DP, 1, '<Standard Format,1>') + ']');
        Observer.Observe('lenNeg1', '[' + Format(Rec.AF10_P2_DP, -1, '<Standard Format,1>') + ']');
        Observer.Expect('len3', '[123]');
        Observer.Expect('lenNeg3', '[123]');
        Observer.Expect('len1', '[1]');
        Observer.Expect('lenNeg1', '[1]');
        Observer.Verify();
    end;

    [Test]
    procedure N_AF10_P2_S7()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF10_P2_DP := 1234.5;
        Observer.Observe('len3', '[' + Format(Rec.AF10_P2_DP, 3, '<Standard Format,9>') + ']');
        Observer.Observe('lenNeg3', '[' + Format(Rec.AF10_P2_DP, -3, '<Standard Format,9>') + ']');
        Observer.Observe('len1', '[' + Format(Rec.AF10_P2_DP, 1, '<Standard Format,9>') + ']');
        Observer.Observe('lenNeg1', '[' + Format(Rec.AF10_P2_DP, -1, '<Standard Format,9>') + ']');
        Observer.Expect('len3', '[123]');
        Observer.Expect('lenNeg3', '[123]');
        Observer.Expect('len1', '[1]');
        Observer.Expect('lenNeg1', '[1]');
        Observer.Verify();
    end;

    [Test]
    procedure N_AF10_P2_S8()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF10_P2_DP := 1234.5;
        Observer.Observe('len3', '[' + Format(Rec.AF10_P2_DP, 3, '<Integer Thousand><Decimals,3>') + ']');
        Observer.Observe('lenNeg3', '[' + Format(Rec.AF10_P2_DP, -3, '<Integer Thousand><Decimals,3>') + ']');
        Observer.Observe('len1', '[' + Format(Rec.AF10_P2_DP, 1, '<Integer Thousand><Decimals,3>') + ']');
        Observer.Observe('lenNeg1', '[' + Format(Rec.AF10_P2_DP, -1, '<Integer Thousand><Decimals,3>') + ']');
        Observer.Expect('len3', '[1,2]');
        Observer.Expect('lenNeg3', '[1,2]');
        Observer.Expect('len1', '[1]');
        Observer.Expect('lenNeg1', '[1]');
        Observer.Verify();
    end;

    [Test]
    procedure N_AF10_P2_S9()
    var
        Rec: Record "LT DMR Fld Cells";
    begin
        Rec.AF10_P2_DP := 1234.5;
        Observer.Observe('len3', '[' + Format(Rec.AF10_P2_DP, 3, '<Integer>.<Decimals>') + ']');
        Observer.Observe('lenNeg3', '[' + Format(Rec.AF10_P2_DP, -3, '<Integer>.<Decimals>') + ']');
        Observer.Observe('len1', '[' + Format(Rec.AF10_P2_DP, 1, '<Integer>.<Decimals>') + ']');
        Observer.Observe('lenNeg1', '[' + Format(Rec.AF10_P2_DP, -1, '<Integer>.<Decimals>') + ']');
        Observer.Expect('len3', '[123]');
        Observer.Expect('lenNeg3', '[123]');
        Observer.Expect('len1', '[1]');
        Observer.Expect('lenNeg1', '[1]');
        Observer.Verify();
    end;

    var
        Observer: Codeunit "Probe Observer";
}
