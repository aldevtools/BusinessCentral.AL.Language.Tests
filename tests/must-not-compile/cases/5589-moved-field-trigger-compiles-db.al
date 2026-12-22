// @expect AL0797 | Table 'MNC Moved 5589' is moved. Reason: Moved to another app.. Tag: 1.0.
// A Moved field of a table and of a table extension: Database:: in the trigger compiles; the Database:: of the codeunit at the end is the one AL0797.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 57809 "MNC Moved 5589"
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

table 57810 "MNC Host 5589"
{
    
    fields
    {
        field(1; Id; Integer) { }
        field(2; F2; Code[20])
        {
            ObsoleteState = Moved; ObsoleteReason = 'r'; ObsoleteTag = '1.0'; MovedTo = '5c6d7e8f-1a2b-4c3d-9e0f-a1b2c3d4e5f8'; 
            trigger OnValidate()
        var I: Integer; begin I := Database::"MNC Moved 5589"; end;
        }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 57811 "MNC Ext 5589" extends "MNC Host 5589"
{
    fields
    {
        field(57811; F57811; Code[20])
        {
            ObsoleteState = Moved; ObsoleteReason = 'r'; ObsoleteTag = '1.0'; MovedTo = '5c6d7e8f-1a2b-4c3d-9e0f-a1b2c3d4e5f8'; 
            trigger OnValidate()
        var I: Integer; begin I := Database::"MNC Moved 5589"; end;
        }
    }
}

codeunit 57812 "MNC Anchor 5589"
{
    procedure P()
    var I: Integer; begin I := Database::"MNC Moved 5589"; end;
}
