// Probe: al-runner issue 10439, round 4. Permission sets of cross-app fixture A that extensions of one, two and three apps extend.
// The extension layouts measured on the local on-prem R4 probe: two extensions in one other app (TWOONE), two in the own app (TWOOWN),
// one own and one other app (MIX), three across three apps (THREE) and five across three apps (MANY). Asked in
// tests/al-language-onprem-dotnet/dotnet/permission-set-relations/LtPsR4Probe.al.
// local object: the sets are what the probe asks about; their includes and extensions are what is under test
// BC versions: 27.5+

permissionset 93969 "LTPSR TWOONE"
{
    Assignable = true;
    Caption = 'LTPSR twoone';
    IncludedPermissionSets = "LTPSX LEAF";
}

permissionset 93970 "LTPSR TWOOWN"
{
    Assignable = true;
    Caption = 'LTPSR twoown';
    IncludedPermissionSets = "LTPSX LEAF";
}

permissionset 93971 "LTPSR MIX"
{
    Assignable = true;
    Caption = 'LTPSR mix';
    IncludedPermissionSets = "LTPSX LEAF";
}

permissionset 93972 "LTPSR THREE"
{
    Assignable = true;
    Caption = 'LTPSR three';
    IncludedPermissionSets = "LTPSX LEAF";
}

permissionset 93973 "LTPSR MANY"
{
    Assignable = true;
    Caption = 'LTPSR many';
    IncludedPermissionSets = "LTPSX LEAF";
}

permissionset 93974 "LTPSR ADD3"
{
    Assignable = true;
    Caption = 'LTPSR add3';
}

// Own-app extensions of cross-app fixture A.
permissionsetextension 93975 "LTPSR EXT SAME TWOOWN A" extends "LTPSR TWOOWN"
{
    IncludedPermissionSets = "LTPSX ADD1";
}

permissionsetextension 93976 "LTPSR EXT SAME TWOOWN B" extends "LTPSR TWOOWN"
{
    IncludedPermissionSets = "LTPSX ADD2";
}

permissionsetextension 93977 "LTPSR EXT SAME MIX" extends "LTPSR MIX"
{
    IncludedPermissionSets = "LTPSX ADD1";
}

permissionsetextension 93978 "LTPSR EXT SAME THREE" extends "LTPSR THREE"
{
    IncludedPermissionSets = "LTPSR ADD3";
}

permissionsetextension 93979 "LTPSR EXT SAME MANY" extends "LTPSR MANY"
{
    IncludedPermissionSets = "LTPSR ADD3";
}
