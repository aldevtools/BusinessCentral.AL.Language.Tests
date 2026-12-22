// Claim: TestPage.Close() on a Card page, with and without a part, when the save of the pending row fails or succeeds: what reaches the test, which triggers
// run, what is stored, whether the page stays open, and what the next Close does.
// Test name: route_pagetype_source(N normal, S SourceTableTemporary, T TableType temporary)_row(C changed, N inserted by
// the page at SetValue, I insert still pending, D deleted meanwhile)_save result(OK, DLG Error, EMPTY Error(''),
// TF TestField, EXISTS duplicate Insert)_follow-up(NONE, SET SetValue, VAL Value :=)_open mode(E edit, V view).
// Notes: err = what the close raised, trg = triggers (ti tm table insert/modify, pi pm page insert/modify, qc
// OnQueryClosePage, cp OnClosePage), then a second TestPage.Close() as err2/trg2/row2/open2.
codeunit 67230 "TP CloseSave Card Tests"
{
    Subtype = Test;

    var
        Route: Text;
        RowState: Text;
        Res: Text;
        Follow: Text;

    [Test]
    procedure TC_Card_N_C_OK_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('TC', 'C', 'OK', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm qc:OK cp|row=R1=new;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Card_N_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('TC', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Refused R1|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Card_N_N_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('TC', 'N', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Refused N1|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Card_N_D_OK_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('TC', 'D', 'OK', 'NONE', 'E');
        Assert.AreEqual(
            'err=MissingUIHandler:Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next|trg=pm tm|row=|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Card_N_C_TF_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('TC', 'C', 'TF', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Note must have a value in TP CloseSave Row: Code=R1. It cannot be zero or empty.|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=pm tm|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Card_N_C_EXISTS_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('TC', 'C', 'EXISTS', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestWrapped:The record in table TP CloseSave Other already exists. Identification fields and values: Code=''X''|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Card_N_C_EMPTY_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('TC', 'C', 'EMPTY', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm|row=R1=start;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Card_N_N_EMPTY_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('TC', 'N', 'EMPTY', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm|row=N1=;R1=start;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Card_S_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardS('TC', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Refused R1|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Card_S_N_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardS('TC', 'N', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Refused N1|trg=pm tm|row=N1=;R1=start;|open=Y|err2=none|trg2=|row2=N1=;R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Card_T_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardT('TC', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Refused R1|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Card_T_N_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardT('TC', 'N', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Refused N1|trg=pm tm|row=N1=;R1=start;|open=Y|err2=none|trg2=|row2=N1=;R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Card_N_C_DLG_SET_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('TC', 'C', 'DLG', 'SET', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Refused R1|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Card_N_C_DLG_VAL_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('TC', 'C', 'DLG', 'VAL', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Refused R1|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Card_N_N_DLG_SET_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('TC', 'N', 'DLG', 'SET', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Refused N1|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Card_N_N_DLG_VAL_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('TC', 'N', 'DLG', 'VAL', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Refused N1|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Card_N_C_TF_SET_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('TC', 'C', 'TF', 'SET', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Note must have a value in TP CloseSave Row: Code=R1. It cannot be zero or empty.|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=pm tm qc:OK cp|row2=R1=good;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Card_N_C_TF_VAL_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('TC', 'C', 'TF', 'VAL', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Note must have a value in TP CloseSave Row: Code=R1. It cannot be zero or empty.|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=pm tm qc:OK cp|row2=R1=good;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Card_N_N_TF_SET_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('TC', 'N', 'TF', 'SET', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Note must have a value in TP CloseSave Row: Code=N1. It cannot be zero or empty.|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=MissingUIHandler:Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next|trg2=pm tm|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Card_N_C_DLG_SET_V()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('TC', 'C', 'DLG', 'SET', 'V');
        Assert.AreEqual(
            'err=TestWrapped:Refused R1|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Card_N_C_TF_SET_V()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('TC', 'C', 'TF', 'SET', 'V');
        Assert.AreEqual(
            'err=TestWrapped:Note must have a value in TP CloseSave Row: Code=R1. It cannot be zero or empty.|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=pm tm qc:OK cp|row2=R1=good;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Card_N_N_DLG_NONE_V()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('TC', 'N', 'DLG', 'NONE', 'V');
        Assert.AreEqual(
            'err=TestWrapped:Refused N1|trg=pi ti|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Card_N_N_DLG_SET_V()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('TC', 'N', 'DLG', 'SET', 'V');
        Assert.AreEqual(
            'err=TestWrapped:Refused N1|trg=pi ti|row=R1=start;|open=Y|fix=none |err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_PartShown_N_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_PartShownN('TC', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Refused R1|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_PartShown_N_N_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_PartShownN('TC', 'N', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Refused N1|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_PartShown_N_C_DLG_SET_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_PartShownN('TC', 'C', 'DLG', 'SET', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Refused R1|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_PartHidden_N_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_PartHiddenN('TC', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Refused R1|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_PartHidden_N_N_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_PartHiddenN('TC', 'N', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Refused N1|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_PartHidden_N_C_DLG_SET_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_PartHiddenN('TC', 'C', 'DLG', 'SET', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Refused R1|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Card_N_I_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('TC', 'I', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Refused BAD|trg=pi ti|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Card_N_I_OK_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('TC', 'I', 'OK', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pi ti qc:OK cp|row=N1=;R1=start;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Card_N_I_TF_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('TC', 'I', 'TF', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Note must have a value in TP CloseSave Row: Code=BAD. It cannot be zero or empty.|trg=pi ti|row=R1=start;|open=Y|err2=none|trg2=pi ti|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Card_N_I_EMPTY_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('TC', 'I', 'EMPTY', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pi ti|row=R1=start;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Card_S_I_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardS('TC', 'I', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Refused BAD|trg=pi ti|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Card_T_I_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardT('TC', 'I', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Refused BAD|trg=pi ti|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Card_N_I_DLG_SET_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('TC', 'I', 'DLG', 'SET', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Refused BAD|trg=pi ti|row=R1=start;|open=Y|fix=none |err2=none|trg2=pi ti qc:OK cp|row2=GOOD=;R1=start;|open2=N|',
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

    local procedure Edit_CardN(var P: TestPage "TP CloseSave Card N")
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

    local procedure Act_CardN(var P: TestPage "TP CloseSave Card N")
    begin
        case Route of
            'TC':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryRead_CardN(var P: TestPage "TP CloseSave Card N")
    var
        V: Text;
    begin
        V := P.Name.Value();
    end;

    local procedure Leave_CardN(var P: TestPage "TP CloseSave Card N")
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Take();
        ClearLastError();
        asserterror
        begin
            Act_CardN(P);
            Commit();
            Error('NOERR');
        end;
        Log.Note('err=' + Log.Err());
        Log.Note('trg=' + Log.Take());
        if Route in ['MOKR', 'MTCR'] then
            exit;
        Log.Note('row=' + Log.Rows('N'));
        if not TryRead_CardN(P) then begin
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
        if TryRead_CardN(P) then
            Log.Note('open2=Y')
        else
            Log.Note('open2=N');
        ClearLastError();
    end;
    local procedure Run_CardN(NewRoute: Text; NewRow: Text; NewRes: Text; NewFollow: Text; Mode: Text)
    var
        Row: Record "TP CloseSave Row";
        P: TestPage "TP CloseSave Card N";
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
        Edit_CardN(P);
        Leave_CardN(P);
    end;

    local procedure Edit_CardS(var P: TestPage "TP CloseSave Card S")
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

    local procedure Act_CardS(var P: TestPage "TP CloseSave Card S")
    begin
        case Route of
            'TC':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryRead_CardS(var P: TestPage "TP CloseSave Card S")
    var
        V: Text;
    begin
        V := P.Name.Value();
    end;

    local procedure Leave_CardS(var P: TestPage "TP CloseSave Card S")
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Take();
        ClearLastError();
        asserterror
        begin
            Act_CardS(P);
            Commit();
            Error('NOERR');
        end;
        Log.Note('err=' + Log.Err());
        Log.Note('trg=' + Log.Take());
        if Route in ['MOKR', 'MTCR'] then
            exit;
        Log.Note('row=' + Log.Rows('S'));
        if not TryRead_CardS(P) then begin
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
        if TryRead_CardS(P) then
            Log.Note('open2=Y')
        else
            Log.Note('open2=N');
        ClearLastError();
    end;
    local procedure Run_CardS(NewRoute: Text; NewRow: Text; NewRes: Text; NewFollow: Text; Mode: Text)
    var
        P: TestPage "TP CloseSave Card S";
    begin
        Initialize(NewRoute, NewRow, NewRes, NewFollow);
        if Mode = 'V' then
            P.OpenView()
        else
            P.OpenEdit();
        Edit_CardS(P);
        Leave_CardS(P);
    end;

    local procedure Edit_CardT(var P: TestPage "TP CloseSave Card T")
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

    local procedure Act_CardT(var P: TestPage "TP CloseSave Card T")
    begin
        case Route of
            'TC':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryRead_CardT(var P: TestPage "TP CloseSave Card T")
    var
        V: Text;
    begin
        V := P.Name.Value();
    end;

    local procedure Leave_CardT(var P: TestPage "TP CloseSave Card T")
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Take();
        ClearLastError();
        asserterror
        begin
            Act_CardT(P);
            Commit();
            Error('NOERR');
        end;
        Log.Note('err=' + Log.Err());
        Log.Note('trg=' + Log.Take());
        if Route in ['MOKR', 'MTCR'] then
            exit;
        Log.Note('row=' + Log.Rows('T'));
        if not TryRead_CardT(P) then begin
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
        if TryRead_CardT(P) then
            Log.Note('open2=Y')
        else
            Log.Note('open2=N');
        ClearLastError();
    end;
    local procedure Run_CardT(NewRoute: Text; NewRow: Text; NewRes: Text; NewFollow: Text; Mode: Text)
    var
        P: TestPage "TP CloseSave Card T";
    begin
        Initialize(NewRoute, NewRow, NewRes, NewFollow);
        if Mode = 'V' then
            P.OpenView()
        else
            P.OpenEdit();
        Edit_CardT(P);
        Leave_CardT(P);
    end;

    local procedure Edit_PartHiddenN(var P: TestPage "TP CloseSave PartHidden N")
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

    local procedure Act_PartHiddenN(var P: TestPage "TP CloseSave PartHidden N")
    begin
        case Route of
            'TC':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryRead_PartHiddenN(var P: TestPage "TP CloseSave PartHidden N")
    var
        V: Text;
    begin
        V := P.Name.Value();
    end;

    local procedure Leave_PartHiddenN(var P: TestPage "TP CloseSave PartHidden N")
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Take();
        ClearLastError();
        asserterror
        begin
            Act_PartHiddenN(P);
            Commit();
            Error('NOERR');
        end;
        Log.Note('err=' + Log.Err());
        Log.Note('trg=' + Log.Take());
        if Route in ['MOKR', 'MTCR'] then
            exit;
        Log.Note('row=' + Log.Rows('N'));
        if not TryRead_PartHiddenN(P) then begin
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
        if TryRead_PartHiddenN(P) then
            Log.Note('open2=Y')
        else
            Log.Note('open2=N');
        ClearLastError();
    end;
    local procedure Run_PartHiddenN(NewRoute: Text; NewRow: Text; NewRes: Text; NewFollow: Text; Mode: Text)
    var
        Row: Record "TP CloseSave Row";
        P: TestPage "TP CloseSave PartHidden N";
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
        Edit_PartHiddenN(P);
        Leave_PartHiddenN(P);
    end;

    local procedure Edit_PartShownN(var P: TestPage "TP CloseSave PartShown N")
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

    local procedure Act_PartShownN(var P: TestPage "TP CloseSave PartShown N")
    begin
        case Route of
            'TC':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryRead_PartShownN(var P: TestPage "TP CloseSave PartShown N")
    var
        V: Text;
    begin
        V := P.Name.Value();
    end;

    local procedure Leave_PartShownN(var P: TestPage "TP CloseSave PartShown N")
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Take();
        ClearLastError();
        asserterror
        begin
            Act_PartShownN(P);
            Commit();
            Error('NOERR');
        end;
        Log.Note('err=' + Log.Err());
        Log.Note('trg=' + Log.Take());
        if Route in ['MOKR', 'MTCR'] then
            exit;
        Log.Note('row=' + Log.Rows('N'));
        if not TryRead_PartShownN(P) then begin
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
        if TryRead_PartShownN(P) then
            Log.Note('open2=Y')
        else
            Log.Note('open2=N');
        ClearLastError();
    end;
    local procedure Run_PartShownN(NewRoute: Text; NewRow: Text; NewRes: Text; NewFollow: Text; Mode: Text)
    var
        Row: Record "TP CloseSave Row";
        P: TestPage "TP CloseSave PartShown N";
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
        Edit_PartShownN(P);
        Leave_PartShownN(P);
    end;
}
