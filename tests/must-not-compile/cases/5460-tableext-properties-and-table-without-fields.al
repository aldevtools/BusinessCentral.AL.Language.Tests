// @expect AL0104 | Syntax error, 'fields' expected
// @expect AL0104 | Syntax error, '{' expected
// @expect AL0104 | Syntax error, '}' expected
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-unique-property
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autoincrement-property
// A table without a fields section between two table extensions with plain names: only the errors of the table, no AL0404 and no AL0246
// (al-runner issue 11264).
table 54852 "MNC TXV5 Base"
{
    fields { field(1; Id; Integer) { } field(2; A; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 54852 "MNC TXV5 Ext 1" extends "MNC TXV5 Base"
{
    fields { modify(A) { AutoIncrement = true; } }
}

table 54853 "MNC TXV5 No Fields"
{
    procedure P()
    begin
    end;
}

tableextension 54854 "MNC TXV5 Ext 3" extends "MNC TXV5 Base"
{
    keys { key(K54854; A) { Unique = true; } }
}
