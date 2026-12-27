// @expect AL0246 | The property 'AutoIncrement' cannot be customized.
// @expect AL0844 | The property 'AutoIncrement' can only be used if the field's type is one of these values: 'BigInteger,Boolean,Date,Decimal,Duration,Integer,Time,DateTime'.
// @depends Base Application
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autoincrement-property
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-json-files
// AutoIncrement in a modify of a field that Business Foundation's table extension declares as Moved and Base Application's as a live
// field, both visible: AL0246 as for the live field, no AL0797 (al-runner issue 11264).
tableextension 55084 "MNC TXT2 Ext" extends "Source Code Setup"
{
    fields { modify(Sales) { AutoIncrement = true; } }
}
