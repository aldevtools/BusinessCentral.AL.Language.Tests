// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-update-method
// Scope: in-scope
// Fixtures of the ListHeaderFilterNewLineSizes*Tests.al files: Lists with DelayedInsert whose header control sets the
//   filter of filter group 2 and calls CurrPage.Update(false). The pages differ in their row triggers, their
//   SourceTableView, a marked selection and a value that OnNewRecord sets. The log writes rows with rising or falling
//   numbers as one entry (R1-20), so that long views stay readable.
// local object: the page shape (row triggers, SourceTableView, DelayedInsert, the actions) is what is under test.

table 80144 "HFR Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Batch; Integer) { }
        field(3; Note; Text[30]) { }
        field(4; Rank; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// singleinstance-shared-on-purpose: pages and tests share this log; each test empties it with Start() first.
// Consecutive reads of rows with rising or falling numbers are written as one run: R1-20.
codeunit 80144 "HFR Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        RunKind: Text;
        RunFrom: Integer;
        RunTo: Integer;
        RunStep: Integer;

    procedure Start()
    begin
        Entries := '';
        RunKind := '';
    end;

    procedure Add(Entry: Text)
    begin
        Flush();
        Entries += Entry + ';';
    end;

    procedure Row(Kind: Text; No: Code[20]; Note: Text)
    var
        Number: Integer;
    begin
        if (No = '') or (Note <> '') then begin
            Add(Kind + '_' + CopyStr(No, 2) + Note);
            exit;
        end;
        Evaluate(Number, CopyStr(No, 2));
        if RunKind = Kind then
            if (Abs(Number - RunTo) = 1) and (RunStep in [0, Number - RunTo]) then begin
                RunStep := Number - RunTo;
                RunTo := Number;
                exit;
            end;
        Flush();
        RunKind := Kind;
        RunFrom := Number;
        RunTo := Number;
        RunStep := 0;
    end;

    local procedure Flush()
    begin
        if RunKind = '' then
            exit;
        Entries += RunKind + Format(RunFrom);
        if RunTo <> RunFrom then
            Entries += '-' + Format(RunTo);
        Entries += ';';
        RunKind := '';
    end;

    procedure Take() Result: Text
    begin
        Flush();
        Result := Entries;
        Entries := '';
    end;

    // Rows FromNo to ToNo of the batch: K001, K002, ...
    procedure Rows(Batch: Integer; FromNo: Integer; ToNo: Integer)
    var
        HfrRow: Record "HFR Row";
        I: Integer;
    begin
        for I := FromNo to ToNo do begin
            HfrRow.Init();
            HfrRow."No." := CopyStr('K' + Format(I, 0, '<Integer,3><Filler Character,0>'), 1, 20);
            HfrRow.Batch := Batch;
            HfrRow.Rank := I;
            HfrRow.Insert();
        end;
    end;
}

