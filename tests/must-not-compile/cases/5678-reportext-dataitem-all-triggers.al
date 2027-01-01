// @expect AL0797 | Table 'MNC Moved 5678' is moved. Reason: Moved to another app.. Tag: 1.0.
// @expect AL0797 | Table 'MNC Moved 5678' is moved. Reason: Moved to another app.. Tag: 1.0.
// @expect AL0797 | Table 'MNC Moved 5678' is moved. Reason: Moved to another app.. Tag: 1.0.
// @expect AL0797 | Table 'MNC Moved 5678' is moved. Reason: Moved to another app.. Tag: 1.0.
// @expect AL0797 | Table 'MNC Moved 5678' is moved. Reason: Moved to another app.. Tag: 1.0.
// @expect AL0797 | Table 'MNC Moved 5678' is moved. Reason: Moved to another app.. Tag: 1.0.
// A report extension modify block of a data item holds every trigger the block allows (OnBeforePreDataItem, OnAfterPreDataItem, OnBeforeAfterGetRecord, OnAfterAfterGetRecord, OnBeforePostDataItem, OnAfterPostDataItem), each with a Record variable of the Moved table.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 51608 "MNC Moved 5678"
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

table 51609 "MNC Host 5678"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; X; Code[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

report 51610 "MNC Rp 5678"
{
    dataset
    {
        dataitem(Hst; "MNC Host 5678")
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

reportextension 51611 "MNC RpExt 5678" extends "MNC Rp 5678"
{
    dataset
    {
        modify(Hst)
        {
            trigger OnBeforePreDataItem()
            var R: Record "MNC Moved 5678"; begin R.Init(); end;
            trigger OnAfterPreDataItem()
            var R: Record "MNC Moved 5678"; begin R.Init(); end;
            trigger OnBeforeAfterGetRecord()
            var R: Record "MNC Moved 5678"; begin R.Init(); end;
            trigger OnAfterAfterGetRecord()
            var R: Record "MNC Moved 5678"; begin R.Init(); end;
            trigger OnBeforePostDataItem()
            var R: Record "MNC Moved 5678"; begin R.Init(); end;
            trigger OnAfterPostDataItem()
            var R: Record "MNC Moved 5678"; begin R.Init(); end;
        }
    }
}
