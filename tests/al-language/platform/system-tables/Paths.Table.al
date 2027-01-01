// Probe (AL Runner issue 10802). Codeunit 73826 "LT RKR Removed Key Rows" reads these objects.
table 73835 "LT RKR Paths"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}
