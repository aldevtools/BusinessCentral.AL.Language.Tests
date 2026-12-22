// @expect AL0797 | Table 'LT MV XA Probe Row' is moved. Reason: Moved to AL Language XApp A. Tag: 1.0.
// @depends AL Language XApp B
// Cross-app: A temporary local Record variable of the Moved table by name, app on fixture B only. Al-runner PR 10276, review round
// 2.
// Needs the compiled cross-app fixtures in the symbols folder (CONTRIBUTING.md, "Multi-app fixtures").
codeunit 59127 "MNC MV Shape 4127"
{
    procedure Touch()
    var
        Row: Record "LT MV XA Probe Row" temporary;
    begin
        Row.Id := 1;
    end;
}
