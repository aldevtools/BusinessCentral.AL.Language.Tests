// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-bindsubscription-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); the XMB objects of XRecManualBindObjects.al (78140-78148).
// Probe (al-runner issue 6924): what Rec and xRec a manually bound event subscriber sees, and whether its changes reach the
//   caller, for one act (Ins) over every binding shape. Written against BC 29.0, 28.5 and 27.5 in a standalone app with the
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

codeunit 78150 "XMB Ins Tests"
{
    Subtype = Test;

    [Test]
    procedure Ins_ST()
    var
        R: Record "XMB Row";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        R.Init();
        R."No." := 'A';
        R.Mode := 'S';
        R.Fld := 'f0';
        R.Insert(true);
        ObserveAll(Observer, R, 0);
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'S BI rec=f0| rt=Yes');
        Observer.Expect('l2', 'T INS rec=f0|SBI;');
        Observer.Expect('l3', 'S AI rec=f0|SBI; rt=Yes');
        Observer.Expect('caller', 'f0|SBI;SAI; n=0');
        Observer.Expect('db', 'f0|SBI;');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_STI()
    var
        R: Record "XMB Row";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        R.Init();
        R."No." := 'A';
        R.Mode := 'T';
        R.Fld := 'f0';
        R.Insert(true);
        ObserveAll(Observer, R, 0);
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'SS BI rec=f0| rt=Yes');
        Observer.Expect('l2', 'T INS rec=f0|SSBI;');
        Observer.Expect('l3', 'SS AI rec=f0|SSBI; rt=Yes');
        Observer.Expect('caller', 'f0|SSBI;SSAI; n=0');
        Observer.Expect('db', 'f0|SSBI;');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_M0()
    var
        R: Record "XMB Row";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        R.Init();
        R."No." := 'A';
        R.Mode := 'M';
        R.Fld := 'f0';
        R.Insert(true);
        ObserveAll(Observer, R, 0);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'T INS rec=f0|');
        Observer.Expect('caller', 'f0| n=0');
        Observer.Expect('db', 'f0|');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_M1()
    var
        R: Record "XMB Row";
        Sub: Codeunit "XMB Manual Sub";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        BindSubscription(Sub);
        R.Init();
        R."No." := 'A';
        R.Mode := 'M';
        R.Fld := 'f0';
        R.Insert(true);
        Observer.Observe('fired', Format(Sub.Fired()));
        ObserveAll(Observer, R, 0);
        Observer.Expect('fired', '2');
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'M BI rec=f0| rt=Yes');
        Observer.Expect('l2', 'T INS rec=f0|MBI;');
        Observer.Expect('l3', 'M AI rec=f0|MBI; rt=Yes');
        Observer.Expect('caller', 'f0|MBI;MAI; n=0');
        Observer.Expect('db', 'f0|MBI;');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_MU()
    var
        R: Record "XMB Row";
        Sub: Codeunit "XMB Manual Sub";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        BindSubscription(Sub);
        UnbindSubscription(Sub);
        R.Init();
        R."No." := 'A';
        R.Mode := 'M';
        R.Fld := 'f0';
        R.Insert(true);
        Observer.Observe('fired', Format(Sub.Fired()));
        ObserveAll(Observer, R, 0);
        Observer.Expect('fired', '0');
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'T INS rec=f0|');
        Observer.Expect('caller', 'f0| n=0');
        Observer.Expect('db', 'f0|');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_MUB()
    var
        R: Record "XMB Row";
        Sub: Codeunit "XMB Manual Sub";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        BindSubscription(Sub);
        UnbindSubscription(Sub);
        BindSubscription(Sub);
        R.Init();
        R."No." := 'A';
        R.Mode := 'M';
        R.Fld := 'f0';
        R.Insert(true);
        Observer.Observe('fired', Format(Sub.Fired()));
        ObserveAll(Observer, R, 0);
        Observer.Expect('fired', '2');
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'M BI rec=f0| rt=Yes');
        Observer.Expect('l2', 'T INS rec=f0|MBI;');
        Observer.Expect('l3', 'M AI rec=f0|MBI; rt=Yes');
        Observer.Expect('caller', 'f0|MBI;MAI; n=0');
        Observer.Expect('db', 'f0|MBI;');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_M2S()
    var
        R: Record "XMB Row";
        Sub: Codeunit "XMB Manual Sub";
        Observer: Codeunit "Probe Observer";
    begin
        BindSubscription(Sub);
        asserterror BindSubscription(Sub);
        Observer.ObserveError('bind2');
        Start();
        R.Init();
        R."No." := 'A';
        R.Mode := 'M';
        R.Fld := 'f0';
        R.Insert(true);
        Observer.Observe('fired', Format(Sub.Fired()));
        ObserveAll(Observer, R, 0);
        Observer.Expect('bind2|text', 'The binding of codeunit 78144 was unsuccessful. The codeunit has already been bound.');
        Observer.Expect('bind2|code', 'EventBinding');
        Observer.Expect('fired', '2');
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'M BI rec=f0| rt=Yes');
        Observer.Expect('l2', 'T INS rec=f0|MBI;');
        Observer.Expect('l3', 'M AI rec=f0|MBI; rt=Yes');
        Observer.Expect('caller', 'f0|MBI;MAI; n=0');
        Observer.Expect('db', 'f0|MBI;');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_M2SR()
    var
        R: Record "XMB Row";
        Sub: Codeunit "XMB Manual Sub";
        Ok: Boolean;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Ok := BindSubscription(Sub);
        Observer.Observe('bind1', Format(Ok));
        Ok := BindSubscription(Sub);
        Observer.Observe('bind2', Format(Ok));
        R.Init();
        R."No." := 'A';
        R.Mode := 'M';
        R.Fld := 'f0';
        R.Insert(true);
        Observer.Observe('fired', Format(Sub.Fired()));
        ObserveAll(Observer, R, 0);
        Observer.Expect('bind1', 'Yes');
        Observer.Expect('bind2', 'No');
        Observer.Expect('fired', '2');
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'M BI rec=f0| rt=Yes');
        Observer.Expect('l2', 'T INS rec=f0|MBI;');
        Observer.Expect('l3', 'M AI rec=f0|MBI; rt=Yes');
        Observer.Expect('caller', 'f0|MBI;MAI; n=0');
        Observer.Expect('db', 'f0|MBI;');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_M2SRU()
    var
        R: Record "XMB Row";
        Sub: Codeunit "XMB Manual Sub";
        Ok: Boolean;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        BindSubscription(Sub);
        Ok := BindSubscription(Sub);
        Observer.Observe('bind2', Format(Ok));
        UnbindSubscription(Sub);
        R.Init();
        R."No." := 'A';
        R.Mode := 'M';
        R.Fld := 'f0';
        R.Insert(true);
        Observer.Observe('fired', Format(Sub.Fired()));
        ObserveAll(Observer, R, 0);
        Observer.Expect('bind2', 'No');
        Observer.Expect('fired', '0');
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'T INS rec=f0|');
        Observer.Expect('caller', 'f0| n=0');
        Observer.Expect('db', 'f0|');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_M2D()
    var
        R: Record "XMB Row";
        Sub: Codeunit "XMB Manual Sub";
        Sub2: Codeunit "XMB Manual Sub";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Sub.SetId('1');
        Sub2.SetId('2');
        BindSubscription(Sub);
        BindSubscription(Sub2);
        R.Init();
        R."No." := 'A';
        R.Mode := 'M';
        R.Fld := 'f0';
        R.Insert(true);
        Observer.Observe('fired1', Format(Sub.Fired()));
        Observer.Observe('fired2', Format(Sub2.Fired()));
        ObserveAll(Observer, R, 0);
        Observer.Expect('fired1', '2');
        Observer.Expect('fired2', '2');
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'M1 BI rec=f0| rt=Yes');
        Observer.Expect('l2', 'M2 BI rec=f0|M1BI; rt=Yes');
        Observer.Expect('l3', 'T INS rec=f0|M1BI;M2BI;');
        Observer.Expect('l4', 'M1 AI rec=f0|M1BI;M2BI; rt=Yes');
        Observer.Expect('l5', 'M2 AI rec=f0|M1BI;M2BI;M1AI; rt=Yes');
        Observer.Expect('caller', 'f0|M1BI;M2BI;M1AI;M2AI; n=0');
        Observer.Expect('db', 'f0|M1BI;M2BI;');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_MC()
    var
        R: Record "XMB Row";
        Sub: Codeunit "XMB Manual Sub";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        BindSubscription(Sub);
        Clear(Sub);
        R.Init();
        R."No." := 'A';
        R.Mode := 'M';
        R.Fld := 'f0';
        R.Insert(true);
        Observer.Observe('fired', Format(Sub.Fired()));
        ObserveAll(Observer, R, 0);
        Observer.Expect('fired', '0');
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'T INS rec=f0|');
        Observer.Expect('caller', 'f0| n=0');
        Observer.Expect('db', 'f0|');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_MA()
    var
        R: Record "XMB Row";
        Sub: Codeunit "XMB Manual Sub";
        Sub2: Codeunit "XMB Manual Sub";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        BindSubscription(Sub);
        Sub2 := Sub;
        Clear(Sub);
        R.Init();
        R."No." := 'A';
        R.Mode := 'M';
        R.Fld := 'f0';
        R.Insert(true);
        Observer.Observe('fired2', Format(Sub2.Fired()));
        ObserveAll(Observer, R, 0);
        Observer.Expect('fired2', '2');
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'M BI rec=f0| rt=Yes');
        Observer.Expect('l2', 'T INS rec=f0|MBI;');
        Observer.Expect('l3', 'M AI rec=f0|MBI; rt=Yes');
        Observer.Expect('caller', 'f0|MBI;MAI; n=0');
        Observer.Expect('db', 'f0|MBI;');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_MLP()
    var
        R: Record "XMB Row";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        BindInLocalProcedure();
        R.Init();
        R."No." := 'A';
        R.Mode := 'M';
        R.Fld := 'f0';
        R.Insert(true);
        ObserveAll(Observer, R, 0);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'T INS rec=f0|');
        Observer.Expect('caller', 'f0| n=0');
        Observer.Expect('db', 'f0|');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_MHL()
    var
        R: Record "XMB Row";
        Helper: Codeunit "XMB Bind Helper";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Helper.BindLocal();
        R.Init();
        R."No." := 'A';
        R.Mode := 'M';
        R.Fld := 'f0';
        R.Insert(true);
        ObserveAll(Observer, R, 0);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'T INS rec=f0|');
        Observer.Expect('caller', 'f0| n=0');
        Observer.Expect('db', 'f0|');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_MHV()
    var
        R: Record "XMB Row";
        Sub: Codeunit "XMB Manual Sub";
        Helper: Codeunit "XMB Bind Helper";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Helper.BindVar(Sub);
        R.Init();
        R."No." := 'A';
        R.Mode := 'M';
        R.Fld := 'f0';
        R.Insert(true);
        Observer.Observe('fired', Format(Sub.Fired()));
        ObserveAll(Observer, R, 0);
        Observer.Expect('fired', '2');
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'M BI rec=f0| rt=Yes');
        Observer.Expect('l2', 'T INS rec=f0|MBI;');
        Observer.Expect('l3', 'M AI rec=f0|MBI; rt=Yes');
        Observer.Expect('caller', 'f0|MBI;MAI; n=0');
        Observer.Expect('db', 'f0|MBI;');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_MHG()
    var
        R: Record "XMB Row";
        Helper: Codeunit "XMB Bind Helper";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Helper.BindGlobal();
        R.Init();
        R."No." := 'A';
        R.Mode := 'M';
        R.Fld := 'f0';
        R.Insert(true);
        Observer.Observe('firedg', Format(Helper.GlobalFired()));
        ObserveAll(Observer, R, 0);
        Observer.Expect('firedg', '2');
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'M BI rec=f0| rt=Yes');
        Observer.Expect('l2', 'T INS rec=f0|MBI;');
        Observer.Expect('l3', 'M AI rec=f0|MBI; rt=Yes');
        Observer.Expect('caller', 'f0|MBI;MAI; n=0');
        Observer.Expect('db', 'f0|MBI;');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_MHGC()
    var
        R: Record "XMB Row";
        Helper: Codeunit "XMB Bind Helper";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Helper.BindGlobal();
        Clear(Helper);
        R.Init();
        R."No." := 'A';
        R.Mode := 'M';
        R.Fld := 'f0';
        R.Insert(true);
        Observer.Observe('firedg', Format(Helper.GlobalFired()));
        ObserveAll(Observer, R, 0);
        Observer.Expect('firedg', '0');
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'T INS rec=f0|');
        Observer.Expect('caller', 'f0| n=0');
        Observer.Expect('db', 'f0|');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_MUN()
    var
        R: Record "XMB Row";
        Sub: Codeunit "XMB Manual Sub";
        Ok: Boolean;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Ok := UnbindSubscription(Sub);
        Observer.Observe('unbind', Format(Ok));
        R.Init();
        R."No." := 'A';
        R.Mode := 'M';
        R.Fld := 'f0';
        R.Insert(true);
        Observer.Observe('fired', Format(Sub.Fired()));
        ObserveAll(Observer, R, 0);
        Observer.Expect('unbind', 'Yes');
        Observer.Expect('fired', '0');
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'T INS rec=f0|');
        Observer.Expect('caller', 'f0| n=0');
        Observer.Expect('db', 'f0|');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_MUNP()
    var
        R: Record "XMB Row";
        Sub: Codeunit "XMB Manual Sub";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        UnbindSubscription(Sub);
        R.Init();
        R."No." := 'A';
        R.Mode := 'M';
        R.Fld := 'f0';
        R.Insert(true);
        Observer.Observe('fired', Format(Sub.Fired()));
        ObserveAll(Observer, R, 0);
        Observer.Expect('fired', '0');
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'T INS rec=f0|');
        Observer.Expect('caller', 'f0| n=0');
        Observer.Expect('db', 'f0|');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_MUD()
    var
        R: Record "XMB Row";
        Sub: Codeunit "XMB Manual Sub";
        Sub2: Codeunit "XMB Manual Sub";
        Ok: Boolean;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Sub.SetId('1');
        BindSubscription(Sub);
        Ok := UnbindSubscription(Sub2);
        Observer.Observe('unbind', Format(Ok));
        R.Init();
        R."No." := 'A';
        R.Mode := 'M';
        R.Fld := 'f0';
        R.Insert(true);
        Observer.Observe('fired', Format(Sub.Fired()));
        ObserveAll(Observer, R, 0);
        Observer.Expect('unbind', 'Yes');
        Observer.Expect('fired', '2');
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'M1 BI rec=f0| rt=Yes');
        Observer.Expect('l2', 'T INS rec=f0|M1BI;');
        Observer.Expect('l3', 'M1 AI rec=f0|M1BI; rt=Yes');
        Observer.Expect('caller', 'f0|M1BI;M1AI; n=0');
        Observer.Expect('db', 'f0|M1BI;');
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
