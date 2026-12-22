// @expect AL0104 | Syntax error, 'tabledata' expected
// A codeunit Permissions property with a `table` entry (not `tabledata`) that names a Moved table. No AL0797 is reported for the Moved table, so the result equals that of a table that is not Moved.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 57881 "MNC Moved 5615"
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

codeunit 58248 "MNC CU 5615"
{
    Permissions = table "MNC Moved 5615" = X;

    procedure P()
    begin
    end;
}
