// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/httprequestmessage/httprequestmessage-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: HttpRequestMessage SetCookie(Name, Value), GetCookie, GetCookieNames, RemoveCookie on a request built locally
// BC versions: 29 (27 and 28 by CI)

codeunit 57178 "LT P97 Req Cookie RemoveCookie"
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

    [TryFunction]
    local procedure TryNames(var Req: HttpRequestMessage; var Result: Text)
    var
        L: List of [Text];
        N: Text;
    begin
        L := Req.GetCookieNames();
        Result := Format(L.Count()) + ':';
        foreach N in L do
            Result += N + ';';
    end;

    [TryFunction]
    local procedure TryRemove(var Req: HttpRequestMessage; Name: Text; var Result: Boolean)
    begin
        Result := Req.RemoveCookie(Name);
    end;

    local procedure Names(var Observer: Codeunit "Probe Observer"; Name: Text; var Req: HttpRequestMessage)
    var
        R: Text;
    begin
        if TryNames(Req, R) then
            Observer.Observe(Name, R)
        else
            Observer.ObserveError(Name);
    end;

    [Test]
    procedure RemoveCookie_Results()
    var
        Observer: Codeunit "Probe Observer";
        Req: HttpRequestMessage;
        R: Boolean;
        G: Text;
    begin
        Req.SetRequestUri('https://example.invalid/');
        Req.SetCookie('a', '1');
        Req.SetCookie('b', '2');
        if TryRemove(Req, 'a', R) then
            Observer.Observe('remove_existing', Format(R))
        else
            Observer.ObserveError('remove_existing');
        if TryRemove(Req, 'a', R) then
            Observer.Observe('remove_again', Format(R))
        else
            Observer.ObserveError('remove_again');
        if TryRemove(Req, 'zzz', R) then
            Observer.Observe('remove_missing', Format(R))
        else
            Observer.ObserveError('remove_missing');
        if TryRemove(Req, 'B', R) then
            Observer.Observe('remove_other_case', Format(R))
        else
            Observer.ObserveError('remove_other_case');
        if TryRemove(Req, '', R) then
            Observer.Observe('remove_empty', Format(R))
        else
            Observer.ObserveError('remove_empty');
        Names(Observer, 'names', Req);
        if TryGet(Req, 'a', G) then
            Observer.Observe('get_removed', G)
        else
            Observer.ObserveError('get_removed');
        Observer.Expect('remove_existing', 'Yes');
        Observer.Expect('remove_again', 'No');
        Observer.Expect('remove_missing', 'No');
        Observer.Expect('remove_other_case', 'No');
        Observer.Expect('remove_empty', 'No');
        Observer.Expect('names', '1:b;');
        Observer.Expect('get_removed', 'No');
        Observer.Verify();
    end;
}
