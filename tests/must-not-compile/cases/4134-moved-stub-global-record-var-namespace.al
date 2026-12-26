// @expect AL0118 | The name 'Missing' does not exist in the current context
// @depends AL Language XApp B
// Cross-app: A global Record variable with the namespace-qualified name, app on fixture B only: no AL0797 (the undefined name
// Missing is the only diagnostic). Al-runner PR 10276, review round 2.
// Needs the compiled cross-app fixtures in the symbols folder (CONTRIBUTING.md, "Multi-app fixtures").
codeunit 59134 "MNC MV Shape 4134"
{
    var
        Row: Record ALLanguage.MovedProbe."LT MV XA Ns Row";

    procedure Touch()
    begin
        Row.Id := 1;
        Missing := 1;
    end;
}
