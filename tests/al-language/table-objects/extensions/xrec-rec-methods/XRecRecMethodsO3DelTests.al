// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160); the set's Log codeunit (SingleInstance), Tbl, Doer, Subs, Manual and table extensions
//   (XRecRecMethods*Objects/Ext/Subs.al here and Xrt*.al in the xapp folders).
// Probe (al-runner issue 6924): what xRec holds in the insert, delete, modify and rename triggers after code in an earlier
//   trigger, or in the same trigger, ran a method on Rec. One test is one act at one trigger position: the table's own
//   trigger, or OnBefore, On or OnAfter of each table extension. Every trigger logs xRec and Rec (K, V, W, the FlowField F
//   and GetFilters) on entry, and again after the act ("!"). The test runs the operation on a stored row K='OLD', V='sto',
//   W='sto', with V (and for Insert K='NEW', W) set to 'buf' in the buffer before the call.
//   Set: O3: table in XApp A, table extensions in XApp B, XApp D and XApp C. Delete(true). The O3 set has two test codeunits (Ins, Del): BC 27 reports at most 500 tests of one test codeunit.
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

codeunit 78982 "XRT O3 Del Tests"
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
    procedure O3_Del_TD_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_TD_ValV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,val,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,val,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,val,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,val,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,val,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,val,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,val,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_TD_ValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.VW x=OLD,buf,sto,No r=OLD,buf,vlw,No ; T.D! x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_TD_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,asg,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,asg,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,asg,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,asg,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,asg,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,asg,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,asg,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_TD_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,sto,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,sto,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,sto,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,sto,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,sto,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,sto,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,sto,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_TD_Find()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,sto,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,sto,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,sto,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,sto,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,sto,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,sto,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,sto,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_TD_SetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D! x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E1.D x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E2.D x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E3.D x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E1.AD x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E2.AD x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E3.AD x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt}');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_TD_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 8);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_TD_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 9);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_TD_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,Yes');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_TD_TestField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_TD_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,,,No ; E1.D x=OLD,buf,sto,No r=OLD,,,No ; E2.D x=OLD,buf,sto,No r=OLD,,,No ; E3.D x=OLD,buf,sto,No r=OLD,,,No ; E1.AD x=OLD,buf,sto,No r=OLD,,,No ; E2.AD x=OLD,buf,sto,No r=OLD,,,No ; E3.AD x=OLD,buf,sto,No r=OLD,,,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_TD_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,trf,trf,No ; E1.D x=OLD,buf,sto,No r=OLD,trf,trf,No ; E2.D x=OLD,buf,sto,No r=OLD,trf,trf,No ; E3.D x=OLD,buf,sto,No r=OLD,trf,trf,No ; E1.AD x=OLD,buf,sto,No r=OLD,trf,trf,No ; E2.AD x=OLD,buf,sto,No r=OLD,trf,trf,No ; E3.AD x=OLD,buf,sto,No r=OLD,trf,trf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_TD_Proc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; P x=OLD,buf,sto,No r=OLD,tpr,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,tpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_TD_ProcUnq()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; P x=OLD,buf,sto,No r=OLD,tpr,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,tpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_TD_CuVarNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_TD_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; CV r=OLD,cuv,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,cuv,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_TD_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 19);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; CL r=OLD,cvl,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_TD_EvRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,buf,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_TD_EvChange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,sub,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,sub,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,sub,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,sub,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,sub,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,sub,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_TD_EvByVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; SV r=OLD,svl,sto,No ; CE r=OLD,buf,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_TD_Manual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; MS r=OLD,man,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,man,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,man,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,man,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,man,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,man,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,man,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,man,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_TD_ProcCuNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; PC x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_TD_ProcCuSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,sub,sto,No ; PC x=OLD,buf,sto,No r=OLD,sub,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,sub,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,sub,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,sub,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,sub,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,sub,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_TD_AssignValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 26);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.VW x=OLD,buf,sto,No r=OLD,avw,vlw,No ; T.D! x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E1.D x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E2.D x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E3.D x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E1.AD x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E2.AD x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E3.AD x=OLD,buf,sto,No r=OLD,avw,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_TD_AssignModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 27);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM x=OLD,amt,sto,No r=OLD,amt,sto,No ; E2.BM x=OLD,amt,sto,No r=OLD,amt,sto,No ; E3.BM x=OLD,amt,sto,No r=OLD,amt,sto,No ; T.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E1.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E2.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E3.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E1.AM x=OLD,amt,sto,No r=OLD,amt,sto,No ; E2.AM x=OLD,amt,sto,No r=OLD,amt,sto,No ; E3.AM x=OLD,amt,sto,No r=OLD,amt,sto,No ; T.D! x=OLD,buf,sto,No r=OLD,amt,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,amt,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,amt,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,amt,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,amt,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,amt,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,amt,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1BD_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1BD_ValV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,val,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,val,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,val,sto,No ; T.D x=OLD,buf,sto,No r=OLD,val,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,val,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,val,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,val,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,val,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,val,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,val,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1BD_ValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.VW x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E1.BD! x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,vlw,No ; T.D x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1BD_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,asg,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,asg,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,asg,sto,No ; T.D x=OLD,buf,sto,No r=OLD,asg,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,asg,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,asg,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,asg,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,asg,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,asg,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,asg,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1BD_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,sto,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,sto,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,sto,sto,No ; T.D x=OLD,buf,sto,No r=OLD,sto,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,sto,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,sto,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,sto,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,sto,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,sto,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,sto,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1BD_Find()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,sto,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,sto,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,sto,sto,No ; T.D x=OLD,buf,sto,No r=OLD,sto,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,sto,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,sto,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,sto,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,sto,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,sto,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,sto,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1BD_SetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BD! x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E2.BD x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E3.BD x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; T.D x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E1.D x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E2.D x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E3.D x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E1.AD x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E2.AD x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E3.AD x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt}');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1BD_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 8);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1BD_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 9);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1BD_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,Yes');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1BD_TestField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1BD_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,,,No ; E2.BD x=OLD,buf,sto,No r=OLD,,,No ; E3.BD x=OLD,buf,sto,No r=OLD,,,No ; T.D x=OLD,buf,sto,No r=OLD,,,No ; E1.D x=OLD,buf,sto,No r=OLD,,,No ; E2.D x=OLD,buf,sto,No r=OLD,,,No ; E3.D x=OLD,buf,sto,No r=OLD,,,No ; E1.AD x=OLD,buf,sto,No r=OLD,,,No ; E2.AD x=OLD,buf,sto,No r=OLD,,,No ; E3.AD x=OLD,buf,sto,No r=OLD,,,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1BD_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,trf,trf,No ; E2.BD x=OLD,buf,sto,No r=OLD,trf,trf,No ; E3.BD x=OLD,buf,sto,No r=OLD,trf,trf,No ; T.D x=OLD,buf,sto,No r=OLD,trf,trf,No ; E1.D x=OLD,buf,sto,No r=OLD,trf,trf,No ; E2.D x=OLD,buf,sto,No r=OLD,trf,trf,No ; E3.D x=OLD,buf,sto,No r=OLD,trf,trf,No ; E1.AD x=OLD,buf,sto,No r=OLD,trf,trf,No ; E2.AD x=OLD,buf,sto,No r=OLD,trf,trf,No ; E3.AD x=OLD,buf,sto,No r=OLD,trf,trf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1BD_Proc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; XP1 x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,xpr,sto,No ; T.D x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,xpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1BD_ProcUnq()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; XP1 x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,xpr,sto,No ; T.D x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,xpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1BD_TableProc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; P x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,tpr,sto,No ; T.D x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,tpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1BD_CuVarNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1BD_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; CV r=OLD,cuv,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,cuv,sto,No ; T.D x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,cuv,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1BD_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 19);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; CL r=OLD,cvl,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1BD_EvRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,buf,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1BD_EvChange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,sub,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,sub,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,sub,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,sub,sto,No ; T.D x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,sub,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,sub,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,sub,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,sub,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,sub,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1BD_EvByVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; SV r=OLD,svl,sto,No ; CE r=OLD,buf,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1BD_Manual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; MS r=OLD,man,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,man,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,man,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,man,sto,No ; T.D x=OLD,buf,sto,No r=OLD,man,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,man,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,man,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,man,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,man,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,man,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,man,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1BD_ProcCuNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; XC1 x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1BD_ProcCuSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,sub,sto,No ; XC1 x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,sub,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,sub,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,sub,sto,No ; T.D x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,sub,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,sub,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,sub,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,sub,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,sub,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1BD_AssignValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 26);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.VW x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E1.BD! x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E2.BD x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E3.BD x=OLD,buf,sto,No r=OLD,avw,vlw,No ; T.D x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E1.D x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E2.D x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E3.D x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E1.AD x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E2.AD x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E3.AD x=OLD,buf,sto,No r=OLD,avw,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1BD_AssignModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.BD', 27);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM x=OLD,amt,sto,No r=OLD,amt,sto,No ; E2.BM x=OLD,amt,sto,No r=OLD,amt,sto,No ; E3.BM x=OLD,amt,sto,No r=OLD,amt,sto,No ; T.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E1.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E2.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E3.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E1.AM x=OLD,amt,sto,No r=OLD,amt,sto,No ; E2.AM x=OLD,amt,sto,No r=OLD,amt,sto,No ; E3.AM x=OLD,amt,sto,No r=OLD,amt,sto,No ; E1.BD! x=OLD,buf,sto,No r=OLD,amt,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,amt,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,amt,sto,No ; T.D x=OLD,buf,sto,No r=OLD,amt,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,amt,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,amt,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,amt,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,amt,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,amt,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,amt,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1D_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1D_ValV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,val,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,val,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,val,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,val,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,val,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,val,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1D_ValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.VW x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E1.D! x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1D_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,asg,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,asg,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,asg,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,asg,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,asg,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,asg,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1D_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,sto,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,sto,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,sto,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,sto,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,sto,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,sto,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1D_Find()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,sto,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,sto,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,sto,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,sto,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,sto,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,sto,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1D_SetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D! x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E2.D x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E3.D x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E1.AD x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E2.AD x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E3.AD x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt}');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1D_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 8);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1D_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 9);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1D_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,Yes');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1D_TestField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1D_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,,,No ; E2.D x=OLD,buf,sto,No r=OLD,,,No ; E3.D x=OLD,buf,sto,No r=OLD,,,No ; E1.AD x=OLD,buf,sto,No r=OLD,,,No ; E2.AD x=OLD,buf,sto,No r=OLD,,,No ; E3.AD x=OLD,buf,sto,No r=OLD,,,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1D_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,trf,trf,No ; E2.D x=OLD,buf,sto,No r=OLD,trf,trf,No ; E3.D x=OLD,buf,sto,No r=OLD,trf,trf,No ; E1.AD x=OLD,buf,sto,No r=OLD,trf,trf,No ; E2.AD x=OLD,buf,sto,No r=OLD,trf,trf,No ; E3.AD x=OLD,buf,sto,No r=OLD,trf,trf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1D_Proc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; XP1 x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,xpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1D_ProcUnq()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; XP1 x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,xpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1D_TableProc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; P x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,tpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1D_CuVarNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1D_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; CV r=OLD,cuv,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,cuv,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1D_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 19);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; CL r=OLD,cvl,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1D_EvRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,buf,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1D_EvChange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,sub,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,sub,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,sub,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,sub,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,sub,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,sub,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1D_EvByVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; SV r=OLD,svl,sto,No ; CE r=OLD,buf,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1D_Manual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; MS r=OLD,man,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,man,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,man,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,man,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,man,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,man,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,man,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1D_ProcCuNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; XC1 x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1D_ProcCuSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,sub,sto,No ; XC1 x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,sub,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,sub,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,sub,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,sub,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,sub,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1D_AssignValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 26);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.VW x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E1.D! x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E2.D x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E3.D x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E1.AD x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E2.AD x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E3.AD x=OLD,buf,sto,No r=OLD,avw,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1D_AssignModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.D', 27);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM x=OLD,amt,sto,No r=OLD,amt,sto,No ; E2.BM x=OLD,amt,sto,No r=OLD,amt,sto,No ; E3.BM x=OLD,amt,sto,No r=OLD,amt,sto,No ; T.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E1.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E2.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E3.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E1.AM x=OLD,amt,sto,No r=OLD,amt,sto,No ; E2.AM x=OLD,amt,sto,No r=OLD,amt,sto,No ; E3.AM x=OLD,amt,sto,No r=OLD,amt,sto,No ; E1.D! x=OLD,buf,sto,No r=OLD,amt,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,amt,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,amt,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,amt,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,amt,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,amt,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1AD_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1AD_ValV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,val,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,val,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,val,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1AD_ValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.VW x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E1.AD! x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1AD_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,asg,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,asg,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,asg,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1AD_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1AD_Find()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1AD_SetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD! x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E2.AD x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E3.AD x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt}');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1AD_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 8);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1AD_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 9);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1AD_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1AD_TestField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1AD_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,,,No ; E2.AD x=OLD,buf,sto,No r=OLD,,,No ; E3.AD x=OLD,buf,sto,No r=OLD,,,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1AD_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,trf,trf,No ; E2.AD x=OLD,buf,sto,No r=OLD,trf,trf,No ; E3.AD x=OLD,buf,sto,No r=OLD,trf,trf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1AD_Proc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; XP1 x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,xpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1AD_ProcUnq()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; XP1 x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,xpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1AD_TableProc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; P x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,tpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1AD_CuVarNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1AD_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; CV r=OLD,cuv,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,cuv,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1AD_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 19);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; CL r=OLD,cvl,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1AD_EvRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,buf,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1AD_EvChange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,sub,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,sub,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,sub,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,sub,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1AD_EvByVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; SV r=OLD,svl,sto,No ; CE r=OLD,buf,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1AD_Manual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; MS r=OLD,man,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,man,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,man,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,man,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1AD_ProcCuNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; XC1 x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1AD_ProcCuSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,sub,sto,No ; XC1 x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,sub,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,sub,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,sub,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1AD_AssignValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 26);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.VW x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E1.AD! x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E2.AD x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E3.AD x=OLD,buf,sto,No r=OLD,avw,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E1AD_AssignModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E1.AD', 27);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM x=OLD,amt,sto,No r=OLD,amt,sto,No ; E2.BM x=OLD,amt,sto,No r=OLD,amt,sto,No ; E3.BM x=OLD,amt,sto,No r=OLD,amt,sto,No ; T.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E1.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E2.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E3.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E1.AD! x=OLD,buf,sto,No r=OLD,amt,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,amt,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,amt,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2BD_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.BD', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2BD_ValV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.BD', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD! x=OLD,buf,sto,No r=OLD,val,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,val,sto,No ; T.D x=OLD,buf,sto,No r=OLD,val,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,val,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,val,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,val,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,val,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,val,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,val,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2BD_ValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.BD', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.VW x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E2.BD! x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,vlw,No ; T.D x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2BD_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.BD', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD! x=OLD,buf,sto,No r=OLD,asg,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,asg,sto,No ; T.D x=OLD,buf,sto,No r=OLD,asg,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,asg,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,asg,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,asg,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,asg,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,asg,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,asg,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2BD_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.BD', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD! x=OLD,buf,sto,No r=OLD,sto,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,sto,sto,No ; T.D x=OLD,buf,sto,No r=OLD,sto,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,sto,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,sto,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,sto,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,sto,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,sto,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,sto,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2BD_Find()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.BD', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD! x=OLD,buf,sto,No r=OLD,sto,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,sto,sto,No ; T.D x=OLD,buf,sto,No r=OLD,sto,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,sto,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,sto,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,sto,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,sto,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,sto,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,sto,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2BD_SetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.BD', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD! x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E3.BD x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; T.D x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E1.D x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E2.D x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E3.D x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E1.AD x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E2.AD x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E3.AD x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt}');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2BD_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.BD', 8);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2BD_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.BD', 9);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2BD_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.BD', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD! x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,Yes');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2BD_TestField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.BD', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2BD_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.BD', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD! x=OLD,buf,sto,No r=OLD,,,No ; E3.BD x=OLD,buf,sto,No r=OLD,,,No ; T.D x=OLD,buf,sto,No r=OLD,,,No ; E1.D x=OLD,buf,sto,No r=OLD,,,No ; E2.D x=OLD,buf,sto,No r=OLD,,,No ; E3.D x=OLD,buf,sto,No r=OLD,,,No ; E1.AD x=OLD,buf,sto,No r=OLD,,,No ; E2.AD x=OLD,buf,sto,No r=OLD,,,No ; E3.AD x=OLD,buf,sto,No r=OLD,,,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2BD_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.BD', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD! x=OLD,buf,sto,No r=OLD,trf,trf,No ; E3.BD x=OLD,buf,sto,No r=OLD,trf,trf,No ; T.D x=OLD,buf,sto,No r=OLD,trf,trf,No ; E1.D x=OLD,buf,sto,No r=OLD,trf,trf,No ; E2.D x=OLD,buf,sto,No r=OLD,trf,trf,No ; E3.D x=OLD,buf,sto,No r=OLD,trf,trf,No ; E1.AD x=OLD,buf,sto,No r=OLD,trf,trf,No ; E2.AD x=OLD,buf,sto,No r=OLD,trf,trf,No ; E3.AD x=OLD,buf,sto,No r=OLD,trf,trf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2BD_Proc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.BD', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; XP2 x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E2.BD! x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,xpr,sto,No ; T.D x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,xpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2BD_ProcUnq()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.BD', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; XP2 x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E2.BD! x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,xpr,sto,No ; T.D x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,xpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2BD_TableProc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.BD', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; P x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E2.BD! x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,tpr,sto,No ; T.D x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,tpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2BD_CuVarNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.BD', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2BD_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.BD', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; CV r=OLD,cuv,sto,No ; E2.BD! x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,cuv,sto,No ; T.D x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,cuv,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2BD_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.BD', 19);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; CL r=OLD,cvl,sto,No ; E2.BD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2BD_EvRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.BD', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,buf,sto,No ; E2.BD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2BD_EvChange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.BD', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,sub,sto,No ; E2.BD! x=OLD,buf,sto,No r=OLD,sub,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,sub,sto,No ; T.D x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,sub,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,sub,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,sub,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,sub,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,sub,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2BD_EvByVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.BD', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; SV r=OLD,svl,sto,No ; CE r=OLD,buf,sto,No ; E2.BD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2BD_Manual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.BD', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; MS r=OLD,man,sto,No ; E2.BD! x=OLD,buf,sto,No r=OLD,man,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,man,sto,No ; T.D x=OLD,buf,sto,No r=OLD,man,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,man,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,man,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,man,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,man,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,man,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,man,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2BD_ProcCuNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.BD', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; XC2 x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2BD_ProcCuSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.BD', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,sub,sto,No ; XC2 x=OLD,buf,sto,No r=OLD,sub,sto,No ; E2.BD! x=OLD,buf,sto,No r=OLD,sub,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,sub,sto,No ; T.D x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,sub,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,sub,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,sub,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,sub,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,sub,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2BD_AssignValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.BD', 26);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.VW x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E2.BD! x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E3.BD x=OLD,buf,sto,No r=OLD,avw,vlw,No ; T.D x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E1.D x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E2.D x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E3.D x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E1.AD x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E2.AD x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E3.AD x=OLD,buf,sto,No r=OLD,avw,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2BD_AssignModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.BD', 27);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM x=OLD,amt,sto,No r=OLD,amt,sto,No ; E2.BM x=OLD,amt,sto,No r=OLD,amt,sto,No ; E3.BM x=OLD,amt,sto,No r=OLD,amt,sto,No ; T.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E1.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E2.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E3.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E1.AM x=OLD,amt,sto,No r=OLD,amt,sto,No ; E2.AM x=OLD,amt,sto,No r=OLD,amt,sto,No ; E3.AM x=OLD,amt,sto,No r=OLD,amt,sto,No ; E2.BD! x=OLD,buf,sto,No r=OLD,amt,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,amt,sto,No ; T.D x=OLD,buf,sto,No r=OLD,amt,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,amt,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,amt,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,amt,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,amt,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,amt,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,amt,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2D_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.D', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2D_ValV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.D', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D! x=OLD,buf,sto,No r=OLD,val,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,val,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,val,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,val,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,val,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2D_ValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.D', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.VW x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E2.D! x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2D_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.D', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D! x=OLD,buf,sto,No r=OLD,asg,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,asg,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,asg,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,asg,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,asg,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2D_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.D', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D! x=OLD,buf,sto,No r=OLD,sto,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,sto,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,sto,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,sto,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,sto,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2D_Find()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.D', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D! x=OLD,buf,sto,No r=OLD,sto,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,sto,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,sto,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,sto,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,sto,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2D_SetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.D', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D! x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E3.D x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E1.AD x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E2.AD x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E3.AD x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt}');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2D_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.D', 8);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2D_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.D', 9);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2D_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.D', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D! x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,Yes');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2D_TestField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.D', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2D_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.D', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D! x=OLD,buf,sto,No r=OLD,,,No ; E3.D x=OLD,buf,sto,No r=OLD,,,No ; E1.AD x=OLD,buf,sto,No r=OLD,,,No ; E2.AD x=OLD,buf,sto,No r=OLD,,,No ; E3.AD x=OLD,buf,sto,No r=OLD,,,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2D_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.D', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D! x=OLD,buf,sto,No r=OLD,trf,trf,No ; E3.D x=OLD,buf,sto,No r=OLD,trf,trf,No ; E1.AD x=OLD,buf,sto,No r=OLD,trf,trf,No ; E2.AD x=OLD,buf,sto,No r=OLD,trf,trf,No ; E3.AD x=OLD,buf,sto,No r=OLD,trf,trf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2D_Proc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.D', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; XP2 x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E2.D! x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,xpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2D_ProcUnq()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.D', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; XP2 x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E2.D! x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,xpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2D_TableProc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.D', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; P x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E2.D! x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,tpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2D_CuVarNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.D', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2D_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.D', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; CV r=OLD,cuv,sto,No ; E2.D! x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,cuv,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2D_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.D', 19);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; CL r=OLD,cvl,sto,No ; E2.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2D_EvRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.D', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,buf,sto,No ; E2.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2D_EvChange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.D', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,sub,sto,No ; E2.D! x=OLD,buf,sto,No r=OLD,sub,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,sub,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,sub,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,sub,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2D_EvByVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.D', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; SV r=OLD,svl,sto,No ; CE r=OLD,buf,sto,No ; E2.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2D_Manual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.D', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; MS r=OLD,man,sto,No ; E2.D! x=OLD,buf,sto,No r=OLD,man,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,man,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,man,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,man,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,man,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2D_ProcCuNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.D', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; XC2 x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2D_ProcCuSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.D', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,sub,sto,No ; XC2 x=OLD,buf,sto,No r=OLD,sub,sto,No ; E2.D! x=OLD,buf,sto,No r=OLD,sub,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,sub,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,sub,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,sub,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2D_AssignValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.D', 26);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.VW x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E2.D! x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E3.D x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E1.AD x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E2.AD x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E3.AD x=OLD,buf,sto,No r=OLD,avw,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2D_AssignModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.D', 27);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM x=OLD,amt,sto,No r=OLD,amt,sto,No ; E2.BM x=OLD,amt,sto,No r=OLD,amt,sto,No ; E3.BM x=OLD,amt,sto,No r=OLD,amt,sto,No ; T.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E1.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E2.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E3.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E1.AM x=OLD,amt,sto,No r=OLD,amt,sto,No ; E2.AM x=OLD,amt,sto,No r=OLD,amt,sto,No ; E3.AM x=OLD,amt,sto,No r=OLD,amt,sto,No ; E2.D! x=OLD,buf,sto,No r=OLD,amt,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,amt,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,amt,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,amt,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,amt,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2AD_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.AD', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2AD_ValV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.AD', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD! x=OLD,buf,sto,No r=OLD,val,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,val,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2AD_ValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.AD', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.VW x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E2.AD! x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2AD_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.AD', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD! x=OLD,buf,sto,No r=OLD,asg,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,asg,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2AD_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.AD', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2AD_Find()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.AD', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2AD_SetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.AD', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD! x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E3.AD x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt}');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2AD_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.AD', 8);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2AD_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.AD', 9);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2AD_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.AD', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2AD_TestField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.AD', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2AD_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.AD', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD! x=OLD,buf,sto,No r=OLD,,,No ; E3.AD x=OLD,buf,sto,No r=OLD,,,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2AD_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.AD', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD! x=OLD,buf,sto,No r=OLD,trf,trf,No ; E3.AD x=OLD,buf,sto,No r=OLD,trf,trf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2AD_Proc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.AD', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; XP2 x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E2.AD! x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,xpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2AD_ProcUnq()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.AD', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; XP2 x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E2.AD! x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,xpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2AD_TableProc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.AD', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; P x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E2.AD! x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,tpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2AD_CuVarNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.AD', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2AD_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.AD', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; CV r=OLD,cuv,sto,No ; E2.AD! x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,cuv,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2AD_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.AD', 19);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; CL r=OLD,cvl,sto,No ; E2.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2AD_EvRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.AD', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,buf,sto,No ; E2.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2AD_EvChange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.AD', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,sub,sto,No ; E2.AD! x=OLD,buf,sto,No r=OLD,sub,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,sub,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2AD_EvByVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.AD', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; SV r=OLD,svl,sto,No ; CE r=OLD,buf,sto,No ; E2.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2AD_Manual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.AD', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; MS r=OLD,man,sto,No ; E2.AD! x=OLD,buf,sto,No r=OLD,man,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,man,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2AD_ProcCuNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.AD', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; XC2 x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2AD_ProcCuSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.AD', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,sub,sto,No ; XC2 x=OLD,buf,sto,No r=OLD,sub,sto,No ; E2.AD! x=OLD,buf,sto,No r=OLD,sub,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,sub,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2AD_AssignValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.AD', 26);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.VW x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E2.AD! x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E3.AD x=OLD,buf,sto,No r=OLD,avw,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E2AD_AssignModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E2.AD', 27);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM x=OLD,amt,sto,No r=OLD,amt,sto,No ; E2.BM x=OLD,amt,sto,No r=OLD,amt,sto,No ; E3.BM x=OLD,amt,sto,No r=OLD,amt,sto,No ; T.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E1.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E2.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E3.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E2.AD! x=OLD,buf,sto,No r=OLD,amt,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,amt,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3BD_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.BD', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3BD_ValV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.BD', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD! x=OLD,buf,sto,No r=OLD,val,sto,No ; T.D x=OLD,buf,sto,No r=OLD,val,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,val,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,val,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,val,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,val,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,val,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,val,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3BD_ValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.BD', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.VW x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E3.BD! x=OLD,buf,sto,No r=OLD,buf,vlw,No ; T.D x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3BD_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.BD', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD! x=OLD,buf,sto,No r=OLD,asg,sto,No ; T.D x=OLD,buf,sto,No r=OLD,asg,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,asg,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,asg,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,asg,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,asg,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,asg,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,asg,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3BD_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.BD', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD! x=OLD,buf,sto,No r=OLD,sto,sto,No ; T.D x=OLD,buf,sto,No r=OLD,sto,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,sto,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,sto,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,sto,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,sto,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,sto,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,sto,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3BD_Find()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.BD', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD! x=OLD,buf,sto,No r=OLD,sto,sto,No ; T.D x=OLD,buf,sto,No r=OLD,sto,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,sto,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,sto,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,sto,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,sto,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,sto,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,sto,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3BD_SetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.BD', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD! x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; T.D x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E1.D x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E2.D x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E3.D x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E1.AD x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E2.AD x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E3.AD x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt}');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3BD_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.BD', 8);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3BD_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.BD', 9);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3BD_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.BD', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD! x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,Yes');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3BD_TestField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.BD', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3BD_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.BD', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD! x=OLD,buf,sto,No r=OLD,,,No ; T.D x=OLD,buf,sto,No r=OLD,,,No ; E1.D x=OLD,buf,sto,No r=OLD,,,No ; E2.D x=OLD,buf,sto,No r=OLD,,,No ; E3.D x=OLD,buf,sto,No r=OLD,,,No ; E1.AD x=OLD,buf,sto,No r=OLD,,,No ; E2.AD x=OLD,buf,sto,No r=OLD,,,No ; E3.AD x=OLD,buf,sto,No r=OLD,,,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3BD_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.BD', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD! x=OLD,buf,sto,No r=OLD,trf,trf,No ; T.D x=OLD,buf,sto,No r=OLD,trf,trf,No ; E1.D x=OLD,buf,sto,No r=OLD,trf,trf,No ; E2.D x=OLD,buf,sto,No r=OLD,trf,trf,No ; E3.D x=OLD,buf,sto,No r=OLD,trf,trf,No ; E1.AD x=OLD,buf,sto,No r=OLD,trf,trf,No ; E2.AD x=OLD,buf,sto,No r=OLD,trf,trf,No ; E3.AD x=OLD,buf,sto,No r=OLD,trf,trf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3BD_Proc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.BD', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; XP3 x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E3.BD! x=OLD,buf,sto,No r=OLD,xpr,sto,No ; T.D x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,xpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3BD_ProcUnq()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.BD', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; XP3 x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E3.BD! x=OLD,buf,sto,No r=OLD,xpr,sto,No ; T.D x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,xpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3BD_TableProc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.BD', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; P x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E3.BD! x=OLD,buf,sto,No r=OLD,tpr,sto,No ; T.D x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,tpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3BD_CuVarNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.BD', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3BD_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.BD', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; CV r=OLD,cuv,sto,No ; E3.BD! x=OLD,buf,sto,No r=OLD,cuv,sto,No ; T.D x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,cuv,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3BD_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.BD', 19);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; CL r=OLD,cvl,sto,No ; E3.BD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3BD_EvRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.BD', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,buf,sto,No ; E3.BD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3BD_EvChange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.BD', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,sub,sto,No ; E3.BD! x=OLD,buf,sto,No r=OLD,sub,sto,No ; T.D x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,sub,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,sub,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,sub,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,sub,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,sub,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3BD_EvByVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.BD', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; SV r=OLD,svl,sto,No ; CE r=OLD,buf,sto,No ; E3.BD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3BD_Manual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.BD', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; MS r=OLD,man,sto,No ; E3.BD! x=OLD,buf,sto,No r=OLD,man,sto,No ; T.D x=OLD,buf,sto,No r=OLD,man,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,man,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,man,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,man,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,man,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,man,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,man,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3BD_ProcCuNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.BD', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; XC3 x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD! x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3BD_ProcCuSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.BD', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,sub,sto,No ; XC3 x=OLD,buf,sto,No r=OLD,sub,sto,No ; E3.BD! x=OLD,buf,sto,No r=OLD,sub,sto,No ; T.D x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,sub,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,sub,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,sub,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,sub,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,sub,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3BD_AssignValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.BD', 26);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.VW x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E3.BD! x=OLD,buf,sto,No r=OLD,avw,vlw,No ; T.D x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E1.D x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E2.D x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E3.D x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E1.AD x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E2.AD x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E3.AD x=OLD,buf,sto,No r=OLD,avw,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3BD_AssignModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.BD', 27);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM x=OLD,amt,sto,No r=OLD,amt,sto,No ; E2.BM x=OLD,amt,sto,No r=OLD,amt,sto,No ; E3.BM x=OLD,amt,sto,No r=OLD,amt,sto,No ; T.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E1.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E2.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E3.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E1.AM x=OLD,amt,sto,No r=OLD,amt,sto,No ; E2.AM x=OLD,amt,sto,No r=OLD,amt,sto,No ; E3.AM x=OLD,amt,sto,No r=OLD,amt,sto,No ; E3.BD! x=OLD,buf,sto,No r=OLD,amt,sto,No ; T.D x=OLD,buf,sto,No r=OLD,amt,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,amt,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,amt,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,amt,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,amt,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,amt,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,amt,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3D_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.D', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3D_ValV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.D', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D! x=OLD,buf,sto,No r=OLD,val,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,val,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,val,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,val,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3D_ValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.D', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.VW x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E3.D! x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3D_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.D', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D! x=OLD,buf,sto,No r=OLD,asg,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,asg,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,asg,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,asg,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3D_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.D', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D! x=OLD,buf,sto,No r=OLD,sto,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,sto,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,sto,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,sto,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3D_Find()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.D', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D! x=OLD,buf,sto,No r=OLD,sto,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,sto,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,sto,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,sto,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3D_SetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.D', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D! x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E1.AD x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E2.AD x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt} ; E3.AD x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt}');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3D_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.D', 8);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3D_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.D', 9);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3D_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.D', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D! x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,Yes ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,Yes');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3D_TestField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.D', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3D_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.D', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D! x=OLD,buf,sto,No r=OLD,,,No ; E1.AD x=OLD,buf,sto,No r=OLD,,,No ; E2.AD x=OLD,buf,sto,No r=OLD,,,No ; E3.AD x=OLD,buf,sto,No r=OLD,,,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3D_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.D', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D! x=OLD,buf,sto,No r=OLD,trf,trf,No ; E1.AD x=OLD,buf,sto,No r=OLD,trf,trf,No ; E2.AD x=OLD,buf,sto,No r=OLD,trf,trf,No ; E3.AD x=OLD,buf,sto,No r=OLD,trf,trf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3D_Proc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.D', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; XP3 x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E3.D! x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,xpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3D_ProcUnq()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.D', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; XP3 x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E3.D! x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,xpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3D_TableProc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.D', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; P x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E3.D! x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,tpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3D_CuVarNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.D', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3D_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.D', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; CV r=OLD,cuv,sto,No ; E3.D! x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,cuv,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,cuv,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3D_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.D', 19);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; CL r=OLD,cvl,sto,No ; E3.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3D_EvRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.D', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,buf,sto,No ; E3.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3D_EvChange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.D', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,sub,sto,No ; E3.D! x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,sub,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,sub,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,sub,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3D_EvByVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.D', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; SV r=OLD,svl,sto,No ; CE r=OLD,buf,sto,No ; E3.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3D_Manual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.D', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; MS r=OLD,man,sto,No ; E3.D! x=OLD,buf,sto,No r=OLD,man,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,man,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,man,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,man,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3D_ProcCuNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.D', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; XC3 x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D! x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3D_ProcCuSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.D', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,sub,sto,No ; XC3 x=OLD,buf,sto,No r=OLD,sub,sto,No ; E3.D! x=OLD,buf,sto,No r=OLD,sub,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,sub,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,sub,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,sub,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3D_AssignValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.D', 26);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.VW x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E3.D! x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E1.AD x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E2.AD x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E3.AD x=OLD,buf,sto,No r=OLD,avw,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3D_AssignModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.D', 27);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM x=OLD,amt,sto,No r=OLD,amt,sto,No ; E2.BM x=OLD,amt,sto,No r=OLD,amt,sto,No ; E3.BM x=OLD,amt,sto,No r=OLD,amt,sto,No ; T.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E1.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E2.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E3.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E1.AM x=OLD,amt,sto,No r=OLD,amt,sto,No ; E2.AM x=OLD,amt,sto,No r=OLD,amt,sto,No ; E3.AM x=OLD,amt,sto,No r=OLD,amt,sto,No ; E3.D! x=OLD,buf,sto,No r=OLD,amt,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,amt,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,amt,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,amt,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3AD_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.AD', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3AD_ValV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.AD', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD! x=OLD,buf,sto,No r=OLD,val,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3AD_ValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.AD', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.VW x=OLD,buf,sto,No r=OLD,buf,vlw,No ; E3.AD! x=OLD,buf,sto,No r=OLD,buf,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3AD_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.AD', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD! x=OLD,buf,sto,No r=OLD,asg,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3AD_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.AD', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3AD_Find()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.AD', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3AD_SetRange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.AD', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD! x=OLD,buf,sto,No,{V: flt} r=OLD,buf,sto,No,{V: flt}');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3AD_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.AD', 8);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3AD_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.AD', 9);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BM x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.M x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3AD_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.AD', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3AD_TestField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.AD', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3AD_Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.AD', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD! x=OLD,buf,sto,No r=OLD,,,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3AD_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.AD', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD! x=OLD,buf,sto,No r=OLD,trf,trf,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3AD_Proc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.AD', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; XP3 x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E3.AD! x=OLD,buf,sto,No r=OLD,xpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3AD_ProcUnq()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.AD', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; XP3 x=OLD,buf,sto,No r=OLD,xpr,sto,No ; E3.AD! x=OLD,buf,sto,No r=OLD,xpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3AD_TableProc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.AD', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; P x=OLD,buf,sto,No r=OLD,tpr,sto,No ; E3.AD! x=OLD,buf,sto,No r=OLD,tpr,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3AD_CuVarNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.AD', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3AD_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.AD', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; CV r=OLD,cuv,sto,No ; E3.AD! x=OLD,buf,sto,No r=OLD,cuv,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3AD_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.AD', 19);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; CL r=OLD,cvl,sto,No ; E3.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3AD_EvRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.AD', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,buf,sto,No ; E3.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3AD_EvChange()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.AD', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,sub,sto,No ; E3.AD! x=OLD,buf,sto,No r=OLD,sub,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3AD_EvByVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.AD', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; SV r=OLD,svl,sto,No ; CE r=OLD,buf,sto,No ; E3.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3AD_Manual()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.AD', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; MS r=OLD,man,sto,No ; E3.AD! x=OLD,buf,sto,No r=OLD,man,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3AD_ProcCuNoSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.AD', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; XC3 x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD! x=OLD,buf,sto,No r=OLD,buf,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3AD_ProcCuSub()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.AD', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; S r=OLD,sub,sto,No ; XC3 x=OLD,buf,sto,No r=OLD,sub,sto,No ; E3.AD! x=OLD,buf,sto,No r=OLD,sub,sto,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3AD_AssignValW()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.AD', 26);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.VW x=OLD,buf,sto,No r=OLD,avw,vlw,No ; E3.AD! x=OLD,buf,sto,No r=OLD,avw,vlw,No');
        Observer.Verify();
    end;

    [Test]
    procedure O3_Del_E3AD_AssignModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E3.AD', 27);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E1.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.BD x=OLD,buf,sto,No r=OLD,buf,sto,No ; T.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.D x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E2.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E3.AD x=OLD,buf,sto,No r=OLD,buf,sto,No ; E1.BM x=OLD,amt,sto,No r=OLD,amt,sto,No ; E2.BM x=OLD,amt,sto,No r=OLD,amt,sto,No ; E3.BM x=OLD,amt,sto,No r=OLD,amt,sto,No ; T.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E1.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E2.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E3.M x=OLD,amt,sto,No r=OLD,amt,sto,No ; E3.AD! x=OLD,buf,sto,No r=OLD,amt,sto,No');
        Observer.Verify();
    end;
}
