// @expect AL0169 | The option value 'Removed' is not valid. Check the enum definition for valid values.
// @expect AL0797 | Table 'MNC Moved 5732' is moved. Reason: Moved to another app.. Tag: 1.0.
// An extension adds a page control (state removed) and a second extension of the same object, in the same app, modifies it; the trigger of the modify holds a Record variable of the Moved table.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 58087 "MNC Moved 5732"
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
table 58088 "MNC Host 5732"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; X; Code[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}
page 56977 "MNC Pg 5732"
{
    PageType = Card;
    SourceTable = "MNC Host 5732";
    ApplicationArea = All;
    layout { area(Content) { field(Id; Rec.Id) { } } }
}

pageextension 56564 "MNC PgExtA 5732" extends "MNC Pg 5732"
{
    layout { addlast(Content) { field(Added; Rec.X) { ObsoleteState = Removed; ObsoleteReason = 'r'; ObsoleteTag = '1.0'; } } }
}

pageextension 56565 "MNC PgExtB 5732" extends "MNC Pg 5732"
{
    layout
    {
        modify(Added)
        {
            trigger OnAfterValidate()
            var R: Record "MNC Moved 5732"; begin R.Init(); end;
        }
    }
}
