// local object: the parameter shapes of this object are what the test checks
codeunit 99154 "DN Ref Mock Pub"
{
    [IntegrationEvent(false, false)]
    procedure OnVarDirect(var Target: DotNet DnRefMockGraph)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnVarHelper(var Target: DotNet DnRefMockGraph)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnValDirect(Target: DotNet DnRefMockGraph)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnValHelper(Target: DotNet DnRefMockGraph)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnVarVar(var Target: DotNet DnRefMockGraph)
    begin
    end;

}
