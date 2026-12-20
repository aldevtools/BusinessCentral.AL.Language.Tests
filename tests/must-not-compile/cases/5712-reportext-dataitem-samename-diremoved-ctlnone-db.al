// @expect AL0169 | The option value 'Removed' is not valid. Check the enum definition for valid values.
// A report extension: the data item and the request page control of the base report share the name Flt (data item removed, control none); the modify of the data item in `dataset` holds `Database::` of the Moved table. No AL0797 appears beside it: the compiler gives only AL0169.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 58047 "MNC Moved 5712"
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
table 58048 "MNC Host 5712"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; X; Code[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}
report 54128 "MNC Rp 5712"
{
    dataset
    {
        dataitem(Flt; "MNC Host 5712")
        { ObsoleteState = Removed; ObsoleteReason = 'r'; ObsoleteTag = '1.0';
            column(Cc; Id) { }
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

reportextension 55318 "MNC RpExt 5712" extends "MNC Rp 5712"
{
    dataset
    {
        modify(Flt)
        {
            trigger OnAfterAfterGetRecord()
            var i: Integer; begin i := Database::"MNC Moved 5712"; end;
        }
    }
}
