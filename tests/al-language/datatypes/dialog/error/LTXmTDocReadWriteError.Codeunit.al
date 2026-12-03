// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/xmldocument/xmldocument-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160); self-contained codeunit 73400
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)

codeunit 57118 "LT XmT Doc ReadWrite Error"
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
    procedure Document_TwoRoots_Error()
    var
        Doc: XmlDocument;
    begin
        Doc := XmlDocument.Create();
        Doc.Add(XmlElement.Create('a'));
        asserterror Doc.Add(XmlElement.Create('b'));
        Observer.ObserveError('second_root');
        Observer.Observe('count', Format(Doc.GetChildNodes().Count()));
        Observer.Expect('second_root|text', 'The requested operation cannot be performed in this context.');
        Observer.Expect('second_root|code', 'InvalidOperation');
        Observer.Expect('count', '1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_AddText_Error()
    var
        Doc: XmlDocument;
    begin
        Doc := XmlDocument.Create();
        asserterror Doc.Add(XmlText.Create('x'));
        Observer.ObserveError('add_text');
        asserterror Doc.Add(XmlCData.Create('x'));
        Observer.ObserveError('add_cdata');
        Doc.Add(XmlComment.Create('c'));
        asserterror Observer.Observe('add_comment', Out(Doc));
        Observer.ObserveError('af462');
        Doc.Add(XmlProcessingInstruction.Create('t', 'd'));
        asserterror Observer.Observe('add_pi', Out(Doc));
        Observer.ObserveError('af465');
        Observer.Expect('add_text|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('add_text|code', 'Argument');
        Observer.Expect('add_cdata|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('add_cdata|code', 'Argument');
        Observer.Expect('af462|text', 'The requested operation cannot be performed in this context.');
        Observer.Expect('af462|code', 'InvalidOperation');
        Observer.Expect('af465|text', 'The requested operation cannot be performed in this context.');
        Observer.Expect('af465|code', 'InvalidOperation');
        Observer.Verify();
    end;
}
