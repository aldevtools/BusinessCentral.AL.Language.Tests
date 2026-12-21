// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects in XRecVarFieldsObjects.al (79260-79263, 79265): table, table extension,
//   the codeunit with a var parameter and an integration event, its subscriber, and the SingleInstance log.
// Probe (al-runner issue 6924): one changed fact per cell next to the xRec var-parameter cells (xrec-rec-methods, corpus
//   PR 1912) and the call-shape cells of this folder (XRecCallShapesTests.al, corpus PR 1938). Each test runs one route at one
//   trigger position of Insert(true), Delete(true), Modify(true) or Rename: the table's trigger (T), the table extension's
//   OnBefore<Op> (EB), On<Op> (EO, only the Tmp/Nrm set) or OnAfter<Op> (EA). The stored row is K='OLD', V='sto'; the buffer has V='buf' (K='NEW' for Insert)
//   before the call; Rename goes to 'REN'. Log lines are "<tag> x=<xRec K,V> r=<Rec K,V>". Every trigger logs on entry
//   (E.B<Op>, T.<Op>, E.O<Op>, E.A<Op>) and again after the route ("!").
//   Routes:
//   - WriteThenRead: the trigger sets xRec.V := 'xw', then calls Rec.ReadX() (a table procedure, logs its own xRec: "tp")
//     and, in the extension, Rec.EReadX() (an extension procedure: "ep"). No xRec is passed.
//   - CuWriteThenRead: Cu.WriteVar(Rec, xRec) sets X.V := 'cw' ("c<", "c>"), then the same reads.
//   - ReadWriteRead: Rec.ReadX() first, then xRec.V := 'xw', then the reads again.
//   - TabProcWritesOwn / ExtProcWritesOwn: a table (extension) procedure on Rec sets its own xRec.V := 'pw' ('qw'): "tw", "ew".
//   - TabProcPassesOwn / ExtProcPassesOwn: a table (extension) procedure on Rec ("p1", "q1") calls Rec.TakeVar(xRec), a table
//     procedure with a var parameter X. TakeVar logs X ("p2") and its own xRec ("p2x"), sets X.V := 'bw', logs both again.
//   - Act<act>: the trigger sets Rec.V := 'rv', runs the act on Rec, then logs xRec and Rec ("f"). WrittenAct<act>: also sets
//     xRec.V := 'xw' before the act. Acts: None, SetCurrentKey(V), Reset, FilterGroup(2) + SetRange(V, 'a') + FilterGroup(0),
//     SetFilter(V, 's*'), CopyFilters from another record with SetRange(K, 'K1').
//   - Tmp_* / Nrm_* (review of runner PR 10290): the 1912 var-parameter shapes on a temporary record (Tmp) and, as the
//     control, on a normal record (Nrm). TPVar: Rec.TPVar(xRec) at the table trigger; EPVar: Rec.EPVar(xRec), an extension
//     procedure; both log X ("t<"/"e<"), set Rec V='rch', log X ("="), set X V='xch', log X (">") and their own xRec
//     ("tx"/"ex"). ChVVCh / ChVVRd: Rec.EChain(xRec) (X by var) logs X ("h<"), calls Cu.Raise(Rec, X) (X by var, "r<", "r>"),
//     which raises an integration event with R and X by var; the subscriber logs X ("s<") and in ChVVCh sets R V='sub'
//     ("s="), X V='sxc' ("s>"); EChain then logs X ("h>") and its own xRec ("hx").
// Facts (measured on local BC 27.5, 28.5 and 29.0 with identical values):
//   - A trigger, every procedure called on Rec (table or extension, qualified, without an xRec argument) and every later trigger
//     of the same Insert, Delete, Modify or Rename read one xRec. A write to it in the trigger, in a codeunit that gets it by var,
//     or in a procedure on Rec (its own xRec) is seen by the procedures called later, by the trigger after the call and by the
//     later triggers. A procedure called before the write reads the old value; called again after it, the new one.
//   - A procedure's own xRec passed by var to another procedure on Rec is that same xRec: the callee's parameter and the
//     callee's own xRec both change, and so do the caller's xRec, the trigger's xRec and the later triggers' xRec.
//   - xRec's fields, copied or written, stay after SetCurrentKey, Reset, FilterGroup(2) + SetRange, SetFilter and CopyFilters on
//     Rec. Rec's own field change ('rv') never reaches xRec.
//   - On a temporary record the same as on a normal record: the var parameter is the trigger's xRec ('xch', 'sxc' reach the
//     callee's own xRec, the trigger after the call and the later triggers; ChVVRd leaves 'buf').
//   - The same in all four operations and at every trigger position measured.
// BC versions: 27, 28, 29

