// Scope: in-scope
// Probe: written for aldevtools/BusinessCentral.AL.Runner#9893.
// Twins: "SNA Lone Row" and "SNA Lone Cu" (SnAccessTwins.al of AL Language XApp A = Closed, XApp C = Public).
// Cell: a file without a namespace names the public twin by its qualified name; the other twin is internal without the grant.
// Measured on local BC 27.5, 28.5 and 29.0 service tiers with a standalone app of the same shape.
codeunit 60267 "LT SNA No Namespace Qual Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    EventSubscriberInstance = Manual;

    var
        Log: Text;

    [Test]
    procedure NoNamespaceQualified_TableBindsThePublicTwin()
    var
        Observer: Codeunit "Probe Observer";
        Bound: Codeunit LT.SNA.Public."SNA Raise Public";
        Other: Codeunit LT.SNA.Closed."SNA Raise Closed";
    begin
        Log := '';
        BindSubscription(this);
        Bound.LoneTable();
        Log += '|';
        Other.LoneTable();
        UnbindSubscription(this);
        Observer.Observe('log', Log);
        Observer.Expect('log', 'table;|');
        Observer.Verify();
    end;

    [Test]
    procedure NoNamespaceQualified_CuBindsThePublicTwin()
    var
        Observer: Codeunit "Probe Observer";
        Bound: Codeunit LT.SNA.Public."SNA Raise Public";
        Other: Codeunit LT.SNA.Closed."SNA Raise Closed";
    begin
        Log := '';
        BindSubscription(this);
        Bound.LoneCu();
        Log += '|';
        Other.LoneCu();
        UnbindSubscription(this);
        Observer.Observe('log', Log);
        Observer.Expect('log', 'cu;|');
        Observer.Verify();
    end;

    [EventSubscriber(ObjectType::Table, Database::LT.SNA.Public."SNA Lone Row", OnPing, '', false, false)]
    local procedure OnRowPing()
    begin
        Log += 'table;';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::LT.SNA.Public."SNA Lone Cu", OnPing, '', false, false)]
    local procedure OnCuPing()
    begin
        Log += 'cu;';
    end;
}
