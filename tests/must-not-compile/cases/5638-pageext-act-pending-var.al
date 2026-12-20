// @expect AL0797 | Table 'MNC Moved 5638' is moved. Reason: Moved to another app.. Tag: 1.0.
// A page extension: the OnAfterAction trigger of a modify of an action (base member with ObsoleteState = Pending) holds a Record variable of the Moved table.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 52802 "MNC Moved 5638"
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

table 52803 "MNC Host 5638"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; X; Code[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

page 52804 "MNC Pg 5638"
{
    PageType = Card;
    SourceTable = "MNC Host 5638";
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

pageextension 52805 "MNC PgExt 5638" extends "MNC Pg 5638"
{
    actions
    {
        modify(Act)
        {
            trigger OnAfterAction()
            var R: Record "MNC Moved 5638"; begin R.Init(); end;
        }
    }
}
