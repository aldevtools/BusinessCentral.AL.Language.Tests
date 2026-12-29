// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-setvalue-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Assert; the table and the card of TestPageTypedDateText.al
// Area: every other kind of text given to TestPage SetValue on a DateTime control: which are read, and which of the three refusals the others get.
// Facts:
//   - The text up to the first blank is the date. Only its groups of digits count: 02/04/27x, 02:04:27 and 5h are dates.
//   - Digits without separators are month, day and year in pairs (0204, 020427). What the text leaves out comes from the work date: 5 is a day of its
//     month, 2/4 and 0204 are in its year, mon is the Monday of its week.
//   - today, workdate and the names of the days are read also when cut short (tod, mon). Under GlobalLanguage 1031 the German names are.
//   - A word that is no date, a day, hour or minute that does not exist and a text after the time: The value "..." can't be evaluated into type DateTime.
//   - A time without a date, an hour from 13 to 23 with PM after a whole date, a name of a month: The date is not valid.
//   - c, alone or before a date that exists (u under 1031): Cannot specify a closing date.
//   - After a day name and before an hour from 13 to 23 with PM the answer depends on the day of the run. The English name of today's weekday,
//     whole or cut to three letters, in any case (mon 13 PM on a Monday): The date is not valid. Another weekday, another cut of Monday
//     (m, mo, mond, monda) and the German names:
//     The value "..." can't be evaluated into type DateTime. The work date does not change this, and GlobalLanguage 1031 keeps the English names.
// Not measured: other GlobalLanguages; texts of more than 19 characters; a day name of today on a day other than a Monday (measured on Monday,
//   December 28 2026, with server and session in UTC); a server clock and a session date on different days.
// Probe: written against BC 28.5; the values were observed on BC and converted. The day names of today were added from a second run on BC 28.5.
// BC versions: 27.5+

