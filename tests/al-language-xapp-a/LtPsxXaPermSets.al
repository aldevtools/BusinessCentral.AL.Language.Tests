// Cross-app fixture A: the permission sets that the relation probe of al-runner issue 10439 asks about when other apps extend them
// (tests/al-language-onprem-dotnet/dotnet/permission-set-relations/LtPsOtherAppExtensions.al). LTPSX BASE1 is extended by the DotNet
// test app only, LTPSX BASE2 by the main test app and the DotNet test app, LTPSX BASE0 by no app.
// local object: the sets are what the probe asks about; their names and includes are what is under test
// BC versions: 27.5+

permissionset 99515 "LTPSX BASE0"
{
    Assignable = true;
    Caption = 'LTPSX base 0';
    IncludedPermissionSets = "LTPSX LEAF";
}

permissionset 99516 "LTPSX BASE1"
{
    Assignable = true;
    Caption = 'LTPSX base 1';
    IncludedPermissionSets = "LTPSX LEAF";
}

permissionset 99517 "LTPSX BASE2"
{
    Assignable = true;
    Caption = 'LTPSX base 2';
    IncludedPermissionSets = "LTPSX LEAF";
}

permissionset 99518 "LTPSX LEAF"
{
    Assignable = true;
    Caption = 'LTPSX leaf';
}

permissionset 99519 "LTPSX ADD1"
{
    Assignable = true;
    Caption = 'LTPSX add 1';
}

permissionset 99520 "LTPSX ADD2"
{
    Assignable = true;
    Caption = 'LTPSX add 2';
}

// An include that an extension of another app names again (al-runner issue 10439, round 2). DUPB includes LEAF (the DotNet test app's extension
// includes LEAF too); DUP2 includes LEAF (the DotNet test app's and the main test app's extension both include ADD1); DUPX excludes ADD1 (the
// DotNet test app's extension includes ADD1).
permissionset 99521 "LTPSX DUPB"
{
    Assignable = true;
    Caption = 'LTPSX dup b';
    IncludedPermissionSets = "LTPSX LEAF";
}

permissionset 99522 "LTPSX DUP2"
{
    Assignable = true;
    Caption = 'LTPSX dup 2';
    IncludedPermissionSets = "LTPSX LEAF";
}

permissionset 99523 "LTPSX DUPX"
{
    Assignable = true;
    Caption = 'LTPSX dup x';
    ExcludedPermissionSets = "LTPSX ADD1";
}
