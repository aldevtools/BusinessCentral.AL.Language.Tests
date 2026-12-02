// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/date/date-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Topic: ClosingDate, NormalDate, Date2DMY, Date2DWY, DMY2Date, DWY2Date and Date property-like functions
// BC versions: 29 (27 and 28 by CI)

codeunit 57043 "LT DtT DateFuncs Date2DWY"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Date2DWY_Valid()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // 2024-01-01 is a Monday, ISO week 1
        Observer.Observe('mon dow', Format(Date2DWY(20240101D, 1)));
        Observer.Observe('mon week', Format(Date2DWY(20240101D, 2)));
        Observer.Observe('mon year', Format(Date2DWY(20240101D, 3)));
        Observer.Observe('sun dow', Format(Date2DWY(20240107D, 1)));
        Observer.Observe('sun week', Format(Date2DWY(20240107D, 2)));
        Observer.Observe('2023-01-01 dow', Format(Date2DWY(20230101D, 1)));
        Observer.Observe('2023-01-01 week', Format(Date2DWY(20230101D, 2)));
        Observer.Observe('2023-01-01 year', Format(Date2DWY(20230101D, 3)));
        Observer.Observe('2020-12-31 week', Format(Date2DWY(20201231D, 2)));
        Observer.Observe('2020-12-31 year', Format(Date2DWY(20201231D, 3)));
        Observer.Observe('2021-01-01 week', Format(Date2DWY(20210101D, 2)));
        Observer.Observe('2021-01-01 year', Format(Date2DWY(20210101D, 3)));
        Observer.Observe('2024-12-30 week', Format(Date2DWY(20241230D, 2)));
        Observer.Observe('2024-12-30 year', Format(Date2DWY(20241230D, 3)));
        Observer.Observe('2026-12-31 week', Format(Date2DWY(20261231D, 2)));
        Observer.Observe('2026-12-31 year', Format(Date2DWY(20261231D, 3)));
        Observer.Observe('2015-12-31 week', Format(Date2DWY(20151231D, 2)));
        Observer.Observe('2016-01-03 week', Format(Date2DWY(20160103D, 2)));
        Observer.Observe('2016-01-03 year', Format(Date2DWY(20160103D, 3)));
        asserterror Observer.Observe('min dow', Format(Date2DWY(00010101D, 1)));
        Observer.ObserveError('af113');
        asserterror Observer.Observe('min week', Format(Date2DWY(00010101D, 2)));
        Observer.ObserveError('af117');
        asserterror Observer.Observe('min year', Format(Date2DWY(00010101D, 3)));
        Observer.ObserveError('af121');
        Observer.Observe('max dow', Format(Date2DWY(99991231D, 1)));
        Observer.Observe('max week', Format(Date2DWY(99991231D, 2)));
        Observer.Observe('max year', Format(Date2DWY(99991231D, 3)));
        Observer.Expect('mon dow', '1');
        Observer.Expect('mon week', '1');
        Observer.Expect('mon year', '2024');
        Observer.Expect('sun dow', '7');
        Observer.Expect('sun week', '1');
        Observer.Expect('2023-01-01 dow', '7');
        Observer.Expect('2023-01-01 week', '52');
        Observer.Expect('2023-01-01 year', '2022');
        Observer.Expect('2020-12-31 week', '53');
        Observer.Expect('2020-12-31 year', '2020');
        Observer.Expect('2021-01-01 week', '53');
        Observer.Expect('2021-01-01 year', '2020');
        Observer.Expect('2024-12-30 week', '1');
        Observer.Expect('2024-12-30 year', '2025');
        Observer.Expect('2026-12-31 week', '53');
        Observer.Expect('2026-12-31 year', '2026');
        Observer.Expect('2015-12-31 week', '53');
        Observer.Expect('2016-01-03 week', '53');
        Observer.Expect('2016-01-03 year', '2015');
        Observer.Expect('af113|text', 'The date is not valid.');
        Observer.Expect('af113|code', 'DateInvalid');
        Observer.Expect('af117|text', 'The date is not valid.');
        Observer.Expect('af117|code', 'DateInvalid');
        Observer.Expect('af121|text', 'The date is not valid.');
        Observer.Expect('af121|code', 'DateInvalid');
        Observer.Expect('max dow', '5');
        Observer.Expect('max week', '52');
        Observer.Expect('max year', '9999');
        Observer.Verify();
    end;

    [Test]
    procedure Date2DWY_Invalid()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
    begin
        asserterror I := Date2DWY(20240229D, 0);
        Observer.ObserveError('what 0');
        asserterror I := Date2DWY(20240229D, 4);
        Observer.ObserveError('what 4');
        asserterror I := Date2DWY(20240229D, -1);
        Observer.ObserveError('what -1');
        asserterror Observer.Observe('0D dow', Format(Date2DWY(0D, 1)));
        Observer.ObserveError('af135');
        asserterror Observer.Observe('0D week', Format(Date2DWY(0D, 2)));
        Observer.ObserveError('af140');
        asserterror Observer.Observe('0D year', Format(Date2DWY(0D, 3)));
        Observer.ObserveError('af145');
        Observer.Expect('what 0|text', 'The value of DATE2DWY parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 3.');
        Observer.Expect('what 0|code', 'OutsidePermittedRange');
        Observer.Expect('what 4|text', 'The value of DATE2DWY parameter 2 is outside of the permitted range. The current value is: 4. The permitted range is: from 1 to 3.');
        Observer.Expect('what 4|code', 'OutsidePermittedRange');
        Observer.Expect('what -1|text', 'The value of DATE2DWY parameter 2 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 3.');
        Observer.Expect('what -1|code', 'OutsidePermittedRange');
        Observer.Expect('af135|text', 'The date is not valid.');
        Observer.Expect('af135|code', 'DateInvalid');
        Observer.Expect('af140|text', 'The date is not valid.');
        Observer.Expect('af140|code', 'DateInvalid');
        Observer.Expect('af145|text', 'The date is not valid.');
        Observer.Expect('af145|code', 'DateInvalid');
        Observer.Verify();
    end;
}
