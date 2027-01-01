// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-close-method
// Claim: closing a page opened with OpenEdit when the save fails: HeadlinePart and ConfigurationDialog at TestPage.Close(), Cancel on StandardDialog and PromptDialog, and a correction after a failed OK.
// Test name: route_pagetype_source(N normal, S SourceTableTemporary)_row(C changed, N inserted by the page at
// SetValue, I insert still pending)_save result(OK, DLG Error, EMPTY Error(''), TF TestField)_follow-up(NONE,
// SET SetValue, VAL Value :=)_open mode(E OpenEdit, V OpenView, VE OpenView then the Edit action).
// Notes: err = what the close raised, trg = triggers (ti tm table insert/modify, pi pm page insert/modify, qc
// OnQueryClosePage, cp OnClosePage), then a second TestPage.Close() as err2/trg2/row2/open2.
codeunit 67235 "TP CloseSave Correct Tests"
{
    Subtype = Test;

    var
        Route: Text;
        RowState: Text;
        Res: Text;
        Follow: Text;

    [Test]
    procedure TC_Headline_N_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_HeadlineN('TC', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Refused R1|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Headline_N_C_DLG_SET_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_HeadlineN('TC', 'C', 'DLG', 'SET', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Refused R1|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Headline_N_C_DLG_VAL_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_HeadlineN('TC', 'C', 'DLG', 'VAL', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Refused R1|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Headline_N_C_TF_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_HeadlineN('TC', 'C', 'TF', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Note must have a value in TP CloseSave Row: Code=R1. It cannot be zero or empty.|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=pm tm|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Headline_N_C_TF_SET_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_HeadlineN('TC', 'C', 'TF', 'SET', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Note must have a value in TP CloseSave Row: Code=R1. It cannot be zero or empty.|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=pm tm qc:OK cp|row2=R1=good;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Headline_N_C_TF_VAL_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_HeadlineN('TC', 'C', 'TF', 'VAL', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Note must have a value in TP CloseSave Row: Code=R1. It cannot be zero or empty.|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=pm tm qc:OK cp|row2=R1=good;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_ConfigDlg_N_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ConfigDlgN('TC', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Refused R1|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_ConfigDlg_N_C_DLG_SET_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ConfigDlgN('TC', 'C', 'DLG', 'SET', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Refused R1|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_ConfigDlg_N_C_DLG_VAL_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ConfigDlgN('TC', 'C', 'DLG', 'VAL', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Refused R1|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_ConfigDlg_N_C_TF_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ConfigDlgN('TC', 'C', 'TF', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Note must have a value in TP CloseSave Row: Code=R1. It cannot be zero or empty.|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=pm tm|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_ConfigDlg_N_C_TF_SET_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ConfigDlgN('TC', 'C', 'TF', 'SET', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Note must have a value in TP CloseSave Row: Code=R1. It cannot be zero or empty.|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=pm tm qc:Cancel cp|row2=R1=good;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_ConfigDlg_N_C_TF_VAL_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ConfigDlgN('TC', 'C', 'TF', 'VAL', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Note must have a value in TP CloseSave Row: Code=R1. It cannot be zero or empty.|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=pm tm qc:Cancel cp|row2=R1=good;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure CANCEL_Prompt_S_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_PromptS('CANCEL', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure CANCEL_Prompt_S_C_DLG_SET_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_PromptS('CANCEL', 'C', 'DLG', 'SET', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure CANCEL_Std_N_C_DLG_SET_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_StdN('CANCEL', 'C', 'DLG', 'SET', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_Prompt_S_C_DLG_SET_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_PromptS('OK', 'C', 'DLG', 'SET', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_None_N_C_DLG_SET_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_NoneN('OK', 'C', 'DLG', 'SET', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure CANCEL_Prompt_S_C_TF_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_PromptS('CANCEL', 'C', 'TF', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm pm tm|row=R1=start;|open=Y|err2=none|trg2=pm tm|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure CANCEL_Std_N_C_TF_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_StdN('CANCEL', 'C', 'TF', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm pm tm|row=R1=start;|open=Y|err2=none|trg2=pm tm|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure CANCEL_Prompt_S_C_TF_SET_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_PromptS('CANCEL', 'C', 'TF', 'SET', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=pm tm qc:Cancel cp|row2=R1=good;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure CANCEL_Std_N_C_TF_SET_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_StdN('CANCEL', 'C', 'TF', 'SET', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=pm tm qc:Cancel cp|row2=R1=good;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_Prompt_S_C_TF_SET_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_PromptS('OK', 'C', 'TF', 'SET', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=pm tm qc:Cancel cp|row2=R1=good;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_None_N_C_TF_SET_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_NoneN('OK', 'C', 'TF', 'SET', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=pm tm qc:OK cp|row2=R1=good;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    local procedure Initialize(NewRoute: Text; NewRow: Text; NewRes: Text; NewFollow: Text)
    var
        Row: Record "TP CloseSave Row";
        Other: Record "TP CloseSave Other";
        Log: Codeunit "TP CloseSave Log";
    begin
        Route := NewRoute;
        RowState := NewRow;
        Res := NewRes;
        Follow := NewFollow;
        Row.DeleteAll();
        Row."Code" := 'R1';
        Row.Name := 'start';
        Row.Insert(false);
        Other.DeleteAll();
        Other."Code" := 'X';
        Other.Insert();
        Commit();
        if NewRes = 'OK' then
            Log.Reset('')
        else
            Log.Reset(NewRes);
    end;

    local procedure Edit_ConfigDlgN(var P: TestPage "TP CloseSave ConfigDlg N")
    var
        Row: Record "TP CloseSave Row";
        NewName: Text;
    begin
        if Res = 'OK' then
            NewName := 'new'
        else
            NewName := 'BAD';
        case RowState of
            'I':
                begin
                    P.New();
                    if Res = 'OK' then
                        P."Code".SetValue('N1')
                    else
                        P."Code".SetValue('BAD');
                end;
            'N':
                begin
                    P.New();
                    P."Code".SetValue('N1');
                    P.Name.SetValue(NewName);
                end;
            else
                P.Name.SetValue(NewName);
        end;
        if RowState = 'D' then begin
            Row.Get('R1');
            Row.Delete(false);
            Commit();
        end;
    end;

    local procedure Act_ConfigDlgN(var P: TestPage "TP CloseSave ConfigDlg N")
    begin
        case Route of
            'TC':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryRead_ConfigDlgN(var P: TestPage "TP CloseSave ConfigDlg N")
    var
        V: Text;
    begin
        V := P.Name.Value();
    end;

    local procedure Leave_ConfigDlgN(var P: TestPage "TP CloseSave ConfigDlg N")
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Take();
        ClearLastError();
        asserterror
        begin
            Act_ConfigDlgN(P);
            Commit();
            Error('NOERR');
        end;
        Log.Note('err=' + Log.Err());
        Log.Note('trg=' + Log.Take());
        if Route in ['MOKR', 'MTCR'] then
            exit;
        Log.Note('row=' + Log.Rows('N'));
        if not TryRead_ConfigDlgN(P) then begin
            Log.Note('open=N');
            ClearLastError();
            exit;
        end;
        Log.Note('open=Y');
        if ((Res <> 'OK') or (RowState = 'D')) and (Follow <> 'NONE') then begin
            asserterror
            begin
                case true of
                    (RowState = 'I') and (Follow = 'SET'):
                        P."Code".SetValue('GOOD');
                    (RowState = 'I') and (Follow = 'VAL'):
                        P."Code".Value := 'GOOD';
                    Follow = 'SET':
                        P.Name.SetValue('good');
                    Follow = 'VAL':
                        P.Name.Value := 'good';
                end;
                Commit();
                Error('NOERR');
            end;
            Log.Note('fix=' + Log.Err() + ' ' + Log.Take());
        end;
        asserterror
        begin
            P.Close();
            Commit();
            Error('NOERR');
        end;
        Log.Note('err2=' + Log.Err());
        Log.Note('trg2=' + Log.Take());
        Log.Note('row2=' + Log.Rows('N'));
        if TryRead_ConfigDlgN(P) then
            Log.Note('open2=Y')
        else
            Log.Note('open2=N');
        ClearLastError();
    end;
    local procedure Run_ConfigDlgN(NewRoute: Text; NewRow: Text; NewRes: Text; NewFollow: Text; Mode: Text)
    var
        Row: Record "TP CloseSave Row";
        P: TestPage "TP CloseSave ConfigDlg N";
    begin
        Initialize(NewRoute, NewRow, NewRes, NewFollow);
        if Mode = 'E' then
            P.OpenEdit()
        else
            P.OpenView();
        if Mode = 'VE' then
            P.Edit().Invoke();
        if NewRow in ['C', 'D'] then begin
            Row.Get('R1');
            P.GoToRecord(Row);
        end;
        Edit_ConfigDlgN(P);
        Leave_ConfigDlgN(P);
    end;

    local procedure Edit_HeadlineN(var P: TestPage "TP CloseSave Headline N")
    var
        Row: Record "TP CloseSave Row";
        NewName: Text;
    begin
        if Res = 'OK' then
            NewName := 'new'
        else
            NewName := 'BAD';
        case RowState of
            'I':
                begin
                    P.New();
                    if Res = 'OK' then
                        P."Code".SetValue('N1')
                    else
                        P."Code".SetValue('BAD');
                end;
            'N':
                begin
                    P.New();
                    P."Code".SetValue('N1');
                    P.Name.SetValue(NewName);
                end;
            else
                P.Name.SetValue(NewName);
        end;
        if RowState = 'D' then begin
            Row.Get('R1');
            Row.Delete(false);
            Commit();
        end;
    end;

    local procedure Act_HeadlineN(var P: TestPage "TP CloseSave Headline N")
    begin
        case Route of
            'TC':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryRead_HeadlineN(var P: TestPage "TP CloseSave Headline N")
    var
        V: Text;
    begin
        V := P.Name.Value();
    end;

    local procedure Leave_HeadlineN(var P: TestPage "TP CloseSave Headline N")
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Take();
        ClearLastError();
        asserterror
        begin
            Act_HeadlineN(P);
            Commit();
            Error('NOERR');
        end;
        Log.Note('err=' + Log.Err());
        Log.Note('trg=' + Log.Take());
        if Route in ['MOKR', 'MTCR'] then
            exit;
        Log.Note('row=' + Log.Rows('N'));
        if not TryRead_HeadlineN(P) then begin
            Log.Note('open=N');
            ClearLastError();
            exit;
        end;
        Log.Note('open=Y');
        if ((Res <> 'OK') or (RowState = 'D')) and (Follow <> 'NONE') then begin
            asserterror
            begin
                case true of
                    (RowState = 'I') and (Follow = 'SET'):
                        P."Code".SetValue('GOOD');
                    (RowState = 'I') and (Follow = 'VAL'):
                        P."Code".Value := 'GOOD';
                    Follow = 'SET':
                        P.Name.SetValue('good');
                    Follow = 'VAL':
                        P.Name.Value := 'good';
                end;
                Commit();
                Error('NOERR');
            end;
            Log.Note('fix=' + Log.Err() + ' ' + Log.Take());
        end;
        asserterror
        begin
            P.Close();
            Commit();
            Error('NOERR');
        end;
        Log.Note('err2=' + Log.Err());
        Log.Note('trg2=' + Log.Take());
        Log.Note('row2=' + Log.Rows('N'));
        if TryRead_HeadlineN(P) then
            Log.Note('open2=Y')
        else
            Log.Note('open2=N');
        ClearLastError();
    end;
    local procedure Run_HeadlineN(NewRoute: Text; NewRow: Text; NewRes: Text; NewFollow: Text; Mode: Text)
    var
        Row: Record "TP CloseSave Row";
        P: TestPage "TP CloseSave Headline N";
    begin
        Initialize(NewRoute, NewRow, NewRes, NewFollow);
        if Mode = 'E' then
            P.OpenEdit()
        else
            P.OpenView();
        if Mode = 'VE' then
            P.Edit().Invoke();
        if NewRow in ['C', 'D'] then begin
            Row.Get('R1');
            P.GoToRecord(Row);
        end;
        Edit_HeadlineN(P);
        Leave_HeadlineN(P);
    end;

    local procedure Edit_NoneN(var P: TestPage "TP CloseSave None N")
    var
        Row: Record "TP CloseSave Row";
        NewName: Text;
    begin
        if Res = 'OK' then
            NewName := 'new'
        else
            NewName := 'BAD';
        case RowState of
            'I':
                begin
                    P.New();
                    if Res = 'OK' then
                        P."Code".SetValue('N1')
                    else
                        P."Code".SetValue('BAD');
                end;
            'N':
                begin
                    P.New();
                    P."Code".SetValue('N1');
                    P.Name.SetValue(NewName);
                end;
            else
                P.Name.SetValue(NewName);
        end;
        if RowState = 'D' then begin
            Row.Get('R1');
            Row.Delete(false);
            Commit();
        end;
    end;

    local procedure Act_NoneN(var P: TestPage "TP CloseSave None N")
    begin
        case Route of
            'OK':
                P.OK().Invoke();
        end;
    end;

    [TryFunction]
    local procedure TryRead_NoneN(var P: TestPage "TP CloseSave None N")
    var
        V: Text;
    begin
        V := P.Name.Value();
    end;

    local procedure Leave_NoneN(var P: TestPage "TP CloseSave None N")
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Take();
        ClearLastError();
        asserterror
        begin
            Act_NoneN(P);
            Commit();
            Error('NOERR');
        end;
        Log.Note('err=' + Log.Err());
        Log.Note('trg=' + Log.Take());
        if Route in ['MOKR', 'MTCR'] then
            exit;
        Log.Note('row=' + Log.Rows('N'));
        if not TryRead_NoneN(P) then begin
            Log.Note('open=N');
            ClearLastError();
            exit;
        end;
        Log.Note('open=Y');
        if ((Res <> 'OK') or (RowState = 'D')) and (Follow <> 'NONE') then begin
            asserterror
            begin
                case true of
                    (RowState = 'I') and (Follow = 'SET'):
                        P."Code".SetValue('GOOD');
                    (RowState = 'I') and (Follow = 'VAL'):
                        P."Code".Value := 'GOOD';
                    Follow = 'SET':
                        P.Name.SetValue('good');
                    Follow = 'VAL':
                        P.Name.Value := 'good';
                end;
                Commit();
                Error('NOERR');
            end;
            Log.Note('fix=' + Log.Err() + ' ' + Log.Take());
        end;
        asserterror
        begin
            P.Close();
            Commit();
            Error('NOERR');
        end;
        Log.Note('err2=' + Log.Err());
        Log.Note('trg2=' + Log.Take());
        Log.Note('row2=' + Log.Rows('N'));
        if TryRead_NoneN(P) then
            Log.Note('open2=Y')
        else
            Log.Note('open2=N');
        ClearLastError();
    end;
    local procedure Run_NoneN(NewRoute: Text; NewRow: Text; NewRes: Text; NewFollow: Text; Mode: Text)
    var
        Row: Record "TP CloseSave Row";
        P: TestPage "TP CloseSave None N";
    begin
        Initialize(NewRoute, NewRow, NewRes, NewFollow);
        if Mode = 'E' then
            P.OpenEdit()
        else
            P.OpenView();
        if Mode = 'VE' then
            P.Edit().Invoke();
        if NewRow in ['C', 'D'] then begin
            Row.Get('R1');
            P.GoToRecord(Row);
        end;
        Edit_NoneN(P);
        Leave_NoneN(P);
    end;

    local procedure Edit_PromptS(var P: TestPage "TP CloseSave Prompt S")
    var
        Row: Record "TP CloseSave Row";
        NewName: Text;
    begin
        if Res = 'OK' then
            NewName := 'new'
        else
            NewName := 'BAD';
        case RowState of
            'I':
                begin
                    P.New();
                    if Res = 'OK' then
                        P."Code".SetValue('N1')
                    else
                        P."Code".SetValue('BAD');
                end;
            'N':
                begin
                    P.New();
                    P."Code".SetValue('N1');
                    P.Name.SetValue(NewName);
                end;
            else
                P.Name.SetValue(NewName);
        end;
        if RowState = 'D' then begin
            Row.Get('R1');
            Row.Delete(false);
            Commit();
        end;
    end;

    local procedure Act_PromptS(var P: TestPage "TP CloseSave Prompt S")
    begin
        case Route of
            'OK':
                P.OK().Invoke();
            'CANCEL':
                P.Cancel().Invoke();
        end;
    end;

    [TryFunction]
    local procedure TryRead_PromptS(var P: TestPage "TP CloseSave Prompt S")
    var
        V: Text;
    begin
        V := P.Name.Value();
    end;

    local procedure Leave_PromptS(var P: TestPage "TP CloseSave Prompt S")
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Take();
        ClearLastError();
        asserterror
        begin
            Act_PromptS(P);
            Commit();
            Error('NOERR');
        end;
        Log.Note('err=' + Log.Err());
        Log.Note('trg=' + Log.Take());
        if Route in ['MOKR', 'MTCR'] then
            exit;
        Log.Note('row=' + Log.Rows('S'));
        if not TryRead_PromptS(P) then begin
            Log.Note('open=N');
            ClearLastError();
            exit;
        end;
        Log.Note('open=Y');
        if ((Res <> 'OK') or (RowState = 'D')) and (Follow <> 'NONE') then begin
            asserterror
            begin
                case true of
                    (RowState = 'I') and (Follow = 'SET'):
                        P."Code".SetValue('GOOD');
                    (RowState = 'I') and (Follow = 'VAL'):
                        P."Code".Value := 'GOOD';
                    Follow = 'SET':
                        P.Name.SetValue('good');
                    Follow = 'VAL':
                        P.Name.Value := 'good';
                end;
                Commit();
                Error('NOERR');
            end;
            Log.Note('fix=' + Log.Err() + ' ' + Log.Take());
        end;
        asserterror
        begin
            P.Close();
            Commit();
            Error('NOERR');
        end;
        Log.Note('err2=' + Log.Err());
        Log.Note('trg2=' + Log.Take());
        Log.Note('row2=' + Log.Rows('S'));
        if TryRead_PromptS(P) then
            Log.Note('open2=Y')
        else
            Log.Note('open2=N');
        ClearLastError();
    end;
    local procedure Run_PromptS(NewRoute: Text; NewRow: Text; NewRes: Text; NewFollow: Text; Mode: Text)
    var
        P: TestPage "TP CloseSave Prompt S";
    begin
        Initialize(NewRoute, NewRow, NewRes, NewFollow);
        if Mode = 'E' then
            P.OpenEdit()
        else
            P.OpenView();
        if Mode = 'VE' then
            P.Edit().Invoke();
        Edit_PromptS(P);
        Leave_PromptS(P);
    end;

    local procedure Edit_StdN(var P: TestPage "TP CloseSave Std N")
    var
        Row: Record "TP CloseSave Row";
        NewName: Text;
    begin
        if Res = 'OK' then
            NewName := 'new'
        else
            NewName := 'BAD';
        case RowState of
            'I':
                begin
                    P.New();
                    if Res = 'OK' then
                        P."Code".SetValue('N1')
                    else
                        P."Code".SetValue('BAD');
                end;
            'N':
                begin
                    P.New();
                    P."Code".SetValue('N1');
                    P.Name.SetValue(NewName);
                end;
            else
                P.Name.SetValue(NewName);
        end;
        if RowState = 'D' then begin
            Row.Get('R1');
            Row.Delete(false);
            Commit();
        end;
    end;

    local procedure Act_StdN(var P: TestPage "TP CloseSave Std N")
    begin
        case Route of
            'CANCEL':
                P.Cancel().Invoke();
        end;
    end;

    [TryFunction]
    local procedure TryRead_StdN(var P: TestPage "TP CloseSave Std N")
    var
        V: Text;
    begin
        V := P.Name.Value();
    end;

    local procedure Leave_StdN(var P: TestPage "TP CloseSave Std N")
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Take();
        ClearLastError();
        asserterror
        begin
            Act_StdN(P);
            Commit();
            Error('NOERR');
        end;
        Log.Note('err=' + Log.Err());
        Log.Note('trg=' + Log.Take());
        if Route in ['MOKR', 'MTCR'] then
            exit;
        Log.Note('row=' + Log.Rows('N'));
        if not TryRead_StdN(P) then begin
            Log.Note('open=N');
            ClearLastError();
            exit;
        end;
        Log.Note('open=Y');
        if ((Res <> 'OK') or (RowState = 'D')) and (Follow <> 'NONE') then begin
            asserterror
            begin
                case true of
                    (RowState = 'I') and (Follow = 'SET'):
                        P."Code".SetValue('GOOD');
                    (RowState = 'I') and (Follow = 'VAL'):
                        P."Code".Value := 'GOOD';
                    Follow = 'SET':
                        P.Name.SetValue('good');
                    Follow = 'VAL':
                        P.Name.Value := 'good';
                end;
                Commit();
                Error('NOERR');
            end;
            Log.Note('fix=' + Log.Err() + ' ' + Log.Take());
        end;
        asserterror
        begin
            P.Close();
            Commit();
            Error('NOERR');
        end;
        Log.Note('err2=' + Log.Err());
        Log.Note('trg2=' + Log.Take());
        Log.Note('row2=' + Log.Rows('N'));
        if TryRead_StdN(P) then
            Log.Note('open2=Y')
        else
            Log.Note('open2=N');
        ClearLastError();
    end;
    local procedure Run_StdN(NewRoute: Text; NewRow: Text; NewRes: Text; NewFollow: Text; Mode: Text)
    var
        Row: Record "TP CloseSave Row";
        P: TestPage "TP CloseSave Std N";
    begin
        Initialize(NewRoute, NewRow, NewRes, NewFollow);
        if Mode = 'E' then
            P.OpenEdit()
        else
            P.OpenView();
        if Mode = 'VE' then
            P.Edit().Invoke();
        if NewRow in ['C', 'D'] then begin
            Row.Get('R1');
            P.GoToRecord(Row);
        end;
        Edit_StdN(P);
        Leave_StdN(P);
    end;
}
