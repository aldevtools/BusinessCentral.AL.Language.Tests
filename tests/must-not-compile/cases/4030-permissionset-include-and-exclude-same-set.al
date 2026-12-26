// @expect AL0740 | The permission set 'MNC Target' cannot be excluded and included in the same permission set.
// @expect AL0740 | The permission set 'MNC Target' cannot be excluded and included in the same permission set.
// A permission set includes and excludes one set (al-runner issue 10439): one diagnostic for the include, one for the exclude.
permissionset 50001 "MNC Target"
{
    Assignable = true;
}

permissionset 50000 "MNC PS Incl Excl"
{
    Assignable = true;
    IncludedPermissionSets = "MNC Target";
    ExcludedPermissionSets = "MNC Target";
}
