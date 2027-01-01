// @expect AL0797 | Table 'MNC Moved 5715' is moved. Reason: Moved to another app.. Tag: 1.0.
// A page extension: the extended page has ObsoleteState = Pending; the modify of a action in `actions` holds a Record variable of the Moved table.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 58053 "MNC Moved 5715"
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
table 58054 "MNC Host 5715"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; X; Code[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}
page 56968 "MNC Pg 5715"
{
    PageType = Card;
    SourceTable = "MNC Host 5715";
    ApplicationArea = All; ObsoleteState = Pending; ObsoleteReason = 'r'; ObsoleteTag = '1.0';
    layout { area(Content) { field(Id; Rec.Id) { } } }
    actions { area(Processing) { action(Act) { } } }
}

pageextension 56553 "MNC PgExt 5715" extends "MNC Pg 5715"
{
    actions
    {
        modify(Act)
        {
            trigger OnAfterAction()
            var R: Record "MNC Moved 5715"; begin R.Init(); end;
        }
    }
}
