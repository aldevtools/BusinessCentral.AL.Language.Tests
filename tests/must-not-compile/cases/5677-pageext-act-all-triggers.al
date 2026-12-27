// @expect AL0797 | Table 'MNC Moved 5677' is moved. Reason: Moved to another app.. Tag: 1.0.
// @expect AL0797 | Table 'MNC Moved 5677' is moved. Reason: Moved to another app.. Tag: 1.0.
// A page extension modify block of an action holds every trigger the block allows (OnBeforeAction, OnAfterAction), each with a Record variable of the Moved table.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 51604 "MNC Moved 5677"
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

table 51605 "MNC Host 5677"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; X; Code[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

page 51606 "MNC Pg 5677"
{
    PageType = Card;
    SourceTable = "MNC Host 5677";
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

pageextension 51607 "MNC PgExt 5677" extends "MNC Pg 5677"
{
    actions
    {
        modify(Act)
        {
            trigger OnBeforeAction()
            var R: Record "MNC Moved 5677"; begin R.Init(); end;
            trigger OnAfterAction()
            var R: Record "MNC Moved 5677"; begin R.Init(); end;
        }
    }
}
