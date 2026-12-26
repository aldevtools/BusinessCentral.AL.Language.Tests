// @expect AL0118 | The name 'Missing' does not exist in the current context
// @depends AL Language XApp B
// Cross-app: RecordRef.Open(61178) of the Moved table by id, app on fixture B only: no AL0797 (the undefined name Missing is the
// only diagnostic). Al-runner PR 10276, review round 2.
// Needs the compiled cross-app fixtures in the symbols folder (CONTRIBUTING.md, "Multi-app fixtures").
codeunit 59135 "MNC MV Shape 4135"
{
    procedure RowCount(): Integer
    var
        RecRef: RecordRef;
    begin
        RecRef.Open(61178);
        Missing := 1;
        exit(RecRef.Count());
    end;
}
