// @expect AL0104 | Syntax error, ',' expected
// An event subscriber names its publisher query as Query::<id> (al-runner issue 8771). The bare id (ObjectType::Query, 50000) compiles.
table 50002 "MNC SBI Row"
{
    fields
    {
        field(1; Id; Integer) { }
    }
}

query 50000 "MNC SBI Query"
{
    elements
    {
        dataitem(Row; "MNC SBI Row")
        {
            column(Id; Id) { }
        }
    }

    [IntegrationEvent(false, false)]
    procedure OnX()
    begin
    end;
}

codeunit 50001 "MNC SBI Sub"
{
    [EventSubscriber(ObjectType::Query, Query::50000, 'OnX', '', false, false)]
    local procedure S()
    begin
    end;
}
