// Objects of cross-app fixture B for the TransferFields probe with a field declared ObsoleteState = Removed in another app
// (al-runner issue 6924).
// Tests: tests/al-language/record/transferfields-cross-app/TransferFieldsRemovedCrossApp.al.
//   95840 and 95841 extend fixture A's tables 95843 and 95844 with a removed Boolean field 95840 (a field of a table extension).
// local object: the owner app of the removed field is under test.

tableextension 95840 "REC TFR XB Ext Src Ext" extends "REC TFR XA Ext Src"
{
    fields
    {
        field(95840; "XB Removed Flag"; Boolean) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

tableextension 95841 "REC TFR XB Ext Tgt Ext" extends "REC TFR XA Ext Tgt"
{
    fields
    {
        field(95840; "XB Removed Flag"; Boolean) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}
