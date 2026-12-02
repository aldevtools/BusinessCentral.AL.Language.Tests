// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-clearall-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); self-contained objects 88010, 88013 to 88016
// Probe: written against BC 27.5, 28.5 and 29.0 (al-runner issue 6924), observed first, then asserted.
// Shape: Microsoft's "Change Global Dimensions" (a TableNo codeunit) holds "Change Global Dim. Log Mgt." (a manual
//   subscriber whose state is one temporary buffer) as a global; ResetState calls ClearAll. Here "CTR Change Dims" holds
//   "CTR Log Mgt" (a temporary "CTR Entry" buffer with a filter, a temporary "CTR Auto Line" and a Tag). The real table holds
//   3 rows; FillBuffer copies them into the buffer (TempEntry := Entry; TempEntry.Insert()) and filters Mode = 0 (2 rows).
//   State text: rows (Count of the buffer as it is), filt (GetFilters), tag, cnt (an Integer of the owner).
// Already pinned in ClearAllTempStoreOwners.al and ClearAllTempStoreOwnerTests.al (merged): ClearAll in the owner keeps the
//   store's temporary rows and resets filters, marks, key, order, buffer and the other globals, in OnRun (static and variable
//   Run), in a procedure, in a TryFunction, bound and unbound. This file adds only the cells below.
// Facts (same on 27.5, 28.5 and 29.0):
//   - A new variable of the store codeunit reads an empty buffer while the owner's store keeps its rows.
//   - ResetStateAsMicrosoft (ClearAll, then the store's ClearBuffer) leaves the buffer empty (rows=0).
//   - A TryFunction that raises an error after its ClearAll returns false, and the reset stays (rows=3, filter, tag and cnt
//     at their defaults).
//   - SystemId of a temporary row depends on how the row was made. A row made by Init and Insert has a null SystemId, and
//     it stays null after ClearAll. A row copied from a stored record (TempEntry := Entry; TempEntry.Insert()) keeps the
//     stored row's SystemId (not null), also for a row outside the buffer's filter, after ClearAll, and after a second fill.
//     GetBySystemId on the temporary table finds the row by that id, before and after ClearAll; after ClearAll plus
//     ClearBuffer it finds nothing. ClearAll resets the record buffer, so its SystemId is null after it.
//   - AutoIncrement does not number rows of a temporary table. An insert with Entry No. 0 keeps 0, also when row 5 exists,
//     also after ClearAll and on kept rows 1 and 2; a second insert with 0 fails (Insert() returns false, Insert raises
//     "already exists"), before and after the ClearAll. An AutoIncrement field that is not the primary key keeps the value
//     the code gives it (0 stays 0, 7 stays 7), before and after ClearAll.
// Not measured: the store shared with another variable (other files of this folder), owners other than a TableNo codeunit,
//   a SingleInstance store, ClearAll in the store's own OnRun, AutoIncrement on a stored (not temporary) table.
// BC versions: 27, 28, 29

table 88010 "CTR Entry"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { AutoIncrement = true; }
        field(2; Txt; Text[30]) { }
        field(3; Mode; Integer) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
        key(ByTxt; Txt) { }
    }
}

// AutoIncrement on a field that is not the primary key.
table 88016 "CTR Auto Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Line No."; Integer) { }
        field(2; Seq; Integer) { AutoIncrement = true; }
    }

    keys
    {
        key(PK; "Line No.") { Clustered = true; }
    }
}

