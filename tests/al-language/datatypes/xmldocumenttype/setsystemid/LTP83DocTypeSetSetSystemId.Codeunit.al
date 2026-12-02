// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmldocumenttype/xmldocumenttype-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: XmlDocumentType setters Name, PublicId, SystemId, InternalSubset and their effect on WriteTo
// BC versions: 29 (27 and 28 by CI)

codeunit 57139 "LT P83 DocType Set SetSystemId"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Dt: XmlDocumentType;

    local procedure GName(D: XmlDocumentType): Text
    var
        R: Text;
    begin
        D.GetName(R);
        exit(R);
    end;

    local procedure GPub(D: XmlDocumentType): Text
    var
        R: Text;
    begin
        D.GetPublicId(R);
        exit(R);
    end;

    local procedure GSys(D: XmlDocumentType): Text
    var
        R: Text;
    begin
        D.GetSystemId(R);
        exit(R);
    end;

    local procedure GSub(D: XmlDocumentType): Text
    var
        R: Text;
    begin
        D.GetInternalSubset(R);
        exit(R);
    end;

    [TryFunction]
    local procedure TrySetSystem(V: Text)
    begin
        Dt.SetSystemId(V);
    end;

    local procedure Members(): Text
    begin
        exit('[' + GName(Dt) + '|' + GPub(Dt) + '|' + GSys(Dt) + '|' + GSub(Dt) + ']');
    end;

    [Test]
    procedure SetSystemId()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Dt := XmlDocumentType.Create('a', 'p', 's', 'i');
        Observer.Observe('set-ok', Format(TrySetSystem('t')));
        Observer.ObserveError('set-ok');
        Observer.Observe('after', Members());
        Observer.Observe('set-empty', Format(TrySetSystem('')));
        Observer.ObserveError('set-empty');
        Observer.Observe('after-empty', Members());
        Observer.Observe('set-quote', Format(TrySetSystem('a"b')));
        Observer.ObserveError('set-quote');
        Observer.Observe('after-quote', Members());
        Observer.Observe('set-url', Format(TrySetSystem('http://example.com/a.dtd')));
        Observer.ObserveError('set-url');
        Observer.Observe('after-url', Members());
        Observer.Expect('set-ok', 'Yes');
        Observer.Expect('set-ok|text', '');
        Observer.Expect('set-ok|code', '');
        Observer.Expect('after', '[a|p|t|i]');
        Observer.Expect('set-empty', 'Yes');
        Observer.Expect('set-empty|text', '');
        Observer.Expect('set-empty|code', '');
        Observer.Expect('after-empty', '[a|p||i]');
        Observer.Expect('set-quote', 'Yes');
        Observer.Expect('set-quote|text', '');
        Observer.Expect('set-quote|code', '');
        Observer.Expect('after-quote', '[a|p|a"b|i]');
        Observer.Expect('set-url', 'Yes');
        Observer.Expect('set-url|text', '');
        Observer.Expect('set-url|code', '');
        Observer.Expect('after-url', '[a|p|http://example.com/a.dtd|i]');
        Observer.Verify();
    end;
}
