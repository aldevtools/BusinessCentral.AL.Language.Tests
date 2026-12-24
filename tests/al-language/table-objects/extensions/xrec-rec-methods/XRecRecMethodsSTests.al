// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160); the set's Log codeunit (SingleInstance), Tbl, Doer, Subs, Manual and table extensions
//   (XRecRecMethods*Objects/Ext/Subs.al here and Xrt*.al in the xapp folders).
// Probe (al-runner issue 6924): what xRec holds in the insert, delete, modify and rename triggers after code in an earlier
//   trigger, or in the same trigger, ran a method on Rec. One test is one act at one trigger position: the table's own
//   trigger, or OnBefore, On or OnAfter of each table extension. Every trigger logs xRec and Rec (K, V, W, the FlowField F
//   and GetFilters) on entry, and again after the act ("!"). The test runs the operation on a stored row K='OLD', V='sto',
//   W='sto', with V (and for Insert K='NEW', W) set to 'buf' in the buffer before the call.
//   Set: S: table and one table extension in this app. Operations Insert(true), Delete(true), Modify(true) and Rename.
//   Acts on Rec: Validate of a field without (V) and with (W) an OnValidate, field assignment, Get, Find, SetRange, Modify,
//   Modify(true), CalcFields, TestField, Init, TransferFields(Src, false), own procedure (qualified and unqualified), table
//   procedure from the extension, codeunit by var (no subscriber / assigns / event read by a subscriber / event changed by a
//   subscriber), codeunit by value, event with a by-value parameter, manually bound subscriber, extension procedure ->
//   codeunit -> event (no change / changing subscriber), assign then Validate(W), assign then Modify(true).
// Facts (measured on local BC 27.5, 28.5 and 29.0 with identical values):
//   - In the insert, delete, modify and rename triggers of the table and of every extension, xRec is a copy of Rec taken at
//     the Insert/Delete/Modify/Rename call (for Modify it holds the buffer value 'buf', not the stored 'sto'; for Rename it
//     holds the old key). This holds in every app layout, for a temporary record and in the nested call.
//   - No act on Rec changes the fields of xRec, in the same trigger, in later triggers or in procedures called on Rec. The
//     OnValidate of a Validate inside these triggers sees the same outer xRec, not Rec before the Validate.
//   - Only the filters follow Rec: after Rec.SetRange, xRec.GetFilters shows the filter too.
//   - A Modify(true) inside a trigger runs its own modify triggers with xRec = Rec at that call; afterwards the outer
//     triggers still see their old xRec.
//   - On a normal table, Modify and Modify(true) in OnBeforeInsert, OnInsert or the table's OnInsert raise "You cannot change
//     the value of the SystemId field." (even under "if ... then") when the variable held a non-null SystemId before Init, as
//     it does in every test here (XRecCallShapesTests.al pins "The <table> row does not exist." for a fresh variable);
//     Modify(true) first runs OnBeforeModify, the table's
//     OnModify and the extension's OnModify. On a temporary table the same call raises nothing.
// BC versions: 27, 28, 29

