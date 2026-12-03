// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/date/date-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Topic: ClosingDate, NormalDate, Date2DMY, Date2DWY, DMY2Date, DWY2Date and Date property-like functions
// BC versions: 29 (27 and 28 by CI)

codeunit 73801 "LT DtT DateFuncs"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure DMY2Date_Valid()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('normal', Format(DMY2Date(15, 1, 2024), 0, 9));
        Observer.Observe('leap day', Format(DMY2Date(29, 2, 2024), 0, 9));
        Observer.Observe('min', Format(DMY2Date(1, 1, 1), 0, 9));
        Observer.Observe('max', Format(DMY2Date(31, 12, 9999), 0, 9));
        Observer.Observe('only day', Format(DMY2Date(15), 0, 9));
        Observer.Observe('day month', Format(DMY2Date(15, 3), 0, 9));
        asserterror Observer.Observe('day 0', Format(DMY2Date(0, 0, 0), 0, 9));
        Observer.ObserveError('af153');
        Observer.Observe('two digit year 24', Format(DMY2Date(1, 1, 24), 0, 9));
        Observer.Observe('year 99', Format(DMY2Date(1, 1, 99), 0, 9));
        Observer.Observe('year 1999', Format(DMY2Date(1, 1, 1999), 0, 9));
        Observer.Observe('year 100', Format(DMY2Date(1, 1, 100), 0, 9));
        Observer.Observe('year 1753', Format(DMY2Date(1, 1, 1753), 0, 9));
        Observer.Observe('year 1752', Format(DMY2Date(1, 1, 1752), 0, 9));
        Observer.Expect('normal', '2024-01-15');
        Observer.Expect('leap day', '2024-02-29');
        Observer.Expect('min', '');
        Observer.Expect('max', '9999-12-31');
        Observer.Expect('only day', Format(DMY2Date(15, Date2DMY(Today(), 2), Date2DMY(Today(), 3)), 0, 9));
        Observer.Expect('day month', Format(DMY2Date(15, 3, Date2DMY(Today(), 3)), 0, 9));
        Observer.Expect('af153|text', 'The value of DMY2Date parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 12.');
        Observer.Expect('af153|code', 'OutsidePermittedRange');
        Observer.Expect('two digit year 24', '0024-01-01');
        Observer.Expect('year 99', '0099-01-01');
        Observer.Expect('year 1999', '1999-01-01');
        Observer.Expect('year 100', '0100-01-01');
        Observer.Expect('year 1753', '1753-01-01');
        Observer.Expect('year 1752', '1752-01-01');
        Observer.Verify();
    end;

    [Test]
    procedure DMY2Date_Invalid()
    var
        Observer: Codeunit "Probe Observer";
        D: Date;
    begin
        asserterror D := DMY2Date(30, 2, 2024);
        Observer.ObserveError('feb 30');
        asserterror D := DMY2Date(29, 2, 2023);
        Observer.ObserveError('feb 29 nonleap');
        asserterror D := DMY2Date(32, 1, 2024);
        Observer.ObserveError('day 32');
        asserterror D := DMY2Date(31, 4, 2024);
        Observer.ObserveError('apr 31');
        asserterror D := DMY2Date(1, 13, 2024);
        Observer.ObserveError('month 13');
        asserterror D := DMY2Date(1, 0, 2024);
        Observer.ObserveError('month 0');
        asserterror D := DMY2Date(0, 1, 2024);
        Observer.ObserveError('day 0');
        asserterror D := DMY2Date(-1, 1, 2024);
        Observer.ObserveError('day -1');
        asserterror D := DMY2Date(1, -1, 2024);
        Observer.ObserveError('month -1');
        asserterror D := DMY2Date(1, 1, -1);
        Observer.ObserveError('year -1');
        asserterror D := DMY2Date(1, 1, 10000);
        Observer.ObserveError('year 10000');
        D := DMY2Date(1, 1, 0);
        Observer.Observe('year 0', 'no error');
        asserterror D := DMY2Date(0, 5, 2024);
        Observer.ObserveError('day 0 month 5');
        asserterror D := DMY2Date(1, 0, 0);
        Observer.ObserveError('month 0 year 0');
        Observer.Expect('feb 30|text', 'The value of DMY2Date parameter 1 is outside of the permitted range. The current value is: 30. The permitted range is: from 1 to 29.');
        Observer.Expect('feb 30|code', 'OutsidePermittedRange');
        Observer.Expect('feb 29 nonleap|text', 'The value of DMY2Date parameter 1 is outside of the permitted range. The current value is: 29. The permitted range is: from 1 to 28.');
        Observer.Expect('feb 29 nonleap|code', 'OutsidePermittedRange');
        Observer.Expect('day 32|text', 'The value of DMY2Date parameter 1 is outside of the permitted range. The current value is: 32. The permitted range is: from 1 to 31.');
        Observer.Expect('day 32|code', 'OutsidePermittedRange');
        Observer.Expect('apr 31|text', 'The value of DMY2Date parameter 1 is outside of the permitted range. The current value is: 31. The permitted range is: from 1 to 30.');
        Observer.Expect('apr 31|code', 'OutsidePermittedRange');
        Observer.Expect('month 13|text', 'The value of DMY2Date parameter 2 is outside of the permitted range. The current value is: 13. The permitted range is: from 1 to 12.');
        Observer.Expect('month 13|code', 'OutsidePermittedRange');
        Observer.Expect('month 0|text', 'The value of DMY2Date parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 12.');
        Observer.Expect('month 0|code', 'OutsidePermittedRange');
        Observer.Expect('day 0|text', 'The value of DMY2Date parameter 1 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 31.');
        Observer.Expect('day 0|code', 'OutsidePermittedRange');
        Observer.Expect('day -1|text', 'The value of DMY2Date parameter 1 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 31.');
        Observer.Expect('day -1|code', 'OutsidePermittedRange');
        Observer.Expect('month -1|text', 'The value of DMY2Date parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 12.');
        Observer.Expect('month -1|code', 'OutsidePermittedRange');
        Observer.Expect('year -1|text', 'The value of DMY2Date parameter 3 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 9999.');
        Observer.Expect('year -1|code', 'OutsidePermittedRange');
        Observer.Expect('year 10000|text', 'The value of DMY2Date parameter 3 is outside of the permitted range. The current value is: 10000. The permitted range is: from 1 to 9999.');
        Observer.Expect('year 10000|code', 'OutsidePermittedRange');
        Observer.Expect('year 0', 'no error');
        Observer.Expect('day 0 month 5|text', 'The value of DMY2Date parameter 1 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 31.');
        Observer.Expect('day 0 month 5|code', 'OutsidePermittedRange');
        Observer.Expect('month 0 year 0|text', 'The value of DMY2Date parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 12.');
        Observer.Expect('month 0 year 0|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;

    // Writer UN (2026-10-29): DMY2Date with year 0 and negative years (the "no error" for 1.1.0 is pinned above; here the value and the other days).
    [TryFunction]
    local procedure UnTryDmy(Day: Integer; Month: Integer; Year: Integer; var Outcome: Text)
    var
        D: Date;
    begin
        D := DMY2Date(Day, Month, Year);
        Outcome := 'undefined=' + Format(D = 0D) + '|day=' + Format(Date2DMY(D, 1)) + '|month=' + Format(Date2DMY(D, 2)) + '|year is current=' + Format(Date2DMY(D, 3) = Date2DMY(Today(), 3)) + '|year=' + Format(Date2DMY(D, 3)) + '|iso=' + Format(D, 0, 9) + '|equals 1.1.1=' + Format(D = DMY2Date(1, 1, 1)) + '|equals omitted year=' + Format(D = DMY2Date(Day, Month));
    end;

    local procedure UnDmy(var Observer: Codeunit "Probe Observer"; Day: Integer; Month: Integer; Year: Integer)
    var
        O: Text;
        Name: Text;
    begin
        Name := Format(Day) + '.' + Format(Month) + '.' + Format(Year);
        ClearLastError();
        if UnTryDmy(Day, Month, Year, O) then
            Observer.Observe(Name, O)
        else
            Observer.ObserveError(Name);
    end;

    [Test]
    procedure UN_DMY2Date_YearZero_Value()
    var
        Observer: Codeunit "Probe Observer";
    begin
        UnDmy(Observer, 1, 1, 0);
        UnDmy(Observer, 2, 1, 0);
        UnDmy(Observer, 1, 2, 0);
        UnDmy(Observer, 28, 2, 0);
        UnDmy(Observer, 15, 6, 0);
        UnDmy(Observer, 31, 12, 0);
        UnDmy(Observer, 32, 1, 0);
        UnDmy(Observer, 1, 13, 0);
        UnDmy(Observer, 1, 1, -5);
        UnDmy(Observer, 1, 1, -2024);
        Observer.Expect('1.1.0', 'undefined=No|day=1|month=1|year is current=No|year=0|iso=0001-01-02|equals 1.1.1=No|equals omitted year=No');
        Observer.Expect('2.1.0|text', 'The value of DMY2Date parameter 3 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 9999.');
        Observer.Expect('2.1.0|code', 'OutsidePermittedRange');
        Observer.Expect('1.2.0|text', 'The value of DMY2Date parameter 3 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 9999.');
        Observer.Expect('1.2.0|code', 'OutsidePermittedRange');
        Observer.Expect('28.2.0|text', 'The value of DMY2Date parameter 3 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 9999.');
        Observer.Expect('28.2.0|code', 'OutsidePermittedRange');
        Observer.Expect('15.6.0|text', 'The value of DMY2Date parameter 3 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 9999.');
        Observer.Expect('15.6.0|code', 'OutsidePermittedRange');
        Observer.Expect('31.12.0|text', 'The value of DMY2Date parameter 3 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 9999.');
        Observer.Expect('31.12.0|code', 'OutsidePermittedRange');
        Observer.Expect('32.1.0|text', 'The value of DMY2Date parameter 3 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 9999.');
        Observer.Expect('32.1.0|code', 'OutsidePermittedRange');
        Observer.Expect('1.13.0|text', 'The value of DMY2Date parameter 2 is outside of the permitted range. The current value is: 13. The permitted range is: from 1 to 12.');
        Observer.Expect('1.13.0|code', 'OutsidePermittedRange');
        Observer.Expect('1.1.-5|text', 'The value of DMY2Date parameter 3 is outside of the permitted range. The current value is: -5. The permitted range is: from 1 to 9999.');
        Observer.Expect('1.1.-5|code', 'OutsidePermittedRange');
        Observer.Expect('1.1.-2024|text', 'The value of DMY2Date parameter 3 is outside of the permitted range. The current value is: -2024. The permitted range is: from 1 to 9999.');
        Observer.Expect('1.1.-2024|code', 'OutsidePermittedRange');
        Observer.Verify();
    end;
}
