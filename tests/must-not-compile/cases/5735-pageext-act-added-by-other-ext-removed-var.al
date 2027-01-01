// @expect AL0169 | The option value 'Removed' is not valid. Check the enum definition for valid values.
// @expect AL0797 | Table 'MNC Moved 5735' is moved. Reason: Moved to another app.. Tag: 1.0.
// An extension adds a page action (state removed) and a second extension of the same object, in the same app, modifies it; the trigger of the modify holds a Record variable of the Moved table.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 58093 "MNC Moved 5735"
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
table 58094 "MNC Host 5735"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; X; Code[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}
page 56980 "MNC Pg 5735"
{
    PageType = Card;
    SourceTable = "MNC Host 5735";
    ApplicationArea = All;
    layout { area(Content) { field(Id; Rec.Id) { } } }
    actions { area(Processing) { action(Act) { } } }
}

pageextension 56570 "MNC PgExtA 5735" extends "MNC Pg 5735"
{
    actions { addlast(Processing) { action(Added) { ObsoleteState = Removed; ObsoleteReason = 'r'; ObsoleteTag = '1.0'; } } }
}

pageextension 56571 "MNC PgExtB 5735" extends "MNC Pg 5735"
{
    actions
    {
        modify(Added)
        {
            trigger OnAfterAction()
            var R: Record "MNC Moved 5735"; begin R.Init(); end;
        }
    }
}
