// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-permissionset-object
// Scope: in-scope, but ONLY for a Target = OnPrem app (DotNet), AL compiler 18.0 or newer
// Fixtures used: none; the permission sets that corpus:"LT PS Perm Set Relations" asks NavUserAccountHelper.GetPermissionSetRelations about
// Probe: al-runner issue 10439. The metadata sets form a tree: LTPS ROOT includes ZLEAF, MID and ALEAF (declared out of name order) and excludes EXCL;
//   MID includes DEEP and ALEAF (ALEAF is reached twice); DEEP includes Base Application's D365 BASIC; EXCL includes EXCLCHILD; EXTBASE includes ALEAF and a
//   permission set extension of the same app adds EXTADDED; LONE includes nothing. A permission set cannot include itself, directly or through
//   other sets (AL0651), so no cycle among metadata sets exists.
// local object: the permission sets below are the tree that the relation tests ask about; their names and includes are what is under test
// BC versions: 27.5+

permissionset 99230 "LTPS ROOT"
{
    Assignable = true;
    Caption = 'LTPS root';
    IncludedPermissionSets = "LTPS ZLEAF", "LTPS MID", "LTPS ALEAF";
    ExcludedPermissionSets = "LTPS EXCL";
    Permissions = tabledata Customer = R;
}

permissionset 99231 "LTPS MID"
{
    Assignable = true;
    Caption = 'LTPS mid';
    IncludedPermissionSets = "LTPS DEEP", "LTPS ALEAF";
    Permissions = tabledata Vendor = R;
}

permissionset 99232 "LTPS DEEP"
{
    Assignable = false;
    Caption = 'LTPS deep';
    IncludedPermissionSets = "D365 BASIC";
    Permissions = tabledata Item = R;
}

permissionset 99233 "LTPS ALEAF"
{
    Assignable = true;
    Caption = 'LTPS a leaf';
    Permissions = tabledata Customer = R;
}

permissionset 99234 "LTPS ZLEAF"
{
    Assignable = true;
    Caption = 'LTPS z leaf';
}

permissionset 99235 "LTPS EXCL"
{
    Assignable = true;
    Caption = 'LTPS excl';
    IncludedPermissionSets = "LTPS EXCLCHILD";
    Permissions = tabledata Customer = R;
}

permissionset 99236 "LTPS EXCLCHILD"
{
    Assignable = true;
    Caption = 'LTPS excl child';
}

permissionset 99237 "LTPS LONE"
{
    Assignable = true;
    Caption = 'LTPS lone';
}

permissionset 99238 "LTPS EXTBASE"
{
    Assignable = true;
    Caption = 'LTPS ext base';
    IncludedPermissionSets = "LTPS ALEAF";
}

permissionset 99239 "LTPS EXTADDED"
{
    Assignable = true;
    Caption = 'LTPS ext added';
}

permissionsetextension 99240 "LTPS EXT" extends "LTPS EXTBASE"
{
    IncludedPermissionSets = "LTPS EXTADDED";
}

// An extension in the set's own app that names an include of the set again.
permissionset 99241 "LTPS SAMEBASE"
{
    Assignable = true;
    Caption = 'LTPS same base';
    IncludedPermissionSets = "LTPS ALEAF";
}

permissionsetextension 99252 "LTPS EXT SAME" extends "LTPS SAMEBASE"
{
    IncludedPermissionSets = "LTPS ALEAF";
}
