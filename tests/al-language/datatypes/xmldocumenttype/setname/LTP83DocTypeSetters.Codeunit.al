// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmldocumenttype/xmldocumenttype-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: XmlDocumentType setters Name, PublicId, SystemId, InternalSubset and their effect on WriteTo
// BC versions: 29 (27 and 28 by CI)

codeunit 72080 "LT P83 DocType Setters"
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
    local procedure TrySetName(V: Text)
    begin
        Dt.SetName(V);
    end;

    local procedure Members(): Text
    begin
        exit('[' + GName(Dt) + '|' + GPub(Dt) + '|' + GSys(Dt) + '|' + GSub(Dt) + ']');
    end;

    [Test]
    procedure SetName()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Dt := XmlDocumentType.Create('a', 'p', 's', 'i');
        Observer.Observe('set-ok', Format(TrySetName('b')));
        Observer.ObserveError('set-ok');
        Observer.Observe('after', Members());
        Observer.Observe('set-same', Format(TrySetName('b')));
        Observer.Observe('set-empty', Format(TrySetName('')));
        Observer.ObserveError('set-empty');
        Observer.Observe('after-empty', Members());
        Observer.Observe('set-space', Format(TrySetName('a b')));
        Observer.ObserveError('set-space');
        Observer.Observe('after-space', Members());
        Observer.Expect('set-ok', 'Yes');
        Observer.Expect('set-ok|text', '');
        Observer.Expect('set-ok|code', '');
        Observer.Expect('after', '[b|p|s|i]');
        Observer.Expect('set-same', 'Yes');
        Observer.Expect('set-empty', 'No');
        Observer.Expect('set-empty|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('set-empty|code', 'Argument');
        Observer.Expect('after-empty', '[b|p|s|i]');
        Observer.Expect('set-space', 'No');
        Observer.Expect('set-space|text', 'The following exception was encountered when processing XML data: ''The '' '' character, hexadecimal value 0x20, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('set-space|code', 'Xml:Xml');
        Observer.Expect('after-space', '[b|p|s|i]');
        Observer.Verify();
    end;
}
