// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-unique-property
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autoincrement-property
// Unique on a key and AutoIncrement on a field that a table extension adds, with a property of the object after the keys section: the
// compiler reports the property's two errors and no AL0404 (1491 and 1415 have it; al-runner issue 11264).
table 58387 "MNC TXP Base"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 58387 "MNC TXP Ext" extends "MNC TXP Base"
{
    fields { field(55413; E1; Integer) { AutoIncrement = true; } }
    keys { key(K1; E1) { Unique = true; } }
    Description = 'x';
}
