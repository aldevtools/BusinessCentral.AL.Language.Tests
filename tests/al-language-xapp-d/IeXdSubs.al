// Fixture of cross-app fixture D for al-runner issue 9470 (tests: tests/al-language/install-upgrade/IeInstallSessionTests.al; log and
//   writer: tests/al-language-xapp-a/IeXaInstallSessions.al). The main app does not depend on D; it reaches D only through XApp C, which
//   depends on D. These subscribers write a log row in an install session: does a subscriber of a dependency reached only through
//   another app run in the main app's install session, and in D's own and C's? No install code, no other writes.
// BC versions: 27 - 29

codeunit 75495 "LT IE XD Subs"
{
    var
        Writer: Codeunit "LT IE Writer";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpen', '', false, false)]
    local procedure CompanyOpen()
    begin
        Writer.Write('D', 'OnCompanyOpen', '');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure AfterLogin()
    begin
        Writer.Write('D', 'OnAfterLogin', '');
    end;
}
