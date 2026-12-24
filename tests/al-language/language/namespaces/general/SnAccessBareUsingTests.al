// Scope: in-scope
// Probe: written for aldevtools/BusinessCentral.AL.Runner#9893.
// Twins: "SNA Bare Row" and "SNA Bare Cu": internal without a namespace (SnAccessBareTwins.al of AL Language XApp A), public in LT.SNA.Public (XApp C).
// Cell: a using of the public twin; the internal twin without the grant has no namespace.
// Measured on local BC 27.5, 28.5 and 29.0 service tiers with a standalone app of the same shape.
namespace LT.SNA.Tests;

using LT.SNA.Public;

codeunit 60369 "LT SNA Bare Using Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    EventSubscriberInstance = Manual;

    var
        Log: Text;

    [Test]
    procedure BareUsing_TableBindsThePublicTwin()
    var
        Observer: Codeunit "Probe Observer";
        Bound: Codeunit LT.SNA.Public."SNA Raise Public";
        Other: Codeunit "SNA Raise Bare";
    begin
        Log := '';
        BindSubscription(this);
        Bound.BareTable();
        Log += '|';
        Other.BareTable();
        UnbindSubscription(this);
        Observer.Observe('log', Log);
        Observer.Expect('log', 'table;|');
        Observer.Verify();
    end;

    [Test]
    procedure BareUsing_CuBindsThePublicTwin()
    var
        Observer: Codeunit "Probe Observer";
        Bound: Codeunit LT.SNA.Public."SNA Raise Public";
        Other: Codeunit "SNA Raise Bare";
    begin
        Log := '';
        BindSubscription(this);
        Bound.BareCu();
        Log += '|';
        Other.BareCu();
        UnbindSubscription(this);
        Observer.Observe('log', Log);
        Observer.Expect('log', 'cu;|');
        Observer.Verify();
    end;

    [EventSubscriber(ObjectType::Table, Database::"SNA Bare Row", OnPing, '', false, false)]
    local procedure OnRowPing()
    begin
        Log += 'table;';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"SNA Bare Cu", OnPing, '', false, false)]
    local procedure OnCuPing()
    begin
        Log += 'cu;';
    end;
}
