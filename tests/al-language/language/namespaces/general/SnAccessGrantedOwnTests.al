// Scope: in-scope
// Probe: written for aldevtools/BusinessCentral.AL.Runner#9893.
// Twins: "SNA Row" and "SNA Cu" (SnAccessTwins.al of AL Language XApp A = Closed, XApp C = Public, the internals fixture = Granting).
// Cell: the file is in the namespace of an internal twin whose app grants this app, and has a using of the public twin.
// Measured on a local BC 28.5 service tier with a standalone app of the same shape.
namespace LT.SNA.Granting;

using LT.SNA.Public;

codeunit 60248 "LT SNA Granted Own Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    EventSubscriberInstance = Manual;

    var
        Log: Text;

    [Test]
    procedure GrantedOwn_TableBindsTheGrantingTwin()
    var
        Observer: Codeunit "Probe Observer";
        Bound: Codeunit LT.SNA.Granting."SNA Raise Granting";
        Other: Codeunit LT.SNA.Public."SNA Raise Public";
    begin
        Log := '';
        BindSubscription(this);
        Bound.Table();
        Log += '|';
        Other.Table();
        UnbindSubscription(this);
        Observer.Observe('log', Log);
        Observer.Expect('log', 'table;|');
        Observer.Verify();
    end;

    [Test]
    procedure GrantedOwn_CuBindsTheGrantingTwin()
    var
        Observer: Codeunit "Probe Observer";
        Bound: Codeunit LT.SNA.Granting."SNA Raise Granting";
        Other: Codeunit LT.SNA.Public."SNA Raise Public";
    begin
        Log := '';
        BindSubscription(this);
        Bound.Cu();
        Log += '|';
        Other.Cu();
        UnbindSubscription(this);
        Observer.Observe('log', Log);
        Observer.Expect('log', 'cu;|');
        Observer.Verify();
    end;

    [EventSubscriber(ObjectType::Table, Database::"SNA Row", OnPing, '', false, false)]
    local procedure OnRowPing()
    begin
        Log += 'table;';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"SNA Cu", OnPing, '', false, false)]
    local procedure OnCuPing()
    begin
        Log += 'cu;';
    end;
}
