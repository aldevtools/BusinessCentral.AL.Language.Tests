// local object: the parameter shapes of this object are what the test checks
codeunit 99143 "DN Ref Sb Sub"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"DN Ref Sb Pub", OnVarDirect, '', false, false)]
    local procedure SubVarDirect(Target: DotNet DnRefStringBuilder)
    var
        Lib: Codeunit "DN Ref Sb Lib";
    begin
        Target := Target.StringBuilder('B');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"DN Ref Sb Pub", OnVarHelper, '', false, false)]
    local procedure SubVarHelper(Target: DotNet DnRefStringBuilder)
    begin
        Fill(Target);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"DN Ref Sb Pub", OnValDirect, '', false, false)]
    local procedure SubValDirect(Target: DotNet DnRefStringBuilder)
    var
        Lib: Codeunit "DN Ref Sb Lib";
    begin
        Target := Target.StringBuilder('B');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"DN Ref Sb Pub", OnValHelper, '', false, false)]
    local procedure SubValHelper(Target: DotNet DnRefStringBuilder)
    begin
        Fill(Target);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"DN Ref Sb Pub", OnVarVar, '', false, false)]
    local procedure SubVarVar(var Target: DotNet DnRefStringBuilder)
    var
        Lib: Codeunit "DN Ref Sb Lib";
    begin
        Target := Target.StringBuilder('B');
    end;

    local procedure Fill(Target: DotNet DnRefStringBuilder)
    var
        Lib: Codeunit "DN Ref Sb Lib";
    begin
        Target := Target.StringBuilder('B');
    end;
}
