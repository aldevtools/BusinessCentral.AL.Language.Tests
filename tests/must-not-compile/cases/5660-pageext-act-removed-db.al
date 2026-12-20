// @expect AL0169 | The option value 'Removed' is not valid.
// A page extension: the OnAfterAction trigger of a modify of an action (base member with ObsoleteState = Removed) holds `Database::` of the Moved table. AL0797 is not reported for this site: the compiler gives only AL0169 for the Removed action, which hides it.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 53676 "MNC Moved 5660"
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

table 53677 "MNC Host 5660"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; X; Code[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

page 53678 "MNC Pg 5660"
{
    PageType = Card;
    SourceTable = "MNC Host 5660";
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
            action(Act) { ObsoleteState = Removed; ObsoleteReason = 'r'; ObsoleteTag = '1.0'; }
        }
    }
}

pageextension 53679 "MNC PgExt 5660" extends "MNC Pg 5660"
{
    actions
    {
        modify(Act)
        {
            trigger OnAfterAction()
            begin Message(Format(Database::"MNC Moved 5660")); end;
        }
    }
}
