// @expect AL0261 | The identifier 'D365 READ' can only be specified in the list once.
// @expect AL0261 | The identifier 'D365 READ' can only be specified in the list once.
// A permission set extension of a set of another app lists one set twice in IncludedPermissionSets (al-runner issue 10439).
permissionsetextension 50000 "MNC PS Ext Twice" extends "D365 BASIC"
{
    IncludedPermissionSets = "D365 READ", "D365 READ";
}
