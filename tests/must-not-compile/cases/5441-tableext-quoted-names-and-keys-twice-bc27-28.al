// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords
// @expect AL0124 | The property '"AutoIncrement"' cannot be used in this context
// @expect AL0124 | The property '"Unique"' cannot be used in this context
// @expect AL0124 | The property '"Unique"' cannot be used in this context
// @until 28
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-unique-property
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autoincrement-property
// As the case with the plain names, with the names in quotes: their AL0124 stand next to the error of the section, except in the second
// keys section, which the compiler skips (al-runner issue 11264).
table 55078 "MNC TXP2 Base"
{
    fields { field(1; Id; Integer) { } field(2; A; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 55078 "MNC TXP2 Ext 1" extends "MNC TXP2 Base"
{
    fields { modify(A) { "AutoIncrement" = true; } }
}

tableextension 55079 "MNC TXP2 Ext 2" extends "MNC TXP2 Base"
{
    keys { key(K1; A) { "Unique" = true; } }
    keys { key(K2; Id) { "Unique" = true; } }
}

tableextension 55080 "MNC TXP2 Ext 3" extends "MNC TXP2 Base"
{
    keys { key(K55080; A) { "Unique" = true; } }
}
