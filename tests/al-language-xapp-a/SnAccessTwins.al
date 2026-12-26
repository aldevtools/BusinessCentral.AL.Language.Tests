// Scope: in-scope
// Probe: written for aldevtools/BusinessCentral.AL.Runner#9893.
// Twin publishers for language/namespaces/general/SnAccess*.al: the Closed side.
namespace LT.SNA.Closed;

table 54105 "SNA Row"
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

codeunit 86538 "SNA Cu"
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

table 54106 "SNA Lone Row"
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

    procedure WrittenTable()
    var
        Row: Record "SNA Written Row";
    begin
        Row.Ping();
    end;

    procedure WrittenCu()
    var
        Publisher: Codeunit "SNA Written Cu";
    begin
        Publisher.Ping();
    end;

    procedure ExtTable()
    var
        Row: Record "SNA Ext Row";
    begin
        Row.Ping();
    end;
}

table 54108 "SNA Written Row"
{
    Access = Public;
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

codeunit 79959 "SNA Written Cu"
{
    Access = Public;

    procedure Ping()
    begin
        OnPing();
    end;

    [IntegrationEvent(false, false)]
    local procedure OnPing()
    begin
    end;
}

table 54109 "SNA Ext Row"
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
