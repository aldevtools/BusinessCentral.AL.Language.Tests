// @expect AL0261 | The identifier 'D365 BASIC' can only be specified in the list once.
// @expect AL0261 | The identifier 'D365 BASIC' can only be specified in the list once.
// @expect AL0261 | The identifier 'D365 READ' can only be specified in the list once.
// @expect AL0261 | The identifier 'D365 READ' can only be specified in the list once.
// A permission set lists two sets, each twice (al-runner issue 10439).
permissionset 50000 "MNC PS Pairs"
{
    Assignable = true;
    IncludedPermissionSets = "D365 BASIC", "D365 READ", "D365 BASIC", "D365 READ";
}
