// Fixtures of "LT ORV Tests" (60577): the list page of "LT ORF Tests" (60401) with one setting changed per page. The table
// is "LT ORF Row". The log holds the triggers in order. `K1-20` = OnAfterGetRecord of K001..K020, `A3-1` = the same read
// backwards, `CK001` = OnAfterGetCurrRecord on K001.

codeunit 60485 "LT ORV Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        Letter: Text;
        Mode: Text;
        RunFrom: Integer;
        RunTo: Integer;
        RunStep: Integer;
        KCount: Integer;

    procedure Start(NewRows: Integer; NewMode: Text)
    var
        R: Record "LT ORF Row";
    begin
        R.DeleteAll();
        Fill(R, NewRows);
        KCount := NewRows;
        Mode := NewMode;
        Take();
    end;

    // NewRows K rows (batch 1), then three rows each of A (4), B (5), P (3) and Q (5)
    local procedure Fill(var R: Record "LT ORF Row"; NewRows: Integer)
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
        R."No." := Code3(First, Number);
        R.Batch := Batch;
        R.Insert();
    end;

    procedure Code3(First: Text; Number: Integer): Code[20]
    begin
        exit(CopyStr(First + Format(Number, 0, '<Integer,3><Filler Character,0>'), 1, 20));
    end;

    procedure MiddleRow(): Code[20]
    begin
        exit(Code3('K', (KCount + 1) div 2));
    end;

    procedure GetMode(): Text
    begin
        exit(Mode);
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

// The base page. Mode 'saverec' adds CurrPage.SaveRecord before the Update, 'updtrue' passes true to it, 'mid' stands on
// the middle row when the page opens.
page 60485 "LT ORV Base"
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
                        if Log.GetMode() = 'saverec' then
                            CurrPage.SaveRecord();
                        CurrPage.Update(Log.GetMode() = 'updtrue');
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
        Log: Codeunit "LT ORV Log";
        Sel: Integer;

    trigger OnOpenPage()
    begin
        Sel := 1;
        Log.Add('O');
        Log.Apply(Rec, Sel);
        if Log.GetMode() = 'mid' then
            Rec.Get(Log.MiddleRow());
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

// The base page without DelayedInsert.
page 60509 "LT ORV NoDI"
{
    PageType = List;
    SourceTable = "LT ORF Row";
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
        Log: Codeunit "LT ORV Log";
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

// The base page with OnAfterGetCurrRecord added.
page 60519 "LT ORV Curr"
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
        Log: Codeunit "LT ORV Log";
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

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Rec."No.");
    end;
}

// OnAfterGetCurrRecord instead of OnAfterGetRecord.
page 60546 "LT ORV CurrOnly"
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
        Log: Codeunit "LT ORV Log";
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

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Rec."No.");
    end;
}

// The base page without OnNewRecord.
page 60567 "LT ORV NoNew"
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
        Log: Codeunit "LT ORV Log";
        Sel: Integer;

    trigger OnOpenPage()
    begin
        Sel := 1;
        Log.Add('O');
        Log.Apply(Rec, Sel);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Row(Rec."No.");
    end;
}
