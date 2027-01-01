// @expect AL0797 | Table 'MNC Moved 5722' is moved. Reason: Moved to another app.. Tag: 1.0.
// A page extension: the extended page has ObsoleteState = Pending; the modify of a control in `layout` holds `Database::` of the Moved table.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 58067 "MNC Moved 5722"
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
table 58068 "MNC Host 5722"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; X; Code[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}
page 56971 "MNC Pg 5722"
{
    PageType = Card;
    SourceTable = "MNC Host 5722";
    ApplicationArea = All; ObsoleteState = Pending; ObsoleteReason = 'r'; ObsoleteTag = '1.0';
    layout { area(Content) { field(Id; Rec.Id) { } } }
    actions { area(Processing) { action(Act) { } } }
}

pageextension 56556 "MNC PgExt 5722" extends "MNC Pg 5722"
{
    layout
    {
        modify(Id)
        {
            trigger OnAfterValidate()
            var i: Integer; begin i := Database::"MNC Moved 5722"; end;
        }
    }
}
