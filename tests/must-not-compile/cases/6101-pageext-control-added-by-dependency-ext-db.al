// @expect AL0797 | Table 'MNC Moved 6101' is moved. Reason: Moved to another app.. Tag: 1.0.
// @depends AL Language XApp C,AL Language XApp B,AL Language XApp A,Base Application,System Application
// A modify block changes a page control that a page extension of fixture C (a dependency) adds; the trigger holds `Database::` of the Moved table.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 58150 "MNC Moved 6101"
{
    ObsoleteState = Moved;
    ObsoleteReason = 'Moved to another app.';
    ObsoleteTag = '1.0';
    MovedTo = '5c6d7e8f-1a2b-4c3d-9e0f-a1b2c3d4e5f8';

    fields
    {
        field(1; "Code"; Code[20]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

pageextension 56991 "MNC PgE 6101" extends "LT BW XB Master Card"
{
    layout
    {
        modify(BwXcMarker)
        {
            trigger OnBeforeValidate()
            var i: Integer; begin i := Database::"MNC Moved 6101"; end;
        }
    }
}
