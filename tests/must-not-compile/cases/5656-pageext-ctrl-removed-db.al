// @expect AL0169 | The option value 'Removed' is not valid.
// A page extension: the OnAfterValidate trigger of a modify of a control (base member with ObsoleteState = Removed) holds `Database::` of the Moved table. AL0797 is not reported for this site: the compiler gives only AL0169 for the Removed control, which hides it.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 53660 "MNC Moved 5656"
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

table 53661 "MNC Host 5656"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; X; Code[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

page 53662 "MNC Pg 5656"
{
    PageType = Card;
    SourceTable = "MNC Host 5656";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ObsoleteState = Removed; ObsoleteReason = 'r'; ObsoleteTag = '1.0'; }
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

pageextension 53663 "MNC PgExt 5656" extends "MNC Pg 5656"
{
    layout
    {
        modify(Id)
        {
            trigger OnAfterValidate()
            begin Message(Format(Database::"MNC Moved 5656")); end;
        }
    }
}
