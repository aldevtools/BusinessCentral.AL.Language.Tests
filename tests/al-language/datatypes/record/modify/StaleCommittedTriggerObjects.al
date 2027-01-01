// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modify-method
// Scope: in-scope
// Fixtures used: none; own tables 65315 to 65321, table extensions 65315 to 65319, codeunits 65315 to 65317, reports 65315 to 65317,
// page 65315
// local object: the tests commit, count the triggers of their own tables, and each test codeunit needs its own log codeunit.
// Probe: al-runner issue 12735. Objects for StaleCommittedTriggerExtTests.al and StaleCommittedTriggerRowTests.al.
// BC versions: 27+

table 65315 "SWT Row"
{
    fields
    {
        field(1; PK; Code[10]) { }
        field(2; N; Integer) { }
    }
    keys { key(PK; PK) { Clustered = true; } }
}

table 65316 "SWT Other"
{
    fields
    {
        field(1; PK; Code[10]) { }
        field(2; N; Integer) { }
    }
    keys { key(PK; PK) { Clustered = true; } }

    trigger OnModify()
    var
        State: Codeunit "SWT State";
    begin
        State.InTrigger('tableOnModify');
    end;
}

table 65317 "SWT XB"
{
    fields
    {
        field(1; PK; Code[10]) { }
        field(2; N; Integer) { }
    }
    keys { key(PK; PK) { Clustered = true; } }
}

table 65318 "SWT XO"
{
    fields
    {
        field(1; PK; Code[10]) { }
        field(2; N; Integer) { }
    }
    keys { key(PK; PK) { Clustered = true; } }
}

table 65319 "SWT XA"
{
    fields
    {
        field(1; PK; Code[10]) { }
        field(2; N; Integer) { }
    }
    keys { key(PK; PK) { Clustered = true; } }
}

table 65320 "SWT TA"
{
    fields
    {
        field(1; PK; Code[10]) { }
        field(2; N; Integer) { }
    }
    keys { key(PK; PK) { Clustered = true; } }

    trigger OnModify()
    var
        State: Codeunit "SWT Ext State";
    begin
        State.Add('T');
    end;
}

table 65321 "SWT All"
{
    fields
    {
        field(1; PK; Code[10]) { }
        field(2; N; Integer) { }
    }
    keys { key(PK; PK) { Clustered = true; } }

    trigger OnModify()
    var
        State: Codeunit "SWT Ext State";
    begin
        State.Add('T');
    end;
}

tableextension 65315 "SWT XB Ext" extends "SWT XB"
{
    trigger OnBeforeModify()
    var
        State: Codeunit "SWT Ext State";
    begin
        State.Add('XBefore');
    end;
}

tableextension 65316 "SWT XO Ext" extends "SWT XO"
{
    trigger OnModify()
    var
        State: Codeunit "SWT Ext State";
    begin
        State.Add('XOn');
    end;
}

tableextension 65317 "SWT XA Ext" extends "SWT XA"
{
    trigger OnAfterModify()
    var
        State: Codeunit "SWT Ext State";
    begin
        State.Add('XAfter');
    end;
}

tableextension 65318 "SWT TA Ext" extends "SWT TA"
{
    trigger OnAfterModify()
    var
        State: Codeunit "SWT Ext State";
    begin
        State.Add('XAfter');
    end;
}

tableextension 65319 "SWT All Ext" extends "SWT All"
{
    trigger OnBeforeModify()
    var
        State: Codeunit "SWT Ext State";
    begin
        State.Add('XBefore');
    end;

    trigger OnModify()
    var
        State: Codeunit "SWT Ext State";
    begin
        State.Add('XOn');
    end;

    trigger OnAfterModify()
    var
        State: Codeunit "SWT Ext State";
    begin
        State.Add('XAfter');
    end;
}

codeunit 65315 "SWT Subscribers"
{
    [EventSubscriber(ObjectType::Table, Database::"SWT All", 'OnBeforeModifyEvent', '', false, false)]
    local procedure BeforeAll(var Rec: Record "SWT All")
    var
        State: Codeunit "SWT Ext State";
    begin
        State.Add('EvBefore');
    end;

    [EventSubscriber(ObjectType::Table, Database::"SWT All", 'OnAfterModifyEvent', '', false, false)]
    local procedure AfterAll(var Rec: Record "SWT All")
    var
        State: Codeunit "SWT Ext State";
    begin
        State.Add('EvAfter');
    end;

    [EventSubscriber(ObjectType::Table, Database::"SWT Other", 'OnBeforeModifyEvent', '', false, false)]
    local procedure BeforeOther(var Rec: Record "SWT Other")
    var
        State: Codeunit "SWT State";
    begin
        State.InTrigger('evBeforeModify');
    end;

    [EventSubscriber(ObjectType::Table, Database::"SWT Other", 'OnAfterInsertEvent', '', false, false)]
    local procedure AfterInsertOther(var Rec: Record "SWT Other")
    var
        State: Codeunit "SWT State";
    begin
        State.InTrigger('evAfterInsert');
    end;
}

