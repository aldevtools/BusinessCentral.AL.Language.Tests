// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/option/option-data-type
// Scope: in-scope
// Fixtures used: own objects only
codeunit 83171 "OVM Cell Manual A"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"OVM Cell MP", 'SM', '', false, false)]
    local procedure OnPXMPSM(var Value: Option; Mode: Integer; var Seen: Text)
    begin
        Act('MA', Value, Mode, Seen);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"OVM Cell MP", 'AM', '', false, false)]
    local procedure OnPXMPAM(var Value: Option; Mode: Integer; var Seen: Text)
    begin
        Act('MA', Value, Mode, Seen);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"OVM Cell WP", 'SM', '', false, false)]
    local procedure OnPXWPSM(var Value: Option; Mode: Integer; var Seen: Text)
    begin
        Act('MA', Value, Mode, Seen);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"OVM Cell WP", 'AM', '', false, false)]
    local procedure OnPXWPAM(var Value: Option; Mode: Integer; var Seen: Text)
    begin
        Act('MA', Value, Mode, Seen);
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
