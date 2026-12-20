// @expect AL0162 | 'OnAfterAfterGetRecord' is not a valid trigger for this object type.
// A report extension: the OnAfterAfterGetRecord trigger of a modify of a column (base member with no ObsoleteState) holds `Database::` of the Moved table. AL0797 is not reported for this site: the compiler gives only AL0162 for the column modify trigger, which hides it.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 53973 "MNC Moved 5664"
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

table 53974 "MNC Host 5664"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; X; Code[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

report 53975 "MNC Rp 5664"
{
    dataset
    {
        dataitem(Hst; "MNC Host 5664")
        {
            column(Id; Id) { }
        }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(Flt; Flt) { }
            }
        }
        actions
        {
            area(Processing)
            {
                action(Act) { }
            }
        }
    }
    var Flt: Text[10];
}

reportextension 53976 "MNC RpExt 5664" extends "MNC Rp 5664"
{
    dataset
    {
        modify(Id)
        {
            trigger OnAfterAfterGetRecord()
            begin Message(Format(Database::"MNC Moved 5664")); end;
        }
    }
}
