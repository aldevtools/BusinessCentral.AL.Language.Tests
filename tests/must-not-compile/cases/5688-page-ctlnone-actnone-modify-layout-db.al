// @expect AL0155 | A member of type Action with name 'Id' is already defined in Page 'MNC Pg 5688' by the extension 'Must Not Compile by AL Language (1.0.0.0)'.
// @expect AL0155 | A member of type Field with name 'Id' is already defined in Page 'MNC Pg 5688' by the extension 'Must Not Compile by AL Language (1.0.0.0)'.
// A page extension: the control and the action of the base page share a name (AL0155 on the page, control state none, action state none); a modify in `layout` holds `Database::` of the Moved table. No AL0797 appears beside it: the compiler gives only AL0155.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 57999 "MNC Moved 5688"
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
table 58000 "MNC Host 5688"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; X; Code[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}
page 56961 "MNC Pg 5688"
{
    PageType = Card;
    SourceTable = "MNC Host 5688";
    ApplicationArea = All;
    layout { area(Content) { field(Id; Rec.Id) { } } }
    actions { area(Processing) { action(Id) { } } }
}

pageextension 56546 "MNC PgExt 5688" extends "MNC Pg 5688"
{
    layout
    {
        modify(Id)
        {
            trigger OnAfterValidate()
            var i: Integer; begin i := Database::"MNC Moved 5688"; end;
        }
    }
}
