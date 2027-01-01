// The permission set that covers the tables of the login holder fixture (LoginHoldersSession.al, LoginHolders.al,
// LoginHoldersGlobals.al).
// local object: not asserted by any test
// BC versions: 27 - 29

permissionset 98296 "LFH Objects"
{
    Assignable = true;

    Permissions =
                  tabledata "LFH Never Written" = RIMD,
                  tabledata "LFH Holder Row" = RIMD,
                  tabledata "LFC Other Ask Row" = RIMD,
                  tabledata "LFC Fill Ask Row" = RIMD,
                  tabledata "LFC Own Ask Row" = RIMD,
                  tabledata "LFC Global Modify Row" = RIMD,
                  tabledata "LFC Table Modify Row" = RIMD,
                  tabledata "LFC Wrapper Setup" = RIMD,
                  tabledata "LFC Wrapper Sub" = RIMD,
                  tabledata "LFC Wrapper Log" = RIMD;
}
