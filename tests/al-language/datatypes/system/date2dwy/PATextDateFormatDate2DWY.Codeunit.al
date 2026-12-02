// Observe-only probes (writer A). Rows: Format milliseconds/standard numbers, Trim, text edge functions, DelChr,
// time zone of CreateDateTime, closing dates, Date2DWY, CalcDate, DateFormula Evaluate, Format strings, Option format.
codeunit 56911 "PA Text Date Format Date2DWY"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Dates_Date2DWY_WeekAndYear()
    var
        O: Codeunit "Probe Observer";
        Dates: List of [Date];
        D: Date;
    begin
        Dates.Add(DMY2Date(1, 1, 2021));
        Dates.Add(DMY2Date(3, 1, 2021));
        Dates.Add(DMY2Date(4, 1, 2021));
        Dates.Add(DMY2Date(30, 12, 2024));
        Dates.Add(DMY2Date(31, 12, 2024));
        Dates.Add(DMY2Date(1, 1, 2024));
        Dates.Add(DMY2Date(29, 12, 2025));
        Dates.Add(DMY2Date(31, 12, 2020));
        Dates.Add(DMY2Date(28, 12, 2026));
        Dates.Add(DMY2Date(1, 1, 2027));
        foreach D in Dates do
            O.Observe('dwy_' + Format(D, 0, 9), Format(Date2DWY(D, 1)) + ' week=' + Format(Date2DWY(D, 2)) + ' year=' + Format(Date2DWY(D, 3)));
        O.Expect('dwy_2021-01-01', '5 week=53 year=2020');
        O.Expect('dwy_2021-01-03', '7 week=53 year=2020');
        O.Expect('dwy_2021-01-04', '1 week=1 year=2021');
        O.Expect('dwy_2024-12-30', '1 week=1 year=2025');
        O.Expect('dwy_2024-12-31', '2 week=1 year=2025');
        O.Expect('dwy_2024-01-01', '1 week=1 year=2024');
        O.Expect('dwy_2025-12-29', '1 week=1 year=2026');
        O.Expect('dwy_2020-12-31', '4 week=53 year=2020');
        O.Expect('dwy_2026-12-28', '1 week=53 year=2026');
        O.Expect('dwy_2027-01-01', '5 week=53 year=2026');
        O.Verify();
    end;

    [Test]
    procedure Dates_Date2DWY_BadPart()
    var
        O: Codeunit "Probe Observer";
        R: Integer;
    begin
        asserterror R := Date2DWY(DMY2Date(1, 1, 2024), 0);
        O.ObserveError('part_0');
        asserterror R := Date2DWY(DMY2Date(1, 1, 2024), 4);
        O.ObserveError('part_4');
        asserterror R := Date2DWY(0D, 1);
        O.ObserveError('undefined_date');
        asserterror R := Date2DMY(DMY2Date(1, 1, 2024), 4);
        O.ObserveError('date2dmy_part_4');
        asserterror R := Date2DMY(DMY2Date(1, 1, 2024), 0);
        O.ObserveError('date2dmy_part_0');
        R := Date2DWY(ClosingDate(DMY2Date(31, 12, 2024)), 1);
        O.Observe('closing_date_dwy1', 'no error');
        O.Expect('part_0|text', 'The value of DATE2DWY parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 3.');
        O.Expect('part_0|code', 'OutsidePermittedRange');
        O.Expect('part_4|text', 'The value of DATE2DWY parameter 2 is outside of the permitted range. The current value is: 4. The permitted range is: from 1 to 3.');
        O.Expect('part_4|code', 'OutsidePermittedRange');
        O.Expect('undefined_date|text', 'The date is not valid.');
        O.Expect('undefined_date|code', 'DateInvalid');
        O.Expect('date2dmy_part_4|text', 'The value of DATE2DMY parameter 2 is outside of the permitted range. The current value is: 4. The permitted range is: from 1 to 3.');
        O.Expect('date2dmy_part_4|code', 'OutsidePermittedRange');
        O.Expect('date2dmy_part_0|text', 'The value of DATE2DMY parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 3.');
        O.Expect('date2dmy_part_0|code', 'OutsidePermittedRange');
        O.Expect('closing_date_dwy1', 'no error');
        O.Verify();
    end;
}