codeunit 79264 "XVF Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "XVF Log";

    local procedure Run(Op: Integer; Pos: Text; Route: Integer)
    var
        R: Record "XVF Tbl";
    begin
        RunOn(R, Op, Pos, Route);
    end;

    local procedure RunTemp(Op: Integer; Pos: Text; Route: Integer)
    var
        R: Record "XVF Tbl" temporary;
    begin
        RunOn(R, Op, Pos, Route);
    end;

    local procedure RunOn(var R: Record "XVF Tbl"; Op: Integer; Pos: Text; Route: Integer)
    begin
        R.Reset();
        R.DeleteAll(false);
        R.Init();
        R.K := 'OLD';
        R.V := 'sto';
        R.Insert(false);
        Log.Reset(Pos, Route);
        case Op of
            1:
                begin
                    R.Init();
                    R.K := 'NEW';
                    R.V := 'buf';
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
    procedure Ins_T_WriteThenRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; tp x=NEW,xw r=NEW,buf ; T.I! x=NEW,xw r=NEW,buf ; E.OI x=NEW,xw r=NEW,buf ; E.AI x=NEW,xw r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_CuWriteThenRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; c< x=NEW,buf r=NEW,buf ; c> x=NEW,cw r=NEW,buf ; tp x=NEW,cw r=NEW,buf ; T.I! x=NEW,cw r=NEW,buf ; E.OI x=NEW,cw r=NEW,buf ; E.AI x=NEW,cw r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_ReadWriteRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; tp x=NEW,buf r=NEW,buf ; tp x=NEW,xw r=NEW,buf ; T.I! x=NEW,xw r=NEW,buf ; E.OI x=NEW,xw r=NEW,buf ; E.AI x=NEW,xw r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_TabProcWritesOwn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; tw x=NEW,pw r=NEW,buf ; T.I! x=NEW,pw r=NEW,buf ; E.OI x=NEW,pw r=NEW,buf ; E.AI x=NEW,pw r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_TabProcPassesOwn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; p1< x=NEW,buf r=NEW,buf ; p2< x=NEW,buf r=NEW,buf ; p2x< x=NEW,buf r=NEW,buf ; p2> x=NEW,bw r=NEW,buf ; p2x> x=NEW,bw r=NEW,buf ; p1> x=NEW,bw r=NEW,buf ; T.I! x=NEW,bw r=NEW,buf ; E.OI x=NEW,bw r=NEW,buf ; E.AI x=NEW,bw r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_ActNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; f x=NEW,buf r=NEW,rv ; T.I! x=NEW,buf r=NEW,rv ; E.OI x=NEW,buf r=NEW,rv ; E.AI x=NEW,buf r=NEW,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_ActSetCurrentKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; f x=NEW,buf r=NEW,rv ; T.I! x=NEW,buf r=NEW,rv ; E.OI x=NEW,buf r=NEW,rv ; E.AI x=NEW,buf r=NEW,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_ActReset()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; f x=NEW,buf r=NEW,rv ; T.I! x=NEW,buf r=NEW,rv ; E.OI x=NEW,buf r=NEW,rv ; E.AI x=NEW,buf r=NEW,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_ActFilterGroup2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; f x=NEW,buf r=NEW,rv ; T.I! x=NEW,buf r=NEW,rv ; E.OI x=NEW,buf r=NEW,rv ; E.AI x=NEW,buf r=NEW,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_ActSetFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; f x=NEW,buf r=NEW,rv ; T.I! x=NEW,buf r=NEW,rv ; E.OI x=NEW,buf r=NEW,rv ; E.AI x=NEW,buf r=NEW,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_ActCopyFilters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; f x=NEW,buf r=NEW,rv ; T.I! x=NEW,buf r=NEW,rv ; E.OI x=NEW,buf r=NEW,rv ; E.AI x=NEW,buf r=NEW,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_WrittenActNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 30);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; f x=NEW,xw r=NEW,rv ; T.I! x=NEW,xw r=NEW,rv ; E.OI x=NEW,xw r=NEW,rv ; E.AI x=NEW,xw r=NEW,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_WrittenActSetCurrentKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 31);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; f x=NEW,xw r=NEW,rv ; T.I! x=NEW,xw r=NEW,rv ; E.OI x=NEW,xw r=NEW,rv ; E.AI x=NEW,xw r=NEW,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_WrittenActReset()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 32);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; f x=NEW,xw r=NEW,rv ; T.I! x=NEW,xw r=NEW,rv ; E.OI x=NEW,xw r=NEW,rv ; E.AI x=NEW,xw r=NEW,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_WrittenActFilterGroup2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 33);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; f x=NEW,xw r=NEW,rv ; T.I! x=NEW,xw r=NEW,rv ; E.OI x=NEW,xw r=NEW,rv ; E.AI x=NEW,xw r=NEW,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_WrittenActSetFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 34);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; f x=NEW,xw r=NEW,rv ; T.I! x=NEW,xw r=NEW,rv ; E.OI x=NEW,xw r=NEW,rv ; E.AI x=NEW,xw r=NEW,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_WrittenActCopyFilters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 35);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; f x=NEW,xw r=NEW,rv ; T.I! x=NEW,xw r=NEW,rv ; E.OI x=NEW,xw r=NEW,rv ; E.AI x=NEW,xw r=NEW,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EB_WriteThenRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.BI', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; tp x=NEW,xw r=NEW,buf ; ep x=NEW,xw r=NEW,buf ; E.BI! x=NEW,xw r=NEW,buf ; T.I x=NEW,xw r=NEW,buf ; E.OI x=NEW,xw r=NEW,buf ; E.AI x=NEW,xw r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EB_CuWriteThenRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.BI', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; c< x=NEW,buf r=NEW,buf ; c> x=NEW,cw r=NEW,buf ; tp x=NEW,cw r=NEW,buf ; ep x=NEW,cw r=NEW,buf ; E.BI! x=NEW,cw r=NEW,buf ; T.I x=NEW,cw r=NEW,buf ; E.OI x=NEW,cw r=NEW,buf ; E.AI x=NEW,cw r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EB_ReadWriteRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.BI', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; tp x=NEW,buf r=NEW,buf ; tp x=NEW,xw r=NEW,buf ; ep x=NEW,xw r=NEW,buf ; E.BI! x=NEW,xw r=NEW,buf ; T.I x=NEW,xw r=NEW,buf ; E.OI x=NEW,xw r=NEW,buf ; E.AI x=NEW,xw r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EB_TabProcWritesOwn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.BI', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; tw x=NEW,pw r=NEW,buf ; E.BI! x=NEW,pw r=NEW,buf ; T.I x=NEW,pw r=NEW,buf ; E.OI x=NEW,pw r=NEW,buf ; E.AI x=NEW,pw r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EB_ExtProcWritesOwn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.BI', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; ew x=NEW,qw r=NEW,buf ; E.BI! x=NEW,qw r=NEW,buf ; T.I x=NEW,qw r=NEW,buf ; E.OI x=NEW,qw r=NEW,buf ; E.AI x=NEW,qw r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EB_TabProcPassesOwn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.BI', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; p1< x=NEW,buf r=NEW,buf ; p2< x=NEW,buf r=NEW,buf ; p2x< x=NEW,buf r=NEW,buf ; p2> x=NEW,bw r=NEW,buf ; p2x> x=NEW,bw r=NEW,buf ; p1> x=NEW,bw r=NEW,buf ; E.BI! x=NEW,bw r=NEW,buf ; T.I x=NEW,bw r=NEW,buf ; E.OI x=NEW,bw r=NEW,buf ; E.AI x=NEW,bw r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EB_ExtProcPassesOwn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.BI', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; q1< x=NEW,buf r=NEW,buf ; p2< x=NEW,buf r=NEW,buf ; p2x< x=NEW,buf r=NEW,buf ; p2> x=NEW,bw r=NEW,buf ; p2x> x=NEW,bw r=NEW,buf ; q1> x=NEW,bw r=NEW,buf ; E.BI! x=NEW,bw r=NEW,buf ; T.I x=NEW,bw r=NEW,buf ; E.OI x=NEW,bw r=NEW,buf ; E.AI x=NEW,bw r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EB_ActNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.BI', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; f x=NEW,buf r=NEW,rv ; E.BI! x=NEW,buf r=NEW,rv ; T.I x=NEW,buf r=NEW,rv ; E.OI x=NEW,buf r=NEW,rv ; E.AI x=NEW,buf r=NEW,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EB_ActSetCurrentKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.BI', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; f x=NEW,buf r=NEW,rv ; E.BI! x=NEW,buf r=NEW,rv ; T.I x=NEW,buf r=NEW,rv ; E.OI x=NEW,buf r=NEW,rv ; E.AI x=NEW,buf r=NEW,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EB_ActReset()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.BI', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; f x=NEW,buf r=NEW,rv ; E.BI! x=NEW,buf r=NEW,rv ; T.I x=NEW,buf r=NEW,rv ; E.OI x=NEW,buf r=NEW,rv ; E.AI x=NEW,buf r=NEW,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EB_ActFilterGroup2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.BI', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; f x=NEW,buf r=NEW,rv ; E.BI! x=NEW,buf r=NEW,rv ; T.I x=NEW,buf r=NEW,rv ; E.OI x=NEW,buf r=NEW,rv ; E.AI x=NEW,buf r=NEW,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EB_ActSetFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.BI', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; f x=NEW,buf r=NEW,rv ; E.BI! x=NEW,buf r=NEW,rv ; T.I x=NEW,buf r=NEW,rv ; E.OI x=NEW,buf r=NEW,rv ; E.AI x=NEW,buf r=NEW,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EB_ActCopyFilters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.BI', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; f x=NEW,buf r=NEW,rv ; E.BI! x=NEW,buf r=NEW,rv ; T.I x=NEW,buf r=NEW,rv ; E.OI x=NEW,buf r=NEW,rv ; E.AI x=NEW,buf r=NEW,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EB_WrittenActNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.BI', 30);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; f x=NEW,xw r=NEW,rv ; E.BI! x=NEW,xw r=NEW,rv ; T.I x=NEW,xw r=NEW,rv ; E.OI x=NEW,xw r=NEW,rv ; E.AI x=NEW,xw r=NEW,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EB_WrittenActSetCurrentKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.BI', 31);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; f x=NEW,xw r=NEW,rv ; E.BI! x=NEW,xw r=NEW,rv ; T.I x=NEW,xw r=NEW,rv ; E.OI x=NEW,xw r=NEW,rv ; E.AI x=NEW,xw r=NEW,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EB_WrittenActReset()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.BI', 32);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; f x=NEW,xw r=NEW,rv ; E.BI! x=NEW,xw r=NEW,rv ; T.I x=NEW,xw r=NEW,rv ; E.OI x=NEW,xw r=NEW,rv ; E.AI x=NEW,xw r=NEW,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EB_WrittenActFilterGroup2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.BI', 33);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; f x=NEW,xw r=NEW,rv ; E.BI! x=NEW,xw r=NEW,rv ; T.I x=NEW,xw r=NEW,rv ; E.OI x=NEW,xw r=NEW,rv ; E.AI x=NEW,xw r=NEW,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EB_WrittenActSetFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.BI', 34);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; f x=NEW,xw r=NEW,rv ; E.BI! x=NEW,xw r=NEW,rv ; T.I x=NEW,xw r=NEW,rv ; E.OI x=NEW,xw r=NEW,rv ; E.AI x=NEW,xw r=NEW,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EB_WrittenActCopyFilters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.BI', 35);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; f x=NEW,xw r=NEW,rv ; E.BI! x=NEW,xw r=NEW,rv ; T.I x=NEW,xw r=NEW,rv ; E.OI x=NEW,xw r=NEW,rv ; E.AI x=NEW,xw r=NEW,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EA_WriteThenRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.AI', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; tp x=NEW,xw r=NEW,buf ; ep x=NEW,xw r=NEW,buf ; E.AI! x=NEW,xw r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EA_CuWriteThenRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.AI', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; c< x=NEW,buf r=NEW,buf ; c> x=NEW,cw r=NEW,buf ; tp x=NEW,cw r=NEW,buf ; ep x=NEW,cw r=NEW,buf ; E.AI! x=NEW,cw r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EA_ReadWriteRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.AI', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; tp x=NEW,buf r=NEW,buf ; tp x=NEW,xw r=NEW,buf ; ep x=NEW,xw r=NEW,buf ; E.AI! x=NEW,xw r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EA_TabProcWritesOwn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.AI', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; tw x=NEW,pw r=NEW,buf ; E.AI! x=NEW,pw r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EA_ExtProcWritesOwn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.AI', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; ew x=NEW,qw r=NEW,buf ; E.AI! x=NEW,qw r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EA_TabProcPassesOwn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.AI', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; p1< x=NEW,buf r=NEW,buf ; p2< x=NEW,buf r=NEW,buf ; p2x< x=NEW,buf r=NEW,buf ; p2> x=NEW,bw r=NEW,buf ; p2x> x=NEW,bw r=NEW,buf ; p1> x=NEW,bw r=NEW,buf ; E.AI! x=NEW,bw r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EA_ExtProcPassesOwn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.AI', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; q1< x=NEW,buf r=NEW,buf ; p2< x=NEW,buf r=NEW,buf ; p2x< x=NEW,buf r=NEW,buf ; p2> x=NEW,bw r=NEW,buf ; p2x> x=NEW,bw r=NEW,buf ; q1> x=NEW,bw r=NEW,buf ; E.AI! x=NEW,bw r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EA_ActNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.AI', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; f x=NEW,buf r=NEW,rv ; E.AI! x=NEW,buf r=NEW,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EA_ActSetCurrentKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.AI', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; f x=NEW,buf r=NEW,rv ; E.AI! x=NEW,buf r=NEW,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EA_ActReset()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.AI', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; f x=NEW,buf r=NEW,rv ; E.AI! x=NEW,buf r=NEW,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EA_ActFilterGroup2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.AI', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; f x=NEW,buf r=NEW,rv ; E.AI! x=NEW,buf r=NEW,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EA_ActSetFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.AI', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; f x=NEW,buf r=NEW,rv ; E.AI! x=NEW,buf r=NEW,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EA_ActCopyFilters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.AI', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; f x=NEW,buf r=NEW,rv ; E.AI! x=NEW,buf r=NEW,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EA_WrittenActNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.AI', 30);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; f x=NEW,xw r=NEW,rv ; E.AI! x=NEW,xw r=NEW,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EA_WrittenActSetCurrentKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.AI', 31);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; f x=NEW,xw r=NEW,rv ; E.AI! x=NEW,xw r=NEW,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EA_WrittenActReset()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.AI', 32);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; f x=NEW,xw r=NEW,rv ; E.AI! x=NEW,xw r=NEW,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EA_WrittenActFilterGroup2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.AI', 33);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; f x=NEW,xw r=NEW,rv ; E.AI! x=NEW,xw r=NEW,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EA_WrittenActSetFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.AI', 34);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; f x=NEW,xw r=NEW,rv ; E.AI! x=NEW,xw r=NEW,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EA_WrittenActCopyFilters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.AI', 35);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; f x=NEW,xw r=NEW,rv ; E.AI! x=NEW,xw r=NEW,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_WriteThenRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; tp x=OLD,xw r=OLD,buf ; T.D! x=OLD,xw r=OLD,buf ; E.OD x=OLD,xw r=OLD,buf ; E.AD x=OLD,xw r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_CuWriteThenRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; c< x=OLD,buf r=OLD,buf ; c> x=OLD,cw r=OLD,buf ; tp x=OLD,cw r=OLD,buf ; T.D! x=OLD,cw r=OLD,buf ; E.OD x=OLD,cw r=OLD,buf ; E.AD x=OLD,cw r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_ReadWriteRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; tp x=OLD,buf r=OLD,buf ; tp x=OLD,xw r=OLD,buf ; T.D! x=OLD,xw r=OLD,buf ; E.OD x=OLD,xw r=OLD,buf ; E.AD x=OLD,xw r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_TabProcWritesOwn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; tw x=OLD,pw r=OLD,buf ; T.D! x=OLD,pw r=OLD,buf ; E.OD x=OLD,pw r=OLD,buf ; E.AD x=OLD,pw r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_TabProcPassesOwn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; p1< x=OLD,buf r=OLD,buf ; p2< x=OLD,buf r=OLD,buf ; p2x< x=OLD,buf r=OLD,buf ; p2> x=OLD,bw r=OLD,buf ; p2x> x=OLD,bw r=OLD,buf ; p1> x=OLD,bw r=OLD,buf ; T.D! x=OLD,bw r=OLD,buf ; E.OD x=OLD,bw r=OLD,buf ; E.AD x=OLD,bw r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_ActNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; f x=OLD,buf r=OLD,rv ; T.D! x=OLD,buf r=OLD,rv ; E.OD x=OLD,buf r=OLD,rv ; E.AD x=OLD,buf r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_ActSetCurrentKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; f x=OLD,buf r=OLD,rv ; T.D! x=OLD,buf r=OLD,rv ; E.OD x=OLD,buf r=OLD,rv ; E.AD x=OLD,buf r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_ActReset()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; f x=OLD,buf r=OLD,rv ; T.D! x=OLD,buf r=OLD,rv ; E.OD x=OLD,buf r=OLD,rv ; E.AD x=OLD,buf r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_ActFilterGroup2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; f x=OLD,buf r=OLD,rv ; T.D! x=OLD,buf r=OLD,rv ; E.OD x=OLD,buf r=OLD,rv ; E.AD x=OLD,buf r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_ActSetFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; f x=OLD,buf r=OLD,rv ; T.D! x=OLD,buf r=OLD,rv ; E.OD x=OLD,buf r=OLD,rv ; E.AD x=OLD,buf r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_ActCopyFilters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; f x=OLD,buf r=OLD,rv ; T.D! x=OLD,buf r=OLD,rv ; E.OD x=OLD,buf r=OLD,rv ; E.AD x=OLD,buf r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_WrittenActNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 30);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; f x=OLD,xw r=OLD,rv ; T.D! x=OLD,xw r=OLD,rv ; E.OD x=OLD,xw r=OLD,rv ; E.AD x=OLD,xw r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_WrittenActSetCurrentKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 31);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; f x=OLD,xw r=OLD,rv ; T.D! x=OLD,xw r=OLD,rv ; E.OD x=OLD,xw r=OLD,rv ; E.AD x=OLD,xw r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_WrittenActReset()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 32);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; f x=OLD,xw r=OLD,rv ; T.D! x=OLD,xw r=OLD,rv ; E.OD x=OLD,xw r=OLD,rv ; E.AD x=OLD,xw r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_WrittenActFilterGroup2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 33);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; f x=OLD,xw r=OLD,rv ; T.D! x=OLD,xw r=OLD,rv ; E.OD x=OLD,xw r=OLD,rv ; E.AD x=OLD,xw r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_WrittenActSetFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 34);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; f x=OLD,xw r=OLD,rv ; T.D! x=OLD,xw r=OLD,rv ; E.OD x=OLD,xw r=OLD,rv ; E.AD x=OLD,xw r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_WrittenActCopyFilters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 35);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; f x=OLD,xw r=OLD,rv ; T.D! x=OLD,xw r=OLD,rv ; E.OD x=OLD,xw r=OLD,rv ; E.AD x=OLD,xw r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EB_WriteThenRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.BD', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; tp x=OLD,xw r=OLD,buf ; ep x=OLD,xw r=OLD,buf ; E.BD! x=OLD,xw r=OLD,buf ; T.D x=OLD,xw r=OLD,buf ; E.OD x=OLD,xw r=OLD,buf ; E.AD x=OLD,xw r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EB_CuWriteThenRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.BD', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; c< x=OLD,buf r=OLD,buf ; c> x=OLD,cw r=OLD,buf ; tp x=OLD,cw r=OLD,buf ; ep x=OLD,cw r=OLD,buf ; E.BD! x=OLD,cw r=OLD,buf ; T.D x=OLD,cw r=OLD,buf ; E.OD x=OLD,cw r=OLD,buf ; E.AD x=OLD,cw r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EB_ReadWriteRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.BD', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; tp x=OLD,buf r=OLD,buf ; tp x=OLD,xw r=OLD,buf ; ep x=OLD,xw r=OLD,buf ; E.BD! x=OLD,xw r=OLD,buf ; T.D x=OLD,xw r=OLD,buf ; E.OD x=OLD,xw r=OLD,buf ; E.AD x=OLD,xw r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EB_TabProcWritesOwn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.BD', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; tw x=OLD,pw r=OLD,buf ; E.BD! x=OLD,pw r=OLD,buf ; T.D x=OLD,pw r=OLD,buf ; E.OD x=OLD,pw r=OLD,buf ; E.AD x=OLD,pw r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EB_ExtProcWritesOwn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.BD', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; ew x=OLD,qw r=OLD,buf ; E.BD! x=OLD,qw r=OLD,buf ; T.D x=OLD,qw r=OLD,buf ; E.OD x=OLD,qw r=OLD,buf ; E.AD x=OLD,qw r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EB_TabProcPassesOwn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.BD', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; p1< x=OLD,buf r=OLD,buf ; p2< x=OLD,buf r=OLD,buf ; p2x< x=OLD,buf r=OLD,buf ; p2> x=OLD,bw r=OLD,buf ; p2x> x=OLD,bw r=OLD,buf ; p1> x=OLD,bw r=OLD,buf ; E.BD! x=OLD,bw r=OLD,buf ; T.D x=OLD,bw r=OLD,buf ; E.OD x=OLD,bw r=OLD,buf ; E.AD x=OLD,bw r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EB_ExtProcPassesOwn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.BD', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; q1< x=OLD,buf r=OLD,buf ; p2< x=OLD,buf r=OLD,buf ; p2x< x=OLD,buf r=OLD,buf ; p2> x=OLD,bw r=OLD,buf ; p2x> x=OLD,bw r=OLD,buf ; q1> x=OLD,bw r=OLD,buf ; E.BD! x=OLD,bw r=OLD,buf ; T.D x=OLD,bw r=OLD,buf ; E.OD x=OLD,bw r=OLD,buf ; E.AD x=OLD,bw r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EB_ActNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.BD', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; f x=OLD,buf r=OLD,rv ; E.BD! x=OLD,buf r=OLD,rv ; T.D x=OLD,buf r=OLD,rv ; E.OD x=OLD,buf r=OLD,rv ; E.AD x=OLD,buf r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EB_ActSetCurrentKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.BD', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; f x=OLD,buf r=OLD,rv ; E.BD! x=OLD,buf r=OLD,rv ; T.D x=OLD,buf r=OLD,rv ; E.OD x=OLD,buf r=OLD,rv ; E.AD x=OLD,buf r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EB_ActReset()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.BD', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; f x=OLD,buf r=OLD,rv ; E.BD! x=OLD,buf r=OLD,rv ; T.D x=OLD,buf r=OLD,rv ; E.OD x=OLD,buf r=OLD,rv ; E.AD x=OLD,buf r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EB_ActFilterGroup2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.BD', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; f x=OLD,buf r=OLD,rv ; E.BD! x=OLD,buf r=OLD,rv ; T.D x=OLD,buf r=OLD,rv ; E.OD x=OLD,buf r=OLD,rv ; E.AD x=OLD,buf r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EB_ActSetFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.BD', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; f x=OLD,buf r=OLD,rv ; E.BD! x=OLD,buf r=OLD,rv ; T.D x=OLD,buf r=OLD,rv ; E.OD x=OLD,buf r=OLD,rv ; E.AD x=OLD,buf r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EB_ActCopyFilters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.BD', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; f x=OLD,buf r=OLD,rv ; E.BD! x=OLD,buf r=OLD,rv ; T.D x=OLD,buf r=OLD,rv ; E.OD x=OLD,buf r=OLD,rv ; E.AD x=OLD,buf r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EB_WrittenActNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.BD', 30);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; f x=OLD,xw r=OLD,rv ; E.BD! x=OLD,xw r=OLD,rv ; T.D x=OLD,xw r=OLD,rv ; E.OD x=OLD,xw r=OLD,rv ; E.AD x=OLD,xw r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EB_WrittenActSetCurrentKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.BD', 31);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; f x=OLD,xw r=OLD,rv ; E.BD! x=OLD,xw r=OLD,rv ; T.D x=OLD,xw r=OLD,rv ; E.OD x=OLD,xw r=OLD,rv ; E.AD x=OLD,xw r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EB_WrittenActReset()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.BD', 32);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; f x=OLD,xw r=OLD,rv ; E.BD! x=OLD,xw r=OLD,rv ; T.D x=OLD,xw r=OLD,rv ; E.OD x=OLD,xw r=OLD,rv ; E.AD x=OLD,xw r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EB_WrittenActFilterGroup2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.BD', 33);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; f x=OLD,xw r=OLD,rv ; E.BD! x=OLD,xw r=OLD,rv ; T.D x=OLD,xw r=OLD,rv ; E.OD x=OLD,xw r=OLD,rv ; E.AD x=OLD,xw r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EB_WrittenActSetFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.BD', 34);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; f x=OLD,xw r=OLD,rv ; E.BD! x=OLD,xw r=OLD,rv ; T.D x=OLD,xw r=OLD,rv ; E.OD x=OLD,xw r=OLD,rv ; E.AD x=OLD,xw r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EB_WrittenActCopyFilters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.BD', 35);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; f x=OLD,xw r=OLD,rv ; E.BD! x=OLD,xw r=OLD,rv ; T.D x=OLD,xw r=OLD,rv ; E.OD x=OLD,xw r=OLD,rv ; E.AD x=OLD,xw r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EA_WriteThenRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.AD', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; tp x=OLD,xw r=OLD,buf ; ep x=OLD,xw r=OLD,buf ; E.AD! x=OLD,xw r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EA_CuWriteThenRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.AD', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; c< x=OLD,buf r=OLD,buf ; c> x=OLD,cw r=OLD,buf ; tp x=OLD,cw r=OLD,buf ; ep x=OLD,cw r=OLD,buf ; E.AD! x=OLD,cw r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EA_ReadWriteRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.AD', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; tp x=OLD,buf r=OLD,buf ; tp x=OLD,xw r=OLD,buf ; ep x=OLD,xw r=OLD,buf ; E.AD! x=OLD,xw r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EA_TabProcWritesOwn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.AD', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; tw x=OLD,pw r=OLD,buf ; E.AD! x=OLD,pw r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EA_ExtProcWritesOwn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.AD', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; ew x=OLD,qw r=OLD,buf ; E.AD! x=OLD,qw r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EA_TabProcPassesOwn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.AD', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; p1< x=OLD,buf r=OLD,buf ; p2< x=OLD,buf r=OLD,buf ; p2x< x=OLD,buf r=OLD,buf ; p2> x=OLD,bw r=OLD,buf ; p2x> x=OLD,bw r=OLD,buf ; p1> x=OLD,bw r=OLD,buf ; E.AD! x=OLD,bw r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EA_ExtProcPassesOwn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.AD', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; q1< x=OLD,buf r=OLD,buf ; p2< x=OLD,buf r=OLD,buf ; p2x< x=OLD,buf r=OLD,buf ; p2> x=OLD,bw r=OLD,buf ; p2x> x=OLD,bw r=OLD,buf ; q1> x=OLD,bw r=OLD,buf ; E.AD! x=OLD,bw r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EA_ActNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.AD', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; f x=OLD,buf r=OLD,rv ; E.AD! x=OLD,buf r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EA_ActSetCurrentKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.AD', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; f x=OLD,buf r=OLD,rv ; E.AD! x=OLD,buf r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EA_ActReset()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.AD', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; f x=OLD,buf r=OLD,rv ; E.AD! x=OLD,buf r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EA_ActFilterGroup2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.AD', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; f x=OLD,buf r=OLD,rv ; E.AD! x=OLD,buf r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EA_ActSetFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.AD', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; f x=OLD,buf r=OLD,rv ; E.AD! x=OLD,buf r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EA_ActCopyFilters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.AD', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; f x=OLD,buf r=OLD,rv ; E.AD! x=OLD,buf r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EA_WrittenActNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.AD', 30);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; f x=OLD,xw r=OLD,rv ; E.AD! x=OLD,xw r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EA_WrittenActSetCurrentKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.AD', 31);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; f x=OLD,xw r=OLD,rv ; E.AD! x=OLD,xw r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EA_WrittenActReset()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.AD', 32);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; f x=OLD,xw r=OLD,rv ; E.AD! x=OLD,xw r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EA_WrittenActFilterGroup2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.AD', 33);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; f x=OLD,xw r=OLD,rv ; E.AD! x=OLD,xw r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EA_WrittenActSetFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.AD', 34);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; f x=OLD,xw r=OLD,rv ; E.AD! x=OLD,xw r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EA_WrittenActCopyFilters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.AD', 35);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; f x=OLD,xw r=OLD,rv ; E.AD! x=OLD,xw r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_WriteThenRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'T.M', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; tp x=OLD,xw r=OLD,buf ; T.M! x=OLD,xw r=OLD,buf ; E.OM x=OLD,xw r=OLD,buf ; E.AM x=OLD,xw r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_CuWriteThenRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'T.M', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; c< x=OLD,buf r=OLD,buf ; c> x=OLD,cw r=OLD,buf ; tp x=OLD,cw r=OLD,buf ; T.M! x=OLD,cw r=OLD,buf ; E.OM x=OLD,cw r=OLD,buf ; E.AM x=OLD,cw r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_ReadWriteRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'T.M', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; tp x=OLD,buf r=OLD,buf ; tp x=OLD,xw r=OLD,buf ; T.M! x=OLD,xw r=OLD,buf ; E.OM x=OLD,xw r=OLD,buf ; E.AM x=OLD,xw r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_TabProcWritesOwn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'T.M', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; tw x=OLD,pw r=OLD,buf ; T.M! x=OLD,pw r=OLD,buf ; E.OM x=OLD,pw r=OLD,buf ; E.AM x=OLD,pw r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_TabProcPassesOwn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'T.M', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; p1< x=OLD,buf r=OLD,buf ; p2< x=OLD,buf r=OLD,buf ; p2x< x=OLD,buf r=OLD,buf ; p2> x=OLD,bw r=OLD,buf ; p2x> x=OLD,bw r=OLD,buf ; p1> x=OLD,bw r=OLD,buf ; T.M! x=OLD,bw r=OLD,buf ; E.OM x=OLD,bw r=OLD,buf ; E.AM x=OLD,bw r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_ActNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'T.M', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; f x=OLD,buf r=OLD,rv ; T.M! x=OLD,buf r=OLD,rv ; E.OM x=OLD,buf r=OLD,rv ; E.AM x=OLD,buf r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_ActSetCurrentKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'T.M', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; f x=OLD,buf r=OLD,rv ; T.M! x=OLD,buf r=OLD,rv ; E.OM x=OLD,buf r=OLD,rv ; E.AM x=OLD,buf r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_ActReset()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'T.M', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; f x=OLD,buf r=OLD,rv ; T.M! x=OLD,buf r=OLD,rv ; E.OM x=OLD,buf r=OLD,rv ; E.AM x=OLD,buf r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_ActFilterGroup2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'T.M', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; f x=OLD,buf r=OLD,rv ; T.M! x=OLD,buf r=OLD,rv ; E.OM x=OLD,buf r=OLD,rv ; E.AM x=OLD,buf r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_ActSetFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'T.M', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; f x=OLD,buf r=OLD,rv ; T.M! x=OLD,buf r=OLD,rv ; E.OM x=OLD,buf r=OLD,rv ; E.AM x=OLD,buf r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_ActCopyFilters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'T.M', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; f x=OLD,buf r=OLD,rv ; T.M! x=OLD,buf r=OLD,rv ; E.OM x=OLD,buf r=OLD,rv ; E.AM x=OLD,buf r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_WrittenActNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'T.M', 30);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; f x=OLD,xw r=OLD,rv ; T.M! x=OLD,xw r=OLD,rv ; E.OM x=OLD,xw r=OLD,rv ; E.AM x=OLD,xw r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_WrittenActSetCurrentKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'T.M', 31);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; f x=OLD,xw r=OLD,rv ; T.M! x=OLD,xw r=OLD,rv ; E.OM x=OLD,xw r=OLD,rv ; E.AM x=OLD,xw r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_WrittenActReset()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'T.M', 32);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; f x=OLD,xw r=OLD,rv ; T.M! x=OLD,xw r=OLD,rv ; E.OM x=OLD,xw r=OLD,rv ; E.AM x=OLD,xw r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_WrittenActFilterGroup2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'T.M', 33);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; f x=OLD,xw r=OLD,rv ; T.M! x=OLD,xw r=OLD,rv ; E.OM x=OLD,xw r=OLD,rv ; E.AM x=OLD,xw r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_WrittenActSetFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'T.M', 34);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; f x=OLD,xw r=OLD,rv ; T.M! x=OLD,xw r=OLD,rv ; E.OM x=OLD,xw r=OLD,rv ; E.AM x=OLD,xw r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_WrittenActCopyFilters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'T.M', 35);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; f x=OLD,xw r=OLD,rv ; T.M! x=OLD,xw r=OLD,rv ; E.OM x=OLD,xw r=OLD,rv ; E.AM x=OLD,xw r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EB_WriteThenRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.BM', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; tp x=OLD,xw r=OLD,buf ; ep x=OLD,xw r=OLD,buf ; E.BM! x=OLD,xw r=OLD,buf ; T.M x=OLD,xw r=OLD,buf ; E.OM x=OLD,xw r=OLD,buf ; E.AM x=OLD,xw r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EB_CuWriteThenRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.BM', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; c< x=OLD,buf r=OLD,buf ; c> x=OLD,cw r=OLD,buf ; tp x=OLD,cw r=OLD,buf ; ep x=OLD,cw r=OLD,buf ; E.BM! x=OLD,cw r=OLD,buf ; T.M x=OLD,cw r=OLD,buf ; E.OM x=OLD,cw r=OLD,buf ; E.AM x=OLD,cw r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EB_ReadWriteRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.BM', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; tp x=OLD,buf r=OLD,buf ; tp x=OLD,xw r=OLD,buf ; ep x=OLD,xw r=OLD,buf ; E.BM! x=OLD,xw r=OLD,buf ; T.M x=OLD,xw r=OLD,buf ; E.OM x=OLD,xw r=OLD,buf ; E.AM x=OLD,xw r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EB_TabProcWritesOwn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.BM', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; tw x=OLD,pw r=OLD,buf ; E.BM! x=OLD,pw r=OLD,buf ; T.M x=OLD,pw r=OLD,buf ; E.OM x=OLD,pw r=OLD,buf ; E.AM x=OLD,pw r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EB_ExtProcWritesOwn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.BM', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; ew x=OLD,qw r=OLD,buf ; E.BM! x=OLD,qw r=OLD,buf ; T.M x=OLD,qw r=OLD,buf ; E.OM x=OLD,qw r=OLD,buf ; E.AM x=OLD,qw r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EB_TabProcPassesOwn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.BM', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; p1< x=OLD,buf r=OLD,buf ; p2< x=OLD,buf r=OLD,buf ; p2x< x=OLD,buf r=OLD,buf ; p2> x=OLD,bw r=OLD,buf ; p2x> x=OLD,bw r=OLD,buf ; p1> x=OLD,bw r=OLD,buf ; E.BM! x=OLD,bw r=OLD,buf ; T.M x=OLD,bw r=OLD,buf ; E.OM x=OLD,bw r=OLD,buf ; E.AM x=OLD,bw r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EB_ExtProcPassesOwn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.BM', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; q1< x=OLD,buf r=OLD,buf ; p2< x=OLD,buf r=OLD,buf ; p2x< x=OLD,buf r=OLD,buf ; p2> x=OLD,bw r=OLD,buf ; p2x> x=OLD,bw r=OLD,buf ; q1> x=OLD,bw r=OLD,buf ; E.BM! x=OLD,bw r=OLD,buf ; T.M x=OLD,bw r=OLD,buf ; E.OM x=OLD,bw r=OLD,buf ; E.AM x=OLD,bw r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EB_ActNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.BM', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; f x=OLD,buf r=OLD,rv ; E.BM! x=OLD,buf r=OLD,rv ; T.M x=OLD,buf r=OLD,rv ; E.OM x=OLD,buf r=OLD,rv ; E.AM x=OLD,buf r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EB_ActSetCurrentKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.BM', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; f x=OLD,buf r=OLD,rv ; E.BM! x=OLD,buf r=OLD,rv ; T.M x=OLD,buf r=OLD,rv ; E.OM x=OLD,buf r=OLD,rv ; E.AM x=OLD,buf r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EB_ActReset()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.BM', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; f x=OLD,buf r=OLD,rv ; E.BM! x=OLD,buf r=OLD,rv ; T.M x=OLD,buf r=OLD,rv ; E.OM x=OLD,buf r=OLD,rv ; E.AM x=OLD,buf r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EB_ActFilterGroup2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.BM', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; f x=OLD,buf r=OLD,rv ; E.BM! x=OLD,buf r=OLD,rv ; T.M x=OLD,buf r=OLD,rv ; E.OM x=OLD,buf r=OLD,rv ; E.AM x=OLD,buf r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EB_ActSetFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.BM', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; f x=OLD,buf r=OLD,rv ; E.BM! x=OLD,buf r=OLD,rv ; T.M x=OLD,buf r=OLD,rv ; E.OM x=OLD,buf r=OLD,rv ; E.AM x=OLD,buf r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EB_ActCopyFilters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.BM', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; f x=OLD,buf r=OLD,rv ; E.BM! x=OLD,buf r=OLD,rv ; T.M x=OLD,buf r=OLD,rv ; E.OM x=OLD,buf r=OLD,rv ; E.AM x=OLD,buf r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EB_WrittenActNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.BM', 30);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; f x=OLD,xw r=OLD,rv ; E.BM! x=OLD,xw r=OLD,rv ; T.M x=OLD,xw r=OLD,rv ; E.OM x=OLD,xw r=OLD,rv ; E.AM x=OLD,xw r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EB_WrittenActSetCurrentKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.BM', 31);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; f x=OLD,xw r=OLD,rv ; E.BM! x=OLD,xw r=OLD,rv ; T.M x=OLD,xw r=OLD,rv ; E.OM x=OLD,xw r=OLD,rv ; E.AM x=OLD,xw r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EB_WrittenActReset()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.BM', 32);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; f x=OLD,xw r=OLD,rv ; E.BM! x=OLD,xw r=OLD,rv ; T.M x=OLD,xw r=OLD,rv ; E.OM x=OLD,xw r=OLD,rv ; E.AM x=OLD,xw r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EB_WrittenActFilterGroup2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.BM', 33);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; f x=OLD,xw r=OLD,rv ; E.BM! x=OLD,xw r=OLD,rv ; T.M x=OLD,xw r=OLD,rv ; E.OM x=OLD,xw r=OLD,rv ; E.AM x=OLD,xw r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EB_WrittenActSetFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.BM', 34);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; f x=OLD,xw r=OLD,rv ; E.BM! x=OLD,xw r=OLD,rv ; T.M x=OLD,xw r=OLD,rv ; E.OM x=OLD,xw r=OLD,rv ; E.AM x=OLD,xw r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EB_WrittenActCopyFilters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.BM', 35);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; f x=OLD,xw r=OLD,rv ; E.BM! x=OLD,xw r=OLD,rv ; T.M x=OLD,xw r=OLD,rv ; E.OM x=OLD,xw r=OLD,rv ; E.AM x=OLD,xw r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EA_WriteThenRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.AM', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; tp x=OLD,xw r=OLD,buf ; ep x=OLD,xw r=OLD,buf ; E.AM! x=OLD,xw r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EA_CuWriteThenRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.AM', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; c< x=OLD,buf r=OLD,buf ; c> x=OLD,cw r=OLD,buf ; tp x=OLD,cw r=OLD,buf ; ep x=OLD,cw r=OLD,buf ; E.AM! x=OLD,cw r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EA_ReadWriteRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.AM', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; tp x=OLD,buf r=OLD,buf ; tp x=OLD,xw r=OLD,buf ; ep x=OLD,xw r=OLD,buf ; E.AM! x=OLD,xw r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EA_TabProcWritesOwn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.AM', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; tw x=OLD,pw r=OLD,buf ; E.AM! x=OLD,pw r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EA_ExtProcWritesOwn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.AM', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; ew x=OLD,qw r=OLD,buf ; E.AM! x=OLD,qw r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EA_TabProcPassesOwn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.AM', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; p1< x=OLD,buf r=OLD,buf ; p2< x=OLD,buf r=OLD,buf ; p2x< x=OLD,buf r=OLD,buf ; p2> x=OLD,bw r=OLD,buf ; p2x> x=OLD,bw r=OLD,buf ; p1> x=OLD,bw r=OLD,buf ; E.AM! x=OLD,bw r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EA_ExtProcPassesOwn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.AM', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; q1< x=OLD,buf r=OLD,buf ; p2< x=OLD,buf r=OLD,buf ; p2x< x=OLD,buf r=OLD,buf ; p2> x=OLD,bw r=OLD,buf ; p2x> x=OLD,bw r=OLD,buf ; q1> x=OLD,bw r=OLD,buf ; E.AM! x=OLD,bw r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EA_ActNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.AM', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; f x=OLD,buf r=OLD,rv ; E.AM! x=OLD,buf r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EA_ActSetCurrentKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.AM', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; f x=OLD,buf r=OLD,rv ; E.AM! x=OLD,buf r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EA_ActReset()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.AM', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; f x=OLD,buf r=OLD,rv ; E.AM! x=OLD,buf r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EA_ActFilterGroup2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.AM', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; f x=OLD,buf r=OLD,rv ; E.AM! x=OLD,buf r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EA_ActSetFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.AM', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; f x=OLD,buf r=OLD,rv ; E.AM! x=OLD,buf r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EA_ActCopyFilters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.AM', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; f x=OLD,buf r=OLD,rv ; E.AM! x=OLD,buf r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EA_WrittenActNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.AM', 30);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; f x=OLD,xw r=OLD,rv ; E.AM! x=OLD,xw r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EA_WrittenActSetCurrentKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.AM', 31);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; f x=OLD,xw r=OLD,rv ; E.AM! x=OLD,xw r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EA_WrittenActReset()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.AM', 32);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; f x=OLD,xw r=OLD,rv ; E.AM! x=OLD,xw r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EA_WrittenActFilterGroup2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.AM', 33);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; f x=OLD,xw r=OLD,rv ; E.AM! x=OLD,xw r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EA_WrittenActSetFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.AM', 34);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; f x=OLD,xw r=OLD,rv ; E.AM! x=OLD,xw r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EA_WrittenActCopyFilters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.AM', 35);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; f x=OLD,xw r=OLD,rv ; E.AM! x=OLD,xw r=OLD,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_WriteThenRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'T.R', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; tp x=OLD,xw r=REN,buf ; T.R! x=OLD,xw r=REN,buf ; E.OR x=OLD,xw r=REN,buf ; E.AR x=OLD,xw r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_CuWriteThenRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'T.R', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; c< x=OLD,buf r=REN,buf ; c> x=OLD,cw r=REN,buf ; tp x=OLD,cw r=REN,buf ; T.R! x=OLD,cw r=REN,buf ; E.OR x=OLD,cw r=REN,buf ; E.AR x=OLD,cw r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_ReadWriteRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'T.R', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; tp x=OLD,buf r=REN,buf ; tp x=OLD,xw r=REN,buf ; T.R! x=OLD,xw r=REN,buf ; E.OR x=OLD,xw r=REN,buf ; E.AR x=OLD,xw r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_TabProcWritesOwn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'T.R', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; tw x=OLD,pw r=REN,buf ; T.R! x=OLD,pw r=REN,buf ; E.OR x=OLD,pw r=REN,buf ; E.AR x=OLD,pw r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_TabProcPassesOwn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'T.R', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; p1< x=OLD,buf r=REN,buf ; p2< x=OLD,buf r=REN,buf ; p2x< x=OLD,buf r=REN,buf ; p2> x=OLD,bw r=REN,buf ; p2x> x=OLD,bw r=REN,buf ; p1> x=OLD,bw r=REN,buf ; T.R! x=OLD,bw r=REN,buf ; E.OR x=OLD,bw r=REN,buf ; E.AR x=OLD,bw r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_ActNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'T.R', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; f x=OLD,buf r=REN,rv ; T.R! x=OLD,buf r=REN,rv ; E.OR x=OLD,buf r=REN,rv ; E.AR x=OLD,buf r=REN,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_ActSetCurrentKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'T.R', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; f x=OLD,buf r=REN,rv ; T.R! x=OLD,buf r=REN,rv ; E.OR x=OLD,buf r=REN,rv ; E.AR x=OLD,buf r=REN,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_ActReset()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'T.R', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; f x=OLD,buf r=REN,rv ; T.R! x=OLD,buf r=REN,rv ; E.OR x=OLD,buf r=REN,rv ; E.AR x=OLD,buf r=REN,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_ActFilterGroup2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'T.R', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; f x=OLD,buf r=REN,rv ; T.R! x=OLD,buf r=REN,rv ; E.OR x=OLD,buf r=REN,rv ; E.AR x=OLD,buf r=REN,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_ActSetFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'T.R', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; f x=OLD,buf r=REN,rv ; T.R! x=OLD,buf r=REN,rv ; E.OR x=OLD,buf r=REN,rv ; E.AR x=OLD,buf r=REN,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_ActCopyFilters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'T.R', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; f x=OLD,buf r=REN,rv ; T.R! x=OLD,buf r=REN,rv ; E.OR x=OLD,buf r=REN,rv ; E.AR x=OLD,buf r=REN,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_WrittenActNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'T.R', 30);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; f x=OLD,xw r=REN,rv ; T.R! x=OLD,xw r=REN,rv ; E.OR x=OLD,xw r=REN,rv ; E.AR x=OLD,xw r=REN,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_WrittenActSetCurrentKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'T.R', 31);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; f x=OLD,xw r=REN,rv ; T.R! x=OLD,xw r=REN,rv ; E.OR x=OLD,xw r=REN,rv ; E.AR x=OLD,xw r=REN,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_WrittenActReset()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'T.R', 32);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; f x=OLD,xw r=REN,rv ; T.R! x=OLD,xw r=REN,rv ; E.OR x=OLD,xw r=REN,rv ; E.AR x=OLD,xw r=REN,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_WrittenActFilterGroup2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'T.R', 33);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; f x=OLD,xw r=REN,rv ; T.R! x=OLD,xw r=REN,rv ; E.OR x=OLD,xw r=REN,rv ; E.AR x=OLD,xw r=REN,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_WrittenActSetFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'T.R', 34);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; f x=OLD,xw r=REN,rv ; T.R! x=OLD,xw r=REN,rv ; E.OR x=OLD,xw r=REN,rv ; E.AR x=OLD,xw r=REN,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_WrittenActCopyFilters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'T.R', 35);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; f x=OLD,xw r=REN,rv ; T.R! x=OLD,xw r=REN,rv ; E.OR x=OLD,xw r=REN,rv ; E.AR x=OLD,xw r=REN,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EB_WriteThenRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.BR', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; tp x=OLD,xw r=REN,buf ; ep x=OLD,xw r=REN,buf ; E.BR! x=OLD,xw r=REN,buf ; T.R x=OLD,xw r=REN,buf ; E.OR x=OLD,xw r=REN,buf ; E.AR x=OLD,xw r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EB_CuWriteThenRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.BR', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; c< x=OLD,buf r=REN,buf ; c> x=OLD,cw r=REN,buf ; tp x=OLD,cw r=REN,buf ; ep x=OLD,cw r=REN,buf ; E.BR! x=OLD,cw r=REN,buf ; T.R x=OLD,cw r=REN,buf ; E.OR x=OLD,cw r=REN,buf ; E.AR x=OLD,cw r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EB_ReadWriteRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.BR', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; tp x=OLD,buf r=REN,buf ; tp x=OLD,xw r=REN,buf ; ep x=OLD,xw r=REN,buf ; E.BR! x=OLD,xw r=REN,buf ; T.R x=OLD,xw r=REN,buf ; E.OR x=OLD,xw r=REN,buf ; E.AR x=OLD,xw r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EB_TabProcWritesOwn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.BR', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; tw x=OLD,pw r=REN,buf ; E.BR! x=OLD,pw r=REN,buf ; T.R x=OLD,pw r=REN,buf ; E.OR x=OLD,pw r=REN,buf ; E.AR x=OLD,pw r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EB_ExtProcWritesOwn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.BR', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; ew x=OLD,qw r=REN,buf ; E.BR! x=OLD,qw r=REN,buf ; T.R x=OLD,qw r=REN,buf ; E.OR x=OLD,qw r=REN,buf ; E.AR x=OLD,qw r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EB_TabProcPassesOwn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.BR', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; p1< x=OLD,buf r=REN,buf ; p2< x=OLD,buf r=REN,buf ; p2x< x=OLD,buf r=REN,buf ; p2> x=OLD,bw r=REN,buf ; p2x> x=OLD,bw r=REN,buf ; p1> x=OLD,bw r=REN,buf ; E.BR! x=OLD,bw r=REN,buf ; T.R x=OLD,bw r=REN,buf ; E.OR x=OLD,bw r=REN,buf ; E.AR x=OLD,bw r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EB_ExtProcPassesOwn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.BR', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; q1< x=OLD,buf r=REN,buf ; p2< x=OLD,buf r=REN,buf ; p2x< x=OLD,buf r=REN,buf ; p2> x=OLD,bw r=REN,buf ; p2x> x=OLD,bw r=REN,buf ; q1> x=OLD,bw r=REN,buf ; E.BR! x=OLD,bw r=REN,buf ; T.R x=OLD,bw r=REN,buf ; E.OR x=OLD,bw r=REN,buf ; E.AR x=OLD,bw r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EB_ActNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.BR', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; f x=OLD,buf r=REN,rv ; E.BR! x=OLD,buf r=REN,rv ; T.R x=OLD,buf r=REN,rv ; E.OR x=OLD,buf r=REN,rv ; E.AR x=OLD,buf r=REN,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EB_ActSetCurrentKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.BR', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; f x=OLD,buf r=REN,rv ; E.BR! x=OLD,buf r=REN,rv ; T.R x=OLD,buf r=REN,rv ; E.OR x=OLD,buf r=REN,rv ; E.AR x=OLD,buf r=REN,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EB_ActReset()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.BR', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; f x=OLD,buf r=REN,rv ; E.BR! x=OLD,buf r=REN,rv ; T.R x=OLD,buf r=REN,rv ; E.OR x=OLD,buf r=REN,rv ; E.AR x=OLD,buf r=REN,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EB_ActFilterGroup2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.BR', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; f x=OLD,buf r=REN,rv ; E.BR! x=OLD,buf r=REN,rv ; T.R x=OLD,buf r=REN,rv ; E.OR x=OLD,buf r=REN,rv ; E.AR x=OLD,buf r=REN,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EB_ActSetFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.BR', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; f x=OLD,buf r=REN,rv ; E.BR! x=OLD,buf r=REN,rv ; T.R x=OLD,buf r=REN,rv ; E.OR x=OLD,buf r=REN,rv ; E.AR x=OLD,buf r=REN,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EB_ActCopyFilters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.BR', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; f x=OLD,buf r=REN,rv ; E.BR! x=OLD,buf r=REN,rv ; T.R x=OLD,buf r=REN,rv ; E.OR x=OLD,buf r=REN,rv ; E.AR x=OLD,buf r=REN,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EB_WrittenActNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.BR', 30);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; f x=OLD,xw r=REN,rv ; E.BR! x=OLD,xw r=REN,rv ; T.R x=OLD,xw r=REN,rv ; E.OR x=OLD,xw r=REN,rv ; E.AR x=OLD,xw r=REN,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EB_WrittenActSetCurrentKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.BR', 31);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; f x=OLD,xw r=REN,rv ; E.BR! x=OLD,xw r=REN,rv ; T.R x=OLD,xw r=REN,rv ; E.OR x=OLD,xw r=REN,rv ; E.AR x=OLD,xw r=REN,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EB_WrittenActReset()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.BR', 32);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; f x=OLD,xw r=REN,rv ; E.BR! x=OLD,xw r=REN,rv ; T.R x=OLD,xw r=REN,rv ; E.OR x=OLD,xw r=REN,rv ; E.AR x=OLD,xw r=REN,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EB_WrittenActFilterGroup2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.BR', 33);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; f x=OLD,xw r=REN,rv ; E.BR! x=OLD,xw r=REN,rv ; T.R x=OLD,xw r=REN,rv ; E.OR x=OLD,xw r=REN,rv ; E.AR x=OLD,xw r=REN,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EB_WrittenActSetFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.BR', 34);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; f x=OLD,xw r=REN,rv ; E.BR! x=OLD,xw r=REN,rv ; T.R x=OLD,xw r=REN,rv ; E.OR x=OLD,xw r=REN,rv ; E.AR x=OLD,xw r=REN,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EB_WrittenActCopyFilters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.BR', 35);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; f x=OLD,xw r=REN,rv ; E.BR! x=OLD,xw r=REN,rv ; T.R x=OLD,xw r=REN,rv ; E.OR x=OLD,xw r=REN,rv ; E.AR x=OLD,xw r=REN,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EA_WriteThenRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.AR', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; tp x=OLD,xw r=REN,buf ; ep x=OLD,xw r=REN,buf ; E.AR! x=OLD,xw r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EA_CuWriteThenRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.AR', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; c< x=OLD,buf r=REN,buf ; c> x=OLD,cw r=REN,buf ; tp x=OLD,cw r=REN,buf ; ep x=OLD,cw r=REN,buf ; E.AR! x=OLD,cw r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EA_ReadWriteRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.AR', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; tp x=OLD,buf r=REN,buf ; tp x=OLD,xw r=REN,buf ; ep x=OLD,xw r=REN,buf ; E.AR! x=OLD,xw r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EA_TabProcWritesOwn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.AR', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; tw x=OLD,pw r=REN,buf ; E.AR! x=OLD,pw r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EA_ExtProcWritesOwn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.AR', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; ew x=OLD,qw r=REN,buf ; E.AR! x=OLD,qw r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EA_TabProcPassesOwn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.AR', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; p1< x=OLD,buf r=REN,buf ; p2< x=OLD,buf r=REN,buf ; p2x< x=OLD,buf r=REN,buf ; p2> x=OLD,bw r=REN,buf ; p2x> x=OLD,bw r=REN,buf ; p1> x=OLD,bw r=REN,buf ; E.AR! x=OLD,bw r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EA_ExtProcPassesOwn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.AR', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; q1< x=OLD,buf r=REN,buf ; p2< x=OLD,buf r=REN,buf ; p2x< x=OLD,buf r=REN,buf ; p2> x=OLD,bw r=REN,buf ; p2x> x=OLD,bw r=REN,buf ; q1> x=OLD,bw r=REN,buf ; E.AR! x=OLD,bw r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EA_ActNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.AR', 20);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; f x=OLD,buf r=REN,rv ; E.AR! x=OLD,buf r=REN,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EA_ActSetCurrentKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.AR', 21);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; f x=OLD,buf r=REN,rv ; E.AR! x=OLD,buf r=REN,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EA_ActReset()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.AR', 22);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; f x=OLD,buf r=REN,rv ; E.AR! x=OLD,buf r=REN,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EA_ActFilterGroup2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.AR', 23);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; f x=OLD,buf r=REN,rv ; E.AR! x=OLD,buf r=REN,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EA_ActSetFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.AR', 24);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; f x=OLD,buf r=REN,rv ; E.AR! x=OLD,buf r=REN,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EA_ActCopyFilters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.AR', 25);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; f x=OLD,buf r=REN,rv ; E.AR! x=OLD,buf r=REN,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EA_WrittenActNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.AR', 30);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; f x=OLD,xw r=REN,rv ; E.AR! x=OLD,xw r=REN,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EA_WrittenActSetCurrentKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.AR', 31);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; f x=OLD,xw r=REN,rv ; E.AR! x=OLD,xw r=REN,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EA_WrittenActReset()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.AR', 32);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; f x=OLD,xw r=REN,rv ; E.AR! x=OLD,xw r=REN,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EA_WrittenActFilterGroup2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.AR', 33);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; f x=OLD,xw r=REN,rv ; E.AR! x=OLD,xw r=REN,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EA_WrittenActSetFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.AR', 34);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; f x=OLD,xw r=REN,rv ; E.AR! x=OLD,xw r=REN,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EA_WrittenActCopyFilters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.AR', 35);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; f x=OLD,xw r=REN,rv ; E.AR! x=OLD,xw r=REN,rv');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_Ins_T_TPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTemp(1, 'T.I', 40);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; t< x=NEW,buf r=NEW,buf ; t= x=NEW,buf r=NEW,rch ; t> x=NEW,xch r=NEW,rch ; tx x=NEW,xch r=NEW,rch ; T.I! x=NEW,xch r=NEW,rch ; E.OI x=NEW,xch r=NEW,rch ; E.AI x=NEW,xch r=NEW,rch');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_Ins_EB_EPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTemp(1, 'E.BI', 41);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; e< x=NEW,buf r=NEW,buf ; e= x=NEW,buf r=NEW,rch ; e> x=NEW,xch r=NEW,rch ; ex x=NEW,xch r=NEW,rch ; E.BI! x=NEW,xch r=NEW,rch ; T.I x=NEW,xch r=NEW,rch ; E.OI x=NEW,xch r=NEW,rch ; E.AI x=NEW,xch r=NEW,rch');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_Ins_EB_ChVVCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTemp(1, 'E.BI', 42);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; h< x=NEW,buf r=NEW,buf ; r< x=NEW,buf r=NEW,buf ; s< x=NEW,buf r=NEW,buf ; s= x=NEW,buf r=NEW,sub ; s> x=NEW,sxc r=NEW,sub ; r> x=NEW,sxc r=NEW,sub ; h> x=NEW,sxc r=NEW,sub ; hx x=NEW,sxc r=NEW,sub ; E.BI! x=NEW,sxc r=NEW,sub ; T.I x=NEW,sxc r=NEW,sub ; E.OI x=NEW,sxc r=NEW,sub ; E.AI x=NEW,sxc r=NEW,sub');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_Ins_EB_ChVVRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTemp(1, 'E.BI', 43);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; h< x=NEW,buf r=NEW,buf ; r< x=NEW,buf r=NEW,buf ; s< x=NEW,buf r=NEW,buf ; r> x=NEW,buf r=NEW,buf ; h> x=NEW,buf r=NEW,buf ; hx x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_Ins_EO_EPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTemp(1, 'E.OI', 41);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; e< x=NEW,buf r=NEW,buf ; e= x=NEW,buf r=NEW,rch ; e> x=NEW,xch r=NEW,rch ; ex x=NEW,xch r=NEW,rch ; E.OI! x=NEW,xch r=NEW,rch ; E.AI x=NEW,xch r=NEW,rch');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_Ins_EO_ChVVCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTemp(1, 'E.OI', 42);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; h< x=NEW,buf r=NEW,buf ; r< x=NEW,buf r=NEW,buf ; s< x=NEW,buf r=NEW,buf ; s= x=NEW,buf r=NEW,sub ; s> x=NEW,sxc r=NEW,sub ; r> x=NEW,sxc r=NEW,sub ; h> x=NEW,sxc r=NEW,sub ; hx x=NEW,sxc r=NEW,sub ; E.OI! x=NEW,sxc r=NEW,sub ; E.AI x=NEW,sxc r=NEW,sub');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_Ins_EO_ChVVRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTemp(1, 'E.OI', 43);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; h< x=NEW,buf r=NEW,buf ; r< x=NEW,buf r=NEW,buf ; s< x=NEW,buf r=NEW,buf ; r> x=NEW,buf r=NEW,buf ; h> x=NEW,buf r=NEW,buf ; hx x=NEW,buf r=NEW,buf ; E.OI! x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_Ins_EA_EPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTemp(1, 'E.AI', 41);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; e< x=NEW,buf r=NEW,buf ; e= x=NEW,buf r=NEW,rch ; e> x=NEW,xch r=NEW,rch ; ex x=NEW,xch r=NEW,rch ; E.AI! x=NEW,xch r=NEW,rch');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_Ins_EA_ChVVCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTemp(1, 'E.AI', 42);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; h< x=NEW,buf r=NEW,buf ; r< x=NEW,buf r=NEW,buf ; s< x=NEW,buf r=NEW,buf ; s= x=NEW,buf r=NEW,sub ; s> x=NEW,sxc r=NEW,sub ; r> x=NEW,sxc r=NEW,sub ; h> x=NEW,sxc r=NEW,sub ; hx x=NEW,sxc r=NEW,sub ; E.AI! x=NEW,sxc r=NEW,sub');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_Ins_EA_ChVVRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTemp(1, 'E.AI', 43);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; h< x=NEW,buf r=NEW,buf ; r< x=NEW,buf r=NEW,buf ; s< x=NEW,buf r=NEW,buf ; r> x=NEW,buf r=NEW,buf ; h> x=NEW,buf r=NEW,buf ; hx x=NEW,buf r=NEW,buf ; E.AI! x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_Del_T_TPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTemp(2, 'T.D', 40);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; t< x=OLD,buf r=OLD,buf ; t= x=OLD,buf r=OLD,rch ; t> x=OLD,xch r=OLD,rch ; tx x=OLD,xch r=OLD,rch ; T.D! x=OLD,xch r=OLD,rch ; E.OD x=OLD,xch r=OLD,rch ; E.AD x=OLD,xch r=OLD,rch');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_Del_EB_EPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTemp(2, 'E.BD', 41);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; e< x=OLD,buf r=OLD,buf ; e= x=OLD,buf r=OLD,rch ; e> x=OLD,xch r=OLD,rch ; ex x=OLD,xch r=OLD,rch ; E.BD! x=OLD,xch r=OLD,rch ; T.D x=OLD,xch r=OLD,rch ; E.OD x=OLD,xch r=OLD,rch ; E.AD x=OLD,xch r=OLD,rch');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_Del_EB_ChVVCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTemp(2, 'E.BD', 42);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; h< x=OLD,buf r=OLD,buf ; r< x=OLD,buf r=OLD,buf ; s< x=OLD,buf r=OLD,buf ; s= x=OLD,buf r=OLD,sub ; s> x=OLD,sxc r=OLD,sub ; r> x=OLD,sxc r=OLD,sub ; h> x=OLD,sxc r=OLD,sub ; hx x=OLD,sxc r=OLD,sub ; E.BD! x=OLD,sxc r=OLD,sub ; T.D x=OLD,sxc r=OLD,sub ; E.OD x=OLD,sxc r=OLD,sub ; E.AD x=OLD,sxc r=OLD,sub');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_Del_EB_ChVVRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTemp(2, 'E.BD', 43);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; h< x=OLD,buf r=OLD,buf ; r< x=OLD,buf r=OLD,buf ; s< x=OLD,buf r=OLD,buf ; r> x=OLD,buf r=OLD,buf ; h> x=OLD,buf r=OLD,buf ; hx x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_Del_EO_EPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTemp(2, 'E.OD', 41);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; e< x=OLD,buf r=OLD,buf ; e= x=OLD,buf r=OLD,rch ; e> x=OLD,xch r=OLD,rch ; ex x=OLD,xch r=OLD,rch ; E.OD! x=OLD,xch r=OLD,rch ; E.AD x=OLD,xch r=OLD,rch');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_Del_EO_ChVVCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTemp(2, 'E.OD', 42);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; h< x=OLD,buf r=OLD,buf ; r< x=OLD,buf r=OLD,buf ; s< x=OLD,buf r=OLD,buf ; s= x=OLD,buf r=OLD,sub ; s> x=OLD,sxc r=OLD,sub ; r> x=OLD,sxc r=OLD,sub ; h> x=OLD,sxc r=OLD,sub ; hx x=OLD,sxc r=OLD,sub ; E.OD! x=OLD,sxc r=OLD,sub ; E.AD x=OLD,sxc r=OLD,sub');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_Del_EO_ChVVRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTemp(2, 'E.OD', 43);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; h< x=OLD,buf r=OLD,buf ; r< x=OLD,buf r=OLD,buf ; s< x=OLD,buf r=OLD,buf ; r> x=OLD,buf r=OLD,buf ; h> x=OLD,buf r=OLD,buf ; hx x=OLD,buf r=OLD,buf ; E.OD! x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_Del_EA_EPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTemp(2, 'E.AD', 41);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; e< x=OLD,buf r=OLD,buf ; e= x=OLD,buf r=OLD,rch ; e> x=OLD,xch r=OLD,rch ; ex x=OLD,xch r=OLD,rch ; E.AD! x=OLD,xch r=OLD,rch');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_Del_EA_ChVVCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTemp(2, 'E.AD', 42);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; h< x=OLD,buf r=OLD,buf ; r< x=OLD,buf r=OLD,buf ; s< x=OLD,buf r=OLD,buf ; s= x=OLD,buf r=OLD,sub ; s> x=OLD,sxc r=OLD,sub ; r> x=OLD,sxc r=OLD,sub ; h> x=OLD,sxc r=OLD,sub ; hx x=OLD,sxc r=OLD,sub ; E.AD! x=OLD,sxc r=OLD,sub');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_Del_EA_ChVVRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTemp(2, 'E.AD', 43);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; h< x=OLD,buf r=OLD,buf ; r< x=OLD,buf r=OLD,buf ; s< x=OLD,buf r=OLD,buf ; r> x=OLD,buf r=OLD,buf ; h> x=OLD,buf r=OLD,buf ; hx x=OLD,buf r=OLD,buf ; E.AD! x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_Mod_T_TPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTemp(3, 'T.M', 40);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; t< x=OLD,buf r=OLD,buf ; t= x=OLD,buf r=OLD,rch ; t> x=OLD,xch r=OLD,rch ; tx x=OLD,xch r=OLD,rch ; T.M! x=OLD,xch r=OLD,rch ; E.OM x=OLD,xch r=OLD,rch ; E.AM x=OLD,xch r=OLD,rch');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_Mod_EB_EPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTemp(3, 'E.BM', 41);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; e< x=OLD,buf r=OLD,buf ; e= x=OLD,buf r=OLD,rch ; e> x=OLD,xch r=OLD,rch ; ex x=OLD,xch r=OLD,rch ; E.BM! x=OLD,xch r=OLD,rch ; T.M x=OLD,xch r=OLD,rch ; E.OM x=OLD,xch r=OLD,rch ; E.AM x=OLD,xch r=OLD,rch');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_Mod_EB_ChVVCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTemp(3, 'E.BM', 42);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; h< x=OLD,buf r=OLD,buf ; r< x=OLD,buf r=OLD,buf ; s< x=OLD,buf r=OLD,buf ; s= x=OLD,buf r=OLD,sub ; s> x=OLD,sxc r=OLD,sub ; r> x=OLD,sxc r=OLD,sub ; h> x=OLD,sxc r=OLD,sub ; hx x=OLD,sxc r=OLD,sub ; E.BM! x=OLD,sxc r=OLD,sub ; T.M x=OLD,sxc r=OLD,sub ; E.OM x=OLD,sxc r=OLD,sub ; E.AM x=OLD,sxc r=OLD,sub');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_Mod_EB_ChVVRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTemp(3, 'E.BM', 43);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; h< x=OLD,buf r=OLD,buf ; r< x=OLD,buf r=OLD,buf ; s< x=OLD,buf r=OLD,buf ; r> x=OLD,buf r=OLD,buf ; h> x=OLD,buf r=OLD,buf ; hx x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_Mod_EO_EPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTemp(3, 'E.OM', 41);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; e< x=OLD,buf r=OLD,buf ; e= x=OLD,buf r=OLD,rch ; e> x=OLD,xch r=OLD,rch ; ex x=OLD,xch r=OLD,rch ; E.OM! x=OLD,xch r=OLD,rch ; E.AM x=OLD,xch r=OLD,rch');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_Mod_EO_ChVVCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTemp(3, 'E.OM', 42);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; h< x=OLD,buf r=OLD,buf ; r< x=OLD,buf r=OLD,buf ; s< x=OLD,buf r=OLD,buf ; s= x=OLD,buf r=OLD,sub ; s> x=OLD,sxc r=OLD,sub ; r> x=OLD,sxc r=OLD,sub ; h> x=OLD,sxc r=OLD,sub ; hx x=OLD,sxc r=OLD,sub ; E.OM! x=OLD,sxc r=OLD,sub ; E.AM x=OLD,sxc r=OLD,sub');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_Mod_EO_ChVVRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTemp(3, 'E.OM', 43);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; h< x=OLD,buf r=OLD,buf ; r< x=OLD,buf r=OLD,buf ; s< x=OLD,buf r=OLD,buf ; r> x=OLD,buf r=OLD,buf ; h> x=OLD,buf r=OLD,buf ; hx x=OLD,buf r=OLD,buf ; E.OM! x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_Mod_EA_EPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTemp(3, 'E.AM', 41);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; e< x=OLD,buf r=OLD,buf ; e= x=OLD,buf r=OLD,rch ; e> x=OLD,xch r=OLD,rch ; ex x=OLD,xch r=OLD,rch ; E.AM! x=OLD,xch r=OLD,rch');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_Mod_EA_ChVVCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTemp(3, 'E.AM', 42);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; h< x=OLD,buf r=OLD,buf ; r< x=OLD,buf r=OLD,buf ; s< x=OLD,buf r=OLD,buf ; s= x=OLD,buf r=OLD,sub ; s> x=OLD,sxc r=OLD,sub ; r> x=OLD,sxc r=OLD,sub ; h> x=OLD,sxc r=OLD,sub ; hx x=OLD,sxc r=OLD,sub ; E.AM! x=OLD,sxc r=OLD,sub');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_Mod_EA_ChVVRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTemp(3, 'E.AM', 43);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; h< x=OLD,buf r=OLD,buf ; r< x=OLD,buf r=OLD,buf ; s< x=OLD,buf r=OLD,buf ; r> x=OLD,buf r=OLD,buf ; h> x=OLD,buf r=OLD,buf ; hx x=OLD,buf r=OLD,buf ; E.AM! x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_Ren_T_TPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTemp(4, 'T.R', 40);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; t< x=OLD,buf r=REN,buf ; t= x=OLD,buf r=REN,rch ; t> x=OLD,xch r=REN,rch ; tx x=OLD,xch r=REN,rch ; T.R! x=OLD,xch r=REN,rch ; E.OR x=OLD,xch r=REN,rch ; E.AR x=OLD,xch r=REN,rch');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_Ren_EB_EPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTemp(4, 'E.BR', 41);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; e< x=OLD,buf r=REN,buf ; e= x=OLD,buf r=REN,rch ; e> x=OLD,xch r=REN,rch ; ex x=OLD,xch r=REN,rch ; E.BR! x=OLD,xch r=REN,rch ; T.R x=OLD,xch r=REN,rch ; E.OR x=OLD,xch r=REN,rch ; E.AR x=OLD,xch r=REN,rch');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_Ren_EB_ChVVCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTemp(4, 'E.BR', 42);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; h< x=OLD,buf r=REN,buf ; r< x=OLD,buf r=REN,buf ; s< x=OLD,buf r=REN,buf ; s= x=OLD,buf r=REN,sub ; s> x=OLD,sxc r=REN,sub ; r> x=OLD,sxc r=REN,sub ; h> x=OLD,sxc r=REN,sub ; hx x=OLD,sxc r=REN,sub ; E.BR! x=OLD,sxc r=REN,sub ; T.R x=OLD,sxc r=REN,sub ; E.OR x=OLD,sxc r=REN,sub ; E.AR x=OLD,sxc r=REN,sub');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_Ren_EB_ChVVRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTemp(4, 'E.BR', 43);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; h< x=OLD,buf r=REN,buf ; r< x=OLD,buf r=REN,buf ; s< x=OLD,buf r=REN,buf ; r> x=OLD,buf r=REN,buf ; h> x=OLD,buf r=REN,buf ; hx x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_Ren_EO_EPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTemp(4, 'E.OR', 41);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; e< x=OLD,buf r=REN,buf ; e= x=OLD,buf r=REN,rch ; e> x=OLD,xch r=REN,rch ; ex x=OLD,xch r=REN,rch ; E.OR! x=OLD,xch r=REN,rch ; E.AR x=OLD,xch r=REN,rch');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_Ren_EO_ChVVCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTemp(4, 'E.OR', 42);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; h< x=OLD,buf r=REN,buf ; r< x=OLD,buf r=REN,buf ; s< x=OLD,buf r=REN,buf ; s= x=OLD,buf r=REN,sub ; s> x=OLD,sxc r=REN,sub ; r> x=OLD,sxc r=REN,sub ; h> x=OLD,sxc r=REN,sub ; hx x=OLD,sxc r=REN,sub ; E.OR! x=OLD,sxc r=REN,sub ; E.AR x=OLD,sxc r=REN,sub');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_Ren_EO_ChVVRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTemp(4, 'E.OR', 43);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; h< x=OLD,buf r=REN,buf ; r< x=OLD,buf r=REN,buf ; s< x=OLD,buf r=REN,buf ; r> x=OLD,buf r=REN,buf ; h> x=OLD,buf r=REN,buf ; hx x=OLD,buf r=REN,buf ; E.OR! x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_Ren_EA_EPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTemp(4, 'E.AR', 41);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; e< x=OLD,buf r=REN,buf ; e= x=OLD,buf r=REN,rch ; e> x=OLD,xch r=REN,rch ; ex x=OLD,xch r=REN,rch ; E.AR! x=OLD,xch r=REN,rch');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_Ren_EA_ChVVCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTemp(4, 'E.AR', 42);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; h< x=OLD,buf r=REN,buf ; r< x=OLD,buf r=REN,buf ; s< x=OLD,buf r=REN,buf ; s= x=OLD,buf r=REN,sub ; s> x=OLD,sxc r=REN,sub ; r> x=OLD,sxc r=REN,sub ; h> x=OLD,sxc r=REN,sub ; hx x=OLD,sxc r=REN,sub ; E.AR! x=OLD,sxc r=REN,sub');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_Ren_EA_ChVVRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTemp(4, 'E.AR', 43);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; h< x=OLD,buf r=REN,buf ; r< x=OLD,buf r=REN,buf ; s< x=OLD,buf r=REN,buf ; r> x=OLD,buf r=REN,buf ; h> x=OLD,buf r=REN,buf ; hx x=OLD,buf r=REN,buf ; E.AR! x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Nrm_Ins_T_TPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 40);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; t< x=NEW,buf r=NEW,buf ; t= x=NEW,buf r=NEW,rch ; t> x=NEW,xch r=NEW,rch ; tx x=NEW,xch r=NEW,rch ; T.I! x=NEW,xch r=NEW,rch ; E.OI x=NEW,xch r=NEW,rch ; E.AI x=NEW,xch r=NEW,rch');
        Observer.Verify();
    end;

    [Test]
    procedure Nrm_Ins_EB_EPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.BI', 41);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; e< x=NEW,buf r=NEW,buf ; e= x=NEW,buf r=NEW,rch ; e> x=NEW,xch r=NEW,rch ; ex x=NEW,xch r=NEW,rch ; E.BI! x=NEW,xch r=NEW,rch ; T.I x=NEW,xch r=NEW,rch ; E.OI x=NEW,xch r=NEW,rch ; E.AI x=NEW,xch r=NEW,rch');
        Observer.Verify();
    end;

    [Test]
    procedure Nrm_Ins_EB_ChVVCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.BI', 42);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; h< x=NEW,buf r=NEW,buf ; r< x=NEW,buf r=NEW,buf ; s< x=NEW,buf r=NEW,buf ; s= x=NEW,buf r=NEW,sub ; s> x=NEW,sxc r=NEW,sub ; r> x=NEW,sxc r=NEW,sub ; h> x=NEW,sxc r=NEW,sub ; hx x=NEW,sxc r=NEW,sub ; E.BI! x=NEW,sxc r=NEW,sub ; T.I x=NEW,sxc r=NEW,sub ; E.OI x=NEW,sxc r=NEW,sub ; E.AI x=NEW,sxc r=NEW,sub');
        Observer.Verify();
    end;

    [Test]
    procedure Nrm_Ins_EB_ChVVRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.BI', 43);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; h< x=NEW,buf r=NEW,buf ; r< x=NEW,buf r=NEW,buf ; s< x=NEW,buf r=NEW,buf ; r> x=NEW,buf r=NEW,buf ; h> x=NEW,buf r=NEW,buf ; hx x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Nrm_Ins_EO_EPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.OI', 41);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; e< x=NEW,buf r=NEW,buf ; e= x=NEW,buf r=NEW,rch ; e> x=NEW,xch r=NEW,rch ; ex x=NEW,xch r=NEW,rch ; E.OI! x=NEW,xch r=NEW,rch ; E.AI x=NEW,xch r=NEW,rch');
        Observer.Verify();
    end;

    [Test]
    procedure Nrm_Ins_EO_ChVVCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.OI', 42);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; h< x=NEW,buf r=NEW,buf ; r< x=NEW,buf r=NEW,buf ; s< x=NEW,buf r=NEW,buf ; s= x=NEW,buf r=NEW,sub ; s> x=NEW,sxc r=NEW,sub ; r> x=NEW,sxc r=NEW,sub ; h> x=NEW,sxc r=NEW,sub ; hx x=NEW,sxc r=NEW,sub ; E.OI! x=NEW,sxc r=NEW,sub ; E.AI x=NEW,sxc r=NEW,sub');
        Observer.Verify();
    end;

    [Test]
    procedure Nrm_Ins_EO_ChVVRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.OI', 43);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; h< x=NEW,buf r=NEW,buf ; r< x=NEW,buf r=NEW,buf ; s< x=NEW,buf r=NEW,buf ; r> x=NEW,buf r=NEW,buf ; h> x=NEW,buf r=NEW,buf ; hx x=NEW,buf r=NEW,buf ; E.OI! x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Nrm_Ins_EA_EPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.AI', 41);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; e< x=NEW,buf r=NEW,buf ; e= x=NEW,buf r=NEW,rch ; e> x=NEW,xch r=NEW,rch ; ex x=NEW,xch r=NEW,rch ; E.AI! x=NEW,xch r=NEW,rch');
        Observer.Verify();
    end;

    [Test]
    procedure Nrm_Ins_EA_ChVVCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.AI', 42);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; h< x=NEW,buf r=NEW,buf ; r< x=NEW,buf r=NEW,buf ; s< x=NEW,buf r=NEW,buf ; s= x=NEW,buf r=NEW,sub ; s> x=NEW,sxc r=NEW,sub ; r> x=NEW,sxc r=NEW,sub ; h> x=NEW,sxc r=NEW,sub ; hx x=NEW,sxc r=NEW,sub ; E.AI! x=NEW,sxc r=NEW,sub');
        Observer.Verify();
    end;

    [Test]
    procedure Nrm_Ins_EA_ChVVRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.AI', 43);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; h< x=NEW,buf r=NEW,buf ; r< x=NEW,buf r=NEW,buf ; s< x=NEW,buf r=NEW,buf ; r> x=NEW,buf r=NEW,buf ; h> x=NEW,buf r=NEW,buf ; hx x=NEW,buf r=NEW,buf ; E.AI! x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Nrm_Del_T_TPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 40);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; t< x=OLD,buf r=OLD,buf ; t= x=OLD,buf r=OLD,rch ; t> x=OLD,xch r=OLD,rch ; tx x=OLD,xch r=OLD,rch ; T.D! x=OLD,xch r=OLD,rch ; E.OD x=OLD,xch r=OLD,rch ; E.AD x=OLD,xch r=OLD,rch');
        Observer.Verify();
    end;

    [Test]
    procedure Nrm_Del_EB_EPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.BD', 41);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; e< x=OLD,buf r=OLD,buf ; e= x=OLD,buf r=OLD,rch ; e> x=OLD,xch r=OLD,rch ; ex x=OLD,xch r=OLD,rch ; E.BD! x=OLD,xch r=OLD,rch ; T.D x=OLD,xch r=OLD,rch ; E.OD x=OLD,xch r=OLD,rch ; E.AD x=OLD,xch r=OLD,rch');
        Observer.Verify();
    end;

    [Test]
    procedure Nrm_Del_EB_ChVVCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.BD', 42);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; h< x=OLD,buf r=OLD,buf ; r< x=OLD,buf r=OLD,buf ; s< x=OLD,buf r=OLD,buf ; s= x=OLD,buf r=OLD,sub ; s> x=OLD,sxc r=OLD,sub ; r> x=OLD,sxc r=OLD,sub ; h> x=OLD,sxc r=OLD,sub ; hx x=OLD,sxc r=OLD,sub ; E.BD! x=OLD,sxc r=OLD,sub ; T.D x=OLD,sxc r=OLD,sub ; E.OD x=OLD,sxc r=OLD,sub ; E.AD x=OLD,sxc r=OLD,sub');
        Observer.Verify();
    end;

    [Test]
    procedure Nrm_Del_EB_ChVVRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.BD', 43);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; h< x=OLD,buf r=OLD,buf ; r< x=OLD,buf r=OLD,buf ; s< x=OLD,buf r=OLD,buf ; r> x=OLD,buf r=OLD,buf ; h> x=OLD,buf r=OLD,buf ; hx x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Nrm_Del_EO_EPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.OD', 41);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; e< x=OLD,buf r=OLD,buf ; e= x=OLD,buf r=OLD,rch ; e> x=OLD,xch r=OLD,rch ; ex x=OLD,xch r=OLD,rch ; E.OD! x=OLD,xch r=OLD,rch ; E.AD x=OLD,xch r=OLD,rch');
        Observer.Verify();
    end;

    [Test]
    procedure Nrm_Del_EO_ChVVCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.OD', 42);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; h< x=OLD,buf r=OLD,buf ; r< x=OLD,buf r=OLD,buf ; s< x=OLD,buf r=OLD,buf ; s= x=OLD,buf r=OLD,sub ; s> x=OLD,sxc r=OLD,sub ; r> x=OLD,sxc r=OLD,sub ; h> x=OLD,sxc r=OLD,sub ; hx x=OLD,sxc r=OLD,sub ; E.OD! x=OLD,sxc r=OLD,sub ; E.AD x=OLD,sxc r=OLD,sub');
        Observer.Verify();
    end;

    [Test]
    procedure Nrm_Del_EO_ChVVRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.OD', 43);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; h< x=OLD,buf r=OLD,buf ; r< x=OLD,buf r=OLD,buf ; s< x=OLD,buf r=OLD,buf ; r> x=OLD,buf r=OLD,buf ; h> x=OLD,buf r=OLD,buf ; hx x=OLD,buf r=OLD,buf ; E.OD! x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Nrm_Del_EA_EPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.AD', 41);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; e< x=OLD,buf r=OLD,buf ; e= x=OLD,buf r=OLD,rch ; e> x=OLD,xch r=OLD,rch ; ex x=OLD,xch r=OLD,rch ; E.AD! x=OLD,xch r=OLD,rch');
        Observer.Verify();
    end;

    [Test]
    procedure Nrm_Del_EA_ChVVCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.AD', 42);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; h< x=OLD,buf r=OLD,buf ; r< x=OLD,buf r=OLD,buf ; s< x=OLD,buf r=OLD,buf ; s= x=OLD,buf r=OLD,sub ; s> x=OLD,sxc r=OLD,sub ; r> x=OLD,sxc r=OLD,sub ; h> x=OLD,sxc r=OLD,sub ; hx x=OLD,sxc r=OLD,sub ; E.AD! x=OLD,sxc r=OLD,sub');
        Observer.Verify();
    end;

    [Test]
    procedure Nrm_Del_EA_ChVVRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.AD', 43);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; h< x=OLD,buf r=OLD,buf ; r< x=OLD,buf r=OLD,buf ; s< x=OLD,buf r=OLD,buf ; r> x=OLD,buf r=OLD,buf ; h> x=OLD,buf r=OLD,buf ; hx x=OLD,buf r=OLD,buf ; E.AD! x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Nrm_Mod_T_TPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'T.M', 40);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; t< x=OLD,buf r=OLD,buf ; t= x=OLD,buf r=OLD,rch ; t> x=OLD,xch r=OLD,rch ; tx x=OLD,xch r=OLD,rch ; T.M! x=OLD,xch r=OLD,rch ; E.OM x=OLD,xch r=OLD,rch ; E.AM x=OLD,xch r=OLD,rch');
        Observer.Verify();
    end;

    [Test]
    procedure Nrm_Mod_EB_EPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.BM', 41);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; e< x=OLD,buf r=OLD,buf ; e= x=OLD,buf r=OLD,rch ; e> x=OLD,xch r=OLD,rch ; ex x=OLD,xch r=OLD,rch ; E.BM! x=OLD,xch r=OLD,rch ; T.M x=OLD,xch r=OLD,rch ; E.OM x=OLD,xch r=OLD,rch ; E.AM x=OLD,xch r=OLD,rch');
        Observer.Verify();
    end;

    [Test]
    procedure Nrm_Mod_EB_ChVVCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.BM', 42);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; h< x=OLD,buf r=OLD,buf ; r< x=OLD,buf r=OLD,buf ; s< x=OLD,buf r=OLD,buf ; s= x=OLD,buf r=OLD,sub ; s> x=OLD,sxc r=OLD,sub ; r> x=OLD,sxc r=OLD,sub ; h> x=OLD,sxc r=OLD,sub ; hx x=OLD,sxc r=OLD,sub ; E.BM! x=OLD,sxc r=OLD,sub ; T.M x=OLD,sxc r=OLD,sub ; E.OM x=OLD,sxc r=OLD,sub ; E.AM x=OLD,sxc r=OLD,sub');
        Observer.Verify();
    end;

    [Test]
    procedure Nrm_Mod_EB_ChVVRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.BM', 43);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; h< x=OLD,buf r=OLD,buf ; r< x=OLD,buf r=OLD,buf ; s< x=OLD,buf r=OLD,buf ; r> x=OLD,buf r=OLD,buf ; h> x=OLD,buf r=OLD,buf ; hx x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Nrm_Mod_EO_EPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.OM', 41);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; e< x=OLD,buf r=OLD,buf ; e= x=OLD,buf r=OLD,rch ; e> x=OLD,xch r=OLD,rch ; ex x=OLD,xch r=OLD,rch ; E.OM! x=OLD,xch r=OLD,rch ; E.AM x=OLD,xch r=OLD,rch');
        Observer.Verify();
    end;

    [Test]
    procedure Nrm_Mod_EO_ChVVCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.OM', 42);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; h< x=OLD,buf r=OLD,buf ; r< x=OLD,buf r=OLD,buf ; s< x=OLD,buf r=OLD,buf ; s= x=OLD,buf r=OLD,sub ; s> x=OLD,sxc r=OLD,sub ; r> x=OLD,sxc r=OLD,sub ; h> x=OLD,sxc r=OLD,sub ; hx x=OLD,sxc r=OLD,sub ; E.OM! x=OLD,sxc r=OLD,sub ; E.AM x=OLD,sxc r=OLD,sub');
        Observer.Verify();
    end;

    [Test]
    procedure Nrm_Mod_EO_ChVVRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.OM', 43);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; h< x=OLD,buf r=OLD,buf ; r< x=OLD,buf r=OLD,buf ; s< x=OLD,buf r=OLD,buf ; r> x=OLD,buf r=OLD,buf ; h> x=OLD,buf r=OLD,buf ; hx x=OLD,buf r=OLD,buf ; E.OM! x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Nrm_Mod_EA_EPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.AM', 41);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; e< x=OLD,buf r=OLD,buf ; e= x=OLD,buf r=OLD,rch ; e> x=OLD,xch r=OLD,rch ; ex x=OLD,xch r=OLD,rch ; E.AM! x=OLD,xch r=OLD,rch');
        Observer.Verify();
    end;

    [Test]
    procedure Nrm_Mod_EA_ChVVCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.AM', 42);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; h< x=OLD,buf r=OLD,buf ; r< x=OLD,buf r=OLD,buf ; s< x=OLD,buf r=OLD,buf ; s= x=OLD,buf r=OLD,sub ; s> x=OLD,sxc r=OLD,sub ; r> x=OLD,sxc r=OLD,sub ; h> x=OLD,sxc r=OLD,sub ; hx x=OLD,sxc r=OLD,sub ; E.AM! x=OLD,sxc r=OLD,sub');
        Observer.Verify();
    end;

    [Test]
    procedure Nrm_Mod_EA_ChVVRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.AM', 43);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; h< x=OLD,buf r=OLD,buf ; r< x=OLD,buf r=OLD,buf ; s< x=OLD,buf r=OLD,buf ; r> x=OLD,buf r=OLD,buf ; h> x=OLD,buf r=OLD,buf ; hx x=OLD,buf r=OLD,buf ; E.AM! x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Nrm_Ren_T_TPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'T.R', 40);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; t< x=OLD,buf r=REN,buf ; t= x=OLD,buf r=REN,rch ; t> x=OLD,xch r=REN,rch ; tx x=OLD,xch r=REN,rch ; T.R! x=OLD,xch r=REN,rch ; E.OR x=OLD,xch r=REN,rch ; E.AR x=OLD,xch r=REN,rch');
        Observer.Verify();
    end;

    [Test]
    procedure Nrm_Ren_EB_EPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.BR', 41);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; e< x=OLD,buf r=REN,buf ; e= x=OLD,buf r=REN,rch ; e> x=OLD,xch r=REN,rch ; ex x=OLD,xch r=REN,rch ; E.BR! x=OLD,xch r=REN,rch ; T.R x=OLD,xch r=REN,rch ; E.OR x=OLD,xch r=REN,rch ; E.AR x=OLD,xch r=REN,rch');
        Observer.Verify();
    end;

    [Test]
    procedure Nrm_Ren_EB_ChVVCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.BR', 42);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; h< x=OLD,buf r=REN,buf ; r< x=OLD,buf r=REN,buf ; s< x=OLD,buf r=REN,buf ; s= x=OLD,buf r=REN,sub ; s> x=OLD,sxc r=REN,sub ; r> x=OLD,sxc r=REN,sub ; h> x=OLD,sxc r=REN,sub ; hx x=OLD,sxc r=REN,sub ; E.BR! x=OLD,sxc r=REN,sub ; T.R x=OLD,sxc r=REN,sub ; E.OR x=OLD,sxc r=REN,sub ; E.AR x=OLD,sxc r=REN,sub');
        Observer.Verify();
    end;

    [Test]
    procedure Nrm_Ren_EB_ChVVRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.BR', 43);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; h< x=OLD,buf r=REN,buf ; r< x=OLD,buf r=REN,buf ; s< x=OLD,buf r=REN,buf ; r> x=OLD,buf r=REN,buf ; h> x=OLD,buf r=REN,buf ; hx x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Nrm_Ren_EO_EPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.OR', 41);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; e< x=OLD,buf r=REN,buf ; e= x=OLD,buf r=REN,rch ; e> x=OLD,xch r=REN,rch ; ex x=OLD,xch r=REN,rch ; E.OR! x=OLD,xch r=REN,rch ; E.AR x=OLD,xch r=REN,rch');
        Observer.Verify();
    end;

    [Test]
    procedure Nrm_Ren_EO_ChVVCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.OR', 42);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; h< x=OLD,buf r=REN,buf ; r< x=OLD,buf r=REN,buf ; s< x=OLD,buf r=REN,buf ; s= x=OLD,buf r=REN,sub ; s> x=OLD,sxc r=REN,sub ; r> x=OLD,sxc r=REN,sub ; h> x=OLD,sxc r=REN,sub ; hx x=OLD,sxc r=REN,sub ; E.OR! x=OLD,sxc r=REN,sub ; E.AR x=OLD,sxc r=REN,sub');
        Observer.Verify();
    end;

    [Test]
    procedure Nrm_Ren_EO_ChVVRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.OR', 43);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; h< x=OLD,buf r=REN,buf ; r< x=OLD,buf r=REN,buf ; s< x=OLD,buf r=REN,buf ; r> x=OLD,buf r=REN,buf ; h> x=OLD,buf r=REN,buf ; hx x=OLD,buf r=REN,buf ; E.OR! x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Nrm_Ren_EA_EPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.AR', 41);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; e< x=OLD,buf r=REN,buf ; e= x=OLD,buf r=REN,rch ; e> x=OLD,xch r=REN,rch ; ex x=OLD,xch r=REN,rch ; E.AR! x=OLD,xch r=REN,rch');
        Observer.Verify();
    end;

    [Test]
    procedure Nrm_Ren_EA_ChVVCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.AR', 42);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; h< x=OLD,buf r=REN,buf ; r< x=OLD,buf r=REN,buf ; s< x=OLD,buf r=REN,buf ; s= x=OLD,buf r=REN,sub ; s> x=OLD,sxc r=REN,sub ; r> x=OLD,sxc r=REN,sub ; h> x=OLD,sxc r=REN,sub ; hx x=OLD,sxc r=REN,sub ; E.AR! x=OLD,sxc r=REN,sub');
        Observer.Verify();
    end;

    [Test]
    procedure Nrm_Ren_EA_ChVVRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.AR', 43);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; h< x=OLD,buf r=REN,buf ; r< x=OLD,buf r=REN,buf ; s< x=OLD,buf r=REN,buf ; r> x=OLD,buf r=REN,buf ; h> x=OLD,buf r=REN,buf ; hx x=OLD,buf r=REN,buf ; E.AR! x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

}
