// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-close-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); table 93785, codeunit 93786 (log, used by test codeunit 93779 only), pages 93787, 93788, 93797, 93798,
//   93777 and 93778, test codeunit 93779 (writer Y67)
// Probe (al-runner NP lane probe R1, round 3): TestPage.Close() whose save does NOT fail. A ConfirmationDialog and an API page (with and without an
//   OnModifyRecord trigger), OpenEdit + GoToRecord + SetValue of a non-key field + Close(), and OpenEdit + New() + key + value + Close(): whether Close()
//   raises, whether the page OnModifyRecord and OnInsertRecord and the table OnModify and OnInsert run, what OnQueryClosePage gets as the close action,
//   and the row as stored. A PromptDialog and a Card: how many times OnNewRecord runs for OpenEdit + New(), OpenNew() and further New() calls.
//   Moved here from datatypes/testpage/close/LTY67CSLog.Codeunit.al, so that the test codeunits 93677 and 93779 do not share a SingleInstance log; the trigger bodies and the test
//   code are those of the first measurement, only the object names differ. The failing-save cells are in datatypes/testpage/close/LTY67CSLog.Codeunit.al. Claim: the name of each test and its Expect lines are its claim; the tests carry no separate CLAIM line.
// BC versions: values measured on BC 29.0 (local container); 27.5 and 28.5 come from the CI run of the pull request that added these tests

// local object: own table with an OnInsert and an OnModify error, for the clean-save cells
table 93785 "LT Y67 CS Row5"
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
        Log: Codeunit "LT Y67 CS Log5";
    begin
        Log.Add('table insert ' + Rec."Code" + ' name=' + Rec.Name);
        if (Rec.Name = 'FAILINS') or (Rec."Code" = 'BADINS') then
            Error('Table insert refused for %1.', Rec."Code");
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT Y67 CS Log5";
    begin
        Log.Add('table modify ' + Rec."Code" + ' name=' + Rec.Name);
        if Rec.Name = 'FAILMOD' then
            Error('Table modify refused for %1.', Rec."Code");
    end;
}

// local object: the log of the objects below (a SingleInstance codeunit is used by one test codeunit only)
codeunit 93786 "LT Y67 CS Log5"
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

