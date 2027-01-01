// @expect AL0169 | The option value 'Removed' is not valid. Check the enum definition for valid values.
// @expect AL0797 | Table 'MNC Moved 5695' is moved. Reason: Moved to another app.. Tag: 1.0.
// A report extension: the data item column and the request page control of the base report share the name Flt (column removed, control none, data item none); the modify of the request page control holds a Record variable of the Moved table.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 58013 "MNC Moved 5695"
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
table 58014 "MNC Host 5695"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; X; Code[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}
report 54111 "MNC Rp 5695"
{
    dataset
    {
        dataitem(Hst; "MNC Host 5695")
        {
            column(Flt; Id) { ObsoleteState = Removed; ObsoleteReason = 'r'; ObsoleteTag = '1.0'; }
        }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(Flt; Fx) { }
            }
        }
    }
    var Fx: Text[10];
}

reportextension 55301 "MNC RpExt 5695" extends "MNC Rp 5695"
{
    requestpage
    {
        layout
        {
            modify(Flt)
            {
                trigger OnAfterValidate()
                var R: Record "MNC Moved 5695"; begin R.Init(); end;
            }
        }
    }
}
