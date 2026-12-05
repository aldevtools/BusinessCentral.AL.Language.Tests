// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ')' expected
// @expect AL0104 | Syntax error, 'end' expected
// @expect AL0111 | Semicolon expected
// Database:: with the id of a table of the same app, in a statement: Database::<id> is not AL syntax for any table (the same four syntax diagnostics; Missing is not reported) (4146 for a Moved
// stub, 3217 in an event subscriber's arguments). Al-runner PR 10276, review round 3.
table 59147 "MNC Db Id Row"
{
    fields
    {
        field(1; Id; Integer) { }
    }
}

codeunit 59148 "MNC Db Id 4147"
{
    procedure TableNo(): Integer
    begin
        Missing := 1;
        exit(Database::59147);
    end;
}
