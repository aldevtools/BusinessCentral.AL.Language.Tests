// Moved stub of cross-app fixture A's table 95845 (MvXaStubOnlyTables.al) in fixture U, which sets propagateDependencies: an app
// that depends on U and not on A still sees A's live table through U. The stub has a field 3 "Stub Note" the live table lacks, so
// a compile case can tell which of the two a name binds (cases 4140 to 4143, al-runner PR 10276, review round 2, H1).
// local object: the Moved stub itself is under test.

table 95845 "LT MV XA Prop Row"
{
    DataClassification = SystemMetadata;
    ObsoleteState = Moved;
    ObsoleteReason = 'Moved to AL Language XApp A';
    ObsoleteTag = '1.0';
    MovedTo = 'cd6a4292-f27b-4af9-89bc-15a5956f5c71';

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; "Stub Note"; Text[30]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}
