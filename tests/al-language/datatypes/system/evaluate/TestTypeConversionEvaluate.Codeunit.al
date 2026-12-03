// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-format-method
// Scope: in-scope
// Runtime: 16.1, Target: Cloud
// Type conversion and Format/Evaluate behavioral contracts

codeunit 57008 "Test Type Conversion Evaluate"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Evaluate(Integer) ───────────────────────────────────────────────────

    [Test]
    procedure Evaluate_Integer_FromString()
    var
        I: Integer;
        OK: Boolean;
    begin
        Initialize();
        OK := Evaluate(I, '42');
        Assert.IsTrue(OK, 'Evaluate(Integer, "42") must return true');
        Assert.AreEqual(42, I, 'Evaluate must parse "42" as 42');
    end;

    // ── Evaluate(Decimal) ───────────────────────────────────────────────────

    [Test]
    procedure Evaluate_Decimal_FromString()
    var
        D: Decimal;
        OK: Boolean;
    begin
        Initialize();
        OK := Evaluate(D, '3.14');
        Assert.IsTrue(OK, 'Evaluate(Decimal, "3.14") must return true');
        Assert.IsTrue(D > 3.0, 'Evaluated decimal must be > 3.0');
    end;

    // ── Evaluate(Boolean) ───────────────────────────────────────────────────

    [Test]
    procedure Evaluate_Boolean_TrueString()
    var
        B: Boolean;
        OK: Boolean;
    begin
        Initialize();
        OK := Evaluate(B, 'true');
        Assert.IsTrue(OK, 'Evaluate(Boolean, "true") must succeed');
        Assert.IsTrue(B, 'Evaluated boolean must be true');
    end;

    [Test]
    procedure Evaluate_Boolean_FalseString()
    var
        B: Boolean;
        OK: Boolean;
    begin
        Initialize();
        OK := Evaluate(B, 'false');
        Assert.IsTrue(OK, 'Evaluate(Boolean, "false") must succeed');
        Assert.IsFalse(B, 'Evaluated boolean must be false');
    end;

    // ── Evaluate(Integer) with invalid input ────────────────────────────────

    [Test]
    procedure Evaluate_Integer_InvalidString_ReturnsFalse()
    var
        I: Integer;
        OK: Boolean;
    begin
        Initialize();
        OK := Evaluate(I, 'notanumber');
        Assert.IsFalse(OK, 'Evaluate with invalid string must return false');
    end;

    [Test]
    procedure Evaluate_Integer_EmptyString_ReturnsFalse()
    var
        I: Integer;
        OK: Boolean;
    begin
        Initialize();
        OK := Evaluate(I, '');
        Assert.IsFalse(OK, 'Evaluate with empty string must return false');
    end;

    // ── Evaluate(Date) with roundtrip ───────────────────────────────────────

    [Test]
    procedure Evaluate_Date_FromFormattedDate()
    var
        D: Date;
        D2: Date;
        S: Text;
    begin
        Initialize();
        D := 20240315D;
        S := Format(D);
        Evaluate(D2, S);
        Assert.AreEqual(D, D2, 'Evaluate(Date, Format(Date)) must roundtrip correctly');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
