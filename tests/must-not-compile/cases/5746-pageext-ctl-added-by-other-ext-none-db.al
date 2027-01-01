// @expect AL0797 | Table 'MNC Moved 5746' is moved. Reason: Moved to another app.. Tag: 1.0.
// An extension adds a page control (state none) and a second extension of the same object, in the same app, modifies it; the trigger of the modify holds `Database::` of the Moved table.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 58115 "MNC Moved 5746"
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
table 58116 "MNC Host 5746"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; X; Code[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}
page 56981 "MNC Pg 5746"
{
    PageType = Card;
    SourceTable = "MNC Host 5746";
    ApplicationArea = All;
    layout { area(Content) { field(Id; Rec.Id) { } } }
}

pageextension 56572 "MNC PgExtA 5746" extends "MNC Pg 5746"
{
    layout { addlast(Content) { field(Added; Rec.X) { } } }
}

pageextension 56573 "MNC PgExtB 5746" extends "MNC Pg 5746"
{
    layout
    {
        modify(Added)
        {
            trigger OnAfterValidate()
            var i: Integer; begin i := Database::"MNC Moved 5746"; end;
        }
    }
}
