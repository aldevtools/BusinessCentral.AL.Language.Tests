// @expect AL0124 | The property '"AutoIncrement"' cannot be used in this context
// @expect AL0124 | The property '"AutoIncrement"' cannot be used in this context
// @expect AL0124 | The property '"AutoIncrement"' cannot be used in this context
// @expect AL0124 | The property '"AutoIncrement"' cannot be used in this context
// @expect AL0124 | The property '"AutoIncrement"' cannot be used in this context
// @expect AL0124 | The property '"AutoIncrement"' cannot be used in this context
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autoincrement-property
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-unique-property
// AutoIncrement with its name in quotes, in a modify of each field that 5427 has (unknown, Removed, Moved, modified twice, added by a
// higher table extension), and a plain Unique on an added key (al-runner issue 11264): only the AL0124 at each quoted name, no error of
// the field and no AL0404.
table 55049 "MNC TXB Base"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Gone; Integer) { ObsoleteState = Removed; }
        field(3; Away; Integer) { ObsoleteState = Moved; MovedTo = '22222222-2222-2222-2222-222222222222'; }
        field(4; Twice; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 55049 "MNC TXB Ext" extends "MNC TXB Base"
{
    fields
    {
        modify(Nope) { "AutoIncrement" = true; }
        modify(Gone) { "AutoIncrement" = true; }
        modify(Away) { "AutoIncrement" = true; }
        modify(Twice) { "AutoIncrement" = true; }
        modify(Twice) { "AutoIncrement" = true; }
        modify(Higher) { "AutoIncrement" = true; }
    }
    keys { key(K1; Id) { Unique = true; } }
}

tableextension 55050 "MNC TXB Ext Higher" extends "MNC TXB Base"
{
    fields { field(55050; Higher; Integer) { } }
}
