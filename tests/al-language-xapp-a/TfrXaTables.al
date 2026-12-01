// Objects of cross-app fixture A for the TransferFields probe with a field declared ObsoleteState = Removed in another app
// (al-runner issue 6924: a partner suite transfers a removed Base Application field into a live field of its own table).
// Tests: tests/al-language/record/transferfields-cross-app/TransferFieldsRemovedCrossApp.al.
//   95840: source with a removed Boolean field 2.
//   95841 and 95842: targets with a removed field 2 (Boolean, Code[5]).
//   95843 and 95844: source and target without the field; fixture B extends them with a removed field 95840 (a field of a table extension).
// local object: the owner app of the removed field is under test.

table 95840 "REC TFR XA Src Removed"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; F2; Boolean) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
        field(9; Keep; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 95841 "REC TFR XA Tgt Removed Bool"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; F2; Boolean) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
        field(9; Keep; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 95842 "REC TFR XA Tgt Removed Code"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; F2; Code[5]) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
        field(9; Keep; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 95843 "REC TFR XA Ext Src"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(9; Keep; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 95844 "REC TFR XA Ext Tgt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(9; Keep; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}
