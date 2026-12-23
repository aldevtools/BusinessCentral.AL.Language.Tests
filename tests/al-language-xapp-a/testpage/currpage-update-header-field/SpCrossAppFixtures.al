// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-update-method
// Scope: in-scope
// Fixtures: base pages in app A for the page extensions of the sales-prices-shape probe (tests/al-language/testpage/currpage-update-header-field/SpCrossAppTests.al): a table with the rows
//   A G1, B G2, C G1, D G2, E G1, F G2, a log table with its codeunit (the log of RzFixtures.al, moved into app A) and two List pages.
// Object ids 93971 - 93973, 94444, 94445 (app A).
// BC versions: 27, 28, 29
// local object: the extended base pages must be in another app than the page extensions, so app A holds them with their table and log.

table 94444 "LT SP XA Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; "Group Code"; Code[20]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 94445 "LT SP XA Log"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Txt; Text[100]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 93971 "LT SP XA Log Mgt"
{
    procedure Clear()
    var
        Log: Record "LT SP XA Log";
    begin
        Log.DeleteAll();
    end;

    procedure Add(Value: Text)
    var
        Log: Record "LT SP XA Log";
        NextId: Integer;
    begin
        if Log.FindLast() then
            NextId := Log.Id;
        Log.Init();
        Log.Id := NextId + 1;
        Log.Txt := CopyStr(Value, 1, MaxStrLen(Log.Txt));
        Log.Insert();
    end;

    // The log so far, then cleared.
    procedure Take() Result: Text
    var
        Log: Record "LT SP XA Log";
    begin
        if Log.FindSet() then
            repeat
                if Result <> '' then
                    Result += ';';
                Result += Log.Txt;
            until Log.Next() = 0;
        Log.DeleteAll();
    end;

    // Rows A G1, B G2, C G1, D G2, E G1, F G2.
    procedure SeedLines()
    var
        Line: Record "LT SP XA Row";
    begin
        Line.DeleteAll();
        AddLine('A', 'G1');
        AddLine('B', 'G2');
        AddLine('C', 'G1');
        AddLine('D', 'G2');
        AddLine('E', 'G1');
        AddLine('F', 'G2');
    end;

    local procedure AddLine(No: Code[20]; GroupCode: Code[20])
    var
        Line: Record "LT SP XA Row";
    begin
        Line.Init();
        Line."No." := No;
        Line."Group Code" := GroupCode;
        Line.Insert();
    end;
}

page 93972 "LT SP XA Base 1"
{
    PageType = List;
    SourceTable = "LT SP XA Row";
    ApplicationArea = All;
    UsageCategory = None;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field("Group Code"; Rec."Group Code") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT SP XA Log Mgt";
    begin
        Log.Add('C:' + Rec."No.");
    end;
}

page 93973 "LT SP XA Base 2"
{
    PageType = List;
    SourceTable = "LT SP XA Row";
    ApplicationArea = All;
    UsageCategory = None;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field("Group Code"; Rec."Group Code") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT SP XA Log Mgt";
    begin
        Log.Add('C:' + Rec."No.");
    end;
}
