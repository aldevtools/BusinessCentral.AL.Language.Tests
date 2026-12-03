// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system
// Scope: in-scope
// Fixtures used: Assert (60021), ALT Fixture Cleanup (60001)
// Remaining System global functions: DateTime handling, math functions, string utilities, array operations

codeunit 56791 "Test System Complete General"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── String Functions ────────────────────────────────────────────────────────

    [Test]
    procedure System_StrSubstNo_SinglePlaceholder()
    var
        Result: Text;
    begin
        Initialize();
        Result := StrSubstNo('Value is %1', 42);
        Assert.AreEqual('Value is 42', Result, 'StrSubstNo must substitute single placeholder');
    end;

    [Test]
    procedure System_StrSubstNo_MultiplePlaceholders()
    var
        Result: Text;
    begin
        Initialize();
        Result := StrSubstNo('%1 and %2', 'A', 'B');
        Assert.AreEqual('A and B', Result, 'StrSubstNo must substitute multiple placeholders');
    end;

    [Test]
    procedure System_StrSubstNo_WithDecimals()
    var
        Result: Text;
    begin
        Initialize();
        Result := StrSubstNo('Price: %1, Qty: %2', 99.99, 10);
        Assert.AreEqual('Price: 99.99, Qty: 10', Result, 'StrSubstNo must handle decimal values');
    end;

    // ── Cleanup ─────────────────────────────────────────────────────────────────

    local procedure Initialize()
    begin
        Cleanup.Initialize();
        ClearLastError();
    end;
}
