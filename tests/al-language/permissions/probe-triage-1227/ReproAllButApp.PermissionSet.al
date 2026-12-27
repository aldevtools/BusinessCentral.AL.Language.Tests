permissionset 99796 "REPRO ALL BUT APP"
{
    Assignable = true;
    ExcludedPermissionSets = "REPRO EXCL READ";
    Permissions = table * = X,
        tabledata * = RIMD,
        codeunit * = X,
        page * = X;
}
