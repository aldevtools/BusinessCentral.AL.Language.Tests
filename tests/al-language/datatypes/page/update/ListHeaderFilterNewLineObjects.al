// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-update-method
// Scope: in-scope
// Fixtures of the ListHeaderFilterNewLine*Tests.al files: Lists with DelayedInsert, a header control whose OnValidate sets a filter in
//   filter group 2 and calls CurrPage.Update(false), and actions. The pages differ in their row triggers, their page extensions, their
//   event subscribers, their SourceTableView and MultipleNewLines.
// The extensions and subscribers are on pages of this file only and write only to the log codeunit of this file.
// local object: the page shape (row triggers, DelayedInsert, the header control and the actions) is what is under test.

table 80103 "HFN Row"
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
        key(ByBatch; Batch) { }
        key(ByRank; Rank) { }
    }
}

// singleinstance-shared-on-purpose: pages and tests share this log; each test empties it with Start() first.
codeunit 80109 "HFN Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        StartBatch: Integer;

    procedure Start(NewStartBatch: Integer)
    begin
        Entries := '';
        StartBatch := NewStartBatch;
    end;

    procedure GetStartBatch(): Integer
    begin
        exit(StartBatch);
    end;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;

    procedure AddRow(No: Code[20]; Batch: Integer)
    begin
        InsertRow(No, Batch, '');
    end;

    procedure AddNoteRow(No: Code[20]; Batch: Integer)
    begin
        InsertRow(No, Batch, 'x');
    end;

    procedure FirstRow(Batch: Integer): Code[20]
    var
        Row: Record "HFN Row";
    begin
        Row.SetRange(Batch, Batch);
        Row.FindFirst();
        exit(Row."No.");
    end;

    procedure ModifyRow(No: Code[20])
    var
        Row: Record "HFN Row";
    begin
        Row.Get(No);
        Row.Note := 'x';
        Row.Modify();
    end;

    procedure ModifyRows(Batch: Integer)
    var
        Row: Record "HFN Row";
    begin
        Row.SetRange(Batch, Batch);
        Row.ModifyAll(Note, 'x');
    end;

    procedure DeleteRow(No: Code[20])
    var
        Row: Record "HFN Row";
    begin
        Row.Get(No);
        Row.Delete();
    end;

    procedure DeleteRows(Batch: Integer)
    var
        Row: Record "HFN Row";
    begin
        Row.SetRange(Batch, Batch);
        Row.DeleteAll();
    end;

    procedure RenameRow(No: Code[20]; NewNo: Code[20])
    var
        Row: Record "HFN Row";
    begin
        Row.Get(No);
        Row.Rename(NewNo);
    end;

    // Rank runs against the primary key within a batch, so a view sorted by Rank shows the rows in the other order.
    local procedure InsertRow(No: Code[20]; Batch: Integer; Note: Text[30])
    var
        Row: Record "HFN Row";
        Digits: Integer;
    begin
        Row.Init();
        Row."No." := No;
        Row.Batch := Batch;
        Row.Note := Note;
        Evaluate(Digits, CopyStr(No, 2));
        Row.Rank := -Digits;
        Row.Insert();
    end;
}

