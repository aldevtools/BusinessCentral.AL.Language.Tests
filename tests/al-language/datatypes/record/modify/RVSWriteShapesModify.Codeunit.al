// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/database/database-lastusedrowversion-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 76640 and 76641
// Probe: Database.LastUsedRowVersion() and Database.MinimumActiveRowVersion() after each write shape of an open transaction, each followed by
// a read of SystemRowVersion from the record buffer (AL Runner issue 8671). RowVersionWrites.al pins only that the value grows (greater) after
// Delete, DeleteAll, Truncate, Rename and ModifyAll after an Insert. This file adds where the value lands after: a plain Modify after an Insert
// of the same row, a checked Insert, a Get and Modify after an Insert, a Modify of a committed row, DeleteAll with no Insert before it
// (unfiltered, filtered, on an empty table), DeleteAll (unfiltered and filtered) and Truncate after an Insert, Delete, Rename and ModifyAll
// after an Insert, writes to two tables, and a write order modeled on the issue. After most steps the next Insert's row version is compared
// with the value + 1.
// What these cells measure is the write PLUS a SystemRowVersion read of the Insert buffer: Snap takes the row version as an argument, so
// AL reads Row.SystemRowVersion before Snap reads LastUsedRowVersion(), and InsertRow reads it right after each Insert. That read sends an
// unsent row by itself (RowVersionSendOrder.al, RowVersionSend_PlainInsert_BufferReadFirst). So these cells do not show which writes send
// a row by themselves; RowVersionSendOrder.al measures that with LastUsedRowVersion() read first, for the same shapes.
// Each test empties both tables and commits, then writes in one open transaction with no Commit until the observations are taken.
// Only relations are asserted (same, greater, less), never a row version number: the numbers differ per database.
// Observation names: <step> last/prev is LastUsedRowVersion() against its read before the step; last/row against the SystemRowVersion of the
// row the step wrote (from the record buffer, no re-read); min/min0 is MinimumActiveRowVersion() against its read at the start of the test;
// min/last1 against LastUsedRowVersion() + 1; next/last1 is the buffer SystemRowVersion of a fresh Insert into "RVS Other" against the
// value + 1 read before it.
// Measured: on the first commit BC 27.5 and 29.0 on Windows (local) and BC 27.5, 28.5 and 29.0 on Linux (corpus CI); this commit on BC 27.5,
// 28.5 and 29.0 on Linux (local runs of the CI leg) and by its PR run. With the buffer read in each shape: the value equals the SystemRowVersion
// of the row written last after a checked Insert, a Modify (also right after the row's own Insert), a Get and Modify, a Rename, a Delete or
// DeleteAll of inserted rows (any filter), and writes to two tables. A Modify and a Rename give the row a greater SystemRowVersion than
// before. DeleteAll with no Insert before it (unfiltered, filtered, empty table) and a Get leave the value the same. After Truncate the value
// is greater than the inserted row's version on Windows and the same on Linux (not asserted, see the test). After ModifyAll it is greater than
// the inserted row's version; the higher of the two rows' versions is at most the value and the lower is below it (which row is modified first is not fixed,
// issue 1731). In two tables, the second table's row is
// below the first table's row: the first table's row got its version only when its buffer was read after the Snap. MinimumActiveRowVersion()
// stays at its start value and below LastUsedRowVersion() + 1 in every shape. After every shape the next Insert gets LastUsedRowVersion() + 1.
// LastUsedRowVersion() is database wide, and corpus CI runs the whole app, so other sessions can write between two reads. Such a write only
// raises the value. Each test therefore runs its body up to four times and passes on the first attempt whose observations all match; a
// difference that is the same on every attempt still fails (the pattern of PlTRowVersionValue.al, corpus issue 1063). Four retries were not
// enough on a busy BC 28.5 job (corpus issue 1684), so the cells that compare the value with the row written last assert only what holds
// with or without a foreign write: last/row 'same or greater', row2/last 'same or less'. The equal readings above are what quiet runs gave.
// BC versions: 27+

