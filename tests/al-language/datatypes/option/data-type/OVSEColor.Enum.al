// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/events-in-al
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 84049, 84050, 84053, 84054, 84055 (OVSE *)
// local object: an event publisher and its subscribers are what is under test.
// Probe (al-runner issue 11444): what a var parameter keeps when its subscriber raises an error, per value type.
enum 84049 "OVSE Color"
{
    value(0; Red) { }
    value(1; Green) { }
    value(2; Blue) { }
}
