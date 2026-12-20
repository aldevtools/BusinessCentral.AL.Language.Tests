// @expect AL0797 | Table 'MNC Moved 5651' is moved. Reason: Moved to another app.. Tag: 1.0.
// A table extension: the OnAfterValidate trigger of a modify of a base field (extended table with ObsoleteState = Pending) holds a Record variable of the Moved table.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 53643 "MNC Moved 5651"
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

table 53644 "MNC Host 5651"
{
    ObsoleteState = Pending;
    ObsoleteReason = 'r'; ObsoleteTag = '1.0';
    fields
    {
        field(1; Id; Integer) { }
        field(2; X; Code[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 53645 "MNC Ext 5651" extends "MNC Host 5651"
{
    fields
    {
        modify(X)
        {
            trigger OnAfterValidate()
            var R: Record "MNC Moved 5651"; begin R.Init(); end;
        }
    }
}
