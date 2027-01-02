// @expect AL0124 | The property 'ApplicationArea' cannot be used in this context
// @expect AL0124 | The property 'ApplicationArea' cannot be used in this context
// ApplicationArea on an action separator and on an actionref is AL0124.
page 50000 "MNC AA Sep Card"
{
    PageType = Card;

    actions
    {
        area(Processing)
        {
            action(A1) { trigger OnAction() begin end; }
            separator(S1) { ApplicationArea = All; }
        }
        area(Promoted)
        {
            actionref(R1; A1) { ApplicationArea = All; }
        }
    }
}
