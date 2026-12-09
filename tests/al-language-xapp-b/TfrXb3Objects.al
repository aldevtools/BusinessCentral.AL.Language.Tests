// Objects of cross-app fixture B for the third TransferFields probe with a field declared ObsoleteState = Removed (al-runner issue 6924).
// Tests: tests/al-language/record/transferfields-cross-app/TransferFieldsRemovedCrossApp3.al.
// local object: the owner app of the table and of the field are under test.

tableextension 76417 "REC TFR3 H1BoolCode5 Src Ext" extends "REC TFR3 H1BoolCode5 Src"
{
    fields
    {
        field(76417; X76417; Boolean) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

tableextension 76418 "REC TFR3 H1BoolCode5 Tgt Ext" extends "REC TFR3 H1BoolCode5 Tgt"
{
    fields
    {
        field(76417; X76417; Code[5]) { }
    }
}

table 76419 "REC TFR3 SdtBool Src"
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

table 76437 "REC TFR3 UnDtoB Tgt"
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

table 76515 "REC TFR3 UnBtoD Src"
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

table 76521 "REC TFR3 TT_Bool Tgt"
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

tableextension 76526 "REC TFR3 TB_Bool Src Ext" extends "REC TFR3 TB_Bool Src"
{
    fields
    {
        field(76526; X76526; Boolean) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

table 76528 "REC TFR3 TT_Int Tgt"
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

tableextension 76567 "REC TFR3 TB_Int Src Ext" extends "REC TFR3 TB_Int Src"
{
    fields
    {
        field(76567; X76567; Integer) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

table 76569 "REC TFR3 TT_Code Tgt"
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

tableextension 76577 "REC TFR3 TB_Code Src Ext" extends "REC TFR3 TB_Code Src"
{
    fields
    {
        field(76577; X76577; Code[10]) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

table 76579 "REC TFR3 TT_Text Tgt"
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

tableextension 76615 "REC TFR3 TB_Text Src Ext" extends "REC TFR3 TB_Text Src"
{
    fields
    {
        field(76615; X76615; Text[30]) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

table 76627 "REC TFR3 TT_Dec Tgt"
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

tableextension 76653 "REC TFR3 TB_Dec Src Ext" extends "REC TFR3 TB_Dec Src"
{
    fields
    {
        field(76653; X76653; Decimal) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

table 76655 "REC TFR3 TT_Opt Tgt"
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

tableextension 76694 "REC TFR3 TB_Opt Src Ext" extends "REC TFR3 TB_Opt Src"
{
    fields
    {
        field(76694; X76694; Option) { OptionMembers = None,Alpha,Beta; ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

table 76696 "REC TFR3 TT_Enum Tgt"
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

tableextension 76725 "REC TFR3 TB_Enum Src Ext" extends "REC TFR3 TB_Enum Src"
{
    fields
    {
        field(76725; X76725; Enum "REC TFR2 XA Kind") { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

table 76727 "REC TFR3 TT_Date Tgt"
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

tableextension 76745 "REC TFR3 TB_Date Src Ext" extends "REC TFR3 TB_Date Src"
{
    fields
    {
        field(76745; X76745; Date) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

table 77773 "REC TFR3 TT_DateTime Tgt"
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

tableextension 76755 "REC TFR3 TB_DateTime Src Ext" extends "REC TFR3 TB_DateTime Src"
{
    fields
    {
        field(76755; X76755; DateTime) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}