codeunit 56805 "RVS Write Shapes Modify"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryVerify(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Verify();
    end;

    local procedure RowVersion_ModifyAfterInsert_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVS Steps";
        Row: Record "RVS Row";
        Ins: BigInteger;
    begin
        Steps.Start(0);
        Row.Id := 1;
        Row.Insert();
        Ins := Row.SystemRowVersion;
        Row.Name := 'x';
        Row.Modify();
        Observer.Observe('modify row/ins', Steps.Rel(Row.SystemRowVersion, Ins));
        Steps.Snap(Observer, 'modify', Row.SystemRowVersion);
        Row.Get(1);
        Steps.Snap(Observer, 'get', Row.SystemRowVersion);
        Steps.Next(Observer, 'after');
        Observer.Expect('modify row/ins', 'greater');
        Observer.Expect('modify last/prev', 'greater');
        Observer.Expect('modify last/row', 'same or greater');
        Observer.Expect('modify min/min0', 'same');
        Observer.Expect('modify min/last1', 'less');
        Observer.Expect('get last/prev', 'same');
        Observer.Expect('get last/row', 'same or greater');
        Observer.Expect('get min/min0', 'same');
        Observer.Expect('get min/last1', 'less');
        Observer.Expect('after next/last1', 'same');
    end;

    [Test]
    procedure RowVersion_ModifyAfterInsert()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            RowVersion_ModifyAfterInsert_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        RowVersion_ModifyAfterInsert_Body(Observer);
        Observer.Verify();
    end;

    local procedure RowVersion_GetModifyAfterInsert_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVS Steps";
        Row: Record "RVS Row";
    begin
        Steps.Start(0);
        Steps.InsertRow(1);
        Steps.InsertRow(2);
        Row.Get(1);
        Row.Name := 'x';
        Row.Modify();
        Steps.Snap(Observer, 'getmodify', Row.SystemRowVersion);
        Steps.Next(Observer, 'after');
        Observer.Expect('getmodify last/prev', 'greater');
        Observer.Expect('getmodify last/row', 'same or greater');
        Observer.Expect('getmodify min/min0', 'same');
        Observer.Expect('getmodify min/last1', 'less');
        Observer.Expect('after next/last1', 'same');
    end;

    [Test]
    procedure RowVersion_GetModifyAfterInsert()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            RowVersion_GetModifyAfterInsert_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        RowVersion_GetModifyAfterInsert_Body(Observer);
        Observer.Verify();
    end;

    local procedure RowVersion_ModifyCommittedRow_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVS Steps";
        Row: Record "RVS Row";
        Before: BigInteger;
    begin
        Steps.Start(2);
        Row.Get(1);
        Before := Row.SystemRowVersion;
        Row.Name := 'x';
        Row.Modify();
        Observer.Observe('modify row/before', Steps.Rel(Row.SystemRowVersion, Before));
        Steps.Snap(Observer, 'modify', Row.SystemRowVersion);
        Row.Name := 'y';
        Row.Modify();
        Steps.Snap(Observer, 'modify2', Row.SystemRowVersion);
        Steps.Next(Observer, 'after');
        Observer.Expect('modify row/before', 'greater');
        Observer.Expect('modify last/prev', 'greater');
        Observer.Expect('modify last/row', 'same or greater');
        Observer.Expect('modify min/min0', 'same');
        Observer.Expect('modify min/last1', 'less');
        Observer.Expect('modify2 last/prev', 'greater');
        Observer.Expect('modify2 last/row', 'same or greater');
        Observer.Expect('modify2 min/min0', 'same');
        Observer.Expect('modify2 min/last1', 'less');
        Observer.Expect('after next/last1', 'same');
    end;

    [Test]
    procedure RowVersion_ModifyCommittedRow()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            RowVersion_ModifyCommittedRow_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        RowVersion_ModifyCommittedRow_Body(Observer);
        Observer.Verify();
    end;
}
