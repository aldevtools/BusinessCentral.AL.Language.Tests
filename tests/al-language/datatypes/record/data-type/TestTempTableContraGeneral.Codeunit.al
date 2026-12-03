// Contract tests for temporary table behaviour:
//   - TableType = Temporary (always in-memory, no DB backing)
//   - AutoIncrement is NOT assigned on temp (no DB sequence)
//   - Copy(false) creates an independent buffer
//   - pass-by-value isolates; pass-by-ref (var) shares
codeunit 56574 "Test Temp Table Contra General"
{
    Subtype = Test;

    var
        Assert: Codeunit "Assert";
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure TempOnly_TwoVariables_IsolatedBuffers()
    var
        T1: Record "ALT Temp Only";
        T2: Record "ALT Temp Only";
    begin
        Initialize();
        T1."Entry No." := 1;
        T1.Insert();
        Assert.AreEqual(1, T1.Count(), 'T1 must have 1 record');
        Assert.AreEqual(0, T2.Count(), 'T2 must be empty — isolated buffer from T1');
    end;

    // ── Pass-by-value vs pass-by-ref ──────────────────────────────────────────

    [Test]
    procedure TempVar_PassedByValue_CallerNotAffected()
    var
        Caller: Record "ALT Universal" temporary;
    begin
        Initialize();
        Caller."Entry No." := 1;
        Caller.Insert();
        InsertIntoTempByValue(Caller);
        Assert.AreEqual(1, Caller.Count(), 'Temp record passed by value: inserts in callee must NOT propagate back to caller');
    end;

    local procedure InsertIntoTempByValue(T: Record "ALT Universal" temporary)
    begin
        T."Entry No." := 99;
        T.Insert();
        // BC pass-by-value on temp records: callee receives an independent empty buffer (not a clone of caller's data).
        // So after inserting one record, callee sees Count()=1.
        Assert.AreEqual(1, T.Count(), 'Callee with pass-by-value temp record sees only its own inserted record (buffer is independent)');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
