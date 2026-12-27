// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-format-joker-integer-text-method
// Scope: in-scope
// Fixtures used: Assert (60021); own objects below
// Probe: measured on local BC 28.5 and 29.0 service tiers; every literal is what both produced. Other versions by the corpus CI matrix.
// Facts: <Comma,x> takes one character x, not < or >. It replaces the decimal point of the <Decimals> (or <Standard Format>) output
// directly before it; the last of two wins. Before the decimals, or after a literal, it writes and changes nothing.
// On a Time and a DateTime it also replaces the point of <Second dec.>, spelt in any case, also before a literal.
// Each string shows the values 0, 5, 1234.5, -1234.5, 1234567.891 and 0.005, joined by ~.
// BC versions: 27, 28, 29

codeunit 96488 "PKF Format Comma Element"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure Comma_CharXComma_SetsSeparator()
    begin
        Assert.AreEqual('0~5~1,234,5~-1,234,5~1,234,567,891~0,005', Dec('<Sign><Integer Thousand><Decimals><Comma,,>'), 'XComma');
    end;

    [Test]
    procedure Comma_CharXDot_SetsSeparator()
    begin
        Assert.AreEqual('0~5~1,234.5~-1,234.5~1,234,567.891~0.005', Dec('<Sign><Integer Thousand><Decimals><Comma,.>'), 'XDot');
    end;

    [Test]
    procedure Comma_CharXApos_SetsSeparator()
    begin
        Assert.AreEqual('0~5~1,234''5~-1,234''5~1,234,567''891~0''005', Dec('<Sign><Integer Thousand><Decimals><Comma,''>'), 'XApos');
    end;

    [Test]
    procedure Comma_CharXSpace_SetsSeparator()
    begin
        Assert.AreEqual('0~5~1,234 5~-1,234 5~1,234,567 891~0 005', Dec('<Sign><Integer Thousand><Decimals><Comma, >'), 'XSpace');
    end;

    [Test]
    procedure Comma_CharXLetter_SetsSeparator()
    begin
        Assert.AreEqual('0~5~1,234z5~-1,234z5~1,234,567z891~0z005', Dec('<Sign><Integer Thousand><Decimals><Comma,z>'), 'XLetter');
    end;

    [Test]
    procedure Comma_CharXTwo_Refused()
    begin
        Assert.AreEqual('err:InvalidFormatString~err:InvalidFormatString~err:InvalidFormatString~err:InvalidFormatString~err:InvalidFormatString~err:InvalidFormatString', Dec('<Sign><Integer Thousand><Decimals><Comma,ab>'), 'XTwo');
    end;

    [Test]
    procedure Comma_CharXEmpty_Refused()
    begin
        Assert.AreEqual('err:InvalidFormatString~err:InvalidFormatString~err:InvalidFormatString~err:InvalidFormatString~err:InvalidFormatString~err:InvalidFormatString', Dec('<Sign><Integer Thousand><Decimals><Comma,>'), 'XEmpty');
    end;

    [Test]
    procedure Comma_CharXSemi_SetsSeparator()
    begin
        Assert.AreEqual('0~5~1,234;5~-1,234;5~1,234,567;891~0;005', Dec('<Sign><Integer Thousand><Decimals><Comma,;>'), 'XSemi');
    end;

    [Test]
    procedure Comma_CharXLt_Refused()
    begin
        Assert.AreEqual('err:InvalidFormatString~err:InvalidFormatString~err:InvalidFormatString~err:InvalidFormatString~err:InvalidFormatString~err:InvalidFormatString', Dec('<Sign><Integer Thousand><Decimals><Comma,<>'), 'XLt');
    end;

    [Test]
    procedure Comma_CharXGt_Refused()
    begin
        Assert.AreEqual('err:InvalidFormatString~err:InvalidFormatString~err:InvalidFormatString~err:InvalidFormatString~err:InvalidFormatString~err:InvalidFormatString', Dec('<Sign><Integer Thousand><Decimals><Comma,>>'), 'XGt');
    end;

    [Test]
    procedure Comma_CharXDigit_SetsSeparator()
    begin
        Assert.AreEqual('0~5~1,23475~-1,23475~1,234,5677891~07005', Dec('<Sign><Integer Thousand><Decimals><Comma,7>'), 'XDigit');
    end;

    [Test]
    procedure Comma_CharXMinus_SetsSeparator()
    begin
        Assert.AreEqual('0~5~1,234-5~-1,234-5~1,234,567-891~0-005', Dec('<Sign><Integer Thousand><Decimals><Comma,->'), 'XMinus');
    end;

    [Test]
    procedure Comma_CharXPercent_SetsSeparator()
    begin
        Assert.AreEqual('0~5~1,234%5~-1,234%5~1,234,567%891~0%005', Dec('<Sign><Integer Thousand><Decimals><Comma,%>'), 'XPercent');
    end;

    [Test]
    procedure Comma_CharXNone_Refused()
    begin
        Assert.AreEqual('err:InvalidFormatString~err:InvalidFormatString~err:InvalidFormatString~err:InvalidFormatString~err:InvalidFormatString~err:InvalidFormatString', Dec('<Sign><Integer Thousand><Decimals><Comma>'), 'XNone');
    end;

    [Test]
    procedure NoComma_PointStays()
    begin
        Assert.AreEqual('0~5~1,234.5~-1,234.5~1,234,567.891~0.005', Dec('<Sign><Integer Thousand><Decimals>'), 'BaseNoComma');
    end;

    [Test]
    procedure Comma_BesideLiteralText_SetsSeparator()
    begin
        Assert.AreEqual('0~5~1,234.5~-1,234.5~1,234,567.891~0.005', Dec('<Comma,,><Sign><Integer Thousand><Decimals>'), 'PlaceFirstComma');
        Assert.AreEqual('0~5~1,234.5~-1,234.5~1,234,567.891~0.005', Dec('<Sign><Comma,,><Integer Thousand><Decimals>'), 'PlaceAftersignComma');
        Assert.AreEqual('0~5~1,234.5~-1,234.5~1,234,567.891~0.005', Dec('<Sign><Integer Thousand><Comma,,><Decimals>'), 'PlaceBeforedecComma');
        Assert.AreEqual('~~~~~', Dec('<Comma,,>'), 'PlaceAloneComma');
        Assert.AreEqual('0~5~1,234.5~-1,234.5~1,234,567.891~0.005', Dec('<Comma,z><Sign><Integer Thousand><Decimals>'), 'PlaceFirstZ');
        Assert.AreEqual('0~5~1,234.5~-1,234.5~1,234,567.891~0.005', Dec('<Sign><Comma,z><Integer Thousand><Decimals>'), 'PlaceAftersignZ');
        Assert.AreEqual('0~5~1,234.5~-1,234.5~1,234,567.891~0.005', Dec('<Sign><Integer Thousand><Comma,z><Decimals>'), 'PlaceBeforedecZ');
        Assert.AreEqual('~~~~~', Dec('<Comma,z>'), 'PlaceAloneZ');
        Assert.AreEqual('0 EUR~5 EUR~1,234,5 EUR~-1,234,5 EUR~1,234,567,891 EUR~0,005 EUR', Dec('<Sign><Integer Thousand><Decimals><Comma,,> EUR'), 'LiteralAfter');
        Assert.AreEqual('A 0~A 5~A 1,234,5~A -1,234,5~A 1,234,567,891~A 0,005', Dec('A <Sign><Integer Thousand><Decimals><Comma,,>'), 'LiteralBefore');
        Assert.AreEqual('0.~5.~1234.,5~1234.,5~1234567.,891~0.,005', Dec('<Integer>.<Decimals><Comma,,>'), 'LiteralDot');
    end;

    [Test]
    procedure Comma_Twice_LastOneWins()
    begin
        Assert.AreEqual('0~5~1,234,5~-1,234,5~1,234,567,891~0,005', Dec('<Sign><Integer Thousand><Decimals><Comma,;><Comma,,>'), 'TwiceSemiThenComma');
        Assert.AreEqual('0~5~1,234;5~-1,234;5~1,234,567;891~0;005', Dec('<Sign><Integer Thousand><Decimals><Comma,,><Comma,;>'), 'TwiceCommaThenSemi');
        Assert.AreEqual('0~5~1,234,5~-1,234,5~1,234,567,891~0,005', Dec('<Sign><Integer Thousand><Comma,;><Decimals><Comma,,>'), 'AroundSemiThenComma');
        Assert.AreEqual('0~5~1,234;5~-1,234;5~1,234,567;891~0;005', Dec('<Sign><Integer Thousand><Comma,,><Decimals><Comma,;>'), 'AroundCommaThenSemi');
        Assert.AreEqual('0~5~1,234,5~-1,234,5~1,234,567,891~0,005', Dec('<Comma,;><Sign><Integer Thousand><Decimals><Comma,,>'), 'FirstSemiEndComma');
    end;

    [Test]
    procedure Comma_AfterEachDecimals_SetsBoth()
    begin
        Assert.AreEqual('0~5~1234;5,5~1234;5,5~1234567;891,891~0;005,005', Dec('<Integer><Decimals><Comma,;><Decimals><Comma,,>'), 'TwoDecimalsTwoCommas');
    end;

    [Test]
    procedure Comma_AfterLiteral_PointStays()
    begin
        Assert.AreEqual('0 EUR~5 EUR~1,234.5 EUR~-1,234.5 EUR~1,234,567.891 EUR~0.005 EUR', Dec('<Sign><Integer Thousand><Decimals> EUR<Comma,,>'), 'LiteralBetween');
        Assert.AreEqual('0.5~5.5~1234.5~1234.5~1234567.5~0.5', Dec('<Integer>.5<Comma,,>'), 'LiteralPointOnly');
    end;

    [Test]
    procedure ThousandsChar_CommaAfterDecimals_SetsSeparator()
    begin
        Assert.AreEqual('0~5~1.234,5~-1.234,5~1.234.567,891~0,005', Dec('<Sign><Integer Thousand><1000Character,.><Decimals><Comma,,>'), 'DotThousandsCommaEnd');
        Assert.AreEqual('0~5~1,234,5~-1,234,5~1,234,567,891~0,005', Dec('<Sign><Integer Thousand><1000Character,,><Decimals><Comma,,>'), 'CommaThousandsCommaEnd');
        Assert.AreEqual('0~5~1 234,5~-1 234,5~1 234 567,891~0,005', Dec('<Sign><Integer Thousand><1000Character, ><Decimals><Comma,,>'), 'BlankThousandsCommaEnd');
        Assert.AreEqual('0~5~1,234,5~-1,234,5~1,234,567,891~0,005', Dec('<Sign><Integer Thousand><Decimals><Comma,,><1000Character,.>'), 'ThousandsAfterComma');
        Assert.AreEqual('0~5~1,234,5~-1,234,5~1,234,567,891~0,005', Dec('<Sign><1000Character,.><Integer Thousand><Decimals><Comma,,>'), 'ThousandsBeforeInteger');
        Assert.AreEqual('0~5~1.234,5~1.234,5~1.234.567,891~0,005', Dec('<Integer><1000Character,.><Decimals><Comma,,>'), 'ThousandsNoGroup');
    end;

    [Test]
    procedure ThousandsChar_CommaNotAfterDecimals_PointStays()
    begin
        Assert.AreEqual('0~5~1.234.5~-1.234.5~1.234.567.891~0.005', Dec('<Sign><Integer Thousand><1000Character,.><Comma,,><Decimals>'), 'DotThousandsCommaMid');
        Assert.AreEqual('0~5~1.234.5~-1.234.5~1.234.567.891~0.005', Dec('<Comma,,><Sign><Integer Thousand><1000Character,.><Decimals>'), 'DotThousandsCommaFirst');
        Assert.AreEqual('0~5~1.234.5~-1.234.5~1.234.567.891~0.005', Dec('<Sign><Integer Thousand><1000Character,.><Decimals>'), 'DotThousandsNoComma');
        Assert.AreEqual('0~5~1.234.5~-1.234.5~1.234.567.891~0.005', Dec('<Sign><Comma,,><Integer Thousand><1000Character,.><Decimals>'), 'DotThousandsCommaAfterSign');
        Assert.AreEqual('0~5~1.234.5~1.234.5~1.234.567.891~0.005', Dec('<Comma,,><Integer><1000Character,.><Decimals>'), 'NoGroupCommaFirst');
        Assert.AreEqual('0~5~1.234.5~-1.234.5~1.234.567.891~0.005', Dec('<Sign><Comma,,><Integer><1000Character,.><Decimals>'), 'NoGroupCommaAfterSign');
    end;

    [Test]
    procedure SecondDec_AnyCase_TakesTheElement()
    begin
        Assert.AreEqual('12:34:56,789~12:05:00', Times('<second dec.><Comma,,>'), 'TimeLower');
        Assert.AreEqual('12:34:56,789~12:05:00', Times('<SECOND DEC.><Comma,,>'), 'TimeUpper');
        Assert.AreEqual('12:34:56,789~12:05:00', Times('<Second dec.><Comma,,>'), 'TimeSpelt');
        Assert.AreEqual('12:34:56,789~12:05:00', Times('<second dec><Comma,,>'), 'TimeLowerNoDot');
        Assert.AreEqual(',789Z~Z', Fmt(123456.789T, '<second dec.><Comma,,>Z') + '~' + Fmt(120500T, '<second dec.><Comma,,>Z'), 'TimeBeforeLiteral');
        Assert.AreEqual('12:34:56,789~12:05:00', Stamps('<second dec.><Comma,,>'), 'DateTimeLower');
        Assert.AreEqual('12:34:56,789~12:05:00', Stamps('<SECOND DEC.><Comma,,>'), 'DateTimeUpper');
        Assert.AreEqual('12:34:56,789~12:05:00', Stamps('<Second dec.><Comma,,>'), 'DateTimeSpelt');
    end;

    local procedure Times(Last: Text): Text
    begin
        exit(Fmt(123456.789T, '<Hours24,2>:<Minutes,2>:<Seconds,2>' + Last) + '~' + Fmt(120500T, '<Hours24,2>:<Minutes,2>:<Seconds,2>' + Last));
    end;

    local procedure Stamps(Last: Text): Text
    begin
        exit(
          Fmt(CreateDateTime(20260315D, 123456.789T), '<Hours24,2>:<Minutes,2>:<Seconds,2>' + Last) + '~' +
          Fmt(CreateDateTime(20260315D, 120500T), '<Hours24,2>:<Minutes,2>:<Seconds,2>' + Last));
    end;

    [Test]
    procedure ThousandsChar_CommaDot_PointStays()
    begin
        Assert.AreEqual('0~5~1.234.5~-1.234.5~1.234.567.891~0.005', Dec('<Sign><Integer Thousand><1000Character,.><Decimals><Comma,.>'), 'DotThousandsDotEnd');
        Assert.AreEqual('0~5~1''234.5~-1''234.5~1''234''567.891~0.005', Dec('<Sign><Integer Thousand><1000Character,''><Decimals><Comma,.>'), 'QuoteThousandsDotEnd');
    end;

    [Test]
    procedure ThousandsChar_NoDecimals_NoChange()
    begin
        Assert.AreEqual('0~5~1.234~1.234~1.234.567~0', Dec('<Integer Thousand><1000Character,.><Comma,,>'), 'NoDecimalsElement');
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
