// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-new-method
// Scope: Cloud-compatible
// BC versions: 27.5+
// local object: the definition isolates a filter, relation, key assignment or page callback in the trapped Card edit cases.
table 50868 "PG Trapped Card Detail"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Header Id"; Integer) { }
        field(2; Id; Integer) { }
        field(3; DetailText; Text[30]) { }
    }
    keys { key(PK; "Header Id", Id) { Clustered = true; } }
}
