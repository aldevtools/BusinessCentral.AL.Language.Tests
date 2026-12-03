// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/date/date-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Topic: ClosingDate, NormalDate, Date2DMY, Date2DWY, DMY2Date, DWY2Date and Date property-like functions
// BC versions: 29 (27 and 28 by CI)

codeunit 57044 "LT DtT DateFuncs DWY2Date"
{
    Subtype = Test;
    TestPermissions = Disabled;





    [Test]
    procedure DWY2Date_Valid()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('mon w1 2024', Format(DWY2Date(1, 1, 2024), 0, 9));
        Observer.Observe('sun w1 2024', Format(DWY2Date(7, 1, 2024), 0, 9));
        Observer.Observe('wed w3 2024', Format(DWY2Date(3, 3, 2024), 0, 9));
        Observer.Observe('mon w1 2021', Format(DWY2Date(1, 1, 2021), 0, 9));
        Observer.Observe('mon w1 2020', Format(DWY2Date(1, 1, 2020), 0, 9));
        Observer.Observe('w53 2020', Format(DWY2Date(1, 53, 2020), 0, 9));
        Observer.Observe('sun w53 2020', Format(DWY2Date(7, 53, 2020), 0, 9));
        Observer.Observe('w52 2024', Format(DWY2Date(1, 52, 2024), 0, 9));
        Observer.Observe('sun w52 2024', Format(DWY2Date(7, 52, 2024), 0, 9));
        Observer.Observe('only day', Format(DWY2Date(3), 0, 9));
        Observer.Observe('day week', Format(DWY2Date(3, 10), 0, 9));
        Observer.Observe('w1 1', Format(DWY2Date(1, 1, 1), 0, 9));
        Observer.Observe('w53 2015', Format(DWY2Date(4, 53, 2015), 0, 9));
        Observer.Observe('w1 9999', Format(DWY2Date(1, 1, 9999), 0, 9));
        Observer.Observe('w52 9999', Format(DWY2Date(5, 52, 9999), 0, 9));
        Observer.Expect('mon w1 2024', '2024-01-01');
        Observer.Expect('sun w1 2024', '2024-01-07');
        Observer.Expect('wed w3 2024', '2024-01-17');
        Observer.Expect('mon w1 2021', '2021-01-04');
        Observer.Expect('mon w1 2020', '2019-12-30');
        Observer.Expect('w53 2020', '2020-12-28');
        Observer.Expect('sun w53 2020', '2021-01-03');
        Observer.Expect('w52 2024', '2024-12-23');
        Observer.Expect('sun w52 2024', '2024-12-29');
        Observer.Expect('only day', Format(DWY2Date(3, Date2DWY(Today(), 2), Date2DWY(Today(), 3)), 0, 9));
        Observer.Expect('day week', Format(DWY2Date(3, 10, Date2DWY(Today(), 3)), 0, 9));
        Observer.Expect('w1 1', '');
        Observer.Expect('w53 2015', '2015-12-31');
        Observer.Expect('w1 9999', '9999-01-04');
        Observer.Expect('w52 9999', '9999-12-31');
        Observer.Verify();
    end;

    [Test]
    procedure DWY2Date_Invalid()
    var
        Observer: Codeunit "Probe Observer";
        D: Date;
    begin
        asserterror D := DWY2Date(0, 1, 2024);
        Observer.ObserveError('day 0');
        asserterror D := DWY2Date(8, 1, 2024);
        Observer.ObserveError('day 8');
        asserterror D := DWY2Date(1, 0, 2024);
        Observer.ObserveError('week 0');
        asserterror D := DWY2Date(1, 54, 2024);
        Observer.ObserveError('week 54');
        asserterror D := DWY2Date(1, 53, 2024);
        Observer.ObserveError('week 53 of 52-week year');
        asserterror D := DWY2Date(1, 53, 2023);
        Observer.ObserveError('week 53 2023');
        asserterror D := DWY2Date(1, 1, 0);
        Observer.ObserveError('year 0');
        asserterror D := DWY2Date(1, 1, 10000);
        Observer.ObserveError('year 10000');
        asserterror D := DWY2Date(1, 1, -5);
        Observer.ObserveError('year -5');
        asserterror D := DWY2Date(-1, 1, 2024);
        Observer.ObserveError('day -1');
        asserterror D := DWY2Date(7, 52, 9999);
        Observer.ObserveError('past max');
        Observer.Expect('day 0|text', 'The value of DWY2Date parameter 1 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 7.');
        Observer.Expect('day 0|code', 'OutsidePermittedRange');
        Observer.Expect('day 8|text', 'The value of DWY2Date parameter 1 is outside of the permitted range. The current value is: 8. The permitted range is: from 1 to 7.');
        Observer.Expect('day 8|code', 'OutsidePermittedRange');
        Observer.Expect('week 0|text', 'The value of DWY2Date parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 53.');
        Observer.Expect('week 0|code', 'OutsidePermittedRange');
        Observer.Expect('week 54|text', 'The value of DWY2Date parameter 2 is outside of the permitted range. The current value is: 54. The permitted range is: from 1 to 53.');
        Observer.Expect('week 54|code', 'OutsidePermittedRange');
        Observer.Expect('week 53 of 52-week year|text', 'The date is not valid.');
        Observer.Expect('week 53 of 52-week year|code', 'DateInvalid');
        Observer.Expect('week 53 2023|text', 'The date is not valid.');
        Observer.Expect('week 53 2023|code', 'DateInvalid');
        Observer.Expect('year 0|text', 'The value of DWY2Date parameter 3 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 9999.');
        Observer.Expect('year 0|code', 'OutsidePermittedRange');
        Observer.Expect('year 10000|text', 'The value of DWY2Date parameter 3 is outside of the permitted range. The current value is: 10000. The permitted range is: from 1 to 9999.');
        Observer.Expect('year 10000|code', 'OutsidePermittedRange');
        Observer.Expect('year -5|text', 'The value of DWY2Date parameter 3 is outside of the permitted range. The current value is: -5. The permitted range is: from 1 to 9999.');
        Observer.Expect('year -5|code', 'OutsidePermittedRange');
        Observer.Expect('day -1|text', 'The value of DWY2Date parameter 1 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 7.');
        Observer.Expect('day -1|code', 'OutsidePermittedRange');
        Observer.Expect('past max|text', 'The date is not valid.');
        Observer.Expect('past max|code', 'DateInvalid');
        Observer.Verify();
    end;
}
