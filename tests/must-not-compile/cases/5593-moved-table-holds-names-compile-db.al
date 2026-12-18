// @expect AL0797 | Table 'MNC Moved 5593' is moved. Reason: Moved to another app.. Tag: 1.0.
// A Moved table that holds names of a Moved table (Permissions by name in one Moved table and by id in another, a relation, a global variable, a parameter, a return value, a local variable, and Database:: in a table trigger and a procedure, and in a field trigger for the Record variable) compiles; the Database:: of the codeunit at the end is the one AL0797.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 57821 "MNC Moved 5593"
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

table 57822 "MNC Moved Host 5593"
{
    ObsoleteState = Moved; ObsoleteReason = 'r'; ObsoleteTag = '1.0'; MovedTo = '5c6d7e8f-1a2b-4c3d-9e0f-a1b2c3d4e5f8'; 
    Permissions = tabledata "MNC Moved 5593" = R;
    fields
    {
        field(1; Id; Integer) { }
        field(2; X; Code[20])
        {
            TableRelation = "MNC Moved 5593";
            
        }
    }
    keys { key(PK; Id) { Clustered = true; } }

    var
        Global: Record "MNC Moved 5593";

    trigger OnInsert()
        var I: Integer; begin I := Database::"MNC Moved 5593"; end;

    procedure Q(P: Record "MNC Moved 5593") R: Record "MNC Moved 5593"
    var
        L: Record "MNC Moved 5593";
    begin
        L.Init();
    end;

    procedure Q2()
    var I: Integer; begin I := Database::"MNC Moved 5593"; end;
}

table 57824 "MNC Moved Host Two 5593"
{
    ObsoleteState = Moved; ObsoleteReason = 'r'; ObsoleteTag = '1.0'; MovedTo = '5c6d7e8f-1a2b-4c3d-9e0f-a1b2c3d4e5f8'; 
    Permissions = tabledata 57821 = R;
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 57823 "MNC Anchor 5593"
{
    procedure P()
    var I: Integer; begin I := Database::"MNC Moved 5593"; end;
}
