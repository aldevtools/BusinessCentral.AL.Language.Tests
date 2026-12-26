// @expect AL0740 | The permission set 'MNC Target' cannot be excluded and included in the same permission set.
// @expect AL0740 | The permission set 'MNC Target' cannot be excluded and included in the same permission set.
// The exclude is written before the include, and in another case: the text has the declared spelling (al-runner issue 10439).
permissionset 50001 "MNC Target"
{
    Assignable = true;
}

permissionset 50000 "MNC PS Excl Incl"
{
    Assignable = true;
    ExcludedPermissionSets = "mnc target";
    IncludedPermissionSets = "MNC TARGET";
}
