// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-format-joker-integer-text-method
// Scope: in-scope
// Fixtures used: Assert (60021); own objects below
// Probe: measured on local BC 28.5 and 29.0 service tiers; every literal is what both produced. Other versions by the corpus CI matrix.
// Facts: <Comma,x> takes one character x, not < or >. It replaces the decimal point of the <Decimals> (or <Standard Format>) output
// directly before it; the last of two wins. Before the decimals, or after a literal, it writes and changes nothing.
// Each string shows the values 0, 5, 1234.5, -1234.5, 1234567.891 and 0.005, joined by ~.
// BC versions: 27, 28, 29

codeunit 96489 "PKF Format Comma With"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure Comma_WithoutDecimals_NoChange()
    begin
        Assert.AreEqual('0~5~1234~1234~1234567~0', Dec('<Integer><Comma,,>'), 'OnlyInt');
        Assert.AreEqual('0~5~1,234~1,234~1,234,567~0', Dec('<Integer Thousand><Comma,,>'), 'OnlyIntth');
        Assert.AreEqual('         0~         5~      1234~      1234~   1234567~         0', Dec('<Integer,10><Comma,,>'), 'OnlyIntw');
        Assert.AreEqual('           0~           5~       1,234~       1,234~   1,234,567~           0', Dec('<Integer Thousand,12><Comma,,>'), 'OnlyIntthw');
        Assert.AreEqual('~~~-~~', Dec('<Sign><Comma,,>'), 'OnlySign');
    end;

    [Test]
    procedure Comma_AfterDecimalsAlone_SetsSeparator()
    begin
        Assert.AreEqual('~~,5~,5~,891~,005', Dec('<Decimals><Comma,,>'), 'OnlyDec');
        Assert.AreEqual('~~,5~,5~,891~,005', Dec('<Decimals,0><Comma,,>'), 'OnlyDec0');
        Assert.AreEqual(',~,~*~*~*~*', Dec('<Decimals,1><Comma,,>'), 'OnlyDec1');
        Assert.AreEqual(',00~,00~,50~,50~***~***', Dec('<Decimals,3><Comma,,>'), 'OnlyDec3');
        Assert.AreEqual(',0000~,0000~,5000~,5000~,8910~,0050', Dec('<Decimals,5><Comma,,>'), 'OnlyDec5');
    end;

    [Test]
    procedure Comma_AfterText_Refused()
    begin
        Assert.AreEqual('err:InvalidFormatString~err:InvalidFormatString~err:InvalidFormatString~err:InvalidFormatString~err:InvalidFormatString~err:InvalidFormatString', Dec('<Text><Comma,,>'), 'OnlyText');
    end;

    [Test]
    procedure Comma_AfterIntegerDecimals_SetsSeparator()
    begin
        Assert.AreEqual('0~5~1234,5~1234,5~1234567,891~0,005', Dec('<Integer><Decimals><Comma,,>'), 'IntDec');
        Assert.AreEqual('0~5~1234z5~1234z5~1234567z891~0z005', Dec('<Integer><Decimals><Comma,z>'), 'IntDecZ');
        Assert.AreEqual('0~5~1234.5~1234.5~1234567.891~0.005', Dec('<Integer><Decimals><Comma,.>'), 'IntDecDot');
        Assert.AreEqual('0,00~5,00~1234,50~1234,50~1234567***~0***', Dec('<Integer><Decimals,3><Comma,,>'), 'IntDec3');
        Assert.AreEqual('0,00~5,00~1,234,50~1,234,50~1,234,567***~0***', Dec('<Integer Thousand><Decimals,3><Comma,,>'), 'IntthDec3');
        Assert.AreEqual('0~5~1,234,5~1,234,5~1,234,567,891~0,005', Dec('<Integer Thousand><Decimals,0><Comma,,>'), 'IntthDec0');
    end;

    [Test]
    procedure Comma_BetweenIntegerAndDecimals_PointStays()
    begin
        Assert.AreEqual('0~5~1234.5~1234.5~1234567.891~0.005', Dec('<Integer><Comma,,><Decimals>'), 'IntCommaDec');
        Assert.AreEqual('0~5~1234.5~1234.5~1234567.891~0.005', Dec('<Integer><Comma,z><Decimals>'), 'IntZDec');
        Assert.AreEqual('0~5~1234.5~1234.5~1234567.891~0.005', Dec('<Integer><Comma,.><Decimals>'), 'IntDotDec');
        Assert.AreEqual('0.00~5.00~1234.50~1234.50~1234567***~0***', Dec('<Integer><Comma,,><Decimals,3>'), 'IntCommaDec3');
    end;

    [Test]
    procedure Comma_WithFillerCharacter_OnlyAfterDecimals()
    begin
        Assert.AreEqual('00000000,00~00000005,00~00001234,50~00001234,50~01234567***~00000000***', Dec('<Integer,8><Filler Character,0><Decimals,3><Comma,,>'), 'Filler');
        Assert.AreEqual('00000000.00~00000005.00~00001234.50~00001234.50~01234567***~00000000***', Dec('<Integer,8><Filler Character,0><Comma,,><Decimals,3>'), 'FillerBefore');
    end;

    [Test]
    procedure Comma_WithPrecision_Precision22()
    begin
        Assert.AreEqual('0,00~5,00~1,234,50~-1,234,50~1,234,567,89~0,01', Dec('<Precision,2:2><Sign><Integer Thousand><Decimals><Comma,,>'), 'P22End');
        Assert.AreEqual('0.00~5.00~1,234.50~-1,234.50~1,234,567.89~0.01', Dec('<Precision,2:2><Sign><Integer Thousand><Comma,,><Decimals>'), 'P22Mid');
    end;

    [Test]
    procedure Comma_WithPrecision_Precision01()
    begin
        Assert.AreEqual('0~5~1,234,5~-1,234,5~1,234,567,9~0', Dec('<Precision,0:1><Sign><Integer Thousand><Decimals><Comma,,>'), 'P01End');
        Assert.AreEqual('0~5~1,234.5~-1,234.5~1,234,567.9~0', Dec('<Precision,0:1><Sign><Integer Thousand><Comma,,><Decimals>'), 'P01Mid');
    end;

    [Test]
    procedure Comma_WithPrecision_Precision33()
    begin
        Assert.AreEqual('0,000~5,000~1,234,500~-1,234,500~1,234,567,891~0,005', Dec('<Precision,3:3><Sign><Integer Thousand><Decimals><Comma,,>'), 'P33End');
        Assert.AreEqual('0.000~5.000~1,234.500~-1,234.500~1,234,567.891~0.005', Dec('<Precision,3:3><Sign><Integer Thousand><Comma,,><Decimals>'), 'P33Mid');
    end;

    [Test]
    procedure Comma_WithPrecision_PrecisionAfterComma()
    begin
        Assert.AreEqual('0~5~1,234,5~-1,234,5~1,234,567,891~0,005', Dec('<Sign><Integer Thousand><Decimals><Comma,,><Precision,2:2>'), 'PAfterComma');
    end;

    [Test]
    procedure Comma_WithPrecision_CommaFirst()
    begin
        Assert.AreEqual('0.00~5.00~1,234.50~-1,234.50~1,234,567.89~0.01', Dec('<Comma,,><Precision,2:2><Sign><Integer Thousand><Decimals>'), 'PFirstComma');
    end;

    [Test]
    procedure StandardFormat0_CommaAfterSets_BeforeKeeps()
    begin
        Assert.AreEqual('0~5~1,234,5~-1,234,5~1,234,567,891~0,005', Dec('<Standard Format,0><Comma,,>'), 'Std0End');
        Assert.AreEqual('0~5~1,234z5~-1,234z5~1,234,567z891~0z005', Dec('<Standard Format,0><Comma,z>'), 'Std0Z');
        Assert.AreEqual('0~5~1,234.5~-1,234.5~1,234,567.891~0.005', Dec('<Comma,,><Standard Format,0>'), 'Std0First');
        Assert.AreEqual('0~5~1,234.5~-1,234.5~1,234,567.891~0.005', Dec('<Standard Format,0>'), 'Std0Plain');
        Assert.AreEqual('0,00~5,00~1,234,50~-1,234,50~1,234,567,89~0,01', Dec('<Precision,2:2><Standard Format,0><Comma,,>'), 'P22Std0');
    end;

    [Test]
    procedure StandardFormat1_CommaAfterSets_BeforeKeeps()
    begin
        Assert.AreEqual('0~5~1234,5~-1234,5~1234567,891~0,005', Dec('<Standard Format,1><Comma,,>'), 'Std1End');
        Assert.AreEqual('0~5~1234z5~-1234z5~1234567z891~0z005', Dec('<Standard Format,1><Comma,z>'), 'Std1Z');
        Assert.AreEqual('0~5~1234.5~-1234.5~1234567.891~0.005', Dec('<Comma,,><Standard Format,1>'), 'Std1First');
        Assert.AreEqual('0~5~1234.5~-1234.5~1234567.891~0.005', Dec('<Standard Format,1>'), 'Std1Plain');
        Assert.AreEqual('0,00~5,00~1234,50~-1234,50~1234567,89~0,01', Dec('<Precision,2:2><Standard Format,1><Comma,,>'), 'P22Std1');
    end;

    [Test]
    procedure StandardFormat2_CommaAfterSets_BeforeKeeps()
    begin
        Assert.AreEqual('0~5~1234,5~-1234,5~1234567,891~0,005', Dec('<Standard Format,2><Comma,,>'), 'Std2End');
        Assert.AreEqual('0~5~1234z5~-1234z5~1234567z891~0z005', Dec('<Standard Format,2><Comma,z>'), 'Std2Z');
        Assert.AreEqual('0~5~1234.5~-1234.5~1234567.891~0.005', Dec('<Comma,,><Standard Format,2>'), 'Std2First');
        Assert.AreEqual('0~5~1234.5~-1234.5~1234567.891~0.005', Dec('<Standard Format,2>'), 'Std2Plain');
        Assert.AreEqual('0,00~5,00~1234,50~-1234,50~1234567,89~0,01', Dec('<Precision,2:2><Standard Format,2><Comma,,>'), 'P22Std2');
    end;

    [Test]
    procedure StandardFormat9_CommaAfterSets_BeforeKeeps()
    begin
        Assert.AreEqual('0~5~1234,5~-1234,5~1234567,891~0,005', Dec('<Standard Format,9><Comma,,>'), 'Std9End');
        Assert.AreEqual('0~5~1234z5~-1234z5~1234567z891~0z005', Dec('<Standard Format,9><Comma,z>'), 'Std9Z');
        Assert.AreEqual('0~5~1234.5~-1234.5~1234567.891~0.005', Dec('<Comma,,><Standard Format,9>'), 'Std9First');
        Assert.AreEqual('0~5~1234.5~-1234.5~1234567.891~0.005', Dec('<Standard Format,9>'), 'Std9Plain');
        Assert.AreEqual('0,00~5,00~1234,50~-1234,50~1234567,89~0,01', Dec('<Precision,2:2><Standard Format,9><Comma,,>'), 'P22Std9');
    end;

    local procedure Dec(F: Text): Text
    begin
        exit(Fmt(D(0), F) + '~' + Fmt(D(5), F) + '~' + Fmt(D(1234.5), F) + '~' + Fmt(D(-1234.5), F) + '~' + Fmt(D(1234567.891), F) + '~' + Fmt(D(0.005), F));
    end;

    local procedure D(V: Decimal): Decimal
    begin
        exit(V);
    end;

    [TryFunction]
    local procedure TryFmt(V: Variant; F: Text; var R: Text)
    begin
        R := Format(V, 0, F);
    end;

    local procedure Fmt(V: Variant; F: Text): Text
    var
        R: Text;
    begin
        if TryFmt(V, F, R) then
            exit(R);
        exit('err:' + GetLastErrorCode());
    end;
}
