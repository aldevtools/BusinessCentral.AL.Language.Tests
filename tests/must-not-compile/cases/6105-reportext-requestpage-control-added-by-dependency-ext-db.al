// @expect AL0797 | Table 'MNC Moved 6105' is moved. Reason: Moved to another app.. Tag: 1.0.
// @depends AL Language XApp B,AL Language XApp A,Base Application,System Application
// A modify block changes a request page control that a report extension of fixture B (a dependency) adds; the trigger holds `Database::` of the Moved table.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 58154 "MNC Moved 6105"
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

reportextension 55361 "MNC RpE 6105" extends "LT Y64 XA Report"
{
    requestpage
    {
        layout
        {
            modify(MyFieldB)
            {
                trigger OnBeforeValidate()
                var i: Integer; begin i := Database::"MNC Moved 6105"; end;
            }
        }
    }
}
