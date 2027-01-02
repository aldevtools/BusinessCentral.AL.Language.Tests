// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-in-al
// Publishers of the ESX cells (al-runner issues 8557 and 11631) that sit in three apps: extensions here of the table and the page of cross-app
// fixture A (EsxXaObjects.al). The subscribers and the tests are in the main app: tests/al-language/events/general/ExtensionEventSubscriberOtherApp.al.

tableextension 85177 "XB ESX Rec Ext" extends "XA ESX Rec"
{
    [IntegrationEvent(false, false)]
    local procedure OnEsxOtherExtLocal(Id: Integer; Txt: Text)
    begin
    end;
}

pageextension 85178 "XB ESX Card Ext" extends "XA ESX Card"
{
    [IntegrationEvent(false, false)]
    local procedure OnEsxCardOtherExtLocal(Id: Integer; Txt: Text)
    begin
    end;
}
