// @expect AL0261 | The identifier 'D365 BASIC' can only be specified in the list once.
// @expect AL0261 | The identifier 'D365 BASIC' can only be specified in the list once.
// @expect AL0261 | The identifier 'D365 BASIC' can only be specified in the list once.
// A permission set lists one set three times: one diagnostic per occurrence (al-runner issue 10439).
permissionset 50000 "MNC PS Thrice"
{
    Assignable = true;
    IncludedPermissionSets = "D365 BASIC", "D365 BASIC", "D365 BASIC";
}
