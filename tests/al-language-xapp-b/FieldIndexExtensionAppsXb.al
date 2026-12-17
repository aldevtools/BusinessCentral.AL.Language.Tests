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
