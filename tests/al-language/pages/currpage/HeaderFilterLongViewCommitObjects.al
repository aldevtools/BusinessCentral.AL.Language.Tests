// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testaction/testaction-invoke-method
// Scope: in-scope
// Fixtures of HeaderFilterLongViewCommitTests.al (al-runner issue 6924): a List with DelayedInsert whose header control sets a filter in filter
//   group 2 and calls CurrPage.Update(false), and actions that insert, modify or delete a row and call Commit().
//   The log writes rows with rising numbers as one entry (R1-20), so that long views stay readable.
// local object: the page shape (row triggers, DelayedInsert, the header control and the actions) is what is under test.

table 87404 "HLC Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Batch; Integer) { }
        field(3; Note; Text[20]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// singleinstance-shared-on-purpose: pages and tests share this log; each test empties it with Start() first.
codeunit 87404 "HLC Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        RunOpen: Boolean;
        RunFrom: Integer;
        RunTo: Integer;

    // Empties the log and the table, then inserts the rows K001 to K<Rows> of batch 1.
    procedure Start(Rows: Integer)
    var
        HlcRow: Record "HLC Row";
        I: Integer;
    begin
        Entries := '';
        RunOpen := false;
        HlcRow.DeleteAll();
        for I := 1 to Rows do
            AddRow(I, 1);
    end;

    procedure AddRow(Number: Integer; Batch: Integer)
    var
        HlcRow: Record "HLC Row";
    begin
        HlcRow.Init();
        HlcRow."No." := CopyStr('K' + Format(Number, 0, '<Integer,3><Filler Character,0>'), 1, 20);
        HlcRow.Batch := Batch;
        HlcRow.Insert();
    end;

    procedure ModifyRow(Number: Integer)
    var
        HlcRow: Record "HLC Row";
    begin
        HlcRow.Get('K' + Format(Number, 0, '<Integer,3><Filler Character,0>'));
        HlcRow.Note := 'changed';
        HlcRow.Modify();
    end;

    procedure DeleteRow(Number: Integer)
    var
        HlcRow: Record "HLC Row";
    begin
        HlcRow.Get('K' + Format(Number, 0, '<Integer,3><Filler Character,0>'));
        HlcRow.Delete();
    end;

    // Deletes the row that sorts last.
    procedure DeleteLast()
    var
        HlcRow: Record "HLC Row";
    begin
        HlcRow.FindLast();
        HlcRow.Delete();
    end;

    procedure Add(Entry: Text)
    begin
        Flush();
        Entries += Entry + ';';
    end;

    // A page trigger on a row: the kind and the number of the row, or _ for a blank No.
    procedure AddRec(Kind: Text; HlcRow: Record "HLC Row")
    begin
        Add(Kind + NumberText(HlcRow));
    end;

    // An action: the row of Rec and its Batch.
    procedure AddAction(Kind: Text; HlcRow: Record "HLC Row")
    begin
        Add(Kind + NumberText(HlcRow) + '/' + Format(HlcRow.Batch));
    end;

    // OnAfterGetRecord: consecutive rows are written as one entry.
    procedure AddRead(HlcRow: Record "HLC Row")
    var
        Number: Integer;
    begin
        if HlcRow."No." = '' then begin
            AddRec('R', HlcRow);
            exit;
        end;
        Evaluate(Number, CopyStr(HlcRow."No.", 2));
        if RunOpen and (Number = RunTo + 1) then begin
            RunTo := Number;
            exit;
        end;
        Flush();
        RunOpen := true;
        RunFrom := Number;
        RunTo := Number;
    end;

    procedure Take() Result: Text
    begin
        Flush();
        Result := Entries;
        Entries := '';
    end;

    local procedure NumberText(HlcRow: Record "HLC Row"): Text
    var
        Number: Integer;
    begin
        if HlcRow."No." = '' then
            exit('_');
        Evaluate(Number, CopyStr(HlcRow."No.", 2));
        exit(Format(Number));
    end;

    local procedure Flush()
    begin
        if not RunOpen then
            exit;
        Entries += 'R' + Format(RunFrom);
        if RunTo <> RunFrom then
            Entries += '-' + Format(RunTo);
        Entries += ';';
        RunOpen := false;
    end;
}

