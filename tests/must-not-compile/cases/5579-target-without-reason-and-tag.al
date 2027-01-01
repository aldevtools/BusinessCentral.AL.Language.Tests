// @expect AL0797 | Table 'MNC Moved 5579' is moved.
// The Moved table has no ObsoleteReason and no ObsoleteTag: the same AL0797 with a shorter text.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 57560 "MNC Moved 5579"
{
    ObsoleteState = Moved;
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

codeunit 57561 "MNC CU 5579"
{
    procedure P()
    var
        R: Record "MNC Moved 5579";
    begin
        R.Init();
    end;
}
