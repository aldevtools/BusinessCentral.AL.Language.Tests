// @expect AL0797 | Table 'MNC Moved 5753' is moved. Reason: Moved to another app.. Tag: 1.0.
// An extension adds a request page control (state pending) and a second extension of the same object, in the same app, modifies it; the trigger of the modify holds `Database::` of the Moved table.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 58129 "MNC Moved 5753"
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
table 58130 "MNC Host 5753"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; X; Code[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}
report 54145 "MNC Rp 5753"
{
    dataset
    {
        dataitem(Hst; "MNC Host 5753")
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

reportextension 55342 "MNC RpExtA 5753" extends "MNC Rp 5753"
{
    requestpage { layout { addlast(Content) { field(Added; Fy) { ObsoleteState = Pending; ObsoleteReason = 'r'; ObsoleteTag = '1.0'; } } } }
    var Fy: Text[10];
}

reportextension 55343 "MNC RpExtB 5753" extends "MNC Rp 5753"
{
    requestpage
    {
        layout
        {
            modify(Added)
            {
                trigger OnAfterValidate()
                var i: Integer; begin i := Database::"MNC Moved 5753"; end;
            }
        }
    }
}
