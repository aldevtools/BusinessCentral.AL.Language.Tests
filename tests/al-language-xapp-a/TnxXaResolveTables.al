// AL Runner issue 10179: dependency-app tables that nothing references, for the name-resolution probe
// corpus:"TNX Cross App Resolve" (tests/al-language/format-evaluate/tablefilter-neutral/TableFilterNameResolveR1.al).
// The probe resolves "<table name or prefix>: <field>=<value>" into a TableFilter field and sees which table wins across apps.

table 61353 "TNX Xa One A"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[20]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 94446 "TNX Xb Two B"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[20]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 94699 "TNX Xc Three A"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[20]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 96082 "TNX Xd Four"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[20]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 96083 "TNX Xe Same"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; "A Only"; Integer) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 97823 "TNX Xf Same"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; "A Only"; Integer) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

