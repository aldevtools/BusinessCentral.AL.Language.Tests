// @expect AL0161 | 'Table System.Security.User."User Login"' is inaccessible due to its protection level
// A Record variable of the System Application table 9008 "User Login", which is Access = Internal: an app that depends on the
// System Application cannot declare it (al-runner pin bump, User Login in another company). Code outside the System Application
// reads the table only through a RecordRef (tests/al-language-install-session/IsInstallSession.al).
codeunit 50000 "MNC UL Record Var"
{
    procedure Read(): Boolean
    var
        UserLogin: Record "User Login";
    begin
        exit(UserLogin.Get(UserSecurityId()));
    end;
}
