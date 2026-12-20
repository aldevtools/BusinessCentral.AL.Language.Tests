// Probe: al-runner issue 10439, round 4. Permission set extensions of the round-4 sets of cross-app fixture A, declared in the main
// test app (another app than the set's own). Asked in tests/al-language-onprem-dotnet/dotnet/permission-set-relations/LtPsR4Probe.al.
// local object: the extensions are what the probe asks about
// BC versions: 27.5+

permissionsetextension 99598 "LTPSR EXT MAIN THREE" extends "LTPSR THREE"
{
    IncludedPermissionSets = "LTPSX ADD2";
}

permissionsetextension 99599 "LTPSR EXT MAIN MANY A" extends "LTPSR MANY"
{
    IncludedPermissionSets = "LTPSX ADD2";
}

permissionsetextension 99615 "LTPSR EXT MAIN MANY B" extends "LTPSR MANY"
{
    IncludedPermissionSets = "LTPSX ADD2";
}
