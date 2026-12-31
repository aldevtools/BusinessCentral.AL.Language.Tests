// Report.SaveAs(Xml): the header field BCReportInformation/ReportRequest/DateAndTime.
//
// It is a text in the dataset language (the root's `language` attribute): the long date of that culture, a space
// and the time with seconds. FormatRegion does not change it, neither from the property nor from the variable.
// The tests format the text themselves, from the weekday and month names of AL `Format` under that language, and
// accept each second from one second before the SaveAs to the moment after it.
//
// Measured on a day with two digits and an hour with two digits. A day of one digit is therefore accepted with and
// without a leading zero, and so is an hour of one digit. Not measured: the time zone of the text (the test session
// is UTC), and the file that TestRequestPage.SaveAsXml writes (it has no BCReportInformation block).
//
// local object: the two reports are under test (one carries the FormatRegion property). No test writes a table.

report 87200 "Rpt Header DateTime"
{
    DefaultRenderingLayout = Custom1;

    dataset
    {
        dataitem(I; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(Number; Number) { }
        }
    }
    rendering
    {
        layout(Custom1)
        {
            Type = Custom;
            LayoutFile = './_fixtures/layouts/TestReportHeaderDateTime.rlblayout';
            MimeType = 'application/x-rlb-layout';
        }
    }
}

report 87201 "Rpt Header DateTime Fr"
{
    DefaultRenderingLayout = Custom1;
    FormatRegion = 'fr-FR';

    dataset
    {
        dataitem(I; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(Number; Number) { }
        }
    }
    rendering
    {
        layout(Custom1)
        {
            Type = Custom;
            LayoutFile = './_fixtures/layouts/TestReportHeaderDateTime.rlblayout';
            MimeType = 'application/x-rlb-layout';
        }
    }
}

