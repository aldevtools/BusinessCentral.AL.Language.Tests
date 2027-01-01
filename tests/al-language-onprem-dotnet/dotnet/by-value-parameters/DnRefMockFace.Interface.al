// local object: the parameter shapes of this object are what the test checks
interface "DN Ref Mock Face"
{
    procedure Direct(Target: DotNet DnRefMockGraph);
    procedure HelperOther(Target: DotNet DnRefMockGraph);
    procedure HelperLocal(Target: DotNet DnRefMockGraph);
    procedure ByVar(var Target: DotNet DnRefMockGraph);
}
