// @expect AL0797 | Table 'LT MV XA NoTag Row' is moved. Reason: Moved to AL Language XApp A.
// @depends AL Language XApp B
// Cross-app: A stub without ObsoleteTag (54107), local Record variable by name, app on fixture B only: the text has no Tag part.
// Al-runner PR 10276, review round 2.
// Needs the compiled cross-app fixtures in the symbols folder (CONTRIBUTING.md, "Multi-app fixtures").
codeunit 59137 "MNC MV Shape 4137"
{
    procedure Touch()
    var
        Row: Record "LT MV XA NoTag Row";
    begin
        Row.Id := 1;
    end;
}
