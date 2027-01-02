// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modify-method
// Scope: in-scope
// Objects of the ListHeaderFilterNewLine{RecCall,RecAssign,ViewMarks,RowCount,Navigation}Tests.al files: what record calls, assignments,
//   view filters, row counts and New/Previous/Last do while a List opened with OpenEdit stands on the new, empty line that a header
//   filter leaves.
// Measured on BC 28.5, two runs with equal results.
// BC versions: 27-29

// local object: the rows the Lists under test show
table 80130 "NLA Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Batch; Integer) { }
        field(3; Note; Text[30]) { }
        field(4; Rank; Integer) { }
        field(5; Kind; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// singleinstance-shared-on-purpose: pages and tests share this log; each test empties it with Start() first.
// Consecutive reads of rows with rising or falling numbers are written as one run: R1-20.
codeunit 80123 "NLA Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        RunKind: Text;
        RunFrom: Integer;
        RunTo: Integer;
        RunStep: Integer;

    procedure XRow(Kind: Text; No: Code[20]; XNo: Code[20])
    var
        N: Integer;
        X: Integer;
        Rel: Text;
    begin
        Rel := XNo;
        if (CopyStr(No, 1, 1) = 'K') and (StrLen(No) = 4) then begin
            if XNo = No then
                Rel := '=';
            if (CopyStr(XNo, 1, 1) = 'K') and (StrLen(XNo) = 4) then begin
                Evaluate(N, CopyStr(No, 2));
                Evaluate(X, CopyStr(XNo, 2));
                if X = N - 1 then
                    Rel := '-1';
                if X = N + 1 then
                    Rel := '+1';
            end;
            Row(Kind + '[x' + Rel + ']', No, '');
        end else
            Add(Kind + '[x' + Rel + ']_' + No);
    end;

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
        if (CopyStr(No, 1, 1) <> 'K') or (StrLen(No) <> 4) or (Note <> '') then begin
            if Note <> '' then
                Note := '/' + Note;
            Add(Kind + '_' + No + Note);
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

    // The row count, then every row that is not a seeded one: No/Batch/Note/Kind.
    procedure Stored() Result: Text
    var
        NlaRow: Record "NLA Row";
    begin
        Result := Format(NlaRow.Count());
        if NlaRow.FindSet() then
            repeat
                if (CopyStr(NlaRow."No.", 1, 1) <> 'K') or (StrLen(NlaRow."No.") <> 4) or (NlaRow.Note <> '') then
                    Result += StrSubstNo(';%1/%2/%3/%4', NlaRow."No.", NlaRow.Batch, NlaRow.Note, NlaRow.Kind);
            until NlaRow.Next() = 0;
    end;

    procedure Seed(No: Code[20]; Batch: Integer; Rank: Integer; Kind: Integer)
    var
        NlaRow: Record "NLA Row";
    begin
        NlaRow.Init();
        NlaRow."No." := No;
        NlaRow.Batch := Batch;
        NlaRow.Rank := Rank;
        NlaRow.Kind := Kind;
        NlaRow.Insert();
    end;

    // Rows FromNo to ToNo of the batch: K001, K002, ...
    procedure Rows(Batch: Integer; FromNo: Integer; ToNo: Integer)
    var
        I: Integer;
    begin
        for I := FromNo to ToNo do
            Seed(CopyStr('K' + Format(I, 0, '<Integer,3><Filler Character,0>'), 1, 20), Batch, I, 0);
    end;
}

