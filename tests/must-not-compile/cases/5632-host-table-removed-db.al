// @expect AL0797 | Table 'MNC Moved 5632' is moved. Reason: Moved to another app.. Tag: 1.0.
// @expect AL0797 | Table 'MNC Moved 5632' is moved. Reason: Moved to another app.. Tag: 1.0.
// A table with ObsoleteState = Removed holds `Database::` in a table trigger and in a procedure of the Moved table.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 57924 "MNC Moved 5632"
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

table 57925 "MNC Host 5632"
{
    ObsoleteState = Removed;
    ObsoleteReason = 'r'; ObsoleteTag = '1.0';

    fields
    {
        field(1; Id; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }

    trigger OnInsert()
    begin
        Message(Format(Database::"MNC Moved 5632"));
    end;

    procedure P()
    begin
        Message(Format(Database::"MNC Moved 5632"));
    end;
}
