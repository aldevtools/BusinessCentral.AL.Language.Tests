// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-al-error-handling
// Scope: error text formats, error codes, error propagation through trigger and interface calls
// Runtime: 16.1, Target: Cloud

codeunit 56261 "Test Error Text ClearLastError"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure ClearLastError_Between_AssertErrors_Isolates()
    begin
        Initialize();
        asserterror Error('first');
        Assert.AreEqual('first', GetLastErrorText(), 'Error text must match expected value');
        ClearLastError();
        asserterror Error('second');
        Assert.AreEqual('second', GetLastErrorText(), 'After ClearLastError, only the new error must be visible');
    end;

    // ==================== Local helper procedures ====================

    local procedure Initialize()
    begin
        ClearLastError();
        Cleanup.Initialize();
    end;
}
