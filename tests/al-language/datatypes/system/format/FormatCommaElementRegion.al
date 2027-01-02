// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-formatregion-property
// Scope: in-scope
// Fixtures used: Assert (60021); own objects below
// Probe: measured on local BC 28.5; every literal is what it produced. Other versions by the corpus CI matrix.
// Facts: <Comma,x> under a report format region, on a table field, beside <Filler Character> and beside <Second dec.>.
// A region call sets CurrReport.FormatRegion in a report and formats there. The W, D, F and T groups show, joined by ~:
// W: -1234567, the same BigInteger, 0, 1234567. D: 1234.5, -1234.5, 0.0, 12.0, 1234567.891.
// F: the fields with DecimalPlaces 2:2, 0:5 and 2:5 (joined by |) for 1234.5, -1234.5, 0, 1234567.89123.
// T: the Time 12:34:56.789, the Time 12:05 and a DateTime on 2026-03-15 at 12:34:56.789.
// The groups of fr-CH are separated by a no-break space.
// BC versions: 27, 28, 29

table 96495 "PKF Comma Region Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; PK; Integer) { }
        field(2; D22; Decimal) { DecimalPlaces = 2 : 2; }
        field(3; D05; Decimal) { DecimalPlaces = 0 : 5; }
        field(4; D25; Decimal) { DecimalPlaces = 2 : 5; }
    }
    keys
    {
        key(PK; PK) { }
    }
}

codeunit 96495 "PKF Comma Region State"
{
    SingleInstance = true;

    var
        Spec: Text;
        Region: Text;
        Kind: Text;
        Out: Text;

    procedure Call(NewKind: Text; NewRegion: Text; NewSpec: Text): Text
    begin
        Kind := NewKind;
        Region := NewRegion;
        Spec := NewSpec;
        Out := '';
        if Region = '' then
            Compute()
        else
            Report.Run(Report::"PKF Comma Region", false);
        exit(Out);
    end;

    procedure ReportRegion(): Text
    begin
        exit(Region);
    end;

    procedure Compute()
    var
        Big: BigInteger;
    begin
        case Kind of
            'W':
                begin
                    Big := -1234567;
                    Out := Fmt(-1234567) + '~' + Fmt(Big) + '~' + Fmt(0) + '~' + Fmt(1234567);
                end;
            'D':
                Out := Fmt(1234.5) + '~' + Fmt(-1234.5) + '~' + Fmt(0.0) + '~' + Fmt(12.0) + '~' + Fmt(1234567.891);
            'F':
                Out := Fields(1234.5) + '~' + Fields(-1234.5) + '~' + Fields(0) + '~' + Fields(1234567.89123);
            'T':
                Out := Fmt(123456.789T) + '~' + Fmt(120500T) + '~' + Fmt(CreateDateTime(20260315D, 123456.789T));
        end;
    end;

    local procedure Fields(V: Decimal): Text
    var
        Row: Record "PKF Comma Region Row";
        A: Text;
        B: Text;
        C: Text;
    begin
        Row.D22 := V;
        Row.D05 := V;
        Row.D25 := V;
        if not TryFields(Row, A, B, C) then
            exit('err:' + GetLastErrorCode());
        exit(A + '|' + B + '|' + C);
    end;

    [TryFunction]
    local procedure TryFields(Row: Record "PKF Comma Region Row"; var A: Text; var B: Text; var C: Text)
    begin
        A := Format(Row.D22, 0, Spec);
        B := Format(Row.D05, 0, Spec);
        C := Format(Row.D25, 0, Spec);
    end;

    local procedure Fmt(V: Variant): Text
    var
        Result: Text;
    begin
        if not TryFmt(V, Result) then
            exit('err:' + GetLastErrorCode());
        exit(Result);
    end;

    [TryFunction]
    local procedure TryFmt(V: Variant; var Result: Text)
    begin
        Result := Format(V, 0, Spec);
    end;
}

