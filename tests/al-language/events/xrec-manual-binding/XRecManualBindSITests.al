// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-bindsubscription-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); the XMB objects of XRecManualBindObjects.al (78140-78148).
// Probe (al-runner issue 6924): what Rec and xRec a manually bound event subscriber sees, and whether its changes reach the
//   caller, for one act (every act, SingleInstance subscriber) over every binding shape. Written against BC 29.0, 28.5 and 27.5 in a standalone app with the
//   same objects; all three gave the same values.
// Acts: Ins/InsF = Insert(true/false) of a new row; Mod/ModF = Get, Fld := 'f1', Modify(true/false); Val = Get, Validate(Fld,
//   'f1'); RVV/RVX/RXX = Get, Fld := 'f1', table procedure that raises an integration event with (Rec, xRec) var/var, var/by
//   value, by value/by value, ByValN 5 and var VarN 1. Rows written before the binding have Fld f0 and Mark g0.
// Binding shapes: ST static, STI static SingleInstance, M0 manual never bound, M1 bound, MU bound then unbound, MUB bound,
//   unbound, bound again, M2S the same instance bound twice (statement), M2SR twice with the return value, M2SRU twice then one
//   unbind, M2D two instances, MC Clear(Sub) after binding, MA Sub2 := Sub then Clear(Sub), MLP bound through a local variable
//   of a local procedure, MHL through a local variable of a helper codeunit, MHV a helper binds the test's variable (var
//   parameter), MHG a helper binds its global variable (helper alive), MHGC the same then Clear(Helper), MUN unbind of a never
//   bound instance (return value), MUNP the same as a statement, MUD bind one instance, unbind another. SingleInstance
//   subscriber: I1, IU, I2 (second variable, return value), I2U (I2 then one unbind), I2P (second variable, statement), ILP,
//   IHL, IC (as above).
// Facts:
//   - Rec and xRec are the same for static, static SingleInstance, manual and manual SingleInstance subscribers. Each bound
//     instance runs once per event, in binding order; a later one sees the earlier one's Rec and xRec changes.
//   - Insert: BI runs before OnInsert, AI after; RunTrigger is handed on; Insert(false) skips OnInsert, the events still run.
//     The BI change of Rec is stored and seen by OnInsert; the AI change reaches only the caller's variable.
//   - Modify: xRec in BM, OnModify and AM is the record as handed to Modify (f1|g0), not the stored row (f0). The BM change of
//     Rec is stored, the AM change reaches only the caller. A change of xRec in a subscriber is seen by OnModify and the later
//     subscribers.
//   - Validate: Rec holds the new value (f1), xRec the value before (f0|g0), CurrFieldNo 0; Rec and xRec changes of BV reach
//     OnValidate and AV, the Rec changes reach the caller; nothing is written.
//   - Table procedure: xRec there is a blank record after Get. var Rec changes reach the procedure and the caller; var xRec
//     changes reach the procedure's xRec; by-value Rec or xRec changes reach nothing. A by-value Integer change stays in the
//     subscriber (the next subscriber gets 5 again); a var Integer change reaches the next subscriber and the caller (1, 101, 201).
//   - Binding: unbound or never bound runs nothing. A second BindSubscription of a bound instance raises "The binding of codeunit
//     78144 was unsuccessful. The codeunit has already been bound." (code EventBinding), or returns false in the return-value form;
//     the instance stays bound once and one UnbindSubscription unbinds it. UnbindSubscription returns true and raises nothing for
//     an instance that is not bound, and leaves another bound instance bound. Clear of the variable unbinds; when another
//     variable holds the same instance (Sub2 := Sub) it stays bound. A local variable that goes out of scope (local procedure,
//     helper codeunit) unbinds; a helper's global variable stays bound while the helper lives, Clear(Helper) unbinds.
//   - SingleInstance subscriber: the same values; a second variable is the same instance (already bound); a local variable going
//     out of scope and Clear of the variable do NOT unbind; UnbindSubscription through any variable does.
// BC versions: 27, 28, 29

