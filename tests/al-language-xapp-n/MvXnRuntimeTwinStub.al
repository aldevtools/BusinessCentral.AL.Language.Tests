// Moved stub of fixture A's "LT MVR Twin" (MvXaRuntimeTwin.al) in an app that does not depend on A, in a namespace of its own.
// local object: the Moved state of a table's declarations is under test.
namespace ALLanguage.MovedStubSide;

table 56936 "LT MVR Twin"
{
    Caption = 'Stub caption';
    DataClassification = SystemMetadata;
    ObsoleteState = Moved;
    ObsoleteReason = 'Moved to AL Language XApp A';
    ObsoleteTag = '1.0';
    MovedTo = 'cd6a4292-f27b-4af9-89bc-15a5956f5c71';

    fields
    {
        field(1; Id; Integer) { Caption = 'stub id'; }
        field(2; Name; Text[30]) { Caption = 'stub name'; }
        field(3; Stamp; Text[50]) { Caption = 'stub stamp'; }
        field(4; Num; Integer) { InitValue = 9; }
        field(5; Checked; Integer)
        {
            trigger OnValidate()
            begin
                Stamp := CopyStr(Stamp + 'stub validate,', 1, 50);
            end;
        }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnInsert()
    begin
        Stamp := CopyStr(Stamp + 'stub insert,', 1, 50);
    end;
}
