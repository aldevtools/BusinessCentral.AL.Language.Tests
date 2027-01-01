// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-new-method
// Scope: Cloud-compatible
// BC versions: 27.5+
// local object: the definition isolates a filter, relation, key assignment or page callback in the trapped Card edit cases.
table 50869 "PG Trapped Card Target"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Code; Code[10]) { }
        field(2; Kind; Enum "PG Trapped Card Kind") { }
    }
    keys { key(PK; Code) { Clustered = true; } }
}
