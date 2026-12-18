// @expect AL0797 | Table 'MNC Moved 5556' is moved. Reason: Moved to another app.. Tag: 1.0.
// Database::Ns."Moved table" in an EventSubscriber attribute is refused as in an expression.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
namespace MNCMovedNs;

table 56870 "MNC Moved 5556"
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

codeunit 56871 "MNC CU 5556"
{
    [EventSubscriber(ObjectType::Table, Database::MNCMovedNs."MNC Moved 5556", OnAfterInsertEvent, '', false, false)]
    local procedure S()
    begin
    end;
}
