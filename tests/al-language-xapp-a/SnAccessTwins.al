// Scope: in-scope
// Probe: written for aldevtools/BusinessCentral.AL.Runner#9893.
// Twin publishers for events/subscriber-namespace/SnAccess*.al: the Closed side.
namespace LT.SNA.Closed;

table 86536 "SNA Row"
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

codeunit 86537 "SNA Cu"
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

table 86538 "SNA Lone Row"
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

codeunit 79969 "SNA Lone Cu"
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

codeunit 79976 "SNA Raise Closed"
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

    procedure LoneTable()
    var
        Row: Record "SNA Lone Row";
    begin
        Row.Ping();
    end;

    procedure LoneCu()
    var
        Publisher: Codeunit "SNA Lone Cu";
    begin
        Publisher.Ping();
    end;
}
