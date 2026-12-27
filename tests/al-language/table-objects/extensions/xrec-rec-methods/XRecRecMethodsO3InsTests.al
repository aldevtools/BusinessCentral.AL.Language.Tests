// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160); the set's Log codeunit (SingleInstance), Tbl, Doer, Subs, Manual and table extensions
//   (XRecRecMethods*Objects/Ext/Subs.al here and Xrt*.al in the xapp folders).
// Probe (al-runner issue 6924): what xRec holds in the insert, delete, modify and rename triggers after code in an earlier
//   trigger, or in the same trigger, ran a method on Rec. One test is one act at one trigger position: the table's own
//   trigger, or OnBefore, On or OnAfter of each table extension. Every trigger logs xRec and Rec (K, V, W, the FlowField F
//   and GetFilters) on entry, and again after the act ("!"). The test runs the operation on a stored row K='OLD', V='sto',
//   W='sto', with V (and for Insert K='NEW', W) set to 'buf' in the buffer before the call.
//   Set: O3: table in XApp A, table extensions in XApp B, XApp D and XApp C. Insert(true). The O3 set has two test codeunits (Ins, Del): BC 27 reports at most 500 tests of one test codeunit.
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
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_TI_ValV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,val,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,val,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,val,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,val,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,val,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,val,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,val,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_TI_ValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.VW x=NEW,buf,buf,No r=NEW,buf,vlw,No ; T.I! x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_TI_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,asg,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,asg,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,asg,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,asg,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,asg,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,asg,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,asg,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_TI_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_TI_Find()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_TI_SetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I! x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; E1.I x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; E2.I x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; E3.I x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; E1.AI x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; E2.AI x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; E3.AI x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt}');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_TI_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'T.I', 8);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('err|text', 'You cannot change the value of the SystemId field.\\Table: XRT O3 Tbl\\Identification fields and values:\K=''NEW''');
        Observer.Expect('err|code', '19@1438');
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_TI_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'T.I', 9);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('err|text', 'You cannot change the value of the SystemId field.\\Table: XRT O3 Tbl\\Identification fields and values:\K=''NEW''');
        Observer.Expect('err|code', '19@1438');
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BM x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BM x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BM x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.M x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.M x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.M x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.M x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_TI_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_TI_TestField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_TI_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,,,No ; E1.I x=NEW,buf,buf,No r=NEW,,,No ; E2.I x=NEW,buf,buf,No r=NEW,,,No ; E3.I x=NEW,buf,buf,No r=NEW,,,No ; E1.AI x=NEW,buf,buf,No r=NEW,,,No ; E2.AI x=NEW,buf,buf,No r=NEW,,,No ; E3.AI x=NEW,buf,buf,No r=NEW,,,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_TI_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,trf,trf,No ; E1.I x=NEW,buf,buf,No r=NEW,trf,trf,No ; E2.I x=NEW,buf,buf,No r=NEW,trf,trf,No ; E3.I x=NEW,buf,buf,No r=NEW,trf,trf,No ; E1.AI x=NEW,buf,buf,No r=NEW,trf,trf,No ; E2.AI x=NEW,buf,buf,No r=NEW,trf,trf,No ; E3.AI x=NEW,buf,buf,No r=NEW,trf,trf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_TI_Proc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; P x=NEW,buf,buf,No r=NEW,tpr,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,tpr,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_TI_ProcUnq()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; P x=NEW,buf,buf,No r=NEW,tpr,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,tpr,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_TI_CuVarNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_TI_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; CV r=NEW,cuv,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,cuv,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,cuv,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,cuv,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,cuv,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,cuv,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,cuv,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,cuv,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_TI_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 19);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; CL r=NEW,cvl,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_TI_EvRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; S r=NEW,buf,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_TI_EvChange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; S r=NEW,sub,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,sub,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,sub,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,sub,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,sub,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,sub,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,sub,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,sub,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_TI_EvByVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; SV r=NEW,svl,buf,No ; CE r=NEW,buf,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_TI_Manual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; MS r=NEW,man,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,man,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,man,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,man,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,man,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,man,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,man,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,man,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_TI_ProcCuNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; PC x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_TI_ProcCuSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; S r=NEW,sub,buf,No ; PC x=NEW,buf,buf,No r=NEW,sub,buf,No ; T.I! x=NEW,buf,buf,No r=NEW,sub,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,sub,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,sub,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,sub,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,sub,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,sub,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,sub,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_TI_AssignValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 26);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.VW x=NEW,buf,buf,No r=NEW,avw,vlw,No ; T.I! x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E1.I x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E2.I x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E3.I x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E1.AI x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E2.AI x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E3.AI x=NEW,buf,buf,No r=NEW,avw,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_TI_AssignModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'T.I', 27);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('err|text', 'You cannot change the value of the SystemId field.\\Table: XRT O3 Tbl\\Identification fields and values:\K=''NEW''');
        Observer.Expect('err|code', '19@1438');
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BM x=NEW,amt,buf,No r=NEW,amt,buf,No ; E2.BM x=NEW,amt,buf,No r=NEW,amt,buf,No ; E3.BM x=NEW,amt,buf,No r=NEW,amt,buf,No ; T.M x=NEW,amt,buf,No r=NEW,amt,buf,No ; E1.M x=NEW,amt,buf,No r=NEW,amt,buf,No ; E2.M x=NEW,amt,buf,No r=NEW,amt,buf,No ; E3.M x=NEW,amt,buf,No r=NEW,amt,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1BI_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1BI_ValV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,val,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,val,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,val,buf,No ; T.I x=NEW,buf,buf,No r=NEW,val,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,val,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,val,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,val,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,val,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,val,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,val,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1BI_ValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.VW x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E1.BI! x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,vlw,No ; T.I x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1BI_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,asg,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,asg,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,asg,buf,No ; T.I x=NEW,buf,buf,No r=NEW,asg,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,asg,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,asg,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,asg,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,asg,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,asg,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,asg,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1BI_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1BI_Find()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1BI_SetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BI! x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; E2.BI x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; E3.BI x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; T.I x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; E1.I x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; E2.I x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; E3.I x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; E1.AI x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; E2.AI x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; E3.AI x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt}');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1BI_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'E1.BI', 8);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('err|text', 'You cannot change the value of the SystemId field.\\Table: XRT O3 Tbl\\Identification fields and values:\K=''NEW''');
        Observer.Expect('err|code', '19@1438');
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1BI_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'E1.BI', 9);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('err|text', 'You cannot change the value of the SystemId field.\\Table: XRT O3 Tbl\\Identification fields and values:\K=''NEW''');
        Observer.Expect('err|code', '19@1438');
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BM x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BM x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BM x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.M x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.M x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.M x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.M x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1BI_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1BI_TestField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1BI_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,,,No ; E2.BI x=NEW,buf,buf,No r=NEW,,,No ; E3.BI x=NEW,buf,buf,No r=NEW,,,No ; T.I x=NEW,buf,buf,No r=NEW,,,No ; E1.I x=NEW,buf,buf,No r=NEW,,,No ; E2.I x=NEW,buf,buf,No r=NEW,,,No ; E3.I x=NEW,buf,buf,No r=NEW,,,No ; E1.AI x=NEW,buf,buf,No r=NEW,,,No ; E2.AI x=NEW,buf,buf,No r=NEW,,,No ; E3.AI x=NEW,buf,buf,No r=NEW,,,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1BI_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,trf,trf,No ; E2.BI x=NEW,buf,buf,No r=NEW,trf,trf,No ; E3.BI x=NEW,buf,buf,No r=NEW,trf,trf,No ; T.I x=NEW,buf,buf,No r=NEW,trf,trf,No ; E1.I x=NEW,buf,buf,No r=NEW,trf,trf,No ; E2.I x=NEW,buf,buf,No r=NEW,trf,trf,No ; E3.I x=NEW,buf,buf,No r=NEW,trf,trf,No ; E1.AI x=NEW,buf,buf,No r=NEW,trf,trf,No ; E2.AI x=NEW,buf,buf,No r=NEW,trf,trf,No ; E3.AI x=NEW,buf,buf,No r=NEW,trf,trf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1BI_Proc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; XP1 x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,xpr,buf,No ; T.I x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,xpr,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1BI_ProcUnq()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; XP1 x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,xpr,buf,No ; T.I x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,xpr,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1BI_TableProc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; P x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,tpr,buf,No ; T.I x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,tpr,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1BI_CuVarNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1BI_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; CV r=NEW,cuv,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,cuv,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,cuv,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,cuv,buf,No ; T.I x=NEW,buf,buf,No r=NEW,cuv,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,cuv,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,cuv,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,cuv,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,cuv,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,cuv,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,cuv,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1BI_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 19);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; CL r=NEW,cvl,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1BI_EvRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; S r=NEW,buf,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1BI_EvChange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; S r=NEW,sub,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,sub,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,sub,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,sub,buf,No ; T.I x=NEW,buf,buf,No r=NEW,sub,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,sub,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,sub,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,sub,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,sub,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,sub,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,sub,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1BI_EvByVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; SV r=NEW,svl,buf,No ; CE r=NEW,buf,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1BI_Manual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; MS r=NEW,man,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,man,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,man,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,man,buf,No ; T.I x=NEW,buf,buf,No r=NEW,man,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,man,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,man,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,man,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,man,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,man,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,man,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1BI_ProcCuNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; XC1 x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1BI_ProcCuSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; S r=NEW,sub,buf,No ; XC1 x=NEW,buf,buf,No r=NEW,sub,buf,No ; E1.BI! x=NEW,buf,buf,No r=NEW,sub,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,sub,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,sub,buf,No ; T.I x=NEW,buf,buf,No r=NEW,sub,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,sub,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,sub,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,sub,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,sub,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,sub,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,sub,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1BI_AssignValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.BI', 26);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.VW x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E1.BI! x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E2.BI x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E3.BI x=NEW,buf,buf,No r=NEW,avw,vlw,No ; T.I x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E1.I x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E2.I x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E3.I x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E1.AI x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E2.AI x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E3.AI x=NEW,buf,buf,No r=NEW,avw,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1BI_AssignModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'E1.BI', 27);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('err|text', 'You cannot change the value of the SystemId field.\\Table: XRT O3 Tbl\\Identification fields and values:\K=''NEW''');
        Observer.Expect('err|code', '19@1438');
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BM x=NEW,amt,buf,No r=NEW,amt,buf,No ; E2.BM x=NEW,amt,buf,No r=NEW,amt,buf,No ; E3.BM x=NEW,amt,buf,No r=NEW,amt,buf,No ; T.M x=NEW,amt,buf,No r=NEW,amt,buf,No ; E1.M x=NEW,amt,buf,No r=NEW,amt,buf,No ; E2.M x=NEW,amt,buf,No r=NEW,amt,buf,No ; E3.M x=NEW,amt,buf,No r=NEW,amt,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1I_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1I_ValV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,val,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,val,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,val,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,val,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,val,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,val,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1I_ValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.VW x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E1.I! x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1I_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,asg,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,asg,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,asg,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,asg,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,asg,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,asg,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1I_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1I_Find()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1I_SetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I! x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; E2.I x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; E3.I x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; E1.AI x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; E2.AI x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; E3.AI x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt}');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1I_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'E1.I', 8);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('err|text', 'You cannot change the value of the SystemId field.\\Table: XRT O3 Tbl\\Identification fields and values:\K=''NEW''');
        Observer.Expect('err|code', '19@1438');
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1I_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'E1.I', 9);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('err|text', 'You cannot change the value of the SystemId field.\\Table: XRT O3 Tbl\\Identification fields and values:\K=''NEW''');
        Observer.Expect('err|code', '19@1438');
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BM x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BM x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BM x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.M x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.M x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.M x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.M x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1I_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1I_TestField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1I_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,,,No ; E2.I x=NEW,buf,buf,No r=NEW,,,No ; E3.I x=NEW,buf,buf,No r=NEW,,,No ; E1.AI x=NEW,buf,buf,No r=NEW,,,No ; E2.AI x=NEW,buf,buf,No r=NEW,,,No ; E3.AI x=NEW,buf,buf,No r=NEW,,,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1I_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,trf,trf,No ; E2.I x=NEW,buf,buf,No r=NEW,trf,trf,No ; E3.I x=NEW,buf,buf,No r=NEW,trf,trf,No ; E1.AI x=NEW,buf,buf,No r=NEW,trf,trf,No ; E2.AI x=NEW,buf,buf,No r=NEW,trf,trf,No ; E3.AI x=NEW,buf,buf,No r=NEW,trf,trf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1I_Proc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; XP1 x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,xpr,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1I_ProcUnq()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; XP1 x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,xpr,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1I_TableProc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; P x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,tpr,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1I_CuVarNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1I_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; CV r=NEW,cuv,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,cuv,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,cuv,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,cuv,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,cuv,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,cuv,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,cuv,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1I_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 19);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; CL r=NEW,cvl,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1I_EvRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; S r=NEW,buf,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1I_EvChange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; S r=NEW,sub,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,sub,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,sub,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,sub,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,sub,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,sub,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,sub,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1I_EvByVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; SV r=NEW,svl,buf,No ; CE r=NEW,buf,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1I_Manual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; MS r=NEW,man,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,man,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,man,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,man,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,man,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,man,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,man,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1I_ProcCuNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; XC1 x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1I_ProcCuSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; S r=NEW,sub,buf,No ; XC1 x=NEW,buf,buf,No r=NEW,sub,buf,No ; E1.I! x=NEW,buf,buf,No r=NEW,sub,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,sub,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,sub,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,sub,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,sub,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,sub,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1I_AssignValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.I', 26);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.VW x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E1.I! x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E2.I x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E3.I x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E1.AI x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E2.AI x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E3.AI x=NEW,buf,buf,No r=NEW,avw,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1I_AssignModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'E1.I', 27);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('err|text', 'You cannot change the value of the SystemId field.\\Table: XRT O3 Tbl\\Identification fields and values:\K=''NEW''');
        Observer.Expect('err|code', '19@1438');
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BM x=NEW,amt,buf,No r=NEW,amt,buf,No ; E2.BM x=NEW,amt,buf,No r=NEW,amt,buf,No ; E3.BM x=NEW,amt,buf,No r=NEW,amt,buf,No ; T.M x=NEW,amt,buf,No r=NEW,amt,buf,No ; E1.M x=NEW,amt,buf,No r=NEW,amt,buf,No ; E2.M x=NEW,amt,buf,No r=NEW,amt,buf,No ; E3.M x=NEW,amt,buf,No r=NEW,amt,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1AI_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1AI_ValV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,val,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,val,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,val,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1AI_ValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.VW x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E1.AI! x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1AI_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,asg,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,asg,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,asg,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1AI_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1AI_Find()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1AI_SetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI! x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; E2.AI x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; E3.AI x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt}');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1AI_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 8);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1AI_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 9);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BM x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BM x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BM x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.M x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.M x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.M x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.M x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AM x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AM x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AM x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1AI_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,buf,buf,Yes ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,Yes ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,Yes');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1AI_TestField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1AI_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,,,No ; E2.AI x=NEW,buf,buf,No r=NEW,,,No ; E3.AI x=NEW,buf,buf,No r=NEW,,,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1AI_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,trf,trf,No ; E2.AI x=NEW,buf,buf,No r=NEW,trf,trf,No ; E3.AI x=NEW,buf,buf,No r=NEW,trf,trf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1AI_Proc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; XP1 x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,xpr,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1AI_ProcUnq()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; XP1 x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,xpr,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1AI_TableProc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; P x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,tpr,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1AI_CuVarNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1AI_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; CV r=NEW,cuv,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,cuv,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,cuv,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,cuv,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1AI_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 19);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; CL r=NEW,cvl,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1AI_EvRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; S r=NEW,buf,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1AI_EvChange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; S r=NEW,sub,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,sub,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,sub,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,sub,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1AI_EvByVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; SV r=NEW,svl,buf,No ; CE r=NEW,buf,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1AI_Manual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; MS r=NEW,man,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,man,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,man,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,man,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1AI_ProcCuNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; XC1 x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1AI_ProcCuSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; S r=NEW,sub,buf,No ; XC1 x=NEW,buf,buf,No r=NEW,sub,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,sub,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,sub,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,sub,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1AI_AssignValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 26);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.VW x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E1.AI! x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E2.AI x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E3.AI x=NEW,buf,buf,No r=NEW,avw,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E1AI_AssignModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E1.AI', 27);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BM x=NEW,amt,buf,No r=NEW,amt,buf,No ; E2.BM x=NEW,amt,buf,No r=NEW,amt,buf,No ; E3.BM x=NEW,amt,buf,No r=NEW,amt,buf,No ; T.M x=NEW,amt,buf,No r=NEW,amt,buf,No ; E1.M x=NEW,amt,buf,No r=NEW,amt,buf,No ; E2.M x=NEW,amt,buf,No r=NEW,amt,buf,No ; E3.M x=NEW,amt,buf,No r=NEW,amt,buf,No ; E1.AM x=NEW,amt,buf,No r=NEW,amt,buf,No ; E2.AM x=NEW,amt,buf,No r=NEW,amt,buf,No ; E3.AM x=NEW,amt,buf,No r=NEW,amt,buf,No ; E1.AI! x=NEW,buf,buf,No r=NEW,amt,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,amt,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,amt,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2BI_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.BI', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2BI_ValV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.BI', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI! x=NEW,buf,buf,No r=NEW,val,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,val,buf,No ; T.I x=NEW,buf,buf,No r=NEW,val,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,val,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,val,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,val,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,val,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,val,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,val,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2BI_ValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.BI', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.VW x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E2.BI! x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,vlw,No ; T.I x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2BI_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.BI', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI! x=NEW,buf,buf,No r=NEW,asg,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,asg,buf,No ; T.I x=NEW,buf,buf,No r=NEW,asg,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,asg,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,asg,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,asg,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,asg,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,asg,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,asg,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2BI_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.BI', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2BI_Find()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.BI', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2BI_SetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.BI', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI! x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; E3.BI x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; T.I x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; E1.I x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; E2.I x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; E3.I x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; E1.AI x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; E2.AI x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; E3.AI x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt}');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2BI_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'E2.BI', 8);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('err|text', 'You cannot change the value of the SystemId field.\\Table: XRT O3 Tbl\\Identification fields and values:\K=''NEW''');
        Observer.Expect('err|code', '19@1438');
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2BI_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'E2.BI', 9);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('err|text', 'You cannot change the value of the SystemId field.\\Table: XRT O3 Tbl\\Identification fields and values:\K=''NEW''');
        Observer.Expect('err|code', '19@1438');
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BM x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BM x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BM x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.M x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.M x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.M x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.M x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2BI_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.BI', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2BI_TestField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.BI', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2BI_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.BI', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI! x=NEW,buf,buf,No r=NEW,,,No ; E3.BI x=NEW,buf,buf,No r=NEW,,,No ; T.I x=NEW,buf,buf,No r=NEW,,,No ; E1.I x=NEW,buf,buf,No r=NEW,,,No ; E2.I x=NEW,buf,buf,No r=NEW,,,No ; E3.I x=NEW,buf,buf,No r=NEW,,,No ; E1.AI x=NEW,buf,buf,No r=NEW,,,No ; E2.AI x=NEW,buf,buf,No r=NEW,,,No ; E3.AI x=NEW,buf,buf,No r=NEW,,,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2BI_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.BI', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI! x=NEW,buf,buf,No r=NEW,trf,trf,No ; E3.BI x=NEW,buf,buf,No r=NEW,trf,trf,No ; T.I x=NEW,buf,buf,No r=NEW,trf,trf,No ; E1.I x=NEW,buf,buf,No r=NEW,trf,trf,No ; E2.I x=NEW,buf,buf,No r=NEW,trf,trf,No ; E3.I x=NEW,buf,buf,No r=NEW,trf,trf,No ; E1.AI x=NEW,buf,buf,No r=NEW,trf,trf,No ; E2.AI x=NEW,buf,buf,No r=NEW,trf,trf,No ; E3.AI x=NEW,buf,buf,No r=NEW,trf,trf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2BI_Proc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.BI', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; XP2 x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E2.BI! x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,xpr,buf,No ; T.I x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,xpr,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2BI_ProcUnq()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.BI', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; XP2 x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E2.BI! x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,xpr,buf,No ; T.I x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,xpr,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2BI_TableProc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.BI', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; P x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E2.BI! x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,tpr,buf,No ; T.I x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,tpr,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2BI_CuVarNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.BI', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2BI_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.BI', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; CV r=NEW,cuv,buf,No ; E2.BI! x=NEW,buf,buf,No r=NEW,cuv,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,cuv,buf,No ; T.I x=NEW,buf,buf,No r=NEW,cuv,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,cuv,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,cuv,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,cuv,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,cuv,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,cuv,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,cuv,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2BI_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.BI', 19);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; CL r=NEW,cvl,buf,No ; E2.BI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2BI_EvRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.BI', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; S r=NEW,buf,buf,No ; E2.BI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2BI_EvChange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.BI', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; S r=NEW,sub,buf,No ; E2.BI! x=NEW,buf,buf,No r=NEW,sub,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,sub,buf,No ; T.I x=NEW,buf,buf,No r=NEW,sub,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,sub,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,sub,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,sub,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,sub,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,sub,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,sub,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2BI_EvByVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.BI', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; SV r=NEW,svl,buf,No ; CE r=NEW,buf,buf,No ; E2.BI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2BI_Manual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.BI', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; MS r=NEW,man,buf,No ; E2.BI! x=NEW,buf,buf,No r=NEW,man,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,man,buf,No ; T.I x=NEW,buf,buf,No r=NEW,man,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,man,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,man,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,man,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,man,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,man,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,man,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2BI_ProcCuNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.BI', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; XC2 x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2BI_ProcCuSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.BI', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; S r=NEW,sub,buf,No ; XC2 x=NEW,buf,buf,No r=NEW,sub,buf,No ; E2.BI! x=NEW,buf,buf,No r=NEW,sub,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,sub,buf,No ; T.I x=NEW,buf,buf,No r=NEW,sub,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,sub,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,sub,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,sub,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,sub,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,sub,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,sub,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2BI_AssignValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.BI', 26);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.VW x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E2.BI! x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E3.BI x=NEW,buf,buf,No r=NEW,avw,vlw,No ; T.I x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E1.I x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E2.I x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E3.I x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E1.AI x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E2.AI x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E3.AI x=NEW,buf,buf,No r=NEW,avw,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2BI_AssignModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'E2.BI', 27);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('err|text', 'You cannot change the value of the SystemId field.\\Table: XRT O3 Tbl\\Identification fields and values:\K=''NEW''');
        Observer.Expect('err|code', '19@1438');
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BM x=NEW,amt,buf,No r=NEW,amt,buf,No ; E2.BM x=NEW,amt,buf,No r=NEW,amt,buf,No ; E3.BM x=NEW,amt,buf,No r=NEW,amt,buf,No ; T.M x=NEW,amt,buf,No r=NEW,amt,buf,No ; E1.M x=NEW,amt,buf,No r=NEW,amt,buf,No ; E2.M x=NEW,amt,buf,No r=NEW,amt,buf,No ; E3.M x=NEW,amt,buf,No r=NEW,amt,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2I_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.I', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2I_ValV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.I', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I! x=NEW,buf,buf,No r=NEW,val,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,val,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,val,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,val,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,val,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2I_ValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.I', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.VW x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E2.I! x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2I_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.I', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I! x=NEW,buf,buf,No r=NEW,asg,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,asg,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,asg,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,asg,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,asg,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2I_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.I', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2I_Find()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.I', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2I_SetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.I', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I! x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; E3.I x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; E1.AI x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; E2.AI x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; E3.AI x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt}');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2I_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'E2.I', 8);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('err|text', 'You cannot change the value of the SystemId field.\\Table: XRT O3 Tbl\\Identification fields and values:\K=''NEW''');
        Observer.Expect('err|code', '19@1438');
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2I_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'E2.I', 9);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('err|text', 'You cannot change the value of the SystemId field.\\Table: XRT O3 Tbl\\Identification fields and values:\K=''NEW''');
        Observer.Expect('err|code', '19@1438');
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BM x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BM x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BM x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.M x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.M x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.M x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.M x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2I_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.I', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2I_TestField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.I', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2I_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.I', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I! x=NEW,buf,buf,No r=NEW,,,No ; E3.I x=NEW,buf,buf,No r=NEW,,,No ; E1.AI x=NEW,buf,buf,No r=NEW,,,No ; E2.AI x=NEW,buf,buf,No r=NEW,,,No ; E3.AI x=NEW,buf,buf,No r=NEW,,,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2I_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.I', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I! x=NEW,buf,buf,No r=NEW,trf,trf,No ; E3.I x=NEW,buf,buf,No r=NEW,trf,trf,No ; E1.AI x=NEW,buf,buf,No r=NEW,trf,trf,No ; E2.AI x=NEW,buf,buf,No r=NEW,trf,trf,No ; E3.AI x=NEW,buf,buf,No r=NEW,trf,trf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2I_Proc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.I', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; XP2 x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E2.I! x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,xpr,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2I_ProcUnq()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.I', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; XP2 x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E2.I! x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,xpr,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2I_TableProc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.I', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; P x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E2.I! x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,tpr,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2I_CuVarNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.I', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2I_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.I', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; CV r=NEW,cuv,buf,No ; E2.I! x=NEW,buf,buf,No r=NEW,cuv,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,cuv,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,cuv,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,cuv,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,cuv,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2I_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.I', 19);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; CL r=NEW,cvl,buf,No ; E2.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2I_EvRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.I', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; S r=NEW,buf,buf,No ; E2.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2I_EvChange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.I', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; S r=NEW,sub,buf,No ; E2.I! x=NEW,buf,buf,No r=NEW,sub,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,sub,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,sub,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,sub,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,sub,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2I_EvByVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.I', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; SV r=NEW,svl,buf,No ; CE r=NEW,buf,buf,No ; E2.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2I_Manual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.I', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; MS r=NEW,man,buf,No ; E2.I! x=NEW,buf,buf,No r=NEW,man,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,man,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,man,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,man,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,man,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2I_ProcCuNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.I', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; XC2 x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2I_ProcCuSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.I', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; S r=NEW,sub,buf,No ; XC2 x=NEW,buf,buf,No r=NEW,sub,buf,No ; E2.I! x=NEW,buf,buf,No r=NEW,sub,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,sub,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,sub,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,sub,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,sub,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2I_AssignValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.I', 26);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.VW x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E2.I! x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E3.I x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E1.AI x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E2.AI x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E3.AI x=NEW,buf,buf,No r=NEW,avw,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2I_AssignModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'E2.I', 27);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('err|text', 'You cannot change the value of the SystemId field.\\Table: XRT O3 Tbl\\Identification fields and values:\K=''NEW''');
        Observer.Expect('err|code', '19@1438');
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BM x=NEW,amt,buf,No r=NEW,amt,buf,No ; E2.BM x=NEW,amt,buf,No r=NEW,amt,buf,No ; E3.BM x=NEW,amt,buf,No r=NEW,amt,buf,No ; T.M x=NEW,amt,buf,No r=NEW,amt,buf,No ; E1.M x=NEW,amt,buf,No r=NEW,amt,buf,No ; E2.M x=NEW,amt,buf,No r=NEW,amt,buf,No ; E3.M x=NEW,amt,buf,No r=NEW,amt,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2AI_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.AI', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2AI_ValV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.AI', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI! x=NEW,buf,buf,No r=NEW,val,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,val,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2AI_ValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.AI', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.VW x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E2.AI! x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2AI_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.AI', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI! x=NEW,buf,buf,No r=NEW,asg,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,asg,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2AI_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.AI', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2AI_Find()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.AI', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2AI_SetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.AI', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI! x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; E3.AI x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt}');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2AI_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.AI', 8);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2AI_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.AI', 9);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BM x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BM x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BM x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.M x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.M x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.M x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.M x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AM x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AM x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AM x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2AI_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.AI', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI! x=NEW,buf,buf,No r=NEW,buf,buf,Yes ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,Yes');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2AI_TestField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.AI', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2AI_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.AI', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI! x=NEW,buf,buf,No r=NEW,,,No ; E3.AI x=NEW,buf,buf,No r=NEW,,,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2AI_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.AI', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI! x=NEW,buf,buf,No r=NEW,trf,trf,No ; E3.AI x=NEW,buf,buf,No r=NEW,trf,trf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2AI_Proc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.AI', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; XP2 x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E2.AI! x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,xpr,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2AI_ProcUnq()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.AI', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; XP2 x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E2.AI! x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,xpr,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2AI_TableProc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.AI', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; P x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E2.AI! x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,tpr,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2AI_CuVarNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.AI', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2AI_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.AI', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; CV r=NEW,cuv,buf,No ; E2.AI! x=NEW,buf,buf,No r=NEW,cuv,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,cuv,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2AI_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.AI', 19);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; CL r=NEW,cvl,buf,No ; E2.AI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2AI_EvRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.AI', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; S r=NEW,buf,buf,No ; E2.AI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2AI_EvChange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.AI', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; S r=NEW,sub,buf,No ; E2.AI! x=NEW,buf,buf,No r=NEW,sub,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,sub,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2AI_EvByVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.AI', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; SV r=NEW,svl,buf,No ; CE r=NEW,buf,buf,No ; E2.AI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2AI_Manual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.AI', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; MS r=NEW,man,buf,No ; E2.AI! x=NEW,buf,buf,No r=NEW,man,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,man,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2AI_ProcCuNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.AI', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; XC2 x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2AI_ProcCuSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.AI', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; S r=NEW,sub,buf,No ; XC2 x=NEW,buf,buf,No r=NEW,sub,buf,No ; E2.AI! x=NEW,buf,buf,No r=NEW,sub,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,sub,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2AI_AssignValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.AI', 26);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.VW x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E2.AI! x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E3.AI x=NEW,buf,buf,No r=NEW,avw,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E2AI_AssignModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E2.AI', 27);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BM x=NEW,amt,buf,No r=NEW,amt,buf,No ; E2.BM x=NEW,amt,buf,No r=NEW,amt,buf,No ; E3.BM x=NEW,amt,buf,No r=NEW,amt,buf,No ; T.M x=NEW,amt,buf,No r=NEW,amt,buf,No ; E1.M x=NEW,amt,buf,No r=NEW,amt,buf,No ; E2.M x=NEW,amt,buf,No r=NEW,amt,buf,No ; E3.M x=NEW,amt,buf,No r=NEW,amt,buf,No ; E1.AM x=NEW,amt,buf,No r=NEW,amt,buf,No ; E2.AM x=NEW,amt,buf,No r=NEW,amt,buf,No ; E3.AM x=NEW,amt,buf,No r=NEW,amt,buf,No ; E2.AI! x=NEW,buf,buf,No r=NEW,amt,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,amt,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3BI_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.BI', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3BI_ValV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.BI', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI! x=NEW,buf,buf,No r=NEW,val,buf,No ; T.I x=NEW,buf,buf,No r=NEW,val,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,val,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,val,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,val,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,val,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,val,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,val,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3BI_ValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.BI', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.VW x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E3.BI! x=NEW,buf,buf,No r=NEW,buf,vlw,No ; T.I x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3BI_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.BI', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI! x=NEW,buf,buf,No r=NEW,asg,buf,No ; T.I x=NEW,buf,buf,No r=NEW,asg,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,asg,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,asg,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,asg,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,asg,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,asg,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,asg,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3BI_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.BI', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3BI_Find()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.BI', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3BI_SetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.BI', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI! x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; T.I x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; E1.I x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; E2.I x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; E3.I x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; E1.AI x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; E2.AI x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; E3.AI x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt}');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3BI_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'E3.BI', 8);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('err|text', 'You cannot change the value of the SystemId field.\\Table: XRT O3 Tbl\\Identification fields and values:\K=''NEW''');
        Observer.Expect('err|code', '19@1438');
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3BI_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'E3.BI', 9);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('err|text', 'You cannot change the value of the SystemId field.\\Table: XRT O3 Tbl\\Identification fields and values:\K=''NEW''');
        Observer.Expect('err|code', '19@1438');
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BM x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BM x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BM x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.M x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.M x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.M x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.M x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3BI_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.BI', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3BI_TestField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.BI', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3BI_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.BI', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI! x=NEW,buf,buf,No r=NEW,,,No ; T.I x=NEW,buf,buf,No r=NEW,,,No ; E1.I x=NEW,buf,buf,No r=NEW,,,No ; E2.I x=NEW,buf,buf,No r=NEW,,,No ; E3.I x=NEW,buf,buf,No r=NEW,,,No ; E1.AI x=NEW,buf,buf,No r=NEW,,,No ; E2.AI x=NEW,buf,buf,No r=NEW,,,No ; E3.AI x=NEW,buf,buf,No r=NEW,,,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3BI_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.BI', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI! x=NEW,buf,buf,No r=NEW,trf,trf,No ; T.I x=NEW,buf,buf,No r=NEW,trf,trf,No ; E1.I x=NEW,buf,buf,No r=NEW,trf,trf,No ; E2.I x=NEW,buf,buf,No r=NEW,trf,trf,No ; E3.I x=NEW,buf,buf,No r=NEW,trf,trf,No ; E1.AI x=NEW,buf,buf,No r=NEW,trf,trf,No ; E2.AI x=NEW,buf,buf,No r=NEW,trf,trf,No ; E3.AI x=NEW,buf,buf,No r=NEW,trf,trf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3BI_Proc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.BI', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; XP3 x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E3.BI! x=NEW,buf,buf,No r=NEW,xpr,buf,No ; T.I x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,xpr,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3BI_ProcUnq()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.BI', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; XP3 x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E3.BI! x=NEW,buf,buf,No r=NEW,xpr,buf,No ; T.I x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,xpr,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3BI_TableProc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.BI', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; P x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E3.BI! x=NEW,buf,buf,No r=NEW,tpr,buf,No ; T.I x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,tpr,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3BI_CuVarNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.BI', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3BI_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.BI', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; CV r=NEW,cuv,buf,No ; E3.BI! x=NEW,buf,buf,No r=NEW,cuv,buf,No ; T.I x=NEW,buf,buf,No r=NEW,cuv,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,cuv,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,cuv,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,cuv,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,cuv,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,cuv,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,cuv,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3BI_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.BI', 19);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; CL r=NEW,cvl,buf,No ; E3.BI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3BI_EvRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.BI', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; S r=NEW,buf,buf,No ; E3.BI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3BI_EvChange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.BI', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; S r=NEW,sub,buf,No ; E3.BI! x=NEW,buf,buf,No r=NEW,sub,buf,No ; T.I x=NEW,buf,buf,No r=NEW,sub,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,sub,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,sub,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,sub,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,sub,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,sub,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,sub,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3BI_EvByVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.BI', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; SV r=NEW,svl,buf,No ; CE r=NEW,buf,buf,No ; E3.BI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3BI_Manual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.BI', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; MS r=NEW,man,buf,No ; E3.BI! x=NEW,buf,buf,No r=NEW,man,buf,No ; T.I x=NEW,buf,buf,No r=NEW,man,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,man,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,man,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,man,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,man,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,man,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,man,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3BI_ProcCuNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.BI', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; XC3 x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI! x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3BI_ProcCuSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.BI', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; S r=NEW,sub,buf,No ; XC3 x=NEW,buf,buf,No r=NEW,sub,buf,No ; E3.BI! x=NEW,buf,buf,No r=NEW,sub,buf,No ; T.I x=NEW,buf,buf,No r=NEW,sub,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,sub,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,sub,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,sub,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,sub,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,sub,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,sub,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3BI_AssignValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.BI', 26);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.VW x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E3.BI! x=NEW,buf,buf,No r=NEW,avw,vlw,No ; T.I x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E1.I x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E2.I x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E3.I x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E1.AI x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E2.AI x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E3.AI x=NEW,buf,buf,No r=NEW,avw,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3BI_AssignModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'E3.BI', 27);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('err|text', 'You cannot change the value of the SystemId field.\\Table: XRT O3 Tbl\\Identification fields and values:\K=''NEW''');
        Observer.Expect('err|code', '19@1438');
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BM x=NEW,amt,buf,No r=NEW,amt,buf,No ; E2.BM x=NEW,amt,buf,No r=NEW,amt,buf,No ; E3.BM x=NEW,amt,buf,No r=NEW,amt,buf,No ; T.M x=NEW,amt,buf,No r=NEW,amt,buf,No ; E1.M x=NEW,amt,buf,No r=NEW,amt,buf,No ; E2.M x=NEW,amt,buf,No r=NEW,amt,buf,No ; E3.M x=NEW,amt,buf,No r=NEW,amt,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3I_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.I', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3I_ValV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.I', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I! x=NEW,buf,buf,No r=NEW,val,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,val,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,val,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,val,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3I_ValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.I', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.VW x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E3.I! x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3I_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.I', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I! x=NEW,buf,buf,No r=NEW,asg,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,asg,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,asg,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,asg,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3I_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.I', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3I_Find()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.I', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3I_SetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.I', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I! x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; E1.AI x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; E2.AI x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt} ; E3.AI x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt}');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3I_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'E3.I', 8);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('err|text', 'You cannot change the value of the SystemId field.\\Table: XRT O3 Tbl\\Identification fields and values:\K=''NEW''');
        Observer.Expect('err|code', '19@1438');
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3I_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'E3.I', 9);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('err|text', 'You cannot change the value of the SystemId field.\\Table: XRT O3 Tbl\\Identification fields and values:\K=''NEW''');
        Observer.Expect('err|code', '19@1438');
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BM x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BM x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BM x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.M x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.M x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.M x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.M x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3I_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.I', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3I_TestField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.I', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3I_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.I', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I! x=NEW,buf,buf,No r=NEW,,,No ; E1.AI x=NEW,buf,buf,No r=NEW,,,No ; E2.AI x=NEW,buf,buf,No r=NEW,,,No ; E3.AI x=NEW,buf,buf,No r=NEW,,,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3I_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.I', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I! x=NEW,buf,buf,No r=NEW,trf,trf,No ; E1.AI x=NEW,buf,buf,No r=NEW,trf,trf,No ; E2.AI x=NEW,buf,buf,No r=NEW,trf,trf,No ; E3.AI x=NEW,buf,buf,No r=NEW,trf,trf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3I_Proc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.I', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; XP3 x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E3.I! x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,xpr,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3I_ProcUnq()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.I', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; XP3 x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E3.I! x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,xpr,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3I_TableProc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.I', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; P x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E3.I! x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,tpr,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3I_CuVarNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.I', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3I_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.I', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; CV r=NEW,cuv,buf,No ; E3.I! x=NEW,buf,buf,No r=NEW,cuv,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,cuv,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,cuv,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,cuv,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3I_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.I', 19);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; CL r=NEW,cvl,buf,No ; E3.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3I_EvRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.I', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; S r=NEW,buf,buf,No ; E3.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3I_EvChange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.I', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; S r=NEW,sub,buf,No ; E3.I! x=NEW,buf,buf,No r=NEW,sub,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,sub,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,sub,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,sub,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3I_EvByVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.I', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; SV r=NEW,svl,buf,No ; CE r=NEW,buf,buf,No ; E3.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3I_Manual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.I', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; MS r=NEW,man,buf,No ; E3.I! x=NEW,buf,buf,No r=NEW,man,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,man,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,man,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,man,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3I_ProcCuNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.I', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; XC3 x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I! x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3I_ProcCuSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.I', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; S r=NEW,sub,buf,No ; XC3 x=NEW,buf,buf,No r=NEW,sub,buf,No ; E3.I! x=NEW,buf,buf,No r=NEW,sub,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,sub,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,sub,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,sub,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3I_AssignValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.I', 26);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.VW x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E3.I! x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E1.AI x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E2.AI x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E3.AI x=NEW,buf,buf,No r=NEW,avw,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3I_AssignModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Run(1, 'E3.I', 27);
        Observer.ObserveError('err');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('err|text', 'You cannot change the value of the SystemId field.\\Table: XRT O3 Tbl\\Identification fields and values:\K=''NEW''');
        Observer.Expect('err|code', '19@1438');
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BM x=NEW,amt,buf,No r=NEW,amt,buf,No ; E2.BM x=NEW,amt,buf,No r=NEW,amt,buf,No ; E3.BM x=NEW,amt,buf,No r=NEW,amt,buf,No ; T.M x=NEW,amt,buf,No r=NEW,amt,buf,No ; E1.M x=NEW,amt,buf,No r=NEW,amt,buf,No ; E2.M x=NEW,amt,buf,No r=NEW,amt,buf,No ; E3.M x=NEW,amt,buf,No r=NEW,amt,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3AI_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.AI', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI! x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3AI_ValV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.AI', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI! x=NEW,buf,buf,No r=NEW,val,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3AI_ValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.AI', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.VW x=NEW,buf,buf,No r=NEW,buf,vlw,No ; E3.AI! x=NEW,buf,buf,No r=NEW,buf,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3AI_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.AI', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI! x=NEW,buf,buf,No r=NEW,asg,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3AI_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.AI', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI! x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3AI_Find()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.AI', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI! x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3AI_SetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.AI', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI! x=NEW,buf,buf,No,{V: flt} r=NEW,buf,buf,No,{V: flt}');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3AI_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.AI', 8);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI! x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3AI_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.AI', 9);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BM x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BM x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BM x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.M x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.M x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.M x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.M x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AM x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AM x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AM x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI! x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3AI_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.AI', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI! x=NEW,buf,buf,No r=NEW,buf,buf,Yes');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3AI_TestField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.AI', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI! x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3AI_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.AI', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI! x=NEW,buf,buf,No r=NEW,,,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3AI_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.AI', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI! x=NEW,buf,buf,No r=NEW,trf,trf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3AI_Proc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.AI', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; XP3 x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E3.AI! x=NEW,buf,buf,No r=NEW,xpr,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3AI_ProcUnq()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.AI', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; XP3 x=NEW,buf,buf,No r=NEW,xpr,buf,No ; E3.AI! x=NEW,buf,buf,No r=NEW,xpr,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3AI_TableProc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.AI', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; P x=NEW,buf,buf,No r=NEW,tpr,buf,No ; E3.AI! x=NEW,buf,buf,No r=NEW,tpr,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3AI_CuVarNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.AI', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI! x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3AI_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.AI', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; CV r=NEW,cuv,buf,No ; E3.AI! x=NEW,buf,buf,No r=NEW,cuv,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3AI_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.AI', 19);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; CL r=NEW,cvl,buf,No ; E3.AI! x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3AI_EvRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.AI', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; S r=NEW,buf,buf,No ; E3.AI! x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3AI_EvChange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.AI', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; S r=NEW,sub,buf,No ; E3.AI! x=NEW,buf,buf,No r=NEW,sub,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3AI_EvByVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.AI', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; SV r=NEW,svl,buf,No ; CE r=NEW,buf,buf,No ; E3.AI! x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3AI_Manual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.AI', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; MS r=NEW,man,buf,No ; E3.AI! x=NEW,buf,buf,No r=NEW,man,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3AI_ProcCuNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.AI', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; XC3 x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI! x=NEW,buf,buf,No r=NEW,buf,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3AI_ProcCuSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.AI', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; S r=NEW,sub,buf,No ; XC3 x=NEW,buf,buf,No r=NEW,sub,buf,No ; E3.AI! x=NEW,buf,buf,No r=NEW,sub,buf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3AI_AssignValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.AI', 26);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.VW x=NEW,buf,buf,No r=NEW,avw,vlw,No ; E3.AI! x=NEW,buf,buf,No r=NEW,avw,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Ins_E3AI_AssignModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E3.AI', 27);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.BI x=NEW,buf,buf,No r=NEW,buf,buf,No ; T.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.I x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E2.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E3.AI x=NEW,buf,buf,No r=NEW,buf,buf,No ; E1.BM x=NEW,amt,buf,No r=NEW,amt,buf,No ; E2.BM x=NEW,amt,buf,No r=NEW,amt,buf,No ; E3.BM x=NEW,amt,buf,No r=NEW,amt,buf,No ; T.M x=NEW,amt,buf,No r=NEW,amt,buf,No ; E1.M x=NEW,amt,buf,No r=NEW,amt,buf,No ; E2.M x=NEW,amt,buf,No r=NEW,amt,buf,No ; E3.M x=NEW,amt,buf,No r=NEW,amt,buf,No ; E1.AM x=NEW,amt,buf,No r=NEW,amt,buf,No ; E2.AM x=NEW,amt,buf,No r=NEW,amt,buf,No ; E3.AM x=NEW,amt,buf,No r=NEW,amt,buf,No ; E3.AI! x=NEW,buf,buf,No r=NEW,amt,buf,No');
        Observer.Verify();
    end;
}
