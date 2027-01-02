// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-evaluate-joker-text-integer-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own test codeunit 74074
// Probe (al-runner issues 8643 and 8644): Evaluate of a short US date (MM/DD/YY) into DateTime without a number and with number 0
//   (8643: 02/01/25, 01/01/25, 12/31/24, 01/01/28), and Evaluate of a date with a time (01/04/25 12:00 PM) into Date (8644).
// Area: texts of the forms M/D/YY, MM/DD/YY, MM/DD/YYYY, with and without a time (h:mm AM/PM, hh:mm, hh:mm:ss), a day or month that
//   does not exist, a time past 23:59, a time that is not one; targets Date and DateTime; no number, number 0 and number 9; the
//   Boolean-return form (return value, value, whether a last error is left) and the statement form (value or error text and code);
//   the reporter's two-step ParseDate procedure.
// The `EveryTimeTail` tests (al-runner issue 10765) cross the three date forms and five dates that do not exist (month 00, month 13,
//   02/30, day 00, day 32) with nine texts after the date (12:00 PM, 12:00 AM, 1:20 AM, 13:00 PM, two blanks, 23:59:59, 25:00, noon, T12:00), for both
//   targets and both call forms, without a number and with number 0.
//   The same nine texts after four-digit years (1899, 1900, 1999, 2000, 2099, 2100) and after ten more dates that do not exist (day 33,
//   day 99, month 14, month 99, 04/31, and a month 00, 13 or 99 together with a day 00, 32 or 99).
//   Numbers 1 and 2 are compared with no number over eleven of these dates.
//   They are full matrices, so some cells of 01/04/25 into a Date are also in `Date_WithTime_NoNumber_Return` and `Date_WithTime_Number0_Return`.
// Settings: date texts are read with the session's regional settings and DateTime texts in the session's time zone. The test
//   `Settings_OfTheSession` records them (the format of a known date and DateTime, GlobalLanguage, WindowsLanguage); every other
//   cell holds only under these settings.
// Existing pins: datatypes/system/format/P86Eval.al (DateTime from a date with a time; Date from 01/15/2024 and 1/15/24),
//   datatypes/system/data-type/TestFormatEvaluateTextContracts.al (two-digit year window into Date).
// Facts: see the Expect lines; the values were observed on BC and converted, never typed by hand.
// BC versions: 27.5, 28.5, 29.0

