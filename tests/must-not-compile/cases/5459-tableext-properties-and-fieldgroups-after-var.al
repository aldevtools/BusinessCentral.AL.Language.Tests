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
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-unique-property
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autoincrement-property
// A table extension with its fieldgroups section after a var section, with plain names in it and in a table extension before and after
// it: only the errors of the section, which the compiler reads as variables, no AL0404 and no AL0246 (al-runner issue 11264).
table 54849 "MNC TXV4 Base"
{
    fields { field(1; Id; Integer) { } field(2; A; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 54849 "MNC TXV4 Ext 1" extends "MNC TXV4 Base"
{
    fields { modify(A) { AutoIncrement = true; } }
}

tableextension 54850 "MNC TXV4 Ext 2" extends "MNC TXV4 Base"
{
    fields { field(54850; F54850; Integer) { AutoIncrement = true; } }
    var
        I: Integer;
    fieldgroups { addlast(DropDown; F54850) { } }
}

tableextension 54851 "MNC TXV4 Ext 3" extends "MNC TXV4 Base"
{
    keys { key(K54851; A) { Unique = true; } }
}
