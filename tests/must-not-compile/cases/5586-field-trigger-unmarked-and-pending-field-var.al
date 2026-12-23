// @expect AL0797 | Table 'MNC Moved 5586' is moved. Reason: Moved to another app.. Tag: 1.0.
// @expect AL0797 | Table 'MNC Moved 5586' is moved. Reason: Moved to another app.. Tag: 1.0.
// @expect AL0797 | Table 'MNC Moved 5586' is moved. Reason: Moved to another app.. Tag: 1.0.
// The trigger of a field with no state, of a Pending field and of a Removed field of a table: Record variable, AL0797 each.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 57801 "MNC Moved 5586"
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

table 57802 "MNC Host 5586"
{
    
    fields
    {
        field(1; Id; Integer) { }
        field(2; F2; Code[20])
        {
            
            trigger OnValidate()
        var R: Record "MNC Moved 5586"; begin R.Init(); end;
        }
        field(3; F3; Code[20])
        {
            ObsoleteState = Pending; ObsoleteReason = 'r'; ObsoleteTag = '1.0'; 
            trigger OnValidate()
        var R: Record "MNC Moved 5586"; begin R.Init(); end;
        }
        field(4; F4; Code[20])
        {
            ObsoleteState = Removed; ObsoleteReason = 'r'; ObsoleteTag = '1.0'; 
            trigger OnValidate()
        var R: Record "MNC Moved 5586"; begin R.Init(); end;
        }
    }
    keys { key(PK; Id) { Clustered = true; } }
}