// The shape of "Change Global Dim. Log Mgt.": a manual subscriber whose state is a temporary buffer (plus a Tag here).
codeunit 88013 "CTR Log Mgt"
{
    EventSubscriberInstance = Manual;

    var
        TempEntry: Record "CTR Entry" temporary;
        TempLine: Record "CTR Auto Line" temporary;
        Tag: Text;

    procedure FillBuffer(): Boolean
    var
        Entry: Record "CTR Entry";
    begin
        ClearBuffer();
        if Entry.IsEmpty() then
            exit(false);
        Entry.FindSet();
        repeat
            TempEntry := Entry;
            TempEntry.Insert();
        until Entry.Next() = 0;
        TempEntry.SetRange(Mode, 0);
        exit(true);
    end;

    procedure ClearBuffer()
    begin
        TempEntry.Reset();
        TempEntry.DeleteAll();
    end;

    procedure SetTag(T: Text)
    begin
        Tag := T;
    end;

    procedure State(): Text
    begin
        exit('rows=' + Format(TempEntry.Count()) + ' filt=' + TempEntry.GetFilters() + ' tag=' + Tag);
    end;

    procedure AddAuto(T: Text): Integer
    begin
        TempEntry.Init();
        TempEntry."Entry No." := 0;
        TempEntry.Txt := CopyStr(T, 1, 30);
        TempEntry.Insert();
        exit(TempEntry."Entry No.");
    end;

    // Insert with Entry No. 0 through the return value: no error when the row exists.
    procedure TryAddAuto(T: Text): Text
    var
        Ok: Boolean;
    begin
        TempEntry.Init();
        TempEntry."Entry No." := 0;
        TempEntry.Txt := CopyStr(T, 1, 30);
        Ok := TempEntry.Insert();
        exit(Format(Ok) + '/' + Format(TempEntry."Entry No."));
    end;

    procedure AddExplicit(No: Integer; T: Text)
    begin
        TempEntry.Init();
        TempEntry."Entry No." := No;
        TempEntry.Txt := CopyStr(T, 1, 30);
        TempEntry.Insert();
    end;

    procedure Keys(): Text
    var
        Copy: Record "CTR Entry" temporary;
        T: Text;
    begin
        Copy.Copy(TempEntry, true);
        Copy.Reset();
        if Copy.FindSet() then
            repeat
                T += Format(Copy."Entry No.") + Copy.Txt + ',';
            until Copy.Next() = 0;
        exit(T);
    end;

    procedure AddLine(LineNo: Integer; SeqValue: Integer): Text
    begin
        TempLine.Init();
        TempLine."Line No." := LineNo;
        TempLine.Seq := SeqValue;
        TempLine.Insert();
        exit(Format(TempLine.Seq));
    end;

    procedure Lines(): Text
    var
        Copy: Record "CTR Auto Line" temporary;
        T: Text;
    begin
        Copy.Copy(TempLine, true);
        Copy.Reset();
        if Copy.FindSet() then
            repeat
                T += Format(Copy."Line No.") + ':' + Format(Copy.Seq) + ',';
            until Copy.Next() = 0;
        exit(T);
    end;

    procedure ClearLines()
    begin
        TempLine.Reset();
        TempLine.DeleteAll();
    end;

    procedure SystemIdOfFirst(): Guid
    var
        Copy: Record "CTR Entry" temporary;
    begin
        Copy.Copy(TempEntry, true);
        Copy.Reset();
        Copy.FindFirst();
        exit(Copy.SystemId);
    end;

    procedure SystemIdOf(No: Integer): Guid
    var
        Copy: Record "CTR Entry" temporary;
    begin
        Copy.Copy(TempEntry, true);
        Copy.Reset();
        Copy.Get(No);
        exit(Copy.SystemId);
    end;

    procedure BufferSystemId(): Guid
    begin
        exit(TempEntry.SystemId);
    end;

    procedure GetBySystemId(Id: Guid): Text
    var
        Copy: Record "CTR Entry" temporary;
    begin
        Copy.Copy(TempEntry, true);
        Copy.Reset();
        if Copy.GetBySystemId(Id) then
            exit('found ' + Copy.Txt);
        exit('not found');
    end;
}

