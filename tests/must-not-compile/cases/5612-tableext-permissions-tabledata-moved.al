// @expect AL0246 | The property 'Permissions' cannot be customized.
// A table extension holding Permissions that names a Moved table: the property is not valid on a table extension. No AL0797 is reported for the Moved table, so the result equals that of a table that is not Moved.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 57872 "MNC Moved 5612"
{
    ObsoleteState = Moved;
    ObsoleteReason = 'Moved to another app.';
    ObsoleteTag = '1.0';
    MovedTo = '5c6d7e8f-1a2b-4c3d-9e0f-a1b2c3d4e5f8';

    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; Amt; Decimal) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

table 57873 "MNC Base 5612"
{
    fields
    {
        field(1; Id; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 57874 "MNC Ext 5612" extends "MNC Base 5612"
{
    Permissions = tabledata "MNC Moved 5612" = R;
}
