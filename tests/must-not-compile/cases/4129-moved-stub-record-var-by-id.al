// @expect AL0797 | Table 'LT MV XA Probe Row' is moved. Reason: Moved to AL Language XApp A. Tag: 1.0.
// @depends AL Language XApp B
// Cross-app: A local Record variable of the Moved table by id (Record 61178), app on fixture B only: the id form gets AL0797 too,
// with the table name. Al-runner PR 10276, review round 2.
// Needs the compiled cross-app fixtures in the symbols folder (CONTRIBUTING.md, "Multi-app fixtures").
codeunit 59129 "MNC MV Shape 4129"
{
    procedure Touch()
    var
        Row: Record 61178;
    begin
        Row.Id := 1;
    end;
}
