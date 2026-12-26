// @expect AL0797 | Table 'LT MV XA Probe Row' is moved. Reason: Moved to AL Language XApp A. Tag: 1.0.
// @depends AL Language XApp V
// Cross-app: An app on fixture V only (V propagates fixture B, B does not propagate fixture A): Database:: with the stub's plain
// name gets AL0797, as from an app on B (4121). Al-runner PR 10276, review round 3.
// Needs the compiled cross-app fixtures in the symbols folder (CONTRIBUTING.md, "Multi-app fixtures").
codeunit 59145 "MNC MV Shape 4145"
{
    procedure TableNo(): Integer
    begin
        exit(Database::"LT MV XA Probe Row");
    end;
}
