// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/events-in-al
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 84052, 84064, 84065, 84066, 84067 (OVSH *)
// local object: an event publisher and its subscribers are what is under test.
// Probe (al-runner issue 11444): which text Evaluate reads in a subscriber that shows captions.
codeunit 84066 "OVSH Sub"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"OVSH MP", 'Raise', '', false, false)]
    local procedure OnMP(var Value: Option; T: Text; Cmd: Text; var Seen: Text)
    begin
        Act(Value, T, Cmd, Seen);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"OVSH WP", 'Raise', '', false, false)]
    local procedure OnWP(var Value: Option; T: Text; Cmd: Text; var Seen: Text)
    begin
        Act(Value, T, Cmd, Seen);
    end;

    local procedure Act(var Value: Option; T: Text; Cmd: Text; var Seen: Text)
    var
        Ok: Boolean;
    begin
        if Cmd = 'statement' then begin
            Evaluate(Value, T);
            Seen := 'read ' + Format(Value);
            exit;
        end;
        Ok := Evaluate(Value, T);
        Seen := Format(Ok, 0, 9) + ' ' + Format(Value);
    end;
}
