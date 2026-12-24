// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/events-in-al
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 84049, 84051, 84056, 84057, 84058, 84059, 84060, 84061, 84062, 84063 (OVSF *)
// local object: an event publisher and its subscribers are what is under test.
// Probe (al-runner issue 11444): what a var parameter keeps when its subscriber raises an error, more types, publishers and paths.
codeunit 84060 "OVSF Sub B"
{
    var
        A: Codeunit "OVSF Sub A";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"OVSF Pub", 'Plain', '', false, false)]
    local procedure OnPlain(Mode: Text; var T: Text; var I: Integer)
    begin
        A.Act('b', Mode, T, I);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"OVSF Pub", 'Isolated', '', false, false)]
    local procedure OnIsolated(Mode: Text; var T: Text; var I: Integer)
    begin
        A.Act('b', Mode, T, I);
    end;
}
