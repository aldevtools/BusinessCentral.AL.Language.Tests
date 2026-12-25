// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/option/option-data-type
// Scope: in-scope
// Fixtures used: own objects only
codeunit 89124 "OVM Cell Hop Sub"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"OVM Cell Hop Pub", 'PlainEvent', '', false, false)]
    local procedure OnPlain(var Value: Option; Mode: Integer; var Seen: Text)
    begin
        Act(Value, Mode, Seen);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"OVM Cell Hop Pub", 'BusinessEvent', '', false, false)]
    local procedure OnBusiness(var Value: Option; Mode: Integer; var Seen: Text)
    begin
        Act(Value, Mode, Seen);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"OVM Cell Hop Pub", 'InternalEvent', '', false, false)]
    local procedure OnInternal(var Value: Option; Mode: Integer; var Seen: Text)
    begin
        Act(Value, Mode, Seen);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"OVM Cell Hop Pub", 'SenderEvent', '', false, false)]
    local procedure OnSender(var Value: Option; Mode: Integer; var Seen: Text)
    begin
        Act(Value, Mode, Seen);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"OVM Cell Hop Pub", 'IsolatedEvent', '', false, false)]
    local procedure OnIsolated(var Value: Option; Mode: Integer; var Seen: Text)
    begin
        Act(Value, Mode, Seen);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"OVM Cell Hop Pub", 'SecondEvent', '', false, false)]
    local procedure OnSecond(var Value: Option; Mode: Integer; var Seen: Text)
    begin
        Act(Value, Mode, Seen);
    end;

    [EventSubscriber(ObjectType::Page, Page::"OVM Cell Hop Page", 'PageEvent', '', false, false)]
    local procedure OnPage(var Value: Option; Mode: Integer; var Seen: Text)
    begin
        Act(Value, Mode, Seen);
    end;

    local procedure Act(var Value: Option; Mode: Integer; var Seen: Text)
    begin
        Seen += '[' + Format(Value) + '/' + Format(Value, 0, 2) + ']';
        case Mode of
            2:
                Value := 2;
            7:
                Value := 7;
            90:
                begin
                    Value := 2;
                    Error('boom');
                end;
        end;
    end;
}
