// Claim: OK, Yes, No, Cancel and a CurrPage.Close() action, when the save of the pending row fails or succeeds: what reaches the test, which triggers
// run, what is stored, whether the page stays open, and what the next Close does.
// Test name: route_pagetype_source(N normal, S SourceTableTemporary, T TableType temporary)_row(C changed, N inserted by
// the page at SetValue, I insert still pending, D deleted meanwhile)_save result(OK, DLG Error, EMPTY Error(''),
// TF TestField, EXISTS duplicate Insert)_follow-up(NONE, SET SetValue, VAL Value :=)_open mode(E edit, V view).
// Notes: err = what the close raised, trg = triggers (ti tm table insert/modify, pi pm page insert/modify, qc
// OnQueryClosePage, cp OnClosePage), then a second TestPage.Close() as err2/trg2/row2/open2.
codeunit 67233 "TP CloseSave Action Tests"
{
    Subtype = Test;

    var
        Route: Text;
        RowState: Text;
        Res: Text;
        Follow: Text;

    [Test]
    procedure OK_Card_N_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('OK', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_Card_N_N_OK_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('OK', 'N', 'OK', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm qc:OK cp|row=N1=new;R1=start;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_Card_N_N_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('OK', 'N', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm|row=N1=;R1=start;|open=Y|err2=none|trg2=|row2=N1=;R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_Dlg_N_C_OK_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_DlgN('OK', 'C', 'OK', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestActionNotFound:The built-in action = OK is not found on the page.|trg=|row=R1=start;|open=Y|err2=none|trg2=qc:Cancel cp|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_Dlg_N_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_DlgN('OK', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestActionNotFound:The built-in action = OK is not found on the page.|trg=|row=R1=start;|open=Y|err2=none|trg2=qc:Cancel cp|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_Dlg_N_N_OK_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_DlgN('OK', 'N', 'OK', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestActionNotFound:The built-in action = OK is not found on the page.|trg=|row=R1=start;|open=Y|err2=none|trg2=qc:Cancel cp|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_Dlg_N_N_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_DlgN('OK', 'N', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestActionNotFound:The built-in action = OK is not found on the page.|trg=|row=R1=start;|open=Y|err2=none|trg2=qc:Cancel cp|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_Api_N_C_OK_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ApiN('OK', 'C', 'OK', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=qc:OK cp|row=R1=start;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_Api_N_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ApiN('OK', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=qc:OK cp|row=R1=start;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_Api_N_N_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
    begin
        asserterror Run_ApiN('OK', 'N', 'DLG', 'NONE', 'E');
        Assert.ExpectedError(
            'New method failed because Insert is not allowed. Page = TP CloseSave Api N, Id = 67146.');
    end;

    [Test]
    procedure YES_Card_N_C_OK_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('YES', 'C', 'OK', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestActionNotFound:The built-in action = Yes is not found on the page.|trg=|row=R1=start;|open=Y|err2=none|trg2=pm tm qc:OK cp|row2=R1=new;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure YES_Card_N_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('YES', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestActionNotFound:The built-in action = Yes is not found on the page.|trg=|row=R1=start;|open=Y|err2=TestWrapped:Refused R1|trg2=pm tm|row2=R1=start;|open2=Y|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure YES_Dlg_N_C_OK_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_DlgN('YES', 'C', 'OK', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm qc:Yes cp|row=R1=new;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure YES_Dlg_N_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_DlgN('YES', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=qc:Cancel cp|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure YES_Api_N_C_OK_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ApiN('YES', 'C', 'OK', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestActionNotFound:The built-in action = Yes is not found on the page.|trg=|row=R1=start;|open=Y|err2=none|trg2=qc:OK cp|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure YES_Api_N_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ApiN('YES', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestActionNotFound:The built-in action = Yes is not found on the page.|trg=|row=R1=start;|open=Y|err2=none|trg2=qc:OK cp|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure CANCEL_Card_N_C_OK_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('CANCEL', 'C', 'OK', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestActionNotFound:The built-in action = Cancel is not found on the page.|trg=|row=R1=start;|open=Y|err2=none|trg2=pm tm qc:OK cp|row2=R1=new;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure CANCEL_Card_N_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('CANCEL', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestActionNotFound:The built-in action = Cancel is not found on the page.|trg=|row=R1=start;|open=Y|err2=TestWrapped:Refused R1|trg2=pm tm|row2=R1=start;|open2=Y|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure CANCEL_Dlg_N_C_OK_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_DlgN('CANCEL', 'C', 'OK', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestActionNotFound:The built-in action = Cancel is not found on the page.|trg=|row=R1=start;|open=Y|err2=none|trg2=qc:Cancel cp|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure CANCEL_Dlg_N_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_DlgN('CANCEL', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestActionNotFound:The built-in action = Cancel is not found on the page.|trg=|row=R1=start;|open=Y|err2=none|trg2=qc:Cancel cp|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure CANCEL_Api_N_C_OK_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ApiN('CANCEL', 'C', 'OK', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestActionNotFound:The built-in action = Cancel is not found on the page.|trg=|row=R1=start;|open=Y|err2=none|trg2=qc:OK cp|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure CANCEL_Api_N_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ApiN('CANCEL', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestActionNotFound:The built-in action = Cancel is not found on the page.|trg=|row=R1=start;|open=Y|err2=none|trg2=qc:OK cp|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure NO_Card_N_C_OK_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('NO', 'C', 'OK', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestActionNotFound:The built-in action = No is not found on the page.|trg=|row=R1=start;|open=Y|err2=none|trg2=pm tm qc:OK cp|row2=R1=new;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure NO_Card_N_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('NO', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestActionNotFound:The built-in action = No is not found on the page.|trg=|row=R1=start;|open=Y|err2=TestWrapped:Refused R1|trg2=pm tm|row2=R1=start;|open2=Y|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure NO_Dlg_N_C_OK_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_DlgN('NO', 'C', 'OK', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm qc:No cp|row=R1=new;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure NO_Dlg_N_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_DlgN('NO', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm qc:No cp|row=R1=start;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure NO_Api_N_C_OK_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ApiN('NO', 'C', 'OK', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestActionNotFound:The built-in action = No is not found on the page.|trg=|row=R1=start;|open=Y|err2=none|trg2=qc:OK cp|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure NO_Api_N_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ApiN('NO', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestActionNotFound:The built-in action = No is not found on the page.|trg=|row=R1=start;|open=Y|err2=none|trg2=qc:OK cp|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure ACT_Card_N_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('ACT', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure ACT_Card_N_N_OK_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('ACT', 'N', 'OK', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm qc:OK cp|row=N1=new;R1=start;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure ACT_Card_N_N_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('ACT', 'N', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm|row=N1=;R1=start;|open=Y|err2=none|trg2=|row2=N1=;R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure ACT_Dlg_N_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_DlgN('ACT', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestActionNotFound:The action with ID = <id> is not found on the page.|trg=|row=R1=start;|open=Y|err2=none|trg2=qc:Cancel cp|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure ACT_Dlg_N_N_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_DlgN('ACT', 'N', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestActionNotFound:The action with ID = <id> is not found on the page.|trg=|row=R1=start;|open=Y|err2=none|trg2=qc:Cancel cp|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_List_N_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('OK', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure CANCEL_List_N_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('CANCEL', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestActionNotFound:The built-in action = Cancel is not found on the page.|trg=|row=R1=start;|open=Y|err2=TestWrapped:Refused R1|trg2=pm tm|row2=R1=start;|open2=Y|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure ACT_List_N_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('ACT', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_Std_N_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_StdN('OK', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure CANCEL_Std_N_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_StdN('CANCEL', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure ACT_Std_N_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_StdN('ACT', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestActionNotFound:The action with ID = <id> is not found on the page.|trg=|row=R1=start;|open=Y|err2=TestWrapped:Refused R1|trg2=pm tm|row2=R1=start;|open2=Y|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_None_N_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_NoneN('OK', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure CANCEL_None_N_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_NoneN('CANCEL', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestActionNotFound:The built-in action = Cancel is not found on the page.|trg=|row=R1=start;|open=Y|err2=TestWrapped:Refused R1|trg2=pm tm|row2=R1=start;|open2=Y|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure ACT_None_N_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_NoneN('ACT', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_Prompt_S_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_PromptS('OK', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure ACT_Prompt_S_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_PromptS('ACT', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_Card_N_D_OK_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('OK', 'D', 'OK', 'NONE', 'E');
        Assert.AreEqual(
            'err=MissingUIHandler:Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next|trg=pm tm|row=|open=Y|err2=MissingUIHandler:Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next|trg2=pm tm|row2=|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure YES_Card_N_D_OK_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('YES', 'D', 'OK', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestActionNotFound:The built-in action = Yes is not found on the page.|trg=|row=|open=Y|err2=MissingUIHandler:Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next|trg2=pm tm|row2=|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure CANCEL_Card_N_D_OK_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('CANCEL', 'D', 'OK', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestActionNotFound:The built-in action = Cancel is not found on the page.|trg=|row=|open=Y|err2=MissingUIHandler:Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next|trg2=pm tm|row2=|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure NO_Card_N_D_OK_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('NO', 'D', 'OK', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestActionNotFound:The built-in action = No is not found on the page.|trg=|row=|open=Y|err2=MissingUIHandler:Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next|trg2=pm tm|row2=|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure ACT_Card_N_D_OK_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('ACT', 'D', 'OK', 'NONE', 'E');
        Assert.AreEqual(
            'err=MissingUIHandler:Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next|trg=pm tm|row=|open=Y|err2=MissingUIHandler:Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next|trg2=pm tm|row2=|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_Dlg_N_D_OK_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_DlgN('OK', 'D', 'OK', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestActionNotFound:The built-in action = OK is not found on the page.|trg=|row=|open=Y|err2=none|trg2=qc:Cancel cp|row2=|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_Api_N_D_OK_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ApiN('OK', 'D', 'OK', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=qc:OK cp|row=|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_Dlg_N_C_TF_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_DlgN('OK', 'C', 'TF', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestActionNotFound:The built-in action = OK is not found on the page.|trg=|row=R1=start;|open=Y|err2=none|trg2=qc:Cancel cp|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_Card_N_C_TF_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('OK', 'C', 'TF', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm pm tm|row=R1=start;|open=Y|err2=none|trg2=pm tm|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_Card_N_C_EMPTY_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('OK', 'C', 'EMPTY', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm pm tm|row=R1=start;|open=Y|err2=none|trg2=pm tm|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_Dlg_S_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_DlgS('OK', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestActionNotFound:The built-in action = OK is not found on the page.|trg=|row=R1=start;|open=Y|err2=none|trg2=qc:Cancel cp|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_Dlg_S_N_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_DlgS('OK', 'N', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestActionNotFound:The built-in action = OK is not found on the page.|trg=|row=R1=start;|open=Y|err2=none|trg2=qc:Cancel cp|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_Api_S_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ApiS('OK', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=qc:OK cp|row=R1=start;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_Api_S_N_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
    begin
        asserterror Run_ApiS('OK', 'N', 'DLG', 'NONE', 'E');
        Assert.ExpectedError(
            'New method failed because Insert is not allowed. Page = TP CloseSave Api S, Id = 67147.');
    end;

    [Test]
    procedure OK_Card_N_C_DLG_SET_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('OK', 'C', 'DLG', 'SET', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure ACT_Card_N_C_DLG_SET_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('ACT', 'C', 'DLG', 'SET', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm|row=R1=start;|open=Y|fix=none |err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_PartShown_N_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_PartShownN('OK', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_PartHidden_N_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_PartHiddenN('OK', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_Card_N_I_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('OK', 'I', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pi ti|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_Dlg_N_I_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_DlgN('OK', 'I', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestActionNotFound:The built-in action = OK is not found on the page.|trg=|row=R1=start;|open=Y|err2=none|trg2=qc:Cancel cp|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure YES_Card_N_I_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('YES', 'I', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestActionNotFound:The built-in action = Yes is not found on the page.|trg=|row=R1=start;|open=Y|err2=TestWrapped:Refused BAD|trg2=pi ti|row2=R1=start;|open2=Y|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure YES_Dlg_N_I_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_DlgN('YES', 'I', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pi ti|row=R1=start;|open=Y|err2=none|trg2=qc:Cancel cp|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure CANCEL_Card_N_I_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('CANCEL', 'I', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestActionNotFound:The built-in action = Cancel is not found on the page.|trg=|row=R1=start;|open=Y|err2=TestWrapped:Refused BAD|trg2=pi ti|row2=R1=start;|open2=Y|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure CANCEL_Dlg_N_I_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_DlgN('CANCEL', 'I', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestActionNotFound:The built-in action = Cancel is not found on the page.|trg=|row=R1=start;|open=Y|err2=none|trg2=qc:Cancel cp|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure ACT_Card_N_I_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('ACT', 'I', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pi ti|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure ACT_Dlg_N_I_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_DlgN('ACT', 'I', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestActionNotFound:The action with ID = <id> is not found on the page.|trg=|row=R1=start;|open=Y|err2=none|trg2=qc:Cancel cp|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_Card_N_I_OK_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('OK', 'I', 'OK', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pi ti qc:OK cp|row=N1=;R1=start;|open=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_Dlg_N_I_OK_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_DlgN('OK', 'I', 'OK', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestActionNotFound:The built-in action = OK is not found on the page.|trg=|row=R1=start;|open=Y|err2=none|trg2=qc:Cancel cp|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_List_N_I_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('OK', 'I', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pi ti|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_Std_N_I_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_StdN('OK', 'I', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pi ti|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    procedure OK_None_N_I_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_NoneN('OK', 'I', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pi ti|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|',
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
            'OK':
                P.OK().Invoke();
            'YES':
                P.Yes().Invoke();
            'CANCEL':
                P.Cancel().Invoke();
            'NO':
                P.No().Invoke();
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
            'OK':
                P.OK().Invoke();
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
            'OK':
                P.OK().Invoke();
            'YES':
                P.Yes().Invoke();
            'CANCEL':
                P.Cancel().Invoke();
            'NO':
                P.No().Invoke();
            'ACT':
                P.DoClose.Invoke();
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
            'OK':
                P.OK().Invoke();
            'YES':
                P.Yes().Invoke();
            'CANCEL':
                P.Cancel().Invoke();
            'NO':
                P.No().Invoke();
            'ACT':
                P.DoClose.Invoke();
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
            'OK':
                P.OK().Invoke();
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
            'OK':
                P.OK().Invoke();
            'CANCEL':
                P.Cancel().Invoke();
            'ACT':
                P.DoClose.Invoke();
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
            'CANCEL':
                P.Cancel().Invoke();
            'ACT':
                P.DoClose.Invoke();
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
            'OK':
                P.OK().Invoke();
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
            'OK':
                P.OK().Invoke();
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
            'ACT':
                P.DoClose.Invoke();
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
            'OK':
                P.OK().Invoke();
            'CANCEL':
                P.Cancel().Invoke();
            'ACT':
                P.DoClose.Invoke();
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
