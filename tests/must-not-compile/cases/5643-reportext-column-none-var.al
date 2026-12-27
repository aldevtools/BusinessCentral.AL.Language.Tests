// @expect AL0162 | 'OnAfterAfterGetRecord' is not a valid trigger for this object type.
// @expect AL0797 | Table 'MNC Moved 5643' is moved. Reason: Moved to another app.. Tag: 1.0.
// A report extension: the OnAfterAfterGetRecord trigger of a modify of a column (base member with no ObsoleteState) holds a Record variable of the Moved table.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 52822 "MNC Moved 5643"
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

table 52823 "MNC Host 5643"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; X; Code[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

report 52824 "MNC Rp 5643"
{
    dataset
    {
        dataitem(Hst; "MNC Host 5643")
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

reportextension 52825 "MNC RpExt 5643" extends "MNC Rp 5643"
{
    dataset
    {
        modify(Id)
        {
            trigger OnAfterAfterGetRecord()
            var R: Record "MNC Moved 5643"; begin R.Init(); end;
        }
    }
}
