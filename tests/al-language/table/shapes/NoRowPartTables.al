// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-subpagelink-property
// Scope: in-scope
// Fixtures used: own objects declared in this file (PG NRP *)
// local object: the host and part tables of the no-row ListPart / CardPart probes (NoRowPart*.al)

table 56000 "PG NRP Host"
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

table 56001 "PG NRP Row"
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
