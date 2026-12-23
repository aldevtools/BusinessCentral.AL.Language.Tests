// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/httprequestmessage/httprequestmessage-setcookie-string-string-method
// Scope: in-scope. A Cookie header that holds a SecretText: which pieces are cookies, what SetCookie and RemoveCookie leave,
//   and the casing under which HttpHeaders lists "cookie" and "set-cookie". No network call is made and no SecretText is read back.
// Fixtures used: Probe Observer (69160)
// Probe: al-runtime-rs issue 10453. Every literal asserted below is what a standalone extension measured on BC 28.5; 27.5 and 29.0 by corpus CI.

codeunit 96903 "LT Hdr Secret Cookies"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure CookieNamesAreListedInTheirOwnCasing_Request()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
    begin
        Request.GetHeaders(H);
        CookieCasing(H, 'request', '');
        Observer.Verify();
    end;

    [Test]
    procedure CookieNamesAreListedInTheirOwnCasing_Response()
    var
        Response: HttpResponseMessage;
        H: HttpHeaders;
    begin
        H := Response.Headers();
        CookieCasing(H, 'response', '');
        Observer.Verify();
    end;

    [Test]
    procedure CookieNamesAreListedInTheirOwnCasing_ClientDefault()
    var
        Client: HttpClient;
        H: HttpHeaders;
    begin
        H := Client.DefaultRequestHeaders();
        CookieCasing(H, 'default', '');
        Observer.Verify();
    end;

    [Test]
    procedure CookieNamesAreListedInTheirOwnCasing_Content()
    var
        Content: HttpContent;
        H: HttpHeaders;
    begin
        Content.WriteFrom('x');
        Content.GetHeaders(H);
        CookieCasing(H, 'content', 'Content-Type,');
        Observer.Verify();
    end;

    [Test]
    procedure EveryPieceOfASecretCookieValueIsACookie()
    begin
        Pieces('semicolon', 'a=1; b=2', 'a,b,');
        Pieces('noblank', 'a=1;b=2', 'a,b,');
        Pieces('comma', 'a=1,b=2', 'a,b,');
        Pieces('attributes', 'a=1; Path=/; HttpOnly', 'a,Path,HttpOnly,');
        Pieces('noequals', 'abc', 'abc,');
        Pieces('emptyvalue', 'a=', 'a,');
        Pieces('blanks', ' a = 1 ', 'a,');
        Observer.Verify();
    end;

    [Test]
    procedure ACookieNameIsListedOnceWithItsLastValue()
    var
        Request: HttpRequestMessage;
        OtherCase: HttpRequestMessage;
        H: HttpHeaders;
    begin
        Request.GetHeaders(H);
        H.Add('Cookie', Secret('s=1'));
        H.Add('Cookie', Secret('s=2'));
        See(Request, 'same', '1:Cookie,', 'contains=false secret=true values=false secretValues=2', 'names=s,');
        Check('same s', CookieValue(Request, 's'), '2');
        OtherCase.GetHeaders(H);
        H.Add('Cookie', Secret('s=9'));
        H.Add('Cookie', Secret('S=8'));
        See(OtherCase, 'case', '1:Cookie,', 'contains=false secret=true values=false secretValues=2', 'names=S,');
        Check('set', Format(OtherCase.SetCookie('s', '2'), 0, 9), 'true');
        See(OtherCase, 'set', '1:Cookie,', 'contains=false secret=true values=false secretValues=1', 'names=s,');
        Check('set s', CookieValue(OtherCase, 's'), '2');
        Observer.Verify();
    end;

    [Test]
    procedure SetCookieWritesASecretCookieHeaderAsOneValue()
    var
        Request: HttpRequestMessage;
        OtherCase: HttpRequestMessage;
        H: HttpHeaders;
    begin
        Request.GetHeaders(H);
        H.Add('Cookie', Secret('s=9'));
        Check('a', Format(Request.SetCookie('a', '1'), 0, 9), 'true');
        Check('b', Format(Request.SetCookie('b', '2'), 0, 9), 'true');
        See(Request, 'set', '1:Cookie,', 'contains=false secret=true values=false secretValues=1', 'names=s,a,b,');
        H.Add('Cookie', Secret('t=8'));
        See(Request, 'added', '1:Cookie,', 'contains=false secret=true values=false secretValues=2', 'names=s,a,b,t,');
        OtherCase.GetHeaders(H);
        H.Add('Cookie', Secret('s=9'));
        H.Add('Cookie', Secret('u=8'));
        Check('case', Format(OtherCase.SetCookie('S', '2'), 0, 9), 'true');
        See(OtherCase, 'case', '1:Cookie,', 'contains=false secret=true values=false secretValues=1', 'names=S,u,');
        Check('case S', CookieValue(OtherCase, 'S'), '2');
        Observer.Verify();
    end;

    [Test]
    procedure RemoveCookieWritesASecretCookieHeaderAsOneValue()
    var
        Request: HttpRequestMessage;
        Duplicate: HttpRequestMessage;
        OtherCase: HttpRequestMessage;
        H: HttpHeaders;
    begin
        Request.GetHeaders(H);
        H.Add('Cookie', Secret('a=1'));
        H.Add('Cookie', Secret('b=2'));
        H.Add('Cookie', Secret('c=3'));
        Check('b', Format(Request.RemoveCookie('b'), 0, 9), 'true');
        See(Request, 'middle', '1:Cookie,', 'contains=false secret=true values=false secretValues=1', 'names=a,c,');
        Duplicate.GetHeaders(H);
        H.Add('Cookie', Secret('s=1'));
        H.Add('Cookie', Secret('u=5'));
        H.Add('Cookie', Secret('s=2'));
        Check('s', Format(Duplicate.RemoveCookie('s'), 0, 9), 'true');
        See(Duplicate, 'duplicate', '1:Cookie,', 'contains=false secret=true values=false secretValues=1', 'names=u,');
        OtherCase.GetHeaders(H);
        H.Add('Cookie', Secret('s=9'));
        Check('S', Format(OtherCase.RemoveCookie('S'), 0, 9), 'false');
        See(OtherCase, 'othercase', '1:Cookie,', 'contains=false secret=true values=false secretValues=1', 'names=s,');
        Observer.Verify();
    end;

    [Test]
    procedure RemovingEveryCookieLeavesASecretNameWithoutValues()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
    begin
        Request.GetHeaders(H);
        H.Add('Cookie', Secret('s=9'));
        Check('s', Format(Request.RemoveCookie('s'), 0, 9), 'true');
        See(Request, 'emptied', '0:', 'contains=false secret=true values=false secretValues=no', 'names=');
        Check('again', Format(Request.RemoveCookie('s'), 0, 9), 'false');
        H.Add('Cookie', Secret('t=1'));
        See(Request, 'added', '1:Cookie,', 'contains=false secret=true values=false secretValues=1', 'names=t,');
        Observer.Verify();
    end;

    [Test]
    procedure ASecretCookieHeaderThatIsWrittenAgainIsListedLast()
    var
        Removed: HttpRequestMessage;
        Written: HttpRequestMessage;
        H: HttpHeaders;
    begin
        Removed.GetHeaders(H);
        H.Add('X-A', '1');
        H.Add('Cookie', Secret('s=9'));
        H.Add('X-B', '2');
        Check('s', Format(Removed.RemoveCookie('s'), 0, 9), 'true');
        See(Removed, 'emptied', '2:X-A,X-B,', 'contains=false secret=true values=false secretValues=no', 'names=');
        H.Add('Cookie', Secret('t=1'));
        See(Removed, 'added', '3:X-A,X-B,Cookie,', 'contains=false secret=true values=false secretValues=1', 'names=t,');
        Written.GetHeaders(H);
        H.Add('X-A', '1');
        H.Add('Cookie', Secret('s=9'));
        H.Add('X-B', '2');
        Check('a', Format(Written.SetCookie('a', '1'), 0, 9), 'true');
        See(Written, 'set', '3:X-A,X-B,Cookie,', 'contains=false secret=true values=false secretValues=1', 'names=s,a,');
        Observer.Verify();
    end;

    local procedure CookieCasing(var H: HttpHeaders; Kind: Text; Before: Text)
    begin
        Casing(H, Kind, Before, 'cookie', 'Cookie', false);
        Casing(H, Kind, Before, 'cookie', 'Cookie', true);
        Casing(H, Kind, Before, 'COOKIE', 'Cookie', false);
        Casing(H, Kind, Before, 'COOKIE', 'Cookie', true);
        Casing(H, Kind, Before, 'set-cookie', 'Set-Cookie', false);
        Casing(H, Kind, Before, 'set-cookie', 'Set-Cookie', true);
    end;

    local procedure Casing(var H: HttpHeaders; Kind: Text; Before: Text; Written: Text; Listed: Text; AsSecret: Boolean)
    var
        Added: Boolean;
        Count: Integer;
    begin
        if AsSecret then
            Added := H.TryAddWithoutValidation(Written, Secret('a=1'))
        else
            Added := H.TryAddWithoutValidation(Written, 'a=1');
        Count := 1;
        if Before <> '' then
            Count := 2;
        Check(Kind + ' ' + Written + ' added', Format(Added, 0, 9), 'true');
        Check(Kind + ' ' + Written + ' keys', KeyList(H), Format(Count) + ':' + Before + Listed + ',');
        H.Remove(Written);
    end;

    local procedure Pieces(Label: Text; Value: Text; Names: Text)
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
    begin
        Request.GetHeaders(H);
        H.Add('Cookie', Secret(Value));
        See(Request, Label, '1:Cookie,', 'contains=false secret=true values=false secretValues=1', 'names=' + Names);
    end;

    local procedure See(var Request: HttpRequestMessage; Label: Text; ExpectedKeys: Text; ExpectedState: Text; ExpectedNames: Text)
    var
        H: HttpHeaders;
        Names: Text;
        Name: Text;
    begin
        Request.GetHeaders(H);
        Check(Label + ' keys', KeyList(H), ExpectedKeys);
        Check(Label, State(H, 'Cookie'), ExpectedState);
        Names := 'names=';
        foreach Name in Request.GetCookieNames() do
            Names += Name + ',';
        Check(Label + ' cookies', Names, ExpectedNames);
    end;

    local procedure CookieValue(var Request: HttpRequestMessage; Name: Text): Text
    var
        C: Cookie;
    begin
        if Request.GetCookie(Name, C) then
            exit(C.Value());
        exit('no');
    end;

    local procedure Check(Label: Text; Actual: Text; Expected: Text)
    begin
        Observer.Observe(Label, Actual);
        Observer.Expect(Label, Expected);
    end;

    local procedure Secret(Value: Text): SecretText
    var
        Result: SecretText;
    begin
        Result := Value;
        exit(Result);
    end;

    local procedure KeyList(var H: HttpHeaders): Text
    var
        Names: List of [Text];
        Name: Text;
        Result: Text;
    begin
        Names := H.Keys();
        Result := Format(Names.Count()) + ':';
        foreach Name in Names do
            Result += Name + ',';
        exit(Result);
    end;

    local procedure State(var H: HttpHeaders; Name: Text): Text
    var
        Values: List of [Text];
        SecretValues: List of [SecretText];
        Result: Text;
    begin
        Result := 'contains=' + Format(H.Contains(Name), 0, 9) + ' secret=' + Format(H.ContainsSecret(Name), 0, 9);
        Result += ' values=' + Format(H.GetValues(Name, Values), 0, 9);
        if H.GetSecretValues(Name, SecretValues) then
            exit(Result + ' secretValues=' + Format(SecretValues.Count()));
        exit(Result + ' secretValues=no');
    end;
}
