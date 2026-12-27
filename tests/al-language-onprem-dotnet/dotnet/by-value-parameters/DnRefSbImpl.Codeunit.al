// local object: the parameter shapes of this object are what the test checks
codeunit 99144 "DN Ref Sb Impl" implements "DN Ref Sb Face"
{
    procedure Direct(Target: DotNet DnRefStringBuilder)
    var
        Lib: Codeunit "DN Ref Sb Lib";
    begin
        Target := Target.StringBuilder('B');
    end;

    procedure HelperOther(Target: DotNet DnRefStringBuilder)
    var
        Helper: Codeunit "DN Ref Sb Helper";
    begin
        Helper.Assign(Target);
    end;

    procedure HelperLocal(Target: DotNet DnRefStringBuilder)
    begin
        Fill(Target);
    end;

    procedure ByVar(var Target: DotNet DnRefStringBuilder)
    var
        Lib: Codeunit "DN Ref Sb Lib";
    begin
        Target := Target.StringBuilder('B');
    end;

    procedure RunLocal(Held: Boolean): Text
    var
        Lib: Codeunit "DN Ref Sb Lib";
        V: DotNet DnRefStringBuilder;
    begin
        if Held then
            Lib.Make(V, 'A');
        Fill(V);
        exit(Lib.Desc(V));
    end;

    local procedure Fill(Target: DotNet DnRefStringBuilder)
    var
        Lib: Codeunit "DN Ref Sb Lib";
    begin
        Target := Target.StringBuilder('B');
    end;
}
