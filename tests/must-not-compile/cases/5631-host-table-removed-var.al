// @expect AL0797 | Table 'MNC Moved 5631' is moved. Reason: Moved to another app.. Tag: 1.0.
// @expect AL0797 | Table 'MNC Moved 5631' is moved. Reason: Moved to another app.. Tag: 1.0.
// @expect AL0797 | Table 'MNC Moved 5631' is moved. Reason: Moved to another app.. Tag: 1.0.
// @expect AL0797 | Table 'MNC Moved 5631' is moved. Reason: Moved to another app.. Tag: 1.0.
// @expect AL0797 | Table 'MNC Moved 5631' is moved. Reason: Moved to another app.. Tag: 1.0.
// A table with ObsoleteState = Removed holds a global variable, a trigger local, a parameter, a return value and a procedure local of Record of the Moved table.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 57922 "MNC Moved 5631"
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

table 57923 "MNC Host 5631"
{
    ObsoleteState = Removed;
    ObsoleteReason = 'r'; ObsoleteTag = '1.0';

    fields
    {
        field(1; Id; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }

    var
        G: Record "MNC Moved 5631";

    trigger OnInsert()
    var
        L: Record "MNC Moved 5631";
    begin
        L.Init();
    end;

    procedure P(Par: Record "MNC Moved 5631") Ret: Record "MNC Moved 5631"
    var
        L: Record "MNC Moved 5631";
    begin
        L.Init();
    end;
}
