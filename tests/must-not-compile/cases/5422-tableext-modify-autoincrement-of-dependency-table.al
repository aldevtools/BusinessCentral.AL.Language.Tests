// @expect AL0246 | The property 'AutoIncrement' cannot be customized.
// @expect AL0246 | The property 'AutoIncrement' cannot be customized.
// @expect AL0844 | The property 'AutoIncrement' can only be used if the field's type is one of these values: 'BigInteger,Boolean,Date,Decimal,Duration,Integer,Time,DateTime'.
// @depends AL Language XApp A
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autoincrement-property
// AutoIncrement in a modify, on a field of a table of another app and on a field that app's own table extension adds to it (al-runner
// issue 11264): AL0246 as for a table of the same app (5421). The second field is a Text, which has the AL0844 of its type too.
tableextension 58397 "MNC TXN Ext" extends "XA XOV DS"
{
    fields
    {
        modify(Aux) { AutoIncrement = true; }
        modify("XA XOV E1") { AutoIncrement = true; }
    }
}
