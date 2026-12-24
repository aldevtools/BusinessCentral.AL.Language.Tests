using System.Security.AccessControl;

permissionset 97806 "REPRO FF NOPL"
{
    Assignable = true;
    IncludedPermissionSets = "D365 BASIC", "D365 READ", "REPRO FF HOLDER";
    ExcludedPermissionSets = "REPRO FF PLREAD";
}
