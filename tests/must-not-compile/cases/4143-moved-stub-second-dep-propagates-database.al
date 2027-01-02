// @expect AL0118 | The name 'Missing' does not exist in the current context
// @depends AL Language XApp B,AL Language XApp U
// Cross-app: An app on fixtures B and U (U propagates fixture A, see 4142): Database::"LT MV XA Probe Row" gets no AL0797 (the
// undefined name Missing is the only diagnostic). Without U the same reference gets AL0797 (4121). Al-runner PR 10276, review
// round 2.
// Needs the compiled cross-app fixtures in the symbols folder (CONTRIBUTING.md, "Multi-app fixtures").
codeunit 59143 "MNC MV Shape 4143"
{
    procedure TableNo(): Integer
    begin
        Missing := 1;
        exit(Database::"LT MV XA Probe Row");
    end;
}
