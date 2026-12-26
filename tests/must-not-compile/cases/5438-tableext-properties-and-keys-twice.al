// @expect AL0926 | The 'keys' section is not valid here.
// @from 29
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-unique-property
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autoincrement-property
// A table extension with its keys section twice (4296), between two others, each with a plain name: only the error of the section, no
// AL0404 and no AL0246 in any of the three (al-runner issue 11264).
table 55069 "MNC TXK2 Base"
{
    fields { field(1; Id; Integer) { } field(2; A; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 55069 "MNC TXK2 Ext 1" extends "MNC TXK2 Base"
{
    fields { modify(A) { AutoIncrement = true; } }
}

tableextension 55070 "MNC TXK2 Ext 2" extends "MNC TXK2 Base"
{
    keys { key(K1; A) { Unique = true; } }
    keys { key(K2; Id) { Unique = true; } }
}

tableextension 55071 "MNC TXK2 Ext 3" extends "MNC TXK2 Base"
{
    keys { key(K55071; A) { Unique = true; } }
}
