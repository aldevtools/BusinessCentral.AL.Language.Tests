// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modify-method
// Scope: in-scope
// Fixtures of ListHeaderFilterNewLineCodeTests.al: a List with DelayedInsert whose header control filters in filter group 2, and a second
//   header control and an action that run code on Rec and xRec.
// local object: the page shape (DelayedInsert, row triggers, the header controls and the action) is what is under test.

table 80142 "HFK Row"
{
    DataClassification = SystemMetadata;

    fields { field(1; "No."; Code[20]) { } field(2; Batch; Integer) { } field(3; Note; Text[30]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

// singleinstance-shared-on-purpose: page and tests share this log; each test empties it with Start().
codeunit 80142 "HFK Log"
{
    SingleInstance = true;
    var Entries: Text; Trace: Text; Kind: Integer;
    procedure Start(NewKind: Integer) begin Entries := ''; Trace := ''; Kind := NewKind; end;
    procedure Add(Entry: Text) begin Entries += Entry + ';'; end;
    procedure Take() Result: Text begin Result := Entries; Entries := ''; end;
    procedure AddTrace(Entry: Text) begin Trace += Entry + ';'; end;
    procedure At(): Integer begin exit(Kind); end;
}

page 80142 "HFK Rows"
{
    PageType = List;
    SourceTable = "HFK Row";
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            group(Head)
            {
                field(BatchCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin FilterRows(); CurrPage.Update(false); end; }
                field(CodeCtl; Plain) { ApplicationArea = All; trigger OnValidate() begin RunCode(); end; }
            }
            repeater(Lines)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(RowBatchCtl; Rec.Batch) { ApplicationArea = All; }
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Act) { ApplicationArea = All; trigger OnAction() begin RunCode(); end; }
        }
    }

    trigger OnOpenPage() begin FilterRows(); end;
    trigger OnAfterGetCurrRecord() begin Log.AddTrace('C' + Rec."No."); end;
    trigger OnAfterGetRecord() begin Log.AddTrace('R' + Rec."No."); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.AddTrace('N' + xRec."No."); end;
    trigger OnModifyRecord(): Boolean begin Log.AddTrace('M' + Rec."No."); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.AddTrace('I' + Rec."No."); end;

    var
        Log: Codeunit "HFK Log";
        BatchFilter: Integer;
        Plain: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;

    local procedure RunCode()
    var
        Other: Record "HFK Row";
    begin
        case Log.At() of
            1: Log.Add(Format(Rec.Get(Rec."No.")) + ':' + Rec."No." + Rec.Note);
            2: Log.Add(Format(Rec.Find('=')) + ':' + Rec."No." + Rec.Note);
            3: Log.Add(Format(Rec.Modify()));
            4: begin Rec.Modify(); Log.Add('ok'); end;
            5: begin Rec.Note := 'mn'; Rec.Modify(); Log.Add('ok'); end;
            6: Log.Add('[' + Rec."No." + '/' + Format(Rec.Batch) + '/' + Rec.Note + ']' + Format(IsNullGuid(Rec.SystemId)) + ' ' + Rec.GetFilters());
            8: Log.Add('[' + xRec."No." + '/' + Format(xRec.Batch) + '/' + xRec.Note + ']' + Format(IsNullGuid(xRec.SystemId)));
            9: begin Other.Get(Rec."No."); Other.Note := 'om'; Other.Modify(); Log.Add(Format(Rec.Modify())); end;
            10: begin Other.Get(Rec."No."); Other.Note := 'om'; Other.Modify(); Rec.Modify(); Log.Add('ok'); end;
            11: begin Other.Get(Rec."No."); Other.Note := 'om'; Other.Modify(); Log.Add('m'); end;
            12: begin Other.Get(Rec."No."); Other.Delete(); Log.Add(Format(Rec.Modify())); end;
        end;
    end;
}
