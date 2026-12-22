// @expect AL0797 | Table 'MNC Moved 5659' is moved. Reason: Moved to another app.. Tag: 1.0.
// A page extension: the OnAfterAction trigger of a modify of an action (base member with ObsoleteState = Pending) holds `Database::` of the Moved table.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 53672 "MNC Moved 5659"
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

table 53673 "MNC Host 5659"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; X; Code[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

page 53674 "MNC Pg 5659"
{
    PageType = Card;
    SourceTable = "MNC Host 5659";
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
            action(Act) { ObsoleteState = Pending; ObsoleteReason = 'r'; ObsoleteTag = '1.0'; }
        }
    }
}

pageextension 53675 "MNC PgExt 5659" extends "MNC Pg 5659"
{
    actions
    {
        modify(Act)
        {
            trigger OnAfterAction()
            begin Message(Format(Database::"MNC Moved 5659")); end;
        }
    }
}
