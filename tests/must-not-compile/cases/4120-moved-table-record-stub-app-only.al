// @expect AL0797 | Table 'LT MV XA Probe Row' is moved. Reason: Moved to AL Language XApp A. Tag: 1.0.
// @depends AL Language XApp B
// Cross-app: the app depends on AL Language XApp B, which holds the Moved stub of table 61178 (MvXbMovedStub.al), and not on
// AL Language XApp A, which holds the live table (MvXaLiveTable.al). A Record variable of the table by name does not compile.
// The same variable in an app that depends on both compiles and runs on the live table:
// tests/al-language/table-objects/moved-tables/MvMovedTableTests.al. Al-runner PR 10276, review finding H1.
// Needs the compiled cross-app fixtures A and B in the symbols folder (CONTRIBUTING.md, "Multi-app fixtures").
codeunit 59120 "MNC MV Stub Only Record"
{
    procedure Touch()
    var
        Row: Record "LT MV XA Probe Row";
    begin
        Row.Id := 1;
    end;
}
