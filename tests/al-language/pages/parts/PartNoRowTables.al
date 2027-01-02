// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-subpagelink-property
// Scope: in-scope
// Fixtures used: own objects declared in this file (PG NR2 *)
// local object: the host and part tables of the PartNoRow*.al probes; their keys and field kinds are what the cells vary.

table 71000 "PG NR2 Head"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { DataClassification = SystemMetadata; }
        field(2; Alt; Code[10]) { DataClassification = SystemMetadata; }
        field(3; Num; Integer) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 71001 "PG NR2 Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Item No."; Code[20]) { DataClassification = SystemMetadata; }
        field(2; Line; Integer) { DataClassification = SystemMetadata; }
        field(3; "Show Line"; Boolean) { DataClassification = SystemMetadata; }
        field(4; Cat; Code[10]) { DataClassification = SystemMetadata; }
        field(5; Kind; Integer) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Item No.", Line) { Clustered = true; }
    }
}
