// @expect AL0404 | Property 'Unique' is not allowed on a table extension.
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-unique-property
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autoincrement-property
// AL0404 in one table extension, between two whose modify is AL0246 on its own (5421): only the AL0404 (al-runner issue 11264; 5424 has
// the modify before it only).
table 55059 "MNC TXG Base"
{
    fields { field(1; Id; Integer) { } field(2; A; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 55059 "MNC TXG Ext 1" extends "MNC TXG Base"
{
    fields { modify(A) { AutoIncrement = true; } }
}

tableextension 55060 "MNC TXG Ext 2" extends "MNC TXG Base"
{
    keys { key(K55060; A) { Unique = true; } }
}

tableextension 55061 "MNC TXG Ext 3" extends "MNC TXG Base"
{
    fields { modify(A) { AutoIncrement = true; } }
}
