// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-in-al
// Scope: in-scope
// Extensions of base objects of cross-app fixture A (EpkXaObjects.al) that declare the events of the EPK cells whose three objects are in three apps
//   (al-runner issue 8557): base object in A, extension here, subscriber in the main app. Tests: tests/al-language/events/general/ExtensionEventRowBaseKinds.al.
// local object: the app of the extension that declares the event is what the tests check.

pageextension 79967 "XB EPK Document Ext" extends "XA EPK Document"
{
    [IntegrationEvent(false, false)]
    local procedure OnEpkBDocumentLocal(Id: Integer)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnEpkBDocumentPublic(Id: Integer)
    begin
    end;

    [IntegrationEvent(true, false)]
    local procedure OnEpkBDocumentSender(Id: Integer)
    begin
    end;
}

pageextension 79968 "XB EPK Worksheet Ext" extends "XA EPK Worksheet"
{
    [IntegrationEvent(false, false)]
    local procedure OnEpkBWorksheetLocal(Id: Integer)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnEpkBWorksheetPublic(Id: Integer)
    begin
    end;

    [IntegrationEvent(true, false)]
    local procedure OnEpkBWorksheetSender(Id: Integer)
    begin
    end;
}

reportextension 79967 "XB EPK Report Ext" extends "XA EPK Report"
{
    [IntegrationEvent(false, false)]
    local procedure OnEpkBReportLocal(Id: Integer)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnEpkBReportPublic(Id: Integer)
    begin
    end;
}
