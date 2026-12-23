// @expect AL0404 | Property 'AutoIncrement' is not allowed on a table extension.
// @expect AL0404 | Property 'autoincrement' is not allowed on a table extension.
// @expect AL0404 | Property 'AutoIncrement' is not allowed on a table extension.
// @expect AL0404 | Property 'AutoIncrement' is not allowed on a table extension.
// @expect AL0404 | Property 'AutoIncrement' is not allowed on a table extension.
// @expect AL0404 | Property 'AutoIncrement' is not allowed on a table extension.
// @expect AL0404 | Property 'SqlTimestamp' is not allowed on a table extension.
// @expect AL0404 | Property 'SQLTIMESTAMP' is not allowed on a table extension.
// @expect AL0404 | Property 'SqlTimestamp' is not allowed on a table extension.
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autoincrement-property
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-sqltimestamp-property
// AutoIncrement and SqlTimestamp on a field that a table extension adds, in the forms 1415 and 1498 do not hold (al-runner issue 11264):
// the value false, another letter case, a Text field, a FlowFilter, a Removed field, SqlTimestamp on an Integer field, and a field added
// to a temporary table.
table 55415 "MNC TXF Base"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

table 55416 "MNC TXF Temp"
{
    TableType = Temporary;
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 55415 "MNC TXF Ext" extends "MNC TXF Base"
{
    fields
    {
        field(55413; E1; Integer) { AutoIncrement = false; }
        field(55414; E2; BigInteger) { autoincrement = TRUE; }
        field(55415; E3; Text[10]) { AutoIncrement = true; }
        field(55416; E4; Integer) { AutoIncrement = true; FieldClass = FlowFilter; }
        field(55417; E5; Integer) { AutoIncrement = true; ObsoleteState = Removed; }
        field(55418; E6; BigInteger) { SqlTimestamp = false; }
        field(55419; E7; BigInteger) { SQLTIMESTAMP = TRUE; }
        field(55420; E8; Integer) { SqlTimestamp = true; }
    }
}

tableextension 55416 "MNC TXF Temp Ext" extends "MNC TXF Temp"
{
    fields { field(55413; E1; Integer) { AutoIncrement = true; } }
}
