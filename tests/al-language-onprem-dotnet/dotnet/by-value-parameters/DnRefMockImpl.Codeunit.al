// local object: the parameter shapes of this object are what the test checks
codeunit 99156 "DN Ref Mock Impl" implements "DN Ref Mock Face"
{
    procedure Direct(Target: DotNet DnRefMockGraph)
    var
        Lib: Codeunit "DN Ref Mock Lib";
    begin
        Target := Target.MockGraphQuery();
        Lib.AddUser(Target, 'B');
    end;

    procedure HelperOther(Target: DotNet DnRefMockGraph)
    var
        Helper: Codeunit "DN Ref Mock Helper";
    begin
        Helper.Assign(Target);
    end;

    procedure HelperLocal(Target: DotNet DnRefMockGraph)
    begin
        Fill(Target);
    end;

    procedure ByVar(var Target: DotNet DnRefMockGraph)
    var
        Lib: Codeunit "DN Ref Mock Lib";
    begin
        Target := Target.MockGraphQuery();
        Lib.AddUser(Target, 'B');
    end;

    procedure RunLocal(Held: Boolean): Text
    var
        Lib: Codeunit "DN Ref Mock Lib";
        V: DotNet DnRefMockGraph;
    begin
        if Held then
            Lib.Make(V, 'A');
        Fill(V);
        exit(Lib.Desc(V));
    end;

    local procedure Fill(Target: DotNet DnRefMockGraph)
    var
        Lib: Codeunit "DN Ref Mock Lib";
    begin
        Target := Target.MockGraphQuery();
        Lib.AddUser(Target, 'B');
    end;
}
