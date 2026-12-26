// Scope: in-scope
// Probe: written for aldevtools/BusinessCentral.AL.Runner#9893.
// Twins: "SNA Written Row" and "SNA Written Cu" (SnAccessTwins.al of AL Language XApp A = Closed and XApp C = Public); both write Access = Public.
// Cell: the own namespace over a using of the other twin.
// Measured on a local BC 28.5 service tier with a standalone app of the same shape.
namespace LT.SNA.Public;

using LT.SNA.Closed;

codeunit 60268 "LT SNA Written Own Using Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    EventSubscriberInstance = Manual;

    var
        Log: Text;

    [Test]
    procedure WrittenOwnUsing_TableBindsThePublicTwin()
    var
        Observer: Codeunit "Probe Observer";
        PublicRaiser: Codeunit LT.SNA.Public."SNA Raise Public";
        ClosedRaiser: Codeunit LT.SNA.Closed."SNA Raise Closed";
    begin
        Log := '';
        BindSubscription(this);
        PublicRaiser.WrittenTable();
        Log += '|';
        ClosedRaiser.WrittenTable();
        UnbindSubscription(this);
        Observer.Observe('log', Log);
        Observer.Expect('log', 'table;|');
        Observer.Verify();
    end;

    [Test]
    procedure WrittenOwnUsing_CuBindsThePublicTwin()
    var
        Observer: Codeunit "Probe Observer";
        PublicRaiser: Codeunit LT.SNA.Public."SNA Raise Public";
        ClosedRaiser: Codeunit LT.SNA.Closed."SNA Raise Closed";
    begin
        Log := '';
        BindSubscription(this);
        PublicRaiser.WrittenCu();
        Log += '|';
        ClosedRaiser.WrittenCu();
        UnbindSubscription(this);
        Observer.Observe('log', Log);
        Observer.Expect('log', 'cu;|');
        Observer.Verify();
    end;

    [EventSubscriber(ObjectType::Table, Database::"SNA Written Row", OnPing, '', false, false)]
    local procedure OnRowPing()
    begin
        Log += 'table;';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"SNA Written Cu", OnPing, '', false, false)]
    local procedure OnCuPing()
    begin
        Log += 'cu;';
    end;
}
