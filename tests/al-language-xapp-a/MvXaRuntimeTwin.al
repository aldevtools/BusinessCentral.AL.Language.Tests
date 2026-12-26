// Live table of the "twin": fixture N declares the same id and name as a Moved stub in another namespace, and neither app
// depends on the other (MvMovedRuntimeTwin.al).
// local object: the Moved state of a table's declarations is under test.
namespace ALLanguage.MovedLiveSide;

table 56936 "LT MVR Twin"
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
