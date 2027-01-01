// @expect AL0247 | The target Table 'MNC TXZ Nope' for the extension object is not found
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-unique-property
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autoincrement-property
// The properties on a key, an added field and a modify of a table extension whose base table does not exist: only the AL0247 of the base
// table, no AL0404 (1491, 1415) and no AL0246 (5421; al-runner issue 11264).
tableextension 58405 "MNC TXZ Ext" extends "MNC TXZ Nope"
{
    fields
    {
        field(58405; E1; Integer) { AutoIncrement = true; }
        modify(A) { AutoIncrement = true; }
    }
    keys { key(K1; E1) { Unique = true; } }
}
