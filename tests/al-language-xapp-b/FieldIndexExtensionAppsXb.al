// Cross-app fixture B of tests/al-language/recordref-fieldref/recordref/FieldIndexExtensionApps.al: two fields, the higher number first, for
// tables of fixture A (al-runner issue 10886). No code uses them.

tableextension 93987 "FIX XB Ext BC" extends "FIX XA Host BC"
{
    fields
    {
        field(93989; "FIX XB High"; Integer) { DataClassification = SystemMetadata; }
        field(93988; "FIX XB Low"; Integer) { DataClassification = SystemMetadata; }
    }
}

tableextension 93988 "FIX XB Ext BD" extends "FIX XA Host BD"
{
    fields
    {
        field(93989; "FIX XB High"; Integer) { DataClassification = SystemMetadata; }
        field(93988; "FIX XB Low"; Integer) { DataClassification = SystemMetadata; }
    }
}

tableextension 93989 "FIX XB Ext BDCM" extends "FIX XA Host BDCM"
{
    fields
    {
        field(93989; "FIX XB High"; Integer) { DataClassification = SystemMetadata; }
        field(93988; "FIX XB Low"; Integer) { DataClassification = SystemMetadata; }
    }
}

// Two extensions of one table of fixture A, the higher id first with the higher field number (al-runner pull request 10899, review round 1,
// HIGH 1).
tableextension 54136 "FIX XB Ext BB High" extends "FIX XA Host BB"
{
    fields
    {
        field(54139; "FIX XB BB High"; Integer) { DataClassification = SystemMetadata; }
    }
}

tableextension 54135 "FIX XB Ext BB Low" extends "FIX XA Host BB"
{
    fields
    {
        field(54138; "FIX XB BB Low"; Integer) { DataClassification = SystemMetadata; }
    }
}

// An extension that adds no field to a table that fixture A extends twice (review round 1, MED 1).
tableextension 54137 "FIX XB Ext AAB" extends "FIX XA Host AAB"
{
}
