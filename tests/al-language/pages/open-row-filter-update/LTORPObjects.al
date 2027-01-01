// Fixtures of "LT ORP Tests" (77017): the pages of the header filter update with one page setting changed, an action
// that writes or filters again, and a modal Worksheet over a temporary table that does not allow inserting. The table is
// "LT ORF Row"; the log is this test codeunit's own. `R_` = OnAfterGetRecord with a blank key.
// "LT ORP Group" and "LT ORP Group Modal" set their filters in the filter groups the log is started with.

codeunit 77016"LT ORP Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        Letter: Text;
        RunFrom: Integer;
        RunTo: Integer;
        RunStep: Integer;
        OpenGroup: Integer;
        ValGroup: Integer;
        KeyHeader: Boolean;
        SaveOnUpdate: Boolean;

    // Start, plus the settings of pages "LT ORP Group" and "LT ORP Group Modal": the filter group of OnOpenPage and of
    // OnValidate, the header filter on the key field or on Batch, and CurrPage.Update() or Update(false)
    procedure StartGroups(NewRows: Integer; NewOpenGroup: Integer; NewValGroup: Integer; OnKey: Boolean; Save: Boolean)
    begin
        Start(NewRows);
        OpenGroup := NewOpenGroup;
        ValGroup := NewValGroup;
        KeyHeader := OnKey;
        SaveOnUpdate := Save;
    end;

    procedure SaveFlag(): Boolean
    begin
        exit(SaveOnUpdate);
    end;

    procedure ApplyOpen(var R: Record "LT ORF Row")
    begin
        R.FilterGroup(OpenGroup);
        Header(R, 1);
        R.FilterGroup(0);
    end;

    procedure ApplyVal(var R: Record "LT ORF Row"; Sel: Integer)
    begin
        R.FilterGroup(ValGroup);
        Header(R, Sel);
        R.FilterGroup(0);
    end;

    // Sel as in Apply; with OnKey the same views are filters on "No."
    local procedure Header(var R: Record "LT ORF Row"; Sel: Integer)
    begin
        if not KeyHeader then begin
            Apply(R, Sel);
            exit;
        end;
        case Sel of
            1:
                R.SetFilter("No.", 'K*');
            2:
                R.SetFilter("No.", 'K*|A*');
            3:
                R.SetFilter("No.", 'P*');
            4:
                R.SetFilter("No.", 'A*');
            else
                R.SetRange("No.", 'Z');
        end;
    end;

    // NewRows K rows (batch 1), then three rows each of A (4), B (5), P (3) and Q (5)
    procedure Start(NewRows: Integer)
    var
        R: Record "LT ORF Row";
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
        R: Record "LT ORF Row";
    begin
        R.DeleteAll();
        Take();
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

    // 1 = the opening view (K rows), 2 = keeps K and A rows, 3 = only rows after, 4 = only rows before, 9 = no row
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

page 77018"LT ORP Base"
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
            action(Noop)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A' + Rec."No.");
                end;
            }
            action(ModRow)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('M' + Rec."No.");
                    Rec.Note := 'x';
                    if Rec.Modify() then
                        Log.Add('ok');
                end;
            }
            action(Refilter)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('F' + Rec."No.");
                    Log.Apply(Rec, 1);
                    CurrPage.Update(false);
                    Log.Add('f');
                end;
            }
        }
    }

    var
        Log: Codeunit "LT ORP Log";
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

page 77019"LT ORP NoEdit"
{
    PageType = List;
    SourceTable = "LT ORF Row";
    DelayedInsert = true;
    Editable = false;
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
                    Editable = true;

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
        Log: Codeunit "LT ORP Log";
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

page 77020"LT ORP NoInsert"
{
    PageType = List;
    SourceTable = "LT ORF Row";
    DelayedInsert = true;
    InsertAllowed = false;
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
        Log: Codeunit "LT ORP Log";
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

page 77021"LT ORP NoBoth"
{
    PageType = List;
    SourceTable = "LT ORF Row";
    DelayedInsert = true;
    Editable = false;
    InsertAllowed = false;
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
                    Editable = true;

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
        Log: Codeunit "LT ORP Log";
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

page 77026"LT ORP Sheet"
{
    PageType = Worksheet;
    SourceTable = "LT ORF Row";
    SourceTableTemporary = true;
    InsertAllowed = false;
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

                    // 2 = the rows after K001, 3 = the rows after the opened row, 9 = no row; 4 leaves the filters
                    trigger OnValidate()
                    begin
                        Log.Add('V');
                        case Sel of
                            1:
                                Rec.SetRange("No.");
                            2:
                                Rec.SetFilter("No.", '>%1', Log.Code3('K', 1));
                            3:
                                Rec.SetFilter("No.", '>%1', OpenNo);
                            9:
                                Rec.SetRange("No.", 'Z');
                        end;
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
        Log: Codeunit "LT ORP Log";
        OpenNo: Code[20];
        Sel: Integer;

    procedure Share(var Source: Record "LT ORF Row" temporary)
    begin
        Rec.Copy(Source, true);
        OpenNo := Source."No.";
    end;

    trigger OnOpenPage()
    begin
        Sel := 1;
        Log.Add('O');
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

page 77027"LT ORP Group"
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
                        Log.ApplyVal(Rec, Sel);
                        if Log.SaveFlag() then
                            CurrPage.Update()
                        else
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
        Log: Codeunit "LT ORP Log";
        Sel: Integer;

    trigger OnOpenPage()
    begin
        Sel := 1;
        Log.Add('O');
        Log.ApplyOpen(Rec);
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

page 77028"LT ORP Group Modal"
{
    PageType = Worksheet;
    SourceTable = "LT ORF Row";
    SourceTableTemporary = true;
    InsertAllowed = false;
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
                        Log.ApplyVal(Rec, Sel);
                        if Log.SaveFlag() then
                            CurrPage.Update()
                        else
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
        Log: Codeunit "LT ORP Log";
        Sel: Integer;

    procedure Share(var Source: Record "LT ORF Row" temporary)
    begin
        Rec.Copy(Source, true);
    end;

    trigger OnOpenPage()
    begin
        Sel := 1;
        Log.Add('O');
        Log.ApplyOpen(Rec);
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
