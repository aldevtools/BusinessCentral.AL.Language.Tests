// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modify-method
// Scope: in-scope
// Objects of the ListHeaderFilterNewLine{Store,AfterStore,XRec,NewCall}Tests.al files.
// Measured on BC 27.5, 28.5 and 29.0.
// BC versions: 27-29

// local object: the rows of a List under test; its insert code is what is measured
table 80198 "NLA InsBatch"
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

    trigger OnInsert()
    var
        Log: Codeunit "NLA Log";
    begin
        Log.Add('I');
        Rec.Batch := 2;
    end;
}

// local object: the rows of a List under test; its insert code is what is measured
table 80199 "NLA InsKeyA"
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

    trigger OnInsert()
    var
        Log: Codeunit "NLA Log";
    begin
        Log.Add('I');
        Rec."No." := 'A5';
    end;
}

// local object: the rows of a List under test; its insert code is what is measured
table 80200 "NLA SubKey"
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

codeunit 80175 "NLA SubKey Sub"
{
    [EventSubscriber(ObjectType::Table, Database::"NLA SubKey", OnBeforeInsertEvent, '', false, false)]
    local procedure OnBeforeInsert(var Rec: Record "NLA SubKey"; RunTrigger: Boolean)
    var
        Log: Codeunit "NLA Log";
    begin
        if not RunTrigger then
            exit;
        Log.Add('S');
        Rec."No." := 'Z6';
    end;
}

// local object: the rows of a List under test; its insert code is what is measured
table 80201 "NLA Ext Row"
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

tableextension 80171 "NLA Ext Row Ext" extends "NLA Ext Row"
{
    trigger OnBeforeInsert()
    var
        Log: Codeunit "NLA Log";
    begin
        Log.Add('E');
        Rec.Kind := 8;
        Rec.Note := CopyStr(Rec.Note + '+e', 1, 30);
    end;
}

// local object: the rows of a List under test; its insert code is what is measured
table 80202 "NLA Auto"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { AutoIncrement = true; }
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

