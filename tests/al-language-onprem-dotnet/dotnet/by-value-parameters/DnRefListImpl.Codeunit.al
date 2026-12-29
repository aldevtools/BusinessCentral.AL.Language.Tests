// local object: the parameter shapes of this object are what the test checks
codeunit 99158 "DN Ref List Impl" implements "DN Ref List Face"
{
    procedure Direct(Target: DotNet DnRefList)
    var
        Lib: Codeunit "DN Ref List Lib";
    begin
        Target := Target.List();
        Target.Add('B');
    end;

    procedure HelperOther(Target: DotNet DnRefList)
    var
        Helper: Codeunit "DN Ref List Helper";
    begin
        Helper.Assign(Target);
    end;

    procedure HelperLocal(Target: DotNet DnRefList)
    begin
        Fill(Target);
    end;

    procedure ByVar(var Target: DotNet DnRefList)
    var
        Lib: Codeunit "DN Ref List Lib";
    begin
        Target := Target.List();
        Target.Add('B');
    end;

    procedure RunLocal(Held: Boolean): Text
    var
        Lib: Codeunit "DN Ref List Lib";
        V: DotNet DnRefList;
    begin
        if Held then
            Lib.Make(V, 'A');
        Fill(V);
        exit(Lib.Desc(V));
    end;

    local procedure Fill(Target: DotNet DnRefList)
    var
        Lib: Codeunit "DN Ref List Lib";
    begin
        Target := Target.List();
        Target.Add('B');
    end;
}
