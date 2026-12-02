// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlelement/xmlelement-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160); self-contained codeunit 73401
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)

codeunit 57131 "LT XmT Element IsEmpty"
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
    procedure IsEmpty_States()
    var
        E: XmlElement;
    begin
        Load('<a/>', E);
        Observer.Observe('selfclosed', Format(E.IsEmpty()));
        Load('<a></a>', E);
        Observer.Observe('explicit_empty', Format(E.IsEmpty()));
        Load('<a> </a>', E);
        Observer.Observe('space', Format(E.IsEmpty()));
        Load('<a x="1"/>', E);
        Observer.Observe('attr_only', Format(E.IsEmpty()));
        Load('<a><b/></a>', E);
        Observer.Observe('child', Format(E.IsEmpty()));
        Load('<a></a>', E);
        Observer.Observe('explicit_out', Str(E));
        E := XmlElement.Create('x', '', '');
        Observer.Observe('create_empty_text', Str(E));
        Observer.Observe('create_empty_text_isempty', Format(E.IsEmpty()));
        Observer.Expect('selfclosed', 'Yes');
        Observer.Expect('explicit_empty', 'No');
        Observer.Expect('space', 'No');
        Observer.Expect('attr_only', 'Yes');
        Observer.Expect('child', 'No');
        Observer.Expect('explicit_out', '<a></a>');
        Observer.Expect('create_empty_text', '<x></x>');
        Observer.Expect('create_empty_text_isempty', 'No');
        Observer.Verify();
    end;
}
