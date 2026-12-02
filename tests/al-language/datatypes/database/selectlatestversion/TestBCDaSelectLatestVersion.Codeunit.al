codeunit 56742 "Test BC Da SelectLatestVersion"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    trigger OnRun()
    begin
    end;

    [Test]
    procedure Record_SelectLatestVersion_DoesNotThrow()
    begin
        Initialize();

        SelectLatestVersion();

        Assert.IsTrue(true, 'SelectLatestVersion() must not throw');
    end;

    [Test]
    procedure Record_SelectLatestVersion_WithTableId_DoesNotThrow()
    begin
        Initialize();

        SelectLatestVersion(60000);

        Assert.IsTrue(true, 'SelectLatestVersion(60000) must not throw');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
        ClearLastError();
    end;
}
