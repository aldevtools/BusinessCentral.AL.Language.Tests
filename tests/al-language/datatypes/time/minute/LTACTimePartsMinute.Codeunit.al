// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/time/time-hour-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: Time.Hour, Time.Minute, Time.Second, Time.Millisecond and Time.ToText([Boolean]) on fixed times (no clock reads). Settles #626 items 1 to 5.
// BC versions: 27, 28, 29

codeunit 56313 "LT AC Time Parts Minute"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure AC_TimeMinute()
    var
        Observer: Codeunit "Probe Observer";
        T: Time;
    begin
        T := 123456.789T;
        Observer.Observe('fixed', Format(T.Minute()));
        T := 000000T;
        Observer.Observe('midnight', Format(T.Minute()));
        T := 235959.999T;
        Observer.Observe('last_ms', Format(T.Minute()));
        T := 120100T;
        Observer.Observe('one', Format(T.Minute()));
        T := 125900T;
        Observer.Observe('fifty_nine', Format(T.Minute()));
        Observer.Expect('fixed', '34');
        Observer.Expect('midnight', '0');
        Observer.Expect('last_ms', '59');
        Observer.Expect('one', '1');
        Observer.Expect('fifty_nine', '59');
        Observer.Verify();
    end;
}
