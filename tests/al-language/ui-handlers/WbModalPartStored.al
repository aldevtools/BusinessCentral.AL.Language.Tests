// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-onqueryclosepage-trigger
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal-method
// Scope: in-scope
// Fixtures used: LT WB Close Trace (codeunit 90602); table "ALT Shape 28" (shared fixture)
// local object: the ListPart of the part kind Stored of the non-lookup close cells: same OnQueryClosePage trace as
//   LT WB Modal Part (page 90603), a stored source table and no OnOpenPage (no row inserted).
//   No test inserts a row into the stored table "ALT Shape 28"; a test that does must DeleteAll() it first.

page 90615 "LT WB Modal Part Stored"
{
    PageType = ListPart;
    SourceTable = "ALT Shape 28";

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
