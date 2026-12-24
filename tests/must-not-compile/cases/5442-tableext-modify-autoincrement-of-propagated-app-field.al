// @expect AL0246 | The property 'AutoIncrement' cannot be customized.
// @depends AL Language XApp A,AL Language XApp V
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autoincrement-property
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-json-files
// As 5430, but the app between is XApp V, which sets propagateDependencies: the field that XApp B adds is found, AL0246 (al-runner issue
// 11264).
tableextension 55081 "MNC TXQ2 Ext" extends "FIX XA Host BC"
{
    fields { modify("FIX XB High") { AutoIncrement = true; } }
}