page 80144 "HFR RecNew"
{
    PageType = List;
    SourceTable = "HFR Row";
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
                        FilterRows();
                        CurrPage.Update(false);
                        Log.Add('v');
                    end;
                }
                field(ClearCtl; BatchFilter)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('V');
                        Rec.FilterGroup(2);
                        Rec.SetRange(Batch);
                        Rec.FilterGroup(0);
                        CurrPage.Update(false);
                        Log.Add('v');
                    end;
                }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nothing)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(FindFirst)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.FindFirst();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(FindFirstUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.FindFirst();
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(GetMid)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.Get('K002');
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(GetMidUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.Get('K002');
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(FindNext)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    if Rec.Find('=><') then
                        Rec.Next();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(FindNextUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    if Rec.Find('=><') then
                        Rec.Next();
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        FilterRows();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Batch := BatchFilter;
        Log.Add('W');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Row('R', Rec."No.", Rec.Note);
    end;

    var
        Log: Codeunit "HFR Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

page 80145 "HFR Both"
{
    PageType = List;
    SourceTable = "HFR Row";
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
                        FilterRows();
                        CurrPage.Update(false);
                        Log.Add('v');
                    end;
                }
                field(ClearCtl; BatchFilter)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('V');
                        Rec.FilterGroup(2);
                        Rec.SetRange(Batch);
                        Rec.FilterGroup(0);
                        CurrPage.Update(false);
                        Log.Add('v');
                    end;
                }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nothing)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(FindFirst)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.FindFirst();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(FindFirstUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.FindFirst();
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(GetMid)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.Get('K002');
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(GetMidUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.Get('K002');
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(FindNext)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    if Rec.Find('=><') then
                        Rec.Next();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(FindNextUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    if Rec.Find('=><') then
                        Rec.Next();
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        FilterRows();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Batch := BatchFilter;
        Log.Add('W');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Row('R', Rec."No.", Rec.Note);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Row('C', Rec."No.", Rec.Note);
    end;

    var
        Log: Codeunit "HFR Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

page 80146 "HFR Curr"
{
    PageType = List;
    SourceTable = "HFR Row";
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
                        FilterRows();
                        CurrPage.Update(false);
                        Log.Add('v');
                    end;
                }
                field(ClearCtl; BatchFilter)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('V');
                        Rec.FilterGroup(2);
                        Rec.SetRange(Batch);
                        Rec.FilterGroup(0);
                        CurrPage.Update(false);
                        Log.Add('v');
                    end;
                }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nothing)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(FindFirst)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.FindFirst();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(FindFirstUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.FindFirst();
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(GetMid)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.Get('K002');
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(GetMidUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.Get('K002');
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(FindNext)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    if Rec.Find('=><') then
                        Rec.Next();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(FindNextUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    if Rec.Find('=><') then
                        Rec.Next();
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        FilterRows();
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Row('C', Rec."No.", Rec.Note);
    end;

    var
        Log: Codeunit "HFR Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

page 80147 "HFR Rec"
{
    PageType = List;
    SourceTable = "HFR Row";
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
                        FilterRows();
                        CurrPage.Update(false);
                        Log.Add('v');
                    end;
                }
                field(ClearCtl; BatchFilter)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('V');
                        Rec.FilterGroup(2);
                        Rec.SetRange(Batch);
                        Rec.FilterGroup(0);
                        CurrPage.Update(false);
                        Log.Add('v');
                    end;
                }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nothing)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(FindFirst)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.FindFirst();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(FindFirstUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.FindFirst();
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(GetMid)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.Get('K002');
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(GetMidUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.Get('K002');
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(FindNext)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    if Rec.Find('=><') then
                        Rec.Next();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(FindNextUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    if Rec.Find('=><') then
                        Rec.Next();
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        FilterRows();
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Row('R', Rec."No.", Rec.Note);
    end;

    var
        Log: Codeunit "HFR Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

page 80148 "HFR RecNewDesc"
{
    PageType = List;
    SourceTable = "HFR Row";
    SourceTableView = sorting("No.") order(descending);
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
                        FilterRows();
                        CurrPage.Update(false);
                        Log.Add('v');
                    end;
                }
                field(ClearCtl; BatchFilter)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('V');
                        Rec.FilterGroup(2);
                        Rec.SetRange(Batch);
                        Rec.FilterGroup(0);
                        CurrPage.Update(false);
                        Log.Add('v');
                    end;
                }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nothing)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(FindFirst)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.FindFirst();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(FindFirstUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.FindFirst();
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(GetMid)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.Get('K002');
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(GetMidUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.Get('K002');
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(FindNext)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    if Rec.Find('=><') then
                        Rec.Next();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(FindNextUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    if Rec.Find('=><') then
                        Rec.Next();
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        FilterRows();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Batch := BatchFilter;
        Log.Add('W');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Row('R', Rec."No.", Rec.Note);
    end;

    var
        Log: Codeunit "HFR Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

page 80149 "HFR BothDesc"
{
    PageType = List;
    SourceTable = "HFR Row";
    SourceTableView = sorting("No.") order(descending);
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
                        FilterRows();
                        CurrPage.Update(false);
                        Log.Add('v');
                    end;
                }
                field(ClearCtl; BatchFilter)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('V');
                        Rec.FilterGroup(2);
                        Rec.SetRange(Batch);
                        Rec.FilterGroup(0);
                        CurrPage.Update(false);
                        Log.Add('v');
                    end;
                }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nothing)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(FindFirst)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.FindFirst();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(FindFirstUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.FindFirst();
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(GetMid)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.Get('K002');
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(GetMidUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.Get('K002');
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(FindNext)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    if Rec.Find('=><') then
                        Rec.Next();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(FindNextUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    if Rec.Find('=><') then
                        Rec.Next();
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        FilterRows();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Batch := BatchFilter;
        Log.Add('W');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Row('R', Rec."No.", Rec.Note);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Row('C', Rec."No.", Rec.Note);
    end;

    var
        Log: Codeunit "HFR Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

page 80150 "HFR ViewF"
{
    PageType = List;
    SourceTable = "HFR Row";
    SourceTableView = where(Rank = filter(<> 2));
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
                        FilterRows();
                        CurrPage.Update(false);
                        Log.Add('v');
                    end;
                }
                field(ClearCtl; BatchFilter)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('V');
                        Rec.FilterGroup(2);
                        Rec.SetRange(Batch);
                        Rec.FilterGroup(0);
                        CurrPage.Update(false);
                        Log.Add('v');
                    end;
                }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nothing)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(FindFirst)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.FindFirst();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(FindFirstUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.FindFirst();
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(GetMid)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.Get('K002');
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(GetMidUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.Get('K002');
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(FindNext)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    if Rec.Find('=><') then
                        Rec.Next();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(FindNextUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    if Rec.Find('=><') then
                        Rec.Next();
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        FilterRows();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Batch := BatchFilter;
        Log.Add('W');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Row('R', Rec."No.", Rec.Note);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Row('C', Rec."No.", Rec.Note);
    end;

    var
        Log: Codeunit "HFR Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

page 80151 "HFR Marked"
{
    PageType = List;
    SourceTable = "HFR Row";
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
                        FilterRows();
                        CurrPage.Update(false);
                        Log.Add('v');
                    end;
                }
                field(ClearCtl; BatchFilter)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('V');
                        Rec.FilterGroup(2);
                        Rec.SetRange(Batch);
                        Rec.FilterGroup(0);
                        CurrPage.Update(false);
                        Log.Add('v');
                    end;
                }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nothing)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(FindFirst)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.FindFirst();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(FindFirstUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.FindFirst();
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(GetMid)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.Get('K002');
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(GetMidUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.Get('K002');
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(FindNext)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    if Rec.Find('=><') then
                        Rec.Next();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(FindNextUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    if Rec.Find('=><') then
                        Rec.Next();
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        HfrRow: Record "HFR Row";
    begin
        Log.Add('O');
        HfrRow.SetFilter(Rank, '<>2');
        if HfrRow.FindSet() then
            repeat
                Rec := HfrRow;
                Rec.Mark(true);
            until HfrRow.Next() = 0;
        Clear(Rec."No.");
        Rec.MarkedOnly(true);
        FilterRows();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Batch := BatchFilter;
        Log.Add('W');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Row('R', Rec."No.", Rec.Note);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Row('C', Rec."No.", Rec.Note);
    end;

    var
        Log: Codeunit "HFR Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

page 80152 "HFR NewNote"
{
    PageType = List;
    SourceTable = "HFR Row";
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
                        FilterRows();
                        CurrPage.Update(false);
                        Log.Add('v');
                    end;
                }
                field(ClearCtl; BatchFilter)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('V');
                        Rec.FilterGroup(2);
                        Rec.SetRange(Batch);
                        Rec.FilterGroup(0);
                        CurrPage.Update(false);
                        Log.Add('v');
                    end;
                }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nothing)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(FindFirst)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.FindFirst();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(FindFirstUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.FindFirst();
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(GetMid)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.Get('K002');
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(GetMidUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.Get('K002');
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(FindNext)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    if Rec.Find('=><') then
                        Rec.Next();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(FindNextUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    if Rec.Find('=><') then
                        Rec.Next();
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        FilterRows();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Batch := BatchFilter;
        Rec.Note := 'new';
        Log.Add('W');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Row('R', Rec."No.", Rec.Note);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Row('C', Rec."No.", Rec.Note);
    end;

    var
        Log: Codeunit "HFR Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}
