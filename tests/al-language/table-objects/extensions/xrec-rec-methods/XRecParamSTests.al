// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/library
// Scope: in-scope
// Fixtures used: Probe Observer (69160); the layout's Log codeunit (SingleInstance), Tbl, Ext, Cu and Subs
//   (XRecParam*Objects/Ext/Cu/Subs.al here and Xrp*.al in the xapp folders).
// Probe (al-runner issue 6924): xRec of an insert, delete, modify or rename trigger passed as a parameter, by var or by
//   value. One test is one route at one trigger position: the table's own trigger, or OnBefore, On or OnAfter of the
//   table extension. The test runs the operation on a stored row K='OLD', V='sto', Kind=Sto, with V='buf', Kind=Buf (and
//   for Insert K='NEW') in the buffer before the call (Rename to 'REN'). The log lines are "<tag> x=<K,V,Kind> r=<K,V,Kind>"
//   (Kind as its option number: 2 Buf, 3 RCh, 4 XCh, 5 SCh, 6 SXc, 7 EPl). Every trigger logs xRec and Rec on entry, and
//   again after the route ("!").
//   Layout: S: table, table extension, codeunit and subscriber all in this app. At the table trigger the routes
//   that start with an extension procedure are left out (the table cannot call them).
//   Routes (Var = parameter by var, Val = by value):
//   - TPVar/TPVal: Rec.<table procedure>(xRec); EPVar/EPVal: Rec.<extension procedure>(xRec); CuVar/CuVal:
//     <codeunit>.Run(Rec, xRec). The callee logs the parameter X ("<"), sets Rec V='rch' Kind=RCh, logs X ("="), sets
//     X V='xch' Kind=XCh, logs X (">"); a table or extension procedure then logs its own xRec ("tx", "ex").
//   - EvVar*/EvVal*: <codeunit>.Raise(Rec, xRec), which logs X ("r<"), raises an integration event (var R, X by var or by
//     value), logs X ("r="), calls an extension procedure on R that sets V='epl' Kind=EPl, and logs X ("r>"). The
//     subscriber logs X ("s<"); in the *Ch routes it then sets R V='sub' Kind=SCh, logs X ("s="), sets X V='sxc' Kind=SXc,
//     logs X ("s>"); in the *Rd routes it only reads.
//   - Ch<a><b><Rd|Ch>: the issue's chain. Rec.<extension procedure>(xRec) with X by var (a=V) or by value (a=L) logs X
//     ("h<"), calls <codeunit>.Raise(Rec, X) with X by var (b=V) or by value (b=L) as above, then logs X ("h>") and its own
//     xRec ("hx").
// Facts (measured on local BC 27.5, 28.5 and 29.0 with identical values):
//   - The parameter holds xRec's values at the call. Changes to Rec (in the callee, in a subscriber, in a procedure on Rec)
//     never reach the parameter or xRec, before or after the change.
//   - By var, the parameter is xRec itself: a write to it in the callee (or in a subscriber of an event that gets it by
//     var at every hop) changes the trigger's xRec, the xRec a table or extension procedure on Rec reads, and the xRec of
//     every later trigger of the same Insert, Delete, Modify or Rename (for example the table's OnInsert changes what the
//     extension's OnInsert and OnAfterInsert see as xRec).
//   - By value, a write stays in the callee. In a chain, the write reaches back only through the by-var hops: by var then
//     by value stops at the codeunit; by value then by var reaches the extension procedure's parameter, not xRec.
//   - The same in all four operations, at every trigger position, and with the table, extension, codeunit and subscriber
//     in one app or spread over three apps.
// BC versions: 27, 28, 29

