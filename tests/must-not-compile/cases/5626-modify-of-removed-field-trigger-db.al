// @expect AL0433 | Field 'X' is removed. Reason: r. Tag: 1.0.
// The OnAfterValidate trigger of a modify block for a base field with ObsoleteState = Removed holds `Database::` of the Moved table.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 57909 "MNC Moved 5626"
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

table 57910 "MNC Host 5626"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; X; Code[20]) { ObsoleteState = Removed; ObsoleteReason = 'r'; ObsoleteTag = '1.0'; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 57911 "MNC Ext 5626" extends "MNC Host 5626"
{
    fields
    {
        modify(X)
        {
            trigger OnAfterValidate()
            begin Message(Format(Database::"MNC Moved 5626")); end;
        }
    }
}
