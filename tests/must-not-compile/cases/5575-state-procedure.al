// @expect AL0797 | Table 'MNC Moved 5575' is moved. Reason: Moved to another app.. Tag: 1.0.
// The procedure that holds the Record variable is Pending (the [Obsolete] attribute; Removed is not a state of the attribute).
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 57440 "MNC Moved 5575"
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

codeunit 57441 "MNC CU 5575"
{
    [Obsolete('r', '1.0')]
    procedure P()
    var
        R: Record "MNC Moved 5575";
    begin
        R.Init();
    end;
}
