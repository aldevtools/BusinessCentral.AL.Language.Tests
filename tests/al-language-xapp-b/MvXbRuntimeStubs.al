// Moved stubs of fixture A's tables 56933 (MvXaRuntimeTables.al), and the record the test app passes to the codeunits of
// fixtures V and B that it runs by number (MvMovedRuntime*.al).
// local object: the Moved state of a table's declarations is under test.

table 56933 "LT MVR XA Row"
{
    Caption = 'Stub caption';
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
}

table 56937 "LT MVR XB Exchange"
{
    DataClassification = SystemMetadata;
    TableType = Temporary;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Cell; Text[30]) { }
        field(3; Result; Text[2048]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}
