// @expect AL0155 | A member of type Action with name 'Id' is already defined in Page 'MNC Pg 5686' by the extension 'Must Not Compile by AL Language (1.0.0.0)'.
// @expect AL0155 | A member of type Field with name 'Id' is already defined in Page 'MNC Pg 5686' by the extension 'Must Not Compile by AL Language (1.0.0.0)'.
// @expect AL0169 | The option value 'Removed' is not valid. Check the enum definition for valid values.
// @expect AL0797 | Table 'MNC Moved 5686' is moved. Reason: Moved to another app.. Tag: 1.0.
// A page extension: the control and the action of the base page share a name (AL0155 on the page, control state removed, action state none); a modify in `layout` holds a Record variable of the Moved table.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 57995 "MNC Moved 5686"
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
table 57996 "MNC Host 5686"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; X; Code[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}
page 56959 "MNC Pg 5686"
{
    PageType = Card;
    SourceTable = "MNC Host 5686";
    ApplicationArea = All;
    layout { area(Content) { field(Id; Rec.Id) { ObsoleteState = Removed; ObsoleteReason = 'r'; ObsoleteTag = '1.0'; } } }
    actions { area(Processing) { action(Id) { } } }
}

pageextension 56544 "MNC PgExt 5686" extends "MNC Pg 5686"
{
    layout
    {
        modify(Id)
        {
            trigger OnAfterValidate()
            var R: Record "MNC Moved 5686"; begin R.Init(); end;
        }
    }
}
