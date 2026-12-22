// @expect AL0169 | The option value 'Removed' is not valid. Check the enum definition for valid values.
// @expect AL0797 | Table 'MNC Moved 5741' is moved. Reason: Moved to another app.. Tag: 1.0.
// An extension adds a data item (state removed) and a second extension of the same object, in the same app, modifies it; the trigger of the modify holds a Record variable of the Moved table.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 58105 "MNC Moved 5741"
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
table 58106 "MNC Host 5741"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; X; Code[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}
report 54143 "MNC Rp 5741"
{
    dataset
    {
        dataitem(Hst; "MNC Host 5741")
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

reportextension 55338 "MNC RpExtA 5741" extends "MNC Rp 5741"
{
    dataset { addlast(Hst) { dataitem(Added; "MNC Host 5741") { ObsoleteState = Removed; ObsoleteReason = 'r'; ObsoleteTag = '1.0'; } } }
}

reportextension 55339 "MNC RpExtB 5741" extends "MNC Rp 5741"
{
    dataset
    {
        modify(Added)
        {
            trigger OnAfterAfterGetRecord()
            var R: Record "MNC Moved 5741"; begin R.Init(); end;
        }
    }
}
