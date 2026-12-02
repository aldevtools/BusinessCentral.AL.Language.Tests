// Observe-only probes (writer A). Rows: Events (DeleteAll events, validate events, CurrFieldNo, rename RunTrigger,
// failing writes with subscribers, shared xRec, static subscriber instance, order, BindSubscription), table extension
// triggers, record errors, SystemId before OnInsert, Rename to same key, Find('=>').
codeunit 56282 "PA Event Co UnbindSubscription"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure UnbindSubscription_NonManualCodeunit()
    var
        O: Codeunit "Probe Observer";
        Static: Codeunit "PA Ev Subs";
    begin
        O.Observe('unbind_non_manual_result', TryUnbind(Static));
        O.Expect('unbind_non_manual_result', 'No');
        O.Verify();
    end;

    local procedure TryUnbind(var C: Codeunit "PA Ev Subs"): Text
    var
        Res: Boolean;
    begin
        if TryUnbindF(C, Res) then
            exit(Format(Res));
        exit('ERR:' + GetLastErrorText() + '/' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryUnbindF(var C: Codeunit "PA Ev Subs"; var Res: Boolean)
    begin
        Res := UnbindSubscription(C);
    end;
}
