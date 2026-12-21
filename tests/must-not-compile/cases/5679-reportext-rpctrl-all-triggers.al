// @expect AL0797 | Table 'MNC Moved 5679' is moved. Reason: Moved to another app.. Tag: 1.0.
// @expect AL0797 | Table 'MNC Moved 5679' is moved. Reason: Moved to another app.. Tag: 1.0.
// A report extension modify block of a request page control holds every trigger the block allows (OnBeforeValidate, OnAfterValidate), each with a Record variable of the Moved table.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 51612 "MNC Moved 5679"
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

table 51613 "MNC Host 5679"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; X; Code[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

report 51614 "MNC Rp 5679"
{
    dataset
    {
        dataitem(Hst; "MNC Host 5679")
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

reportextension 51615 "MNC RpExt 5679" extends "MNC Rp 5679"
{
    requestpage
    {
        layout
        {
            modify(Flt)
            {
                trigger OnBeforeValidate()
                var R: Record "MNC Moved 5679"; begin R.Init(); end;
                trigger OnAfterValidate()
                var R: Record "MNC Moved 5679"; begin R.Init(); end;
            }
        }
    }
}
