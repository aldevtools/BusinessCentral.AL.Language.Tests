// The permission set that covers the two tables of the first-session login fixture (LoginFirstFixture.al).
// local object: not asserted by any test
// BC versions: 27 - 29

permissionset 98227 "LFS Objects"
{
    Assignable = true;
    Caption = 'LFS objects';
    Permissions = tabledata "LFS Never Written" = RIMD,
                  tabledata "LFS Holder Row" = RIMD;
}
