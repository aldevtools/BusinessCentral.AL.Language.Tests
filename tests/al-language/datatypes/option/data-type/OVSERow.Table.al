// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/events-in-al
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 84049, 84050, 84053, 84054, 84055 (OVSE *)
// local object: an event publisher and its subscribers are what is under test.
// Probe (al-runner issue 11444): what a var parameter keeps when its subscriber raises an error, per value type.
table 84050 "OVSE Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Txt; Text[50]) { }
        field(3; Num; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}