// The shape of "Change Global Dimensions": TableNo, the log manager a global, ResetState calls ClearAll.
codeunit 88014 "CTR Change Dims"
{
    TableNo = "CTR Entry";

    var
        LogMgt: Codeunit "CTR Log Mgt";
        Cnt: Integer;

    trigger OnRun()
    begin
    end;

    procedure Prepare()
    begin
        LogMgt.FillBuffer();
        LogMgt.SetTag('P');
        Cnt := 7;
    end;

    procedure Refill()
    begin
        LogMgt.FillBuffer();
    end;

    procedure ResetState()
    begin
        ClearAll();
    end;

    procedure ResetStateAsMicrosoft()
    begin
        ClearAll();
        LogMgt.ClearBuffer();
    end;

    procedure State(): Text
    begin
        exit(LogMgt.State() + ' cnt=' + Format(Cnt));
    end;

    procedure PrepareExplicit()
    begin
        LogMgt.ClearBuffer();
        LogMgt.AddExplicit(1, 'B');
        LogMgt.AddExplicit(2, 'A');
        Cnt := 3;
    end;

    procedure PrepareAuto(): Integer
    begin
        LogMgt.ClearBuffer();
        Cnt := 3;
        exit(LogMgt.AddAuto('X'));
    end;

    procedure AddAuto(T: Text): Integer
    begin
        exit(LogMgt.AddAuto(T));
    end;

    procedure TryAddAuto(T: Text): Text
    begin
        exit(LogMgt.TryAddAuto(T));
    end;

    procedure ClearBuffer()
    begin
        LogMgt.ClearBuffer();
    end;

    procedure AddExplicit(No: Integer; T: Text)
    begin
        LogMgt.AddExplicit(No, T);
    end;

    procedure Keys(): Text
    begin
        exit(LogMgt.Keys());
    end;

    procedure AddLine(LineNo: Integer; SeqValue: Integer): Text
    begin
        exit(LogMgt.AddLine(LineNo, SeqValue));
    end;

    procedure Lines(): Text
    begin
        exit(LogMgt.Lines());
    end;

    procedure ClearLines()
    begin
        LogMgt.ClearLines();
    end;

    procedure SystemIdOfFirst(): Guid
    begin
        exit(LogMgt.SystemIdOfFirst());
    end;

    procedure SystemIdOf(No: Integer): Guid
    begin
        exit(LogMgt.SystemIdOf(No));
    end;

    procedure BufferSystemId(): Guid
    begin
        exit(LogMgt.BufferSystemId());
    end;

    procedure GetBySystemId(Id: Guid): Text
    begin
        exit(LogMgt.GetBySystemId(Id));
    end;

    [TryFunction]
    procedure TryResetThenError()
    begin
        ClearAll();
        Error('stop after ClearAll');
    end;
}

