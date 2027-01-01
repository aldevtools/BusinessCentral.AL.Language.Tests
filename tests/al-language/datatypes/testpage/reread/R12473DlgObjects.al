// Fixtures for R12473DlgTests.al: a dialog (or Error / TestField) raised while a TestPage saves a row.
// Kind = the dialog. Site: T table OnModify, S OnAfterModify subscriber, P page OnModifyRecord,
// E page extension OnModifyRecord, A the action itself.
codeunit 87960 "RD Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        SiteName: Text;
        KindName: Text;
        Armed: Boolean;
        WriteFirst: Boolean;

    procedure Add(Line: Text)
    begin
        if Entries <> '' then
            Entries += ' ';
        Entries += Line;
    end;

    procedure Take(): Text
    var
        R: Text;
    begin
        R := '[' + Entries + ']';
        Entries := '';
        exit(R);
    end;

    procedure Arm(Site: Text; Kind: Text; Write: Boolean)
    begin
        SiteName := Site;
        KindName := Kind;
        WriteFirst := Write;
        Armed := true;
        Entries := '';
    end;

    procedure Stored(): Text
    var
        Row: Record "RD Row";
        Trace: Record "RD Trace";
    begin
        if not Row.Get(10000) then
            exit('<none>');
        exit(Row.Description + '/t' + Format(Trace.Count()));
    end;

    procedure Fire(Site: Text; var Row: Record "RD Row")
    var
        Trace: Record "RD Trace";
    begin
        if not (Armed and (Site = SiteName)) then
            exit;
        Armed := false;
        if WriteFirst then begin
            Trace."Line No." := 1;
            Trace.Insert();
        end;
        Add('F');
        Raise(Row);
        Add('after');
    end;

    local procedure Raise(var Row: Record "RD Row")
    var
        N: Notification;
        W: Dialog;
        Choice: Integer;
        Params: Text;
    begin
        case KindName of
            'ERR':
                Error('plain');
            'TF':
                Row.TestField(Description, 'zz');
            'MSG':
                Message('hello');
            'SM':
                begin
                    Choice := StrMenu('one,two', 1, 'pick');
                    Add('c' + Format(Choice));
                end;
            'PM':
                Page.RunModal(Page::"RD Modal");
            'PMR':
                if Page.RunModal(Page::"RD Modal") = Action::OK then
                    Add('ok')
                else
                    Add('notok');
            'RR':
                begin
                    Params := Report.RunRequestPage(Report::"RD Rep");
                    if Params = '' then
                        Add('noparams')
                    else
                        Add('params');
                end;
            'RM':
                Report.RunModal(Report::"RD Rep");
            'NS':
                begin
                    N.Message('note');
                    N.Send();
                end;
            'DG':
                begin
                    W.Open('step #1####');
                    W.Update(1, 'x');
                    W.Close();
                end;
        end;
    end;
}

table 87965 "RD Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Line No."; Integer) { }
        field(2; Description; Text[30]) { }
    }
    keys
    {
        key(PK; "Line No.") { Clustered = true; }
    }

    trigger OnModify()
    var
        Log: Codeunit "RD Log";
    begin
        Log.Add('OM(' + Log.Stored() + '>' + Description + ')');
        Log.Fire('T', Rec);
    end;
}

table 87966 "RD Trace"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Line No."; Integer) { }
    }
    keys
    {
        key(PK; "Line No.") { Clustered = true; }
    }
}

codeunit 87961 "RD Subs"
{
    [EventSubscriber(ObjectType::Table, Database::"RD Row", 'OnAfterModifyEvent', '', false, false)]
    local procedure After(var Rec: Record "RD Row")
    var
        Log: Codeunit "RD Log";
    begin
        if Rec.IsTemporary() then
            exit;
        Log.Add('SA(' + Log.Stored() + ')');
        Log.Fire('S', Rec);
    end;
}

page 87960 "RD Modal"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content) { }
    }
}

report 87960 "RD Rep"
{
    ProcessingOnly = true;
    ApplicationArea = All;
    UsageCategory = None;

    requestpage
    {
        layout
        {
            area(Content) { }
        }
    }

    trigger OnPreReport()
    var
        Log: Codeunit "RD Log";
    begin
        Log.Add('PRE');
    end;
}

page 87961 "RD Card"
{
    PageType = Card;
    SourceTable = "RD Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Line No."; Rec."Line No.") { }
            field(Description; Rec.Description) { }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Ping)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "RD Log";
                begin
                    Log.Add('A(' + Log.Stored() + ')');
                    Log.Fire('A', Rec);
                end;
            }
        }
    }

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "RD Log";
    begin
        Log.Add('R');
        Log.Fire('P', Rec);
        exit(true);
    end;
}

