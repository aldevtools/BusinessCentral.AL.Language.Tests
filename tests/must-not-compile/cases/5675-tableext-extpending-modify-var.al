// @expect AL0246 | The property 'ObsoleteReason' cannot be customized.
// @expect AL0246 | The property 'ObsoleteState' cannot be customized.
// @expect AL0246 | The property 'ObsoleteTag' cannot be customized.
// A table extension: the OnAfterValidate trigger of a modify of a base field (extended table with no ObsoleteState) holds a Record variable of the Moved table. The case name says extpending, but the extended table has no ObsoleteState (the shape extended table Pending is 5651 and 5672); the ObsoleteState = Pending is set on the table extension itself, which gives the three AL0246; no AL0797 is reported for the Record variable site.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 51597 "MNC Moved 5675"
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

table 51598 "MNC Host 5675"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; X; Code[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 51599 "MNC Ext 5675" extends "MNC Host 5675"
{
    ObsoleteState = Pending; ObsoleteReason = 'r'; ObsoleteTag = '1.0';
    fields
    {
        modify(X)
        {
            trigger OnAfterValidate()
            var R: Record "MNC Moved 5675"; begin R.Init(); end;
        }
    }
}
