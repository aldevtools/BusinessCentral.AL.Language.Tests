// Probe: al-runner issue 10439, round 4. Permission sets of the DotNet test app for the depth chains (S_DEPTH_*), the System
// proper-prefix classes (O_SYS_PFX and O_SYS_PFX_*) and the round-4 cross-app extensions (X_* of LtPsR4Probe.al).
// local object: the sets are what the probe asks about; their names and includes are what is under test
// BC versions: 27.5+

permissionset 99260 "LTPS D1"
{
    Assignable = true;
    IncludedPermissionSets = "LTPS D2";
}

permissionset 99261 "LTPS D2"
{
    Assignable = true;
    IncludedPermissionSets = "LTPS D3";
}

permissionset 99262 "LTPS D3"
{
    Assignable = true;
    IncludedPermissionSets = "LTPS D4";
}

permissionset 99263 "LTPS D4"
{
    Assignable = true;
    IncludedPermissionSets = "LTPS D5";
}

permissionset 99264 "LTPS D5"
{
    Assignable = true;
    IncludedPermissionSets = "LTPS D6";
}

permissionset 99265 "LTPS D6"
{
    Assignable = true;
    IncludedPermissionSets = "LTPS D7";
}

permissionset 99266 "LTPS D7"
{
    Assignable = true;
    IncludedPermissionSets = "LTPS D8";
}

permissionset 99267 "LTPS D8"
{
    Assignable = true;
    IncludedPermissionSets = "LTPS D9";
}

permissionset 99268 "LTPS D9"
{
    Assignable = true;
    IncludedPermissionSets = "LTPS D10";
}

permissionset 99269 "LTPS D10"
{
    Assignable = true;
    IncludedPermissionSets = "LTPS D11";
}

permissionset 99270 "LTPS D11"
{
    Assignable = true;
    IncludedPermissionSets = "LTPS D12";
}

permissionset 99271 "LTPS D12"
{
    Assignable = true;
}

permissionset 99272 "LTPS PFX"
{
    Assignable = true;
    IncludedPermissionSets = "LTPS TA", "LTPS TB", "LTPS TBZ", "LTPS TBZQ";
}

permissionset 99273 "LTPS TA"
{
    Assignable = true;
}

permissionset 99274 "LTPS TB"
{
    Assignable = true;
}

permissionset 99275 "LTPS TBZ"
{
    Assignable = true;
}

permissionset 99276 "LTPS TBZQ"
{
    Assignable = true;
}

permissionset 99277 "LTPS PA1"
{
    Assignable = true;
    IncludedPermissionSets = "LTPS QA", "LTPS QA 1";
}

permissionset 99278 "LTPS QA"
{
    Assignable = true;
}

permissionset 99279 "LTPS QA 1"
{
    Assignable = true;
}

permissionset 99280 "LTPS PA2"
{
    Assignable = true;
    IncludedPermissionSets = "LTPS QB", "LTPS QB_1";
}

permissionset 99281 "LTPS QB"
{
    Assignable = true;
}

permissionset 99282 "LTPS QB_1"
{
    Assignable = true;
}

permissionset 99283 "LTPS PA3"
{
    Assignable = true;
    IncludedPermissionSets = "LTPS QC", "LTPS QC-1";
}

permissionset 99284 "LTPS QC"
{
    Assignable = true;
}

permissionset 99285 "LTPS QC-1"
{
    Assignable = true;
}

permissionset 99286 "LTPS PA4"
{
    Assignable = true;
    IncludedPermissionSets = "LTPS QD", "LTPS QD.1";
}

permissionset 99287 "LTPS QD"
{
    Assignable = true;
}

permissionset 99288 "LTPS QD.1"
{
    Assignable = true;
}

permissionset 99289 "LTPS PA5"
{
    Assignable = true;
    IncludedPermissionSets = "LTPS QE", "LTPS QE(1)";
}

permissionset 99290 "LTPS QE"
{
    Assignable = true;
}

permissionset 99291 "LTPS QE(1)"
{
    Assignable = true;
}

permissionset 99292 "LTPS PA6"
{
    Assignable = true;
    IncludedPermissionSets = "LTPS QF", "LTPS QF1";
}

permissionset 99293 "LTPS QF"
{
    Assignable = true;
}

permissionset 99294 "LTPS QF1"
{
    Assignable = true;
}

permissionset 99295 "LTPS PA7"
{
    Assignable = true;
    IncludedPermissionSets = "LTPS QG", "LTPS QG+1";
}

permissionset 99296 "LTPS QG"
{
    Assignable = true;
}

permissionset 99297 "LTPS QG+1"
{
    Assignable = true;
}

permissionset 99298 "LTPS PA8"
{
    Assignable = true;
    IncludedPermissionSets = "LTPS QH", "LTPS QH!1";
}

permissionset 99299 "LTPS QH"
{
    Assignable = true;
}

permissionset 99302 "LTPS QH!1"
{
    Assignable = true;
}

permissionset 99303 "LTPS PA9"
{
    Assignable = true;
    IncludedPermissionSets = "LTPS QJ", "LTPS QJ@1";
}

permissionset 99304 "LTPS QJ"
{
    Assignable = true;
}

permissionset 99305 "LTPS QJ@1"
{
    Assignable = true;
}

permissionset 99306 "LTPS PB1"
{
    Assignable = true;
    IncludedPermissionSets = "LTPS QZ", "LTPS QZZ";
}

permissionset 99307 "LTPS QZ"
{
    Assignable = true;
}

permissionset 99308 "LTPS QZZ"
{
    Assignable = true;
}