page 87404 "HLC RecNew"
{
    PageType = List;
    SourceTable = "HLC Row";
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
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CommitOnly)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.AddAction('A', Rec);
                    Commit();
                    Log.AddAction('a', Rec);
                end;
            }
            action(CommitUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.AddAction('A', Rec);
                    Commit();
                    CurrPage.Update(false);
                    Log.AddAction('a', Rec);
                end;
            }
            action(AddLastCommit)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.AddAction('A', Rec);
                    Log.AddRow(999, BatchFilter);
                    Commit();
                    Log.AddAction('a', Rec);
                end;
            }
            action(AddLastCommitUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.AddAction('A', Rec);
                    Log.AddRow(999, BatchFilter);
                    Commit();
                    CurrPage.Update(false);
                    Log.AddAction('a', Rec);
                end;
            }
            action(AddFirstCommitUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.AddAction('A', Rec);
                    Log.AddRow(0, BatchFilter);
                    Commit();
                    CurrPage.Update(false);
                    Log.AddAction('a', Rec);
                end;
            }
            action(CommitAddLastUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.AddAction('A', Rec);
                    Commit();
                    Log.AddRow(999, BatchFilter);
                    CurrPage.Update(false);
                    Log.AddAction('a', Rec);
                end;
            }
            action(CommitAddLastCommitUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.AddAction('A', Rec);
                    Commit();
                    Log.AddRow(999, BatchFilter);
                    Commit();
                    CurrPage.Update(false);
                    Log.AddAction('a', Rec);
                end;
            }
            action(AddLastCommitDialogUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.AddAction('A', Rec);
                    Log.AddRow(999, BatchFilter);
                    Commit();
                    Page.RunModal(Page::"HLC Dialog");
                    CurrPage.Update(false);
                    Log.AddAction('a', Rec);
                end;
            }
            action(AddLastCommitDialogMsgUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.AddAction('A', Rec);
                    Log.AddRow(999, BatchFilter);
                    Commit();
                    Page.RunModal(Page::"HLC Dialog");
                    Message('done');
                    CurrPage.Update(false);
                    Log.AddAction('a', Rec);
                end;
            }
            action(ModifyRowUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.AddAction('A', Rec);
                    Log.ModifyRow(1);
                    CurrPage.Update(false);
                    Log.AddAction('a', Rec);
                end;
            }
            action(ModifyRowCommitUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.AddAction('A', Rec);
                    Log.ModifyRow(1);
                    Commit();
                    CurrPage.Update(false);
                    Log.AddAction('a', Rec);
                end;
            }
            action(DeleteLastUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.AddAction('A', Rec);
                    Log.DeleteLast();
                    CurrPage.Update(false);
                    Log.AddAction('a', Rec);
                end;
            }
            action(DeleteLastCommitUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.AddAction('A', Rec);
                    Log.DeleteLast();
                    Commit();
                    CurrPage.Update(false);
                    Log.AddAction('a', Rec);
                end;
            }
            action(DeleteRowUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.AddAction('A', Rec);
                    Log.DeleteRow(1);
                    CurrPage.Update(false);
                    Log.AddAction('a', Rec);
                end;
            }
            action(DeleteRowCommitUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.AddAction('A', Rec);
                    Log.DeleteRow(1);
                    Commit();
                    CurrPage.Update(false);
                    Log.AddAction('a', Rec);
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
        Log.AddRead(Rec);
    end;

    var
        Log: Codeunit "HLC Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

page 87405 "HLC Both"
{
    PageType = List;
    SourceTable = "HLC Row";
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
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CommitOnly)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.AddAction('A', Rec);
                    Commit();
                    Log.AddAction('a', Rec);
                end;
            }
            action(CommitUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.AddAction('A', Rec);
                    Commit();
                    CurrPage.Update(false);
                    Log.AddAction('a', Rec);
                end;
            }
            action(AddLastCommit)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.AddAction('A', Rec);
                    Log.AddRow(999, BatchFilter);
                    Commit();
                    Log.AddAction('a', Rec);
                end;
            }
            action(AddLastCommitUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.AddAction('A', Rec);
                    Log.AddRow(999, BatchFilter);
                    Commit();
                    CurrPage.Update(false);
                    Log.AddAction('a', Rec);
                end;
            }
            action(AddFirstCommitUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.AddAction('A', Rec);
                    Log.AddRow(0, BatchFilter);
                    Commit();
                    CurrPage.Update(false);
                    Log.AddAction('a', Rec);
                end;
            }
            action(CommitAddLastUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.AddAction('A', Rec);
                    Commit();
                    Log.AddRow(999, BatchFilter);
                    CurrPage.Update(false);
                    Log.AddAction('a', Rec);
                end;
            }
            action(CommitAddLastCommitUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.AddAction('A', Rec);
                    Commit();
                    Log.AddRow(999, BatchFilter);
                    Commit();
                    CurrPage.Update(false);
                    Log.AddAction('a', Rec);
                end;
            }
            action(AddLastCommitDialogUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.AddAction('A', Rec);
                    Log.AddRow(999, BatchFilter);
                    Commit();
                    Page.RunModal(Page::"HLC Dialog");
                    CurrPage.Update(false);
                    Log.AddAction('a', Rec);
                end;
            }
            action(AddLastCommitDialogMsgUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.AddAction('A', Rec);
                    Log.AddRow(999, BatchFilter);
                    Commit();
                    Page.RunModal(Page::"HLC Dialog");
                    Message('done');
                    CurrPage.Update(false);
                    Log.AddAction('a', Rec);
                end;
            }
            action(ModifyRowUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.AddAction('A', Rec);
                    Log.ModifyRow(1);
                    CurrPage.Update(false);
                    Log.AddAction('a', Rec);
                end;
            }
            action(ModifyRowCommitUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.AddAction('A', Rec);
                    Log.ModifyRow(1);
                    Commit();
                    CurrPage.Update(false);
                    Log.AddAction('a', Rec);
                end;
            }
            action(DeleteLastUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.AddAction('A', Rec);
                    Log.DeleteLast();
                    CurrPage.Update(false);
                    Log.AddAction('a', Rec);
                end;
            }
            action(DeleteLastCommitUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.AddAction('A', Rec);
                    Log.DeleteLast();
                    Commit();
                    CurrPage.Update(false);
                    Log.AddAction('a', Rec);
                end;
            }
            action(DeleteRowUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.AddAction('A', Rec);
                    Log.DeleteRow(1);
                    CurrPage.Update(false);
                    Log.AddAction('a', Rec);
                end;
            }
            action(DeleteRowCommitUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.AddAction('A', Rec);
                    Log.DeleteRow(1);
                    Commit();
                    CurrPage.Update(false);
                    Log.AddAction('a', Rec);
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
        Log.AddRead(Rec);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.AddRec('C', Rec);
    end;

    var
        Log: Codeunit "HLC Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

page 87406 "HLC Dialog"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    UsageCategory = None;

    trigger OnOpenPage()
    var
        Log: Codeunit "HLC Log";
    begin
        Log.Add('D');
    end;
}
