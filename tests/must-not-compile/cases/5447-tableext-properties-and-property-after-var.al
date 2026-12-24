// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ';' expected
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-unique-property
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autoincrement-property
// A table extension with a property after a var section, with plain names in it and in a table extension before and after it: only the
// errors of the property, no AL0404 and no AL0246 (al-runner issue 11264).
table 54840 "MNC TXV1 Base"
{
    fields { field(1; Id; Integer) { } field(2; A; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 54840 "MNC TXV1 Ext 1" extends "MNC TXV1 Base"
{
    fields { modify(A) { AutoIncrement = true; } }
}

tableextension 54841 "MNC TXV1 Ext 2" extends "MNC TXV1 Base"
{
    fields { field(54841; F54841; Integer) { AutoIncrement = true; } }
    var
        I: Integer;
    Description = 'x';
}

tableextension 54842 "MNC TXV1 Ext 3" extends "MNC TXV1 Base"
{
    keys { key(K54842; A) { Unique = true; } }
}
