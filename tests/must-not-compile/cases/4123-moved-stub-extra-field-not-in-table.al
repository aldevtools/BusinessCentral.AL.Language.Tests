// @expect AL0132 | 'Record "LT MV XA Extra Row"' does not contain a definition for 'Extra'
// @depends AL Language XApp A,AL Language XApp B
// Cross-app: the app depends on both AL Language XApp A (live table 61183, MvXaShapeTables.al) and XApp B (its Moved stub,
// MvXbShapeStubs.al, with a field 3 "Extra" the live table lacks). The table name resolves to the live table, so the stub's
// own field does not exist. Runtime side: tests/al-language/table-objects/moved-tables/MvMovedStubShapes.al.
// Al-runner PR 10276, review finding H1.
// Needs the compiled cross-app fixtures A and B in the symbols folder (CONTRIBUTING.md, "Multi-app fixtures").
codeunit 59123 "MNC MV Stub Extra Field"
{
    procedure Touch()
    var
        Row: Record "LT MV XA Extra Row";
    begin
        Row.Extra := 1;
    end;
}