codeunit 79211 "XRP S Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "XRP S Log";

    local procedure Run(Op: Integer; Pos: Text; Route: Integer)
    var
        R: Record "XRP S Tbl";
    begin
        R.DeleteAll(false);
        R.Init();
        R.K := 'OLD';
        R.V := 'sto';
        R.Kind := R.Kind::Sto;
        R.Insert(false);
        Log.Reset(Pos, Route);
        case Op of
            1:
                begin
                    R.Init();
                    R.K := 'NEW';
                    R.V := 'buf';
                    R.Kind := R.Kind::Buf;
                    R.Insert(true);
                end;
            2:
                begin
                    R.Get('OLD');
                    R.V := 'buf';
                    R.Kind := R.Kind::Buf;
                    R.Delete(true);
                end;
            3:
                begin
                    R.Get('OLD');
                    R.V := 'buf';
                    R.Kind := R.Kind::Buf;
                    R.Modify(true);
                end;
            4:
                begin
                    R.Get('OLD');
                    R.V := 'buf';
                    R.Kind := R.Kind::Buf;
                    R.Rename('REN');
                end;
        end;
    end;

    [Test]
    procedure S_Ins_TI_TPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; T.I x=NEW,buf,2 r=NEW,buf,2 ; t< x=NEW,buf,2 r=NEW,buf,2 ; t= x=NEW,buf,2 r=NEW,rch,3 ; t> x=NEW,xch,4 r=NEW,rch,3 ; tx x=NEW,xch,4 r=NEW,rch,3 ; T.I! x=NEW,xch,4 r=NEW,rch,3 ; E.I x=NEW,xch,4 r=NEW,rch,3 ; E.AI x=NEW,xch,4 r=NEW,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_TI_TPVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; T.I x=NEW,buf,2 r=NEW,buf,2 ; t< x=NEW,buf,2 r=NEW,buf,2 ; t= x=NEW,buf,2 r=NEW,rch,3 ; t> x=NEW,xch,4 r=NEW,rch,3 ; tx x=NEW,buf,2 r=NEW,rch,3 ; T.I! x=NEW,buf,2 r=NEW,rch,3 ; E.I x=NEW,buf,2 r=NEW,rch,3 ; E.AI x=NEW,buf,2 r=NEW,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_TI_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; T.I x=NEW,buf,2 r=NEW,buf,2 ; c< x=NEW,buf,2 r=NEW,buf,2 ; c= x=NEW,buf,2 r=NEW,rch,3 ; c> x=NEW,xch,4 r=NEW,rch,3 ; T.I! x=NEW,xch,4 r=NEW,rch,3 ; E.I x=NEW,xch,4 r=NEW,rch,3 ; E.AI x=NEW,xch,4 r=NEW,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_TI_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; T.I x=NEW,buf,2 r=NEW,buf,2 ; c< x=NEW,buf,2 r=NEW,buf,2 ; c= x=NEW,buf,2 r=NEW,rch,3 ; c> x=NEW,xch,4 r=NEW,rch,3 ; T.I! x=NEW,buf,2 r=NEW,rch,3 ; E.I x=NEW,buf,2 r=NEW,rch,3 ; E.AI x=NEW,buf,2 r=NEW,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_TI_EvVarRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; T.I x=NEW,buf,2 r=NEW,buf,2 ; r< x=NEW,buf,2 r=NEW,buf,2 ; s< x=NEW,buf,2 r=NEW,buf,2 ; r= x=NEW,buf,2 r=NEW,buf,2 ; r> x=NEW,buf,2 r=NEW,epl,7 ; T.I! x=NEW,buf,2 r=NEW,epl,7 ; E.I x=NEW,buf,2 r=NEW,epl,7 ; E.AI x=NEW,buf,2 r=NEW,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_TI_EvVarCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 8);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; T.I x=NEW,buf,2 r=NEW,buf,2 ; r< x=NEW,buf,2 r=NEW,buf,2 ; s< x=NEW,buf,2 r=NEW,buf,2 ; s= x=NEW,buf,2 r=NEW,sub,5 ; s> x=NEW,sxc,6 r=NEW,sub,5 ; r= x=NEW,sxc,6 r=NEW,sub,5 ; r> x=NEW,sxc,6 r=NEW,epl,7 ; T.I! x=NEW,sxc,6 r=NEW,epl,7 ; E.I x=NEW,sxc,6 r=NEW,epl,7 ; E.AI x=NEW,sxc,6 r=NEW,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_TI_EvValRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 9);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; T.I x=NEW,buf,2 r=NEW,buf,2 ; r< x=NEW,buf,2 r=NEW,buf,2 ; s< x=NEW,buf,2 r=NEW,buf,2 ; r= x=NEW,buf,2 r=NEW,buf,2 ; r> x=NEW,buf,2 r=NEW,epl,7 ; T.I! x=NEW,buf,2 r=NEW,epl,7 ; E.I x=NEW,buf,2 r=NEW,epl,7 ; E.AI x=NEW,buf,2 r=NEW,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_TI_EvValCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'T.I', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; T.I x=NEW,buf,2 r=NEW,buf,2 ; r< x=NEW,buf,2 r=NEW,buf,2 ; s< x=NEW,buf,2 r=NEW,buf,2 ; s= x=NEW,buf,2 r=NEW,sub,5 ; s> x=NEW,sxc,6 r=NEW,sub,5 ; r= x=NEW,buf,2 r=NEW,sub,5 ; r> x=NEW,buf,2 r=NEW,epl,7 ; T.I! x=NEW,buf,2 r=NEW,epl,7 ; E.I x=NEW,buf,2 r=NEW,epl,7 ; E.AI x=NEW,buf,2 r=NEW,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_EBI_TPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.BI', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; t< x=NEW,buf,2 r=NEW,buf,2 ; t= x=NEW,buf,2 r=NEW,rch,3 ; t> x=NEW,xch,4 r=NEW,rch,3 ; tx x=NEW,xch,4 r=NEW,rch,3 ; E.BI! x=NEW,xch,4 r=NEW,rch,3 ; T.I x=NEW,xch,4 r=NEW,rch,3 ; E.I x=NEW,xch,4 r=NEW,rch,3 ; E.AI x=NEW,xch,4 r=NEW,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_EBI_TPVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.BI', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; t< x=NEW,buf,2 r=NEW,buf,2 ; t= x=NEW,buf,2 r=NEW,rch,3 ; t> x=NEW,xch,4 r=NEW,rch,3 ; tx x=NEW,buf,2 r=NEW,rch,3 ; E.BI! x=NEW,buf,2 r=NEW,rch,3 ; T.I x=NEW,buf,2 r=NEW,rch,3 ; E.I x=NEW,buf,2 r=NEW,rch,3 ; E.AI x=NEW,buf,2 r=NEW,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_EBI_EPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.BI', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; e< x=NEW,buf,2 r=NEW,buf,2 ; e= x=NEW,buf,2 r=NEW,rch,3 ; e> x=NEW,xch,4 r=NEW,rch,3 ; ex x=NEW,xch,4 r=NEW,rch,3 ; E.BI! x=NEW,xch,4 r=NEW,rch,3 ; T.I x=NEW,xch,4 r=NEW,rch,3 ; E.I x=NEW,xch,4 r=NEW,rch,3 ; E.AI x=NEW,xch,4 r=NEW,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_EBI_EPVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.BI', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; e< x=NEW,buf,2 r=NEW,buf,2 ; e= x=NEW,buf,2 r=NEW,rch,3 ; e> x=NEW,xch,4 r=NEW,rch,3 ; ex x=NEW,buf,2 r=NEW,rch,3 ; E.BI! x=NEW,buf,2 r=NEW,rch,3 ; T.I x=NEW,buf,2 r=NEW,rch,3 ; E.I x=NEW,buf,2 r=NEW,rch,3 ; E.AI x=NEW,buf,2 r=NEW,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_EBI_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.BI', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; c< x=NEW,buf,2 r=NEW,buf,2 ; c= x=NEW,buf,2 r=NEW,rch,3 ; c> x=NEW,xch,4 r=NEW,rch,3 ; E.BI! x=NEW,xch,4 r=NEW,rch,3 ; T.I x=NEW,xch,4 r=NEW,rch,3 ; E.I x=NEW,xch,4 r=NEW,rch,3 ; E.AI x=NEW,xch,4 r=NEW,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_EBI_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.BI', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; c< x=NEW,buf,2 r=NEW,buf,2 ; c= x=NEW,buf,2 r=NEW,rch,3 ; c> x=NEW,xch,4 r=NEW,rch,3 ; E.BI! x=NEW,buf,2 r=NEW,rch,3 ; T.I x=NEW,buf,2 r=NEW,rch,3 ; E.I x=NEW,buf,2 r=NEW,rch,3 ; E.AI x=NEW,buf,2 r=NEW,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_EBI_EvVarRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.BI', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; r< x=NEW,buf,2 r=NEW,buf,2 ; s< x=NEW,buf,2 r=NEW,buf,2 ; r= x=NEW,buf,2 r=NEW,buf,2 ; r> x=NEW,buf,2 r=NEW,epl,7 ; E.BI! x=NEW,buf,2 r=NEW,epl,7 ; T.I x=NEW,buf,2 r=NEW,epl,7 ; E.I x=NEW,buf,2 r=NEW,epl,7 ; E.AI x=NEW,buf,2 r=NEW,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_EBI_EvVarCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.BI', 8);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; r< x=NEW,buf,2 r=NEW,buf,2 ; s< x=NEW,buf,2 r=NEW,buf,2 ; s= x=NEW,buf,2 r=NEW,sub,5 ; s> x=NEW,sxc,6 r=NEW,sub,5 ; r= x=NEW,sxc,6 r=NEW,sub,5 ; r> x=NEW,sxc,6 r=NEW,epl,7 ; E.BI! x=NEW,sxc,6 r=NEW,epl,7 ; T.I x=NEW,sxc,6 r=NEW,epl,7 ; E.I x=NEW,sxc,6 r=NEW,epl,7 ; E.AI x=NEW,sxc,6 r=NEW,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_EBI_EvValRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.BI', 9);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; r< x=NEW,buf,2 r=NEW,buf,2 ; s< x=NEW,buf,2 r=NEW,buf,2 ; r= x=NEW,buf,2 r=NEW,buf,2 ; r> x=NEW,buf,2 r=NEW,epl,7 ; E.BI! x=NEW,buf,2 r=NEW,epl,7 ; T.I x=NEW,buf,2 r=NEW,epl,7 ; E.I x=NEW,buf,2 r=NEW,epl,7 ; E.AI x=NEW,buf,2 r=NEW,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_EBI_EvValCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.BI', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; r< x=NEW,buf,2 r=NEW,buf,2 ; s< x=NEW,buf,2 r=NEW,buf,2 ; s= x=NEW,buf,2 r=NEW,sub,5 ; s> x=NEW,sxc,6 r=NEW,sub,5 ; r= x=NEW,buf,2 r=NEW,sub,5 ; r> x=NEW,buf,2 r=NEW,epl,7 ; E.BI! x=NEW,buf,2 r=NEW,epl,7 ; T.I x=NEW,buf,2 r=NEW,epl,7 ; E.I x=NEW,buf,2 r=NEW,epl,7 ; E.AI x=NEW,buf,2 r=NEW,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_EBI_ChVVRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.BI', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; h< x=NEW,buf,2 r=NEW,buf,2 ; r< x=NEW,buf,2 r=NEW,buf,2 ; s< x=NEW,buf,2 r=NEW,buf,2 ; r= x=NEW,buf,2 r=NEW,buf,2 ; r> x=NEW,buf,2 r=NEW,epl,7 ; h> x=NEW,buf,2 r=NEW,epl,7 ; hx x=NEW,buf,2 r=NEW,epl,7 ; E.BI! x=NEW,buf,2 r=NEW,epl,7 ; T.I x=NEW,buf,2 r=NEW,epl,7 ; E.I x=NEW,buf,2 r=NEW,epl,7 ; E.AI x=NEW,buf,2 r=NEW,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_EBI_ChVVCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.BI', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; h< x=NEW,buf,2 r=NEW,buf,2 ; r< x=NEW,buf,2 r=NEW,buf,2 ; s< x=NEW,buf,2 r=NEW,buf,2 ; s= x=NEW,buf,2 r=NEW,sub,5 ; s> x=NEW,sxc,6 r=NEW,sub,5 ; r= x=NEW,sxc,6 r=NEW,sub,5 ; r> x=NEW,sxc,6 r=NEW,epl,7 ; h> x=NEW,sxc,6 r=NEW,epl,7 ; hx x=NEW,sxc,6 r=NEW,epl,7 ; E.BI! x=NEW,sxc,6 r=NEW,epl,7 ; T.I x=NEW,sxc,6 r=NEW,epl,7 ; E.I x=NEW,sxc,6 r=NEW,epl,7 ; E.AI x=NEW,sxc,6 r=NEW,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_EBI_ChVLRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.BI', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; h< x=NEW,buf,2 r=NEW,buf,2 ; r< x=NEW,buf,2 r=NEW,buf,2 ; s< x=NEW,buf,2 r=NEW,buf,2 ; r= x=NEW,buf,2 r=NEW,buf,2 ; r> x=NEW,buf,2 r=NEW,epl,7 ; h> x=NEW,buf,2 r=NEW,epl,7 ; hx x=NEW,buf,2 r=NEW,epl,7 ; E.BI! x=NEW,buf,2 r=NEW,epl,7 ; T.I x=NEW,buf,2 r=NEW,epl,7 ; E.I x=NEW,buf,2 r=NEW,epl,7 ; E.AI x=NEW,buf,2 r=NEW,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_EBI_ChVLCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.BI', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; h< x=NEW,buf,2 r=NEW,buf,2 ; r< x=NEW,buf,2 r=NEW,buf,2 ; s< x=NEW,buf,2 r=NEW,buf,2 ; s= x=NEW,buf,2 r=NEW,sub,5 ; s> x=NEW,sxc,6 r=NEW,sub,5 ; r= x=NEW,buf,2 r=NEW,sub,5 ; r> x=NEW,buf,2 r=NEW,epl,7 ; h> x=NEW,buf,2 r=NEW,epl,7 ; hx x=NEW,buf,2 r=NEW,epl,7 ; E.BI! x=NEW,buf,2 r=NEW,epl,7 ; T.I x=NEW,buf,2 r=NEW,epl,7 ; E.I x=NEW,buf,2 r=NEW,epl,7 ; E.AI x=NEW,buf,2 r=NEW,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_EBI_ChLVRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.BI', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; h< x=NEW,buf,2 r=NEW,buf,2 ; r< x=NEW,buf,2 r=NEW,buf,2 ; s< x=NEW,buf,2 r=NEW,buf,2 ; r= x=NEW,buf,2 r=NEW,buf,2 ; r> x=NEW,buf,2 r=NEW,epl,7 ; h> x=NEW,buf,2 r=NEW,epl,7 ; hx x=NEW,buf,2 r=NEW,epl,7 ; E.BI! x=NEW,buf,2 r=NEW,epl,7 ; T.I x=NEW,buf,2 r=NEW,epl,7 ; E.I x=NEW,buf,2 r=NEW,epl,7 ; E.AI x=NEW,buf,2 r=NEW,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_EBI_ChLVCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.BI', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; h< x=NEW,buf,2 r=NEW,buf,2 ; r< x=NEW,buf,2 r=NEW,buf,2 ; s< x=NEW,buf,2 r=NEW,buf,2 ; s= x=NEW,buf,2 r=NEW,sub,5 ; s> x=NEW,sxc,6 r=NEW,sub,5 ; r= x=NEW,sxc,6 r=NEW,sub,5 ; r> x=NEW,sxc,6 r=NEW,epl,7 ; h> x=NEW,sxc,6 r=NEW,epl,7 ; hx x=NEW,buf,2 r=NEW,epl,7 ; E.BI! x=NEW,buf,2 r=NEW,epl,7 ; T.I x=NEW,buf,2 r=NEW,epl,7 ; E.I x=NEW,buf,2 r=NEW,epl,7 ; E.AI x=NEW,buf,2 r=NEW,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_EBI_ChLLRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.BI', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; h< x=NEW,buf,2 r=NEW,buf,2 ; r< x=NEW,buf,2 r=NEW,buf,2 ; s< x=NEW,buf,2 r=NEW,buf,2 ; r= x=NEW,buf,2 r=NEW,buf,2 ; r> x=NEW,buf,2 r=NEW,epl,7 ; h> x=NEW,buf,2 r=NEW,epl,7 ; hx x=NEW,buf,2 r=NEW,epl,7 ; E.BI! x=NEW,buf,2 r=NEW,epl,7 ; T.I x=NEW,buf,2 r=NEW,epl,7 ; E.I x=NEW,buf,2 r=NEW,epl,7 ; E.AI x=NEW,buf,2 r=NEW,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_EBI_ChLLCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.BI', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; h< x=NEW,buf,2 r=NEW,buf,2 ; r< x=NEW,buf,2 r=NEW,buf,2 ; s< x=NEW,buf,2 r=NEW,buf,2 ; s= x=NEW,buf,2 r=NEW,sub,5 ; s> x=NEW,sxc,6 r=NEW,sub,5 ; r= x=NEW,buf,2 r=NEW,sub,5 ; r> x=NEW,buf,2 r=NEW,epl,7 ; h> x=NEW,buf,2 r=NEW,epl,7 ; hx x=NEW,buf,2 r=NEW,epl,7 ; E.BI! x=NEW,buf,2 r=NEW,epl,7 ; T.I x=NEW,buf,2 r=NEW,epl,7 ; E.I x=NEW,buf,2 r=NEW,epl,7 ; E.AI x=NEW,buf,2 r=NEW,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_EI_TPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.I', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; T.I x=NEW,buf,2 r=NEW,buf,2 ; E.I x=NEW,buf,2 r=NEW,buf,2 ; t< x=NEW,buf,2 r=NEW,buf,2 ; t= x=NEW,buf,2 r=NEW,rch,3 ; t> x=NEW,xch,4 r=NEW,rch,3 ; tx x=NEW,xch,4 r=NEW,rch,3 ; E.I! x=NEW,xch,4 r=NEW,rch,3 ; E.AI x=NEW,xch,4 r=NEW,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_EI_TPVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.I', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; T.I x=NEW,buf,2 r=NEW,buf,2 ; E.I x=NEW,buf,2 r=NEW,buf,2 ; t< x=NEW,buf,2 r=NEW,buf,2 ; t= x=NEW,buf,2 r=NEW,rch,3 ; t> x=NEW,xch,4 r=NEW,rch,3 ; tx x=NEW,buf,2 r=NEW,rch,3 ; E.I! x=NEW,buf,2 r=NEW,rch,3 ; E.AI x=NEW,buf,2 r=NEW,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_EI_EPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.I', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; T.I x=NEW,buf,2 r=NEW,buf,2 ; E.I x=NEW,buf,2 r=NEW,buf,2 ; e< x=NEW,buf,2 r=NEW,buf,2 ; e= x=NEW,buf,2 r=NEW,rch,3 ; e> x=NEW,xch,4 r=NEW,rch,3 ; ex x=NEW,xch,4 r=NEW,rch,3 ; E.I! x=NEW,xch,4 r=NEW,rch,3 ; E.AI x=NEW,xch,4 r=NEW,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_EI_EPVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.I', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; T.I x=NEW,buf,2 r=NEW,buf,2 ; E.I x=NEW,buf,2 r=NEW,buf,2 ; e< x=NEW,buf,2 r=NEW,buf,2 ; e= x=NEW,buf,2 r=NEW,rch,3 ; e> x=NEW,xch,4 r=NEW,rch,3 ; ex x=NEW,buf,2 r=NEW,rch,3 ; E.I! x=NEW,buf,2 r=NEW,rch,3 ; E.AI x=NEW,buf,2 r=NEW,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_EI_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.I', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; T.I x=NEW,buf,2 r=NEW,buf,2 ; E.I x=NEW,buf,2 r=NEW,buf,2 ; c< x=NEW,buf,2 r=NEW,buf,2 ; c= x=NEW,buf,2 r=NEW,rch,3 ; c> x=NEW,xch,4 r=NEW,rch,3 ; E.I! x=NEW,xch,4 r=NEW,rch,3 ; E.AI x=NEW,xch,4 r=NEW,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_EI_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.I', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; T.I x=NEW,buf,2 r=NEW,buf,2 ; E.I x=NEW,buf,2 r=NEW,buf,2 ; c< x=NEW,buf,2 r=NEW,buf,2 ; c= x=NEW,buf,2 r=NEW,rch,3 ; c> x=NEW,xch,4 r=NEW,rch,3 ; E.I! x=NEW,buf,2 r=NEW,rch,3 ; E.AI x=NEW,buf,2 r=NEW,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_EI_EvVarRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.I', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; T.I x=NEW,buf,2 r=NEW,buf,2 ; E.I x=NEW,buf,2 r=NEW,buf,2 ; r< x=NEW,buf,2 r=NEW,buf,2 ; s< x=NEW,buf,2 r=NEW,buf,2 ; r= x=NEW,buf,2 r=NEW,buf,2 ; r> x=NEW,buf,2 r=NEW,epl,7 ; E.I! x=NEW,buf,2 r=NEW,epl,7 ; E.AI x=NEW,buf,2 r=NEW,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_EI_EvVarCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.I', 8);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; T.I x=NEW,buf,2 r=NEW,buf,2 ; E.I x=NEW,buf,2 r=NEW,buf,2 ; r< x=NEW,buf,2 r=NEW,buf,2 ; s< x=NEW,buf,2 r=NEW,buf,2 ; s= x=NEW,buf,2 r=NEW,sub,5 ; s> x=NEW,sxc,6 r=NEW,sub,5 ; r= x=NEW,sxc,6 r=NEW,sub,5 ; r> x=NEW,sxc,6 r=NEW,epl,7 ; E.I! x=NEW,sxc,6 r=NEW,epl,7 ; E.AI x=NEW,sxc,6 r=NEW,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_EI_EvValRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.I', 9);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; T.I x=NEW,buf,2 r=NEW,buf,2 ; E.I x=NEW,buf,2 r=NEW,buf,2 ; r< x=NEW,buf,2 r=NEW,buf,2 ; s< x=NEW,buf,2 r=NEW,buf,2 ; r= x=NEW,buf,2 r=NEW,buf,2 ; r> x=NEW,buf,2 r=NEW,epl,7 ; E.I! x=NEW,buf,2 r=NEW,epl,7 ; E.AI x=NEW,buf,2 r=NEW,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_EI_EvValCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.I', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; T.I x=NEW,buf,2 r=NEW,buf,2 ; E.I x=NEW,buf,2 r=NEW,buf,2 ; r< x=NEW,buf,2 r=NEW,buf,2 ; s< x=NEW,buf,2 r=NEW,buf,2 ; s= x=NEW,buf,2 r=NEW,sub,5 ; s> x=NEW,sxc,6 r=NEW,sub,5 ; r= x=NEW,buf,2 r=NEW,sub,5 ; r> x=NEW,buf,2 r=NEW,epl,7 ; E.I! x=NEW,buf,2 r=NEW,epl,7 ; E.AI x=NEW,buf,2 r=NEW,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_EI_ChVVRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.I', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; T.I x=NEW,buf,2 r=NEW,buf,2 ; E.I x=NEW,buf,2 r=NEW,buf,2 ; h< x=NEW,buf,2 r=NEW,buf,2 ; r< x=NEW,buf,2 r=NEW,buf,2 ; s< x=NEW,buf,2 r=NEW,buf,2 ; r= x=NEW,buf,2 r=NEW,buf,2 ; r> x=NEW,buf,2 r=NEW,epl,7 ; h> x=NEW,buf,2 r=NEW,epl,7 ; hx x=NEW,buf,2 r=NEW,epl,7 ; E.I! x=NEW,buf,2 r=NEW,epl,7 ; E.AI x=NEW,buf,2 r=NEW,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_EI_ChVVCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.I', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; T.I x=NEW,buf,2 r=NEW,buf,2 ; E.I x=NEW,buf,2 r=NEW,buf,2 ; h< x=NEW,buf,2 r=NEW,buf,2 ; r< x=NEW,buf,2 r=NEW,buf,2 ; s< x=NEW,buf,2 r=NEW,buf,2 ; s= x=NEW,buf,2 r=NEW,sub,5 ; s> x=NEW,sxc,6 r=NEW,sub,5 ; r= x=NEW,sxc,6 r=NEW,sub,5 ; r> x=NEW,sxc,6 r=NEW,epl,7 ; h> x=NEW,sxc,6 r=NEW,epl,7 ; hx x=NEW,sxc,6 r=NEW,epl,7 ; E.I! x=NEW,sxc,6 r=NEW,epl,7 ; E.AI x=NEW,sxc,6 r=NEW,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_EI_ChVLRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.I', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; T.I x=NEW,buf,2 r=NEW,buf,2 ; E.I x=NEW,buf,2 r=NEW,buf,2 ; h< x=NEW,buf,2 r=NEW,buf,2 ; r< x=NEW,buf,2 r=NEW,buf,2 ; s< x=NEW,buf,2 r=NEW,buf,2 ; r= x=NEW,buf,2 r=NEW,buf,2 ; r> x=NEW,buf,2 r=NEW,epl,7 ; h> x=NEW,buf,2 r=NEW,epl,7 ; hx x=NEW,buf,2 r=NEW,epl,7 ; E.I! x=NEW,buf,2 r=NEW,epl,7 ; E.AI x=NEW,buf,2 r=NEW,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_EI_ChVLCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.I', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; T.I x=NEW,buf,2 r=NEW,buf,2 ; E.I x=NEW,buf,2 r=NEW,buf,2 ; h< x=NEW,buf,2 r=NEW,buf,2 ; r< x=NEW,buf,2 r=NEW,buf,2 ; s< x=NEW,buf,2 r=NEW,buf,2 ; s= x=NEW,buf,2 r=NEW,sub,5 ; s> x=NEW,sxc,6 r=NEW,sub,5 ; r= x=NEW,buf,2 r=NEW,sub,5 ; r> x=NEW,buf,2 r=NEW,epl,7 ; h> x=NEW,buf,2 r=NEW,epl,7 ; hx x=NEW,buf,2 r=NEW,epl,7 ; E.I! x=NEW,buf,2 r=NEW,epl,7 ; E.AI x=NEW,buf,2 r=NEW,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_EI_ChLVRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.I', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; T.I x=NEW,buf,2 r=NEW,buf,2 ; E.I x=NEW,buf,2 r=NEW,buf,2 ; h< x=NEW,buf,2 r=NEW,buf,2 ; r< x=NEW,buf,2 r=NEW,buf,2 ; s< x=NEW,buf,2 r=NEW,buf,2 ; r= x=NEW,buf,2 r=NEW,buf,2 ; r> x=NEW,buf,2 r=NEW,epl,7 ; h> x=NEW,buf,2 r=NEW,epl,7 ; hx x=NEW,buf,2 r=NEW,epl,7 ; E.I! x=NEW,buf,2 r=NEW,epl,7 ; E.AI x=NEW,buf,2 r=NEW,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_EI_ChLVCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.I', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; T.I x=NEW,buf,2 r=NEW,buf,2 ; E.I x=NEW,buf,2 r=NEW,buf,2 ; h< x=NEW,buf,2 r=NEW,buf,2 ; r< x=NEW,buf,2 r=NEW,buf,2 ; s< x=NEW,buf,2 r=NEW,buf,2 ; s= x=NEW,buf,2 r=NEW,sub,5 ; s> x=NEW,sxc,6 r=NEW,sub,5 ; r= x=NEW,sxc,6 r=NEW,sub,5 ; r> x=NEW,sxc,6 r=NEW,epl,7 ; h> x=NEW,sxc,6 r=NEW,epl,7 ; hx x=NEW,buf,2 r=NEW,epl,7 ; E.I! x=NEW,buf,2 r=NEW,epl,7 ; E.AI x=NEW,buf,2 r=NEW,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_EI_ChLLRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.I', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; T.I x=NEW,buf,2 r=NEW,buf,2 ; E.I x=NEW,buf,2 r=NEW,buf,2 ; h< x=NEW,buf,2 r=NEW,buf,2 ; r< x=NEW,buf,2 r=NEW,buf,2 ; s< x=NEW,buf,2 r=NEW,buf,2 ; r= x=NEW,buf,2 r=NEW,buf,2 ; r> x=NEW,buf,2 r=NEW,epl,7 ; h> x=NEW,buf,2 r=NEW,epl,7 ; hx x=NEW,buf,2 r=NEW,epl,7 ; E.I! x=NEW,buf,2 r=NEW,epl,7 ; E.AI x=NEW,buf,2 r=NEW,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_EI_ChLLCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.I', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; T.I x=NEW,buf,2 r=NEW,buf,2 ; E.I x=NEW,buf,2 r=NEW,buf,2 ; h< x=NEW,buf,2 r=NEW,buf,2 ; r< x=NEW,buf,2 r=NEW,buf,2 ; s< x=NEW,buf,2 r=NEW,buf,2 ; s= x=NEW,buf,2 r=NEW,sub,5 ; s> x=NEW,sxc,6 r=NEW,sub,5 ; r= x=NEW,buf,2 r=NEW,sub,5 ; r> x=NEW,buf,2 r=NEW,epl,7 ; h> x=NEW,buf,2 r=NEW,epl,7 ; hx x=NEW,buf,2 r=NEW,epl,7 ; E.I! x=NEW,buf,2 r=NEW,epl,7 ; E.AI x=NEW,buf,2 r=NEW,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_EAI_TPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.AI', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; T.I x=NEW,buf,2 r=NEW,buf,2 ; E.I x=NEW,buf,2 r=NEW,buf,2 ; E.AI x=NEW,buf,2 r=NEW,buf,2 ; t< x=NEW,buf,2 r=NEW,buf,2 ; t= x=NEW,buf,2 r=NEW,rch,3 ; t> x=NEW,xch,4 r=NEW,rch,3 ; tx x=NEW,xch,4 r=NEW,rch,3 ; E.AI! x=NEW,xch,4 r=NEW,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_EAI_TPVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.AI', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; T.I x=NEW,buf,2 r=NEW,buf,2 ; E.I x=NEW,buf,2 r=NEW,buf,2 ; E.AI x=NEW,buf,2 r=NEW,buf,2 ; t< x=NEW,buf,2 r=NEW,buf,2 ; t= x=NEW,buf,2 r=NEW,rch,3 ; t> x=NEW,xch,4 r=NEW,rch,3 ; tx x=NEW,buf,2 r=NEW,rch,3 ; E.AI! x=NEW,buf,2 r=NEW,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_EAI_EPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.AI', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; T.I x=NEW,buf,2 r=NEW,buf,2 ; E.I x=NEW,buf,2 r=NEW,buf,2 ; E.AI x=NEW,buf,2 r=NEW,buf,2 ; e< x=NEW,buf,2 r=NEW,buf,2 ; e= x=NEW,buf,2 r=NEW,rch,3 ; e> x=NEW,xch,4 r=NEW,rch,3 ; ex x=NEW,xch,4 r=NEW,rch,3 ; E.AI! x=NEW,xch,4 r=NEW,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_EAI_EPVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.AI', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; T.I x=NEW,buf,2 r=NEW,buf,2 ; E.I x=NEW,buf,2 r=NEW,buf,2 ; E.AI x=NEW,buf,2 r=NEW,buf,2 ; e< x=NEW,buf,2 r=NEW,buf,2 ; e= x=NEW,buf,2 r=NEW,rch,3 ; e> x=NEW,xch,4 r=NEW,rch,3 ; ex x=NEW,buf,2 r=NEW,rch,3 ; E.AI! x=NEW,buf,2 r=NEW,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_EAI_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.AI', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; T.I x=NEW,buf,2 r=NEW,buf,2 ; E.I x=NEW,buf,2 r=NEW,buf,2 ; E.AI x=NEW,buf,2 r=NEW,buf,2 ; c< x=NEW,buf,2 r=NEW,buf,2 ; c= x=NEW,buf,2 r=NEW,rch,3 ; c> x=NEW,xch,4 r=NEW,rch,3 ; E.AI! x=NEW,xch,4 r=NEW,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_EAI_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.AI', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; T.I x=NEW,buf,2 r=NEW,buf,2 ; E.I x=NEW,buf,2 r=NEW,buf,2 ; E.AI x=NEW,buf,2 r=NEW,buf,2 ; c< x=NEW,buf,2 r=NEW,buf,2 ; c= x=NEW,buf,2 r=NEW,rch,3 ; c> x=NEW,xch,4 r=NEW,rch,3 ; E.AI! x=NEW,buf,2 r=NEW,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_EAI_EvVarRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.AI', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; T.I x=NEW,buf,2 r=NEW,buf,2 ; E.I x=NEW,buf,2 r=NEW,buf,2 ; E.AI x=NEW,buf,2 r=NEW,buf,2 ; r< x=NEW,buf,2 r=NEW,buf,2 ; s< x=NEW,buf,2 r=NEW,buf,2 ; r= x=NEW,buf,2 r=NEW,buf,2 ; r> x=NEW,buf,2 r=NEW,epl,7 ; E.AI! x=NEW,buf,2 r=NEW,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_EAI_EvVarCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.AI', 8);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; T.I x=NEW,buf,2 r=NEW,buf,2 ; E.I x=NEW,buf,2 r=NEW,buf,2 ; E.AI x=NEW,buf,2 r=NEW,buf,2 ; r< x=NEW,buf,2 r=NEW,buf,2 ; s< x=NEW,buf,2 r=NEW,buf,2 ; s= x=NEW,buf,2 r=NEW,sub,5 ; s> x=NEW,sxc,6 r=NEW,sub,5 ; r= x=NEW,sxc,6 r=NEW,sub,5 ; r> x=NEW,sxc,6 r=NEW,epl,7 ; E.AI! x=NEW,sxc,6 r=NEW,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_EAI_EvValRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.AI', 9);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; T.I x=NEW,buf,2 r=NEW,buf,2 ; E.I x=NEW,buf,2 r=NEW,buf,2 ; E.AI x=NEW,buf,2 r=NEW,buf,2 ; r< x=NEW,buf,2 r=NEW,buf,2 ; s< x=NEW,buf,2 r=NEW,buf,2 ; r= x=NEW,buf,2 r=NEW,buf,2 ; r> x=NEW,buf,2 r=NEW,epl,7 ; E.AI! x=NEW,buf,2 r=NEW,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_EAI_EvValCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.AI', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; T.I x=NEW,buf,2 r=NEW,buf,2 ; E.I x=NEW,buf,2 r=NEW,buf,2 ; E.AI x=NEW,buf,2 r=NEW,buf,2 ; r< x=NEW,buf,2 r=NEW,buf,2 ; s< x=NEW,buf,2 r=NEW,buf,2 ; s= x=NEW,buf,2 r=NEW,sub,5 ; s> x=NEW,sxc,6 r=NEW,sub,5 ; r= x=NEW,buf,2 r=NEW,sub,5 ; r> x=NEW,buf,2 r=NEW,epl,7 ; E.AI! x=NEW,buf,2 r=NEW,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_EAI_ChVVRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.AI', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; T.I x=NEW,buf,2 r=NEW,buf,2 ; E.I x=NEW,buf,2 r=NEW,buf,2 ; E.AI x=NEW,buf,2 r=NEW,buf,2 ; h< x=NEW,buf,2 r=NEW,buf,2 ; r< x=NEW,buf,2 r=NEW,buf,2 ; s< x=NEW,buf,2 r=NEW,buf,2 ; r= x=NEW,buf,2 r=NEW,buf,2 ; r> x=NEW,buf,2 r=NEW,epl,7 ; h> x=NEW,buf,2 r=NEW,epl,7 ; hx x=NEW,buf,2 r=NEW,epl,7 ; E.AI! x=NEW,buf,2 r=NEW,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_EAI_ChVVCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.AI', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; T.I x=NEW,buf,2 r=NEW,buf,2 ; E.I x=NEW,buf,2 r=NEW,buf,2 ; E.AI x=NEW,buf,2 r=NEW,buf,2 ; h< x=NEW,buf,2 r=NEW,buf,2 ; r< x=NEW,buf,2 r=NEW,buf,2 ; s< x=NEW,buf,2 r=NEW,buf,2 ; s= x=NEW,buf,2 r=NEW,sub,5 ; s> x=NEW,sxc,6 r=NEW,sub,5 ; r= x=NEW,sxc,6 r=NEW,sub,5 ; r> x=NEW,sxc,6 r=NEW,epl,7 ; h> x=NEW,sxc,6 r=NEW,epl,7 ; hx x=NEW,sxc,6 r=NEW,epl,7 ; E.AI! x=NEW,sxc,6 r=NEW,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_EAI_ChVLRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.AI', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; T.I x=NEW,buf,2 r=NEW,buf,2 ; E.I x=NEW,buf,2 r=NEW,buf,2 ; E.AI x=NEW,buf,2 r=NEW,buf,2 ; h< x=NEW,buf,2 r=NEW,buf,2 ; r< x=NEW,buf,2 r=NEW,buf,2 ; s< x=NEW,buf,2 r=NEW,buf,2 ; r= x=NEW,buf,2 r=NEW,buf,2 ; r> x=NEW,buf,2 r=NEW,epl,7 ; h> x=NEW,buf,2 r=NEW,epl,7 ; hx x=NEW,buf,2 r=NEW,epl,7 ; E.AI! x=NEW,buf,2 r=NEW,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_EAI_ChVLCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.AI', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; T.I x=NEW,buf,2 r=NEW,buf,2 ; E.I x=NEW,buf,2 r=NEW,buf,2 ; E.AI x=NEW,buf,2 r=NEW,buf,2 ; h< x=NEW,buf,2 r=NEW,buf,2 ; r< x=NEW,buf,2 r=NEW,buf,2 ; s< x=NEW,buf,2 r=NEW,buf,2 ; s= x=NEW,buf,2 r=NEW,sub,5 ; s> x=NEW,sxc,6 r=NEW,sub,5 ; r= x=NEW,buf,2 r=NEW,sub,5 ; r> x=NEW,buf,2 r=NEW,epl,7 ; h> x=NEW,buf,2 r=NEW,epl,7 ; hx x=NEW,buf,2 r=NEW,epl,7 ; E.AI! x=NEW,buf,2 r=NEW,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_EAI_ChLVRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.AI', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; T.I x=NEW,buf,2 r=NEW,buf,2 ; E.I x=NEW,buf,2 r=NEW,buf,2 ; E.AI x=NEW,buf,2 r=NEW,buf,2 ; h< x=NEW,buf,2 r=NEW,buf,2 ; r< x=NEW,buf,2 r=NEW,buf,2 ; s< x=NEW,buf,2 r=NEW,buf,2 ; r= x=NEW,buf,2 r=NEW,buf,2 ; r> x=NEW,buf,2 r=NEW,epl,7 ; h> x=NEW,buf,2 r=NEW,epl,7 ; hx x=NEW,buf,2 r=NEW,epl,7 ; E.AI! x=NEW,buf,2 r=NEW,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_EAI_ChLVCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.AI', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; T.I x=NEW,buf,2 r=NEW,buf,2 ; E.I x=NEW,buf,2 r=NEW,buf,2 ; E.AI x=NEW,buf,2 r=NEW,buf,2 ; h< x=NEW,buf,2 r=NEW,buf,2 ; r< x=NEW,buf,2 r=NEW,buf,2 ; s< x=NEW,buf,2 r=NEW,buf,2 ; s= x=NEW,buf,2 r=NEW,sub,5 ; s> x=NEW,sxc,6 r=NEW,sub,5 ; r= x=NEW,sxc,6 r=NEW,sub,5 ; r> x=NEW,sxc,6 r=NEW,epl,7 ; h> x=NEW,sxc,6 r=NEW,epl,7 ; hx x=NEW,buf,2 r=NEW,epl,7 ; E.AI! x=NEW,buf,2 r=NEW,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_EAI_ChLLRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.AI', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; T.I x=NEW,buf,2 r=NEW,buf,2 ; E.I x=NEW,buf,2 r=NEW,buf,2 ; E.AI x=NEW,buf,2 r=NEW,buf,2 ; h< x=NEW,buf,2 r=NEW,buf,2 ; r< x=NEW,buf,2 r=NEW,buf,2 ; s< x=NEW,buf,2 r=NEW,buf,2 ; r= x=NEW,buf,2 r=NEW,buf,2 ; r> x=NEW,buf,2 r=NEW,epl,7 ; h> x=NEW,buf,2 r=NEW,epl,7 ; hx x=NEW,buf,2 r=NEW,epl,7 ; E.AI! x=NEW,buf,2 r=NEW,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ins_EAI_ChLLCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(1, 'E.AI', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf,2 r=NEW,buf,2 ; T.I x=NEW,buf,2 r=NEW,buf,2 ; E.I x=NEW,buf,2 r=NEW,buf,2 ; E.AI x=NEW,buf,2 r=NEW,buf,2 ; h< x=NEW,buf,2 r=NEW,buf,2 ; r< x=NEW,buf,2 r=NEW,buf,2 ; s< x=NEW,buf,2 r=NEW,buf,2 ; s= x=NEW,buf,2 r=NEW,sub,5 ; s> x=NEW,sxc,6 r=NEW,sub,5 ; r= x=NEW,buf,2 r=NEW,sub,5 ; r> x=NEW,buf,2 r=NEW,epl,7 ; h> x=NEW,buf,2 r=NEW,epl,7 ; hx x=NEW,buf,2 r=NEW,epl,7 ; E.AI! x=NEW,buf,2 r=NEW,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_TD_TPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; T.D x=OLD,buf,2 r=OLD,buf,2 ; t< x=OLD,buf,2 r=OLD,buf,2 ; t= x=OLD,buf,2 r=OLD,rch,3 ; t> x=OLD,xch,4 r=OLD,rch,3 ; tx x=OLD,xch,4 r=OLD,rch,3 ; T.D! x=OLD,xch,4 r=OLD,rch,3 ; E.D x=OLD,xch,4 r=OLD,rch,3 ; E.AD x=OLD,xch,4 r=OLD,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_TD_TPVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; T.D x=OLD,buf,2 r=OLD,buf,2 ; t< x=OLD,buf,2 r=OLD,buf,2 ; t= x=OLD,buf,2 r=OLD,rch,3 ; t> x=OLD,xch,4 r=OLD,rch,3 ; tx x=OLD,buf,2 r=OLD,rch,3 ; T.D! x=OLD,buf,2 r=OLD,rch,3 ; E.D x=OLD,buf,2 r=OLD,rch,3 ; E.AD x=OLD,buf,2 r=OLD,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_TD_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; T.D x=OLD,buf,2 r=OLD,buf,2 ; c< x=OLD,buf,2 r=OLD,buf,2 ; c= x=OLD,buf,2 r=OLD,rch,3 ; c> x=OLD,xch,4 r=OLD,rch,3 ; T.D! x=OLD,xch,4 r=OLD,rch,3 ; E.D x=OLD,xch,4 r=OLD,rch,3 ; E.AD x=OLD,xch,4 r=OLD,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_TD_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; T.D x=OLD,buf,2 r=OLD,buf,2 ; c< x=OLD,buf,2 r=OLD,buf,2 ; c= x=OLD,buf,2 r=OLD,rch,3 ; c> x=OLD,xch,4 r=OLD,rch,3 ; T.D! x=OLD,buf,2 r=OLD,rch,3 ; E.D x=OLD,buf,2 r=OLD,rch,3 ; E.AD x=OLD,buf,2 r=OLD,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_TD_EvVarRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; T.D x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; r= x=OLD,buf,2 r=OLD,buf,2 ; r> x=OLD,buf,2 r=OLD,epl,7 ; T.D! x=OLD,buf,2 r=OLD,epl,7 ; E.D x=OLD,buf,2 r=OLD,epl,7 ; E.AD x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_TD_EvVarCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 8);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; T.D x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; s= x=OLD,buf,2 r=OLD,sub,5 ; s> x=OLD,sxc,6 r=OLD,sub,5 ; r= x=OLD,sxc,6 r=OLD,sub,5 ; r> x=OLD,sxc,6 r=OLD,epl,7 ; T.D! x=OLD,sxc,6 r=OLD,epl,7 ; E.D x=OLD,sxc,6 r=OLD,epl,7 ; E.AD x=OLD,sxc,6 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_TD_EvValRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 9);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; T.D x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; r= x=OLD,buf,2 r=OLD,buf,2 ; r> x=OLD,buf,2 r=OLD,epl,7 ; T.D! x=OLD,buf,2 r=OLD,epl,7 ; E.D x=OLD,buf,2 r=OLD,epl,7 ; E.AD x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_TD_EvValCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'T.D', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; T.D x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; s= x=OLD,buf,2 r=OLD,sub,5 ; s> x=OLD,sxc,6 r=OLD,sub,5 ; r= x=OLD,buf,2 r=OLD,sub,5 ; r> x=OLD,buf,2 r=OLD,epl,7 ; T.D! x=OLD,buf,2 r=OLD,epl,7 ; E.D x=OLD,buf,2 r=OLD,epl,7 ; E.AD x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_EBD_TPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.BD', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; t< x=OLD,buf,2 r=OLD,buf,2 ; t= x=OLD,buf,2 r=OLD,rch,3 ; t> x=OLD,xch,4 r=OLD,rch,3 ; tx x=OLD,xch,4 r=OLD,rch,3 ; E.BD! x=OLD,xch,4 r=OLD,rch,3 ; T.D x=OLD,xch,4 r=OLD,rch,3 ; E.D x=OLD,xch,4 r=OLD,rch,3 ; E.AD x=OLD,xch,4 r=OLD,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_EBD_TPVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.BD', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; t< x=OLD,buf,2 r=OLD,buf,2 ; t= x=OLD,buf,2 r=OLD,rch,3 ; t> x=OLD,xch,4 r=OLD,rch,3 ; tx x=OLD,buf,2 r=OLD,rch,3 ; E.BD! x=OLD,buf,2 r=OLD,rch,3 ; T.D x=OLD,buf,2 r=OLD,rch,3 ; E.D x=OLD,buf,2 r=OLD,rch,3 ; E.AD x=OLD,buf,2 r=OLD,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_EBD_EPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.BD', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; e< x=OLD,buf,2 r=OLD,buf,2 ; e= x=OLD,buf,2 r=OLD,rch,3 ; e> x=OLD,xch,4 r=OLD,rch,3 ; ex x=OLD,xch,4 r=OLD,rch,3 ; E.BD! x=OLD,xch,4 r=OLD,rch,3 ; T.D x=OLD,xch,4 r=OLD,rch,3 ; E.D x=OLD,xch,4 r=OLD,rch,3 ; E.AD x=OLD,xch,4 r=OLD,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_EBD_EPVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.BD', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; e< x=OLD,buf,2 r=OLD,buf,2 ; e= x=OLD,buf,2 r=OLD,rch,3 ; e> x=OLD,xch,4 r=OLD,rch,3 ; ex x=OLD,buf,2 r=OLD,rch,3 ; E.BD! x=OLD,buf,2 r=OLD,rch,3 ; T.D x=OLD,buf,2 r=OLD,rch,3 ; E.D x=OLD,buf,2 r=OLD,rch,3 ; E.AD x=OLD,buf,2 r=OLD,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_EBD_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.BD', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; c< x=OLD,buf,2 r=OLD,buf,2 ; c= x=OLD,buf,2 r=OLD,rch,3 ; c> x=OLD,xch,4 r=OLD,rch,3 ; E.BD! x=OLD,xch,4 r=OLD,rch,3 ; T.D x=OLD,xch,4 r=OLD,rch,3 ; E.D x=OLD,xch,4 r=OLD,rch,3 ; E.AD x=OLD,xch,4 r=OLD,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_EBD_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.BD', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; c< x=OLD,buf,2 r=OLD,buf,2 ; c= x=OLD,buf,2 r=OLD,rch,3 ; c> x=OLD,xch,4 r=OLD,rch,3 ; E.BD! x=OLD,buf,2 r=OLD,rch,3 ; T.D x=OLD,buf,2 r=OLD,rch,3 ; E.D x=OLD,buf,2 r=OLD,rch,3 ; E.AD x=OLD,buf,2 r=OLD,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_EBD_EvVarRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.BD', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; r= x=OLD,buf,2 r=OLD,buf,2 ; r> x=OLD,buf,2 r=OLD,epl,7 ; E.BD! x=OLD,buf,2 r=OLD,epl,7 ; T.D x=OLD,buf,2 r=OLD,epl,7 ; E.D x=OLD,buf,2 r=OLD,epl,7 ; E.AD x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_EBD_EvVarCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.BD', 8);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; s= x=OLD,buf,2 r=OLD,sub,5 ; s> x=OLD,sxc,6 r=OLD,sub,5 ; r= x=OLD,sxc,6 r=OLD,sub,5 ; r> x=OLD,sxc,6 r=OLD,epl,7 ; E.BD! x=OLD,sxc,6 r=OLD,epl,7 ; T.D x=OLD,sxc,6 r=OLD,epl,7 ; E.D x=OLD,sxc,6 r=OLD,epl,7 ; E.AD x=OLD,sxc,6 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_EBD_EvValRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.BD', 9);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; r= x=OLD,buf,2 r=OLD,buf,2 ; r> x=OLD,buf,2 r=OLD,epl,7 ; E.BD! x=OLD,buf,2 r=OLD,epl,7 ; T.D x=OLD,buf,2 r=OLD,epl,7 ; E.D x=OLD,buf,2 r=OLD,epl,7 ; E.AD x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_EBD_EvValCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.BD', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; s= x=OLD,buf,2 r=OLD,sub,5 ; s> x=OLD,sxc,6 r=OLD,sub,5 ; r= x=OLD,buf,2 r=OLD,sub,5 ; r> x=OLD,buf,2 r=OLD,epl,7 ; E.BD! x=OLD,buf,2 r=OLD,epl,7 ; T.D x=OLD,buf,2 r=OLD,epl,7 ; E.D x=OLD,buf,2 r=OLD,epl,7 ; E.AD x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_EBD_ChVVRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.BD', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; h< x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; r= x=OLD,buf,2 r=OLD,buf,2 ; r> x=OLD,buf,2 r=OLD,epl,7 ; h> x=OLD,buf,2 r=OLD,epl,7 ; hx x=OLD,buf,2 r=OLD,epl,7 ; E.BD! x=OLD,buf,2 r=OLD,epl,7 ; T.D x=OLD,buf,2 r=OLD,epl,7 ; E.D x=OLD,buf,2 r=OLD,epl,7 ; E.AD x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_EBD_ChVVCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.BD', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; h< x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; s= x=OLD,buf,2 r=OLD,sub,5 ; s> x=OLD,sxc,6 r=OLD,sub,5 ; r= x=OLD,sxc,6 r=OLD,sub,5 ; r> x=OLD,sxc,6 r=OLD,epl,7 ; h> x=OLD,sxc,6 r=OLD,epl,7 ; hx x=OLD,sxc,6 r=OLD,epl,7 ; E.BD! x=OLD,sxc,6 r=OLD,epl,7 ; T.D x=OLD,sxc,6 r=OLD,epl,7 ; E.D x=OLD,sxc,6 r=OLD,epl,7 ; E.AD x=OLD,sxc,6 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_EBD_ChVLRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.BD', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; h< x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; r= x=OLD,buf,2 r=OLD,buf,2 ; r> x=OLD,buf,2 r=OLD,epl,7 ; h> x=OLD,buf,2 r=OLD,epl,7 ; hx x=OLD,buf,2 r=OLD,epl,7 ; E.BD! x=OLD,buf,2 r=OLD,epl,7 ; T.D x=OLD,buf,2 r=OLD,epl,7 ; E.D x=OLD,buf,2 r=OLD,epl,7 ; E.AD x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_EBD_ChVLCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.BD', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; h< x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; s= x=OLD,buf,2 r=OLD,sub,5 ; s> x=OLD,sxc,6 r=OLD,sub,5 ; r= x=OLD,buf,2 r=OLD,sub,5 ; r> x=OLD,buf,2 r=OLD,epl,7 ; h> x=OLD,buf,2 r=OLD,epl,7 ; hx x=OLD,buf,2 r=OLD,epl,7 ; E.BD! x=OLD,buf,2 r=OLD,epl,7 ; T.D x=OLD,buf,2 r=OLD,epl,7 ; E.D x=OLD,buf,2 r=OLD,epl,7 ; E.AD x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_EBD_ChLVRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.BD', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; h< x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; r= x=OLD,buf,2 r=OLD,buf,2 ; r> x=OLD,buf,2 r=OLD,epl,7 ; h> x=OLD,buf,2 r=OLD,epl,7 ; hx x=OLD,buf,2 r=OLD,epl,7 ; E.BD! x=OLD,buf,2 r=OLD,epl,7 ; T.D x=OLD,buf,2 r=OLD,epl,7 ; E.D x=OLD,buf,2 r=OLD,epl,7 ; E.AD x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_EBD_ChLVCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.BD', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; h< x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; s= x=OLD,buf,2 r=OLD,sub,5 ; s> x=OLD,sxc,6 r=OLD,sub,5 ; r= x=OLD,sxc,6 r=OLD,sub,5 ; r> x=OLD,sxc,6 r=OLD,epl,7 ; h> x=OLD,sxc,6 r=OLD,epl,7 ; hx x=OLD,buf,2 r=OLD,epl,7 ; E.BD! x=OLD,buf,2 r=OLD,epl,7 ; T.D x=OLD,buf,2 r=OLD,epl,7 ; E.D x=OLD,buf,2 r=OLD,epl,7 ; E.AD x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_EBD_ChLLRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.BD', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; h< x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; r= x=OLD,buf,2 r=OLD,buf,2 ; r> x=OLD,buf,2 r=OLD,epl,7 ; h> x=OLD,buf,2 r=OLD,epl,7 ; hx x=OLD,buf,2 r=OLD,epl,7 ; E.BD! x=OLD,buf,2 r=OLD,epl,7 ; T.D x=OLD,buf,2 r=OLD,epl,7 ; E.D x=OLD,buf,2 r=OLD,epl,7 ; E.AD x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_EBD_ChLLCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.BD', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; h< x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; s= x=OLD,buf,2 r=OLD,sub,5 ; s> x=OLD,sxc,6 r=OLD,sub,5 ; r= x=OLD,buf,2 r=OLD,sub,5 ; r> x=OLD,buf,2 r=OLD,epl,7 ; h> x=OLD,buf,2 r=OLD,epl,7 ; hx x=OLD,buf,2 r=OLD,epl,7 ; E.BD! x=OLD,buf,2 r=OLD,epl,7 ; T.D x=OLD,buf,2 r=OLD,epl,7 ; E.D x=OLD,buf,2 r=OLD,epl,7 ; E.AD x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_ED_TPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.D', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; T.D x=OLD,buf,2 r=OLD,buf,2 ; E.D x=OLD,buf,2 r=OLD,buf,2 ; t< x=OLD,buf,2 r=OLD,buf,2 ; t= x=OLD,buf,2 r=OLD,rch,3 ; t> x=OLD,xch,4 r=OLD,rch,3 ; tx x=OLD,xch,4 r=OLD,rch,3 ; E.D! x=OLD,xch,4 r=OLD,rch,3 ; E.AD x=OLD,xch,4 r=OLD,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_ED_TPVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.D', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; T.D x=OLD,buf,2 r=OLD,buf,2 ; E.D x=OLD,buf,2 r=OLD,buf,2 ; t< x=OLD,buf,2 r=OLD,buf,2 ; t= x=OLD,buf,2 r=OLD,rch,3 ; t> x=OLD,xch,4 r=OLD,rch,3 ; tx x=OLD,buf,2 r=OLD,rch,3 ; E.D! x=OLD,buf,2 r=OLD,rch,3 ; E.AD x=OLD,buf,2 r=OLD,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_ED_EPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.D', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; T.D x=OLD,buf,2 r=OLD,buf,2 ; E.D x=OLD,buf,2 r=OLD,buf,2 ; e< x=OLD,buf,2 r=OLD,buf,2 ; e= x=OLD,buf,2 r=OLD,rch,3 ; e> x=OLD,xch,4 r=OLD,rch,3 ; ex x=OLD,xch,4 r=OLD,rch,3 ; E.D! x=OLD,xch,4 r=OLD,rch,3 ; E.AD x=OLD,xch,4 r=OLD,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_ED_EPVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.D', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; T.D x=OLD,buf,2 r=OLD,buf,2 ; E.D x=OLD,buf,2 r=OLD,buf,2 ; e< x=OLD,buf,2 r=OLD,buf,2 ; e= x=OLD,buf,2 r=OLD,rch,3 ; e> x=OLD,xch,4 r=OLD,rch,3 ; ex x=OLD,buf,2 r=OLD,rch,3 ; E.D! x=OLD,buf,2 r=OLD,rch,3 ; E.AD x=OLD,buf,2 r=OLD,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_ED_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.D', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; T.D x=OLD,buf,2 r=OLD,buf,2 ; E.D x=OLD,buf,2 r=OLD,buf,2 ; c< x=OLD,buf,2 r=OLD,buf,2 ; c= x=OLD,buf,2 r=OLD,rch,3 ; c> x=OLD,xch,4 r=OLD,rch,3 ; E.D! x=OLD,xch,4 r=OLD,rch,3 ; E.AD x=OLD,xch,4 r=OLD,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_ED_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.D', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; T.D x=OLD,buf,2 r=OLD,buf,2 ; E.D x=OLD,buf,2 r=OLD,buf,2 ; c< x=OLD,buf,2 r=OLD,buf,2 ; c= x=OLD,buf,2 r=OLD,rch,3 ; c> x=OLD,xch,4 r=OLD,rch,3 ; E.D! x=OLD,buf,2 r=OLD,rch,3 ; E.AD x=OLD,buf,2 r=OLD,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_ED_EvVarRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.D', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; T.D x=OLD,buf,2 r=OLD,buf,2 ; E.D x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; r= x=OLD,buf,2 r=OLD,buf,2 ; r> x=OLD,buf,2 r=OLD,epl,7 ; E.D! x=OLD,buf,2 r=OLD,epl,7 ; E.AD x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_ED_EvVarCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.D', 8);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; T.D x=OLD,buf,2 r=OLD,buf,2 ; E.D x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; s= x=OLD,buf,2 r=OLD,sub,5 ; s> x=OLD,sxc,6 r=OLD,sub,5 ; r= x=OLD,sxc,6 r=OLD,sub,5 ; r> x=OLD,sxc,6 r=OLD,epl,7 ; E.D! x=OLD,sxc,6 r=OLD,epl,7 ; E.AD x=OLD,sxc,6 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_ED_EvValRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.D', 9);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; T.D x=OLD,buf,2 r=OLD,buf,2 ; E.D x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; r= x=OLD,buf,2 r=OLD,buf,2 ; r> x=OLD,buf,2 r=OLD,epl,7 ; E.D! x=OLD,buf,2 r=OLD,epl,7 ; E.AD x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_ED_EvValCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.D', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; T.D x=OLD,buf,2 r=OLD,buf,2 ; E.D x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; s= x=OLD,buf,2 r=OLD,sub,5 ; s> x=OLD,sxc,6 r=OLD,sub,5 ; r= x=OLD,buf,2 r=OLD,sub,5 ; r> x=OLD,buf,2 r=OLD,epl,7 ; E.D! x=OLD,buf,2 r=OLD,epl,7 ; E.AD x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_ED_ChVVRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.D', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; T.D x=OLD,buf,2 r=OLD,buf,2 ; E.D x=OLD,buf,2 r=OLD,buf,2 ; h< x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; r= x=OLD,buf,2 r=OLD,buf,2 ; r> x=OLD,buf,2 r=OLD,epl,7 ; h> x=OLD,buf,2 r=OLD,epl,7 ; hx x=OLD,buf,2 r=OLD,epl,7 ; E.D! x=OLD,buf,2 r=OLD,epl,7 ; E.AD x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_ED_ChVVCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.D', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; T.D x=OLD,buf,2 r=OLD,buf,2 ; E.D x=OLD,buf,2 r=OLD,buf,2 ; h< x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; s= x=OLD,buf,2 r=OLD,sub,5 ; s> x=OLD,sxc,6 r=OLD,sub,5 ; r= x=OLD,sxc,6 r=OLD,sub,5 ; r> x=OLD,sxc,6 r=OLD,epl,7 ; h> x=OLD,sxc,6 r=OLD,epl,7 ; hx x=OLD,sxc,6 r=OLD,epl,7 ; E.D! x=OLD,sxc,6 r=OLD,epl,7 ; E.AD x=OLD,sxc,6 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_ED_ChVLRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.D', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; T.D x=OLD,buf,2 r=OLD,buf,2 ; E.D x=OLD,buf,2 r=OLD,buf,2 ; h< x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; r= x=OLD,buf,2 r=OLD,buf,2 ; r> x=OLD,buf,2 r=OLD,epl,7 ; h> x=OLD,buf,2 r=OLD,epl,7 ; hx x=OLD,buf,2 r=OLD,epl,7 ; E.D! x=OLD,buf,2 r=OLD,epl,7 ; E.AD x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_ED_ChVLCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.D', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; T.D x=OLD,buf,2 r=OLD,buf,2 ; E.D x=OLD,buf,2 r=OLD,buf,2 ; h< x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; s= x=OLD,buf,2 r=OLD,sub,5 ; s> x=OLD,sxc,6 r=OLD,sub,5 ; r= x=OLD,buf,2 r=OLD,sub,5 ; r> x=OLD,buf,2 r=OLD,epl,7 ; h> x=OLD,buf,2 r=OLD,epl,7 ; hx x=OLD,buf,2 r=OLD,epl,7 ; E.D! x=OLD,buf,2 r=OLD,epl,7 ; E.AD x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_ED_ChLVRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.D', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; T.D x=OLD,buf,2 r=OLD,buf,2 ; E.D x=OLD,buf,2 r=OLD,buf,2 ; h< x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; r= x=OLD,buf,2 r=OLD,buf,2 ; r> x=OLD,buf,2 r=OLD,epl,7 ; h> x=OLD,buf,2 r=OLD,epl,7 ; hx x=OLD,buf,2 r=OLD,epl,7 ; E.D! x=OLD,buf,2 r=OLD,epl,7 ; E.AD x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_ED_ChLVCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.D', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; T.D x=OLD,buf,2 r=OLD,buf,2 ; E.D x=OLD,buf,2 r=OLD,buf,2 ; h< x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; s= x=OLD,buf,2 r=OLD,sub,5 ; s> x=OLD,sxc,6 r=OLD,sub,5 ; r= x=OLD,sxc,6 r=OLD,sub,5 ; r> x=OLD,sxc,6 r=OLD,epl,7 ; h> x=OLD,sxc,6 r=OLD,epl,7 ; hx x=OLD,buf,2 r=OLD,epl,7 ; E.D! x=OLD,buf,2 r=OLD,epl,7 ; E.AD x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_ED_ChLLRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.D', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; T.D x=OLD,buf,2 r=OLD,buf,2 ; E.D x=OLD,buf,2 r=OLD,buf,2 ; h< x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; r= x=OLD,buf,2 r=OLD,buf,2 ; r> x=OLD,buf,2 r=OLD,epl,7 ; h> x=OLD,buf,2 r=OLD,epl,7 ; hx x=OLD,buf,2 r=OLD,epl,7 ; E.D! x=OLD,buf,2 r=OLD,epl,7 ; E.AD x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_ED_ChLLCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.D', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; T.D x=OLD,buf,2 r=OLD,buf,2 ; E.D x=OLD,buf,2 r=OLD,buf,2 ; h< x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; s= x=OLD,buf,2 r=OLD,sub,5 ; s> x=OLD,sxc,6 r=OLD,sub,5 ; r= x=OLD,buf,2 r=OLD,sub,5 ; r> x=OLD,buf,2 r=OLD,epl,7 ; h> x=OLD,buf,2 r=OLD,epl,7 ; hx x=OLD,buf,2 r=OLD,epl,7 ; E.D! x=OLD,buf,2 r=OLD,epl,7 ; E.AD x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_EAD_TPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.AD', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; T.D x=OLD,buf,2 r=OLD,buf,2 ; E.D x=OLD,buf,2 r=OLD,buf,2 ; E.AD x=OLD,buf,2 r=OLD,buf,2 ; t< x=OLD,buf,2 r=OLD,buf,2 ; t= x=OLD,buf,2 r=OLD,rch,3 ; t> x=OLD,xch,4 r=OLD,rch,3 ; tx x=OLD,xch,4 r=OLD,rch,3 ; E.AD! x=OLD,xch,4 r=OLD,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_EAD_TPVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.AD', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; T.D x=OLD,buf,2 r=OLD,buf,2 ; E.D x=OLD,buf,2 r=OLD,buf,2 ; E.AD x=OLD,buf,2 r=OLD,buf,2 ; t< x=OLD,buf,2 r=OLD,buf,2 ; t= x=OLD,buf,2 r=OLD,rch,3 ; t> x=OLD,xch,4 r=OLD,rch,3 ; tx x=OLD,buf,2 r=OLD,rch,3 ; E.AD! x=OLD,buf,2 r=OLD,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_EAD_EPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.AD', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; T.D x=OLD,buf,2 r=OLD,buf,2 ; E.D x=OLD,buf,2 r=OLD,buf,2 ; E.AD x=OLD,buf,2 r=OLD,buf,2 ; e< x=OLD,buf,2 r=OLD,buf,2 ; e= x=OLD,buf,2 r=OLD,rch,3 ; e> x=OLD,xch,4 r=OLD,rch,3 ; ex x=OLD,xch,4 r=OLD,rch,3 ; E.AD! x=OLD,xch,4 r=OLD,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_EAD_EPVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.AD', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; T.D x=OLD,buf,2 r=OLD,buf,2 ; E.D x=OLD,buf,2 r=OLD,buf,2 ; E.AD x=OLD,buf,2 r=OLD,buf,2 ; e< x=OLD,buf,2 r=OLD,buf,2 ; e= x=OLD,buf,2 r=OLD,rch,3 ; e> x=OLD,xch,4 r=OLD,rch,3 ; ex x=OLD,buf,2 r=OLD,rch,3 ; E.AD! x=OLD,buf,2 r=OLD,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_EAD_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.AD', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; T.D x=OLD,buf,2 r=OLD,buf,2 ; E.D x=OLD,buf,2 r=OLD,buf,2 ; E.AD x=OLD,buf,2 r=OLD,buf,2 ; c< x=OLD,buf,2 r=OLD,buf,2 ; c= x=OLD,buf,2 r=OLD,rch,3 ; c> x=OLD,xch,4 r=OLD,rch,3 ; E.AD! x=OLD,xch,4 r=OLD,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_EAD_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.AD', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; T.D x=OLD,buf,2 r=OLD,buf,2 ; E.D x=OLD,buf,2 r=OLD,buf,2 ; E.AD x=OLD,buf,2 r=OLD,buf,2 ; c< x=OLD,buf,2 r=OLD,buf,2 ; c= x=OLD,buf,2 r=OLD,rch,3 ; c> x=OLD,xch,4 r=OLD,rch,3 ; E.AD! x=OLD,buf,2 r=OLD,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_EAD_EvVarRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.AD', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; T.D x=OLD,buf,2 r=OLD,buf,2 ; E.D x=OLD,buf,2 r=OLD,buf,2 ; E.AD x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; r= x=OLD,buf,2 r=OLD,buf,2 ; r> x=OLD,buf,2 r=OLD,epl,7 ; E.AD! x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_EAD_EvVarCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.AD', 8);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; T.D x=OLD,buf,2 r=OLD,buf,2 ; E.D x=OLD,buf,2 r=OLD,buf,2 ; E.AD x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; s= x=OLD,buf,2 r=OLD,sub,5 ; s> x=OLD,sxc,6 r=OLD,sub,5 ; r= x=OLD,sxc,6 r=OLD,sub,5 ; r> x=OLD,sxc,6 r=OLD,epl,7 ; E.AD! x=OLD,sxc,6 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_EAD_EvValRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.AD', 9);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; T.D x=OLD,buf,2 r=OLD,buf,2 ; E.D x=OLD,buf,2 r=OLD,buf,2 ; E.AD x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; r= x=OLD,buf,2 r=OLD,buf,2 ; r> x=OLD,buf,2 r=OLD,epl,7 ; E.AD! x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_EAD_EvValCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.AD', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; T.D x=OLD,buf,2 r=OLD,buf,2 ; E.D x=OLD,buf,2 r=OLD,buf,2 ; E.AD x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; s= x=OLD,buf,2 r=OLD,sub,5 ; s> x=OLD,sxc,6 r=OLD,sub,5 ; r= x=OLD,buf,2 r=OLD,sub,5 ; r> x=OLD,buf,2 r=OLD,epl,7 ; E.AD! x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_EAD_ChVVRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.AD', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; T.D x=OLD,buf,2 r=OLD,buf,2 ; E.D x=OLD,buf,2 r=OLD,buf,2 ; E.AD x=OLD,buf,2 r=OLD,buf,2 ; h< x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; r= x=OLD,buf,2 r=OLD,buf,2 ; r> x=OLD,buf,2 r=OLD,epl,7 ; h> x=OLD,buf,2 r=OLD,epl,7 ; hx x=OLD,buf,2 r=OLD,epl,7 ; E.AD! x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_EAD_ChVVCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.AD', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; T.D x=OLD,buf,2 r=OLD,buf,2 ; E.D x=OLD,buf,2 r=OLD,buf,2 ; E.AD x=OLD,buf,2 r=OLD,buf,2 ; h< x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; s= x=OLD,buf,2 r=OLD,sub,5 ; s> x=OLD,sxc,6 r=OLD,sub,5 ; r= x=OLD,sxc,6 r=OLD,sub,5 ; r> x=OLD,sxc,6 r=OLD,epl,7 ; h> x=OLD,sxc,6 r=OLD,epl,7 ; hx x=OLD,sxc,6 r=OLD,epl,7 ; E.AD! x=OLD,sxc,6 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_EAD_ChVLRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.AD', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; T.D x=OLD,buf,2 r=OLD,buf,2 ; E.D x=OLD,buf,2 r=OLD,buf,2 ; E.AD x=OLD,buf,2 r=OLD,buf,2 ; h< x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; r= x=OLD,buf,2 r=OLD,buf,2 ; r> x=OLD,buf,2 r=OLD,epl,7 ; h> x=OLD,buf,2 r=OLD,epl,7 ; hx x=OLD,buf,2 r=OLD,epl,7 ; E.AD! x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_EAD_ChVLCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.AD', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; T.D x=OLD,buf,2 r=OLD,buf,2 ; E.D x=OLD,buf,2 r=OLD,buf,2 ; E.AD x=OLD,buf,2 r=OLD,buf,2 ; h< x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; s= x=OLD,buf,2 r=OLD,sub,5 ; s> x=OLD,sxc,6 r=OLD,sub,5 ; r= x=OLD,buf,2 r=OLD,sub,5 ; r> x=OLD,buf,2 r=OLD,epl,7 ; h> x=OLD,buf,2 r=OLD,epl,7 ; hx x=OLD,buf,2 r=OLD,epl,7 ; E.AD! x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_EAD_ChLVRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.AD', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; T.D x=OLD,buf,2 r=OLD,buf,2 ; E.D x=OLD,buf,2 r=OLD,buf,2 ; E.AD x=OLD,buf,2 r=OLD,buf,2 ; h< x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; r= x=OLD,buf,2 r=OLD,buf,2 ; r> x=OLD,buf,2 r=OLD,epl,7 ; h> x=OLD,buf,2 r=OLD,epl,7 ; hx x=OLD,buf,2 r=OLD,epl,7 ; E.AD! x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_EAD_ChLVCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.AD', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; T.D x=OLD,buf,2 r=OLD,buf,2 ; E.D x=OLD,buf,2 r=OLD,buf,2 ; E.AD x=OLD,buf,2 r=OLD,buf,2 ; h< x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; s= x=OLD,buf,2 r=OLD,sub,5 ; s> x=OLD,sxc,6 r=OLD,sub,5 ; r= x=OLD,sxc,6 r=OLD,sub,5 ; r> x=OLD,sxc,6 r=OLD,epl,7 ; h> x=OLD,sxc,6 r=OLD,epl,7 ; hx x=OLD,buf,2 r=OLD,epl,7 ; E.AD! x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_EAD_ChLLRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.AD', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; T.D x=OLD,buf,2 r=OLD,buf,2 ; E.D x=OLD,buf,2 r=OLD,buf,2 ; E.AD x=OLD,buf,2 r=OLD,buf,2 ; h< x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; r= x=OLD,buf,2 r=OLD,buf,2 ; r> x=OLD,buf,2 r=OLD,epl,7 ; h> x=OLD,buf,2 r=OLD,epl,7 ; hx x=OLD,buf,2 r=OLD,epl,7 ; E.AD! x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Del_EAD_ChLLCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(2, 'E.AD', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf,2 r=OLD,buf,2 ; T.D x=OLD,buf,2 r=OLD,buf,2 ; E.D x=OLD,buf,2 r=OLD,buf,2 ; E.AD x=OLD,buf,2 r=OLD,buf,2 ; h< x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; s= x=OLD,buf,2 r=OLD,sub,5 ; s> x=OLD,sxc,6 r=OLD,sub,5 ; r= x=OLD,buf,2 r=OLD,sub,5 ; r> x=OLD,buf,2 r=OLD,epl,7 ; h> x=OLD,buf,2 r=OLD,epl,7 ; hx x=OLD,buf,2 r=OLD,epl,7 ; E.AD! x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_TM_TPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'T.M', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; T.M x=OLD,buf,2 r=OLD,buf,2 ; t< x=OLD,buf,2 r=OLD,buf,2 ; t= x=OLD,buf,2 r=OLD,rch,3 ; t> x=OLD,xch,4 r=OLD,rch,3 ; tx x=OLD,xch,4 r=OLD,rch,3 ; T.M! x=OLD,xch,4 r=OLD,rch,3 ; E.M x=OLD,xch,4 r=OLD,rch,3 ; E.AM x=OLD,xch,4 r=OLD,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_TM_TPVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'T.M', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; T.M x=OLD,buf,2 r=OLD,buf,2 ; t< x=OLD,buf,2 r=OLD,buf,2 ; t= x=OLD,buf,2 r=OLD,rch,3 ; t> x=OLD,xch,4 r=OLD,rch,3 ; tx x=OLD,buf,2 r=OLD,rch,3 ; T.M! x=OLD,buf,2 r=OLD,rch,3 ; E.M x=OLD,buf,2 r=OLD,rch,3 ; E.AM x=OLD,buf,2 r=OLD,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_TM_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'T.M', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; T.M x=OLD,buf,2 r=OLD,buf,2 ; c< x=OLD,buf,2 r=OLD,buf,2 ; c= x=OLD,buf,2 r=OLD,rch,3 ; c> x=OLD,xch,4 r=OLD,rch,3 ; T.M! x=OLD,xch,4 r=OLD,rch,3 ; E.M x=OLD,xch,4 r=OLD,rch,3 ; E.AM x=OLD,xch,4 r=OLD,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_TM_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'T.M', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; T.M x=OLD,buf,2 r=OLD,buf,2 ; c< x=OLD,buf,2 r=OLD,buf,2 ; c= x=OLD,buf,2 r=OLD,rch,3 ; c> x=OLD,xch,4 r=OLD,rch,3 ; T.M! x=OLD,buf,2 r=OLD,rch,3 ; E.M x=OLD,buf,2 r=OLD,rch,3 ; E.AM x=OLD,buf,2 r=OLD,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_TM_EvVarRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'T.M', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; T.M x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; r= x=OLD,buf,2 r=OLD,buf,2 ; r> x=OLD,buf,2 r=OLD,epl,7 ; T.M! x=OLD,buf,2 r=OLD,epl,7 ; E.M x=OLD,buf,2 r=OLD,epl,7 ; E.AM x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_TM_EvVarCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'T.M', 8);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; T.M x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; s= x=OLD,buf,2 r=OLD,sub,5 ; s> x=OLD,sxc,6 r=OLD,sub,5 ; r= x=OLD,sxc,6 r=OLD,sub,5 ; r> x=OLD,sxc,6 r=OLD,epl,7 ; T.M! x=OLD,sxc,6 r=OLD,epl,7 ; E.M x=OLD,sxc,6 r=OLD,epl,7 ; E.AM x=OLD,sxc,6 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_TM_EvValRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'T.M', 9);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; T.M x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; r= x=OLD,buf,2 r=OLD,buf,2 ; r> x=OLD,buf,2 r=OLD,epl,7 ; T.M! x=OLD,buf,2 r=OLD,epl,7 ; E.M x=OLD,buf,2 r=OLD,epl,7 ; E.AM x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_TM_EvValCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'T.M', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; T.M x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; s= x=OLD,buf,2 r=OLD,sub,5 ; s> x=OLD,sxc,6 r=OLD,sub,5 ; r= x=OLD,buf,2 r=OLD,sub,5 ; r> x=OLD,buf,2 r=OLD,epl,7 ; T.M! x=OLD,buf,2 r=OLD,epl,7 ; E.M x=OLD,buf,2 r=OLD,epl,7 ; E.AM x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_EBM_TPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.BM', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; t< x=OLD,buf,2 r=OLD,buf,2 ; t= x=OLD,buf,2 r=OLD,rch,3 ; t> x=OLD,xch,4 r=OLD,rch,3 ; tx x=OLD,xch,4 r=OLD,rch,3 ; E.BM! x=OLD,xch,4 r=OLD,rch,3 ; T.M x=OLD,xch,4 r=OLD,rch,3 ; E.M x=OLD,xch,4 r=OLD,rch,3 ; E.AM x=OLD,xch,4 r=OLD,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_EBM_TPVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.BM', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; t< x=OLD,buf,2 r=OLD,buf,2 ; t= x=OLD,buf,2 r=OLD,rch,3 ; t> x=OLD,xch,4 r=OLD,rch,3 ; tx x=OLD,buf,2 r=OLD,rch,3 ; E.BM! x=OLD,buf,2 r=OLD,rch,3 ; T.M x=OLD,buf,2 r=OLD,rch,3 ; E.M x=OLD,buf,2 r=OLD,rch,3 ; E.AM x=OLD,buf,2 r=OLD,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_EBM_EPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.BM', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; e< x=OLD,buf,2 r=OLD,buf,2 ; e= x=OLD,buf,2 r=OLD,rch,3 ; e> x=OLD,xch,4 r=OLD,rch,3 ; ex x=OLD,xch,4 r=OLD,rch,3 ; E.BM! x=OLD,xch,4 r=OLD,rch,3 ; T.M x=OLD,xch,4 r=OLD,rch,3 ; E.M x=OLD,xch,4 r=OLD,rch,3 ; E.AM x=OLD,xch,4 r=OLD,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_EBM_EPVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.BM', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; e< x=OLD,buf,2 r=OLD,buf,2 ; e= x=OLD,buf,2 r=OLD,rch,3 ; e> x=OLD,xch,4 r=OLD,rch,3 ; ex x=OLD,buf,2 r=OLD,rch,3 ; E.BM! x=OLD,buf,2 r=OLD,rch,3 ; T.M x=OLD,buf,2 r=OLD,rch,3 ; E.M x=OLD,buf,2 r=OLD,rch,3 ; E.AM x=OLD,buf,2 r=OLD,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_EBM_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.BM', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; c< x=OLD,buf,2 r=OLD,buf,2 ; c= x=OLD,buf,2 r=OLD,rch,3 ; c> x=OLD,xch,4 r=OLD,rch,3 ; E.BM! x=OLD,xch,4 r=OLD,rch,3 ; T.M x=OLD,xch,4 r=OLD,rch,3 ; E.M x=OLD,xch,4 r=OLD,rch,3 ; E.AM x=OLD,xch,4 r=OLD,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_EBM_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.BM', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; c< x=OLD,buf,2 r=OLD,buf,2 ; c= x=OLD,buf,2 r=OLD,rch,3 ; c> x=OLD,xch,4 r=OLD,rch,3 ; E.BM! x=OLD,buf,2 r=OLD,rch,3 ; T.M x=OLD,buf,2 r=OLD,rch,3 ; E.M x=OLD,buf,2 r=OLD,rch,3 ; E.AM x=OLD,buf,2 r=OLD,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_EBM_EvVarRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.BM', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; r= x=OLD,buf,2 r=OLD,buf,2 ; r> x=OLD,buf,2 r=OLD,epl,7 ; E.BM! x=OLD,buf,2 r=OLD,epl,7 ; T.M x=OLD,buf,2 r=OLD,epl,7 ; E.M x=OLD,buf,2 r=OLD,epl,7 ; E.AM x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_EBM_EvVarCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.BM', 8);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; s= x=OLD,buf,2 r=OLD,sub,5 ; s> x=OLD,sxc,6 r=OLD,sub,5 ; r= x=OLD,sxc,6 r=OLD,sub,5 ; r> x=OLD,sxc,6 r=OLD,epl,7 ; E.BM! x=OLD,sxc,6 r=OLD,epl,7 ; T.M x=OLD,sxc,6 r=OLD,epl,7 ; E.M x=OLD,sxc,6 r=OLD,epl,7 ; E.AM x=OLD,sxc,6 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_EBM_EvValRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.BM', 9);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; r= x=OLD,buf,2 r=OLD,buf,2 ; r> x=OLD,buf,2 r=OLD,epl,7 ; E.BM! x=OLD,buf,2 r=OLD,epl,7 ; T.M x=OLD,buf,2 r=OLD,epl,7 ; E.M x=OLD,buf,2 r=OLD,epl,7 ; E.AM x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_EBM_EvValCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.BM', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; s= x=OLD,buf,2 r=OLD,sub,5 ; s> x=OLD,sxc,6 r=OLD,sub,5 ; r= x=OLD,buf,2 r=OLD,sub,5 ; r> x=OLD,buf,2 r=OLD,epl,7 ; E.BM! x=OLD,buf,2 r=OLD,epl,7 ; T.M x=OLD,buf,2 r=OLD,epl,7 ; E.M x=OLD,buf,2 r=OLD,epl,7 ; E.AM x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_EBM_ChVVRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.BM', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; h< x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; r= x=OLD,buf,2 r=OLD,buf,2 ; r> x=OLD,buf,2 r=OLD,epl,7 ; h> x=OLD,buf,2 r=OLD,epl,7 ; hx x=OLD,buf,2 r=OLD,epl,7 ; E.BM! x=OLD,buf,2 r=OLD,epl,7 ; T.M x=OLD,buf,2 r=OLD,epl,7 ; E.M x=OLD,buf,2 r=OLD,epl,7 ; E.AM x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_EBM_ChVVCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.BM', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; h< x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; s= x=OLD,buf,2 r=OLD,sub,5 ; s> x=OLD,sxc,6 r=OLD,sub,5 ; r= x=OLD,sxc,6 r=OLD,sub,5 ; r> x=OLD,sxc,6 r=OLD,epl,7 ; h> x=OLD,sxc,6 r=OLD,epl,7 ; hx x=OLD,sxc,6 r=OLD,epl,7 ; E.BM! x=OLD,sxc,6 r=OLD,epl,7 ; T.M x=OLD,sxc,6 r=OLD,epl,7 ; E.M x=OLD,sxc,6 r=OLD,epl,7 ; E.AM x=OLD,sxc,6 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_EBM_ChVLRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.BM', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; h< x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; r= x=OLD,buf,2 r=OLD,buf,2 ; r> x=OLD,buf,2 r=OLD,epl,7 ; h> x=OLD,buf,2 r=OLD,epl,7 ; hx x=OLD,buf,2 r=OLD,epl,7 ; E.BM! x=OLD,buf,2 r=OLD,epl,7 ; T.M x=OLD,buf,2 r=OLD,epl,7 ; E.M x=OLD,buf,2 r=OLD,epl,7 ; E.AM x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_EBM_ChVLCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.BM', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; h< x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; s= x=OLD,buf,2 r=OLD,sub,5 ; s> x=OLD,sxc,6 r=OLD,sub,5 ; r= x=OLD,buf,2 r=OLD,sub,5 ; r> x=OLD,buf,2 r=OLD,epl,7 ; h> x=OLD,buf,2 r=OLD,epl,7 ; hx x=OLD,buf,2 r=OLD,epl,7 ; E.BM! x=OLD,buf,2 r=OLD,epl,7 ; T.M x=OLD,buf,2 r=OLD,epl,7 ; E.M x=OLD,buf,2 r=OLD,epl,7 ; E.AM x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_EBM_ChLVRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.BM', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; h< x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; r= x=OLD,buf,2 r=OLD,buf,2 ; r> x=OLD,buf,2 r=OLD,epl,7 ; h> x=OLD,buf,2 r=OLD,epl,7 ; hx x=OLD,buf,2 r=OLD,epl,7 ; E.BM! x=OLD,buf,2 r=OLD,epl,7 ; T.M x=OLD,buf,2 r=OLD,epl,7 ; E.M x=OLD,buf,2 r=OLD,epl,7 ; E.AM x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_EBM_ChLVCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.BM', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; h< x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; s= x=OLD,buf,2 r=OLD,sub,5 ; s> x=OLD,sxc,6 r=OLD,sub,5 ; r= x=OLD,sxc,6 r=OLD,sub,5 ; r> x=OLD,sxc,6 r=OLD,epl,7 ; h> x=OLD,sxc,6 r=OLD,epl,7 ; hx x=OLD,buf,2 r=OLD,epl,7 ; E.BM! x=OLD,buf,2 r=OLD,epl,7 ; T.M x=OLD,buf,2 r=OLD,epl,7 ; E.M x=OLD,buf,2 r=OLD,epl,7 ; E.AM x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_EBM_ChLLRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.BM', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; h< x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; r= x=OLD,buf,2 r=OLD,buf,2 ; r> x=OLD,buf,2 r=OLD,epl,7 ; h> x=OLD,buf,2 r=OLD,epl,7 ; hx x=OLD,buf,2 r=OLD,epl,7 ; E.BM! x=OLD,buf,2 r=OLD,epl,7 ; T.M x=OLD,buf,2 r=OLD,epl,7 ; E.M x=OLD,buf,2 r=OLD,epl,7 ; E.AM x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_EBM_ChLLCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.BM', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; h< x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; s= x=OLD,buf,2 r=OLD,sub,5 ; s> x=OLD,sxc,6 r=OLD,sub,5 ; r= x=OLD,buf,2 r=OLD,sub,5 ; r> x=OLD,buf,2 r=OLD,epl,7 ; h> x=OLD,buf,2 r=OLD,epl,7 ; hx x=OLD,buf,2 r=OLD,epl,7 ; E.BM! x=OLD,buf,2 r=OLD,epl,7 ; T.M x=OLD,buf,2 r=OLD,epl,7 ; E.M x=OLD,buf,2 r=OLD,epl,7 ; E.AM x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_EM_TPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.M', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; T.M x=OLD,buf,2 r=OLD,buf,2 ; E.M x=OLD,buf,2 r=OLD,buf,2 ; t< x=OLD,buf,2 r=OLD,buf,2 ; t= x=OLD,buf,2 r=OLD,rch,3 ; t> x=OLD,xch,4 r=OLD,rch,3 ; tx x=OLD,xch,4 r=OLD,rch,3 ; E.M! x=OLD,xch,4 r=OLD,rch,3 ; E.AM x=OLD,xch,4 r=OLD,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_EM_TPVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.M', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; T.M x=OLD,buf,2 r=OLD,buf,2 ; E.M x=OLD,buf,2 r=OLD,buf,2 ; t< x=OLD,buf,2 r=OLD,buf,2 ; t= x=OLD,buf,2 r=OLD,rch,3 ; t> x=OLD,xch,4 r=OLD,rch,3 ; tx x=OLD,buf,2 r=OLD,rch,3 ; E.M! x=OLD,buf,2 r=OLD,rch,3 ; E.AM x=OLD,buf,2 r=OLD,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_EM_EPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.M', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; T.M x=OLD,buf,2 r=OLD,buf,2 ; E.M x=OLD,buf,2 r=OLD,buf,2 ; e< x=OLD,buf,2 r=OLD,buf,2 ; e= x=OLD,buf,2 r=OLD,rch,3 ; e> x=OLD,xch,4 r=OLD,rch,3 ; ex x=OLD,xch,4 r=OLD,rch,3 ; E.M! x=OLD,xch,4 r=OLD,rch,3 ; E.AM x=OLD,xch,4 r=OLD,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_EM_EPVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.M', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; T.M x=OLD,buf,2 r=OLD,buf,2 ; E.M x=OLD,buf,2 r=OLD,buf,2 ; e< x=OLD,buf,2 r=OLD,buf,2 ; e= x=OLD,buf,2 r=OLD,rch,3 ; e> x=OLD,xch,4 r=OLD,rch,3 ; ex x=OLD,buf,2 r=OLD,rch,3 ; E.M! x=OLD,buf,2 r=OLD,rch,3 ; E.AM x=OLD,buf,2 r=OLD,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_EM_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.M', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; T.M x=OLD,buf,2 r=OLD,buf,2 ; E.M x=OLD,buf,2 r=OLD,buf,2 ; c< x=OLD,buf,2 r=OLD,buf,2 ; c= x=OLD,buf,2 r=OLD,rch,3 ; c> x=OLD,xch,4 r=OLD,rch,3 ; E.M! x=OLD,xch,4 r=OLD,rch,3 ; E.AM x=OLD,xch,4 r=OLD,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_EM_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.M', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; T.M x=OLD,buf,2 r=OLD,buf,2 ; E.M x=OLD,buf,2 r=OLD,buf,2 ; c< x=OLD,buf,2 r=OLD,buf,2 ; c= x=OLD,buf,2 r=OLD,rch,3 ; c> x=OLD,xch,4 r=OLD,rch,3 ; E.M! x=OLD,buf,2 r=OLD,rch,3 ; E.AM x=OLD,buf,2 r=OLD,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_EM_EvVarRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.M', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; T.M x=OLD,buf,2 r=OLD,buf,2 ; E.M x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; r= x=OLD,buf,2 r=OLD,buf,2 ; r> x=OLD,buf,2 r=OLD,epl,7 ; E.M! x=OLD,buf,2 r=OLD,epl,7 ; E.AM x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_EM_EvVarCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.M', 8);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; T.M x=OLD,buf,2 r=OLD,buf,2 ; E.M x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; s= x=OLD,buf,2 r=OLD,sub,5 ; s> x=OLD,sxc,6 r=OLD,sub,5 ; r= x=OLD,sxc,6 r=OLD,sub,5 ; r> x=OLD,sxc,6 r=OLD,epl,7 ; E.M! x=OLD,sxc,6 r=OLD,epl,7 ; E.AM x=OLD,sxc,6 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_EM_EvValRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.M', 9);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; T.M x=OLD,buf,2 r=OLD,buf,2 ; E.M x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; r= x=OLD,buf,2 r=OLD,buf,2 ; r> x=OLD,buf,2 r=OLD,epl,7 ; E.M! x=OLD,buf,2 r=OLD,epl,7 ; E.AM x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_EM_EvValCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.M', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; T.M x=OLD,buf,2 r=OLD,buf,2 ; E.M x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; s= x=OLD,buf,2 r=OLD,sub,5 ; s> x=OLD,sxc,6 r=OLD,sub,5 ; r= x=OLD,buf,2 r=OLD,sub,5 ; r> x=OLD,buf,2 r=OLD,epl,7 ; E.M! x=OLD,buf,2 r=OLD,epl,7 ; E.AM x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_EM_ChVVRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.M', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; T.M x=OLD,buf,2 r=OLD,buf,2 ; E.M x=OLD,buf,2 r=OLD,buf,2 ; h< x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; r= x=OLD,buf,2 r=OLD,buf,2 ; r> x=OLD,buf,2 r=OLD,epl,7 ; h> x=OLD,buf,2 r=OLD,epl,7 ; hx x=OLD,buf,2 r=OLD,epl,7 ; E.M! x=OLD,buf,2 r=OLD,epl,7 ; E.AM x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_EM_ChVVCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.M', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; T.M x=OLD,buf,2 r=OLD,buf,2 ; E.M x=OLD,buf,2 r=OLD,buf,2 ; h< x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; s= x=OLD,buf,2 r=OLD,sub,5 ; s> x=OLD,sxc,6 r=OLD,sub,5 ; r= x=OLD,sxc,6 r=OLD,sub,5 ; r> x=OLD,sxc,6 r=OLD,epl,7 ; h> x=OLD,sxc,6 r=OLD,epl,7 ; hx x=OLD,sxc,6 r=OLD,epl,7 ; E.M! x=OLD,sxc,6 r=OLD,epl,7 ; E.AM x=OLD,sxc,6 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_EM_ChVLRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.M', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; T.M x=OLD,buf,2 r=OLD,buf,2 ; E.M x=OLD,buf,2 r=OLD,buf,2 ; h< x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; r= x=OLD,buf,2 r=OLD,buf,2 ; r> x=OLD,buf,2 r=OLD,epl,7 ; h> x=OLD,buf,2 r=OLD,epl,7 ; hx x=OLD,buf,2 r=OLD,epl,7 ; E.M! x=OLD,buf,2 r=OLD,epl,7 ; E.AM x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_EM_ChVLCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.M', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; T.M x=OLD,buf,2 r=OLD,buf,2 ; E.M x=OLD,buf,2 r=OLD,buf,2 ; h< x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; s= x=OLD,buf,2 r=OLD,sub,5 ; s> x=OLD,sxc,6 r=OLD,sub,5 ; r= x=OLD,buf,2 r=OLD,sub,5 ; r> x=OLD,buf,2 r=OLD,epl,7 ; h> x=OLD,buf,2 r=OLD,epl,7 ; hx x=OLD,buf,2 r=OLD,epl,7 ; E.M! x=OLD,buf,2 r=OLD,epl,7 ; E.AM x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_EM_ChLVRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.M', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; T.M x=OLD,buf,2 r=OLD,buf,2 ; E.M x=OLD,buf,2 r=OLD,buf,2 ; h< x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; r= x=OLD,buf,2 r=OLD,buf,2 ; r> x=OLD,buf,2 r=OLD,epl,7 ; h> x=OLD,buf,2 r=OLD,epl,7 ; hx x=OLD,buf,2 r=OLD,epl,7 ; E.M! x=OLD,buf,2 r=OLD,epl,7 ; E.AM x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_EM_ChLVCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.M', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; T.M x=OLD,buf,2 r=OLD,buf,2 ; E.M x=OLD,buf,2 r=OLD,buf,2 ; h< x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; s= x=OLD,buf,2 r=OLD,sub,5 ; s> x=OLD,sxc,6 r=OLD,sub,5 ; r= x=OLD,sxc,6 r=OLD,sub,5 ; r> x=OLD,sxc,6 r=OLD,epl,7 ; h> x=OLD,sxc,6 r=OLD,epl,7 ; hx x=OLD,buf,2 r=OLD,epl,7 ; E.M! x=OLD,buf,2 r=OLD,epl,7 ; E.AM x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_EM_ChLLRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.M', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; T.M x=OLD,buf,2 r=OLD,buf,2 ; E.M x=OLD,buf,2 r=OLD,buf,2 ; h< x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; r= x=OLD,buf,2 r=OLD,buf,2 ; r> x=OLD,buf,2 r=OLD,epl,7 ; h> x=OLD,buf,2 r=OLD,epl,7 ; hx x=OLD,buf,2 r=OLD,epl,7 ; E.M! x=OLD,buf,2 r=OLD,epl,7 ; E.AM x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_EM_ChLLCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.M', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; T.M x=OLD,buf,2 r=OLD,buf,2 ; E.M x=OLD,buf,2 r=OLD,buf,2 ; h< x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; s= x=OLD,buf,2 r=OLD,sub,5 ; s> x=OLD,sxc,6 r=OLD,sub,5 ; r= x=OLD,buf,2 r=OLD,sub,5 ; r> x=OLD,buf,2 r=OLD,epl,7 ; h> x=OLD,buf,2 r=OLD,epl,7 ; hx x=OLD,buf,2 r=OLD,epl,7 ; E.M! x=OLD,buf,2 r=OLD,epl,7 ; E.AM x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_EAM_TPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.AM', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; T.M x=OLD,buf,2 r=OLD,buf,2 ; E.M x=OLD,buf,2 r=OLD,buf,2 ; E.AM x=OLD,buf,2 r=OLD,buf,2 ; t< x=OLD,buf,2 r=OLD,buf,2 ; t= x=OLD,buf,2 r=OLD,rch,3 ; t> x=OLD,xch,4 r=OLD,rch,3 ; tx x=OLD,xch,4 r=OLD,rch,3 ; E.AM! x=OLD,xch,4 r=OLD,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_EAM_TPVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.AM', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; T.M x=OLD,buf,2 r=OLD,buf,2 ; E.M x=OLD,buf,2 r=OLD,buf,2 ; E.AM x=OLD,buf,2 r=OLD,buf,2 ; t< x=OLD,buf,2 r=OLD,buf,2 ; t= x=OLD,buf,2 r=OLD,rch,3 ; t> x=OLD,xch,4 r=OLD,rch,3 ; tx x=OLD,buf,2 r=OLD,rch,3 ; E.AM! x=OLD,buf,2 r=OLD,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_EAM_EPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.AM', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; T.M x=OLD,buf,2 r=OLD,buf,2 ; E.M x=OLD,buf,2 r=OLD,buf,2 ; E.AM x=OLD,buf,2 r=OLD,buf,2 ; e< x=OLD,buf,2 r=OLD,buf,2 ; e= x=OLD,buf,2 r=OLD,rch,3 ; e> x=OLD,xch,4 r=OLD,rch,3 ; ex x=OLD,xch,4 r=OLD,rch,3 ; E.AM! x=OLD,xch,4 r=OLD,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_EAM_EPVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.AM', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; T.M x=OLD,buf,2 r=OLD,buf,2 ; E.M x=OLD,buf,2 r=OLD,buf,2 ; E.AM x=OLD,buf,2 r=OLD,buf,2 ; e< x=OLD,buf,2 r=OLD,buf,2 ; e= x=OLD,buf,2 r=OLD,rch,3 ; e> x=OLD,xch,4 r=OLD,rch,3 ; ex x=OLD,buf,2 r=OLD,rch,3 ; E.AM! x=OLD,buf,2 r=OLD,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_EAM_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.AM', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; T.M x=OLD,buf,2 r=OLD,buf,2 ; E.M x=OLD,buf,2 r=OLD,buf,2 ; E.AM x=OLD,buf,2 r=OLD,buf,2 ; c< x=OLD,buf,2 r=OLD,buf,2 ; c= x=OLD,buf,2 r=OLD,rch,3 ; c> x=OLD,xch,4 r=OLD,rch,3 ; E.AM! x=OLD,xch,4 r=OLD,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_EAM_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.AM', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; T.M x=OLD,buf,2 r=OLD,buf,2 ; E.M x=OLD,buf,2 r=OLD,buf,2 ; E.AM x=OLD,buf,2 r=OLD,buf,2 ; c< x=OLD,buf,2 r=OLD,buf,2 ; c= x=OLD,buf,2 r=OLD,rch,3 ; c> x=OLD,xch,4 r=OLD,rch,3 ; E.AM! x=OLD,buf,2 r=OLD,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_EAM_EvVarRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.AM', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; T.M x=OLD,buf,2 r=OLD,buf,2 ; E.M x=OLD,buf,2 r=OLD,buf,2 ; E.AM x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; r= x=OLD,buf,2 r=OLD,buf,2 ; r> x=OLD,buf,2 r=OLD,epl,7 ; E.AM! x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_EAM_EvVarCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.AM', 8);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; T.M x=OLD,buf,2 r=OLD,buf,2 ; E.M x=OLD,buf,2 r=OLD,buf,2 ; E.AM x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; s= x=OLD,buf,2 r=OLD,sub,5 ; s> x=OLD,sxc,6 r=OLD,sub,5 ; r= x=OLD,sxc,6 r=OLD,sub,5 ; r> x=OLD,sxc,6 r=OLD,epl,7 ; E.AM! x=OLD,sxc,6 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_EAM_EvValRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.AM', 9);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; T.M x=OLD,buf,2 r=OLD,buf,2 ; E.M x=OLD,buf,2 r=OLD,buf,2 ; E.AM x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; r= x=OLD,buf,2 r=OLD,buf,2 ; r> x=OLD,buf,2 r=OLD,epl,7 ; E.AM! x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_EAM_EvValCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.AM', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; T.M x=OLD,buf,2 r=OLD,buf,2 ; E.M x=OLD,buf,2 r=OLD,buf,2 ; E.AM x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; s= x=OLD,buf,2 r=OLD,sub,5 ; s> x=OLD,sxc,6 r=OLD,sub,5 ; r= x=OLD,buf,2 r=OLD,sub,5 ; r> x=OLD,buf,2 r=OLD,epl,7 ; E.AM! x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_EAM_ChVVRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.AM', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; T.M x=OLD,buf,2 r=OLD,buf,2 ; E.M x=OLD,buf,2 r=OLD,buf,2 ; E.AM x=OLD,buf,2 r=OLD,buf,2 ; h< x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; r= x=OLD,buf,2 r=OLD,buf,2 ; r> x=OLD,buf,2 r=OLD,epl,7 ; h> x=OLD,buf,2 r=OLD,epl,7 ; hx x=OLD,buf,2 r=OLD,epl,7 ; E.AM! x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_EAM_ChVVCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.AM', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; T.M x=OLD,buf,2 r=OLD,buf,2 ; E.M x=OLD,buf,2 r=OLD,buf,2 ; E.AM x=OLD,buf,2 r=OLD,buf,2 ; h< x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; s= x=OLD,buf,2 r=OLD,sub,5 ; s> x=OLD,sxc,6 r=OLD,sub,5 ; r= x=OLD,sxc,6 r=OLD,sub,5 ; r> x=OLD,sxc,6 r=OLD,epl,7 ; h> x=OLD,sxc,6 r=OLD,epl,7 ; hx x=OLD,sxc,6 r=OLD,epl,7 ; E.AM! x=OLD,sxc,6 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_EAM_ChVLRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.AM', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; T.M x=OLD,buf,2 r=OLD,buf,2 ; E.M x=OLD,buf,2 r=OLD,buf,2 ; E.AM x=OLD,buf,2 r=OLD,buf,2 ; h< x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; r= x=OLD,buf,2 r=OLD,buf,2 ; r> x=OLD,buf,2 r=OLD,epl,7 ; h> x=OLD,buf,2 r=OLD,epl,7 ; hx x=OLD,buf,2 r=OLD,epl,7 ; E.AM! x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_EAM_ChVLCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.AM', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; T.M x=OLD,buf,2 r=OLD,buf,2 ; E.M x=OLD,buf,2 r=OLD,buf,2 ; E.AM x=OLD,buf,2 r=OLD,buf,2 ; h< x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; s= x=OLD,buf,2 r=OLD,sub,5 ; s> x=OLD,sxc,6 r=OLD,sub,5 ; r= x=OLD,buf,2 r=OLD,sub,5 ; r> x=OLD,buf,2 r=OLD,epl,7 ; h> x=OLD,buf,2 r=OLD,epl,7 ; hx x=OLD,buf,2 r=OLD,epl,7 ; E.AM! x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_EAM_ChLVRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.AM', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; T.M x=OLD,buf,2 r=OLD,buf,2 ; E.M x=OLD,buf,2 r=OLD,buf,2 ; E.AM x=OLD,buf,2 r=OLD,buf,2 ; h< x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; r= x=OLD,buf,2 r=OLD,buf,2 ; r> x=OLD,buf,2 r=OLD,epl,7 ; h> x=OLD,buf,2 r=OLD,epl,7 ; hx x=OLD,buf,2 r=OLD,epl,7 ; E.AM! x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_EAM_ChLVCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.AM', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; T.M x=OLD,buf,2 r=OLD,buf,2 ; E.M x=OLD,buf,2 r=OLD,buf,2 ; E.AM x=OLD,buf,2 r=OLD,buf,2 ; h< x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; s= x=OLD,buf,2 r=OLD,sub,5 ; s> x=OLD,sxc,6 r=OLD,sub,5 ; r= x=OLD,sxc,6 r=OLD,sub,5 ; r> x=OLD,sxc,6 r=OLD,epl,7 ; h> x=OLD,sxc,6 r=OLD,epl,7 ; hx x=OLD,buf,2 r=OLD,epl,7 ; E.AM! x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_EAM_ChLLRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.AM', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; T.M x=OLD,buf,2 r=OLD,buf,2 ; E.M x=OLD,buf,2 r=OLD,buf,2 ; E.AM x=OLD,buf,2 r=OLD,buf,2 ; h< x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; r= x=OLD,buf,2 r=OLD,buf,2 ; r> x=OLD,buf,2 r=OLD,epl,7 ; h> x=OLD,buf,2 r=OLD,epl,7 ; hx x=OLD,buf,2 r=OLD,epl,7 ; E.AM! x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mod_EAM_ChLLCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(3, 'E.AM', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf,2 r=OLD,buf,2 ; T.M x=OLD,buf,2 r=OLD,buf,2 ; E.M x=OLD,buf,2 r=OLD,buf,2 ; E.AM x=OLD,buf,2 r=OLD,buf,2 ; h< x=OLD,buf,2 r=OLD,buf,2 ; r< x=OLD,buf,2 r=OLD,buf,2 ; s< x=OLD,buf,2 r=OLD,buf,2 ; s= x=OLD,buf,2 r=OLD,sub,5 ; s> x=OLD,sxc,6 r=OLD,sub,5 ; r= x=OLD,buf,2 r=OLD,sub,5 ; r> x=OLD,buf,2 r=OLD,epl,7 ; h> x=OLD,buf,2 r=OLD,epl,7 ; hx x=OLD,buf,2 r=OLD,epl,7 ; E.AM! x=OLD,buf,2 r=OLD,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_TR_TPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'T.R', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; T.R x=OLD,buf,2 r=REN,buf,2 ; t< x=OLD,buf,2 r=REN,buf,2 ; t= x=OLD,buf,2 r=REN,rch,3 ; t> x=OLD,xch,4 r=REN,rch,3 ; tx x=OLD,xch,4 r=REN,rch,3 ; T.R! x=OLD,xch,4 r=REN,rch,3 ; E.R x=OLD,xch,4 r=REN,rch,3 ; E.AR x=OLD,xch,4 r=REN,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_TR_TPVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'T.R', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; T.R x=OLD,buf,2 r=REN,buf,2 ; t< x=OLD,buf,2 r=REN,buf,2 ; t= x=OLD,buf,2 r=REN,rch,3 ; t> x=OLD,xch,4 r=REN,rch,3 ; tx x=OLD,buf,2 r=REN,rch,3 ; T.R! x=OLD,buf,2 r=REN,rch,3 ; E.R x=OLD,buf,2 r=REN,rch,3 ; E.AR x=OLD,buf,2 r=REN,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_TR_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'T.R', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; T.R x=OLD,buf,2 r=REN,buf,2 ; c< x=OLD,buf,2 r=REN,buf,2 ; c= x=OLD,buf,2 r=REN,rch,3 ; c> x=OLD,xch,4 r=REN,rch,3 ; T.R! x=OLD,xch,4 r=REN,rch,3 ; E.R x=OLD,xch,4 r=REN,rch,3 ; E.AR x=OLD,xch,4 r=REN,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_TR_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'T.R', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; T.R x=OLD,buf,2 r=REN,buf,2 ; c< x=OLD,buf,2 r=REN,buf,2 ; c= x=OLD,buf,2 r=REN,rch,3 ; c> x=OLD,xch,4 r=REN,rch,3 ; T.R! x=OLD,buf,2 r=REN,rch,3 ; E.R x=OLD,buf,2 r=REN,rch,3 ; E.AR x=OLD,buf,2 r=REN,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_TR_EvVarRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'T.R', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; T.R x=OLD,buf,2 r=REN,buf,2 ; r< x=OLD,buf,2 r=REN,buf,2 ; s< x=OLD,buf,2 r=REN,buf,2 ; r= x=OLD,buf,2 r=REN,buf,2 ; r> x=OLD,buf,2 r=REN,epl,7 ; T.R! x=OLD,buf,2 r=REN,epl,7 ; E.R x=OLD,buf,2 r=REN,epl,7 ; E.AR x=OLD,buf,2 r=REN,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_TR_EvVarCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'T.R', 8);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; T.R x=OLD,buf,2 r=REN,buf,2 ; r< x=OLD,buf,2 r=REN,buf,2 ; s< x=OLD,buf,2 r=REN,buf,2 ; s= x=OLD,buf,2 r=REN,sub,5 ; s> x=OLD,sxc,6 r=REN,sub,5 ; r= x=OLD,sxc,6 r=REN,sub,5 ; r> x=OLD,sxc,6 r=REN,epl,7 ; T.R! x=OLD,sxc,6 r=REN,epl,7 ; E.R x=OLD,sxc,6 r=REN,epl,7 ; E.AR x=OLD,sxc,6 r=REN,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_TR_EvValRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'T.R', 9);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; T.R x=OLD,buf,2 r=REN,buf,2 ; r< x=OLD,buf,2 r=REN,buf,2 ; s< x=OLD,buf,2 r=REN,buf,2 ; r= x=OLD,buf,2 r=REN,buf,2 ; r> x=OLD,buf,2 r=REN,epl,7 ; T.R! x=OLD,buf,2 r=REN,epl,7 ; E.R x=OLD,buf,2 r=REN,epl,7 ; E.AR x=OLD,buf,2 r=REN,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_TR_EvValCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'T.R', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; T.R x=OLD,buf,2 r=REN,buf,2 ; r< x=OLD,buf,2 r=REN,buf,2 ; s< x=OLD,buf,2 r=REN,buf,2 ; s= x=OLD,buf,2 r=REN,sub,5 ; s> x=OLD,sxc,6 r=REN,sub,5 ; r= x=OLD,buf,2 r=REN,sub,5 ; r> x=OLD,buf,2 r=REN,epl,7 ; T.R! x=OLD,buf,2 r=REN,epl,7 ; E.R x=OLD,buf,2 r=REN,epl,7 ; E.AR x=OLD,buf,2 r=REN,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_EBR_TPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.BR', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; t< x=OLD,buf,2 r=REN,buf,2 ; t= x=OLD,buf,2 r=REN,rch,3 ; t> x=OLD,xch,4 r=REN,rch,3 ; tx x=OLD,xch,4 r=REN,rch,3 ; E.BR! x=OLD,xch,4 r=REN,rch,3 ; T.R x=OLD,xch,4 r=REN,rch,3 ; E.R x=OLD,xch,4 r=REN,rch,3 ; E.AR x=OLD,xch,4 r=REN,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_EBR_TPVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.BR', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; t< x=OLD,buf,2 r=REN,buf,2 ; t= x=OLD,buf,2 r=REN,rch,3 ; t> x=OLD,xch,4 r=REN,rch,3 ; tx x=OLD,buf,2 r=REN,rch,3 ; E.BR! x=OLD,buf,2 r=REN,rch,3 ; T.R x=OLD,buf,2 r=REN,rch,3 ; E.R x=OLD,buf,2 r=REN,rch,3 ; E.AR x=OLD,buf,2 r=REN,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_EBR_EPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.BR', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; e< x=OLD,buf,2 r=REN,buf,2 ; e= x=OLD,buf,2 r=REN,rch,3 ; e> x=OLD,xch,4 r=REN,rch,3 ; ex x=OLD,xch,4 r=REN,rch,3 ; E.BR! x=OLD,xch,4 r=REN,rch,3 ; T.R x=OLD,xch,4 r=REN,rch,3 ; E.R x=OLD,xch,4 r=REN,rch,3 ; E.AR x=OLD,xch,4 r=REN,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_EBR_EPVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.BR', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; e< x=OLD,buf,2 r=REN,buf,2 ; e= x=OLD,buf,2 r=REN,rch,3 ; e> x=OLD,xch,4 r=REN,rch,3 ; ex x=OLD,buf,2 r=REN,rch,3 ; E.BR! x=OLD,buf,2 r=REN,rch,3 ; T.R x=OLD,buf,2 r=REN,rch,3 ; E.R x=OLD,buf,2 r=REN,rch,3 ; E.AR x=OLD,buf,2 r=REN,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_EBR_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.BR', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; c< x=OLD,buf,2 r=REN,buf,2 ; c= x=OLD,buf,2 r=REN,rch,3 ; c> x=OLD,xch,4 r=REN,rch,3 ; E.BR! x=OLD,xch,4 r=REN,rch,3 ; T.R x=OLD,xch,4 r=REN,rch,3 ; E.R x=OLD,xch,4 r=REN,rch,3 ; E.AR x=OLD,xch,4 r=REN,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_EBR_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.BR', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; c< x=OLD,buf,2 r=REN,buf,2 ; c= x=OLD,buf,2 r=REN,rch,3 ; c> x=OLD,xch,4 r=REN,rch,3 ; E.BR! x=OLD,buf,2 r=REN,rch,3 ; T.R x=OLD,buf,2 r=REN,rch,3 ; E.R x=OLD,buf,2 r=REN,rch,3 ; E.AR x=OLD,buf,2 r=REN,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_EBR_EvVarRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.BR', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; r< x=OLD,buf,2 r=REN,buf,2 ; s< x=OLD,buf,2 r=REN,buf,2 ; r= x=OLD,buf,2 r=REN,buf,2 ; r> x=OLD,buf,2 r=REN,epl,7 ; E.BR! x=OLD,buf,2 r=REN,epl,7 ; T.R x=OLD,buf,2 r=REN,epl,7 ; E.R x=OLD,buf,2 r=REN,epl,7 ; E.AR x=OLD,buf,2 r=REN,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_EBR_EvVarCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.BR', 8);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; r< x=OLD,buf,2 r=REN,buf,2 ; s< x=OLD,buf,2 r=REN,buf,2 ; s= x=OLD,buf,2 r=REN,sub,5 ; s> x=OLD,sxc,6 r=REN,sub,5 ; r= x=OLD,sxc,6 r=REN,sub,5 ; r> x=OLD,sxc,6 r=REN,epl,7 ; E.BR! x=OLD,sxc,6 r=REN,epl,7 ; T.R x=OLD,sxc,6 r=REN,epl,7 ; E.R x=OLD,sxc,6 r=REN,epl,7 ; E.AR x=OLD,sxc,6 r=REN,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_EBR_EvValRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.BR', 9);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; r< x=OLD,buf,2 r=REN,buf,2 ; s< x=OLD,buf,2 r=REN,buf,2 ; r= x=OLD,buf,2 r=REN,buf,2 ; r> x=OLD,buf,2 r=REN,epl,7 ; E.BR! x=OLD,buf,2 r=REN,epl,7 ; T.R x=OLD,buf,2 r=REN,epl,7 ; E.R x=OLD,buf,2 r=REN,epl,7 ; E.AR x=OLD,buf,2 r=REN,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_EBR_EvValCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.BR', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; r< x=OLD,buf,2 r=REN,buf,2 ; s< x=OLD,buf,2 r=REN,buf,2 ; s= x=OLD,buf,2 r=REN,sub,5 ; s> x=OLD,sxc,6 r=REN,sub,5 ; r= x=OLD,buf,2 r=REN,sub,5 ; r> x=OLD,buf,2 r=REN,epl,7 ; E.BR! x=OLD,buf,2 r=REN,epl,7 ; T.R x=OLD,buf,2 r=REN,epl,7 ; E.R x=OLD,buf,2 r=REN,epl,7 ; E.AR x=OLD,buf,2 r=REN,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_EBR_ChVVRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.BR', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; h< x=OLD,buf,2 r=REN,buf,2 ; r< x=OLD,buf,2 r=REN,buf,2 ; s< x=OLD,buf,2 r=REN,buf,2 ; r= x=OLD,buf,2 r=REN,buf,2 ; r> x=OLD,buf,2 r=REN,epl,7 ; h> x=OLD,buf,2 r=REN,epl,7 ; hx x=OLD,buf,2 r=REN,epl,7 ; E.BR! x=OLD,buf,2 r=REN,epl,7 ; T.R x=OLD,buf,2 r=REN,epl,7 ; E.R x=OLD,buf,2 r=REN,epl,7 ; E.AR x=OLD,buf,2 r=REN,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_EBR_ChVVCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.BR', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; h< x=OLD,buf,2 r=REN,buf,2 ; r< x=OLD,buf,2 r=REN,buf,2 ; s< x=OLD,buf,2 r=REN,buf,2 ; s= x=OLD,buf,2 r=REN,sub,5 ; s> x=OLD,sxc,6 r=REN,sub,5 ; r= x=OLD,sxc,6 r=REN,sub,5 ; r> x=OLD,sxc,6 r=REN,epl,7 ; h> x=OLD,sxc,6 r=REN,epl,7 ; hx x=OLD,sxc,6 r=REN,epl,7 ; E.BR! x=OLD,sxc,6 r=REN,epl,7 ; T.R x=OLD,sxc,6 r=REN,epl,7 ; E.R x=OLD,sxc,6 r=REN,epl,7 ; E.AR x=OLD,sxc,6 r=REN,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_EBR_ChVLRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.BR', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; h< x=OLD,buf,2 r=REN,buf,2 ; r< x=OLD,buf,2 r=REN,buf,2 ; s< x=OLD,buf,2 r=REN,buf,2 ; r= x=OLD,buf,2 r=REN,buf,2 ; r> x=OLD,buf,2 r=REN,epl,7 ; h> x=OLD,buf,2 r=REN,epl,7 ; hx x=OLD,buf,2 r=REN,epl,7 ; E.BR! x=OLD,buf,2 r=REN,epl,7 ; T.R x=OLD,buf,2 r=REN,epl,7 ; E.R x=OLD,buf,2 r=REN,epl,7 ; E.AR x=OLD,buf,2 r=REN,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_EBR_ChVLCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.BR', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; h< x=OLD,buf,2 r=REN,buf,2 ; r< x=OLD,buf,2 r=REN,buf,2 ; s< x=OLD,buf,2 r=REN,buf,2 ; s= x=OLD,buf,2 r=REN,sub,5 ; s> x=OLD,sxc,6 r=REN,sub,5 ; r= x=OLD,buf,2 r=REN,sub,5 ; r> x=OLD,buf,2 r=REN,epl,7 ; h> x=OLD,buf,2 r=REN,epl,7 ; hx x=OLD,buf,2 r=REN,epl,7 ; E.BR! x=OLD,buf,2 r=REN,epl,7 ; T.R x=OLD,buf,2 r=REN,epl,7 ; E.R x=OLD,buf,2 r=REN,epl,7 ; E.AR x=OLD,buf,2 r=REN,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_EBR_ChLVRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.BR', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; h< x=OLD,buf,2 r=REN,buf,2 ; r< x=OLD,buf,2 r=REN,buf,2 ; s< x=OLD,buf,2 r=REN,buf,2 ; r= x=OLD,buf,2 r=REN,buf,2 ; r> x=OLD,buf,2 r=REN,epl,7 ; h> x=OLD,buf,2 r=REN,epl,7 ; hx x=OLD,buf,2 r=REN,epl,7 ; E.BR! x=OLD,buf,2 r=REN,epl,7 ; T.R x=OLD,buf,2 r=REN,epl,7 ; E.R x=OLD,buf,2 r=REN,epl,7 ; E.AR x=OLD,buf,2 r=REN,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_EBR_ChLVCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.BR', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; h< x=OLD,buf,2 r=REN,buf,2 ; r< x=OLD,buf,2 r=REN,buf,2 ; s< x=OLD,buf,2 r=REN,buf,2 ; s= x=OLD,buf,2 r=REN,sub,5 ; s> x=OLD,sxc,6 r=REN,sub,5 ; r= x=OLD,sxc,6 r=REN,sub,5 ; r> x=OLD,sxc,6 r=REN,epl,7 ; h> x=OLD,sxc,6 r=REN,epl,7 ; hx x=OLD,buf,2 r=REN,epl,7 ; E.BR! x=OLD,buf,2 r=REN,epl,7 ; T.R x=OLD,buf,2 r=REN,epl,7 ; E.R x=OLD,buf,2 r=REN,epl,7 ; E.AR x=OLD,buf,2 r=REN,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_EBR_ChLLRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.BR', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; h< x=OLD,buf,2 r=REN,buf,2 ; r< x=OLD,buf,2 r=REN,buf,2 ; s< x=OLD,buf,2 r=REN,buf,2 ; r= x=OLD,buf,2 r=REN,buf,2 ; r> x=OLD,buf,2 r=REN,epl,7 ; h> x=OLD,buf,2 r=REN,epl,7 ; hx x=OLD,buf,2 r=REN,epl,7 ; E.BR! x=OLD,buf,2 r=REN,epl,7 ; T.R x=OLD,buf,2 r=REN,epl,7 ; E.R x=OLD,buf,2 r=REN,epl,7 ; E.AR x=OLD,buf,2 r=REN,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_EBR_ChLLCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.BR', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; h< x=OLD,buf,2 r=REN,buf,2 ; r< x=OLD,buf,2 r=REN,buf,2 ; s< x=OLD,buf,2 r=REN,buf,2 ; s= x=OLD,buf,2 r=REN,sub,5 ; s> x=OLD,sxc,6 r=REN,sub,5 ; r= x=OLD,buf,2 r=REN,sub,5 ; r> x=OLD,buf,2 r=REN,epl,7 ; h> x=OLD,buf,2 r=REN,epl,7 ; hx x=OLD,buf,2 r=REN,epl,7 ; E.BR! x=OLD,buf,2 r=REN,epl,7 ; T.R x=OLD,buf,2 r=REN,epl,7 ; E.R x=OLD,buf,2 r=REN,epl,7 ; E.AR x=OLD,buf,2 r=REN,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_ER_TPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.R', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; T.R x=OLD,buf,2 r=REN,buf,2 ; E.R x=OLD,buf,2 r=REN,buf,2 ; t< x=OLD,buf,2 r=REN,buf,2 ; t= x=OLD,buf,2 r=REN,rch,3 ; t> x=OLD,xch,4 r=REN,rch,3 ; tx x=OLD,xch,4 r=REN,rch,3 ; E.R! x=OLD,xch,4 r=REN,rch,3 ; E.AR x=OLD,xch,4 r=REN,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_ER_TPVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.R', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; T.R x=OLD,buf,2 r=REN,buf,2 ; E.R x=OLD,buf,2 r=REN,buf,2 ; t< x=OLD,buf,2 r=REN,buf,2 ; t= x=OLD,buf,2 r=REN,rch,3 ; t> x=OLD,xch,4 r=REN,rch,3 ; tx x=OLD,buf,2 r=REN,rch,3 ; E.R! x=OLD,buf,2 r=REN,rch,3 ; E.AR x=OLD,buf,2 r=REN,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_ER_EPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.R', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; T.R x=OLD,buf,2 r=REN,buf,2 ; E.R x=OLD,buf,2 r=REN,buf,2 ; e< x=OLD,buf,2 r=REN,buf,2 ; e= x=OLD,buf,2 r=REN,rch,3 ; e> x=OLD,xch,4 r=REN,rch,3 ; ex x=OLD,xch,4 r=REN,rch,3 ; E.R! x=OLD,xch,4 r=REN,rch,3 ; E.AR x=OLD,xch,4 r=REN,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_ER_EPVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.R', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; T.R x=OLD,buf,2 r=REN,buf,2 ; E.R x=OLD,buf,2 r=REN,buf,2 ; e< x=OLD,buf,2 r=REN,buf,2 ; e= x=OLD,buf,2 r=REN,rch,3 ; e> x=OLD,xch,4 r=REN,rch,3 ; ex x=OLD,buf,2 r=REN,rch,3 ; E.R! x=OLD,buf,2 r=REN,rch,3 ; E.AR x=OLD,buf,2 r=REN,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_ER_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.R', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; T.R x=OLD,buf,2 r=REN,buf,2 ; E.R x=OLD,buf,2 r=REN,buf,2 ; c< x=OLD,buf,2 r=REN,buf,2 ; c= x=OLD,buf,2 r=REN,rch,3 ; c> x=OLD,xch,4 r=REN,rch,3 ; E.R! x=OLD,xch,4 r=REN,rch,3 ; E.AR x=OLD,xch,4 r=REN,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_ER_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.R', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; T.R x=OLD,buf,2 r=REN,buf,2 ; E.R x=OLD,buf,2 r=REN,buf,2 ; c< x=OLD,buf,2 r=REN,buf,2 ; c= x=OLD,buf,2 r=REN,rch,3 ; c> x=OLD,xch,4 r=REN,rch,3 ; E.R! x=OLD,buf,2 r=REN,rch,3 ; E.AR x=OLD,buf,2 r=REN,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_ER_EvVarRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.R', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; T.R x=OLD,buf,2 r=REN,buf,2 ; E.R x=OLD,buf,2 r=REN,buf,2 ; r< x=OLD,buf,2 r=REN,buf,2 ; s< x=OLD,buf,2 r=REN,buf,2 ; r= x=OLD,buf,2 r=REN,buf,2 ; r> x=OLD,buf,2 r=REN,epl,7 ; E.R! x=OLD,buf,2 r=REN,epl,7 ; E.AR x=OLD,buf,2 r=REN,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_ER_EvVarCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.R', 8);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; T.R x=OLD,buf,2 r=REN,buf,2 ; E.R x=OLD,buf,2 r=REN,buf,2 ; r< x=OLD,buf,2 r=REN,buf,2 ; s< x=OLD,buf,2 r=REN,buf,2 ; s= x=OLD,buf,2 r=REN,sub,5 ; s> x=OLD,sxc,6 r=REN,sub,5 ; r= x=OLD,sxc,6 r=REN,sub,5 ; r> x=OLD,sxc,6 r=REN,epl,7 ; E.R! x=OLD,sxc,6 r=REN,epl,7 ; E.AR x=OLD,sxc,6 r=REN,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_ER_EvValRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.R', 9);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; T.R x=OLD,buf,2 r=REN,buf,2 ; E.R x=OLD,buf,2 r=REN,buf,2 ; r< x=OLD,buf,2 r=REN,buf,2 ; s< x=OLD,buf,2 r=REN,buf,2 ; r= x=OLD,buf,2 r=REN,buf,2 ; r> x=OLD,buf,2 r=REN,epl,7 ; E.R! x=OLD,buf,2 r=REN,epl,7 ; E.AR x=OLD,buf,2 r=REN,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_ER_EvValCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.R', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; T.R x=OLD,buf,2 r=REN,buf,2 ; E.R x=OLD,buf,2 r=REN,buf,2 ; r< x=OLD,buf,2 r=REN,buf,2 ; s< x=OLD,buf,2 r=REN,buf,2 ; s= x=OLD,buf,2 r=REN,sub,5 ; s> x=OLD,sxc,6 r=REN,sub,5 ; r= x=OLD,buf,2 r=REN,sub,5 ; r> x=OLD,buf,2 r=REN,epl,7 ; E.R! x=OLD,buf,2 r=REN,epl,7 ; E.AR x=OLD,buf,2 r=REN,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_ER_ChVVRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.R', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; T.R x=OLD,buf,2 r=REN,buf,2 ; E.R x=OLD,buf,2 r=REN,buf,2 ; h< x=OLD,buf,2 r=REN,buf,2 ; r< x=OLD,buf,2 r=REN,buf,2 ; s< x=OLD,buf,2 r=REN,buf,2 ; r= x=OLD,buf,2 r=REN,buf,2 ; r> x=OLD,buf,2 r=REN,epl,7 ; h> x=OLD,buf,2 r=REN,epl,7 ; hx x=OLD,buf,2 r=REN,epl,7 ; E.R! x=OLD,buf,2 r=REN,epl,7 ; E.AR x=OLD,buf,2 r=REN,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_ER_ChVVCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.R', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; T.R x=OLD,buf,2 r=REN,buf,2 ; E.R x=OLD,buf,2 r=REN,buf,2 ; h< x=OLD,buf,2 r=REN,buf,2 ; r< x=OLD,buf,2 r=REN,buf,2 ; s< x=OLD,buf,2 r=REN,buf,2 ; s= x=OLD,buf,2 r=REN,sub,5 ; s> x=OLD,sxc,6 r=REN,sub,5 ; r= x=OLD,sxc,6 r=REN,sub,5 ; r> x=OLD,sxc,6 r=REN,epl,7 ; h> x=OLD,sxc,6 r=REN,epl,7 ; hx x=OLD,sxc,6 r=REN,epl,7 ; E.R! x=OLD,sxc,6 r=REN,epl,7 ; E.AR x=OLD,sxc,6 r=REN,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_ER_ChVLRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.R', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; T.R x=OLD,buf,2 r=REN,buf,2 ; E.R x=OLD,buf,2 r=REN,buf,2 ; h< x=OLD,buf,2 r=REN,buf,2 ; r< x=OLD,buf,2 r=REN,buf,2 ; s< x=OLD,buf,2 r=REN,buf,2 ; r= x=OLD,buf,2 r=REN,buf,2 ; r> x=OLD,buf,2 r=REN,epl,7 ; h> x=OLD,buf,2 r=REN,epl,7 ; hx x=OLD,buf,2 r=REN,epl,7 ; E.R! x=OLD,buf,2 r=REN,epl,7 ; E.AR x=OLD,buf,2 r=REN,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_ER_ChVLCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.R', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; T.R x=OLD,buf,2 r=REN,buf,2 ; E.R x=OLD,buf,2 r=REN,buf,2 ; h< x=OLD,buf,2 r=REN,buf,2 ; r< x=OLD,buf,2 r=REN,buf,2 ; s< x=OLD,buf,2 r=REN,buf,2 ; s= x=OLD,buf,2 r=REN,sub,5 ; s> x=OLD,sxc,6 r=REN,sub,5 ; r= x=OLD,buf,2 r=REN,sub,5 ; r> x=OLD,buf,2 r=REN,epl,7 ; h> x=OLD,buf,2 r=REN,epl,7 ; hx x=OLD,buf,2 r=REN,epl,7 ; E.R! x=OLD,buf,2 r=REN,epl,7 ; E.AR x=OLD,buf,2 r=REN,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_ER_ChLVRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.R', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; T.R x=OLD,buf,2 r=REN,buf,2 ; E.R x=OLD,buf,2 r=REN,buf,2 ; h< x=OLD,buf,2 r=REN,buf,2 ; r< x=OLD,buf,2 r=REN,buf,2 ; s< x=OLD,buf,2 r=REN,buf,2 ; r= x=OLD,buf,2 r=REN,buf,2 ; r> x=OLD,buf,2 r=REN,epl,7 ; h> x=OLD,buf,2 r=REN,epl,7 ; hx x=OLD,buf,2 r=REN,epl,7 ; E.R! x=OLD,buf,2 r=REN,epl,7 ; E.AR x=OLD,buf,2 r=REN,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_ER_ChLVCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.R', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; T.R x=OLD,buf,2 r=REN,buf,2 ; E.R x=OLD,buf,2 r=REN,buf,2 ; h< x=OLD,buf,2 r=REN,buf,2 ; r< x=OLD,buf,2 r=REN,buf,2 ; s< x=OLD,buf,2 r=REN,buf,2 ; s= x=OLD,buf,2 r=REN,sub,5 ; s> x=OLD,sxc,6 r=REN,sub,5 ; r= x=OLD,sxc,6 r=REN,sub,5 ; r> x=OLD,sxc,6 r=REN,epl,7 ; h> x=OLD,sxc,6 r=REN,epl,7 ; hx x=OLD,buf,2 r=REN,epl,7 ; E.R! x=OLD,buf,2 r=REN,epl,7 ; E.AR x=OLD,buf,2 r=REN,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_ER_ChLLRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.R', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; T.R x=OLD,buf,2 r=REN,buf,2 ; E.R x=OLD,buf,2 r=REN,buf,2 ; h< x=OLD,buf,2 r=REN,buf,2 ; r< x=OLD,buf,2 r=REN,buf,2 ; s< x=OLD,buf,2 r=REN,buf,2 ; r= x=OLD,buf,2 r=REN,buf,2 ; r> x=OLD,buf,2 r=REN,epl,7 ; h> x=OLD,buf,2 r=REN,epl,7 ; hx x=OLD,buf,2 r=REN,epl,7 ; E.R! x=OLD,buf,2 r=REN,epl,7 ; E.AR x=OLD,buf,2 r=REN,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_ER_ChLLCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.R', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; T.R x=OLD,buf,2 r=REN,buf,2 ; E.R x=OLD,buf,2 r=REN,buf,2 ; h< x=OLD,buf,2 r=REN,buf,2 ; r< x=OLD,buf,2 r=REN,buf,2 ; s< x=OLD,buf,2 r=REN,buf,2 ; s= x=OLD,buf,2 r=REN,sub,5 ; s> x=OLD,sxc,6 r=REN,sub,5 ; r= x=OLD,buf,2 r=REN,sub,5 ; r> x=OLD,buf,2 r=REN,epl,7 ; h> x=OLD,buf,2 r=REN,epl,7 ; hx x=OLD,buf,2 r=REN,epl,7 ; E.R! x=OLD,buf,2 r=REN,epl,7 ; E.AR x=OLD,buf,2 r=REN,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_EAR_TPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.AR', 1);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; T.R x=OLD,buf,2 r=REN,buf,2 ; E.R x=OLD,buf,2 r=REN,buf,2 ; E.AR x=OLD,buf,2 r=REN,buf,2 ; t< x=OLD,buf,2 r=REN,buf,2 ; t= x=OLD,buf,2 r=REN,rch,3 ; t> x=OLD,xch,4 r=REN,rch,3 ; tx x=OLD,xch,4 r=REN,rch,3 ; E.AR! x=OLD,xch,4 r=REN,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_EAR_TPVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.AR', 2);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; T.R x=OLD,buf,2 r=REN,buf,2 ; E.R x=OLD,buf,2 r=REN,buf,2 ; E.AR x=OLD,buf,2 r=REN,buf,2 ; t< x=OLD,buf,2 r=REN,buf,2 ; t= x=OLD,buf,2 r=REN,rch,3 ; t> x=OLD,xch,4 r=REN,rch,3 ; tx x=OLD,buf,2 r=REN,rch,3 ; E.AR! x=OLD,buf,2 r=REN,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_EAR_EPVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.AR', 3);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; T.R x=OLD,buf,2 r=REN,buf,2 ; E.R x=OLD,buf,2 r=REN,buf,2 ; E.AR x=OLD,buf,2 r=REN,buf,2 ; e< x=OLD,buf,2 r=REN,buf,2 ; e= x=OLD,buf,2 r=REN,rch,3 ; e> x=OLD,xch,4 r=REN,rch,3 ; ex x=OLD,xch,4 r=REN,rch,3 ; E.AR! x=OLD,xch,4 r=REN,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_EAR_EPVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.AR', 4);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; T.R x=OLD,buf,2 r=REN,buf,2 ; E.R x=OLD,buf,2 r=REN,buf,2 ; E.AR x=OLD,buf,2 r=REN,buf,2 ; e< x=OLD,buf,2 r=REN,buf,2 ; e= x=OLD,buf,2 r=REN,rch,3 ; e> x=OLD,xch,4 r=REN,rch,3 ; ex x=OLD,buf,2 r=REN,rch,3 ; E.AR! x=OLD,buf,2 r=REN,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_EAR_CuVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.AR', 5);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; T.R x=OLD,buf,2 r=REN,buf,2 ; E.R x=OLD,buf,2 r=REN,buf,2 ; E.AR x=OLD,buf,2 r=REN,buf,2 ; c< x=OLD,buf,2 r=REN,buf,2 ; c= x=OLD,buf,2 r=REN,rch,3 ; c> x=OLD,xch,4 r=REN,rch,3 ; E.AR! x=OLD,xch,4 r=REN,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_EAR_CuVal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.AR', 6);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; T.R x=OLD,buf,2 r=REN,buf,2 ; E.R x=OLD,buf,2 r=REN,buf,2 ; E.AR x=OLD,buf,2 r=REN,buf,2 ; c< x=OLD,buf,2 r=REN,buf,2 ; c= x=OLD,buf,2 r=REN,rch,3 ; c> x=OLD,xch,4 r=REN,rch,3 ; E.AR! x=OLD,buf,2 r=REN,rch,3');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_EAR_EvVarRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.AR', 7);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; T.R x=OLD,buf,2 r=REN,buf,2 ; E.R x=OLD,buf,2 r=REN,buf,2 ; E.AR x=OLD,buf,2 r=REN,buf,2 ; r< x=OLD,buf,2 r=REN,buf,2 ; s< x=OLD,buf,2 r=REN,buf,2 ; r= x=OLD,buf,2 r=REN,buf,2 ; r> x=OLD,buf,2 r=REN,epl,7 ; E.AR! x=OLD,buf,2 r=REN,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_EAR_EvVarCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.AR', 8);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; T.R x=OLD,buf,2 r=REN,buf,2 ; E.R x=OLD,buf,2 r=REN,buf,2 ; E.AR x=OLD,buf,2 r=REN,buf,2 ; r< x=OLD,buf,2 r=REN,buf,2 ; s< x=OLD,buf,2 r=REN,buf,2 ; s= x=OLD,buf,2 r=REN,sub,5 ; s> x=OLD,sxc,6 r=REN,sub,5 ; r= x=OLD,sxc,6 r=REN,sub,5 ; r> x=OLD,sxc,6 r=REN,epl,7 ; E.AR! x=OLD,sxc,6 r=REN,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_EAR_EvValRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.AR', 9);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; T.R x=OLD,buf,2 r=REN,buf,2 ; E.R x=OLD,buf,2 r=REN,buf,2 ; E.AR x=OLD,buf,2 r=REN,buf,2 ; r< x=OLD,buf,2 r=REN,buf,2 ; s< x=OLD,buf,2 r=REN,buf,2 ; r= x=OLD,buf,2 r=REN,buf,2 ; r> x=OLD,buf,2 r=REN,epl,7 ; E.AR! x=OLD,buf,2 r=REN,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_EAR_EvValCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.AR', 10);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; T.R x=OLD,buf,2 r=REN,buf,2 ; E.R x=OLD,buf,2 r=REN,buf,2 ; E.AR x=OLD,buf,2 r=REN,buf,2 ; r< x=OLD,buf,2 r=REN,buf,2 ; s< x=OLD,buf,2 r=REN,buf,2 ; s= x=OLD,buf,2 r=REN,sub,5 ; s> x=OLD,sxc,6 r=REN,sub,5 ; r= x=OLD,buf,2 r=REN,sub,5 ; r> x=OLD,buf,2 r=REN,epl,7 ; E.AR! x=OLD,buf,2 r=REN,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_EAR_ChVVRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.AR', 11);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; T.R x=OLD,buf,2 r=REN,buf,2 ; E.R x=OLD,buf,2 r=REN,buf,2 ; E.AR x=OLD,buf,2 r=REN,buf,2 ; h< x=OLD,buf,2 r=REN,buf,2 ; r< x=OLD,buf,2 r=REN,buf,2 ; s< x=OLD,buf,2 r=REN,buf,2 ; r= x=OLD,buf,2 r=REN,buf,2 ; r> x=OLD,buf,2 r=REN,epl,7 ; h> x=OLD,buf,2 r=REN,epl,7 ; hx x=OLD,buf,2 r=REN,epl,7 ; E.AR! x=OLD,buf,2 r=REN,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_EAR_ChVVCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.AR', 12);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; T.R x=OLD,buf,2 r=REN,buf,2 ; E.R x=OLD,buf,2 r=REN,buf,2 ; E.AR x=OLD,buf,2 r=REN,buf,2 ; h< x=OLD,buf,2 r=REN,buf,2 ; r< x=OLD,buf,2 r=REN,buf,2 ; s< x=OLD,buf,2 r=REN,buf,2 ; s= x=OLD,buf,2 r=REN,sub,5 ; s> x=OLD,sxc,6 r=REN,sub,5 ; r= x=OLD,sxc,6 r=REN,sub,5 ; r> x=OLD,sxc,6 r=REN,epl,7 ; h> x=OLD,sxc,6 r=REN,epl,7 ; hx x=OLD,sxc,6 r=REN,epl,7 ; E.AR! x=OLD,sxc,6 r=REN,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_EAR_ChVLRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.AR', 13);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; T.R x=OLD,buf,2 r=REN,buf,2 ; E.R x=OLD,buf,2 r=REN,buf,2 ; E.AR x=OLD,buf,2 r=REN,buf,2 ; h< x=OLD,buf,2 r=REN,buf,2 ; r< x=OLD,buf,2 r=REN,buf,2 ; s< x=OLD,buf,2 r=REN,buf,2 ; r= x=OLD,buf,2 r=REN,buf,2 ; r> x=OLD,buf,2 r=REN,epl,7 ; h> x=OLD,buf,2 r=REN,epl,7 ; hx x=OLD,buf,2 r=REN,epl,7 ; E.AR! x=OLD,buf,2 r=REN,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_EAR_ChVLCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.AR', 14);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; T.R x=OLD,buf,2 r=REN,buf,2 ; E.R x=OLD,buf,2 r=REN,buf,2 ; E.AR x=OLD,buf,2 r=REN,buf,2 ; h< x=OLD,buf,2 r=REN,buf,2 ; r< x=OLD,buf,2 r=REN,buf,2 ; s< x=OLD,buf,2 r=REN,buf,2 ; s= x=OLD,buf,2 r=REN,sub,5 ; s> x=OLD,sxc,6 r=REN,sub,5 ; r= x=OLD,buf,2 r=REN,sub,5 ; r> x=OLD,buf,2 r=REN,epl,7 ; h> x=OLD,buf,2 r=REN,epl,7 ; hx x=OLD,buf,2 r=REN,epl,7 ; E.AR! x=OLD,buf,2 r=REN,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_EAR_ChLVRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.AR', 15);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; T.R x=OLD,buf,2 r=REN,buf,2 ; E.R x=OLD,buf,2 r=REN,buf,2 ; E.AR x=OLD,buf,2 r=REN,buf,2 ; h< x=OLD,buf,2 r=REN,buf,2 ; r< x=OLD,buf,2 r=REN,buf,2 ; s< x=OLD,buf,2 r=REN,buf,2 ; r= x=OLD,buf,2 r=REN,buf,2 ; r> x=OLD,buf,2 r=REN,epl,7 ; h> x=OLD,buf,2 r=REN,epl,7 ; hx x=OLD,buf,2 r=REN,epl,7 ; E.AR! x=OLD,buf,2 r=REN,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_EAR_ChLVCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.AR', 16);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; T.R x=OLD,buf,2 r=REN,buf,2 ; E.R x=OLD,buf,2 r=REN,buf,2 ; E.AR x=OLD,buf,2 r=REN,buf,2 ; h< x=OLD,buf,2 r=REN,buf,2 ; r< x=OLD,buf,2 r=REN,buf,2 ; s< x=OLD,buf,2 r=REN,buf,2 ; s= x=OLD,buf,2 r=REN,sub,5 ; s> x=OLD,sxc,6 r=REN,sub,5 ; r= x=OLD,sxc,6 r=REN,sub,5 ; r> x=OLD,sxc,6 r=REN,epl,7 ; h> x=OLD,sxc,6 r=REN,epl,7 ; hx x=OLD,buf,2 r=REN,epl,7 ; E.AR! x=OLD,buf,2 r=REN,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_EAR_ChLLRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.AR', 17);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; T.R x=OLD,buf,2 r=REN,buf,2 ; E.R x=OLD,buf,2 r=REN,buf,2 ; E.AR x=OLD,buf,2 r=REN,buf,2 ; h< x=OLD,buf,2 r=REN,buf,2 ; r< x=OLD,buf,2 r=REN,buf,2 ; s< x=OLD,buf,2 r=REN,buf,2 ; r= x=OLD,buf,2 r=REN,buf,2 ; r> x=OLD,buf,2 r=REN,epl,7 ; h> x=OLD,buf,2 r=REN,epl,7 ; hx x=OLD,buf,2 r=REN,epl,7 ; E.AR! x=OLD,buf,2 r=REN,epl,7');
        Observer.Verify();
    end;

    [Test]
    procedure S_Ren_EAR_ChLLCh()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(4, 'E.AR', 18);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf,2 r=REN,buf,2 ; T.R x=OLD,buf,2 r=REN,buf,2 ; E.R x=OLD,buf,2 r=REN,buf,2 ; E.AR x=OLD,buf,2 r=REN,buf,2 ; h< x=OLD,buf,2 r=REN,buf,2 ; r< x=OLD,buf,2 r=REN,buf,2 ; s< x=OLD,buf,2 r=REN,buf,2 ; s= x=OLD,buf,2 r=REN,sub,5 ; s> x=OLD,sxc,6 r=REN,sub,5 ; r= x=OLD,buf,2 r=REN,sub,5 ; r> x=OLD,buf,2 r=REN,epl,7 ; h> x=OLD,buf,2 r=REN,epl,7 ; hx x=OLD,buf,2 r=REN,epl,7 ; E.AR! x=OLD,buf,2 r=REN,epl,7');
        Observer.Verify();
    end;
}
