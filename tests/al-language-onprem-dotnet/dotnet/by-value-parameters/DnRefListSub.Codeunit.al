// local object: the parameter shapes of this object are what the test checks
codeunit 99149 "DN Ref List Sub"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"DN Ref List Pub", OnVarDirect, '', false, false)]
    local procedure SubVarDirect(Target: DotNet DnRefList)
    var
        Lib: Codeunit "DN Ref List Lib";
    begin
        Target := Target.List();
        Target.Add('B');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"DN Ref List Pub", OnVarHelper, '', false, false)]
    local procedure SubVarHelper(Target: DotNet DnRefList)
    begin
        Fill(Target);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"DN Ref List Pub", OnValDirect, '', false, false)]
    local procedure SubValDirect(Target: DotNet DnRefList)
    var
        Lib: Codeunit "DN Ref List Lib";
    begin
        Target := Target.List();
        Target.Add('B');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"DN Ref List Pub", OnValHelper, '', false, false)]
    local procedure SubValHelper(Target: DotNet DnRefList)
    begin
        Fill(Target);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"DN Ref List Pub", OnVarVar, '', false, false)]
    local procedure SubVarVar(var Target: DotNet DnRefList)
    var
        Lib: Codeunit "DN Ref List Lib";
    begin
        Target := Target.List();
        Target.Add('B');
    end;

    local procedure Fill(Target: DotNet DnRefList)
    var
        Lib: Codeunit "DN Ref List Lib";
    begin
        Target := Target.List();
        Target.Add('B');
    end;
}
