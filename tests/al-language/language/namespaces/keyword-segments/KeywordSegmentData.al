// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-namespaces-in-al
// Scope: in-scope (Cloud-compatible)
// Fixtures used: none; objects for TestKeywordNamespaceSegments.al
// BC versions: 27.5+
// The segments If, Lookup, Table and Local are words of the AL language that the compiler takes as namespace segments.
// local object: the namespace the objects are declared in is under test

namespace LNG.If.Lookup.Table.Local;

table 53620 "LNG KwSegment Row"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; Code; Code[20]) { }
        field(2; Amt; Decimal) { }
    }
    keys
    {
        key(PK; Code) { Clustered = true; }
    }
}

interface "LNG KwSegment Answer"
{
    procedure Answer(): Integer;
}
