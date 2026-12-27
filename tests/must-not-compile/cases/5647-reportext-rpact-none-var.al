// @expect AL0797 | Table 'MNC Moved 5647' is moved. Reason: Moved to another app.. Tag: 1.0.
// A report extension: the OnAfterAction trigger of a modify of a request page action (base member with no ObsoleteState) holds a Record variable of the Moved table. The compiler gives no AL0797 for this trigger: the only AL0797 is the one of the sentinel codeunit, which holds a Record variable of the Moved table. The body of a request page action modify trigger is not analyzed (an unknown procedure in it gives no error either).
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 52838 "MNC Moved 5647"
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

table 52839 "MNC Host 5647"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; X; Code[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

report 53628 "MNC Rp 5647"
{
    dataset
    {
        dataitem(Hst; "MNC Host 5647")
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

reportextension 53629 "MNC RpExt 5647" extends "MNC Rp 5647"
{
    requestpage
    {
        actions
        {
            modify(Act)
            {
                trigger OnAfterAction()
                var R: Record "MNC Moved 5647"; begin R.Init(); end;
            }
        }
    }
}

codeunit 53630 "MNC Sentinel 5647"
{
    procedure P()
    var R: Record "MNC Moved 5647";
    begin R.Init(); end;
}
