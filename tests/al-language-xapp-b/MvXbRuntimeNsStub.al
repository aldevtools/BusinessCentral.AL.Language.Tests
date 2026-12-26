// Moved stubs of fixture A's tables 56934 and 56935 (MvXaRuntimeNsTable.al). They differ from the live tables in the table caption,
// the field captions, the InitValue and the triggers; 56935 also has a field the live table lacks and declares Name as Code[20].
// local object: the Moved state of a table's declarations is under test.
namespace ALLanguage.MovedRun;

table 56934 "LT MVR XA Ns Row"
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

table 56935 "LT MVR XA Shape Row"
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
        field(2; Name; Code[20]) { Caption = 'stub name'; }
        field(3; Stamp; Text[50]) { Caption = 'stub stamp'; }
        field(4; Num; Integer) { InitValue = 9; }
        field(5; Checked; Integer)
        {
            trigger OnValidate()
            begin
                Stamp := CopyStr(Stamp + 'stub validate,', 1, 50);
            end;
        }
        field(6; Extra; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}
