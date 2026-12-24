// @expect AL0124 | The property '"AutoIncrement"' cannot be used in this context
// @expect AL0104 | Syntax error, 'fields' expected
// @expect AL0104 | Syntax error, '{' expected
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0198 | Expected one of the application object keywords
// @expect AL0124 | The property '"Unique"' cannot be used in this context
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-unique-property
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autoincrement-property
// Quoted names in table extensions before and after a table without a fields section and a page with a property in its layout section:
// each quoted name keeps its AL0124 next to the errors of both (al-runner issue 11264).
table 54872 "MNC TXW4 Base"
{
    fields { field(1; Id; Integer) { } field(2; A; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 54872 "MNC TXW4 Ext 1" extends "MNC TXW4 Base"
{
    fields { modify(A) { "AutoIncrement" = true; } }
}

table 54873 "MNC TXW4 No Fields"
{
    procedure P()
    begin
    end;
}

page 54874 "MNC TXW4 Page"
{
    layout
    {
        Caption = 'x';
        area(Content) { }
    }
}

tableextension 54875 "MNC TXW4 Ext 4" extends "MNC TXW4 Base"
{
    keys { key(K54875; A) { "Unique" = true; } }
}
