// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/xmldocument/xmldocument-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160); self-contained codeunit 73400
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)

codeunit 57117 "LT XmT Doc ReadWrite Create"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure Create_Empty()
    var
        Doc: XmlDocument;
        Root: XmlElement;
        Txt: Text;
    begin
        Doc := XmlDocument.Create();
        Observer.Observe('hasroot', Format(Doc.GetRoot(Root)));
        asserterror Doc.WriteTo(Txt);
        Observer.ObserveError('af387');
        Observer.Observe('out', '[' + Txt + ']');
        Observer.Observe('childcount', Format(Doc.GetChildNodes().Count()));
        Observer.Expect('hasroot', 'No');
        Observer.Expect('af387|text', 'The requested operation cannot be performed in this context.');
        Observer.Expect('af387|code', 'InvalidOperation');
        Observer.Expect('out', '[]');
        Observer.Expect('childcount', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Create_WithRoot()
    var
        Doc: XmlDocument;
        Root: XmlElement;
        Txt: Text;
    begin
        Doc := XmlDocument.Create();
        Doc.Add(XmlElement.Create('root'));
        Observer.Observe('hasroot', Format(Doc.GetRoot(Root)));
        Observer.Observe('name', Root.Name());
        Doc.WriteTo(Txt);
        Observer.Observe('out', Txt);
        Observer.Expect('hasroot', 'Yes');
        Observer.Expect('name', 'root');
        Observer.Expect('out', '<?xml version="1.0" encoding="utf-16"?>\r\n<root />');
        Observer.Verify();
    end;

    [Test]
    procedure Create_WithDeclaration()
    var
        Doc: XmlDocument;
        Decl: XmlDeclaration;
        Txt: Text;
    begin
        Doc := XmlDocument.Create(XmlDeclaration.Create('1.0', 'utf-8', 'yes'));
        Doc.Add(XmlElement.Create('r'));
        Doc.WriteTo(Txt);
        Observer.Observe('out', Txt);
        Observer.Observe('hasdecl', Format(Doc.GetDeclaration(Decl)));
        Observer.Observe('standalone', Decl.Standalone());
        Observer.Expect('out', '<?xml version="1.0" encoding="utf-8" standalone="yes"?>\r\n<r />');
        Observer.Expect('hasdecl', 'Yes');
        Observer.Expect('standalone', 'yes');
        Observer.Verify();
    end;

    [Test]
    procedure Create_WithRootElementContent()
    var
        Doc: XmlDocument;
        Txt: Text;
    begin
        Doc := XmlDocument.Create(XmlElement.Create('r', '', XmlText.Create('hi')));
        Doc.WriteTo(Txt);
        Observer.Observe('out', Txt);
        Observer.Expect('out', '<?xml version="1.0" encoding="utf-16"?>\r\n<r>hi</r>');
        Observer.Verify();
    end;

    [Test]
    procedure Declaration_Create_Variants()
    var
        Decl: XmlDeclaration;
    begin
        Decl := XmlDeclaration.Create('1.0', '', '');
        Observer.Observe('empty_enc', '[' + Decl.Encoding() + ']');
        Observer.Observe('empty_sa', '[' + Decl.Standalone() + ']');
        Decl := XmlDeclaration.Create('1.0', 'utf-8', 'no');
        Observer.Observe('no', Decl.Standalone());
        Observer.Observe('is_enc', Decl.Encoding());
        Decl := XmlDeclaration.Create('1.0', 'iso-8859-1', 'yes');
        Observer.Observe('iso', Decl.Encoding());
        Decl := XmlDeclaration.Create('2.0', 'utf-8', 'maybe');
        Observer.Observe('v2', Decl.Version());
        Observer.Observe('maybe', Decl.Standalone());
        Decl := XmlDeclaration.Create('1.0', 'bogus', 'no');
        Observer.Observe('bogus', Decl.Encoding());
        Observer.Expect('empty_enc', '[]');
        Observer.Expect('empty_sa', '[]');
        Observer.Expect('no', 'no');
        Observer.Expect('is_enc', 'utf-8');
        Observer.Expect('iso', 'iso-8859-1');
        Observer.Expect('v2', '2.0');
        Observer.Expect('maybe', 'maybe');
        Observer.Expect('bogus', 'bogus');
        Observer.Verify();
    end;
}
