// The tables of tests/al-language/recordref-fieldref/recordref/FieldIndexExtensionApps.al: cross-app fixtures B, C and D and the main test app add fields to them
// (al-runner issue 10886). The fields are declared out of the order of their numbers, and the key is not the first one. No code uses them.

table 93970 "FIX XA Host BC"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(5; E; Integer) { }
        field(1; A; Integer) { }
        field(3; C; Integer) { }
    }

    keys { key(PK; C) { Clustered = true; } }
}

table 93971 "FIX XA Host BD"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(5; E; Integer) { }
        field(1; A; Integer) { }
        field(3; C; Integer) { }
    }

    keys { key(PK; C) { Clustered = true; } }
}

table 93972 "FIX XA Host DC"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(5; E; Integer) { }
        field(1; A; Integer) { }
        field(3; C; Integer) { }
    }

    keys { key(PK; C) { Clustered = true; } }
}

table 93973 "FIX XA Host BDCM"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(5; E; Integer) { }
        field(1; A; Integer) { }
        field(3; C; Integer) { }
    }

    keys { key(PK; C) { Clustered = true; } }
}
