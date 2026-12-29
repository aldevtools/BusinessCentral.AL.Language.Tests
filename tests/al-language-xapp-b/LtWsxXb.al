// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-web-services
// Scope: in-scope
// Fixtures for al-language/platform/web-service-xml/LtWsxTests.al: the object webservices/LtWsxServices.xml of this app
// declares under service names that XApp A declares too.
// BC versions: 27 - 29

codeunit 65030 "LT WSX XB Target"
{
    procedure Ping(): Text
    begin
        exit('other');
    end;
}
