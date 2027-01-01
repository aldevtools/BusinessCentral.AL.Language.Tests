// @expect AL0220 | Syntax error, boolean literal expected
// @expect AL0220 | Syntax error, boolean literal expected
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autoincrement-property
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-sqltimestamp-property
// AutoIncrement and SqlTimestamp in a modify, set to a value that is no boolean literal: AL0220 and no AL0246 (al-runner issue 11264).
table 58402 "MNC TXX Base"
{
    fields { field(1; Id; Integer) { } field(2; A; Integer) { } field(3; B; BigInteger) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 58402 "MNC TXX Ext" extends "MNC TXX Base"
{
    fields
    {
        modify(A) { AutoIncrement = 1; }
        modify(B) { SqlTimestamp = 'true'; }
    }
}
