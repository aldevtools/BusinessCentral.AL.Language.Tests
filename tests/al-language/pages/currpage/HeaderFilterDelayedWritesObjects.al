// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testaction/testaction-invoke-method
// Scope: in-scope
// Fixtures of HeaderFilterDelayedWritesTests.al.
// local object: the page shape and its log are what is under test.
// Probe (al-runner issue 6924): a header control of a List with DelayedInsert sets a filter and calls CurrPage.Update(false). Then other calls run.
//   An action inserts, modifies or deletes several rows while the page stands on the blank new line or on a row.
// Measured elsewhere: actions that only read or insert: codeunit 87403 "HLV Action Tests"; actions that commit: codeunit 87405 "HLC Commit Tests".

// Each test codeunit has its own log; each test empties it with Start() first.
codeunit 90065 "HDF Writes Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        RunTag: Text;
        RunOpen: Boolean;
        RunFrom: Integer;
        RunTo: Integer;
        Param: Integer;
        ModFrom: Integer;
        ModTo: Integer;
        Letter: Text;
        LetterFrom: Integer;
        LetterTo: Integer;
        LetterStep: Integer;
        Marked: Boolean;

    procedure Start(Rows: Integer)
    var
        R: Record "HDF Row";
        I: Integer;
    begin
        Entries := '';
        Marked := false;
        Param := 0;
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

    procedure SetN(NewN: Integer)
    begin
        Param := NewN;
    end;

    procedure SetMod(From: Integer; Upto: Integer)
    begin
        ModFrom := From;
        ModTo := Upto;
    end;

    // Delete the first Param rows of batch 1, then move rows ModFrom..ModTo out of the filter.
    procedure DelModN()
    var
        R: Record "HDF Row";
        I: Integer;
    begin
        DelFirstN();
        if ModFrom = 0 then
            exit;
        for I := ModFrom to ModTo do begin
            R.Get(Code3(I));
            R.Batch := 9;
            R.Modify();
        end;
    end;

    procedure InsFirstN()
    var
        I: Integer;
    begin
        for I := 1 to Param do
            AddCode(Pad('A', I), 1, 200 + I);
    end;

    procedure DelFirstN()
    var
        R: Record "HDF Row";
        I: Integer;
    begin
        R.SetRange(Batch, 1);
        // In the marked view the first rows it lists are behind the five unmarked ones.
        if Marked then
            R.SetFilter("No.", '>=%1', Code3(6));
        for I := 1 to Param do begin
            R.FindFirst();
            R.Delete();
        end;
    end;

    // The page of the next OnOpenPage lists only marked rows: every row but the first five.
    procedure SetMarked()
    begin
        Marked := true;
    end;

    // Called from OnOpenPage of page 90063 "HDF Writes Both".
    procedure Setup(var R: Record "HDF Row")
    var
        M: Record "HDF Row";
        I: Integer;
    begin
        if not Marked then
            exit;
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

    procedure Pad(First: Text; Number: Integer): Code[20]
    begin
        exit(CopyStr(First + Format(Number, 0, '<Integer,3><Filler Character,0>'), 1, 20));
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

page 90062 "HDF Writes List"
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
            action(InsN)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Log.AddAction('A', Rec);
                    Log.InsFirstN();
                    Log.AddAction('a', Rec);
                end;
            }
            action(DelN)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Log.AddAction('A', Rec);
                    Log.DelFirstN();
                    Log.AddAction('a', Rec);
                end;
            }
            action(Ins10First) { ApplicationArea = All; trigger OnAction() begin Ins('K000A', 10); end; }
            action(Ins19First) { ApplicationArea = All; trigger OnAction() begin Ins('K000A', 19); end; }
            action(Ins2First) { ApplicationArea = All; trigger OnAction() begin Ins('K000A', 2); end; }
            action(Ins20First) { ApplicationArea = All; trigger OnAction() begin Ins('K000A', 20); end; }
            action(Ins2Last) { ApplicationArea = All; trigger OnAction() begin Ins('K999A', 2); end; }
            action(Ins2Mid) { ApplicationArea = All; trigger OnAction() begin Ins('K020M', 2); end; }
            action(Mod2)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    R: Record "HDF Row";
                    I: Integer;
                begin
                    Log.AddAction('A', Rec);
                    for I := 1 to 2 do begin
                        R.Get(Log.Code3(I));
                        R.Sort := 500 + I;
                        R.Modify();
                    end;
                    Log.AddAction('a', Rec);
                end;
            }
            action(DelFirst2)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    R: Record "HDF Row";
                begin
                    Log.AddAction('A', Rec);
                    R.SetRange("No.", Log.Code3(1), Log.Code3(2));
                    R.FindSet();
                    repeat
                        R.Delete();
                    until R.Next() = 0;
                    Log.AddAction('a', Rec);
                end;
            }
            action(DelLast2)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    R: Record "HDF Row";
                    I: Integer;
                begin
                    Log.AddAction('A', Rec);
                    R.FindLast();
                    R.Delete();
                    R.FindLast();
                    R.Delete();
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

    local procedure Ins(Prefix: Text; Count: Integer)
    var
        I: Integer;
    begin
        Log.AddAction('A', Rec);
        for I := 1 to Count do
            Log.AddCode(CopyStr(Prefix + Format(I, 0, '<Integer,2><Filler Character,0>'), 1, 20), 1, 200 + I);
        Log.AddAction('a', Rec);
    end;

    var
        Log: Codeunit "HDF Writes Log";
        BatchFilter: Integer;
        ActionShown: Boolean;
}

page 90063 "HDF Writes Both"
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
                        CurrPage.Update(false);
                        Log.Add('v');
                    end;
                }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(RowBatchCtl; Rec.Batch) { ApplicationArea = All; }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(ModN)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Log.AddAction('A', Rec);
                    Log.DelModN();
                    Log.AddAction('a', Rec);
                end;
            }
            action(Ins20First)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    I: Integer;
                begin
                    Log.AddAction('A', Rec);
                    for I := 1 to 20 do
                        Log.AddCode(CopyStr('K000A' + Format(I, 0, '<Integer,2><Filler Character,0>'), 1, 20), 1, 200 + I);
                    Log.AddAction('a', Rec);
                end;
            }
            action(DelN)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Log.AddAction('A', Rec);
                    Log.DelFirstN();
                    Log.AddAction('a', Rec);
                end;
            }
            action(DelFirst2)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    R: Record "HDF Row";
                begin
                    Log.AddAction('A', Rec);
                    R.Get(Log.Code3(1));
                    R.Delete();
                    R.Get(Log.Code3(2));
                    R.Delete();
                    Log.AddAction('a', Rec);
                end;
            }
            action(InsN)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Log.AddAction('A', Rec);
                    Log.InsFirstN();
                    Log.AddAction('a', Rec);
                end;
            }
            action(ReadRec)
            {
                ApplicationArea = All;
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

    trigger OnAfterGetCurrRecord()
    begin
        Log.AddRec('C', Rec);
    end;

    var
        Log: Codeunit "HDF Writes Log";
        BatchFilter: Integer;
}
