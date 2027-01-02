// Fixtures of the "PGR" tests (page parts whose Provider part passes no row).
table 94001 "PGR Header"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; "Int Key"; Integer) { }
        field(3; "Code Key"; Code[10]) { }
        field(4; "Guid Key"; Guid) { }
    }
    keys
    {
        key(PK; "No.") { }
    }
}

table 94002 "PGR Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Header No."; Code[20]) { }
        field(2; "Line No."; Integer) { }
        field(3; "Code Key"; Code[10]) { }
        field(4; "Guid Key"; Guid) { }
    }
    keys
    {
        key(PK; "Header No.", "Line No.") { }
    }
}

table 94003 "PGR Detail"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; "Int Ref"; Integer) { }
        field(3; "Code Ref"; Code[10]) { }
        field(4; "Guid Ref"; Guid) { }
        field(5; Kind; Integer) { }
        field(6; Info; Text[30]) { }
    }
    keys
    {
        key(PK; "Entry No.") { }
    }
}
