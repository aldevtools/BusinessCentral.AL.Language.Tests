// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmldocumenttype/xmldocumenttype-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: XmlDocumentType setters Name, PublicId, SystemId, InternalSubset and their effect on WriteTo
// BC versions: 29 (27 and 28 by CI)

codeunit 57141 "LT P83 DocType Setters WriteTo"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Dt: XmlDocumentType;

    local procedure Written(): Text
    var
        T: Text;
    begin
        Dt.WriteTo(T);
        exit(T);
    end;

    [Test]
    procedure WriteToVariants()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Dt := XmlDocumentType.Create('html', '', '', '');
        Observer.Observe('name-only', Written());
        Dt := XmlDocumentType.Create('html', '', 'x.dtd', '');
        Observer.Observe('system', Written());
        Dt := XmlDocumentType.Create('html', 'pub', '', '');
        Observer.Observe('public', Written());
        Dt := XmlDocumentType.Create('html', 'pub', 'x.dtd', '');
        Observer.Observe('public-system', Written());
        Dt := XmlDocumentType.Create('html', '', '', '<!ELEMENT html EMPTY>');
        Observer.Observe('subset', Written());
        Dt := XmlDocumentType.Create('html', 'pub', 'x.dtd', '<!ELEMENT html EMPTY>');
        Observer.Observe('all', Written());
        Dt := XmlDocumentType.Create('html', '', '', ' ');
        Observer.Observe('blank-subset', Written());
        Dt := XmlDocumentType.Create('html', 'p"q', 's"t', '');
        asserterror Observer.Observe('quotes', Written());
        Observer.ObserveError('af214');
        Observer.Expect('name-only', '<!DOCTYPE html PUBLIC "" ""[]>');
        Observer.Expect('system', '<!DOCTYPE html PUBLIC "" "x.dtd"[]>');
        Observer.Expect('public', '<!DOCTYPE html PUBLIC "pub" ""[]>');
        Observer.Expect('public-system', '<!DOCTYPE html PUBLIC "pub" "x.dtd"[]>');
        Observer.Expect('subset', '<!DOCTYPE html PUBLIC "" ""[<!ELEMENT html EMPTY>]>');
        Observer.Expect('all', '<!DOCTYPE html PUBLIC "pub" "x.dtd"[<!ELEMENT html EMPTY>]>');
        Observer.Expect('blank-subset', '<!DOCTYPE html PUBLIC "" ""[ ]>');
        Observer.Expect('af214|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('af214|code', 'Argument');
        Observer.Verify();
    end;
}
