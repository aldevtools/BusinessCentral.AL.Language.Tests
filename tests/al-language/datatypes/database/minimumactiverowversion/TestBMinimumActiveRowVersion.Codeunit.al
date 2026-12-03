codeunit 56744 "Test B MinimumActiveRowVersion"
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
    procedure Database_MinimumActiveRowVersion_NonNegative()
    var
        MinRV: BigInteger;
    begin
        Initialize();

        MinRV := Database.MinimumActiveRowVersion();

        Assert.IsTrue(MinRV >= 0, 'MinimumActiveRowVersion must be non-negative');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
        ClearLastError();
    end;
}
