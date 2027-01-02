// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-close-method
// Claim: closing a page opened with OpenView, with or without the Edit action, when the save of the pending row fails or succeeds.
// Test name: route_pagetype_source(N normal, S SourceTableTemporary)_row(C changed, N inserted by the page at
// SetValue, I insert still pending)_save result(OK, DLG Error, EMPTY Error(''), TF TestField)_follow-up(NONE,
// SET SetValue, VAL Value :=)_open mode(E OpenEdit, V OpenView, VE OpenView then the Edit action,
// VV OpenView then the View action, VEV OpenView then the Edit and the View action).
// Notes: err = what the close raised, trg = triggers (ti tm table insert/modify, pi pm page insert/modify, qc
// OnQueryClosePage, cp OnClosePage), then a second TestPage.Close() as err2/trg2/row2/open2.
// Rows named N in mode V or VE also note prow = the table after New() and before the close.
codeunit 67236 "TP CloseSave OpenMode Tests"
{
    Subtype = Test;

    var
        Route: Text;
        RowState: Text;
        Res: Text;
        Follow: Text;

    [Test]
    procedure OK_Card_N_C_DLG_NONE_V()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('OK', 'C', 'DLG', 'NONE', 'V');
        Assert.AreEqual(
            'err=none|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_Card_N_C_DLG_SET_V()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('OK', 'C', 'DLG', 'SET', 'V');
        Assert.AreEqual(
            'err=none|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_Card_N_C_TF_NONE_V()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('OK', 'C', 'TF', 'NONE', 'V');
        Assert.AreEqual(
            'err=none|trg=pm tm pm tm|row=R1=start;|open=Y|err2=none|trg2=pm tm|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_Card_N_C_TF_SET_V()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('OK', 'C', 'TF', 'SET', 'V');
        Assert.AreEqual(
            'err=none|trg=pm tm pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=pm tm qc:OK cp|row2=R1=good;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_Card_N_C_DLG_NONE_VE()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('OK', 'C', 'DLG', 'NONE', 'VE');
        Assert.AreEqual(
            'err=none|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_Card_N_C_DLG_SET_VE()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('OK', 'C', 'DLG', 'SET', 'VE');
        Assert.AreEqual(
            'err=none|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_Card_N_C_TF_NONE_VE()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('OK', 'C', 'TF', 'NONE', 'VE');
        Assert.AreEqual(
            'err=none|trg=pm tm pm tm|row=R1=start;|open=Y|err2=none|trg2=pm tm|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_Card_N_C_TF_SET_VE()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('OK', 'C', 'TF', 'SET', 'VE');
        Assert.AreEqual(
            'err=none|trg=pm tm pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=pm tm qc:OK cp|row2=R1=good;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_List_N_C_DLG_NONE_V()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('OK', 'C', 'DLG', 'NONE', 'V');
        Assert.AreEqual(
            'err=none|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_List_N_C_DLG_SET_V()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('OK', 'C', 'DLG', 'SET', 'V');
        Assert.AreEqual(
            'err=none|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_List_N_C_TF_NONE_V()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('OK', 'C', 'TF', 'NONE', 'V');
        Assert.AreEqual(
            'err=none|trg=pm tm pm tm|row=R1=start;|open=Y|err2=none|trg2=pm tm|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_List_N_C_TF_SET_V()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('OK', 'C', 'TF', 'SET', 'V');
        Assert.AreEqual(
            'err=none|trg=pm tm pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=pm tm qc:OK cp|row2=R1=good;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_List_N_C_DLG_NONE_VE()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('OK', 'C', 'DLG', 'NONE', 'VE');
        Assert.AreEqual(
            'err=none|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_List_N_C_DLG_SET_VE()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('OK', 'C', 'DLG', 'SET', 'VE');
        Assert.AreEqual(
            'err=none|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_List_N_C_TF_NONE_VE()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('OK', 'C', 'TF', 'NONE', 'VE');
        Assert.AreEqual(
            'err=none|trg=pm tm pm tm|row=R1=start;|open=Y|err2=none|trg2=pm tm|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_List_N_C_TF_SET_VE()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('OK', 'C', 'TF', 'SET', 'VE');
        Assert.AreEqual(
            'err=none|trg=pm tm pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=pm tm qc:OK cp|row2=R1=good;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_None_N_C_DLG_NONE_V()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_NoneN('OK', 'C', 'DLG', 'NONE', 'V');
        Assert.AreEqual(
            'err=none|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_None_N_C_DLG_SET_V()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_NoneN('OK', 'C', 'DLG', 'SET', 'V');
        Assert.AreEqual(
            'err=none|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_None_N_C_TF_NONE_V()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_NoneN('OK', 'C', 'TF', 'NONE', 'V');
        Assert.AreEqual(
            'err=none|trg=pm tm pm tm|row=R1=start;|open=Y|err2=none|trg2=pm tm|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_None_N_C_TF_SET_V()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_NoneN('OK', 'C', 'TF', 'SET', 'V');
        Assert.AreEqual(
            'err=none|trg=pm tm pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=pm tm qc:OK cp|row2=R1=good;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_None_N_C_DLG_NONE_VE()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_NoneN('OK', 'C', 'DLG', 'NONE', 'VE');
        Assert.AreEqual(
            'err=none|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_None_N_C_DLG_SET_VE()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_NoneN('OK', 'C', 'DLG', 'SET', 'VE');
        Assert.AreEqual(
            'err=none|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_None_N_C_TF_NONE_VE()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_NoneN('OK', 'C', 'TF', 'NONE', 'VE');
        Assert.AreEqual(
            'err=none|trg=pm tm pm tm|row=R1=start;|open=Y|err2=none|trg2=pm tm|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_None_N_C_TF_SET_VE()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_NoneN('OK', 'C', 'TF', 'SET', 'VE');
        Assert.AreEqual(
            'err=none|trg=pm tm pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=pm tm qc:OK cp|row2=R1=good;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_Std_N_C_DLG_NONE_V()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_StdN('OK', 'C', 'DLG', 'NONE', 'V');
        Assert.AreEqual(
            'err=none|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_Std_N_C_DLG_SET_V()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_StdN('OK', 'C', 'DLG', 'SET', 'V');
        Assert.AreEqual(
            'err=none|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_Std_N_C_TF_NONE_V()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_StdN('OK', 'C', 'TF', 'NONE', 'V');
        Assert.AreEqual(
            'err=none|trg=pm tm pm tm|row=R1=start;|open=Y|err2=none|trg2=pm tm|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_Std_N_C_TF_SET_V()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_StdN('OK', 'C', 'TF', 'SET', 'V');
        Assert.AreEqual(
            'err=none|trg=pm tm pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=pm tm qc:Cancel cp|row2=R1=good;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_Card_N_I_DLG_NONE_V()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('OK', 'I', 'DLG', 'NONE', 'V');
        Assert.AreEqual(
            'err=none|trg=pi ti|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_Card_N_I_DLG_SET_V()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('OK', 'I', 'DLG', 'SET', 'V');
        Assert.AreEqual(
            'err=none|trg=pi ti|row=R1=start;|open=Y|fix=none |err2=none|trg2=pi ti qc:OK cp|row2=GOOD=;R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_Card_N_I_TF_NONE_V()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('OK', 'I', 'TF', 'NONE', 'V');
        Assert.AreEqual(
            'err=none|trg=pi ti pi ti|row=R1=start;|open=Y|err2=none|trg2=pi ti|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_Card_N_I_TF_SET_V()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('OK', 'I', 'TF', 'SET', 'V');
        Assert.AreEqual(
            'err=none|trg=pi ti pi ti|row=R1=start;|open=Y|fix=none |err2=none|trg2=pi ti qc:OK cp|row2=GOOD=;R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_List_N_I_DLG_NONE_V()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('OK', 'I', 'DLG', 'NONE', 'V');
        Assert.AreEqual(
            'err=none|trg=pi ti|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_List_N_I_DLG_SET_V()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('OK', 'I', 'DLG', 'SET', 'V');
        Assert.AreEqual(
            'err=none|trg=pi ti|row=R1=start;|open=Y|fix=none |err2=none|trg2=pi ti qc:OK cp|row2=GOOD=;R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_List_N_I_TF_NONE_V()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('OK', 'I', 'TF', 'NONE', 'V');
        Assert.AreEqual(
            'err=none|trg=pi ti pi ti|row=R1=start;|open=Y|err2=none|trg2=pi ti|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_List_N_I_TF_SET_V()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('OK', 'I', 'TF', 'SET', 'V');
        Assert.AreEqual(
            'err=none|trg=pi ti pi ti|row=R1=start;|open=Y|fix=none |err2=none|trg2=pi ti qc:OK cp|row2=GOOD=;R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_Card_N_C_EMPTY_NONE_V()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('OK', 'C', 'EMPTY', 'NONE', 'V');
        Assert.AreEqual(
            'err=none|trg=pm tm pm tm|row=R1=start;|open=Y|err2=none|trg2=pm tm|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure CANCEL_Std_N_C_DLG_NONE_V()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_StdN('CANCEL', 'C', 'DLG', 'NONE', 'V');
        Assert.AreEqual(
            'err=none|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure CANCEL_Std_N_C_TF_NONE_V()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_StdN('CANCEL', 'C', 'TF', 'NONE', 'V');
        Assert.AreEqual(
            'err=none|trg=pm tm pm tm|row=R1=start;|open=Y|err2=none|trg2=pm tm|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_Card_N_C_EMPTY_NONE_VE()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('OK', 'C', 'EMPTY', 'NONE', 'VE');
        Assert.AreEqual(
            'err=none|trg=pm tm pm tm|row=R1=start;|open=Y|err2=none|trg2=pm tm|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Card_N_N_OK_NONE_V()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('TC', 'N', 'OK', 'NONE', 'V');
        Assert.AreEqual(
            'prow=R1=start;|err=none|trg=pi ti qc:OK cp|row=N1=new;R1=start;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Card_N_N_TF_NONE_V()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('TC', 'N', 'TF', 'NONE', 'V');
        Assert.AreEqual(
            'prow=R1=start;|err=TestWrapped:Note must have a value in TP CloseSave Row: Code=N1. It cannot be zero or empty.|trg=pi ti|row=R1=start;|open=Y|err2=none|trg2=pi ti|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Card_N_N_TF_SET_V()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('TC', 'N', 'TF', 'SET', 'V');
        Assert.AreEqual(
            'prow=R1=start;|err=TestWrapped:Note must have a value in TP CloseSave Row: Code=N1. It cannot be zero or empty.|trg=pi ti|row=R1=start;|open=Y|fix=none |err2=none|trg2=pi ti qc:OK cp|row2=N1=good;R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_Card_N_N_OK_NONE_V()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('OK', 'N', 'OK', 'NONE', 'V');
        Assert.AreEqual(
            'prow=R1=start;|err=none|trg=pi ti qc:OK cp|row=N1=new;R1=start;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_Card_N_N_DLG_NONE_V()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('OK', 'N', 'DLG', 'NONE', 'V');
        Assert.AreEqual(
            'prow=R1=start;|err=none|trg=pi ti|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Card_N_N_OK_NONE_VE()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('TC', 'N', 'OK', 'NONE', 'VE');
        Assert.AreEqual(
            'prow=N1=;R1=start;|err=none|trg=pm tm qc:OK cp|row=N1=new;R1=start;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Card_N_N_DLG_NONE_VE()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('TC', 'N', 'DLG', 'NONE', 'VE');
        Assert.AreEqual(
            'prow=N1=;R1=start;|err=TestWrapped:Refused N1|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Card_N_N_DLG_SET_VE()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('TC', 'N', 'DLG', 'SET', 'VE');
        Assert.AreEqual(
            'prow=N1=;R1=start;|err=TestWrapped:Refused N1|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Card_N_N_TF_NONE_VE()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('TC', 'N', 'TF', 'NONE', 'VE');
        Assert.AreEqual(
            'prow=N1=;R1=start;|err=TestWrapped:Note must have a value in TP CloseSave Row: Code=N1. It cannot be zero or empty.|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=pm tm|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Card_N_N_TF_SET_VE()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('TC', 'N', 'TF', 'SET', 'VE');
        Assert.AreEqual(
            'prow=N1=;R1=start;|err=TestWrapped:Note must have a value in TP CloseSave Row: Code=N1. It cannot be zero or empty.|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=MissingUIHandler:Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next|trg2=pm tm|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_Card_N_N_OK_NONE_VE()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('OK', 'N', 'OK', 'NONE', 'VE');
        Assert.AreEqual(
            'prow=N1=;R1=start;|err=none|trg=pm tm qc:OK cp|row=N1=new;R1=start;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_Card_N_N_DLG_NONE_VE()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('OK', 'N', 'DLG', 'NONE', 'VE');
        Assert.AreEqual(
            'prow=N1=;R1=start;|err=none|trg=pm tm|row=N1=;R1=start;|open=Y|err2=none|trg2=|row2=N1=;R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Card_N_I_DLG_SET_VE()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('TC', 'I', 'DLG', 'SET', 'VE');
        Assert.AreEqual(
            'err=TestWrapped:Refused BAD|trg=pi ti|row=R1=start;|open=Y|fix=none |err2=none|trg2=pi ti qc:OK cp|row2=GOOD=;R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_List_N_N_OK_NONE_V()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('TC', 'N', 'OK', 'NONE', 'V');
        Assert.AreEqual(
            'prow=R1=start;|err=none|trg=pi ti qc:OK cp|row=N1=new;R1=start;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_List_N_N_TF_NONE_V()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('TC', 'N', 'TF', 'NONE', 'V');
        Assert.AreEqual(
            'prow=R1=start;|err=TestWrapped:Note must have a value in TP CloseSave Row: Code=N1. It cannot be zero or empty.|trg=pi ti|row=R1=start;|open=Y|err2=none|trg2=pi ti|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_List_N_N_TF_SET_V()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('TC', 'N', 'TF', 'SET', 'V');
        Assert.AreEqual(
            'prow=R1=start;|err=TestWrapped:Note must have a value in TP CloseSave Row: Code=N1. It cannot be zero or empty.|trg=pi ti|row=R1=start;|open=Y|fix=none |err2=none|trg2=pi ti qc:OK cp|row2=N1=good;R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_List_N_N_OK_NONE_V()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('OK', 'N', 'OK', 'NONE', 'V');
        Assert.AreEqual(
            'prow=R1=start;|err=none|trg=pi ti qc:OK cp|row=N1=new;R1=start;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_List_N_N_DLG_NONE_V()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('OK', 'N', 'DLG', 'NONE', 'V');
        Assert.AreEqual(
            'prow=R1=start;|err=none|trg=pi ti|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_List_N_N_OK_NONE_VE()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('TC', 'N', 'OK', 'NONE', 'VE');
        Assert.AreEqual(
            'prow=N1=;R1=start;|err=none|trg=pm tm qc:OK cp|row=N1=new;R1=start;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_List_N_N_DLG_NONE_VE()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('TC', 'N', 'DLG', 'NONE', 'VE');
        Assert.AreEqual(
            'prow=N1=;R1=start;|err=TestWrapped:Refused N1|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_List_N_N_DLG_SET_VE()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('TC', 'N', 'DLG', 'SET', 'VE');
        Assert.AreEqual(
            'prow=N1=;R1=start;|err=TestWrapped:Refused N1|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_List_N_N_TF_NONE_VE()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('TC', 'N', 'TF', 'NONE', 'VE');
        Assert.AreEqual(
            'prow=N1=;R1=start;|err=TestWrapped:Note must have a value in TP CloseSave Row: Code=N1. It cannot be zero or empty.|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=pm tm|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_List_N_N_TF_SET_VE()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('TC', 'N', 'TF', 'SET', 'VE');
        Assert.AreEqual(
            'prow=N1=;R1=start;|err=TestWrapped:Note must have a value in TP CloseSave Row: Code=N1. It cannot be zero or empty.|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=TestWrapped:The TP CloseSave Row does not exist. Identification fields and values: Code=''N1''|trg2=pm tm|row2=R1=start;|open2=Y|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_List_N_N_OK_NONE_VE()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('OK', 'N', 'OK', 'NONE', 'VE');
        Assert.AreEqual(
            'prow=N1=;R1=start;|err=none|trg=pm tm qc:OK cp|row=N1=new;R1=start;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_List_N_N_DLG_NONE_VE()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('OK', 'N', 'DLG', 'NONE', 'VE');
        Assert.AreEqual(
            'prow=N1=;R1=start;|err=none|trg=pm tm|row=N1=;R1=start;|open=Y|err2=none|trg2=|row2=N1=;R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_List_N_I_DLG_SET_VE()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('TC', 'I', 'DLG', 'SET', 'VE');
        Assert.AreEqual(
            'err=TestWrapped:Refused BAD|trg=pi ti|row=R1=start;|open=Y|fix=none |err2=none|trg2=pi ti qc:OK cp|row2=GOOD=;R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_List_N_C_DLG_NONE_VE()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('TC', 'C', 'DLG', 'NONE', 'VE');
        Assert.AreEqual(
            'err=TestWrapped:Refused R1|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_List_N_C_DLG_SET_VE()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('TC', 'C', 'DLG', 'SET', 'VE');
        Assert.AreEqual(
            'err=TestWrapped:Refused R1|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_List_N_C_TF_NONE_VE()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('TC', 'C', 'TF', 'NONE', 'VE');
        Assert.AreEqual(
            'err=TestWrapped:Note must have a value in TP CloseSave Row: Code=R1. It cannot be zero or empty.|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=pm tm|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_List_N_C_TF_SET_VE()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('TC', 'C', 'TF', 'SET', 'VE');
        Assert.AreEqual(
            'err=TestWrapped:Note must have a value in TP CloseSave Row: Code=R1. It cannot be zero or empty.|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=pm tm qc:OK cp|row2=R1=good;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_List_N_C_OK_NONE_VE()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('TC', 'C', 'OK', 'NONE', 'VE');
        Assert.AreEqual(
            'err=none|trg=pm tm qc:OK cp|row=R1=new;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_None_N_C_DLG_NONE_VE()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_NoneN('TC', 'C', 'DLG', 'NONE', 'VE');
        Assert.AreEqual(
            'err=TestWrapped:Refused R1|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_None_N_C_DLG_SET_VE()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_NoneN('TC', 'C', 'DLG', 'SET', 'VE');
        Assert.AreEqual(
            'err=TestWrapped:Refused R1|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_None_N_C_TF_NONE_VE()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_NoneN('TC', 'C', 'TF', 'NONE', 'VE');
        Assert.AreEqual(
            'err=TestWrapped:Note must have a value in TP CloseSave Row: Code=R1. It cannot be zero or empty.|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=pm tm|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_None_N_C_TF_SET_VE()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_NoneN('TC', 'C', 'TF', 'SET', 'VE');
        Assert.AreEqual(
            'err=TestWrapped:Note must have a value in TP CloseSave Row: Code=R1. It cannot be zero or empty.|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=pm tm qc:OK cp|row2=R1=good;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_None_N_C_OK_NONE_VE()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_NoneN('TC', 'C', 'OK', 'NONE', 'VE');
        Assert.AreEqual(
            'err=none|trg=pm tm qc:OK cp|row=R1=new;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Card_N_N_OK_NONE_VV()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('TC', 'N', 'OK', 'NONE', 'VV');
        Assert.AreEqual(
            'prow=R1=start;|err=none|trg=pi ti qc:OK cp|row=N1=new;R1=start;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Card_N_N_DLG_NONE_VV()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('TC', 'N', 'DLG', 'NONE', 'VV');
        Assert.AreEqual(
            'prow=R1=start;|err=TestWrapped:Refused N1|trg=pi ti|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Card_N_N_OK_NONE_VEV()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('TC', 'N', 'OK', 'NONE', 'VEV');
        Assert.AreEqual(
            'prow=R1=start;|err=none|trg=pi ti qc:OK cp|row=N1=new;R1=start;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure TC_Card_N_N_DLG_NONE_VEV()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('TC', 'N', 'DLG', 'NONE', 'VEV');
        Assert.AreEqual(
            'prow=R1=start;|err=TestWrapped:Refused N1|trg=pi ti|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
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
            'OK':
                P.OK().Invoke();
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
        Log: Codeunit "TP CloseSave Log";
    begin
        Initialize(NewRoute, NewRow, NewRes, NewFollow);
        if Mode = 'E' then
            P.OpenEdit()
        else
            P.OpenView();
        if Mode in ['VE', 'VEV'] then
            P.Edit().Invoke();
        if Mode in ['VV', 'VEV'] then
            P.View().Invoke();
        if NewRow in ['C', 'D'] then begin
            Row.Get('R1');
            P.GoToRecord(Row);
        end;
        Edit_CardN(P);
        // The table after New() and before the close: BC may already have inserted the row.
        if (NewRow = 'N') and (Mode <> 'E') then
            Log.Note('prow=' + Log.Rows('N'));
        Leave_CardN(P);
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
            'OK':
                P.OK().Invoke();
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
        Log: Codeunit "TP CloseSave Log";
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
        Edit_ListN(P);
        // The table after New() and before the close: BC may already have inserted the row.
        if (NewRow = 'N') and (Mode <> 'E') then
            Log.Note('prow=' + Log.Rows('N'));
        Leave_ListN(P);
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
            'OK':
                P.OK().Invoke();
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
