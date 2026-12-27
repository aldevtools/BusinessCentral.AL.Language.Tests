// @expect AL0797 | Table 'MNC Moved 5598' is moved. Reason: Moved to another app.. Tag: 1.0.
// @expect AL0797 | Table 'MNC Moved 5598' is moved. Reason: Moved to another app.. Tag: 1.0.
// The OnAfterValidate triggers of two modify blocks of a table extension: Record variable, AL0797 each.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 57836 "MNC Moved 5598"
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

table 57837 "MNC Host 5598"
{
    
    fields
    {
        field(1; Id; Integer) { }
        field(2; X; Code[20]) { }
        field(3; Y; Code[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 57838 "MNC Ext 5598" extends "MNC Host 5598"
{
    fields
    {
        modify(X)
        {
            trigger OnAfterValidate()
        var R: Record "MNC Moved 5598"; begin R.Init(); end;
        }
        modify(Y)
        {
            trigger OnAfterValidate()
        var R: Record "MNC Moved 5598"; begin R.Init(); end;
        }
    }
}
