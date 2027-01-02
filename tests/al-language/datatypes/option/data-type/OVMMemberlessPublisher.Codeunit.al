// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/option/option-data-type
// Scope: in-scope
// Fixtures used: none
// local object: integration events whose `var` Option parameter has no members are what is under test.
codeunit 75216 "OVM Memberless Publisher"
{
    [IntegrationEvent(false, false)]
    procedure OnStatic(var Value: Option; Write: Integer; var Seen: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnManualOnly(var Value: Option; Write: Integer; var Seen: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnStaticAndManual(var Value: Option; Write: Integer; var Seen: Text)
    begin
    end;
}
