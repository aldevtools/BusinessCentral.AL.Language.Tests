// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-startsession-integer-integer-string-table-method
// Scope: in-scope
// The company-open subscriber order of several apps (CompanyOpenAppOrderTests.Codeunit.al) in a session that a test starts with
// StartSession, in the company of the test and in another one. Measured with standalone apps on BC 28.5: the same order as in the
// test session, both events. StartSession needs TestIsolation = Disabled; on BC 27 "Test Runner - Isol. Codeunit" (130450)
// refuses it, as BgSessionRollback.al asserts (BC28PLUS marks that difference of the test harness).
// BC versions: 27 - 29

codeunit 68903 "LT CO App Order Ses Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure StartedSessionRunsTheSameOrder()
    begin
        Verify(CompanyName());
    end;

    [Test]
    procedure StartedSessionOfAnotherCompanyRunsTheSameOrder()
    var
        Company: Record Company;
    begin
        Company.SetFilter(Name, '<>%1', CompanyName());
        Company.FindFirst();
        Verify(Company.Name);
    end;

    local procedure Verify(InCompany: Text)
    var
        Row: Record "LT CO App Order Row";
        Log: Codeunit "LT CO App Order Log";
        SessionId: Integer;
        Tries: Integer;
    begin
        Row.DeleteAll();
        Commit();
#if BC28PLUS
        StartSession(SessionId, Codeunit::"LT CO App Order Log", InCompany);
        while IsSessionActive(SessionId) and (Tries < 120) do begin
            Sleep(500);
            Tries += 1;
        end;
        SelectLatestVersion();
        Row.Get('SESSION');
        Assert.AreEqual(InCompany, Row.Company, 'company of the started session');
        Assert.AreEqual(Log.FullOrder(), Row."Open Order", 'OnCompanyOpen in the started session');
        Assert.AreEqual(Log.FullOrder(), Row."Completed Order", 'OnCompanyOpenCompleted in the started session');
#else
        asserterror StartSession(SessionId, Codeunit::"LT CO App Order Log", InCompany);
        Assert.ExpectedError('Sessions can only be started in tests that are run by a TestRunner that has TestIsolation set to Disabled.');
#endif
    end;
}
