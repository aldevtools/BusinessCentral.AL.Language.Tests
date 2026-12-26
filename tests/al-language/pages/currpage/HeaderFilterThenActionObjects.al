// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-update-method
// Scope: in-scope
// Fixtures of HeaderFilterThenActionTests.al (al-runner issue 6924): a List with DelayedInsert, a header control whose OnValidate sets a filter and
// calls CurrPage.Update(false), and actions. The three pages differ only in their row triggers.
// local object: the page shape (row triggers, DelayedInsert, the header control and the actions) is what is under test.

table 80986 "HFA Row"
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
codeunit 80989 "HFA Log"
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
}

page 80986 "HFA List RecNew"
{
    PageType = List;
    SourceTable = "HFA Row";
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
            action(Nothing)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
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
            action(Add)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    AddRows();
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(AddUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    AddRows();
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
        Log.Add('R:' + Rec."No.");
    end;

    var
        Log: Codeunit "HFA Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;

    local procedure AddRows()
    var
        Row: Record "HFA Row";
        I: Integer;
    begin
        for I := 1 to 2 do begin
            Row.Init();
            Row."No." := 'Z' + Format(I);
            Row.Batch := BatchFilter;
            Row.Insert(true);
        end;
    end;
}

page 80987 "HFA List Both"
{
    PageType = List;
    SourceTable = "HFA Row";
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
            action(Nothing)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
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
            action(Add)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    AddRows();
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(AddUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    AddRows();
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
        Log.Add('R:' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec."No.");
    end;

    var
        Log: Codeunit "HFA Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;

    local procedure AddRows()
    var
        Row: Record "HFA Row";
        I: Integer;
    begin
        for I := 1 to 2 do begin
            Row.Init();
            Row."No." := 'Z' + Format(I);
            Row.Batch := BatchFilter;
            Row.Insert(true);
        end;
    end;
}

page 80988 "HFA List Curr"
{
    PageType = List;
    SourceTable = "HFA Row";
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
            action(Nothing)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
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
            action(Add)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    AddRows();
                    Log.Add('a:' + Rec."No.");
                end;
            }
            action(AddUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No.");
                    AddRows();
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
        Log.Add('C:' + Rec."No.");
    end;

    var
        Log: Codeunit "HFA Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;

    local procedure AddRows()
    var
        Row: Record "HFA Row";
        I: Integer;
    begin
        for I := 1 to 2 do begin
            Row.Init();
            Row."No." := 'Z' + Format(I);
            Row.Batch := BatchFilter;
            Row.Insert(true);
        end;
    end;
}