codeunit 87202 "Test Report Header DateTime"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        TempBlob: Codeunit "Temp Blob";
        Before: DateTime;
        After: DateTime;

    [Test]
    procedure Header_DateAndTime_EnUS_WeekdayMonthDayYear12HourClock()
    begin
        CheckHeader(SaveWithVariable(1033, ''), 1033, 'en-US');
    end;

    [Test]
    procedure Header_DateAndTime_EnGB_DayMonthYearWithoutWeekday()
    begin
        CheckHeader(SaveWithVariable(2057, ''), 2057, 'en-GB');
    end;

    [Test]
    procedure Header_DateAndTime_DeDE_WeekdayCommaDayDot()
    begin
        CheckHeader(SaveWithVariable(1031, ''), 1031, 'de-DE');
    end;

    [Test]
    procedure Header_DateAndTime_DeAT_AsDeDE()
    begin
        CheckHeader(SaveWithVariable(3079, ''), 3079, 'de-AT');
    end;

    [Test]
    procedure Header_DateAndTime_FrFR_WeekdayDayMonthYear()
    begin
        CheckHeader(SaveWithVariable(1036, ''), 1036, 'fr-FR');
    end;

    [Test]
    procedure Header_DateAndTime_NlNL_WeekdayDayMonthYear()
    begin
        CheckHeader(SaveWithVariable(1043, ''), 1043, 'nl-NL');
    end;

    [Test]
    procedure Header_DateAndTime_DaDK_WeekdayDenDayDot()
    begin
        CheckHeader(SaveWithVariable(1030, ''), 1030, 'da-DK');
    end;

    [Test]
    procedure Header_DateAndTime_SvSE_DenDayMonthYear()
    begin
        CheckHeader(SaveWithVariable(1053, ''), 1053, 'sv-SE');
    end;

    [Test]
    procedure Header_DateAndTime_FormatRegionVariable_DoesNotDecide()
    begin
        CheckHeader(SaveWithVariable(1031, 'en-US'), 1031, 'de-DE');
        CheckHeader(SaveWithVariable(1033, 'de-DE'), 1033, 'en-US');
    end;

    [Test]
    procedure Header_DateAndTime_FormatRegionProperty_DoesNotDecide()
    var
        FrReport: Report "Rpt Header DateTime Fr";
        OutStr: OutStream;
    begin
        Clear(TempBlob);
        TempBlob.CreateOutStream(OutStr, TextEncoding::UTF8);
        FrReport.UseRequestPage(false);
        FrReport.Language := 1031;
        Before := CurrentDateTime();
        FrReport.SaveAs('', ReportFormat::Xml, OutStr);
        After := CurrentDateTime();
        CheckHeader(ReadBlob(), 1031, 'de-DE');
    end;

    [Test]
    procedure Header_DateAndTime_ReportLanguageBeatsSessionLanguage()
    var
        SessionLanguage: Integer;
        Xml: Text;
    begin
        SessionLanguage := GlobalLanguage();
        GlobalLanguage(1036);
        Xml := SaveWithVariable(1031, '');
        GlobalLanguage(SessionLanguage);
        CheckHeader(Xml, 1031, 'de-DE');
    end;

    [Test]
    procedure Header_DateAndTime_StaticSaveAs_UsesSessionLanguage()
    var
        SessionLanguage: Integer;
        OutStr: OutStream;
    begin
        SessionLanguage := GlobalLanguage();
        GlobalLanguage(1031);
        Clear(TempBlob);
        TempBlob.CreateOutStream(OutStr, TextEncoding::UTF8);
        Before := CurrentDateTime();
        Report.SaveAs(Report::"Rpt Header DateTime", '', ReportFormat::Xml, OutStr);
        After := CurrentDateTime();
        GlobalLanguage(SessionLanguage);
        CheckHeader(ReadBlob(), 1031, 'de-DE');
    end;

    [Test]
    [HandlerFunctions('HeaderRequestPageHandler')]
    procedure Header_DateAndTime_RunRequestPageParameters_UsesSessionLanguage()
    var
        SessionLanguage: Integer;
        Parameters: Text;
        OutStr: OutStream;
    begin
        SessionLanguage := GlobalLanguage();
        GlobalLanguage(1031);
        Parameters := Report.RunRequestPage(Report::"Rpt Header DateTime");
        Clear(TempBlob);
        TempBlob.CreateOutStream(OutStr, TextEncoding::UTF8);
        Before := CurrentDateTime();
        Report.SaveAs(Report::"Rpt Header DateTime", Parameters, ReportFormat::Xml, OutStr);
        After := CurrentDateTime();
        GlobalLanguage(SessionLanguage);
        CheckHeader(ReadBlob(), 1031, 'de-DE');
    end;

    [Test]
    procedure Header_OtherRequestFields_DoNotFollowTheLanguage()
    var
        English: Text;
        German: Text;
    begin
        English := SaveWithVariable(1033, '');
        German := SaveWithVariable(1031, '');
        CheckSame(English, German, 'TenantEntraId');
        CheckSame(English, German, 'EnvironmentName');
        CheckSame(English, German, 'EnvironmentType');
        CheckSame(English, German, 'CompanyName');
        CheckSame(English, German, 'CompanyDisplayName');
        CheckSame(English, German, 'CompanyId');
        CheckSame(English, German, 'UserName');
    end;

    [RequestPageHandler]
    procedure HeaderRequestPageHandler(var RequestPage: TestRequestPage "Rpt Header DateTime")
    begin
        RequestPage.OK().Invoke();
    end;

    local procedure SaveWithVariable(Language: Integer; FormatRegion: Text): Text
    var
        HeaderReport: Report "Rpt Header DateTime";
        OutStr: OutStream;
    begin
        Clear(TempBlob);
        TempBlob.CreateOutStream(OutStr, TextEncoding::UTF8);
        HeaderReport.UseRequestPage(false);
        HeaderReport.Language := Language;
        if FormatRegion <> '' then
            HeaderReport.FormatRegion := FormatRegion;
        Before := CurrentDateTime();
        HeaderReport.SaveAs('', ReportFormat::Xml, OutStr);
        After := CurrentDateTime();
        exit(ReadBlob());
    end;

    local procedure ReadBlob(): Text
    var
        InStr: InStream;
        Line: Text;
        Xml: TextBuilder;
    begin
        TempBlob.CreateInStream(InStr, TextEncoding::UTF8);
        while not InStr.EOS() do begin
            InStr.ReadText(Line);
            Xml.AppendLine(Line);
        end;
        exit(Xml.ToText());
    end;

    local procedure Element(Xml: Text; Name: Text): Text
    var
        Start: Integer;
        Stop: Integer;
    begin
        Start := StrPos(Xml, '<' + Name + '>');
        Stop := StrPos(Xml, '</' + Name + '>');
        if (Start = 0) or (Stop = 0) then
            Error('The dataset has no element %1: %2', Name, CopyStr(Xml, 1, 800));
        Start += StrLen(Name) + 2;
        exit(CopyStr(Xml, Start, Stop - Start));
    end;

    local procedure CheckSame(First: Text; Second: Text; Name: Text)
    begin
        if Element(First, Name) <> Element(Second, Name) then
            Error('%1 differs between the languages: %2 and %3', Name, Element(First, Name), Element(Second, Name));
    end;

    local procedure CheckHeader(Xml: Text; Language: Integer; CultureName: Text)
    var
        Actual: Text;
        Moment: DateTime;
    begin
        if Element(Xml, 'Language') <> CultureName then
            Error('Language is %1, expected %2', Element(Xml, 'Language'), CultureName);
        Actual := Element(Xml, 'DateAndTime');
        // every second from the one before the SaveAs to the one in which it returned
        Moment := Before - 1000;
        repeat
            if Matches(Actual, Language, Moment) then
                exit;
            Moment += 1000;
        until Moment > After + 999;
        Error('DateAndTime for language %1 is "%2", expected a text like "%3"', Language, Actual, Expected(Language, After, false, false));
    end;

    local procedure Matches(Actual: Text; Language: Integer; Moment: DateTime): Boolean
    begin
        exit(
            (Actual = Expected(Language, Moment, false, false)) or (Actual = Expected(Language, Moment, true, false)) or
            (Actual = Expected(Language, Moment, false, true)) or (Actual = Expected(Language, Moment, true, true)));
    end;

    local procedure Expected(Language: Integer; Moment: DateTime; PadDay: Boolean; PadHour: Boolean): Text
    var
        SessionLanguage: Integer;
        OnDate: Date;
        Weekday: Text;
        Month: Text;
        Day: Text;
        Year: Text;
        Milliseconds: Integer;
        Hour: Integer;
        ClockHour: Integer;
        HourText: Text;
        Rest: Text;
    begin
        OnDate := DT2Date(Moment);
        SessionLanguage := GlobalLanguage();
        GlobalLanguage(Language);
        Weekday := Format(OnDate, 0, '<Weekday Text>');
        Month := Format(OnDate, 0, '<Month Text>');
        GlobalLanguage(SessionLanguage);

        Day := Format(Date2DMY(OnDate, 1), 0, 9);
        if PadDay then
            Day := TwoDigits(Date2DMY(OnDate, 1));
        Year := Format(Date2DMY(OnDate, 3), 0, 9);

        Milliseconds := DT2Time(Moment) - 000000T;
        Hour := Milliseconds div 3600000;
        ClockHour := Hour;
        if Language = 1033 then begin
            ClockHour := Hour mod 12;
            if ClockHour = 0 then
                ClockHour := 12;
        end;
        // The hour has two digits, except in en-US.
        if (Language = 1033) = PadHour then
            HourText := TwoDigits(ClockHour)
        else
            HourText := Format(ClockHour, 0, 9);
        Rest := HourText + ':' + TwoDigits((Milliseconds div 60000) mod 60) + ':' + TwoDigits((Milliseconds div 1000) mod 60);
        if Language = 1033 then
            if Hour < 12 then
                Rest += ' AM'
            else
                Rest += ' PM';

        case Language of
            1033:
                exit(Weekday + ', ' + Month + ' ' + Day + ', ' + Year + ' ' + Rest);
            1031, 3079:
                exit(Weekday + ', ' + Day + '. ' + Month + ' ' + Year + ' ' + Rest);
            1036, 1043:
                exit(Weekday + ' ' + Day + ' ' + Month + ' ' + Year + ' ' + Rest);
            1030:
                exit(Weekday + ' den ' + Day + '. ' + Month + ' ' + Year + ' ' + Rest);
            2057:
                exit(Day + ' ' + Month + ' ' + Year + ' ' + Rest);
            1053:
                exit('den ' + Day + ' ' + Month + ' ' + Year + ' ' + Rest);
        end;
        Error('No pattern for language %1', Language);
    end;

    local procedure TwoDigits(Value: Integer): Text
    begin
        if Value < 10 then
            exit('0' + Format(Value, 0, 9));
        exit(Format(Value, 0, 9));
    end;
}
