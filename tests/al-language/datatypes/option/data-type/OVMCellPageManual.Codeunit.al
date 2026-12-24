// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/option/option-data-type
// Scope: in-scope
// Fixtures used: own objects only
codeunit 83176 "OVM Cell Page Manual"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Page, Page::"OVM Cell Page", 'OnMem', '', false, false)]
    local procedure Mem(var Value: Option; var Seen: Text)
    begin
        Seen += 'P[' + Format(Value) + '/' + Format(Value, 0, 2) + ']';
        Value := 2;
    end;

    [EventSubscriber(ObjectType::Page, Page::"OVM Cell Page", 'OnWith', '', false, false)]
    local procedure With(var Value: Option; var Seen: Text)
    begin
        Seen += 'P[' + Format(Value) + '/' + Format(Value, 0, 2) + ']';
        Value := 2;
    end;
}
