// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/httpcontent/httpcontent-writefrom-secrettext-method
// Scope: in-scope. What HttpHeaders answers about values added from a SecretText after content writes, for cookies, for
//   Cache-Control and From given twice, and the names a response lists. No network call is made and no SecretText is read back.
// Fixtures used: Probe Observer (69160), table 74221 "LT P87 Blob"
// Probe: al-runtime-rs issue 10453. Every literal asserted below is what a standalone extension measured on BC 28.5; 27.5 and 29.0 by corpus CI.

codeunit 96901 "LT Hdr Secret Writes"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure TextWriteMakesASecretContentTypeThePlainDefault()
    var
        Content: HttpContent;
    begin
        SetContentType(Content, 'secret');
        Content.WriteFrom('w1');
        See(Content, 'after', '1:Content-Type,', 'contains=true secret=false values=true:1 secretValues=no');
        Check('body', Body(Content), 'w1');
        Observer.Verify();
    end;

    [Test]
    procedure SecretWriteMakesTheContentTypeOneSecretValue()
    var
        Plain: HttpContent;
        Secretly: HttpContent;
        Both: HttpContent;
    begin
        Plain.WriteFrom(Secret('w2'));
        See(Plain, 'default', '1:Content-Type,', 'contains=false secret=true values=false secretValues=1');
        SetContentType(Secretly, 'secret');
        Secretly.WriteFrom(Secret('w2'));
        See(Secretly, 'secret', '1:Content-Type,', 'contains=false secret=true values=false secretValues=1');
        SetContentType(Both, 'secretThenText');
        Both.WriteFrom(Secret('w2'));
        See(Both, 'mixed', '1:Content-Type,', 'contains=false secret=true values=false secretValues=1');
        Observer.Verify();
    end;

    [Test]
    procedure StreamWriteKeepsASecretContentType()
    var
        Secretly: HttpContent;
        Both: HttpContent;
        AddedBeside: HttpContent;
        AfterText: HttpContent;
        H: HttpHeaders;
    begin
        SetContentType(Secretly, 'secret');
        WriteStream(Secretly);
        See(Secretly, 'secret', '1:Content-Type,', 'contains=false secret=true values=false secretValues=1');
        Check('body', Body(Secretly), 'w3');
        SetContentType(Both, 'secretThenText');
        WriteStream(Both);
        See(Both, 'mixed', '1:Content-Type,', 'contains=false secret=true values=false secretValues=2');
        AddedBeside.GetHeaders(H);
        H.TryAddWithoutValidation('Content-Type', Secret('text/s'));
        WriteStream(AddedBeside);
        See(AddedBeside, 'beside', '1:Content-Type,', 'contains=false secret=true values=false secretValues=2');
        SetContentType(AfterText, 'secret');
        AfterText.WriteFrom('w1');
        WriteStream(AfterText);
        See(AfterText, 'afterText', '1:Content-Type,', 'contains=true secret=false values=true:1 secretValues=no');
        Observer.Verify();
    end;

    [Test]
    procedure StreamWriteOnASecretContentLeavesItsHeaders()
    var
        Kept: HttpContent;
        Removed: HttpContent;
        Replaced: HttpContent;
        ReplacedSecret: HttpContent;
        H: HttpHeaders;
    begin
        Kept.WriteFrom(Secret('w2'));
        WriteStream(Kept);
        See(Kept, 'kept', '1:Content-Type,', 'contains=false secret=true values=false secretValues=1');
        Removed.WriteFrom(Secret('w2'));
        Removed.GetHeaders(H);
        H.Remove('Content-Type');
        WriteStream(Removed);
        See(Removed, 'removed', '0:', 'contains=false secret=false values=false secretValues=no');
        Replaced.WriteFrom(Secret('w2'));
        Replaced.GetHeaders(H);
        H.Remove('Content-Type');
        H.Add('Content-Type', 'application/json');
        WriteStream(Replaced);
        See(Replaced, 'plain', '1:Content-Type,', 'contains=true secret=false values=true:1 secretValues=no');
        ReplacedSecret.WriteFrom(Secret('w2'));
        ReplacedSecret.GetHeaders(H);
        H.Remove('Content-Type');
        H.Add('Content-Type', Secret('text/s'));
        WriteStream(ReplacedSecret);
        See(ReplacedSecret, 'secret', '1:Content-Type,', 'contains=false secret=true values=false secretValues=1');
        Observer.Verify();
    end;

    [Test]
    procedure AddAfterASecretWrite()
    var
        Content: HttpContent;
        H: HttpHeaders;
    begin
        Content.WriteFrom(Secret('w2'));
        Content.GetHeaders(H);
        Check('addSecret', Format(H.Add('Content-Type', Secret('text/s')), 0, 9), 'false');
        Check('addText', Format(H.Add('Content-Type', 'text/t'), 0, 9), 'false');
        See(Content, 'refused', '1:Content-Type,', 'contains=false secret=true values=false secretValues=1');
        Check('tryAdd', Format(H.TryAddWithoutValidation('Content-Type', 'text/t'), 0, 9), 'true');
        See(Content, 'tried', '1:Content-Type,', 'contains=false secret=true values=false secretValues=2');
        Observer.Verify();
    end;

    [Test]
    procedure WritesBesideOtherContentHeaders()
    var
        TextOverSecret: HttpContent;
        StreamOverSecret: HttpContent;
        H: HttpHeaders;
    begin
        AddOthers(TextOverSecret);
        TextOverSecret.WriteFrom('w1');
        See(TextOverSecret, 'text', '3:Content-Type,X-A,Allow,', 'contains=true secret=false values=true:1 secretValues=no');
        AddOthers(StreamOverSecret);
        WriteStream(StreamOverSecret);
        See(StreamOverSecret, 'stream', '3:X-A,Allow,Content-Type,', 'contains=false secret=true values=false secretValues=1');
        Observer.Verify();
    end;

    [Test]
    procedure AssignedContentKeepsItsSecretContentType()
    var
        Content: HttpContent;
        Copy: HttpContent;
        Request: HttpRequestMessage;
    begin
        SetContentType(Content, 'secret');
        WriteStream(Content);
        Request.Content := Content;
        Copy := Request.Content();
        See(Copy, 'copy', '1:Content-Type,', 'contains=false secret=true values=false secretValues=1');
        Observer.Verify();
    end;

    [Test]
    procedure ReadAsTakesTheCharsetOfTheFirstContentTypeValue()
    begin
        Charset('secretLatin', 'S:iso-8859-1', '', 'Ã©');
        Charset('secretLatinThenTextUtf', 'S:iso-8859-1', 'T:utf-8', 'Ã©');
        Charset('textUtfThenSecretLatin', 'T:utf-8', 'S:iso-8859-1', 'é');
        Charset('textLatinThenSecretUtf', 'T:iso-8859-1', 'S:utf-8', 'Ã©');
        Charset('secretUtfThenTextLatin', 'S:utf-8', 'T:iso-8859-1', 'é');
        Observer.Verify();
    end;

    [Test]
    procedure ResponseListsKnownNamesInTheirOwnCasing_Text()
    begin
        ResponseName('accept-ranges', 'Accept-Ranges', 'bytes', false);
        ResponseName('age', 'Age', '5', false);
        ResponseName('etag', 'ETag', '"a"', false);
        ResponseName('location', 'Location', '/rel', false);
        ResponseName('retry-after', 'Retry-After', '5', false);
        ResponseName('server', 'Server', 'a/1', false);
        ResponseName('vary', 'Vary', '*', false);
        Observer.Verify();
    end;

    [Test]
    procedure ResponseListsKnownNamesInTheirOwnCasing_SecretText()
    begin
        ResponseName('accept-ranges', 'Accept-Ranges', 'bytes', true);
        ResponseName('age', 'Age', '5', true);
        ResponseName('etag', 'ETag', '"a"', true);
        ResponseName('location', 'Location', '/rel', true);
        ResponseName('proxy-authenticate', 'Proxy-Authenticate', 'Basic', true);
        ResponseName('retry-after', 'Retry-After', '5', true);
        ResponseName('server', 'Server', 'a/1', true);
        ResponseName('vary', 'Vary', '*', true);
        ResponseName('www-authenticate', 'WWW-Authenticate', 'Basic', true);
        Observer.Verify();
    end;

    [Test]
    procedure CacheControlGivenTwiceWithASecretKeepsItsPlace()
    var
        SecretSecret: HttpRequestMessage;
        TextSecret: HttpRequestMessage;
        SecretThenText: HttpRequestMessage;
        H: HttpHeaders;
    begin
        SecretSecret.GetHeaders(H);
        H.Add('X-A', '1');
        H.Add('Cache-Control', Secret('no-cache'));
        H.Add('X-B', '2');
        H.Add('Cache-Control', Secret('no-store'));
        SeeHeaders(H, 'Cache-Control', 'ss', '3:X-A,Cache-Control,X-B,', 'contains=false secret=true values=false secretValues=1');
        TextSecret.GetHeaders(H);
        H.Add('X-A', '1');
        H.Add('Cache-Control', 'no-cache');
        H.Add('X-B', '2');
        H.Add('Cache-Control', Secret('no-store'));
        SeeHeaders(H, 'Cache-Control', 'ts', '3:X-A,Cache-Control,X-B,', 'contains=false secret=true values=false secretValues=1');
        SecretThenText.GetHeaders(H);
        H.Add('X-A', '1');
        H.Add('Cache-Control', Secret('no-cache'));
        H.Add('X-B', '2');
        H.Add('Cache-Control', 'no-store');
        SeeHeaders(H, 'Cache-Control', 'st', '3:X-A,Cache-Control,X-B,', 'contains=false secret=true values=false secretValues=1');
        Observer.Verify();
    end;

    [Test]
    procedure SecondFromWithASecretIsRefused()
    var
        TextSecret: HttpRequestMessage;
        SecretThenText: HttpRequestMessage;
        H: HttpHeaders;
    begin
        TextSecret.GetHeaders(H);
        Check('a', Format(H.Add('From', 'a@b.com'), 0, 9), 'true');
        Check('b', Format(H.Add('From', Secret('c@d.com')), 0, 9), 'false');
        SecretThenText.GetHeaders(H);
        Check('c', Format(H.Add('From', Secret('a@b.com')), 0, 9), 'true');
        Check('d', Format(H.Add('From', 'c@d.com'), 0, 9), 'false');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyNameAfterARejectedSecretIsRefused()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        Found: Boolean;
    begin
        Request.GetHeaders(H);
        Check('a', Format(H.Add('Date', Secret('bad')), 0, 9), 'false');
        if TryContainsEmpty(H, Found) then
            Observer.Observe('empty', Format(Found, 0, 9))
        else
            Check('empty', GetLastErrorCode(), 'InvalidHeader:Argument');
        Observer.Verify();
    end;

    [Test]
    procedure SecretCookiesAreRequestCookies()
    var
        SecretOnly: HttpRequestMessage;
        TextAndSecret: HttpRequestMessage;
        SameName: HttpRequestMessage;
        H: HttpHeaders;
    begin
        SecretOnly.GetHeaders(H);
        H.Add('Cookie', Secret('s=9'));
        Check('secret', Cookies(SecretOnly), 'names=s, b=no s=9');
        SeeHeaders(H, 'Cookie', 'secretHeader', '1:Cookie,', 'contains=false secret=true values=false secretValues=1');
        TextAndSecret.GetHeaders(H);
        H.Add('Cookie', 'b=2');
        H.Add('Cookie', Secret('s=9'));
        Check('both', Cookies(TextAndSecret), 'names=b,s, b=2 s=9');
        SeeHeaders(H, 'Cookie', 'bothHeader', '1:Cookie,', 'contains=false secret=true values=false secretValues=2');
        SameName.GetHeaders(H);
        H.Add('Cookie', 'b=2');
        H.Add('Cookie', Secret('b=9'));
        Check('same', Cookies(SameName), 'names=b, b=9 s=no');
        Observer.Verify();
    end;

    [Test]
    procedure SetAndRemoveCookieBesideASecretCookie()
    var
        Request: HttpRequestMessage;
        SameName: HttpRequestMessage;
        H: HttpHeaders;
        C: Cookie;
    begin
        Request.GetHeaders(H);
        H.Add('Cookie', Secret('s=9'));
        Request.SetCookie('b', '2');
        Request.SetCookie('b', '3');
        Check('set', Cookies(Request), 'names=s,b, b=3 s=9');
        Request.RemoveCookie('b');
        Check('removed', Cookies(Request), 'names=s, b=no s=9');
        SameName.GetHeaders(H);
        H.Add('Cookie', 'b=2');
        H.Add('Cookie', Secret('b=9'));
        SameName.SetCookie('b', '3');
        Check('replaced', Cookies(SameName), 'names=b, b=3 s=no');
        SameName.RemoveCookie('b');
        Check('gone', Format(SameName.GetCookie('b', C), 0, 9), 'false');
        Observer.Verify();
    end;

    [Test]
    procedure SecretSetCookieIsAResponseCookie()
    var
        SecretOnly: HttpResponseMessage;
        TextAndSecret: HttpResponseMessage;
        SameName: HttpResponseMessage;
        H: HttpHeaders;
    begin
        H := SecretOnly.Headers();
        H.Add('Set-Cookie', Secret('s=9'));
        Check('secret', ResponseCookies(SecretOnly), 'names=s, b=no s=9');
        TextAndSecret.Headers().Add('Set-Cookie', 'b=2');
        TextAndSecret.Headers().Add('Set-Cookie', Secret('s=9'));
        Check('both', ResponseCookies(TextAndSecret), 'names=b,s, b=2 s=9');
        SameName.Headers().Add('Set-Cookie', 'b=2');
        SameName.Headers().Add('Set-Cookie', Secret('b=9'));
        Check('same', ResponseCookies(SameName), 'names=b, b=9 s=no');
        Observer.Verify();
    end;

    local procedure Check(Label: Text; Actual: Text; Expected: Text)
    begin
        Observer.Observe(Label, Actual);
        Observer.Expect(Label, Expected);
    end;

    local procedure SetContentType(var Content: HttpContent; Shape: Text)
    var
        H: HttpHeaders;
    begin
        Content.GetHeaders(H);
        H.Remove('Content-Type');
        if Shape = 'secret' then
            H.Add('Content-Type', Secret('text/s'))
        else begin
            H.TryAddWithoutValidation('Content-Type', Secret('text/s'));
            H.TryAddWithoutValidation('Content-Type', 'text/t');
        end;
    end;

    local procedure AddOthers(var Content: HttpContent)
    var
        H: HttpHeaders;
    begin
        Content.GetHeaders(H);
        H.Remove('Content-Type');
        H.Add('X-A', '1');
        H.Add('Allow', 'GET');
        H.Add('Content-Type', Secret('text/s'));
    end;

    local procedure WriteStream(var Content: HttpContent)
    var
        Blob: Record "LT P87 Blob" temporary;
        Target: OutStream;
        Source: InStream;
    begin
        Blob.Data.CreateOutStream(Target);
        Target.WriteText('w3');
        Blob.Data.CreateInStream(Source);
        Content.WriteFrom(Source);
    end;

    local procedure Charset(Label: Text; First: Text; Second: Text; Expected: Text)
    var
        Content: HttpContent;
        H: HttpHeaders;
    begin
        Content.WriteFrom('é');
        Content.GetHeaders(H);
        H.Remove('Content-Type');
        AddCharset(H, First);
        if Second <> '' then
            AddCharset(H, Second);
        Check(Label, Body(Content), Expected);
    end;

    local procedure AddCharset(var H: HttpHeaders; Spec: Text)
    begin
        if CopyStr(Spec, 1, 2) = 'S:' then
            H.TryAddWithoutValidation('Content-Type', Secret('text/s; charset=' + CopyStr(Spec, 3)))
        else
            H.TryAddWithoutValidation('Content-Type', 'text/t; charset=' + CopyStr(Spec, 3));
    end;

    local procedure ResponseName(Written: Text; Listed: Text; Value: Text; AsSecret: Boolean)
    var
        Response: HttpResponseMessage;
        H: HttpHeaders;
    begin
        H := Response.Headers();
        if AsSecret then begin
            Check(Written, Format(H.Add(Written, Secret(Value)), 0, 9) + ' ' + KeyList(H), 'true 1:' + Listed + ',');
            Check(Written + ' state', State(H, Written), 'contains=false secret=true values=false secretValues=1');
        end else begin
            Check(Written, Format(H.Add(Written, Value), 0, 9) + ' ' + KeyList(H), 'true 1:' + Listed + ',');
            Check(Written + ' state', State(H, Written), 'contains=true secret=false values=true:1 secretValues=no');
        end;
    end;

    local procedure See(var Content: HttpContent; Label: Text; ExpectedKeys: Text; ExpectedState: Text)
    var
        H: HttpHeaders;
    begin
        Content.GetHeaders(H);
        SeeHeaders(H, 'Content-Type', Label, ExpectedKeys, ExpectedState);
    end;

    local procedure SeeHeaders(var H: HttpHeaders; Name: Text; Label: Text; ExpectedKeys: Text; ExpectedState: Text)
    begin
        Check(Label + ' keys', KeyList(H), ExpectedKeys);
        Check(Label, State(H, Name), ExpectedState);
    end;

    local procedure Body(var Content: HttpContent): Text
    var
        Result: Text;
    begin
        Content.ReadAs(Result);
        exit(Result);
    end;

    local procedure Cookies(var Request: HttpRequestMessage): Text
    var
        C: Cookie;
        Name: Text;
        Result: Text;
    begin
        Result := 'names=';
        foreach Name in Request.GetCookieNames() do
            Result += Name + ',';
        if Request.GetCookie('b', C) then
            Result += ' b=' + C.Value()
        else
            Result += ' b=no';
        if Request.GetCookie('s', C) then
            exit(Result + ' s=' + C.Value());
        exit(Result + ' s=no');
    end;

    local procedure ResponseCookies(var Response: HttpResponseMessage): Text
    var
        C: Cookie;
        Name: Text;
        Result: Text;
    begin
        Result := 'names=';
        foreach Name in Response.GetCookieNames() do
            Result += Name + ',';
        if Response.GetCookie('b', C) then
            Result += ' b=' + C.Value()
        else
            Result += ' b=no';
        if Response.GetCookie('s', C) then
            exit(Result + ' s=' + C.Value());
        exit(Result + ' s=no');
    end;

    [TryFunction]
    local procedure TryContainsEmpty(var H: HttpHeaders; var Found: Boolean)
    begin
        Found := H.Contains('');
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
        if H.GetValues(Name, Values) then
            Result += ' values=true:' + Format(Values.Count())
        else
            Result += ' values=false';
        if H.GetSecretValues(Name, SecretValues) then
            exit(Result + ' secretValues=' + Format(SecretValues.Count()));
        exit(Result + ' secretValues=no');
    end;
}
