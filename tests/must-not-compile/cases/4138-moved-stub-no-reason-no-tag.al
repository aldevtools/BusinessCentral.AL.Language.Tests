// @expect AL0797 | Table 'LT MV XA Bare Row' is moved.
// @depends AL Language XApp B
// Cross-app: A stub with neither ObsoleteReason nor ObsoleteTag (54108), local Record variable by name, app on fixture B only: the
// text ends after 'is moved.' (the compiler appends one space). Al-runner PR 10276, review round 2.
// Needs the compiled cross-app fixtures in the symbols folder (CONTRIBUTING.md, "Multi-app fixtures").
codeunit 59138 "MNC MV Shape 4138"
{
    procedure Touch()
    var
        Row: Record "LT MV XA Bare Row";
    begin
        Row.Id := 1;
    end;
}
