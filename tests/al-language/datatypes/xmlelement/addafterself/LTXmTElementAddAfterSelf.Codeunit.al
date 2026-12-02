// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlelement/xmlelement-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160); self-contained codeunit 73401
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)

codeunit 57129 "LT XmT Element AddAfterSelf"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Load(Src: Text; var Root: XmlElement)
    var
        Doc: XmlDocument;
    begin
        XmlDocument.ReadFrom(Src, Doc);
        Doc.GetRoot(Root);
    end;

    [Test]
    procedure AddAfterSelf_Root_Error()
    var
        E: XmlElement;
    begin
        Load('<a/>', E);
        asserterror E.AddAfterSelf(XmlElement.Create('b'));
        Observer.ObserveError('root_after_elem');
        asserterror E.AddBeforeSelf(XmlElement.Create('b'));
        Observer.ObserveError('root_before_elem');
        E.AddAfterSelf(XmlComment.Create('c'));
        Observer.Observe('root_after_comment', 'ok');
        E.AddBeforeSelf(XmlComment.Create('c'));
        Observer.Observe('root_before_comment', 'ok');
        E := XmlElement.Create('lone');
        asserterror E.AddAfterSelf(XmlElement.Create('b'));
        Observer.ObserveError('lone_after');
        asserterror E.AddBeforeSelf(XmlElement.Create('b'));
        Observer.ObserveError('lone_before');
        Observer.Expect('root_after_elem|text', 'The requested operation cannot be performed in this context.');
        Observer.Expect('root_after_elem|code', 'InvalidOperation');
        Observer.Expect('root_before_elem|text', 'The requested operation cannot be performed in this context.');
        Observer.Expect('root_before_elem|code', 'InvalidOperation');
        Observer.Expect('root_after_comment', 'ok');
        Observer.Expect('root_before_comment', 'ok');
        Observer.Expect('lone_after|text', 'The requested operation cannot be performed in this context.');
        Observer.Expect('lone_after|code', 'InvalidOperation');
        Observer.Expect('lone_before|text', 'The requested operation cannot be performed in this context.');
        Observer.Expect('lone_before|code', 'InvalidOperation');
        Observer.Verify();
    end;
}
