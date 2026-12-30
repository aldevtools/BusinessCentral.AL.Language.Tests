// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-in-al
// Scope: in-scope
// Fixtures used: base objects of cross-app fixture A (EpkXaObjects.al) and extensions of cross-app fixture B (EpkXbObjects.al).
// Extensions and subscribers of the EPK cells (al-runner issue 8557). Tests: ExtensionEventRowBaseKinds.al.
// local object: the extension that declares the event and the kind of the subscriber codeunit are what the tests check.

pageextension 87332 "EVT EPK Card Ext" extends "XA EPK Card"
{
    [IntegrationEvent(false, false)]
    local procedure OnEpkCardLocal(Id: Integer)
    begin
    end;

    [IntegrationEvent(true, false)]
    local procedure OnEpkCardSender(Id: Integer)
    begin
    end;
}

pageextension 87333 "EVT EPK Document Ext" extends "XA EPK Document"
{
    [IntegrationEvent(false, false)]
    local procedure OnEpkDocumentLocal(Id: Integer)
    begin
    end;

    [IntegrationEvent(true, false)]
    local procedure OnEpkDocumentSender(Id: Integer)
    begin
    end;
}

pageextension 87334 "EVT EPK Worksheet Ext" extends "XA EPK Worksheet"
{
    [IntegrationEvent(false, false)]
    local procedure OnEpkWorksheetLocal(Id: Integer)
    begin
    end;

    [IntegrationEvent(true, false)]
    local procedure OnEpkWorksheetSender(Id: Integer)
    begin
    end;
}

pageextension 87335 "EVT EPK List Ext" extends "XA EPK List"
{
    [IntegrationEvent(false, false)]
    local procedure OnEpkListLocal(Id: Integer)
    begin
    end;

    [IntegrationEvent(true, false)]
    local procedure OnEpkListSender(Id: Integer)
    begin
    end;
}

pageextension 87336 "EVT EPK ListPart Ext" extends "XA EPK ListPart"
{
    [IntegrationEvent(false, false)]
    local procedure OnEpkListPartLocal(Id: Integer)
    begin
    end;

    [IntegrationEvent(true, false)]
    local procedure OnEpkListPartSender(Id: Integer)
    begin
    end;
}

pageextension 87337 "EVT EPK ListPlus Ext" extends "XA EPK ListPlus"
{
    [IntegrationEvent(false, false)]
    local procedure OnEpkListPlusLocal(Id: Integer)
    begin
    end;

    [IntegrationEvent(true, false)]
    local procedure OnEpkListPlusSender(Id: Integer)
    begin
    end;
}

pageextension 87338 "EVT EPK CardPart Ext" extends "XA EPK CardPart"
{
    [IntegrationEvent(false, false)]
    local procedure OnEpkCardPartLocal(Id: Integer)
    begin
    end;

    [IntegrationEvent(true, false)]
    local procedure OnEpkCardPartSender(Id: Integer)
    begin
    end;
}

pageextension 87339 "EVT EPK StandardDialog Ext" extends "XA EPK StandardDialog"
{
    [IntegrationEvent(false, false)]
    local procedure OnEpkStandardDialogLocal(Id: Integer)
    begin
    end;

    [IntegrationEvent(true, false)]
    local procedure OnEpkStandardDialogSender(Id: Integer)
    begin
    end;
}

pageextension 87340 "EVT EPK NavigatePage Ext" extends "XA EPK NavigatePage"
{
    [IntegrationEvent(false, false)]
    local procedure OnEpkNavigatePageLocal(Id: Integer)
    begin
    end;

    [IntegrationEvent(true, false)]
    local procedure OnEpkNavigatePageSender(Id: Integer)
    begin
    end;
}

tableextension 87332 "EVT EPK Rec Ext" extends "XA EPK Rec"
{
    [IntegrationEvent(false, false)]
    local procedure OnEpkTableLocal(Id: Integer)
    begin
    end;

    [IntegrationEvent(true, false)]
    local procedure OnEpkTableSender(Id: Integer)
    begin
    end;
}

reportextension 87332 "EVT EPK Report Ext" extends "XA EPK Report"
{
    [IntegrationEvent(false, false)]
    local procedure OnEpkReportLocal(Id: Integer)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnEpkReportPublic(Id: Integer)
    begin
    end;
}

