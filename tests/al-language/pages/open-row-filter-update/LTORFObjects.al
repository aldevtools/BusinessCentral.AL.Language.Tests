// Fixtures of "LT ORF Tests" (60401): a list or worksheet page stands on its row, a header control filters the view and
// calls CurrPage.Update(false). The log holds the triggers in order. `K1-20` = OnAfterGetRecord of K001..K020,
// `A3-1` = the same read backwards.

table 60400 "LT ORF Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Batch; Integer) { }
        field(3; Note; Text[10]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

codeunit 60400 "LT ORF Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        Letter: Text;
        RunFrom: Integer;
        RunTo: Integer;
        RunStep: Integer;
        KCount: Integer;

    procedure Start(NewRows: Integer)
    var
        R: Record "LT ORF Row";
    begin
        R.DeleteAll();
        Fill(R, NewRows);
        KCount := NewRows;
        Take();
    end;

    // NewRows K rows (batch 1), then three rows each of A (4), B (5), P (3) and Q (5)
    procedure Fill(var R: Record "LT ORF Row"; NewRows: Integer)
    var
        I: Integer;
    begin
        for I := 1 to NewRows do
            AddRow(R, 'K', I, 1);
        for I := 1 to 3 do begin
            AddRow(R, 'A', I, 4);
            AddRow(R, 'B', I, 5);
            AddRow(R, 'P', I, 3);
            AddRow(R, 'Q', I, 5);
        end;
    end;

    local procedure AddRow(var R: Record "LT ORF Row"; First: Text; Number: Integer; Batch: Integer)
    begin
        R.Init();
        R."No." := CopyStr(First + Format(Number, 0, '<Integer,3><Filler Character,0>'), 1, 20);
        R.Batch := Batch;
        R.Insert();
    end;

    procedure Rows(): Integer
    begin
        exit(KCount);
    end;

    // 1 = the opening view (K rows), 2 = keeps the K rows (A rows before them), 3 = only rows after, 4 = only rows before,
    // 5 = rows before and after, 9 = no row.
    procedure Apply(var R: Record "LT ORF Row"; Sel: Integer)
    begin
        if Sel = 2 then
            R.SetFilter(Batch, '1|4')
        else
            R.SetRange(Batch, Sel);
    end;

    procedure Add(Entry: Text)
    begin
        Flush();
        Entries += Entry + ';';
    end;

    procedure Row(No: Code[20])
    var
        N: Integer;
        First: Text;
    begin
        if not Evaluate(N, CopyStr(No, 2)) then begin
            Add('R_' + No);
            exit;
        end;
        First := CopyStr(No, 1, 1);
        if (Letter = First) and ((N = RunTo + 1) and (RunStep >= 0) or (N = RunTo - 1) and (RunStep <= 0)) then begin
            RunStep := N - RunTo;
            RunTo := N;
            exit;
        end;
        Flush();
        Letter := First;
        RunFrom := N;
        RunTo := N;
        RunStep := 0;
    end;

    local procedure Flush()
    begin
        if Letter = '' then
            exit;
        Entries += Letter + Format(RunFrom);
        if RunTo <> RunFrom then
            Entries += '-' + Format(RunTo);
        Entries += ';';
        Letter := '';
    end;

    procedure Take() Result: Text
    begin
        Flush();
        Result := Entries;
        Entries := '';
    end;
}

page 60400 "LT ORF Base"
{
    PageType = List;
    SourceTable = "LT ORF Row";
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(SelCtl; Sel)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('V');
                        Log.Apply(Rec, Sel);
                        CurrPage.Update(false);
                        Log.Add('v');
                    end;
                }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(BatchCtl; Rec.Batch) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Act)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A' + Rec."No.");
                end;
            }
        }
    }

    var
        Log: Codeunit "LT ORF Log";
        Sel: Integer;

    trigger OnOpenPage()
    begin
        Sel := 1;
        Log.Add('O');
        Log.Apply(Rec, Sel);
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Row(Rec."No.");
    end;
}

page 60401 "LT ORF Saved"
{
    PageType = List;
    SourceTable = "LT ORF Row";
    DelayedInsert = true;
    SaveValues = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(SelCtl; Sel)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('V');
                        Log.Apply(Rec, Sel);
                        CurrPage.Update(false);
                        Log.Add('v');
                    end;
                }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(BatchCtl; Rec.Batch) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Act)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A' + Rec."No.");
                end;
            }
        }
    }

    var
        Log: Codeunit "LT ORF Log";
        Sel: Integer;

    trigger OnOpenPage()
    begin
        Log.Add('O' + Format(Sel));
        if Sel = 0 then
            Sel := 1;
        Log.Apply(Rec, Sel);
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Row(Rec."No.");
    end;
}

page 60403 "LT ORF Sheet"
{
    PageType = Worksheet;
    SourceTable = "LT ORF Row";
    SourceTableTemporary = true;
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(SelCtl; Sel)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('V');
                        Log.Apply(Rec, Sel);
                        CurrPage.Update(false);
                        Log.Add('v');
                    end;
                }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(BatchCtl; Rec.Batch) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Act)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A' + Rec."No.");
                end;
            }
        }
    }

    var
        Log: Codeunit "LT ORF Log";
        Sel: Integer;

    procedure SetData(var Source: Record "LT ORF Row" temporary)
    begin
        Rec.Copy(Source, true);
    end;

    trigger OnOpenPage()
    begin
        Sel := 1;
        Log.Add('O');
        if Rec.IsEmpty() then
            Log.Fill(Rec, Log.Rows());
        Log.Apply(Rec, Sel);
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Row(Rec."No.");
    end;
}
