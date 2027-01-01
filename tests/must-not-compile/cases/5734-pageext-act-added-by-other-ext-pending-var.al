// @expect AL0797 | Table 'MNC Moved 5734' is moved. Reason: Moved to another app.. Tag: 1.0.
// An extension adds a page action (state pending) and a second extension of the same object, in the same app, modifies it; the trigger of the modify holds a Record variable of the Moved table.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 58091 "MNC Moved 5734"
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
table 58092 "MNC Host 5734"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; X; Code[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}
page 56979 "MNC Pg 5734"
{
    PageType = Card;
    SourceTable = "MNC Host 5734";
    ApplicationArea = All;
    layout { area(Content) { field(Id; Rec.Id) { } } }
    actions { area(Processing) { action(Act) { } } }
}

pageextension 56568 "MNC PgExtA 5734" extends "MNC Pg 5734"
{
    actions { addlast(Processing) { action(Added) { ObsoleteState = Pending; ObsoleteReason = 'r'; ObsoleteTag = '1.0'; } } }
}

pageextension 56569 "MNC PgExtB 5734" extends "MNC Pg 5734"
{
    actions
    {
        modify(Added)
        {
            trigger OnAfterAction()
            var R: Record "MNC Moved 5734"; begin R.Init(); end;
        }
    }
}
