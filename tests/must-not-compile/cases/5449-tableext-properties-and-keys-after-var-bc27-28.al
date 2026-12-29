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
// @until 28
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-unique-property
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autoincrement-property
// A table extension with its keys section after a var section, with plain names in it and in a table extension before and after it:
// only the errors of the section, which the compiler reads as variables, no AL0404 and no AL0246 (al-runner issue 11264).
table 54846 "MNC TXV3 Base"
{
    fields { field(1; Id; Integer) { } field(2; A; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 54846 "MNC TXV3 Ext 1" extends "MNC TXV3 Base"
{
    fields { modify(A) { AutoIncrement = true; } }
}

tableextension 54847 "MNC TXV3 Ext 2" extends "MNC TXV3 Base"
{
    fields { field(54847; F54847; Integer) { AutoIncrement = true; } }
    var
        I: Integer;
    keys { key(K54847; A) { Unique = true; } }
}

tableextension 54848 "MNC TXV3 Ext 3" extends "MNC TXV3 Base"
{
    keys { key(K54848; A) { Unique = true; } }
}
