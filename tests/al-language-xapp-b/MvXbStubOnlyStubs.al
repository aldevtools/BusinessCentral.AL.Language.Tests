// Moved stubs of cross-app fixture A's tables 54110 to 54113 (MvXaStubOnlyTables.al), one changed fact each against the pinned
// stub MvXbMovedStub.al: 54110 has no ObsoleteReason, 54111 no ObsoleteTag, 54112 neither, 54113 a procedure of its own. An app
// that depends on this fixture and not on A gets AL0797 for each; the text leaves out the missing part (cases 4136 to 4139,
// al-runner PR 10276, review round 2).
// local object: the Moved stubs themselves are under test.

table 54110 "LT MV XA NoReason Row"
{
    DataClassification = SystemMetadata;
    ObsoleteState = Moved;
    ObsoleteTag = '1.0';
    MovedTo = 'cd6a4292-f27b-4af9-89bc-15a5956f5c71';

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
    ObsoleteState = Moved;
    ObsoleteReason = 'Moved to AL Language XApp A';
    MovedTo = 'cd6a4292-f27b-4af9-89bc-15a5956f5c71';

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
    ObsoleteState = Moved;
    MovedTo = 'cd6a4292-f27b-4af9-89bc-15a5956f5c71';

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
    ObsoleteState = Moved;
    ObsoleteReason = 'Moved to AL Language XApp A';
    ObsoleteTag = '1.0';
    MovedTo = 'cd6a4292-f27b-4af9-89bc-15a5956f5c71';

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    procedure StubValue(): Integer
    begin
        exit(54113);
    end;
}
