// @expect AL0246 | The property 'AutoIncrement' cannot be customized.
// @expect AL0246 | The property 'AutoIncrement' cannot be customized.
// @expect AL0844 | The property 'AutoIncrement' can only be used if the field's type is one of these values: 'BigInteger,Boolean,Date,Decimal,Duration,Integer,Time,DateTime'.
// @depends AL Language XApp U
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autoincrement-property
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-json-files
// As 5422 with XApp A reached only through XApp U, which sets propagateDependencies: AL0246 for the field of the table and for the one its
// app's extension adds (al-runner issue 11264).
tableextension 55083 "MNC TXS2 Ext" extends "XA XOV DS"
{
    fields
    {
        modify(Aux) { AutoIncrement = true; }
        modify("XA XOV E1") { AutoIncrement = true; }
    }
}
