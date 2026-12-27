// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testaction/testaction-visible-method
// Scope: in-scope
// Fixtures of HeaderFilterPropertyTests.al (al-runner issue 6924): a List with DelayedInsert, a header control whose OnValidate sets a filter, a
// page variable that an action's Visible and Enabled read, and calls CurrPage.Update(false); and actions that insert rows which sort first.
// local object: the page shape (row triggers, DelayedInsert, the header control and the actions) is what is under test.

table 83938 "HFP Row"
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

codeunit 83938 "HFP Log"
{
    SingleInstance = true;

    var
        Entries: Text;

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

page 83938 "HFP List RecNew"
{
    PageType = List;
    SourceTable = "HFP Row";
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
                        ActionShown := BatchFilter in [3, 7];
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
            action(Shown)
            {
                ApplicationArea = All;
                Visible = ActionShown;
                Enabled = ActionShown;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No." + '/' + Format(Rec.Batch));
                end;
            }
            action(AddFirst)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No." + '/' + Format(Rec.Batch));
                    AddRow();
                    Log.Add('a:' + Rec."No." + '/' + Format(Rec.Batch));
                end;
            }
            action(AddFirstUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No." + '/' + Format(Rec.Batch));
                    AddRow();
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No." + '/' + Format(Rec.Batch));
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
        Log.Add('W:' + Format(BatchFilter));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R:' + Rec."No.");
    end;

    var
        Log: Codeunit "HFP Log";
        BatchFilter: Integer;
        ActionShown: Boolean;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;

    local procedure AddRow()
    var
        Row: Record "HFP Row";
    begin
        Row.Init();
        Row."No." := 'A0';
        Row.Batch := BatchFilter;
        Row.Insert(true);
    end;
}

page 83939 "HFP List Both"
{
    PageType = List;
    SourceTable = "HFP Row";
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
                        ActionShown := BatchFilter in [3, 7];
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
            action(Shown)
            {
                ApplicationArea = All;
                Visible = ActionShown;
                Enabled = ActionShown;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No." + '/' + Format(Rec.Batch));
                end;
            }
            action(AddFirst)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No." + '/' + Format(Rec.Batch));
                    AddRow();
                    Log.Add('a:' + Rec."No." + '/' + Format(Rec.Batch));
                end;
            }
            action(AddFirstUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A:' + Rec."No." + '/' + Format(Rec.Batch));
                    AddRow();
                    CurrPage.Update(false);
                    Log.Add('a:' + Rec."No." + '/' + Format(Rec.Batch));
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
        Log: Codeunit "HFP Log";
        BatchFilter: Integer;
        ActionShown: Boolean;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;

    local procedure AddRow()
    var
        Row: Record "HFP Row";
    begin
        Row.Init();
        Row."No." := 'A0';
        Row.Batch := BatchFilter;
        Row.Insert(true);
    end;
}
