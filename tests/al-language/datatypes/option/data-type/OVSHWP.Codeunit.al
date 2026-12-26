// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/events-in-al
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 84052, 84064, 84065, 84066, 84067 (OVSH *)
// local object: an event publisher and its subscribers are what is under test.
// Probe (al-runner issue 11444): which text Evaluate reads in a subscriber that shows captions.
codeunit 84065 "OVSH WP"
{
    [IntegrationEvent(false, false)]
    procedure Raise(var Value: Option First,Second,Third; T: Text; Cmd: Text; var Seen: Text)
    begin
    end;
}
