// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/events-in-al
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 84049, 84050, 84051, 84052 (OVSG *)
// local object: an event publisher and its subscribers are what is under test.
// Probe (al-runner issue 11444): Evaluate and by value in a subscriber that shows the captions of the handed field.
codeunit 84051 "OVSG Sub"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"OVSG MP", 'Raise', '', false, false)]
    local procedure OnMP(var Value: Option; Cmd: Text; var Seen: Text)
    begin
        Act(Value, Cmd, Seen);
        if Cmd = 'here' then
            Seen := Show(Evaluate(Value, 'Three'), Value);
        if Cmd = 'here name' then
            Seen := Show(Evaluate(Value, 'Third'), Value);
        if Cmd = 'by value here' then
            ByValue(Value, Seen);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"OVSG WP", 'Raise', '', false, false)]
    local procedure OnWP(var Value: Option; Cmd: Text; var Seen: Text)
    begin
        Act(Value, Cmd, Seen);
        if Cmd = 'here' then
            Seen := Show(Evaluate(Value, 'Three'), Value);
        if Cmd = 'here name' then
            Seen := Show(Evaluate(Value, 'Third'), Value);
        if Cmd = 'by value here' then
            ByValue(Value, Seen);
    end;

    local procedure Act(var Value: Option; Cmd: Text; var Seen: Text)
    var
        L: Option;
        M: Option First,Second,Third;
        V: Variant;
        Ok: Boolean;
    begin
        case Cmd of
            'eval caption':
                begin
                    Ok := Evaluate(Value, 'Three');
                    Seen := Show(Ok, Value);
                end;
            'eval name':
                begin
                    Ok := Evaluate(Value, 'Third');
                    Seen := Show(Ok, Value);
                end;
            'eval number':
                begin
                    Ok := Evaluate(Value, '2');
                    Seen := Show(Ok, Value);
                end;
            'by value':
                ByValue(Value, Seen);
            'by value members':
                ByValueMembers(Value, Seen);
            'by value eval caption':
                Seen := ByValueEval(Value, 'Three');
            'by value eval name':
                Seen := ByValueEval(Value, 'Third');
            'local':
                begin
                    L := Value;
                    Seen := Format(L) + '/' + Format(L, 0, 2);
                end;
            'local members':
                begin
                    M := Value;
                    Seen := Format(M) + '/' + Format(M, 0, 2);
                end;
            'variant':
                begin
                    V := Value;
                    Seen := Format(V);
                end;
            'strsubstno':
                Seen := StrSubstNo('%1', Value);
        end;
    end;

    local procedure ByValue(Value: Option; var Seen: Text)
    begin
        Seen := Format(Value) + '/' + Format(Value, 0, 2);
    end;

    local procedure ByValueMembers(Value: Option First,Second,Third; var Seen: Text)
    begin
        Seen := Format(Value) + '/' + Format(Value, 0, 2);
    end;

    local procedure ByValueEval(Value: Option; T: Text): Text
    var
        Ok: Boolean;
    begin
        Ok := Evaluate(Value, T);
        exit(Show(Ok, Value));
    end;

    local procedure Show(Ok: Boolean; Value: Option): Text
    begin
        exit(Format(Ok, 0, 9) + ' ' + Format(Value, 0, 2));
    end;
}
