// local object: the parameter shapes of this object are what the test checks
codeunit 99148 "DN Ref List Pub"
{
    [IntegrationEvent(false, false)]
    procedure OnVarDirect(var Target: DotNet DnRefList)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnVarHelper(var Target: DotNet DnRefList)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnValDirect(Target: DotNet DnRefList)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnValHelper(Target: DotNet DnRefList)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnVarVar(var Target: DotNet DnRefList)
    begin
    end;

}