codeunit 78158 "XMB SI Tests"
{
    Subtype = Test;

    [Test]
    procedure Ins_I1()
    var
        R: Record "XMB Row";
        Sub: Codeunit "XMB Manual SI Sub";
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        Start();
        BindSubscription(Sub);
        R.Init();
        R."No." := 'A';
        R.Mode := 'M';
        R.Fld := 'f0';
        R.Insert(true);
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, 0);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('fired', '2');
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'I BI rec=f0| rt=Yes');
        Observer.Expect('l2', 'T INS rec=f0|IBI;');
        Observer.Expect('l3', 'I AI rec=f0|IBI; rt=Yes');
        Observer.Expect('caller', 'f0|IBI;IAI; n=0');
        Observer.Expect('db', 'f0|IBI;');
        Observer.Expect('boundatend', 'Yes');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_IU()
    var
        R: Record "XMB Row";
        Sub: Codeunit "XMB Manual SI Sub";
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        Start();
        BindSubscription(Sub);
        UnbindSubscription(Sub);
        R.Init();
        R."No." := 'A';
        R.Mode := 'M';
        R.Fld := 'f0';
        R.Insert(true);
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, 0);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('fired', '0');
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'T INS rec=f0|');
        Observer.Expect('caller', 'f0| n=0');
        Observer.Expect('db', 'f0|');
        Observer.Expect('boundatend', 'No');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_I2()
    var
        R: Record "XMB Row";
        Sub: Codeunit "XMB Manual SI Sub";
        Sub2: Codeunit "XMB Manual SI Sub";
        Ok: Boolean;
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        Start();
        BindSubscription(Sub);
        Ok := BindSubscription(Sub2);
        Observer.Observe('bind2', Format(Ok));
        R.Init();
        R."No." := 'A';
        R.Mode := 'M';
        R.Fld := 'f0';
        R.Insert(true);
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, 0);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('bind2', 'No');
        Observer.Expect('fired', '2');
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'I BI rec=f0| rt=Yes');
        Observer.Expect('l2', 'T INS rec=f0|IBI;');
        Observer.Expect('l3', 'I AI rec=f0|IBI; rt=Yes');
        Observer.Expect('caller', 'f0|IBI;IAI; n=0');
        Observer.Expect('db', 'f0|IBI;');
        Observer.Expect('boundatend', 'Yes');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_I2U()
    var
        R: Record "XMB Row";
        Sub: Codeunit "XMB Manual SI Sub";
        Sub2: Codeunit "XMB Manual SI Sub";
        Ok: Boolean;
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        Start();
        BindSubscription(Sub);
        Ok := BindSubscription(Sub2);
        Observer.Observe('bind2', Format(Ok));
        UnbindSubscription(Sub);
        R.Init();
        R."No." := 'A';
        R.Mode := 'M';
        R.Fld := 'f0';
        R.Insert(true);
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, 0);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('bind2', 'No');
        Observer.Expect('fired', '0');
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'T INS rec=f0|');
        Observer.Expect('caller', 'f0| n=0');
        Observer.Expect('db', 'f0|');
        Observer.Expect('boundatend', 'No');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_I2P()
    var
        R: Record "XMB Row";
        Sub: Codeunit "XMB Manual SI Sub";
        Sub2: Codeunit "XMB Manual SI Sub";
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        BindSubscription(Sub);
        asserterror BindSubscription(Sub2);
        Observer.ObserveError('bind2');
        Start();
        R.Init();
        R."No." := 'A';
        R.Mode := 'M';
        R.Fld := 'f0';
        R.Insert(true);
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, 0);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('bind2|text', 'The binding of codeunit 78145 was unsuccessful. The codeunit has already been bound.');
        Observer.Expect('bind2|code', 'EventBinding');
        Observer.Expect('fired', '2');
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'I BI rec=f0| rt=Yes');
        Observer.Expect('l2', 'T INS rec=f0|IBI;');
        Observer.Expect('l3', 'I AI rec=f0|IBI; rt=Yes');
        Observer.Expect('caller', 'f0|IBI;IAI; n=0');
        Observer.Expect('db', 'f0|IBI;');
        Observer.Expect('boundatend', 'Yes');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_ILP()
    var
        R: Record "XMB Row";
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        Start();
        BindInLocalProcedure();
        R.Init();
        R."No." := 'A';
        R.Mode := 'M';
        R.Fld := 'f0';
        R.Insert(true);
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, 0);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('fired', '2');
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'I BI rec=f0| rt=Yes');
        Observer.Expect('l2', 'T INS rec=f0|IBI;');
        Observer.Expect('l3', 'I AI rec=f0|IBI; rt=Yes');
        Observer.Expect('caller', 'f0|IBI;IAI; n=0');
        Observer.Expect('db', 'f0|IBI;');
        Observer.Expect('boundatend', 'Yes');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_IHL()
    var
        R: Record "XMB Row";
        Helper: Codeunit "XMB SI Bind Helper";
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        Start();
        Helper.BindLocal();
        R.Init();
        R."No." := 'A';
        R.Mode := 'M';
        R.Fld := 'f0';
        R.Insert(true);
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, 0);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('fired', '2');
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'I BI rec=f0| rt=Yes');
        Observer.Expect('l2', 'T INS rec=f0|IBI;');
        Observer.Expect('l3', 'I AI rec=f0|IBI; rt=Yes');
        Observer.Expect('caller', 'f0|IBI;IAI; n=0');
        Observer.Expect('db', 'f0|IBI;');
        Observer.Expect('boundatend', 'Yes');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_IC()
    var
        R: Record "XMB Row";
        Sub: Codeunit "XMB Manual SI Sub";
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        Start();
        BindSubscription(Sub);
        Clear(Sub);
        R.Init();
        R."No." := 'A';
        R.Mode := 'M';
        R.Fld := 'f0';
        R.Insert(true);
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, 0);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('fired', '2');
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'I BI rec=f0| rt=Yes');
        Observer.Expect('l2', 'T INS rec=f0|IBI;');
        Observer.Expect('l3', 'I AI rec=f0|IBI; rt=Yes');
        Observer.Expect('caller', 'f0|IBI;IAI; n=0');
        Observer.Expect('db', 'f0|IBI;');
        Observer.Expect('boundatend', 'Yes');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure InsF_I1()
    var
        R: Record "XMB Row";
        Sub: Codeunit "XMB Manual SI Sub";
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        Start();
        BindSubscription(Sub);
        R.Init();
        R."No." := 'A';
        R.Mode := 'M';
        R.Fld := 'f0';
        R.Insert(false);
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, 0);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('fired', '2');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'I BI rec=f0| rt=No');
        Observer.Expect('l2', 'I AI rec=f0|IBI; rt=No');
        Observer.Expect('caller', 'f0|IBI;IAI; n=0');
        Observer.Expect('db', 'f0|IBI;');
        Observer.Expect('boundatend', 'Yes');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure InsF_IU()
    var
        R: Record "XMB Row";
        Sub: Codeunit "XMB Manual SI Sub";
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        Start();
        BindSubscription(Sub);
        UnbindSubscription(Sub);
        R.Init();
        R."No." := 'A';
        R.Mode := 'M';
        R.Fld := 'f0';
        R.Insert(false);
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, 0);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('fired', '0');
        Observer.Expect('lines', '0');
        Observer.Expect('caller', 'f0| n=0');
        Observer.Expect('db', 'f0|');
        Observer.Expect('boundatend', 'No');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure InsF_I2()
    var
        R: Record "XMB Row";
        Sub: Codeunit "XMB Manual SI Sub";
        Sub2: Codeunit "XMB Manual SI Sub";
        Ok: Boolean;
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        Start();
        BindSubscription(Sub);
        Ok := BindSubscription(Sub2);
        Observer.Observe('bind2', Format(Ok));
        R.Init();
        R."No." := 'A';
        R.Mode := 'M';
        R.Fld := 'f0';
        R.Insert(false);
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, 0);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('bind2', 'No');
        Observer.Expect('fired', '2');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'I BI rec=f0| rt=No');
        Observer.Expect('l2', 'I AI rec=f0|IBI; rt=No');
        Observer.Expect('caller', 'f0|IBI;IAI; n=0');
        Observer.Expect('db', 'f0|IBI;');
        Observer.Expect('boundatend', 'Yes');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure InsF_I2U()
    var
        R: Record "XMB Row";
        Sub: Codeunit "XMB Manual SI Sub";
        Sub2: Codeunit "XMB Manual SI Sub";
        Ok: Boolean;
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        Start();
        BindSubscription(Sub);
        Ok := BindSubscription(Sub2);
        Observer.Observe('bind2', Format(Ok));
        UnbindSubscription(Sub);
        R.Init();
        R."No." := 'A';
        R.Mode := 'M';
        R.Fld := 'f0';
        R.Insert(false);
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, 0);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('bind2', 'No');
        Observer.Expect('fired', '0');
        Observer.Expect('lines', '0');
        Observer.Expect('caller', 'f0| n=0');
        Observer.Expect('db', 'f0|');
        Observer.Expect('boundatend', 'No');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure InsF_ILP()
    var
        R: Record "XMB Row";
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        Start();
        BindInLocalProcedure();
        R.Init();
        R."No." := 'A';
        R.Mode := 'M';
        R.Fld := 'f0';
        R.Insert(false);
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, 0);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('fired', '2');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'I BI rec=f0| rt=No');
        Observer.Expect('l2', 'I AI rec=f0|IBI; rt=No');
        Observer.Expect('caller', 'f0|IBI;IAI; n=0');
        Observer.Expect('db', 'f0|IBI;');
        Observer.Expect('boundatend', 'Yes');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure InsF_IHL()
    var
        R: Record "XMB Row";
        Helper: Codeunit "XMB SI Bind Helper";
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        Start();
        Helper.BindLocal();
        R.Init();
        R."No." := 'A';
        R.Mode := 'M';
        R.Fld := 'f0';
        R.Insert(false);
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, 0);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('fired', '2');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'I BI rec=f0| rt=No');
        Observer.Expect('l2', 'I AI rec=f0|IBI; rt=No');
        Observer.Expect('caller', 'f0|IBI;IAI; n=0');
        Observer.Expect('db', 'f0|IBI;');
        Observer.Expect('boundatend', 'Yes');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure InsF_IC()
    var
        R: Record "XMB Row";
        Sub: Codeunit "XMB Manual SI Sub";
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        Start();
        BindSubscription(Sub);
        Clear(Sub);
        R.Init();
        R."No." := 'A';
        R.Mode := 'M';
        R.Fld := 'f0';
        R.Insert(false);
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, 0);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('fired', '2');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'I BI rec=f0| rt=No');
        Observer.Expect('l2', 'I AI rec=f0|IBI; rt=No');
        Observer.Expect('caller', 'f0|IBI;IAI; n=0');
        Observer.Expect('db', 'f0|IBI;');
        Observer.Expect('boundatend', 'Yes');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_I1()
    var
        R: Record "XMB Row";
        Sub: Codeunit "XMB Manual SI Sub";
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        StartWithRow();
        BindSubscription(Sub);
        R.Get('A');
        R.Mode := 'M';
        R.Fld := 'f1';
        R.Modify(true);
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, 0);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('fired', '2');
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'I BM rec=f1|g0 x=f1|g0 rt=Yes');
        Observer.Expect('l2', 'T MOD rec=f1|g0IBM; x=f1|g0xIBM;');
        Observer.Expect('l3', 'I AM rec=f1|g0IBM; x=f1|g0xIBM; rt=Yes');
        Observer.Expect('caller', 'f1|g0IBM;IAM; n=0');
        Observer.Expect('db', 'f1|g0IBM;');
        Observer.Expect('boundatend', 'Yes');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_IU()
    var
        R: Record "XMB Row";
        Sub: Codeunit "XMB Manual SI Sub";
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        StartWithRow();
        BindSubscription(Sub);
        UnbindSubscription(Sub);
        R.Get('A');
        R.Mode := 'M';
        R.Fld := 'f1';
        R.Modify(true);
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, 0);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('fired', '0');
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'T MOD rec=f1|g0 x=f1|g0');
        Observer.Expect('caller', 'f1|g0 n=0');
        Observer.Expect('db', 'f1|g0');
        Observer.Expect('boundatend', 'No');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_I2()
    var
        R: Record "XMB Row";
        Sub: Codeunit "XMB Manual SI Sub";
        Sub2: Codeunit "XMB Manual SI Sub";
        Ok: Boolean;
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        StartWithRow();
        BindSubscription(Sub);
        Ok := BindSubscription(Sub2);
        Observer.Observe('bind2', Format(Ok));
        R.Get('A');
        R.Mode := 'M';
        R.Fld := 'f1';
        R.Modify(true);
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, 0);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('bind2', 'No');
        Observer.Expect('fired', '2');
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'I BM rec=f1|g0 x=f1|g0 rt=Yes');
        Observer.Expect('l2', 'T MOD rec=f1|g0IBM; x=f1|g0xIBM;');
        Observer.Expect('l3', 'I AM rec=f1|g0IBM; x=f1|g0xIBM; rt=Yes');
        Observer.Expect('caller', 'f1|g0IBM;IAM; n=0');
        Observer.Expect('db', 'f1|g0IBM;');
        Observer.Expect('boundatend', 'Yes');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_I2U()
    var
        R: Record "XMB Row";
        Sub: Codeunit "XMB Manual SI Sub";
        Sub2: Codeunit "XMB Manual SI Sub";
        Ok: Boolean;
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        StartWithRow();
        BindSubscription(Sub);
        Ok := BindSubscription(Sub2);
        Observer.Observe('bind2', Format(Ok));
        UnbindSubscription(Sub);
        R.Get('A');
        R.Mode := 'M';
        R.Fld := 'f1';
        R.Modify(true);
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, 0);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('bind2', 'No');
        Observer.Expect('fired', '0');
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'T MOD rec=f1|g0 x=f1|g0');
        Observer.Expect('caller', 'f1|g0 n=0');
        Observer.Expect('db', 'f1|g0');
        Observer.Expect('boundatend', 'No');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_ILP()
    var
        R: Record "XMB Row";
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        StartWithRow();
        BindInLocalProcedure();
        R.Get('A');
        R.Mode := 'M';
        R.Fld := 'f1';
        R.Modify(true);
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, 0);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('fired', '2');
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'I BM rec=f1|g0 x=f1|g0 rt=Yes');
        Observer.Expect('l2', 'T MOD rec=f1|g0IBM; x=f1|g0xIBM;');
        Observer.Expect('l3', 'I AM rec=f1|g0IBM; x=f1|g0xIBM; rt=Yes');
        Observer.Expect('caller', 'f1|g0IBM;IAM; n=0');
        Observer.Expect('db', 'f1|g0IBM;');
        Observer.Expect('boundatend', 'Yes');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_IHL()
    var
        R: Record "XMB Row";
        Helper: Codeunit "XMB SI Bind Helper";
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        StartWithRow();
        Helper.BindLocal();
        R.Get('A');
        R.Mode := 'M';
        R.Fld := 'f1';
        R.Modify(true);
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, 0);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('fired', '2');
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'I BM rec=f1|g0 x=f1|g0 rt=Yes');
        Observer.Expect('l2', 'T MOD rec=f1|g0IBM; x=f1|g0xIBM;');
        Observer.Expect('l3', 'I AM rec=f1|g0IBM; x=f1|g0xIBM; rt=Yes');
        Observer.Expect('caller', 'f1|g0IBM;IAM; n=0');
        Observer.Expect('db', 'f1|g0IBM;');
        Observer.Expect('boundatend', 'Yes');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_IC()
    var
        R: Record "XMB Row";
        Sub: Codeunit "XMB Manual SI Sub";
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        StartWithRow();
        BindSubscription(Sub);
        Clear(Sub);
        R.Get('A');
        R.Mode := 'M';
        R.Fld := 'f1';
        R.Modify(true);
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, 0);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('fired', '2');
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'I BM rec=f1|g0 x=f1|g0 rt=Yes');
        Observer.Expect('l2', 'T MOD rec=f1|g0IBM; x=f1|g0xIBM;');
        Observer.Expect('l3', 'I AM rec=f1|g0IBM; x=f1|g0xIBM; rt=Yes');
        Observer.Expect('caller', 'f1|g0IBM;IAM; n=0');
        Observer.Expect('db', 'f1|g0IBM;');
        Observer.Expect('boundatend', 'Yes');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure ModF_I1()
    var
        R: Record "XMB Row";
        Sub: Codeunit "XMB Manual SI Sub";
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        StartWithRow();
        BindSubscription(Sub);
        R.Get('A');
        R.Mode := 'M';
        R.Fld := 'f1';
        R.Modify(false);
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, 0);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('fired', '2');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'I BM rec=f1|g0 x=f1|g0 rt=No');
        Observer.Expect('l2', 'I AM rec=f1|g0IBM; x=f1|g0xIBM; rt=No');
        Observer.Expect('caller', 'f1|g0IBM;IAM; n=0');
        Observer.Expect('db', 'f1|g0IBM;');
        Observer.Expect('boundatend', 'Yes');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure ModF_IU()
    var
        R: Record "XMB Row";
        Sub: Codeunit "XMB Manual SI Sub";
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        StartWithRow();
        BindSubscription(Sub);
        UnbindSubscription(Sub);
        R.Get('A');
        R.Mode := 'M';
        R.Fld := 'f1';
        R.Modify(false);
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, 0);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('fired', '0');
        Observer.Expect('lines', '0');
        Observer.Expect('caller', 'f1|g0 n=0');
        Observer.Expect('db', 'f1|g0');
        Observer.Expect('boundatend', 'No');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure ModF_I2()
    var
        R: Record "XMB Row";
        Sub: Codeunit "XMB Manual SI Sub";
        Sub2: Codeunit "XMB Manual SI Sub";
        Ok: Boolean;
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        StartWithRow();
        BindSubscription(Sub);
        Ok := BindSubscription(Sub2);
        Observer.Observe('bind2', Format(Ok));
        R.Get('A');
        R.Mode := 'M';
        R.Fld := 'f1';
        R.Modify(false);
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, 0);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('bind2', 'No');
        Observer.Expect('fired', '2');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'I BM rec=f1|g0 x=f1|g0 rt=No');
        Observer.Expect('l2', 'I AM rec=f1|g0IBM; x=f1|g0xIBM; rt=No');
        Observer.Expect('caller', 'f1|g0IBM;IAM; n=0');
        Observer.Expect('db', 'f1|g0IBM;');
        Observer.Expect('boundatend', 'Yes');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure ModF_I2U()
    var
        R: Record "XMB Row";
        Sub: Codeunit "XMB Manual SI Sub";
        Sub2: Codeunit "XMB Manual SI Sub";
        Ok: Boolean;
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        StartWithRow();
        BindSubscription(Sub);
        Ok := BindSubscription(Sub2);
        Observer.Observe('bind2', Format(Ok));
        UnbindSubscription(Sub);
        R.Get('A');
        R.Mode := 'M';
        R.Fld := 'f1';
        R.Modify(false);
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, 0);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('bind2', 'No');
        Observer.Expect('fired', '0');
        Observer.Expect('lines', '0');
        Observer.Expect('caller', 'f1|g0 n=0');
        Observer.Expect('db', 'f1|g0');
        Observer.Expect('boundatend', 'No');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure ModF_ILP()
    var
        R: Record "XMB Row";
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        StartWithRow();
        BindInLocalProcedure();
        R.Get('A');
        R.Mode := 'M';
        R.Fld := 'f1';
        R.Modify(false);
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, 0);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('fired', '2');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'I BM rec=f1|g0 x=f1|g0 rt=No');
        Observer.Expect('l2', 'I AM rec=f1|g0IBM; x=f1|g0xIBM; rt=No');
        Observer.Expect('caller', 'f1|g0IBM;IAM; n=0');
        Observer.Expect('db', 'f1|g0IBM;');
        Observer.Expect('boundatend', 'Yes');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure ModF_IHL()
    var
        R: Record "XMB Row";
        Helper: Codeunit "XMB SI Bind Helper";
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        StartWithRow();
        Helper.BindLocal();
        R.Get('A');
        R.Mode := 'M';
        R.Fld := 'f1';
        R.Modify(false);
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, 0);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('fired', '2');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'I BM rec=f1|g0 x=f1|g0 rt=No');
        Observer.Expect('l2', 'I AM rec=f1|g0IBM; x=f1|g0xIBM; rt=No');
        Observer.Expect('caller', 'f1|g0IBM;IAM; n=0');
        Observer.Expect('db', 'f1|g0IBM;');
        Observer.Expect('boundatend', 'Yes');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure ModF_IC()
    var
        R: Record "XMB Row";
        Sub: Codeunit "XMB Manual SI Sub";
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        StartWithRow();
        BindSubscription(Sub);
        Clear(Sub);
        R.Get('A');
        R.Mode := 'M';
        R.Fld := 'f1';
        R.Modify(false);
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, 0);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('fired', '2');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'I BM rec=f1|g0 x=f1|g0 rt=No');
        Observer.Expect('l2', 'I AM rec=f1|g0IBM; x=f1|g0xIBM; rt=No');
        Observer.Expect('caller', 'f1|g0IBM;IAM; n=0');
        Observer.Expect('db', 'f1|g0IBM;');
        Observer.Expect('boundatend', 'Yes');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Val_I1()
    var
        R: Record "XMB Row";
        Sub: Codeunit "XMB Manual SI Sub";
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        StartWithRow();
        BindSubscription(Sub);
        R.Get('A');
        R.Mode := 'M';
        R.Validate(Fld, 'f1');
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, 0);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('fired', '2');
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'I BV rec=f1|g0 x=f0|g0 cfn=0');
        Observer.Expect('l2', 'T VAL rec=f1|g0IBV; x=f0|g0xIBV; cfn=0');
        Observer.Expect('l3', 'I AV rec=f1|g0IBV; x=f0|g0xIBV; cfn=0');
        Observer.Expect('caller', 'f1|g0IBV;IAV; n=0');
        Observer.Expect('db', 'f0|g0');
        Observer.Expect('boundatend', 'Yes');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Val_IU()
    var
        R: Record "XMB Row";
        Sub: Codeunit "XMB Manual SI Sub";
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        StartWithRow();
        BindSubscription(Sub);
        UnbindSubscription(Sub);
        R.Get('A');
        R.Mode := 'M';
        R.Validate(Fld, 'f1');
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, 0);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('fired', '0');
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'T VAL rec=f1|g0 x=f0|g0 cfn=0');
        Observer.Expect('caller', 'f1|g0 n=0');
        Observer.Expect('db', 'f0|g0');
        Observer.Expect('boundatend', 'No');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Val_I2()
    var
        R: Record "XMB Row";
        Sub: Codeunit "XMB Manual SI Sub";
        Sub2: Codeunit "XMB Manual SI Sub";
        Ok: Boolean;
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        StartWithRow();
        BindSubscription(Sub);
        Ok := BindSubscription(Sub2);
        Observer.Observe('bind2', Format(Ok));
        R.Get('A');
        R.Mode := 'M';
        R.Validate(Fld, 'f1');
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, 0);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('bind2', 'No');
        Observer.Expect('fired', '2');
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'I BV rec=f1|g0 x=f0|g0 cfn=0');
        Observer.Expect('l2', 'T VAL rec=f1|g0IBV; x=f0|g0xIBV; cfn=0');
        Observer.Expect('l3', 'I AV rec=f1|g0IBV; x=f0|g0xIBV; cfn=0');
        Observer.Expect('caller', 'f1|g0IBV;IAV; n=0');
        Observer.Expect('db', 'f0|g0');
        Observer.Expect('boundatend', 'Yes');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Val_I2U()
    var
        R: Record "XMB Row";
        Sub: Codeunit "XMB Manual SI Sub";
        Sub2: Codeunit "XMB Manual SI Sub";
        Ok: Boolean;
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        StartWithRow();
        BindSubscription(Sub);
        Ok := BindSubscription(Sub2);
        Observer.Observe('bind2', Format(Ok));
        UnbindSubscription(Sub);
        R.Get('A');
        R.Mode := 'M';
        R.Validate(Fld, 'f1');
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, 0);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('bind2', 'No');
        Observer.Expect('fired', '0');
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'T VAL rec=f1|g0 x=f0|g0 cfn=0');
        Observer.Expect('caller', 'f1|g0 n=0');
        Observer.Expect('db', 'f0|g0');
        Observer.Expect('boundatend', 'No');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Val_ILP()
    var
        R: Record "XMB Row";
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        StartWithRow();
        BindInLocalProcedure();
        R.Get('A');
        R.Mode := 'M';
        R.Validate(Fld, 'f1');
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, 0);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('fired', '2');
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'I BV rec=f1|g0 x=f0|g0 cfn=0');
        Observer.Expect('l2', 'T VAL rec=f1|g0IBV; x=f0|g0xIBV; cfn=0');
        Observer.Expect('l3', 'I AV rec=f1|g0IBV; x=f0|g0xIBV; cfn=0');
        Observer.Expect('caller', 'f1|g0IBV;IAV; n=0');
        Observer.Expect('db', 'f0|g0');
        Observer.Expect('boundatend', 'Yes');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Val_IHL()
    var
        R: Record "XMB Row";
        Helper: Codeunit "XMB SI Bind Helper";
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        StartWithRow();
        Helper.BindLocal();
        R.Get('A');
        R.Mode := 'M';
        R.Validate(Fld, 'f1');
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, 0);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('fired', '2');
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'I BV rec=f1|g0 x=f0|g0 cfn=0');
        Observer.Expect('l2', 'T VAL rec=f1|g0IBV; x=f0|g0xIBV; cfn=0');
        Observer.Expect('l3', 'I AV rec=f1|g0IBV; x=f0|g0xIBV; cfn=0');
        Observer.Expect('caller', 'f1|g0IBV;IAV; n=0');
        Observer.Expect('db', 'f0|g0');
        Observer.Expect('boundatend', 'Yes');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Val_IC()
    var
        R: Record "XMB Row";
        Sub: Codeunit "XMB Manual SI Sub";
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        StartWithRow();
        BindSubscription(Sub);
        Clear(Sub);
        R.Get('A');
        R.Mode := 'M';
        R.Validate(Fld, 'f1');
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, 0);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('fired', '2');
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'I BV rec=f1|g0 x=f0|g0 cfn=0');
        Observer.Expect('l2', 'T VAL rec=f1|g0IBV; x=f0|g0xIBV; cfn=0');
        Observer.Expect('l3', 'I AV rec=f1|g0IBV; x=f0|g0xIBV; cfn=0');
        Observer.Expect('caller', 'f1|g0IBV;IAV; n=0');
        Observer.Expect('db', 'f0|g0');
        Observer.Expect('boundatend', 'Yes');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure RVV_I1()
    var
        R: Record "XMB Row";
        N: Integer;
        Sub: Codeunit "XMB Manual SI Sub";
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        StartWithRow();
        BindSubscription(Sub);
        R.Get('A');
        R.Mode := 'M';
        R.Fld := 'f1';
        N := 1;
        R.RaiseVV(5, N);
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, N);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('fired', '1');
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'P pre rec=f1|g0 x=|');
        Observer.Expect('l2', 'I RVV rec=f1|g0 x=| n=5/1');
        Observer.Expect('l3', 'P post rec=f1|g0IRVV; x=|xIRVV; n=5/101');
        Observer.Expect('caller', 'f1|g0IRVV; n=101');
        Observer.Expect('db', 'f0|g0');
        Observer.Expect('boundatend', 'Yes');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure RVV_IU()
    var
        R: Record "XMB Row";
        N: Integer;
        Sub: Codeunit "XMB Manual SI Sub";
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        StartWithRow();
        BindSubscription(Sub);
        UnbindSubscription(Sub);
        R.Get('A');
        R.Mode := 'M';
        R.Fld := 'f1';
        N := 1;
        R.RaiseVV(5, N);
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, N);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('fired', '0');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'P pre rec=f1|g0 x=|');
        Observer.Expect('l2', 'P post rec=f1|g0 x=| n=5/1');
        Observer.Expect('caller', 'f1|g0 n=1');
        Observer.Expect('db', 'f0|g0');
        Observer.Expect('boundatend', 'No');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure RVV_I2()
    var
        R: Record "XMB Row";
        N: Integer;
        Sub: Codeunit "XMB Manual SI Sub";
        Sub2: Codeunit "XMB Manual SI Sub";
        Ok: Boolean;
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        StartWithRow();
        BindSubscription(Sub);
        Ok := BindSubscription(Sub2);
        Observer.Observe('bind2', Format(Ok));
        R.Get('A');
        R.Mode := 'M';
        R.Fld := 'f1';
        N := 1;
        R.RaiseVV(5, N);
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, N);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('bind2', 'No');
        Observer.Expect('fired', '1');
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'P pre rec=f1|g0 x=|');
        Observer.Expect('l2', 'I RVV rec=f1|g0 x=| n=5/1');
        Observer.Expect('l3', 'P post rec=f1|g0IRVV; x=|xIRVV; n=5/101');
        Observer.Expect('caller', 'f1|g0IRVV; n=101');
        Observer.Expect('db', 'f0|g0');
        Observer.Expect('boundatend', 'Yes');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure RVV_I2U()
    var
        R: Record "XMB Row";
        N: Integer;
        Sub: Codeunit "XMB Manual SI Sub";
        Sub2: Codeunit "XMB Manual SI Sub";
        Ok: Boolean;
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        StartWithRow();
        BindSubscription(Sub);
        Ok := BindSubscription(Sub2);
        Observer.Observe('bind2', Format(Ok));
        UnbindSubscription(Sub);
        R.Get('A');
        R.Mode := 'M';
        R.Fld := 'f1';
        N := 1;
        R.RaiseVV(5, N);
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, N);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('bind2', 'No');
        Observer.Expect('fired', '0');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'P pre rec=f1|g0 x=|');
        Observer.Expect('l2', 'P post rec=f1|g0 x=| n=5/1');
        Observer.Expect('caller', 'f1|g0 n=1');
        Observer.Expect('db', 'f0|g0');
        Observer.Expect('boundatend', 'No');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure RVV_ILP()
    var
        R: Record "XMB Row";
        N: Integer;
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        StartWithRow();
        BindInLocalProcedure();
        R.Get('A');
        R.Mode := 'M';
        R.Fld := 'f1';
        N := 1;
        R.RaiseVV(5, N);
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, N);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('fired', '1');
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'P pre rec=f1|g0 x=|');
        Observer.Expect('l2', 'I RVV rec=f1|g0 x=| n=5/1');
        Observer.Expect('l3', 'P post rec=f1|g0IRVV; x=|xIRVV; n=5/101');
        Observer.Expect('caller', 'f1|g0IRVV; n=101');
        Observer.Expect('db', 'f0|g0');
        Observer.Expect('boundatend', 'Yes');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure RVV_IHL()
    var
        R: Record "XMB Row";
        N: Integer;
        Helper: Codeunit "XMB SI Bind Helper";
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        StartWithRow();
        Helper.BindLocal();
        R.Get('A');
        R.Mode := 'M';
        R.Fld := 'f1';
        N := 1;
        R.RaiseVV(5, N);
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, N);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('fired', '1');
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'P pre rec=f1|g0 x=|');
        Observer.Expect('l2', 'I RVV rec=f1|g0 x=| n=5/1');
        Observer.Expect('l3', 'P post rec=f1|g0IRVV; x=|xIRVV; n=5/101');
        Observer.Expect('caller', 'f1|g0IRVV; n=101');
        Observer.Expect('db', 'f0|g0');
        Observer.Expect('boundatend', 'Yes');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure RVV_IC()
    var
        R: Record "XMB Row";
        N: Integer;
        Sub: Codeunit "XMB Manual SI Sub";
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        StartWithRow();
        BindSubscription(Sub);
        Clear(Sub);
        R.Get('A');
        R.Mode := 'M';
        R.Fld := 'f1';
        N := 1;
        R.RaiseVV(5, N);
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, N);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('fired', '1');
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'P pre rec=f1|g0 x=|');
        Observer.Expect('l2', 'I RVV rec=f1|g0 x=| n=5/1');
        Observer.Expect('l3', 'P post rec=f1|g0IRVV; x=|xIRVV; n=5/101');
        Observer.Expect('caller', 'f1|g0IRVV; n=101');
        Observer.Expect('db', 'f0|g0');
        Observer.Expect('boundatend', 'Yes');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure RVX_I1()
    var
        R: Record "XMB Row";
        N: Integer;
        Sub: Codeunit "XMB Manual SI Sub";
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        StartWithRow();
        BindSubscription(Sub);
        R.Get('A');
        R.Mode := 'M';
        R.Fld := 'f1';
        N := 1;
        R.RaiseVX(5, N);
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, N);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('fired', '1');
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'P pre rec=f1|g0 x=|');
        Observer.Expect('l2', 'I RVX rec=f1|g0 x=| n=5/1');
        Observer.Expect('l3', 'P post rec=f1|g0IRVX; x=| n=5/101');
        Observer.Expect('caller', 'f1|g0IRVX; n=101');
        Observer.Expect('db', 'f0|g0');
        Observer.Expect('boundatend', 'Yes');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure RVX_IU()
    var
        R: Record "XMB Row";
        N: Integer;
        Sub: Codeunit "XMB Manual SI Sub";
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        StartWithRow();
        BindSubscription(Sub);
        UnbindSubscription(Sub);
        R.Get('A');
        R.Mode := 'M';
        R.Fld := 'f1';
        N := 1;
        R.RaiseVX(5, N);
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, N);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('fired', '0');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'P pre rec=f1|g0 x=|');
        Observer.Expect('l2', 'P post rec=f1|g0 x=| n=5/1');
        Observer.Expect('caller', 'f1|g0 n=1');
        Observer.Expect('db', 'f0|g0');
        Observer.Expect('boundatend', 'No');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure RVX_I2()
    var
        R: Record "XMB Row";
        N: Integer;
        Sub: Codeunit "XMB Manual SI Sub";
        Sub2: Codeunit "XMB Manual SI Sub";
        Ok: Boolean;
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        StartWithRow();
        BindSubscription(Sub);
        Ok := BindSubscription(Sub2);
        Observer.Observe('bind2', Format(Ok));
        R.Get('A');
        R.Mode := 'M';
        R.Fld := 'f1';
        N := 1;
        R.RaiseVX(5, N);
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, N);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('bind2', 'No');
        Observer.Expect('fired', '1');
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'P pre rec=f1|g0 x=|');
        Observer.Expect('l2', 'I RVX rec=f1|g0 x=| n=5/1');
        Observer.Expect('l3', 'P post rec=f1|g0IRVX; x=| n=5/101');
        Observer.Expect('caller', 'f1|g0IRVX; n=101');
        Observer.Expect('db', 'f0|g0');
        Observer.Expect('boundatend', 'Yes');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure RVX_I2U()
    var
        R: Record "XMB Row";
        N: Integer;
        Sub: Codeunit "XMB Manual SI Sub";
        Sub2: Codeunit "XMB Manual SI Sub";
        Ok: Boolean;
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        StartWithRow();
        BindSubscription(Sub);
        Ok := BindSubscription(Sub2);
        Observer.Observe('bind2', Format(Ok));
        UnbindSubscription(Sub);
        R.Get('A');
        R.Mode := 'M';
        R.Fld := 'f1';
        N := 1;
        R.RaiseVX(5, N);
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, N);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('bind2', 'No');
        Observer.Expect('fired', '0');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'P pre rec=f1|g0 x=|');
        Observer.Expect('l2', 'P post rec=f1|g0 x=| n=5/1');
        Observer.Expect('caller', 'f1|g0 n=1');
        Observer.Expect('db', 'f0|g0');
        Observer.Expect('boundatend', 'No');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure RVX_ILP()
    var
        R: Record "XMB Row";
        N: Integer;
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        StartWithRow();
        BindInLocalProcedure();
        R.Get('A');
        R.Mode := 'M';
        R.Fld := 'f1';
        N := 1;
        R.RaiseVX(5, N);
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, N);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('fired', '1');
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'P pre rec=f1|g0 x=|');
        Observer.Expect('l2', 'I RVX rec=f1|g0 x=| n=5/1');
        Observer.Expect('l3', 'P post rec=f1|g0IRVX; x=| n=5/101');
        Observer.Expect('caller', 'f1|g0IRVX; n=101');
        Observer.Expect('db', 'f0|g0');
        Observer.Expect('boundatend', 'Yes');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure RVX_IHL()
    var
        R: Record "XMB Row";
        N: Integer;
        Helper: Codeunit "XMB SI Bind Helper";
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        StartWithRow();
        Helper.BindLocal();
        R.Get('A');
        R.Mode := 'M';
        R.Fld := 'f1';
        N := 1;
        R.RaiseVX(5, N);
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, N);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('fired', '1');
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'P pre rec=f1|g0 x=|');
        Observer.Expect('l2', 'I RVX rec=f1|g0 x=| n=5/1');
        Observer.Expect('l3', 'P post rec=f1|g0IRVX; x=| n=5/101');
        Observer.Expect('caller', 'f1|g0IRVX; n=101');
        Observer.Expect('db', 'f0|g0');
        Observer.Expect('boundatend', 'Yes');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure RVX_IC()
    var
        R: Record "XMB Row";
        N: Integer;
        Sub: Codeunit "XMB Manual SI Sub";
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        StartWithRow();
        BindSubscription(Sub);
        Clear(Sub);
        R.Get('A');
        R.Mode := 'M';
        R.Fld := 'f1';
        N := 1;
        R.RaiseVX(5, N);
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, N);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('fired', '1');
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'P pre rec=f1|g0 x=|');
        Observer.Expect('l2', 'I RVX rec=f1|g0 x=| n=5/1');
        Observer.Expect('l3', 'P post rec=f1|g0IRVX; x=| n=5/101');
        Observer.Expect('caller', 'f1|g0IRVX; n=101');
        Observer.Expect('db', 'f0|g0');
        Observer.Expect('boundatend', 'Yes');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure RXX_I1()
    var
        R: Record "XMB Row";
        N: Integer;
        Sub: Codeunit "XMB Manual SI Sub";
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        StartWithRow();
        BindSubscription(Sub);
        R.Get('A');
        R.Mode := 'M';
        R.Fld := 'f1';
        N := 1;
        R.RaiseXX(5, N);
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, N);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('fired', '1');
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'P pre rec=f1|g0 x=|');
        Observer.Expect('l2', 'I RXX rec=f1|g0 x=| n=5/1');
        Observer.Expect('l3', 'P post rec=f1|g0 x=| n=5/101');
        Observer.Expect('caller', 'f1|g0 n=101');
        Observer.Expect('db', 'f0|g0');
        Observer.Expect('boundatend', 'Yes');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure RXX_IU()
    var
        R: Record "XMB Row";
        N: Integer;
        Sub: Codeunit "XMB Manual SI Sub";
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        StartWithRow();
        BindSubscription(Sub);
        UnbindSubscription(Sub);
        R.Get('A');
        R.Mode := 'M';
        R.Fld := 'f1';
        N := 1;
        R.RaiseXX(5, N);
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, N);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('fired', '0');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'P pre rec=f1|g0 x=|');
        Observer.Expect('l2', 'P post rec=f1|g0 x=| n=5/1');
        Observer.Expect('caller', 'f1|g0 n=1');
        Observer.Expect('db', 'f0|g0');
        Observer.Expect('boundatend', 'No');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure RXX_I2()
    var
        R: Record "XMB Row";
        N: Integer;
        Sub: Codeunit "XMB Manual SI Sub";
        Sub2: Codeunit "XMB Manual SI Sub";
        Ok: Boolean;
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        StartWithRow();
        BindSubscription(Sub);
        Ok := BindSubscription(Sub2);
        Observer.Observe('bind2', Format(Ok));
        R.Get('A');
        R.Mode := 'M';
        R.Fld := 'f1';
        N := 1;
        R.RaiseXX(5, N);
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, N);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('bind2', 'No');
        Observer.Expect('fired', '1');
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'P pre rec=f1|g0 x=|');
        Observer.Expect('l2', 'I RXX rec=f1|g0 x=| n=5/1');
        Observer.Expect('l3', 'P post rec=f1|g0 x=| n=5/101');
        Observer.Expect('caller', 'f1|g0 n=101');
        Observer.Expect('db', 'f0|g0');
        Observer.Expect('boundatend', 'Yes');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure RXX_I2U()
    var
        R: Record "XMB Row";
        N: Integer;
        Sub: Codeunit "XMB Manual SI Sub";
        Sub2: Codeunit "XMB Manual SI Sub";
        Ok: Boolean;
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        StartWithRow();
        BindSubscription(Sub);
        Ok := BindSubscription(Sub2);
        Observer.Observe('bind2', Format(Ok));
        UnbindSubscription(Sub);
        R.Get('A');
        R.Mode := 'M';
        R.Fld := 'f1';
        N := 1;
        R.RaiseXX(5, N);
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, N);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('bind2', 'No');
        Observer.Expect('fired', '0');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'P pre rec=f1|g0 x=|');
        Observer.Expect('l2', 'P post rec=f1|g0 x=| n=5/1');
        Observer.Expect('caller', 'f1|g0 n=1');
        Observer.Expect('db', 'f0|g0');
        Observer.Expect('boundatend', 'No');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure RXX_ILP()
    var
        R: Record "XMB Row";
        N: Integer;
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        StartWithRow();
        BindInLocalProcedure();
        R.Get('A');
        R.Mode := 'M';
        R.Fld := 'f1';
        N := 1;
        R.RaiseXX(5, N);
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, N);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('fired', '1');
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'P pre rec=f1|g0 x=|');
        Observer.Expect('l2', 'I RXX rec=f1|g0 x=| n=5/1');
        Observer.Expect('l3', 'P post rec=f1|g0 x=| n=5/101');
        Observer.Expect('caller', 'f1|g0 n=101');
        Observer.Expect('db', 'f0|g0');
        Observer.Expect('boundatend', 'Yes');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure RXX_IHL()
    var
        R: Record "XMB Row";
        N: Integer;
        Helper: Codeunit "XMB SI Bind Helper";
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        StartWithRow();
        Helper.BindLocal();
        R.Get('A');
        R.Mode := 'M';
        R.Fld := 'f1';
        N := 1;
        R.RaiseXX(5, N);
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, N);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('fired', '1');
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'P pre rec=f1|g0 x=|');
        Observer.Expect('l2', 'I RXX rec=f1|g0 x=| n=5/1');
        Observer.Expect('l3', 'P post rec=f1|g0 x=| n=5/101');
        Observer.Expect('caller', 'f1|g0 n=101');
        Observer.Expect('db', 'f0|g0');
        Observer.Expect('boundatend', 'Yes');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure RXX_IC()
    var
        R: Record "XMB Row";
        N: Integer;
        Sub: Codeunit "XMB Manual SI Sub";
        Probe: Codeunit "XMB Manual SI Sub";
        Observer: Codeunit "Probe Observer";
    begin
        UnbindSI();
        Probe.Reset();
        StartWithRow();
        BindSubscription(Sub);
        Clear(Sub);
        R.Get('A');
        R.Mode := 'M';
        R.Fld := 'f1';
        N := 1;
        R.RaiseXX(5, N);
        Observer.Observe('fired', Format(Probe.Fired()));
        ObserveAll(Observer, R, N);
        ObserveBound(Observer, 'boundatend', 'Z1');
        UnbindSI();
        ObserveBound(Observer, 'boundaftercleanup', 'Z2');
        Observer.Expect('fired', '1');
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'P pre rec=f1|g0 x=|');
        Observer.Expect('l2', 'I RXX rec=f1|g0 x=| n=5/1');
        Observer.Expect('l3', 'P post rec=f1|g0 x=| n=5/101');
        Observer.Expect('caller', 'f1|g0 n=101');
        Observer.Expect('db', 'f0|g0');
        Observer.Expect('boundatend', 'Yes');
        Observer.Expect('boundaftercleanup', 'No');
        Observer.Verify();
    end;

    local procedure Start()
    var
        R: Record "XMB Row";
        L: Record "XMB Log";
    begin
        R.DeleteAll(false);
        L.DeleteAll(false);
    end;

    // The row the Modify, Validate and Raise acts work on; written before any binding, Mode blank, then the log is emptied.
    local procedure StartWithRow()
    var
        R: Record "XMB Row";
        L: Record "XMB Log";
    begin
        Start();
        R.Init();
        R."No." := 'A';
        R.Fld := 'f0';
        R.Mark := 'g0';
        R.Insert(false);
        L.DeleteAll(false);
    end;

    local procedure ObserveAll(var Observer: Codeunit "Probe Observer"; var R: Record "XMB Row"; N: Integer)
    var
        L: Record "XMB Log";
        Db: Record "XMB Row";
        i: Integer;
    begin
        Observer.Observe('lines', Format(L.Count()));
        if L.FindSet() then
            repeat
                i += 1;
                Observer.Observe('l' + Format(i), L.Line);
            until L.Next() = 0;
        Observer.Observe('caller', R.Fld + '|' + R.Mark + ' n=' + Format(N));
        if Db.Get('A') then
            Observer.Observe('db', Db.Fld + '|' + Db.Mark)
        else
            Observer.Observe('db', 'none');
    end;

    local procedure BindInLocalProcedure()
    var
        Sub: Codeunit "XMB Manual SI Sub";
    begin
        BindSubscription(Sub);
    end;

    // UnbindSubscription three times through a fresh variable (the single instance): a binding a test left behind does not reach the next test.
    local procedure UnbindSI()
    var
        Sub: Codeunit "XMB Manual SI Sub";
    begin
        UnbindSubscription(Sub);
        UnbindSubscription(Sub);
        UnbindSubscription(Sub);
    end;

    // Whether the single instance is bound now: insert one more row and see whether its subscriber counted it.
    local procedure ObserveBound(var Observer: Codeunit "Probe Observer"; ObservedName: Text; RowNo: Code[20])
    var
        Sub: Codeunit "XMB Manual SI Sub";
        R: Record "XMB Row";
        Before: Integer;
    begin
        Before := Sub.Fired();
        R.Init();
        R."No." := RowNo;
        R.Insert(false);
        Observer.Observe(ObservedName, Format(Sub.Fired() > Before));
    end;
}
