// @expect AL0124 | The property '"AutoIncrement"' cannot be used in this context
// @expect AL0124 | The property '"AutoIncrement"' cannot be used in this context
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0198 | Expected one of the application object keywords
// @expect AL0124 | The property '"Unique"' cannot be used in this context
// @until 28
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-unique-property
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autoincrement-property
// Quoted names before and in a keys section after a var section, and in other table extensions: the AL0124 stand next to the errors of
// the section, except in that section, which the compiler reads as variables (al-runner issue 11264).
table 54869 "MNC TXW3 Base"
{
    fields { field(1; Id; Integer) { } field(2; A; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 54869 "MNC TXW3 Ext 1" extends "MNC TXW3 Base"
{
    fields { modify(A) { "AutoIncrement" = true; } }
}

tableextension 54870 "MNC TXW3 Ext 2" extends "MNC TXW3 Base"
{
    fields { field(54870; F54870; Integer) { "AutoIncrement" = true; } }
    var
        I: Integer;
    keys { key(K54870; A) { "Unique" = true; } }
}

tableextension 54871 "MNC TXW3 Ext 3" extends "MNC TXW3 Base"
{
    keys { key(K54871; A) { "Unique" = true; } }
}