codeunit 74074 "FE ShortUsDate Tests"
{
    Subtype = Test;

    local procedure RDate(Txt: Text; Fmt: Integer): Text
    var
        V: Date;
        Ok: Boolean;
    begin
        V := 0D;
        ClearLastError();
        if Fmt < 0 then
            Ok := Evaluate(V, Txt)
        else
            Ok := Evaluate(V, Txt, Fmt);
        exit(Format(Ok) + '|' + Format(V, 0, 9) + '|lasterr=' + GetLastErrorCode());
    end;

    local procedure RDT(Txt: Text; Fmt: Integer): Text
    var
        V: DateTime;
        Ok: Boolean;
    begin
        V := 0DT;
        ClearLastError();
        if Fmt < 0 then
            Ok := Evaluate(V, Txt)
        else
            Ok := Evaluate(V, Txt, Fmt);
        exit(Format(Ok) + '|' + Format(V, 0, 9) + '|lasterr=' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryDate(Txt: Text; Fmt: Integer; var V: Date)
    begin
        if Fmt < 0 then
            Evaluate(V, Txt)
        else
            Evaluate(V, Txt, Fmt);
    end;

    [TryFunction]
    local procedure TryDT(Txt: Text; Fmt: Integer; var V: DateTime)
    begin
        if Fmt < 0 then
            Evaluate(V, Txt)
        else
            Evaluate(V, Txt, Fmt);
    end;

    local procedure EDate(Txt: Text; Fmt: Integer): Text
    var
        V: Date;
    begin
        V := 0D;
        ClearLastError();
        if TryDate(Txt, Fmt, V) then
            exit('ok|' + Format(V, 0, 9));
        exit('err:' + GetLastErrorText() + '|' + GetLastErrorCode() + '|' + Format(V, 0, 9));
    end;

    local procedure EDT(Txt: Text; Fmt: Integer): Text
    var
        V: DateTime;
    begin
        V := 0DT;
        ClearLastError();
        if TryDT(Txt, Fmt, V) then
            exit('ok|' + Format(V, 0, 9));
        exit('err:' + GetLastErrorText() + '|' + GetLastErrorCode() + '|' + Format(V, 0, 9));
    end;

    // The reporter's procedure (al-runner issue 8643), unchanged apart from the names.
    local procedure ParseDate(Value: Text; var EnteredDate: Date)
    var
        AsDateTime: DateTime;
    begin
        if Evaluate(EnteredDate, Value) then
            exit;
        if Evaluate(AsDateTime, Value) then
            EnteredDate := DT2Date(AsDateTime);
    end;

    // The same without the first Evaluate (the mutant of issue 8643).
    local procedure ParseDateViaDateTime(Value: Text; var EnteredDate: Date)
    var
        AsDateTime: DateTime;
    begin
        if Evaluate(AsDateTime, Value) then
            EnteredDate := DT2Date(AsDateTime);
    end;

    local procedure ShortDates(var Observer: Codeunit "Probe Observer"; ToDateTime: Boolean; Fmt: Integer)
    begin
        Cell(Observer, '02/01/25', ToDateTime, Fmt);
        Cell(Observer, '01/01/25', ToDateTime, Fmt);
        Cell(Observer, '12/31/24', ToDateTime, Fmt);
        Cell(Observer, '01/01/28', ToDateTime, Fmt);
        Cell(Observer, '1/4/25', ToDateTime, Fmt);
        Cell(Observer, '01/04/2025', ToDateTime, Fmt);
        Cell(Observer, '12/31/29', ToDateTime, Fmt);
        Cell(Observer, '01/01/30', ToDateTime, Fmt);
        Cell(Observer, '13/01/25', ToDateTime, Fmt);
        Cell(Observer, '02/30/25', ToDateTime, Fmt);
        Cell(Observer, '00/01/25', ToDateTime, Fmt);
        Cell(Observer, '010425', ToDateTime, Fmt);
        Cell(Observer, '01-04-25', ToDateTime, Fmt);
    end;

    local procedure DatesWithTime(var Observer: Codeunit "Probe Observer"; ToDateTime: Boolean; Fmt: Integer)
    begin
        Cell(Observer, '01/04/25 12:00 PM', ToDateTime, Fmt);
        Cell(Observer, '01/04/25 12:00 AM', ToDateTime, Fmt);
        Cell(Observer, '1/4/25 1:20 AM', ToDateTime, Fmt);
        Cell(Observer, '01/04/2025 12:00 PM', ToDateTime, Fmt);
        Cell(Observer, '01/04/25 12:00', ToDateTime, Fmt);
        Cell(Observer, '01/04/25 23:59:59', ToDateTime, Fmt);
        Cell(Observer, '01/04/25 00:00', ToDateTime, Fmt);
        Cell(Observer, '01/04/25 25:00', ToDateTime, Fmt);
        Cell(Observer, '01/04/25 13:00 PM', ToDateTime, Fmt);
        Cell(Observer, '01/04/25 noon', ToDateTime, Fmt);
        Cell(Observer, '13/04/25 12:00 PM', ToDateTime, Fmt);
        Cell(Observer, '01/04/25  12:00 PM', ToDateTime, Fmt);
        Cell(Observer, '01/04/25T12:00', ToDateTime, Fmt);
    end;

    local procedure Cell(var Observer: Codeunit "Probe Observer"; Txt: Text; ToDateTime: Boolean; Fmt: Integer)
    begin
        if ToDateTime then
            Observer.Observe(Txt, RDT(Txt, Fmt))
        else
            Observer.Observe(Txt, RDate(Txt, Fmt));
    end;

    local procedure StatementCell(var Observer: Codeunit "Probe Observer"; Txt: Text; ToDateTime: Boolean; Fmt: Integer)
    begin
        if ToDateTime then
            Observer.Observe(Txt, EDT(Txt, Fmt))
        else
            Observer.Observe(Txt, EDate(Txt, Fmt));
    end;

    local procedure StatementTexts(var Observer: Codeunit "Probe Observer"; ToDateTime: Boolean; Fmt: Integer)
    begin
        StatementCell(Observer, '02/01/25', ToDateTime, Fmt);
        StatementCell(Observer, '13/01/25', ToDateTime, Fmt);
        StatementCell(Observer, '02/30/25', ToDateTime, Fmt);
        StatementCell(Observer, '01/04/25 12:00 PM', ToDateTime, Fmt);
        StatementCell(Observer, '01/04/25 25:00', ToDateTime, Fmt);
        StatementCell(Observer, '01/04/25 noon', ToDateTime, Fmt);
        StatementCell(Observer, '13/04/25 12:00 PM', ToDateTime, Fmt);
    end;

    [Test]
    procedure Settings_OfTheSession()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('format date', Format(DMY2Date(4, 1, 2025)));
        Observer.Observe('format datetime', Format(CreateDateTime(DMY2Date(4, 1, 2025), 120000T)));
        Observer.Observe('local noon in utc', Format(CreateDateTime(DMY2Date(4, 1, 2025), 120000T), 0, 9));
        Observer.Observe('globallanguage', Format(GlobalLanguage()));
        Observer.Observe('windowslanguage', Format(WindowsLanguage()));
        Observer.Expect('format date', '01/04/25');
        Observer.Expect('format datetime', '01/04/25 12:00 PM');
        Observer.Expect('local noon in utc', '2025-01-04T12:00:00Z');
        Observer.Expect('globallanguage', '1033');
        Observer.Expect('windowslanguage', '1033');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_ShortDate_NoNumber_Return()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ShortDates(Observer, true, -1);
        Observer.Expect('02/01/25', 'Yes|2025-02-01T00:00:00Z|lasterr=');
        Observer.Expect('01/01/25', 'Yes|2025-01-01T00:00:00Z|lasterr=');
        Observer.Expect('12/31/24', 'Yes|2024-12-31T00:00:00Z|lasterr=');
        Observer.Expect('01/01/28', 'Yes|2028-01-01T00:00:00Z|lasterr=');
        Observer.Expect('1/4/25', 'Yes|2025-01-04T00:00:00Z|lasterr=');
        Observer.Expect('01/04/2025', 'Yes|2025-01-04T00:00:00Z|lasterr=');
        Observer.Expect('12/31/29', 'Yes|2029-12-31T00:00:00Z|lasterr=');
        Observer.Expect('01/01/30', 'Yes|2030-01-01T00:00:00Z|lasterr=');
        Observer.Expect('13/01/25', 'No||lasterr=Evaluate');
        Observer.Expect('02/30/25', 'No||lasterr=Evaluate');
        Observer.Expect('00/01/25', 'No||lasterr=Evaluate');
        Observer.Expect('010425', 'Yes|2025-01-04T00:00:00Z|lasterr=');
        Observer.Expect('01-04-25', 'Yes|2025-01-04T00:00:00Z|lasterr=');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_ShortDate_Number0_Return()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ShortDates(Observer, true, 0);
        Observer.Expect('02/01/25', 'Yes|2025-02-01T00:00:00Z|lasterr=');
        Observer.Expect('01/01/25', 'Yes|2025-01-01T00:00:00Z|lasterr=');
        Observer.Expect('12/31/24', 'Yes|2024-12-31T00:00:00Z|lasterr=');
        Observer.Expect('01/01/28', 'Yes|2028-01-01T00:00:00Z|lasterr=');
        Observer.Expect('1/4/25', 'Yes|2025-01-04T00:00:00Z|lasterr=');
        Observer.Expect('01/04/2025', 'Yes|2025-01-04T00:00:00Z|lasterr=');
        Observer.Expect('12/31/29', 'Yes|2029-12-31T00:00:00Z|lasterr=');
        Observer.Expect('01/01/30', 'Yes|2030-01-01T00:00:00Z|lasterr=');
        Observer.Expect('13/01/25', 'No||lasterr=Evaluate');
        Observer.Expect('02/30/25', 'No||lasterr=Evaluate');
        Observer.Expect('00/01/25', 'No||lasterr=Evaluate');
        Observer.Expect('010425', 'Yes|2025-01-04T00:00:00Z|lasterr=');
        Observer.Expect('01-04-25', 'Yes|2025-01-04T00:00:00Z|lasterr=');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_ShortDate_Number9_Return()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ShortDates(Observer, true, 9);
        Observer.Expect('02/01/25', 'No||lasterr=');
        Observer.Expect('01/01/25', 'No||lasterr=');
        Observer.Expect('12/31/24', 'No||lasterr=');
        Observer.Expect('01/01/28', 'No||lasterr=');
        Observer.Expect('1/4/25', 'No||lasterr=');
        Observer.Expect('01/04/2025', 'No||lasterr=');
        Observer.Expect('12/31/29', 'No||lasterr=');
        Observer.Expect('01/01/30', 'No||lasterr=');
        Observer.Expect('13/01/25', 'No||lasterr=');
        Observer.Expect('02/30/25', 'No||lasterr=');
        Observer.Expect('00/01/25', 'No||lasterr=');
        Observer.Expect('010425', 'No||lasterr=');
        Observer.Expect('01-04-25', 'No||lasterr=');
        Observer.Verify();
    end;

    [Test]
    procedure Date_ShortDate_NoNumber_Return()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ShortDates(Observer, false, -1);
        Observer.Expect('02/01/25', 'Yes|2025-02-01|lasterr=');
        Observer.Expect('01/01/25', 'Yes|2025-01-01|lasterr=');
        Observer.Expect('12/31/24', 'Yes|2024-12-31|lasterr=');
        Observer.Expect('01/01/28', 'Yes|2028-01-01|lasterr=');
        Observer.Expect('1/4/25', 'Yes|2025-01-04|lasterr=');
        Observer.Expect('01/04/2025', 'Yes|2025-01-04|lasterr=');
        Observer.Expect('12/31/29', 'Yes|2029-12-31|lasterr=');
        Observer.Expect('01/01/30', 'Yes|2030-01-01|lasterr=');
        Observer.Expect('13/01/25', 'No||lasterr=Evaluate');
        Observer.Expect('02/30/25', 'No||lasterr=Evaluate');
        Observer.Expect('00/01/25', 'No||lasterr=Evaluate');
        Observer.Expect('010425', 'Yes|2025-01-04|lasterr=');
        Observer.Expect('01-04-25', 'Yes|2025-01-04|lasterr=');
        Observer.Verify();
    end;

    [Test]
    procedure Date_ShortDate_Number0_Return()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ShortDates(Observer, false, 0);
        Observer.Expect('02/01/25', 'Yes|2025-02-01|lasterr=');
        Observer.Expect('01/01/25', 'Yes|2025-01-01|lasterr=');
        Observer.Expect('12/31/24', 'Yes|2024-12-31|lasterr=');
        Observer.Expect('01/01/28', 'Yes|2028-01-01|lasterr=');
        Observer.Expect('1/4/25', 'Yes|2025-01-04|lasterr=');
        Observer.Expect('01/04/2025', 'Yes|2025-01-04|lasterr=');
        Observer.Expect('12/31/29', 'Yes|2029-12-31|lasterr=');
        Observer.Expect('01/01/30', 'Yes|2030-01-01|lasterr=');
        Observer.Expect('13/01/25', 'No||lasterr=Evaluate');
        Observer.Expect('02/30/25', 'No||lasterr=Evaluate');
        Observer.Expect('00/01/25', 'No||lasterr=Evaluate');
        Observer.Expect('010425', 'Yes|2025-01-04|lasterr=');
        Observer.Expect('01-04-25', 'Yes|2025-01-04|lasterr=');
        Observer.Verify();
    end;

    [Test]
    procedure Date_WithTime_NoNumber_Return()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DatesWithTime(Observer, false, -1);
        Observer.Expect('01/04/25 12:00 PM', 'Yes|2025-01-04|lasterr=');
        Observer.Expect('01/04/25 12:00 AM', 'Yes|2025-01-04|lasterr=');
        Observer.Expect('1/4/25 1:20 AM', 'Yes|2025-01-04|lasterr=');
        Observer.Expect('01/04/2025 12:00 PM', 'Yes|2025-01-04|lasterr=');
        Observer.Expect('01/04/25 12:00', 'Yes|2025-01-04|lasterr=');
        Observer.Expect('01/04/25 23:59:59', 'Yes|2025-01-04|lasterr=');
        Observer.Expect('01/04/25 00:00', 'Yes|2025-01-04|lasterr=');
        Observer.Expect('01/04/25 25:00', 'Yes|2025-01-04|lasterr=');
        Observer.Expect('01/04/25 13:00 PM', 'Yes|2025-01-04|lasterr=');
        Observer.Expect('01/04/25 noon', 'Yes|2025-01-04|lasterr=');
        Observer.Expect('13/04/25 12:00 PM', 'No||lasterr=Evaluate');
        Observer.Expect('01/04/25  12:00 PM', 'Yes|2025-01-04|lasterr=');
        Observer.Expect('01/04/25T12:00', 'Yes|2025-01-04|lasterr=');
        Observer.Verify();
    end;

    [Test]
    procedure Date_WithTime_Number0_Return()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DatesWithTime(Observer, false, 0);
        Observer.Expect('01/04/25 12:00 PM', 'Yes|2025-01-04|lasterr=');
        Observer.Expect('01/04/25 12:00 AM', 'Yes|2025-01-04|lasterr=');
        Observer.Expect('1/4/25 1:20 AM', 'Yes|2025-01-04|lasterr=');
        Observer.Expect('01/04/2025 12:00 PM', 'Yes|2025-01-04|lasterr=');
        Observer.Expect('01/04/25 12:00', 'Yes|2025-01-04|lasterr=');
        Observer.Expect('01/04/25 23:59:59', 'Yes|2025-01-04|lasterr=');
        Observer.Expect('01/04/25 00:00', 'Yes|2025-01-04|lasterr=');
        Observer.Expect('01/04/25 25:00', 'Yes|2025-01-04|lasterr=');
        Observer.Expect('01/04/25 13:00 PM', 'Yes|2025-01-04|lasterr=');
        Observer.Expect('01/04/25 noon', 'Yes|2025-01-04|lasterr=');
        Observer.Expect('13/04/25 12:00 PM', 'No||lasterr=Evaluate');
        Observer.Expect('01/04/25  12:00 PM', 'Yes|2025-01-04|lasterr=');
        Observer.Expect('01/04/25T12:00', 'Yes|2025-01-04|lasterr=');
        Observer.Verify();
    end;

    [Test]
    procedure Date_WithTime_Number9_Return()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DatesWithTime(Observer, false, 9);
        Observer.Expect('01/04/25 12:00 PM', 'No||lasterr=');
        Observer.Expect('01/04/25 12:00 AM', 'No||lasterr=');
        Observer.Expect('1/4/25 1:20 AM', 'No||lasterr=');
        Observer.Expect('01/04/2025 12:00 PM', 'No||lasterr=');
        Observer.Expect('01/04/25 12:00', 'No||lasterr=');
        Observer.Expect('01/04/25 23:59:59', 'No||lasterr=');
        Observer.Expect('01/04/25 00:00', 'No||lasterr=');
        Observer.Expect('01/04/25 25:00', 'No||lasterr=');
        Observer.Expect('01/04/25 13:00 PM', 'No||lasterr=');
        Observer.Expect('01/04/25 noon', 'No||lasterr=');
        Observer.Expect('13/04/25 12:00 PM', 'No||lasterr=');
        Observer.Expect('01/04/25  12:00 PM', 'No||lasterr=');
        Observer.Expect('01/04/25T12:00', 'No||lasterr=');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_WithTime_NoNumber_Return()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DatesWithTime(Observer, true, -1);
        Observer.Expect('01/04/25 12:00 PM', 'Yes|2025-01-04T12:00:00Z|lasterr=');
        Observer.Expect('01/04/25 12:00 AM', 'Yes|2025-01-04T00:00:00Z|lasterr=');
        Observer.Expect('1/4/25 1:20 AM', 'Yes|2025-01-04T01:20:00Z|lasterr=');
        Observer.Expect('01/04/2025 12:00 PM', 'Yes|2025-01-04T12:00:00Z|lasterr=');
        Observer.Expect('01/04/25 12:00', 'Yes|2025-01-04T12:00:00Z|lasterr=');
        Observer.Expect('01/04/25 23:59:59', 'Yes|2025-01-04T23:59:59Z|lasterr=');
        Observer.Expect('01/04/25 00:00', 'Yes|2025-01-04T00:00:00Z|lasterr=');
        Observer.Expect('01/04/25 25:00', 'No||lasterr=Evaluate');
        Observer.Expect('01/04/25 13:00 PM', 'No||lasterr=DateInvalid');
        Observer.Expect('01/04/25 noon', 'No||lasterr=');
        Observer.Expect('13/04/25 12:00 PM', 'No||lasterr=Evaluate');
        Observer.Expect('01/04/25  12:00 PM', 'Yes|2025-01-04T12:00:00Z|lasterr=');
        Observer.Expect('01/04/25T12:00', 'Yes|2025-01-04T00:00:00Z|lasterr=');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_WithTime_Number0_Return()
    var
        Observer: Codeunit "Probe Observer";
    begin
        DatesWithTime(Observer, true, 0);
        Observer.Expect('01/04/25 12:00 PM', 'Yes|2025-01-04T12:00:00Z|lasterr=');
        Observer.Expect('01/04/25 12:00 AM', 'Yes|2025-01-04T00:00:00Z|lasterr=');
        Observer.Expect('1/4/25 1:20 AM', 'Yes|2025-01-04T01:20:00Z|lasterr=');
        Observer.Expect('01/04/2025 12:00 PM', 'Yes|2025-01-04T12:00:00Z|lasterr=');
        Observer.Expect('01/04/25 12:00', 'Yes|2025-01-04T12:00:00Z|lasterr=');
        Observer.Expect('01/04/25 23:59:59', 'Yes|2025-01-04T23:59:59Z|lasterr=');
        Observer.Expect('01/04/25 00:00', 'Yes|2025-01-04T00:00:00Z|lasterr=');
        Observer.Expect('01/04/25 25:00', 'No||lasterr=Evaluate');
        Observer.Expect('01/04/25 13:00 PM', 'No||lasterr=DateInvalid');
        Observer.Expect('01/04/25 noon', 'No||lasterr=');
        Observer.Expect('13/04/25 12:00 PM', 'No||lasterr=Evaluate');
        Observer.Expect('01/04/25  12:00 PM', 'Yes|2025-01-04T12:00:00Z|lasterr=');
        Observer.Expect('01/04/25T12:00', 'Yes|2025-01-04T00:00:00Z|lasterr=');
        Observer.Verify();
    end;

    [Test]
    procedure Date_Statement_NoNumber()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StatementTexts(Observer, false, -1);
        Observer.Expect('02/01/25', 'ok|2025-02-01');
        Observer.Expect('13/01/25', 'err:The format of the Date ''13/01/25'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|');
        Observer.Expect('02/30/25', 'err:The format of the Date ''02/30/25'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|');
        Observer.Expect('01/04/25 12:00 PM', 'ok|2025-01-04');
        Observer.Expect('01/04/25 25:00', 'ok|2025-01-04');
        Observer.Expect('01/04/25 noon', 'ok|2025-01-04');
        Observer.Expect('13/04/25 12:00 PM', 'err:The format of the Date ''13/04/25 12:00 PM'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|');
        Observer.Verify();
    end;

    [Test]
    procedure Date_Statement_Number0()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StatementTexts(Observer, false, 0);
        Observer.Expect('02/01/25', 'ok|2025-02-01');
        Observer.Expect('13/01/25', 'err:The format of the Date ''13/01/25'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|');
        Observer.Expect('02/30/25', 'err:The format of the Date ''02/30/25'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|');
        Observer.Expect('01/04/25 12:00 PM', 'ok|2025-01-04');
        Observer.Expect('01/04/25 25:00', 'ok|2025-01-04');
        Observer.Expect('01/04/25 noon', 'ok|2025-01-04');
        Observer.Expect('13/04/25 12:00 PM', 'err:The format of the Date ''13/04/25 12:00 PM'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate|');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Statement_NoNumber()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StatementTexts(Observer, true, -1);
        Observer.Expect('02/01/25', 'ok|2025-02-01T00:00:00Z');
        Observer.Expect('13/01/25', 'err:The value "13/01/25" can''t be evaluated into type DateTime.|Evaluate|');
        Observer.Expect('02/30/25', 'err:The value "02/30/25" can''t be evaluated into type DateTime.|Evaluate|');
        Observer.Expect('01/04/25 12:00 PM', 'ok|2025-01-04T12:00:00Z');
        Observer.Expect('01/04/25 25:00', 'err:The value "01/04/25 25:00" can''t be evaluated into type DateTime.|Evaluate|');
        Observer.Expect('01/04/25 noon', 'err:The value "01/04/25 noon" can''t be evaluated into type DateTime.|Evaluate|');
        Observer.Expect('13/04/25 12:00 PM', 'err:The value "13/04/25 12:00 PM" can''t be evaluated into type DateTime.|Evaluate|');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Statement_Number0()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StatementTexts(Observer, true, 0);
        Observer.Expect('02/01/25', 'ok|2025-02-01T00:00:00Z');
        Observer.Expect('13/01/25', 'err:The value "13/01/25" can''t be evaluated into type DateTime.|Evaluate|');
        Observer.Expect('02/30/25', 'err:The value "02/30/25" can''t be evaluated into type DateTime.|Evaluate|');
        Observer.Expect('01/04/25 12:00 PM', 'ok|2025-01-04T12:00:00Z');
        Observer.Expect('01/04/25 25:00', 'err:The value "01/04/25 25:00" can''t be evaluated into type DateTime.|Evaluate|');
        Observer.Expect('01/04/25 noon', 'err:The value "01/04/25 noon" can''t be evaluated into type DateTime.|Evaluate|');
        Observer.Expect('13/04/25 12:00 PM', 'err:The value "13/04/25 12:00 PM" can''t be evaluated into type DateTime.|Evaluate|');
        Observer.Verify();
    end;

    [Test]
    procedure ParseDate_ReporterProcedure()
    var
        Observer: Codeunit "Probe Observer";
        D: Date;
    begin
        D := 0D;
        ParseDate('02/01/25', D);
        Observer.Observe('both 02/01/25', Format(D, 0, 9));
        D := 0D;
        ParseDate('01/04/25 12:00 PM', D);
        Observer.Observe('both 01/04/25 12:00 PM', Format(D, 0, 9));
        D := 0D;
        ParseDateViaDateTime('02/01/25', D);
        Observer.Observe('datetime only 02/01/25', Format(D, 0, 9));
        D := 0D;
        ParseDateViaDateTime('12/31/24', D);
        Observer.Observe('datetime only 12/31/24', Format(D, 0, 9));
        D := 0D;
        ParseDateViaDateTime('01/04/25 12:00 PM', D);
        Observer.Observe('datetime only 01/04/25 12:00 PM', Format(D, 0, 9));
        Observer.Expect('both 02/01/25', '2025-02-01');
        Observer.Expect('both 01/04/25 12:00 PM', '2025-01-04');
        Observer.Expect('datetime only 02/01/25', '2025-02-01');
        Observer.Expect('datetime only 12/31/24', '2024-12-31');
        Observer.Expect('datetime only 01/04/25 12:00 PM', '2025-01-04');
        Observer.Verify();
    end;

    local procedure Initialize()
    var
        Cleanup: Codeunit ALTFixtureCleanup;
    begin
        Cleanup.Initialize();
    end;

    // The result used: return value, value, last error code and text.
    local procedure Used(Txt: Text; ToDateTime: Boolean; Fmt: Integer): Text
    var
        D: Date;
        DT: DateTime;
        Ok: Boolean;
        Value: Text;
    begin
        ClearLastError();
        case true of
            ToDateTime and (Fmt < 0):
                Ok := Evaluate(DT, Txt);
            ToDateTime:
                Ok := Evaluate(DT, Txt, Fmt);
            Fmt < 0:
                Ok := Evaluate(D, Txt);
            else
                Ok := Evaluate(D, Txt, Fmt);
        end;
        if ToDateTime then
            Value := Format(DT, 0, 9)
        else
            Value := Format(D, 0, 9);
        exit(Format(Ok) + '|' + Value + '|' + GetLastErrorCode() + '|' + GetLastErrorText());
    end;

    // One date part with every time tail: without a number, and whether number 0 gives the same.
    local procedure Tails(var Observer: Codeunit "Probe Observer"; DatePart: Text; ToDateTime: Boolean; AsStatement: Boolean)
    begin
        Both(Observer, DatePart, ToDateTime, AsStatement);
        Both(Observer, DatePart + ' 12:00 PM', ToDateTime, AsStatement);
        Both(Observer, DatePart + ' 12:00 AM', ToDateTime, AsStatement);
        Both(Observer, DatePart + ' 1:20 AM', ToDateTime, AsStatement);
        Both(Observer, DatePart + ' 13:00 PM', ToDateTime, AsStatement);
        Both(Observer, DatePart + '  12:00 PM', ToDateTime, AsStatement);
        Both(Observer, DatePart + ' 23:59:59', ToDateTime, AsStatement);
        Both(Observer, DatePart + ' 25:00', ToDateTime, AsStatement);
        Both(Observer, DatePart + ' noon', ToDateTime, AsStatement);
        Both(Observer, DatePart + 'T12:00', ToDateTime, AsStatement);
    end;

    local procedure Both(var Observer: Codeunit "Probe Observer"; Txt: Text; ToDateTime: Boolean; AsStatement: Boolean)
    var
        First: Text;
        Second: Text;
    begin
        First := OneForm(Txt, ToDateTime, -1, AsStatement);
        Second := OneForm(Txt, ToDateTime, 0, AsStatement);
        if First = Second then
            Second := 'same';
        Observer.Observe(Txt, NamedError(Txt, First) + '|number 0: ' + Second);
    end;

    // The Date error is long, so a cell names it by the text it quotes. Its wording is read from a bad date without a time.
    local procedure NamedError(Txt: Text; Answer: Text): Text
    var
        D: Date;
        DateError: Text;
        DatePart: Text;
    begin
        ClearLastError();
        if Evaluate(D, '13/01/25') then;
        DateError := GetLastErrorText();
        DatePart := CopyStr(Txt, 1, StrPos(Txt + ' ', ' ') - 1);
        if StrPos(Txt, 'T') > 0 then
            DatePart := CopyStr(Txt, 1, StrPos(Txt, 'T') - 1);
        Answer := Answer.Replace(DateError.Replace('13/01/25', Txt), '<Date error of the whole text>');
        exit(Answer.Replace(DateError.Replace('13/01/25', DatePart), '<Date error of the date part>'));
    end;

    local procedure OneForm(Txt: Text; ToDateTime: Boolean; Fmt: Integer; AsStatement: Boolean): Text
    begin
        if not AsStatement then
            exit(Used(Txt, ToDateTime, Fmt));
        if ToDateTime then
            exit(EDT(Txt, Fmt));
        exit(EDate(Txt, Fmt));
    end;

    [Test]
    procedure Date_TwoDigits_EveryTimeTail_ResultUsed()
    // CLAIM: Evaluate of a MM/DD/YY date, alone and with each of nine texts after it, into a Date, with its result used; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '01/04/25', false, false);
        Observer.Expect('01/04/25', 'Yes|2025-01-04|||number 0: same');
        Observer.Expect('01/04/25 12:00 PM', 'Yes|2025-01-04|||number 0: same');
        Observer.Expect('01/04/25 12:00 AM', 'Yes|2025-01-04|||number 0: same');
        Observer.Expect('01/04/25 1:20 AM', 'Yes|2025-01-04|||number 0: same');
        Observer.Expect('01/04/25 13:00 PM', 'Yes|2025-01-04|||number 0: same');
        Observer.Expect('01/04/25  12:00 PM', 'Yes|2025-01-04|||number 0: same');
        Observer.Expect('01/04/25 23:59:59', 'Yes|2025-01-04|||number 0: same');
        Observer.Expect('01/04/25 25:00', 'Yes|2025-01-04|||number 0: same');
        Observer.Expect('01/04/25 noon', 'Yes|2025-01-04|||number 0: same');
        Observer.Expect('01/04/25T12:00', 'Yes|2025-01-04|||number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure Date_TwoDigits_EveryTimeTail_Statement()
    // CLAIM: Evaluate of a MM/DD/YY date, alone and with each of nine texts after it, into a Date, as a statement; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '01/04/25', false, true);
        Observer.Expect('01/04/25', 'ok|2025-01-04|number 0: same');
        Observer.Expect('01/04/25 12:00 PM', 'ok|2025-01-04|number 0: same');
        Observer.Expect('01/04/25 12:00 AM', 'ok|2025-01-04|number 0: same');
        Observer.Expect('01/04/25 1:20 AM', 'ok|2025-01-04|number 0: same');
        Observer.Expect('01/04/25 13:00 PM', 'ok|2025-01-04|number 0: same');
        Observer.Expect('01/04/25  12:00 PM', 'ok|2025-01-04|number 0: same');
        Observer.Expect('01/04/25 23:59:59', 'ok|2025-01-04|number 0: same');
        Observer.Expect('01/04/25 25:00', 'ok|2025-01-04|number 0: same');
        Observer.Expect('01/04/25 noon', 'ok|2025-01-04|number 0: same');
        Observer.Expect('01/04/25T12:00', 'ok|2025-01-04|number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_TwoDigits_EveryTimeTail_ResultUsed()
    // CLAIM: Evaluate of a MM/DD/YY date, alone and with each of nine texts after it, into a DateTime, with its result used; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '01/04/25', true, false);
        Observer.Expect('01/04/25', 'Yes|2025-01-04T00:00:00Z|||number 0: same');
        Observer.Expect('01/04/25 12:00 PM', 'Yes|2025-01-04T12:00:00Z|||number 0: same');
        Observer.Expect('01/04/25 12:00 AM', 'Yes|2025-01-04T00:00:00Z|||number 0: same');
        Observer.Expect('01/04/25 1:20 AM', 'Yes|2025-01-04T01:20:00Z|||number 0: same');
        Observer.Expect('01/04/25 13:00 PM', 'No||DateInvalid|The date is not valid.|number 0: same');
        Observer.Expect('01/04/25  12:00 PM', 'Yes|2025-01-04T12:00:00Z|||number 0: same');
        Observer.Expect('01/04/25 23:59:59', 'Yes|2025-01-04T23:59:59Z|||number 0: same');
        Observer.Expect('01/04/25 25:00', 'No||Evaluate|The value " 25:00" can''t be evaluated into type Time.|number 0: same');
        Observer.Expect('01/04/25 noon', 'No||||number 0: same');
        Observer.Expect('01/04/25T12:00', 'Yes|2025-01-04T00:00:00Z|||number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_TwoDigits_EveryTimeTail_Statement()
    // CLAIM: Evaluate of a MM/DD/YY date, alone and with each of nine texts after it, into a DateTime, as a statement; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '01/04/25', true, true);
        Observer.Expect('01/04/25', 'ok|2025-01-04T00:00:00Z|number 0: same');
        Observer.Expect('01/04/25 12:00 PM', 'ok|2025-01-04T12:00:00Z|number 0: same');
        Observer.Expect('01/04/25 12:00 AM', 'ok|2025-01-04T00:00:00Z|number 0: same');
        Observer.Expect('01/04/25 1:20 AM', 'ok|2025-01-04T01:20:00Z|number 0: same');
        Observer.Expect('01/04/25 13:00 PM', 'err:The date is not valid.|DateInvalid||number 0: same');
        Observer.Expect('01/04/25  12:00 PM', 'ok|2025-01-04T12:00:00Z|number 0: same');
        Observer.Expect('01/04/25 23:59:59', 'ok|2025-01-04T23:59:59Z|number 0: same');
        Observer.Expect('01/04/25 25:00', 'err:The value "01/04/25 25:00" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('01/04/25 noon', 'err:The value "01/04/25 noon" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('01/04/25T12:00', 'ok|2025-01-04T00:00:00Z|number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure Date_OneDigit_EveryTimeTail_ResultUsed()
    // CLAIM: Evaluate of a M/D/YY date, alone and with each of nine texts after it, into a Date, with its result used; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '1/4/25', false, false);
        Observer.Expect('1/4/25', 'Yes|2025-01-04|||number 0: same');
        Observer.Expect('1/4/25 12:00 PM', 'Yes|2025-01-04|||number 0: same');
        Observer.Expect('1/4/25 12:00 AM', 'Yes|2025-01-04|||number 0: same');
        Observer.Expect('1/4/25 1:20 AM', 'Yes|2025-01-04|||number 0: same');
        Observer.Expect('1/4/25 13:00 PM', 'Yes|2025-01-04|||number 0: same');
        Observer.Expect('1/4/25  12:00 PM', 'Yes|2025-01-04|||number 0: same');
        Observer.Expect('1/4/25 23:59:59', 'Yes|2025-01-04|||number 0: same');
        Observer.Expect('1/4/25 25:00', 'Yes|2025-01-04|||number 0: same');
        Observer.Expect('1/4/25 noon', 'Yes|2025-01-04|||number 0: same');
        Observer.Expect('1/4/25T12:00', 'Yes|2025-01-04|||number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure Date_OneDigit_EveryTimeTail_Statement()
    // CLAIM: Evaluate of a M/D/YY date, alone and with each of nine texts after it, into a Date, as a statement; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '1/4/25', false, true);
        Observer.Expect('1/4/25', 'ok|2025-01-04|number 0: same');
        Observer.Expect('1/4/25 12:00 PM', 'ok|2025-01-04|number 0: same');
        Observer.Expect('1/4/25 12:00 AM', 'ok|2025-01-04|number 0: same');
        Observer.Expect('1/4/25 1:20 AM', 'ok|2025-01-04|number 0: same');
        Observer.Expect('1/4/25 13:00 PM', 'ok|2025-01-04|number 0: same');
        Observer.Expect('1/4/25  12:00 PM', 'ok|2025-01-04|number 0: same');
        Observer.Expect('1/4/25 23:59:59', 'ok|2025-01-04|number 0: same');
        Observer.Expect('1/4/25 25:00', 'ok|2025-01-04|number 0: same');
        Observer.Expect('1/4/25 noon', 'ok|2025-01-04|number 0: same');
        Observer.Expect('1/4/25T12:00', 'ok|2025-01-04|number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_OneDigit_EveryTimeTail_ResultUsed()
    // CLAIM: Evaluate of a M/D/YY date, alone and with each of nine texts after it, into a DateTime, with its result used; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '1/4/25', true, false);
        Observer.Expect('1/4/25', 'Yes|2025-01-04T00:00:00Z|||number 0: same');
        Observer.Expect('1/4/25 12:00 PM', 'Yes|2025-01-04T12:00:00Z|||number 0: same');
        Observer.Expect('1/4/25 12:00 AM', 'Yes|2025-01-04T00:00:00Z|||number 0: same');
        Observer.Expect('1/4/25 1:20 AM', 'Yes|2025-01-04T01:20:00Z|||number 0: same');
        Observer.Expect('1/4/25 13:00 PM', 'No||DateInvalid|The date is not valid.|number 0: same');
        Observer.Expect('1/4/25  12:00 PM', 'Yes|2025-01-04T12:00:00Z|||number 0: same');
        Observer.Expect('1/4/25 23:59:59', 'Yes|2025-01-04T23:59:59Z|||number 0: same');
        Observer.Expect('1/4/25 25:00', 'No||Evaluate|The value " 25:00" can''t be evaluated into type Time.|number 0: same');
        Observer.Expect('1/4/25 noon', 'No||||number 0: same');
        Observer.Expect('1/4/25T12:00', 'Yes|2025-01-04T00:00:00Z|||number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_OneDigit_EveryTimeTail_Statement()
    // CLAIM: Evaluate of a M/D/YY date, alone and with each of nine texts after it, into a DateTime, as a statement; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '1/4/25', true, true);
        Observer.Expect('1/4/25', 'ok|2025-01-04T00:00:00Z|number 0: same');
        Observer.Expect('1/4/25 12:00 PM', 'ok|2025-01-04T12:00:00Z|number 0: same');
        Observer.Expect('1/4/25 12:00 AM', 'ok|2025-01-04T00:00:00Z|number 0: same');
        Observer.Expect('1/4/25 1:20 AM', 'ok|2025-01-04T01:20:00Z|number 0: same');
        Observer.Expect('1/4/25 13:00 PM', 'err:The date is not valid.|DateInvalid||number 0: same');
        Observer.Expect('1/4/25  12:00 PM', 'ok|2025-01-04T12:00:00Z|number 0: same');
        Observer.Expect('1/4/25 23:59:59', 'ok|2025-01-04T23:59:59Z|number 0: same');
        Observer.Expect('1/4/25 25:00', 'err:The value "1/4/25 25:00" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('1/4/25 noon', 'err:The value "1/4/25 noon" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('1/4/25T12:00', 'ok|2025-01-04T00:00:00Z|number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure Date_FourDigitYear_EveryTimeTail_ResultUsed()
    // CLAIM: Evaluate of a MM/DD/YYYY date, alone and with each of nine texts after it, into a Date, with its result used; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '01/04/2025', false, false);
        Observer.Expect('01/04/2025', 'Yes|2025-01-04|||number 0: same');
        Observer.Expect('01/04/2025 12:00 PM', 'Yes|2025-01-04|||number 0: same');
        Observer.Expect('01/04/2025 12:00 AM', 'Yes|2025-01-04|||number 0: same');
        Observer.Expect('01/04/2025 1:20 AM', 'Yes|2025-01-04|||number 0: same');
        Observer.Expect('01/04/2025 13:00 PM', 'Yes|2025-01-04|||number 0: same');
        Observer.Expect('01/04/2025  12:00 PM', 'Yes|2025-01-04|||number 0: same');
        Observer.Expect('01/04/2025 23:59:59', 'Yes|2025-01-04|||number 0: same');
        Observer.Expect('01/04/2025 25:00', 'Yes|2025-01-04|||number 0: same');
        Observer.Expect('01/04/2025 noon', 'Yes|2025-01-04|||number 0: same');
        Observer.Expect('01/04/2025T12:00', 'Yes|2025-01-04|||number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure Date_FourDigitYear_EveryTimeTail_Statement()
    // CLAIM: Evaluate of a MM/DD/YYYY date, alone and with each of nine texts after it, into a Date, as a statement; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '01/04/2025', false, true);
        Observer.Expect('01/04/2025', 'ok|2025-01-04|number 0: same');
        Observer.Expect('01/04/2025 12:00 PM', 'ok|2025-01-04|number 0: same');
        Observer.Expect('01/04/2025 12:00 AM', 'ok|2025-01-04|number 0: same');
        Observer.Expect('01/04/2025 1:20 AM', 'ok|2025-01-04|number 0: same');
        Observer.Expect('01/04/2025 13:00 PM', 'ok|2025-01-04|number 0: same');
        Observer.Expect('01/04/2025  12:00 PM', 'ok|2025-01-04|number 0: same');
        Observer.Expect('01/04/2025 23:59:59', 'ok|2025-01-04|number 0: same');
        Observer.Expect('01/04/2025 25:00', 'ok|2025-01-04|number 0: same');
        Observer.Expect('01/04/2025 noon', 'ok|2025-01-04|number 0: same');
        Observer.Expect('01/04/2025T12:00', 'ok|2025-01-04|number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_FourDigitYear_EveryTimeTail_ResultUsed()
    // CLAIM: Evaluate of a MM/DD/YYYY date, alone and with each of nine texts after it, into a DateTime, with its result used; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '01/04/2025', true, false);
        Observer.Expect('01/04/2025', 'Yes|2025-01-04T00:00:00Z|||number 0: same');
        Observer.Expect('01/04/2025 12:00 PM', 'Yes|2025-01-04T12:00:00Z|||number 0: same');
        Observer.Expect('01/04/2025 12:00 AM', 'Yes|2025-01-04T00:00:00Z|||number 0: same');
        Observer.Expect('01/04/2025 1:20 AM', 'Yes|2025-01-04T01:20:00Z|||number 0: same');
        Observer.Expect('01/04/2025 13:00 PM', 'No||DateInvalid|The date is not valid.|number 0: same');
        Observer.Expect('01/04/2025  12:00 PM', 'Yes|2025-01-04T12:00:00Z|||number 0: same');
        Observer.Expect('01/04/2025 23:59:59', 'Yes|2025-01-04T23:59:59Z|||number 0: same');
        Observer.Expect('01/04/2025 25:00', 'No||Evaluate|The value " 25:00" can''t be evaluated into type Time.|number 0: same');
        Observer.Expect('01/04/2025 noon', 'No||||number 0: same');
        Observer.Expect('01/04/2025T12:00', 'Yes|2025-01-04T00:00:00Z|||number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_FourDigitYear_EveryTimeTail_Statement()
    // CLAIM: Evaluate of a MM/DD/YYYY date, alone and with each of nine texts after it, into a DateTime, as a statement; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '01/04/2025', true, true);
        Observer.Expect('01/04/2025', 'ok|2025-01-04T00:00:00Z|number 0: same');
        Observer.Expect('01/04/2025 12:00 PM', 'ok|2025-01-04T12:00:00Z|number 0: same');
        Observer.Expect('01/04/2025 12:00 AM', 'ok|2025-01-04T00:00:00Z|number 0: same');
        Observer.Expect('01/04/2025 1:20 AM', 'ok|2025-01-04T01:20:00Z|number 0: same');
        Observer.Expect('01/04/2025 13:00 PM', 'err:The date is not valid.|DateInvalid||number 0: same');
        Observer.Expect('01/04/2025  12:00 PM', 'ok|2025-01-04T12:00:00Z|number 0: same');
        Observer.Expect('01/04/2025 23:59:59', 'ok|2025-01-04T23:59:59Z|number 0: same');
        Observer.Expect('01/04/2025 25:00', 'err:The value "01/04/2025 25:00" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('01/04/2025 noon', 'err:The value "01/04/2025 noon" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('01/04/2025T12:00', 'ok|2025-01-04T00:00:00Z|number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure Date_Month00_EveryTimeTail_ResultUsed()
    // CLAIM: Evaluate of a month 00 date, alone and with each of nine texts after it, into a Date, with its result used; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '00/01/25', false, false);
        Observer.Expect('00/01/25', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('00/01/25 12:00 PM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('00/01/25 12:00 AM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('00/01/25 1:20 AM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('00/01/25 13:00 PM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('00/01/25  12:00 PM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('00/01/25 23:59:59', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('00/01/25 25:00', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('00/01/25 noon', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('00/01/25T12:00', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure Date_Month00_EveryTimeTail_Statement()
    // CLAIM: Evaluate of a month 00 date, alone and with each of nine texts after it, into a Date, as a statement; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '00/01/25', false, true);
        Observer.Expect('00/01/25', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('00/01/25 12:00 PM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('00/01/25 12:00 AM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('00/01/25 1:20 AM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('00/01/25 13:00 PM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('00/01/25  12:00 PM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('00/01/25 23:59:59', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('00/01/25 25:00', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('00/01/25 noon', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('00/01/25T12:00', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Month00_EveryTimeTail_ResultUsed()
    // CLAIM: Evaluate of a month 00 date, alone and with each of nine texts after it, into a DateTime, with its result used; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '00/01/25', true, false);
        Observer.Expect('00/01/25', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('00/01/25 12:00 PM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('00/01/25 12:00 AM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('00/01/25 1:20 AM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('00/01/25 13:00 PM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('00/01/25  12:00 PM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('00/01/25 23:59:59', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('00/01/25 25:00', 'No||Evaluate|The value " 25:00" can''t be evaluated into type Time.|number 0: same');
        Observer.Expect('00/01/25 noon', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('00/01/25T12:00', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Month00_EveryTimeTail_Statement()
    // CLAIM: Evaluate of a month 00 date, alone and with each of nine texts after it, into a DateTime, as a statement; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '00/01/25', true, true);
        Observer.Expect('00/01/25', 'err:The value "00/01/25" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('00/01/25 12:00 PM', 'err:The value "00/01/25 12:00 PM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('00/01/25 12:00 AM', 'err:The value "00/01/25 12:00 AM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('00/01/25 1:20 AM', 'err:The value "00/01/25 1:20 AM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('00/01/25 13:00 PM', 'err:The value "00/01/25 13:00 PM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('00/01/25  12:00 PM', 'err:The value "00/01/25  12:00 PM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('00/01/25 23:59:59', 'err:The value "00/01/25 23:59:59" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('00/01/25 25:00', 'err:The value "00/01/25 25:00" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('00/01/25 noon', 'err:The value "00/01/25 noon" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('00/01/25T12:00', 'err:The value "00/01/25T12:00" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure Date_Month13_EveryTimeTail_ResultUsed()
    // CLAIM: Evaluate of a month 13 date, alone and with each of nine texts after it, into a Date, with its result used; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '13/04/25', false, false);
        Observer.Expect('13/04/25', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('13/04/25 12:00 PM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('13/04/25 12:00 AM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('13/04/25 1:20 AM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('13/04/25 13:00 PM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('13/04/25  12:00 PM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('13/04/25 23:59:59', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('13/04/25 25:00', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('13/04/25 noon', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('13/04/25T12:00', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure Date_Month13_EveryTimeTail_Statement()
    // CLAIM: Evaluate of a month 13 date, alone and with each of nine texts after it, into a Date, as a statement; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '13/04/25', false, true);
        Observer.Expect('13/04/25', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('13/04/25 12:00 PM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('13/04/25 12:00 AM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('13/04/25 1:20 AM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('13/04/25 13:00 PM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('13/04/25  12:00 PM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('13/04/25 23:59:59', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('13/04/25 25:00', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('13/04/25 noon', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('13/04/25T12:00', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Month13_EveryTimeTail_ResultUsed()
    // CLAIM: Evaluate of a month 13 date, alone and with each of nine texts after it, into a DateTime, with its result used; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '13/04/25', true, false);
        Observer.Expect('13/04/25', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('13/04/25 12:00 PM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('13/04/25 12:00 AM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('13/04/25 1:20 AM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('13/04/25 13:00 PM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('13/04/25  12:00 PM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('13/04/25 23:59:59', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('13/04/25 25:00', 'No||Evaluate|The value " 25:00" can''t be evaluated into type Time.|number 0: same');
        Observer.Expect('13/04/25 noon', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('13/04/25T12:00', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Month13_EveryTimeTail_Statement()
    // CLAIM: Evaluate of a month 13 date, alone and with each of nine texts after it, into a DateTime, as a statement; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '13/04/25', true, true);
        Observer.Expect('13/04/25', 'err:The value "13/04/25" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('13/04/25 12:00 PM', 'err:The value "13/04/25 12:00 PM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('13/04/25 12:00 AM', 'err:The value "13/04/25 12:00 AM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('13/04/25 1:20 AM', 'err:The value "13/04/25 1:20 AM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('13/04/25 13:00 PM', 'err:The value "13/04/25 13:00 PM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('13/04/25  12:00 PM', 'err:The value "13/04/25  12:00 PM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('13/04/25 23:59:59', 'err:The value "13/04/25 23:59:59" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('13/04/25 25:00', 'err:The value "13/04/25 25:00" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('13/04/25 noon', 'err:The value "13/04/25 noon" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('13/04/25T12:00', 'err:The value "13/04/25T12:00" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure Date_Day30OfFebruary_EveryTimeTail_ResultUsed()
    // CLAIM: Evaluate of a February 30 date, alone and with each of nine texts after it, into a Date, with its result used; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '02/30/25', false, false);
        Observer.Expect('02/30/25', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('02/30/25 12:00 PM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('02/30/25 12:00 AM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('02/30/25 1:20 AM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('02/30/25 13:00 PM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('02/30/25  12:00 PM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('02/30/25 23:59:59', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('02/30/25 25:00', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('02/30/25 noon', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('02/30/25T12:00', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure Date_Day30OfFebruary_EveryTimeTail_Statement()
    // CLAIM: Evaluate of a February 30 date, alone and with each of nine texts after it, into a Date, as a statement; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '02/30/25', false, true);
        Observer.Expect('02/30/25', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('02/30/25 12:00 PM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('02/30/25 12:00 AM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('02/30/25 1:20 AM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('02/30/25 13:00 PM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('02/30/25  12:00 PM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('02/30/25 23:59:59', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('02/30/25 25:00', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('02/30/25 noon', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('02/30/25T12:00', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Day30OfFebruary_EveryTimeTail_ResultUsed()
    // CLAIM: Evaluate of a February 30 date, alone and with each of nine texts after it, into a DateTime, with its result used; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '02/30/25', true, false);
        Observer.Expect('02/30/25', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('02/30/25 12:00 PM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('02/30/25 12:00 AM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('02/30/25 1:20 AM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('02/30/25 13:00 PM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('02/30/25  12:00 PM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('02/30/25 23:59:59', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('02/30/25 25:00', 'No||Evaluate|The value " 25:00" can''t be evaluated into type Time.|number 0: same');
        Observer.Expect('02/30/25 noon', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('02/30/25T12:00', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Day30OfFebruary_EveryTimeTail_Statement()
    // CLAIM: Evaluate of a February 30 date, alone and with each of nine texts after it, into a DateTime, as a statement; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '02/30/25', true, true);
        Observer.Expect('02/30/25', 'err:The value "02/30/25" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('02/30/25 12:00 PM', 'err:The value "02/30/25 12:00 PM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('02/30/25 12:00 AM', 'err:The value "02/30/25 12:00 AM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('02/30/25 1:20 AM', 'err:The value "02/30/25 1:20 AM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('02/30/25 13:00 PM', 'err:The value "02/30/25 13:00 PM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('02/30/25  12:00 PM', 'err:The value "02/30/25  12:00 PM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('02/30/25 23:59:59', 'err:The value "02/30/25 23:59:59" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('02/30/25 25:00', 'err:The value "02/30/25 25:00" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('02/30/25 noon', 'err:The value "02/30/25 noon" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('02/30/25T12:00', 'err:The value "02/30/25T12:00" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure Date_Day00_EveryTimeTail_ResultUsed()
    // CLAIM: Evaluate of a day 00 date, alone and with each of nine texts after it, into a Date, with its result used; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '01/00/25', false, false);
        Observer.Expect('01/00/25', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('01/00/25 12:00 PM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('01/00/25 12:00 AM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('01/00/25 1:20 AM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('01/00/25 13:00 PM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('01/00/25  12:00 PM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('01/00/25 23:59:59', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('01/00/25 25:00', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('01/00/25 noon', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('01/00/25T12:00', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure Date_Day00_EveryTimeTail_Statement()
    // CLAIM: Evaluate of a day 00 date, alone and with each of nine texts after it, into a Date, as a statement; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '01/00/25', false, true);
        Observer.Expect('01/00/25', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('01/00/25 12:00 PM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('01/00/25 12:00 AM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('01/00/25 1:20 AM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('01/00/25 13:00 PM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('01/00/25  12:00 PM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('01/00/25 23:59:59', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('01/00/25 25:00', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('01/00/25 noon', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('01/00/25T12:00', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Day00_EveryTimeTail_ResultUsed()
    // CLAIM: Evaluate of a day 00 date, alone and with each of nine texts after it, into a DateTime, with its result used; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '01/00/25', true, false);
        Observer.Expect('01/00/25', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('01/00/25 12:00 PM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('01/00/25 12:00 AM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('01/00/25 1:20 AM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('01/00/25 13:00 PM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('01/00/25  12:00 PM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('01/00/25 23:59:59', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('01/00/25 25:00', 'No||Evaluate|The value " 25:00" can''t be evaluated into type Time.|number 0: same');
        Observer.Expect('01/00/25 noon', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('01/00/25T12:00', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Day00_EveryTimeTail_Statement()
    // CLAIM: Evaluate of a day 00 date, alone and with each of nine texts after it, into a DateTime, as a statement; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '01/00/25', true, true);
        Observer.Expect('01/00/25', 'err:The value "01/00/25" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('01/00/25 12:00 PM', 'err:The value "01/00/25 12:00 PM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('01/00/25 12:00 AM', 'err:The value "01/00/25 12:00 AM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('01/00/25 1:20 AM', 'err:The value "01/00/25 1:20 AM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('01/00/25 13:00 PM', 'err:The value "01/00/25 13:00 PM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('01/00/25  12:00 PM', 'err:The value "01/00/25  12:00 PM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('01/00/25 23:59:59', 'err:The value "01/00/25 23:59:59" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('01/00/25 25:00', 'err:The value "01/00/25 25:00" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('01/00/25 noon', 'err:The value "01/00/25 noon" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('01/00/25T12:00', 'err:The value "01/00/25T12:00" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure Date_Day32_EveryTimeTail_ResultUsed()
    // CLAIM: Evaluate of a day 32 date, alone and with each of nine texts after it, into a Date, with its result used; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '01/32/25', false, false);
        Observer.Expect('01/32/25', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('01/32/25 12:00 PM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('01/32/25 12:00 AM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('01/32/25 1:20 AM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('01/32/25 13:00 PM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('01/32/25  12:00 PM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('01/32/25 23:59:59', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('01/32/25 25:00', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('01/32/25 noon', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('01/32/25T12:00', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure Date_Day32_EveryTimeTail_Statement()
    // CLAIM: Evaluate of a day 32 date, alone and with each of nine texts after it, into a Date, as a statement; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '01/32/25', false, true);
        Observer.Expect('01/32/25', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('01/32/25 12:00 PM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('01/32/25 12:00 AM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('01/32/25 1:20 AM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('01/32/25 13:00 PM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('01/32/25  12:00 PM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('01/32/25 23:59:59', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('01/32/25 25:00', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('01/32/25 noon', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('01/32/25T12:00', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Day32_EveryTimeTail_ResultUsed()
    // CLAIM: Evaluate of a day 32 date, alone and with each of nine texts after it, into a DateTime, with its result used; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '01/32/25', true, false);
        Observer.Expect('01/32/25', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('01/32/25 12:00 PM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('01/32/25 12:00 AM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('01/32/25 1:20 AM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('01/32/25 13:00 PM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('01/32/25  12:00 PM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('01/32/25 23:59:59', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('01/32/25 25:00', 'No||Evaluate|The value " 25:00" can''t be evaluated into type Time.|number 0: same');
        Observer.Expect('01/32/25 noon', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('01/32/25T12:00', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Day32_EveryTimeTail_Statement()
    // CLAIM: Evaluate of a day 32 date, alone and with each of nine texts after it, into a DateTime, as a statement; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '01/32/25', true, true);
        Observer.Expect('01/32/25', 'err:The value "01/32/25" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('01/32/25 12:00 PM', 'err:The value "01/32/25 12:00 PM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('01/32/25 12:00 AM', 'err:The value "01/32/25 12:00 AM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('01/32/25 1:20 AM', 'err:The value "01/32/25 1:20 AM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('01/32/25 13:00 PM', 'err:The value "01/32/25 13:00 PM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('01/32/25  12:00 PM', 'err:The value "01/32/25  12:00 PM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('01/32/25 23:59:59', 'err:The value "01/32/25 23:59:59" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('01/32/25 25:00', 'err:The value "01/32/25 25:00" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('01/32/25 noon', 'err:The value "01/32/25 noon" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('01/32/25T12:00', 'err:The value "01/32/25T12:00" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure Date_Year1899_EveryTimeTail_ResultUsed()
    // CLAIM: Evaluate of a MM/DD/YYYY date in 1899, alone and with each of nine texts after it, into a Date, with its result used; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '01/04/1899', false, false);
        Observer.Expect('01/04/1899', 'Yes|1899-01-04|||number 0: same');
        Observer.Expect('01/04/1899 12:00 PM', 'Yes|1899-01-04|||number 0: same');
        Observer.Expect('01/04/1899 12:00 AM', 'Yes|1899-01-04|||number 0: same');
        Observer.Expect('01/04/1899 1:20 AM', 'Yes|1899-01-04|||number 0: same');
        Observer.Expect('01/04/1899 13:00 PM', 'Yes|1899-01-04|||number 0: same');
        Observer.Expect('01/04/1899  12:00 PM', 'Yes|1899-01-04|||number 0: same');
        Observer.Expect('01/04/1899 23:59:59', 'Yes|1899-01-04|||number 0: same');
        Observer.Expect('01/04/1899 25:00', 'Yes|1899-01-04|||number 0: same');
        Observer.Expect('01/04/1899 noon', 'Yes|1899-01-04|||number 0: same');
        Observer.Expect('01/04/1899T12:00', 'Yes|1899-01-04|||number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure Date_Year1899_EveryTimeTail_Statement()
    // CLAIM: Evaluate of a MM/DD/YYYY date in 1899, alone and with each of nine texts after it, into a Date, as a statement; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '01/04/1899', false, true);
        Observer.Expect('01/04/1899', 'ok|1899-01-04|number 0: same');
        Observer.Expect('01/04/1899 12:00 PM', 'ok|1899-01-04|number 0: same');
        Observer.Expect('01/04/1899 12:00 AM', 'ok|1899-01-04|number 0: same');
        Observer.Expect('01/04/1899 1:20 AM', 'ok|1899-01-04|number 0: same');
        Observer.Expect('01/04/1899 13:00 PM', 'ok|1899-01-04|number 0: same');
        Observer.Expect('01/04/1899  12:00 PM', 'ok|1899-01-04|number 0: same');
        Observer.Expect('01/04/1899 23:59:59', 'ok|1899-01-04|number 0: same');
        Observer.Expect('01/04/1899 25:00', 'ok|1899-01-04|number 0: same');
        Observer.Expect('01/04/1899 noon', 'ok|1899-01-04|number 0: same');
        Observer.Expect('01/04/1899T12:00', 'ok|1899-01-04|number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Year1899_EveryTimeTail_ResultUsed()
    // CLAIM: Evaluate of a MM/DD/YYYY date in 1899, alone and with each of nine texts after it, into a DateTime, with its result used; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '01/04/1899', true, false);
        Observer.Expect('01/04/1899', 'Yes|1899-01-04T00:00:00Z|||number 0: same');
        Observer.Expect('01/04/1899 12:00 PM', 'Yes|1899-01-04T12:00:00Z|||number 0: same');
        Observer.Expect('01/04/1899 12:00 AM', 'Yes|1899-01-04T00:00:00Z|||number 0: same');
        Observer.Expect('01/04/1899 1:20 AM', 'Yes|1899-01-04T01:20:00Z|||number 0: same');
        Observer.Expect('01/04/1899 13:00 PM', 'No||DateInvalid|The date is not valid.|number 0: same');
        Observer.Expect('01/04/1899  12:00 PM', 'Yes|1899-01-04T12:00:00Z|||number 0: same');
        Observer.Expect('01/04/1899 23:59:59', 'Yes|1899-01-04T23:59:59Z|||number 0: same');
        Observer.Expect('01/04/1899 25:00', 'No||Evaluate|The value " 25:00" can''t be evaluated into type Time.|number 0: same');
        Observer.Expect('01/04/1899 noon', 'No||||number 0: same');
        Observer.Expect('01/04/1899T12:00', 'Yes|1899-01-04T00:00:00Z|||number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Year1899_EveryTimeTail_Statement()
    // CLAIM: Evaluate of a MM/DD/YYYY date in 1899, alone and with each of nine texts after it, into a DateTime, as a statement; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '01/04/1899', true, true);
        Observer.Expect('01/04/1899', 'ok|1899-01-04T00:00:00Z|number 0: same');
        Observer.Expect('01/04/1899 12:00 PM', 'ok|1899-01-04T12:00:00Z|number 0: same');
        Observer.Expect('01/04/1899 12:00 AM', 'ok|1899-01-04T00:00:00Z|number 0: same');
        Observer.Expect('01/04/1899 1:20 AM', 'ok|1899-01-04T01:20:00Z|number 0: same');
        Observer.Expect('01/04/1899 13:00 PM', 'err:The date is not valid.|DateInvalid||number 0: same');
        Observer.Expect('01/04/1899  12:00 PM', 'ok|1899-01-04T12:00:00Z|number 0: same');
        Observer.Expect('01/04/1899 23:59:59', 'ok|1899-01-04T23:59:59Z|number 0: same');
        Observer.Expect('01/04/1899 25:00', 'err:The value "01/04/1899 25:00" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('01/04/1899 noon', 'err:The value "01/04/1899 noon" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('01/04/1899T12:00', 'ok|1899-01-04T00:00:00Z|number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure Date_Year1900_EveryTimeTail_ResultUsed()
    // CLAIM: Evaluate of a MM/DD/YYYY date in 1900, alone and with each of nine texts after it, into a Date, with its result used; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '01/04/1900', false, false);
        Observer.Expect('01/04/1900', 'Yes|1900-01-04|||number 0: same');
        Observer.Expect('01/04/1900 12:00 PM', 'Yes|1900-01-04|||number 0: same');
        Observer.Expect('01/04/1900 12:00 AM', 'Yes|1900-01-04|||number 0: same');
        Observer.Expect('01/04/1900 1:20 AM', 'Yes|1900-01-04|||number 0: same');
        Observer.Expect('01/04/1900 13:00 PM', 'Yes|1900-01-04|||number 0: same');
        Observer.Expect('01/04/1900  12:00 PM', 'Yes|1900-01-04|||number 0: same');
        Observer.Expect('01/04/1900 23:59:59', 'Yes|1900-01-04|||number 0: same');
        Observer.Expect('01/04/1900 25:00', 'Yes|1900-01-04|||number 0: same');
        Observer.Expect('01/04/1900 noon', 'Yes|1900-01-04|||number 0: same');
        Observer.Expect('01/04/1900T12:00', 'Yes|1900-01-04|||number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure Date_Year1900_EveryTimeTail_Statement()
    // CLAIM: Evaluate of a MM/DD/YYYY date in 1900, alone and with each of nine texts after it, into a Date, as a statement; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '01/04/1900', false, true);
        Observer.Expect('01/04/1900', 'ok|1900-01-04|number 0: same');
        Observer.Expect('01/04/1900 12:00 PM', 'ok|1900-01-04|number 0: same');
        Observer.Expect('01/04/1900 12:00 AM', 'ok|1900-01-04|number 0: same');
        Observer.Expect('01/04/1900 1:20 AM', 'ok|1900-01-04|number 0: same');
        Observer.Expect('01/04/1900 13:00 PM', 'ok|1900-01-04|number 0: same');
        Observer.Expect('01/04/1900  12:00 PM', 'ok|1900-01-04|number 0: same');
        Observer.Expect('01/04/1900 23:59:59', 'ok|1900-01-04|number 0: same');
        Observer.Expect('01/04/1900 25:00', 'ok|1900-01-04|number 0: same');
        Observer.Expect('01/04/1900 noon', 'ok|1900-01-04|number 0: same');
        Observer.Expect('01/04/1900T12:00', 'ok|1900-01-04|number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Year1900_EveryTimeTail_ResultUsed()
    // CLAIM: Evaluate of a MM/DD/YYYY date in 1900, alone and with each of nine texts after it, into a DateTime, with its result used; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '01/04/1900', true, false);
        Observer.Expect('01/04/1900', 'Yes|1900-01-04T00:00:00Z|||number 0: same');
        Observer.Expect('01/04/1900 12:00 PM', 'Yes|1900-01-04T12:00:00Z|||number 0: same');
        Observer.Expect('01/04/1900 12:00 AM', 'Yes|1900-01-04T00:00:00Z|||number 0: same');
        Observer.Expect('01/04/1900 1:20 AM', 'Yes|1900-01-04T01:20:00Z|||number 0: same');
        Observer.Expect('01/04/1900 13:00 PM', 'No||DateInvalid|The date is not valid.|number 0: same');
        Observer.Expect('01/04/1900  12:00 PM', 'Yes|1900-01-04T12:00:00Z|||number 0: same');
        Observer.Expect('01/04/1900 23:59:59', 'Yes|1900-01-04T23:59:59Z|||number 0: same');
        Observer.Expect('01/04/1900 25:00', 'No||Evaluate|The value " 25:00" can''t be evaluated into type Time.|number 0: same');
        Observer.Expect('01/04/1900 noon', 'No||||number 0: same');
        Observer.Expect('01/04/1900T12:00', 'Yes|1900-01-04T00:00:00Z|||number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Year1900_EveryTimeTail_Statement()
    // CLAIM: Evaluate of a MM/DD/YYYY date in 1900, alone and with each of nine texts after it, into a DateTime, as a statement; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '01/04/1900', true, true);
        Observer.Expect('01/04/1900', 'ok|1900-01-04T00:00:00Z|number 0: same');
        Observer.Expect('01/04/1900 12:00 PM', 'ok|1900-01-04T12:00:00Z|number 0: same');
        Observer.Expect('01/04/1900 12:00 AM', 'ok|1900-01-04T00:00:00Z|number 0: same');
        Observer.Expect('01/04/1900 1:20 AM', 'ok|1900-01-04T01:20:00Z|number 0: same');
        Observer.Expect('01/04/1900 13:00 PM', 'err:The date is not valid.|DateInvalid||number 0: same');
        Observer.Expect('01/04/1900  12:00 PM', 'ok|1900-01-04T12:00:00Z|number 0: same');
        Observer.Expect('01/04/1900 23:59:59', 'ok|1900-01-04T23:59:59Z|number 0: same');
        Observer.Expect('01/04/1900 25:00', 'err:The value "01/04/1900 25:00" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('01/04/1900 noon', 'err:The value "01/04/1900 noon" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('01/04/1900T12:00', 'ok|1900-01-04T00:00:00Z|number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure Date_Year1999_EveryTimeTail_ResultUsed()
    // CLAIM: Evaluate of a MM/DD/YYYY date in 1999, alone and with each of nine texts after it, into a Date, with its result used; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '01/04/1999', false, false);
        Observer.Expect('01/04/1999', 'Yes|1999-01-04|||number 0: same');
        Observer.Expect('01/04/1999 12:00 PM', 'Yes|1999-01-04|||number 0: same');
        Observer.Expect('01/04/1999 12:00 AM', 'Yes|1999-01-04|||number 0: same');
        Observer.Expect('01/04/1999 1:20 AM', 'Yes|1999-01-04|||number 0: same');
        Observer.Expect('01/04/1999 13:00 PM', 'Yes|1999-01-04|||number 0: same');
        Observer.Expect('01/04/1999  12:00 PM', 'Yes|1999-01-04|||number 0: same');
        Observer.Expect('01/04/1999 23:59:59', 'Yes|1999-01-04|||number 0: same');
        Observer.Expect('01/04/1999 25:00', 'Yes|1999-01-04|||number 0: same');
        Observer.Expect('01/04/1999 noon', 'Yes|1999-01-04|||number 0: same');
        Observer.Expect('01/04/1999T12:00', 'Yes|1999-01-04|||number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure Date_Year1999_EveryTimeTail_Statement()
    // CLAIM: Evaluate of a MM/DD/YYYY date in 1999, alone and with each of nine texts after it, into a Date, as a statement; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '01/04/1999', false, true);
        Observer.Expect('01/04/1999', 'ok|1999-01-04|number 0: same');
        Observer.Expect('01/04/1999 12:00 PM', 'ok|1999-01-04|number 0: same');
        Observer.Expect('01/04/1999 12:00 AM', 'ok|1999-01-04|number 0: same');
        Observer.Expect('01/04/1999 1:20 AM', 'ok|1999-01-04|number 0: same');
        Observer.Expect('01/04/1999 13:00 PM', 'ok|1999-01-04|number 0: same');
        Observer.Expect('01/04/1999  12:00 PM', 'ok|1999-01-04|number 0: same');
        Observer.Expect('01/04/1999 23:59:59', 'ok|1999-01-04|number 0: same');
        Observer.Expect('01/04/1999 25:00', 'ok|1999-01-04|number 0: same');
        Observer.Expect('01/04/1999 noon', 'ok|1999-01-04|number 0: same');
        Observer.Expect('01/04/1999T12:00', 'ok|1999-01-04|number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Year1999_EveryTimeTail_ResultUsed()
    // CLAIM: Evaluate of a MM/DD/YYYY date in 1999, alone and with each of nine texts after it, into a DateTime, with its result used; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '01/04/1999', true, false);
        Observer.Expect('01/04/1999', 'Yes|1999-01-04T00:00:00Z|||number 0: same');
        Observer.Expect('01/04/1999 12:00 PM', 'Yes|1999-01-04T12:00:00Z|||number 0: same');
        Observer.Expect('01/04/1999 12:00 AM', 'Yes|1999-01-04T00:00:00Z|||number 0: same');
        Observer.Expect('01/04/1999 1:20 AM', 'Yes|1999-01-04T01:20:00Z|||number 0: same');
        Observer.Expect('01/04/1999 13:00 PM', 'No||DateInvalid|The date is not valid.|number 0: same');
        Observer.Expect('01/04/1999  12:00 PM', 'Yes|1999-01-04T12:00:00Z|||number 0: same');
        Observer.Expect('01/04/1999 23:59:59', 'Yes|1999-01-04T23:59:59Z|||number 0: same');
        Observer.Expect('01/04/1999 25:00', 'No||Evaluate|The value " 25:00" can''t be evaluated into type Time.|number 0: same');
        Observer.Expect('01/04/1999 noon', 'No||||number 0: same');
        Observer.Expect('01/04/1999T12:00', 'Yes|1999-01-04T00:00:00Z|||number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Year1999_EveryTimeTail_Statement()
    // CLAIM: Evaluate of a MM/DD/YYYY date in 1999, alone and with each of nine texts after it, into a DateTime, as a statement; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '01/04/1999', true, true);
        Observer.Expect('01/04/1999', 'ok|1999-01-04T00:00:00Z|number 0: same');
        Observer.Expect('01/04/1999 12:00 PM', 'ok|1999-01-04T12:00:00Z|number 0: same');
        Observer.Expect('01/04/1999 12:00 AM', 'ok|1999-01-04T00:00:00Z|number 0: same');
        Observer.Expect('01/04/1999 1:20 AM', 'ok|1999-01-04T01:20:00Z|number 0: same');
        Observer.Expect('01/04/1999 13:00 PM', 'err:The date is not valid.|DateInvalid||number 0: same');
        Observer.Expect('01/04/1999  12:00 PM', 'ok|1999-01-04T12:00:00Z|number 0: same');
        Observer.Expect('01/04/1999 23:59:59', 'ok|1999-01-04T23:59:59Z|number 0: same');
        Observer.Expect('01/04/1999 25:00', 'err:The value "01/04/1999 25:00" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('01/04/1999 noon', 'err:The value "01/04/1999 noon" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('01/04/1999T12:00', 'ok|1999-01-04T00:00:00Z|number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure Date_Year2000_EveryTimeTail_ResultUsed()
    // CLAIM: Evaluate of a MM/DD/YYYY date in 2000, alone and with each of nine texts after it, into a Date, with its result used; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '01/04/2000', false, false);
        Observer.Expect('01/04/2000', 'Yes|2000-01-04|||number 0: same');
        Observer.Expect('01/04/2000 12:00 PM', 'Yes|2000-01-04|||number 0: same');
        Observer.Expect('01/04/2000 12:00 AM', 'Yes|2000-01-04|||number 0: same');
        Observer.Expect('01/04/2000 1:20 AM', 'Yes|2000-01-04|||number 0: same');
        Observer.Expect('01/04/2000 13:00 PM', 'Yes|2000-01-04|||number 0: same');
        Observer.Expect('01/04/2000  12:00 PM', 'Yes|2000-01-04|||number 0: same');
        Observer.Expect('01/04/2000 23:59:59', 'Yes|2000-01-04|||number 0: same');
        Observer.Expect('01/04/2000 25:00', 'Yes|2000-01-04|||number 0: same');
        Observer.Expect('01/04/2000 noon', 'Yes|2000-01-04|||number 0: same');
        Observer.Expect('01/04/2000T12:00', 'Yes|2000-01-04|||number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure Date_Year2000_EveryTimeTail_Statement()
    // CLAIM: Evaluate of a MM/DD/YYYY date in 2000, alone and with each of nine texts after it, into a Date, as a statement; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '01/04/2000', false, true);
        Observer.Expect('01/04/2000', 'ok|2000-01-04|number 0: same');
        Observer.Expect('01/04/2000 12:00 PM', 'ok|2000-01-04|number 0: same');
        Observer.Expect('01/04/2000 12:00 AM', 'ok|2000-01-04|number 0: same');
        Observer.Expect('01/04/2000 1:20 AM', 'ok|2000-01-04|number 0: same');
        Observer.Expect('01/04/2000 13:00 PM', 'ok|2000-01-04|number 0: same');
        Observer.Expect('01/04/2000  12:00 PM', 'ok|2000-01-04|number 0: same');
        Observer.Expect('01/04/2000 23:59:59', 'ok|2000-01-04|number 0: same');
        Observer.Expect('01/04/2000 25:00', 'ok|2000-01-04|number 0: same');
        Observer.Expect('01/04/2000 noon', 'ok|2000-01-04|number 0: same');
        Observer.Expect('01/04/2000T12:00', 'ok|2000-01-04|number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Year2000_EveryTimeTail_ResultUsed()
    // CLAIM: Evaluate of a MM/DD/YYYY date in 2000, alone and with each of nine texts after it, into a DateTime, with its result used; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '01/04/2000', true, false);
        Observer.Expect('01/04/2000', 'Yes|2000-01-04T00:00:00Z|||number 0: same');
        Observer.Expect('01/04/2000 12:00 PM', 'Yes|2000-01-04T12:00:00Z|||number 0: same');
        Observer.Expect('01/04/2000 12:00 AM', 'Yes|2000-01-04T00:00:00Z|||number 0: same');
        Observer.Expect('01/04/2000 1:20 AM', 'Yes|2000-01-04T01:20:00Z|||number 0: same');
        Observer.Expect('01/04/2000 13:00 PM', 'No||DateInvalid|The date is not valid.|number 0: same');
        Observer.Expect('01/04/2000  12:00 PM', 'Yes|2000-01-04T12:00:00Z|||number 0: same');
        Observer.Expect('01/04/2000 23:59:59', 'Yes|2000-01-04T23:59:59Z|||number 0: same');
        Observer.Expect('01/04/2000 25:00', 'No||Evaluate|The value " 25:00" can''t be evaluated into type Time.|number 0: same');
        Observer.Expect('01/04/2000 noon', 'No||||number 0: same');
        Observer.Expect('01/04/2000T12:00', 'Yes|2000-01-04T00:00:00Z|||number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Year2000_EveryTimeTail_Statement()
    // CLAIM: Evaluate of a MM/DD/YYYY date in 2000, alone and with each of nine texts after it, into a DateTime, as a statement; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '01/04/2000', true, true);
        Observer.Expect('01/04/2000', 'ok|2000-01-04T00:00:00Z|number 0: same');
        Observer.Expect('01/04/2000 12:00 PM', 'ok|2000-01-04T12:00:00Z|number 0: same');
        Observer.Expect('01/04/2000 12:00 AM', 'ok|2000-01-04T00:00:00Z|number 0: same');
        Observer.Expect('01/04/2000 1:20 AM', 'ok|2000-01-04T01:20:00Z|number 0: same');
        Observer.Expect('01/04/2000 13:00 PM', 'err:The date is not valid.|DateInvalid||number 0: same');
        Observer.Expect('01/04/2000  12:00 PM', 'ok|2000-01-04T12:00:00Z|number 0: same');
        Observer.Expect('01/04/2000 23:59:59', 'ok|2000-01-04T23:59:59Z|number 0: same');
        Observer.Expect('01/04/2000 25:00', 'err:The value "01/04/2000 25:00" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('01/04/2000 noon', 'err:The value "01/04/2000 noon" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('01/04/2000T12:00', 'ok|2000-01-04T00:00:00Z|number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure Date_Year2099_EveryTimeTail_ResultUsed()
    // CLAIM: Evaluate of a MM/DD/YYYY date in 2099, alone and with each of nine texts after it, into a Date, with its result used; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '01/04/2099', false, false);
        Observer.Expect('01/04/2099', 'Yes|2099-01-04|||number 0: same');
        Observer.Expect('01/04/2099 12:00 PM', 'Yes|2099-01-04|||number 0: same');
        Observer.Expect('01/04/2099 12:00 AM', 'Yes|2099-01-04|||number 0: same');
        Observer.Expect('01/04/2099 1:20 AM', 'Yes|2099-01-04|||number 0: same');
        Observer.Expect('01/04/2099 13:00 PM', 'Yes|2099-01-04|||number 0: same');
        Observer.Expect('01/04/2099  12:00 PM', 'Yes|2099-01-04|||number 0: same');
        Observer.Expect('01/04/2099 23:59:59', 'Yes|2099-01-04|||number 0: same');
        Observer.Expect('01/04/2099 25:00', 'Yes|2099-01-04|||number 0: same');
        Observer.Expect('01/04/2099 noon', 'Yes|2099-01-04|||number 0: same');
        Observer.Expect('01/04/2099T12:00', 'Yes|2099-01-04|||number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure Date_Year2099_EveryTimeTail_Statement()
    // CLAIM: Evaluate of a MM/DD/YYYY date in 2099, alone and with each of nine texts after it, into a Date, as a statement; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '01/04/2099', false, true);
        Observer.Expect('01/04/2099', 'ok|2099-01-04|number 0: same');
        Observer.Expect('01/04/2099 12:00 PM', 'ok|2099-01-04|number 0: same');
        Observer.Expect('01/04/2099 12:00 AM', 'ok|2099-01-04|number 0: same');
        Observer.Expect('01/04/2099 1:20 AM', 'ok|2099-01-04|number 0: same');
        Observer.Expect('01/04/2099 13:00 PM', 'ok|2099-01-04|number 0: same');
        Observer.Expect('01/04/2099  12:00 PM', 'ok|2099-01-04|number 0: same');
        Observer.Expect('01/04/2099 23:59:59', 'ok|2099-01-04|number 0: same');
        Observer.Expect('01/04/2099 25:00', 'ok|2099-01-04|number 0: same');
        Observer.Expect('01/04/2099 noon', 'ok|2099-01-04|number 0: same');
        Observer.Expect('01/04/2099T12:00', 'ok|2099-01-04|number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Year2099_EveryTimeTail_ResultUsed()
    // CLAIM: Evaluate of a MM/DD/YYYY date in 2099, alone and with each of nine texts after it, into a DateTime, with its result used; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '01/04/2099', true, false);
        Observer.Expect('01/04/2099', 'Yes|2099-01-04T00:00:00Z|||number 0: same');
        Observer.Expect('01/04/2099 12:00 PM', 'Yes|2099-01-04T12:00:00Z|||number 0: same');
        Observer.Expect('01/04/2099 12:00 AM', 'Yes|2099-01-04T00:00:00Z|||number 0: same');
        Observer.Expect('01/04/2099 1:20 AM', 'Yes|2099-01-04T01:20:00Z|||number 0: same');
        Observer.Expect('01/04/2099 13:00 PM', 'No||DateInvalid|The date is not valid.|number 0: same');
        Observer.Expect('01/04/2099  12:00 PM', 'Yes|2099-01-04T12:00:00Z|||number 0: same');
        Observer.Expect('01/04/2099 23:59:59', 'Yes|2099-01-04T23:59:59Z|||number 0: same');
        Observer.Expect('01/04/2099 25:00', 'No||Evaluate|The value " 25:00" can''t be evaluated into type Time.|number 0: same');
        Observer.Expect('01/04/2099 noon', 'No||||number 0: same');
        Observer.Expect('01/04/2099T12:00', 'Yes|2099-01-04T00:00:00Z|||number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Year2099_EveryTimeTail_Statement()
    // CLAIM: Evaluate of a MM/DD/YYYY date in 2099, alone and with each of nine texts after it, into a DateTime, as a statement; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '01/04/2099', true, true);
        Observer.Expect('01/04/2099', 'ok|2099-01-04T00:00:00Z|number 0: same');
        Observer.Expect('01/04/2099 12:00 PM', 'ok|2099-01-04T12:00:00Z|number 0: same');
        Observer.Expect('01/04/2099 12:00 AM', 'ok|2099-01-04T00:00:00Z|number 0: same');
        Observer.Expect('01/04/2099 1:20 AM', 'ok|2099-01-04T01:20:00Z|number 0: same');
        Observer.Expect('01/04/2099 13:00 PM', 'err:The date is not valid.|DateInvalid||number 0: same');
        Observer.Expect('01/04/2099  12:00 PM', 'ok|2099-01-04T12:00:00Z|number 0: same');
        Observer.Expect('01/04/2099 23:59:59', 'ok|2099-01-04T23:59:59Z|number 0: same');
        Observer.Expect('01/04/2099 25:00', 'err:The value "01/04/2099 25:00" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('01/04/2099 noon', 'err:The value "01/04/2099 noon" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('01/04/2099T12:00', 'ok|2099-01-04T00:00:00Z|number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure Date_Year2100_EveryTimeTail_ResultUsed()
    // CLAIM: Evaluate of a MM/DD/YYYY date in 2100, alone and with each of nine texts after it, into a Date, with its result used; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '01/04/2100', false, false);
        Observer.Expect('01/04/2100', 'Yes|2100-01-04|||number 0: same');
        Observer.Expect('01/04/2100 12:00 PM', 'Yes|2100-01-04|||number 0: same');
        Observer.Expect('01/04/2100 12:00 AM', 'Yes|2100-01-04|||number 0: same');
        Observer.Expect('01/04/2100 1:20 AM', 'Yes|2100-01-04|||number 0: same');
        Observer.Expect('01/04/2100 13:00 PM', 'Yes|2100-01-04|||number 0: same');
        Observer.Expect('01/04/2100  12:00 PM', 'Yes|2100-01-04|||number 0: same');
        Observer.Expect('01/04/2100 23:59:59', 'Yes|2100-01-04|||number 0: same');
        Observer.Expect('01/04/2100 25:00', 'Yes|2100-01-04|||number 0: same');
        Observer.Expect('01/04/2100 noon', 'Yes|2100-01-04|||number 0: same');
        Observer.Expect('01/04/2100T12:00', 'Yes|2100-01-04|||number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure Date_Year2100_EveryTimeTail_Statement()
    // CLAIM: Evaluate of a MM/DD/YYYY date in 2100, alone and with each of nine texts after it, into a Date, as a statement; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '01/04/2100', false, true);
        Observer.Expect('01/04/2100', 'ok|2100-01-04|number 0: same');
        Observer.Expect('01/04/2100 12:00 PM', 'ok|2100-01-04|number 0: same');
        Observer.Expect('01/04/2100 12:00 AM', 'ok|2100-01-04|number 0: same');
        Observer.Expect('01/04/2100 1:20 AM', 'ok|2100-01-04|number 0: same');
        Observer.Expect('01/04/2100 13:00 PM', 'ok|2100-01-04|number 0: same');
        Observer.Expect('01/04/2100  12:00 PM', 'ok|2100-01-04|number 0: same');
        Observer.Expect('01/04/2100 23:59:59', 'ok|2100-01-04|number 0: same');
        Observer.Expect('01/04/2100 25:00', 'ok|2100-01-04|number 0: same');
        Observer.Expect('01/04/2100 noon', 'ok|2100-01-04|number 0: same');
        Observer.Expect('01/04/2100T12:00', 'ok|2100-01-04|number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Year2100_EveryTimeTail_ResultUsed()
    // CLAIM: Evaluate of a MM/DD/YYYY date in 2100, alone and with each of nine texts after it, into a DateTime, with its result used; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '01/04/2100', true, false);
        Observer.Expect('01/04/2100', 'Yes|2100-01-04T00:00:00Z|||number 0: same');
        Observer.Expect('01/04/2100 12:00 PM', 'Yes|2100-01-04T12:00:00Z|||number 0: same');
        Observer.Expect('01/04/2100 12:00 AM', 'Yes|2100-01-04T00:00:00Z|||number 0: same');
        Observer.Expect('01/04/2100 1:20 AM', 'Yes|2100-01-04T01:20:00Z|||number 0: same');
        Observer.Expect('01/04/2100 13:00 PM', 'No||DateInvalid|The date is not valid.|number 0: same');
        Observer.Expect('01/04/2100  12:00 PM', 'Yes|2100-01-04T12:00:00Z|||number 0: same');
        Observer.Expect('01/04/2100 23:59:59', 'Yes|2100-01-04T23:59:59Z|||number 0: same');
        Observer.Expect('01/04/2100 25:00', 'No||Evaluate|The value " 25:00" can''t be evaluated into type Time.|number 0: same');
        Observer.Expect('01/04/2100 noon', 'No||||number 0: same');
        Observer.Expect('01/04/2100T12:00', 'Yes|2100-01-04T00:00:00Z|||number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Year2100_EveryTimeTail_Statement()
    // CLAIM: Evaluate of a MM/DD/YYYY date in 2100, alone and with each of nine texts after it, into a DateTime, as a statement; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '01/04/2100', true, true);
        Observer.Expect('01/04/2100', 'ok|2100-01-04T00:00:00Z|number 0: same');
        Observer.Expect('01/04/2100 12:00 PM', 'ok|2100-01-04T12:00:00Z|number 0: same');
        Observer.Expect('01/04/2100 12:00 AM', 'ok|2100-01-04T00:00:00Z|number 0: same');
        Observer.Expect('01/04/2100 1:20 AM', 'ok|2100-01-04T01:20:00Z|number 0: same');
        Observer.Expect('01/04/2100 13:00 PM', 'err:The date is not valid.|DateInvalid||number 0: same');
        Observer.Expect('01/04/2100  12:00 PM', 'ok|2100-01-04T12:00:00Z|number 0: same');
        Observer.Expect('01/04/2100 23:59:59', 'ok|2100-01-04T23:59:59Z|number 0: same');
        Observer.Expect('01/04/2100 25:00', 'err:The value "01/04/2100 25:00" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('01/04/2100 noon', 'err:The value "01/04/2100 noon" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('01/04/2100T12:00', 'ok|2100-01-04T00:00:00Z|number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure Date_Day33_EveryTimeTail_ResultUsed()
    // CLAIM: Evaluate of day 33, alone and with each of nine texts after it, into a Date, with its result used; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '01/33/25', false, false);
        Observer.Expect('01/33/25', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('01/33/25 12:00 PM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('01/33/25 12:00 AM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('01/33/25 1:20 AM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('01/33/25 13:00 PM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('01/33/25  12:00 PM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('01/33/25 23:59:59', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('01/33/25 25:00', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('01/33/25 noon', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('01/33/25T12:00', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure Date_Day33_EveryTimeTail_Statement()
    // CLAIM: Evaluate of day 33, alone and with each of nine texts after it, into a Date, as a statement; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '01/33/25', false, true);
        Observer.Expect('01/33/25', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('01/33/25 12:00 PM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('01/33/25 12:00 AM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('01/33/25 1:20 AM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('01/33/25 13:00 PM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('01/33/25  12:00 PM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('01/33/25 23:59:59', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('01/33/25 25:00', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('01/33/25 noon', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('01/33/25T12:00', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Day33_EveryTimeTail_ResultUsed()
    // CLAIM: Evaluate of day 33, alone and with each of nine texts after it, into a DateTime, with its result used; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '01/33/25', true, false);
        Observer.Expect('01/33/25', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('01/33/25 12:00 PM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('01/33/25 12:00 AM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('01/33/25 1:20 AM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('01/33/25 13:00 PM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('01/33/25  12:00 PM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('01/33/25 23:59:59', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('01/33/25 25:00', 'No||Evaluate|The value " 25:00" can''t be evaluated into type Time.|number 0: same');
        Observer.Expect('01/33/25 noon', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('01/33/25T12:00', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Day33_EveryTimeTail_Statement()
    // CLAIM: Evaluate of day 33, alone and with each of nine texts after it, into a DateTime, as a statement; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '01/33/25', true, true);
        Observer.Expect('01/33/25', 'err:The value "01/33/25" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('01/33/25 12:00 PM', 'err:The value "01/33/25 12:00 PM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('01/33/25 12:00 AM', 'err:The value "01/33/25 12:00 AM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('01/33/25 1:20 AM', 'err:The value "01/33/25 1:20 AM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('01/33/25 13:00 PM', 'err:The value "01/33/25 13:00 PM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('01/33/25  12:00 PM', 'err:The value "01/33/25  12:00 PM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('01/33/25 23:59:59', 'err:The value "01/33/25 23:59:59" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('01/33/25 25:00', 'err:The value "01/33/25 25:00" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('01/33/25 noon', 'err:The value "01/33/25 noon" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('01/33/25T12:00', 'err:The value "01/33/25T12:00" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure Date_Day99_EveryTimeTail_ResultUsed()
    // CLAIM: Evaluate of day 99, alone and with each of nine texts after it, into a Date, with its result used; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '01/99/25', false, false);
        Observer.Expect('01/99/25', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('01/99/25 12:00 PM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('01/99/25 12:00 AM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('01/99/25 1:20 AM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('01/99/25 13:00 PM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('01/99/25  12:00 PM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('01/99/25 23:59:59', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('01/99/25 25:00', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('01/99/25 noon', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('01/99/25T12:00', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure Date_Day99_EveryTimeTail_Statement()
    // CLAIM: Evaluate of day 99, alone and with each of nine texts after it, into a Date, as a statement; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '01/99/25', false, true);
        Observer.Expect('01/99/25', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('01/99/25 12:00 PM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('01/99/25 12:00 AM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('01/99/25 1:20 AM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('01/99/25 13:00 PM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('01/99/25  12:00 PM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('01/99/25 23:59:59', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('01/99/25 25:00', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('01/99/25 noon', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('01/99/25T12:00', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Day99_EveryTimeTail_ResultUsed()
    // CLAIM: Evaluate of day 99, alone and with each of nine texts after it, into a DateTime, with its result used; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '01/99/25', true, false);
        Observer.Expect('01/99/25', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('01/99/25 12:00 PM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('01/99/25 12:00 AM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('01/99/25 1:20 AM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('01/99/25 13:00 PM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('01/99/25  12:00 PM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('01/99/25 23:59:59', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('01/99/25 25:00', 'No||Evaluate|The value " 25:00" can''t be evaluated into type Time.|number 0: same');
        Observer.Expect('01/99/25 noon', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('01/99/25T12:00', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Day99_EveryTimeTail_Statement()
    // CLAIM: Evaluate of day 99, alone and with each of nine texts after it, into a DateTime, as a statement; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '01/99/25', true, true);
        Observer.Expect('01/99/25', 'err:The value "01/99/25" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('01/99/25 12:00 PM', 'err:The value "01/99/25 12:00 PM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('01/99/25 12:00 AM', 'err:The value "01/99/25 12:00 AM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('01/99/25 1:20 AM', 'err:The value "01/99/25 1:20 AM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('01/99/25 13:00 PM', 'err:The value "01/99/25 13:00 PM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('01/99/25  12:00 PM', 'err:The value "01/99/25  12:00 PM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('01/99/25 23:59:59', 'err:The value "01/99/25 23:59:59" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('01/99/25 25:00', 'err:The value "01/99/25 25:00" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('01/99/25 noon', 'err:The value "01/99/25 noon" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('01/99/25T12:00', 'err:The value "01/99/25T12:00" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure Date_Month14_EveryTimeTail_ResultUsed()
    // CLAIM: Evaluate of month 14, alone and with each of nine texts after it, into a Date, with its result used; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '14/04/25', false, false);
        Observer.Expect('14/04/25', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('14/04/25 12:00 PM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('14/04/25 12:00 AM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('14/04/25 1:20 AM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('14/04/25 13:00 PM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('14/04/25  12:00 PM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('14/04/25 23:59:59', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('14/04/25 25:00', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('14/04/25 noon', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('14/04/25T12:00', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure Date_Month14_EveryTimeTail_Statement()
    // CLAIM: Evaluate of month 14, alone and with each of nine texts after it, into a Date, as a statement; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '14/04/25', false, true);
        Observer.Expect('14/04/25', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('14/04/25 12:00 PM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('14/04/25 12:00 AM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('14/04/25 1:20 AM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('14/04/25 13:00 PM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('14/04/25  12:00 PM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('14/04/25 23:59:59', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('14/04/25 25:00', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('14/04/25 noon', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('14/04/25T12:00', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Month14_EveryTimeTail_ResultUsed()
    // CLAIM: Evaluate of month 14, alone and with each of nine texts after it, into a DateTime, with its result used; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '14/04/25', true, false);
        Observer.Expect('14/04/25', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('14/04/25 12:00 PM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('14/04/25 12:00 AM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('14/04/25 1:20 AM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('14/04/25 13:00 PM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('14/04/25  12:00 PM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('14/04/25 23:59:59', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('14/04/25 25:00', 'No||Evaluate|The value " 25:00" can''t be evaluated into type Time.|number 0: same');
        Observer.Expect('14/04/25 noon', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('14/04/25T12:00', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Month14_EveryTimeTail_Statement()
    // CLAIM: Evaluate of month 14, alone and with each of nine texts after it, into a DateTime, as a statement; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '14/04/25', true, true);
        Observer.Expect('14/04/25', 'err:The value "14/04/25" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('14/04/25 12:00 PM', 'err:The value "14/04/25 12:00 PM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('14/04/25 12:00 AM', 'err:The value "14/04/25 12:00 AM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('14/04/25 1:20 AM', 'err:The value "14/04/25 1:20 AM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('14/04/25 13:00 PM', 'err:The value "14/04/25 13:00 PM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('14/04/25  12:00 PM', 'err:The value "14/04/25  12:00 PM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('14/04/25 23:59:59', 'err:The value "14/04/25 23:59:59" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('14/04/25 25:00', 'err:The value "14/04/25 25:00" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('14/04/25 noon', 'err:The value "14/04/25 noon" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('14/04/25T12:00', 'err:The value "14/04/25T12:00" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure Date_Month99_EveryTimeTail_ResultUsed()
    // CLAIM: Evaluate of month 99, alone and with each of nine texts after it, into a Date, with its result used; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '99/04/25', false, false);
        Observer.Expect('99/04/25', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('99/04/25 12:00 PM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('99/04/25 12:00 AM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('99/04/25 1:20 AM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('99/04/25 13:00 PM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('99/04/25  12:00 PM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('99/04/25 23:59:59', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('99/04/25 25:00', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('99/04/25 noon', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('99/04/25T12:00', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure Date_Month99_EveryTimeTail_Statement()
    // CLAIM: Evaluate of month 99, alone and with each of nine texts after it, into a Date, as a statement; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '99/04/25', false, true);
        Observer.Expect('99/04/25', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('99/04/25 12:00 PM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('99/04/25 12:00 AM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('99/04/25 1:20 AM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('99/04/25 13:00 PM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('99/04/25  12:00 PM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('99/04/25 23:59:59', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('99/04/25 25:00', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('99/04/25 noon', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('99/04/25T12:00', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Month99_EveryTimeTail_ResultUsed()
    // CLAIM: Evaluate of month 99, alone and with each of nine texts after it, into a DateTime, with its result used; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '99/04/25', true, false);
        Observer.Expect('99/04/25', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('99/04/25 12:00 PM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('99/04/25 12:00 AM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('99/04/25 1:20 AM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('99/04/25 13:00 PM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('99/04/25  12:00 PM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('99/04/25 23:59:59', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('99/04/25 25:00', 'No||Evaluate|The value " 25:00" can''t be evaluated into type Time.|number 0: same');
        Observer.Expect('99/04/25 noon', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('99/04/25T12:00', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Month99_EveryTimeTail_Statement()
    // CLAIM: Evaluate of month 99, alone and with each of nine texts after it, into a DateTime, as a statement; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '99/04/25', true, true);
        Observer.Expect('99/04/25', 'err:The value "99/04/25" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('99/04/25 12:00 PM', 'err:The value "99/04/25 12:00 PM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('99/04/25 12:00 AM', 'err:The value "99/04/25 12:00 AM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('99/04/25 1:20 AM', 'err:The value "99/04/25 1:20 AM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('99/04/25 13:00 PM', 'err:The value "99/04/25 13:00 PM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('99/04/25  12:00 PM', 'err:The value "99/04/25  12:00 PM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('99/04/25 23:59:59', 'err:The value "99/04/25 23:59:59" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('99/04/25 25:00', 'err:The value "99/04/25 25:00" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('99/04/25 noon', 'err:The value "99/04/25 noon" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('99/04/25T12:00', 'err:The value "99/04/25T12:00" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure Date_Month13Day32_EveryTimeTail_ResultUsed()
    // CLAIM: Evaluate of month 13 and day 32, alone and with each of nine texts after it, into a Date, with its result used; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '13/32/25', false, false);
        Observer.Expect('13/32/25', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('13/32/25 12:00 PM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('13/32/25 12:00 AM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('13/32/25 1:20 AM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('13/32/25 13:00 PM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('13/32/25  12:00 PM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('13/32/25 23:59:59', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('13/32/25 25:00', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('13/32/25 noon', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('13/32/25T12:00', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure Date_Month13Day32_EveryTimeTail_Statement()
    // CLAIM: Evaluate of month 13 and day 32, alone and with each of nine texts after it, into a Date, as a statement; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '13/32/25', false, true);
        Observer.Expect('13/32/25', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('13/32/25 12:00 PM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('13/32/25 12:00 AM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('13/32/25 1:20 AM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('13/32/25 13:00 PM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('13/32/25  12:00 PM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('13/32/25 23:59:59', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('13/32/25 25:00', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('13/32/25 noon', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('13/32/25T12:00', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Month13Day32_EveryTimeTail_ResultUsed()
    // CLAIM: Evaluate of month 13 and day 32, alone and with each of nine texts after it, into a DateTime, with its result used; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '13/32/25', true, false);
        Observer.Expect('13/32/25', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('13/32/25 12:00 PM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('13/32/25 12:00 AM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('13/32/25 1:20 AM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('13/32/25 13:00 PM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('13/32/25  12:00 PM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('13/32/25 23:59:59', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('13/32/25 25:00', 'No||Evaluate|The value " 25:00" can''t be evaluated into type Time.|number 0: same');
        Observer.Expect('13/32/25 noon', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('13/32/25T12:00', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Month13Day32_EveryTimeTail_Statement()
    // CLAIM: Evaluate of month 13 and day 32, alone and with each of nine texts after it, into a DateTime, as a statement; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '13/32/25', true, true);
        Observer.Expect('13/32/25', 'err:The value "13/32/25" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('13/32/25 12:00 PM', 'err:The value "13/32/25 12:00 PM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('13/32/25 12:00 AM', 'err:The value "13/32/25 12:00 AM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('13/32/25 1:20 AM', 'err:The value "13/32/25 1:20 AM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('13/32/25 13:00 PM', 'err:The value "13/32/25 13:00 PM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('13/32/25  12:00 PM', 'err:The value "13/32/25  12:00 PM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('13/32/25 23:59:59', 'err:The value "13/32/25 23:59:59" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('13/32/25 25:00', 'err:The value "13/32/25 25:00" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('13/32/25 noon', 'err:The value "13/32/25 noon" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('13/32/25T12:00', 'err:The value "13/32/25T12:00" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure Date_Month13Day00_EveryTimeTail_ResultUsed()
    // CLAIM: Evaluate of month 13 and day 00, alone and with each of nine texts after it, into a Date, with its result used; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '13/00/25', false, false);
        Observer.Expect('13/00/25', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('13/00/25 12:00 PM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('13/00/25 12:00 AM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('13/00/25 1:20 AM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('13/00/25 13:00 PM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('13/00/25  12:00 PM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('13/00/25 23:59:59', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('13/00/25 25:00', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('13/00/25 noon', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('13/00/25T12:00', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure Date_Month13Day00_EveryTimeTail_Statement()
    // CLAIM: Evaluate of month 13 and day 00, alone and with each of nine texts after it, into a Date, as a statement; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '13/00/25', false, true);
        Observer.Expect('13/00/25', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('13/00/25 12:00 PM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('13/00/25 12:00 AM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('13/00/25 1:20 AM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('13/00/25 13:00 PM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('13/00/25  12:00 PM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('13/00/25 23:59:59', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('13/00/25 25:00', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('13/00/25 noon', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('13/00/25T12:00', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Month13Day00_EveryTimeTail_ResultUsed()
    // CLAIM: Evaluate of month 13 and day 00, alone and with each of nine texts after it, into a DateTime, with its result used; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '13/00/25', true, false);
        Observer.Expect('13/00/25', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('13/00/25 12:00 PM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('13/00/25 12:00 AM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('13/00/25 1:20 AM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('13/00/25 13:00 PM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('13/00/25  12:00 PM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('13/00/25 23:59:59', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('13/00/25 25:00', 'No||Evaluate|The value " 25:00" can''t be evaluated into type Time.|number 0: same');
        Observer.Expect('13/00/25 noon', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('13/00/25T12:00', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Month13Day00_EveryTimeTail_Statement()
    // CLAIM: Evaluate of month 13 and day 00, alone and with each of nine texts after it, into a DateTime, as a statement; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '13/00/25', true, true);
        Observer.Expect('13/00/25', 'err:The value "13/00/25" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('13/00/25 12:00 PM', 'err:The value "13/00/25 12:00 PM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('13/00/25 12:00 AM', 'err:The value "13/00/25 12:00 AM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('13/00/25 1:20 AM', 'err:The value "13/00/25 1:20 AM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('13/00/25 13:00 PM', 'err:The value "13/00/25 13:00 PM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('13/00/25  12:00 PM', 'err:The value "13/00/25  12:00 PM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('13/00/25 23:59:59', 'err:The value "13/00/25 23:59:59" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('13/00/25 25:00', 'err:The value "13/00/25 25:00" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('13/00/25 noon', 'err:The value "13/00/25 noon" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('13/00/25T12:00', 'err:The value "13/00/25T12:00" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure Date_Month00Day00_EveryTimeTail_ResultUsed()
    // CLAIM: Evaluate of month 00 and day 00, alone and with each of nine texts after it, into a Date, with its result used; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '00/00/25', false, false);
        Observer.Expect('00/00/25', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('00/00/25 12:00 PM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('00/00/25 12:00 AM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('00/00/25 1:20 AM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('00/00/25 13:00 PM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('00/00/25  12:00 PM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('00/00/25 23:59:59', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('00/00/25 25:00', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('00/00/25 noon', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('00/00/25T12:00', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure Date_Month00Day00_EveryTimeTail_Statement()
    // CLAIM: Evaluate of month 00 and day 00, alone and with each of nine texts after it, into a Date, as a statement; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '00/00/25', false, true);
        Observer.Expect('00/00/25', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('00/00/25 12:00 PM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('00/00/25 12:00 AM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('00/00/25 1:20 AM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('00/00/25 13:00 PM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('00/00/25  12:00 PM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('00/00/25 23:59:59', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('00/00/25 25:00', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('00/00/25 noon', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('00/00/25T12:00', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Month00Day00_EveryTimeTail_ResultUsed()
    // CLAIM: Evaluate of month 00 and day 00, alone and with each of nine texts after it, into a DateTime, with its result used; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '00/00/25', true, false);
        Observer.Expect('00/00/25', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('00/00/25 12:00 PM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('00/00/25 12:00 AM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('00/00/25 1:20 AM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('00/00/25 13:00 PM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('00/00/25  12:00 PM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('00/00/25 23:59:59', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('00/00/25 25:00', 'No||Evaluate|The value " 25:00" can''t be evaluated into type Time.|number 0: same');
        Observer.Expect('00/00/25 noon', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('00/00/25T12:00', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Month00Day00_EveryTimeTail_Statement()
    // CLAIM: Evaluate of month 00 and day 00, alone and with each of nine texts after it, into a DateTime, as a statement; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '00/00/25', true, true);
        Observer.Expect('00/00/25', 'err:The value "00/00/25" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('00/00/25 12:00 PM', 'err:The value "00/00/25 12:00 PM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('00/00/25 12:00 AM', 'err:The value "00/00/25 12:00 AM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('00/00/25 1:20 AM', 'err:The value "00/00/25 1:20 AM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('00/00/25 13:00 PM', 'err:The value "00/00/25 13:00 PM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('00/00/25  12:00 PM', 'err:The value "00/00/25  12:00 PM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('00/00/25 23:59:59', 'err:The value "00/00/25 23:59:59" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('00/00/25 25:00', 'err:The value "00/00/25 25:00" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('00/00/25 noon', 'err:The value "00/00/25 noon" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('00/00/25T12:00', 'err:The value "00/00/25T12:00" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure Date_Month00Day32_EveryTimeTail_ResultUsed()
    // CLAIM: Evaluate of month 00 and day 32, alone and with each of nine texts after it, into a Date, with its result used; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '00/32/25', false, false);
        Observer.Expect('00/32/25', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('00/32/25 12:00 PM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('00/32/25 12:00 AM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('00/32/25 1:20 AM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('00/32/25 13:00 PM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('00/32/25  12:00 PM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('00/32/25 23:59:59', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('00/32/25 25:00', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('00/32/25 noon', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('00/32/25T12:00', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure Date_Month00Day32_EveryTimeTail_Statement()
    // CLAIM: Evaluate of month 00 and day 32, alone and with each of nine texts after it, into a Date, as a statement; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '00/32/25', false, true);
        Observer.Expect('00/32/25', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('00/32/25 12:00 PM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('00/32/25 12:00 AM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('00/32/25 1:20 AM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('00/32/25 13:00 PM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('00/32/25  12:00 PM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('00/32/25 23:59:59', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('00/32/25 25:00', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('00/32/25 noon', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('00/32/25T12:00', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Month00Day32_EveryTimeTail_ResultUsed()
    // CLAIM: Evaluate of month 00 and day 32, alone and with each of nine texts after it, into a DateTime, with its result used; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '00/32/25', true, false);
        Observer.Expect('00/32/25', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('00/32/25 12:00 PM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('00/32/25 12:00 AM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('00/32/25 1:20 AM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('00/32/25 13:00 PM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('00/32/25  12:00 PM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('00/32/25 23:59:59', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('00/32/25 25:00', 'No||Evaluate|The value " 25:00" can''t be evaluated into type Time.|number 0: same');
        Observer.Expect('00/32/25 noon', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('00/32/25T12:00', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Month00Day32_EveryTimeTail_Statement()
    // CLAIM: Evaluate of month 00 and day 32, alone and with each of nine texts after it, into a DateTime, as a statement; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '00/32/25', true, true);
        Observer.Expect('00/32/25', 'err:The value "00/32/25" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('00/32/25 12:00 PM', 'err:The value "00/32/25 12:00 PM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('00/32/25 12:00 AM', 'err:The value "00/32/25 12:00 AM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('00/32/25 1:20 AM', 'err:The value "00/32/25 1:20 AM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('00/32/25 13:00 PM', 'err:The value "00/32/25 13:00 PM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('00/32/25  12:00 PM', 'err:The value "00/32/25  12:00 PM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('00/32/25 23:59:59', 'err:The value "00/32/25 23:59:59" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('00/32/25 25:00', 'err:The value "00/32/25 25:00" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('00/32/25 noon', 'err:The value "00/32/25 noon" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('00/32/25T12:00', 'err:The value "00/32/25T12:00" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure Date_Month99Day99_EveryTimeTail_ResultUsed()
    // CLAIM: Evaluate of month 99 and day 99, alone and with each of nine texts after it, into a Date, with its result used; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '99/99/25', false, false);
        Observer.Expect('99/99/25', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('99/99/25 12:00 PM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('99/99/25 12:00 AM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('99/99/25 1:20 AM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('99/99/25 13:00 PM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('99/99/25  12:00 PM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('99/99/25 23:59:59', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('99/99/25 25:00', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('99/99/25 noon', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('99/99/25T12:00', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure Date_Month99Day99_EveryTimeTail_Statement()
    // CLAIM: Evaluate of month 99 and day 99, alone and with each of nine texts after it, into a Date, as a statement; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '99/99/25', false, true);
        Observer.Expect('99/99/25', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('99/99/25 12:00 PM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('99/99/25 12:00 AM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('99/99/25 1:20 AM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('99/99/25 13:00 PM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('99/99/25  12:00 PM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('99/99/25 23:59:59', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('99/99/25 25:00', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('99/99/25 noon', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('99/99/25T12:00', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Month99Day99_EveryTimeTail_ResultUsed()
    // CLAIM: Evaluate of month 99 and day 99, alone and with each of nine texts after it, into a DateTime, with its result used; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '99/99/25', true, false);
        Observer.Expect('99/99/25', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('99/99/25 12:00 PM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('99/99/25 12:00 AM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('99/99/25 1:20 AM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('99/99/25 13:00 PM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('99/99/25  12:00 PM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('99/99/25 23:59:59', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('99/99/25 25:00', 'No||Evaluate|The value " 25:00" can''t be evaluated into type Time.|number 0: same');
        Observer.Expect('99/99/25 noon', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('99/99/25T12:00', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Month99Day99_EveryTimeTail_Statement()
    // CLAIM: Evaluate of month 99 and day 99, alone and with each of nine texts after it, into a DateTime, as a statement; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '99/99/25', true, true);
        Observer.Expect('99/99/25', 'err:The value "99/99/25" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('99/99/25 12:00 PM', 'err:The value "99/99/25 12:00 PM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('99/99/25 12:00 AM', 'err:The value "99/99/25 12:00 AM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('99/99/25 1:20 AM', 'err:The value "99/99/25 1:20 AM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('99/99/25 13:00 PM', 'err:The value "99/99/25 13:00 PM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('99/99/25  12:00 PM', 'err:The value "99/99/25  12:00 PM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('99/99/25 23:59:59', 'err:The value "99/99/25 23:59:59" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('99/99/25 25:00', 'err:The value "99/99/25 25:00" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('99/99/25 noon', 'err:The value "99/99/25 noon" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('99/99/25T12:00', 'err:The value "99/99/25T12:00" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure Date_Day31OfApril_EveryTimeTail_ResultUsed()
    // CLAIM: Evaluate of April 31, alone and with each of nine texts after it, into a Date, with its result used; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '04/31/25', false, false);
        Observer.Expect('04/31/25', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('04/31/25 12:00 PM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('04/31/25 12:00 AM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('04/31/25 1:20 AM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('04/31/25 13:00 PM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('04/31/25  12:00 PM', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('04/31/25 23:59:59', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('04/31/25 25:00', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('04/31/25 noon', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('04/31/25T12:00', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure Date_Day31OfApril_EveryTimeTail_Statement()
    // CLAIM: Evaluate of April 31, alone and with each of nine texts after it, into a Date, as a statement; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '04/31/25', false, true);
        Observer.Expect('04/31/25', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('04/31/25 12:00 PM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('04/31/25 12:00 AM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('04/31/25 1:20 AM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('04/31/25 13:00 PM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('04/31/25  12:00 PM', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('04/31/25 23:59:59', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('04/31/25 25:00', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('04/31/25 noon', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Expect('04/31/25T12:00', 'err:<Date error of the whole text>|Evaluate||number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Day31OfApril_EveryTimeTail_ResultUsed()
    // CLAIM: Evaluate of April 31, alone and with each of nine texts after it, into a DateTime, with its result used; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '04/31/25', true, false);
        Observer.Expect('04/31/25', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Expect('04/31/25 12:00 PM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('04/31/25 12:00 AM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('04/31/25 1:20 AM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('04/31/25 13:00 PM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('04/31/25  12:00 PM', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('04/31/25 23:59:59', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('04/31/25 25:00', 'No||Evaluate|The value " 25:00" can''t be evaluated into type Time.|number 0: same');
        Observer.Expect('04/31/25 noon', 'No||Evaluate|<Date error of the date part>|number 0: same');
        Observer.Expect('04/31/25T12:00', 'No||Evaluate|<Date error of the whole text>|number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Day31OfApril_EveryTimeTail_Statement()
    // CLAIM: Evaluate of April 31, alone and with each of nine texts after it, into a DateTime, as a statement; no number and number 0 answer the same.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Tails(Observer, '04/31/25', true, true);
        Observer.Expect('04/31/25', 'err:The value "04/31/25" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('04/31/25 12:00 PM', 'err:The value "04/31/25 12:00 PM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('04/31/25 12:00 AM', 'err:The value "04/31/25 12:00 AM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('04/31/25 1:20 AM', 'err:The value "04/31/25 1:20 AM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('04/31/25 13:00 PM', 'err:The value "04/31/25 13:00 PM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('04/31/25  12:00 PM', 'err:The value "04/31/25  12:00 PM" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('04/31/25 23:59:59', 'err:The value "04/31/25 23:59:59" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('04/31/25 25:00', 'err:The value "04/31/25 25:00" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('04/31/25 noon', 'err:The value "04/31/25 noon" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Expect('04/31/25T12:00', 'err:The value "04/31/25T12:00" can''t be evaluated into type DateTime.|Evaluate||number 0: same');
        Observer.Verify();
    end;

    [Test]
    procedure Date_Number1_EveryTimeTail_ResultUsed()
    // CLAIM: Evaluate of a short US date, alone and with each of nine texts after it, into a Date with format number 1, with its result used, gives the value, error code and error text it gives without a number, for dates that exist and dates that do not.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        AsNumber(Observer, 1, false, false);
        Observer.Expect('01/04/25', 'all ten texts as without a number');
        Observer.Expect('1/4/25', 'all ten texts as without a number');
        Observer.Expect('01/04/2025', 'all ten texts as without a number');
        Observer.Expect('01/04/1899', 'all ten texts as without a number');
        Observer.Expect('01/04/2100', 'all ten texts as without a number');
        Observer.Expect('13/04/25', 'all ten texts as without a number');
        Observer.Expect('00/01/25', 'all ten texts as without a number');
        Observer.Expect('02/30/25', 'all ten texts as without a number');
        Observer.Expect('01/00/25', 'all ten texts as without a number');
        Observer.Expect('01/32/25', 'all ten texts as without a number');
        Observer.Expect('13/32/25', 'all ten texts as without a number');
        Observer.Verify();
    end;

    [Test]
    procedure Date_Number1_EveryTimeTail_Statement()
    // CLAIM: Evaluate of a short US date, alone and with each of nine texts after it, into a Date with format number 1, as a statement, gives the value, error code and error text it gives without a number, for dates that exist and dates that do not.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        AsNumber(Observer, 1, false, true);
        Observer.Expect('01/04/25', 'all ten texts as without a number');
        Observer.Expect('1/4/25', 'all ten texts as without a number');
        Observer.Expect('01/04/2025', 'all ten texts as without a number');
        Observer.Expect('01/04/1899', 'all ten texts as without a number');
        Observer.Expect('01/04/2100', 'all ten texts as without a number');
        Observer.Expect('13/04/25', 'all ten texts as without a number');
        Observer.Expect('00/01/25', 'all ten texts as without a number');
        Observer.Expect('02/30/25', 'all ten texts as without a number');
        Observer.Expect('01/00/25', 'all ten texts as without a number');
        Observer.Expect('01/32/25', 'all ten texts as without a number');
        Observer.Expect('13/32/25', 'all ten texts as without a number');
        Observer.Verify();
    end;

    [Test]
    procedure Date_Number2_EveryTimeTail_ResultUsed()
    // CLAIM: Evaluate of a short US date, alone and with each of nine texts after it, into a Date with format number 2, with its result used, gives the value, error code and error text it gives without a number, for dates that exist and dates that do not.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        AsNumber(Observer, 2, false, false);
        Observer.Expect('01/04/25', 'all ten texts as without a number');
        Observer.Expect('1/4/25', 'all ten texts as without a number');
        Observer.Expect('01/04/2025', 'all ten texts as without a number');
        Observer.Expect('01/04/1899', 'all ten texts as without a number');
        Observer.Expect('01/04/2100', 'all ten texts as without a number');
        Observer.Expect('13/04/25', 'all ten texts as without a number');
        Observer.Expect('00/01/25', 'all ten texts as without a number');
        Observer.Expect('02/30/25', 'all ten texts as without a number');
        Observer.Expect('01/00/25', 'all ten texts as without a number');
        Observer.Expect('01/32/25', 'all ten texts as without a number');
        Observer.Expect('13/32/25', 'all ten texts as without a number');
        Observer.Verify();
    end;

    [Test]
    procedure Date_Number2_EveryTimeTail_Statement()
    // CLAIM: Evaluate of a short US date, alone and with each of nine texts after it, into a Date with format number 2, as a statement, gives the value, error code and error text it gives without a number, for dates that exist and dates that do not.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        AsNumber(Observer, 2, false, true);
        Observer.Expect('01/04/25', 'all ten texts as without a number');
        Observer.Expect('1/4/25', 'all ten texts as without a number');
        Observer.Expect('01/04/2025', 'all ten texts as without a number');
        Observer.Expect('01/04/1899', 'all ten texts as without a number');
        Observer.Expect('01/04/2100', 'all ten texts as without a number');
        Observer.Expect('13/04/25', 'all ten texts as without a number');
        Observer.Expect('00/01/25', 'all ten texts as without a number');
        Observer.Expect('02/30/25', 'all ten texts as without a number');
        Observer.Expect('01/00/25', 'all ten texts as without a number');
        Observer.Expect('01/32/25', 'all ten texts as without a number');
        Observer.Expect('13/32/25', 'all ten texts as without a number');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Number1_EveryTimeTail_ResultUsed()
    // CLAIM: Evaluate of a short US date, alone and with each of nine texts after it, into a DateTime with format number 1, with its result used, gives the value, error code and error text it gives without a number, for dates that exist and dates that do not.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        AsNumber(Observer, 1, true, false);
        Observer.Expect('01/04/25', 'all ten texts as without a number');
        Observer.Expect('1/4/25', 'all ten texts as without a number');
        Observer.Expect('01/04/2025', 'all ten texts as without a number');
        Observer.Expect('01/04/1899', 'all ten texts as without a number');
        Observer.Expect('01/04/2100', 'all ten texts as without a number');
        Observer.Expect('13/04/25', 'all ten texts as without a number');
        Observer.Expect('00/01/25', 'all ten texts as without a number');
        Observer.Expect('02/30/25', 'all ten texts as without a number');
        Observer.Expect('01/00/25', 'all ten texts as without a number');
        Observer.Expect('01/32/25', 'all ten texts as without a number');
        Observer.Expect('13/32/25', 'all ten texts as without a number');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Number1_EveryTimeTail_Statement()
    // CLAIM: Evaluate of a short US date, alone and with each of nine texts after it, into a DateTime with format number 1, as a statement, gives the value, error code and error text it gives without a number, for dates that exist and dates that do not.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        AsNumber(Observer, 1, true, true);
        Observer.Expect('01/04/25', 'all ten texts as without a number');
        Observer.Expect('1/4/25', 'all ten texts as without a number');
        Observer.Expect('01/04/2025', 'all ten texts as without a number');
        Observer.Expect('01/04/1899', 'all ten texts as without a number');
        Observer.Expect('01/04/2100', 'all ten texts as without a number');
        Observer.Expect('13/04/25', 'all ten texts as without a number');
        Observer.Expect('00/01/25', 'all ten texts as without a number');
        Observer.Expect('02/30/25', 'all ten texts as without a number');
        Observer.Expect('01/00/25', 'all ten texts as without a number');
        Observer.Expect('01/32/25', 'all ten texts as without a number');
        Observer.Expect('13/32/25', 'all ten texts as without a number');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Number2_EveryTimeTail_ResultUsed()
    // CLAIM: Evaluate of a short US date, alone and with each of nine texts after it, into a DateTime with format number 2, with its result used, gives the value, error code and error text it gives without a number, for dates that exist and dates that do not.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        AsNumber(Observer, 2, true, false);
        Observer.Expect('01/04/25', 'all ten texts as without a number');
        Observer.Expect('1/4/25', 'all ten texts as without a number');
        Observer.Expect('01/04/2025', 'all ten texts as without a number');
        Observer.Expect('01/04/1899', 'all ten texts as without a number');
        Observer.Expect('01/04/2100', 'all ten texts as without a number');
        Observer.Expect('13/04/25', 'all ten texts as without a number');
        Observer.Expect('00/01/25', 'all ten texts as without a number');
        Observer.Expect('02/30/25', 'all ten texts as without a number');
        Observer.Expect('01/00/25', 'all ten texts as without a number');
        Observer.Expect('01/32/25', 'all ten texts as without a number');
        Observer.Expect('13/32/25', 'all ten texts as without a number');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Number2_EveryTimeTail_Statement()
    // CLAIM: Evaluate of a short US date, alone and with each of nine texts after it, into a DateTime with format number 2, as a statement, gives the value, error code and error text it gives without a number, for dates that exist and dates that do not.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        AsNumber(Observer, 2, true, true);
        Observer.Expect('01/04/25', 'all ten texts as without a number');
        Observer.Expect('1/4/25', 'all ten texts as without a number');
        Observer.Expect('01/04/2025', 'all ten texts as without a number');
        Observer.Expect('01/04/1899', 'all ten texts as without a number');
        Observer.Expect('01/04/2100', 'all ten texts as without a number');
        Observer.Expect('13/04/25', 'all ten texts as without a number');
        Observer.Expect('00/01/25', 'all ten texts as without a number');
        Observer.Expect('02/30/25', 'all ten texts as without a number');
        Observer.Expect('01/00/25', 'all ten texts as without a number');
        Observer.Expect('01/32/25', 'all ten texts as without a number');
        Observer.Expect('13/32/25', 'all ten texts as without a number');
        Observer.Verify();
    end;

    // Dates of every group, each with every time tail: which texts the format number reads in another way than no number does.
    local procedure AsNumber(var Observer: Codeunit "Probe Observer"; Fmt: Integer; ToDateTime: Boolean; AsStatement: Boolean)
    var
        DatePart: Text;
    begin
        foreach DatePart in '01/04/25,1/4/25,01/04/2025,01/04/1899,01/04/2100,13/04/25,00/01/25,02/30/25,01/00/25,01/32/25,13/32/25'.Split(',') do
            Observer.Observe(DatePart, OtherThanNoNumber(DatePart, Fmt, ToDateTime, AsStatement));
    end;

    local procedure OtherThanNoNumber(DatePart: Text; Fmt: Integer; ToDateTime: Boolean; AsStatement: Boolean) Others: Text
    var
        Tail: Text;
    begin
        foreach Tail in ', 12:00 PM, 12:00 AM, 1:20 AM, 13:00 PM,  12:00 PM, 23:59:59, 25:00, noon,T12:00'.Split(',') do
            if OneForm(DatePart + Tail, ToDateTime, Fmt, AsStatement) <> OneForm(DatePart + Tail, ToDateTime, -1, AsStatement) then
                Others += '[' + DatePart + Tail + ']';
        if Others = '' then
            Others := 'all ten texts as without a number';
    end;
}
