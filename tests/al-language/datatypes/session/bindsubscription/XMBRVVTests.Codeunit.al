// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-bindsubscription-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); the XMB objects of XRecManualBindObjects.al (78140-78148).
// Probe (al-runner issue 6924): what Rec and xRec a manually bound event subscriber sees, and whether its changes reach the
//   caller, for one act (RVV) over every binding shape. Written against BC 29.0, 28.5 and 27.5 in a standalone app with the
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

codeunit 78155 "XMB RVV Tests"
{
    Subtype = Test;

    [Test]
    procedure RVV_ST()
    var
        R: Record "XMB Row";
        N: Integer;
        Observer: Codeunit "Probe Observer";
    begin
        StartWithRow();
        R.Get('A');
        R.Mode := 'S';
        R.Fld := 'f1';
        N := 1;
        R.RaiseVV(5, N);
        ObserveAll(Observer, R, N);
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'P pre rec=f1|g0 x=|');
        Observer.Expect('l2', 'S RVV rec=f1|g0 x=| n=5/1');
        Observer.Expect('l3', 'P post rec=f1|g0SRVV; x=|xSRVV; n=5/101');
        Observer.Expect('caller', 'f1|g0SRVV; n=101');
        Observer.Expect('db', 'f0|g0');
        Observer.Verify();
    end;

    [Test]
    procedure RVV_STI()
    var
        R: Record "XMB Row";
        N: Integer;
        Observer: Codeunit "Probe Observer";
    begin
        StartWithRow();
        R.Get('A');
        R.Mode := 'T';
        R.Fld := 'f1';
        N := 1;
        R.RaiseVV(5, N);
        ObserveAll(Observer, R, N);
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'P pre rec=f1|g0 x=|');
        Observer.Expect('l2', 'SS RVV rec=f1|g0 x=| n=5/1');
        Observer.Expect('l3', 'P post rec=f1|g0SSRVV; x=|xSSRVV; n=5/101');
        Observer.Expect('caller', 'f1|g0SSRVV; n=101');
        Observer.Expect('db', 'f0|g0');
        Observer.Verify();
    end;

    [Test]
    procedure RVV_M0()
    var
        R: Record "XMB Row";
        N: Integer;
        Observer: Codeunit "Probe Observer";
    begin
        StartWithRow();
        R.Get('A');
        R.Mode := 'M';
        R.Fld := 'f1';
        N := 1;
        R.RaiseVV(5, N);
        ObserveAll(Observer, R, N);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'P pre rec=f1|g0 x=|');
        Observer.Expect('l2', 'P post rec=f1|g0 x=| n=5/1');
        Observer.Expect('caller', 'f1|g0 n=1');
        Observer.Expect('db', 'f0|g0');
        Observer.Verify();
    end;

    [Test]
    procedure RVV_M1()
    var
        R: Record "XMB Row";
        N: Integer;
        Sub: Codeunit "XMB Manual Sub";
        Observer: Codeunit "Probe Observer";
    begin
        StartWithRow();
        BindSubscription(Sub);
        R.Get('A');
        R.Mode := 'M';
        R.Fld := 'f1';
        N := 1;
        R.RaiseVV(5, N);
        Observer.Observe('fired', Format(Sub.Fired()));
        ObserveAll(Observer, R, N);
        Observer.Expect('fired', '1');
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'P pre rec=f1|g0 x=|');
        Observer.Expect('l2', 'M RVV rec=f1|g0 x=| n=5/1');
        Observer.Expect('l3', 'P post rec=f1|g0MRVV; x=|xMRVV; n=5/101');
        Observer.Expect('caller', 'f1|g0MRVV; n=101');
        Observer.Expect('db', 'f0|g0');
        Observer.Verify();
    end;

    [Test]
    procedure RVV_MU()
    var
        R: Record "XMB Row";
        N: Integer;
        Sub: Codeunit "XMB Manual Sub";
        Observer: Codeunit "Probe Observer";
    begin
        StartWithRow();
        BindSubscription(Sub);
        UnbindSubscription(Sub);
        R.Get('A');
        R.Mode := 'M';
        R.Fld := 'f1';
        N := 1;
        R.RaiseVV(5, N);
        Observer.Observe('fired', Format(Sub.Fired()));
        ObserveAll(Observer, R, N);
        Observer.Expect('fired', '0');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'P pre rec=f1|g0 x=|');
        Observer.Expect('l2', 'P post rec=f1|g0 x=| n=5/1');
        Observer.Expect('caller', 'f1|g0 n=1');
        Observer.Expect('db', 'f0|g0');
        Observer.Verify();
    end;

    [Test]
    procedure RVV_MUB()
    var
        R: Record "XMB Row";
        N: Integer;
        Sub: Codeunit "XMB Manual Sub";
        Observer: Codeunit "Probe Observer";
    begin
        StartWithRow();
        BindSubscription(Sub);
        UnbindSubscription(Sub);
        BindSubscription(Sub);
        R.Get('A');
        R.Mode := 'M';
        R.Fld := 'f1';
        N := 1;
        R.RaiseVV(5, N);
        Observer.Observe('fired', Format(Sub.Fired()));
        ObserveAll(Observer, R, N);
        Observer.Expect('fired', '1');
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'P pre rec=f1|g0 x=|');
        Observer.Expect('l2', 'M RVV rec=f1|g0 x=| n=5/1');
        Observer.Expect('l3', 'P post rec=f1|g0MRVV; x=|xMRVV; n=5/101');
        Observer.Expect('caller', 'f1|g0MRVV; n=101');
        Observer.Expect('db', 'f0|g0');
        Observer.Verify();
    end;

    [Test]
    procedure RVV_M2SR()
    var
        R: Record "XMB Row";
        N: Integer;
        Sub: Codeunit "XMB Manual Sub";
        Ok: Boolean;
        Observer: Codeunit "Probe Observer";
    begin
        StartWithRow();
        Ok := BindSubscription(Sub);
        Observer.Observe('bind1', Format(Ok));
        Ok := BindSubscription(Sub);
        Observer.Observe('bind2', Format(Ok));
        R.Get('A');
        R.Mode := 'M';
        R.Fld := 'f1';
        N := 1;
        R.RaiseVV(5, N);
        Observer.Observe('fired', Format(Sub.Fired()));
        ObserveAll(Observer, R, N);
        Observer.Expect('bind1', 'Yes');
        Observer.Expect('bind2', 'No');
        Observer.Expect('fired', '1');
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'P pre rec=f1|g0 x=|');
        Observer.Expect('l2', 'M RVV rec=f1|g0 x=| n=5/1');
        Observer.Expect('l3', 'P post rec=f1|g0MRVV; x=|xMRVV; n=5/101');
        Observer.Expect('caller', 'f1|g0MRVV; n=101');
        Observer.Expect('db', 'f0|g0');
        Observer.Verify();
    end;

    [Test]
    procedure RVV_M2SRU()
    var
        R: Record "XMB Row";
        N: Integer;
        Sub: Codeunit "XMB Manual Sub";
        Ok: Boolean;
        Observer: Codeunit "Probe Observer";
    begin
        StartWithRow();
        BindSubscription(Sub);
        Ok := BindSubscription(Sub);
        Observer.Observe('bind2', Format(Ok));
        UnbindSubscription(Sub);
        R.Get('A');
        R.Mode := 'M';
        R.Fld := 'f1';
        N := 1;
        R.RaiseVV(5, N);
        Observer.Observe('fired', Format(Sub.Fired()));
        ObserveAll(Observer, R, N);
        Observer.Expect('bind2', 'No');
        Observer.Expect('fired', '0');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'P pre rec=f1|g0 x=|');
        Observer.Expect('l2', 'P post rec=f1|g0 x=| n=5/1');
        Observer.Expect('caller', 'f1|g0 n=1');
        Observer.Expect('db', 'f0|g0');
        Observer.Verify();
    end;

    [Test]
    procedure RVV_M2D()
    var
        R: Record "XMB Row";
        N: Integer;
        Sub: Codeunit "XMB Manual Sub";
        Sub2: Codeunit "XMB Manual Sub";
        Observer: Codeunit "Probe Observer";
    begin
        StartWithRow();
        Sub.SetId('1');
        Sub2.SetId('2');
        BindSubscription(Sub);
        BindSubscription(Sub2);
        R.Get('A');
        R.Mode := 'M';
        R.Fld := 'f1';
        N := 1;
        R.RaiseVV(5, N);
        Observer.Observe('fired1', Format(Sub.Fired()));
        Observer.Observe('fired2', Format(Sub2.Fired()));
        ObserveAll(Observer, R, N);
        Observer.Expect('fired1', '1');
        Observer.Expect('fired2', '1');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'P pre rec=f1|g0 x=|');
        Observer.Expect('l2', 'M1 RVV rec=f1|g0 x=| n=5/1');
        Observer.Expect('l3', 'M2 RVV rec=f1|g0M1RVV; x=|xM1RVV; n=5/101');
        Observer.Expect('l4', 'P post rec=f1|g0M1RVV;M2RVV; x=|xM1RVV;xM2RVV; n=5/201');
        Observer.Expect('caller', 'f1|g0M1RVV;M2RVV; n=201');
        Observer.Expect('db', 'f0|g0');
        Observer.Verify();
    end;

    [Test]
    procedure RVV_MC()
    var
        R: Record "XMB Row";
        N: Integer;
        Sub: Codeunit "XMB Manual Sub";
        Observer: Codeunit "Probe Observer";
    begin
        StartWithRow();
        BindSubscription(Sub);
        Clear(Sub);
        R.Get('A');
        R.Mode := 'M';
        R.Fld := 'f1';
        N := 1;
        R.RaiseVV(5, N);
        Observer.Observe('fired', Format(Sub.Fired()));
        ObserveAll(Observer, R, N);
        Observer.Expect('fired', '0');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'P pre rec=f1|g0 x=|');
        Observer.Expect('l2', 'P post rec=f1|g0 x=| n=5/1');
        Observer.Expect('caller', 'f1|g0 n=1');
        Observer.Expect('db', 'f0|g0');
        Observer.Verify();
    end;

    [Test]
    procedure RVV_MA()
    var
        R: Record "XMB Row";
        N: Integer;
        Sub: Codeunit "XMB Manual Sub";
        Sub2: Codeunit "XMB Manual Sub";
        Observer: Codeunit "Probe Observer";
    begin
        StartWithRow();
        BindSubscription(Sub);
        Sub2 := Sub;
        Clear(Sub);
        R.Get('A');
        R.Mode := 'M';
        R.Fld := 'f1';
        N := 1;
        R.RaiseVV(5, N);
        Observer.Observe('fired2', Format(Sub2.Fired()));
        ObserveAll(Observer, R, N);
        Observer.Expect('fired2', '1');
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'P pre rec=f1|g0 x=|');
        Observer.Expect('l2', 'M RVV rec=f1|g0 x=| n=5/1');
        Observer.Expect('l3', 'P post rec=f1|g0MRVV; x=|xMRVV; n=5/101');
        Observer.Expect('caller', 'f1|g0MRVV; n=101');
        Observer.Expect('db', 'f0|g0');
        Observer.Verify();
    end;

    [Test]
    procedure RVV_MLP()
    var
        R: Record "XMB Row";
        N: Integer;
        Observer: Codeunit "Probe Observer";
    begin
        StartWithRow();
        BindInLocalProcedure();
        R.Get('A');
        R.Mode := 'M';
        R.Fld := 'f1';
        N := 1;
        R.RaiseVV(5, N);
        ObserveAll(Observer, R, N);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'P pre rec=f1|g0 x=|');
        Observer.Expect('l2', 'P post rec=f1|g0 x=| n=5/1');
        Observer.Expect('caller', 'f1|g0 n=1');
        Observer.Expect('db', 'f0|g0');
        Observer.Verify();
    end;

    [Test]
    procedure RVV_MHL()
    var
        R: Record "XMB Row";
        N: Integer;
        Helper: Codeunit "XMB Bind Helper";
        Observer: Codeunit "Probe Observer";
    begin
        StartWithRow();
        Helper.BindLocal();
        R.Get('A');
        R.Mode := 'M';
        R.Fld := 'f1';
        N := 1;
        R.RaiseVV(5, N);
        ObserveAll(Observer, R, N);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'P pre rec=f1|g0 x=|');
        Observer.Expect('l2', 'P post rec=f1|g0 x=| n=5/1');
        Observer.Expect('caller', 'f1|g0 n=1');
        Observer.Expect('db', 'f0|g0');
        Observer.Verify();
    end;

    [Test]
    procedure RVV_MHV()
    var
        R: Record "XMB Row";
        N: Integer;
        Sub: Codeunit "XMB Manual Sub";
        Helper: Codeunit "XMB Bind Helper";
        Observer: Codeunit "Probe Observer";
    begin
        StartWithRow();
        Helper.BindVar(Sub);
        R.Get('A');
        R.Mode := 'M';
        R.Fld := 'f1';
        N := 1;
        R.RaiseVV(5, N);
        Observer.Observe('fired', Format(Sub.Fired()));
        ObserveAll(Observer, R, N);
        Observer.Expect('fired', '1');
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'P pre rec=f1|g0 x=|');
        Observer.Expect('l2', 'M RVV rec=f1|g0 x=| n=5/1');
        Observer.Expect('l3', 'P post rec=f1|g0MRVV; x=|xMRVV; n=5/101');
        Observer.Expect('caller', 'f1|g0MRVV; n=101');
        Observer.Expect('db', 'f0|g0');
        Observer.Verify();
    end;

    [Test]
    procedure RVV_MHG()
    var
        R: Record "XMB Row";
        N: Integer;
        Helper: Codeunit "XMB Bind Helper";
        Observer: Codeunit "Probe Observer";
    begin
        StartWithRow();
        Helper.BindGlobal();
        R.Get('A');
        R.Mode := 'M';
        R.Fld := 'f1';
        N := 1;
        R.RaiseVV(5, N);
        Observer.Observe('firedg', Format(Helper.GlobalFired()));
        ObserveAll(Observer, R, N);
        Observer.Expect('firedg', '1');
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'P pre rec=f1|g0 x=|');
        Observer.Expect('l2', 'M RVV rec=f1|g0 x=| n=5/1');
        Observer.Expect('l3', 'P post rec=f1|g0MRVV; x=|xMRVV; n=5/101');
        Observer.Expect('caller', 'f1|g0MRVV; n=101');
        Observer.Expect('db', 'f0|g0');
        Observer.Verify();
    end;

    [Test]
    procedure RVV_MHGC()
    var
        R: Record "XMB Row";
        N: Integer;
        Helper: Codeunit "XMB Bind Helper";
        Observer: Codeunit "Probe Observer";
    begin
        StartWithRow();
        Helper.BindGlobal();
        Clear(Helper);
        R.Get('A');
        R.Mode := 'M';
        R.Fld := 'f1';
        N := 1;
        R.RaiseVV(5, N);
        Observer.Observe('firedg', Format(Helper.GlobalFired()));
        ObserveAll(Observer, R, N);
        Observer.Expect('firedg', '0');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'P pre rec=f1|g0 x=|');
        Observer.Expect('l2', 'P post rec=f1|g0 x=| n=5/1');
        Observer.Expect('caller', 'f1|g0 n=1');
        Observer.Expect('db', 'f0|g0');
        Observer.Verify();
    end;

    [Test]
    procedure RVV_MUN()
    var
        R: Record "XMB Row";
        N: Integer;
        Sub: Codeunit "XMB Manual Sub";
        Ok: Boolean;
        Observer: Codeunit "Probe Observer";
    begin
        StartWithRow();
        Ok := UnbindSubscription(Sub);
        Observer.Observe('unbind', Format(Ok));
        R.Get('A');
        R.Mode := 'M';
        R.Fld := 'f1';
        N := 1;
        R.RaiseVV(5, N);
        Observer.Observe('fired', Format(Sub.Fired()));
        ObserveAll(Observer, R, N);
        Observer.Expect('unbind', 'Yes');
        Observer.Expect('fired', '0');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'P pre rec=f1|g0 x=|');
        Observer.Expect('l2', 'P post rec=f1|g0 x=| n=5/1');
        Observer.Expect('caller', 'f1|g0 n=1');
        Observer.Expect('db', 'f0|g0');
        Observer.Verify();
    end;

    [Test]
    procedure RVV_MUNP()
    var
        R: Record "XMB Row";
        N: Integer;
        Sub: Codeunit "XMB Manual Sub";
        Observer: Codeunit "Probe Observer";
    begin
        StartWithRow();
        UnbindSubscription(Sub);
        R.Get('A');
        R.Mode := 'M';
        R.Fld := 'f1';
        N := 1;
        R.RaiseVV(5, N);
        Observer.Observe('fired', Format(Sub.Fired()));
        ObserveAll(Observer, R, N);
        Observer.Expect('fired', '0');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'P pre rec=f1|g0 x=|');
        Observer.Expect('l2', 'P post rec=f1|g0 x=| n=5/1');
        Observer.Expect('caller', 'f1|g0 n=1');
        Observer.Expect('db', 'f0|g0');
        Observer.Verify();
    end;

    [Test]
    procedure RVV_MUD()
    var
        R: Record "XMB Row";
        N: Integer;
        Sub: Codeunit "XMB Manual Sub";
        Sub2: Codeunit "XMB Manual Sub";
        Ok: Boolean;
        Observer: Codeunit "Probe Observer";
    begin
        StartWithRow();
        Sub.SetId('1');
        BindSubscription(Sub);
        Ok := UnbindSubscription(Sub2);
        Observer.Observe('unbind', Format(Ok));
        R.Get('A');
        R.Mode := 'M';
        R.Fld := 'f1';
        N := 1;
        R.RaiseVV(5, N);
        Observer.Observe('fired', Format(Sub.Fired()));
        ObserveAll(Observer, R, N);
        Observer.Expect('unbind', 'Yes');
        Observer.Expect('fired', '1');
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'P pre rec=f1|g0 x=|');
        Observer.Expect('l2', 'M1 RVV rec=f1|g0 x=| n=5/1');
        Observer.Expect('l3', 'P post rec=f1|g0M1RVV; x=|xM1RVV; n=5/101');
        Observer.Expect('caller', 'f1|g0M1RVV; n=101');
        Observer.Expect('db', 'f0|g0');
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
        Sub: Codeunit "XMB Manual Sub";
    begin
        BindSubscription(Sub);
    end;
}
