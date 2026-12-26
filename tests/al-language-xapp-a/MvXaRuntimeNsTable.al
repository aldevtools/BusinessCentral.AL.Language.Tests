// Live table of the pair that the record cells run on (MvMovedRuntimeCells.al). Its stub: MvXbRuntimeNsStub.al.
// local object: the Moved state of a table's declarations is under test.
namespace ALLanguage.MovedRun;

table 56934 "LT MVR XA Ns Row"
{
    Caption = 'Live caption';
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { Caption = 'live id'; }
        field(2; Name; Text[30]) { Caption = 'live name'; }
        field(3; Stamp; Text[50]) { Caption = 'live stamp'; }
        field(4; Num; Integer) { InitValue = 7; }
        field(5; Checked; Integer)
        {
            trigger OnValidate()
            begin
                Stamp := CopyStr(Stamp + 'live validate,', 1, 50);
            end;
        }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnInsert()
    begin
        Stamp := CopyStr(Stamp + 'live insert,', 1, 50);
    end;
}

table 56935 "LT MVR XA Shape Row"
{
    Caption = 'Live caption';
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { Caption = 'live id'; }
        field(2; Name; Text[30]) { Caption = 'live name'; }
        field(3; Stamp; Text[50]) { Caption = 'live stamp'; }
        field(4; Num; Integer) { InitValue = 7; }
        field(5; Checked; Integer)
        {
            trigger OnValidate()
            begin
                Stamp := CopyStr(Stamp + 'live validate,', 1, 50);
            end;
        }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}
