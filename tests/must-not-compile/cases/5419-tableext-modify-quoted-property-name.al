// @expect AL0124 | The property '"AutoIncrement"' cannot be used in this context
// @expect AL0124 | The property '"SqlTimestamp"' cannot be used in this context
// @expect AL0124 | The property '"autoincrement"' cannot be used in this context
// @expect AL0124 | The property '"SqlTimestamp"' cannot be used in this context
// @expect AL0124 | The property '"AutoIncrement"' cannot be used in this context
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autoincrement-property
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-sqltimestamp-property
// AutoIncrement and SqlTimestamp with the name in quotes, in a modify of a base table field (al-runner issue 11264): AL0124 with the
// quotes in the name, not the AL0246 of the plain name (5421). In any letter case, for false, and for a field the base table lacks.
table 58390 "MNC TXR Base"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; A; Integer) { }
        field(3; B; BigInteger) { }
        field(4; C; Integer) { }
        field(5; D; BigInteger) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 58390 "MNC TXR Ext" extends "MNC TXR Base"
{
    fields
    {
        modify(A) { "AutoIncrement" = true; }
        modify(B) { "SqlTimestamp" = true; }
        modify(C) { "autoincrement" = false; }
        modify(D) { "SqlTimestamp" = false; }
        modify(Nope) { "AutoIncrement" = true; }
    }
}
