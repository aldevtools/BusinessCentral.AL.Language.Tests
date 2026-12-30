// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testaction/testaction-invoke-method
// Scope: in-scope
// Fixtures of HeaderFilterLongViewPropertyTests.al and HeaderFilterLongViewActionTests.al (al-runner issue 6924): a List with DelayedInsert whose
//   header control sets a filter in filter group 2, sets a page variable that an action's Visible and Enabled read, and calls CurrPage.Update(false).
//   The log writes rows with rising numbers as one entry (R1-20), so that long views stay readable.
// local object: the page shape (row triggers, DelayedInsert, the header control and the actions) is what is under test.

table 87401 "HLV Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Batch; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// singleinstance-shared-on-purpose: pages and tests share this log; each test empties it with Start() first.
codeunit 87401 "HLV Log"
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
        HlvRow: Record "HLV Row";
        I: Integer;
    begin
        Entries := '';
        RunOpen := false;
        HlvRow.DeleteAll();
        for I := 1 to Rows do
            AddRow(I, 1);
    end;

    procedure AddRow(Number: Integer; Batch: Integer)
    var
        HlvRow: Record "HLV Row";
    begin
        HlvRow.Init();
        HlvRow."No." := CopyStr('K' + Format(Number, 0, '<Integer,3><Filler Character,0>'), 1, 20);
        HlvRow.Batch := Batch;
        HlvRow.Insert();
    end;

    procedure Add(Entry: Text)
    begin
        Flush();
        Entries += Entry + ';';
    end;

    // A page trigger on a row: the kind and the number of the row, or _ for a blank No.
    procedure AddRec(Kind: Text; HlvRow: Record "HLV Row")
    begin
        Add(Kind + NumberText(HlvRow));
    end;

    // An action: the row of Rec and its Batch.
    procedure AddAction(Kind: Text; HlvRow: Record "HLV Row")
    begin
        Add(Kind + NumberText(HlvRow) + '/' + Format(HlvRow.Batch));
    end;

    // OnAfterGetRecord: consecutive rows are written as one entry.
    procedure AddRead(HlvRow: Record "HLV Row")
    var
        Number: Integer;
    begin
        if HlvRow."No." = '' then begin
            AddRec('R', HlvRow);
            exit;
        end;
        Evaluate(Number, CopyStr(HlvRow."No.", 2));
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

    local procedure NumberText(HlvRow: Record "HLV Row"): Text
    var
        Number: Integer;
    begin
        if HlvRow."No." = '' then
            exit('_');
        Evaluate(Number, CopyStr(HlvRow."No.", 2));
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

page 87401 "HLV RecNew"
{
    PageType = List;
    SourceTable = "HLV Row";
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
                        ActionShown := BatchFilter = 1;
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
            action(UpdateOnly)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.AddAction('A', Rec);
                    CurrPage.Update(false);
                    Log.AddAction('a', Rec);
                end;
            }
            action(AddFirst)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.AddAction('A', Rec);
                    Log.AddRow(0, BatchFilter);
                    Log.AddAction('a', Rec);
                end;
            }
            action(AddFirstUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.AddAction('A', Rec);
                    Log.AddRow(0, BatchFilter);
                    CurrPage.Update(false);
                    Log.AddAction('a', Rec);
                end;
            }
            action(AddLast)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.AddAction('A', Rec);
                    Log.AddRow(999, BatchFilter);
                    Log.AddAction('a', Rec);
                end;
            }
            action(AddLastUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.AddAction('A', Rec);
                    Log.AddRow(999, BatchFilter);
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
        Log: Codeunit "HLV Log";
        BatchFilter: Integer;
        ActionShown: Boolean;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

page 87402 "HLV Both"
{
    PageType = List;
    SourceTable = "HLV Row";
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
                        ActionShown := BatchFilter = 1;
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
            action(UpdateOnly)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.AddAction('A', Rec);
                    CurrPage.Update(false);
                    Log.AddAction('a', Rec);
                end;
            }
            action(AddFirst)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.AddAction('A', Rec);
                    Log.AddRow(0, BatchFilter);
                    Log.AddAction('a', Rec);
                end;
            }
            action(AddFirstUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.AddAction('A', Rec);
                    Log.AddRow(0, BatchFilter);
                    CurrPage.Update(false);
                    Log.AddAction('a', Rec);
                end;
            }
            action(AddLast)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.AddAction('A', Rec);
                    Log.AddRow(999, BatchFilter);
                    Log.AddAction('a', Rec);
                end;
            }
            action(AddLastUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.AddAction('A', Rec);
                    Log.AddRow(999, BatchFilter);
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
        Log: Codeunit "HLV Log";
        BatchFilter: Integer;
        ActionShown: Boolean;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}
