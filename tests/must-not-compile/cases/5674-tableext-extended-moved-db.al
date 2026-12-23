// @expect AL0797 | Table 'MNC Host 5674' is moved. Reason: Moved to another app.. Tag: 1.0.
// A table extension: the OnAfterValidate trigger of a modify of a base field (extended table with ObsoleteState = Moved) holds `Database::` of the Moved table. Only the AL0797 of the host table is reported: the `Database::` site of the Moved table gets no AL0797 (5653 with a Record variable gets both).
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 51594 "MNC Moved 5674"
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

table 51595 "MNC Host 5674"
{
    ObsoleteState = Moved;
    ObsoleteReason = 'Moved to another app.';
    ObsoleteTag = '1.0';
    MovedTo = '5c6d7e8f-1a2b-4c3d-9e0f-a1b2c3d4e5f9';

    fields
    {
        field(1; Id; Integer) { }
        field(2; X; Code[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 51596 "MNC Ext 5674" extends "MNC Host 5674"
{
    fields
    {
        modify(X)
        {
            trigger OnAfterValidate()
            begin Message(Format(Database::"MNC Moved 5674")); end;
        }
    }
}
