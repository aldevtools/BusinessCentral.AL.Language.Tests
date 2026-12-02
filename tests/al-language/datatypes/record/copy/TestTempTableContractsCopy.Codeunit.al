// Contract tests for temporary table behaviour:
//   - TableType = Temporary (always in-memory, no DB backing)
//   - AutoIncrement is NOT assigned on temp (no DB sequence)
//   - Copy(false) creates an independent buffer
//   - pass-by-value isolates; pass-by-ref (var) shares
codeunit 56575 "Test Temp Table Contracts Copy"
{
    Subtype = Test;

    var
        Assert: Codeunit "Assert";
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Copy isolation ─────────────────────────────────────────────────────────

    [Test]
    procedure TempVar_Copy_ShareFalse_IndependentBuffers()
    var
        Src: Record "ALT Universal" temporary;
        Dst: Record "ALT Universal" temporary;
    begin
        Initialize();
        Src."Entry No." := 1;
        Src.Insert();
        // Copy(Src, false) on temp records: Dst gets an independent buffer (empty — does not clone Src's data).
        Dst.Copy(Src, false);
        // Insert a second record into Src after the copy was made.
        Src."Entry No." := 2;
        Src.Insert();
        // Dst is independent: later inserts into Src must not appear in Dst
        Assert.AreEqual(0, Dst.Count(), 'Copy(ShareTable=false) on temp record creates an independent empty buffer — Src data is not cloned');
        Assert.AreEqual(2, Src.Count(), 'Src must reflect its own second insert');
    end;

    [Test]
    procedure TempVar_Copy_ShareTrue_SharedBuffer()
    var
        Src: Record "ALT Universal" temporary;
        Dst: Record "ALT Universal" temporary;
    begin
        Initialize();
        Src."Entry No." := 1;
        Src.Insert();
        Dst.Copy(Src, true);
        Src."Entry No." := 2;
        Src.Insert();
        Assert.AreEqual(Src.Count(), Dst.Count(), 'Copy(ShareTable=true) must share the buffer — inserts via Src must be visible through Dst');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
