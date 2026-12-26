// @expect AL0797 | Table 'MNC Moved 6106' is moved. Reason: Moved to another app.. Tag: 1.0.
// @depends AL Language XApp B,AL Language XApp A,Base Application,System Application
// A modify block changes a report data item that a report extension of fixture B (a dependency) adds; the trigger holds a Record variable of the Moved table.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 58155 "MNC Moved 6106"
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

reportextension 55362 "MNC RpE 6106" extends "RPT Dependency Base"
{
    dataset
    {
        modify(AddedRow)
        {
            trigger OnAfterAfterGetRecord()
            var R: Record "MNC Moved 6106"; begin R.Init(); end;
        }
    }
}
