// @expect AL0653 | Ids are not supported as object reference
// A permission set with the object id instead of the name. Case 2670 pins the same AL0653 for any table; this case stays only as the result the runner cites for a Moved table, and the Moved state does not change it.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 57200 "MNC Moved 5567"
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

permissionset 57201 "MNC PS 5567"
{
    Assignable = true;
    Permissions = tabledata 57200 = R;
}
