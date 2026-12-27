// @expect AL0797 | Table 'MNC Moved 5592' is moved. Reason: Moved to another app.. Tag: 1.0.
// A Moved table that holds names of a Moved table (Permissions by name in one Moved table and by id in another, a relation, a global variable, a parameter, a return value, a local variable, and Record variable in a table trigger and a procedure, and in a field trigger for the Record variable) compiles; the Record variable of the codeunit at the end is the one AL0797.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 57817 "MNC Moved 5592"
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

table 57818 "MNC Moved Host 5592"
{
    ObsoleteState = Moved; ObsoleteReason = 'r'; ObsoleteTag = '1.0'; MovedTo = '5c6d7e8f-1a2b-4c3d-9e0f-a1b2c3d4e5f8'; 
    Permissions = tabledata "MNC Moved 5592" = R;
    fields
    {
        field(1; Id; Integer) { }
        field(2; X; Code[20])
        {
            TableRelation = "MNC Moved 5592";
            trigger OnValidate()
        var R: Record "MNC Moved 5592"; begin R.Init(); end;
        }
    }
    keys { key(PK; Id) { Clustered = true; } }

    var
        Global: Record "MNC Moved 5592";

    trigger OnInsert()
        var R: Record "MNC Moved 5592"; begin R.Init(); end;

    procedure Q(P: Record "MNC Moved 5592") R: Record "MNC Moved 5592"
    var
        L: Record "MNC Moved 5592";
    begin
        L.Init();
    end;

    procedure Q2()
    var R: Record "MNC Moved 5592"; begin R.Init(); end;
}

table 57820 "MNC Moved Host Two 5592"
{
    ObsoleteState = Moved; ObsoleteReason = 'r'; ObsoleteTag = '1.0'; MovedTo = '5c6d7e8f-1a2b-4c3d-9e0f-a1b2c3d4e5f8'; 
    Permissions = tabledata 57817 = R;
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 57819 "MNC Anchor 5592"
{
    procedure P()
    var R: Record "MNC Moved 5592"; begin R.Init(); end;
}
