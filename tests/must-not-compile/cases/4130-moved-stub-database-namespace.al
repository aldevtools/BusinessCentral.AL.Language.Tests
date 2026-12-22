// @expect AL0797 | Table 'LT MV XA Ns Row' is moved. Reason: Moved to AL Language XApp A. Tag: 1.0.
// @depends AL Language XApp B
// Cross-app: Database::ALLanguage.MovedProbe."LT MV XA Ns Row" (namespace-qualified) of the Moved stub in MvXbNsStub.al, app on
// fixture B only. Al-runner PR 10276, review round 2.
// Needs the compiled cross-app fixtures in the symbols folder (CONTRIBUTING.md, "Multi-app fixtures").
codeunit 59130 "MNC MV Shape 4130"
{
    procedure TableNo(): Integer
    begin
        exit(Database::ALLanguage.MovedProbe."LT MV XA Ns Row");
    end;
}
