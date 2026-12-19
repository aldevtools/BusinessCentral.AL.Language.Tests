// @expect AL0797 | Table 'MNC Moved 5555' is moved. Reason: Moved to another app.. Tag: 1.0.
// Database::Ns."Moved table": the qualified name is still refused after Database:: (the qualified name compiles at the other sites).
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
namespace MNCMovedNs;

table 56840 "MNC Moved 5555"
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

codeunit 59980 "MNC CU 5555"
{
    procedure P(): Integer
    begin
        exit(Database::MNCMovedNs."MNC Moved 5555");
    end;
}
