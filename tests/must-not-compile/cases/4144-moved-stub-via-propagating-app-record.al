// @expect AL0797 | Table 'LT MV XA Probe Row' is moved. Reason: Moved to AL Language XApp A. Tag: 1.0.
// @depends AL Language XApp V
// Cross-app: An app on fixture V only. V depends on fixture B and sets propagateDependencies; B holds the Moved stub of fixture A's
// table 61178 and does not propagate A. The app sees B's stub through V and does not see A: a local Record variable by name gets
// AL0797, as from an app on B (4120). Al-runner PR 10276, review round 3.
// Needs the compiled cross-app fixtures in the symbols folder (CONTRIBUTING.md, "Multi-app fixtures").
codeunit 59144 "MNC MV Shape 4144"
{
    procedure Touch()
    var
        Row: Record "LT MV XA Probe Row";
    begin
        Row.Id := 1;
    end;
}
