// Fixtures of the ListHeaderFilterStoreThenStep*Tests.al files.

// singleinstance-shared-on-purpose: pages and tests share this log; each test empties it with Start() first.
// Reads of the same kind in a row are written as one entry: R_K001..K045*45.
codeunit 53100 "NLS Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        RunKind: Text;
        RunFrom: Text;
        RunTo: Text;
        RunCount: Integer;

    procedure Start()
    begin
        Entries := '';
        RunKind := '';
    end;

    procedure Row(Kind: Text; No: Text)
    begin
        if RunKind = Kind then begin
            RunTo := No;
            RunCount += 1;
            exit;
        end;
        Flush();
        RunKind := Kind;
        RunFrom := No;
        RunTo := No;
        RunCount := 1;
    end;

    procedure Add(Entry: Text)
    begin
        Flush();
        Entries += Entry + ';';
    end;

    local procedure Flush()
    begin
        if RunKind = '' then
            exit;
        Entries += RunKind + '_' + RunFrom;
        if RunCount > 1 then
            Entries += '..' + RunTo + '*' + Format(RunCount);
        Entries += ';';
        RunKind := '';
    end;

    procedure Take() Result: Text
    begin
        Flush();
        Result := Entries;
        Entries := '';
    end;
}

table 53108 "NLS Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Batch; Integer) { }
        field(3; Note; Text[30]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

page 53102 "NLS List"
{
    PageType = List;
    SourceTable = "NLS Row";
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(BatchCtl; BatchFilter)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    FilterRows();
                    CurrPage.Update(false);
                end;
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
            action(KeepKey)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Batch := 1;
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                end;
            }
            action(NewKey)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec."No." := 'Z9';
                    Rec.Batch := 1;
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                end;
            }
            action(NewKeyCommit)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec."No." := 'Z9';
                    Rec.Batch := 1;
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Commit();
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        FilterRows();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec."No." := 'Y9';
        Log.Add('N');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Row('R', Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Row('C', Rec."No.");
    end;

    var
        Log: Codeunit "NLS Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

// No OnNewRecord, and the action leaves Batch at 0: the stored row is outside the filtered view.
page 53103 "NLS Plain List"
{
    PageType = List;
    SourceTable = "NLS Row";
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(BatchCtl; BatchFilter)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    FilterRows();
                    CurrPage.Update(false);
                end;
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
            action(StoreOut)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec."No." := 'Z9';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                end;
            }
            action(StoreNear)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        FilterRows();
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Row('R', Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Row('C', Rec."No.");
    end;

    var
        Log: Codeunit "NLS Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}
