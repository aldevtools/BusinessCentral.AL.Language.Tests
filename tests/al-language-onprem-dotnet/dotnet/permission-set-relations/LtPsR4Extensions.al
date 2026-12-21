// Probe: al-runner issue 10439, round 4. Permission set extensions of the round-4 sets of cross-app fixture A, declared in the DotNet
// test app (another app than the set's own). Asked in LtPsR4Probe.al.
// local object: the extensions are what the probe asks about
// BC versions: 27.5+

permissionsetextension 99253 "LTPSR EXT DN TWOONE A" extends "LTPSR TWOONE"
{
    IncludedPermissionSets = "LTPSX ADD1";
}

permissionsetextension 99254 "LTPSR EXT DN TWOONE B" extends "LTPSR TWOONE"
{
    IncludedPermissionSets = "LTPSX ADD2";
}

permissionsetextension 99255 "LTPSR EXT DN MIX" extends "LTPSR MIX"
{
    IncludedPermissionSets = "LTPSX ADD2";
}

permissionsetextension 99256 "LTPSR EXT DN THREE" extends "LTPSR THREE"
{
    IncludedPermissionSets = "LTPSX ADD1";
}

permissionsetextension 99257 "LTPSR EXT DN MANY A" extends "LTPSR MANY"
{
    IncludedPermissionSets = "LTPSX ADD1";
}

permissionsetextension 99258 "LTPSR EXT DN MANY B" extends "LTPSR MANY"
{
    IncludedPermissionSets = "LTPSX ADD1";
}
