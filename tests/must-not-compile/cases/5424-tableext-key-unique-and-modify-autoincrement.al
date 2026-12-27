// @expect AL0404 | Property 'Unique' is not allowed on a table extension.
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-unique-property
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autoincrement-property
// Unique on a key a table extension adds and, in another table extension, AutoIncrement in a modify (al-runner issue 11264): only the
// AL0404 of the key, no AL0246 for the modify (5421 has it alone).
table 58399 "MNC TXU Base"
{
    fields { field(1; Id; Integer) { } field(2; A; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 58399 "MNC TXU Ext Modify" extends "MNC TXU Base"
{
    fields { modify(A) { AutoIncrement = true; } }
}

tableextension 58400 "MNC TXU Ext Key" extends "MNC TXU Base"
{
    keys { key(K1; A) { Unique = true; } }
}