// local object: a List under test; its row triggers, view and actions are what is measured
page 80143 "NLA PN"
{
    PageType = List;
    SourceTable = "NLA Row";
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
            action(MFirst)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.FindFirst();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(MFirstU)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.FindFirst();
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(MLast)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.FindLast();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(MLastU)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.FindLast();
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(MNext)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    if Rec.Next() = 0 then;
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(MNextU)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    if Rec.Next() = 0 then;
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(MPrev)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    if Rec.Next(-1) = 0 then;
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(MPrevU)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    if Rec.Next(-1) = 0 then;
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(MGet1)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.Get('K001');
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(MGet1U)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.Get('K001');
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(MPos1)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    NlaRow.Get('K001');
                    Rec.SetPosition(NlaRow.GetPosition());
                    if Rec.Find('=') then;
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(MPos1U)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    NlaRow.Get('K001');
                    Rec.SetPosition(NlaRow.GetPosition());
                    if Rec.Find('=') then;
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(MGet3)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.Get('K002');
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(MGet3U)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.Get('K002');
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(MPos3)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    NlaRow.Get('K002');
                    Rec.SetPosition(NlaRow.GetPosition());
                    if Rec.Find('=') then;
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(MPos3U)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    NlaRow.Get('K002');
                    Rec.SetPosition(NlaRow.GetPosition());
                    if Rec.Find('=') then;
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(MGet45)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.Get('K023');
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(MGet45U)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.Get('K023');
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(MPos45)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    NlaRow.Get('K023');
                    Rec.SetPosition(NlaRow.GetPosition());
                    if Rec.Find('=') then;
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(MPos45U)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    NlaRow.Get('K023');
                    Rec.SetPosition(NlaRow.GetPosition());
                    if Rec.Find('=') then;
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(SNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.Note := 'x';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(SNoteUT)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(SNoteUF)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.Note := 'x';
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(SNoteSR)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(SKey)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'Z9';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(SKeyUT)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'Z9';
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(SKeyUF)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'Z9';
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(SKeySR)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'Z9';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(SBoth)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'Z9';
                    Rec.Note := 'x';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(SBothUT)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'Z9';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(SBothUF)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'Z9';
                    Rec.Note := 'x';
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(SBothSR)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'Z9';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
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

    var
        Log: Codeunit "NLA Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

// local object: a List under test; its row triggers, view and actions are what is measured
page 80158 "NLA PR"
{
    PageType = List;
    SourceTable = "NLA Row";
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
        Log: Codeunit "NLA Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

// local object: a List under test; its row triggers, view and actions are what is measured
page 80159 "NLA PC"
{
    PageType = List;
    SourceTable = "NLA Row";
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
        Log: Codeunit "NLA Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

// local object: a List under test; its row triggers, view and actions are what is measured
page 80160 "NLA PB"
{
    PageType = List;
    SourceTable = "NLA Row";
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
            action(MFirst)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.FindFirst();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(MFirstU)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.FindFirst();
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(MLast)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.FindLast();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(MLastU)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.FindLast();
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(MNext)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    if Rec.Next() = 0 then;
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(MNextU)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    if Rec.Next() = 0 then;
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(MPrev)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    if Rec.Next(-1) = 0 then;
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(MPrevU)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    if Rec.Next(-1) = 0 then;
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(MGet1)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.Get('K001');
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(MGet1U)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.Get('K001');
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(MPos1)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    NlaRow.Get('K001');
                    Rec.SetPosition(NlaRow.GetPosition());
                    if Rec.Find('=') then;
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(MPos1U)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    NlaRow.Get('K001');
                    Rec.SetPosition(NlaRow.GetPosition());
                    if Rec.Find('=') then;
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(MGet3)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.Get('K002');
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(MGet3U)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.Get('K002');
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(MPos3)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    NlaRow.Get('K002');
                    Rec.SetPosition(NlaRow.GetPosition());
                    if Rec.Find('=') then;
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(MPos3U)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    NlaRow.Get('K002');
                    Rec.SetPosition(NlaRow.GetPosition());
                    if Rec.Find('=') then;
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(MGet45)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.Get('K023');
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(MGet45U)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.Get('K023');
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(MPos45)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    NlaRow.Get('K023');
                    Rec.SetPosition(NlaRow.GetPosition());
                    if Rec.Find('=') then;
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(MPos45U)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    NlaRow.Get('K023');
                    Rec.SetPosition(NlaRow.GetPosition());
                    if Rec.Find('=') then;
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(SNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.Note := 'x';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(SNoteUT)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(SNoteUF)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.Note := 'x';
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(SNoteSR)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(SKey)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'Z9';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(SKeyUT)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'Z9';
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(SKeyUF)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'Z9';
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(SKeySR)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'Z9';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(SBoth)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'Z9';
                    Rec.Note := 'x';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(SBothUT)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'Z9';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(SBothUF)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'Z9';
                    Rec.Note := 'x';
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(SBothSR)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    NlaRow: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'Z9';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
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

    trigger OnAfterGetCurrRecord()
    begin
        Log.Row('C', Rec."No.", Rec.Note);
    end;

    var
        Log: Codeunit "NLA Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

// local object: a List under test; its row triggers, view and actions are what is measured
page 80161 "NLA VN"
{
    PageType = List;
    SourceTable = "NLA Row";
    SourceTableView = where(Kind = const(0));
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
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        FilterRows();
    end;

    var
        Log: Codeunit "NLA Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

// local object: a List under test; its row triggers, view and actions are what is measured
page 80162 "NLA VB"
{
    PageType = List;
    SourceTable = "NLA Row";
    SourceTableView = where(Kind = const(0));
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

    trigger OnAfterGetCurrRecord()
    begin
        Log.Row('C', Rec."No.", Rec.Note);
    end;

    var
        Log: Codeunit "NLA Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

// local object: a List under test; its row triggers, view and actions are what is measured
page 80163 "NLA ON"
{
    PageType = List;
    SourceTable = "NLA Row";
    SourceTableView = where(Kind = const(0));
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
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        Rec.SetFilter(Rank, '<>0');
        FilterRows();
    end;

    var
        Log: Codeunit "NLA Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

// local object: a List under test; its row triggers, view and actions are what is measured
page 80164 "NLA OB"
{
    PageType = List;
    SourceTable = "NLA Row";
    SourceTableView = where(Kind = const(0));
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
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        Rec.SetFilter(Rank, '<>0');
        FilterRows();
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
        Log: Codeunit "NLA Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

// local object: a List under test; its row triggers, view and actions are what is measured
page 80165 "NLA MN"
{
    PageType = List;
    SourceTable = "NLA Row";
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
        }
    }

    trigger OnOpenPage()
    var
        NlaRow: Record "NLA Row";
    begin
        Log.Add('O');
        NlaRow.SetRange(Kind, 0);
        if NlaRow.FindSet() then
            repeat
                Rec := NlaRow;
                Rec.Mark(true);
            until NlaRow.Next() = 0;
        Clear(Rec."No.");
        Rec.MarkedOnly(true);
        FilterRows();
    end;

    var
        Log: Codeunit "NLA Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

// local object: a List under test; its row triggers, view and actions are what is measured
page 80166 "NLA MB"
{
    PageType = List;
    SourceTable = "NLA Row";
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
        }
    }

    trigger OnOpenPage()
    var
        NlaRow: Record "NLA Row";
    begin
        Log.Add('O');
        NlaRow.SetRange(Kind, 0);
        if NlaRow.FindSet() then
            repeat
                Rec := NlaRow;
                Rec.Mark(true);
            until NlaRow.Next() = 0;
        Clear(Rec."No.");
        Rec.MarkedOnly(true);
        FilterRows();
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
        Log: Codeunit "NLA Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

// local object: a List under test; its row triggers, view and actions are what is measured
page 80167 "NLA EC"
{
    PageType = List;
    SourceTable = "NLA Row";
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
        Log.Add('W' + Format(BelowxRec, 0, 2) + '_' + xRec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Row('C', Rec."No.", Rec.Note);
    end;

    var
        Log: Codeunit "NLA Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

// local object: a List under test; its row triggers, view and actions are what is measured
page 80168 "NLA EB"
{
    PageType = List;
    SourceTable = "NLA Row";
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
        Log.Add('W' + Format(BelowxRec, 0, 2) + '_' + xRec."No.");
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
        Log: Codeunit "NLA Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}
