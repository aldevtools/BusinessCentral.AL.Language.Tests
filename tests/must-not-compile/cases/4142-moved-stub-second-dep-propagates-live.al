// @expect AL0132 | 'Record "LT MV XA Extra Row"' does not contain a definition for 'Extra'
// @depends AL Language XApp B,AL Language XApp U
// Cross-app: An app on fixtures B and U. B holds the stub of 61183 (with a field Extra the live table lacks) and does not
// propagate; U propagates fixture A. A local Record variable by name gets no AL0797 and binds the live table (Extra does not
// exist), as in 4123 where the app depends on A itself. Al-runner PR 10276, review round 2.
// Needs the compiled cross-app fixtures in the symbols folder (CONTRIBUTING.md, "Multi-app fixtures").
codeunit 59142 "MNC MV Shape 4142"
{
    procedure Touch()
    var
        Row: Record "LT MV XA Extra Row";
    begin
        Row.Extra := 1;
    end;
}
