// Scope: in-scope
// Probe: written for aldevtools/BusinessCentral.AL.Runner#9893.
// Twin publishers for language/namespaces/general/SnAccess*.al: the Public side.
namespace LT.SNA.Public;

table 79979 "SNA Row"
{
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

codeunit 54140 "SNA Cu"
{

    procedure Ping()
    begin
        OnPing();
    end;

    [IntegrationEvent(false, false)]
    local procedure OnPing()
    begin
    end;
}

table 54141 "SNA Lone Row"
{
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

codeunit 54142 "SNA Lone Cu"
{

    procedure Ping()
    begin
        OnPing();
    end;

    [IntegrationEvent(false, false)]
    local procedure OnPing()
    begin
    end;
}

table 79950 "SNA Bare Row"
{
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

codeunit 79958 "SNA Bare Cu"
{
    procedure Ping()
    begin
        OnPing();
    end;

    [IntegrationEvent(false, false)]
    local procedure OnPing()
    begin
    end;
}

codeunit 54143 "SNA Raise Public"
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

    procedure BareTable()
    var
        Row: Record "SNA Bare Row";
    begin
        Row.Ping();
    end;

    procedure BareCu()
    var
        Publisher: Codeunit "SNA Bare Cu";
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
}

table 54148 "SNA Written Row"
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

codeunit 79962 "SNA Written Cu"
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

table 54149 "SNA Ext Row"
{
    fields
    {
        field(1; K; Integer) { }
    }
}
