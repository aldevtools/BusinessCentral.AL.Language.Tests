// @expect AL0797 | Table 'LT MV XA Ns Row' is moved. Reason: Moved to AL Language XApp A. Tag: 1.0.
// @depends AL Language XApp B
// Cross-app: A local Record variable by the plain name under `using ALLanguage.MovedProbe;`, app on fixture B only. Al-runner PR
// 10276, review round 2.
// Needs the compiled cross-app fixtures in the symbols folder (CONTRIBUTING.md, "Multi-app fixtures").
namespace ALLanguage.MovedProbe.Consumer;

using ALLanguage.MovedProbe;

codeunit 59132 "MNC MV Shape 4132"
{
    procedure Touch()
    var
        Row: Record "LT MV XA Ns Row";
    begin
        Row.Id := 1;
    end;
}