codeunit 87332 "EVT EPK Plain Subs"
{
    [EventSubscriber(ObjectType::Page, Page::"XA EPK Card", 'OnEpkCardLocal', '', false, false)]
    local procedure CardPageLocal(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK Card", 'OnEpkCardSender', '', false, false)]
    local procedure CardPageSender(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK Document", 'OnEpkDocumentLocal', '', false, false)]
    local procedure DocumentPageLocal(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK Document", 'OnEpkDocumentSender', '', false, false)]
    local procedure DocumentPageSender(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK Worksheet", 'OnEpkWorksheetLocal', '', false, false)]
    local procedure WorksheetPageLocal(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK Worksheet", 'OnEpkWorksheetSender', '', false, false)]
    local procedure WorksheetPageSender(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK List", 'OnEpkListLocal', '', false, false)]
    local procedure ListPageLocal(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK List", 'OnEpkListSender', '', false, false)]
    local procedure ListPageSender(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK ListPart", 'OnEpkListPartLocal', '', false, false)]
    local procedure ListPartPageLocal(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK ListPart", 'OnEpkListPartSender', '', false, false)]
    local procedure ListPartPageSender(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK ListPlus", 'OnEpkListPlusLocal', '', false, false)]
    local procedure ListPlusPageLocal(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK ListPlus", 'OnEpkListPlusSender', '', false, false)]
    local procedure ListPlusPageSender(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK CardPart", 'OnEpkCardPartLocal', '', false, false)]
    local procedure CardPartPageLocal(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK CardPart", 'OnEpkCardPartSender', '', false, false)]
    local procedure CardPartPageSender(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK StandardDialog", 'OnEpkStandardDialogLocal', '', false, false)]
    local procedure StandardDialogPageLocal(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK StandardDialog", 'OnEpkStandardDialogSender', '', false, false)]
    local procedure StandardDialogPageSender(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK NavigatePage", 'OnEpkNavigatePageLocal', '', false, false)]
    local procedure NavigatePagePageLocal(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK NavigatePage", 'OnEpkNavigatePageSender', '', false, false)]
    local procedure NavigatePagePageSender(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Table, Database::"XA EPK Rec", 'OnEpkTableLocal', '', false, false)]
    local procedure TableLocal(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Table, Database::"XA EPK Rec", 'OnEpkTableSender', '', false, false)]
    local procedure TableSender(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Report, Report::"XA EPK Report", 'OnEpkReportLocal', '', false, false)]
    local procedure ReportLocal(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Report, Report::"XA EPK Report", 'OnEpkReportPublic', '', false, false)]
    local procedure ReportPublic(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK Document", 'OnEpkBDocumentLocal', '', false, false)]
    local procedure DocumentPageThreeAppsLocal(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK Document", 'OnEpkBDocumentPublic', '', false, false)]
    local procedure DocumentPageThreeAppsPublic(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK Document", 'OnEpkBDocumentSender', '', false, false)]
    local procedure DocumentPageThreeAppsSender(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK Worksheet", 'OnEpkBWorksheetLocal', '', false, false)]
    local procedure WorksheetPageThreeAppsLocal(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK Worksheet", 'OnEpkBWorksheetPublic', '', false, false)]
    local procedure WorksheetPageThreeAppsPublic(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK Worksheet", 'OnEpkBWorksheetSender', '', false, false)]
    local procedure WorksheetPageThreeAppsSender(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Report, Report::"XA EPK Report", 'OnEpkBReportLocal', '', false, false)]
    local procedure ReportThreeAppsLocal(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Report, Report::"XA EPK Report", 'OnEpkBReportPublic', '', false, false)]
    local procedure ReportThreeAppsPublic(Id: Integer)
    begin
    end;
}

codeunit 87333 "EVT EPK Single Subs"
{
    SingleInstance = true;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK Card", 'OnEpkCardLocal', '', false, false)]
    local procedure CardPageLocal(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK Card", 'OnEpkCardSender', '', false, false)]
    local procedure CardPageSender(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK Document", 'OnEpkDocumentLocal', '', false, false)]
    local procedure DocumentPageLocal(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK Document", 'OnEpkDocumentSender', '', false, false)]
    local procedure DocumentPageSender(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK Worksheet", 'OnEpkWorksheetLocal', '', false, false)]
    local procedure WorksheetPageLocal(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK Worksheet", 'OnEpkWorksheetSender', '', false, false)]
    local procedure WorksheetPageSender(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK List", 'OnEpkListLocal', '', false, false)]
    local procedure ListPageLocal(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK List", 'OnEpkListSender', '', false, false)]
    local procedure ListPageSender(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK ListPart", 'OnEpkListPartLocal', '', false, false)]
    local procedure ListPartPageLocal(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK ListPart", 'OnEpkListPartSender', '', false, false)]
    local procedure ListPartPageSender(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK ListPlus", 'OnEpkListPlusLocal', '', false, false)]
    local procedure ListPlusPageLocal(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK ListPlus", 'OnEpkListPlusSender', '', false, false)]
    local procedure ListPlusPageSender(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK CardPart", 'OnEpkCardPartLocal', '', false, false)]
    local procedure CardPartPageLocal(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK CardPart", 'OnEpkCardPartSender', '', false, false)]
    local procedure CardPartPageSender(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK StandardDialog", 'OnEpkStandardDialogLocal', '', false, false)]
    local procedure StandardDialogPageLocal(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK StandardDialog", 'OnEpkStandardDialogSender', '', false, false)]
    local procedure StandardDialogPageSender(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK NavigatePage", 'OnEpkNavigatePageLocal', '', false, false)]
    local procedure NavigatePagePageLocal(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK NavigatePage", 'OnEpkNavigatePageSender', '', false, false)]
    local procedure NavigatePagePageSender(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Table, Database::"XA EPK Rec", 'OnEpkTableLocal', '', false, false)]
    local procedure TableLocal(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Table, Database::"XA EPK Rec", 'OnEpkTableSender', '', false, false)]
    local procedure TableSender(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Report, Report::"XA EPK Report", 'OnEpkReportLocal', '', false, false)]
    local procedure ReportLocal(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Report, Report::"XA EPK Report", 'OnEpkReportPublic', '', false, false)]
    local procedure ReportPublic(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK Document", 'OnEpkBDocumentLocal', '', false, false)]
    local procedure DocumentPageThreeAppsLocal(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK Document", 'OnEpkBDocumentPublic', '', false, false)]
    local procedure DocumentPageThreeAppsPublic(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK Document", 'OnEpkBDocumentSender', '', false, false)]
    local procedure DocumentPageThreeAppsSender(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK Worksheet", 'OnEpkBWorksheetLocal', '', false, false)]
    local procedure WorksheetPageThreeAppsLocal(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK Worksheet", 'OnEpkBWorksheetPublic', '', false, false)]
    local procedure WorksheetPageThreeAppsPublic(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK Worksheet", 'OnEpkBWorksheetSender', '', false, false)]
    local procedure WorksheetPageThreeAppsSender(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Report, Report::"XA EPK Report", 'OnEpkBReportLocal', '', false, false)]
    local procedure ReportThreeAppsLocal(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Report, Report::"XA EPK Report", 'OnEpkBReportPublic', '', false, false)]
    local procedure ReportThreeAppsPublic(Id: Integer)
    begin
    end;
}

codeunit 87334 "EVT EPK Manual Subs"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK Card", 'OnEpkCardLocal', '', false, false)]
    local procedure CardPageLocal(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK Card", 'OnEpkCardSender', '', false, false)]
    local procedure CardPageSender(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK Document", 'OnEpkDocumentLocal', '', false, false)]
    local procedure DocumentPageLocal(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK Document", 'OnEpkDocumentSender', '', false, false)]
    local procedure DocumentPageSender(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK Worksheet", 'OnEpkWorksheetLocal', '', false, false)]
    local procedure WorksheetPageLocal(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK Worksheet", 'OnEpkWorksheetSender', '', false, false)]
    local procedure WorksheetPageSender(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK List", 'OnEpkListLocal', '', false, false)]
    local procedure ListPageLocal(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK List", 'OnEpkListSender', '', false, false)]
    local procedure ListPageSender(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK ListPart", 'OnEpkListPartLocal', '', false, false)]
    local procedure ListPartPageLocal(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK ListPart", 'OnEpkListPartSender', '', false, false)]
    local procedure ListPartPageSender(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK ListPlus", 'OnEpkListPlusLocal', '', false, false)]
    local procedure ListPlusPageLocal(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK ListPlus", 'OnEpkListPlusSender', '', false, false)]
    local procedure ListPlusPageSender(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK CardPart", 'OnEpkCardPartLocal', '', false, false)]
    local procedure CardPartPageLocal(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK CardPart", 'OnEpkCardPartSender', '', false, false)]
    local procedure CardPartPageSender(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK StandardDialog", 'OnEpkStandardDialogLocal', '', false, false)]
    local procedure StandardDialogPageLocal(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK StandardDialog", 'OnEpkStandardDialogSender', '', false, false)]
    local procedure StandardDialogPageSender(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK NavigatePage", 'OnEpkNavigatePageLocal', '', false, false)]
    local procedure NavigatePagePageLocal(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK NavigatePage", 'OnEpkNavigatePageSender', '', false, false)]
    local procedure NavigatePagePageSender(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Table, Database::"XA EPK Rec", 'OnEpkTableLocal', '', false, false)]
    local procedure TableLocal(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Table, Database::"XA EPK Rec", 'OnEpkTableSender', '', false, false)]
    local procedure TableSender(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Report, Report::"XA EPK Report", 'OnEpkReportLocal', '', false, false)]
    local procedure ReportLocal(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Report, Report::"XA EPK Report", 'OnEpkReportPublic', '', false, false)]
    local procedure ReportPublic(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK Document", 'OnEpkBDocumentLocal', '', false, false)]
    local procedure DocumentPageThreeAppsLocal(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK Document", 'OnEpkBDocumentPublic', '', false, false)]
    local procedure DocumentPageThreeAppsPublic(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK Document", 'OnEpkBDocumentSender', '', false, false)]
    local procedure DocumentPageThreeAppsSender(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK Worksheet", 'OnEpkBWorksheetLocal', '', false, false)]
    local procedure WorksheetPageThreeAppsLocal(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK Worksheet", 'OnEpkBWorksheetPublic', '', false, false)]
    local procedure WorksheetPageThreeAppsPublic(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA EPK Worksheet", 'OnEpkBWorksheetSender', '', false, false)]
    local procedure WorksheetPageThreeAppsSender(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Report, Report::"XA EPK Report", 'OnEpkBReportLocal', '', false, false)]
    local procedure ReportThreeAppsLocal(Id: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Report, Report::"XA EPK Report", 'OnEpkBReportPublic', '', false, false)]
    local procedure ReportThreeAppsPublic(Id: Integer)
    begin
    end;
}
