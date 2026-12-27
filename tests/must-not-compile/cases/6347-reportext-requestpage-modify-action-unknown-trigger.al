// @expect AL0162 | 'OnAction' is not a valid trigger
// A modify of a request page action in a report extension does not take OnAction.
report 59632 "MNC TN Report 6347"
{
    requestpage
    {
        actions { area(Processing) { action(Act) { ApplicationArea = All; } } }
    }
}

reportextension 59633 "MNC TN Report Ext 6347" extends "MNC TN Report 6347"
{
    requestpage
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
}
