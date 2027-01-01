// The tables of tests/al-language/datatypes/recordref/fieldindex/FieldIndexExtensionApps.al: cross-app fixtures B, C and D and the main test app add fields to them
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

// Extended twice by fixture B (al-runner pull request 10899, review round 1, HIGH 1).
table 93976 "FIX XA Host BB"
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

// Extended twice by this app, and by fixture B with an extension that adds no field (review round 1, MED 1).
table 93977 "FIX XA Host AAB"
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

// The higher id first, with the higher field number.
tableextension 93975 "FIX XA Ext AAB High" extends "FIX XA Host AAB"
{
    fields
    {
        field(93979; "FIX XA AAB High"; Integer) { DataClassification = SystemMetadata; }
    }
}

tableextension 93974 "FIX XA Ext AAB Low" extends "FIX XA Host AAB"
{
    fields
    {
        field(93978; "FIX XA AAB Low"; Integer) { DataClassification = SystemMetadata; }
    }
}

// Extended twice by fixture B, the lower id with the higher field number (corpus pull request 2369, review round 1, MED 2).
table 93968 "FIX XA Host BB2"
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

// The control of "FIX XA Host AAB": the same two extensions of this app, and none of fixture B (review round 1, MED 2).
table 93974 "FIX XA Host AA"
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

// The higher id first, with the higher field number, as for "FIX XA Host AAB".
tableextension 93977 "FIX XA Ext AA High" extends "FIX XA Host AA"
{
    fields
    {
        field(93977; "FIX XA AA High"; Integer) { DataClassification = SystemMetadata; }
    }
}

tableextension 93976 "FIX XA Ext AA Low" extends "FIX XA Host AA"
{
    fields
    {
        field(93976; "FIX XA AA Low"; Integer) { DataClassification = SystemMetadata; }
    }
}

// Extended three times by this app, so that the place in the file, the id and the field number give different orders (review round 1,
// MED 2).
table 93975 "FIX XA Host AA2"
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

// In the file 93972, 93971, 93973; they add 93973, 93975 and 93974.
tableextension 93972 "FIX XA Ext AA2 Mid" extends "FIX XA Host AA2"
{
    fields
    {
        field(93973; "FIX XA AA2 Mid"; Integer) { DataClassification = SystemMetadata; }
    }
}

tableextension 93971 "FIX XA Ext AA2 Low" extends "FIX XA Host AA2"
{
    fields
    {
        field(93975; "FIX XA AA2 Low"; Integer) { DataClassification = SystemMetadata; }
    }
}

tableextension 93973 "FIX XA Ext AA2 High" extends "FIX XA Host AA2"
{
    fields
    {
        field(93974; "FIX XA AA2 High"; Integer) { DataClassification = SystemMetadata; }
    }
}
