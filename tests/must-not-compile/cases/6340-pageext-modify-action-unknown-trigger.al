// @expect AL0162 | 'OnAction' is not a valid trigger
// A modify of an action in a page extension does not take OnAction.
page 59619 "MNC TN Page 6340"
{
    actions { area(Processing) { action(Act) { ApplicationArea = All; } } }
}

pageextension 59620 "MNC TN Page Ext 6340" extends "MNC TN Page 6340"
{
    actions
    {
        modify(Act)
        {
            trigger OnAction()
            begin
            end;
        }
    }
}
