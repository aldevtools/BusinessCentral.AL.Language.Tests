// @expect AL0797 | Table 'MNC Moved 5681' is moved. Reason: Moved to another app.. Tag: 1.0.
// @expect AL0797 | Table 'MNC Moved 5681' is moved. Reason: Moved to another app.. Tag: 1.0.
// A table extension modify block of a base field holds every trigger the block allows (OnBeforeValidate, OnAfterValidate), each with a Record variable of the Moved table.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 51621 "MNC Moved 5681"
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

table 51622 "MNC Host 5681"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; X; Code[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 51623 "MNC Ext 5681" extends "MNC Host 5681"
{
    fields
    {
        modify(X)
        {
            trigger OnBeforeValidate()
            var R: Record "MNC Moved 5681"; begin R.Init(); end;
            trigger OnAfterValidate()
            var R: Record "MNC Moved 5681"; begin R.Init(); end;
        }
    }
}
