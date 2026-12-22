table 97390 "LEW Host"
{
    DataClassification = SystemMetadata;
    ReplicateData = false;

    fields
    {
        field(1; "No."; Code[20]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// The rows the completion and error triggers store what they read in.
table 97391 "LEW Result"
{
    DataClassification = SystemMetadata;
    ReplicateData = false;

    fields
    {
        field(1; "Key"; Code[20]) { }
        field(2; LastText; Text[250]) { }
        field(3; LastCode; Text[100]) { }
        field(4; ErrorText; Text[250]) { }
    }

    keys
    {
        key(PK; "Key") { Clustered = true; }
    }
}

// The page the test runs its tasks on. Its completion and error triggers run in the test session and store its last error.
page 97392 "LEW Hosts"
{
    PageType = List;
    SourceTable = "LEW Host";
    ApplicationArea = All;
    UsageCategory = Lists;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("No."; Rec."No.") { }
            }
        }
    }

    trigger OnPageBackgroundTaskCompleted(TaskId: Integer; Results: Dictionary of [Text, Text])
    var
        Result: Record "LEW Result";
    begin
        Result."Key" := 'COMPLETED';
        Result.LastText := CopyStr(GetLastErrorText(), 1, MaxStrLen(Result.LastText));
        Result.LastCode := CopyStr(GetLastErrorCode(), 1, MaxStrLen(Result.LastCode));
        Result.Insert();
    end;

    trigger OnPageBackgroundTaskError(TaskId: Integer; ErrorCode: Text; ErrorText: Text; ErrorCallStack: Text; var IsHandled: Boolean)
    var
        Result: Record "LEW Result";
    begin
        Result."Key" := 'ERROR';
        Result.LastText := CopyStr(GetLastErrorText(), 1, MaxStrLen(Result.LastText));
        Result.LastCode := CopyStr(GetLastErrorCode(), 1, MaxStrLen(Result.LastCode));
        Result.ErrorText := CopyStr(ErrorText, 1, MaxStrLen(Result.ErrorText));
        Result.Insert();
        IsHandled := true;
    end;
}
