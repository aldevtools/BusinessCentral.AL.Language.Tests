// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-onqueryclosepage-trigger
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal-method
// Scope: in-scope
// Fixtures used: LT WB Modal Part NoRow (page 90614), LT WB Close Trace (codeunit 90602)
// local object: the Card twin of LT WB Modal Worksheet (page 90604) with the part kind TempNoRow, so the non-lookup close cells of
//   WbModalHandlerCloseTests.al cross the page type and the part kind; same OnQueryClosePage trace, same error action.

page 90612 "LT WB Modal Card NoRow"
{
    PageType = Card;

    layout
    {
        area(Content)
        {
            part(Lines; "LT WB Modal Part NoRow")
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
