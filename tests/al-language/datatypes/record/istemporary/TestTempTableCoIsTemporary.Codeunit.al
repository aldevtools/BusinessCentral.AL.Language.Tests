// Contract tests for temporary table behaviour:
//   - TableType = Temporary (always in-memory, no DB backing)
//   - AutoIncrement is NOT assigned on temp (no DB sequence)
//   - Copy(false) creates an independent buffer
//   - pass-by-value isolates; pass-by-ref (var) shares
codeunit 56576 "Test Temp Table Co IsTemporary"
{
    Subtype = Test;

    var
        Assert: Codeunit "Assert";
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── TableType = Temporary ──────────────────────────────────────────────────

    [Test]
    procedure TempOnly_IsTemporary_AlwaysTrue()
    var
        T: Record "ALT Temp Only";
    begin
        Initialize();
        Assert.IsTrue(T.IsTemporary(), 'TableType=Temporary must always report IsTemporary=true without the temporary variable modifier');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
