// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-trigger-onnewrecord
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects: this folder (tables, log, pages, test codeunits)
// local object: the pages and the SingleInstance log of the blank-row probe; each test codeunit opens one page shape
// Probe: al-runner issue 6924; written against BC on the corpus CI matrix (27.5, 28.5, 29.0); every literal asserted below is what that tier produced.
// Facts: a TestPage (or Page.Run / Page.RunModal with a handler) opens a page whose OnOpenPage filters the table to an empty view, and whose
//   OnNewRecord logs or raises. Axes: page type, the repeater property Editable, the page's own Editable (property, CurrPage.Editable), open mode,
//   error shape, rows outside the view, AfterGetCurrRecord, system parts, CurrPage.Update, a subscriber that empties the view, calls after the open.
codeunit 75043 "BRW Subscriber"
{
    [EventSubscriber(ObjectType::Page, Page::"BRW W_E0_Subs", 'OnOpenPageEvent', '', false, false)]
    local procedure OnWE0Subs(var Rec: Record "BRW Row")
    var
        Log: Codeunit "BRW Log";
    begin
        Log.Step('SubOpen');
        if Log.Hide() then begin
            Rec.FilterGroup(2);
            Rec.SetRange(Id, 100, 200);
            Rec.FilterGroup(0);
        end;
    end;

    [EventSubscriber(ObjectType::Page, Page::"BRW W_E5_Subs", 'OnOpenPageEvent', '', false, false)]
    local procedure OnWE5Subs(var Rec: Record "BRW Row")
    var
        Log: Codeunit "BRW Log";
    begin
        Log.Step('SubOpen');
        if Log.Hide() then begin
            Rec.FilterGroup(2);
            Rec.SetRange(Id, 100, 200);
            Rec.FilterGroup(0);
        end;
    end;

}
