// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-close-method
// Scope: Cloud-compatible
// BC versions: 27, 28, 29
// local object: The key and the Boolean used by both Card views define the fixture.

table 69693 "PAG Filtered Close Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Posted; Boolean) { }
        field(3; RowKind; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}
