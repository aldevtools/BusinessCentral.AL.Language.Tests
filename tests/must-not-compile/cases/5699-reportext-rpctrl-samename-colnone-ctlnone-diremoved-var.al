// @expect AL0169 | The option value 'Removed' is not valid. Check the enum definition for valid values.
// @expect AL0797 | Table 'MNC Moved 5699' is moved. Reason: Moved to another app.. Tag: 1.0.
// A report extension: the data item column and the request page control of the base report share the name Flt (column none, control none, data item removed); the modify of the request page control holds a Record variable of the Moved table.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 58021 "MNC Moved 5699"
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
table 58022 "MNC Host 5699"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; X; Code[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}
report 54115 "MNC Rp 5699"
{
    dataset
    {
        dataitem(Hst; "MNC Host 5699")
        { ObsoleteState = Removed; ObsoleteReason = 'r'; ObsoleteTag = '1.0';
            column(Flt; Id) { }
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

reportextension 55305 "MNC RpExt 5699" extends "MNC Rp 5699"
{
    requestpage
    {
        layout
        {
            modify(Flt)
            {
                trigger OnAfterValidate()
                var R: Record "MNC Moved 5699"; begin R.Init(); end;
            }
        }
    }
}
