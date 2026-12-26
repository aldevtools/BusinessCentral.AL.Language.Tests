// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/option/option-data-type
// Scope: in-scope
// Fixtures used: OVM Memberless Publisher (OVMMemberlessPublisher.Codeunit.al)
// local object: a static subscriber whose `var` Option parameter has no members is what is under test.
codeunit 75217 "OVM Memberless Static Sub"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"OVM Memberless Publisher", 'OnStatic', '', false, false)]
    local procedure HandleStatic(var Value: Option; Write: Integer; var Seen: Text)
    begin
        Seen += '[s:' + Format(Value) + '|' + Format(Value, 0, 2);
        if Write <> 0 then begin
            Value := Write;
            Seen += '>' + Format(Value) + '|' + Format(Value, 0, 2);
        end;
        Seen += ']';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"OVM Memberless Publisher", 'OnStaticAndManual', '', false, false)]
    local procedure HandleBoth(var Value: Option; Write: Integer; var Seen: Text)
    begin
        Seen += '[s:' + Format(Value) + '|' + Format(Value, 0, 2);
        if Write <> 0 then begin
            Value := Write;
            Seen += '>' + Format(Value) + '|' + Format(Value, 0, 2);
        end;
        Seen += ']';
    end;
}
