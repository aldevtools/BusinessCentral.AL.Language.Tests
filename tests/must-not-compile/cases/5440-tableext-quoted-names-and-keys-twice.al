// @expect AL0926 | The 'keys' section is not valid here.
// @expect AL0124 | The property '"AutoIncrement"' cannot be used in this context
// @expect AL0124 | The property '"Unique"' cannot be used in this context
// @expect AL0124 | The property '"Unique"' cannot be used in this context
// @from 29
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-unique-property
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autoincrement-property
// As the case with the plain names, with the names in quotes: their AL0124 stand next to the error of the section, except in the second
// keys section, which the compiler skips (al-runner issue 11264).
table 55075 "MNC TXO2 Base"
{
    fields { field(1; Id; Integer) { } field(2; A; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 55075 "MNC TXO2 Ext 1" extends "MNC TXO2 Base"
{
    fields { modify(A) { "AutoIncrement" = true; } }
}

tableextension 55076 "MNC TXO2 Ext 2" extends "MNC TXO2 Base"
{
    keys { key(K1; A) { "Unique" = true; } }
    keys { key(K2; Id) { "Unique" = true; } }
}

tableextension 55077 "MNC TXO2 Ext 3" extends "MNC TXO2 Base"
{
    keys { key(K55077; A) { "Unique" = true; } }
}