page 87962 "RD Doc"
{
    PageType = Document;
    SourceTable = "RD Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Line No."; Rec."Line No.") { }
            field(Description; Rec.Description) { }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Ping)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "RD Log";
                begin
                    Log.Add('A(' + Log.Stored() + ')');
                end;
            }
        }
    }

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "RD Log";
    begin
        Log.Add('R');
        Log.Fire('P', Rec);
        exit(true);
    end;
}

pageextension 87960 "RD Card Ext" extends "RD Card"
{
    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "RD Log";
    begin
        Log.Fire('E', Rec);
        exit(true);
    end;
}

page 87963 "RD W"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content) { }
    }
    actions
    {
        area(Processing)
        {
            action(Ping)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "RD Log";
                begin
                    Log.Add('A(' + Log.Stored() + ')');
                    Log.Fire('A', Row);
                end;
            }
        }
    }

    var
        Row: Record "RD Row";
}

// Trigger: S action on the same page, O action on another page, C Close, D action with no edit.
// No asserterror between the steps: nothing is rolled back by the driver.
codeunit 87962 "RD Driver"
{
    local procedure Init()
    var
        Row: Record "RD Row";
        Trace: Record "RD Trace";
    begin
        Row.DeleteAll();
        Trace.DeleteAll();
        Row."Line No." := 10000;
        Row.Description := 'a';
        Row.Insert();
        Commit();
        ClearLastError();
    end;

    local procedure Step(Name: Text): Text
    var
        Log: Codeunit "RD Log";
        R: Text;
    begin
        R := '|' + Name + Log.Take() + Log.Stored();
        if GetLastErrorText() <> '' then
            R += '!' + CopyStr(GetLastErrorText(), 1, 60);
        ClearLastError();
        exit(R);
    end;

    // Direct: with Trg C, Close is called with no asserterror around it and nothing is returned.
    procedure Card(Kind: Text; Trg: Text; Site: Text; Write: Boolean; Direct: Boolean): Text
    var
        Log: Codeunit "RD Log";
        P: TestPage "RD Card";
        W: TestPage "RD W";
        R: Text;
        V: Text;
    begin
        Init();
        if Trg = 'O' then
            W.OpenEdit();
        P.OpenEdit();
        P.GoToKey(10000);
        if Trg <> 'D' then
            P.Description.SetValue('typed');
        Log.Arm(Site, Kind, Write);
        if Trg = 'C' then begin
            if Direct then
                P.Close()
            else begin
                asserterror
                begin
                    P.Close();
                    Log.Add('returned');
                    Error('X');
                end;
                R := Step('C');
                asserterror
                begin
                    V := P.Description.Value;
                    Error('open %1 n=%2', V, P.ValidationErrorCount());
                end;
                R += Step('after');
                asserterror
                begin
                    P.Close();
                    Log.Add('returned');
                    Error('X');
                end;
                R += Step('C2');
            end;
            exit(R);
        end;
        if Trg = 'O' then
            W.Ping.Invoke()
        else
            P.Ping.Invoke();
        R := Step('1');
        V := P.Description.Value + ' n=' + Format(P.ValidationErrorCount());
        if P.ValidationErrorCount() > 0 then
            V += ' v=' + CopyStr(P.GetValidationError(1), 1, 60);
        R += '|p ' + V + Step('p');
        if Trg = 'O' then
            W.Ping.Invoke()
        else
            P.Ping.Invoke();
        R += Step('2');
        P.Close();
        R += Step('3');
        exit(R);
    end;

    procedure Doc(Kind: Text; Trg: Text; Site: Text; Direct: Boolean): Text
    var
        Log: Codeunit "RD Log";
        P: TestPage "RD Doc";
        W: TestPage "RD W";
        R: Text;
        V: Text;
    begin
        Init();
        if Trg = 'O' then
            W.OpenEdit();
        P.OpenEdit();
        P.GoToKey(10000);
        P.Description.SetValue('typed');
        Log.Arm(Site, Kind, true);
        if Trg = 'C' then begin
            if Direct then
                P.Close()
            else begin
                asserterror
                begin
                    P.Close();
                    Log.Add('returned');
                    Error('X');
                end;
                R := Step('C');
                asserterror
                begin
                    V := P.Description.Value;
                    Error('open %1 n=%2', V, P.ValidationErrorCount());
                end;
                R += Step('after');
                asserterror
                begin
                    P.Close();
                    Log.Add('returned');
                    Error('X');
                end;
                R += Step('C2');
            end;
            exit(R);
        end;
        if Trg = 'O' then
            W.Ping.Invoke()
        else
            P.Ping.Invoke();
        R := Step('1');
        V := P.Description.Value + ' n=' + Format(P.ValidationErrorCount());
        if P.ValidationErrorCount() > 0 then
            V += ' v=' + CopyStr(P.GetValidationError(1), 1, 60);
        R += '|p ' + V + Step('p');
        if Trg = 'O' then
            W.Ping.Invoke()
        else
            P.Ping.Invoke();
        R += Step('2');
        P.Close();
        R += Step('3');
        exit(R);
    end;
}