codeunit 79176 "TP DateTime Other Texts"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure DateTimeControl_SetValue_WordThatIsNoDate_NotEvaluated()
    begin
        Initialize();
        NotEvaluated('noon');
        NotEvaluated('now');
        NotEvaluated('no');
        NotEvaluated('n');
        NotEvaluated('bad');
        NotEvaluated('abc');
        NotEvaluated('x');
        NotEvaluated('h');
        NotEvaluated('a');
        NotEvaluated('p');
        NotEvaluated('am');
        NotEvaluated('pm');
        NotEvaluated('jan');
        NotEvaluated('feb');
        NotEvaluated('yesterday');
        NotEvaluated('tomorrow');
        NotEvaluated('tom');
        NotEvaluated('ti');
        NotEvaluated('today!');
        NotEvaluated('todayx');
        NotEvaluated('todaz');
        NotEvaluated('workdatex');
        NotEvaluated('mondays');
        NotEvaluated('sundays');
        NotEvaluated('heute');
        NotEvaluated('montag');
        NotEvaluated('di');
        NotEvaluated('date');
        NotEvaluated('datetime');
        NotEvaluated('time');
        NotEvaluated('true');
        NotEvaluated('null');
        NotEvaluated('undefined');
        NotEvaluated('0D');
        NotEvaluated('cc');
        NotEvaluated('cx');
        NotEvaluated('closing');
        NotEvaluated('marry');
        NotEvaluated('b');
        NotEvaluated('z');
        NotEvaluated('é');
        NotEvaluated('d1');
        NotEvaluated('P5');
        NotEvaluated('x02/04/27');
    end;

    [Test]
    procedure DateTimeControl_SetValue_WordThatIsNoDateWithMore_NotEvaluated()
    begin
        Initialize();
        NotEvaluated('not a datetime');
        NotEvaluated('abc def');
        NotEvaluated('bad 5 PM');
        NotEvaluated('bad 17:06');
        NotEvaluated('bad 13 PM');
        NotEvaluated('x 5');
        NotEvaluated('y 5');
        NotEvaluated('noon 5 PM');
        NotEvaluated('now 17:06');
        NotEvaluated('to day');
        NotEvaluated('work date');
        NotEvaluated('p 17:06');
        NotEvaluated('am 5');
        NotEvaluated('z 5');
        NotEvaluated('gmt 5');
        NotEvaluated('bad may 5');
        NotEvaluated('mayor 5');
    end;

    [Test]
    procedure DateTimeControl_SetValue_DateWordWithTextThatIsNoTime_NotEvaluated()
    begin
        Initialize();
        NotEvaluated('t noon');
        NotEvaluated('t x');
        NotEvaluated('t AM');
        NotEvaluated('t PM');
        NotEvaluated('t A');
        NotEvaluated('t P');
        NotEvaluated('t w');
        NotEvaluated('t z');
        NotEvaluated('w x');
        NotEvaluated('w PM');
        NotEvaluated('today noon');
        NotEvaluated('today PM');
        NotEvaluated('mon x');
        NotEvaluated('mon PM');
        NotEvaluated('tod x');
        NotEvaluated('t 24');
        NotEvaluated('t 25:00');
        NotEvaluated('t 5:60');
        NotEvaluated('t 13 AM');
        NotEvaluated('t 13 A');
        NotEvaluated('t 13:00 A');
        NotEvaluated('mon 25:00');
        NotEvaluated('w 1306 PM');
    end;

    [Test]
    procedure DateTimeControl_SetValue_DateWordWithPmHour13_NotEvaluated()
    begin
        Initialize();
        NotEvaluated('t 13:00 PM');
        NotEvaluated('t 13 PM');
        NotEvaluated('w 13 PM');
        NotEvaluated(DayName(3, false) + ' 13 PM');
        NotEvaluated('wo 13:00 PM');
    end;

    [Test]
    procedure DateTimeControl_SetValue_OtherDayNameWithPmHour13_NotEvaluated()
    var
        Offset: Integer;
    begin
        Initialize();
        for Offset := 1 to 6 do begin
            NotEvaluated(DayName(Offset, false) + ' 13 PM');
            NotEvaluated(DayName(Offset, true) + ' 13 PM');
        end;
        NotEvaluated(DayName(1, false) + ' 13:00 PM');
        NotEvaluated(DayName(1, false) + ' 17:06 PM');
        NotEvaluated(DayName(1, false) + ' 23 PM');
        NotEvaluated(DayName(1, false) + ' 13PM');
    end;

    [Test]
    procedure DateTimeControl_SetValue_DayNameOfTodayWithPmHour13_NotValid()
    var
        Short: Text;
        Full: Text;
    begin
        Initialize();
        Short := DayName(0, false);
        Full := DayName(0, true);
        NotValid(Short + ' 13 PM');
        NotValid(Full + ' 13 PM');
        NotValid(UpperCase(Short) + ' 13 PM');
        NotValid(UpperCase(Full) + ' 13 PM');
        NotValid(Short + ' 13 pm');
        NotValid(Short + ' 13PM');
        NotValid(Short + '  13 PM');
        NotValid(Short + ', 13 PM');
        NotValid('13 PM ' + Short);
        NotValid(Short + ' 13:00 PM');
        NotValid(Short + ' 13:00:00 PM');
        NotValid(Short + ' 14:30 PM');
        NotValid(Short + ' 17:06 PM');
        NotValid(Short + ' 23 PM');
    end;

    [Test]
    procedure DateTimeControl_SetValue_DayNameOfTodayWithPmHour13_WorkDateDoesNotCount()
    var
        Before: Date;
        Offset: Integer;
    begin
        Initialize();
        Before := WorkDate();
        // Tuesday, Monday and Sunday, in other weeks than today.
        foreach Offset in SomeOffsets() do begin
            WorkDate(20280215D - Offset);
            NotValid(DayName(0, false) + ' 13 PM');
            NotValid(DayName(0, true) + ' 13 PM');
            NotEvaluated(DayName(1, false) + ' 13 PM');
        end;
        WorkDate(Before);
    end;

    [Test]
    procedure DateTimeControl_SetValue_DayNameOfTodayCutOtherwiseWithPmHour13_NotEvaluated()
    var
        Full: Text;
        Length: Integer;
    begin
        Initialize();
        // Measured on a Monday only (m, mo, mond, monda). On other days a cut such as tues or thur is not measured, so nothing is asserted.
        if Date2DWY(Today(), 1) <> 1 then
            exit;
        Full := DayName(0, true);
        for Length := 1 to 5 do
            if (Length <> 3) and (Length < StrLen(Full)) then
                NotEvaluated(CopyStr(Full, 1, Length) + ' 13 PM');
    end;

    [Test]
    procedure DateTimeControl_SetValue_DayNameOfTodayWithPmAndNoSuchTime_NotEvaluated()
    var
        Short: Text;
    begin
        Initialize();
        Short := DayName(0, false);
        NotEvaluated(Short + ' 24 PM');
        NotEvaluated(Short + ' 25 PM');
        NotEvaluated(Short + ' 13 AM');
        NotEvaluated(Short + ' 13 P');
        NotEvaluated(Short + ' 1300 PM');
        NotEvaluated(Short + ' 13:60 PM');
        NotEvaluated(Short + ' 13 PM x');
    end;

    [Test]
    procedure DateTimeControl_SetValueUnderGlobalLanguage1031_DayNameOfTodayWithPmHour13_EnglishNotValid()
    var
        Before: Integer;
    begin
        Initialize();
        Before := GlobalLanguage();
        GlobalLanguage(1031);
        NotValid(DayName(0, false) + ' 13 PM');
        NotValid(DayName(0, true) + ' 13 PM');
        NotEvaluated(GermanDayNameOfToday(false) + ' 13 PM');
        NotEvaluated(GermanDayNameOfToday(true) + ' 13 PM');
        GlobalLanguage(Before);
    end;

    [Test]
    procedure DateTimeControl_SetValue_SymbolFirst_NotEvaluated()
    begin
        Initialize();
        NotEvaluated('?');
        NotEvaluated('*');
        NotEvaluated('.');
        NotEvaluated('/');
        NotEvaluated(':');
        NotEvaluated('-');
        NotEvaluated('+1');
        NotEvaluated('-1');
        NotEvaluated('/2');
        NotEvaluated('/2/4');
        NotEvaluated('-2/4/27');
        NotEvaluated('<>');
        NotEvaluated('%1');
        NotEvaluated('#');
        NotEvaluated('(5)');
        NotEvaluated('"5"');
        NotEvaluated('$5');
        NotEvaluated('=5');
        NotEvaluated(':5');
    end;

    [Test]
    procedure DateTimeControl_SetValue_ClosingDateLetter_ClosingDateRefused()
    begin
        Initialize();
        ClosingDateRefused('c');
        ClosingDateRefused('C');
        ClosingDateRefused('c5');
        ClosingDateRefused('c 5');
        ClosingDateRefused('c1x');
        ClosingDateRefused('c02/04/27');
        ClosingDateRefused('c020427');
        ClosingDateRefused('c020427x');
        ClosingDateRefused('C02/04/2027');
    end;

    [Test]
    procedure DateTimeControl_SetValue_ClosingDateLetterWithDayThatDoesNotExist_NotEvaluated()
    begin
        Initialize();
        NotEvaluated('c0');
        NotEvaluated('c45');
        NotEvaluated('c02/30/27');
        NotEvaluated('c13/04/27');
    end;

    [Test]
    procedure DateTimeControl_SetValue_DayAndMonthThatDoNotExist_NotEvaluated()
    begin
        Initialize();
        NotEvaluated('13/04');
        NotEvaluated('2/32');
        NotEvaluated('02/30');
        NotEvaluated('0/4');
        NotEvaluated('4/0');
        NotEvaluated('0/0');
        NotEvaluated('13-04');
        NotEvaluated('2-32');
        NotEvaluated('2.32');
        NotEvaluated('13.04');
        NotEvaluated('31/12');
        NotEvaluated('4/31');
        NotEvaluated('13/13');
        NotEvaluated('99/99');
        NotEvaluated('2027-13');
        NotEvaluated('2027/13');
        NotEvaluated('002/13');
        NotEvaluated('13/004');
        NotEvaluated('2/000');
        NotEvaluated('13/2027');
        NotEvaluated('02_30_27');
        NotEvaluated('2,32');
        NotEvaluated('13/04x');
    end;

    [Test]
    procedure DateTimeControl_SetValue_DayAndMonthThatDoNotExistWithTime_NotEvaluated()
    begin
        Initialize();
        NotEvaluated('13/04 17:06');
        NotEvaluated('13/04 5');
        NotEvaluated('13/04 24');
        NotEvaluated('2/32 5 PM');
        NotEvaluated('13/04 13 PM');
        NotEvaluated('2/30 13:00 PM');
        NotEvaluated('13/04 PM');
        NotEvaluated('13/04 noon');
        NotEvaluated('13/04 x');
        NotEvaluated('13/4T5');
    end;

    [Test]
    procedure DateTimeControl_SetValue_DigitsThatAreNoDay_NotEvaluated()
    begin
        Initialize();
        NotEvaluated('0');
        NotEvaluated('00');
        NotEvaluated('32');
        NotEvaluated('45');
        NotEvaluated('99');
        NotEvaluated('100');
        NotEvaluated('204');
        NotEvaluated('0230');
        NotEvaluated('1301');
        NotEvaluated('1304');
        NotEvaluated('2027');
        NotEvaluated('2042027');
        NotEvaluated('02302027');
        NotEvaluated('13042027');
        NotEvaluated('20270204');
        NotEvaluated('000000');
        NotEvaluated('130427');
        NotEvaluated('023027');
        NotEvaluated('020427050');
        NotEvaluated('0204270506');
        NotEvaluated('45x');
        NotEvaluated('45!');
        NotEvaluated('0x');
        NotEvaluated('32PM');
        NotEvaluated('45P');
    end;

    [Test]
    procedure DateTimeControl_SetValue_DigitsThatAreNoDayWithTime_NotEvaluated()
    begin
        Initialize();
        NotEvaluated('45 17:06');
        NotEvaluated('45 5');
        NotEvaluated('45 24');
        NotEvaluated('45 1706');
        NotEvaluated('45 noon');
        NotEvaluated('45 x');
        NotEvaluated('0 17:06');
        NotEvaluated('1304 17:06');
        NotEvaluated('0230 5 PM');
        NotEvaluated('0230 PM');
        NotEvaluated('023027 5 PM');
        NotEvaluated('023027 1706');
        NotEvaluated('023027 noon');
        NotEvaluated('023027 13:00 PM');
        NotEvaluated('45 13:00 PM');
        NotEvaluated('45 5 6');
    end;

    [Test]
    procedure DateTimeControl_SetValue_DayThatDoesNotExistWithHourAlone_NotEvaluated()
    begin
        Initialize();
        NotEvaluated('13/04/27 5 PM');
        NotEvaluated('02/30/27 13 PM');
        NotEvaluated('02/30/27 24 PM');
        NotEvaluated('02/30/27 24');
        NotEvaluated('02-30-27 5');
        NotEvaluated('2027-13-04 5 PM');
        NotEvaluated('2027-02-30 5 PM');
        NotEvaluated('02/30/27 5 x');
        NotEvaluated('02/30/27 noon');
        NotEvaluated('02/30/27 PM');
        NotEvaluated('02/30/27 A');
        NotEvaluated('13/04/27 AM');
    end;

    [Test]
    procedure DateTimeControl_SetValue_DayThatDoesNotExistOtherForms_NotEvaluated()
    begin
        Initialize();
        NotEvaluated('13/04/27x');
        NotEvaluated('02/30/27x');
        NotEvaluated('02/30/27,');
        NotEvaluated('13/04/27T17:06');
        NotEvaluated('02/30T5');
        NotEvaluated('2/30/27/5');
        NotEvaluated('13-04/27');
        NotEvaluated('2027-2-30');
        NotEvaluated('2027/02/30');
        NotEvaluated('2027.2.30');
        NotEvaluated('2027/13/04');
        NotEvaluated('2027-02/30');
        NotEvaluated('0/004/27');
        NotEvaluated('002-30-27');
        NotEvaluated('13/004/27');
        NotEvaluated('002/030/27');
        NotEvaluated('02_30_27');
        NotEvaluated('13/x/27');
        NotEvaluated('02/x/45');
    end;

    [Test]
    procedure DateTimeControl_SetValue_HourWithoutDate_NotValid()
    begin
        Initialize();
        NotValid('5 PM');
        NotValid('0 PM');
        NotValid('1 PM');
        NotValid('12 PM');
        NotValid('13 PM');
        NotValid('23 PM');
        NotValid('5 AM');
        NotValid('0 AM');
        NotValid('12 AM');
        NotValid('5 am');
    end;

    [Test]
    procedure DateTimeControl_SetValue_HourThatDoesNotExistWithoutDate_NotEvaluated()
    begin
        Initialize();
        NotEvaluated('24 PM');
        NotEvaluated('31 PM');
        NotEvaluated('45 PM');
        NotEvaluated('13 AM');
        NotEvaluated('24 AM');
        NotEvaluated('5 A');
        NotEvaluated('13 A');
        NotEvaluated('45 A');
        NotEvaluated('5 P');
        NotEvaluated('13 P');
        NotEvaluated('45 P');
    end;

    [Test]
    procedure DateTimeControl_SetValue_TimeWithoutDate_NotValid()
    begin
        Initialize();
        NotValid('17:06');
        NotValid('17:06:07');
        NotValid('14:06');
        NotValid('23:59');
        NotValid('0:06');
        NotValid('0:30');
        NotValid('2:30');
        NotValid('2:30 PM');
        NotValid('5:06 AM');
        NotValid('05:06:07 PM');
        NotValid('12:00 AM');
        NotValid('0:30 PM');
        NotValid('13:00 PM');
        NotValid('17:06 PM');
        NotValid('5:06 A');
        NotValid('13:00 A');
        NotValid('17:06 A');
        NotValid('2:30PM');
        NotValid('14:06PM');
    end;

    [Test]
    procedure DateTimeControl_SetValue_TimeThatDoesNotExistWithoutDate_NotEvaluated()
    begin
        Initialize();
        NotEvaluated('24:00');
        NotEvaluated('25:00');
        NotEvaluated('24:06');
        NotEvaluated('17:60');
        NotEvaluated('5:60');
        NotEvaluated('5:60 PM');
        NotEvaluated('12:60 PM');
        NotEvaluated('45:06 PM');
        NotEvaluated('25:00 PM');
        NotEvaluated('17:06 AM');
        NotEvaluated('13:06 AM');
        NotEvaluated('17:06:60');
        NotEvaluated('24:00:00');
        NotEvaluated('25:06PM');
        NotEvaluated('2:60PM');
    end;

    [Test]
    procedure DateTimeControl_SetValue_TimeWithLetterPOrTextWithoutDate_NotEvaluated()
    begin
        Initialize();
        NotEvaluated('5:06 P');
        NotEvaluated('2:30 P');
        NotEvaluated('17:06 P');
        NotEvaluated('13:00 P');
        NotEvaluated('45:06 P');
        NotEvaluated('24:00 P');
        NotEvaluated('5:60 P');
        NotEvaluated('5:06:07 P');
        NotEvaluated('5:06 x');
        NotEvaluated('5:06 noon');
        NotEvaluated('5:06 PM x');
        NotEvaluated('5:06 P x');
        NotEvaluated('17:06 x');
        NotEvaluated('2:30x');
        NotEvaluated('2:32 x');
        NotEvaluated('2:30:27 5');
        NotEvaluated('2:4 24');
        NotEvaluated('2:4 x 5');
    end;

    [Test]
    procedure DateTimeControl_SetValue_TextAfterDate_NotEvaluated()
    begin
        Initialize();
        NotEvaluated('02/04/27 noon');
        NotEvaluated('02/04/27 x');
        NotEvaluated('02/04/27 now');
        NotEvaluated('02/04/27 today');
        NotEvaluated('02/04/27 abc def');
        NotEvaluated('02/04/27 jan');
        NotEvaluated('02/04/27 m');
        NotEvaluated('02/04/27 h');
        NotEvaluated('02/04/27 é');
        NotEvaluated('02/04/27 T5');
        NotEvaluated('02/04/27 T17:06');
        NotEvaluated('02/04/27 5 x');
        NotEvaluated('02/04/27 5é');
        NotEvaluated('02/04/27 5 noon');
        NotEvaluated('02/04/27 5 PM x');
        NotEvaluated('02/04/27 5PMx');
        NotEvaluated('02/04/27 17:06 x');
        NotEvaluated('02/04/27 17:06x');
        NotEvaluated('02/04/27 5:06 M');
        NotEvaluated('02/04/27 5:06 PP');
        NotEvaluated('02/04/27 5:06 t');
        NotEvaluated('02/04/27 5:');
        NotEvaluated('02/04/27 5:06:');
        NotEvaluated('02/04/27 :5');
        NotEvaluated('02-04-27 x');
        NotEvaluated('2027-02-04 noon');
        NotEvaluated('2027-02-04 x');
    end;

    [Test]
    procedure DateTimeControl_SetValue_TextAfterShortDate_NotEvaluated()
    begin
        Initialize();
        NotEvaluated('2/4 noon');
        NotEvaluated('2/4 x');
        NotEvaluated('2/4 5 x');
        NotEvaluated('0204 x');
        NotEvaluated('020427 x');
        NotEvaluated('020427 noon');
        NotEvaluated('5 noon');
        NotEvaluated('31 x');
        NotEvaluated('5 PM x');
        NotEvaluated('02/04-27 noon');
    end;

    [Test]
    procedure DateTimeControl_SetValue_HourThatDoesNotExist_NotEvaluated()
    begin
        Initialize();
        NotEvaluated('02/04/27 24');
        NotEvaluated('02/04/27 25');
        NotEvaluated('02/04/27 60');
        NotEvaluated('02/04/27 99');
        NotEvaluated('02/04/27 24 PM');
        NotEvaluated('02/04/27 24PM');
        NotEvaluated('02/04/27 99 PM');
        NotEvaluated('02/04/27 13 AM');
        NotEvaluated('02/04/27 24 AM');
        NotEvaluated('02/04/27 13AM');
        NotEvaluated('02/04/27 13 P');
        NotEvaluated('02/04/27 13P');
        NotEvaluated('02/04/27 24 A');
        NotEvaluated('02/04/27 13 A');
        NotEvaluated('02/04/27 506');
        NotEvaluated('02/04/27 1760');
        NotEvaluated('02/04/27 2400');
        NotEvaluated('02/04/27 50607');
        NotEvaluated('02/04/27 1706 PM');
        NotEvaluated('02/04/27 1306 AM');
        NotEvaluated('02/04/27 1306 A');
        NotEvaluated('02/04/27 24.06');
        NotEvaluated('02/04/27 5.60');
        NotEvaluated('02/04/27 5 60');
        NotEvaluated('2027-02-04 24');
    end;

    [Test]
    procedure DateTimeControl_SetValue_LetterAOrPWithTimeThatDoesNotExist_NotEvaluated()
    begin
        Initialize();
        NotEvaluated('02/04/27 13:00 P');
        NotEvaluated('02/04/27 13:00P');
        NotEvaluated('02/04/27 24:00 P');
        NotEvaluated('02/04/27 5:60 P');
        NotEvaluated('02/04/27 13:60 P');
        NotEvaluated('02/04/27 24:00 A');
        NotEvaluated('02/04/27 5:60 A');
        NotEvaluated('02/04/27 13:60 A');
        NotEvaluated('02/04/27 5:99');
        NotEvaluated('02/04/27 P');
    end;

    [Test]
    procedure DateTimeControl_SetValue_PmHour13To23Alone_NotValid()
    begin
        Initialize();
        NotValid('02/04/27 13 PM');
        NotValid('02/04/27 23 PM');
        NotValid('02/04/27 13PM');
        NotValid('2/4 13 PM');
        NotValid('5 13 PM');
    end;

    [Test]
    procedure DateTimeControl_SetValue_AmHour13To23OnTheClock_NotValidWithLetterAOnly()
    begin
        Initialize();
        NotValid('02/04/27 13:00 A');
        NotValid('02/04/27 13:00A');
        NotValid('02/04/27 14:00 A');
        NotValid('02/04/27 23:59 A');
        NotEvaluated('02/04/27 13:00 AM');
    end;

    [Test]
    procedure DateTimeControl_SetValue_AmOrPmWithoutHour_PerDateForm()
    begin
        Initialize();
        NotValid('02/04/27 AM');
        NotValid('02/04/27 PM');
        NotValid('02/04/27 A');
        NotValid('02/04/27 pm');
        NotValid('2027-02-04 PM');
        NotValid('02-04-27 PM');
        NotValid('2/4 A');
        NotEvaluated('2/4 PM');
        NotEvaluated('2/4 AM');
        NotEvaluated('0204 PM');
        NotEvaluated('0204 A');
        NotEvaluated('020427 PM');
        NotEvaluated('020427 A');
    end;

    [Test]
    procedure DateTimeControl_SetValue_TimeAfterShortDateThatDoesNotExist_PerDateForm()
    begin
        Initialize();
        NotValid('2/4 24');
        NotValid('5 24');
        NotEvaluated('2/4 25:00');
        NotEvaluated('5 25:00');
        NotEvaluated('2/4 5:60');
        NotEvaluated('5 5:60');
        NotEvaluated('0204 24');
        NotEvaluated('020427 24');
        NotEvaluated('0204 25:00');
        NotEvaluated('020427 25:00');
        NotEvaluated('2/4 13:00 PM');
        NotEvaluated('5 13:00 PM');
        NotEvaluated('0204 13:00 PM');
        NotEvaluated('020427 13:00 PM');
        NotEvaluated('020427 13 PM');
        NotEvaluated('0204 13 PM');
        NotEvaluated('2/4 24 PM');
        NotEvaluated('2/4 13 AM');
        NotEvaluated('2/4 13 P');
        NotValid('2/4 13 A');
        NotValid('5 24 PM');
        NotValid('5 13 AM');
        NotEvaluated('2/4 13:00 A');
        NotEvaluated('5 13:00 A');
        NotEvaluated('0204 13:00 A');
        NotValid('2/4 1706 PM');
    end;

    [Test]
    procedure DateTimeControl_SetValue_YearWithZerosInFront_PerLength()
    begin
        Initialize();
        NotValid('2/4/02027');
        NotValid('2-4-02027');
        NotValid('2.4.02027');
        NotValid('02/04/02027 17:06');
        NotValid('02/04/002027');
        NotValid('02/04/0002027');
        NotValid('02/04/09999');
        NotEvaluated('02/04/012027');
        NotEvaluated('02/04/10000');
        NotEvaluated('02/04/20270');
        NotEvaluated('02/04/00000');
        NotEvaluated('2/30/02027');
        NotEvaluated('13/04/02027');
        NotEvaluated('2-30-02027');
    end;

    [Test]
    procedure DateTimeControl_SetValue_YearBelow1000WithZerosInFront_Read()
    begin
        Initialize();
        Reads('2/4/00027', CreateDateTime(DMY2Date(4, 2, 27), 000000T));
        Reads('2-4-00027', CreateDateTime(DMY2Date(4, 2, 27), 000000T));
        Reads('2/4/000027', CreateDateTime(DMY2Date(4, 2, 27), 000000T));
        Reads('2/4/0000027', CreateDateTime(DMY2Date(4, 2, 27), 000000T));
        Reads('2-4-000027', CreateDateTime(DMY2Date(4, 2, 27), 000000T));
    end;

    [Test]
    procedure DateTimeControl_SetValue_YearInFront_NotValidExceptIso()
    begin
        Initialize();
        NotValid('2027/02/04');
        NotValid('2027/2/4');
        NotValid('2027-2-4');
        NotValid('2027.02.04');
        NotValid('2027/02-04');
        NotValid('2027/2/4 17:06');
        NotValid('2027 02 04');
        NotValid('2027 2 4');
        NotValid('2027-02-04 T17:06');
    end;

    [Test]
    procedure DateTimeControl_SetValue_NameOfAMonth_NotValid()
    begin
        Initialize();
        NotValid('Feb 4 2027');
        NotValid('4 Feb 2027');
        NotValid('February 4, 2027');
        NotValid('2 Feb');
        NotValid('45 Feb 27');
        NotValid('13 Feb 45');
        NotValid('2027 Feb 4');
        NotValid('mar 5');
    end;

    [Test]
    procedure DateTimeControl_SetValue_DateWordCutShort_Read()
    begin
        Initialize();
        Reads('to', CreateDateTime(Today(), 000000T));
        Reads('tod', CreateDateTime(Today(), 000000T));
        Reads('toda', CreateDateTime(Today(), 000000T));
        Reads('TOD', CreateDateTime(Today(), 000000T));
        Reads('to 5 PM', CreateDateTime(Today(), 170000T));
        Reads('tod 17:06', CreateDateTime(Today(), 170600T));
        Reads('wo', CreateDateTime(WorkDate(), 000000T));
        Reads('wor', CreateDateTime(WorkDate(), 000000T));
        Reads('work', CreateDateTime(WorkDate(), 000000T));
        Reads('workd', CreateDateTime(WorkDate(), 000000T));
        Reads('workda', CreateDateTime(WorkDate(), 000000T));
        Reads('workdat', CreateDateTime(WorkDate(), 000000T));
        Reads('WO', CreateDateTime(WorkDate(), 000000T));
        Reads('wo 17:06', CreateDateTime(WorkDate(), 170600T));
        Reads('work 5', CreateDateTime(WorkDate(), 050000T));
    end;

    [Test]
    procedure DateTimeControl_SetValue_DigitGroups_Read()
    begin
        Initialize();
        Reads('02/04/27x', CreateDateTime(DMY2Date(4, 2, 2027), 000000T));
        Reads('02/04/27,', CreateDateTime(DMY2Date(4, 2, 2027), 000000T));
        Reads('02:04:27', CreateDateTime(DMY2Date(4, 2, 2027), 000000T));
        Reads('02_04_27', CreateDateTime(DMY2Date(4, 2, 2027), 000000T));
        Reads('02,04,27', CreateDateTime(DMY2Date(4, 2, 2027), 000000T));
        Reads('2x/4/27', CreateDateTime(DMY2Date(4, 2, 2027), 000000T));
        Reads('2/4/27/5', CreateDateTime(DMY2Date(4, 2, 2027), 000000T));
        Reads('2/4/', CreateDateTime(DMY2Date(4, 2, Date2DMY(WorkDate(), 3)), 000000T));
        Reads('2//4', CreateDateTime(DMY2Date(4, 2, Date2DMY(WorkDate(), 3)), 000000T));
        Reads('02/x/27', CreateDateTime(DMY2Date(27, 2, Date2DMY(WorkDate(), 3)), 000000T));
        Reads('2/4x', CreateDateTime(DMY2Date(4, 2, Date2DMY(WorkDate(), 3)), 000000T));
        Reads('0204x', CreateDateTime(DMY2Date(4, 2, Date2DMY(WorkDate(), 3)), 000000T));
        Reads('5:06', CreateDateTime(DMY2Date(6, 5, Date2DMY(WorkDate(), 3)), 000000T));
        Reads('5:06PM', CreateDateTime(DMY2Date(6, 5, Date2DMY(WorkDate(), 3)), 000000T));
        Reads('5:06:07', CreateDateTime(DMY2Date(6, 5, 2007), 000000T));
        Reads('5h', CreateDateTime(DMY2Date(5, Date2DMY(WorkDate(), 2), Date2DMY(WorkDate(), 3)), 000000T));
        Reads('5pm', CreateDateTime(DMY2Date(5, Date2DMY(WorkDate(), 2), Date2DMY(WorkDate(), 3)), 000000T));
        Reads('5PM', CreateDateTime(DMY2Date(5, Date2DMY(WorkDate(), 2), Date2DMY(WorkDate(), 3)), 000000T));
        Reads('1.5', CreateDateTime(DMY2Date(5, 1, Date2DMY(WorkDate(), 3)), 000000T));
    end;

    [Test]
    procedure DateTimeControl_SetValue_DateOfDigits_Read()
    begin
        Initialize();
        Reads('0101', CreateDateTime(DMY2Date(1, 1, Date2DMY(WorkDate(), 3)), 000000T));
        Reads('0204', CreateDateTime(DMY2Date(4, 2, Date2DMY(WorkDate(), 3)), 000000T));
        Reads('101', CreateDateTime(DMY2Date(1, 10, Date2DMY(WorkDate(), 3)), 000000T));
        Reads('02042', CreateDateTime(DMY2Date(4, 2, 2002), 000000T));
        Reads('0204275', CreateDateTime(DMY2Date(4, 2, 275), 000000T));
        Reads('02042027', CreateDateTime(DMY2Date(4, 2, 2027), 000000T));
        Reads('020400', CreateDateTime(DMY2Date(4, 2, 2000), 000000T));
        Reads('0204 17:06', CreateDateTime(DMY2Date(4, 2, Date2DMY(WorkDate(), 3)), 170600T));
        Reads('0204 5 PM', CreateDateTime(DMY2Date(4, 2, Date2DMY(WorkDate(), 3)), 170000T));
        Reads('0204 1706', CreateDateTime(DMY2Date(4, 2, Date2DMY(WorkDate(), 3)), 170600T));
        Reads('02042027 5 PM', CreateDateTime(DMY2Date(4, 2, 2027), 170000T));
        Reads('2/2027', CreateDateTime(DMY2Date(20, 2, 2027), 000000T));
        Reads('3/2027', CreateDateTime(DMY2Date(20, 3, 2027), 000000T));
        Reads('2/1999', CreateDateTime(DMY2Date(19, 2, 1999), 000000T));
        Reads('2/2028', CreateDateTime(DMY2Date(20, 2, 2028), 000000T));
        Reads('2027/02', CreateDateTime(DMY2Date(1, 2, 2027), 000000T));
        Reads('2027-02', CreateDateTime(DMY2Date(1, 2, 2027), 000000T));
        Reads('2/004', CreateDateTime(DMY2Date(1, 2, 4), 000000T));
        Reads('002/04', CreateDateTime(DMY2Date(1, 4, 2), 000000T));
    end;

    [Test]
    procedure DateTimeControl_SetValue_OtherTimes_Read()
    begin
        Initialize();
        Reads('02/04/27 100', CreateDateTime(DMY2Date(4, 2, 2027), 100000T));
        Reads('02/04/27 0', CreateDateTime(DMY2Date(4, 2, 2027), 000000T));
        Reads('02/04/27 23', CreateDateTime(DMY2Date(4, 2, 2027), 230000T));
        Reads('02/04/27 0 PM', CreateDateTime(DMY2Date(4, 2, 2027), 120000T));
        Reads('02/04/27 12 PM', CreateDateTime(DMY2Date(4, 2, 2027), 120000T));
        Reads('02/04/27 5PM', CreateDateTime(DMY2Date(4, 2, 2027), 170000T));
        Reads('02/04/27 5P', CreateDateTime(DMY2Date(4, 2, 2027), 170000T));
        Reads('02/04/27 5.06', CreateDateTime(DMY2Date(4, 2, 2027), 050600T));
        Reads('02/04/27 5,06', CreateDateTime(DMY2Date(4, 2, 2027), 050600T));
        Reads('02/04/27 5-06', CreateDateTime(DMY2Date(4, 2, 2027), 050600T));
        Reads('02/04/27 5 06 PM', CreateDateTime(DMY2Date(4, 2, 2027), 170600T));
        Reads('02/04/27 5:060', CreateDateTime(DMY2Date(4, 2, 2027), 050600T));
        Reads('02/04/27 050607', CreateDateTime(DMY2Date(4, 2, 2027), 050607T));
        Reads('02/04/27 0506 PM', CreateDateTime(DMY2Date(4, 2, 2027), 170600T));
        Reads('02/04/27 12:00 A', CreateDateTime(DMY2Date(4, 2, 2027), 000000T));
        Reads('02/04/27 z', CreateDateTime(DMY2Date(4, 2, 2027), 000000T));
    end;

    [Test]
    procedure DateTimeControl_SetValueUnderGlobalLanguage1031_WordThatIsNoDate_NotEvaluated()
    var
        Before: Integer;
    begin
        Initialize();
        Before := GlobalLanguage();
        GlobalLanguage(1031);
        NotEvaluated('noon');
        NotEvaluated('bad');
        NotEvaluated('x');
        NotEvaluated('b');
        NotEvaluated('c');
        NotEvaluated('c5');
        NotEvaluated('heute');
        NotEvaluated('HEUTE');
        NotEvaluated('heutex');
        NotEvaluated('to');
        NotEvaluated('tod');
        NotEvaluated('wo');
        NotEvaluated('work');
        NotEvaluated('monday');
        NotEvaluated('tue');
        NotEvaluated('tuesday');
        NotEvaluated('wed');
        NotEvaluated('friday');
        NotEvaluated('yesterday');
        NotEvaluated('morgen');
        NotEvaluated('gestern');
        NotEvaluated('sonnabend');
        NotEvaluated('montag x');
        NotEvaluated('arbeitsdatumx');
        NotEvaluated('ul');
        NotEvaluated('ultimo');
        NotEvaluated('ux');
        NotEvaluated('true');
        NotEvaluated('x 5');
        NotEvaluated('heute 17:06');
        NotEvaluated('h 25:00');
        NotEvaluated('h 13:00 PM');
        NotEvaluated('02/04/27 t');
        GlobalLanguage(Before);
    end;

    [Test]
    procedure DateTimeControl_SetValueUnderGlobalLanguage1031_GermanDayNames_Read()
    var
        Before: Integer;
    begin
        Initialize();
        Before := GlobalLanguage();
        GlobalLanguage(1031);
        Reads('he', CreateDateTime(Today(), 000000T));
        Reads('heut', CreateDateTime(Today(), 000000T));
        Reads('ar', CreateDateTime(WorkDate(), 000000T));
        Reads('arbeitsdat', CreateDateTime(WorkDate(), 000000T));
        Reads('h 17:06', CreateDateTime(Today(), 170600T));
        Reads('a 17:06', CreateDateTime(WorkDate(), 170600T));
        Reads('heut 17:06', CreateDateTime(Today(), 170600T));
        Reads('m', CreateDateTime(WeekDay(1), 000000T));
        Reads('mo', CreateDateTime(WeekDay(1), 000000T));
        Reads('montag', CreateDateTime(WeekDay(1), 000000T));
        Reads('monta', CreateDateTime(WeekDay(1), 000000T));
        Reads('d1', CreateDateTime(DWY2Date(2, 1, Date2DMY(WorkDate(), 3)), 000000T));
        Reads('di', CreateDateTime(WeekDay(2), 000000T));
        Reads('die', CreateDateTime(WeekDay(2), 000000T));
        Reads('dienstag', CreateDateTime(WeekDay(2), 000000T));
        Reads('mi', CreateDateTime(WeekDay(3), 000000T));
        Reads('mittwoch', CreateDateTime(WeekDay(3), 000000T));
        Reads('do', CreateDateTime(WeekDay(4), 000000T));
        Reads('donnerstag', CreateDateTime(WeekDay(4), 000000T));
        Reads('fr', CreateDateTime(WeekDay(5), 000000T));
        Reads('fre', CreateDateTime(WeekDay(5), 000000T));
        Reads('freitag', CreateDateTime(WeekDay(5), 000000T));
        Reads('sa', CreateDateTime(WeekDay(6), 000000T));
        Reads('sam', CreateDateTime(WeekDay(6), 000000T));
        Reads('samstag', CreateDateTime(WeekDay(6), 000000T));
        Reads('s', CreateDateTime(WeekDay(7), 000000T));
        Reads('so', CreateDateTime(WeekDay(7), 000000T));
        Reads('sonntag', CreateDateTime(WeekDay(7), 000000T));
        Reads('tu', CreateDateTime(WeekDay(2), 000000T));
        Reads('we', CreateDateTime(WeekDay(3), 000000T));
        Reads('th', CreateDateTime(WeekDay(4), 000000T));
        Reads('su', CreateDateTime(WeekDay(7), 000000T));
        GlobalLanguage(Before);
    end;

    [Test]
    procedure DateTimeControl_SetValueUnderGlobalLanguage1031_ClosingDateLetter_ClosingDateRefused()
    var
        Before: Integer;
    begin
        Initialize();
        Before := GlobalLanguage();
        GlobalLanguage(1031);
        ClosingDateRefused('u');
        ClosingDateRefused('u 5');
        ClosingDateRefused('u5');
        ClosingDateRefused('u02/04/27');
        GlobalLanguage(Before);
    end;

    [Test]
    procedure DateTimeControl_SetValueUnderGlobalLanguage1031_DigitsRefused_AsUnder1033()
    var
        Before: Integer;
    begin
        Initialize();
        Before := GlobalLanguage();
        GlobalLanguage(1031);
        NotEvaluated('13/04');
        NotEvaluated('2/32');
        NotEvaluated('45');
        NotEvaluated('0');
        NotEvaluated('1304');
        NotEvaluated('13/04/27 5 PM');
        NotEvaluated('02/04/27 24');
        NotValid('02/04/27 13 PM');
        NotEvaluated('02/04/27 noon');
        NotValid('5 PM');
        NotValid('17:06');
        NotEvaluated('25:00');
        NotEvaluated('5:06 P');
        NotEvaluated('2/4 PM');
        NotValid('2/4 24');
        NotValid('2/4/02027');
        NotEvaluated('02/04/12027');
        NotValid('2027/02/04');
        NotEvaluated('?');
        NotValid('Feb 4 2027');
        GlobalLanguage(Before);
    end;

    [Test]
    procedure DateTimeControl_SetValue_MissingPartsOfTheDate_ComeFromTheWorkDate()
    var
        Before: Date;
    begin
        Initialize();
        Before := WorkDate();
        WorkDate(20280215D);
        Reads('5', CreateDateTime(20280205D, 000000T));
        Reads('2/4', CreateDateTime(20280204D, 000000T));
        Reads('2/29', CreateDateTime(20280229D, 000000T));
        Reads('0204', CreateDateTime(20280204D, 000000T));
        Reads('5:06', CreateDateTime(20280506D, 000000T));
        Reads('mon', CreateDateTime(20280214D, 000000T));
        Reads('sun', CreateDateTime(20280220D, 000000T));
        WorkDate(Before);
    end;

    [Test]
    procedure DateTimeControl_SetValue_DayTheMonthOfTheWorkDateLacks_NotEvaluated()
    var
        Before: Date;
    begin
        Initialize();
        Before := WorkDate();
        WorkDate(20270215D);
        NotEvaluated('29');
        NotEvaluated('30');
        NotEvaluated('31');
        NotEvaluated('2/29');
        NotEvaluated('0229');
        WorkDate(Before);
    end;

    [Test]
    procedure DateTimeControl_SetValue_FormsOfOneText_Read()
    begin
        Initialize();
        // The Tuesday of week 1.
        Reads('t1', CreateDateTime(DWY2Date(2, 1, Date2DMY(WorkDate(), 3)), 000000T));
        Reads('t-1', CreateDateTime(DWY2Date(2, 1, Date2DMY(WorkDate(), 3)), 000000T));
        Reads('t/1', CreateDateTime(DWY2Date(2, 1, Date2DMY(WorkDate(), 3)), 000000T));
        Reads('02/04/27 -5', CreateDateTime(DMY2Date(4, 2, 2027), 050000T));
        Reads('02/04/27 +5', CreateDateTime(DMY2Date(3, 2, 2027), 190000T));
        Reads('2027-02-04Z', CreateDateTime(DMY2Date(4, 2, 2027), 000000T));
        Reads('2027-02-04T17:06:00Z', CreateDateTime(DMY2Date(4, 2, 2027), 170600T));
        Reads('2027-02-04-05', CreateDateTime(DMY2Date(4, 2, 2027), 050000T));
        Reads('1304 5', CreateDateTime(DMY2Date(1, 5, 1304), 000000T));
        Reads('1304 5 6', CreateDateTime(DMY2Date(6, 5, 1304), 000000T));
        Reads('0230 5 6', CreateDateTime(DMY2Date(6, 5, 230), 000000T));
        Reads('02/04/27 17:06 z', CreateDateTime(DMY2Date(4, 2, 2027), 170600T));
        Reads('02/04/27 5:06 PM z', CreateDateTime(DMY2Date(4, 2, 2027), 170600T));
    end;

    local procedure Initialize()
    var
        Row: Record "TP DateTime Text Row";
    begin
        Row.DeleteAll();
    end;

    local procedure Reads(Input: Text; Expected: DateTime)
    var
        Pg: TestPage "TP DateTime Text Card";
    begin
        Pg.OpenEdit();
        Pg.DtVarCtl.SetValue(Input);
        Assert.AreEqual(Format(DT2Date(Expected), 0, 9) + ' ' + Format(DT2Time(Expected), 0, 9), Pg.StoredCtl.Value(), Input);
        Pg.Close();
    end;

    // The English name of the weekday that is Offset days after today's, whole or its first three letters.
    local procedure DayName(Offset: Integer; Whole: Boolean): Text
    var
        Name: Text;
    begin
        case Date2DWY(Today() + Offset, 1) of
            1:
                Name := 'monday';
            2:
                Name := 'tuesday';
            3:
                Name := 'wednesday';
            4:
                Name := 'thursday';
            5:
                Name := 'friday';
            6:
                Name := 'saturday';
            7:
                Name := 'sunday';
        end;
        if Whole then
            exit(Name);
        exit(CopyStr(Name, 1, 3));
    end;

    // Today's weekday as German writes it, whole or short (mo).
    local procedure GermanDayNameOfToday(Whole: Boolean): Text
    var
        Names: List of [Text];
        Name: Text;
    begin
        Names.AddRange('montag', 'dienstag', 'mittwoch', 'donnerstag', 'freitag', 'samstag', 'sonntag');
        Name := Names.Get(Date2DWY(Today(), 1));
        if Whole then
            exit(Name);
        exit(CopyStr(Name, 1, 2));
    end;

    // Days back from Tuesday, February 15 2028: that Tuesday, the Monday before it, a Sunday a year earlier.
    local procedure SomeOffsets() Offsets: List of [Integer]
    begin
        Offsets.AddRange(0, 1, 373);
    end;

    // Monday is day 1 of the week of the work date.
    local procedure WeekDay(Day: Integer): Date
    begin
        exit(CalcDate('<-CW>', WorkDate()) + Day - 1);
    end;

    local procedure NotEvaluated(Input: Text)
    begin
        if GlobalLanguage() = 1031 then
            Refused(Input, StrSubstNo('Der Wert „%1“ kann nicht in Typ DateTime ausgewertet werden.', Input))
        else
            Refused(Input, StrSubstNo('The value "%1" can''t be evaluated into type DateTime.', Input));
    end;

    local procedure NotValid(Input: Text)
    begin
        if GlobalLanguage() = 1031 then
            Refused(Input, 'Das Datum ist ungültig.')
        else
            Refused(Input, 'The date is not valid.');
    end;

    local procedure ClosingDateRefused(Input: Text)
    begin
        if GlobalLanguage() = 1031 then
            Refused(Input, 'Hier kann kein Ultimodatum angegeben werden.')
        else
            Refused(Input, 'Cannot specify a closing date.');
    end;

    local procedure Refused(Input: Text; Reason: Text)
    var
        Pg: TestPage "TP DateTime Text Card";
        Expected: Text;
    begin
        Expected := StrSubstNo('Your entry of ''%1'' is not an acceptable value for ''DtVarCtl''. %2', Input, Reason);
        if GlobalLanguage() = 1031 then
            Expected := 'Überprüfungsfehler für das Feld ''DtVarCtl''. Fehlermeldung: ' + Expected
        else
            Expected := 'Validation error for Field: DtVarCtl,  Message = ''' + Expected + '''';
        Pg.OpenEdit();
        asserterror Pg.DtVarCtl.SetValue(Input);
        Assert.AreEqual(Expected, GetLastErrorText(), Input);
        Assert.AreEqual('TestValidation', GetLastErrorCode(), Input);
        Pg.Close();
    end;
}
