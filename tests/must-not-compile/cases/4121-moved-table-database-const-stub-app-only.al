// @expect AL0797 | Table 'LT MV XA Probe Row' is moved. Reason: Moved to AL Language XApp A. Tag: 1.0.
// @depends AL Language XApp B
// Own claim beside 5539 and 5583: a Database:: constant, not a variable, against a Moved stub that is in a dependency.
// Cross-app: the app depends on AL Language XApp B (the Moved stub of table 61178, MvXbMovedStub.al) and not on AL Language
// XApp A (the live table). Database::"<table>" of the Moved table by name does not compile either; RecordRef.Open(61178) by id
// names no table and compiles. Al-runner PR 10276, review finding H1.
// Needs the compiled cross-app fixtures A and B in the symbols folder (CONTRIBUTING.md, "Multi-app fixtures").
codeunit 59121 "MNC MV Stub Only Database"
{
    procedure TableNo(): Integer
    begin
        exit(Database::"LT MV XA Probe Row");
    end;
}