codeunit 78956 "XRT S Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "XRT S Log";

    local procedure Run(Op: Integer; Pos: Text; Act: Integer)
    var
        R: Record "XRT S Tbl";
        ManSub: Codeunit "XRT S Manual";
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

    procedure DoOp(var R: Record "XRT S Tbl"; Op: Integer)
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
    procedure S_Ins_TI_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_TI_ValV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,val,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,val,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,val,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_TI_ValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.VW x=NEW,buf,buf,No r=NEW,buf,vlw,No ; T.I! x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_TI_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,asg,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,asg,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,asg,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_TI_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_TI_Find()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_TI_SetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I! x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; E1.I x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; E1.AI x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt}');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_TI_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'T.I', 8);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('err|text', 'You cannot change the value of the SystemId field.\\Table: XRT S Tbl\\Identification fields and values:\K=''NEW''');
        Observer.Expect('err|code', '19@1438');
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_TI_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'T.I', 9);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('err|text', 'You cannot change the value of the SystemId field.\\Table: XRT S Tbl\\Identification fields and values:\K=''NEW''');
        Observer.Expect('err|code', '19@1438');
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BM x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.M x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.M x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_TI_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_TI_TestField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_TI_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,,,No ; E1.I x=NEW,buf,buf,No r=NEW,,,No ; E1.AI x=NEW,buf,buf,No r=NEW,,,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_TI_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,trf,trf,No ; E1.I x=NEW,buf,buf,No r=NEW,trf,trf,No ; E1.AI x=NEW,buf,buf,No r=NEW,trf,trf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_TI_Proc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; P x=NEW,buf,buf,No r=NEW,tpr,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,tpr,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_TI_ProcUnq()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; P x=NEW,buf,buf,No r=NEW,tpr,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,tpr,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_TI_CuVarNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_TI_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; CV r=NEW,cuv,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,cuv,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,cuv,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,cuv,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_TI_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 19);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; CL r=NEW,cvl,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_TI_EvRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; S r=NEW,buf,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_TI_EvChange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; S r=NEW,sub,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,sub,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,sub,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,sub,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_TI_EvByVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; SV r=NEW,svl,buf,No ; CE r=NEW,buf,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_TI_Manual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; MS r=NEW,man,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,man,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,man,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,man,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_TI_ProcCuNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; PC x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_TI_ProcCuSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; S r=NEW,sub,buf,No ; PC x=NEW,buf,buf,No r=NEW,sub,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,sub,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,sub,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,sub,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_TI_AssignValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 26);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.VW x=NEW,buf,buf,No r=NEW,avw,vlw,No ; T.I! x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E1.I x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E1.AI x=NEW,buf,buf,No r=NEW,avw,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_TI_AssignModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'T.I', 27);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('err|text', 'You cannot change the value of the SystemId field.\\Table: XRT S Tbl\\Identification fields and values:\K=''NEW''');
        Observer.Expect('err|code', '19@1438');
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BM x=NEW,amt,buf,No r=NEW,amt,buf,No ; T.M x=NEW,amt,buf,No r=NEW,amt,buf,No ; E1.M x=NEW,amt,buf,No r=NEW,amt,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1BI_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1BI_ValV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,val,buf,No ; T.I x=NEW,buf,buf,No r=NEW,val,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,val,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,val,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1BI_ValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.VW x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E1.BI! x=NEW,buf,buf,No r=NEW,buf,vlw,No ; T.I x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1BI_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,asg,buf,No ; T.I x=NEW,buf,buf,No r=NEW,asg,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,asg,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,asg,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1BI_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1BI_Find()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1BI_SetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BI! x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; T.I x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; E1.I x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; E1.AI x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt}');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1BI_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'E1.BI', 8);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('err|text', 'You cannot change the value of the SystemId field.\\Table: XRT S Tbl\\Identification fields and values:\K=''NEW''');
        Observer.Expect('err|code', '19@1438');
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1BI_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'E1.BI', 9);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('err|text', 'You cannot change the value of the SystemId field.\\Table: XRT S Tbl\\Identification fields and values:\K=''NEW''');
        Observer.Expect('err|code', '19@1438');
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BM x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.M x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.M x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1BI_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1BI_TestField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1BI_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,,,No ; T.I x=NEW,buf,buf,No r=NEW,,,No ; E1.I x=NEW,buf,buf,No r=NEW,,,No ; E1.AI x=NEW,buf,buf,No r=NEW,,,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1BI_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,trf,trf,No ; T.I x=NEW,buf,buf,No r=NEW,trf,trf,No ; E1.I x=NEW,buf,buf,No r=NEW,trf,trf,No ; E1.AI x=NEW,buf,buf,No r=NEW,trf,trf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1BI_Proc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; XP1 x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,xpr,buf,No ; T.I x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,xpr,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1BI_ProcUnq()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; XP1 x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,xpr,buf,No ; T.I x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,xpr,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1BI_TableProc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; P x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,tpr,buf,No ; T.I x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,tpr,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1BI_CuVarNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1BI_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; CV r=NEW,cuv,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,cuv,buf,No ; T.I x=NEW,buf,buf,No r=NEW,cuv,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,cuv,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,cuv,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1BI_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 19);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; CL r=NEW,cvl,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1BI_EvRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; S r=NEW,buf,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1BI_EvChange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; S r=NEW,sub,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,sub,buf,No ; T.I x=NEW,buf,buf,No r=NEW,sub,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,sub,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,sub,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1BI_EvByVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; SV r=NEW,svl,buf,No ; CE r=NEW,buf,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1BI_Manual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; MS r=NEW,man,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,man,buf,No ; T.I x=NEW,buf,buf,No r=NEW,man,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,man,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,man,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1BI_ProcCuNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; XC1 x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1BI_ProcCuSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; S r=NEW,sub,buf,No ; XC1 x=NEW,buf,buf,No r=NEW,sub,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,sub,buf,No ; T.I x=NEW,buf,buf,No r=NEW,sub,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,sub,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,sub,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1BI_AssignValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 26);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.VW x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E1.BI! x=NEW,buf,buf,No r=NEW,avw,vlw,No ; T.I x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E1.I x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E1.AI x=NEW,buf,buf,No r=NEW,avw,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1BI_AssignModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'E1.BI', 27);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('err|text', 'You cannot change the value of the SystemId field.\\Table: XRT S Tbl\\Identification fields and values:\K=''NEW''');
        Observer.Expect('err|code', '19@1438');
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BM x=NEW,amt,buf,No r=NEW,amt,buf,No ; T.M x=NEW,amt,buf,No r=NEW,amt,buf,No ; E1.M x=NEW,amt,buf,No r=NEW,amt,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1I_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1I_ValV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,val,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,val,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1I_ValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.VW x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E1.I! x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1I_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,asg,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,asg,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1I_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1I_Find()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1I_SetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I! x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; E1.AI x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt}');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1I_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'E1.I', 8);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('err|text', 'You cannot change the value of the SystemId field.\\Table: XRT S Tbl\\Identification fields and values:\K=''NEW''');
        Observer.Expect('err|code', '19@1438');
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1I_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'E1.I', 9);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('err|text', 'You cannot change the value of the SystemId field.\\Table: XRT S Tbl\\Identification fields and values:\K=''NEW''');
        Observer.Expect('err|code', '19@1438');
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BM x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.M x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.M x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1I_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1I_TestField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1I_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,,,No ; E1.AI x=NEW,buf,buf,No r=NEW,,,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1I_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,trf,trf,No ; E1.AI x=NEW,buf,buf,No r=NEW,trf,trf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1I_Proc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; XP1 x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,xpr,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1I_ProcUnq()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; XP1 x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,xpr,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1I_TableProc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; P x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,tpr,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1I_CuVarNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1I_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; CV r=NEW,cuv,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,cuv,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,cuv,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1I_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 19);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; CL r=NEW,cvl,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1I_EvRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; S r=NEW,buf,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1I_EvChange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; S r=NEW,sub,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,sub,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,sub,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1I_EvByVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; SV r=NEW,svl,buf,No ; CE r=NEW,buf,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1I_Manual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; MS r=NEW,man,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,man,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,man,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1I_ProcCuNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; XC1 x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1I_ProcCuSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; S r=NEW,sub,buf,No ; XC1 x=NEW,buf,buf,No r=NEW,sub,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,sub,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,sub,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1I_AssignValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 26);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.VW x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E1.I! x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E1.AI x=NEW,buf,buf,No r=NEW,avw,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1I_AssignModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'E1.I', 27);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('err|text', 'You cannot change the value of the SystemId field.\\Table: XRT S Tbl\\Identification fields and values:\K=''NEW''');
        Observer.Expect('err|code', '19@1438');
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BM x=NEW,amt,buf,No r=NEW,amt,buf,No ; T.M x=NEW,amt,buf,No r=NEW,amt,buf,No ; E1.M x=NEW,amt,buf,No r=NEW,amt,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1AI_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1AI_ValV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,val,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1AI_ValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.VW x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E1.AI! x=NEW,buf,buf,No r=NEW,buf,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1AI_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,asg,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1AI_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1AI_Find()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1AI_SetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI! x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt}');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1AI_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 8);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1AI_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 9);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BM x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.M x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.M x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AM x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1AI_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,buf,buf,Yes');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1AI_TestField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1AI_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,,,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1AI_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,trf,trf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1AI_Proc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; XP1 x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,xpr,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1AI_ProcUnq()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; XP1 x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,xpr,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1AI_TableProc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; P x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,tpr,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1AI_CuVarNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1AI_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; CV r=NEW,cuv,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,cuv,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1AI_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 19);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; CL r=NEW,cvl,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1AI_EvRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; S r=NEW,buf,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1AI_EvChange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; S r=NEW,sub,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,sub,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1AI_EvByVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; SV r=NEW,svl,buf,No ; CE r=NEW,buf,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1AI_Manual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; MS r=NEW,man,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,man,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1AI_ProcCuNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; XC1 x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1AI_ProcCuSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; S r=NEW,sub,buf,No ; XC1 x=NEW,buf,buf,No r=NEW,sub,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,sub,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1AI_AssignValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 26);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.VW x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E1.AI! x=NEW,buf,buf,No r=NEW,avw,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_E1AI_AssignModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 27);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BM x=NEW,amt,buf,No r=NEW,amt,buf,No ; T.M x=NEW,amt,buf,No r=NEW,amt,buf,No ; E1.M x=NEW,amt,buf,No r=NEW,amt,buf,No ; E1.AM x=NEW,amt,buf,No r=NEW,amt,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,amt,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_TD_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_TD_ValV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,val,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,val,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,val,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_TD_ValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.VW x=OLD,buf,sto,No r=OLD,buf,vlw,No ; T.D! x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_TD_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,asg,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,asg,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,asg,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_TD_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,sto,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,sto,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,sto,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_TD_Find()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,sto,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,sto,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,sto,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_TD_SetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D! x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E1.D x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E1.AD x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt}');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_TD_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 8);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_TD_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 9);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_TD_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,Yes');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_TD_TestField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_TD_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,,,No ; E1.D x=OLD,buf,sto,No r=OLD,,,No ; E1.AD x=OLD,buf,sto,No r=OLD,,,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_TD_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,trf,trf,No ; E1.D x=OLD,buf,sto,No r=OLD,trf,trf,No ; E1.AD x=OLD,buf,sto,No r=OLD,trf,trf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_TD_Proc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; P x=OLD,buf,sto,No r=OLD,tpr,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,tpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_TD_ProcUnq()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; P x=OLD,buf,sto,No r=OLD,tpr,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,tpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_TD_CuVarNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_TD_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; CV r=OLD,cuv,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,cuv,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_TD_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 19);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; CL r=OLD,cvl,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_TD_EvRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,buf,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_TD_EvChange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,sub,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,sub,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_TD_EvByVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; SV r=OLD,svl,sto,No ; CE r=OLD,buf,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_TD_Manual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; MS r=OLD,man,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,man,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,man,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,man,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_TD_ProcCuNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; PC x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_TD_ProcCuSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,sub,sto,No ; PC x=OLD,buf,sto,No r=OLD,sub,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,sub,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_TD_AssignValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 26);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.VW x=OLD,buf,sto,No r=OLD,avw,vlw,No ; T.D! x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E1.D x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E1.AD x=OLD,buf,sto,No r=OLD,avw,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_TD_AssignModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 27);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM x=OLD,amt,sto,No r=OLD,amt,sto,No ; T.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E1.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E1.AM x=OLD,amt,sto,No r=OLD,amt,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,amt,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,amt,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,amt,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1BD_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1BD_ValV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,val,sto,No ; T.D x=OLD,buf,sto,No r=OLD,val,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,val,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,val,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1BD_ValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.VW x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E1.BD! x=OLD,buf,sto,No r=OLD,buf,vlw,No ; T.D x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1BD_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,asg,sto,No ; T.D x=OLD,buf,sto,No r=OLD,asg,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,asg,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,asg,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1BD_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,sto,sto,No ; T.D x=OLD,buf,sto,No r=OLD,sto,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,sto,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,sto,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1BD_Find()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,sto,sto,No ; T.D x=OLD,buf,sto,No r=OLD,sto,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,sto,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,sto,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1BD_SetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BD! x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; T.D x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E1.D x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E1.AD x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt}');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1BD_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 8);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1BD_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 9);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1BD_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,Yes');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1BD_TestField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1BD_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,,,No ; T.D x=OLD,buf,sto,No r=OLD,,,No ; E1.D x=OLD,buf,sto,No r=OLD,,,No ; E1.AD x=OLD,buf,sto,No r=OLD,,,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1BD_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,trf,trf,No ; T.D x=OLD,buf,sto,No r=OLD,trf,trf,No ; E1.D x=OLD,buf,sto,No r=OLD,trf,trf,No ; E1.AD x=OLD,buf,sto,No r=OLD,trf,trf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1BD_Proc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; XP1 x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,xpr,sto,No ; T.D x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,xpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1BD_ProcUnq()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; XP1 x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,xpr,sto,No ; T.D x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,xpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1BD_TableProc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; P x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,tpr,sto,No ; T.D x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,tpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1BD_CuVarNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1BD_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; CV r=OLD,cuv,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,cuv,sto,No ; T.D x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,cuv,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1BD_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 19);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; CL r=OLD,cvl,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1BD_EvRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,buf,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1BD_EvChange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,sub,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,sub,sto,No ; T.D x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,sub,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1BD_EvByVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; SV r=OLD,svl,sto,No ; CE r=OLD,buf,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1BD_Manual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; MS r=OLD,man,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,man,sto,No ; T.D x=OLD,buf,sto,No r=OLD,man,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,man,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,man,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1BD_ProcCuNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; XC1 x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1BD_ProcCuSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,sub,sto,No ; XC1 x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,sub,sto,No ; T.D x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,sub,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1BD_AssignValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 26);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.VW x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E1.BD! x=OLD,buf,sto,No r=OLD,avw,vlw,No ; T.D x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E1.D x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E1.AD x=OLD,buf,sto,No r=OLD,avw,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1BD_AssignModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 27);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM x=OLD,amt,sto,No r=OLD,amt,sto,No ; T.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E1.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E1.AM x=OLD,amt,sto,No r=OLD,amt,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,amt,sto,No ; T.D x=OLD,buf,sto,No r=OLD,amt,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,amt,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,amt,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1D_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1D_ValV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,val,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,val,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1D_ValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.VW x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E1.D! x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1D_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,asg,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,asg,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1D_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,sto,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,sto,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1D_Find()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,sto,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,sto,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1D_SetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D! x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E1.AD x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt}');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1D_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 8);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1D_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 9);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1D_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,Yes');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1D_TestField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1D_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,,,No ; E1.AD x=OLD,buf,sto,No r=OLD,,,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1D_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,trf,trf,No ; E1.AD x=OLD,buf,sto,No r=OLD,trf,trf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1D_Proc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; XP1 x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,xpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1D_ProcUnq()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; XP1 x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,xpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1D_TableProc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; P x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,tpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1D_CuVarNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1D_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; CV r=OLD,cuv,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,cuv,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1D_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 19);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; CL r=OLD,cvl,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1D_EvRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,buf,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1D_EvChange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,sub,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,sub,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1D_EvByVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; SV r=OLD,svl,sto,No ; CE r=OLD,buf,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1D_Manual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; MS r=OLD,man,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,man,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,man,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1D_ProcCuNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; XC1 x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1D_ProcCuSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,sub,sto,No ; XC1 x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,sub,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1D_AssignValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 26);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.VW x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E1.D! x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E1.AD x=OLD,buf,sto,No r=OLD,avw,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1D_AssignModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 27);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM x=OLD,amt,sto,No r=OLD,amt,sto,No ; T.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E1.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E1.AM x=OLD,amt,sto,No r=OLD,amt,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,amt,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,amt,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1AD_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1AD_ValV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,val,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1AD_ValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.VW x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E1.AD! x=OLD,buf,sto,No r=OLD,buf,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1AD_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,asg,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1AD_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1AD_Find()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1AD_SetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD! x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt}');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1AD_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 8);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1AD_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 9);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1AD_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1AD_TestField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1AD_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,,,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1AD_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,trf,trf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1AD_Proc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; XP1 x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,xpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1AD_ProcUnq()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; XP1 x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,xpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1AD_TableProc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; P x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,tpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1AD_CuVarNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1AD_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; CV r=OLD,cuv,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,cuv,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1AD_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 19);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; CL r=OLD,cvl,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1AD_EvRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,buf,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1AD_EvChange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,sub,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,sub,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1AD_EvByVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; SV r=OLD,svl,sto,No ; CE r=OLD,buf,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1AD_Manual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; MS r=OLD,man,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,man,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1AD_ProcCuNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; XC1 x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1AD_ProcCuSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,sub,sto,No ; XC1 x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,sub,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1AD_AssignValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 26);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.VW x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E1.AD! x=OLD,buf,sto,No r=OLD,avw,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_E1AD_AssignModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 27);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM x=OLD,amt,sto,No r=OLD,amt,sto,No ; T.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E1.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,amt,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_TM_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'T.M', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_TM_ValV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'T.M', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M! x=OLD,buf,sto,No r=OLD,val,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,val,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,val,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_TM_ValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'T.M', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.VW x=OLD,buf,sto,No r=OLD,buf,vlw,No ; T.M! x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_TM_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'T.M', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M! x=OLD,buf,sto,No r=OLD,asg,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,asg,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,asg,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_TM_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'T.M', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M! x=OLD,buf,sto,No r=OLD,sto,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,sto,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,sto,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_TM_Find()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'T.M', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M! x=OLD,buf,sto,No r=OLD,sto,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,sto,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,sto,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_TM_SetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'T.M', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M! x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E1.M x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E1.AM x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt}');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_TM_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'T.M', 8);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_TM_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'T.M', 9);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_TM_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'T.M', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M! x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,Yes');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_TM_TestField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'T.M', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_TM_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'T.M', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M! x=OLD,buf,sto,No r=OLD,,,No ; E1.M x=OLD,buf,sto,No r=OLD,,,No ; E1.AM x=OLD,buf,sto,No r=OLD,,,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_TM_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'T.M', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M! x=OLD,buf,sto,No r=OLD,trf,trf,No ; E1.M x=OLD,buf,sto,No r=OLD,trf,trf,No ; E1.AM x=OLD,buf,sto,No r=OLD,trf,trf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_TM_Proc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'T.M', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; P x=OLD,buf,sto,No r=OLD,tpr,sto,No ; T.M! x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,tpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_TM_ProcUnq()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'T.M', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; P x=OLD,buf,sto,No r=OLD,tpr,sto,No ; T.M! x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,tpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_TM_CuVarNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'T.M', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_TM_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'T.M', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; CV r=OLD,cuv,sto,No ; T.M! x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,cuv,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_TM_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'T.M', 19);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; CL r=OLD,cvl,sto,No ; T.M! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_TM_EvRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'T.M', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,buf,sto,No ; T.M! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_TM_EvChange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'T.M', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,sub,sto,No ; T.M! x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,sub,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_TM_EvByVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'T.M', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; SV r=OLD,svl,sto,No ; CE r=OLD,buf,sto,No ; T.M! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_TM_Manual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'T.M', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; MS r=OLD,man,sto,No ; T.M! x=OLD,buf,sto,No r=OLD,man,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,man,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,man,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_TM_ProcCuNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'T.M', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; PC x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_TM_ProcCuSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'T.M', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,sub,sto,No ; PC x=OLD,buf,sto,No r=OLD,sub,sto,No ; T.M! x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,sub,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_TM_AssignValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'T.M', 26);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.VW x=OLD,buf,sto,No r=OLD,avw,vlw,No ; T.M! x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E1.M x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E1.AM x=OLD,buf,sto,No r=OLD,avw,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_TM_AssignModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'T.M', 27);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM x=OLD,amt,sto,No r=OLD,amt,sto,No ; T.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E1.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E1.AM x=OLD,amt,sto,No r=OLD,amt,sto,No ; T.M! x=OLD,buf,sto,No r=OLD,amt,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,amt,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,amt,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1BM_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.BM', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM! x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1BM_ValV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.BM', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM! x=OLD,buf,sto,No r=OLD,val,sto,No ; T.M x=OLD,buf,sto,No r=OLD,val,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,val,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,val,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1BM_ValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.BM', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.VW x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E1.BM! x=OLD,buf,sto,No r=OLD,buf,vlw,No ; T.M x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1BM_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.BM', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM! x=OLD,buf,sto,No r=OLD,asg,sto,No ; T.M x=OLD,buf,sto,No r=OLD,asg,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,asg,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,asg,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1BM_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.BM', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM! x=OLD,buf,sto,No r=OLD,sto,sto,No ; T.M x=OLD,buf,sto,No r=OLD,sto,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,sto,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,sto,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1BM_Find()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.BM', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM! x=OLD,buf,sto,No r=OLD,sto,sto,No ; T.M x=OLD,buf,sto,No r=OLD,sto,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,sto,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,sto,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1BM_SetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.BM', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM! x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; T.M x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E1.M x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E1.AM x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt}');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1BM_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.BM', 8);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM! x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1BM_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.BM', 9);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM! x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1BM_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.BM', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM! x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,Yes');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1BM_TestField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.BM', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM! x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1BM_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.BM', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM! x=OLD,buf,sto,No r=OLD,,,No ; T.M x=OLD,buf,sto,No r=OLD,,,No ; E1.M x=OLD,buf,sto,No r=OLD,,,No ; E1.AM x=OLD,buf,sto,No r=OLD,,,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1BM_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.BM', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM! x=OLD,buf,sto,No r=OLD,trf,trf,No ; T.M x=OLD,buf,sto,No r=OLD,trf,trf,No ; E1.M x=OLD,buf,sto,No r=OLD,trf,trf,No ; E1.AM x=OLD,buf,sto,No r=OLD,trf,trf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1BM_Proc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.BM', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; XP1 x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.BM! x=OLD,buf,sto,No r=OLD,xpr,sto,No ; T.M x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,xpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1BM_ProcUnq()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.BM', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; XP1 x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.BM! x=OLD,buf,sto,No r=OLD,xpr,sto,No ; T.M x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,xpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1BM_TableProc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.BM', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; P x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E1.BM! x=OLD,buf,sto,No r=OLD,tpr,sto,No ; T.M x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,tpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1BM_CuVarNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.BM', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM! x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1BM_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.BM', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; CV r=OLD,cuv,sto,No ; E1.BM! x=OLD,buf,sto,No r=OLD,cuv,sto,No ; T.M x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,cuv,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1BM_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.BM', 19);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; CL r=OLD,cvl,sto,No ; E1.BM! x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1BM_EvRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.BM', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,buf,sto,No ; E1.BM! x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1BM_EvChange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.BM', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,sub,sto,No ; E1.BM! x=OLD,buf,sto,No r=OLD,sub,sto,No ; T.M x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,sub,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1BM_EvByVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.BM', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; SV r=OLD,svl,sto,No ; CE r=OLD,buf,sto,No ; E1.BM! x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1BM_Manual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.BM', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; MS r=OLD,man,sto,No ; E1.BM! x=OLD,buf,sto,No r=OLD,man,sto,No ; T.M x=OLD,buf,sto,No r=OLD,man,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,man,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,man,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1BM_ProcCuNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.BM', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; XC1 x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM! x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1BM_ProcCuSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.BM', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,sub,sto,No ; XC1 x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.BM! x=OLD,buf,sto,No r=OLD,sub,sto,No ; T.M x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,sub,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1BM_AssignValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.BM', 26);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.VW x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E1.BM! x=OLD,buf,sto,No r=OLD,avw,vlw,No ; T.M x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E1.M x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E1.AM x=OLD,buf,sto,No r=OLD,avw,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1BM_AssignModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.BM', 27);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM x=OLD,amt,sto,No r=OLD,amt,sto,No ; T.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E1.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E1.AM x=OLD,amt,sto,No r=OLD,amt,sto,No ; E1.BM! x=OLD,buf,sto,No r=OLD,amt,sto,No ; T.M x=OLD,buf,sto,No r=OLD,amt,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,amt,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,amt,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1M_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.M', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1M_ValV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.M', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M! x=OLD,buf,sto,No r=OLD,val,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,val,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1M_ValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.M', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.VW x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E1.M! x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1M_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.M', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M! x=OLD,buf,sto,No r=OLD,asg,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,asg,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1M_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.M', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M! x=OLD,buf,sto,No r=OLD,sto,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,sto,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1M_Find()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.M', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M! x=OLD,buf,sto,No r=OLD,sto,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,sto,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1M_SetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.M', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M! x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E1.AM x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt}');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1M_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.M', 8);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1M_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.M', 9);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1M_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.M', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M! x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,Yes');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1M_TestField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.M', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1M_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.M', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M! x=OLD,buf,sto,No r=OLD,,,No ; E1.AM x=OLD,buf,sto,No r=OLD,,,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1M_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.M', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M! x=OLD,buf,sto,No r=OLD,trf,trf,No ; E1.AM x=OLD,buf,sto,No r=OLD,trf,trf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1M_Proc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.M', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; XP1 x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.M! x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,xpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1M_ProcUnq()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.M', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; XP1 x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.M! x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,xpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1M_TableProc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.M', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; P x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E1.M! x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,tpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1M_CuVarNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.M', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1M_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.M', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; CV r=OLD,cuv,sto,No ; E1.M! x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,cuv,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1M_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.M', 19);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; CL r=OLD,cvl,sto,No ; E1.M! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1M_EvRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.M', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,buf,sto,No ; E1.M! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1M_EvChange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.M', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,sub,sto,No ; E1.M! x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,sub,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1M_EvByVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.M', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; SV r=OLD,svl,sto,No ; CE r=OLD,buf,sto,No ; E1.M! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1M_Manual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.M', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; MS r=OLD,man,sto,No ; E1.M! x=OLD,buf,sto,No r=OLD,man,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,man,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1M_ProcCuNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.M', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; XC1 x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1M_ProcCuSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.M', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,sub,sto,No ; XC1 x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.M! x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,sub,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1M_AssignValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.M', 26);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.VW x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E1.M! x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E1.AM x=OLD,buf,sto,No r=OLD,avw,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1M_AssignModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.M', 27);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM x=OLD,amt,sto,No r=OLD,amt,sto,No ; T.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E1.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E1.AM x=OLD,amt,sto,No r=OLD,amt,sto,No ; E1.M! x=OLD,buf,sto,No r=OLD,amt,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,amt,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1AM_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.AM', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM! x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1AM_ValV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.AM', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM! x=OLD,buf,sto,No r=OLD,val,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1AM_ValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.AM', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.VW x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E1.AM! x=OLD,buf,sto,No r=OLD,buf,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1AM_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.AM', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM! x=OLD,buf,sto,No r=OLD,asg,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1AM_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.AM', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM! x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1AM_Find()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.AM', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM! x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1AM_SetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.AM', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM! x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt}');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1AM_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.AM', 8);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM! x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1AM_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.AM', 9);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM! x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1AM_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.AM', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM! x=OLD,buf,sto,No r=OLD,buf,sto,Yes');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1AM_TestField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.AM', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM! x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1AM_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.AM', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM! x=OLD,buf,sto,No r=OLD,,,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1AM_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.AM', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM! x=OLD,buf,sto,No r=OLD,trf,trf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1AM_Proc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.AM', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; XP1 x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.AM! x=OLD,buf,sto,No r=OLD,xpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1AM_ProcUnq()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.AM', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; XP1 x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.AM! x=OLD,buf,sto,No r=OLD,xpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1AM_TableProc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.AM', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; P x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E1.AM! x=OLD,buf,sto,No r=OLD,tpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1AM_CuVarNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.AM', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM! x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1AM_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.AM', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; CV r=OLD,cuv,sto,No ; E1.AM! x=OLD,buf,sto,No r=OLD,cuv,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1AM_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.AM', 19);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; CL r=OLD,cvl,sto,No ; E1.AM! x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1AM_EvRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.AM', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,buf,sto,No ; E1.AM! x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1AM_EvChange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.AM', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,sub,sto,No ; E1.AM! x=OLD,buf,sto,No r=OLD,sub,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1AM_EvByVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.AM', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; SV r=OLD,svl,sto,No ; CE r=OLD,buf,sto,No ; E1.AM! x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1AM_Manual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.AM', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; MS r=OLD,man,sto,No ; E1.AM! x=OLD,buf,sto,No r=OLD,man,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1AM_ProcCuNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.AM', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; XC1 x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM! x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1AM_ProcCuSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.AM', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,sub,sto,No ; XC1 x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.AM! x=OLD,buf,sto,No r=OLD,sub,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1AM_AssignValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.AM', 26);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.VW x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E1.AM! x=OLD,buf,sto,No r=OLD,avw,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_E1AM_AssignModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E1.AM', 27);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM x=OLD,amt,sto,No r=OLD,amt,sto,No ; T.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E1.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E1.AM x=OLD,amt,sto,No r=OLD,amt,sto,No ; E1.AM! x=OLD,buf,sto,No r=OLD,amt,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_TR_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'T.R', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R! x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_TR_ValV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'T.R', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R! x=OLD,buf,sto,No r=REN,val,sto,No ; E1.R x=OLD,buf,sto,No r=REN,val,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,val,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_TR_ValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'T.R', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; T.VW x=OLD,buf,sto,No r=REN,buf,vlw,No ; T.R! x=OLD,buf,sto,No r=REN,buf,vlw,No ; E1.R x=OLD,buf,sto,No r=REN,buf,vlw,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_TR_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'T.R', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R! x=OLD,buf,sto,No r=REN,asg,sto,No ; E1.R x=OLD,buf,sto,No r=REN,asg,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,asg,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_TR_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'T.R', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R! x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_TR_Find()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'T.R', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R! x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_TR_SetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'T.R', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R! x=OLD,buf,sto,No,{V: flt} r=REN,buf,sto,No,{V: flt} ; E1.R x=OLD,buf,sto,No,{V: flt} r=REN,buf,sto,No,{V: flt} ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_TR_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'T.R', 8);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R! x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_TR_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'T.R', 9);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.BM x=REN,buf,sto,No r=REN,buf,sto,No ; T.M x=REN,buf,sto,No r=REN,buf,sto,No ; E1.M x=REN,buf,sto,No r=REN,buf,sto,No ; T.R! x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_TR_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'T.R', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R! x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_TR_TestField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'T.R', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R! x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_TR_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'T.R', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R! x=OLD,buf,sto,No r=REN,,,No ; E1.R x=OLD,buf,sto,No r=REN,,,No ; E1.AR x=OLD,buf,sto,No r=REN,,,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_TR_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'T.R', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R! x=OLD,buf,sto,No r=REN,trf,trf,No ; E1.R x=OLD,buf,sto,No r=REN,trf,trf,No ; E1.AR x=OLD,buf,sto,No r=REN,trf,trf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_TR_Proc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'T.R', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; P x=OLD,buf,sto,No r=REN,tpr,sto,No ; T.R! x=OLD,buf,sto,No r=REN,tpr,sto,No ; E1.R x=OLD,buf,sto,No r=REN,tpr,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,tpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_TR_ProcUnq()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'T.R', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; P x=OLD,buf,sto,No r=REN,tpr,sto,No ; T.R! x=OLD,buf,sto,No r=REN,tpr,sto,No ; E1.R x=OLD,buf,sto,No r=REN,tpr,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,tpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_TR_CuVarNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'T.R', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R! x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_TR_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'T.R', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; CV r=REN,cuv,sto,No ; T.R! x=OLD,buf,sto,No r=REN,cuv,sto,No ; E1.R x=OLD,buf,sto,No r=REN,cuv,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,cuv,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_TR_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'T.R', 19);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; CL r=REN,cvl,sto,No ; T.R! x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_TR_EvRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'T.R', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; S r=REN,buf,sto,No ; T.R! x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_TR_EvChange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'T.R', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; S r=REN,sub,sto,No ; T.R! x=OLD,buf,sto,No r=REN,sub,sto,No ; E1.R x=OLD,buf,sto,No r=REN,sub,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,sub,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_TR_EvByVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'T.R', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; SV r=REN,svl,sto,No ; CE r=REN,buf,sto,No ; T.R! x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_TR_Manual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'T.R', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; MS r=REN,man,sto,No ; T.R! x=OLD,buf,sto,No r=REN,man,sto,No ; E1.R x=OLD,buf,sto,No r=REN,man,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,man,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_TR_ProcCuNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'T.R', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; PC x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R! x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_TR_ProcCuSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'T.R', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; S r=REN,sub,sto,No ; PC x=OLD,buf,sto,No r=REN,sub,sto,No ; T.R! x=OLD,buf,sto,No r=REN,sub,sto,No ; E1.R x=OLD,buf,sto,No r=REN,sub,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,sub,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_TR_AssignValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'T.R', 26);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; T.VW x=OLD,buf,sto,No r=REN,avw,vlw,No ; T.R! x=OLD,buf,sto,No r=REN,avw,vlw,No ; E1.R x=OLD,buf,sto,No r=REN,avw,vlw,No ; E1.AR x=OLD,buf,sto,No r=REN,avw,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_TR_AssignModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'T.R', 27);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.BM x=REN,amt,sto,No r=REN,amt,sto,No ; T.M x=REN,amt,sto,No r=REN,amt,sto,No ; E1.M x=REN,amt,sto,No r=REN,amt,sto,No ; T.R! x=OLD,buf,sto,No r=REN,amt,sto,No ; E1.R x=OLD,buf,sto,No r=REN,amt,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,amt,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1BR_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.BR', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.BR! x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1BR_ValV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.BR', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.BR! x=OLD,buf,sto,No r=REN,val,sto,No ; T.R x=OLD,buf,sto,No r=REN,val,sto,No ; E1.R x=OLD,buf,sto,No r=REN,val,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,val,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1BR_ValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.BR', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.VW x=OLD,buf,sto,No r=REN,buf,vlw,No ; E1.BR! x=OLD,buf,sto,No r=REN,buf,vlw,No ; T.R x=OLD,buf,sto,No r=REN,buf,vlw,No ; E1.R x=OLD,buf,sto,No r=REN,buf,vlw,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1BR_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.BR', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.BR! x=OLD,buf,sto,No r=REN,asg,sto,No ; T.R x=OLD,buf,sto,No r=REN,asg,sto,No ; E1.R x=OLD,buf,sto,No r=REN,asg,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,asg,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1BR_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.BR', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.BR! x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1BR_Find()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.BR', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.BR! x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1BR_SetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.BR', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.BR! x=OLD,buf,sto,No,{V: flt} r=REN,buf,sto,No,{V: flt} ; T.R x=OLD,buf,sto,No,{V: flt} r=REN,buf,sto,No,{V: flt} ; E1.R x=OLD,buf,sto,No,{V: flt} r=REN,buf,sto,No,{V: flt} ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1BR_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.BR', 8);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.BR! x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1BR_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.BR', 9);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.BM x=REN,buf,sto,No r=REN,buf,sto,No ; T.M x=REN,buf,sto,No r=REN,buf,sto,No ; E1.M x=REN,buf,sto,No r=REN,buf,sto,No ; E1.BR! x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1BR_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.BR', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.BR! x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1BR_TestField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.BR', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.BR! x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1BR_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.BR', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.BR! x=OLD,buf,sto,No r=REN,,,No ; T.R x=OLD,buf,sto,No r=REN,,,No ; E1.R x=OLD,buf,sto,No r=REN,,,No ; E1.AR x=OLD,buf,sto,No r=REN,,,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1BR_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.BR', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.BR! x=OLD,buf,sto,No r=REN,trf,trf,No ; T.R x=OLD,buf,sto,No r=REN,trf,trf,No ; E1.R x=OLD,buf,sto,No r=REN,trf,trf,No ; E1.AR x=OLD,buf,sto,No r=REN,trf,trf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1BR_Proc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.BR', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; XP1 x=OLD,buf,sto,No r=REN,xpr,sto,No ; E1.BR! x=OLD,buf,sto,No r=REN,xpr,sto,No ; T.R x=OLD,buf,sto,No r=REN,xpr,sto,No ; E1.R x=OLD,buf,sto,No r=REN,xpr,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,xpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1BR_ProcUnq()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.BR', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; XP1 x=OLD,buf,sto,No r=REN,xpr,sto,No ; E1.BR! x=OLD,buf,sto,No r=REN,xpr,sto,No ; T.R x=OLD,buf,sto,No r=REN,xpr,sto,No ; E1.R x=OLD,buf,sto,No r=REN,xpr,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,xpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1BR_TableProc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.BR', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; P x=OLD,buf,sto,No r=REN,tpr,sto,No ; E1.BR! x=OLD,buf,sto,No r=REN,tpr,sto,No ; T.R x=OLD,buf,sto,No r=REN,tpr,sto,No ; E1.R x=OLD,buf,sto,No r=REN,tpr,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,tpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1BR_CuVarNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.BR', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.BR! x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1BR_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.BR', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; CV r=REN,cuv,sto,No ; E1.BR! x=OLD,buf,sto,No r=REN,cuv,sto,No ; T.R x=OLD,buf,sto,No r=REN,cuv,sto,No ; E1.R x=OLD,buf,sto,No r=REN,cuv,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,cuv,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1BR_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.BR', 19);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; CL r=REN,cvl,sto,No ; E1.BR! x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1BR_EvRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.BR', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; S r=REN,buf,sto,No ; E1.BR! x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1BR_EvChange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.BR', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; S r=REN,sub,sto,No ; E1.BR! x=OLD,buf,sto,No r=REN,sub,sto,No ; T.R x=OLD,buf,sto,No r=REN,sub,sto,No ; E1.R x=OLD,buf,sto,No r=REN,sub,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,sub,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1BR_EvByVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.BR', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; SV r=REN,svl,sto,No ; CE r=REN,buf,sto,No ; E1.BR! x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1BR_Manual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.BR', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; MS r=REN,man,sto,No ; E1.BR! x=OLD,buf,sto,No r=REN,man,sto,No ; T.R x=OLD,buf,sto,No r=REN,man,sto,No ; E1.R x=OLD,buf,sto,No r=REN,man,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,man,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1BR_ProcCuNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.BR', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; XC1 x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.BR! x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1BR_ProcCuSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.BR', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; S r=REN,sub,sto,No ; XC1 x=OLD,buf,sto,No r=REN,sub,sto,No ; E1.BR! x=OLD,buf,sto,No r=REN,sub,sto,No ; T.R x=OLD,buf,sto,No r=REN,sub,sto,No ; E1.R x=OLD,buf,sto,No r=REN,sub,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,sub,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1BR_AssignValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.BR', 26);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.VW x=OLD,buf,sto,No r=REN,avw,vlw,No ; E1.BR! x=OLD,buf,sto,No r=REN,avw,vlw,No ; T.R x=OLD,buf,sto,No r=REN,avw,vlw,No ; E1.R x=OLD,buf,sto,No r=REN,avw,vlw,No ; E1.AR x=OLD,buf,sto,No r=REN,avw,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1BR_AssignModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.BR', 27);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.BM x=REN,amt,sto,No r=REN,amt,sto,No ; T.M x=REN,amt,sto,No r=REN,amt,sto,No ; E1.M x=REN,amt,sto,No r=REN,amt,sto,No ; E1.BR! x=OLD,buf,sto,No r=REN,amt,sto,No ; T.R x=OLD,buf,sto,No r=REN,amt,sto,No ; E1.R x=OLD,buf,sto,No r=REN,amt,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,amt,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1R_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.R', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R! x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1R_ValV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.R', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R! x=OLD,buf,sto,No r=REN,val,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,val,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1R_ValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.R', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; T.VW x=OLD,buf,sto,No r=REN,buf,vlw,No ; E1.R! x=OLD,buf,sto,No r=REN,buf,vlw,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1R_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.R', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R! x=OLD,buf,sto,No r=REN,asg,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,asg,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1R_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.R', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R! x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1R_Find()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.R', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R! x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1R_SetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.R', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R! x=OLD,buf,sto,No,{V: flt} r=REN,buf,sto,No,{V: flt} ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1R_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.R', 8);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R! x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1R_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.R', 9);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.BM x=REN,buf,sto,No r=REN,buf,sto,No ; T.M x=REN,buf,sto,No r=REN,buf,sto,No ; E1.M x=REN,buf,sto,No r=REN,buf,sto,No ; E1.R! x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1R_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.R', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R! x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1R_TestField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.R', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R! x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1R_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.R', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R! x=OLD,buf,sto,No r=REN,,,No ; E1.AR x=OLD,buf,sto,No r=REN,,,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1R_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.R', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R! x=OLD,buf,sto,No r=REN,trf,trf,No ; E1.AR x=OLD,buf,sto,No r=REN,trf,trf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1R_Proc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.R', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; XP1 x=OLD,buf,sto,No r=REN,xpr,sto,No ; E1.R! x=OLD,buf,sto,No r=REN,xpr,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,xpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1R_ProcUnq()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.R', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; XP1 x=OLD,buf,sto,No r=REN,xpr,sto,No ; E1.R! x=OLD,buf,sto,No r=REN,xpr,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,xpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1R_TableProc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.R', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; P x=OLD,buf,sto,No r=REN,tpr,sto,No ; E1.R! x=OLD,buf,sto,No r=REN,tpr,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,tpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1R_CuVarNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.R', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R! x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1R_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.R', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; CV r=REN,cuv,sto,No ; E1.R! x=OLD,buf,sto,No r=REN,cuv,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,cuv,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1R_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.R', 19);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; CL r=REN,cvl,sto,No ; E1.R! x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1R_EvRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.R', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; S r=REN,buf,sto,No ; E1.R! x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1R_EvChange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.R', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; S r=REN,sub,sto,No ; E1.R! x=OLD,buf,sto,No r=REN,sub,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,sub,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1R_EvByVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.R', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; SV r=REN,svl,sto,No ; CE r=REN,buf,sto,No ; E1.R! x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1R_Manual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.R', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; MS r=REN,man,sto,No ; E1.R! x=OLD,buf,sto,No r=REN,man,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,man,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1R_ProcCuNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.R', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; XC1 x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R! x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1R_ProcCuSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.R', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; S r=REN,sub,sto,No ; XC1 x=OLD,buf,sto,No r=REN,sub,sto,No ; E1.R! x=OLD,buf,sto,No r=REN,sub,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,sub,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1R_AssignValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.R', 26);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; T.VW x=OLD,buf,sto,No r=REN,avw,vlw,No ; E1.R! x=OLD,buf,sto,No r=REN,avw,vlw,No ; E1.AR x=OLD,buf,sto,No r=REN,avw,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1R_AssignModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.R', 27);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.BM x=REN,amt,sto,No r=REN,amt,sto,No ; T.M x=REN,amt,sto,No r=REN,amt,sto,No ; E1.M x=REN,amt,sto,No r=REN,amt,sto,No ; E1.R! x=OLD,buf,sto,No r=REN,amt,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,amt,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1AR_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.AR', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR! x=OLD,buf,sto,No r=REN,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1AR_ValV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.AR', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR! x=OLD,buf,sto,No r=REN,val,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1AR_ValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.AR', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.VW x=OLD,buf,sto,No r=REN,buf,vlw,No ; E1.AR! x=OLD,buf,sto,No r=REN,buf,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1AR_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.AR', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR! x=OLD,buf,sto,No r=REN,asg,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1AR_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.AR', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR! x=OLD,buf,sto,No r=REN,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1AR_Find()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.AR', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR! x=OLD,buf,sto,No r=REN,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1AR_SetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.AR', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR! x=OLD,buf,sto,No,{V: flt} r=REN,buf,sto,No,{V: flt}');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1AR_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.AR', 8);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR! x=OLD,buf,sto,No r=REN,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1AR_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.AR', 9);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.BM x=REN,buf,sto,No r=REN,buf,sto,No ; T.M x=REN,buf,sto,No r=REN,buf,sto,No ; E1.M x=REN,buf,sto,No r=REN,buf,sto,No ; E1.AM x=REN,buf,sto,No r=REN,buf,sto,No ; E1.AR! x=OLD,buf,sto,No r=REN,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1AR_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.AR', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR! x=OLD,buf,sto,No r=REN,buf,sto,Yes');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1AR_TestField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.AR', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR! x=OLD,buf,sto,No r=REN,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1AR_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.AR', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR! x=OLD,buf,sto,No r=REN,,,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1AR_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.AR', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR! x=OLD,buf,sto,No r=REN,trf,trf,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1AR_Proc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.AR', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No ; XP1 x=OLD,buf,sto,No r=REN,xpr,sto,No ; E1.AR! x=OLD,buf,sto,No r=REN,xpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1AR_ProcUnq()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.AR', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No ; XP1 x=OLD,buf,sto,No r=REN,xpr,sto,No ; E1.AR! x=OLD,buf,sto,No r=REN,xpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1AR_TableProc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.AR', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No ; P x=OLD,buf,sto,No r=REN,tpr,sto,No ; E1.AR! x=OLD,buf,sto,No r=REN,tpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1AR_CuVarNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.AR', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR! x=OLD,buf,sto,No r=REN,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1AR_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.AR', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No ; CV r=REN,cuv,sto,No ; E1.AR! x=OLD,buf,sto,No r=REN,cuv,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1AR_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.AR', 19);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No ; CL r=REN,cvl,sto,No ; E1.AR! x=OLD,buf,sto,No r=REN,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1AR_EvRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.AR', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No ; S r=REN,buf,sto,No ; E1.AR! x=OLD,buf,sto,No r=REN,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1AR_EvChange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.AR', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No ; S r=REN,sub,sto,No ; E1.AR! x=OLD,buf,sto,No r=REN,sub,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1AR_EvByVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.AR', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No ; SV r=REN,svl,sto,No ; CE r=REN,buf,sto,No ; E1.AR! x=OLD,buf,sto,No r=REN,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1AR_Manual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.AR', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No ; MS r=REN,man,sto,No ; E1.AR! x=OLD,buf,sto,No r=REN,man,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1AR_ProcCuNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.AR', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No ; XC1 x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR! x=OLD,buf,sto,No r=REN,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1AR_ProcCuSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.AR', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No ; S r=REN,sub,sto,No ; XC1 x=OLD,buf,sto,No r=REN,sub,sto,No ; E1.AR! x=OLD,buf,sto,No r=REN,sub,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1AR_AssignValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.AR', 26);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.VW x=OLD,buf,sto,No r=REN,avw,vlw,No ; E1.AR! x=OLD,buf,sto,No r=REN,avw,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_E1AR_AssignModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E1.AR', 27);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BR x=OLD,buf,sto,No r=REN,buf,sto,No ; T.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.R x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.AR x=OLD,buf,sto,No r=REN,buf,sto,No ; E1.BM x=REN,amt,sto,No r=REN,amt,sto,No ; T.M x=REN,amt,sto,No r=REN,amt,sto,No ; E1.M x=REN,amt,sto,No r=REN,amt,sto,No ; E1.AM x=REN,amt,sto,No r=REN,amt,sto,No ; E1.AR! x=OLD,buf,sto,No r=REN,amt,sto,No');
        Observer.Verify();
    end;
}
