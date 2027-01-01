// @expect AL0404 | Property 'Unique' is not allowed on a table extension.
// @expect AL0295 | The field 'Nope' is not found in the target 'MNC TXC Base'
// @expect AL0433 | Field 'Gone' is removed.
// @expect AL0797 | Field 'Away' is moved.
// @expect AL0356 | Cannot modify the Field 'Twice' multiple times.
// @expect AL0356 | Cannot modify the Field 'Twice' multiple times.
// @expect AL0699 | The symbol 'Higher' cannot be referenced in this context.
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autoincrement-property
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-unique-property
// As 5431 with the plain name: the error of each field (5427) and the AL0404 of the added key stand together, no AL0246 (al-runner issue
// 11264).
table 55051 "MNC TXC Base"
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

tableextension 55051 "MNC TXC Ext" extends "MNC TXC Base"
{
    fields
    {
        modify(Nope) { AutoIncrement = true; }
        modify(Gone) { AutoIncrement = true; }
        modify(Away) { AutoIncrement = true; }
        modify(Twice) { AutoIncrement = true; }
        modify(Twice) { AutoIncrement = true; }
        modify(Higher) { AutoIncrement = true; }
    }
    keys { key(K1; Id) { Unique = true; } }
}

tableextension 55052 "MNC TXC Ext Higher" extends "MNC TXC Base"
{
    fields { field(55052; Higher; Integer) { } }
}
