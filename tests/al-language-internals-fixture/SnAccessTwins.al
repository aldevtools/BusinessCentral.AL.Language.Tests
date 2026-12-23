// Scope: in-scope
// Probe: written for aldevtools/BusinessCentral.AL.Runner#9893.
// Twin publishers for events/subscriber-namespace/SnAccess*.al: the Granting side.
namespace LT.SNA.Granting;

table 61002 "SNA Row"
{
    Access = Internal;
    fields
    {
        field(1; K; Integer) { }
    }

    procedure Ping()
    begin
        OnPing();
    end;

    [IntegrationEvent(false, false)]
    local procedure OnPing()
    begin
    end;
}

codeunit 61003 "SNA Cu"
{
    Access = Internal;

    procedure Ping()
    begin
        OnPing();
    end;

    [IntegrationEvent(false, false)]
    local procedure OnPing()
    begin
    end;
}

codeunit 61005 "SNA Raise Granting"
{
    procedure Table()
    var
        Row: Record "SNA Row";
    begin
        Row.Ping();
    end;

    procedure Cu()
    var
        Publisher: Codeunit "SNA Cu";
    begin
        Publisher.Ping();
    end;
}
