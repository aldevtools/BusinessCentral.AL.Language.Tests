// @expect AL0797 | Table 'MNC Moved 5762' is moved. Reason: Moved to another app.. Tag: 1.0.
// @depends AL Language XApp A,Base Application,System Application
// A table extension modifies a field that a table extension of fixture A (a dependency) adds; the trigger holds a Record variable of the Moved table.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 58147 "MNC Moved 5762"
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

tableextension 57934 "MNC TeB 5762" extends "XA XOV DS"
{
    fields
    {
        modify("XA XOV E1")
        {
            trigger OnAfterValidate()
            var R: Record "MNC Moved 5762"; begin R.Init(); end;
        }
    }
}
