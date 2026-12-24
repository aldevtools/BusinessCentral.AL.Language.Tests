// @expect AL0104 | Syntax error, ',' expected
// An event subscriber names Codeunit::<id> where no codeunit has the id (al-runner issue 8771). The syntax error is the only
// diagnostic: the missing object of the bare id (case 3219, AL0185) is not reported.
codeunit 50001 "MNC SBI Sub"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::50099, 'OnX', '', false, false)]
    local procedure S()
    begin
    end;
}
