// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autoincrement-property
// AutoIncrement in a modify, with a property of the object after the fields section: only that property's two errors, no AL0246 (5421 has
// it; al-runner issue 11264).
table 58401 "MNC TXW Base"
{
    fields { field(1; Id; Integer) { } field(2; A; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 58401 "MNC TXW Ext" extends "MNC TXW Base"
{
    fields { modify(A) { AutoIncrement = true; } }
    Description = 'x';
}
