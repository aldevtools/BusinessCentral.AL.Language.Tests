// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/httpclient/httpclient-data-type
// Scope: in-scope
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// HttpClient configuration members without sending any request. Send/Get/Post are never called.
// Fixtures used: Probe Observer (codeunit 69160)
// BC versions: 29 (27 and 28 by CI)

codeunit 56327 "LT HtT Client Clear"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure DefaultHeadersClear()
    var
        Client: HttpClient;
        Headers: HttpHeaders;
    begin
        Headers := Client.DefaultRequestHeaders();
        Headers.Add('X-Default', 'v');
        Headers.Add('User-Agent', 'LT/1.0');
        Observer.Observe('keysBefore', Format(Headers.Keys().Count()));
        Headers.Clear();
        Observer.Observe('keysAfter', Format(Client.DefaultRequestHeaders().Keys().Count()));
        Observer.Expect('keysBefore', '2');
        Observer.Expect('keysAfter', '0');
        Observer.Verify();
    end;

    [Test]
    procedure ClientClear()
    var
        Client: HttpClient;
    begin
        Client.Timeout := 1234;
        Client.UseResponseCookies(false);
        Client.SetBaseAddress('https://example.invalid/');
        Client.DefaultRequestHeaders().Add('X-Default', 'v');
        Client.Clear();
        Observer.Observe('timeout', Format(Client.Timeout()));
        Observer.Observe('base', '[' + Client.GetBaseAddress() + ']');
        Observer.Observe('header', Format(Client.DefaultRequestHeaders().Contains('X-Default')));
        Observer.Expect('timeout', '1 minute 40 seconds');
        Observer.Expect('base', '[]');
        Observer.Expect('header', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure ClearOnFresh()
    var
        Client: HttpClient;
    begin
        Client.Clear();
        Observer.Observe('timeout', Format(Client.Timeout()));
        Observer.Expect('timeout', '1 minute 40 seconds');
        Observer.Verify();
    end;
}
