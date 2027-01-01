// local object: the parameter shapes of this object are what the test checks
interface "DN Ref Sb Face"
{
    procedure Direct(Target: DotNet DnRefStringBuilder);
    procedure HelperOther(Target: DotNet DnRefStringBuilder);
    procedure HelperLocal(Target: DotNet DnRefStringBuilder);
    procedure ByVar(var Target: DotNet DnRefStringBuilder);
}