report 96495 "PKF Comma Region"
{
    UseRequestPage = false;
    ProcessingOnly = true;

    trigger OnPreReport()
    var
        State: Codeunit "PKF Comma Region State";
    begin
        CurrReport.FormatRegion := State.ReportRegion();
        State.Compute();
    end;
}

codeunit 96496 "PKF Format Comma Region"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        State: Codeunit "PKF Comma Region State";

    [Test]
    procedure W01_Integer_PrecisionStandardSemicolon()
    begin
        Assert.AreEqual('-1234567~-1234567~0~1234567', State.Call('W', '', '<Precision,1:1><Standard Format,0><Comma,;>'), 'W01');
    end;

    [Test]
    procedure W02_Integer_PrecisionStandardSemicolon_DE()
    begin
        Assert.AreEqual('-1234567~-1234567~0~1234567', State.Call('W', 'de-DE', '<Precision,1:1><Standard Format,0><Comma,;>'), 'W02');
    end;

    [Test]
    procedure W03_Integer_PrecisionStandardSemicolon_CH()
    begin
        Assert.AreEqual('-1234567~-1234567~0~1234567', State.Call('W', 'fr-CH', '<Precision,1:1><Standard Format,0><Comma,;>'), 'W03');
    end;

    [Test]
    procedure W04_Integer_PrecisionStandardComma()
    begin
        Assert.AreEqual('-1234567~-1234567~0~1234567', State.Call('W', '', '<Precision,1:1><Standard Format,0><Comma,,>'), 'W04');
    end;

    [Test]
    procedure W05_Integer_PrecisionStandardComma_CH()
    begin
        Assert.AreEqual('-1234567~-1234567~0~1234567', State.Call('W', 'fr-CH', '<Precision,1:1><Standard Format,0><Comma,,>'), 'W05');
    end;

    [Test]
    procedure W06_Integer_ThousandSemicolon_CH()
    begin
        Assert.AreEqual(NoBreak('-1_234_567~-1_234_567~0~1_234_567'), State.Call('W', 'fr-CH', '<Sign><Integer Thousand><Comma,;>'), 'W06');
    end;

    local procedure NoBreak(Expected: Text): Text
    var
        Space: Char;
    begin
        Space := 160;
        exit(Expected.Replace('_', Format(Space)));
    end;

    [Test]
    procedure D01_PointBeforeDecimals()
    begin
        Assert.AreEqual('1234.5~1234.5~0~12~1234567.891', State.Call('D', '', '<Integer><Comma,.><Decimals>'), 'D01');
    end;

    [Test]
    procedure D02_PointBeforeDecimals_DE()
    begin
        Assert.AreEqual('1234,5~1234,5~0~12~1234567,891', State.Call('D', 'de-DE', '<Integer><Comma,.><Decimals>'), 'D02');
    end;

    [Test]
    procedure D03_PointBeforeDecimals_CH()
    begin
        Assert.AreEqual('1234,5~1234,5~0~12~1234567,891', State.Call('D', 'fr-CH', '<Integer><Comma,.><Decimals>'), 'D03');
    end;

    [Test]
    procedure D04_SemicolonBeforeDecimals_DE()
    begin
        Assert.AreEqual('1234,5~1234,5~0~12~1234567,891', State.Call('D', 'de-DE', '<Integer><Comma,;><Decimals>'), 'D04');
    end;

    [Test]
    procedure D05_PointFirstWithPrecision_DE()
    begin
        Assert.AreEqual('1234,5~-1234,5~0~12~1234567,891', State.Call('D', 'de-DE', '<Comma,.><Precision,0:3><Sign><Integer><Decimals>'), 'D05');
    end;

    [Test]
    procedure D06_PointFirstWithPrecision_CH()
    begin
        Assert.AreEqual('1234,5~-1234,5~0~12~1234567,891', State.Call('D', 'fr-CH', '<Comma,.><Precision,0:3><Sign><Integer><Decimals>'), 'D06');
    end;

    [Test]
    procedure D07_PointLast_DE()
    begin
        Assert.AreEqual('1234.5~-1234.5~0~12~1234567.891', State.Call('D', 'de-DE', '<Sign><Integer><Decimals><Comma,.>'), 'D07');
    end;

    [Test]
    procedure D08_PointLast_CH()
    begin
        Assert.AreEqual('1234.5~-1234.5~0~12~1234567.891', State.Call('D', 'fr-CH', '<Sign><Integer><Decimals><Comma,.>'), 'D08');
    end;

    [Test]
    procedure D09_ThousandSemicolon_DE()
    begin
        Assert.AreEqual('1.234;5~-1.234;5~0~12~1.234.567;891', State.Call('D', 'de-DE', '<Sign><Integer Thousand><Decimals><Comma,;>'), 'D09');
    end;

    [Test]
    procedure D10_ThousandSemicolon_CH()
    begin
        Assert.AreEqual(NoBreak('1_234;5~-1_234;5~0~12~1_234_567;891'), State.Call('D', 'fr-CH', '<Sign><Integer Thousand><Decimals><Comma,;>'), 'D10');
    end;

    [Test]
    procedure D11_PrecisionPointLast_DE()
    begin
        Assert.AreEqual('1234.50~-1234.50~0.00~12.00~1234567.891', State.Call('D', 'de-DE', '<Precision,2:3><Sign><Integer><Decimals><Comma,.>'), 'D11');
    end;

    [Test]
    procedure D12_PrecisionSemicolonLast_DE()
    begin
        Assert.AreEqual('1234;50~-1234;50~0;00~12;00~1234567;891', State.Call('D', 'de-DE', '<Precision,2:3><Sign><Integer><Decimals><Comma,;>'), 'D12');
    end;

    [Test]
    procedure D13_PrecisionStandardSemicolon_DE()
    begin
        Assert.AreEqual('1.234;5~-1.234;5~0;0~12;0~1.234.567;9', State.Call('D', 'de-DE', '<Precision,1:1><Standard Format,0><Comma,;>'), 'D13');
    end;

    [Test]
    procedure D14_PrecisionStandardPoint_DE()
    begin
        Assert.AreEqual('1.234.5~-1.234.5~0.0~12.0~1.234.567.9', State.Call('D', 'de-DE', '<Precision,1:1><Standard Format,0><Comma,.>'), 'D14');
    end;

    [Test]
    procedure D15_Standard0Semicolon_DE()
    begin
        Assert.AreEqual('1.234;5~-1.234;5~0~12~1.234.567;891', State.Call('D', 'de-DE', '<Standard Format,0><Comma,;>'), 'D15');
    end;

    [Test]
    procedure D16_Standard2Semicolon_DE()
    begin
        Assert.AreEqual('1234;5~-1234;5~0~12~1234567;891', State.Call('D', 'de-DE', '<Standard Format,2><Comma,;>'), 'D16');
    end;

    [Test]
    procedure D17_ThousandSemicolonWithText_DE()
    begin
        Assert.AreEqual('1.234;5 EUR~-1.234;5 EUR~0 EUR~12 EUR~1.234.567;891 EUR', State.Call('D', 'de-DE', '<Sign><Integer Thousand><Decimals><Comma,;> EUR'), 'D17');
    end;

    [Test]
    procedure D18_TwoElements_DE()
    begin
        Assert.AreEqual('1234;5.5~1234;5.5~0~12~1234567;891.891', State.Call('D', 'de-DE', '<Integer><Decimals><Comma,;><Decimals><Comma,.>'), 'D18');
    end;

    [Test]
    procedure D19_ThousandCharacterComma_DE()
    begin
        Assert.AreEqual('1.234,5~-1.234,5~0~12~1.234.567,891', State.Call('D', 'de-DE', '<Sign><Integer Thousand><1000Character,.><Decimals><Comma,,>'), 'D19');
    end;

    [Test]
    procedure D20_PrecisionStandardSemicolon()
    begin
        Assert.AreEqual('1,234;5~-1,234;5~0;0~12;0~1,234,567;9', State.Call('D', '', '<Precision,1:1><Standard Format,0><Comma,;>'), 'D20');
    end;

    [Test]
    procedure D21_FillerCharacter()
    begin
        Assert.AreEqual('**1234,5~**1234,5~*****0~****12~******,891', State.Call('D', '', '<Integer,6><Filler Character,*><Decimals><Comma,,>'), 'D21');
    end;

    [Test]
    procedure F01_Field_PointBeforeDecimals()
    begin
        Assert.AreEqual('1234.50|1234.5|1234.50~1234.50|1234.5|1234.50~0.00|0|0.00~1234567.89|1234567.89123|1234567.89123', State.Call('F', '', '<Integer><Comma,.><Decimals>'), 'F01');
    end;

    [Test]
    procedure F02_Field_PointBeforeDecimals_DE()
    begin
        Assert.AreEqual('1234,50|1234,5|1234,50~1234,50|1234,5|1234,50~0,00|0|0,00~1234567,89|1234567,89123|1234567,89123', State.Call('F', 'de-DE', '<Integer><Comma,.><Decimals>'), 'F02');
    end;

    [Test]
    procedure F03_Field_PointFirstWithPrecision()
    begin
        Assert.AreEqual('1234.5|1234.5|1234.5~-1234.5|-1234.5|-1234.5~0|0|0~1234567.891|1234567.891|1234567.891', State.Call('F', '', '<Comma,.><Precision,0:3><Sign><Integer><Decimals>'), 'F03');
    end;

    [Test]
    procedure F04_Field_SemicolonLast()
    begin
        Assert.AreEqual('1234;50|1234;5|1234;50~-1234;50|-1234;5|-1234;50~0;00|0|0;00~1234567;89|1234567;89123|1234567;89123', State.Call('F', '', '<Sign><Integer><Decimals><Comma,;>'), 'F04');
    end;

    [Test]
    procedure F05_Field_SemicolonLast_DE()
    begin
        Assert.AreEqual('1234;50|1234;5|1234;50~-1234;50|-1234;5|-1234;50~0;00|0|0;00~1234567;89|1234567;89123|1234567;89123', State.Call('F', 'de-DE', '<Sign><Integer><Decimals><Comma,;>'), 'F05');
    end;

    [Test]
    procedure F06_Field_ThousandComma()
    begin
        Assert.AreEqual('1,234,50|1,234,5|1,234,50~-1,234,50|-1,234,5|-1,234,50~0,00|0|0,00~1,234,567,89|1,234,567,89123|1,234,567,89123', State.Call('F', '', '<Sign><Integer Thousand><Decimals><Comma,,>'), 'F06');
    end;

    [Test]
    procedure F07_Field_ThousandPoint_DE()
    begin
        Assert.AreEqual('1.234.50|1.234.5|1.234.50~-1.234.50|-1.234.5|-1.234.50~0.00|0|0.00~1.234.567.89|1.234.567.89123|1.234.567.89123', State.Call('F', 'de-DE', '<Sign><Integer Thousand><Decimals><Comma,.>'), 'F07');
    end;

    [Test]
    procedure F08_Field_PrecisionSemicolon()
    begin
        Assert.AreEqual('1234;50|1234;50|1234;50~-1234;50|-1234;50|-1234;50~0;00|0;00|0;00~1234567;891|1234567;891|1234567;891', State.Call('F', '', '<Precision,2:3><Sign><Integer><Decimals><Comma,;>'), 'F08');
    end;

    [Test]
    procedure F09_Field_PrecisionSemicolon_DE()
    begin
        Assert.AreEqual('1234;50|1234;50|1234;50~-1234;50|-1234;50|-1234;50~0;00|0;00|0;00~1234567;891|1234567;891|1234567;891', State.Call('F', 'de-DE', '<Precision,2:3><Sign><Integer><Decimals><Comma,;>'), 'F09');
    end;

    [Test]
    procedure F10_Field_PrecisionStandardSemicolon()
    begin
        Assert.AreEqual('1,234;5|1,234;5|1,234;5~-1,234;5|-1,234;5|-1,234;5~0;0|0;0|0;0~1,234,567;9|1,234,567;9|1,234,567;9', State.Call('F', '', '<Precision,1:1><Standard Format,0><Comma,;>'), 'F10');
    end;

    [Test]
    procedure F11_Field_Standard0Semicolon()
    begin
        Assert.AreEqual('1,234;50|1,234;5|1,234;50~-1,234;50|-1,234;5|-1,234;50~0;00|0|0;00~1,234,567;89|1,234,567;89123|1,234,567;89123', State.Call('F', '', '<Standard Format,0><Comma,;>'), 'F11');
    end;

    [Test]
    procedure F12_Field_Standard2Comma()
    begin
        Assert.AreEqual('1234,50|1234,5|1234,50~-1234,50|-1234,5|-1234,50~0,00|0|0,00~1234567,89|1234567,89123|1234567,89123', State.Call('F', '', '<Standard Format,2><Comma,,>'), 'F12');
    end;

    [Test]
    procedure F13_Field_ThousandSemicolonWithText()
    begin
        Assert.AreEqual('1,234;50 EUR|1,234;5 EUR|1,234;50 EUR~-1,234;50 EUR|-1,234;5 EUR|-1,234;50 EUR~0;00 EUR|0 EUR|0;00 EUR~1,234,567;89 EUR|1,234,567;89123 EUR|1,234,567;89123 EUR', State.Call('F', '', '<Sign><Integer Thousand><Decimals><Comma,;> EUR'), 'F13');
    end;

    [Test]
    procedure F14_Field_TwoElements()
    begin
        Assert.AreEqual('1234;50,50|1234;5,5|1234;50,50~1234;50,50|1234;5,5|1234;50,50~0;00,00|0|0;00,00~1234567;89,89|1234567;89123,89123|1234567;89123,89123', State.Call('F', '', '<Integer><Decimals><Comma,;><Decimals><Comma,,>'), 'F14');
    end;

    [Test]
    procedure F15_Field_ThousandCharacterComma()
    begin
        Assert.AreEqual('1.234,50|1.234,5|1.234,50~-1.234,50|-1.234,5|-1.234,50~0,00|0|0,00~1.234.567,89|1.234.567,89123|1.234.567,89123', State.Call('F', '', '<Sign><Integer Thousand><1000Character,.><Decimals><Comma,,>'), 'F15');
    end;

    [Test]
    procedure F16_Field_FillerCharacter()
    begin
        Assert.AreEqual('**1234,50|**1234,5|**1234,50~**1234,50|**1234,5|**1234,50~*****0,00|*****0|*****0,00~******,89|******,89123|******,89123', State.Call('F', '', '<Integer,6><Filler Character,*><Decimals><Comma,,>'), 'F16');
    end;

    [Test]
    procedure T01_SecondDecHours()
    begin
        Assert.AreEqual(',78912.789~12~,78912.789', State.Call('T', '', '<second dec.><Comma,,><Hours><second dec.>'), 'T01');
    end;

    [Test]
    procedure T02_SecondDecHoursTwoElements()
    begin
        Assert.AreEqual(',78912;789~12~,78912;789', State.Call('T', '', '<second dec.><Comma,,><Hours><second dec.><Comma,;>'), 'T02');
    end;

    [Test]
    procedure T03_SecondDecCommaSeconds_DE()
    begin
        Assert.AreEqual(',789:56~:00~,789:56', State.Call('T', 'de-DE', '<Second dec.><Comma,,>:<Seconds,2>'), 'T03');
    end;

    [Test]
    procedure T04_SecondDecSemicolon_DE()
    begin
        Assert.AreEqual(';789~~;789', State.Call('T', 'de-DE', '<second dec.><Comma,;>'), 'T04');
    end;

    [Test]
    procedure T05_SecondDecPoint_DE()
    begin
        Assert.AreEqual('.789~~.789', State.Call('T', 'de-DE', '<Second dec.><Comma,.>'), 'T05');
    end;

    [Test]
    procedure T06_SecondDecSeconds_DE()
    begin
        Assert.AreEqual(',789:56~:00~,789:56', State.Call('T', 'de-DE', '<Second dec.>:<Seconds,2>'), 'T06');
    end;
}
