// Scope: in-scope
// Probe: written for aldevtools/BusinessCentral.AL.Runner#9893.
// Twins: "SNA Ext Row": the Closed twin (Access = Internal) declares OnPing, the Public twin gets OnPing from SnAccessExtPublicTwin.al.
// Cell: a using of each twin, the Closed one written first.
// Measured on a local BC 28.5 service tier with a standalone app. There the table extension was in another app than the
// subscriber; here it is in the subscriber's own app.
namespace LT.SNA.Tests;

using LT.SNA.Closed;
using LT.SNA.Public;

codeunit 60280 "LT SNA Ext Using Both Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    EventSubscriberInstance = Manual;

    var
        Log: Text;

    [Test]
    procedure ExtUsingBoth_TableBindsThePublicExtensionEvent()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record LT.SNA.Public."SNA Ext Row";
        ClosedRaiser: Codeunit LT.SNA.Closed."SNA Raise Closed";
    begin
        Log := '';
        BindSubscription(this);
        Row.PingExt();
        Log += '|';
        ClosedRaiser.ExtTable();
        UnbindSubscription(this);
        Observer.Observe('log', Log);
        Observer.Expect('log', 'table;|');
        Observer.Verify();
    end;

    [EventSubscriber(ObjectType::Table, Database::"SNA Ext Row", OnPing, '', false, false)]
    local procedure OnRowPing()
    begin
        Log += 'table;';
    end;
}
