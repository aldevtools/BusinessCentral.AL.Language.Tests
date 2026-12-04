// @expect AL0797 | Table 'LT MV XA Proc Row' is moved. Reason: Moved to AL Language XApp A. Tag: 1.0.
// @depends AL Language XApp B
// Cross-app: A stub with a procedure of its own (54109), local Record variable by name and a call of that procedure, app on
// fixture B only. Al-runner PR 10276, review round 2.
// Needs the compiled cross-app fixtures in the symbols folder (CONTRIBUTING.md, "Multi-app fixtures").
codeunit 59139 "MNC MV Shape 4139"
{
    procedure Touch(): Integer
    var
        Row: Record "LT MV XA Proc Row";
    begin
        exit(Row.StubValue());
    end;
}
