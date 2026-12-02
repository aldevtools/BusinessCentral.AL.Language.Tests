// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/httpclient/httpclient-data-type
// Scope: in-scope
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// HttpClient configuration members without sending any request. Send/Get/Post are never called.
// Fixtures used: Probe Observer (codeunit 69160)
// BC versions: 29 (27 and 28 by CI)

codeunit 56328 "LT HtT C DefaultRequestHeaders"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure DefaultRequestHeaders()
    var
        Client: HttpClient;
        Headers: HttpHeaders;
        Vals: array[5] of Text;
    begin
        Headers := Client.DefaultRequestHeaders();
        Observer.Observe('add', Format(Headers.Add('X-Default', 'v')));
        Observer.Observe('viaClient', Format(Client.DefaultRequestHeaders().Contains('X-Default')));
        Headers.GetValues('X-Default', Vals);
        Observer.Observe('v1', Vals[1]);
        asserterror Headers.Add('Bad Name', 'v');
        Observer.ObserveError('badName');
        asserterror Headers.Add('Content-Type', 'text/plain');
        Observer.ObserveError('contentType');
        Observer.Observe('keys', Format(Headers.Keys().Count()));
        Observer.Expect('add', 'Yes');
        Observer.Expect('viaClient', 'Yes');
        Observer.Expect('v1', 'v');
        Observer.Expect('badName|text', 'Invalid HTTP header. Please, make sure the format of the header is correct.');
        Observer.Expect('badName|code', 'InvalidHeader:Format');
        Observer.Expect('contentType|text', 'The requested operation cannot be performed in this context.');
        Observer.Expect('contentType|code', 'InvalidOperation');
        Observer.Expect('keys', '1');
        Observer.Verify();
    end;

    // Corpus issue #671 (odd AL behavior leads, part F) items 26 and 30: the other HttpHeaders members with Content-Type on the
    // client's default request headers, and a manual Cookie header there. Add with its Boolean used answers false; the same Add as a
    // statement raises 'The requested operation cannot be performed in this context.' (DefaultRequestHeaders above).
    [TryFunction]
    local procedure TryHeaderOp(var Headers: HttpHeaders; Op: Integer; Name: Text; Value: Text; var Result: Boolean)
    var
        Vals: array[5] of Text;
    begin
        case Op of
            1:
                Result := Headers.Contains(Name);
            2:
                Result := Headers.Remove(Name);
            3:
                Result := Headers.TryAddWithoutValidation(Name, Value);
            4:
                Result := Headers.GetValues(Name, Vals);
            5:
                Result := Headers.Add(Name, Value);
        end;
    end;

    local procedure HeaderOp(var Headers: HttpHeaders; Op: Integer; Name: Text; Value: Text): Text
    var
        Result: Boolean;
    begin
        ClearLastError();
        if TryHeaderOp(Headers, Op, Name, Value, Result) then
            exit(Format(Result));
        exit('E[' + GetLastErrorText() + '|' + GetLastErrorCode() + ']');
    end;

    [Test]
    procedure DefaultRequestHeaders_ContentTypeMembers_AndCookie()
    var
        Client: HttpClient;
        Headers: HttpHeaders;
        Vals: array[5] of Text;
    begin
        Headers := Client.DefaultRequestHeaders();
        Observer.Observe('contains', HeaderOp(Headers, 1, 'Content-Type', ''));
        Observer.Observe('remove', HeaderOp(Headers, 2, 'Content-Type', ''));
        Observer.Observe('raw', HeaderOp(Headers, 3, 'Content-Type', 'text/xml'));
        Observer.Observe('getValues', HeaderOp(Headers, 4, 'Content-Type', ''));
        Observer.Observe('addLower', HeaderOp(Headers, 5, 'content-type', 'application/json'));
        Observer.Observe('addUsed', HeaderOp(Headers, 5, 'Content-Type', 'text/plain'));
        Observer.Observe('containsLength', HeaderOp(Headers, 1, 'Content-Length', ''));
        Observer.Observe('keys', Format(Headers.Keys().Count()));
        Observer.Observe('cookieAdd', HeaderOp(Headers, 5, 'Cookie', 'a=b'));
        Headers.GetValues('Cookie', Vals);
        Observer.Observe('cookieValue', Vals[1]);
        Observer.Observe('cookieKeys', Format(Client.DefaultRequestHeaders().Keys().Count()));
        Observer.Expect('contains', 'E[Invalid HTTP header. Please, make sure the format of the header is correct.|InvalidHeader:InvalidOperation]');
        Observer.Expect('remove', 'No');
        Observer.Expect('raw', 'No');
        Observer.Expect('getValues', 'No');
        Observer.Expect('addLower', 'No');
        Observer.Expect('addUsed', 'No');
        Observer.Expect('containsLength', 'E[Invalid HTTP header. Please, make sure the format of the header is correct.|InvalidHeader:InvalidOperation]');
        Observer.Expect('keys', '0');
        Observer.Expect('cookieAdd', 'Yes');
        Observer.Expect('cookieValue', 'a=b');
        Observer.Expect('cookieKeys', '1');
        Observer.Verify();
    end;
}
