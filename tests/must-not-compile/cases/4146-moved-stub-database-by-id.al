// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ')' expected
// @expect AL0104 | Syntax error, 'end' expected
// @expect AL0111 | Semicolon expected
// @depends AL Language XApp B
// Cross-app: An app on fixture B only writes Database:: with the id of the Moved stub 61178. Database::<id> is not AL syntax: four syntax diagnostics, and the undefined name Missing is not reported.
// Al-runner PR 10276, review round 3.
// Needs the compiled cross-app fixtures in the symbols folder (CONTRIBUTING.md, "Multi-app fixtures").
codeunit 59146 "MNC MV Shape 4146"
{
    procedure TableNo(): Integer
    begin
        Missing := 1;
        exit(Database::61178);
    end;
}
