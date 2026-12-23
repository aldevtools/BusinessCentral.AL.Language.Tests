// Objects of cross-app fixture D for the second TransferFields probe with a field declared ObsoleteState = Removed (al-runner issue 6924).
// Tests: tests/al-language/record/transferfields-cross-app/TransferFieldsRemovedCrossApp2.al (called through fixture C).
//   76547: source with a removed Boolean field 2. 76548: target with a live Boolean field 2. D depends on A only, not on B.
// local object: the owner app of the removed field is under test.

table 76547 "REC TFR2 XD Src Bool"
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

table 76548 "REC TFR2 XD Tgt Bool"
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
