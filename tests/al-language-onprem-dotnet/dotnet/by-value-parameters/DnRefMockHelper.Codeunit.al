// local object: the parameter shapes of this object are what the test checks
codeunit 99153 "DN Ref Mock Helper"
{
    procedure Assign(Target: DotNet DnRefMockGraph)
    var
        Lib: Codeunit "DN Ref Mock Lib";
    begin
        Target := Target.MockGraphQuery();
        Lib.AddUser(Target, 'B');
    end;
}
