// @expect AL0220 | Syntax error, boolean literal expected
// @expect AL0220 | Syntax error, boolean literal expected
// @expect AL0220 | Syntax error, boolean literal expected
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-unique-property
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autoincrement-property
// Unique on a key and AutoIncrement on a field that a table extension adds, set to a value that is no boolean literal: AL0220 and no
// AL0404 (al-runner issue 11264).
table 58388 "MNC TXV Base"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 58388 "MNC TXV Ext" extends "MNC TXV Base"
{
    fields { field(55413; E1; Integer) { AutoIncrement = 1; } }
    keys
    {
        key(K1; E1) { Unique = 1; }
        key(K2; Id) { Unique = 'true'; }
    }
}
