// Probe: al-runner issue 10439. Permission set extensions of sets of cross-app fixture A, declared in the DotNet test app (another app than the
// set's own). LTPSX BASE1 gets one extension (this app), LTPSX BASE2 two (this app and the main test app; the extension of the main test app is in
// tests/al-language/permissions/LtPsxMainAppExtension.al). Asked in LtPsOtherAppExtensions.al.
// local object: the extensions are what the probe asks about
// BC versions: 27.5+

permissionsetextension 99246 "LTPSX EXT DN1" extends "LTPSX BASE1"
{
    IncludedPermissionSets = "LTPSX ADD2";
}

permissionsetextension 99247 "LTPSX EXT DN2" extends "LTPSX BASE2"
{
    IncludedPermissionSets = "LTPSX ADD2";
    ExcludedPermissionSets = "LTPSX EXCLD";
}
