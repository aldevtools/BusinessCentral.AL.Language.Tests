// @expect AL0162 | 'OnBeforeAction' is not a valid trigger
// OnBeforeAction is a trigger of a modify of an action; a modify of an action group does not take it.
page 59644 "MNC TN Page 6354"
{
    actions { area(Processing) { group(Grp) { action(Act) { ApplicationArea = All; } } } }
}

pageextension 59645 "MNC TN Page Ext 6354" extends "MNC TN Page 6354"
{
    actions
    {
        modify(Grp)
        {
            trigger OnBeforeAction()
            begin
            end;
        }
    }
}
