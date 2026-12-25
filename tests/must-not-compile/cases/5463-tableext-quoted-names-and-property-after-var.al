// @expect AL0124 | The property '"AutoIncrement"' cannot be used in this context
// @expect AL0124 | The property '"AutoIncrement"' cannot be used in this context
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0124 | The property '"AutoIncrement"' cannot be used in this context
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0124 | The property '"AutoIncrement"' cannot be used in this context
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0104 | Syntax error, ':' expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0124 | The property '"Unique"' cannot be used in this context
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-unique-property
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autoincrement-property
// Quoted names before a var section with a property after it, a literal, a name or a text with Locked, and in other table extensions:
// each quoted name keeps its AL0124 next to the errors of the properties (al-runner issue 11264).
table 54861 "MNC TXW1 Base"
{
    fields { field(1; Id; Integer) { } field(2; A; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 54861 "MNC TXW1 Ext 1" extends "MNC TXW1 Base"
{
    fields { modify(A) { "AutoIncrement" = true; } }
}

tableextension 54862 "MNC TXW1 Ext 2" extends "MNC TXW1 Base"
{
    fields { field(54862; F54862; Integer) { "AutoIncrement" = true; } }
    var
        I: Integer;
    Description = 'x';
}

tableextension 54863 "MNC TXW1 Ext 3" extends "MNC TXW1 Base"
{
    fields { field(54863; F54863; Integer) { "AutoIncrement" = true; } }
    var
        I: Integer;
    LookupPageId = Foo;
}

tableextension 54864 "MNC TXW1 Ext 4" extends "MNC TXW1 Base"
{
    fields { field(54864; F54864; Integer) { "AutoIncrement" = true; } }
    var
        I: Integer;
    Caption = 'x', Locked = true;
}

tableextension 54865 "MNC TXW1 Ext 5" extends "MNC TXW1 Base"
{
    keys { key(K54865; A) { "Unique" = true; } }
}
