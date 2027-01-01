// @expect AL0169 | The option value 'Removed' is not valid. Check the enum definition for valid values.
// An extension adds a page control (state removed) and a second extension of the same object, in the same app, modifies it; the trigger of the modify holds `Database::` of the Moved table. No AL0797 appears beside it: the compiler gives only AL0169.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 58119 "MNC Moved 5748"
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
table 58120 "MNC Host 5748"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; X; Code[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}
page 56983 "MNC Pg 5748"
{
    PageType = Card;
    SourceTable = "MNC Host 5748";
    ApplicationArea = All;
    layout { area(Content) { field(Id; Rec.Id) { } } }
}

pageextension 56576 "MNC PgExtA 5748" extends "MNC Pg 5748"
{
    layout { addlast(Content) { field(Added; Rec.X) { ObsoleteState = Removed; ObsoleteReason = 'r'; ObsoleteTag = '1.0'; } } }
}

pageextension 56577 "MNC PgExtB 5748" extends "MNC Pg 5748"
{
    layout
    {
        modify(Added)
        {
            trigger OnAfterValidate()
            var i: Integer; begin i := Database::"MNC Moved 5748"; end;
        }
    }
}
