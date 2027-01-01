// @expect AL0124 | The property 'Permissions' cannot be used in this context
// A report extension holding Permissions that names a Moved table: the property is not valid on a report extension. No AL0797 is reported for the Moved table, so the result equals that of a table that is not Moved.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 57878 "MNC Moved 5614"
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

report 57879 "MNC Base Report 5614"
{
    dataset { }
}

reportextension 57880 "MNC Ext 5614" extends "MNC Base Report 5614"
{
    Permissions = tabledata "MNC Moved 5614" = R;
}
