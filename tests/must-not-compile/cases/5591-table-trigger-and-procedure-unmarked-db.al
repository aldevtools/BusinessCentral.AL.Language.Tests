// @expect AL0797 | Table 'MNC Moved 5591' is moved. Reason: Moved to another app.. Tag: 1.0.
// @expect AL0797 | Table 'MNC Moved 5591' is moved. Reason: Moved to another app.. Tag: 1.0.
// A trigger and a procedure of an unmarked table: Database::, AL0797 each.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 57815 "MNC Moved 5591"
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

table 57816 "MNC Host 5591"
{
    
    fields
    {
        field(1; Id; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }

    trigger OnInsert()
        var I: Integer; begin I := Database::"MNC Moved 5591"; end;

    procedure Q()
    var I: Integer; begin I := Database::"MNC Moved 5591"; end;
}
