// @expect AL0797 | Table 'MNC Moved 5730' is moved. Reason: Moved to another app.. Tag: 1.0.
// An extension adds a page control (state none) and a second extension of the same object, in the same app, modifies it; the trigger of the modify holds a Record variable of the Moved table.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 58083 "MNC Moved 5730"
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
table 58084 "MNC Host 5730"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; X; Code[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}
page 56975 "MNC Pg 5730"
{
    PageType = Card;
    SourceTable = "MNC Host 5730";
    ApplicationArea = All;
    layout { area(Content) { field(Id; Rec.Id) { } } }
}

pageextension 56560 "MNC PgExtA 5730" extends "MNC Pg 5730"
{
    layout { addlast(Content) { field(Added; Rec.X) { } } }
}

pageextension 56561 "MNC PgExtB 5730" extends "MNC Pg 5730"
{
    layout
    {
        modify(Added)
        {
            trigger OnAfterValidate()
            var R: Record "MNC Moved 5730"; begin R.Init(); end;
        }
    }
}
