// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-close-method
// Scope: Cloud-compatible
// BC versions: 27, 28, 29
// local object: The extension actions differ by the explicit CurrPage.Close call and run on Cards with matching layouts.

pageextension 69695 "PAG Filtered Close Actions" extends "PAG Filtered Close Card"
{
    actions
    {
        addlast(Processing)
        {
            action(PostRow)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Posted := true;
                    Rec.Modify();
                end;
            }
            action(PostAndClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Posted := true;
                    Rec.Modify();
                    CurrPage.Close();
                end;
            }
        }
    }
}

pageextension 69699 "PAG Retained Close Actions" extends "PAG Retained Close Card"
{
    actions
    {
        addlast(Processing)
        {
            action(PostAndClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Posted := true;
                    Rec.Modify();
                    CurrPage.Close();
                end;
            }
        }
    }
}
