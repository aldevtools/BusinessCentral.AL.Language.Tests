// @expect AL0797 | Table 'MNC Moved 5641' is moved. Reason: Moved to another app.. Tag: 1.0.
// A report extension: the OnAfterAfterGetRecord trigger of a modify of a data item (base member with ObsoleteState = Pending) holds a Record variable of the Moved table.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 52814 "MNC Moved 5641"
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

table 52815 "MNC Host 5641"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; X; Code[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

report 52816 "MNC Rp 5641"
{
    dataset
    {
        dataitem(Hst; "MNC Host 5641")
        { ObsoleteState = Pending; ObsoleteReason = 'r'; ObsoleteTag = '1.0';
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

reportextension 52817 "MNC RpExt 5641" extends "MNC Rp 5641"
{
    dataset
    {
        modify(Hst)
        {
            trigger OnAfterAfterGetRecord()
            var R: Record "MNC Moved 5641"; begin R.Init(); end;
        }
    }
}
