// @expect AL0797 | Table 'LT MV XA Probe Row' is moved. Reason: Moved to AL Language XApp A. Tag: 1.0.
// @depends AL Language XApp B
// Cross-app: A global Record variable of the Moved table by name, in an app on fixture B (the stub) and not on A (the live table).
// Al-runner PR 10276, review round 2.
// Needs the compiled cross-app fixtures in the symbols folder (CONTRIBUTING.md, "Multi-app fixtures").
codeunit 59124 "MNC MV Shape 4124"
{
    var
        Row: Record "LT MV XA Probe Row";

    procedure Touch()
    begin
        Row.Id := 1;
    end;
}
