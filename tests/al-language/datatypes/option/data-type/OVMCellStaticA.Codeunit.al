// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/option/option-data-type
// Scope: in-scope
// Fixtures used: own objects only
codeunit 89104 "OVM Cell Static A"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"OVM Cell MP", 'E1', '', false, false)]
    local procedure OnPXMPE1(var Value: Option; Mode: Integer; var Seen: Text)
    begin
        Act('A', Value, Mode, Seen);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"OVM Cell MP", 'E2', '', false, false)]
    local procedure OnPXMPE2(var Value: Option; Mode: Integer; var Seen: Text)
    begin
        Act('A', Value, Mode, Seen);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"OVM Cell MP", 'E3', '', false, false)]
    local procedure OnPXMPE3(var Value: Option; Mode: Integer; var Seen: Text)
    begin
        Act('A', Value, Mode, Seen);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"OVM Cell MP", 'SM', '', false, false)]
    local procedure OnPXMPSM(var Value: Option; Mode: Integer; var Seen: Text)
    begin
        Act('A', Value, Mode, Seen);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"OVM Cell WP", 'B1', '', false, false)]
    local procedure OnPXWPB1(var Value: Option; Mode: Integer; var Seen: Text)
    begin
        Act('A', Value, Mode, Seen);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"OVM Cell WP", 'E1', '', false, false)]
    local procedure OnPXWPE1(var Value: Option; Mode: Integer; var Seen: Text)
    begin
        Act('A', Value, Mode, Seen);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"OVM Cell WP", 'E2', '', false, false)]
    local procedure OnPXWPE2(var Value: Option; Mode: Integer; var Seen: Text)
    begin
        Act('A', Value, Mode, Seen);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"OVM Cell WP", 'E3', '', false, false)]
    local procedure OnPXWPE3(var Value: Option; Mode: Integer; var Seen: Text)
    begin
        Act('A', Value, Mode, Seen);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"OVM Cell WP", 'SM', '', false, false)]
    local procedure OnPXWPSM(var Value: Option; Mode: Integer; var Seen: Text)
    begin
        Act('A', Value, Mode, Seen);
    end;


    local procedure Act(Tag: Text; var Value: Option; Mode: Integer; var Seen: Text)
    var
        I: Integer;
    begin
        Seen += Tag + '[' + Format(Value) + '/' + Format(Value, 0, 2) + ']';
        case Mode of
            2:
                Value := 2;
            7:
                Value := 7;
            -1:
                Value := -1;
            90:
                begin
                    Value := 2;
                    Error('boom');
                end;
            100:
                begin
                    I := Value;
                    Value := (I + 1) mod 3;
                end;
        end;
    end;

}
