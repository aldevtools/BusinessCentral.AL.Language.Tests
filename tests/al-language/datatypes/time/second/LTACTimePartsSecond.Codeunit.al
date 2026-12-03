// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/time/time-hour-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: Time.Hour, Time.Minute, Time.Second, Time.Millisecond and Time.ToText([Boolean]) on fixed times (no clock reads). Settles #626 items 1 to 5.
// BC versions: 27, 28, 29

codeunit 56314 "LT AC Time Parts Second"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure AC_TimeSecond()
    var
        Observer: Codeunit "Probe Observer";
        T: Time;
    begin
        T := 123456.789T;
        Observer.Observe('fixed', Format(T.Second()));
        T := 000000T;
        Observer.Observe('midnight', Format(T.Second()));
        T := 235959.999T;
        Observer.Observe('last_ms', Format(T.Second()));
        T := 120001T;
        Observer.Observe('one', Format(T.Second()));
        T := 120059.500T;
        Observer.Observe('half_ms', Format(T.Second()));
        Observer.Expect('fixed', '56');
        Observer.Expect('midnight', '0');
        Observer.Expect('last_ms', '59');
        Observer.Expect('one', '1');
        Observer.Expect('half_ms', '59');
        Observer.Verify();
    end;
}
