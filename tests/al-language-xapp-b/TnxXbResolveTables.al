// AL Runner issue 10179: dependency-app tables that nothing references, for the name-resolution probe
// corpus:"TNX Cross App Resolve" (tests/al-language/format-evaluate/tablefilter-neutral/TableFilterNameResolveR1.al).
// The probe resolves "<table name or prefix>: <field>=<value>" into a TableFilter field and sees which table wins across apps.

table 61142 "TNX Xc Three B"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[20]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 61143 "TNX Xe Same"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; "B Only"; Integer) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

