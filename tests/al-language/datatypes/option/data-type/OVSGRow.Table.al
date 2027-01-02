// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/events-in-al
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 84049, 84050, 84051, 84052 (OVSG *)
// local object: an event publisher and its subscribers are what is under test.
// Probe (al-runner issue 11444): Evaluate and by value in a subscriber that shows the captions of the handed field.
table 84049 "OVSG Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Opt; Option) { OptionMembers = First,Second,Third; }
        field(3; OptCap; Option) { OptionMembers = First,Second,Third; OptionCaption = 'One,Two,Three'; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}
