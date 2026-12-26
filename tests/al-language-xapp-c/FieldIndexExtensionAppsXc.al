// Cross-app fixture C of tests/al-language/datatypes/recordref/fieldindex/FieldIndexExtensionApps.al: two fields, the higher number first, for
// tables of fixture A (al-runner issue 10886). No code uses them.

tableextension 54152 "FIX XC Ext BC" extends "FIX XA Host BC"
{
    fields
    {
        field(54159; "FIX XC High"; Integer) { DataClassification = SystemMetadata; }
        field(54158; "FIX XC Low"; Integer) { DataClassification = SystemMetadata; }
    }
}

tableextension 54153 "FIX XC Ext DC" extends "FIX XA Host DC"
{
    fields
    {
        field(54159; "FIX XC High"; Integer) { DataClassification = SystemMetadata; }
        field(54158; "FIX XC Low"; Integer) { DataClassification = SystemMetadata; }
    }
}

tableextension 54154 "FIX XC Ext BDCM" extends "FIX XA Host BDCM"
{
    fields
    {
        field(54159; "FIX XC High"; Integer) { DataClassification = SystemMetadata; }
        field(54158; "FIX XC Low"; Integer) { DataClassification = SystemMetadata; }
    }
}
