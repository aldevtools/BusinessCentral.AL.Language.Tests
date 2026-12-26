// Probe: al-runner issue 10439. Permission set extensions of sets of cross-app fixture A, declared in the DotNet test app (another app than the
// set's own). LTPSX BASE1 gets one extension (this app), LTPSX BASE2 two (this app and the main test app; the extension of the main test app is in
// tests/al-language/objects/permissionset/general/LtPsxMainAppExtension.al). Asked in LtPsOtherAppExtensions.al.
// local object: the extensions are what the probe asks about
// BC versions: 27.5+

permissionsetextension 99246 "LTPSX EXT DN1" extends "LTPSX BASE1"
{
    IncludedPermissionSets = "LTPSX ADD2";
}

permissionsetextension 99247 "LTPSX EXT DN2" extends "LTPSX BASE2"
{
    IncludedPermissionSets = "LTPSX ADD2";
}

// al-runner issue 10439, round 2: includes that an extension names again. DUPB: LEAF, which the set includes. DUP2: ADD1, which the main test app's
// extension (LtPsxMainAppExtension.al) includes too. DUPX: ADD1, which the set excludes. SECURITY and SUPER (System Application, null App ID):
// the extension of another app than the set's app (Base Application's own extension of SECURITY adds "Security - Baseapp").
permissionsetextension 99248 "LTPSX EXT DN DUPB" extends "LTPSX DUPB"
{
    IncludedPermissionSets = "LTPSX LEAF";
}

permissionsetextension 99249 "LTPSX EXT DN DUP2" extends "LTPSX DUP2"
{
    IncludedPermissionSets = "LTPSX ADD1";
}

permissionsetextension 99250 "LTPSX EXT DN DUPX" extends "LTPSX DUPX"
{
    IncludedPermissionSets = "LTPSX ADD1";
}

permissionsetextension 99251 "LTPS EXT SUPER" extends SUPER
{
    IncludedPermissionSets = "LTPS ZLEAF";
}
