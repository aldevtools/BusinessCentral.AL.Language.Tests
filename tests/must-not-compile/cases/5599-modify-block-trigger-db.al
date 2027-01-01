// @expect AL0797 | Table 'MNC Moved 5599' is moved. Reason: Moved to another app.. Tag: 1.0.
// @expect AL0797 | Table 'MNC Moved 5599' is moved. Reason: Moved to another app.. Tag: 1.0.
// The OnAfterValidate triggers of two modify blocks of a table extension: Database::, AL0797 each.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 57839 "MNC Moved 5599"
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

table 57840 "MNC Host 5599"
{
    
    fields
    {
        field(1; Id; Integer) { }
        field(2; X; Code[20]) { }
        field(3; Y; Code[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 57841 "MNC Ext 5599" extends "MNC Host 5599"
{
    fields
    {
        modify(X)
        {
            trigger OnAfterValidate()
        var I: Integer; begin I := Database::"MNC Moved 5599"; end;
        }
        modify(Y)
        {
            trigger OnAfterValidate()
        var I: Integer; begin I := Database::"MNC Moved 5599"; end;
        }
    }
}
