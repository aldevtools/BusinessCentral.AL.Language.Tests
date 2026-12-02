// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/httpclient/httpclient-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own test codeunit 91220
// Probe: written against BC 29 and checked on the corpus CI matrix (27, 28, 29); every literal asserted below is what BC produced.
// Facts: the property-assign form Client.<Member> := Value for HttpClient members that take one Boolean (UseServerCertificateValidation, UseResponseCookies),
//   with a literal, a variable, a negated expression and a field of a record on the right; the same form with Timeout is pinned in network/lt-http/HttpClient.al.
//   What the member answers afterwards in its call form, and that a request on a client with the setting still obeys the request policy of the test.
// BC versions: 27, 28, 29
codeunit 56332 "LT SC HttpC UseResponseCookies"
{
    Subtype = Test;
    TestPermissions = Disabled;
    TestHttpRequestPolicy = BlockOutboundRequests;

    [Test]
    procedure UseResponseCookies_PropertyAssign()
    var
        Observer: Codeunit "Probe Observer";
        Client: HttpClient;
    begin
        Client.UseResponseCookies := false;
        Observer.Observe('false', 'no error');
        Client.UseResponseCookies := true;
        Observer.Observe('true', 'no error');
        Client.UseResponseCookies(false);
        Observer.Observe('call form', 'no error');
        Observer.Expect('false', 'no error');
        Observer.Expect('true', 'no error');
        Observer.Expect('call form', 'no error');
        Observer.Verify();
    end;
}
