// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-close-method
// Scope: in-scope
// Fixtures of HeaderFilterCloseTests.al (al-runner issue 6924): a List with DelayedInsert, a header control whose OnValidate sets a filter and
// calls CurrPage.Update(false), and actions. The four pages differ only in their row triggers.
// local object: the page shape (row triggers, DelayedInsert, the header control and the actions) is what is under test.

table 80001 "HFC Row"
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

codeunit 80000 "HFC Log"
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

page 80000 "HFC List RecNew"
{
    PageType = List;
    SourceTable = "HFC Row";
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
        Log: Codeunit "HFC Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;

    local procedure AddRows()
    var
        Row: Record "HFC Row";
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

page 80001 "HFC List Both"
{
    PageType = List;
    SourceTable = "HFC Row";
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
        Log: Codeunit "HFC Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;

    local procedure AddRows()
    var
        Row: Record "HFC Row";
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

page 80002 "HFC List Curr"
{
    PageType = List;
    SourceTable = "HFC Row";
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
        Log: Codeunit "HFC Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;

    local procedure AddRows()
    var
        Row: Record "HFC Row";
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

page 80003 "HFC List Rec"
{
    PageType = List;
    SourceTable = "HFC Row";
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


    trigger OnAfterGetRecord()
    begin
        Log.Add('R:' + Rec."No.");
    end;

    var
        Log: Codeunit "HFC Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;

    local procedure AddRows()
    var
        Row: Record "HFC Row";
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
