// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/time/time-hour-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: Time.Hour, Time.Minute, Time.Second, Time.Millisecond and Time.ToText([Boolean]) on fixed times (no clock reads). Settles #626 items 1 to 5.
// BC versions: 27, 28, 29

codeunit 56315 "LT AC Time Parts Millisecond"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure AC_TimeMillisecond()
    var
        Observer: Codeunit "Probe Observer";
        T: Time;
    begin
        T := 123456.789T;
        Observer.Observe('fixed', Format(T.Millisecond()));
        T := 000000T;
        Observer.Observe('midnight', Format(T.Millisecond()));
        T := 235959.999T;
        Observer.Observe('last_ms', Format(T.Millisecond()));
        T := 120000.001T;
        Observer.Observe('one', Format(T.Millisecond()));
        T := 120000.010T;
        Observer.Observe('ten', Format(T.Millisecond()));
        T := 120000.100T;
        Observer.Observe('hundred', Format(T.Millisecond()));
        T := 235959T;
        Observer.Observe('no_ms', Format(T.Millisecond()));
        Observer.Expect('fixed', '789');
        Observer.Expect('midnight', '0');
        Observer.Expect('last_ms', '999');
        Observer.Expect('one', '1');
        Observer.Expect('ten', '10');
        Observer.Expect('hundred', '100');
        Observer.Expect('no_ms', '0');
        Observer.Verify();
    end;
}
