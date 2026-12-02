// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/xmldocument/xmldocument-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160); self-contained codeunit 73400
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)

codeunit 57121 "LT XmT Doc Read SetDeclaration"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure Document_SetDeclaration()
    var
        Doc: XmlDocument;
        Decl: XmlDeclaration;
        Txt: Text;
    begin
        XmlDocument.ReadFrom('<a/>', Doc);
        Doc.SetDeclaration(XmlDeclaration.Create('1.0', 'utf-16', 'no'));
        Doc.WriteTo(Txt);
        Observer.Observe('out', Txt);
        Doc.GetDeclaration(Decl);
        Observer.Observe('enc', Decl.Encoding());
        Observer.Observe('standalone', Decl.Standalone());
        Decl.Encoding('utf-8');
        Decl.Standalone('yes');
        Decl.Version('1.0');
        Observer.Observe('enc_set', Decl.Encoding());
        Observer.Observe('standalone_set', Decl.Standalone());
        Observer.Observe('version_set', Decl.Version());
        Doc.SetDeclaration(Decl);
        Doc.WriteTo(Txt);
        Observer.Observe('out2', Txt);
        Observer.Expect('out', '<?xml version="1.0" encoding="utf-16" standalone="no"?>\r\n<a />');
        Observer.Expect('enc', 'utf-16');
        Observer.Expect('standalone', 'no');
        Observer.Expect('enc_set', 'utf-8');
        Observer.Expect('standalone_set', 'yes');
        Observer.Expect('version_set', '1.0');
        Observer.Expect('out2', '<?xml version="1.0" encoding="utf-8" standalone="yes"?>\r\n<a />');
        Observer.Verify();
    end;
}
