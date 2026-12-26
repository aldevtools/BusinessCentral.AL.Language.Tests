// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords
// @until 28
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-unique-property
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autoincrement-property
// A table extension with its keys section twice (4296), between two others, each with a plain name: only the error of the section, no
// AL0404 and no AL0246 in any of the three (al-runner issue 11264).
table 55072 "MNC TXL Base"
{
    fields { field(1; Id; Integer) { } field(2; A; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 55072 "MNC TXL Ext 1" extends "MNC TXL Base"
{
    fields { modify(A) { AutoIncrement = true; } }
}

tableextension 55073 "MNC TXL Ext 2" extends "MNC TXL Base"
{
    keys { key(K1; A) { Unique = true; } }
    keys { key(K2; Id) { Unique = true; } }
}

tableextension 55074 "MNC TXL Ext 3" extends "MNC TXL Base"
{
    keys { key(K55074; A) { Unique = true; } }
}
