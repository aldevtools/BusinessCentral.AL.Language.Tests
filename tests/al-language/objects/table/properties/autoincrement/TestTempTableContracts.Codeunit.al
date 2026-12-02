// Contract tests for temporary table behaviour:
//   - TableType = Temporary (always in-memory, no DB backing)
//   - AutoIncrement is NOT assigned on temp (no DB sequence)
//   - Copy(false) creates an independent buffer
//   - pass-by-value isolates; pass-by-ref (var) shares
codeunit 60198 "Test Temp Table Contracts"
{
    Subtype = Test;

    var
        Assert: Codeunit "Assert";
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure TempOnly_AutoIncrement_NotAssigned_OnInsert()
    var
        T: Record "ALT Temp Only";
    begin
        Initialize();
        // AutoIncrement is a database-level sequence; TableType=Temporary has no DB backing.
        T.Insert();
        Assert.AreEqual(0, T."Entry No.", 'AutoIncrement must NOT auto-assign on TableType=Temporary table');
    end;

    // ── AutoIncrement on Record "X" temporary variable ────────────────────────

    [Test]
    procedure TempVar_AutoIncrement_NotAssigned_OnInsert()
    var
        TL: Record "ALT Trigger Log" temporary;
    begin
        Initialize();
        // ALT Trigger Log has AutoIncrement=true on Entry No.
        // When used as a temporary variable, the DB sequence is never called.
        TL.Insert();
        Assert.AreEqual(0, TL."Entry No.", 'AutoIncrement must NOT auto-assign when record is used as a temporary variable');
    end;

    [Test]
    procedure TempVar_AutoIncrement_SecondInsert_RequiresManualPk()
    var
        TL: Record "ALT Trigger Log" temporary;
    begin
        Initialize();
        // Inserting two records without setting Entry No. both get 0 → duplicate key error.
        // Callers must manage the PK themselves on temp tables with AutoIncrement fields.
        TL.Insert();         // Entry No. = 0
        TL."Entry No." := 1;
        TL.Insert();         // Entry No. = 1 — explicit assignment required
        Assert.AreEqual(2, TL.Count(), 'Two inserts with distinct manual keys must both succeed');
        TL.FindFirst();
        Assert.AreEqual(0, TL."Entry No.", 'First record must have Entry No. = 0 (first manual insert)');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
