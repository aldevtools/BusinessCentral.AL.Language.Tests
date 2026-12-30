// Fixtures of "LT ORM Tests" (79693): a List over a database table stands on its row and a header control filters and calls
// CurrPage.Update(false). The log is this test codeunit's own: `K1-20` = OnAfterGetRecord of K001..K020, `A3-1` = the
// same read backwards.

table 79690 "LT ORM Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Batch; Integer) { }
        field(3; Name; Text[10]) { }
        field(4; Flow; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = lookup("LT ORM Row".Batch where("No." = field("No.")));
            Editable = false;
        }
        field(5; FF; Integer) { FieldClass = FlowFilter; }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

codeunit 79691 "LT ORM Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        Letter: Text;
        RunFrom: Integer;
        RunTo: Integer;
        RunStep: Integer;

    // NewRows K rows (batch 1), then three rows each of A (4), B (5), P (3) and Q (5); Name is the batch as text
    procedure Start(NewRows: Integer)
    var
        R: Record "LT ORM Row";
        I: Integer;
    begin
        R.DeleteAll();
        for I := 1 to NewRows do
            AddRow(R, 'K', I, 1);
        for I := 1 to 3 do begin
            AddRow(R, 'A', I, 4);
            AddRow(R, 'B', I, 5);
            AddRow(R, 'P', I, 3);
            AddRow(R, 'Q', I, 5);
        end;
        Take();
    end;

    procedure Clean()
    var
        R: Record "LT ORM Row";
    begin
        R.DeleteAll();
        Take();
    end;

    local procedure AddRow(var R: Record "LT ORM Row"; First: Text; Number: Integer; Batch: Integer)
    begin
        R.Init();
        R."No." := CopyStr(First + Format(Number, 0, '<Integer,3><Filler Character,0>'), 1, 20);
        R.Batch := Batch;
        R.Name := CopyStr(Format(Batch), 1, 10);
        R.Insert();
    end;

    // 1 = the opening view (K rows), 2 = keeps K and A rows, 3 = only rows after, 4 = only rows before, 9 = no row;
    // 20 and up = a range, alternatives, or a filter on the key, a FlowField or a FlowFilter
    procedure Apply(var R: Record "LT ORM Row"; Sel: Integer)
    begin
        case Sel of
            2:
                R.SetFilter(Batch, '1|4');
            20:
                R.SetFilter(Batch, '3..4|7');
            21:
                R.SetFilter(Batch, '1|4..');
            22:
                R.SetFilter(Name, '1*|4');
            23:
                R.SetRange(Batch, 3, 4);
            24:
                R.SetRange(Flow, 1);
            25:
                R.SetRange(Flow, 3);
            26:
                R.SetRange(FF, 1);
            27:
                R.SetFilter("No.", 'P*');
            28:
                R.SetFilter("No.", 'K*|A*');
            29:
                R.SetRange(Flow, 9);
            else
                R.SetRange(Batch, Sel);
        end;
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

page 79692 "LT ORM Base"
{
    PageType = List;
    SourceTable = "LT ORM Row";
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
            action(Noop)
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
        Log: Codeunit "LT ORM Log";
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
