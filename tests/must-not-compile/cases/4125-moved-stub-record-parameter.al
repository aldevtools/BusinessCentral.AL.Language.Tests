// @expect AL0797 | Table 'LT MV XA Probe Row' is moved. Reason: Moved to AL Language XApp A. Tag: 1.0.
// @depends AL Language XApp B
// Cross-app: A procedure parameter of type Record of the Moved table by name, app on fixture B only. Al-runner PR 10276, review
// round 2.
// Needs the compiled cross-app fixtures in the symbols folder (CONTRIBUTING.md, "Multi-app fixtures").
codeunit 59125 "MNC MV Shape 4125"
{
    procedure Touch(var Row: Record "LT MV XA Probe Row")
    begin
        Row.Id := 1;
    end;
}
