// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-web-services
// Scope: in-scope
// Fixtures for al-language/platform/web-service-xml/LtWsxTests.al: the object webservices/LtWsxServices.xml of this app
// declares under service names that XApp A declares too, and this app's install-time read of those rows.
// BC versions: 27 - 29

codeunit 65030 "LT WSX XB Target"
{
    procedure Ping(): Text
    begin
        exit('other');
    end;
}

codeunit 65031 "LT WSX XB Seen"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Extension Triggers", 'OnInstallAppPerCompany', '', false, false)]
    local procedure OnInstallPerCompany()
    var
        Seen: Codeunit "LT WSX XA Seen";
    begin
        if Session.GetExecutionContext() = ExecutionContext::Install then
            Seen.Note('XB');
    end;
}
