// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlelement/xmlelement-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160); self-contained codeunit 73401
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)

codeunit 57130 "LT XmT Element RemoveNodes"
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

    local procedure Str(E: XmlElement): Text
    var
        Txt: Text;
    begin
        E.WriteTo(Txt);
        exit(Txt);
    end;

    [Test]
    procedure RemoveNodes()
    var
        E: XmlElement;
    begin
        Load('<a x="1"><b/>t<!--c--></a>', E);
        E.RemoveNodes();
        Observer.Observe('out', Str(E));
        Observer.Observe('has_attr', Format(E.HasAttributes()));
        Observer.Observe('is_empty', Format(E.IsEmpty()));
        E.RemoveNodes();
        Observer.Observe('twice', Str(E));
        E := XmlElement.Create('e');
        E.RemoveNodes();
        Observer.Observe('empty_el', Str(E));
        Observer.Expect('out', '<a x="1" />');
        Observer.Expect('has_attr', 'Yes');
        Observer.Expect('is_empty', 'Yes');
        Observer.Expect('twice', '<a x="1" />');
        Observer.Expect('empty_el', '<e />');
        Observer.Verify();
    end;
}
