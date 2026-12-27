// @expect AL0797 | Table 'MNC Moved 5743' is moved. Reason: Moved to another app.. Tag: 1.0.
// An extension adds a table field (state pending) and a second extension of the same object, in the same app, modifies it; the trigger of the modify holds a Record variable of the Moved table.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 58109 "MNC Moved 5743"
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
table 58110 "MNC Host 5743"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; X; Code[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 57920 "MNC TeA 5743" extends "MNC Host 5743"
{
    fields { field(58100; Added; Integer) { ObsoleteState = Pending; ObsoleteReason = 'r'; ObsoleteTag = '1.0'; } }
}

tableextension 57921 "MNC TeB 5743" extends "MNC Host 5743"
{
    fields
    {
        modify(Added)
        {
            trigger OnAfterValidate()
            var R: Record "MNC Moved 5743"; begin R.Init(); end;
        }
    }
}
