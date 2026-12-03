// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/database/database-minimumactiverowversion-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own table 67516, codeunit 67515
// Probe: Database.MinimumActiveRowVersion against LastUsedRowVersion() + 1 with no write, inside an open write transaction and after Commit (issue 580 item 8). The existing PlTDatabase.al checks only that it is not below zero and not above LastUsedRowVersion() + 1.
// Writer TV (2026-10-29, TV_* tests): MinimumActiveRowVersion against its start value, LastUsedRowVersion and the row's SystemRowVersion across Insert, Modify and Commit.
// BC versions: 27+

codeunit 56386 "LT RV Tests IsEmpty"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryVerify(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Verify();
    end;

    // ---- Writer UK (NP lane, 2026-10-29): LastUsedRowVersion and MinimumActiveRowVersion after an Insert followed by each kind of read or write,
    // inside the open write transaction and after Commit. Only relations to the previous value are asserted, never absolute values. ----

    local procedure UkStart(var Last0: BigInteger; var Min0: BigInteger)
    var
        A: Record "LT UK Row A";
        B: Record "LT UK Row B";
    begin
        A.DeleteAll();
        B.DeleteAll();
        Commit();
        B.Id := 1;
        B.Insert();
        Commit();
        Last0 := LastUsedRowVersion();
        Min0 := MinimumActiveRowVersion();
    end;

    local procedure Relation(Value: BigInteger; Other: BigInteger): Text
    begin
        if Value = Other then
            exit('same');
        if Value > Other then
            exit('greater');
        exit('less');
    end;

    local procedure UkSnap(var Observer: Codeunit "Probe Observer"; Name: Text; var PrevLast: BigInteger; var PrevMin: BigInteger; Last0: BigInteger; Min0: BigInteger)
    var
        Last: BigInteger;
        Min: BigInteger;
    begin
        Last := LastUsedRowVersion();
        Min := MinimumActiveRowVersion();
        Observer.Observe(Name + ': last vs previous', Relation(Last, PrevLast));
        Observer.Observe(Name + ': min vs start', Relation(Min, Min0));
        Observer.Observe(Name + ': write transaction', Format(IsInWriteTransaction()));
        PrevLast := Last;
        PrevMin := Min;
    end;

    local procedure UK_InsertThenIsEmpty_Body(var Observer: Codeunit "Probe Observer")
    var
        A: Record "LT UK Row A";
        Last0: BigInteger;
        Min0: BigInteger;
        PrevLast: BigInteger;
        PrevMin: BigInteger;
    begin
        UkStart(Last0, Min0);
        PrevLast := Last0;
        PrevMin := Min0;
        A.Id := 1;
        A.Insert();
        UkSnap(Observer, 'insert', PrevLast, PrevMin, Last0, Min0);
        Observer.Observe('is empty', Format(A.IsEmpty()));
        UkSnap(Observer, 'isempty', PrevLast, PrevMin, Last0, Min0);
        Commit();
        UkSnap(Observer, 'commit', PrevLast, PrevMin, Last0, Min0);
        A.DeleteAll();
        Commit();
        Observer.Expect('insert: last vs previous', 'same');
        Observer.Expect('insert: min vs start', 'same');
        Observer.Expect('insert: write transaction', 'Yes');
        Observer.Expect('is empty', 'No');
        Observer.Expect('isempty: last vs previous', 'greater');
        Observer.Expect('isempty: min vs start', 'same');
        Observer.Expect('isempty: write transaction', 'Yes');
        Observer.Expect('commit: last vs previous', 'same');
        Observer.Expect('commit: min vs start', 'same');
        Observer.Expect('commit: write transaction', 'No');
    end;

    [Test]
    procedure UK_InsertThenIsEmpty()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            UK_InsertThenIsEmpty_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        UK_InsertThenIsEmpty_Body(Observer);
        Observer.Verify();
    end;
}
