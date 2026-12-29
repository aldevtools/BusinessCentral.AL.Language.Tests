// Fixtures of codeunit 62010 "Eval Format Numbers": an enum whose captions differ from its value names, and a table for RecordId texts.
table 62010 "Eval Fmt Num Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Code[20]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

enum 62010 "Eval Fmt Num Enum"
{
    value(0; "First") { Caption = 'First Caption'; }
    value(1; "Second") { Caption = 'Second Caption'; }
    value(5; "Fifth Value") { Caption = 'Fifth Caption'; }
}
