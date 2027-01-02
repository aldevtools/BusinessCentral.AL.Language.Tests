// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-evaluate-method
// Scope: in-scope
// Fixtures used: Assert (60021)
// Probe: every literal is what a local BC 28.5 service tier returned. Other versions by the corpus CI matrix.
// Facts: Evaluate of a clock text into Time, and of the same text after '06/15/25 ' into DateTime, session language 1033.
// Hours, minutes and seconds take up to two digits each, then up to three digits of a second fraction. A field ends after its
// last digit or at one of . - , ; : or a blank. AM, PM, A or P may follow in any casing, with or without blanks; with it the hour
// is 0 to 12. GlobalLanguage does not change what is read. A clock text alone into DateTime is not read as a time.
// BC versions: 27, 28, 29

codeunit 96544 "PKF Evaluate Time Forms"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure PointForms_TimeAndDateTimeReadTheSame()
    begin
        AssertRead('12.34', '12:34:00');
        AssertRead('9.05', '09:05:00');
        AssertRead('09.05', '09:05:00');
        AssertRead(' 9.05', '09:05:00');
        AssertRead('0.00', '00:00:00');
        AssertRead('23.59', '23:59:00');
        AssertRead('12.3', '12:03:00');
        AssertRead('12.345', '12:34:05');
        AssertRead('012.34', '01:02:34');
        AssertRead('12.34 ', '12:34:00');
        AssertRead('12.34 PM', '12:34:00');
        AssertRead('12:34', '12:34:00');
        AssertRead('1234', '12:34:00');
        AssertRead('123456', '12:34:56');
        AssertRead('9', '09:00:00');
        AssertRead('23', '23:00:00');
        AssertRead('12.34.56', '12:34:56');
        AssertRead('12.34.56.789', '12:34:56.789');
        AssertRead('12:34.56', '12:34:56');
        AssertRead('12:34:56.789', '12:34:56.789');
        AssertRead('12.34.56 PM', '12:34:56');
        AssertRead('12:34 PM', '12:34:00');
    end;

    [Test]
    procedure PointForms_Refused()
    begin
        AssertRefused('24.00');
        AssertRefused('12.60');
        AssertRefused('12.34.');
        AssertRefused('.34');
        AssertRefused('12.');
        AssertRefused('-1.05');
        AssertRefused('24');
    end;

    [Test]
    procedure DigitCounts_Read()
    begin
        AssertRead('123.4', '12:03:04');
        AssertRead('123.45', '12:03:45');
        AssertRead('123.59', '12:03:59');
        AssertRead('1234.5', '12:34:05');
        AssertRead('1234.56', '12:34:56');
        AssertRead('0134.5', '01:34:05');
        AssertRead('12345.6', '12:34:05.6');
        AssertRead('12345.12', '12:34:05.12');
        AssertRead('123456.7', '12:34:56.7');
        AssertRead('123456.12', '12:34:56.12');
        AssertRead('123-4', '12:03:04');
        AssertRead('1234-56', '12:34:56');
        AssertRead('123:4', '12:03:04');
        AssertRead('1234:56', '12:34:56');
        AssertRead('123 4', '12:03:04');
        AssertRead('1234 56', '12:34:56');
        AssertRead('123;4', '12:03:04');
        AssertRead('1234;56', '12:34:56');
        AssertRead('123,4', '12:03:04');
        AssertRead('1234,56', '12:34:56');
        AssertRead('012-34', '01:02:34');
        AssertRead('012 34', '01:02:34');
        AssertRead('012:34', '01:02:34');
        AssertRead('012;34', '01:02:34');
        AssertRead('012,34', '01:02:34');
        AssertRead('000.00', '00:00:00');
        AssertRead('126.0', '12:06:00');
        AssertRead('1.234', '01:23:04');
        AssertRead('9.234', '09:23:04');
        AssertRead('12.3456', '12:34:56');
        AssertRead('1.2345', '01:23:45');
        AssertRead('1.23456', '01:23:45.6');
        AssertRead('12.34567', '12:34:56.7');
        AssertRead('12.345678', '12:34:56.78');
        AssertRead('12.000', '12:00:00');
        AssertRead('23.595', '23:59:05');
        AssertRead('12-345', '12:34:05');
        AssertRead('12 345', '12:34:05');
        AssertRead('12;345', '12:34:05');
        AssertRead('12:345', '12:34:05');
        AssertRead('12,345', '12:34:05');
        AssertRead('12-3456', '12:34:56');
        AssertRead('12 3456', '12:34:56');
        AssertRead('12:3456', '12:34:56');
        AssertRead('12,3456', '12:34:56');
        AssertRead('12.34.5', '12:34:05');
        AssertRead('12.3.45', '12:03:45');
        AssertRead('12.34.567', '12:34:56.7');
        AssertRead('12.345.6', '12:34:05.6');
        AssertRead('012.34.5', '01:02:34.5');
        AssertRead('1.234.5', '01:23:04.5');
        AssertRead('12.3456.7', '12:34:56.7');
        AssertRead('123.4.5', '12:03:04.5');
        AssertRead('123.4,5', '12:03:04.5');
    end;

    [Test]
    procedure DigitCounts_Refused()
    begin
        AssertRefused('0090.5');
        AssertRefused('1234567.8');
        AssertRefused('240.00');
        AssertRefused('2400.00');
        AssertRefused('12.999');
        AssertRefused('12.605');
    end;

    [Test]
    procedure EverySeparator()
    var
        Separators: Text;
        S: Text[1];
        i: Integer;
    begin
        Separators := '.-;: ,';
        for i := 1 to StrLen(Separators) do begin
            S := CopyStr(Separators, i, 1);
            AssertRead('9' + S + '5', '09:05:00');
            AssertRead('12' + S + '5', '12:05:00');
            AssertRead('9' + S + '05', '09:05:00');
            AssertRead('9' + S + '5' + S + '6', '09:05:06');
            AssertRead('12' + S + '34' + S + '56', '12:34:56');
            AssertRead('9' + S + '5' + S + '6' + S + '789', '09:05:06.789');
            AssertRead('9' + S + '5' + S + '6.789', '09:05:06.789');
            AssertRefused('24' + S + '00');
            AssertRefused('12' + S + '60');
            AssertRefused('12' + S + '34' + S + '60');
            AssertRefused(S + '34');
            if S <> ' ' then begin
                AssertRefused('12' + S);
                AssertRefused('12' + S + '34' + S);
            end;
        end;
    end;

    [Test]
    procedure MixedAndRepeatedSeparators()
    begin
        AssertRead('12 ', '12:00:00');
        AssertRead('12 34 ', '12:34:00');
        AssertRead('9.5.6.7', '09:05:06.7');
        AssertRead('9.5.6.78', '09:05:06.78');
        AssertRefused('9.5.6.7890');
        AssertRead('9.05.06.789', '09:05:06.789');
        AssertRead('12.34:56', '12:34:56');
        AssertRead('12.34-56', '12:34:56');
        AssertRead('12-34.56', '12:34:56');
        AssertRead('12 34.56', '12:34:56');
        AssertRead('12.34 56', '12:34:56');
        AssertRead('012:34.5', '01:02:34.5');
        AssertRead('12.34.56:789', '12:34:56.789');
        AssertRead('12:34:56:789', '12:34:56.789');
        AssertRead('12:34:56,789', '12:34:56.789');
        AssertRefused('12.34,789');
        AssertRead('12..34', '12:34:00');
        AssertRead('12  34', '12:34:00');
        AssertRead('12. 34', '12:34:00');
    end;

    [Test]
    procedure PM_AM_Hours_AfterPointAndColon()
    begin
        AssertHour('0', '12', '00');
        AssertHour('1', '13', '01');
        AssertHour('9', '21', '09');
        AssertHour('11', '23', '11');
        AssertHour('12', '12', '00');
    end;

    [Test]
    procedure PM_AM_HourAbove12_Refused()
    begin
        AssertHourRefused('13');
        AssertHourRefused('23');
        AssertRefused('24.00 PM');
        AssertRefused('9.60 PM');
        AssertRefused('24:00 PM');
        AssertRefused('9:60 PM');
    end;

    [Test]
    procedure PM_AM_SuffixSpellings()
    begin
        AssertSuffixes('.');
        AssertSuffixes(':');
    end;

    [Test]
    procedure PM_AfterOtherForms()
    begin
        AssertRead('9-05 PM', '21:05:00');
        AssertRead('9 05 PM', '21:05:00');
        AssertRead('9;05 PM', '21:05:00');
        AssertRead('9,05 PM', '21:05:00');
        AssertRead('012.34 PM', '13:02:34');
        AssertRead('12.345 PM', '12:34:05');
        AssertRead('12:34.56 PM', '12:34:56');
        AssertRead('9:05.06 PM', '21:05:06');
        AssertRead('9.05.06.789 PM', '21:05:06.789');
        AssertRead('9 PM', '21:00:00');
        AssertRefused('9. PM');
        AssertRefused('.34 PM');
        AssertRefused('905 PM');
        AssertRefused('PM 9.05');
    end;

    [Test]
    procedure ClockAlone_IntoDateTime_ReadsADate()
    var
        Year: Integer;
        Month: Integer;
    begin
        Year := Date2DMY(Today(), 3);
        Month := Date2DMY(Today(), 2);
        AssertDateOnly('9.05', DMY2Date(5, 9, Year));
        AssertDateOnly('09.05', DMY2Date(5, 9, Year));
        AssertDateOnly(' 9.05', DMY2Date(5, 9, Year));
        AssertDateOnly('12.3', DMY2Date(3, 12, Year));
        AssertDateOnly('012.34', DMY2Date(2, 1, 2034));
        AssertDateOnly('12.', DMY2Date(12, Month, Year));
        AssertDateOnly('9', DMY2Date(9, Month, Year));
        AssertDateOnly('23', DMY2Date(23, Month, Year));
        AssertDateOnly('24', DMY2Date(24, Month, Year));
    end;

    [Test]
    procedure ClockAlone_IntoDateTime_YearBelow1000()
    var
        DT: DateTime;
    begin
        Assert.IsTrue(Evaluate(DT, '12.345'), 'Evaluate returns true');
        Assert.AreEqual('0345-12-01', Format(DT2Date(DT), 0, 9), 'date');
        Assert.AreEqual('00:00:00', Format(DT2Time(DT), 0, 9), 'time');
    end;

    [Test]
    procedure ClockAlone_IntoDateTime_Refused()
    begin
        AssertDateTimeRefused('12.34');
        AssertDateTimeRefused('0.00');
        AssertDateTimeRefused('23.59');
        AssertDateTimeRefused('24.00');
        AssertDateTimeRefused('12.60');
        AssertDateTimeRefused('12.34.');
        AssertDateTimeRefused('.34');
        AssertDateTimeRefused('-1.05');
        AssertDateTimeRefused('12.34 ');
        AssertDateTimeRefused('1234');
        AssertDateTimeRefused('123456');
        AssertDateTimeRefused('12.34.56');
        AssertDateTimeRefused('12-34');
        AssertDateTimeRefused('12 34');
        AssertDateTimeRefused('12;34');
        AssertDateTimeRefused('12,34');
        AssertDateTimeRefused('12:34.56');
        AssertDateTimeRefused('12.34.56.789');
        AssertDateTimeInvalidDate('12.34 PM');
        AssertDateTimeInvalidDate('12:34');
        AssertDateTimeInvalidDate('12:34 PM');
        AssertDateTimeInvalidDate('12.34.56 PM');
        AssertDateTimeInvalidDate('12:34:56.789');
    end;

    [Test]
    procedure Language1031_ReadsTheSame()
    begin
        AssertUnderLanguage(1031);
    end;

    [Test]
    procedure Language2057_ReadsTheSame()
    begin
        AssertUnderLanguage(2057);
    end;

    [Test]
    procedure Language1036_ReadsTheSame()
    begin
        AssertUnderLanguage(1036);
    end;

    [Test]
    procedure Language1030_ReadsTheSame()
    begin
        AssertUnderLanguage(1030);
    end;

    [Test]
    procedure Language1040_ReadsTheSame()
    begin
        AssertUnderLanguage(1040);
    end;

    [Test]
    procedure Language1035_ReadsTheSame()
    begin
        AssertUnderLanguage(1035);
    end;

    [Test]
    procedure PMHourAbove12_DateError_TimeAndDateTime()
    begin
        AssertPMRefused('13 PM');
        AssertPMRefused('23 PM');
        AssertPMRefused('13PM');
        AssertPMRefused('.13 PM');
        AssertPMRefused('23:59 PM');
        AssertPMRefused('13:00 PM');
        AssertPMRefused('13.00.00 PM');
    end;

    [Test]
    procedure PMHourAbove12_DateError_AfterDate()
    begin
        AssertAllInvalidDate('13 pm|13 Pm|13  PM|14 PM|22 PM|13.05 PM|13.05PM|13 05 PM|13,05 PM|13.5 PM|13:5 PM|13 5 6 PM|23 05 PM');
        AssertAllInvalidDate('13:05 PM|13:05:06 PM|23:59:59 PM|13:05:06.789 PM|23.59.59 PM|13.05.06 PM|13 05 06 PM|13..05 PM|13. 05 PM');
        AssertAllInvalidDate('13..05..06 PM|13.05 06 PM|13 05.06 PM|13.05,06 PM|13,05.06 PM|13,05 06 PM|13,05,06 PM');
        AssertAllInvalidDate('..13 PM|. 13 PM|,13 PM|,13.05 PM|.13  PM|.13:00 PM|.13:05:06 PM|.12 PM|.12.34 PM|.13.34 PM');
    end;

    [Test]
    procedure PMHourAbove12_TypeError_TimeAndDateTime()
    begin
        AssertRefused('24 PM');
        AssertRefused('25 PM');
        AssertRefused('99 PM');
        AssertRefused('13 AM');
        AssertRefused('13 P');
        AssertRefused('1300 PM');
        AssertRefused('2359 PM');
        AssertRefused('1360 PM');
        AssertRefused('2400 PM');
        AssertRefused('2500 PM');
        AssertRefused('130 PM');
        AssertRefused('1300 AM');
        AssertRefused('1300PM');
        AssertRefused('13000 PM');
        AssertRefused('130000 PM');
        AssertRefused('130000.5 PM');
        AssertRefused('1300000 PM');
        AssertRefused('905 PM');
        AssertRefused('1305 AM');
        AssertRefused('24:00 PM');
        AssertRefused('13:60 PM');
        AssertRefused('24.00 PM');
        AssertRefused('1300.5 PM');
        AssertRefused('13. PM');
        AssertRefused('PM 13');
    end;

    [Test]
    procedure PMHourAbove12_TypeError_AfterDate()
    begin
        AssertAllDateTimeRefused('13 p|23 P|13.05 P|13:00 P|13:05:06 P|13 A|13-05 PM|13;05 PM|13.05.06.789 PM|13.05.06.7 PM');
        AssertAllDateTimeRefused('13:05.06 PM|13.05:06 PM|13 05:06 PM|13:05 06 PM|13:05,06 PM|13 05 06 789 PM|13.05.06.7890 PM');
        AssertAllDateTimeRefused('130.5 PM|1305.06 PM|13005 PM|2305 PM|13.60 PM|13 60 PM|13.99 PM|13.05.99 PM|13.05.60 PM');
        AssertAllDateTimeRefused('13.005 PM|13.05.006 PM|13: PM|13.05. PM|:13 PM|;13 PM|.13|.34 PM');
    end;

    [Test]
    procedure PM_FieldOutOfRange_Refused()
    begin
        // A field out of range keeps the type's own error, whatever the hour and the separators.
        AssertRefused('14:60 PM');
        AssertRefused('14.60 PM');
        AssertRefused('14,60 PM');
        AssertRefused('13:99 PM');
        AssertRefused('23:60 PM');
        AssertRefused('.13:60 PM');
        AssertRefused('12:60 PM');
        AssertRefused('12.60 PM');
        AssertRefused('12,60 PM');
        AssertRefused('9:60 PM');
        AssertRefused('.12:60 PM');
        AssertRefused('13:00:60 PM');
        AssertRefused('13.00.60 PM');
        AssertRefused('13,00,60 PM');
        AssertRefused('12:00:60 PM');
        AssertRefused('12.00.60 PM');
        AssertRefused('12,00,60 PM');
    end;

    [Test]
    procedure PM_SeparatorAfterTime_Refused()
    begin
        AssertRefused('13, PM');
        AssertRefused('12. PM');
        AssertRefused('12, PM');
        AssertRefused('12: PM');
        AssertRefused('13:00: PM');
        AssertRefused('13.PM');
        AssertRefused('.13. PM');
        AssertRefused(',13, PM');
        // Into Time only: after a date BC raises 'The date is not valid.' for this one text.
        AssertTimeRefused('12:00. PM');
    end;

    [Test]
    procedure PM_AM_BareDigits_Read()
    begin
        AssertRead('0 PM', '12:00:00');
        AssertRead('12 PM', '12:00:00');
        AssertRead('1200 PM', '12:00:00');
        AssertRead('0000 PM', '12:00:00');
        AssertRead('0900 PM', '21:00:00');
        AssertRead('090000 PM', '21:00:00');
        AssertRead('123 PM', '12:03:00');
        AssertRead('123456', '12:34:56');
        AssertRead('123456 PM', '12:34:56');
    end;

    [Test]
    procedure PM_LeadingZeroForms_AfterDate()
    begin
        AssertDateTimeRead('013 PM', '13:03:00');
        AssertDateTimeRead('1.3 PM', '13:03:00');
        AssertDateTimeRead('013.05 PM', '13:03:05');
        AssertDateTimeRead('013:05 PM', '13:03:05');
    end;

    [Test]
    procedure AfterDate_StatementForm_DateError()
    var
        Clocks: Text;
    begin
        // BC follows no rule seen so far between this error and the DateTime's own, so each measured text is listed.
        foreach Clocks in DateErrorClocks() do
            AssertAllInvalidDate(Clocks);
        AssertAllInvalidDate('0:00. PM|PM 0:00');
    end;

    [Test]
    procedure AfterDate_StatementForm_TypeError()
    var
        Clocks: Text;
    begin
        foreach Clocks in TypeErrorClocks() do
            AssertAllDateTimeRefused(Clocks);
    end;

    // The two tests below take every listed text with another first number of the same length and range (0, 5 and 9;
    // 00, 05 and 12; 13, 18 and 23; 24 and 99) and with AM or PM in another casing. The error stays the listed one.
    [Test]
    procedure AfterDate_StatementForm_FirstNumberAndCasing()
    begin
        AssertVariants(false);
    end;

    [Test]
    procedure AfterDate_StatementForm_MixedCasing()
    begin
        AssertVariants(true);
    end;

    local procedure DateErrorClocks() Lists: List of [Text]
    begin
        Lists.Add('12:00. PM|12:00, PM|13:00. PM|13:00, PM|9:05. PM|9:05, PM|12:00. AM|12:00. A|12:00.PM|12:00.. PM');
        Lists.Add('12:00 . PM|12:00:00. PM|13:00:00. PM|13:00:00.000. PM|12:00:00.000. PM|.13:00. PM|.12:00. PM');
        Lists.Add('.9 PM|,11 PM|.11:00 PM|.12 AM|PM 13:00|PM 12:00.|PM 13 PM|12:00.|12:00,|13:00.|13:00,|12:00:00.');
        Lists.Add('9:05.|12:00..|12:00 .|.12:00|.13:00|.12:00.|.13:00.|12:00, AM|12:00, A|9:05. AM|9:05. A');
        Lists.Add('12:00:00. AM|12:00:00, PM|13:00:00, PM|13:00. A|12:00.  PM|12:00.. AM|12:00 , PM|12:00:00.. PM');
        Lists.Add('12:00., PM|12:00,. PM|12:00. . PM|23:00 A|.9 AM|,12 AM|..11 PM|. 11 PM|,9.05 PM|.9.05 PM|.9:05 PM');
        Lists.Add('.9:05:06 PM|.11 05 PM|.9:05 AM|.12:00 AM|.12:00, PM|.12:00. AM|,12:00. PM|.9:05. PM|.12:00:00. PM');
        Lists.Add('..12:00. PM|. 12:00. PM|., 12 PM|.11pm|PM 12:00|PM 9:05|PM 13:00.|PM 13:00,|PM 12:00,|PM 9:05.');
        Lists.Add('PM 13:00:00|PM 12:00:00.|PM 13 AM|PM 12 PM|PM 9 PM|PM  13:00|PM .13:00');
        Lists.Add('13:05 pm|13:05:06 pm|13:05 Pm|12:00. pm|12:00. Pm|12:00. am|12:00. a|.9 pm|00:00. PM|.0 PM');
    end;

    local procedure TypeErrorClocks() Lists: List of [Text]
    begin
        Lists.Add('13:05 AM|13:05:06 AM|13.05 AM|13.05.06 AM|13; PM|13- PM|12; PM|12- PM|9: PM|9, PM|13. P|13. AM');
        Lists.Add('13. A|12. P|12. AM|13: P|13: AM|12: P|12: AM|13, P|12:PM|24. PM|24: PM|13.. PM|13 . PM|13 , PM');
        Lists.Add('12:00: PM|12:00; PM|12:00- PM|13:00; PM|13:00- PM|9:05: PM|12:00. P|12:00: P|12:00: AM');
        Lists.Add('12:00: A|13:00. P|13:00. AM|13:00: P|13:00: AM|12:00:PM|12:60. PM|13:60: PM|12:00 : PM');
        Lists.Add('24:00. PM|12.00. PM|12.00: PM|12.00, PM|12.00; PM|13.05: PM|13.05, PM|13.05- PM|9.05. PM');
        Lists.Add('9.05: PM|13 05. PM|13 05: PM|12 00. PM|13,05. PM|13,05, PM|12,00. PM|13;05. PM|13-05. PM');
        Lists.Add('13:00.05. PM|13.05. P|13.05. AM|12.00. P|12:00:00: PM|13:00:00: PM|13.05.06. PM|12.00.00. PM');
        Lists.Add('13:00:00.000: PM|1300. PM|1200: PM|13:00.000. PM|.13: PM|.13, PM|.12. PM|.12: PM|.9. PM');
        Lists.Add(',13. PM|,13: PM|;13. PM|;13: PM|;12. PM|;12 PM|. 13. PM|..13. PM|.13:00: PM|.12:00: PM');
        Lists.Add(';13:00: PM|;13:00. PM|;12:00. PM|.13.05. PM|.12.05. PM|;13.05. PM|,13:00: PM|.13 P|.13 AM');
        Lists.Add('.13. P|.12:00. P|;13. P|PM 13.|PM 9.05.|PM .13|PM .13.|PM 13. PM|PM 12:00. PM|PM 13 .');
        Lists.Add('12:00;|12:00-|.9|,13|13.|9.|12:00, P|9:05. P|12:00:00. P|13:00, AM|12:00.. P|12:60, PM');
        Lists.Add('12:00.: PM|12:00:. PM|12.00. AM|12.00. A|12, AM|12. A|.12 A|.9 A|.13 A|.12 P|.9 P');
        Lists.Add('.13:00 AM|.;12 PM|;.12 PM|.:12 PM|PM 13.05|PM 13 05|PM 13 P|PM 13:00 PM|PM 24:00|PM 13:60');
        Lists.Add('PM .11|PM 13.00.00|PM 13;00|PM 13-00|PM 13 A|12:00. p|.9 p|00:60 PM');
    end;

    local procedure AssertVariants(MixedCasing: Boolean)
    var
        Clocks: Text;
        Clock: Text;
        Spelled: Text;
    begin
        foreach Clocks in DateErrorClocks() do
            foreach Clock in Clocks.Split('|') do
                foreach Spelled in Variants(Clock, MixedCasing) do
                    AssertDateTimeInvalidDate('06/15/25 ' + Spelled);
        foreach Clocks in TypeErrorClocks() do
            foreach Clock in Clocks.Split('|') do
                foreach Spelled in Variants(Clock, MixedCasing) do
                    AssertDateTimeRefused('06/15/25 ' + Spelled);
    end;

    local procedure Variants(Clock: Text; MixedCasing: Boolean) Result: List of [Text]
    var
        Numbers: List of [Text];
        Number: Text;
        Text: Text;
        Start: Integer;
        Length: Integer;
        i: Integer;
    begin
        for i := StrLen(Clock) downto 1 do
            if Clock[i] in ['0' .. '9'] then
                Start := i;
        while IsDigitAt(Clock, Start + Length) do
            Length += 1;
        // Of three or more digits, the last two stay.
        if Length <= 2 then
            Numbers := FirstNumbers(CopyStr(Clock, Start, Length))
        else begin
            Length -= 2;
            case Length of
                1:
                    Numbers := '0|9'.Split('|');
                2:
                    Numbers := '00|12|13'.Split('|');
            end;
            if not Numbers.Contains(CopyStr(Clock, Start, Length)) then
                Numbers.Add(CopyStr(Clock, Start, Length));
        end;
        foreach Number in Numbers do begin
            Text := CopyStr(Clock, 1, Start - 1) + Number + CopyStr(Clock, Start + Length);
            if MixedCasing then
                AddMixedCasings(Text, Result)
            else
                AddCasings(Text, Result);
        end;
    end;

    local procedure IsDigitAt(Clock: Text; Position: Integer): Boolean
    begin
        if Position > StrLen(Clock) then
            exit(false);
        exit(Clock[Position] in ['0' .. '9']);
    end;

    local procedure FirstNumbers(Written: Text) Numbers: List of [Text]
    var
        Value: Integer;
    begin
        Evaluate(Value, Written);
        case true of
            StrLen(Written) = 1:
                Numbers := '0|5|9'.Split('|');
            Value <= 12:
                Numbers := '00|05|12'.Split('|');
            Value <= 23:
                Numbers := '13|18|23'.Split('|');
            else
                Numbers := '24|99'.Split('|');
        end;
        if not Numbers.Contains(Written) then
            Numbers.Add(Written);
    end;

    local procedure AddCasings(Clock: Text; var Result: List of [Text])
    begin
        Result.Add(Clock);
        if LowerCase(Clock).EndsWith('pm') then
            AddEndings(Clock, 'PM|pm|Pm', Result)
        else
            if LowerCase(Clock).EndsWith('am') then
                AddEndings(Clock, 'AM|am', Result)
            else
                if LowerCase(Clock).EndsWith('p') then
                    AddEndings(Clock, 'P|p', Result)
                else
                    if LowerCase(Clock).EndsWith('a') then
                        AddEndings(Clock, 'A|a', Result);
    end;

    local procedure AddMixedCasings(Clock: Text; var Result: List of [Text])
    var
        Head: Text;
    begin
        if LowerCase(Clock).EndsWith('pm') then
            AddEndings(Clock, 'pM', Result);
        if LowerCase(Clock).EndsWith('am') then
            AddEndings(Clock, 'Am|aM', Result);
        if Clock.StartsWith('PM ') then
            foreach Head in 'pm|Pm|pM'.Split('|') do
                Result.Add(Head + CopyStr(Clock, 3));
    end;

    local procedure AddEndings(Clock: Text; Endings: Text; var Result: List of [Text])
    var
        Ending: Text;
    begin
        foreach Ending in Endings.Split('|') do
            Result.Add(CopyStr(Clock, 1, StrLen(Clock) - StrLen(Ending)) + Ending);
    end;

    [Test]
    procedure SeparatorBeforeAndAfter_Refused()
    begin
        AssertRefused('12.34.56.');
        AssertRefused('.12.34');
        AssertRefused('12-34-56-');
        AssertRefused('12:34:56:');
        AssertRefused(':12:34');
        AssertRefused('-12.34.56');
        AssertRefused(';34');
        AssertRefused(',12,34');
        AssertRefused('12.34.56.789.');
        AssertRefused('12.34.56 .');
        AssertRefused('.12');
        AssertRefused('.12.34.56');
    end;

    local procedure AssertAllInvalidDate(Clocks: Text)
    var
        Clock: Text;
    begin
        foreach Clock in Clocks.Split('|') do
            AssertDateTimeInvalidDate('06/15/25 ' + Clock);
    end;

    local procedure AssertAllDateTimeRefused(Clocks: Text)
    var
        Clock: Text;
    begin
        foreach Clock in Clocks.Split('|') do
            AssertDateTimeRefused('06/15/25 ' + Clock);
    end;

    local procedure AssertDateTimeRead(Clock: Text; Expected: Text)
    var
        DT: DateTime;
    begin
        Assert.IsTrue(Evaluate(DT, '06/15/25 ' + Clock), 'Evaluate into DateTime returns true for ' + Clock);
        Assert.AreEqual('2025-06-15', Format(DT2Date(DT), 0, 9), 'date of ' + Clock);
        Assert.AreEqual(Expected, Format(DT2Time(DT), 0, 9), 'time of the DateTime of ' + Clock);
    end;

    local procedure AssertUnderLanguage(LanguageId: Integer)
    var
        Previous: Integer;
    begin
        Previous := GlobalLanguage();
        GlobalLanguage(LanguageId);
        AssertRead('12.34', '12:34:00');
        AssertRead('12,34', '12:34:00');
        AssertRead('9,5', '09:05:00');
        AssertRead('012.34', '01:02:34');
        AssertRead('12.345', '12:34:05');
        AssertRead('12,34,56', '12:34:56');
        AssertRead('12:34:56,789', '12:34:56.789');
        AssertRead('1234.56', '12:34:56');
        AssertRead('9 5', '09:05:00');
        AssertRead('1.00 PM', '13:00:00');
        AssertRead('0.30 PM', '12:30:00');
        AssertRead('12.00 AM', '00:00:00');
        AssertRead('9.05 P', '21:05:00');
        AssertRead('9.05PM', '21:05:00');
        AssertNotRead('24.00');
        AssertNotRead('12.60');
        AssertNotRead('12.');
        AssertNotRead('.34');
        AssertNotRead('12.34.');
        AssertNotRead('12.34,789');
        AssertNotRead('13.00 PM');
        GlobalLanguage(Previous);
    end;

    local procedure AssertHour(Hour: Text; PMHour: Text; AMHour: Text)
    var
        Separators: Text;
        S: Text[1];
        i: Integer;
    begin
        Separators := '.:';
        for i := 1 to StrLen(Separators) do begin
            S := CopyStr(Separators, i, 1);
            AssertRead(Hour + S + '5 PM', PMHour + ':05:00');
            AssertRead(Hour + S + '05 PM', PMHour + ':05:00');
            AssertRead(Hour + S + '00 PM', PMHour + ':00:00');
            AssertRead(Hour + S + '30 PM', PMHour + ':30:00');
            AssertRead(Hour + S + '05 AM', AMHour + ':05:00');
            AssertRead(Hour + S + '05' + S + '06 PM', PMHour + ':05:06');
            AssertRead(Hour + S + '05' + S + '06 AM', AMHour + ':05:06');
        end;
    end;

    local procedure AssertHourRefused(Hour: Text)
    var
        Separators: Text;
        S: Text[1];
        i: Integer;
    begin
        Separators := '.:';
        for i := 1 to StrLen(Separators) do begin
            S := CopyStr(Separators, i, 1);
            AssertPMRefused(Hour + S + '5 PM');
            AssertPMRefused(Hour + S + '05 PM');
            AssertPMRefused(Hour + S + '00 PM');
            AssertPMRefused(Hour + S + '30 PM');
            AssertPMRefused(Hour + S + '05' + S + '06 PM');
            AssertRefused(Hour + S + '05 AM');
            AssertRefused(Hour + S + '05' + S + '06 AM');
        end;
    end;

    local procedure AssertSuffixes(S: Text[1])
    begin
        AssertRead('9' + S + '05 pm', '21:05:00');
        AssertRead('9' + S + '05 am', '09:05:00');
        AssertRead('9' + S + '05 Pm', '21:05:00');
        AssertRead('9' + S + '05PM', '21:05:00');
        AssertRead('9' + S + '05AM', '09:05:00');
        AssertRead('9' + S + '05pm', '21:05:00');
        AssertRead('9' + S + '05 P', '21:05:00');
        AssertRead('9' + S + '05 A', '09:05:00');
        AssertRead('9' + S + '05P', '21:05:00');
        AssertRead('9' + S + '05  PM', '21:05:00');
        AssertRead('9' + S + '05 PM ', '21:05:00');
        AssertRead('12' + S + '34PM', '12:34:00');
        AssertRead('12' + S + '34 P', '12:34:00');
        AssertRead('12' + S + '34 pm', '12:34:00');
    end;

    local procedure AssertRead(S: Text; Expected: Text)
    var
        T: Time;
        DT: DateTime;
    begin
        T := 070809T;
        Assert.IsTrue(Evaluate(T, S), 'Evaluate into Time returns true for ' + S);
        Assert.AreEqual(Expected, Format(T, 0, 9), 'Time of ' + S);
        Assert.IsTrue(Evaluate(DT, '06/15/25 ' + S), 'Evaluate into DateTime returns true for ' + S);
        Assert.AreEqual('2025-06-15', Format(DT2Date(DT), 0, 9), 'date of ' + S);
        Assert.AreEqual(Expected, Format(DT2Time(DT), 0, 9), 'time of the DateTime of ' + S);
    end;

    local procedure AssertNotRead(S: Text)
    var
        T: Time;
        DT: DateTime;
    begin
        Assert.IsFalse(Evaluate(T, S), 'Evaluate into Time returns false for ' + S);
        Assert.IsFalse(Evaluate(DT, '06/15/25 ' + S), 'Evaluate into DateTime returns false for ' + S);
    end;

    local procedure AssertRefused(S: Text)
    begin
        AssertTimeRefused(S);
        AssertDateTimeRefused('06/15/25 ' + S);
    end;

    local procedure AssertPMRefused(S: Text)
    begin
        AssertTimeRefused(S);
        AssertDateTimeInvalidDate('06/15/25 ' + S);
    end;

    local procedure AssertTimeRefused(S: Text)
    var
        T: Time;
    begin
        T := 070809T;
        Assert.IsFalse(Evaluate(T, S), 'Evaluate into Time returns false for ' + S);
        Assert.AreEqual('07:08:09', Format(T, 0, 9), 'the Time keeps its value');
        Assert.IsFalse(TryEvaluateTime(S), 'statement form raises for ' + S);
        Assert.ExpectedError('The value "' + S + '" can''t be evaluated into type Time.');
    end;

    local procedure AssertDateTimeRefused(S: Text)
    var
        DT: DateTime;
    begin
        DT := CreateDateTime(20010203D, 070809T);
        Assert.IsFalse(Evaluate(DT, S), 'Evaluate into DateTime returns false for ' + S);
        Assert.AreEqual(CreateDateTime(20010203D, 070809T), DT, 'the DateTime keeps its value');
        Assert.IsFalse(TryEvaluateDateTime(S), 'statement form raises for ' + S);
        Assert.ExpectedError('The value "' + S + '" can''t be evaluated into type DateTime.');
    end;

    local procedure AssertDateTimeInvalidDate(S: Text)
    var
        DT: DateTime;
    begin
        DT := CreateDateTime(20010203D, 070809T);
        Assert.IsFalse(Evaluate(DT, S), 'Evaluate into DateTime returns false for ' + S);
        Assert.AreEqual(CreateDateTime(20010203D, 070809T), DT, 'the DateTime keeps its value');
        Assert.IsFalse(TryEvaluateDateTime(S), 'statement form raises for ' + S);
        Assert.ExpectedError('The date is not valid.');
    end;

    local procedure AssertDateOnly(S: Text; ExpectedDate: Date)
    var
        DT: DateTime;
    begin
        Assert.IsTrue(Evaluate(DT, S), 'Evaluate returns true for ' + S);
        Assert.AreEqual(Format(ExpectedDate, 0, 9), Format(DT2Date(DT), 0, 9), 'date of ' + S);
        Assert.AreEqual('00:00:00', Format(DT2Time(DT), 0, 9), 'time of ' + S);
    end;

    [TryFunction]
    local procedure TryEvaluateTime(S: Text)
    var
        T: Time;
    begin
        Evaluate(T, S);
    end;

    [TryFunction]
    local procedure TryEvaluateDateTime(S: Text)
    var
        DT: DateTime;
    begin
        Evaluate(DT, S);
    end;
}
