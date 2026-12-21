// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-close-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); table 93783, codeunit 93784 (log, used by test codeunit 93782 only), pages 93780 and 93781, test
//   codeunit 93782 (writer Y67)
// Probe (al-runner NP lane probe R1, round 4): TestPage.Close() on a ConfirmationDialog with DelayedInsert = true, with a clean save and with a table
//   OnModify or OnInsert error: OpenEdit + GoToRecord + SetValue of Name + Close(), and OpenEdit + New() + key + value + Close(); whether Close() raises,
//   which triggers run, what OnQueryClosePage gets, the row as stored, and whether the page is closed afterwards. The same clean cells on a page without
//   an OnModifyRecord trigger. The cells without DelayedInsert are in datatypes/testpage/close/LTY67CSLog.Codeunit.al (codeunit 93677) and Y67CloseSaveErrorCleanSave.al. Claim: the name of each test and its Expect lines are its claim; the tests carry no separate CLAIM line.
// BC versions: values measured on BC 29.0 (local container); 27.5 and 28.5 come from the CI run of the pull request that added these tests

// local object: own table with an OnInsert and an OnModify error, for the DelayedInsert cells
table 93783 "LT Y67 CS Row4"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Note; Text[30]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT Y67 CS Log4";
    begin
        Log.Add('table insert ' + Rec."Code" + ' name=' + Rec.Name);
        if (Rec.Name = 'FAILINS') or (Rec."Code" = 'BADINS') then
            Error('Table insert refused for %1.', Rec."Code");
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT Y67 CS Log4";
    begin
        Log.Add('table modify ' + Rec."Code" + ' name=' + Rec.Name);
        if Rec.Name = 'FAILMOD' then
            Error('Table modify refused for %1.', Rec."Code");
    end;
}

// local object: the log of the objects below (a SingleInstance codeunit is used by one test codeunit only)
codeunit 93784 "LT Y67 CS Log4"
{
    SingleInstance = true;

    var
        Lines: Text;

    procedure Add(Line: Text)
    begin
        Lines += Line + ';';
    end;

    procedure Take(): Text
    var
        Result: Text;
    begin
        Result := Lines;
        Lines := '';
        exit(Result);
    end;
}

