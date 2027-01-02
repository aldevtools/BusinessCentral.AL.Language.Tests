// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-close-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160), "TP CloseSave Row" / "TP CloseSave Log" and pages "TP CloseSave Card N" / "TP CloseSave List N" (sister files); own pages 95277 to 95282
// local object: the tests assert trigger order, commit, and need pages with their own triggers.
// singleinstance-shared-on-purpose: the trigger log of the TpCloseSave tests; every test resets it first (Setup), so none reads another's state.
// Probe: measured on BC 28.5; the corpus CI matrix (27.5, 28.5, 29.0) runs the same literals.
// Facts: a page holds a typed, unsaved value and its row is gone when the page saves it. The sister files cover Card and List / StandardDialog with
//   TestPage.Close; this file covers the other routes and page types. Reading (entries separated by "|"): msg = the full text the MessageHandler got,
//   err = what the route raised (none = no error), trg = triggers that ran (pm = OnModifyRecord, tm = table OnModify, qc = OnQueryClosePage with the
//   action, cp = OnClosePage), row = every row of the table, open / shown = whether the page is still open and what it shows, the "2" entries = a
//   second TestPage.Close. The last four tests roll the SetValue back with asserterror and have no Commit between it and the Close.

codeunit 95307 "TP CloseSave Gone Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "TP CloseSave Log";

    local procedure Setup(RowCount: Integer; DoCommit: Boolean)
    var
        Row: Record "TP CloseSave Row";
        I: Integer;
    begin
        Log.Reset('OK');
        Row.DeleteAll();
        Commit();
        for I := 1 to RowCount do begin
            Row."Code" := 'R' + Format(I);
            Row.Name := 'start' + Format(I);
            Row.Insert();
        end;
        if DoCommit then
            Commit();
    end;

    local procedure Gone(RowCode: Code[10])
    var
        Row: Record "TP CloseSave Row";
    begin
        Row.Get(RowCode);
        Row.Delete(false);
        Commit();
    end;

    local procedure Start()
    begin
        Log.Take();
        ClearLastError();
    end;

    local procedure NoteLeave(Suffix: Text)
    begin
        Log.Note('err' + Suffix + '=' + Log.Err());
        Log.Note('trg' + Suffix + '=' + Log.Take());
        Log.Note('row' + Suffix + '=' + Log.Rows('N'));
    end;

    local procedure NoteShown(IsOpen: Boolean; Suffix: Text; RowCode: Text; RowName: Text)
    begin
        if IsOpen then
            Log.Note('open' + Suffix + '=Y|shown' + Suffix + '=' + RowCode + '/' + RowName)
        else
            Log.Note('open' + Suffix + '=N');
        ClearLastError();
    end;

    [MessageHandler]
    procedure MsgHandler(Msg: Text[1024])
    begin
        Log.Note('msg=' + Msg);
    end;

    [TryFunction]
    local procedure TryCard(var P: TestPage "TP CloseSave Card N"; var C: Text; var N: Text)
    begin
        C := P."Code".Value();
        N := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryList(var P: TestPage "TP CloseSave List N"; var C: Text; var N: Text)
    begin
        C := P."Code".Value();
        N := P.Name.Value();
    end;

    local procedure CardRoute(Route: Text; RowCount: Integer; Target: Code[10])
    var
        Row: Record "TP CloseSave Row";
        P: TestPage "TP CloseSave Card N";
        C: Text;
        N: Text;
        IsOpen: Boolean;
    begin
        Setup(RowCount, true);
        P.OpenEdit();
        Row.Get(Target);
        P.GoToRecord(Row);
        P.Name.SetValue('new');
        Gone(Target);
        Start();
        asserterror
        begin
            if Route = 'OK' then
                P.OK().Invoke()
            else
                P.Close();
            Commit();
            Error('NOERR');
        end;
        NoteLeave('');
        IsOpen := TryCard(P, C, N);
        NoteShown(IsOpen, '', C, N);
        if not IsOpen then
            exit;
        asserterror
        begin
            P.Close();
            Commit();
            Error('NOERR');
        end;
        NoteLeave('2');
        IsOpen := TryCard(P, C, N);
        NoteShown(IsOpen, '2', C, N);
    end;

    local procedure ListRoute(Route: Text; RowCount: Integer; Target: Code[10])
    var
        Row: Record "TP CloseSave Row";
        P: TestPage "TP CloseSave List N";
        C: Text;
        N: Text;
        Moved: Boolean;
        IsOpen: Boolean;
    begin
        Setup(RowCount, true);
        P.OpenEdit();
        Row.Get(Target);
        P.GoToRecord(Row);
        P.Name.SetValue('new');
        Gone(Target);
        Start();
        asserterror
        begin
            case Route of
                'OK':
                    P.OK().Invoke();
                'NEXT':
                    begin
                        Moved := P.Next();
                        Log.Note('moved=' + Format(Moved));
                    end;
                'ACT':
                    P.DoClose.Invoke();
            end;
            Commit();
            Error('NOERR');
        end;
        NoteLeave('');
        IsOpen := TryList(P, C, N);
        NoteShown(IsOpen, '', C, N);
        if not IsOpen then
            exit;
        asserterror
        begin
            P.Close();
            Commit();
            Error('NOERR');
        end;
        NoteLeave('2');
        IsOpen := TryList(P, C, N);
        NoteShown(IsOpen, '2', C, N);
    end;

    // The SetValue is inside an asserterror that rolls it back. CommitRow = false: the row was never committed, so the rollback removes it.
    // CommitRow = true: the row is committed and code deletes it after the rollback, without a Commit.
    local procedure ListRolledBack(CommitRow: Boolean)
    var
        Row: Record "TP CloseSave Row";
        P: TestPage "TP CloseSave List N";
        C: Text;
        N: Text;
        IsOpen: Boolean;
    begin
        Setup(1, CommitRow);
        P.OpenEdit();
        Row.Get('R1');
        P.GoToRecord(Row);
        Start();
        asserterror
        begin
            P.Name.SetValue('new');
            Error('NOERR');
        end;
        Log.Note('set=' + Log.Err());
        Log.Note('row0=' + Log.Rows('N'));
        IsOpen := TryList(P, C, N);
        NoteShown(IsOpen, '0', C, N);
        if CommitRow then begin
            Row.Get('R1');
            Row.Delete(false);
        end;
        Start();
        asserterror
        begin
            P.Close();
            Log.Note('rowin=' + Log.Rows('N'));
            Commit();
            Error('NOERR');
        end;
        NoteLeave('');
        IsOpen := TryList(P, C, N);
        NoteShown(IsOpen, '', C, N);
    end;

    local procedure CardRolledBack(CommitRow: Boolean)
    var
        Row: Record "TP CloseSave Row";
        P: TestPage "TP CloseSave Card N";
        C: Text;
        N: Text;
        IsOpen: Boolean;
    begin
        Setup(1, CommitRow);
        P.OpenEdit();
        Row.Get('R1');
        P.GoToRecord(Row);
        Start();
        asserterror
        begin
            P.Name.SetValue('new');
            Error('NOERR');
        end;
        Log.Note('set=' + Log.Err());
        Log.Note('row0=' + Log.Rows('N'));
        IsOpen := TryCard(P, C, N);
        NoteShown(IsOpen, '0', C, N);
        if CommitRow then begin
            Row.Get('R1');
            Row.Delete(false);
        end;
        Start();
        asserterror
        begin
            P.Close();
            Log.Note('rowin=' + Log.Rows('N'));
            Commit();
            Error('NOERR');
        end;
        NoteLeave('');
        IsOpen := TryCard(P, C, N);
        NoteShown(IsOpen, '', C, N);
    end;

    [TryFunction]
    local procedure TryDocument(var P: TestPage "TP CloseSave Gone Doc"; var C: Text; var N: Text)
    begin
        C := P."Code".Value();
        N := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryListPlus(var P: TestPage "TP CloseSave Gone ListPlus"; var C: Text; var N: Text)
    begin
        C := P."Code".Value();
        N := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryWorksheet(var P: TestPage "TP CloseSave Gone Wksh"; var C: Text; var N: Text)
    begin
        C := P."Code".Value();
        N := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryNavigate(var P: TestPage "TP CloseSave Gone Nav"; var C: Text; var N: Text)
    begin
        C := P."Code".Value();
        N := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryHost(var P: TestPage "TP CloseSave Gone Host"; var C: Text; var N: Text)
    begin
        C := P.Lines."Code".Value();
        N := P.Lines.Name.Value();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure Card_Close_OneRow_Handler()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CardRoute('TC', 1, 'R1');
        Observer.Observe('r', Log.AllNotes());
        Observer.Expect('r', 'msg=The record that you tried to open is not available. The page will close or show the next record.|err=none|trg=pm tm|row=|open=N|');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure Card_Close_ThreeRows_Handler()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CardRoute('TC', 3, 'R2');
        Observer.Observe('r', Log.AllNotes());
        Observer.Expect('r', 'msg=The record that you tried to open is not available. The page will close or show the next record.|err=none|trg=pm tm|row=R1=start1;R3=start3;|open=N|');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure Card_OK_OneRow_Handler()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CardRoute('OK', 1, 'R1');
        Observer.Observe('r', Log.AllNotes());
        Observer.Expect('r', 'msg=The record that you tried to open is not available. The page will close or show the next record.|err=none|trg=pm tm qc:OK cp|row=|open=N|');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure Card_OK_ThreeRows_Handler()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CardRoute('OK', 3, 'R2');
        Observer.Observe('r', Log.AllNotes());
        Observer.Expect('r', 'msg=The record that you tried to open is not available. The page will close or show the next record.|err=none|trg=pm tm qc:OK cp|row=R1=start1;R3=start3;|open=N|');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Close_RowGone()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "TP CloseSave Gone Doc";
        C: Text;
        N: Text;
        IsOpen: Boolean;
    begin
        Setup(1, true);
        P.OpenEdit();
        P.Name.SetValue('new');
        Gone('R1');
        Start();
        asserterror
        begin
            P.Close();
            Commit();
            Error('NOERR');
        end;
        NoteLeave('');
        IsOpen := TryDocument(P, C, N);
        NoteShown(IsOpen, '', C, N);
        if IsOpen then begin
            asserterror
            begin
                P.Close();
                Commit();
                Error('NOERR');
            end;
            NoteLeave('2');
            IsOpen := TryDocument(P, C, N);
            NoteShown(IsOpen, '2', C, N);
        end;
        Observer.Observe('r', Log.AllNotes());
        Observer.Expect('r', 'err=MissingUIHandler:Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next|trg=pm tm|row=|open=N|');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Close_RowGone()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "TP CloseSave Gone ListPlus";
        C: Text;
        N: Text;
        IsOpen: Boolean;
    begin
        Setup(1, true);
        P.OpenEdit();
        P.Name.SetValue('new');
        Gone('R1');
        Start();
        asserterror
        begin
            P.Close();
            Commit();
            Error('NOERR');
        end;
        NoteLeave('');
        IsOpen := TryListPlus(P, C, N);
        NoteShown(IsOpen, '', C, N);
        if IsOpen then begin
            asserterror
            begin
                P.Close();
                Commit();
                Error('NOERR');
            end;
            NoteLeave('2');
            IsOpen := TryListPlus(P, C, N);
            NoteShown(IsOpen, '2', C, N);
        end;
        Observer.Observe('r', Log.AllNotes());
        Observer.Expect('r', 'err=MissingUIHandler:Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next|trg=pm tm|row=|open=N|');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_Close_RowGone()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "TP CloseSave Gone Wksh";
        C: Text;
        N: Text;
        IsOpen: Boolean;
    begin
        Setup(1, true);
        P.OpenEdit();
        P.Name.SetValue('new');
        Gone('R1');
        Start();
        asserterror
        begin
            P.Close();
            Commit();
            Error('NOERR');
        end;
        NoteLeave('');
        IsOpen := TryWorksheet(P, C, N);
        NoteShown(IsOpen, '', C, N);
        if IsOpen then begin
            asserterror
            begin
                P.Close();
                Commit();
                Error('NOERR');
            end;
            NoteLeave('2');
            IsOpen := TryWorksheet(P, C, N);
            NoteShown(IsOpen, '2', C, N);
        end;
        Observer.Observe('r', Log.AllNotes());
        Observer.Expect('r', 'err=TestWrapped:The TP CloseSave Row does not exist. Identification fields and values: Code=''R1''|trg=pm tm|row=|open=Y|shown=R1/new|err2=none|trg2=|row2=|open2=N|');
        Observer.Verify();
    end;

    [Test]
    procedure NavigatePage_Close_RowGone()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "TP CloseSave Gone Nav";
        C: Text;
        N: Text;
        IsOpen: Boolean;
    begin
        Setup(1, true);
        P.OpenEdit();
        P.Name.SetValue('new');
        Gone('R1');
        Start();
        asserterror
        begin
            P.Close();
            Commit();
            Error('NOERR');
        end;
        NoteLeave('');
        IsOpen := TryNavigate(P, C, N);
        NoteShown(IsOpen, '', C, N);
        if IsOpen then begin
            asserterror
            begin
                P.Close();
                Commit();
                Error('NOERR');
            end;
            NoteLeave('2');
            IsOpen := TryNavigate(P, C, N);
            NoteShown(IsOpen, '2', C, N);
        end;
        Observer.Observe('r', Log.AllNotes());
        Observer.Expect('r', 'err=TestWrapped:The TP CloseSave Row does not exist. Identification fields and values: Code=''R1''|trg=pm tm|row=|open=Y|shown=R1/new|err2=none|trg2=|row2=|open2=N|');
        Observer.Verify();
    end;

    [Test]
    procedure ListPart_HostClose_RowGone()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "TP CloseSave Gone Host";
        C: Text;
        N: Text;
        IsOpen: Boolean;
    begin
        Setup(1, true);
        P.OpenEdit();
        P.Lines.Name.SetValue('new');
        Gone('R1');
        Start();
        asserterror
        begin
            P.Close();
            Commit();
            Error('NOERR');
        end;
        NoteLeave('');
        IsOpen := TryHost(P, C, N);
        NoteShown(IsOpen, '', C, N);
        if IsOpen then begin
            asserterror
            begin
                P.Close();
                Commit();
                Error('NOERR');
            end;
            NoteLeave('2');
            IsOpen := TryHost(P, C, N);
            NoteShown(IsOpen, '2', C, N);
        end;
        Observer.Observe('r', Log.AllNotes());
        Observer.Expect('r', 'err=TestWrapped:The TP CloseSave Row does not exist. Identification fields and values: Code=''R1''|trg=pm tm|row=|open=Y|shown=R1/new|err2=none|trg2=|row2=|open2=N|');
        Observer.Verify();
    end;

    [Test]
    procedure List_OK_RowGone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ListRoute('OK', 1, 'R1');
        Observer.Observe('r', Log.AllNotes());
        Observer.Expect('r', 'err=none|trg=pm tm|row=|open=Y|shown=R1/new|err2=none|trg2=|row2=|open2=N|');
        Observer.Verify();
    end;

    [Test]
    procedure List_Next_RowGone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ListRoute('NEXT', 3, 'R2');
        Observer.Observe('r', Log.AllNotes());
        Observer.Expect('r', 'moved=No|err=none|trg=pm tm|row=R1=start1;R3=start3;|open=Y|shown=R2/new|err2=none|trg2=|row2=R1=start1;R3=start3;|open2=N|');
        Observer.Verify();
    end;

    [Test]
    procedure List_Action_RowGone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ListRoute('ACT', 1, 'R1');
        Observer.Observe('r', Log.AllNotes());
        Observer.Expect('r', 'err=none|trg=pm tm|row=|open=Y|shown=R1/new|err2=none|trg2=|row2=|open2=N|');
        Observer.Verify();
    end;

    [Test]
    procedure List_SetRolledBack_Uncommitted()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ListRolledBack(false);
        Observer.Observe('r', Log.AllNotes());
        Observer.Expect('r', 'set=none|row0=|open0=Y|shown0=R1/new|err=TestWrapped:The TP CloseSave Row does not exist. Identification fields and values: Code=''R1''|trg=pm tm|row=|open=Y|shown=R1/new|');
        Observer.Verify();
    end;

    [Test]
    procedure Card_SetRolledBack_Uncommitted()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CardRolledBack(false);
        Observer.Observe('r', Log.AllNotes());
        Observer.Expect('r', 'set=none|row0=|open0=Y|shown0=R1/new|err=MissingUIHandler:Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next|trg=pm tm|row=|open=N|');
        Observer.Verify();
    end;

    [Test]
    procedure List_SetRolledBack_ThenDelete()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ListRolledBack(true);
        Observer.Observe('r', Log.AllNotes());
        Observer.Expect('r', 'set=none|row0=R1=start1;|open0=Y|shown0=R1/new|err=TestWrapped:The TP CloseSave Row does not exist. Identification fields and values: Code=''R1''|trg=pm tm|row=R1=start1;|open=Y|shown=R1/new|');
        Observer.Verify();
    end;

    [Test]
    procedure Card_SetRolledBack_ThenDelete()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CardRolledBack(true);
        Observer.Observe('r', Log.AllNotes());
        Observer.Expect('r', 'set=none|row0=R1=start1;|open0=Y|shown0=R1/new|err=MissingUIHandler:Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next|trg=pm tm|row=R1=start1;|open=N|');
        Observer.Verify();
    end;
}

page 95277 "TP CloseSave Gone Doc"
{
    PageType = Document;
    SourceTable = "TP CloseSave Row";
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
            }
        }
    }

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pm');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('qc:' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('cp');
    end;
}

page 95278 "TP CloseSave Gone ListPlus"
{
    PageType = ListPlus;
    SourceTable = "TP CloseSave Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pm');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('qc:' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('cp');
    end;
}

page 95279 "TP CloseSave Gone Wksh"
{
    PageType = Worksheet;
    SourceTable = "TP CloseSave Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pm');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('qc:' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('cp');
    end;
}

page 95280 "TP CloseSave Gone Nav"
{
    PageType = NavigatePage;
    SourceTable = "TP CloseSave Row";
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
            }
        }
    }

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pm');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('qc:' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('cp');
    end;
}

page 95281 "TP CloseSave Gone Part"
{
    PageType = ListPart;
    SourceTable = "TP CloseSave Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('pm');
        exit(true);
    end;
}

page 95282 "TP CloseSave Gone Host"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            part(Lines; "TP CloseSave Gone Part") { ApplicationArea = All; }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('qc:' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Add('cp');
    end;
}
