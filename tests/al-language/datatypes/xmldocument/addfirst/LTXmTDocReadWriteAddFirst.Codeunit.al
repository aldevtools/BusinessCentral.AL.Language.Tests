// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/xmldocument/xmldocument-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160); self-contained codeunit 73400
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)

codeunit 57119 "LT XmT Doc ReadWrite AddFirst"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Out(Doc: XmlDocument): Text
    var
        Txt: Text;
    begin
        Doc.WriteTo(Txt);
        exit(Txt);
    end;

    [Test]
    procedure Document_AddFirst_Comment()
    var
        Doc: XmlDocument;
    begin
        XmlDocument.ReadFrom('<a/>', Doc);
        Doc.AddFirst(XmlComment.Create('first'));
        Observer.Observe('addfirst', Out(Doc));
        Doc.Add(XmlComment.Create('last'));
        Observer.Observe('add', Out(Doc));
        Observer.Observe('children', Format(Doc.GetChildNodes().Count()));
        Observer.Expect('addfirst', '<?xml version="1.0" encoding="utf-16"?>\r\n<!--first-->\r\n<a />');
        Observer.Expect('add', '<?xml version="1.0" encoding="utf-16"?>\r\n<!--first-->\r\n<a />\r\n<!--last-->');
        Observer.Expect('children', '3');
        Observer.Verify();
    end;
}
