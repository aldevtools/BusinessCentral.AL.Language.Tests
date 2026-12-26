// Scope: in-scope
// Probe: written for aldevtools/BusinessCentral.AL.Runner#9893.
// Twins: "LT SN Shared" and "LT SN Shared Table" (AL Language XApp A = LT.SN.Alpha, XApp B = LT.SN.Beta).
// Cell: a file without a namespace names each of two public twins by its qualified name.
// Measured on local BC 27.5, 28.5 and 29.0 service tiers with a standalone app of the same shape.
codeunit 60262 "LT SN No Namespace Qual Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    EventSubscriberInstance = Manual;

    var
        Log: Text;

    [Test]
    procedure NoNamespaceQualified_TableBindsTheNamedTwinOfTwo()
    var
        Observer: Codeunit "Probe Observer";
        Alpha: Record LT.SN.Alpha."LT SN Shared Table";
        Beta: Record LT.SN.Beta."LT SN Shared Table";
    begin
        Log := '';
        BindSubscription(this);
        Alpha.Ping(Log);
        Log += '|';
        Beta.Ping(Log);
        UnbindSubscription(this);
        Observer.Observe('log', Log);
        Observer.Expect('log', 'table alpha;|table beta;');
        Observer.Verify();
    end;

    [Test]
    procedure NoNamespaceQualified_CuBindsTheNamedTwinOfTwo()
    var
        Observer: Codeunit "Probe Observer";
        Alpha: Codeunit LT.SN.Alpha."LT SN Shared";
        Beta: Codeunit LT.SN.Beta."LT SN Shared";
    begin
        Log := '';
        BindSubscription(this);
        Alpha.Ping(Log);
        Log += '|';
        Beta.Ping(Log);
        UnbindSubscription(this);
        Observer.Observe('log', Log);
        Observer.Expect('log', 'cu alpha;|cu beta;');
        Observer.Verify();
    end;

    [EventSubscriber(ObjectType::Table, Database::LT.SN.Alpha."LT SN Shared Table", OnPing, '', false, false)]
    local procedure OnAlphaRowPing(var Log: Text)
    begin
        Log += 'table alpha;';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::LT.SN.Alpha."LT SN Shared", OnPing, '', false, false)]
    local procedure OnAlphaCuPing(var Log: Text)
    begin
        Log += 'cu alpha;';
    end;

    [EventSubscriber(ObjectType::Table, Database::LT.SN.Beta."LT SN Shared Table", OnPing, '', false, false)]
    local procedure OnBetaRowPing(var Log: Text)
    begin
        Log += 'table beta;';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::LT.SN.Beta."LT SN Shared", OnPing, '', false, false)]
    local procedure OnBetaCuPing(var Log: Text)
    begin
        Log += 'cu beta;';
    end;
}
