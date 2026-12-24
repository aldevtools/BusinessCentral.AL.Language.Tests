// @expect AL0104 | Syntax error, ',' expected
// An event subscriber names its publisher report as Report::<id> (al-runner issue 8771). The bare id (ObjectType::Report, 50000) compiles.
report 50000 "MNC SBI Report"
{
    ProcessingOnly = true;

    [IntegrationEvent(false, false)]
    procedure OnX()
    begin
    end;
}

codeunit 50001 "MNC SBI Sub"
{
    [EventSubscriber(ObjectType::Report, Report::50000, 'OnX', '', false, false)]
    local procedure S()
    begin
    end;
}
