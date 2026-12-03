// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/httpclient/httpclient-data-type
// Scope: in-scope
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// HttpClient configuration members without sending any request. Send/Get/Post are never called.
// Fixtures used: Probe Observer (codeunit 69160)
// BC versions: 29 (27 and 28 by CI)

codeunit 56329 "LT HtT Client Timeout"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure TimeoutValues()
    var
        Client: HttpClient;
    begin
        Client.Timeout := 5000;
        Observer.Observe('5000', Format(Client.Timeout()));
        Client.Timeout(1);
        Observer.Observe('1', Format(Client.Timeout()));
        asserterror Client.Timeout := 2147483647;
        Observer.ObserveError('af36');
        Observer.Observe('max', Format(Client.Timeout()));
        Client.Timeout := -1;
        Observer.Observe('minusOne', 'no error');
        Observer.Observe('afterErrors', Format(Client.Timeout()));
        Observer.Expect('5000', '5 seconds');
        Observer.Expect('1', '1 millisecond');
        Observer.Expect('af36|text', 'The timeout value of ''31'' is larger than the maximum supported value of ''5'' minutes.');
        Observer.Expect('af36|code', 'HttpClientTimeoutTooLarge');
        Observer.Expect('max', '1 millisecond');
        Observer.Expect('minusOne', 'no error');
        Observer.Expect('afterErrors', '-1 millisecond');
        Observer.Verify();
    end;
}
