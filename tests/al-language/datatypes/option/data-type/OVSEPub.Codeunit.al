// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/events-in-al
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 84049, 84050, 84053, 84054, 84055 (OVSE *)
// local object: an event publisher and its subscribers are what is under test.
// Probe (al-runner issue 11444): what a var parameter keeps when its subscriber raises an error, per value type.
codeunit 84053 "OVSE Pub"
{
    [IntegrationEvent(false, false)]
    procedure Scalars(var T: Text; var C: Code[20]; var I: Integer; var B: BigInteger; var D: Decimal; var Bo: Boolean)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure Others(var Da: Date; var Ti: Time; var Dt: DateTime; var Du: Duration; var G: Guid; var E: Enum "OVSE Color")
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure Objects(var R: Record "OVSE Row"; var J: JsonObject; var L: List of [Integer]; var V: Variant)
    begin
    end;
}
