// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-format-method
// Scope: in-scope
// Runtime: 16.1, Target: Cloud
// Type conversion and Format/Evaluate behavioral contracts

codeunit 60192 "Test Type Conversion Contracts"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Format(Integer) ─────────────────────────────────────────────────────

    [Test]
    procedure Format_Integer_Default()
    var
        Result: Text;
    begin
        Initialize();
        Result := Format(42);
        Assert.AreEqual('42', Result, 'Format(Integer) must return numeric string');
    end;

    [Test]
    procedure Format_Integer_Negative()
    var
        Result: Text;
    begin
        Initialize();
        Result := Format(-5);
        Assert.AreEqual('-5', Result, 'Format(negative Integer) must include minus sign');
    end;

    // ── Format(Decimal) ─────────────────────────────────────────────────────

    [Test]
    procedure Format_Decimal_WithDecimals()
    var
        Result: Text;
    begin
        Initialize();
        Result := Format(3.14);
        Assert.AreNotEqual('', Result, 'Format(Decimal) must return non-empty string');
    end;

    [Test]
    procedure Format_NegativeDecimal()
    var
        Result: Text;
    begin
        Initialize();
        Result := Format(-1.5);
        Assert.AreNotEqual('', Result, 'Format(negative Decimal) must return non-empty');
    end;

    // ── Format(Boolean) ─────────────────────────────────────────────────────

    [Test]
    procedure Format_Boolean_True()
    var
        Result: Text;
    begin
        Initialize();
        Result := Format(true);
        Assert.AreEqual('Yes', Result, 'Format(true) must return "Yes" (BC English locale default)');
    end;

    [Test]
    procedure Format_Boolean_False()
    var
        Result: Text;
    begin
        Initialize();
        Result := Format(false);
        Assert.AreEqual('No', Result, 'Format(false) must return "No" (BC English locale default)');
    end;

    // ── Format(Zero) ────────────────────────────────────────────────────────

    [Test]
    procedure Format_Zero()
    var
        Result: Text;
    begin
        Initialize();
        Result := Format(0);
        Assert.AreEqual('0', Result, 'Format(0) must return "0"');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
