// @expect AL0797 | Table 'MNC Moved 5596' is moved. Reason: Moved to another app.. Tag: 1.0.
// @expect AL0797 | Table 'MNC Moved 5596' is moved. Reason: Moved to another app.. Tag: 1.0.
// The new fields of a table extension, one with no state and one Pending: Record variable in their triggers, AL0797 each.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 57830 "MNC Moved 5596"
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

table 57831 "MNC Host 5596"
{
    
    fields
    {
        field(1; Id; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 57832 "MNC Ext 5596" extends "MNC Host 5596"
{
    fields
    {
        field(57832; F57832; Code[20])
        {
            
            trigger OnValidate()
        var R: Record "MNC Moved 5596"; begin R.Init(); end;
        }
        field(57833; F57833; Code[20])
        {
            ObsoleteState = Pending; ObsoleteReason = 'r'; ObsoleteTag = '1.0'; 
            trigger OnValidate()
        var R: Record "MNC Moved 5596"; begin R.Init(); end;
        }
    }
}