// local object: counts the page triggers of the New() tests
table 80203 "NLA Write"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; What; Text[10]) { }
        field(3; "No."; Code[20]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

// local object: a List under test; its row triggers, view and actions are what is measured
page 80172 "NLA R TNRC"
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
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ABefS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'A1';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ABefU)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'A1';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ABefE)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'A1';
                    Rec.Note := 'x';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AMidS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K023A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AMidU)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K023A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AMidE)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K023A';
                    Rec.Note := 'x';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ABetS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ABetU)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ABetE)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AAftS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'Z9';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AAftU)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'Z9';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AAftE)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'Z9';
                    Rec.Note := 'x';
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
        Rec.Kind := 4;
        Log.Add('W' + Format(BelowxRec, 0, 2) + '_' + Format(xRec."No."));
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
page 80173 "NLA R TRC"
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
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ABefS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'A1';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ABefU)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'A1';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ABefE)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'A1';
                    Rec.Note := 'x';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AMidS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K023A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AMidU)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K023A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AMidE)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K023A';
                    Rec.Note := 'x';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ABetS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ABetU)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ABetE)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AAftS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'Z9';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AAftU)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'Z9';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AAftE)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'Z9';
                    Rec.Note := 'x';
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
page 80174 "NLA R InsBatch"
{
    PageType = List;
    SourceTable = "NLA InsBatch";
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
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ABetS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ABetU)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ABetE)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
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
page 80175 "NLA R InsKeyA"
{
    PageType = List;
    SourceTable = "NLA InsKeyA";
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
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ABetS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ABetU)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ABetE)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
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
page 80176 "NLA R SubKey"
{
    PageType = List;
    SourceTable = "NLA SubKey";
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
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ABetS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ABetU)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ABetE)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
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
page 80177 "NLA R Ext"
{
    PageType = List;
    SourceTable = "NLA Ext Row";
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
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ABetS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ABetU)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ABetE)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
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
page 80178 "NLA R Auto"
{
    PageType = List;
    SourceTable = "NLA Auto";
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
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(AAutoNoneS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Format(Rec."No."), Rec.Note);
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Log.Row('a', Format(Rec."No."), Rec.Note);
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
        Log.Row('R', Format(Rec."No."), Rec.Note);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Row('C', Format(Rec."No."), Rec.Note);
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
page 80179 "NLA R Stv"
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
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ABetS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ABetU)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ABetE)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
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
page 80180 "NLA R NStv"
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
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ABetS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ABetU)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ABetE)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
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
        Log.Add('W' + Format(BelowxRec, 0, 2) + '_' + Format(xRec."No."));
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
page 80181 "NLA R Marked"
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
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ABetS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ABetU)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ABetE)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        if Rec.FindSet() then
            repeat
                Rec.Mark(true);
            until Rec.Next() = 0;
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
page 80182 "NLA R B"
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
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(BSSetRank)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.SetRange(Rank, 2);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(BSSetBatch)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.SetRange(Batch, 2);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(BSDel)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Delete();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(BSModAll)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Row2: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Row2.ModifyAll(Kind, 7);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(BSModify)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Modify();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(BSAgain)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(BSClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Close();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(BFalseSave)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(false);
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(BSaveFalse)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(BSaveAssignSave)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(BInsert)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    Rec.Insert();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(BStoreS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(BStoreU)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(BUSetRank)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Rec.SetRange(Rank, 2);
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
page 80183 "NLA R BN"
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
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(BSSetRank)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.SetRange(Rank, 2);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(BSSetBatch)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.SetRange(Batch, 2);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(BSDel)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Delete();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(BSModAll)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Row2: Record "NLA Row";
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Row2.ModifyAll(Kind, 7);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(BSModify)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Modify();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(BSAgain)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(BSClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Close();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(BFalseSave)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(false);
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(BSaveFalse)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    CurrPage.Update(false);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(BSaveAssignSave)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.Note := 'y';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(BInsert)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    Rec.Insert();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(BStoreS)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(BStoreU)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(BUSetRank)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.Update(true);
                    Rec.SetRange(Rank, 2);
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
        Rec.Kind := 4;
        Log.Add('W' + Format(BelowxRec, 0, 2) + '_' + Format(xRec."No."));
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
page 80184 "NLA R XA"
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
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CNone)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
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
        Log.Add('W' + Format(BelowxRec, 0, 2) + '_x' + xRec."No.");
    end;

    trigger OnAfterGetRecord()
    begin
        Log.XRow('R', Rec."No.", xRec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.XRow('C', Rec."No.", xRec."No.");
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
page 80185 "NLA R XD"
{
    PageType = List;
    SourceTable = "NLA Row";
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
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CNone)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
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
        Log.Add('W' + Format(BelowxRec, 0, 2) + '_x' + xRec."No.");
    end;

    trigger OnAfterGetRecord()
    begin
        Log.XRow('R', Rec."No.", xRec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.XRow('C', Rec."No.", xRec."No.");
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
page 80186 "NLA R XS"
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
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CNone)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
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
        Log.Add('W' + Format(BelowxRec, 0, 2) + '_x' + xRec."No.");
    end;

    trigger OnAfterGetRecord()
    begin
        Log.XRow('R', Rec."No.", xRec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.XRow('C', Rec."No.", xRec."No.");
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
page 80187 "NLA R XM"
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
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CNone)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        Rec.SetRange(Kind, 0);
        if Rec.FindSet() then
            repeat
                Rec.Mark(true);
            until Rec.Next() = 0;
        Rec.SetRange(Kind);
        Rec.MarkedOnly(true);
        FilterRows();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Batch := BatchFilter;
        Rec.Note := 'new';
        Log.Add('W' + Format(BelowxRec, 0, 2) + '_x' + xRec."No.");
    end;

    trigger OnAfterGetRecord()
    begin
        Log.XRow('R', Rec."No.", xRec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.XRow('C', Rec."No.", xRec."No.");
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
page 80188 "NLA R DAll"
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
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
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
        Write('W', '');
    end;

    trigger OnAfterGetRecord()
    begin
        Write('R', Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Write('C', Rec."No.");
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Write('I', Rec."No.");
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Write('M', Rec."No.");
        exit(true);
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

    local procedure Write(What: Text[10]; No: Code[20])
    var
        WriteLog: Record "NLA Write";
    begin
        WriteLog."Entry No." := WriteLog.Count() + 1;
        WriteLog.What := What;
        WriteLog."No." := No;
        WriteLog.Insert();
        Log.Row(What, No, '');
    end;
}

// local object: a List under test; its row triggers, view and actions are what is measured
page 80189 "NLA R D0"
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
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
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

    local procedure Write(What: Text[10]; No: Code[20])
    var
        WriteLog: Record "NLA Write";
    begin
        WriteLog."Entry No." := WriteLog.Count() + 1;
        WriteLog.What := What;
        WriteLog."No." := No;
        WriteLog.Insert();
        Log.Row(What, No, '');
    end;
}

// local object: a List under test; its row triggers, view and actions are what is measured
page 80190 "NLA R DI"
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
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        FilterRows();
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Write('I', Rec."No.");
        exit(true);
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

    local procedure Write(What: Text[10]; No: Code[20])
    var
        WriteLog: Record "NLA Write";
    begin
        WriteLog."Entry No." := WriteLog.Count() + 1;
        WriteLog.What := What;
        WriteLog."No." := No;
        WriteLog.Insert();
        Log.Row(What, No, '');
    end;
}

// local object: a List under test; its row triggers, view and actions are what is measured
page 80191 "NLA R DDel"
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
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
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
        Write('W', '');
    end;

    trigger OnAfterGetRecord()
    begin
        Write('R', Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Write('C', Rec."No.");
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Write('I', Rec."No.");
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Write('M', Rec."No.");
        exit(true);
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        Write('D', Rec."No.");
        exit(true);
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

    local procedure Write(What: Text[10]; No: Code[20])
    var
        WriteLog: Record "NLA Write";
    begin
        WriteLog."Entry No." := WriteLog.Count() + 1;
        WriteLog.What := What;
        WriteLog."No." := No;
        WriteLog.Insert();
        Log.Row(What, No, '');
    end;
}