codeunit 88015 "CTR ClearAll Temp Tests"
{
    Subtype = Test;

    [Test]
    procedure FreshVariable_And_MicrosoftReset()
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "CTR Change Dims";
        Fresh: Codeunit "CTR Log Mgt";
    begin
        Setup();
        Owner.Prepare();
        Observer.Observe('before', Owner.State());
        Owner.ResetState();
        Observer.Observe('fresh store variable', Fresh.State());
        Owner.Prepare();
        Owner.ResetStateAsMicrosoft();
        Observer.Observe('after microsoft reset', Owner.State());
        Observer.Expect('before', 'rows=2 filt=Mode: 0 tag=P cnt=7');
        Observer.Expect('fresh store variable', 'rows=0 filt= tag=');
        Observer.Expect('after microsoft reset', 'rows=0 filt= tag= cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure TempSystemId_AddExplicit_ClearAll()
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "CTR Change Dims";
        IdBefore: Guid;
        IdAfter: Guid;
    begin
        Setup();
        Owner.PrepareExplicit();
        IdBefore := Owner.SystemIdOfFirst();
        Owner.ResetState();
        IdAfter := Owner.SystemIdOfFirst();
        Observer.Observe('systemid null', Format(IsNullGuid(IdBefore)));
        Observer.Observe('systemid same', Format(IdBefore = IdAfter));
        Observer.Observe('auto no on kept rows', Format(Owner.AddAuto('C')));
        Observer.Observe('keys', Owner.Keys());
        Observer.Expect('systemid null', 'Yes');
        Observer.Expect('systemid same', 'Yes');
        Observer.Expect('auto no on kept rows', '0');
        Observer.Expect('keys', '0C,1B,2A,');
        Observer.Verify();
    end;

    [Test]
    procedure TempSystemId_FillBufferFromStored_ClearAll()
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "CTR Change Dims";
        Entry: Record "CTR Entry";
        Stored1: Guid;
        Stored3: Guid;
        No1: Integer;
        No3: Integer;
        Buf1: Guid;
        Buf3: Guid;
    begin
        Setup();
        Entry.FindFirst();
        No1 := Entry."Entry No.";
        Stored1 := Entry.SystemId;
        Entry.FindLast();
        No3 := Entry."Entry No.";
        Stored3 := Entry.SystemId;
        Observer.Observe('stored id null', Format(IsNullGuid(Stored1)));
        Owner.Prepare();
        Buf1 := Owner.SystemIdOf(No1);
        Buf3 := Owner.SystemIdOf(No3);
        Observer.Observe('buffer row 1 = stored', Format(Buf1 = Stored1));
        Observer.Observe('buffer row 1 null', Format(IsNullGuid(Buf1)));
        Observer.Observe('buffer row 3 (filtered out) = stored', Format(Buf3 = Stored3));
        Observer.Observe('record buffer = last stored', Format(Owner.BufferSystemId() = Stored3));
        Observer.Observe('GetBySystemId stored id', Owner.GetBySystemId(Stored1));
        Owner.ResetState();
        Observer.Observe('after ClearAll row 1 = stored', Format(Owner.SystemIdOf(No1) = Stored1));
        Observer.Observe('after ClearAll row 3 = stored', Format(Owner.SystemIdOf(No3) = Stored3));
        Observer.Observe('after ClearAll record buffer null', Format(IsNullGuid(Owner.BufferSystemId())));
        Observer.Observe('after ClearAll GetBySystemId', Owner.GetBySystemId(Stored3));
        Owner.Refill();
        Observer.Observe('refill row 1 = stored', Format(Owner.SystemIdOf(No1) = Stored1));
        Observer.Observe('state after refill', Owner.State());
        Owner.ResetStateAsMicrosoft();
        Observer.Observe('after microsoft reset GetBySystemId', Owner.GetBySystemId(Stored1));
        Observer.Expect('stored id null', 'No');
        Observer.Expect('buffer row 1 = stored', 'Yes');
        Observer.Expect('buffer row 1 null', 'No');
        Observer.Expect('buffer row 3 (filtered out) = stored', 'Yes');
        Observer.Expect('record buffer = last stored', 'Yes');
        Observer.Expect('GetBySystemId stored id', 'found R1');
        Observer.Expect('after ClearAll row 1 = stored', 'Yes');
        Observer.Expect('after ClearAll row 3 = stored', 'Yes');
        Observer.Expect('after ClearAll record buffer null', 'Yes');
        Observer.Expect('after ClearAll GetBySystemId', 'found R3');
        Observer.Expect('refill row 1 = stored', 'Yes');
        Observer.Expect('state after refill', 'rows=2 filt=Mode: 0 tag= cnt=0');
        Observer.Expect('after microsoft reset GetBySystemId', 'not found');
        Observer.Verify();
    end;

    [Test]
    procedure TempAutoIncrement_ClearAll()
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "CTR Change Dims";
    begin
        Setup();
        Observer.Observe('first auto no', Format(Owner.PrepareAuto()));
        asserterror Owner.AddAuto('Y');
        Observer.ObserveError('second insert before');
        Owner.ResetState();
        Observer.Observe('after', Owner.State());
        asserterror Owner.AddAuto('Z');
        Observer.ObserveError('insert after');
        Observer.Observe('after insert', Owner.State());
        Observer.Expect('first auto no', '0');
        Observer.Expect('second insert before|text', 'The record in table CTR Entry already exists. Identification fields and values: Entry No.=''0''');
        Observer.Expect('second insert before|code', 'DB:RecordExists');
        Observer.Expect('after', 'rows=1 filt= tag= cnt=0');
        Observer.Expect('insert after|text', 'The record in table CTR Entry already exists. Identification fields and values: Entry No.=''0''');
        Observer.Expect('insert after|code', 'DB:RecordExists');
        Observer.Expect('after insert', 'rows=1 filt= tag= cnt=0');
        Observer.Verify();
    end;

    [Test]
    procedure TempAutoIncrement_ExplicitThenZero_ClearAll()
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "CTR Change Dims";
    begin
        Setup();
        Owner.ClearBuffer();
        Owner.AddExplicit(5, 'A');
        Observer.Observe('zero after 5', Owner.TryAddAuto('B'));
        Observer.Observe('second zero', Owner.TryAddAuto('C'));
        Observer.Observe('keys', Owner.Keys());
        Owner.ResetState();
        Observer.Observe('zero after ClearAll', Owner.TryAddAuto('D'));
        Owner.ClearBuffer();
        Observer.Observe('zero on emptied', Owner.TryAddAuto('E'));
        Observer.Observe('keys after', Owner.Keys());
        Observer.Expect('zero after 5', 'Yes/0');
        Observer.Expect('second zero', 'No/0');
        Observer.Expect('keys', '0B,5A,');
        Observer.Expect('zero after ClearAll', 'No/0');
        Observer.Expect('zero on emptied', 'Yes/0');
        Observer.Expect('keys after', '0E,');
        Observer.Verify();
    end;

    [Test]
    procedure TempAutoIncrement_NotPrimaryKey_ClearAll()
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "CTR Change Dims";
    begin
        Setup();
        Owner.ClearLines();
        Observer.Observe('line 1 seq 0', Owner.AddLine(1, 0));
        Observer.Observe('line 2 seq 0', Owner.AddLine(2, 0));
        Observer.Observe('line 3 seq 7', Owner.AddLine(3, 7));
        Observer.Observe('line 4 seq 0', Owner.AddLine(4, 0));
        Observer.Observe('lines', Owner.Lines());
        Owner.ResetState();
        Observer.Observe('line 5 seq 0 after ClearAll', Owner.AddLine(5, 0));
        Observer.Observe('lines after', Owner.Lines());
        Observer.Expect('line 1 seq 0', '0');
        Observer.Expect('line 2 seq 0', '0');
        Observer.Expect('line 3 seq 7', '7');
        Observer.Expect('line 4 seq 0', '0');
        Observer.Expect('lines', '1:0,2:0,3:7,4:0,');
        Observer.Expect('line 5 seq 0 after ClearAll', '0');
        Observer.Expect('lines after', '1:0,2:0,3:7,4:0,5:0,');
        Observer.Verify();
    end;

    [Test]
    procedure TryFunction_ClearAllThenError()
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "CTR Change Dims";
    begin
        Setup();
        Owner.Prepare();
        Observer.Observe('ok', Format(Owner.TryResetThenError()));
        Observer.Observe('error', GetLastErrorText());
        ClearLastError();
        Observer.Observe('after', Owner.State());
        Observer.Expect('ok', 'No');
        Observer.Expect('error', 'stop after ClearAll');
        Observer.Expect('after', 'rows=3 filt= tag= cnt=0');
        Observer.Verify();
    end;

    local procedure Setup()
    var
        Entry: Record "CTR Entry";
    begin
        Entry.DeleteAll();
        Entry.Init();
        Entry."Entry No." := 0;
        Entry.Txt := 'R1';
        Entry.Insert();
        Entry.Init();
        Entry."Entry No." := 0;
        Entry.Txt := 'R2';
        Entry.Insert();
        Entry.Init();
        Entry."Entry No." := 0;
        Entry.Txt := 'R3';
        Entry.Mode := 9;
        Entry.Insert();
    end;

    // ── Global State Functions ─────────────────────────────────────────────────

    [Test]
    procedure System_ClearAll_DoesNotThrow()
    begin
        Initialize();
        ClearAll();
        Assert.IsTrue(true, 'ClearAll() must not throw');
    end;

    // ── Cleanup ─────────────────────────────────────────────────────────────────

    local procedure Initialize()
    begin
        Cleanup.Initialize();
        ClearLastError();
    end;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;
}
