// A Card without a source table that holds the part and calls its procedure from an action.
namespace Repro.PartFilterNoSource;

page 69832 "Repro NoSrc Host"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = Administration;

    layout
    {
        area(Content)
        {
            part(Lines; "Repro NoSrc Lines")
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Build)
            {
                ApplicationArea = All;
                Caption = 'Build';

                trigger OnAction()
                begin
                    CurrPage.Lines.Page.Refill();
                end;
            }
        }
    }
}
