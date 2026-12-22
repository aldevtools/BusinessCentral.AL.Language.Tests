// Claim: TestPage.Close() on ConfirmationDialog, StandardDialog, PromptDialog and API pages, when the save of the pending row fails or succeeds: what reaches the test, which triggers
// run, what is stored, whether the page stays open, and what the next Close does.
// Test name: route_pagetype_source(N normal, S SourceTableTemporary, T TableType temporary)_row(C changed, N inserted by
// the page at SetValue, I insert still pending, D deleted meanwhile)_save result(OK, DLG Error, EMPTY Error(''),
// TF TestField, EXISTS duplicate Insert)_follow-up(NONE, SET SetValue, VAL Value :=)_open mode(E edit, V view).
// Notes: err = what the close raised, trg = triggers (ti tm table insert/modify, pi pm page insert/modify, qc
// OnQueryClosePage, cp OnClosePage), then a second TestPage.Close() as err2/trg2/row2/open2.
codeunit 67232 "TP CloseSave Dialog Tests"
{
    Subtype = Test;

    var
        Route: Text;
        RowState: Text;
        Res: Text;
        Follow: Text;

    [Test]
    procedure TC_Dlg_N_C_OK_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_DlgN('TC', 'C', 'OK', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=qc:Cancel cp|row=R1=start;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Dlg_N_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_DlgN('TC', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=qc:Cancel cp|row=R1=start;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Dlg_N_N_OK_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_DlgN('TC', 'N', 'OK', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=qc:Cancel cp|row=R1=start;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Dlg_N_N_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_DlgN('TC', 'N', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=qc:Cancel cp|row=R1=start;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Api_N_C_OK_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ApiN('TC', 'C', 'OK', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=qc:OK cp|row=R1=start;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Api_N_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ApiN('TC', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=qc:OK cp|row=R1=start;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Api_N_N_OK_NONE_E()
    var
        Assert: Codeunit Assert;
    begin
        asserterror Run_ApiN('TC', 'N', 'OK', 'NONE', 'E');
        Assert.ExpectedError(
            'New method failed because Insert is not allowed. Page = TP CloseSave Api N, Id = 67146.');
    end;

    [Test]
    procedure TC_Api_N_N_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
    begin
        asserterror Run_ApiN('TC', 'N', 'DLG', 'NONE', 'E');
        Assert.ExpectedError(
            'New method failed because Insert is not allowed. Page = TP CloseSave Api N, Id = 67146.');
    end;

    [Test]
    procedure TC_Std_N_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_StdN('TC', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Refused R1|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Std_N_C_OK_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_StdN('TC', 'C', 'OK', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm qc:Cancel cp|row=R1=new;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Std_N_N_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_StdN('TC', 'N', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Refused N1|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Prompt_S_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_PromptS('TC', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Refused R1|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Prompt_S_C_OK_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_PromptS('TC', 'C', 'OK', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm qc:Cancel cp|row=R1=new;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Prompt_S_N_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_PromptS('TC', 'N', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Refused N1|trg=pm tm|row=N1=;R1=start;|open=Y|err2=none|trg2=|row2=N1=;R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Dlg_N_D_OK_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_DlgN('TC', 'D', 'OK', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=qc:Cancel cp|row=|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Api_N_D_OK_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ApiN('TC', 'D', 'OK', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=qc:OK cp|row=|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Std_N_D_OK_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_StdN('TC', 'D', 'OK', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestWrapped:The TP CloseSave Row does not exist. Identification fields and values: Code=''R1''|trg=pm tm|row=|open=Y|err2=none|trg2=|row2=|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Dlg_N_C_TF_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_DlgN('TC', 'C', 'TF', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=qc:Cancel cp|row=R1=start;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Api_N_C_TF_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ApiN('TC', 'C', 'TF', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=qc:OK cp|row=R1=start;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Dlg_S_C_OK_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_DlgS('TC', 'C', 'OK', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=qc:Cancel cp|row=R1=start;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Dlg_S_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_DlgS('TC', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=qc:Cancel cp|row=R1=start;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Dlg_S_N_OK_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_DlgS('TC', 'N', 'OK', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=qc:Cancel cp|row=R1=start;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Dlg_S_N_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_DlgS('TC', 'N', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=qc:Cancel cp|row=R1=start;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Dlg_T_C_OK_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_DlgT('TC', 'C', 'OK', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=qc:Cancel cp|row=R1=start;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Dlg_T_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_DlgT('TC', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=qc:Cancel cp|row=R1=start;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Dlg_T_N_OK_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_DlgT('TC', 'N', 'OK', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=qc:Cancel cp|row=R1=start;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Dlg_T_N_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_DlgT('TC', 'N', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=qc:Cancel cp|row=R1=start;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Api_S_C_OK_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ApiS('TC', 'C', 'OK', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=qc:OK cp|row=R1=start;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Api_S_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ApiS('TC', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=qc:OK cp|row=R1=start;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Api_S_N_OK_NONE_E()
    var
        Assert: Codeunit Assert;
    begin
        asserterror Run_ApiS('TC', 'N', 'OK', 'NONE', 'E');
        Assert.ExpectedError(
            'New method failed because Insert is not allowed. Page = TP CloseSave Api S, Id = 67147.');
    end;

    [Test]
    procedure TC_Api_S_N_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
    begin
        asserterror Run_ApiS('TC', 'N', 'DLG', 'NONE', 'E');
        Assert.ExpectedError(
            'New method failed because Insert is not allowed. Page = TP CloseSave Api S, Id = 67147.');
    end;

    [Test]
    procedure TC_Api_T_C_OK_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ApiT('TC', 'C', 'OK', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=qc:OK cp|row=R1=start;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Api_T_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ApiT('TC', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=qc:OK cp|row=R1=start;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Api_T_N_OK_NONE_E()
    var
        Assert: Codeunit Assert;
    begin
        asserterror Run_ApiT('TC', 'N', 'OK', 'NONE', 'E');
        Assert.ExpectedError(
            'New method failed because Insert is not allowed. Page = TP CloseSave Api T, Id = 67148.');
    end;

    [Test]
    procedure TC_Api_T_N_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
    begin
        asserterror Run_ApiT('TC', 'N', 'DLG', 'NONE', 'E');
        Assert.ExpectedError(
            'New method failed because Insert is not allowed. Page = TP CloseSave Api T, Id = 67148.');
    end;

    [Test]
    procedure TC_Dlg_N_C_DLG_SET_V()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_DlgN('TC', 'C', 'DLG', 'SET', 'V');
        Assert.AreEqual(
            'err=none|trg=qc:Cancel cp|row=R1=start;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Dlg_N_C_TF_SET_V()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_DlgN('TC', 'C', 'TF', 'SET', 'V');
        Assert.AreEqual(
            'err=none|trg=qc:Cancel cp|row=R1=start;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Std_N_C_DLG_SET_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_StdN('TC', 'C', 'DLG', 'SET', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Refused R1|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Std_N_C_TF_SET_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_StdN('TC', 'C', 'TF', 'SET', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Note must have a value in TP CloseSave Row: Code=R1. It cannot be zero or empty.|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=pm tm qc:Cancel cp|row2=R1=good;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Prompt_S_C_DLG_SET_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_PromptS('TC', 'C', 'DLG', 'SET', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Refused R1|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Prompt_S_C_TF_SET_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_PromptS('TC', 'C', 'TF', 'SET', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Note must have a value in TP CloseSave Row: Code=R1. It cannot be zero or empty.|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=pm tm qc:Cancel cp|row2=R1=good;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Dlg_N_I_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_DlgN('TC', 'I', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=qc:Cancel cp|row=R1=start;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Dlg_N_I_OK_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_DlgN('TC', 'I', 'OK', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=qc:Cancel cp|row=R1=start;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Std_N_I_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_StdN('TC', 'I', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Refused BAD|trg=pi ti|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Dlg_S_I_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_DlgS('TC', 'I', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=qc:Cancel cp|row=R1=start;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Dlg_T_I_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_DlgT('TC', 'I', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=qc:Cancel cp|row=R1=start;|open=N|',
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

    local procedure Edit_ApiN(var P: TestPage "TP CloseSave Api N")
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

    local procedure Act_ApiN(var P: TestPage "TP CloseSave Api N")
    begin
        case Route of
            'TC':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryRead_ApiN(var P: TestPage "TP CloseSave Api N")
    var
        V: Text;
    begin
        V := P.Name.Value();
    end;

    local procedure Leave_ApiN(var P: TestPage "TP CloseSave Api N")
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Take();
        ClearLastError();
        asserterror
        begin
            Act_ApiN(P);
            Commit();
            Error('NOERR');
        end;
        Log.Note('err=' + Log.Err());
        Log.Note('trg=' + Log.Take());
        if Route in ['MOKR', 'MTCR'] then
            exit;
        Log.Note('row=' + Log.Rows('N'));
        if not TryRead_ApiN(P) then begin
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
        if TryRead_ApiN(P) then
            Log.Note('open2=Y')
        else
            Log.Note('open2=N');
        ClearLastError();
    end;
    local procedure Run_ApiN(NewRoute: Text; NewRow: Text; NewRes: Text; NewFollow: Text; Mode: Text)
    var
        Row: Record "TP CloseSave Row";
        P: TestPage "TP CloseSave Api N";
    begin
        Initialize(NewRoute, NewRow, NewRes, NewFollow);
        if Mode = 'V' then
            P.OpenView()
        else
            P.OpenEdit();
        if NewRow in ['C', 'D'] then begin
            Row.Get('R1');
            P.GoToRecord(Row);
        end;
        Edit_ApiN(P);
        Leave_ApiN(P);
    end;

    local procedure Edit_ApiS(var P: TestPage "TP CloseSave Api S")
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

    local procedure Act_ApiS(var P: TestPage "TP CloseSave Api S")
    begin
        case Route of
            'TC':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryRead_ApiS(var P: TestPage "TP CloseSave Api S")
    var
        V: Text;
    begin
        V := P.Name.Value();
    end;

    local procedure Leave_ApiS(var P: TestPage "TP CloseSave Api S")
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Take();
        ClearLastError();
        asserterror
        begin
            Act_ApiS(P);
            Commit();
            Error('NOERR');
        end;
        Log.Note('err=' + Log.Err());
        Log.Note('trg=' + Log.Take());
        if Route in ['MOKR', 'MTCR'] then
            exit;
        Log.Note('row=' + Log.Rows('S'));
        if not TryRead_ApiS(P) then begin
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
        if TryRead_ApiS(P) then
            Log.Note('open2=Y')
        else
            Log.Note('open2=N');
        ClearLastError();
    end;
    local procedure Run_ApiS(NewRoute: Text; NewRow: Text; NewRes: Text; NewFollow: Text; Mode: Text)
    var
        P: TestPage "TP CloseSave Api S";
    begin
        Initialize(NewRoute, NewRow, NewRes, NewFollow);
        if Mode = 'V' then
            P.OpenView()
        else
            P.OpenEdit();
        Edit_ApiS(P);
        Leave_ApiS(P);
    end;

    local procedure Edit_ApiT(var P: TestPage "TP CloseSave Api T")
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

    local procedure Act_ApiT(var P: TestPage "TP CloseSave Api T")
    begin
        case Route of
            'TC':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryRead_ApiT(var P: TestPage "TP CloseSave Api T")
    var
        V: Text;
    begin
        V := P.Name.Value();
    end;

    local procedure Leave_ApiT(var P: TestPage "TP CloseSave Api T")
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Take();
        ClearLastError();
        asserterror
        begin
            Act_ApiT(P);
            Commit();
            Error('NOERR');
        end;
        Log.Note('err=' + Log.Err());
        Log.Note('trg=' + Log.Take());
        if Route in ['MOKR', 'MTCR'] then
            exit;
        Log.Note('row=' + Log.Rows('T'));
        if not TryRead_ApiT(P) then begin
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
        Log.Note('row2=' + Log.Rows('T'));
        if TryRead_ApiT(P) then
            Log.Note('open2=Y')
        else
            Log.Note('open2=N');
        ClearLastError();
    end;
    local procedure Run_ApiT(NewRoute: Text; NewRow: Text; NewRes: Text; NewFollow: Text; Mode: Text)
    var
        P: TestPage "TP CloseSave Api T";
    begin
        Initialize(NewRoute, NewRow, NewRes, NewFollow);
        if Mode = 'V' then
            P.OpenView()
        else
            P.OpenEdit();
        Edit_ApiT(P);
        Leave_ApiT(P);
    end;

    local procedure Edit_DlgN(var P: TestPage "TP CloseSave Dlg N")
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

    local procedure Act_DlgN(var P: TestPage "TP CloseSave Dlg N")
    begin
        case Route of
            'TC':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryRead_DlgN(var P: TestPage "TP CloseSave Dlg N")
    var
        V: Text;
    begin
        V := P.Name.Value();
    end;

    local procedure Leave_DlgN(var P: TestPage "TP CloseSave Dlg N")
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Take();
        ClearLastError();
        asserterror
        begin
            Act_DlgN(P);
            Commit();
            Error('NOERR');
        end;
        Log.Note('err=' + Log.Err());
        Log.Note('trg=' + Log.Take());
        if Route in ['MOKR', 'MTCR'] then
            exit;
        Log.Note('row=' + Log.Rows('N'));
        if not TryRead_DlgN(P) then begin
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
        if TryRead_DlgN(P) then
            Log.Note('open2=Y')
        else
            Log.Note('open2=N');
        ClearLastError();
    end;
    local procedure Run_DlgN(NewRoute: Text; NewRow: Text; NewRes: Text; NewFollow: Text; Mode: Text)
    var
        Row: Record "TP CloseSave Row";
        P: TestPage "TP CloseSave Dlg N";
    begin
        Initialize(NewRoute, NewRow, NewRes, NewFollow);
        if Mode = 'V' then
            P.OpenView()
        else
            P.OpenEdit();
        if NewRow in ['C', 'D'] then begin
            Row.Get('R1');
            P.GoToRecord(Row);
        end;
        Edit_DlgN(P);
        Leave_DlgN(P);
    end;

    local procedure Edit_DlgS(var P: TestPage "TP CloseSave Dlg S")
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

    local procedure Act_DlgS(var P: TestPage "TP CloseSave Dlg S")
    begin
        case Route of
            'TC':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryRead_DlgS(var P: TestPage "TP CloseSave Dlg S")
    var
        V: Text;
    begin
        V := P.Name.Value();
    end;

    local procedure Leave_DlgS(var P: TestPage "TP CloseSave Dlg S")
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Take();
        ClearLastError();
        asserterror
        begin
            Act_DlgS(P);
            Commit();
            Error('NOERR');
        end;
        Log.Note('err=' + Log.Err());
        Log.Note('trg=' + Log.Take());
        if Route in ['MOKR', 'MTCR'] then
            exit;
        Log.Note('row=' + Log.Rows('S'));
        if not TryRead_DlgS(P) then begin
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
        if TryRead_DlgS(P) then
            Log.Note('open2=Y')
        else
            Log.Note('open2=N');
        ClearLastError();
    end;
    local procedure Run_DlgS(NewRoute: Text; NewRow: Text; NewRes: Text; NewFollow: Text; Mode: Text)
    var
        P: TestPage "TP CloseSave Dlg S";
    begin
        Initialize(NewRoute, NewRow, NewRes, NewFollow);
        if Mode = 'V' then
            P.OpenView()
        else
            P.OpenEdit();
        Edit_DlgS(P);
        Leave_DlgS(P);
    end;

    local procedure Edit_DlgT(var P: TestPage "TP CloseSave Dlg T")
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

    local procedure Act_DlgT(var P: TestPage "TP CloseSave Dlg T")
    begin
        case Route of
            'TC':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryRead_DlgT(var P: TestPage "TP CloseSave Dlg T")
    var
        V: Text;
    begin
        V := P.Name.Value();
    end;

    local procedure Leave_DlgT(var P: TestPage "TP CloseSave Dlg T")
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Take();
        ClearLastError();
        asserterror
        begin
            Act_DlgT(P);
            Commit();
            Error('NOERR');
        end;
        Log.Note('err=' + Log.Err());
        Log.Note('trg=' + Log.Take());
        if Route in ['MOKR', 'MTCR'] then
            exit;
        Log.Note('row=' + Log.Rows('T'));
        if not TryRead_DlgT(P) then begin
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
        Log.Note('row2=' + Log.Rows('T'));
        if TryRead_DlgT(P) then
            Log.Note('open2=Y')
        else
            Log.Note('open2=N');
        ClearLastError();
    end;
    local procedure Run_DlgT(NewRoute: Text; NewRow: Text; NewRes: Text; NewFollow: Text; Mode: Text)
    var
        P: TestPage "TP CloseSave Dlg T";
    begin
        Initialize(NewRoute, NewRow, NewRes, NewFollow);
        if Mode = 'V' then
            P.OpenView()
        else
            P.OpenEdit();
        Edit_DlgT(P);
        Leave_DlgT(P);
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
            'TC':
                P.Close();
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
        if Mode = 'V' then
            P.OpenView()
        else
            P.OpenEdit();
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
            'TC':
                P.Close();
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
        if Mode = 'V' then
            P.OpenView()
        else
            P.OpenEdit();
        if NewRow in ['C', 'D'] then begin
            Row.Get('R1');
            P.GoToRecord(Row);
        end;
        Edit_StdN(P);
        Leave_StdN(P);
    end;
}
