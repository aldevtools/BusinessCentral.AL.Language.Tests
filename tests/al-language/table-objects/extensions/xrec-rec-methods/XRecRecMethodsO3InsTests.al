codeunit 78981 "XRT O3 Ins Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "XRT O3 Log";

    local procedure Run(Op: Integer; Pos: Text; Act: Integer)
    var
        R: Record "XRT O3 Tbl";
        ManSub: Codeunit "XRT O3 Manual";
    begin
        R.DeleteAll(false);
        R.Init();
        R.K := 'OLD';
        R.V := 'sto';
        R.W := 'sto';
        R.Insert(false);
        Log.Reset(Pos, Act);
        if Act = 23 then
            BindSubscription(ManSub);
        DoOp(R, Op);
        if Act = 23 then
            UnbindSubscription(ManSub);
    end;

    procedure DoOp(var R: Record "XRT O3 Tbl"; Op: Integer)
    begin
        case Op of
            1:
                begin
                    R.Init();
                    R.K := 'NEW';
                    R.V := 'buf';
                    R.W := 'buf';
                    R.Insert(true);
                end;
            2:
                begin
                    R.Get('OLD');
                    R.V := 'buf';
                    R.Delete(true);
                end;
            3:
                begin
                    R.Get('OLD');
                    R.V := 'buf';
                    R.Modify(true);
                end;
            4:
                begin
                    R.Get('OLD');
                    R.V := 'buf';
                    R.Rename('REN');
                end;
        end;
    end;

    [Test]
    procedure O3_Ins_TI_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_TI_ValV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_TI_ValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_TI_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_TI_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_TI_Find()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_TI_SetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_TI_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'T.I', 8);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_TI_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'T.I', 9);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_TI_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_TI_TestField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_TI_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_TI_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_TI_Proc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_TI_ProcUnq()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_TI_CuVarNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_TI_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_TI_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 19);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_TI_EvRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_TI_EvChange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_TI_EvByVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_TI_Manual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_TI_ProcCuNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_TI_ProcCuSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_TI_AssignValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 26);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_TI_AssignModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'T.I', 27);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1BI_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1BI_ValV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1BI_ValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1BI_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1BI_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1BI_Find()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1BI_SetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1BI_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'E1.BI', 8);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1BI_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'E1.BI', 9);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1BI_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1BI_TestField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1BI_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1BI_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1BI_Proc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1BI_ProcUnq()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1BI_TableProc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1BI_CuVarNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1BI_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1BI_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 19);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1BI_EvRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1BI_EvChange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1BI_EvByVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1BI_Manual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1BI_ProcCuNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1BI_ProcCuSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1BI_AssignValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 26);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1BI_AssignModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'E1.BI', 27);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1I_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1I_ValV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1I_ValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1I_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1I_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1I_Find()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1I_SetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1I_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'E1.I', 8);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1I_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'E1.I', 9);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1I_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1I_TestField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1I_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1I_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1I_Proc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1I_ProcUnq()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1I_TableProc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1I_CuVarNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1I_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1I_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 19);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1I_EvRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1I_EvChange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1I_EvByVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1I_Manual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1I_ProcCuNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1I_ProcCuSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1I_AssignValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 26);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1I_AssignModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'E1.I', 27);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1AI_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1AI_ValV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1AI_ValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1AI_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1AI_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1AI_Find()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1AI_SetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1AI_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 8);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1AI_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 9);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1AI_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1AI_TestField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1AI_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1AI_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1AI_Proc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1AI_ProcUnq()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1AI_TableProc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1AI_CuVarNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1AI_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1AI_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 19);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1AI_EvRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1AI_EvChange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1AI_EvByVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1AI_Manual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1AI_ProcCuNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1AI_ProcCuSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1AI_AssignValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 26);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E1AI_AssignModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 27);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2BI_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.BI', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2BI_ValV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.BI', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2BI_ValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.BI', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2BI_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.BI', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2BI_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.BI', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2BI_Find()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.BI', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2BI_SetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.BI', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2BI_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'E2.BI', 8);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2BI_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'E2.BI', 9);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2BI_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.BI', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2BI_TestField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.BI', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2BI_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.BI', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2BI_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.BI', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2BI_Proc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.BI', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2BI_ProcUnq()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.BI', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2BI_TableProc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.BI', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2BI_CuVarNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.BI', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2BI_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.BI', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2BI_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.BI', 19);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2BI_EvRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.BI', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2BI_EvChange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.BI', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2BI_EvByVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.BI', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2BI_Manual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.BI', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2BI_ProcCuNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.BI', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2BI_ProcCuSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.BI', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2BI_AssignValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.BI', 26);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2BI_AssignModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'E2.BI', 27);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2I_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.I', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2I_ValV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.I', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2I_ValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.I', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2I_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.I', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2I_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.I', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2I_Find()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.I', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2I_SetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.I', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2I_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'E2.I', 8);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2I_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'E2.I', 9);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2I_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.I', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2I_TestField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.I', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2I_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.I', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2I_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.I', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2I_Proc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.I', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2I_ProcUnq()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.I', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2I_TableProc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.I', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2I_CuVarNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.I', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2I_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.I', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2I_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.I', 19);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2I_EvRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.I', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2I_EvChange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.I', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2I_EvByVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.I', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2I_Manual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.I', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2I_ProcCuNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.I', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2I_ProcCuSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.I', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2I_AssignValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.I', 26);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2I_AssignModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'E2.I', 27);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2AI_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.AI', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2AI_ValV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.AI', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2AI_ValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.AI', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2AI_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.AI', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2AI_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.AI', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2AI_Find()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.AI', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2AI_SetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.AI', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2AI_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.AI', 8);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2AI_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.AI', 9);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2AI_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.AI', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2AI_TestField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.AI', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2AI_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.AI', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2AI_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.AI', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2AI_Proc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.AI', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2AI_ProcUnq()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.AI', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2AI_TableProc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.AI', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2AI_CuVarNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.AI', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2AI_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.AI', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2AI_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.AI', 19);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2AI_EvRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.AI', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2AI_EvChange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.AI', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2AI_EvByVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.AI', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2AI_Manual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.AI', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2AI_ProcCuNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.AI', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2AI_ProcCuSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.AI', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2AI_AssignValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.AI', 26);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E2AI_AssignModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.AI', 27);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3BI_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.BI', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3BI_ValV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.BI', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3BI_ValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.BI', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3BI_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.BI', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3BI_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.BI', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3BI_Find()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.BI', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3BI_SetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.BI', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3BI_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'E3.BI', 8);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3BI_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'E3.BI', 9);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3BI_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.BI', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3BI_TestField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.BI', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3BI_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.BI', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3BI_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.BI', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3BI_Proc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.BI', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3BI_ProcUnq()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.BI', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3BI_TableProc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.BI', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3BI_CuVarNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.BI', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3BI_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.BI', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3BI_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.BI', 19);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3BI_EvRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.BI', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3BI_EvChange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.BI', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3BI_EvByVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.BI', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3BI_Manual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.BI', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3BI_ProcCuNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.BI', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3BI_ProcCuSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.BI', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3BI_AssignValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.BI', 26);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3BI_AssignModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'E3.BI', 27);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3I_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.I', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3I_ValV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.I', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3I_ValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.I', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3I_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.I', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3I_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.I', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3I_Find()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.I', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3I_SetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.I', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3I_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'E3.I', 8);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3I_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'E3.I', 9);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3I_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.I', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3I_TestField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.I', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3I_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.I', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3I_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.I', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3I_Proc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.I', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3I_ProcUnq()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.I', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3I_TableProc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.I', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3I_CuVarNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.I', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3I_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.I', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3I_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.I', 19);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3I_EvRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.I', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3I_EvChange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.I', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3I_EvByVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.I', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3I_Manual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.I', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3I_ProcCuNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.I', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3I_ProcCuSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.I', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3I_AssignValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.I', 26);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3I_AssignModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'E3.I', 27);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3AI_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.AI', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3AI_ValV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.AI', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3AI_ValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.AI', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3AI_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.AI', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3AI_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.AI', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3AI_Find()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.AI', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3AI_SetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.AI', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3AI_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.AI', 8);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3AI_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.AI', 9);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3AI_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.AI', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3AI_TestField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.AI', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3AI_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.AI', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3AI_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.AI', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3AI_Proc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.AI', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3AI_ProcUnq()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.AI', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3AI_TableProc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.AI', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3AI_CuVarNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.AI', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3AI_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.AI', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3AI_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.AI', 19);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3AI_EvRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.AI', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3AI_EvChange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.AI', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3AI_EvByVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.AI', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3AI_Manual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.AI', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3AI_ProcCuNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.AI', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3AI_ProcCuSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.AI', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3AI_AssignValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.AI', 26);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;

    [Test]
    procedure O3_Ins_E3AI_AssignModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.AI', 27);
        Observer.Observe('log', Log.Dump());
        Observer.Finish();
    end;
}
