// Cross-app fixture D of tests/al-language/datatypes/recordref/fieldindex/FieldIndexExtensionApps.al: two fields, the higher number first, for
// tables of fixture A (al-runner issue 10886). No code uses them.

tableextension 54172 "FIX XD Ext BD" extends "FIX XA Host BD"
{
    fields
    {
        field(54179; "FIX XD High"; Integer) { DataClassification = SystemMetadata; }
        field(54178; "FIX XD Low"; Integer) { DataClassification = SystemMetadata; }
    }
}

tableextension 54173 "FIX XD Ext DC" extends "FIX XA Host DC"
{
    fields
    {
        field(54179; "FIX XD High"; Integer) { DataClassification = SystemMetadata; }
        field(54178; "FIX XD Low"; Integer) { DataClassification = SystemMetadata; }
    }
}

tableextension 54174 "FIX XD Ext BDCM" extends "FIX XA Host BDCM"
{
    fields
    {
        field(54179; "FIX XD High"; Integer) { DataClassification = SystemMetadata; }
        field(54178; "FIX XD Low"; Integer) { DataClassification = SystemMetadata; }
    }
}
