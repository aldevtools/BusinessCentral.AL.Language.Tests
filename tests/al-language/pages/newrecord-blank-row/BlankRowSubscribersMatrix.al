// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-trigger-onnewrecord
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects: this folder (tables of Data.al, log, pages, test codeunits)
// local object: the pages and the SingleInstance log of the blank-row matrix (second part); each test codeunit opens one page shape
// Probe: al-runner issue 6924; written against BC on the corpus CI matrix (27.5, 28.5, 29.0); every literal asserted below is what that tier produced.
// Existing cases compared (corpus standing rule 4): pages/opennew-findrecord/OpenNewFindRecord.al (OpenNew over an empty table without a view filter, OnFindRecord trace),
//   pages/triggers/FilterChangeNewLine.al (SetValue after a filter on a TestPage) and pages/actions/ActionFilterEmptyView.al (the cursor after an action leaves no row) assert other facts.
//   The cells here assert which of OnNewRecord and OnAfterGetCurrRecord run, how often and in what order, when a page opens over a view that holds no row, and none of them repeats an existing case.
// Facts: a TestPage (or Page.Run / Page.RunModal with a handler) opens a page whose OnOpenPage filters the table to an empty view, and whose
//   OnNewRecord logs or raises. Axes: page type (Card, Document, List, Worksheet, ListPlus), open route, page and repeater Editable, InsertAllowed,
//   SourceTableTemporary, OnFindRecord, error shape (Error text, empty, TestField, ErrorInfo), and the calls after the landing (First, Next, Previous,
//   Last, New, GoToRecord, filter, insert and delete of the last row, Value and SetValue on a row control and on a page variable, Close).
codeunit 54304 "BRX Subscriber"
{
    [EventSubscriber(ObjectType::Page, Page::"BRX C_NoTrig", 'OnOpenPageEvent', '', false, false)]
    local procedure OpenOnCNoTrig(var Rec: Record "BRW Row")
    var
        Log: Codeunit "BRX Log";
    begin
        Log.Step('SubOpen');
        if Log.Hide() then begin
            Rec.FilterGroup(2);
            Rec.SetRange(Id, 100, 200);
            Rec.FilterGroup(0);
        end;
    end;

    [EventSubscriber(ObjectType::Page, Page::"BRX C_NoTrig", 'OnNewRecordEvent', '', false, false)]
    local procedure NewOnCNoTrig(var Rec: Record "BRW Row"; BelowxRec: Boolean; var xRec: Record "BRW Row")
    var
        Log: Codeunit "BRX Log";
    begin
        Log.StepRec('SubNew', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"BRX D_NoTrig", 'OnOpenPageEvent', '', false, false)]
    local procedure OpenOnDNoTrig(var Rec: Record "BRW Row")
    var
        Log: Codeunit "BRX Log";
    begin
        Log.Step('SubOpen');
        if Log.Hide() then begin
            Rec.FilterGroup(2);
            Rec.SetRange(Id, 100, 200);
            Rec.FilterGroup(0);
        end;
    end;

    [EventSubscriber(ObjectType::Page, Page::"BRX D_NoTrig", 'OnNewRecordEvent', '', false, false)]
    local procedure NewOnDNoTrig(var Rec: Record "BRW Row"; BelowxRec: Boolean; var xRec: Record "BRW Row")
    var
        Log: Codeunit "BRX Log";
    begin
        Log.StepRec('SubNew', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"BRX L_NoTrig", 'OnOpenPageEvent', '', false, false)]
    local procedure OpenOnLNoTrig(var Rec: Record "BRW Row")
    var
        Log: Codeunit "BRX Log";
    begin
        Log.Step('SubOpen');
        if Log.Hide() then begin
            Rec.FilterGroup(2);
            Rec.SetRange(Id, 100, 200);
            Rec.FilterGroup(0);
        end;
    end;

    [EventSubscriber(ObjectType::Page, Page::"BRX L_NoTrig", 'OnNewRecordEvent', '', false, false)]
    local procedure NewOnLNoTrig(var Rec: Record "BRW Row"; BelowxRec: Boolean; var xRec: Record "BRW Row")
    var
        Log: Codeunit "BRX Log";
    begin
        Log.StepRec('SubNew', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"BRX W_NoTrig", 'OnOpenPageEvent', '', false, false)]
    local procedure OpenOnWNoTrig(var Rec: Record "BRW Row")
    var
        Log: Codeunit "BRX Log";
    begin
        Log.Step('SubOpen');
        if Log.Hide() then begin
            Rec.FilterGroup(2);
            Rec.SetRange(Id, 100, 200);
            Rec.FilterGroup(0);
        end;
    end;

    [EventSubscriber(ObjectType::Page, Page::"BRX W_NoTrig", 'OnNewRecordEvent', '', false, false)]
    local procedure NewOnWNoTrig(var Rec: Record "BRW Row"; BelowxRec: Boolean; var xRec: Record "BRW Row")
    var
        Log: Codeunit "BRX Log";
    begin
        Log.StepRec('SubNew', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"BRX X_NoTrig", 'OnOpenPageEvent', '', false, false)]
    local procedure OpenOnXNoTrig(var Rec: Record "BRW Row")
    var
        Log: Codeunit "BRX Log";
    begin
        Log.Step('SubOpen');
        if Log.Hide() then begin
            Rec.FilterGroup(2);
            Rec.SetRange(Id, 100, 200);
            Rec.FilterGroup(0);
        end;
    end;

    [EventSubscriber(ObjectType::Page, Page::"BRX X_NoTrig", 'OnNewRecordEvent', '', false, false)]
    local procedure NewOnXNoTrig(var Rec: Record "BRW Row"; BelowxRec: Boolean; var xRec: Record "BRW Row")
    var
        Log: Codeunit "BRX Log";
    begin
        Log.StepRec('SubNew', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"BRX W_Sub", 'OnNewRecordEvent', '', false, false)]
    local procedure NewOnWSub(var Rec: Record "BRW Row"; BelowxRec: Boolean; var xRec: Record "BRW Row")
    var
        Log: Codeunit "BRX Log";
    begin
        Log.StepRec('SubNew', Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"BRX C_Sub", 'OnNewRecordEvent', '', false, false)]
    local procedure NewOnCSub(var Rec: Record "BRW Row"; BelowxRec: Boolean; var xRec: Record "BRW Row")
    var
        Log: Codeunit "BRX Log";
    begin
        Log.StepRec('SubNew', Rec);
    end;

}
