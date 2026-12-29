// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-setfilter-method
// local object: the test checks what these pages, their events and the callers of the procedures that raise them do to TestPage.Filter.SetFilter
// Page extensions and event subscribers of the WFC cells (al-runner issue 6924) for the pages of cross-app fixture A (WfcXaObjects.al). The tests
// are in the main app: tests/al-language/testpage/filters/ExtendedWorksheetEventCallerFilterTests.al.

pageextension 54120 "XB WFC Ext None Ext" extends "XA WFC Ext None"
{
    procedure "XB WFC AddCriteria"()
    begin
        OnAddCriteria(Rec);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnAddCriteria(var Line: Record "XA WFC Line")
    begin
    end;
}

pageextension 54121 "XB WFC Ext Test Ext" extends "XA WFC Ext Test"
{
    procedure "XB WFC AddCriteria"()
    begin
        OnAddCriteria(Rec);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnAddCriteria(var Line: Record "XA WFC Line")
    begin
    end;
}

pageextension 54122 "XB WFC Ext Page Ext" extends "XA WFC Ext Page"
{
    procedure "XB WFC AddCriteria"()
    begin
        OnAddCriteria(Rec);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnAddCriteria(var Line: Record "XA WFC Line")
    begin
    end;
}

// The action of another page: it calls the procedure of the extension of "XA WFC Ext Page" and opens that page
pageextension 54123 "XB WFC Launcher Ext" extends "XA WFC Launcher"
{
    actions
    {
        addlast(Processing)
        {
            action("XB WFC OpenExt")
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Host: Page "XA WFC Ext Page";
                begin
                    Host."XB WFC AddCriteria"();
                    Host.Run();
                end;
            }
        }
    }
}

codeunit 54120 "XB WFC Subscribers"
{
    [EventSubscriber(ObjectType::Page, Page::"XA WFC Own None", 'OnClearFilters', '', false, false)]
    local procedure OnClearFiltersOwnNone(var Line: Record "XA WFC Line")
    var
        Log: Codeunit "XA WFC Log";
    begin
        Log.Add('Own');
    end;


    [EventSubscriber(ObjectType::Page, Page::"XA WFC Own Test", 'OnClearFilters', '', false, false)]
    local procedure OnClearFiltersOwnTest(var Line: Record "XA WFC Line")
    var
        Log: Codeunit "XA WFC Log";
    begin
        Log.Add('Own');
    end;


    [EventSubscriber(ObjectType::Page, Page::"XA WFC Own Page", 'OnClearFilters', '', false, false)]
    local procedure OnClearFiltersOwnPage(var Line: Record "XA WFC Line")
    var
        Log: Codeunit "XA WFC Log";
    begin
        Log.Add('Own');
    end;


    [EventSubscriber(ObjectType::Page, Page::"XA WFC Ext None", 'OnAddCriteria', '', false, false)]
    local procedure OnAddCriteriaExtNone(var Line: Record "XA WFC Line")
    var
        Log: Codeunit "XA WFC Log";
    begin
        Log.Add('Ext');
    end;


    [EventSubscriber(ObjectType::Page, Page::"XA WFC Ext Test", 'OnAddCriteria', '', false, false)]
    local procedure OnAddCriteriaExtTest(var Line: Record "XA WFC Line")
    var
        Log: Codeunit "XA WFC Log";
    begin
        Log.Add('Ext');
    end;


    [EventSubscriber(ObjectType::Page, Page::"XA WFC Ext Page", 'OnAddCriteria', '', false, false)]
    local procedure OnAddCriteriaExtPage(var Line: Record "XA WFC Line")
    var
        Log: Codeunit "XA WFC Log";
    begin
        Log.Add('Ext');
    end;
}
