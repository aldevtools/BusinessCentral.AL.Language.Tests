// local object: the parameter shapes of this object are what the test checks
codeunit 99155 "DN Ref Mock Sub"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"DN Ref Mock Pub", OnVarDirect, '', false, false)]
    local procedure SubVarDirect(Target: DotNet DnRefMockGraph)
    var
        Lib: Codeunit "DN Ref Mock Lib";
    begin
        Target := Target.MockGraphQuery();
        Lib.AddUser(Target, 'B');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"DN Ref Mock Pub", OnVarHelper, '', false, false)]
    local procedure SubVarHelper(Target: DotNet DnRefMockGraph)
    begin
        Fill(Target);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"DN Ref Mock Pub", OnValDirect, '', false, false)]
    local procedure SubValDirect(Target: DotNet DnRefMockGraph)
    var
        Lib: Codeunit "DN Ref Mock Lib";
    begin
        Target := Target.MockGraphQuery();
        Lib.AddUser(Target, 'B');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"DN Ref Mock Pub", OnValHelper, '', false, false)]
    local procedure SubValHelper(Target: DotNet DnRefMockGraph)
    begin
        Fill(Target);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"DN Ref Mock Pub", OnVarVar, '', false, false)]
    local procedure SubVarVar(var Target: DotNet DnRefMockGraph)
    var
        Lib: Codeunit "DN Ref Mock Lib";
    begin
        Target := Target.MockGraphQuery();
        Lib.AddUser(Target, 'B');
    end;

    local procedure Fill(Target: DotNet DnRefMockGraph)
    var
        Lib: Codeunit "DN Ref Mock Lib";
    begin
        Target := Target.MockGraphQuery();
        Lib.AddUser(Target, 'B');
    end;
}
