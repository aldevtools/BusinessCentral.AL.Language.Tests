// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/datetime/datetime-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Topic: CreateDateTime, DT2Date, DT2Time, RoundDateTime
// BC versions: 29 (27 and 28 by CI)

codeunit 57045 "LT DtT DateTimeFuncs DT2Date"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure DT2Date_DT2Time()
    var
        Observer: Codeunit "Probe Observer";
        DT: DateTime;
    begin
        DT := CreateDateTime(20240115D, 123456.789T);
        Observer.Observe('date', Format(DT2Date(DT), 0, 9));
        Observer.Observe('time', Format(DT2Time(DT), 0, 9));
        Observer.Observe('0DT date', Format(DT2Date(0DT), 0, 9));
        Observer.Observe('0DT time', Format(DT2Time(0DT), 0, 9));
        Observer.Observe('0DT date = 0D', Format(DT2Date(0DT) = 0D));
        Observer.Observe('0DT time = 0T', Format(DT2Time(0DT) = 0T));
        asserterror Observer.Observe('min date', Format(DT2Date(CreateDateTime(00010101D, 000000T)), 0, 9));
        Observer.ObserveError('af54');
        asserterror Observer.Observe('min time', Format(DT2Time(CreateDateTime(00010101D, 000000T)), 0, 9));
        Observer.ObserveError('af57');
        Observer.Observe('max date', Format(DT2Date(CreateDateTime(99991231D, 235959.999T)), 0, 9));
        Observer.Observe('max time', Format(DT2Time(CreateDateTime(99991231D, 235959.999T)), 0, 9));
        Observer.Observe('midnight time', Format(DT2Time(CreateDateTime(20240115D, 000000T)), 0, 9));
        Observer.Observe('midnight time = 0T', Format(DT2Time(CreateDateTime(20240115D, 000000T)) = 0T));
        asserterror Observer.Observe('0D with time date', Format(DT2Date(CreateDateTime(0D, 123456T)), 0, 9));
        Observer.ObserveError('af64');
        asserterror Observer.Observe('0D with time time', Format(DT2Time(CreateDateTime(0D, 123456T)), 0, 9));
        Observer.ObserveError('af66');
        Observer.Expect('date', '2024-01-15');
        Observer.Expect('time', '12:34:56.789');
        Observer.Expect('0DT date', '');
        Observer.Expect('0DT time', '');
        Observer.Expect('0DT date = 0D', 'Yes');
        Observer.Expect('0DT time = 0T', 'Yes');
        Observer.Expect('af54|text', 'The date is not valid.');
        Observer.Expect('af54|code', 'DateInvalid');
        Observer.Expect('af57|text', 'The date is not valid.');
        Observer.Expect('af57|code', 'DateInvalid');
        Observer.Expect('max date', '9999-12-31');
        Observer.Expect('max time', '23:59:59.999');
        Observer.Expect('midnight time', '00:00:00');
        Observer.Expect('midnight time = 0T', 'No');
        Observer.Expect('af64|text', 'The date is not valid.');
        Observer.Expect('af64|code', 'DateInvalid');
        Observer.Expect('af66|text', 'The date is not valid.');
        Observer.Expect('af66|code', 'DateInvalid');
        Observer.Verify();
    end;
}
