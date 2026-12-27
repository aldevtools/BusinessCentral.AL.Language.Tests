// @expect AL0797 | Table 'MNC Moved 5758' is moved. Reason: Moved to another app.. Tag: 1.0.
// An extension adds a table field (state none) and a second extension of the same object, in the same app, modifies it; the trigger of the modify holds `Database::` of the Moved table.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 58139 "MNC Moved 5758"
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
table 58140 "MNC Host 5758"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; X; Code[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 57926 "MNC TeA 5758" extends "MNC Host 5758"
{
    fields { field(58100; Added; Integer) { } }
}

tableextension 57927 "MNC TeB 5758" extends "MNC Host 5758"
{
    fields
    {
        modify(Added)
        {
            trigger OnAfterValidate()
            var i: Integer; begin i := Database::"MNC Moved 5758"; end;
        }
    }
}
