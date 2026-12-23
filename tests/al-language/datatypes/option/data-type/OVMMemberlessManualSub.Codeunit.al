// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/option/option-data-type
// Scope: in-scope
// Fixtures used: OVM Memberless Publisher (OVMMemberlessPublisher.Codeunit.al)
// local object: a manual subscriber whose `var` Option parameter has no members is what is under test.
codeunit 75218 "OVM Memberless Manual Sub"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"OVM Memberless Publisher", 'OnManualOnly', '', false, false)]
    local procedure HandleManual(var Value: Option; Write: Integer; var Seen: Text)
    begin
        Seen += '[m:' + Format(Value) + '|' + Format(Value, 0, 2);
        if Write <> 0 then begin
            Value := Write;
            Seen += '>' + Format(Value) + '|' + Format(Value, 0, 2);
        end;
        Seen += ']';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"OVM Memberless Publisher", 'OnStaticAndManual', '', false, false)]
    local procedure HandleBoth(var Value: Option; Write: Integer; var Seen: Text)
    begin
        Seen += '[m:' + Format(Value) + '|' + Format(Value, 0, 2);
        if Write <> 0 then begin
            Value := Write;
            Seen += '>' + Format(Value) + '|' + Format(Value, 0, 2);
        end;
        Seen += ']';
    end;
}