page 80100 "HFN RecNew"
{
    PageType = List;
    SourceTable = "HFN Row";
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
                field(RowBatchCtl; Rec.Batch) { ApplicationArea = All; }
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
                    Log.Add('A:' + Rec."No.");
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(AddUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.AddRow('Z1', BatchFilter);
                    Log.AddRow('Z2', BatchFilter);
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(Upd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(AddFirst)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.AddRow('A0', BatchFilter);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(AddFirstUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.AddRow('A0', BatchFilter);
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(AddMid)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.AddRow('B15', BatchFilter);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(AddMidUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.AddRow('B15', BatchFilter);
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(FindLast)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Rec.FindLast();
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(FindLastUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Rec.FindLast();
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(SetNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Rec.Note := 'x';
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(SetNoteUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Rec.Note := 'x';
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(DelFirst)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.DeleteRow(Log.FirstRow(BatchFilter));
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(DelFirstUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.DeleteRow(Log.FirstRow(BatchFilter));
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(DelLast)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.DeleteRow('B3');
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(DelLastUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.DeleteRow('B3');
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(DelAll)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.DeleteRows(BatchFilter);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(DelAllUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.DeleteRows(BatchFilter);
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(ModFirst)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.ModifyRow('B1');
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(ModFirstUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.ModifyRow('B1');
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(ModLast)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.ModifyRow('B3');
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(ModLastUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.ModifyRow('B3');
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(ModAll)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.ModifyRows(BatchFilter);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(ModAllUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.ModifyRows(BatchFilter);
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(DelIns)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.DeleteRow('B1');
                    Log.AddNoteRow('B1', BatchFilter);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(DelInsUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.DeleteRow('B1');
                    Log.AddNoteRow('B1', BatchFilter);
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(Rename)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.RenameRow('B1', 'B0');
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(RenameUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.RenameRow('B1', 'B0');
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(SaveRec)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    CurrPage.SaveRecord();
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(SaveRecUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    CurrPage.SaveRecord();
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(UpdTrue)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    CurrPage.Update(true);
                    Log.Add('a:' + Rec."No.");
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        BatchFilter := Log.GetStartBatch();
        FilterRows();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Batch := BatchFilter;
        Log.Add('W:' + Format(BatchFilter));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R:' + Rec."No." + Rec.Note);
    end;

    var
        Log: Codeunit "HFN Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

page 80101 "HFN Both"
{
    PageType = List;
    SourceTable = "HFN Row";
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
                field(RowBatchCtl; Rec.Batch) { ApplicationArea = All; }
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
                    Log.Add('A:' + Rec."No.");
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(AddUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.AddRow('Z1', BatchFilter);
                    Log.AddRow('Z2', BatchFilter);
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(Upd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(AddFirst)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.AddRow('A0', BatchFilter);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(AddFirstUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.AddRow('A0', BatchFilter);
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(AddMid)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.AddRow('B15', BatchFilter);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(AddMidUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.AddRow('B15', BatchFilter);
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(FindLast)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Rec.FindLast();
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(FindLastUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Rec.FindLast();
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(SetNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Rec.Note := 'x';
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(SetNoteUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Rec.Note := 'x';
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(DelFirst)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.DeleteRow(Log.FirstRow(BatchFilter));
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(DelFirstUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.DeleteRow(Log.FirstRow(BatchFilter));
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(DelLast)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.DeleteRow('B3');
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(DelLastUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.DeleteRow('B3');
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(DelAll)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.DeleteRows(BatchFilter);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(DelAllUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.DeleteRows(BatchFilter);
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(ModFirst)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.ModifyRow('B1');
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(ModFirstUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.ModifyRow('B1');
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(ModLast)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.ModifyRow('B3');
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(ModLastUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.ModifyRow('B3');
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(ModAll)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.ModifyRows(BatchFilter);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(ModAllUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.ModifyRows(BatchFilter);
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(DelIns)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.DeleteRow('B1');
                    Log.AddNoteRow('B1', BatchFilter);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(DelInsUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.DeleteRow('B1');
                    Log.AddNoteRow('B1', BatchFilter);
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(Rename)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.RenameRow('B1', 'B0');
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(RenameUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.RenameRow('B1', 'B0');
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(SaveRec)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    CurrPage.SaveRecord();
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(SaveRecUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    CurrPage.SaveRecord();
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(UpdTrue)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    CurrPage.Update(true);
                    Log.Add('a:' + Rec."No.");
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        BatchFilter := Log.GetStartBatch();
        FilterRows();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Batch := BatchFilter;
        Log.Add('W:' + Format(BatchFilter));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R:' + Rec."No." + Rec.Note);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec."No." + Rec.Note);
    end;

    var
        Log: Codeunit "HFN Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

page 80104 "HFN Curr"
{
    PageType = List;
    SourceTable = "HFN Row";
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
                field(RowBatchCtl; Rec.Batch) { ApplicationArea = All; }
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
                    Log.Add('A:' + Rec."No.");
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(AddUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.AddRow('Z1', BatchFilter);
                    Log.AddRow('Z2', BatchFilter);
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(Upd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(AddFirst)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.AddRow('A0', BatchFilter);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(AddFirstUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.AddRow('A0', BatchFilter);
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(AddMid)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.AddRow('B15', BatchFilter);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(AddMidUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.AddRow('B15', BatchFilter);
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(FindLast)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Rec.FindLast();
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(FindLastUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Rec.FindLast();
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(SetNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Rec.Note := 'x';
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(SetNoteUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Rec.Note := 'x';
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(DelFirst)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.DeleteRow(Log.FirstRow(BatchFilter));
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(DelFirstUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.DeleteRow(Log.FirstRow(BatchFilter));
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(DelLast)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.DeleteRow('B3');
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(DelLastUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.DeleteRow('B3');
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(DelAll)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.DeleteRows(BatchFilter);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(DelAllUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.DeleteRows(BatchFilter);
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(ModFirst)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.ModifyRow('B1');
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(ModFirstUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.ModifyRow('B1');
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(ModLast)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.ModifyRow('B3');
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(ModLastUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.ModifyRow('B3');
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(ModAll)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.ModifyRows(BatchFilter);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(ModAllUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.ModifyRows(BatchFilter);
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(DelIns)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.DeleteRow('B1');
                    Log.AddNoteRow('B1', BatchFilter);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(DelInsUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.DeleteRow('B1');
                    Log.AddNoteRow('B1', BatchFilter);
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(Rename)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.RenameRow('B1', 'B0');
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(RenameUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.RenameRow('B1', 'B0');
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(SaveRec)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    CurrPage.SaveRecord();
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(SaveRecUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    CurrPage.SaveRecord();
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(UpdTrue)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    CurrPage.Update(true);
                    Log.Add('a:' + Rec."No.");
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        BatchFilter := Log.GetStartBatch();
        FilterRows();
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec."No." + Rec.Note);
    end;

    var
        Log: Codeunit "HFN Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

page 80105 "HFN Rec"
{
    PageType = List;
    SourceTable = "HFN Row";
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
                field(RowBatchCtl; Rec.Batch) { ApplicationArea = All; }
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
                    Log.Add('A:' + Rec."No.");
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(AddUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.AddRow('Z1', BatchFilter);
                    Log.AddRow('Z2', BatchFilter);
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(Upd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(AddFirst)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.AddRow('A0', BatchFilter);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(AddFirstUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.AddRow('A0', BatchFilter);
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(AddMid)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.AddRow('B15', BatchFilter);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(AddMidUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.AddRow('B15', BatchFilter);
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(FindLast)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Rec.FindLast();
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(FindLastUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Rec.FindLast();
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(SetNote)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Rec.Note := 'x';
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(SetNoteUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Rec.Note := 'x';
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(DelFirst)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.DeleteRow(Log.FirstRow(BatchFilter));
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(DelFirstUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.DeleteRow(Log.FirstRow(BatchFilter));
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(DelLast)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.DeleteRow('B3');
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(DelLastUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.DeleteRow('B3');
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(DelAll)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.DeleteRows(BatchFilter);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(DelAllUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.DeleteRows(BatchFilter);
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(ModFirst)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.ModifyRow('B1');
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(ModFirstUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.ModifyRow('B1');
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(ModLast)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.ModifyRow('B3');
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(ModLastUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.ModifyRow('B3');
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(ModAll)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.ModifyRows(BatchFilter);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(ModAllUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.ModifyRows(BatchFilter);
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(DelIns)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.DeleteRow('B1');
                    Log.AddNoteRow('B1', BatchFilter);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(DelInsUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.DeleteRow('B1');
                    Log.AddNoteRow('B1', BatchFilter);
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(Rename)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.RenameRow('B1', 'B0');
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(RenameUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.RenameRow('B1', 'B0');
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(SaveRec)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    CurrPage.SaveRecord();
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(SaveRecUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    CurrPage.SaveRecord();
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(UpdTrue)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    CurrPage.Update(true);
                    Log.Add('a:' + Rec."No.");
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        BatchFilter := Log.GetStartBatch();
        FilterRows();
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R:' + Rec."No." + Rec.Note);
    end;

    var
        Log: Codeunit "HFN Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

page 80106 "HFN GetCurr"
{
    PageType = List;
    SourceTable = "HFN Row";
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
                field(RowBatchCtl; Rec.Batch) { ApplicationArea = All; }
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
                    Log.Add('A:' + Rec."No.");
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(AddUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.AddRow('Z1', BatchFilter);
                    Log.AddRow('Z2', BatchFilter);
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        BatchFilter := Log.GetStartBatch();
        FilterRows();
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R:' + Rec."No." + Rec.Note);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec."No." + Rec.Note);
    end;

    var
        Log: Codeunit "HFN Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

page 80107 "HFN CurrNew"
{
    PageType = List;
    SourceTable = "HFN Row";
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
                field(RowBatchCtl; Rec.Batch) { ApplicationArea = All; }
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
                    Log.Add('A:' + Rec."No.");
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(AddUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.AddRow('Z1', BatchFilter);
                    Log.AddRow('Z2', BatchFilter);
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        BatchFilter := Log.GetStartBatch();
        FilterRows();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Batch := BatchFilter;
        Log.Add('W:' + Format(BatchFilter));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec."No." + Rec.Note);
    end;

    var
        Log: Codeunit "HFN Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

page 80108 "HFN New"
{
    PageType = List;
    SourceTable = "HFN Row";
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
                field(RowBatchCtl; Rec.Batch) { ApplicationArea = All; }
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
                    Log.Add('A:' + Rec."No.");
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(AddUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.AddRow('Z1', BatchFilter);
                    Log.AddRow('Z2', BatchFilter);
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        BatchFilter := Log.GetStartBatch();
        FilterRows();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Batch := BatchFilter;
        Log.Add('W:' + Format(BatchFilter));
    end;

    var
        Log: Codeunit "HFN Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

page 80109 "HFN RecNewExtCurr"
{
    PageType = List;
    SourceTable = "HFN Row";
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
                field(RowBatchCtl; Rec.Batch) { ApplicationArea = All; }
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
                    Log.Add('A:' + Rec."No.");
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(AddUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.AddRow('Z1', BatchFilter);
                    Log.AddRow('Z2', BatchFilter);
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        BatchFilter := Log.GetStartBatch();
        FilterRows();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Batch := BatchFilter;
        Log.Add('W:' + Format(BatchFilter));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R:' + Rec."No." + Rec.Note);
    end;

    var
        Log: Codeunit "HFN Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

pageextension 80100 "HFN RecNewExtCurr x" extends "HFN RecNewExtCurr"
{
    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('xC:' + Rec."No." + Rec.Note);
    end;

    var
        Log: Codeunit "HFN Log";
}

page 80110 "HFN CurrExtGet"
{
    PageType = List;
    SourceTable = "HFN Row";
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
                field(RowBatchCtl; Rec.Batch) { ApplicationArea = All; }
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
                    Log.Add('A:' + Rec."No.");
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(AddUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.AddRow('Z1', BatchFilter);
                    Log.AddRow('Z2', BatchFilter);
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        BatchFilter := Log.GetStartBatch();
        FilterRows();
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec."No." + Rec.Note);
    end;

    var
        Log: Codeunit "HFN Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

pageextension 80102 "HFN CurrExtGet x" extends "HFN CurrExtGet"
{
    trigger OnAfterGetRecord()
    begin
        Log.Add('xR:' + Rec."No." + Rec.Note);
    end;

    var
        Log: Codeunit "HFN Log";
}

page 80111 "HFN RecNewExtGet"
{
    PageType = List;
    SourceTable = "HFN Row";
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
                field(RowBatchCtl; Rec.Batch) { ApplicationArea = All; }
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
                    Log.Add('A:' + Rec."No.");
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(AddUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.AddRow('Z1', BatchFilter);
                    Log.AddRow('Z2', BatchFilter);
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        BatchFilter := Log.GetStartBatch();
        FilterRows();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Batch := BatchFilter;
        Log.Add('W:' + Format(BatchFilter));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R:' + Rec."No." + Rec.Note);
    end;

    var
        Log: Codeunit "HFN Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

pageextension 80103 "HFN RecNewExtGet x" extends "HFN RecNewExtGet"
{
    trigger OnAfterGetRecord()
    begin
        Log.Add('xR:' + Rec."No." + Rec.Note);
    end;

    var
        Log: Codeunit "HFN Log";
}

page 80112 "HFN BothExtAll"
{
    PageType = List;
    SourceTable = "HFN Row";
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
                field(RowBatchCtl; Rec.Batch) { ApplicationArea = All; }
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
                    Log.Add('A:' + Rec."No.");
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(AddUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.AddRow('Z1', BatchFilter);
                    Log.AddRow('Z2', BatchFilter);
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        BatchFilter := Log.GetStartBatch();
        FilterRows();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Batch := BatchFilter;
        Log.Add('W:' + Format(BatchFilter));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R:' + Rec."No." + Rec.Note);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec."No." + Rec.Note);
    end;

    var
        Log: Codeunit "HFN Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

pageextension 80104 "HFN BothExtAll x" extends "HFN BothExtAll"
{
    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('xW:' + Rec."No." + Rec.Note);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('xR:' + Rec."No." + Rec.Note);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('xC:' + Rec."No." + Rec.Note);
    end;

    var
        Log: Codeunit "HFN Log";
}

page 80113 "HFN RecExtNew"
{
    PageType = List;
    SourceTable = "HFN Row";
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
                field(RowBatchCtl; Rec.Batch) { ApplicationArea = All; }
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
                    Log.Add('A:' + Rec."No.");
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(AddUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.AddRow('Z1', BatchFilter);
                    Log.AddRow('Z2', BatchFilter);
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        BatchFilter := Log.GetStartBatch();
        FilterRows();
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R:' + Rec."No." + Rec.Note);
    end;

    var
        Log: Codeunit "HFN Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

pageextension 80105 "HFN RecExtNew x" extends "HFN RecExtNew"
{
    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('xW:' + Rec."No." + Rec.Note);
    end;

    var
        Log: Codeunit "HFN Log";
}

page 80114 "HFN BareExtGet"
{
    PageType = List;
    SourceTable = "HFN Row";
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
                field(RowBatchCtl; Rec.Batch) { ApplicationArea = All; }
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
                    Log.Add('A:' + Rec."No.");
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(AddUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.AddRow('Z1', BatchFilter);
                    Log.AddRow('Z2', BatchFilter);
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        BatchFilter := Log.GetStartBatch();
        FilterRows();
    end;

    var
        Log: Codeunit "HFN Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

pageextension 80106 "HFN BareExtGet x" extends "HFN BareExtGet"
{
    trigger OnAfterGetRecord()
    begin
        Log.Add('xR:' + Rec."No." + Rec.Note);
    end;

    var
        Log: Codeunit "HFN Log";
}

page 80115 "HFN RecNewExtAct"
{
    PageType = List;
    SourceTable = "HFN Row";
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
                field(RowBatchCtl; Rec.Batch) { ApplicationArea = All; }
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
                    Log.Add('A:' + Rec."No.");
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(AddUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.AddRow('Z1', BatchFilter);
                    Log.AddRow('Z2', BatchFilter);
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        BatchFilter := Log.GetStartBatch();
        FilterRows();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Batch := BatchFilter;
        Log.Add('W:' + Format(BatchFilter));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R:' + Rec."No." + Rec.Note);
    end;

    var
        Log: Codeunit "HFN Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

pageextension 80107 "HFN RecNewExtAct x" extends "HFN RecNewExtAct"
{
    actions
    {
        addlast(Processing)
        {
            action(ExtAction)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
        }
    }
}

page 80116 "HFN RecNewExtTwo"
{
    PageType = List;
    SourceTable = "HFN Row";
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
                field(RowBatchCtl; Rec.Batch) { ApplicationArea = All; }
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
                    Log.Add('A:' + Rec."No.");
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(AddUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.AddRow('Z1', BatchFilter);
                    Log.AddRow('Z2', BatchFilter);
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        BatchFilter := Log.GetStartBatch();
        FilterRows();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Batch := BatchFilter;
        Log.Add('W:' + Format(BatchFilter));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R:' + Rec."No." + Rec.Note);
    end;

    var
        Log: Codeunit "HFN Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

pageextension 80108 "HFN RecNewExtTwo x" extends "HFN RecNewExtTwo"
{
    trigger OnAfterGetRecord()
    begin
        Log.Add('xR:' + Rec."No." + Rec.Note);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('xC:' + Rec."No." + Rec.Note);
    end;

    var
        Log: Codeunit "HFN Log";
}

pageextension 80109 "HFN RecNewExtTwo y" extends "HFN RecNewExtTwo"
{
    trigger OnAfterGetRecord()
    begin
        Log.Add('yR:' + Rec."No." + Rec.Note);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('yC:' + Rec."No." + Rec.Note);
    end;

    var
        Log: Codeunit "HFN Log";
}

page 80117 "HFN RecNewSubGet"
{
    PageType = List;
    SourceTable = "HFN Row";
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
                field(RowBatchCtl; Rec.Batch) { ApplicationArea = All; }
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
                    Log.Add('A:' + Rec."No.");
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(AddUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.AddRow('Z1', BatchFilter);
                    Log.AddRow('Z2', BatchFilter);
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        BatchFilter := Log.GetStartBatch();
        FilterRows();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Batch := BatchFilter;
        Log.Add('W:' + Format(BatchFilter));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R:' + Rec."No." + Rec.Note);
    end;

    var
        Log: Codeunit "HFN Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

page 80118 "HFN RecNewSubCurr"
{
    PageType = List;
    SourceTable = "HFN Row";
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
                field(RowBatchCtl; Rec.Batch) { ApplicationArea = All; }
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
                    Log.Add('A:' + Rec."No.");
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(AddUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.AddRow('Z1', BatchFilter);
                    Log.AddRow('Z2', BatchFilter);
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        BatchFilter := Log.GetStartBatch();
        FilterRows();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Batch := BatchFilter;
        Log.Add('W:' + Format(BatchFilter));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R:' + Rec."No." + Rec.Note);
    end;

    var
        Log: Codeunit "HFN Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

page 80119 "HFN BothSubAll"
{
    PageType = List;
    SourceTable = "HFN Row";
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
                field(RowBatchCtl; Rec.Batch) { ApplicationArea = All; }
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
                    Log.Add('A:' + Rec."No.");
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(AddUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.AddRow('Z1', BatchFilter);
                    Log.AddRow('Z2', BatchFilter);
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        BatchFilter := Log.GetStartBatch();
        FilterRows();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Batch := BatchFilter;
        Log.Add('W:' + Format(BatchFilter));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R:' + Rec."No." + Rec.Note);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec."No." + Rec.Note);
    end;

    var
        Log: Codeunit "HFN Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

page 80120 "HFN CurrSubGet"
{
    PageType = List;
    SourceTable = "HFN Row";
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
                field(RowBatchCtl; Rec.Batch) { ApplicationArea = All; }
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
                    Log.Add('A:' + Rec."No.");
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(AddUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.AddRow('Z1', BatchFilter);
                    Log.AddRow('Z2', BatchFilter);
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        BatchFilter := Log.GetStartBatch();
        FilterRows();
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec."No." + Rec.Note);
    end;

    var
        Log: Codeunit "HFN Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

page 80121 "HFN BareSubAll"
{
    PageType = List;
    SourceTable = "HFN Row";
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
                field(RowBatchCtl; Rec.Batch) { ApplicationArea = All; }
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
                    Log.Add('A:' + Rec."No.");
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(AddUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.AddRow('Z1', BatchFilter);
                    Log.AddRow('Z2', BatchFilter);
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        BatchFilter := Log.GetStartBatch();
        FilterRows();
    end;

    var
        Log: Codeunit "HFN Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

page 80122 "HFN RecNewByBatch"
{
    PageType = List;
    SourceTable = "HFN Row";
    SourceTableView = sorting(Batch);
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
                field(RowBatchCtl; Rec.Batch) { ApplicationArea = All; }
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
                    Log.Add('A:' + Rec."No.");
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(AddUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.AddRow('Z1', BatchFilter);
                    Log.AddRow('Z2', BatchFilter);
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        BatchFilter := Log.GetStartBatch();
        FilterRows();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Batch := BatchFilter;
        Log.Add('W:' + Format(BatchFilter));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R:' + Rec."No." + Rec.Note);
    end;

    var
        Log: Codeunit "HFN Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

page 80123 "HFN RecNewByRank"
{
    PageType = List;
    SourceTable = "HFN Row";
    SourceTableView = sorting(Rank);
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
                field(RowBatchCtl; Rec.Batch) { ApplicationArea = All; }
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
                    Log.Add('A:' + Rec."No.");
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(AddUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.AddRow('Z1', BatchFilter);
                    Log.AddRow('Z2', BatchFilter);
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        BatchFilter := Log.GetStartBatch();
        FilterRows();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Batch := BatchFilter;
        Log.Add('W:' + Format(BatchFilter));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R:' + Rec."No." + Rec.Note);
    end;

    var
        Log: Codeunit "HFN Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

page 80124 "HFN RecNewDesc"
{
    PageType = List;
    SourceTable = "HFN Row";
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
            }
            repeater(Rows)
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
            action(Nothing)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(AddUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.AddRow('Z1', BatchFilter);
                    Log.AddRow('Z2', BatchFilter);
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        BatchFilter := Log.GetStartBatch();
        FilterRows();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Batch := BatchFilter;
        Log.Add('W:' + Format(BatchFilter));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R:' + Rec."No." + Rec.Note);
    end;

    var
        Log: Codeunit "HFN Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

page 80125 "HFN RecNewMulti"
{
    PageType = List;
    SourceTable = "HFN Row";
    MultipleNewLines = true;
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
                field(RowBatchCtl; Rec.Batch) { ApplicationArea = All; }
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
                    Log.Add('A:' + Rec."No.");
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(AddUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.AddRow('Z1', BatchFilter);
                    Log.AddRow('Z2', BatchFilter);
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        BatchFilter := Log.GetStartBatch();
        FilterRows();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Batch := BatchFilter;
        Log.Add('W:' + Format(BatchFilter));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R:' + Rec."No." + Rec.Note);
    end;

    var
        Log: Codeunit "HFN Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

page 80126 "HFN BothByRank"
{
    PageType = List;
    SourceTable = "HFN Row";
    SourceTableView = sorting(Rank);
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
                field(RowBatchCtl; Rec.Batch) { ApplicationArea = All; }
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
                    Log.Add('A:' + Rec."No.");
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(AddUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.AddRow('Z1', BatchFilter);
                    Log.AddRow('Z2', BatchFilter);
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        BatchFilter := Log.GetStartBatch();
        FilterRows();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Batch := BatchFilter;
        Log.Add('W:' + Format(BatchFilter));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R:' + Rec."No." + Rec.Note);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec."No." + Rec.Note);
    end;

    var
        Log: Codeunit "HFN Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

page 80127 "HFN BothDesc"
{
    PageType = List;
    SourceTable = "HFN Row";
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
            }
            repeater(Rows)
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
            action(Nothing)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(AddUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.AddRow('Z1', BatchFilter);
                    Log.AddRow('Z2', BatchFilter);
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        BatchFilter := Log.GetStartBatch();
        FilterRows();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Batch := BatchFilter;
        Log.Add('W:' + Format(BatchFilter));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R:' + Rec."No." + Rec.Note);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec."No." + Rec.Note);
    end;

    var
        Log: Codeunit "HFN Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

page 80128 "HFN BothMulti"
{
    PageType = List;
    SourceTable = "HFN Row";
    MultipleNewLines = true;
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
                field(RowBatchCtl; Rec.Batch) { ApplicationArea = All; }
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
                    Log.Add('A:' + Rec."No.");
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(AddUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.AddRow('Z1', BatchFilter);
                    Log.AddRow('Z2', BatchFilter);
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        BatchFilter := Log.GetStartBatch();
        FilterRows();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Batch := BatchFilter;
        Log.Add('W:' + Format(BatchFilter));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R:' + Rec."No." + Rec.Note);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec."No." + Rec.Note);
    end;

    var
        Log: Codeunit "HFN Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

page 80129 "HFN CurrByRank"
{
    PageType = List;
    SourceTable = "HFN Row";
    SourceTableView = sorting(Rank);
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
                field(RowBatchCtl; Rec.Batch) { ApplicationArea = All; }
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
                    Log.Add('A:' + Rec."No.");
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(AddUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.AddRow('Z1', BatchFilter);
                    Log.AddRow('Z2', BatchFilter);
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        BatchFilter := Log.GetStartBatch();
        FilterRows();
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec."No." + Rec.Note);
    end;

    var
        Log: Codeunit "HFN Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

page 80130 "HFN CurrDesc"
{
    PageType = List;
    SourceTable = "HFN Row";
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
            }
            repeater(Rows)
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
            action(Nothing)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(AddUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.AddRow('Z1', BatchFilter);
                    Log.AddRow('Z2', BatchFilter);
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        BatchFilter := Log.GetStartBatch();
        FilterRows();
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec."No." + Rec.Note);
    end;

    var
        Log: Codeunit "HFN Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

page 80131 "HFN CurrMulti"
{
    PageType = List;
    SourceTable = "HFN Row";
    MultipleNewLines = true;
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
                field(RowBatchCtl; Rec.Batch) { ApplicationArea = All; }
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
                    Log.Add('A:' + Rec."No.");
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(AddUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    Log.AddRow('Z1', BatchFilter);
                    Log.AddRow('Z2', BatchFilter);
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No.");
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        BatchFilter := Log.GetStartBatch();
        FilterRows();
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec."No." + Rec.Note);
    end;

    var
        Log: Codeunit "HFN Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

codeunit 80113 "HFN Subscribers"
{
    var
        Log: Codeunit "HFN Log";

    [EventSubscriber(ObjectType::Page, Page::"HFN RecNewSubGet", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure RecNewSubGetGet(var Rec: Record "HFN Row")
    begin
        Log.Add('sR:' + Rec."No." + Rec.Note);
    end;

    [EventSubscriber(ObjectType::Page, Page::"HFN RecNewSubCurr", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure RecNewSubCurrCurr(var Rec: Record "HFN Row")
    begin
        Log.Add('sC:' + Rec."No." + Rec.Note);
    end;

    [EventSubscriber(ObjectType::Page, Page::"HFN BothSubAll", 'OnNewRecordEvent', '', false, false)]
    local procedure BothSubAllNew(var Rec: Record "HFN Row"; BelowxRec: Boolean; var xRec: Record "HFN Row")
    begin
        Log.Add('sW:' + Rec."No." + Rec.Note);
    end;

    [EventSubscriber(ObjectType::Page, Page::"HFN BothSubAll", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure BothSubAllGet(var Rec: Record "HFN Row")
    begin
        Log.Add('sR:' + Rec."No." + Rec.Note);
    end;

    [EventSubscriber(ObjectType::Page, Page::"HFN BothSubAll", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure BothSubAllCurr(var Rec: Record "HFN Row")
    begin
        Log.Add('sC:' + Rec."No." + Rec.Note);
    end;

    [EventSubscriber(ObjectType::Page, Page::"HFN CurrSubGet", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure CurrSubGetGet(var Rec: Record "HFN Row")
    begin
        Log.Add('sR:' + Rec."No." + Rec.Note);
    end;

    [EventSubscriber(ObjectType::Page, Page::"HFN BareSubAll", 'OnNewRecordEvent', '', false, false)]
    local procedure BareSubAllNew(var Rec: Record "HFN Row"; BelowxRec: Boolean; var xRec: Record "HFN Row")
    begin
        Log.Add('sW:' + Rec."No." + Rec.Note);
    end;

    [EventSubscriber(ObjectType::Page, Page::"HFN BareSubAll", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure BareSubAllGet(var Rec: Record "HFN Row")
    begin
        Log.Add('sR:' + Rec."No." + Rec.Note);
    end;

    [EventSubscriber(ObjectType::Page, Page::"HFN BareSubAll", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure BareSubAllCurr(var Rec: Record "HFN Row")
    begin
        Log.Add('sC:' + Rec."No." + Rec.Note);
    end;
}
