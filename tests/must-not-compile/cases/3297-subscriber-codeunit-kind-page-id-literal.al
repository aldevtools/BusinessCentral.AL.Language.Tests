// @expect AL0104 | Syntax error, ',' expected
// A subscriber of a codeunit event names the codeunit's id as Page::<id>, a word of another object kind (al-runner issue 8771).
codeunit 50000 "MNC SBI Pub"
{
    [IntegrationEvent(false, false)]
    procedure OnX()
    begin
    end;
}

codeunit 50001 "MNC SBI Sub"
{
    [EventSubscriber(ObjectType::Codeunit, Page::50000, 'OnX', '', false, false)]
    local procedure S()
    begin
    end;
}
