// @expect AL0132 | 'Record "LT MV XA Prop Row"' does not contain a definition for 'Stub Note'
// @depends AL Language XApp U
// Cross-app: An app on fixture U only. U holds the Moved stub of 95845 and sets propagateDependencies, so the app also sees
// fixture A's live table: a local Record variable by name gets no AL0797 and binds the live table (the stub's own field "Stub
// Note" does not exist). Al-runner PR 10276, review round 2.
// Needs the compiled cross-app fixtures in the symbols folder (CONTRIBUTING.md, "Multi-app fixtures").
codeunit 59140 "MNC MV Shape 4140"
{
    procedure Touch()
    var
        Row: Record "LT MV XA Prop Row";
    begin
        Row."Stub Note" := 'x';
    end;
}
