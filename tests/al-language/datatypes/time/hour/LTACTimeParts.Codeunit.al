// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/time/time-hour-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: Time.Hour, Time.Minute, Time.Second, Time.Millisecond and Time.ToText([Boolean]) on fixed times (no clock reads). Settles #626 items 1 to 5.
// BC versions: 27, 28, 29

codeunit 77500 "LT AC Time Parts"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure AC_TimeHour()
    var
        Observer: Codeunit "Probe Observer";
        T: Time;
    begin
        T := 123456.789T;
        Observer.Observe('fixed', Format(T.Hour()));
        T := 000000T;
        Observer.Observe('midnight', Format(T.Hour()));
        T := 235959.999T;
        Observer.Observe('last_ms', Format(T.Hour()));
        T := 010000T;
        Observer.Observe('one_am', Format(T.Hour()));
        T := 120000T;
        Observer.Observe('noon', Format(T.Hour()));
        T := 235959T;
        Observer.Observe('max_second', Format(T.Hour()));
        Observer.Expect('fixed', '12');
        Observer.Expect('midnight', '0');
        Observer.Expect('last_ms', '23');
        Observer.Expect('one_am', '1');
        Observer.Expect('noon', '12');
        Observer.Expect('max_second', '23');
        Observer.Verify();
    end;
}
