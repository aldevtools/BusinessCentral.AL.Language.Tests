// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-unique-property
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autoincrement-property
// A table with a property after its keys section (4353), between table extensions with the plain names: only the two errors of that
// property, no AL0404 and no AL0246 before it or after it (al-runner issue 11264).
table 55062 "MNC TXH Base"
{
    fields { field(1; Id; Integer) { } field(2; A; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 55062 "MNC TXH Ext 1" extends "MNC TXH Base"
{
    fields { modify(A) { AutoIncrement = true; } }
}

tableextension 55063 "MNC TXH Ext 2" extends "MNC TXH Base"
{
    keys { key(K55063; A) { Unique = true; } }
}

table 55063 "MNC TXH Prop"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { } }
    Description = 'x';
}

tableextension 55064 "MNC TXH Ext 3" extends "MNC TXH Base"
{
    fields { modify(A) { AutoIncrement = true; } }
}

tableextension 55065 "MNC TXH Ext 4" extends "MNC TXH Base"
{
    keys { key(K55065; A) { Unique = true; } }
}
