// @expect AL0797 | Table 'LT MV XA NoReason Row' is moved. Tag: 1.0.
// @depends AL Language XApp B
// Cross-app: A stub without ObsoleteReason (54106, MvXbStubOnlyStubs.al), local Record variable by name, app on fixture B only:
// the text has no Reason part. Al-runner PR 10276, review round 2.
// Needs the compiled cross-app fixtures in the symbols folder (CONTRIBUTING.md, "Multi-app fixtures").
codeunit 59136 "MNC MV Shape 4136"
{
    procedure Touch()
    var
        Row: Record "LT MV XA NoReason Row";
    begin
        Row.Id := 1;
    end;
}
