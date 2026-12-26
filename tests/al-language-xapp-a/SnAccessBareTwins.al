// Twin publishers for language/namespaces/general/SnAccessBare*.al: the internal side, without a namespace.

table 54107 "SNA Bare Row"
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

codeunit 86534 "SNA Bare Cu"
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

codeunit 54100 "SNA Raise Bare"
{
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
}
