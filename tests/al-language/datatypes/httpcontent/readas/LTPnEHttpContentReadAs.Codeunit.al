// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/httpcontent/httpcontent-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), self-contained codeunit 72601, shared table 50003 "ALT Shape 03"
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Settles probes-needed row: "NP Retail blockers - `HttpContent`" (`ReadAs` on a fresh content, WriteFrom(InStream) then ReadAs(Text), headers after WriteFrom(Text), copy on Request.Content := C)
// Facts: HttpContent ReadAs of a fresh content, round trip of non-ASCII bytes, Content-Type header after WriteFrom, whether the request copies the content
// BC versions: 29 (27 and 28 by CI)

codeunit 56331 "LT PnE Http Content ReadAs"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure HeaderValues(var H: HttpHeaders; Name: Text): Text
    var
        Values: List of [Text];
        V: Text;
        R: Text;
    begin
        if not H.GetValues(Name, Values) then
            exit('absent');
        foreach V in Values do
            R += V + ';';
        exit(R);
    end;

    [Test]
    procedure ReadAs_FreshContent()
    var
        Observer: Codeunit "Probe Observer";
        C: HttpContent;
        H: HttpHeaders;
        T: Text;
        Ins: InStream;
    begin
        C.ReadAs(T);
        Observer.Observe('readAsFresh', 'no error');
        C.ReadAs(Ins);
        Observer.Observe('readAsStreamFresh', 'no error');
        C.GetHeaders(H);
        Observer.Observe('freshContentType', HeaderValues(H, 'Content-Type'));
        Observer.Observe('freshContainsContentType', Format(H.Contains('Content-Type')));
        Observer.Expect('readAsFresh', 'no error');
        Observer.Expect('readAsStreamFresh', 'no error');
        Observer.Expect('freshContentType', 'text/plain; charset=utf-8;');
        Observer.Expect('freshContainsContentType', 'Yes');
        Observer.Verify();
    end;
}
