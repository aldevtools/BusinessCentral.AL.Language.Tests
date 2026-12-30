// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-namespaceprefix-property
// Scope: in-scope
// Fixtures used: objects below, read by codeunit 69221 "LT XN1 Blank Ns Tests"
// Facts: exporting ports with a "" entry and two named prefixes, or a named prefix that shares its uri (aldevtools/BusinessCentral.AL.Runner#12531).
// Also the importing ports without Namespaces, with NamespacePrefix '' and without the property.
// BC versions: 27, 28, 29

// local object: its own schema is under test (this and every xmlport of this file)
xmlport 69286 "LT XN1 Two Root1"
{
    Format = Xml; Direction = Export; Encoding = UTF8; UseRequestPage = false;
    Namespaces = "" = 'urn:lt-xn-e', ns1 = 'urn:lt-xn', ns2 = 'urn:lt-xn2';
    schema
    {
        textelement(Root)
        {
            NamespacePrefix = 'ns1';
            textelement(Other) { NamespacePrefix = 'ns2'; }
            textelement(Same) { NamespacePrefix = 'ns1'; }
            textelement(None) { }
        }
    }
}

xmlport 69287 "LT XN1 Two Root2"
{
    Format = Xml; Direction = Export; Encoding = UTF8; UseRequestPage = false;
    Namespaces = "" = 'urn:lt-xn-e', ns1 = 'urn:lt-xn', ns2 = 'urn:lt-xn2';
    schema
    {
        textelement(Root)
        {
            NamespacePrefix = 'ns2';
            textelement(Other) { NamespacePrefix = 'ns1'; }
            textelement(Same) { NamespacePrefix = 'ns2'; }
            textelement(None) { }
        }
    }
}

xmlport 69288 "LT XN1 OneUri Root1"
{
    Format = Xml; Direction = Export; Encoding = UTF8; UseRequestPage = false;
    Namespaces = "" = 'urn:lt-xn-e', ns1 = 'urn:lt-xn', ns2 = 'urn:lt-xn';
    schema
    {
        textelement(Root)
        {
            NamespacePrefix = 'ns1';
            textelement(Other) { NamespacePrefix = 'ns2'; }
            textelement(Same) { NamespacePrefix = 'ns1'; }
            textelement(None) { }
        }
    }
}

xmlport 69289 "LT XN1 OneUri Root2"
{
    Format = Xml; Direction = Export; Encoding = UTF8; UseRequestPage = false;
    Namespaces = "" = 'urn:lt-xn-e', ns1 = 'urn:lt-xn', ns2 = 'urn:lt-xn';
    schema
    {
        textelement(Root)
        {
            NamespacePrefix = 'ns2';
            textelement(Other) { NamespacePrefix = 'ns1'; }
            textelement(Same) { NamespacePrefix = 'ns2'; }
            textelement(None) { }
        }
    }
}

xmlport 69290 "LT XN1 EUri Root"
{
    Format = Xml; Direction = Export; Encoding = UTF8; UseRequestPage = false;
    Namespaces = "" = 'urn:lt-xn-e', ns1 = 'urn:lt-xn-e';
    schema
    {
        textelement(Root)
        {
            NamespacePrefix = 'ns1';
            textelement(Same) { NamespacePrefix = 'ns1'; }
            textelement(None) { }
        }
    }
}

xmlport 69291 "LT XN1 EUri Child"
{
    Format = Xml; Direction = Export; Encoding = UTF8; UseRequestPage = false;
    Namespaces = "" = 'urn:lt-xn-e', ns1 = 'urn:lt-xn-e';
    schema
    {
        textelement(Root)
        {
            textelement(Same) { NamespacePrefix = 'ns1'; }
            textelement(None) { }
        }
    }
}

xmlport 69292 "LT XN1 NoNs Imp B"
{
    Format = Xml; Direction = Import; Encoding = UTF8; UseRequestPage = false;
    schema { textelement(Root) { NamespacePrefix = ''; textelement(C) { NamespacePrefix = ''; trigger OnAfterAssignVariable() begin Error('got %1', C); end; } } }
}

xmlport 69293 "LT XN1 NoNs Imp O"
{
    Format = Xml; Direction = Import; Encoding = UTF8; UseRequestPage = false;
    schema { textelement(Root) { textelement(C) { trigger OnAfterAssignVariable() begin Error('got %1', C); end; } } }
}
