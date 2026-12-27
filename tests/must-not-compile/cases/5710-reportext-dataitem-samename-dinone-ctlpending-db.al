// @expect AL0797 | Table 'MNC Moved 5710' is moved. Reason: Moved to another app.. Tag: 1.0.
// A report extension: the data item and the request page control of the base report share the name Flt (data item none, control pending); the modify of the data item in `dataset` holds `Database::` of the Moved table.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 58043 "MNC Moved 5710"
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
table 58044 "MNC Host 5710"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; X; Code[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}
report 54126 "MNC Rp 5710"
{
    dataset
    {
        dataitem(Flt; "MNC Host 5710")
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
                field(Flt; Fx) { ObsoleteState = Pending; ObsoleteReason = 'r'; ObsoleteTag = '1.0'; }
            }
        }
    }
    var Fx: Text[10];
}

reportextension 55316 "MNC RpExt 5710" extends "MNC Rp 5710"
{
    dataset
    {
        modify(Flt)
        {
            trigger OnAfterAfterGetRecord()
            var i: Integer; begin i := Database::"MNC Moved 5710"; end;
        }
    }
}
