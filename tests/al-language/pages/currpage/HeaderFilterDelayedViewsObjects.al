// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testaction/testaction-invoke-method
// Scope: in-scope
// Fixtures of HeaderFilterDelayedViewsTests.al.
// local object: the page shape and its log are what is under test.
// Probe (al-runner issue 6924): a header control of a List with DelayedInsert sets a filter and calls CurrPage.Update(false). Then other calls run.
//   The view is descending (SourceTableView or Rec.Ascending(false)), in a secondary key, MarkedOnly or marked; or the page logs xRec.
// Measured elsewhere: actions that only read or insert: codeunit 87403 "HLV Action Tests"; actions that commit: codeunit 87405 "HLC Commit Tests".

table 90050 "HDF Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Batch; Integer) { }
        field(3; Sort; Integer) { }
        field(4; Skip; Boolean) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
        key(S; Sort) { }
    }
}

// Each test codeunit has its own log; each test empties it with Start() first.
codeunit 90050 "HDF Views Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        RunTag: Text;
        RunOpen: Boolean;
        RunFrom: Integer;
        RunTo: Integer;
        Mode: Text;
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
        Mode := '';
        RunOpen := false;
        R.DeleteAll();
        for I := 1 to Rows do
            AddRow(I, 1);
    end;

    procedure AddRow(Number: Integer; Batch: Integer)
    begin
        AddCode(Code3(Number), Batch, (Number * 7) mod 101);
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
        exit(CopyStr('K' + Format(Number, 0, '<Integer,3><Filler Character,0>'), 1, 20));
    end;

    procedure Add(Entry: Text)
    begin
        Flush();
        Entries += Entry + ';';
    end;

    procedure AddRec(Kind: Text; R: Record "HDF Row")
    begin
        Add(Kind + Num(R."No."));
    end;

    procedure AddAction(Kind: Text; R: Record "HDF Row")
    begin
        Add(Kind + Num(R."No.") + '/' + Format(R.Batch));
    end;

    procedure AddRead(R: Record "HDF Row")
    begin
        AddReadTag(R, '');
    end;

    procedure SetMode(NewMode: Text)
    begin
        Mode := NewMode;
    end;

    procedure AddReadX(R: Record "HDF Row"; X: Record "HDF Row")
    var
        N: Integer;
        M: Integer;
    begin
        if X."No." = R."No." then
            AddReadTag(R, '(x=)')
        else
            if Evaluate(N, CopyStr(R."No.", 2)) and Evaluate(M, CopyStr(X."No.", 2)) and (M = N - 1) then
                AddReadTag(R, '(x-1)')
            else
                AddReadTag(R, '(x' + Num(X."No.") + ')');
    end;

    procedure Setup(var R: Record "HDF Row")
    var
        M: Record "HDF Row";
        I: Integer;
    begin
        case Mode of
            'desc':
                R.Ascending(false);
            'key':
                R.SetCurrentKey(Sort);
            'marked':
                begin
                    M.FindSet();
                    repeat
                        I += 1;
                        if I > 5 then begin
                            R := M;
                            R.Mark(true);
                        end;
                    until M.Next() = 0;
                    R.MarkedOnly(true);
                    R.Init();
                    R."No." := '';
                end;
            'marks':
                begin
                    R.Get(Code3(2));
                    R.Mark(true);
                    R.Get(Code3(7));
                    R.Mark(true);
                    R.Init();
                    R."No." := '';
                end;
        end;
    end;

    // Rows with another first letter than K fold in both directions: RA1-60, RA60-1.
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

    local procedure AddReadTag(R: Record "HDF Row"; Tag: Text)
    var
        N: Integer;
    begin
        if (CopyStr(R."No.", 1, 1) in ['A', 'P']) and (Tag = '') then
            if Evaluate(N, CopyStr(R."No.", 2)) then begin
                AddLetter(CopyStr(R."No.", 1, 1), N);
                exit;
            end;
        if not Evaluate(N, CopyStr(R."No.", 2)) then begin
            Add('R' + Num(R."No.") + Tag);
            exit;
        end;
        if RunOpen and (N = RunTo + 1) and (Tag = RunTag) then begin
            RunTo := N;
            exit;
        end;
        Flush();
        RunOpen := true;
        RunTag := Tag;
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
        if CopyStr(No, 1, 1) in ['A', 'P'] then
            exit(No);
        if Evaluate(N, CopyStr(No, 2)) then
            exit(Format(N));
        exit(CopyStr(No, 2));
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
        Entries += RunTag + ';';
        RunOpen := false;
    end;
}

page 90050 "HDF Views List"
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
                        if BatchFilter = 4 then
                            Rec.SetRange(Batch, 1, 2)
                        else
                            if BatchFilter = 7 then begin
                                Rec.SetRange(Batch);
                                Rec.SetRange(Skip, true);
                            end else
                                Rec.SetRange(Batch, BatchFilter);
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
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
        Log.Setup(Rec);
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Batch := BatchFilter;
        Log.Add('W');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.AddRead(Rec);
    end;

    var
        Log: Codeunit "HDF Views Log";
        BatchFilter: Integer;
        ActionShown: Boolean;
}

page 90051 "HDF Views Desc"
{
    PageType = List;
    SourceTable = "HDF Row";
    SourceTableView = order(descending);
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
                        Rec.SetRange(Batch, BatchFilter);
                        Rec.FilterGroup(0);
                        ActionShown := true;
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
                end;
            }
        }
    }
    trigger OnOpenPage()
    begin
        Log.Add('O');
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Batch := BatchFilter;
        Log.Add('W');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.AddRead(Rec);
    end;

    var
        Log: Codeunit "HDF Views Log";
        BatchFilter: Integer;
        ActionShown: Boolean;
}

page 90052 "HDF Views XRec"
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
                        Rec.SetRange(Batch, BatchFilter);
                        Rec.FilterGroup(0);
                        ActionShown := true;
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
                    Log.Add('A' + Log.Num(Rec."No.") + '(x' + Log.Num(xRec."No.") + ')');
                end;
            }
        }
    }
    trigger OnOpenPage()
    begin
        Log.Add('O');
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Batch := BatchFilter;
        Log.Add('W(x' + Log.Num(xRec."No.") + ')');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.AddReadX(Rec, xRec);
    end;

    var
        Log: Codeunit "HDF Views Log";
        BatchFilter: Integer;
        ActionShown: Boolean;
}
