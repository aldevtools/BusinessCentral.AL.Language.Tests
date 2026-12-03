// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system
// Scope: in-scope
// Fixtures used: Assert (60021), ALT Fixture Cleanup (60001)
// Remaining System global functions: DateTime handling, math functions, string utilities, array operations

codeunit 56790 "Test System Complete ArrayLen"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Math Functions: Exponential & Logarithm ────────────────────────────────

                // ── Math Functions: Square Root ─────────────────────────────────────────────

                // ── Math Functions: Trigonometry ────────────────────────────────────────────

                // ── Math Functions: Inverse Trigonometry ───────────────────────────────────

                // ── Array Functions ────────────────────────────────────────────────────────

    [Test]
    procedure System_ArrayLen_Single_Dimension()
    var
        A: array[5] of Integer;
        Len: Integer;
    begin
        Initialize();
        Len := ArrayLen(A);
        Assert.AreEqual(5, Len, 'ArrayLen must return correct length for single-dimension array');
    end;

    [Test]
    procedure System_ArrayLen_Two_Dimensions_FirstDim()
    var
        A: array[3, 4] of Integer;
        Len: Integer;
    begin
        Initialize();
        Len := ArrayLen(A, 1);
        Assert.AreEqual(3, Len, 'ArrayLen(A, 1) must return first dimension length');
    end;

    [Test]
    procedure System_ArrayLen_Two_Dimensions_SecondDim()
    var
        A: array[3, 4] of Integer;
        Len: Integer;
    begin
        Initialize();
        Len := ArrayLen(A, 2);
        Assert.AreEqual(4, Len, 'ArrayLen(A, 2) must return second dimension length');
    end;

    // ── Cleanup ─────────────────────────────────────────────────────────────────

    local procedure Initialize()
    begin
        Cleanup.Initialize();
        ClearLastError();
    end;
}
