// @expect AL0124 | The property '"AutoIncrement"' cannot be used in this context. Verify the property is available for the current object type.
// @expect AL0124 | The property '"AutoIncrement"' cannot be used in this context. Verify the property is available for the current object type.
// @expect AL0926 | The 'keys' section is not valid here.
// @expect AL0124 | The property '"Unique"' cannot be used in this context. Verify the property is available for the current object type.
// @from 29
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-unique-property
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autoincrement-property
// Quoted names before and in a keys section after a var section, and in other table extensions: the AL0124 stand next to the error of
// the section, except in that section, which the compiler skips (al-runner issue 11264).
table 54866 "MNC TXW2 Base"
{
    fields { field(1; Id; Integer) { } field(2; A; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 54866 "MNC TXW2 Ext 1" extends "MNC TXW2 Base"
{
    fields { modify(A) { "AutoIncrement" = true; } }
}

tableextension 54867 "MNC TXW2 Ext 2" extends "MNC TXW2 Base"
{
    fields { field(54867; F54867; Integer) { "AutoIncrement" = true; } }
    var
        I: Integer;
    keys { key(K54867; A) { "Unique" = true; } }
}

tableextension 54868 "MNC TXW2 Ext 3" extends "MNC TXW2 Base"
{
    keys { key(K54868; A) { "Unique" = true; } }
}
