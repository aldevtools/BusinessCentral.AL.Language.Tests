// @expect AL0124 | The property '"Unique"' cannot be used in this context
// @expect AL0124 | The property '"AutoIncrement"' cannot be used in this context
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-unique-property
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autoincrement-property
// A quoted property name next to plain ones (al-runner issue 11264): the AL0124 of the quoted names are the only errors, with no AL0404
// for the plain Clustered and AutoIncrement (1491, 1415) and no AL0246 for the plain SqlTimestamp in a modify (5421), in the same table
// extension or in another. The second table extension's base table does not exist: no AL0247 either.
table 58391 "MNC TXS Base"
{
    fields { field(1; Id; Integer) { } field(2; B; BigInteger) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 58391 "MNC TXS Ext" extends "MNC TXS Base"
{
    fields
    {
        field(58391; E1; Integer) { AutoIncrement = true; }
        modify(B) { SqlTimestamp = true; }
    }
    keys { key(K1; E1) { "Unique" = true; Clustered = true; } }
}

tableextension 58392 "MNC TXS Ext Nope" extends "MNC TXS Nope"
{
    fields { field(58391; E1; Integer) { "AutoIncrement" = true; } }
}

tableextension 58393 "MNC TXS Ext Plain" extends "MNC TXS Base"
{
    fields { field(58393; E3; Integer) { AutoIncrement = true; } }
}
