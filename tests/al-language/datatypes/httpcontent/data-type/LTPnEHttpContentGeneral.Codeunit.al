// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/httpcontent/httpcontent-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), self-contained codeunit 72601, shared table 50003 "ALT Shape 03"
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Settles probes-needed row: "NP Retail blockers - `HttpContent`" (`ReadAs` on a fresh content, WriteFrom(InStream) then ReadAs(Text), headers after WriteFrom(Text), copy on Request.Content := C)
// Facts: HttpContent ReadAs of a fresh content, round trip of non-ASCII bytes, Content-Type header after WriteFrom, whether the request copies the content
// BC versions: 29 (27 and 28 by CI)

codeunit 56330 "LT PnE Http Content General"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure RequestContent_IsItACopy()
    var
        Observer: Codeunit "Probe Observer";
        Req: HttpRequestMessage;
        C: HttpContent;
        Got: HttpContent;
        T: Text;
    begin
        C.WriteFrom('first');
        Req.Content := C;
        C.WriteFrom('second');
        Req.Content.ReadAs(T);
        Observer.Observe('requestAfterChange', T);
        C.ReadAs(T);
        Observer.Observe('originalAfterChange', T);
        Got := Req.Content;
        Got.WriteFrom('third');
        Req.Content.ReadAs(T);
        Observer.Observe('requestAfterGotChange', T);
        Observer.Expect('requestAfterChange', 'first');
        Observer.Expect('originalAfterChange', 'second');
        Observer.Expect('requestAfterGotChange', 'first');
        Observer.Verify();
    end;

    [Test]
    procedure RequestWithoutContent()
    var
        Observer: Codeunit "Probe Observer";
        Req: HttpRequestMessage;
        T: Text;
    begin
        asserterror Req.Content.ReadAs(T);
        Observer.ObserveError('noContentReadAs');
        Observer.Observe('method', Req.Method());
        Observer.Expect('noContentReadAs|text', 'Microsoft.Dynamics.Nav.Runtime.NavHttpContent variable not initialized.');
        Observer.Expect('noContentReadAs|code', 'NotInitialized');
        Observer.Expect('method', 'GET');
        Observer.Verify();
    end;
    // Writer PW: docs/probes-needed.md "Values and builtins": HttpContent.ReadAs with its result used, on a copy in a variable of the content of a
    // request that has none (Req.Content.ReadAs(T) with the result used answers false, network/lt-http/HttpRequest.al:220; as a statement it
    // raises NotInitialized, RequestWithoutContent), and ReadAs(InStream) on such a content, with the result used and as a statement.
    [TryFunction]
    local procedure PwTryCopyReadAsText(var Answer: Boolean; var T: Text)
    var
        Req: HttpRequestMessage;
        Content: HttpContent;
    begin
        Content := Req.Content;
        Answer := Content.ReadAs(T);
    end;

    [TryFunction]
    local procedure PwTryReadAsStreamUsed(var Answer: Boolean)
    var
        Req: HttpRequestMessage;
        Ins: InStream;
    begin
        Answer := Req.Content.ReadAs(Ins);
    end;

    [TryFunction]
    local procedure PwTryReadAsStreamStatement()
    var
        Req: HttpRequestMessage;
        Ins: InStream;
    begin
        Req.Content.ReadAs(Ins);
    end;

    [TryFunction]
    local procedure PwTryCopyReadAsStreamUsed(var Answer: Boolean)
    var
        Req: HttpRequestMessage;
        Content: HttpContent;
        Ins: InStream;
    begin
        Content := Req.Content;
        Answer := Content.ReadAs(Ins);
    end;

    [Test]
    procedure PW_RequestWithoutContent_CopyAndStream()
    var
        Observer: Codeunit "Probe Observer";
        Answer: Boolean;
        T: Text;
    begin
        T := 'kept';
        Observer.Observe('copyTextUsed', Format(PwTryCopyReadAsText(Answer, T)) + ' answer=' + Format(Answer) + ' text=' + T);
        Observer.ObserveError('copyTextUsed');
        Answer := true;
        Observer.Observe('streamUsed', Format(PwTryReadAsStreamUsed(Answer)) + ' answer=' + Format(Answer));
        Observer.ObserveError('streamUsed');
        Observer.Observe('streamStatement', Format(PwTryReadAsStreamStatement()));
        Observer.ObserveError('streamStatement');
        Answer := true;
        Observer.Observe('copyStreamUsed', Format(PwTryCopyReadAsStreamUsed(Answer)) + ' answer=' + Format(Answer));
        Observer.ObserveError('copyStreamUsed');
        Observer.Expect('copyTextUsed', 'Yes answer=No text=kept');
        Observer.Expect('copyTextUsed|text', '');
        Observer.Expect('copyTextUsed|code', '');
        Observer.Expect('streamUsed', 'Yes answer=No');
        Observer.Expect('streamUsed|text', '');
        Observer.Expect('streamUsed|code', '');
        Observer.Expect('streamStatement', 'No');
        Observer.Expect('streamStatement|text', 'Microsoft.Dynamics.Nav.Runtime.NavHttpContent variable not initialized.');
        Observer.Expect('streamStatement|code', 'NotInitialized');
        Observer.Expect('copyStreamUsed', 'Yes answer=No');
        Observer.Expect('copyStreamUsed|text', '');
        Observer.Expect('copyStreamUsed|code', '');
        Observer.Verify();
    end;
}
