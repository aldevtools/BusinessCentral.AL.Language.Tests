// @expect AL0155 | A member of type Action with name 'Id' is already defined in Page 'MNC Pg 5685' by the extension 'Must Not Compile by AL Language (1.0.0.0)'.
// @expect AL0155 | A member of type Field with name 'Id' is already defined in Page 'MNC Pg 5685' by the extension 'Must Not Compile by AL Language (1.0.0.0)'.
// @expect AL0169 | The option value 'Removed' is not valid. Check the enum definition for valid values.
// @expect AL0797 | Table 'MNC Moved 5685' is moved. Reason: Moved to another app.. Tag: 1.0.
// A page extension: the control and the action of the base page share a name (AL0155 on the page, control state none, action state removed); a modify in `actions` holds a Record variable of the Moved table.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 57993 "MNC Moved 5685"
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
table 57994 "MNC Host 5685"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; X; Code[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}
page 56958 "MNC Pg 5685"
{
    PageType = Card;
    SourceTable = "MNC Host 5685";
    ApplicationArea = All;
    layout { area(Content) { field(Id; Rec.Id) { } } }
    actions { area(Processing) { action(Id) { ObsoleteState = Removed; ObsoleteReason = 'r'; ObsoleteTag = '1.0'; } } }
}

pageextension 56543 "MNC PgExt 5685" extends "MNC Pg 5685"
{
    actions
    {
        modify(Id)
        {
            trigger OnAfterAction()
            var R: Record "MNC Moved 5685"; begin R.Init(); end;
        }
    }
}
