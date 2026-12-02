// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-evaluate-joker-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Topic: Evaluate of Date, Time, DateTime, Duration, DateFormula with valid and invalid input
// BC versions: 29 (27 and 28 by CI)

codeunit 57046 "LT DtT Evaluate Format"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure ED(Txt: Text; Fmt: Integer): Text
    var
        D: Date;
        Ok: Boolean;
    begin
        Ok := Evaluate(D, Txt, Fmt);
        exit(Format(Ok) + '|' + Format(D, 0, 9));
    end;

    local procedure ET(Txt: Text; Fmt: Integer): Text
    var
        T: Time;
        Ok: Boolean;
    begin
        Ok := Evaluate(T, Txt, Fmt);
        exit(Format(Ok) + '|' + Format(T, 0, 9));
    end;

    local procedure EDT(Txt: Text; Fmt: Integer): Text
    var
        DT: DateTime;
        Ok: Boolean;
    begin
        Ok := Evaluate(DT, Txt, Fmt);
        exit(Format(Ok) + '|' + Format(DT, 0, 9));
    end;

    [Test]
    procedure Date_Format9()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('iso', ED('2024-03-05', 9));
        Observer.Observe('iso min', ED('0001-01-01', 9));
        Observer.Observe('iso max', ED('9999-12-31', 9));
        Observer.Observe('iso leap', ED('2024-02-29', 9));
        Observer.Observe('iso nonleap', ED('2023-02-29', 9));
        Observer.Observe('iso closing', ED('2024-12-31Z', 9));
        Observer.Observe('iso empty', ED('', 9));
        Observer.Observe('iso blank', ED('   ', 9));
        Observer.Observe('iso 0D', ED('0001-01-01', 9));
        Observer.Observe('iso no leading zero', ED('2024-3-5', 9));
        Observer.Observe('iso slash', ED('2024/03/05', 9));
        Observer.Observe('iso dmy', ED('05-03-2024', 9));
        Observer.Observe('iso two digit year', ED('24-03-05', 9));
        Observer.Observe('iso text', ED('abc', 9));
        Observer.Observe('iso month 13', ED('2024-13-01', 9));
        Observer.Observe('iso day 32', ED('2024-01-32', 9));
        Observer.Observe('iso month 0', ED('2024-00-01', 9));
        Observer.Observe('iso day 0', ED('2024-01-00', 9));
        Observer.Observe('iso year 0', ED('0000-01-01', 9));
        Observer.Observe('iso datetime', ED('2024-03-05T10:00:00', 9));
        Observer.Observe('iso datetime Z', ED('2024-03-05T10:00:00Z', 9));
        Observer.Observe('iso trailing', ED('2024-03-05x', 9));
        Observer.Observe('iso leading space', ED(' 2024-03-05', 9));
        Observer.Observe('iso trailing space', ED('2024-03-05 ', 9));
        Observer.Expect('iso', 'Yes|2024-03-05');
        Observer.Expect('iso min', 'Yes|');
        Observer.Expect('iso max', 'Yes|9999-12-31');
        Observer.Expect('iso leap', 'Yes|2024-02-29');
        Observer.Expect('iso nonleap', 'No|');
        Observer.Expect('iso closing', 'No|');
        Observer.Expect('iso empty', 'Yes|');
        Observer.Expect('iso blank', 'Yes|');
        Observer.Expect('iso 0D', 'Yes|');
        Observer.Expect('iso no leading zero', 'No|');
        Observer.Expect('iso slash', 'No|');
        Observer.Expect('iso dmy', 'No|');
        Observer.Expect('iso two digit year', 'No|');
        Observer.Expect('iso text', 'No|');
        Observer.Expect('iso month 13', 'No|');
        Observer.Expect('iso day 32', 'No|');
        Observer.Expect('iso month 0', 'No|');
        Observer.Expect('iso day 0', 'No|');
        Observer.Expect('iso year 0', 'Yes|0001-01-02');
        Observer.Expect('iso datetime', 'No|');
        Observer.Expect('iso datetime Z', 'No|');
        Observer.Expect('iso trailing', 'No|');
        Observer.Expect('iso leading space', 'Yes|2024-03-05');
        Observer.Expect('iso trailing space', 'Yes|2024-03-05');
        Observer.Verify();
    end;

    [Test]
    procedure Time_Format9()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('hms', ET('13:45:06', 9));
        Observer.Observe('hms ms', ET('13:45:06.078', 9));
        Observer.Observe('hms ms 1 digit', ET('13:45:06.1', 9));
        Observer.Observe('hms ms 2 digits', ET('13:45:06.12', 9));
        Observer.Observe('hms ms 4 digits', ET('13:45:06.1234', 9));
        Observer.Observe('hm', ET('13:45', 9));
        Observer.Observe('h', ET('13', 9));
        Observer.Observe('midnight', ET('00:00:00', 9));
        Observer.Observe('max', ET('23:59:59.999', 9));
        Observer.Observe('24:00:00', ET('24:00:00', 9));
        Observer.Observe('25:00:00', ET('25:00:00', 9));
        Observer.Observe('minute 60', ET('12:60:00', 9));
        Observer.Observe('second 60', ET('12:00:60', 9));
        Observer.Observe('empty', ET('', 9));
        Observer.Observe('text', ET('abc', 9));
        Observer.Observe('am pm', ET('01:45:06 PM', 9));
        Observer.Observe('am', ET('01:45:06 AM', 9));
        Observer.Observe('12 am', ET('12:00:00 AM', 9));
        Observer.Observe('12 pm', ET('12:00:00 PM', 9));
        Observer.Observe('negative', ET('-1:00:00', 9));
        Observer.Observe('comma ms', ET('13:45:06,078', 9));
        Observer.Observe('T prefix', ET('T13:45:06', 9));
        Observer.Observe('Z suffix', ET('13:45:06Z', 9));
        Observer.Observe('single digits', ET('1:2:3', 9));
        Observer.Expect('hms', 'Yes|13:45:06');
        Observer.Expect('hms ms', 'Yes|13:45:06.078');
        Observer.Expect('hms ms 1 digit', 'Yes|13:45:06.1');
        Observer.Expect('hms ms 2 digits', 'Yes|13:45:06.12');
        Observer.Expect('hms ms 4 digits', 'Yes|13:45:06.123');
        Observer.Expect('hm', 'No|');
        Observer.Expect('h', 'No|');
        Observer.Expect('midnight', 'Yes|00:00:00');
        Observer.Expect('max', 'Yes|23:59:59.999');
        Observer.Expect('24:00:00', 'No|');
        Observer.Expect('25:00:00', 'No|');
        Observer.Expect('minute 60', 'No|');
        Observer.Expect('second 60', 'No|');
        Observer.Expect('empty', 'Yes|');
        Observer.Expect('text', 'No|');
        Observer.Expect('am pm', 'No|');
        Observer.Expect('am', 'No|');
        Observer.Expect('12 am', 'No|');
        Observer.Expect('12 pm', 'No|');
        Observer.Expect('negative', 'No|');
        Observer.Expect('comma ms', 'No|');
        Observer.Expect('T prefix', 'No|');
        Observer.Expect('Z suffix', 'Yes|13:45:06');
        Observer.Expect('single digits', 'No|');
        Observer.Verify();
    end;

    [Test]
    procedure DateTime_Format9()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('Z', EDT('2024-03-05T13:45:06Z', 9));
        Observer.Observe('Z ms', EDT('2024-03-05T13:45:06.078Z', 9));
        Observer.Observe('no Z', EDT('2024-03-05T13:45:06', 9));
        Observer.Observe('offset +01', EDT('2024-03-05T13:45:06+01:00', 9));
        Observer.Observe('offset -05', EDT('2024-03-05T13:45:06-05:00', 9));
        Observer.Observe('date only', EDT('2024-03-05', 9));
        Observer.Observe('date only Z', EDT('2024-03-05Z', 9));
        Observer.Observe('time only', EDT('13:45:06', 9));
        Observer.Observe('space separator', EDT('2024-03-05 13:45:06', 9));
        Observer.Observe('min', EDT('0001-01-01T00:00:00Z', 9));
        Observer.Observe('max', EDT('9999-12-31T23:59:59.999Z', 9));
        Observer.Observe('max no ms', EDT('9999-12-31T23:59:59Z', 9));
        Observer.Observe('midnight', EDT('2024-03-05T00:00:00Z', 9));
        Observer.Observe('empty', EDT('', 9));
        Observer.Observe('text', EDT('abc', 9));
        Observer.Observe('month 13', EDT('2024-13-05T00:00:00Z', 9));
        Observer.Observe('hour 25', EDT('2024-03-05T25:00:00Z', 9));
        Observer.Observe('hm', EDT('2024-03-05T13:45Z', 9));
        Observer.Observe('ms 1 digit', EDT('2024-03-05T13:45:06.1Z', 9));
        Observer.Observe('ms 6 digits', EDT('2024-03-05T13:45:06.123456Z', 9));
        Observer.Observe('lowercase tz', EDT('2024-03-05t13:45:06z', 9));
        Observer.Observe('offset past max', EDT('9999-12-31T23:59:59-01:00', 9));
        Observer.Observe('offset before min', EDT('0001-01-01T00:00:00+01:00', 9));
        Observer.Expect('Z', 'Yes|2024-03-05T13:45:06Z');
        Observer.Expect('Z ms', 'Yes|2024-03-05T13:45:06.078Z');
        Observer.Expect('no Z', 'Yes|2024-03-05T13:45:06Z');
        Observer.Expect('offset +01', 'Yes|2024-03-05T12:45:06Z');
        Observer.Expect('offset -05', 'Yes|2024-03-05T18:45:06Z');
        Observer.Expect('date only', 'Yes|2024-03-05T00:00:00Z');
        Observer.Expect('date only Z', 'Yes|2024-03-05T00:00:00Z');
        Observer.Expect('time only', 'Yes|' + Format(Today(), 0, 9) + 'T13:45:06Z');
        Observer.Expect('space separator', 'No|');
        Observer.Expect('min', 'Yes|');
        Observer.Expect('max', 'Yes|9999-12-31T23:59:59.999Z');
        Observer.Expect('max no ms', 'Yes|9999-12-31T23:59:59Z');
        Observer.Expect('midnight', 'Yes|2024-03-05T00:00:00Z');
        Observer.Expect('empty', 'Yes|');
        Observer.Expect('text', 'No|');
        Observer.Expect('month 13', 'No|');
        Observer.Expect('hour 25', 'No|');
        Observer.Expect('hm', 'No|');
        Observer.Expect('ms 1 digit', 'Yes|2024-03-05T13:45:06.1Z');
        Observer.Expect('ms 6 digits', 'Yes|2024-03-05T13:45:06.123Z');
        Observer.Expect('lowercase tz', 'No|');
        Observer.Expect('offset past max', 'Yes|9999-12-31T23:59:59.999Z');
        Observer.Expect('offset before min', 'Yes|');
        Observer.Verify();
    end;
}
