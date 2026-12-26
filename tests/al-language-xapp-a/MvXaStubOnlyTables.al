// Live tables of cross-app fixture A whose Moved stubs are in other fixtures, one changed fact each against the pinned pair
// (MvXaLiveTable.al / MvXbMovedStub.al): fixture B holds the stubs of 54110 (no ObsoleteReason), 54111 (no ObsoleteTag), 54112
// (neither) and 54113 (a procedure of its own) (MvXbStubOnlyStubs.al); fixture U, which sets propagateDependencies, holds the stub
// of 95845 (MvXuPropagatedStub.al). Compile cases: tests/must-not-compile/cases/4131 to 4137 and 4139 to 4143 (al-runner PR 10276, review round 2).
// local object: the owner app of the tables is under test.

table 54110 "LT MV XA NoReason Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 54111 "LT MV XA NoTag Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 54112 "LT MV XA Bare Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 54113 "LT MV XA Proc Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 95845 "LT MV XA Prop Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}
