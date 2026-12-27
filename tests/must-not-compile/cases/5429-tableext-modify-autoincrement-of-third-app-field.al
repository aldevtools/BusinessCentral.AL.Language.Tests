// @expect AL0246 | The property 'AutoIncrement' cannot be customized.
// @depends AL Language XApp A,AL Language XApp B
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autoincrement-property
// AutoIncrement in a modify, on a field that an app this app depends on (XApp B) adds to a table of another one (XApp A; al-runner issue
// 11264): AL0246 as for a field of the table (5422).
tableextension 58406 "MNC TXO Ext" extends "FIX XA Host BC"
{
    fields { modify("FIX XB High") { AutoIncrement = true; } }
}
