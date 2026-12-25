// @expect AL0926 | The 'keys' section is not valid here.
// @from 29
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-unique-property
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autoincrement-property
// A table extension with its keys section after a var section, with plain names in it and in a table extension before and after it:
// only the error of the section, no AL0404 and no AL0246 (al-runner issue 11264).
table 54843 "MNC TXV2 Base"
{
    fields { field(1; Id; Integer) { } field(2; A; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 54843 "MNC TXV2 Ext 1" extends "MNC TXV2 Base"
{
    fields { modify(A) { AutoIncrement = true; } }
}

tableextension 54844 "MNC TXV2 Ext 2" extends "MNC TXV2 Base"
{
    fields { field(54844; F54844; Integer) { AutoIncrement = true; } }
    var
        I: Integer;
    keys { key(K54844; A) { Unique = true; } }
}

tableextension 54845 "MNC TXV2 Ext 3" extends "MNC TXV2 Base"
{
    keys { key(K54845; A) { Unique = true; } }
}
