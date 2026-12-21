// @expect AL0169 | The option value 'Removed' is not valid. Check the enum definition for valid values.
// An extension adds a request page control (state removed) and a second extension of the same object, in the same app, modifies it; the trigger of the modify holds `Database::` of the Moved table. No AL0797 appears beside it: the compiler gives only AL0169.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 58131 "MNC Moved 5754"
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
table 58132 "MNC Host 5754"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; X; Code[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}
report 54146 "MNC Rp 5754"
{
    dataset
    {
        dataitem(Hst; "MNC Host 5754")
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

reportextension 55344 "MNC RpExtA 5754" extends "MNC Rp 5754"
{
    requestpage { layout { addlast(Content) { field(Added; Fy) { ObsoleteState = Removed; ObsoleteReason = 'r'; ObsoleteTag = '1.0'; } } } }
    var Fy: Text[10];
}

reportextension 55345 "MNC RpExtB 5754" extends "MNC Rp 5754"
{
    requestpage
    {
        layout
        {
            modify(Added)
            {
                trigger OnAfterValidate()
                var i: Integer; begin i := Database::"MNC Moved 5754"; end;
            }
        }
    }
}
