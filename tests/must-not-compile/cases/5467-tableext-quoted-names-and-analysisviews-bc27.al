// @expect AL0124 | The property '"AutoIncrement"' cannot be used in this context
// @expect AL0124 | The property 'analysisviews' cannot be used in this context
// @expect AL0104 | Syntax error, '=' expected
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0198 | Expected one of the application object keywords
// @expect AL0124 | The property '"Unique"' cannot be used in this context
// @until 27
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-unique-property
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autoincrement-property
// Quoted names in table extensions before and after a page with an analysisviews section, which the compiler of BC 27 does not know:
// each quoted name keeps its AL0124 next to the errors of the section (al-runner issue 11264).
table 54876 "MNC TXW5 Base"
{
    fields { field(1; Id; Integer) { } field(2; A; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 54876 "MNC TXW5 Ext 1" extends "MNC TXW5 Base"
{
    fields { modify(A) { "AutoIncrement" = true; } }
}

page 54877 "MNC TXW5 Page"
{
    analysisviews { }
}

tableextension 54878 "MNC TXW5 Ext 3" extends "MNC TXW5 Base"
{
    keys { key(K54878; A) { "Unique" = true; } }
}
