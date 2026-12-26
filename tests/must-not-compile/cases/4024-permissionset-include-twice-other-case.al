// @expect AL0261 | The identifier 'D365 BASIC' can only be specified in the list once.
// @expect AL0261 | The identifier 'd365 basic' can only be specified in the list once.
// A permission set lists one set twice in two spellings: names are compared without case, each diagnostic has the spelling of its occurrence (al-runner issue 10439).
permissionset 50000 "MNC PS Case"
{
    Assignable = true;
    IncludedPermissionSets = "D365 BASIC", "d365 basic";
}
