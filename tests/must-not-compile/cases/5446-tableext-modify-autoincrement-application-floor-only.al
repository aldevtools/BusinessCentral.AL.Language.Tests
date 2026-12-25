// @expect AL0246 | The property 'AutoIncrement' cannot be customized.
// @expect AL0246 | The property 'AutoIncrement' cannot be customized.
// @expect AL0844 | The property 'AutoIncrement' can only be used if the field's type is one of these values: 'BigInteger,Boolean,Date,Decimal,Duration,Integer,Time,DateTime'.
// @expect AL0844 | The property 'AutoIncrement' can only be used if the field's type is one of these values: 'BigInteger,Boolean,Date,Decimal,Duration,Integer,Time,DateTime'.
// @depends
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autoincrement-property
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-json-files
// AutoIncrement in a modify in an app that names no dependency and has the application version of app.json only: a field of a Base
// Application table and the live field of 5445 are found, AL0246 (al-runner issue 11264).
tableextension 55085 "MNC TXU2 Ext 1" extends Customer
{
    fields { modify(Name) { AutoIncrement = true; } }
}

tableextension 55086 "MNC TXU2 Ext 2" extends "Source Code Setup"
{
    fields { modify(Sales) { AutoIncrement = true; } }
}
