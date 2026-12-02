// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/httpclient/httpclient-data-type
// Scope: in-scope
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// HttpClient configuration members without sending any request. Send/Get/Post are never called.
// Fixtures used: Probe Observer (codeunit 69160)
// BC versions: 29 (27 and 28 by CI)

codeunit 72026 "LT HtT Client"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure FreshDefaults()
    var
        Client: HttpClient;
    begin
        Observer.Observe('timeout', Format(Client.Timeout()));
                Observer.Observe('baseAddress', '[' + Client.GetBaseAddress() + ']');
        Observer.Observe('defaultHeaders', Format(Client.DefaultRequestHeaders().Keys().Count()));
        Observer.Expect('timeout', '1 minute 40 seconds');
        Observer.Expect('baseAddress', '[]');
        Observer.Expect('defaultHeaders', '0');
        Observer.Verify();
    end;

    [Test]
    procedure BooleanSettings()
    var
        Client: HttpClient;
    begin
        Client.UseResponseCookies(false);
        Client.UseResponseCookies(true);
        Observer.Verify();
    end;

    [Test]
    procedure BaseAddress()
    var
        Client: HttpClient;
    begin
        Client.SetBaseAddress('https://example.invalid/api/');
        Observer.Observe('base', Client.GetBaseAddress());
        Client.SetBaseAddress('https://example.invalid');
        Observer.Observe('noSlash', Client.GetBaseAddress());
        Client.SetBaseAddress('HTTP://EXAMPLE.invalid:8080/A');
        Observer.Observe('upper', Client.GetBaseAddress());
        asserterror Client.SetBaseAddress('');
        Observer.ObserveError('af70');
        Observer.Observe('emptyAfter', '[' + Client.GetBaseAddress() + ']');
        Observer.Expect('base', 'https://example.invalid/api/');
        Observer.Expect('noSlash', 'https://example.invalid/');
        Observer.Expect('upper', 'http://example.invalid:8080/A');
        Observer.Expect('af70|text', 'Failed to create the URL for the request. Please, make sure to set a valid URL.');
        Observer.Expect('af70|code', 'CreateUrl:UriFormat');
        Observer.Expect('emptyAfter', '[http://example.invalid:8080/A]');
        Observer.Verify();
    end;

    local procedure Finish()
    begin
        Observer.Finish();
    end;

    [Test]
    procedure ClientCopyIsIndependent()
    var
        C1: HttpClient;
        C2: HttpClient;
    begin
        C1.Timeout := 4321;
        C2 := C1;
        Observer.Observe('copied', Format(C2.Timeout()));
        C2.Timeout := 99;
        Observer.Observe('original', Format(C1.Timeout()));
        Observer.Expect('copied', '4 seconds 321 milliseconds');
        Observer.Expect('original', '99 milliseconds');
        Observer.Verify();
    end;
}
