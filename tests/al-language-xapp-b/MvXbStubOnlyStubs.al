// Moved stubs of cross-app fixture A's tables 54106 to 54109 (MvXaStubOnlyTables.al), one changed fact each against the pinned
// stub MvXbMovedStub.al: 54106 has no ObsoleteReason, 54107 no ObsoleteTag, 54108 neither, 54109 a procedure of its own. An app
// that depends on this fixture and not on A gets AL0797 for each; the text leaves out the missing part (cases 4136 to 4139,
// al-runner PR 10276, review round 2).
// local object: the Moved stubs themselves are under test.

table 54106 "LT MV XA NoReason Row"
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

table 54107 "LT MV XA NoTag Row"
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

table 54108 "LT MV XA Bare Row"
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

table 54109 "LT MV XA Proc Row"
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
        exit(54109);
    end;
}
