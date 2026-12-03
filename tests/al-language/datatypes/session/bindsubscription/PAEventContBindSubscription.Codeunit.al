// Observe-only probes (writer A). Rows: Events (DeleteAll events, validate events, CurrFieldNo, rename RunTrigger,
// failing writes with subscribers, shared xRec, static subscriber instance, order, BindSubscription), table extension
// triggers, record errors, SystemId before OnInsert, Rename to same key, Find('=>').
codeunit 56276 "PA Event Cont BindSubscription"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Start(var L: Codeunit "PA Ev Log")
    var
        R: Record "PA Ev Row";
    begin
        R.DeleteAll();
        L.Reset();
    end;

    [Test]
    procedure BindSubscription_Twice_Statement()
    var
        O: Codeunit "Probe Observer";
        L: Codeunit "PA Ev Log";
        Sub: Codeunit "PA Ev Manual";
    begin
        Start(L);
        BindSubscription(Sub);
        asserterror BindSubscription(Sub);
        O.ObserveError('bind_twice_same_instance');
        UnbindSubscription(Sub);
        O.Expect('bind_twice_same_instance|text', 'The binding of codeunit 69809 was unsuccessful. The codeunit has already been bound.');
        O.Expect('bind_twice_same_instance|code', 'EventBinding');
        O.Verify();
    end;

    [Test]
    procedure BindSubscription_ManualCountsAndUnbind()
    var
        O: Codeunit "Probe Observer";
        L: Codeunit "PA Ev Log";
        Sub: Codeunit "PA Ev Manual";
        R: Record "PA Ev Row";
    begin
        Start(L);
        BindSubscription(Sub);
        R.Id := 1;
        R.Insert(false);
        R.Id := 2;
        R.Insert(false);
        O.Observe('bound_log', L.Text());
        O.Observe('unbind_result', Format(UnbindSubscription(Sub)));
        L.Reset();
        R.Id := 3;
        R.Insert(false);
        O.Observe('after_unbind_log', L.Text());
        O.Observe('unbind_again_result', Format(UnbindSubscription(Sub)));
        O.Expect('bound_log', 'order Alpha (codeunit 69806, declared 2nd of 3) ; sub BeforeInsert runtrigger=No sysid_null=No ; order Mid (codeunit 69806, declared 3rd of 3) ; order Zeta (codeunit 69806, declared 1st of 3) ; order codeunit 69807 ; sub AfterInsert runtrigger=No sysid_null=No ; stateful static subscriber counter=1 ; manual subscriber counter=1 ; order Alpha (codeunit 69806, declared 2nd of 3) ; sub BeforeInsert runtrigger=No sysid_null=No ; order Mid (codeunit 69806, declared 3rd of 3) ; order Zeta (codeunit 69806, declared 1st of 3) ; order codeunit 69807 ; sub AfterInsert runtrigger=No sysid_null=No ; stateful static subscriber counter=1 ; manual subscriber counter=2 ; ');
        O.Expect('unbind_result', 'Yes');
        O.Expect('after_unbind_log', 'order Alpha (codeunit 69806, declared 2nd of 3) ; sub BeforeInsert runtrigger=No sysid_null=No ; order Mid (codeunit 69806, declared 3rd of 3) ; order Zeta (codeunit 69806, declared 1st of 3) ; order codeunit 69807 ; sub AfterInsert runtrigger=No sysid_null=No ; stateful static subscriber counter=1 ; ');
        O.Expect('unbind_again_result', 'Yes');
        O.Verify();
    end;

    [Test]
    procedure BindSubscription_NonManualCodeunit_Statement()
    var
        O: Codeunit "Probe Observer";
        Static: Codeunit "PA Ev Subs";
    begin
        asserterror BindSubscription(Static);
        O.ObserveError('bind_non_manual');
        O.Expect('bind_non_manual|text', 'The binding of codeunit 69806 was unsuccessful. The codeunit does not use manual binding');
        O.Expect('bind_non_manual|code', 'EventBinding');
        O.Verify();
    end;
}
