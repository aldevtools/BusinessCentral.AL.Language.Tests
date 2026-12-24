// @expect AL0124 | The property '"Clustered"' cannot be used in this context
// @expect AL0124 | The property '"Unique"' cannot be used in this context
// @expect AL0124 | The property '"unique"' cannot be used in this context
// @expect AL0124 | The property '"Unique"' cannot be used in this context
// @expect AL0124 | The property '"AutoIncrement"' cannot be used in this context
// @expect AL0124 | The property '"SqlTimestamp"' cannot be used in this context
// @expect AL0124 | The property '"AUTOINCREMENT"' cannot be used in this context
// @expect AL0124 | The property '"SqlTimestamp"' cannot be used in this context
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-unique-property
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autoincrement-property
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-sqltimestamp-property
// Clustered, Unique, AutoIncrement and SqlTimestamp with the name in quotes, on a key and a field that a table extension adds (al-runner
// issue 11264): AL0124 with the quotes in the name, not the AL0404 of the plain name (1491, 1415, 1498). In any letter case, for false,
// and for a value that is no boolean literal, which has no AL0220 (5417 has it for the plain name).
table 58389 "MNC TXQ Base"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 58389 "MNC TXQ Ext" extends "MNC TXQ Base"
{
    fields
    {
        field(58389; E1; Integer) { "AutoIncrement" = true; }
        field(58390; E2; BigInteger) { "SqlTimestamp" = true; }
        field(58391; E3; Integer) { "AUTOINCREMENT" = false; }
        field(58392; E4; BigInteger) { "SqlTimestamp" = 1; }
    }
    keys
    {
        key(K1; E1) { "Clustered" = true; }
        key(K2; E2) { "Unique" = true; }
        key(K3; E3) { "unique" = false; }
        key(K4; E4) { "Unique" = 1; }
    }
}
