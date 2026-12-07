// Objects of cross-app fixture B for the third TransferFields probe with a field declared ObsoleteState = Removed (al-runner issue 6924).
// Tests: tests/al-language/record/transferfields-cross-app/TransferFieldsRemovedCrossApp3.al.
// local object: the owner app of the table and of the field are under test.

tableextension 76417 "REC TFR3 H1_BoolCode5 Src Ext" extends "REC TFR3 H1_BoolCode5 Src"
{
    fields
    {
        field(76417; X76417; Boolean) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

tableextension 76418 "REC TFR3 H1_BoolCode5 Tgt Ext" extends "REC TFR3 H1_BoolCode5 Tgt"
{
    fields
    {
        field(76417; X76417; Code[5]) { }
    }
}

table 76419 "REC TFR3 Sdt_Bool Src"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 76437 "REC TFR3 UnrelDtoB_Bool Tgt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 76515 "REC TFR3 UnrelBtoD_Bool Src"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 76521 "REC TFR3 TdsThird_Bool Tgt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 76525 "REC TFR3 TdsThird_Int Tgt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 76563 "REC TFR3 TdsThird_Code Tgt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 76570 "REC TFR3 TdsThird_Text Tgt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 76577 "REC TFR3 TdsThird_Dec Tgt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 76612 "REC TFR3 TdsThird_Opt Tgt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 76629 "REC TFR3 TdsThird_Enum Tgt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 76654 "REC TFR3 TdsThird_Date Tgt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 76692 "REC TFR3 TdsThird_DateTime Tgt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}
