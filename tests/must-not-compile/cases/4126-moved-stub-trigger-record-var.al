// @expect AL0797 | Table 'LT MV XA Probe Row' is moved. Reason: Moved to AL Language XApp A. Tag: 1.0.
// @depends AL Language XApp B
// Cross-app: A local Record variable of the Moved table by name in the OnRun trigger, app on fixture B only. Al-runner PR 10276,
// review round 2.
// Needs the compiled cross-app fixtures in the symbols folder (CONTRIBUTING.md, "Multi-app fixtures").
codeunit 59126 "MNC MV Shape 4126"
{
    trigger OnRun()
    var
        Row: Record "LT MV XA Probe Row";
    begin
        Row.Id := 1;
    end;
}
