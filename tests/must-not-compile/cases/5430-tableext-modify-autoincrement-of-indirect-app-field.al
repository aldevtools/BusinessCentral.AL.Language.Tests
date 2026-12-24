// @expect AL0295 | The field '"FIX XB High"' is not found in the target 'FIX XA Host BC'
// @depends AL Language XApp A,AL Language XApp C
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autoincrement-property
// As 5429, but this app depends on XApp A and XApp C only, and reaches XApp B, which adds the field, through XApp C: the field is not
// found, no AL0246 (al-runner issue 11264).
tableextension 58407 "MNC TXI Ext" extends "FIX XA Host BC"
{
    fields { modify("FIX XB High") { AutoIncrement = true; } }
}
