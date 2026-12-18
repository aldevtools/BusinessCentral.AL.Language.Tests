// @expect AL0797 | Table 'MNC Moved 5562' is moved. Reason: Moved to another app.. Tag: 1.0.
// A codeunit Permissions property names tabledata of the Moved table by its object id.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 57050 "MNC Moved 5562"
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

codeunit 57051 "MNC CU 5562"
{
    Permissions = tabledata 57050 = R;

    procedure P()
    begin
    end;
}
