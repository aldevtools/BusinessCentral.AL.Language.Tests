// @expect AL0124 | The property 'analysisviews' cannot be used in this context
// @expect AL0104 | Syntax error, '=' expected
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0198 | Expected one of the application object keywords
// @until 27
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-unique-property
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autoincrement-property
// A page with an analysisviews section, which the compiler of BC 27 does not know, between two table extensions with plain names: only
// the errors of the section, no AL0404 and no AL0246 (al-runner issue 11264).
table 54858 "MNC TXV7 Base"
{
    fields { field(1; Id; Integer) { } field(2; A; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 54858 "MNC TXV7 Ext 1" extends "MNC TXV7 Base"
{
    fields { modify(A) { AutoIncrement = true; } }
}

page 54859 "MNC TXV7 Page"
{
    analysisviews { }
}

tableextension 54860 "MNC TXV7 Ext 3" extends "MNC TXV7 Base"
{
    keys { key(K54860; A) { Unique = true; } }
}
