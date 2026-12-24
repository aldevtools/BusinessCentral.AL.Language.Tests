// @expect AL0124 | The property '"AutoIncrement"' cannot be used in this context
// @expect AL0124 | The property '"AutoIncrement"' cannot be used in this context
// @expect AL0519 | 'fieldgroups' is not valid value in this context.
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0198 | Expected one of the application object keywords
// @expect AL0124 | The property '"Unique"' cannot be used in this context
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-unique-property
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autoincrement-property
// Quoted names before a fieldgroups section after a var section, and in other table extensions: each quoted name keeps its AL0124 next
// to the errors of the section, which the compiler reads as variables (al-runner issue 11264).
table 54879 "MNC TXW6 Base"
{
    fields { field(1; Id; Integer) { } field(2; A; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 54879 "MNC TXW6 Ext 1" extends "MNC TXW6 Base"
{
    fields { modify(A) { "AutoIncrement" = true; } }
}

tableextension 54880 "MNC TXW6 Ext 2" extends "MNC TXW6 Base"
{
    fields { field(54880; F54880; Integer) { "AutoIncrement" = true; } }
    var
        I: Integer;
    fieldgroups { addlast(DropDown; F54880) { } }
}

tableextension 54881 "MNC TXW6 Ext 3" extends "MNC TXW6 Base"
{
    keys { key(K54881; A) { "Unique" = true; } }
}
