// local object: the parameter shapes of this object are what the test checks
codeunit 99141 "DN Ref Sb Helper"
{
    procedure Assign(Target: DotNet DnRefStringBuilder)
    var
        Lib: Codeunit "DN Ref Sb Lib";
    begin
        Target := Target.StringBuilder('B');
    end;
}
