// @expect AL0797 | Table 'LT MV XA Trigger Row' is moved. Reason: Moved to AL Language XApp A. Tag: 1.0.
// @depends AL Language XApp B
// Cross-app: the app depends on AL Language XApp B only. Table 61182's Moved stub there has its own OnInsert trigger
// (MvXbShapeStubs.al); a Record variable of it by name does not compile, as for the stub without code (case 4120).
// Al-runner PR 10276, review finding H1.
// Needs the compiled cross-app fixtures A and B in the symbols folder (CONTRIBUTING.md, "Multi-app fixtures").
codeunit 59122 "MNC MV Stub Only Trigger"
{
    procedure Touch()
    var
        Row: Record "LT MV XA Trigger Row";
    begin
        Row.Id := 1;
    end;
}
