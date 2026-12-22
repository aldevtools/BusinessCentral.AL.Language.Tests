// @expect AL0169 | The option value 'Removed' is not valid. Check the enum definition for valid values.
// A page extension: the extended page has ObsoleteState = Removed; the modify of a action in `actions` holds `Database::` of the Moved table. No AL0797 appears beside it: the compiler gives only AL0169.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 58077 "MNC Moved 5727"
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
table 58078 "MNC Host 5727"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; X; Code[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}
page 56974 "MNC Pg 5727"
{
    PageType = Card;
    SourceTable = "MNC Host 5727";
    ApplicationArea = All; ObsoleteState = Removed; ObsoleteReason = 'r'; ObsoleteTag = '1.0';
    layout { area(Content) { field(Id; Rec.Id) { } } }
    actions { area(Processing) { action(Act) { } } }
}

pageextension 56559 "MNC PgExt 5727" extends "MNC Pg 5727"
{
    actions
    {
        modify(Act)
        {
            trigger OnAfterAction()
            var i: Integer; begin i := Database::"MNC Moved 5727"; end;
        }
    }
}
