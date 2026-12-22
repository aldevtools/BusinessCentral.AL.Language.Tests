// local object: the parameter shapes of this object are what the test checks
codeunit 99142 "DN Ref Sb Pub"
{
    [IntegrationEvent(false, false)]
    procedure OnVarDirect(var Target: DotNet DnRefStringBuilder)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnVarHelper(var Target: DotNet DnRefStringBuilder)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnValDirect(Target: DotNet DnRefStringBuilder)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnValHelper(Target: DotNet DnRefStringBuilder)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnVarVar(var Target: DotNet DnRefStringBuilder)
    begin
    end;

}
