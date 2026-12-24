// Objects of cross-app fixture B for the second TransferFields probe with a field declared ObsoleteState = Removed (al-runner issue 6924).
// Tests: tests/al-language/record/transferfields-cross-app/TransferFieldsRemovedCrossApp2.al.
//   76542: source with a removed Boolean field 2 (B depends on A). 76545: target with a live Boolean field 2.
//   76543 and 76544 extend fixture A's tables 76540 and 76541 with a Boolean field 76542: removed on the source, live on the target.
// local object: the owner app of the removed field is under test.

table 76542 "REC TFR2 XB Src Bool"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(2; F2; Boolean) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 76545 "REC TFR2 XB Tgt Bool"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) {  }
        field(2; F2; Boolean) {  }
        field(9; Keep; Integer) {  }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

tableextension 76543 "REC TFR2 XB Two Src Ext" extends "REC TFR2 XA Two Src"
{
    fields
    {
        field(76542; "XB Flag"; Boolean) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

tableextension 76544 "REC TFR2 XB Two Tgt Ext" extends "REC TFR2 XA Two Tgt"
{
    fields
    {
        field(76542; "XB Flag"; Boolean) { }
    }
}
