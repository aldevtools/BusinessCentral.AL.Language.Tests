// @expect AL0104 | Syntax error, ',' expected
// An event subscriber names its publisher xmlport as XmlPort::<id> (al-runner issue 8771). The bare id (ObjectType::XmlPort, 50000) compiles.
xmlport 50000 "MNC SBI XmlPort"
{
    schema
    {
        textelement(root) { }
    }

    [IntegrationEvent(false, false)]
    procedure OnX()
    begin
    end;
}

codeunit 50001 "MNC SBI Sub"
{
    [EventSubscriber(ObjectType::XmlPort, XmlPort::50000, 'OnX', '', false, false)]
    local procedure S()
    begin
    end;
}
