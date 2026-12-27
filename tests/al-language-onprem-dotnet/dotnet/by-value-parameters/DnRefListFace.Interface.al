// local object: the parameter shapes of this object are what the test checks
interface "DN Ref List Face"
{
    procedure Direct(Target: DotNet DnRefList);
    procedure HelperOther(Target: DotNet DnRefList);
    procedure HelperLocal(Target: DotNet DnRefList);
    procedure ByVar(var Target: DotNet DnRefList);
}
