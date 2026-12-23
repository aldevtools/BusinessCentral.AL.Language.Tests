// @expect AL0404 | Property 'Clustered' is not allowed on a table extension.
// @expect AL0404 | Property 'Unique' is not allowed on a table extension.
// @expect AL0404 | Property 'clustered' is not allowed on a table extension.
// @expect AL0404 | Property 'UNIQUE' is not allowed on a table extension.
// @expect AL0404 | Property 'Clustered' is not allowed on a table extension.
// @expect AL0404 | Property 'Unique' is not allowed on a table extension.
// @expect AL0404 | Property 'Unique' is not allowed on a table extension.
// @expect AL0404 | Property 'Unique' is not allowed on a table extension.
// @expect AL0404 | Property 'Unique' is not allowed on a table extension.
// @expect AL0404 | Property 'Unique' is not allowed on a table extension.
// @expect AL0404 | Property 'Unique' is not allowed on a table extension.
// @expect AL0404 | Property 'Unique' is not allowed on a table extension.
// @expect AL0404 | Property 'Unique' is not allowed on a table extension.
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-unique-property
// Clustered and Unique on a key that a table extension adds, in the forms 1491 does not hold (al-runner issue 11264): the value false,
// another letter case, both on one key, a disabled and a Removed key, a key on a field of the base table and on a system field, the
// property twice on one key, and a key added to a temporary table.
table 55413 "MNC TXK Base"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

table 55414 "MNC TXK Temp"
{
    TableType = Temporary;
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 55413 "MNC TXK Ext" extends "MNC TXK Base"
{
    fields
    {
        field(55413; E1; Integer) { }
        field(55414; E2; Integer) { }
        field(55415; E3; Integer) { }
        field(55416; E4; Integer) { }
        field(55417; E5; Integer) { }
        field(55418; E6; Integer) { }
        field(55419; E7; Integer) { }
        field(55420; E8; Integer) { }
    }
    keys
    {
        key(K1; E1) { Clustered = false; }
        key(K2; E2) { Unique = false; }
        key(K3; E3) { clustered = TRUE; }
        key(K4; E4) { UNIQUE = FALSE; }
        key(K5; E5) { Clustered = true; Unique = true; }
        key(K6; E6) { Unique = true; Enabled = false; }
        key(K7; E7) { Unique = true; ObsoleteState = Removed; }
        key(K8; Id, SystemId) { Unique = true; }
        key(K9; SystemModifiedAt) { Unique = true; }
        key(K10; E8) { Unique = true; Unique = false; }
    }
}

tableextension 55414 "MNC TXK Temp Ext" extends "MNC TXK Temp"
{
    fields { field(55413; E1; Integer) { } }
    keys { key(K1; E1) { Unique = true; } }
}
