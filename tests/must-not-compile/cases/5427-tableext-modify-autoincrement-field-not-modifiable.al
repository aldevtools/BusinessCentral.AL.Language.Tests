// @expect AL0295 | The field 'Nope' is not found in the target 'MNC TXY Base'
// @expect AL0433 | Field 'Gone' is removed.
// @expect AL0797 | Field 'Away' is moved.
// @expect AL0356 | Cannot modify the Field 'Twice' multiple times.
// @expect AL0356 | Cannot modify the Field 'Twice' multiple times.
// @expect AL0699 | The symbol 'Higher' cannot be referenced in this context.
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autoincrement-property
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// AutoIncrement in a modify that alc refuses for its field (al-runner issue 11264): a field the base table lacks, a Removed and a Moved
// one, one modified twice, and one that a table extension with a higher id adds. The error of the field, no AL0246 (5421 has it).
table 58403 "MNC TXY Base"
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

tableextension 58403 "MNC TXY Ext" extends "MNC TXY Base"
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
}

tableextension 58404 "MNC TXY Ext Higher" extends "MNC TXY Base"
{
    fields { field(58404; Higher; Integer) { } }
}
