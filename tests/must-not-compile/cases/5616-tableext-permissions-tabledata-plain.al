// @expect AL0246 | The property 'Permissions' cannot be customized.
// A table extension holding Permissions that names a table that is not Moved: the property is not valid on a table extension.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 57883 "MNC Plain 5616"
{
    fields
    {
        field(1; "Code"; Code[20]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

table 57884 "MNC Base 5616"
{
    fields
    {
        field(1; Id; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 57885 "MNC Ext 5616" extends "MNC Base 5616"
{
    Permissions = tabledata "MNC Plain 5616" = R;
}
