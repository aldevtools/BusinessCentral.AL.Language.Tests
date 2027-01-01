// @expect AL0118 | The name 'Missing' does not exist in the current context
// @depends AL Language XApp U
// Cross-app: An app on fixture U only (propagateDependencies, see 4140): Database::"LT MV XA Prop Row" gets no AL0797 (the
// undefined name Missing is the only diagnostic). Al-runner PR 10276, review round 2.
// Needs the compiled cross-app fixtures in the symbols folder (CONTRIBUTING.md, "Multi-app fixtures").
codeunit 59141 "MNC MV Shape 4141"
{
    procedure TableNo(): Integer
    begin
        Missing := 1;
        exit(Database::"LT MV XA Prop Row");
    end;
}
