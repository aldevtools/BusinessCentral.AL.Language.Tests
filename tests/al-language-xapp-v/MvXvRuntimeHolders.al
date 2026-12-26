// A live table with a Moved field, and a Moved table that no app declares live (MvMovedRuntimeLists.al).
// local object: the Moved state of a table's declarations is under test.
namespace ALLanguage.MovedRunUser;

using ALLanguage.MovedRun;

table 56938 "LT MVR XV Holder"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Ref; Integer)
        {
            ObsoleteState = Moved;
            ObsoleteReason = 'Moved to AL Language XApp A';
            ObsoleteTag = '1.0';
            MovedTo = 'cd6a4292-f27b-4af9-89bc-15a5956f5c71';
            TableRelation = "LT MVR XA Ns Row".Id;
        }
        field(3; Plain; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 56939 "LT MVR XV Moved Holder"
{
    DataClassification = SystemMetadata;
    ObsoleteState = Moved;
    ObsoleteReason = 'Moved to AL Language XApp A';
    ObsoleteTag = '1.0';
    MovedTo = 'cd6a4292-f27b-4af9-89bc-15a5956f5c71';

    fields
    {
        field(1; Id; Integer) { }
        field(2; Ref; Integer) { TableRelation = "LT MVR XA Ns Row".Id; }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}
