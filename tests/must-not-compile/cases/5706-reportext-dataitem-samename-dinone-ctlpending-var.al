// @expect AL0797 | Table 'MNC Moved 5706' is moved. Reason: Moved to another app.. Tag: 1.0.
// A report extension: the data item and the request page control of the base report share the name Flt (data item none, control pending); the modify of the data item in `dataset` holds a Record variable of the Moved table.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 58035 "MNC Moved 5706"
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
table 58036 "MNC Host 5706"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; X; Code[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}
report 54122 "MNC Rp 5706"
{
    dataset
    {
        dataitem(Flt; "MNC Host 5706")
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

reportextension 55312 "MNC RpExt 5706" extends "MNC Rp 5706"
{
    dataset
    {
        modify(Flt)
        {
            trigger OnAfterAfterGetRecord()
            var R: Record "MNC Moved 5706"; begin R.Init(); end;
        }
    }
}
