// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/properties/devenv-namespaceprefix-property
// Scope: in-scope (Cloud-compatible)
// Fixtures used: none
// Facts: NamespacePrefix = '' on Xml port elements (aldevtools/BusinessCentral.AL.Runner#12531), the shapes XpEmptyNsPrefixPorts.al leaves out: a port without
// Namespaces, and import documents whose element under '' carries a prefix or another namespace, or whose document uses another prefix name.
// BC versions: 27, 28, 29

// local object: its own schema is under test (empty prefix without the Namespaces property).
xmlport 52871 "LT XNE No Namespaces"
{
    Encoding = UTF8;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            NamespacePrefix = '';
            textelement(Child)
            {
                NamespacePrefix = '';

                trigger OnBeforePassVariable()
                begin
                    Child := 'c';
                end;
            }
        }
    }
}

// local object: an import port with a '' text element beside an 'ns1' one; Seen records what was assigned.
xmlport 52872 "LT XNE Import"
{
    Namespaces = ns1 = 'urn:repro';
    Encoding = UTF8;
    UseDefaultNamespace = false;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            NamespacePrefix = 'ns1';
            textelement(Empty)
            {
                NamespacePrefix = '';
                MinOccurs = Zero;

                trigger OnAfterAssignVariable()
                begin
                    Seen += '[Empty=' + Empty + ']';
                end;
            }
            textelement(Pref)
            {
                NamespacePrefix = 'ns1';
                MinOccurs = Zero;

                trigger OnAfterAssignVariable()
                begin
                    Seen += '[Pref=' + Pref + ']';
                end;
            }
        }
    }

    var
        Seen: Text;

    procedure GetSeen(): Text
    begin
        exit(Seen);
    end;
}
