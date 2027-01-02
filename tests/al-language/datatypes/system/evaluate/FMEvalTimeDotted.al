// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-evaluate-method
// Scope: in-scope
// Fixtures used: Assert (60021)
// Probe: measured on local BC 28.5 and 29.0 service tiers; every literal is what both produced. Other versions by the corpus CI matrix.
// Facts: Evaluate of text into Time, session language 1033. Without a format number, hours, minutes and seconds take up to two digits
// each, and . - , ; : or a blank may separate them. A leading or trailing . fails. With format number 9 only the empty text reads.
// BC versions: 27, 28, 29

codeunit 96502 "PKF Evaluate Time Dotted"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure Dot_HoursMinutes_Reads()
    begin
        AssertRead('12.34', '12:34:00');
    end;

    [Test]
    procedure Dot_OneDigitHour_Reads()
    begin
        AssertRead('9.05', '09:05:00');
    end;

    [Test]
    procedure Dot_ZeroPaddedHour_Reads()
    begin
        AssertRead('09.05', '09:05:00');
    end;

    [Test]
    procedure Dot_LeadingBlank_Reads()
    begin
        AssertRead(' 9.05', '09:05:00');
    end;

    [Test]
    procedure Dot_Midnight_Reads()
    begin
        AssertRead('0.00', '00:00:00');
    end;

    [Test]
    procedure Dot_LastMinute_Reads()
    begin
        AssertRead('23.59', '23:59:00');
    end;

    [Test]
    procedure Dot_OneDigitMinute_Reads()
    begin
        AssertRead('12.3', '12:03:00');
    end;

    [Test]
    procedure Dot_ThreeDigitsAfter_ThirdIsSeconds()
    begin
        AssertRead('12.345', '12:34:05');
    end;

    [Test]
    procedure Dot_ThreeDigitsBefore_ThirdIsMinutes()
    begin
        AssertRead('012.34', '01:02:34');
    end;

    [Test]
    procedure Colon_Reads()
    begin
        AssertRead('12:34', '12:34:00');
    end;

    [Test]
    procedure Digits_Reads()
    begin
        AssertRead('1234', '12:34:00');
    end;

    [Test]
    procedure Dot_Seconds_Reads()
    begin
        AssertRead('12.34.56', '12:34:56');
    end;

    [Test]
    procedure Dash_Reads()
    begin
        AssertRead('12-34', '12:34:00');
    end;

    [Test]
    procedure Blank_Reads()
    begin
        AssertRead('12 34', '12:34:00');
    end;

    [Test]
    procedure Comma_Reads()
    begin
        AssertRead('12,34', '12:34:00');
    end;

    [Test]
    procedure Semicolon_Reads()
    begin
        AssertRead('12;34', '12:34:00');
    end;

    [Test]
    procedure Dot_PM_Reads()
    begin
        AssertRead('12.34 PM', '12:34:00');
    end;

    [Test]
    procedure Dot_Milliseconds_Reads()
    begin
        AssertRead('12.34.56.789', '12:34:56.789');
    end;

    [Test]
    procedure ColonAndDot_Reads()
    begin
        AssertRead('12:34.56', '12:34:56');
    end;

    [Test]
    procedure Dot_TrailingBlank_Reads()
    begin
        AssertRead('12.34 ', '12:34:00');
    end;

    [Test]
    procedure Empty_ReadsBlankTime()
    begin
        AssertRead('', '');
    end;

    [Test]
    procedure Dot_Hour24_Refused()
    begin
        AssertRefused('24.00', 0);
    end;

    [Test]
    procedure Dot_Minute60_Refused()
    begin
        AssertRefused('12.60', 0);
    end;

    [Test]
    procedure Dot_TrailingDot_Refused()
    begin
        AssertRefused('12.34.', 0);
    end;

    [Test]
    procedure Dot_LeadingDot_Refused()
    begin
        AssertRefused('.34', 0);
    end;

    [Test]
    procedure Dot_HourAndDot_Refused()
    begin
        AssertRefused('12.', 0);
    end;

    [Test]
    procedure Dot_Minus_Refused()
    begin
        AssertRefused('-1.05', 0);
    end;

    [Test]
    procedure FormattedMidnight_Reads()
    begin
        AssertFormatted(000000T, ' 0.00', '00:00:00');
    end;

    [Test]
    procedure FormattedMorning_Reads()
    begin
        AssertFormatted(090500T, ' 9.05', '09:05:00');
    end;

    [Test]
    procedure FormattedNoon_Reads()
    begin
        AssertFormatted(123456T, '12.34', '12:34:00');
    end;

    [Test]
    procedure FormattedLastMinute_Reads()
    begin
        AssertFormatted(235959T, '23.59', '23:59:00');
    end;

    [Test]
    procedure XmlFormat_DotTexts_Refused()
    begin
        AssertRefused('12.34', 9);
        AssertRefused('9.05', 9);
        AssertRefused('09.05', 9);
        AssertRefused(' 9.05', 9);
        AssertRefused('0.00', 9);
        AssertRefused('23.59', 9);
        AssertRefused('12.3', 9);
        AssertRefused('12.345', 9);
        AssertRefused('012.34', 9);
        AssertRefused('24.00', 9);
        AssertRefused('12.60', 9);
        AssertRefused('12.34.56', 9);
        AssertRefused('12.34.56.789', 9);
        AssertRefused('12.34.', 9);
        AssertRefused('.34', 9);
        AssertRefused('12.', 9);
        AssertRefused('-1.05', 9);
        AssertRefused('12.34 PM', 9);
        AssertRefused('12.34 ', 9);
    end;

    [Test]
    procedure XmlFormat_OtherSeparators_Refused()
    begin
        AssertRefused('12:34', 9);
        AssertRefused('1234', 9);
        AssertRefused('12-34', 9);
        AssertRefused('12 34', 9);
        AssertRefused('12,34', 9);
        AssertRefused('12;34', 9);
        AssertRefused('12:34.56', 9);
    end;

    [Test]
    procedure XmlFormat_FormattedHoursMinutes_Refused()
    begin
        AssertRefused(Format(000000T, 5, '<Hours24>.<Minutes,2>'), 9);
        AssertRefused(Format(090500T, 5, '<Hours24>.<Minutes,2>'), 9);
        AssertRefused(Format(123456T, 5, '<Hours24>.<Minutes,2>'), 9);
        AssertRefused(Format(235959T, 5, '<Hours24>.<Minutes,2>'), 9);
    end;

    [Test]
    procedure XmlFormat_Empty_ReadsBlankTime()
    var
        T: Time;
    begin
        T := 070809T;
        Assert.IsTrue(Evaluate(T, '', 9), 'Evaluate returns true');
        Assert.AreEqual('', Format(T, 0, 9), 'value');
    end;

    local procedure AssertFormatted(Source: Time; ExpectedText: Text; ExpectedValue: Text)
    var
        S: Text;
    begin
        S := Format(Source, 5, '<Hours24>.<Minutes,2>');
        Assert.AreEqual(ExpectedText, S, 'text');
        AssertRead(S, ExpectedValue);
    end;

    local procedure AssertRead(S: Text; Expected: Text)
    var
        T: Time;
    begin
        T := 070809T;
        Assert.IsTrue(Evaluate(T, S), 'Evaluate returns true');
        Assert.AreEqual(Expected, Format(T, 0, 9), 'value');
        T := 070809T;
        Assert.IsTrue(TryEval(S, 0, T), 'statement form raises nothing');
        Assert.AreEqual(Expected, Format(T, 0, 9), 'value of the statement form');
    end;

    local procedure AssertRefused(S: Text; FormatNumber: Integer)
    var
        T: Time;
    begin
        T := 070809T;
        if FormatNumber = 0 then
            Assert.IsFalse(Evaluate(T, S), 'Evaluate returns false for ' + S)
        else
            Assert.IsFalse(Evaluate(T, S, FormatNumber), 'Evaluate returns false for ' + S);
        Assert.AreEqual('07:08:09', Format(T, 0, 9), 'the variable keeps its value');
        Assert.IsFalse(TryEval(S, FormatNumber, T), 'statement form raises for ' + S);
        Assert.ExpectedError('The value "' + S + '" can''t be evaluated into type Time.');
    end;

    [TryFunction]
    local procedure TryEval(S: Text; FormatNumber: Integer; var T: Time)
    begin
        if FormatNumber = 0 then
            Evaluate(T, S)
        else
            Evaluate(T, S, FormatNumber);
    end;
}
