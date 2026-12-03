// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/xmldocument/xmldocument-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160); self-contained codeunit 73400
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)

codeunit 57120 "LT XmT Doc ReadWrite GetRoot"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure Document_GetRoot_Missing()
    var
        Doc: XmlDocument;
        Root: XmlElement;
    begin
        Observer.Observe('default_doc_root', Format(Doc.GetRoot(Root)));
        Doc := XmlDocument.Create();
        Observer.Observe('empty_doc_root', Format(Doc.GetRoot(Root)));
        Observer.Expect('default_doc_root', 'No');
        Observer.Expect('empty_doc_root', 'No');
        Observer.Verify();
    end;
}
