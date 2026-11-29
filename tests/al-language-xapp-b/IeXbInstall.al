// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-extension-install-code
// Scope: in-scope
// Install code of cross-app fixture B for al-runner issue 9470 (tests: tests/al-language/install-upgrade/IeInstallSessionTests.al; log
//   and writer: tests/al-language-xapp-a/IeXaInstallSessions.al). It writes one log row at the start of each part, so the test can order
//   B's install code against the login and company-open calls of A's and D's subscribers in B's install session.
// Install code must never fail (check-install-triggers.py): the writer only does `if Insert() then;` into a DataPerCompany = false table.
// BC versions: 27 - 29

codeunit 75496 "LT IE XB Install"
{
    Subtype = Install;

    trigger OnInstallAppPerCompany()
    var
        Writer: Codeunit "LT IE Writer";
    begin
        Writer.Write('B', 'install per company', '');
    end;

    trigger OnInstallAppPerDatabase()
    var
        Writer: Codeunit "LT IE Writer";
    begin
        Writer.Write('B', 'install per database', '');
    end;
}
