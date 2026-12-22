// Moved stubs of cross-app fixture A's tables 61182, 61183 and 61172 (MvXaShapeTables.al), each changed in one fact against the
// live table (the pinned pair MvXaLiveTable.al / MvXbMovedStub.al has none): 61182 has its own OnInsert trigger, 61183 has a field
// (3, Extra) the live table lacks, 61172 declares Name as Code[20] where the live table has Text[30]. All three compile and publish.
// Test: tests/al-language/table-objects/moved-tables/MvMovedStubShapes.al (al-runner PR 10276, review finding H1).
// local object: the Moved stubs themselves are under test.

table 61182 "LT MV XA Trigger Row"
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

    trigger OnInsert()
    begin
        Name := 'stub';
    end;
}

table 61183 "LT MV XA Extra Row"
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
        field(3; Extra; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 61172 "LT MV XA Type Row"
{
    DataClassification = SystemMetadata;
    ObsoleteState = Moved;
    ObsoleteReason = 'Moved to AL Language XApp A';
    ObsoleteTag = '1.0';
    MovedTo = 'cd6a4292-f27b-4af9-89bc-15a5956f5c71';

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Code[20]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}
