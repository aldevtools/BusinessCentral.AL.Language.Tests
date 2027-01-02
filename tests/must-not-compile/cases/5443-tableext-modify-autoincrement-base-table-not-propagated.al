// @expect AL0247 | The target Table 'FIX XA Host BC' for the extension object is not found
// @depends AL Language XApp V
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autoincrement-property
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-json-files
// As 5442 without XApp A: XApp V propagates XApp B, and XApp B does not propagate XApp A, so the base table is not found, no AL0246
// (al-runner issue 11264).
tableextension 55082 "MNC TXR2 Ext" extends "FIX XA Host BC"
{
    fields { modify("FIX XB High") { AutoIncrement = true; } }
}
