// @expect AL0797 | Table 'LT MV XA Ns Row' is moved. Reason: Moved to AL Language XApp A. Tag: 1.0.
// @depends AL Language XApp B
// Cross-app: Database::"LT MV XA Ns Row" by its plain name under `using ALLanguage.MovedProbe;`, app on fixture B only. Al-runner
// PR 10276, review round 2.
// Needs the compiled cross-app fixtures in the symbols folder (CONTRIBUTING.md, "Multi-app fixtures").
namespace ALLanguage.MovedProbe.Consumer;

using ALLanguage.MovedProbe;

codeunit 59131 "MNC MV Shape 4131"
{
    procedure TableNo(): Integer
    begin
        exit(Database::"LT MV XA Ns Row");
    end;
}
