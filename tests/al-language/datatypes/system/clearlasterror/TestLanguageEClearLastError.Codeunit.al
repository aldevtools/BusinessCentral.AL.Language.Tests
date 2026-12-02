// BC Language Edge Cases Contract Tests
// Tests obscure AL language behavioral contracts
// Runtime: 16.1, Target: Cloud
// Fixtures: IALTCompute (interface), ALTDouble (60011), ALTSquare (60012), ALT Status enum, ALT Universal table

codeunit 57005 "Test Language E ClearLastError"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── ClearLastError() Contracts ───────────────────────────────────────────

    [Test]
    procedure ClearLastError_ClearsErrorCode()
    begin
        // ClearLastError must clear GetLastErrorCode() to empty string
        asserterror Error('test');
        Assert.AreNotEqual('', GetLastErrorCode(), 'Before ClearLastError, error code must be non-empty');
        ClearLastError();
        Assert.AreEqual('', GetLastErrorCode(), 'After ClearLastError, GetLastErrorCode must return empty string');
    end;

    [Test]
    procedure ClearLastError_ClearsErrorText()
    begin
        // ClearLastError must clear GetLastErrorText() to empty string
        asserterror Error('clear me');
        Assert.AreEqual('clear me', GetLastErrorText(), 'Error text must match');
        ClearLastError();
        Assert.AreEqual('', GetLastErrorText(), 'After ClearLastError, GetLastErrorText must return empty string');
    end;
}
