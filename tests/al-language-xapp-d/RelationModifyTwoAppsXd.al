// Cross-app fixture D of tests/al-language/objects/table/properties/tablerelation/FieldRelationFieldNoModifyTwoApps.al: modify() of the
// fields of fixture A's table 93969 (al-runner issue 10396). No code uses it.

tableextension 54171 "MD RelTwo XD Ext" extends "MD RelTwo XA Host"
{
    fields
    {
        modify(Bare_DM)
        {
            TableRelation = "G/L Account";
        }
        modify(Bare_DC)
        {
            TableRelation = "G/L Account";
        }
        modify(Bare_BD)
        {
            TableRelation = "G/L Account";
        }
        modify(Bare_BDM)
        {
            TableRelation = "G/L Account";
        }
        modify(Bare_DCM)
        {
            TableRelation = "G/L Account";
        }
        modify(Bare_BDCM)
        {
            TableRelation = "G/L Account";
        }
        modify(Vendor_BD)
        {
            TableRelation = "G/L Account";
        }
        modify(Vendor_BDCM)
        {
            TableRelation = "G/L Account";
        }
        modify(Many_BDCMM)
        {
            TableRelation = "G/L Account";
        }
        modify(Many_IdSecondInFile)
        {
            TableRelation = "G/L Account";
        }
        modify(Many_Control)
        {
            TableRelation = "G/L Account";
        }
        modify(Many_IdLaterName)
        {
            TableRelation = "G/L Account";
        }
    }
}
