// @expect AL0797 | Table 'MNC Moved 5740' is moved. Reason: Moved to another app.. Tag: 1.0.
// An extension adds a data item (state pending) and a second extension of the same object, in the same app, modifies it; the trigger of the modify holds a Record variable of the Moved table.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 58103 "MNC Moved 5740"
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
table 58104 "MNC Host 5740"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; X; Code[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}
report 54142 "MNC Rp 5740"
{
    dataset
    {
        dataitem(Hst; "MNC Host 5740")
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

reportextension 55336 "MNC RpExtA 5740" extends "MNC Rp 5740"
{
    dataset { addlast(Hst) { dataitem(Added; "MNC Host 5740") { ObsoleteState = Pending; ObsoleteReason = 'r'; ObsoleteTag = '1.0'; } } }
}

reportextension 55337 "MNC RpExtB 5740" extends "MNC Rp 5740"
{
    dataset
    {
        modify(Added)
        {
            trigger OnAfterAfterGetRecord()
            var R: Record "MNC Moved 5740"; begin R.Init(); end;
        }
    }
}
