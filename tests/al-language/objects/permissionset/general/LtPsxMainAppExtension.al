// Probe: al-runner issue 10439. A permission set extension of a set of cross-app fixture A, declared in the main test app (another app than
// the set's own): the DotNet test app asks NavUserAccountHelper.GetPermissionSetRelations about it
// (tests/al-language-onprem-dotnet/dotnet/permission-set-relations/LtPsOtherAppExtensions.al).
// local object: the extension is what the probe asks about
// BC versions: 27.5+

permissionsetextension 99515 "LTPSX EXT MAIN" extends "LTPSX BASE2"
{
    IncludedPermissionSets = "LTPSX ADD1";
}

permissionsetextension 99516 "LTPSX EXT MAIN DUP2" extends "LTPSX DUP2"
{
    IncludedPermissionSets = "LTPSX ADD1";
}
