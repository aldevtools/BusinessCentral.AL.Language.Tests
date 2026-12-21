// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-onqueryclosepage-trigger
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal-method
// Scope: in-scope
// Fixtures used: LT WB Modal Part Stored (page 90615), LT WB Close Trace (codeunit 90602)
// local object: the Card twin of LT WB Modal Worksheet (page 90604) with the part kind Stored, so the non-lookup close cells of
//   WbModalHandlerCloseTests.al cross the page type and the part kind; same OnQueryClosePage trace, same error action.

page 90613 "LT WB Modal Card Stored"
{
    PageType = Card;

    layout
    {
        area(Content)
        {
            part(Lines; "LT WB Modal Part Stored")
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RaisePageError)
            {
                ApplicationArea = All;
                Caption = 'Raise Page Error';

                trigger OnAction()
                begin
                    Error('Page failure');
                end;
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        CloseTrace: Codeunit "LT WB Close Trace";
    begin
        CloseTrace.Add('Page', CloseAction);
        exit(CloseTrace.IsCloseAllowed());
    end;
}
