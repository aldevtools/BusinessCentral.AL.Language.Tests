// @expect AL0797 | Table 'MNC Moved 5640' is moved. Reason: Moved to another app.. Tag: 1.0.
// A report extension: the OnAfterAfterGetRecord trigger of a modify of a data item (base member with no ObsoleteState) holds a Record variable of the Moved table.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 52810 "MNC Moved 5640"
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

table 52811 "MNC Host 5640"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; X; Code[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

report 52812 "MNC Rp 5640"
{
    dataset
    {
        dataitem(Hst; "MNC Host 5640")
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

reportextension 52813 "MNC RpExt 5640" extends "MNC Rp 5640"
{
    dataset
    {
        modify(Hst)
        {
            trigger OnAfterAfterGetRecord()
            var R: Record "MNC Moved 5640"; begin R.Init(); end;
        }
    }
}
