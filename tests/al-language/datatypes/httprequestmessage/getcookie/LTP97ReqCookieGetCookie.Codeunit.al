// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/httprequestmessage/httprequestmessage-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: HttpRequestMessage SetCookie(Name, Value), GetCookie, GetCookieNames, RemoveCookie on a request built locally
// BC versions: 29 (27 and 28 by CI)

codeunit 57179 "LT P97 Req Cookie GetCookie"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryGet(var Req: HttpRequestMessage; Name: Text; var Result: Text)
    var
        C: Cookie;
        Found: Boolean;
    begin
        Found := Req.GetCookie(Name, C);
        Result := Format(Found);
        if Found then
            Result += '|' + C.Name() + '|' + C.Value();
    end;

    [Test]
    procedure GetCookie_Missing_And_Case()
    var
        Observer: Codeunit "Probe Observer";
        Req: HttpRequestMessage;
        G: Text;
    begin
        Req.SetRequestUri('https://example.invalid/');
        Req.SetCookie('Abc', 'v');
        if TryGet(Req, 'Abc', G) then
            Observer.Observe('exact', G)
        else
            Observer.ObserveError('exact');
        if TryGet(Req, 'abc', G) then
            Observer.Observe('lower', G)
        else
            Observer.ObserveError('lower');
        if TryGet(Req, 'missing', G) then
            Observer.Observe('missing', G)
        else
            Observer.ObserveError('missing');
        if TryGet(Req, '', G) then
            Observer.Observe('empty_name', G)
        else
            Observer.ObserveError('empty_name');
        Observer.Expect('exact', 'Yes|Abc|v');
        Observer.Expect('lower', 'No');
        Observer.Expect('missing', 'No');
        Observer.Expect('empty_name', 'No');
        Observer.Verify();
    end;
}
