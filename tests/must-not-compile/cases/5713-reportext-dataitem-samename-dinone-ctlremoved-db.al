// @expect AL0169 | The option value 'Removed' is not valid. Check the enum definition for valid values.
// A report extension: the data item and the request page control of the base report share the name Flt (data item none, control removed); the modify of the data item in `dataset` holds `Database::` of the Moved table. No AL0797 appears beside it: the compiler gives only AL0169.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 58049 "MNC Moved 5713"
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
table 58050 "MNC Host 5713"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; X; Code[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}
report 54129 "MNC Rp 5713"
{
    dataset
    {
        dataitem(Flt; "MNC Host 5713")
        {
            column(Cc; Id) { }
        }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(Flt; Fx) { ObsoleteState = Removed; ObsoleteReason = 'r'; ObsoleteTag = '1.0'; }
            }
        }
    }
    var Fx: Text[10];
}

reportextension 55319 "MNC RpExt 5713" extends "MNC Rp 5713"
{
    dataset
    {
        modify(Flt)
        {
            trigger OnAfterAfterGetRecord()
            var i: Integer; begin i := Database::"MNC Moved 5713"; end;
        }
    }
}