codeunit 65316 "SWT State"
{
    SingleInstance = true;

    var
        Held: Record "SWT Row";
        Log: Text;
        Where: Text;
        ReadOnly: Boolean;

    procedure Add(T: Text)
    begin
        Log += T + ';';
    end;

    procedure Clear_()
    begin
        Log := '';
        Where := '';
        ReadOnly := false;
    end;

    procedure Arm(NewWhere: Text; NewReadOnly: Boolean)
    begin
        Where := NewWhere;
        ReadOnly := NewReadOnly;
    end;

    // Called by every trigger that can hold a read; runs only in the armed one.
    procedure InTrigger(Here: Text)
    begin
        if Where <> Here then
            exit;
        Where := '';
        Add('in-' + Here);
        if ReadOnly then
            ReadHeld()
        else
            Stale();
    end;

    procedure ReadHeld()
    begin
        Held.Get('A');
    end;

    procedure WriteHeld()
    begin
        Held.N += 10;
        Held.Modify();
        Add('write-ok');
    end;

    procedure Stale(): Integer
    var
        B: Record "SWT Row";
    begin
        B.Get('A');
        AWrite('A');
        B.N += 10;
        B.Modify();
        Add('write-ok');
        exit(1);
    end;

    procedure AWrite(Name: Code[10])
    var
        A: Record "SWT Row";
    begin
        A.Get(Name);
        A.N += 1;
        A.Modify();
    end;

    // Compares the last error (code and text) and the log with what BC produced.
    procedure Verify(Expected: Text)
    var
        Actual: Text;
    begin
        if GetLastErrorText() = 'NONE' then
            Actual := 'NONE'
        else
            Actual := GetLastErrorCode() + ' ' + GetLastErrorText();
        Actual += '|' + Log;
        if Actual <> Expected then
            Error('expected [%1] but got [%2]', Expected, Actual);
    end;

    procedure Changed(): Text
    begin
        exit('The changes to the SWT Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''A''');
    end;

    procedure Seed()
    var
        Row: Record "SWT Row";
        Other: Record "SWT Other";
    begin
        Row.DeleteAll();
        Other.DeleteAll();
        Row.PK := 'A';
        Row.N := 1;
        Row.Insert();
        Row.PK := 'B';
        Row.Insert();
        Row.PK := 'C';
        Row.Insert();
        Other.PK := 'A';
        Other.N := 1;
        Other.Insert();
        Commit();
        Clear_();
    end;
}

codeunit 65317 "SWT Ext State"
{
    SingleInstance = true;

    var
        Log: Text;

    procedure Add(T: Text)
    begin
        Log += T + ';';
    end;

    procedure Clear_()
    begin
        Log := '';
    end;

    procedure Verify(Expected: Text)
    var
        Actual: Text;
    begin
        if GetLastErrorText() = 'NONE' then
            Actual := 'NONE'
        else
            Actual := GetLastErrorCode() + ' ' + GetLastErrorText();
        Actual += '|' + Log;
        if Actual <> Expected then
            Error('expected [%1] but got [%2]', Expected, Actual);
    end;

    procedure Changed(TableName: Text): Text
    begin
        exit('The changes to the ' + TableName + ' record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''A''');
    end;
}

report 65315 "SWT Bare Column"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "SWT Row")
        {
            DataItemTableView = where(PK = const('A'));

            column(c; ColStale()) { }
        }
    }

    local procedure ColStale(): Integer
    var
        State: Codeunit "SWT State";
    begin
        exit(State.Stale());
    end;
}

report 65316 "SWT Expr Column"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "SWT Row")
        {
            DataItemTableView = where(PK = const('A'));

            column(c; ColStale() + 0) { }
        }
    }

    local procedure ColStale(): Integer
    var
        State: Codeunit "SWT State";
    begin
        exit(State.Stale());
    end;
}

report 65317 "SWT Triggers"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "SWT Row")
        {
            DataItemTableView = where(PK = const('A'));

            trigger OnPreDataItem()
            var
                State: Codeunit "SWT State";
            begin
                State.InTrigger('reportPre');
            end;

            trigger OnAfterGetRecord()
            var
                State: Codeunit "SWT State";
            begin
                State.InTrigger('reportGet');
            end;
        }
    }
}

page 65315 "SWT Page"
{
    PageType = Card;
    SourceTable = "SWT Other";

    layout
    {
        area(Content)
        {
            field(N; Rec.N) { }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Go)
            {
                trigger OnAction()
                var
                    State: Codeunit "SWT State";
                begin
                    State.InTrigger('pageAction');
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        State: Codeunit "SWT State";
    begin
        State.InTrigger('pageOpen');
    end;
}
