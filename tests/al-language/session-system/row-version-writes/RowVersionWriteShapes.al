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

table 76640 "RVS Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 76641 "RVS Other"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

// local object: the shared steps of the write shape tests.
codeunit 76642 "RVS Steps"
{
    var
        Prev: BigInteger;
        Min0: BigInteger;
        NextId: Integer;

    procedure Rel(Value: BigInteger; Other: BigInteger): Text
    begin
        if Value = Other then
            exit('same');
        if Value > Other then
            exit('greater');
        exit('less');
    end;

    // LastUsedRowVersion() against the SystemRowVersion of a row this session wrote, and the reverse (RelAtMost). The value is
    // database-wide: a write of another session between the write and the read raises it, so a measured 'same' can read 'greater'
    // (or 'less' in the reverse) on a busy database (corpus issue 1684). Only the relation that holds either way is asserted.
    procedure RelAtLeast(Last: BigInteger; RowVersion: BigInteger): Text
    begin
        if Last >= RowVersion then
            exit('same or greater');
        exit('less');
    end;

    procedure RelAtMost(RowVersion: BigInteger; Last: BigInteger): Text
    begin
        if RowVersion <= Last then
            exit('same or less');
        exit('greater');
    end;

    // Empties both tables, seeds Seed committed rows 1..Seed in "RVS Row", commits, then reads the start values.
    procedure Start(Seed: Integer)
    var
        Row: Record "RVS Row";
        Other: Record "RVS Other";
        i: Integer;
    begin
        Row.DeleteAll();
        Other.DeleteAll();
        for i := 1 to Seed do begin
            Row.Init();
            Row.Id := i;
            Row.Insert();
        end;
        Commit();
        NextId := 1000;
        Prev := LastUsedRowVersion();
        Min0 := MinimumActiveRowVersion();
    end;

    procedure Snap(var Observer: Codeunit "Probe Observer"; Tag: Text; RowVersion: BigInteger)
    var
        Last: BigInteger;
        MinActive: BigInteger;
    begin
        Last := LastUsedRowVersion();
        MinActive := MinimumActiveRowVersion();
        Observer.Observe(Tag + ' last/prev', Rel(Last, Prev));
        if RowVersion <> 0 then
            Observer.Observe(Tag + ' last/row', RelAtLeast(Last, RowVersion));
        Observer.Observe(Tag + ' min/min0', Rel(MinActive, Min0));
        Observer.Observe(Tag + ' min/last1', Rel(MinActive, Last + 1));
        Prev := Last;
    end;

    procedure Next(var Observer: Codeunit "Probe Observer"; Tag: Text)
    var
        Other: Record "RVS Other";
        Last: BigInteger;
    begin
        Last := LastUsedRowVersion();
        NextId += 1;
        Other.Id := NextId;
        Other.Insert();
        Observer.Observe(Tag + ' next/last1', Rel(Other.SystemRowVersion, Last + 1));
        Prev := LastUsedRowVersion();
    end;

    procedure InsertRow(Id: Integer): BigInteger
    var
        Row: Record "RVS Row";
    begin
        Row.Id := Id;
        Row.Insert();
        exit(Row.SystemRowVersion);
    end;
}

