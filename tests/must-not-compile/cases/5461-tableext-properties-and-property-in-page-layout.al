// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-unique-property
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autoincrement-property
// A page with a property in its layout section between two table extensions with plain names: only the errors of the property, no
// AL0404 and no AL0246 (al-runner issue 11264).
table 54855 "MNC TXV6 Base"
{
    fields { field(1; Id; Integer) { } field(2; A; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 54855 "MNC TXV6 Ext 1" extends "MNC TXV6 Base"
{
    fields { modify(A) { AutoIncrement = true; } }
}

page 54856 "MNC TXV6 Page"
{
    layout
    {
        Caption = 'x';
        area(Content) { }
    }
}

tableextension 54857 "MNC TXV6 Ext 3" extends "MNC TXV6 Base"
{
    keys { key(K54857; A) { Unique = true; } }
}
