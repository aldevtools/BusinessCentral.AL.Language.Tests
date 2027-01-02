// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-filtergroup-method
// Scope: in-scope
// Fixtures of HeaderFilterDelayedTwoTests.al.
// local object: the page shape and its log are what is under test.

// Each test codeunit has its own log; each test empties it with Start() first.
codeunit 90068 "HDF Two Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        RunOpen: Boolean;
        RunFrom: Integer;
        RunTo: Integer;
        Letter: Text;
        LetterFrom: Integer;
        LetterTo: Integer;
        LetterStep: Integer;

    procedure Start(Rows: Integer)
    var
        R: Record "HDF Row";
        I: Integer;
    begin
        Entries := '';
        RunOpen := false;
        R.DeleteAll();
        for I := 1 to Rows do
            AddCode(Code3(I), 1, (I * 7) mod 101);
    end;

    procedure AddCode(No: Code[20]; Batch: Integer; Sort: Integer)
    var
        R: Record "HDF Row";
    begin
        R.Init();
        R."No." := No;
        R.Batch := Batch;
        R.Sort := Sort;
        R.Insert();
    end;

    procedure Code3(Number: Integer): Code[20]
    begin
        exit(Pad('K', Number));
    end;

    procedure Pad(First: Text; Number: Integer): Code[20]
    begin
        exit(CopyStr(First + Format(Number, 0, '<Integer,3><Filler Character,0>'), 1, 20));
    end;

    procedure Add(Entry: Text)
    begin
        Flush();
        Entries += Entry + ';';
    end;

    procedure AddAction(Kind: Text; R: Record "HDF Row")
    begin
        Add(Kind + Num(R."No.") + '/' + Format(R.Batch));
    end;

    // Consecutive reads fold: R1-20 for the K rows, RP1-19 for the P rows.
    procedure AddRead(R: Record "HDF Row")
    var
        N: Integer;
    begin
        if not Evaluate(N, CopyStr(R."No.", 2)) then begin
            Add('R' + Num(R."No."));
            exit;
        end;
        if CopyStr(R."No.", 1, 1) = 'P' then begin
            AddLetter('P', N);
            exit;
        end;
        if RunOpen and (N = RunTo + 1) then begin
            RunTo := N;
            exit;
        end;
        Flush();
        RunOpen := true;
        RunFrom := N;
        RunTo := N;
    end;

    procedure Take() Result: Text
    begin
        Flush();
        Result := Entries;
        Entries := '';
    end;

    procedure Num(No: Code[20]): Text
    var
        N: Integer;
    begin
        if No = '' then
            exit('_');
        if CopyStr(No, 1, 1) = 'P' then
            exit(No);
        if Evaluate(N, CopyStr(No, 2)) then
            exit(Format(N));
        exit(CopyStr(No, 2));
    end;

    local procedure AddLetter(First: Text; N: Integer)
    begin
        if (Letter = First) and ((N = LetterTo + 1) and (LetterStep >= 0) or (N = LetterTo - 1) and (LetterStep <= 0)) then begin
            LetterStep := N - LetterTo;
            LetterTo := N;
            exit;
        end;
        Flush();
        Letter := First;
        LetterFrom := N;
        LetterTo := N;
        LetterStep := 0;
    end;

    local procedure Flush()
    begin
        if Letter <> '' then begin
            Entries += 'R' + Letter + Format(LetterFrom);
            if LetterTo <> LetterFrom then
                Entries += '-' + Format(LetterTo);
            Entries += ';';
            Letter := '';
        end;
        if not RunOpen then
            exit;
        Entries += 'R' + Format(RunFrom);
        if RunTo <> RunFrom then
            Entries += '-' + Format(RunTo);
        Entries += ';';
        RunOpen := false;
    end;
}

page 90064 "HDF Two List"
{
    PageType = List;
    SourceTable = "HDF Row";
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(BatchCtl; BatchFilter)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        Log.Add('V');
                        Rec.FilterGroup(2);
                        if BatchFilter = 112 then begin
                            Rec.SetRange(Batch, 1);
                            Rec.SetRange(Sort, 0, 999999);
                        end;
                        if BatchFilter = 120 then begin
                            Rec.SetRange(Batch);
                            Rec.SetRange(Skip, true);
                        end;
                        if BatchFilter = 130 then begin
                            Rec.SetRange(Batch, 3);
                            Rec.SetRange(Sort, 0, 500);
                        end;
                        Rec.FilterGroup(0);
                        ActionShown := BatchFilter <> 2;
                        CurrPage.Update(false);
                        Log.Add('v');
                    end;
                }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(RowBatchCtl; Rec.Batch) { ApplicationArea = All; Editable = ActionShown; }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(ReadRec)
            {
                ApplicationArea = All;
                Visible = ActionShown;
                Enabled = ActionShown;
                trigger OnAction()
                begin
                    Log.AddAction('A', Rec);
                    Log.AddAction('a', Rec);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        ActionShown := true;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('W');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.AddRead(Rec);
    end;

    var
        Log: Codeunit "HDF Two Log";
        BatchFilter: Integer;
        ActionShown: Boolean;
}
