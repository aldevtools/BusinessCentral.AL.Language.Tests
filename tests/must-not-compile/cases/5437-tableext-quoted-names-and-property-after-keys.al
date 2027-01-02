// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords
// @expect AL0124 | The property '"Unique"' cannot be used in this context
// @expect AL0124 | The property '"Unique"' cannot be used in this context
// @expect AL0124 | The property '"AutoIncrement"' cannot be used in this context
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-unique-property
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autoincrement-property
// As 5436 with the names in quotes, and a table extension with a property after its own keys section: the AL0124 of each quoted name stands
// next to the errors of the property, except for a name the compiler skips after the property (al-runner issue 11264).
table 55066 "MNC TXJ Base"
{
    fields { field(1; Id; Integer) { } field(2; A; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 55066 "MNC TXJ Ext 1" extends "MNC TXJ Base"
{
    keys { key(K55066; A) { "Unique" = true; } }
}

tableextension 55067 "MNC TXJ Ext 2" extends "MNC TXJ Base"
{
    keys { key(K2; A) { "Unique" = true; } }
    Description = 'x';
    fieldgroups { addlast(DropDown; A) { "Unique" = true; } }
}

tableextension 55068 "MNC TXJ Ext 3" extends "MNC TXJ Base"
{
    fields { modify(A) { "AutoIncrement" = true; } }
}
