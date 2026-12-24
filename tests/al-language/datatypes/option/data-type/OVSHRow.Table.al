// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/events-in-al
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 84052, 84064, 84065, 84066, 84067 (OVSH *)
// local object: an event publisher and its subscribers are what is under test.
// Probe (al-runner issue 11444): which text Evaluate reads in a subscriber that shows captions.
table 84052 "OVSH Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Opt; Option) { OptionMembers = First,Second,Third; OptionCaption = 'One,Two,Three'; }
        field(3; Swap; Option) { OptionMembers = First,Second,Third; OptionCaption = '2,Third,Cap'; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}
