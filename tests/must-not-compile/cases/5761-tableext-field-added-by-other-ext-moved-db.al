// @expect AL0797 | Field 'Added' is moved. Reason: r. Tag: 1.0.
// An extension adds a table field (state moved) and a second extension of the same object, in the same app, modifies it; the trigger of the modify holds `Database::` of the Moved table. The only AL0797 is the one of the field 'Added'; none appears for the Moved table (the Record variable twin 5745 gets both).
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 58145 "MNC Moved 5761"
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
table 58146 "MNC Host 5761"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; X; Code[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 57932 "MNC TeA 5761" extends "MNC Host 5761"
{
    fields { field(58100; Added; Integer) { ObsoleteState = Moved; ObsoleteReason = 'r'; ObsoleteTag = '1.0'; MovedTo = '5c6d7e8f-1a2b-4c3d-9e0f-a1b2c3d4e5f8'; } }
}

tableextension 57933 "MNC TeB 5761" extends "MNC Host 5761"
{
    fields
    {
        modify(Added)
        {
            trigger OnAfterValidate()
            var i: Integer; begin i := Database::"MNC Moved 5761"; end;
        }
    }
}
