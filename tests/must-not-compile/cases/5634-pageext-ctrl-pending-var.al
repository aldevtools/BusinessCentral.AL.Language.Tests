// @expect AL0797 | Table 'MNC Moved 5634' is moved. Reason: Moved to another app.. Tag: 1.0.
// A page extension: the OnAfterValidate trigger of a modify of a control (base member with ObsoleteState = Pending) holds a Record variable of the Moved table.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 52786 "MNC Moved 5634"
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

table 52787 "MNC Host 5634"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; X; Code[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

page 52788 "MNC Pg 5634"
{
    PageType = Card;
    SourceTable = "MNC Host 5634";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ObsoleteState = Pending; ObsoleteReason = 'r'; ObsoleteTag = '1.0'; }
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

pageextension 52789 "MNC PgExt 5634" extends "MNC Pg 5634"
{
    layout
    {
        modify(Id)
        {
            trigger OnAfterValidate()
            var R: Record "MNC Moved 5634"; begin R.Init(); end;
        }
    }
}
