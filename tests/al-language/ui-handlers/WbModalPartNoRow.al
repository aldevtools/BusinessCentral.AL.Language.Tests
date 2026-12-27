// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-onqueryclosepage-trigger
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal-method
// Scope: in-scope
// Fixtures used: LT WB Close Trace (codeunit 90602); table "ALT Shape 28" (shared fixture)
// local object: the ListPart of the part kind TempNoRow of the non-lookup close cells: same OnQueryClosePage trace as
//   LT WB Modal Part (page 90603), a temporary source table and no OnOpenPage (no row inserted).

page 90614 "LT WB Modal Part NoRow"
{
    PageType = ListPart;
    SourceTable = "ALT Shape 28";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("Entry No."; Rec."Entry No.")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        CloseTrace: Codeunit "LT WB Close Trace";
    begin
        CloseTrace.Add('Part', CloseAction);
        exit(CloseTrace.IsCloseAllowed());
    end;
}
