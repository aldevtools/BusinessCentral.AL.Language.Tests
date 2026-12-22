// @expect AL0169 | The option value 'Removed' is not valid. Check the enum definition for valid values.
// A report extension: the data item column and the request page control of the base report share the name Flt (column removed, control none, data item none); the modify of the request page control holds `Database::` of the Moved table. No AL0797 appears beside it: the compiler gives only AL0169.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 58025 "MNC Moved 5701"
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
table 58026 "MNC Host 5701"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; X; Code[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}
report 54117 "MNC Rp 5701"
{
    dataset
    {
        dataitem(Hst; "MNC Host 5701")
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

reportextension 55307 "MNC RpExt 5701" extends "MNC Rp 5701"
{
    requestpage
    {
        layout
        {
            modify(Flt)
            {
                trigger OnAfterValidate()
                var i: Integer; begin i := Database::"MNC Moved 5701"; end;
            }
        }
    }
}
