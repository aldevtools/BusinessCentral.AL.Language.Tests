// Observe-only probes (writer A). Rows: Events (DeleteAll events, validate events, CurrFieldNo, rename RunTrigger,
// failing writes with subscribers, shared xRec, static subscriber instance, order, BindSubscription), table extension
// triggers, record errors, SystemId before OnInsert, Rename to same key, Find('=>').
codeunit 56279 "PA Event Contra SingleInstance"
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
    procedure StaticSubscriber_NotSingleInstance_State()
    var
        O: Codeunit "Probe Observer";
        L: Codeunit "PA Ev Log";
        R: Record "PA Ev Row";
    begin
        Start(L);
        L.Reset();
        R.Id := 1;
        R.Insert(false);
        R.Id := 2;
        R.Insert(false);
        R.Id := 3;
        R.Insert(false);
        O.Observe('log', L.Text());
        O.Expect('log', 'order Alpha (codeunit 69806, declared 2nd of 3) ; sub BeforeInsert runtrigger=No sysid_null=No ; order Mid (codeunit 69806, declared 3rd of 3) ; order Zeta (codeunit 69806, declared 1st of 3) ; order codeunit 69807 ; sub AfterInsert runtrigger=No sysid_null=No ; stateful static subscriber counter=1 ; order Alpha (codeunit 69806, declared 2nd of 3) ; sub BeforeInsert runtrigger=No sysid_null=No ; order Mid (codeunit 69806, declared 3rd of 3) ; order Zeta (codeunit 69806, declared 1st of 3) ; order codeunit 69807 ; sub AfterInsert runtrigger=No sysid_null=No ; stateful static subscriber counter=1 ; order Alpha (codeunit 69806, declared 2nd of 3) ; sub BeforeInsert runtrigger=No sysid_null=No ; order Mid (codeunit 69806, declared 3rd of 3) ; order Zeta (codeunit 69806, declared 1st of 3) ; order codeunit 69807 ; sub AfterInsert runtrigger=No sysid_null=No ; stateful static subscriber counter=1 ; ');
        O.Verify();
    end;

    [TryFunction]
    local procedure BskTryBindSI(var C: Codeunit "LT BSK Manual SI")
    begin
        BindSubscription(C);
    end;

    local procedure BskResult(Ok: Boolean): Text
    var
        R: Text;
    begin
        if Ok then
            R := 'ok'
        else
            R := GetLastErrorText() + '|' + GetLastErrorCode();
        ClearLastError();
        exit(R);
    end;

    [Test]
    procedure BSK_Bind_SingleInstanceManual_TwoVariables()
    var
        O: Codeunit "Probe Observer";
        Pub: Codeunit "LT BSK Pub";
        A: Codeunit "LT BSK Manual SI";
        B: Codeunit "LT BSK Manual SI";
    begin
        O.Observe('bind first', BskResult(BskTryBindSI(A)));
        O.Observe('bind second variable', BskResult(BskTryBindSI(B)));
        O.Observe('hits', Pub.Ping());
        O.Observe('unbind second variable', Format(UnbindSubscription(B)));
        O.Observe('hits after unbind second', Pub.Ping());
        O.Observe('unbind first', Format(UnbindSubscription(A)));
        O.Observe('hits end', Pub.Ping());
        O.Expect('bind first', 'ok');
        O.Expect('bind second variable', 'The binding of codeunit 95391 was unsuccessful. The codeunit has already been bound.|EventBinding');
        O.Expect('hits', 'SA');
        O.Expect('unbind second variable', 'Yes');
        O.Expect('hits after unbind second', 'A');
        O.Expect('unbind first', 'Yes');
        O.Expect('hits end', 'A');
        O.Verify();
    end;
}
