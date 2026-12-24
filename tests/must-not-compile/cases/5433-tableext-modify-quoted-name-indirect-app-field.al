// @expect AL0124 | The property '"AutoIncrement"' cannot be used in this context
// @depends AL Language XApp A,AL Language XApp C
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autoincrement-property
// As 5430, a field of an app that this app reaches only through another, with the property's name in quotes: AL0124, no AL0295 (al-runner
// issue 11264).
tableextension 55053 "MNC TXD Ext" extends "FIX XA Host BC"
{
    fields { modify("FIX XB High") { "AutoIncrement" = true; } }
}
