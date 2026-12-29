// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-startsession-integer-integer-string-table-method
// Scope: in-scope
// The other-company cell of "LT CO App Order Ses Tests" (CompanyOpenAppOrderSessionTests.Codeunit.al, which explains it).
// A codeunit of its own because it starts a session in another company, and it has a high id so that it runs late
// and few codeunits run after it.
// BC versions: 27 - 29

codeunit 99982 "LT CO App Order Other Co Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Assert: Codeunit Assert;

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
