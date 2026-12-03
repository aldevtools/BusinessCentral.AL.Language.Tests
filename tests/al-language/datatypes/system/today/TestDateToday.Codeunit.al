// Scope: in-scope

codeunit 56996 "Test Date Today"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Today() ──────────────────────────────────────────────────────────────

    [Test]
    procedure Date_Today_ReturnsNonEmpty()
    begin
        Initialize();
        Assert.AreNotEqual(0D, Today(), 'Today() must return a non-zero date');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
