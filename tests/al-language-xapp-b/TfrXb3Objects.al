// Objects of cross-app fixture B for the third TransferFields probe with a field declared ObsoleteState = Removed (al-runner issue 6924).
// Tests: tests/al-language/record/transferfields-cross-app/TransferFieldsRemovedCrossApp3.al.
// local object: the owner app of the table and of the field are under test.

tableextension 76402 "REC TFR3 H1_BoolCode5 Src Ext" extends "REC TFR3 H1_BoolCode5 Src"
{
    fields
    {
        field(76402; X76402; Boolean) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

tableextension 76403 "REC TFR3 H1_BoolCode5 Tgt Ext" extends "REC TFR3 H1_BoolCode5 Tgt"
{
    fields
    {
        field(76402; X76402; Code[5]) { }
    }
}

table 76404 "REC TFR3 Sdt_Bool Src"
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

table 76409 "REC TFR3 UnrelDtoB_Bool Tgt"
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

table 76412 "REC TFR3 UnrelBtoD_Bool Src"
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

table 76417 "REC TFR3 TdsThird_Bool Tgt"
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

table 76421 "REC TFR3 TdsThird_Int Tgt"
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

table 76428 "REC TFR3 TdsThird_Code Tgt"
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

table 76435 "REC TFR3 TdsThird_Text Tgt"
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

table 76442 "REC TFR3 TdsThird_Dec Tgt"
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

table 76449 "REC TFR3 TdsThird_Opt Tgt"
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

table 76456 "REC TFR3 TdsThird_Enum Tgt"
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

table 76463 "REC TFR3 TdsThird_Date Tgt"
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

table 76470 "REC TFR3 TdsThird_DateTime Tgt"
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