codeunit 76643 "RVS Write Shapes"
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

    local procedure RowVersion_CheckedInsert_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVS Steps";
        Row: Record "RVS Row";
    begin
        Steps.Start(0);
        Row.Id := 1;
        if not Row.Insert() then
            Error('insert failed');
        Steps.Snap(Observer, 'checked1', Row.SystemRowVersion);
        Row.Id := 2;
        if not Row.Insert() then
            Error('insert failed');
        Steps.Snap(Observer, 'checked2', Row.SystemRowVersion);
        Steps.Next(Observer, 'after');
        Observer.Expect('checked1 last/prev', 'greater');
        Observer.Expect('checked1 last/row', 'same or greater');
        Observer.Expect('checked1 min/min0', 'same');
        Observer.Expect('checked1 min/last1', 'less');
        Observer.Expect('checked2 last/prev', 'greater');
        Observer.Expect('checked2 last/row', 'same or greater');
        Observer.Expect('checked2 min/min0', 'same');
        Observer.Expect('checked2 min/last1', 'less');
        Observer.Expect('after next/last1', 'same');
    end;

    [Test]
    procedure RowVersion_CheckedInsert()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            RowVersion_CheckedInsert_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        RowVersion_CheckedInsert_Body(Observer);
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

    local procedure RowVersion_DeleteAllNoInsert_Unfiltered_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVS Steps";
        Row: Record "RVS Row";
    begin
        Steps.Start(3);
        Row.DeleteAll();
        Steps.Snap(Observer, 'deleteall', 0);
        Observer.Observe('count', Format(Row.Count()));
        Steps.Next(Observer, 'after');
        Observer.Expect('deleteall last/prev', 'same');
        Observer.Expect('deleteall min/min0', 'same');
        Observer.Expect('deleteall min/last1', 'less');
        Observer.Expect('count', '0');
        Observer.Expect('after next/last1', 'same');
    end;

    [Test]
    procedure RowVersion_DeleteAllNoInsert_Unfiltered()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            RowVersion_DeleteAllNoInsert_Unfiltered_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        RowVersion_DeleteAllNoInsert_Unfiltered_Body(Observer);
        Observer.Verify();
    end;

    local procedure RowVersion_DeleteAllNoInsert_Filtered_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVS Steps";
        Row: Record "RVS Row";
    begin
        Steps.Start(3);
        Row.SetFilter(Id, '2..');
        Row.DeleteAll();
        Steps.Snap(Observer, 'deleteall', 0);
        Row.Reset();
        Observer.Observe('count', Format(Row.Count()));
        Steps.Next(Observer, 'after');
        Observer.Expect('deleteall last/prev', 'same');
        Observer.Expect('deleteall min/min0', 'same');
        Observer.Expect('deleteall min/last1', 'less');
        Observer.Expect('count', '1');
        Observer.Expect('after next/last1', 'same');
    end;

    [Test]
    procedure RowVersion_DeleteAllNoInsert_Filtered()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            RowVersion_DeleteAllNoInsert_Filtered_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        RowVersion_DeleteAllNoInsert_Filtered_Body(Observer);
        Observer.Verify();
    end;

    local procedure RowVersion_DeleteAllNoInsert_EmptyTable_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVS Steps";
        Row: Record "RVS Row";
    begin
        Steps.Start(0);
        Row.DeleteAll();
        Steps.Snap(Observer, 'deleteall', 0);
        Steps.Next(Observer, 'after');
        Observer.Expect('deleteall last/prev', 'same');
        Observer.Expect('deleteall min/min0', 'same');
        Observer.Expect('deleteall min/last1', 'less');
        Observer.Expect('after next/last1', 'same');
    end;

    [Test]
    procedure RowVersion_DeleteAllNoInsert_EmptyTable()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            RowVersion_DeleteAllNoInsert_EmptyTable_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        RowVersion_DeleteAllNoInsert_EmptyTable_Body(Observer);
        Observer.Verify();
    end;

    local procedure RowVersion_DeleteAllAfterInsert_Unfiltered_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVS Steps";
        Row: Record "RVS Row";
        Ins: BigInteger;
    begin
        Steps.Start(0);
        Steps.InsertRow(1);
        Ins := Steps.InsertRow(2);
        Row.DeleteAll();
        Steps.Snap(Observer, 'deleteall', Ins);
        Steps.Next(Observer, 'after');
        Observer.Expect('deleteall last/prev', 'greater');
        Observer.Expect('deleteall last/row', 'same or greater');
        Observer.Expect('deleteall min/min0', 'same');
        Observer.Expect('deleteall min/last1', 'less');
        Observer.Expect('after next/last1', 'same');
    end;

    [Test]
    procedure RowVersion_DeleteAllAfterInsert_Unfiltered()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            RowVersion_DeleteAllAfterInsert_Unfiltered_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        RowVersion_DeleteAllAfterInsert_Unfiltered_Body(Observer);
        Observer.Verify();
    end;

    local procedure RowVersion_DeleteAllAfterInsert_FilteredOtherRows_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVS Steps";
        Row: Record "RVS Row";
        Ins: BigInteger;
    begin
        Steps.Start(2);
        Ins := Steps.InsertRow(10);
        Row.SetRange(Id, 1, 2);
        Row.DeleteAll();
        Steps.Snap(Observer, 'deleteall', Ins);
        Row.Reset();
        Observer.Observe('count', Format(Row.Count()));
        Steps.Next(Observer, 'after');
        Observer.Expect('deleteall last/prev', 'greater');
        Observer.Expect('deleteall last/row', 'same or greater');
        Observer.Expect('deleteall min/min0', 'same');
        Observer.Expect('deleteall min/last1', 'less');
        Observer.Expect('count', '1');
        Observer.Expect('after next/last1', 'same');
    end;

    [Test]
    procedure RowVersion_DeleteAllAfterInsert_FilteredOtherRows()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            RowVersion_DeleteAllAfterInsert_FilteredOtherRows_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        RowVersion_DeleteAllAfterInsert_FilteredOtherRows_Body(Observer);
        Observer.Verify();
    end;

    local procedure RowVersion_DeleteAllAfterInsert_CommittedRowsToo_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVS Steps";
        Row: Record "RVS Row";
        Ins: BigInteger;
    begin
        Steps.Start(2);
        Ins := Steps.InsertRow(10);
        Row.DeleteAll();
        Steps.Snap(Observer, 'deleteall', Ins);
        Steps.Next(Observer, 'after');
        Observer.Expect('deleteall last/prev', 'greater');
        Observer.Expect('deleteall last/row', 'same or greater');
        Observer.Expect('deleteall min/min0', 'same');
        Observer.Expect('deleteall min/last1', 'less');
        Observer.Expect('after next/last1', 'same');
    end;

    [Test]
    procedure RowVersion_DeleteAllAfterInsert_CommittedRowsToo()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            RowVersion_DeleteAllAfterInsert_CommittedRowsToo_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        RowVersion_DeleteAllAfterInsert_CommittedRowsToo_Body(Observer);
        Observer.Verify();
    end;

    local procedure RowVersion_TruncateAfterInsert_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVS Steps";
        Row: Record "RVS Row";
        Ins: BigInteger;
    begin
        Steps.Start(0);
        Ins := Steps.InsertRow(1);
        Row.Truncate();
        Steps.Snap(Observer, 'truncate', Ins);
        Steps.Next(Observer, 'after');
        // BC on Windows (27.5, 29.0) gave greater, BC on Linux in corpus CI gave same on 27.5, 28.5 and 29.0. Not a Linux difference:
        // Truncate and LastUsedRowVersion send the same SQL on both, and a write by another session makes the value greater
        // (https://github.com/aldevtools/MsDyn365Bc.On.Linux/issues/243). Asserted with the relation of the other last/row cells.
        Observer.Expect('truncate last/prev', 'greater');
        Observer.Expect('truncate last/row', 'same or greater');
        Observer.Expect('truncate min/min0', 'same');
        Observer.Expect('truncate min/last1', 'less');
        Observer.Expect('after next/last1', 'same');
    end;

    [Test]
    procedure RowVersion_TruncateAfterInsert()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            RowVersion_TruncateAfterInsert_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        RowVersion_TruncateAfterInsert_Body(Observer);
        Observer.Verify();
    end;

    local procedure RowVersion_DeleteAfterInsert_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVS Steps";
        Row: Record "RVS Row";
        Ins: BigInteger;
    begin
        Steps.Start(0);
        Row.Id := 1;
        Row.Insert();
        Ins := Row.SystemRowVersion;
        Row.Delete();
        Steps.Snap(Observer, 'delete', Ins);
        Steps.Next(Observer, 'after');
        Observer.Expect('delete last/prev', 'greater');
        Observer.Expect('delete last/row', 'same or greater');
        Observer.Expect('delete min/min0', 'same');
        Observer.Expect('delete min/last1', 'less');
        Observer.Expect('after next/last1', 'same');
    end;

    [Test]
    procedure RowVersion_DeleteAfterInsert()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            RowVersion_DeleteAfterInsert_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        RowVersion_DeleteAfterInsert_Body(Observer);
        Observer.Verify();
    end;

    local procedure RowVersion_RenameAfterInsert_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVS Steps";
        Row: Record "RVS Row";
        Ins: BigInteger;
    begin
        Steps.Start(0);
        Row.Id := 1;
        Row.Insert();
        Ins := Row.SystemRowVersion;
        Row.Rename(2);
        Observer.Observe('rename row/ins', Steps.Rel(Row.SystemRowVersion, Ins));
        Steps.Snap(Observer, 'rename', Row.SystemRowVersion);
        Steps.Next(Observer, 'after');
        Observer.Expect('rename row/ins', 'greater');
        Observer.Expect('rename last/prev', 'greater');
        Observer.Expect('rename last/row', 'same or greater');
        Observer.Expect('rename min/min0', 'same');
        Observer.Expect('rename min/last1', 'less');
        Observer.Expect('after next/last1', 'same');
    end;

    [Test]
    procedure RowVersion_RenameAfterInsert()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            RowVersion_RenameAfterInsert_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        RowVersion_RenameAfterInsert_Body(Observer);
        Observer.Verify();
    end;

    local procedure RowVersion_ModifyAllAfterInsert_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVS Steps";
        Row: Record "RVS Row";
        Ins: BigInteger;
        Last: BigInteger;
        Swap: BigInteger;
        Version1: BigInteger;
        Version2: BigInteger;
    begin
        Steps.Start(0);
        Steps.InsertRow(1);
        Ins := Steps.InsertRow(2);
        Row.ModifyAll(Name, 'x');
        Steps.Snap(Observer, 'modifyall', 0);
        Last := LastUsedRowVersion();
        // Exact on purpose: ModifyAll gives the rows new versions above Ins, and a write of another session only raises Last further.
        Observer.Observe('modifyall last/row', Steps.Rel(Last, Ins));
        Row.Get(1);
        Version1 := Row.SystemRowVersion;
        Row.Get(2);
        Version2 := Row.SystemRowVersion;
        // ModifyAll does not fix which row it updates first (corpus issue 1731): the lower and the higher version of the two rows
        // are asserted, not which row has which.
        if Version1 > Version2 then begin
            Swap := Version1;
            Version1 := Version2;
            Version2 := Swap;
        end;
        Observer.Observe('modifyall high/last', Steps.RelAtMost(Version2, Last));
        Observer.Observe('modifyall low/last', Steps.Rel(Version1, Last));
        Observer.Observe('modifyall low/high', Steps.Rel(Version1, Version2));
        Steps.Next(Observer, 'after');
        Observer.Expect('modifyall last/prev', 'greater');
        Observer.Expect('modifyall min/min0', 'same');
        Observer.Expect('modifyall min/last1', 'less');
        Observer.Expect('modifyall last/row', 'greater');
        Observer.Expect('modifyall high/last', 'same or less');
        Observer.Expect('modifyall low/last', 'less');
        Observer.Expect('modifyall low/high', 'less');
        Observer.Expect('after next/last1', 'same');
    end;

    [Test]
    procedure RowVersion_ModifyAllAfterInsert()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            RowVersion_ModifyAllAfterInsert_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        RowVersion_ModifyAllAfterInsert_Body(Observer);
        Observer.Verify();
    end;

    local procedure RowVersion_TwoTables_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVS Steps";
        Row: Record "RVS Row";
        Other: Record "RVS Other";
    begin
        Steps.Start(0);
        Row.Id := 1;
        Row.Insert();
        Other.Id := 1;
        Other.Insert();
        Steps.Snap(Observer, 'insert2', Other.SystemRowVersion);
        Observer.Observe('insert2 other/row', Steps.Rel(Other.SystemRowVersion, Row.SystemRowVersion));
        Row.Name := 'x';
        Row.Modify();
        Steps.Snap(Observer, 'modify1', Row.SystemRowVersion);
        Other.Name := 'y';
        Other.Modify();
        Steps.Snap(Observer, 'modify2', Other.SystemRowVersion);
        Steps.Next(Observer, 'after');
        Observer.Expect('insert2 last/prev', 'greater');
        Observer.Expect('insert2 last/row', 'same or greater');
        Observer.Expect('insert2 min/min0', 'same');
        Observer.Expect('insert2 min/last1', 'less');
        Observer.Expect('insert2 other/row', 'less');
        Observer.Expect('modify1 last/prev', 'greater');
        Observer.Expect('modify1 last/row', 'same or greater');
        Observer.Expect('modify1 min/min0', 'same');
        Observer.Expect('modify1 min/last1', 'less');
        Observer.Expect('modify2 last/prev', 'greater');
        Observer.Expect('modify2 last/row', 'same or greater');
        Observer.Expect('modify2 min/min0', 'same');
        Observer.Expect('modify2 min/last1', 'less');
        Observer.Expect('after next/last1', 'same');
    end;

    [Test]
    procedure RowVersion_TwoTables()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            RowVersion_TwoTables_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        RowVersion_TwoTables_Body(Observer);
        Observer.Verify();
    end;

    local procedure RowVersion_IssueWriteOrder_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVS Steps";
        Row: Record "RVS Row";
        Other: Record "RVS Other";
        i: Integer;
    begin
        Steps.Start(3);
        Row.SetFilter(Id, '2..');
        Row.DeleteAll();
        Other.DeleteAll();
        Other.Id := 1;
        Other.Insert();
        Other.Name := 'setup';
        Other.Modify();
        for i := 1 to 3 do
            Steps.InsertRow(100 + i);
        Steps.Snap(Observer, 'watermark', 0);
        Row.Reset();
        Row.Id := 201;
        if not Row.Insert() then
            Error('insert failed');
        Row.Id := 202;
        if not Row.Insert() then
            Error('insert failed');
        Steps.Snap(Observer, 'checked', Row.SystemRowVersion);
        Row.Get(201);
        Row.Name := 'x';
        Row.Modify();
        Steps.Snap(Observer, 'modify', Row.SystemRowVersion);
        Observer.Expect('watermark last/prev', 'greater');
        Observer.Expect('watermark min/min0', 'same');
        Observer.Expect('watermark min/last1', 'less');
        Observer.Expect('checked last/prev', 'greater');
        Observer.Expect('checked last/row', 'same or greater');
        Observer.Expect('checked min/min0', 'same');
        Observer.Expect('checked min/last1', 'less');
        Observer.Expect('modify last/prev', 'greater');
        Observer.Expect('modify last/row', 'same or greater');
        Observer.Expect('modify min/min0', 'same');
        Observer.Expect('modify min/last1', 'less');
    end;

    // The write order of AL Runner issue 8671: DeleteAll on two tables (one filtered), an Insert and Modify of a setup row, three inserts on
    // another table, the watermark, two checked inserts, the value, Get and Modify of one of them, the value.
    [Test]
    procedure RowVersion_IssueWriteOrder()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            RowVersion_IssueWriteOrder_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        RowVersion_IssueWriteOrder_Body(Observer);
        Observer.Verify();
    end;
}
