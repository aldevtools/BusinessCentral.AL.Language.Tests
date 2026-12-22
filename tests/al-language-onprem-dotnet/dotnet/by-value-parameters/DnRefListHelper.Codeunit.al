// local object: the parameter shapes of this object are what the test checks
codeunit 99147 "DN Ref List Helper"
{
    procedure Assign(Target: DotNet DnRefList)
    var
        Lib: Codeunit "DN Ref List Lib";
    begin
        Target := Target.List();
        Target.Add('B');
    end;
}
