// @expect AL0797 | Table 'MNC Moved 5577' is moved. Reason: Moved to another app.. Tag: 1.0.
// The EventSubscriber procedure of a Moved table is Pending.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 59998 "MNC Moved 5577"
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

codeunit 57501 "MNC CU 5577"
{
    [Obsolete('r', '1.0')]
    [EventSubscriber(ObjectType::Table, Database::"MNC Moved 5577", OnAfterInsertEvent, '', false, false)]
    local procedure S()
    begin
    end;
}
