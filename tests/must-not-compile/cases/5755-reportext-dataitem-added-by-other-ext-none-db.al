// @expect AL0797 | Table 'MNC Moved 5755' is moved. Reason: Moved to another app.. Tag: 1.0.
// An extension adds a data item (state none) and a second extension of the same object, in the same app, modifies it; the trigger of the modify holds `Database::` of the Moved table.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 58133 "MNC Moved 5755"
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
table 58134 "MNC Host 5755"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; X; Code[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}
report 54147 "MNC Rp 5755"
{
    dataset
    {
        dataitem(Hst; "MNC Host 5755")
        {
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

reportextension 55346 "MNC RpExtA 5755" extends "MNC Rp 5755"
{
    dataset { addlast(Hst) { dataitem(Added; "MNC Host 5755") { } } }
}

reportextension 55347 "MNC RpExtB 5755" extends "MNC Rp 5755"
{
    dataset
    {
        modify(Added)
        {
            trigger OnAfterAfterGetRecord()
            var i: Integer; begin i := Database::"MNC Moved 5755"; end;
        }
    }
}
