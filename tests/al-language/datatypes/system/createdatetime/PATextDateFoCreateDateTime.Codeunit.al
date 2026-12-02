// Observe-only probes (writer A). Rows: Format milliseconds/standard numbers, Trim, text edge functions, DelChr,
// time zone of CreateDateTime, closing dates, Date2DWY, CalcDate, DateFormula Evaluate, Format strings, Option format.
codeunit 56910 "PA Text Date Fo CreateDateTime"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Dates_CreateDateTimeRoundTrip()
    var
        O: Codeunit "Probe Observer";
        Dt: DateTime;
    begin
        Dt := CreateDateTime(DMY2Date(15, 1, 2024), 233000T);
        O.Observe('dt2date_late', Format(DT2Date(Dt), 0, 9));
        O.Observe('dt2time_late', Format(DT2Time(Dt), 0, 9));
        O.Observe('fmt_hours', Format(Dt, 0, '<Hours24>:<Minutes>'));
        O.Observe('fmt_date_codes', Format(Dt, 0, '<Year4>-<Month,2>-<Day,2>'));
        Dt := CreateDateTime(DMY2Date(15, 1, 2024), 003000T);
        O.Observe('dt2date_early', Format(DT2Date(Dt), 0, 9));
        O.Observe('dt2time_early', Format(DT2Time(Dt), 0, 9));
        O.Observe('fmt_early', Format(Dt, 0, '<Year4>-<Month,2>-<Day,2> <Hours24>:<Minutes>'));
        Dt := CreateDateTime(0D, 0T);
        O.Observe('createdatetime_0D_0T', Format(Dt, 0, 9));
        Dt := CreateDateTime(DMY2Date(15, 1, 2024), 0T);
        O.Observe('createdatetime_date_0T', Format(Dt, 0, 9));
        asserterror Dt := CreateDateTime(0D, 120000T);
        O.ObserveError('createdatetime_0D_time');
        O.Observe('dt2date_of_0DT', Format(DT2Date(0DT), 0, 9));
        O.Observe('dt2time_of_0DT', Format(DT2Time(0DT), 0, 9));
        O.Expect('dt2date_late', '2024-01-15');
        O.Expect('dt2time_late', '23:30:00');
        O.Expect('fmt_hours', '23:30');
        O.Expect('fmt_date_codes', '2024-01-15');
        O.Expect('dt2date_early', '2024-01-15');
        O.Expect('dt2time_early', '00:30:00');
        O.Expect('fmt_early', '2024-01-15 0:30');
        O.Expect('createdatetime_0D_0T', '');
        O.Expect('createdatetime_date_0T', '2024-01-15T00:00:00Z');
        O.Expect('createdatetime_0D_time|text', 'The date is not valid.');
        O.Expect('createdatetime_0D_time|code', 'DateInvalid');
        O.Expect('dt2date_of_0DT', '');
        O.Expect('dt2time_of_0DT', '');
        O.Verify();
    end;

    [Test]
    procedure Dates_CreateDateTimeClosingDate()
    var
        O: Codeunit "Probe Observer";
        Dt: DateTime;
    begin
        Dt := CreateDateTime(ClosingDate(DMY2Date(31, 12, 2024)), 0T);
        O.Observe('createdatetime_closing_date', 'no error');
        O.Expect('createdatetime_closing_date', 'no error');
        O.Verify();
    end;
}