// local object: the page type is the cell under test
page 93787 "LT Y67 CS R5 ConfirmDlg"
{
    PageType = ConfirmationDialog;
    SourceTable = "LT Y67 CS Row5";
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
        Log: Codeunit "LT Y67 CS Log5";
    begin
        Log.Add('open');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log5";
    begin
        Log.Add('page new');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "LT Y67 CS Log5";
    begin
        Log.Add('page insert ' + Rec."Code" + ' name=' + Rec.Name);
        if (Rec.Name = 'FAILPAGE') or (Rec."Code" = 'BADPAGE') then
            Error('Page insert refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CS Log5";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        if Rec.Name = 'FAILPAGE' then
            Error('Page modify refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CS Log5";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CS Log5";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page type is the cell under test
page 93788 "LT Y67 CS R5 Api"
{
    PageType = API;
    SourceTable = "LT Y67 CS Row5";
    APIPublisher = 'ltprobe';
    APIGroup = 'ltprobe';
    APIVersion = 'v1.0';
    EntityName = 'ltY67Row5';
    EntitySetName = 'ltY67Rows5';
    ODataKeyFields = SystemId;
    DelayedInsert = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(id; Rec.SystemId) { ApplicationArea = All; }
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CS Log5";
    begin
        Log.Add('open');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log5";
    begin
        Log.Add('page new');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "LT Y67 CS Log5";
    begin
        Log.Add('page insert ' + Rec."Code" + ' name=' + Rec.Name);
        if (Rec.Name = 'FAILPAGE') or (Rec."Code" = 'BADPAGE') then
            Error('Page insert refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CS Log5";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        if Rec.Name = 'FAILPAGE' then
            Error('Page modify refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CS Log5";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CS Log5";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page type is the cell under test
page 93797 "LT Y67 CS R5 Prompt"
{
    PageType = PromptDialog;
    SourceTable = "LT Y67 CS Row5";
    Extensible = false;
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Prompt)
        {
            field(Name; Rec.Name) { ApplicationArea = All; ShowCaption = false; }
        }
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CS Log5";
    begin
        Log.Add('open');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log5";
    begin
        Log.Add('page new');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "LT Y67 CS Log5";
    begin
        Log.Add('page insert ' + Rec."Code" + ' name=' + Rec.Name);
        if (Rec.Name = 'FAILPAGE') or (Rec."Code" = 'BADPAGE') then
            Error('Page insert refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CS Log5";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        if Rec.Name = 'FAILPAGE' then
            Error('Page modify refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CS Log5";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CS Log5";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page type is the cell under test
page 93798 "LT Y67 CS R5 Card"
{
    PageType = Card;
    SourceTable = "LT Y67 CS Row5";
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
        Log: Codeunit "LT Y67 CS Log5";
    begin
        Log.Add('open');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log5";
    begin
        Log.Add('page new');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "LT Y67 CS Log5";
    begin
        Log.Add('page insert ' + Rec."Code" + ' name=' + Rec.Name);
        if (Rec.Name = 'FAILPAGE') or (Rec."Code" = 'BADPAGE') then
            Error('Page insert refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "LT Y67 CS Log5";
    begin
        Log.Add('page modify ' + Rec."Code" + ' name=' + Rec.Name);
        if Rec.Name = 'FAILPAGE' then
            Error('Page modify refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CS Log5";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CS Log5";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page type without an OnModifyRecord trigger is the cell under test
page 93777 "LT Y67 CS R3 ConfirmDlg NoMod"
{
    PageType = ConfirmationDialog;
    SourceTable = "LT Y67 CS Row5";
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
        Log: Codeunit "LT Y67 CS Log5";
    begin
        Log.Add('open');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log5";
    begin
        Log.Add('page new');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "LT Y67 CS Log5";
    begin
        Log.Add('page insert ' + Rec."Code" + ' name=' + Rec.Name);
        if (Rec.Name = 'FAILPAGE') or (Rec."Code" = 'BADPAGE') then
            Error('Page insert refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CS Log5";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CS Log5";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// local object: the page type without an OnModifyRecord trigger is the cell under test
page 93778 "LT Y67 CS R3 Api NoMod"
{
    PageType = API;
    SourceTable = "LT Y67 CS Row5";
    APIPublisher = 'ltprobe';
    APIGroup = 'ltprobe';
    APIVersion = 'v1.0';
    EntityName = 'ltY67RowNoMod';
    EntitySetName = 'ltY67RowsNoMod';
    ODataKeyFields = SystemId;
    DelayedInsert = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(id; Rec.SystemId) { ApplicationArea = All; }
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT Y67 CS Log5";
    begin
        Log.Add('open');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "LT Y67 CS Log5";
    begin
        Log.Add('page new');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "LT Y67 CS Log5";
    begin
        Log.Add('page insert ' + Rec."Code" + ' name=' + Rec.Name);
        if (Rec.Name = 'FAILPAGE') or (Rec."Code" = 'BADPAGE') then
            Error('Page insert refused for %1.', Rec."Code");
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "LT Y67 CS Log5";
    begin
        Log.Add('queryclose ' + Format(CloseAction) + ' ' + Rec."Code");
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "LT Y67 CS Log5";
    begin
        Log.Add('close ' + Rec."Code");
    end;
}

// the test codeunit of the round 3 cells
codeunit 93779 "LT Y67 CS Tests 3"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Seed()
    var
        Row: Record "LT Y67 CS Row5";
        Log: Codeunit "LT Y67 CS Log5";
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
        Row: Record "LT Y67 CS Row5";
        Result: Text;
    begin
        if Row.FindSet() then
            repeat
                Result += Row."Code" + '=' + Row.Name + ' ';
            until Row.Next() = 0;
        exit(Result);
    end;

    [TryFunction]
    local procedure TryReadConfirmDlg(var P: TestPage "LT Y67 CS R5 ConfirmDlg"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryCloseConfirmDlg(var P: TestPage "LT Y67 CS R5 ConfirmDlg")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryNewConfirmDlg(var P: TestPage "LT Y67 CS R5 ConfirmDlg")
    begin
        P.New();
    end;

    // Mode 1: OpenEdit, GoToRecord R1, Name := NEWVAL.  2: OpenEdit, New(), Code := N1, Name := NEWVAL.
    local procedure FlowConfirmDlg(var Observer: Codeunit "Probe Observer"; var P: TestPage "LT Y67 CS R5 ConfirmDlg"; Mode: Integer)
    var
        Log: Codeunit "LT Y67 CS Log5";
        Row: Record "LT Y67 CS Row5";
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
            if TryNewConfirmDlg(P) then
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
            end;
            P.Name.SetValue('NEWVAL');
            Observer.Observe('log after value', Log.Take());
        end;
        Observer.Observe('db before close', Names());
        ClearLastError();
        if TryCloseConfirmDlg(P) then
            Observer.Observe('close', 'ok')
        else
            Observer.Observe('close', 'error ' + Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        if TryReadConfirmDlg(P, Read) then
            Observer.Observe('field read', 'ok ' + Read)
        else
            Observer.Observe('field read', 'error ' + ErrCode());
        if TryCloseConfirmDlg(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', 'error ' + ErrCode());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names());
    end;

    [TryFunction]
    local procedure TryReadConfirmDlgNoMod(var P: TestPage "LT Y67 CS R3 ConfirmDlg NoMod"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryCloseConfirmDlgNoMod(var P: TestPage "LT Y67 CS R3 ConfirmDlg NoMod")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryNewConfirmDlgNoMod(var P: TestPage "LT Y67 CS R3 ConfirmDlg NoMod")
    begin
        P.New();
    end;

    // Mode 1: OpenEdit, GoToRecord R1, Name := NEWVAL.  2: OpenEdit, New(), Code := N1, Name := NEWVAL.
    local procedure FlowConfirmDlgNoMod(var Observer: Codeunit "Probe Observer"; var P: TestPage "LT Y67 CS R3 ConfirmDlg NoMod"; Mode: Integer)
    var
        Log: Codeunit "LT Y67 CS Log5";
        Row: Record "LT Y67 CS Row5";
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
            if TryNewConfirmDlgNoMod(P) then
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
            end;
            P.Name.SetValue('NEWVAL');
            Observer.Observe('log after value', Log.Take());
        end;
        Observer.Observe('db before close', Names());
        ClearLastError();
        if TryCloseConfirmDlgNoMod(P) then
            Observer.Observe('close', 'ok')
        else
            Observer.Observe('close', 'error ' + Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        if TryReadConfirmDlgNoMod(P, Read) then
            Observer.Observe('field read', 'ok ' + Read)
        else
            Observer.Observe('field read', 'error ' + ErrCode());
        if TryCloseConfirmDlgNoMod(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', 'error ' + ErrCode());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names());
    end;

    [TryFunction]
    local procedure TryReadApi(var P: TestPage "LT Y67 CS R5 Api"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryCloseApi(var P: TestPage "LT Y67 CS R5 Api")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryNewApi(var P: TestPage "LT Y67 CS R5 Api")
    begin
        P.New();
    end;

    // Mode 1: OpenEdit, GoToRecord R1, Name := NEWVAL.  2: OpenEdit, New(), Code := N1, Name := NEWVAL.
    local procedure FlowApi(var Observer: Codeunit "Probe Observer"; var P: TestPage "LT Y67 CS R5 Api"; Mode: Integer)
    var
        Log: Codeunit "LT Y67 CS Log5";
        Row: Record "LT Y67 CS Row5";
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
            if TryNewApi(P) then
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
            end;
            P.Name.SetValue('NEWVAL');
            Observer.Observe('log after value', Log.Take());
        end;
        Observer.Observe('db before close', Names());
        ClearLastError();
        if TryCloseApi(P) then
            Observer.Observe('close', 'ok')
        else
            Observer.Observe('close', 'error ' + Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        if TryReadApi(P, Read) then
            Observer.Observe('field read', 'ok ' + Read)
        else
            Observer.Observe('field read', 'error ' + ErrCode());
        if TryCloseApi(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', 'error ' + ErrCode());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names());
    end;

    [TryFunction]
    local procedure TryReadApiNoMod(var P: TestPage "LT Y67 CS R3 Api NoMod"; var Value: Text)
    begin
        Value := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryCloseApiNoMod(var P: TestPage "LT Y67 CS R3 Api NoMod")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryNewApiNoMod(var P: TestPage "LT Y67 CS R3 Api NoMod")
    begin
        P.New();
    end;

    // Mode 1: OpenEdit, GoToRecord R1, Name := NEWVAL.  2: OpenEdit, New(), Code := N1, Name := NEWVAL.
    local procedure FlowApiNoMod(var Observer: Codeunit "Probe Observer"; var P: TestPage "LT Y67 CS R3 Api NoMod"; Mode: Integer)
    var
        Log: Codeunit "LT Y67 CS Log5";
        Row: Record "LT Y67 CS Row5";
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
            if TryNewApiNoMod(P) then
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
            end;
            P.Name.SetValue('NEWVAL');
            Observer.Observe('log after value', Log.Take());
        end;
        Observer.Observe('db before close', Names());
        ClearLastError();
        if TryCloseApiNoMod(P) then
            Observer.Observe('close', 'ok')
        else
            Observer.Observe('close', 'error ' + Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        if TryReadApiNoMod(P, Read) then
            Observer.Observe('field read', 'ok ' + Read)
        else
            Observer.Observe('field read', 'error ' + ErrCode());
        if TryCloseApiNoMod(P) then
            Observer.Observe('second close', 'ok')
        else
            Observer.Observe('second close', 'error ' + ErrCode());
        Observer.Observe('log after second close', Log.Take());
        Observer.Observe('db after second close', Names());
    end;

    [TryFunction]
    local procedure TryOpenNewPrompt(var P: TestPage "LT Y67 CS R5 Prompt")
    begin
        P.OpenNew();
    end;

    [TryFunction]
    local procedure TryNewPrompt(var P: TestPage "LT Y67 CS R5 Prompt")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure TryClosePrompt(var P: TestPage "LT Y67 CS R5 Prompt")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryOpenNewCard(var P: TestPage "LT Y67 CS R5 Card")
    begin
        P.OpenNew();
    end;

    [TryFunction]
    local procedure TryNewCard(var P: TestPage "LT Y67 CS R5 Card")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure TryCloseCard(var P: TestPage "LT Y67 CS R5 Card")
    begin
        P.Close();
    end;

    [Test]
    procedure E_ConfirmDlg_CleanEdit_Close()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS R5 ConfirmDlg";
    begin
        FlowConfirmDlg(Observer, P, 1);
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
    procedure E_ConfirmDlg_CleanInsert_Close()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS R5 ConfirmDlg";
    begin
        FlowConfirmDlg(Observer, P, 2);
        Observer.Expect('log after open', 'open;');
        Observer.Expect('new', 'ok');
        Observer.Expect('log after goto or new', 'page new;');
        Observer.Expect('log after key', '');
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
    procedure E_ConfirmDlgNoMod_CleanEdit_Close()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS R3 ConfirmDlg NoMod";
    begin
        FlowConfirmDlgNoMod(Observer, P, 1);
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
    procedure E_ConfirmDlgNoMod_CleanInsert_Close()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS R3 ConfirmDlg NoMod";
    begin
        FlowConfirmDlgNoMod(Observer, P, 2);
        Observer.Expect('log after open', 'open;');
        Observer.Expect('new', 'ok');
        Observer.Expect('log after goto or new', 'page new;');
        Observer.Expect('log after key', '');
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
    procedure E_Api_CleanEdit_Close()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS R5 Api";
    begin
        FlowApi(Observer, P, 1);
        Observer.Expect('log after open', 'open;');
        Observer.Expect('log after goto or new', '');
        Observer.Expect('log after value', '');
        Observer.Expect('db before close', 'R1=start ');
        Observer.Expect('close', 'ok');
        Observer.Expect('log after close', 'queryclose OK R1;close R1;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'error TestPageNotOpened');
        Observer.Expect('second close', 'error TestPageNotOpened');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure E_Api_CleanInsert_Close()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS R5 Api";
    begin
        FlowApi(Observer, P, 2);
        Observer.Expect('log after open', 'open;');
        Observer.Expect('new', 'error DB:ClientInsertDenied');
        Observer.Expect('log after goto or new', '');
        Observer.Expect('db before close', 'R1=start ');
        Observer.Expect('close', 'ok');
        Observer.Expect('log after close', 'queryclose OK R1;close R1;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'error TestPageNotOpened');
        Observer.Expect('second close', 'error TestPageNotOpened');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure E_ApiNoMod_CleanEdit_Close()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS R3 Api NoMod";
    begin
        FlowApiNoMod(Observer, P, 1);
        Observer.Expect('log after open', 'open;');
        Observer.Expect('log after goto or new', '');
        Observer.Expect('log after value', '');
        Observer.Expect('db before close', 'R1=start ');
        Observer.Expect('close', 'ok');
        Observer.Expect('log after close', 'queryclose OK R1;close R1;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'error TestPageNotOpened');
        Observer.Expect('second close', 'error TestPageNotOpened');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure E_ApiNoMod_CleanInsert_Close()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT Y67 CS R3 Api NoMod";
    begin
        FlowApiNoMod(Observer, P, 2);
        Observer.Expect('log after open', 'open;');
        Observer.Expect('new', 'error DB:ClientInsertDenied');
        Observer.Expect('log after goto or new', '');
        Observer.Expect('db before close', 'R1=start ');
        Observer.Expect('close', 'ok');
        Observer.Expect('log after close', 'queryclose OK R1;close R1;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Expect('field read', 'error TestPageNotOpened');
        Observer.Expect('second close', 'error TestPageNotOpened');
        Observer.Expect('log after second close', '');
        Observer.Expect('db after second close', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure F_Prompt_OpenEditNew()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log5";
        P: TestPage "LT Y67 CS R5 Prompt";
    begin
        Seed();
        P.OpenEdit();
        Observer.Observe('log after open', Log.Take());
        if TryNewPrompt(P) then
            Observer.Observe('new', 'ok')
        else
            Observer.Observe('new', 'error ' + Err());
        Observer.Observe('log after new', Log.Take());
        if TryClosePrompt(P) then
            Observer.Observe('close', 'ok')
        else
            Observer.Observe('close', 'error ' + Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        Observer.Expect('log after open', 'open;page new;');
        Observer.Expect('new', 'ok');
        Observer.Expect('log after new', 'page new;');
        Observer.Expect('close', 'ok');
        Observer.Expect('log after close', 'queryclose Cancel ;close ;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure F_Prompt_OpenNew()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log5";
        P: TestPage "LT Y67 CS R5 Prompt";
    begin
        Seed();
        if TryOpenNewPrompt(P) then
            Observer.Observe('open new', 'ok')
        else
            Observer.Observe('open new', 'error ' + Err());
        Observer.Observe('log after open new', Log.Take());
        if TryClosePrompt(P) then
            Observer.Observe('close', 'ok')
        else
            Observer.Observe('close', 'error ' + Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        Observer.Expect('open new', 'ok');
        Observer.Expect('log after open new', 'open;page new;');
        Observer.Expect('close', 'ok');
        Observer.Expect('log after close', 'queryclose Cancel ;close ;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure F_Prompt_OpenEditNewNew()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log5";
        P: TestPage "LT Y67 CS R5 Prompt";
    begin
        Seed();
        P.OpenEdit();
        Observer.Observe('log after open', Log.Take());
        if TryNewPrompt(P) then
            Observer.Observe('new 1', 'ok')
        else
            Observer.Observe('new 1', 'error ' + Err());
        Observer.Observe('log after new 1', Log.Take());
        if TryNewPrompt(P) then
            Observer.Observe('new 2', 'ok')
        else
            Observer.Observe('new 2', 'error ' + Err());
        Observer.Observe('log after new 2', Log.Take());
        if TryClosePrompt(P) then
            Observer.Observe('close', 'ok')
        else
            Observer.Observe('close', 'error ' + Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Expect('log after open', 'open;page new;');
        Observer.Expect('new 1', 'ok');
        Observer.Expect('log after new 1', 'page new;');
        Observer.Expect('new 2', 'ok');
        Observer.Expect('log after new 2', 'page new;');
        Observer.Expect('close', 'ok');
        Observer.Expect('log after close', 'queryclose Cancel ;close ;');
        Observer.Verify();
    end;

    [Test]
    procedure F_Card_OpenEditNew()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log5";
        P: TestPage "LT Y67 CS R5 Card";
    begin
        Seed();
        P.OpenEdit();
        Observer.Observe('log after open', Log.Take());
        if TryNewCard(P) then
            Observer.Observe('new', 'ok')
        else
            Observer.Observe('new', 'error ' + Err());
        Observer.Observe('log after new', Log.Take());
        if TryCloseCard(P) then
            Observer.Observe('close', 'ok')
        else
            Observer.Observe('close', 'error ' + Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        Observer.Expect('log after open', 'open;');
        Observer.Expect('new', 'ok');
        Observer.Expect('log after new', 'page new;');
        Observer.Expect('close', 'ok');
        Observer.Expect('log after close', 'queryclose OK ;close ;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure F_Card_OpenNew()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log5";
        P: TestPage "LT Y67 CS R5 Card";
    begin
        Seed();
        if TryOpenNewCard(P) then
            Observer.Observe('open new', 'ok')
        else
            Observer.Observe('open new', 'error ' + Err());
        Observer.Observe('log after open new', Log.Take());
        if TryCloseCard(P) then
            Observer.Observe('close', 'ok')
        else
            Observer.Observe('close', 'error ' + Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Observe('db after close', Names());
        Observer.Expect('open new', 'ok');
        Observer.Expect('log after open new', 'open;page new;');
        Observer.Expect('close', 'ok');
        Observer.Expect('log after close', 'queryclose OK ;close ;');
        Observer.Expect('db after close', 'R1=start ');
        Observer.Verify();
    end;

    [Test]
    procedure F_Card_OpenEditNewNew()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT Y67 CS Log5";
        P: TestPage "LT Y67 CS R5 Card";
    begin
        Seed();
        P.OpenEdit();
        Observer.Observe('log after open', Log.Take());
        if TryNewCard(P) then
            Observer.Observe('new 1', 'ok')
        else
            Observer.Observe('new 1', 'error ' + Err());
        Observer.Observe('log after new 1', Log.Take());
        if TryNewCard(P) then
            Observer.Observe('new 2', 'ok')
        else
            Observer.Observe('new 2', 'error ' + Err());
        Observer.Observe('log after new 2', Log.Take());
        if TryCloseCard(P) then
            Observer.Observe('close', 'ok')
        else
            Observer.Observe('close', 'error ' + Err());
        Observer.Observe('log after close', Log.Take());
        Observer.Expect('log after open', 'open;');
        Observer.Expect('new 1', 'ok');
        Observer.Expect('log after new 1', 'page new;');
        Observer.Expect('new 2', 'ok');
        Observer.Expect('log after new 2', 'page new;');
        Observer.Expect('close', 'ok');
        Observer.Expect('log after close', 'queryclose OK ;close ;');
        Observer.Verify();
    end;

}