// local object: the page type with DelayedInsert is the cell under test
page 93780 "LT Y67 CS R4 CDlg D"
{
    PageType = ConfirmationDialog;
    SourceTable = "LT Y67 CS Row4";
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CS Log4";
    begin
        Log.Add('open');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log4";
    begin
        Log.Add('page new');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "LT Y67 CS Log4";
    begin
        Log.Add('page insert ' + Rec."Code" + ' name=' + Rec.Name);
        if (Rec.Name = 'FAILPAGE') or (Rec."Code" = 'BADPAGE') then
            Error('Page insert refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CS Log4";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        if Rec.Name = 'FAILPAGE' then
            Error('Page modify refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CS Log4";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CS Log4";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page type with DelayedInsert and without an OnModifyRecord trigger is the cell under test
page 93781 "LT Y67 CS R4 CDlg D NoMod"
{
    PageType = ConfirmationDialog;
    SourceTable = "LT Y67 CS Row4";
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CS Log4";
    begin
        Log.Add('open');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log4";
    begin
        Log.Add('page new');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "LT Y67 CS Log4";
    begin
        Log.Add('page insert ' + Rec."Code" + ' name=' + Rec.Name);
        if (Rec.Name = 'FAILPAGE') or (Rec."Code" = 'BADPAGE') then
            Error('Page insert refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CS Log4";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CS Log4";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// the test codeunit of the round 4 cells
codeunit 93782 "LT Y67 CS Tests 4"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Seed()
    var
        Row: Record "LT Y67 CS Row4";
        Log: Codeunit "LT Y67 CS Log4";
    begin
        Row.DeleteAll();
        Commit();
        Row."Code" := 'R1';
        Row.Name := 'start';
        Row.Note := '';
        Row.Insert();
        Commit();
        Log.Take();
    end;

    local procedure Err(): Text
    var
        Result: Text;
    begin
        Result := GetLastErrorText() + '|' + GetLastErrorCode();
        ClearLastError();
        exit(Result);
    end;

    local procedure ErrCode(): Text
    var
        Result: Text;
    begin
        Result := GetLastErrorCode();
        ClearLastError();
        exit(Result);
    end;

    local procedure Names(): Text
    var
        Row: Record "LT Y67 CS Row4";
        Result: Text;
    begin
        if Row.FindSet() then
            repeat
                Result += Row."Code" + '=' + Row.Name + ' ';
            until Row.Next() = 0;
        exit(Result);
    end;

    [TryFunction]
    local procedure TryReadConfirmDlgD(var P: TestPage "LT Y67 CS R4 CDlg D"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryCloseConfirmDlgD(var P: TestPage "LT Y67 CS R4 CDlg D")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryNewConfirmDlgD(var P: TestPage "LT Y67 CS R4 CDlg D")
    begin
        P.New();
    end;

    local procedure FlowConfirmDlgD(var Observer: Codeunit "Probe Observer"; var P: TestPage "LT Y67 CS R4 CDlg D"; Mode: Integer; Value: Text)
    var
        Log: Codeunit "LT Y67 CS Log4";
        Row: Record "LT Y67 CS Row4";
        Read: Text;
        Proceed: Boolean;
    begin
        Seed();
        Row.Get('R1');
        P.OpenEdit();
        Observer.Observe('log after open', Log.Take());
        Proceed := true;
        if Mode = 1 then
            P.GoToRecord(Row)
        else
            if TryNewConfirmDlgD(P) then
                Observer.Observe('new', 'ok')
            else begin
                Observer.Observe('new', 'error ' + ErrCode());
                Proceed := false;
            end;
        Observer.Observe('log after goto or new', Log.Take());
        if Proceed then begin
            if Mode = 2 then begin
                P."Code".SetValue('N1');
                Observer.Observe('log after key', Log.Take());
                Observer.Observe('db after key', Names());
            end;
            P.Name.SetValue(Value);
            Observer.Observe('log after value', Log.Take());
        end;
        Observer.Observe('db before close', Names());
        ClearLastError();
        if TryCloseConfirmDlgD(P) then
            Observer.Observe('close', 'ok')
        else
            Observer.Observe('close', 'error ' + Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        if TryReadConfirmDlgD(P, Read) then
            Observer.Observe('field read', 'ok ' + Read)
        else
            Observer.Observe('field read', 'error ' + ErrCode());
        if TryCloseConfirmDlgD(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', 'error ' + ErrCode());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names());
    end;

    [TryFunction]
    local procedure TryReadConfirmDlgDNoMod(var P: TestPage "LT Y67 CS R4 CDlg D NoMod"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryCloseConfirmDlgDNoMod(var P: TestPage "LT Y67 CS R4 CDlg D NoMod")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryNewConfirmDlgDNoMod(var P: TestPage "LT Y67 CS R4 CDlg D NoMod")
    begin
        P.New();
    end;

    local procedure FlowConfirmDlgDNoMod(var Observer: Codeunit "Probe Observer"; var P: TestPage "LT Y67 CS R4 CDlg D NoMod"; Mode: Integer; Value: Text)
    var
        Log: Codeunit "LT Y67 CS Log4";
        Row: Record "LT Y67 CS Row4";
        Read: Text;
        Proceed: Boolean;
    begin
        Seed();
        Row.Get('R1');
        P.OpenEdit();
        Observer.Observe('log after open', Log.Take());
        Proceed := true;
        if Mode = 1 then
            P.GoToRecord(Row)
        else
            if TryNewConfirmDlgDNoMod(P) then
                Observer.Observe('new', 'ok')
            else begin
                Observer.Observe('new', 'error ' + ErrCode());
                Proceed := false;
            end;
        Observer.Observe('log after goto or new', Log.Take());
        if Proceed then begin
            if Mode = 2 then begin
                P."Code".SetValue('N1');
                Observer.Observe('log after key', Log.Take());
                Observer.Observe('db after key', Names());
            end;
            P.Name.SetValue(Value);
            Observer.Observe('log after value', Log.Take());
        end;
        Observer.Observe('db before close', Names());
        ClearLastError();
        if TryCloseConfirmDlgDNoMod(P) then
            Observer.Observe('close', 'ok')
        else
            Observer.Observe('close', 'error ' + Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        if TryReadConfirmDlgDNoMod(P, Read) then
            Observer.Observe('field read', 'ok ' + Read)
        else
            Observer.Observe('field read', 'error ' + ErrCode());
        if TryCloseConfirmDlgDNoMod(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', 'error ' + ErrCode());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names());
    end;

    [Test]
    procedure F_ConfirmDlgDelayed_CleanEdit_Close()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS R4 CDlg D";
    begin
        FlowConfirmDlgD(Observer, P, 1, 'NEWVAL');
        Observer.Expect('log after open', 'open;');
        Observer.Expect('log after goto or new', '');
        Observer.Expect('log after value', '');
        Observer.Expect('db before close', 'R1=start ');
        Observer.Expect('close', 'ok');
        Observer.Expect('log after close', 'queryclose Cancel R1;close R1;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'error TestPageNotOpened');
        Observer.Expect('second close', 'error TestPageNotOpened');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure F_ConfirmDlgDelayed_TableModifyError_Close()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS R4 CDlg D";
    begin
        FlowConfirmDlgD(Observer, P, 1, 'FAILMOD');
        Observer.Expect('log after open', 'open;');
        Observer.Expect('log after goto or new', '');
        Observer.Expect('log after value', '');
        Observer.Expect('db before close', 'R1=start ');
        Observer.Expect('close', 'ok');
        Observer.Expect('log after close', 'queryclose Cancel R1;close R1;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'error TestPageNotOpened');
        Observer.Expect('second close', 'error TestPageNotOpened');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure F_ConfirmDlgDelayed_CleanInsert_Close()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS R4 CDlg D";
    begin
        FlowConfirmDlgD(Observer, P, 2, 'NEWVAL');
        Observer.Expect('log after open', 'open;');
        Observer.Expect('new', 'ok');
        Observer.Expect('log after goto or new', 'page new;');
        Observer.Expect('log after key', '');
        Observer.Expect('db after key', 'R1=start ');
        Observer.Expect('log after value', '');
        Observer.Expect('db before close', 'R1=start ');
        Observer.Expect('close', 'ok');
        Observer.Expect('log after close', 'queryclose Cancel N1;close N1;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'error TestPageNotOpened');
        Observer.Expect('second close', 'error TestPageNotOpened');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure F_ConfirmDlgDelayed_TableInsertError_Close()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS R4 CDlg D";
    begin
        FlowConfirmDlgD(Observer, P, 2, 'FAILINS');
        Observer.Expect('log after open', 'open;');
        Observer.Expect('new', 'ok');
        Observer.Expect('log after goto or new', 'page new;');
        Observer.Expect('log after key', '');
        Observer.Expect('db after key', 'R1=start ');
        Observer.Expect('log after value', '');
        Observer.Expect('db before close', 'R1=start ');
        Observer.Expect('close', 'ok');
        Observer.Expect('log after close', 'queryclose Cancel N1;close N1;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'error TestPageNotOpened');
        Observer.Expect('second close', 'error TestPageNotOpened');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure F_ConfirmDlgDelayedNoMod_CleanEdit_Close()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS R4 CDlg D NoMod";
    begin
        FlowConfirmDlgDNoMod(Observer, P, 1, 'NEWVAL');
        Observer.Expect('log after open', 'open;');
        Observer.Expect('log after goto or new', '');
        Observer.Expect('log after value', '');
        Observer.Expect('db before close', 'R1=start ');
        Observer.Expect('close', 'ok');
        Observer.Expect('log after close', 'queryclose Cancel R1;close R1;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'error TestPageNotOpened');
        Observer.Expect('second close', 'error TestPageNotOpened');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure F_ConfirmDlgDelayedNoMod_CleanInsert_Close()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS R4 CDlg D NoMod";
    begin
        FlowConfirmDlgDNoMod(Observer, P, 2, 'NEWVAL');
        Observer.Expect('log after open', 'open;');
        Observer.Expect('new', 'ok');
        Observer.Expect('log after goto or new', 'page new;');
        Observer.Expect('log after key', '');
        Observer.Expect('db after key', 'R1=start ');
        Observer.Expect('log after value', '');
        Observer.Expect('db before close', 'R1=start ');
        Observer.Expect('close', 'ok');
        Observer.Expect('log after close', 'queryclose Cancel N1;close N1;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'error TestPageNotOpened');
        Observer.Expect('second close', 'error TestPageNotOpened');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Verify();
    end;
}
