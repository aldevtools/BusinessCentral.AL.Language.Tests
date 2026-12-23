// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-close-method
// Claim: the same routes inside a modal page handler, when the save of the pending row fails or succeeds: what reaches the test, which triggers
// run, what is stored, whether the page stays open, and what the next Close does.
// Test name: route_pagetype_source(N normal, S SourceTableTemporary, T TableType temporary)_row(C changed, N inserted by
// the page at SetValue, I insert still pending, D deleted meanwhile)_save result(OK, DLG Error, EMPTY Error(''),
// TF TestField, EXISTS duplicate Insert)_follow-up(NONE, SET SetValue, VAL Value :=)_open mode(E edit, V view).
// Notes: err = what the close raised, trg = triggers (ti tm table insert/modify, pi pm page insert/modify, qc
// OnQueryClosePage, cp OnClosePage), then a second TestPage.Close() as err2/trg2/row2/open2.
codeunit 67234 "TP CloseSave Modal Tests"
{
    Subtype = Test;

    var
        Route: Text;
        RowState: Text;
        Res: Text;
        Follow: Text;

    [Test]
    [HandlerFunctions('H_CardN')]
    procedure MOK_Card_N_C_OK_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('MOK', 'C', 'OK', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm qc:OK cp|row=R1=new;|open=N|modal=none|mtrg=|mrow=R1=new;|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    [HandlerFunctions('H_CardN')]
    procedure MOK_Card_N_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('MOK', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|modal=TestCodeUnit:The RunModal procedure could not close the page 67149 as it has already been closed.|mtrg=|mrow=R1=start;|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    [HandlerFunctions('H_CardN')]
    procedure MOK_Card_N_N_OK_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('MOK', 'N', 'OK', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm qc:OK cp|row=N1=new;R1=start;|open=N|modal=none|mtrg=|mrow=N1=new;R1=start;|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    [HandlerFunctions('H_CardN')]
    procedure MOK_Card_N_N_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('MOK', 'N', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm|row=N1=;R1=start;|open=Y|err2=none|trg2=|row2=N1=;R1=start;|open2=N|modal=TestCodeUnit:The RunModal procedure could not close the page 67149 as it has already been closed.|mtrg=|mrow=N1=;R1=start;|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    [HandlerFunctions('H_DlgN')]
    procedure MOK_Dlg_N_C_OK_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_DlgN('MOK', 'C', 'OK', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestActionNotFound:The built-in action = OK is not found on the page.|trg=|row=R1=start;|open=Y|err2=none|trg2=qc:Cancel cp|row2=R1=start;|open2=N|modal=TestCodeUnit:The RunModal procedure could not close the page 67152 as it has already been closed.|mtrg=|mrow=R1=start;|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    [HandlerFunctions('H_DlgN')]
    procedure MOK_Dlg_N_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_DlgN('MOK', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestActionNotFound:The built-in action = OK is not found on the page.|trg=|row=R1=start;|open=Y|err2=none|trg2=qc:Cancel cp|row2=R1=start;|open2=N|modal=TestCodeUnit:The RunModal procedure could not close the page 67152 as it has already been closed.|mtrg=|mrow=R1=start;|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    [HandlerFunctions('H_ApiN')]
    procedure MOK_Api_N_C_OK_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ApiN('MOK', 'C', 'OK', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=qc:OK cp|row=R1=start;|open=N|modal=none|mtrg=|mrow=R1=start;|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    [HandlerFunctions('H_ApiN')]
    procedure MOK_Api_N_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ApiN('MOK', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=qc:OK cp|row=R1=start;|open=N|modal=none|mtrg=|mrow=R1=start;|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    [HandlerFunctions('H_ApiN')]
    procedure MOK_Api_N_N_OK_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ApiN('MOK', 'N', 'OK', 'NONE', 'E');
        Assert.AreEqual(
            'modal=DB:ClientInsertDenied:New method failed because Insert is not allowed. Page = TP CloseSave Api N, Id = 67146.|mtrg=qc:OK cp|mrow=R1=start;|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    [HandlerFunctions('H_ApiN')]
    procedure MOK_Api_N_N_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ApiN('MOK', 'N', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'modal=DB:ClientInsertDenied:New method failed because Insert is not allowed. Page = TP CloseSave Api N, Id = 67146.|mtrg=qc:OK cp|mrow=R1=start;|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    [HandlerFunctions('H_CardN')]
    procedure MCA_Card_N_C_OK_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('MCA', 'C', 'OK', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestActionNotFound:The built-in action = Cancel is not found on the page.|trg=|row=R1=start;|open=Y|err2=none|trg2=pm tm qc:OK cp|row2=R1=new;|open2=N|modal=TestCodeUnit:The RunModal procedure could not close the page 67149 as it has already been closed.|mtrg=|mrow=R1=new;|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    [HandlerFunctions('H_CardN')]
    procedure MCA_Card_N_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('MCA', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestActionNotFound:The built-in action = Cancel is not found on the page.|trg=|row=R1=start;|open=Y|err2=TestWrapped:Refused R1|trg2=pm tm|row2=R1=start;|open2=Y|modal=none|mtrg=|mrow=R1=start;|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    [HandlerFunctions('H_DlgN')]
    procedure MCA_Dlg_N_C_OK_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_DlgN('MCA', 'C', 'OK', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestActionNotFound:The built-in action = Cancel is not found on the page.|trg=|row=R1=start;|open=Y|err2=none|trg2=qc:Cancel cp|row2=R1=start;|open2=N|modal=TestCodeUnit:The RunModal procedure could not close the page 67152 as it has already been closed.|mtrg=|mrow=R1=start;|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    [HandlerFunctions('H_DlgN')]
    procedure MCA_Dlg_N_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_DlgN('MCA', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestActionNotFound:The built-in action = Cancel is not found on the page.|trg=|row=R1=start;|open=Y|err2=none|trg2=qc:Cancel cp|row2=R1=start;|open2=N|modal=TestCodeUnit:The RunModal procedure could not close the page 67152 as it has already been closed.|mtrg=|mrow=R1=start;|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    [HandlerFunctions('H_ApiN')]
    procedure MCA_Api_N_C_OK_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ApiN('MCA', 'C', 'OK', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestActionNotFound:The built-in action = Cancel is not found on the page.|trg=|row=R1=start;|open=Y|err2=none|trg2=qc:OK cp|row2=R1=start;|open2=N|modal=TestCodeUnit:The RunModal procedure could not close the page 67146 as it has already been closed.|mtrg=|mrow=R1=start;|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    [HandlerFunctions('H_ApiN')]
    procedure MCA_Api_N_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ApiN('MCA', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestActionNotFound:The built-in action = Cancel is not found on the page.|trg=|row=R1=start;|open=Y|err2=none|trg2=qc:OK cp|row2=R1=start;|open2=N|modal=TestCodeUnit:The RunModal procedure could not close the page 67146 as it has already been closed.|mtrg=|mrow=R1=start;|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    [HandlerFunctions('H_ListN')]
    procedure MOK_List_N_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('MOK', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|modal=TestCodeUnit:The RunModal procedure could not close the page 67155 as it has already been closed.|mtrg=|mrow=R1=start;|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    [HandlerFunctions('H_StdN')]
    procedure MOK_Std_N_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_StdN('MOK', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|modal=TestCodeUnit:The RunModal procedure could not close the page 67162 as it has already been closed.|mtrg=|mrow=R1=start;|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    [HandlerFunctions('H_NoneN')]
    procedure MOK_None_N_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_NoneN('MOK', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|modal=TestCodeUnit:The RunModal procedure could not close the page 67158 as it has already been closed.|mtrg=|mrow=R1=start;|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    [HandlerFunctions('H_CardN')]
    procedure MOK_Card_N_D_OK_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('MOK', 'D', 'OK', 'NONE', 'E');
        Assert.AreEqual(
            'err=MissingUIHandler:Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next|trg=pm tm|row=|open=Y|err2=MissingUIHandler:Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next|trg2=pm tm|row2=|open2=N|modal=none|mtrg=|mrow=|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    [HandlerFunctions('H_CardN')]
    procedure MCA_Card_N_D_OK_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('MCA', 'D', 'OK', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestActionNotFound:The built-in action = Cancel is not found on the page.|trg=|row=|open=Y|err2=MissingUIHandler:Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next|trg2=pm tm|row2=|open2=N|modal=none|mtrg=|mrow=|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    [HandlerFunctions('H_CardN')]
    procedure MOK_Card_N_I_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('MOK', 'I', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pi ti|row=R1=start;|open=Y|err2=none|trg2=|row2=R1=start;|open2=N|modal=TestCodeUnit:The RunModal procedure could not close the page 67149 as it has already been closed.|mtrg=|mrow=R1=start;|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    [HandlerFunctions('H_CardN')]
    procedure MCA_Card_N_I_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('MCA', 'I', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestActionNotFound:The built-in action = Cancel is not found on the page.|trg=|row=R1=start;|open=Y|err2=TestWrapped:Refused BAD|trg2=pi ti|row2=R1=start;|open2=Y|modal=none|mtrg=|mrow=R1=start;|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    [HandlerFunctions('H_CardN')]
    procedure MOKR_Card_N_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('MOKR', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm|modal=none|mtrg=|mrow=R1=start;|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    [HandlerFunctions('H_ListN')]
    procedure MOKR_List_N_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('MOKR', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm|modal=none|mtrg=|mrow=R1=start;|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    [HandlerFunctions('H_DlgN')]
    procedure MOKR_Dlg_N_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_DlgN('MOKR', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestActionNotFound:The built-in action = OK is not found on the page.|trg=|modal=none|mtrg=qc:Cancel cp|mrow=R1=start;|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    [HandlerFunctions('H_CardN')]
    procedure MOKR_Card_N_C_TF_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('MOKR', 'C', 'TF', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm pm tm|modal=none|mtrg=pm tm|mrow=R1=start;|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    [HandlerFunctions('H_CardN')]
    procedure MOKR_Card_N_C_EMPTY_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('MOKR', 'C', 'EMPTY', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm pm tm|modal=none|mtrg=pm tm|mrow=R1=start;|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    [HandlerFunctions('H_CardN')]
    procedure MOKR_Card_N_I_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('MOKR', 'I', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pi ti|modal=none|mtrg=|mrow=R1=start;|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    [HandlerFunctions('H_CardN')]
    procedure MTCR_Card_N_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('MTCR', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Refused R1|trg=pm tm|modal=none|mtrg=|mrow=R1=start;|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    [HandlerFunctions('H_ListN')]
    procedure MTCR_List_N_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_ListN('MTCR', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Refused R1|trg=pm tm|modal=none|mtrg=|mrow=R1=start;|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    [HandlerFunctions('H_DlgN')]
    procedure MTCR_Dlg_N_C_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_DlgN('MTCR', 'C', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=qc:Cancel cp|modal=TestCodeUnit:The RunModal procedure could not close the page 67152 as it has already been closed.|mtrg=|mrow=R1=start;|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    [HandlerFunctions('H_CardN')]
    procedure MTCR_Card_N_C_TF_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('MTCR', 'C', 'TF', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Note must have a value in TP CloseSave Row: Code=R1. It cannot be zero or empty.|trg=pm tm|modal=none|mtrg=pm tm|mrow=R1=start;|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    [HandlerFunctions('H_CardN')]
    procedure MTCR_Card_N_C_EMPTY_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('MTCR', 'C', 'EMPTY', 'NONE', 'E');
        Assert.AreEqual(
            'err=none|trg=pm tm|modal=TestCodeUnit:The RunModal procedure could not close the page 67149 as it has already been closed.|mtrg=|mrow=R1=start;|',
            Log.AllNotes(), 'what BC did');
    end;

    [Test]
    [HandlerFunctions('H_CardN')]
    procedure MTCR_Card_N_I_DLG_NONE_E()
    var
        Assert: Codeunit Assert;
        Log: Codeunit "TP CloseSave Log";
    begin
        Run_CardN('MTCR', 'I', 'DLG', 'NONE', 'E');
        Assert.AreEqual(
            'err=TestWrapped:Refused BAD|trg=pi ti|modal=none|mtrg=|mrow=R1=start;|',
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
            'MOK':
                P.OK().Invoke();
            'MCA':
                P.Cancel().Invoke();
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
        Log: Codeunit "TP CloseSave Log";
        Row: Record "TP CloseSave Row";
    begin
        Initialize(NewRoute, NewRow, NewRes, NewFollow);
        Row.Get('R1');
        ClearLastError();
        asserterror
        begin
            Page.RunModal(Page::"TP CloseSave Api N", Row);
            Commit();
            Error('NOERR');
        end;
        Log.Note('modal=' + Log.Err());
        Log.Note('mtrg=' + Log.Take());
        Log.Note('mrow=' + Log.Rows('N'));
    end;

    [ModalPageHandler]
    procedure H_ApiN(var P: TestPage "TP CloseSave Api N")
    begin
        Edit_ApiN(P);
        Leave_ApiN(P);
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
            'MOK':
                P.OK().Invoke();
            'MCA':
                P.Cancel().Invoke();
            'MOKR':
                P.OK().Invoke();
            'MTCR':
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
        Log: Codeunit "TP CloseSave Log";
        Row: Record "TP CloseSave Row";
    begin
        Initialize(NewRoute, NewRow, NewRes, NewFollow);
        Row.Get('R1');
        ClearLastError();
        asserterror
        begin
            Page.RunModal(Page::"TP CloseSave Card N", Row);
            Commit();
            Error('NOERR');
        end;
        Log.Note('modal=' + Log.Err());
        Log.Note('mtrg=' + Log.Take());
        Log.Note('mrow=' + Log.Rows('N'));
    end;

    [ModalPageHandler]
    procedure H_CardN(var P: TestPage "TP CloseSave Card N")
    begin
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
            'MOK':
                P.OK().Invoke();
            'MCA':
                P.Cancel().Invoke();
            'MOKR':
                P.OK().Invoke();
            'MTCR':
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
        Log: Codeunit "TP CloseSave Log";
        Row: Record "TP CloseSave Row";
    begin
        Initialize(NewRoute, NewRow, NewRes, NewFollow);
        Row.Get('R1');
        ClearLastError();
        asserterror
        begin
            Page.RunModal(Page::"TP CloseSave Dlg N", Row);
            Commit();
            Error('NOERR');
        end;
        Log.Note('modal=' + Log.Err());
        Log.Note('mtrg=' + Log.Take());
        Log.Note('mrow=' + Log.Rows('N'));
    end;

    [ModalPageHandler]
    procedure H_DlgN(var P: TestPage "TP CloseSave Dlg N")
    begin
        Edit_DlgN(P);
        Leave_DlgN(P);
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
            'MOK':
                P.OK().Invoke();
            'MOKR':
                P.OK().Invoke();
            'MTCR':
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
        Log: Codeunit "TP CloseSave Log";
        Row: Record "TP CloseSave Row";
    begin
        Initialize(NewRoute, NewRow, NewRes, NewFollow);
        Row.Get('R1');
        ClearLastError();
        asserterror
        begin
            Page.RunModal(Page::"TP CloseSave List N", Row);
            Commit();
            Error('NOERR');
        end;
        Log.Note('modal=' + Log.Err());
        Log.Note('mtrg=' + Log.Take());
        Log.Note('mrow=' + Log.Rows('N'));
    end;

    [ModalPageHandler]
    procedure H_ListN(var P: TestPage "TP CloseSave List N")
    begin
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
            'MOK':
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
        Log: Codeunit "TP CloseSave Log";
        Row: Record "TP CloseSave Row";
    begin
        Initialize(NewRoute, NewRow, NewRes, NewFollow);
        Row.Get('R1');
        ClearLastError();
        asserterror
        begin
            Page.RunModal(Page::"TP CloseSave None N", Row);
            Commit();
            Error('NOERR');
        end;
        Log.Note('modal=' + Log.Err());
        Log.Note('mtrg=' + Log.Take());
        Log.Note('mrow=' + Log.Rows('N'));
    end;

    [ModalPageHandler]
    procedure H_NoneN(var P: TestPage "TP CloseSave None N")
    begin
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
            'MOK':
                P.OK().Invoke();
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
        Log: Codeunit "TP CloseSave Log";
        Row: Record "TP CloseSave Row";
    begin
        Initialize(NewRoute, NewRow, NewRes, NewFollow);
        Row.Get('R1');
        ClearLastError();
        asserterror
        begin
            Page.RunModal(Page::"TP CloseSave Std N", Row);
            Commit();
            Error('NOERR');
        end;
        Log.Note('modal=' + Log.Err());
        Log.Note('mtrg=' + Log.Take());
        Log.Note('mrow=' + Log.Rows('N'));
    end;

    [ModalPageHandler]
    procedure H_StdN(var P: TestPage "TP CloseSave Std N")
    begin
        Edit_StdN(P);
        Leave_StdN(P);
    end;
}
