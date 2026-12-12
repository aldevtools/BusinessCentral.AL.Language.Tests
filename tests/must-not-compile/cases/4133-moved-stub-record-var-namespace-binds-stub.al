// @expect AL0118 | The name 'Missing' does not exist in the current context
// @depends AL Language XApp B
// Cross-app: A local Record variable with the namespace-qualified name ALLanguage.MovedProbe."LT MV XA Ns Row", app on fixture B
// only: no AL0797. The name binds the stub (its own field "Stub Note" is known). The undefined name Missing is the only
// diagnostic: it makes the case fail to compile, and shows that nothing else is reported. Al-runner PR 10276, review round 2.
// Needs the compiled cross-app fixtures in the symbols folder (CONTRIBUTING.md, "Multi-app fixtures").
codeunit 59133 "MNC MV Shape 4133"
{
    procedure Touch()
    var
        Row: Record ALLanguage.MovedProbe."LT MV XA Ns Row";
    begin
        Row."Stub Note" := 'x';
        Missing := 1;
    end;
}
