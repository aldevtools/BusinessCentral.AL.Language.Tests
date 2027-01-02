// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160); the set's Log codeunit (SingleInstance), Tbl, Doer, Subs, Manual and table extensions
//   (XRecRecMethods*Objects/Ext/Subs.al here and Xrt*.al in the xapp folders).
// Probe (al-runner issue 6924): what xRec holds in the insert, delete, modify and rename triggers after code in an earlier
//   trigger, or in the same trigger, ran a method on Rec. One test is one act at one trigger position: the table's own
//   trigger, or OnBefore, On or OnAfter of each table extension. Every trigger logs xRec and Rec (K, V, W, the FlowField F
//   and GetFilters) on entry, and again after the act ("!"). The test runs the operation on a stored row K='OLD', V='sto',
//   W='sto', with V (and for Insert K='NEW', W) set to 'buf' in the buffer before the call.
//   Set: O1: table in XApp A (tests/al-language-xapp-a), one table extension in XApp B. Insert(true) and Delete(true).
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

codeunit 78975 "XRT O1 Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "XRT O1 Log";

    local procedure Run(Op: Integer; Pos: Text; Act: Integer)
    var
        R: Record "XRT O1 Tbl";
        ManSub: Codeunit "XRT O1 Manual";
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

    procedure DoOp(var R: Record "XRT O1 Tbl"; Op: Integer)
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
    procedure O1_Ins_TI_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_TI_ValV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,val,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,val,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,val,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_TI_ValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.VW x=NEW,buf,buf,No r=NEW,buf,vlw,No ; T.I! x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_TI_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,asg,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,asg,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,asg,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_TI_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_TI_Find()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_TI_SetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I! x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; E1.I x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; E1.AI x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt}');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_TI_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'T.I', 8);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('err|text', 'You cannot change the value of the SystemId field.\\Table: XRT O1 Tbl\\Identification fields and values:\K=''NEW''');
        Observer.Expect('err|code', '19@1438');
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_TI_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'T.I', 9);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('err|text', 'You cannot change the value of the SystemId field.\\Table: XRT O1 Tbl\\Identification fields and values:\K=''NEW''');
        Observer.Expect('err|code', '19@1438');
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BM x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.M x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.M x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_TI_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_TI_TestField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_TI_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,,,No ; E1.I x=NEW,buf,buf,No r=NEW,,,No ; E1.AI x=NEW,buf,buf,No r=NEW,,,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_TI_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,trf,trf,No ; E1.I x=NEW,buf,buf,No r=NEW,trf,trf,No ; E1.AI x=NEW,buf,buf,No r=NEW,trf,trf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_TI_Proc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; P x=NEW,buf,buf,No r=NEW,tpr,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,tpr,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_TI_ProcUnq()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; P x=NEW,buf,buf,No r=NEW,tpr,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,tpr,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_TI_CuVarNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_TI_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; CV r=NEW,cuv,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,cuv,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,cuv,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,cuv,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_TI_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 19);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; CL r=NEW,cvl,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_TI_EvRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; S r=NEW,buf,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_TI_EvChange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; S r=NEW,sub,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,sub,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,sub,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,sub,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_TI_EvByVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; SV r=NEW,svl,buf,No ; CE r=NEW,buf,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_TI_Manual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; MS r=NEW,man,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,man,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,man,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,man,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_TI_ProcCuNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; PC x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_TI_ProcCuSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; S r=NEW,sub,buf,No ; PC x=NEW,buf,buf,No r=NEW,sub,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,sub,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,sub,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,sub,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_TI_AssignValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 26);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.VW x=NEW,buf,buf,No r=NEW,avw,vlw,No ; T.I! x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E1.I x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E1.AI x=NEW,buf,buf,No r=NEW,avw,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_TI_AssignModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'T.I', 27);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('err|text', 'You cannot change the value of the SystemId field.\\Table: XRT O1 Tbl\\Identification fields and values:\K=''NEW''');
        Observer.Expect('err|code', '19@1438');
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BM x=NEW,amt,buf,No r=NEW,amt,buf,No ; T.M x=NEW,amt,buf,No r=NEW,amt,buf,No ; E1.M x=NEW,amt,buf,No r=NEW,amt,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1BI_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1BI_ValV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,val,buf,No ; T.I x=NEW,buf,buf,No r=NEW,val,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,val,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,val,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1BI_ValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.VW x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E1.BI! x=NEW,buf,buf,No r=NEW,buf,vlw,No ; T.I x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1BI_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,asg,buf,No ; T.I x=NEW,buf,buf,No r=NEW,asg,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,asg,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,asg,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1BI_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1BI_Find()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1BI_SetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BI! x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; T.I x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; E1.I x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; E1.AI x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt}');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1BI_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'E1.BI', 8);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('err|text', 'You cannot change the value of the SystemId field.\\Table: XRT O1 Tbl\\Identification fields and values:\K=''NEW''');
        Observer.Expect('err|code', '19@1438');
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1BI_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'E1.BI', 9);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('err|text', 'You cannot change the value of the SystemId field.\\Table: XRT O1 Tbl\\Identification fields and values:\K=''NEW''');
        Observer.Expect('err|code', '19@1438');
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BM x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.M x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.M x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1BI_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1BI_TestField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1BI_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,,,No ; T.I x=NEW,buf,buf,No r=NEW,,,No ; E1.I x=NEW,buf,buf,No r=NEW,,,No ; E1.AI x=NEW,buf,buf,No r=NEW,,,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1BI_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,trf,trf,No ; T.I x=NEW,buf,buf,No r=NEW,trf,trf,No ; E1.I x=NEW,buf,buf,No r=NEW,trf,trf,No ; E1.AI x=NEW,buf,buf,No r=NEW,trf,trf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1BI_Proc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; XP1 x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,xpr,buf,No ; T.I x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,xpr,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1BI_ProcUnq()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; XP1 x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,xpr,buf,No ; T.I x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,xpr,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1BI_TableProc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; P x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,tpr,buf,No ; T.I x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,tpr,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1BI_CuVarNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1BI_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; CV r=NEW,cuv,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,cuv,buf,No ; T.I x=NEW,buf,buf,No r=NEW,cuv,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,cuv,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,cuv,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1BI_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 19);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; CL r=NEW,cvl,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1BI_EvRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; S r=NEW,buf,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1BI_EvChange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; S r=NEW,sub,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,sub,buf,No ; T.I x=NEW,buf,buf,No r=NEW,sub,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,sub,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,sub,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1BI_EvByVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; SV r=NEW,svl,buf,No ; CE r=NEW,buf,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1BI_Manual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; MS r=NEW,man,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,man,buf,No ; T.I x=NEW,buf,buf,No r=NEW,man,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,man,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,man,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1BI_ProcCuNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; XC1 x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1BI_ProcCuSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; S r=NEW,sub,buf,No ; XC1 x=NEW,buf,buf,No r=NEW,sub,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,sub,buf,No ; T.I x=NEW,buf,buf,No r=NEW,sub,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,sub,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,sub,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1BI_AssignValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 26);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.VW x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E1.BI! x=NEW,buf,buf,No r=NEW,avw,vlw,No ; T.I x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E1.I x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E1.AI x=NEW,buf,buf,No r=NEW,avw,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1BI_AssignModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'E1.BI', 27);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('err|text', 'You cannot change the value of the SystemId field.\\Table: XRT O1 Tbl\\Identification fields and values:\K=''NEW''');
        Observer.Expect('err|code', '19@1438');
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BM x=NEW,amt,buf,No r=NEW,amt,buf,No ; T.M x=NEW,amt,buf,No r=NEW,amt,buf,No ; E1.M x=NEW,amt,buf,No r=NEW,amt,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1I_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1I_ValV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,val,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,val,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1I_ValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.VW x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E1.I! x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1I_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,asg,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,asg,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1I_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1I_Find()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1I_SetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I! x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; E1.AI x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt}');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1I_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'E1.I', 8);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('err|text', 'You cannot change the value of the SystemId field.\\Table: XRT O1 Tbl\\Identification fields and values:\K=''NEW''');
        Observer.Expect('err|code', '19@1438');
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1I_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'E1.I', 9);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('err|text', 'You cannot change the value of the SystemId field.\\Table: XRT O1 Tbl\\Identification fields and values:\K=''NEW''');
        Observer.Expect('err|code', '19@1438');
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BM x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.M x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.M x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1I_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1I_TestField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1I_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,,,No ; E1.AI x=NEW,buf,buf,No r=NEW,,,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1I_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,trf,trf,No ; E1.AI x=NEW,buf,buf,No r=NEW,trf,trf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1I_Proc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; XP1 x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,xpr,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1I_ProcUnq()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; XP1 x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,xpr,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1I_TableProc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; P x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,tpr,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1I_CuVarNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1I_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; CV r=NEW,cuv,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,cuv,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,cuv,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1I_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 19);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; CL r=NEW,cvl,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1I_EvRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; S r=NEW,buf,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1I_EvChange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; S r=NEW,sub,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,sub,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,sub,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1I_EvByVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; SV r=NEW,svl,buf,No ; CE r=NEW,buf,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1I_Manual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; MS r=NEW,man,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,man,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,man,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1I_ProcCuNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; XC1 x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1I_ProcCuSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; S r=NEW,sub,buf,No ; XC1 x=NEW,buf,buf,No r=NEW,sub,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,sub,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,sub,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1I_AssignValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 26);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.VW x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E1.I! x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E1.AI x=NEW,buf,buf,No r=NEW,avw,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1I_AssignModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'E1.I', 27);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('err|text', 'You cannot change the value of the SystemId field.\\Table: XRT O1 Tbl\\Identification fields and values:\K=''NEW''');
        Observer.Expect('err|code', '19@1438');
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BM x=NEW,amt,buf,No r=NEW,amt,buf,No ; T.M x=NEW,amt,buf,No r=NEW,amt,buf,No ; E1.M x=NEW,amt,buf,No r=NEW,amt,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1AI_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1AI_ValV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,val,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1AI_ValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.VW x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E1.AI! x=NEW,buf,buf,No r=NEW,buf,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1AI_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,asg,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1AI_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1AI_Find()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1AI_SetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI! x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt}');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1AI_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 8);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1AI_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 9);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BM x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.M x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.M x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AM x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1AI_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,buf,buf,Yes');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1AI_TestField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1AI_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,,,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1AI_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,trf,trf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1AI_Proc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; XP1 x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,xpr,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1AI_ProcUnq()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; XP1 x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,xpr,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1AI_TableProc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; P x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,tpr,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1AI_CuVarNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1AI_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; CV r=NEW,cuv,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,cuv,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1AI_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 19);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; CL r=NEW,cvl,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1AI_EvRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; S r=NEW,buf,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1AI_EvChange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; S r=NEW,sub,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,sub,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1AI_EvByVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; SV r=NEW,svl,buf,No ; CE r=NEW,buf,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1AI_Manual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; MS r=NEW,man,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,man,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1AI_ProcCuNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; XC1 x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1AI_ProcCuSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; S r=NEW,sub,buf,No ; XC1 x=NEW,buf,buf,No r=NEW,sub,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,sub,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1AI_AssignValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 26);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.VW x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E1.AI! x=NEW,buf,buf,No r=NEW,avw,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Ins_E1AI_AssignModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 27);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BM x=NEW,amt,buf,No r=NEW,amt,buf,No ; T.M x=NEW,amt,buf,No r=NEW,amt,buf,No ; E1.M x=NEW,amt,buf,No r=NEW,amt,buf,No ; E1.AM x=NEW,amt,buf,No r=NEW,amt,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,amt,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_TD_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_TD_ValV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,val,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,val,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,val,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_TD_ValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.VW x=OLD,buf,sto,No r=OLD,buf,vlw,No ; T.D! x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_TD_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,asg,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,asg,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,asg,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_TD_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,sto,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,sto,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,sto,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_TD_Find()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,sto,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,sto,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,sto,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_TD_SetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D! x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E1.D x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E1.AD x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt}');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_TD_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 8);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_TD_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 9);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_TD_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,Yes');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_TD_TestField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_TD_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,,,No ; E1.D x=OLD,buf,sto,No r=OLD,,,No ; E1.AD x=OLD,buf,sto,No r=OLD,,,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_TD_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,trf,trf,No ; E1.D x=OLD,buf,sto,No r=OLD,trf,trf,No ; E1.AD x=OLD,buf,sto,No r=OLD,trf,trf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_TD_Proc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; P x=OLD,buf,sto,No r=OLD,tpr,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,tpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_TD_ProcUnq()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; P x=OLD,buf,sto,No r=OLD,tpr,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,tpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_TD_CuVarNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_TD_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; CV r=OLD,cuv,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,cuv,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_TD_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 19);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; CL r=OLD,cvl,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_TD_EvRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,buf,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_TD_EvChange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,sub,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,sub,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_TD_EvByVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; SV r=OLD,svl,sto,No ; CE r=OLD,buf,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_TD_Manual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; MS r=OLD,man,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,man,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,man,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,man,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_TD_ProcCuNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; PC x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_TD_ProcCuSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,sub,sto,No ; PC x=OLD,buf,sto,No r=OLD,sub,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,sub,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_TD_AssignValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 26);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.VW x=OLD,buf,sto,No r=OLD,avw,vlw,No ; T.D! x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E1.D x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E1.AD x=OLD,buf,sto,No r=OLD,avw,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_TD_AssignModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 27);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM x=OLD,amt,sto,No r=OLD,amt,sto,No ; T.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E1.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E1.AM x=OLD,amt,sto,No r=OLD,amt,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,amt,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,amt,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,amt,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1BD_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1BD_ValV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,val,sto,No ; T.D x=OLD,buf,sto,No r=OLD,val,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,val,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,val,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1BD_ValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.VW x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E1.BD! x=OLD,buf,sto,No r=OLD,buf,vlw,No ; T.D x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1BD_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,asg,sto,No ; T.D x=OLD,buf,sto,No r=OLD,asg,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,asg,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,asg,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1BD_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,sto,sto,No ; T.D x=OLD,buf,sto,No r=OLD,sto,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,sto,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,sto,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1BD_Find()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,sto,sto,No ; T.D x=OLD,buf,sto,No r=OLD,sto,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,sto,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,sto,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1BD_SetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BD! x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; T.D x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E1.D x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E1.AD x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt}');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1BD_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 8);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1BD_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 9);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1BD_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,Yes');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1BD_TestField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1BD_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,,,No ; T.D x=OLD,buf,sto,No r=OLD,,,No ; E1.D x=OLD,buf,sto,No r=OLD,,,No ; E1.AD x=OLD,buf,sto,No r=OLD,,,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1BD_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,trf,trf,No ; T.D x=OLD,buf,sto,No r=OLD,trf,trf,No ; E1.D x=OLD,buf,sto,No r=OLD,trf,trf,No ; E1.AD x=OLD,buf,sto,No r=OLD,trf,trf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1BD_Proc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; XP1 x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,xpr,sto,No ; T.D x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,xpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1BD_ProcUnq()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; XP1 x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,xpr,sto,No ; T.D x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,xpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1BD_TableProc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; P x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,tpr,sto,No ; T.D x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,tpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1BD_CuVarNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1BD_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; CV r=OLD,cuv,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,cuv,sto,No ; T.D x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,cuv,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1BD_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 19);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; CL r=OLD,cvl,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1BD_EvRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,buf,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1BD_EvChange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,sub,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,sub,sto,No ; T.D x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,sub,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1BD_EvByVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; SV r=OLD,svl,sto,No ; CE r=OLD,buf,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1BD_Manual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; MS r=OLD,man,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,man,sto,No ; T.D x=OLD,buf,sto,No r=OLD,man,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,man,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,man,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1BD_ProcCuNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; XC1 x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1BD_ProcCuSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,sub,sto,No ; XC1 x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,sub,sto,No ; T.D x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,sub,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1BD_AssignValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 26);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.VW x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E1.BD! x=OLD,buf,sto,No r=OLD,avw,vlw,No ; T.D x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E1.D x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E1.AD x=OLD,buf,sto,No r=OLD,avw,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1BD_AssignModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 27);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM x=OLD,amt,sto,No r=OLD,amt,sto,No ; T.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E1.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E1.AM x=OLD,amt,sto,No r=OLD,amt,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,amt,sto,No ; T.D x=OLD,buf,sto,No r=OLD,amt,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,amt,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,amt,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1D_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1D_ValV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,val,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,val,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1D_ValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.VW x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E1.D! x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1D_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,asg,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,asg,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1D_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,sto,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,sto,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1D_Find()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,sto,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,sto,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1D_SetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D! x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E1.AD x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt}');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1D_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 8);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1D_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 9);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1D_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,Yes');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1D_TestField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1D_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,,,No ; E1.AD x=OLD,buf,sto,No r=OLD,,,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1D_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,trf,trf,No ; E1.AD x=OLD,buf,sto,No r=OLD,trf,trf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1D_Proc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; XP1 x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,xpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1D_ProcUnq()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; XP1 x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,xpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1D_TableProc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; P x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,tpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1D_CuVarNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1D_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; CV r=OLD,cuv,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,cuv,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1D_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 19);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; CL r=OLD,cvl,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1D_EvRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,buf,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1D_EvChange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,sub,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,sub,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1D_EvByVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; SV r=OLD,svl,sto,No ; CE r=OLD,buf,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1D_Manual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; MS r=OLD,man,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,man,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,man,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1D_ProcCuNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; XC1 x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1D_ProcCuSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,sub,sto,No ; XC1 x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,sub,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1D_AssignValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 26);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.VW x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E1.D! x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E1.AD x=OLD,buf,sto,No r=OLD,avw,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1D_AssignModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 27);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM x=OLD,amt,sto,No r=OLD,amt,sto,No ; T.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E1.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E1.AM x=OLD,amt,sto,No r=OLD,amt,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,amt,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,amt,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1AD_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1AD_ValV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,val,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1AD_ValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.VW x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E1.AD! x=OLD,buf,sto,No r=OLD,buf,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1AD_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,asg,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1AD_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1AD_Find()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1AD_SetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD! x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt}');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1AD_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 8);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1AD_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 9);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1AD_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1AD_TestField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1AD_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,,,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1AD_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,trf,trf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1AD_Proc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; XP1 x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,xpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1AD_ProcUnq()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; XP1 x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,xpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1AD_TableProc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; P x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,tpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1AD_CuVarNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1AD_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; CV r=OLD,cuv,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,cuv,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1AD_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 19);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; CL r=OLD,cvl,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1AD_EvRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,buf,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1AD_EvChange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,sub,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,sub,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1AD_EvByVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; SV r=OLD,svl,sto,No ; CE r=OLD,buf,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1AD_Manual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; MS r=OLD,man,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,man,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1AD_ProcCuNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; XC1 x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1AD_ProcCuSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,sub,sto,No ; XC1 x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,sub,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1AD_AssignValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 26);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.VW x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E1.AD! x=OLD,buf,sto,No r=OLD,avw,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure O1_Del_E1AD_AssignModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 27);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM x=OLD,amt,sto,No r=OLD,amt,sto,No ; T.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E1.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,amt,sto,No');
        Observer.Verify();
    end;
}
