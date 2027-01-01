// @expect AL0797 | Table 'MNC Moved 5657' is moved. Reason: Moved to another app.. Tag: 1.0.
// A page extension with obsoletestate = pending: the OnAfterValidate trigger of a modify of a control (no ObsoleteState on the base control) holds `Database::` of the Moved table.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 53664 "MNC Moved 5657"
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

table 53665 "MNC Host 5657"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; X; Code[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

page 53666 "MNC Pg 5657"
{
    PageType = Card;
    SourceTable = "MNC Host 5657";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Act) { }
        }
    }
}

pageextension 53667 "MNC PgExt 5657" extends "MNC Pg 5657"
{
    ObsoleteState = Pending; ObsoleteReason = 'r'; ObsoleteTag = '1.0';
    layout
    {
        modify(Id)
        {
            trigger OnAfterValidate()
            begin Message(Format(Database::"MNC Moved 5657")); end;
        }
    }
}
