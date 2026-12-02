// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmldocumenttype/xmldocumenttype-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: XmlDocumentType setters Name, PublicId, SystemId, InternalSubset and their effect on WriteTo
// BC versions: 29 (27 and 28 by CI)

codeunit 57140 "LT P83 DocTy SetInternalSubset"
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
    local procedure TrySetSubset(V: Text)
    begin
        Dt.SetInternalSubset(V);
    end;

    local procedure Members(): Text
    begin
        exit('[' + GName(Dt) + '|' + GPub(Dt) + '|' + GSys(Dt) + '|' + GSub(Dt) + ']');
    end;

    [Test]
    procedure SetInternalSubset()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Dt := XmlDocumentType.Create('a', 'p', 's', 'i');
        Observer.Observe('set-ok', Format(TrySetSubset('<!ELEMENT a EMPTY>')));
        Observer.ObserveError('set-ok');
        Observer.Observe('after', Members());
        Observer.Observe('set-empty', Format(TrySetSubset('')));
        Observer.ObserveError('set-empty');
        Observer.Observe('after-empty', Members());
        Observer.Observe('set-text', Format(TrySetSubset('anything at all')));
        Observer.ObserveError('set-text');
        Observer.Observe('after-text', Members());
        Observer.Observe('set-brackets', Format(TrySetSubset(']>')));
        Observer.ObserveError('set-brackets');
        Observer.Observe('after-brackets', Members());
        Observer.Expect('set-ok', 'Yes');
        Observer.Expect('set-ok|text', '');
        Observer.Expect('set-ok|code', '');
        Observer.Expect('after', '[a|p|s|<!ELEMENT a EMPTY>]');
        Observer.Expect('set-empty', 'Yes');
        Observer.Expect('set-empty|text', '');
        Observer.Expect('set-empty|code', '');
        Observer.Expect('after-empty', '[a|p|s|]');
        Observer.Expect('set-text', 'Yes');
        Observer.Expect('set-text|text', '');
        Observer.Expect('set-text|code', '');
        Observer.Expect('after-text', '[a|p|s|anything at all]');
        Observer.Expect('set-brackets', 'Yes');
        Observer.Expect('set-brackets|text', '');
        Observer.Expect('set-brackets|code', '');
        Observer.Expect('after-brackets', '[a|p|s|]>]');
        Observer.Verify();
    end;
}
