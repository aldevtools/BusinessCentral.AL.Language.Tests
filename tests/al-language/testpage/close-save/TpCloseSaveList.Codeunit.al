// Claim: TestPage.Close() on a List page and on a page with no PageType, when the save of the pending row fails or succeeds: what reaches the test, which triggers
// run, what is stored, whether the page stays open, and what the next Close does.
// Test name: route_pagetype_source(N normal, S SourceTableTemporary, T TableType temporary)_row(C changed, N inserted by
// the page at SetValue, I insert still pending, D deleted meanwhile)_save result(OK, DLG Error, EMPTY Error(''),
// TF TestField, EXISTS duplicate Insert)_follow-up(NONE, SET SetValue, VAL Value :=)_open mode(E edit, V view).
// Notes: err = what the close raised, trg = triggers (ti tm table insert/modify, pi pm page insert/modify, qc
// OnQueryClosePage, cp OnClosePage), then a second TestPage.Close() as err2/trg2/row2/open2.
codeunit 67231 "TP CloseSave List Tests"
{
    Subtype = Test;

    var
        Route: Text;
        RowState: Text;
        Res: Text;
        Follow: Text;

    [Test]
    procedure TC_List_N_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('TC', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Refused R1|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_List_N_C_OK_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('TC', 'C', 'OK', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm qc:OK cp|row=R1=new;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_List_N_N_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('TC', 'N', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Refused N1|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_None_N_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_NoneN('TC', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Refused R1|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_None_N_N_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_NoneN('TC', 'N', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Refused N1|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_List_N_D_OK_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('TC', 'D', 'OK', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestWrapped:The TP CloseSave Row does not exist. Identification fields and values: Code=''R1''|trg=pm tm|row=|open=Y|err2=none|trg2=|row2=|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_None_N_D_OK_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_NoneN('TC', 'D', 'OK', 'NONE', 'E');
        Assert.AreEqual(
            'err=MissingUIHandler:Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next|trg=pm tm|row=|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_List_S_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListS('TC', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Refused R1|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_List_S_N_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListS('TC', 'N', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Refused N1|trg=pm tm|row=N1=;R1=start;|open=Y|err2=none|trg2=|row2=N1=;R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_List_T_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListT('TC', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Refused R1|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_List_T_N_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListT('TC', 'N', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Refused N1|trg=pm tm|row=N1=;R1=start;|open=Y|err2=none|trg2=|row2=N1=;R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_List_N_C_DLG_SET_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('TC', 'C', 'DLG', 'SET', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Refused R1|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_List_N_C_DLG_VAL_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('TC', 'C', 'DLG', 'VAL', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Refused R1|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_List_N_N_DLG_SET_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('TC', 'N', 'DLG', 'SET', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Refused N1|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_List_N_N_DLG_VAL_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('TC', 'N', 'DLG', 'VAL', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Refused N1|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_List_N_C_TF_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('TC', 'C', 'TF', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Note must have a value in TP CloseSave Row: Code=R1. It cannot be zero or empty.|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=pm tm|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_List_N_C_TF_SET_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('TC', 'C', 'TF', 'SET', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Note must have a value in TP CloseSave Row: Code=R1. It cannot be zero or empty.|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=pm tm qc:OK cp|row2=R1=good;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_List_N_C_TF_VAL_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('TC', 'C', 'TF', 'VAL', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Note must have a value in TP CloseSave Row: Code=R1. It cannot be zero or empty.|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=pm tm qc:OK cp|row2=R1=good;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_List_N_C_EXISTS_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('TC', 'C', 'EXISTS', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestWrapped:The record in table TP CloseSave Other already exists. Identification fields and values: Code=''X''|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_List_N_C_EXISTS_SET_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('TC', 'C', 'EXISTS', 'SET', 'E');
        Assert.AreEqual(
            'err=TestWrapped:The record in table TP CloseSave Other already exists. Identification fields and values: Code=''X''|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_List_N_N_TF_SET_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('TC', 'N', 'TF', 'SET', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Note must have a value in TP CloseSave Row: Code=N1. It cannot be zero or empty.|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=TestWrapped:The TP CloseSave Row does not exist. Identification fields and values: Code=''N1''|trg2=pm tm|row2=R1=start;|open2=Y|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_List_N_N_TF_VAL_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('TC', 'N', 'TF', 'VAL', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Note must have a value in TP CloseSave Row: Code=N1. It cannot be zero or empty.|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=TestWrapped:The TP CloseSave Row does not exist. Identification fields and values: Code=''N1''|trg2=pm tm|row2=R1=start;|open2=Y|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_List_N_C_EMPTY_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('TC', 'C', 'EMPTY', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm|row=R1=start;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_List_N_C_EMPTY_SET_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('TC', 'C', 'EMPTY', 'SET', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm|row=R1=start;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_List_N_C_EMPTY_VAL_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('TC', 'C', 'EMPTY', 'VAL', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm|row=R1=start;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_List_N_N_EMPTY_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('TC', 'N', 'EMPTY', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm|row=N1=;R1=start;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_List_N_N_EMPTY_SET_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('TC', 'N', 'EMPTY', 'SET', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm|row=N1=;R1=start;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_List_N_N_EMPTY_VAL_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('TC', 'N', 'EMPTY', 'VAL', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm|row=N1=;R1=start;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_List_N_C_DLG_SET_V()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('TC', 'C', 'DLG', 'SET', 'V');
        Assert.AreEqual(
            'err=TestWrapped:Refused R1|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_List_N_C_TF_SET_V()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('TC', 'C', 'TF', 'SET', 'V');
        Assert.AreEqual(
            'err=TestWrapped:Note must have a value in TP CloseSave Row: Code=R1. It cannot be zero or empty.|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=pm tm qc:OK cp|row2=R1=good;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_None_N_C_DLG_SET_V()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_NoneN('TC', 'C', 'DLG', 'SET', 'V');
        Assert.AreEqual(
            'err=TestWrapped:Refused R1|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_List_N_N_DLG_NONE_V()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('TC', 'N', 'DLG', 'NONE', 'V');
        Assert.AreEqual(
            'err=TestWrapped:Refused N1|trg=pi ti|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_List_N_N_DLG_SET_V()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('TC', 'N', 'DLG', 'SET', 'V');
        Assert.AreEqual(
            'err=TestWrapped:Refused N1|trg=pi ti|row=R1=start;|open=Y|fix=none |err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_None_N_C_DLG_SET_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_NoneN('TC', 'C', 'DLG', 'SET', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Refused R1|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_List_N_I_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('TC', 'I', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Refused BAD|trg=pi ti|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_None_N_I_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_NoneN('TC', 'I', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Refused BAD|trg=pi ti|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_List_S_I_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListS('TC', 'I', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Refused BAD|trg=pi ti|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_List_T_I_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListT('TC', 'I', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Refused BAD|trg=pi ti|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_List_N_I_DLG_SET_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('TC', 'I', 'DLG', 'SET', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Refused BAD|trg=pi ti|row=R1=start;|open=Y|fix=none |err2=none|trg2=pi ti qc:OK cp|row2=GOOD=;R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_List_N_I_DLG_VAL_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('TC', 'I', 'DLG', 'VAL', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Refused BAD|trg=pi ti|row=R1=start;|open=Y|fix=none |err2=none|trg2=pi ti qc:OK cp|row2=GOOD=;R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_List_N_I_TF_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('TC', 'I', 'TF', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Note must have a value in TP CloseSave Row: Code=BAD. It cannot be zero or empty.|trg=pi ti|row=R1=start;|open=Y|err2=none|trg2=pi ti|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_List_N_I_TF_SET_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('TC', 'I', 'TF', 'SET', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Note must have a value in TP CloseSave Row: Code=BAD. It cannot be zero or empty.|trg=pi ti|row=R1=start;|open=Y|fix=none |err2=none|trg2=pi ti qc:OK cp|row2=GOOD=;R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_List_N_I_TF_VAL_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('TC', 'I', 'TF', 'VAL', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Note must have a value in TP CloseSave Row: Code=BAD. It cannot be zero or empty.|trg=pi ti|row=R1=start;|open=Y|fix=none |err2=none|trg2=pi ti qc:OK cp|row2=GOOD=;R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_List_N_I_EMPTY_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('TC', 'I', 'EMPTY', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pi ti|row=R1=start;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_List_N_I_EMPTY_SET_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('TC', 'I', 'EMPTY', 'SET', 'E');
        Assert.AreEqual(
            'err=none|trg=pi ti|row=R1=start;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_List_N_I_EMPTY_VAL_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('TC', 'I', 'EMPTY', 'VAL', 'E');
        Assert.AreEqual(
            'err=none|trg=pi ti|row=R1=start;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_List_N_I_DLG_SET_V()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('TC', 'I', 'DLG', 'SET', 'V');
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

    local procedure Edit_ListN(var P: TestPage "TP CloseSave List N")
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

    local procedure Act_ListN(var P: TestPage "TP CloseSave List N")
    begin
        case Route of
            'TC':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryRead_ListN(var P: TestPage "TP CloseSave List N")
    var
        V: Text;
    begin
        V := P.Name.Value();
    end;

    local procedure Leave_ListN(var P: TestPage "TP CloseSave List N")
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Take();
        ClearLastError();
        asserterror
        begin
            Act_ListN(P);
            Commit();
            Error('NOERR');
        end;
        Log.Note('err=' + Log.Err());
        Log.Note('trg=' + Log.Take());
        if Route in ['MOKR', 'MTCR'] then
            exit;
        Log.Note('row=' + Log.Rows('N'));
        if not TryRead_ListN(P) then begin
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
        if TryRead_ListN(P) then
            Log.Note('open2=Y')
        else
            Log.Note('open2=N');
        ClearLastError();
    end;
    local procedure Run_ListN(NewRoute: Text; NewRow: Text; NewRes: Text; NewFollow: Text; Mode: Text)
    var
        Row: Record "TP CloseSave Row";
        P: TestPage "TP CloseSave List N";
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
        Edit_ListN(P);
        Leave_ListN(P);
    end;

    local procedure Edit_ListS(var P: TestPage "TP CloseSave List S")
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

    local procedure Act_ListS(var P: TestPage "TP CloseSave List S")
    begin
        case Route of
            'TC':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryRead_ListS(var P: TestPage "TP CloseSave List S")
    var
        V: Text;
    begin
        V := P.Name.Value();
    end;

    local procedure Leave_ListS(var P: TestPage "TP CloseSave List S")
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Take();
        ClearLastError();
        asserterror
        begin
            Act_ListS(P);
            Commit();
            Error('NOERR');
        end;
        Log.Note('err=' + Log.Err());
        Log.Note('trg=' + Log.Take());
        if Route in ['MOKR', 'MTCR'] then
            exit;
        Log.Note('row=' + Log.Rows('S'));
        if not TryRead_ListS(P) then begin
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
        if TryRead_ListS(P) then
            Log.Note('open2=Y')
        else
            Log.Note('open2=N');
        ClearLastError();
    end;
    local procedure Run_ListS(NewRoute: Text; NewRow: Text; NewRes: Text; NewFollow: Text; Mode: Text)
    var
        P: TestPage "TP CloseSave List S";
    begin
        Initialize(NewRoute, NewRow, NewRes, NewFollow);
        if Mode = 'V' then
            P.OpenView()
        else
            P.OpenEdit();
        Edit_ListS(P);
        Leave_ListS(P);
    end;

    local procedure Edit_ListT(var P: TestPage "TP CloseSave List T")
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

    local procedure Act_ListT(var P: TestPage "TP CloseSave List T")
    begin
        case Route of
            'TC':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryRead_ListT(var P: TestPage "TP CloseSave List T")
    var
        V: Text;
    begin
        V := P.Name.Value();
    end;

    local procedure Leave_ListT(var P: TestPage "TP CloseSave List T")
    var
        Log: Codeunit "TP CloseSave Log";
    begin
        Log.Take();
        ClearLastError();
        asserterror
        begin
            Act_ListT(P);
            Commit();
            Error('NOERR');
        end;
        Log.Note('err=' + Log.Err());
        Log.Note('trg=' + Log.Take());
        if Route in ['MOKR', 'MTCR'] then
            exit;
        Log.Note('row=' + Log.Rows('T'));
        if not TryRead_ListT(P) then begin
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
        if TryRead_ListT(P) then
            Log.Note('open2=Y')
        else
            Log.Note('open2=N');
        ClearLastError();
    end;
    local procedure Run_ListT(NewRoute: Text; NewRow: Text; NewRes: Text; NewFollow: Text; Mode: Text)
    var
        P: TestPage "TP CloseSave List T";
    begin
        Initialize(NewRoute, NewRow, NewRes, NewFollow);
        if Mode = 'V' then
            P.OpenView()
        else
            P.OpenEdit();
        Edit_ListT(P);
        Leave_ListT(P);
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
            'TC':
                P.Close();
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
        if Mode = 'V' then
            P.OpenView()
        else
            P.OpenEdit();
        if NewRow in ['C', 'D'] then begin
            Row.Get('R1');
            P.GoToRecord(Row);
        end;
        Edit_NoneN(P);
        Leave_NoneN(P);
    end;
}
