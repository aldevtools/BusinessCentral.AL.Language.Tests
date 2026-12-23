// Probe: whose rows a CRM record sees when it was opened under one registration and is then moved or used while another is the default (AL
//   Runner issue 10886)
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/database/database-registertableconnection-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); shared table "ALT CRM Entity" (60291); helper codeunits 59334 and 59336; test codeunit 59333
// Setup of the tests before Record_FindLast_NoConnection_Runs: connection A ('LTCMO', '@@test@@') registered and default, Bound opened
//   under it and one row 'a' inserted; then connection B ('LTCMOB', the same string) registered and default, with rows 'b1' and 'b2'
//   inserted through another record. So a Count of 1 is A's rows and 2 is B's. Each cell runs with A still registered (_AReg) and with A
//   unregistered before the measured statement (_AGone).
// Readings: whether the cell raised, the error code and text; value is the Count of the receiver; for the writes, the count and names of
//   A's rows (read through a second record opened under A) and of B's. 'after' is read from the receiver after a run, or - when the
//   statement raised.
// Known from CrmRecordMoveOrder.al (G5 to G12): an open record keeps the rows of the registration it was opened under.
// MEASURED by an earlier run of this pull request, the same on BC 27.5, 28.5 and 29.0: every reading here except the one named below. A
//   record belongs to the registration that is the default when it is first used. No move passes the source's registration on: a record,
//   Variant, RecordRef, parameter or result not yet opened counts B's rows, also when A is unregistered. The source keeps A after an
//   assignment, as a record does after Clear, Reset, Init and an assignment from a record of B. Writes go to the record's own rows. With no
//   connection registered at all, an open record still runs IsEmpty, Count, Find('-'), FindFirst, FindLast, FindSet and Next, Get, Insert,
//   Delete and DeleteAll; Validate, Modify and Rename raise (C7, C17, G10 and G11 of CrmRecordMoveOrder.al). While B is the default, a key
//   of B is not found. A record opened under A keeps A when a record of B moves into it (SetTable, Copy, TransferFields, RecordRef.Copy),
//   as does a named record result opened under A, though a fresh record assigned from it counts B's rows. Codeunit.Run with the record
//   counts A's rows in the callee and the caller, and SetTable of a record of B into a Variant that holds a RecordRef of A leaves that
//   RecordRef on A. An error, a platform error (a failed Get, a second Insert of the row, a failed TestField), a failing Codeunit.Run and a
//   failing TryFunction keep the written rows.
// PREDICTED, not measured yet: the 'after' reading of the three RecordRef_SetTable_ToVariantOfRefA tests (the first RecordRef takes the B
//   record's Name).
// BC versions: 27, 28, 29 by CI

// local object: a codeunit that inserts a CRM row and fails, for Codeunit.Run.
codeunit 59334 "REC CrmRows Insert Fail"
{
    trigger OnRun()
    var
        Row: Record "ALT CRM Entity";
    begin
        Row.Name := 'h';
        Row.Insert();
        Error('x');
    end;
}

// local object: a codeunit with the CRM table as TableNo, for Codeunit.Run with a record.
codeunit 59336 "REC CrmRows Count Run"
{
    TableNo = "ALT CRM Entity";

    trigger OnRun()
    begin
        if Rec.Amount = 1 then
            Error(Format(Rec.Count()));
        Rec.Name := Format(Rec.Count());
    end;
}

codeunit 59333 "REC CrmRows Move Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Record_Assign_VariantToFresh_AReg_Runs()
    // CLAIM: A record opened under A, B then the default: Variant := Bound, a fresh record := the Variant. Count of the receiver is 2.
    //   Connection A still registered. The receiver's Name is then read.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        Fresh: Record "ALT CRM Entity";
        Value: Variant;
        Held: Text;
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        Bound.Name := 'a';
        Bound.Insert();
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        asserterror begin
            Value := Bound;
            Fresh := Value;
            Held := Format(Fresh.Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := Fresh.Name;
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        Observer.Expect('after', 'raised=No; code=; text=; value=a');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Assign_VariantToFresh_AGone_Runs()
    // CLAIM: A record opened under A, B then the default: Variant := Bound, a fresh record := the Variant. Count of the receiver is 2.
    //   Connection A unregistered before the measured statement. The receiver's Name is then read.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        Fresh: Record "ALT CRM Entity";
        Value: Variant;
        Held: Text;
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        Bound.Name := 'a';
        Bound.Insert();
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        Disconnect();
        asserterror begin
            Value := Bound;
            Fresh := Value;
            Held := Format(Fresh.Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := Fresh.Name;
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        Observer.Expect('after', 'raised=No; code=; text=; value=a');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_GetTable_FromBound_AReg_Runs()
    // CLAIM: A record opened under A, B then the default: RecordRef.GetTable of it. Count of the receiver is 2. Connection A still
    //   registered. The receiver's Name is then read.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        Bound.Name := 'a';
        Bound.Insert();
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        asserterror begin
            Ref.GetTable(Bound);
            Held := Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := Format(Ref.Field(2).Value);
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        Observer.Expect('after', 'raised=No; code=; text=; value=a');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_GetTable_FromBound_AGone_Runs()
    // CLAIM: A record opened under A, B then the default: RecordRef.GetTable of it. Count of the receiver is 2. Connection A unregistered
    //   before the measured statement. The receiver's Name is then read.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        Bound.Name := 'a';
        Bound.Insert();
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        Disconnect();
        asserterror begin
            Ref.GetTable(Bound);
            Held := Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := Format(Ref.Field(2).Value);
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        Observer.Expect('after', 'raised=No; code=; text=; value=a');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_SetTable_ToFresh_AReg_Runs()
    // CLAIM: A record opened under A, B then the default: GetTable, then SetTable into a fresh record. Count of the receiver is 2.
    //   Connection A still registered. The receiver's Name is then read.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        Ref: RecordRef;
        Fresh: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        Bound.Name := 'a';
        Bound.Insert();
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        asserterror begin
            Ref.GetTable(Bound);
            Ref.SetTable(Fresh);
            Held := Format(Fresh.Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := Fresh.Name;
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        Observer.Expect('after', 'raised=No; code=; text=; value=a');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_SetTable_ToFresh_AGone_Runs()
    // CLAIM: A record opened under A, B then the default: GetTable, then SetTable into a fresh record. Count of the receiver is 2.
    //   Connection A unregistered before the measured statement. The receiver's Name is then read.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        Ref: RecordRef;
        Fresh: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        Bound.Name := 'a';
        Bound.Insert();
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        Disconnect();
        asserterror begin
            Ref.GetTable(Bound);
            Ref.SetTable(Fresh);
            Held := Format(Fresh.Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := Fresh.Name;
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        Observer.Expect('after', 'raised=No; code=; text=; value=a');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_SetTable_ToBoundB_AReg_Runs()
    // CLAIM: A record opened under A, B then the default: GetTable, then SetTable into a record opened under B. Count of the receiver is 2.
    //   Connection A still registered. The receiver's Name is then read. B is still the default, so this shows only that A is not passed
    //   on.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        Ref: RecordRef;
        BoundB: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        Bound.Name := 'a';
        Bound.Insert();
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        asserterror begin
            BoundB.Name := 'x';
            Ref.GetTable(Bound);
            Ref.SetTable(BoundB);
            Held := Format(BoundB.Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := BoundB.Name;
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        Observer.Expect('after', 'raised=No; code=; text=; value=a');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_SetTable_ToBoundB_AGone_Runs()
    // CLAIM: A record opened under A, B then the default: GetTable, then SetTable into a record opened under B. Count of the receiver is 2.
    //   Connection A unregistered before the measured statement. The receiver's Name is then read. B is still the default, so this shows
    //   only that A is not passed on.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        Ref: RecordRef;
        BoundB: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        Bound.Name := 'a';
        Bound.Insert();
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        Disconnect();
        asserterror begin
            BoundB.Name := 'x';
            Ref.GetTable(Bound);
            Ref.SetTable(BoundB);
            Held := Format(BoundB.Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := BoundB.Name;
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        Observer.Expect('after', 'raised=No; code=; text=; value=a');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_PassByValue_Bound_AReg_Runs()
    // CLAIM: A record opened under A, B then the default: it is passed to a by-value record parameter. Count of the receiver is 2.
    //   Connection A still registered. The receiver's Name is then read.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        Held: Text;
        SeenName: Text;
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        Bound.Name := 'a';
        Bound.Insert();
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        asserterror begin
            Held := CountInCallee(Bound, SeenName);
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := SeenName;
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        Observer.Expect('after', 'raised=No; code=; text=; value=a');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_PassByValue_Bound_AGone_Runs()
    // CLAIM: A record opened under A, B then the default: it is passed to a by-value record parameter. Count of the receiver is 2.
    //   Connection A unregistered before the measured statement. The receiver's Name is then read.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        Held: Text;
        SeenName: Text;
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        Bound.Name := 'a';
        Bound.Insert();
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        Disconnect();
        asserterror begin
            Held := CountInCallee(Bound, SeenName);
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := SeenName;
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        Observer.Expect('after', 'raised=No; code=; text=; value=a');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Exit_Bound_AReg_Runs()
    // CLAIM: A record opened under A, B then the default: a function returns it with exit. Count of the receiver is 2. Connection A still
    //   registered. The receiver's Name is then read. Here it is the Name of a second such result.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        Bound.Name := 'a';
        Bound.Insert();
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        asserterror begin
            Held := Format(ResultOf(Bound).Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := ResultOf(Bound).Name;
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        Observer.Expect('after', 'raised=No; code=; text=; value=a');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Exit_Bound_AGone_Runs()
    // CLAIM: A record opened under A, B then the default: a function returns it with exit. Count of the receiver is 2. Connection A
    //   unregistered before the measured statement. The receiver's Name is then read. Here it is the Name of a second such result.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        Bound.Name := 'a';
        Bound.Insert();
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        Disconnect();
        asserterror begin
            Held := Format(ResultOf(Bound).Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := ResultOf(Bound).Name;
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        Observer.Expect('after', 'raised=No; code=; text=; value=a');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Assign_ToFresh_AReg_Runs()
    // CLAIM: A record opened under A, B then the default: a fresh record := it. Count of the receiver is 2. Connection A still registered.
    //   The receiver's Name is then read.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        Fresh: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        Bound.Name := 'a';
        Bound.Insert();
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        asserterror begin
            Fresh := Bound;
            Held := Format(Fresh.Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := Fresh.Name;
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        Observer.Expect('after', 'raised=No; code=; text=; value=a');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Assign_ToFresh_AGone_Runs()
    // CLAIM: A record opened under A, B then the default: a fresh record := it. Count of the receiver is 2. Connection A unregistered
    //   before the measured statement. The receiver's Name is then read.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        Fresh: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        Bound.Name := 'a';
        Bound.Insert();
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        Disconnect();
        asserterror begin
            Fresh := Bound;
            Held := Format(Fresh.Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := Fresh.Name;
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        Observer.Expect('after', 'raised=No; code=; text=; value=a');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Assign_ToBoundB_AReg_Runs()
    // CLAIM: A record opened under A, B then the default: a record opened under B := it. Count of the receiver is 2. Connection A still
    //   registered. The receiver's Name is then read. B is still the default, so this shows only that A is not passed on.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        BoundB: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        Bound.Name := 'a';
        Bound.Insert();
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        asserterror begin
            BoundB.Name := 'x';
            BoundB := Bound;
            Held := Format(BoundB.Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := BoundB.Name;
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        Observer.Expect('after', 'raised=No; code=; text=; value=a');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Assign_ToBoundB_AGone_Runs()
    // CLAIM: A record opened under A, B then the default: a record opened under B := it. Count of the receiver is 2. Connection A
    //   unregistered before the measured statement. The receiver's Name is then read. B is still the default, so this shows only that A is
    //   not passed on.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        BoundB: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        Bound.Name := 'a';
        Bound.Insert();
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        Disconnect();
        asserterror begin
            BoundB.Name := 'x';
            BoundB := Bound;
            Held := Format(BoundB.Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := BoundB.Name;
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        Observer.Expect('after', 'raised=No; code=; text=; value=a');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Copy_ToFresh_AReg_Runs()
    // CLAIM: A record opened under A, B then the default: Copy into a fresh record. Count of the receiver is 2. Connection A still
    //   registered. The receiver's Name is then read.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        Fresh: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        Bound.Name := 'a';
        Bound.Insert();
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        asserterror begin
            Fresh.Copy(Bound);
            Held := Format(Fresh.Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := Fresh.Name;
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        Observer.Expect('after', 'raised=No; code=; text=; value=a');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Copy_ToFresh_AGone_Runs()
    // CLAIM: A record opened under A, B then the default: Copy into a fresh record. Count of the receiver is 2. Connection A unregistered
    //   before the measured statement. The receiver's Name is then read.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        Fresh: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        Bound.Name := 'a';
        Bound.Insert();
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        Disconnect();
        asserterror begin
            Fresh.Copy(Bound);
            Held := Format(Fresh.Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := Fresh.Name;
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        Observer.Expect('after', 'raised=No; code=; text=; value=a');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Copy_ToBoundB_AReg_Runs()
    // CLAIM: A record opened under A, B then the default: Copy into a record opened under B. Count of the receiver is 2. Connection A still
    //   registered. The receiver's Name is then read. B is still the default, so this shows only that A is not passed on.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        BoundB: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        Bound.Name := 'a';
        Bound.Insert();
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        asserterror begin
            BoundB.Name := 'x';
            BoundB.Copy(Bound);
            Held := Format(BoundB.Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := BoundB.Name;
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        Observer.Expect('after', 'raised=No; code=; text=; value=a');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Copy_ToBoundB_AGone_Runs()
    // CLAIM: A record opened under A, B then the default: Copy into a record opened under B. Count of the receiver is 2. Connection A
    //   unregistered before the measured statement. The receiver's Name is then read. B is still the default, so this shows only that A is
    //   not passed on.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        BoundB: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        Bound.Name := 'a';
        Bound.Insert();
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        Disconnect();
        asserterror begin
            BoundB.Name := 'x';
            BoundB.Copy(Bound);
            Held := Format(BoundB.Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := BoundB.Name;
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        Observer.Expect('after', 'raised=No; code=; text=; value=a');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_TransferFields_ToBoundB_AReg_Runs()
    // CLAIM: A record opened under A, B then the default: TransferFields into a record opened under B. Count of the receiver is 2.
    //   Connection A still registered. The receiver's Name is then read. B is still the default, so this shows only that A is not passed
    //   on.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        BoundB: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        Bound.Name := 'a';
        Bound.Insert();
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        asserterror begin
            BoundB.Name := 'x';
            BoundB.TransferFields(Bound);
            Held := Format(BoundB.Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := BoundB.Name;
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        Observer.Expect('after', 'raised=No; code=; text=; value=a');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_TransferFields_ToBoundB_AGone_Runs()
    // CLAIM: A record opened under A, B then the default: TransferFields into a record opened under B. Count of the receiver is 2.
    //   Connection A unregistered before the measured statement. The receiver's Name is then read. B is still the default, so this shows
    //   only that A is not passed on.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        BoundB: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        Bound.Name := 'a';
        Bound.Insert();
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        Disconnect();
        asserterror begin
            BoundB.Name := 'x';
            BoundB.TransferFields(Bound);
            Held := Format(BoundB.Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := BoundB.Name;
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        Observer.Expect('after', 'raised=No; code=; text=; value=a');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Duplicate_OfBound_AReg_Runs()
    // CLAIM: A record opened under A, B then the default: GetTable, then Duplicate of the RecordRef. Count of the receiver is 2. Connection
    //   A still registered. The receiver's Name is then read.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        Ref: RecordRef;
        Copied: RecordRef;
        Held: Text;
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        Bound.Name := 'a';
        Bound.Insert();
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        asserterror begin
            Ref.GetTable(Bound);
            Copied := Ref.Duplicate();
            Held := Format(Copied.Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := Format(Copied.Field(2).Value);
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        Observer.Expect('after', 'raised=No; code=; text=; value=a');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Duplicate_OfBound_AGone_Runs()
    // CLAIM: A record opened under A, B then the default: GetTable, then Duplicate of the RecordRef. Count of the receiver is 2. Connection
    //   A unregistered before the measured statement. The receiver's Name is then read.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        Ref: RecordRef;
        Copied: RecordRef;
        Held: Text;
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        Bound.Name := 'a';
        Bound.Insert();
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        Disconnect();
        asserterror begin
            Ref.GetTable(Bound);
            Copied := Ref.Duplicate();
            Held := Format(Copied.Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := Format(Copied.Field(2).Value);
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        Observer.Expect('after', 'raised=No; code=; text=; value=a');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_ToBoundB_AReg_Runs()
    // CLAIM: A record opened under A, B then the default: RecordRef.Copy into a RecordRef that holds a record opened under B. Count of the
    //   receiver is 2. Connection A still registered. The receiver's Name is then read. B is still the default, so this shows only that A
    //   is not passed on.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        BoundB: Record "ALT CRM Entity";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        Bound.Name := 'a';
        Bound.Insert();
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        asserterror begin
            BoundB.Name := 'x';
            Ref.GetTable(BoundB);
            Ref.Copy(Bound);
            Held := Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := Format(Ref.Field(2).Value);
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        Observer.Expect('after', 'raised=No; code=; text=; value=a');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_ToBoundB_AGone_Runs()
    // CLAIM: A record opened under A, B then the default: RecordRef.Copy into a RecordRef that holds a record opened under B. Count of the
    //   receiver is 2. Connection A unregistered before the measured statement. The receiver's Name is then read. B is still the default,
    //   so this shows only that A is not passed on.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        BoundB: Record "ALT CRM Entity";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        Bound.Name := 'a';
        Bound.Insert();
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        Disconnect();
        asserterror begin
            BoundB.Name := 'x';
            Ref.GetTable(BoundB);
            Ref.Copy(Bound);
            Held := Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := Format(Ref.Field(2).Value);
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        Observer.Expect('after', 'raised=No; code=; text=; value=a');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Assign_SourceAfterwards_AReg_Runs()
    // CLAIM: A record opened under A, B then the default: a record opened under B := it. Count of the source is 1. Connection A still
    //   registered.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        BoundB: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        Bound.Name := 'a';
        Bound.Insert();
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        asserterror begin
            BoundB.Name := 'x';
            BoundB := Bound;
            Held := Format(Bound.Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Assign_SourceAfterwards_AGone_Runs()
    // CLAIM: A record opened under A, B then the default: a record opened under B := it. Count of the source is 1. Connection A
    //   unregistered before the measured statement.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        BoundB: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        Bound.Name := 'a';
        Bound.Insert();
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        Disconnect();
        asserterror begin
            BoundB.Name := 'x';
            BoundB := Bound;
            Held := Format(Bound.Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Clear_BoundA_AReg_Runs()
    // CLAIM: A record opened under A, B then the default: Clear of it. Its Count is 1. Connection A still registered. The receiver's Name
    //   is then read.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        Bound.Name := 'a';
        Bound.Insert();
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        asserterror begin
            Clear(Bound);
            Held := Format(Bound.Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := Bound.Name;
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=; value=1');
        Observer.Expect('after', 'raised=No; code=; text=; value=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Clear_BoundA_AGone_Runs()
    // CLAIM: A record opened under A, B then the default: Clear of it. Its Count is 1. Connection A unregistered before the measured
    //   statement. The receiver's Name is then read.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        Bound.Name := 'a';
        Bound.Insert();
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        Disconnect();
        asserterror begin
            Clear(Bound);
            Held := Format(Bound.Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := Bound.Name;
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=; value=1');
        Observer.Expect('after', 'raised=No; code=; text=; value=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Init_BoundAAfterReset_AReg_Runs()
    // CLAIM: A record opened under A, B then the default: Reset, then Init of it. Its Count is 1. Connection A still registered. The
    //   receiver's Name is then read.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        Bound.Name := 'a';
        Bound.Insert();
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        asserterror begin
            Bound.Reset();
            Bound.Init();
            Held := Format(Bound.Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := Bound.Name;
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=; value=1');
        Observer.Expect('after', 'raised=No; code=; text=; value=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Init_BoundAAfterReset_AGone_Runs()
    // CLAIM: A record opened under A, B then the default: Reset, then Init of it. Its Count is 1. Connection A unregistered before the
    //   measured statement. The receiver's Name is then read.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        Bound.Name := 'a';
        Bound.Insert();
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        Disconnect();
        asserterror begin
            Bound.Reset();
            Bound.Init();
            Held := Format(Bound.Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := Bound.Name;
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=; value=1');
        Observer.Expect('after', 'raised=No; code=; text=; value=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Assign_FromBoundB_AReg_Runs()
    // CLAIM: A record opened under A, B then the default: it := a record opened under B. Its Count is 1. Connection A still registered. The
    //   receiver's Name is then read.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        BoundB: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        Bound.Name := 'a';
        Bound.Insert();
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        asserterror begin
            BoundB.Name := 'x';
            Bound := BoundB;
            Held := Format(Bound.Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := Bound.Name;
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=; value=1');
        Observer.Expect('after', 'raised=No; code=; text=; value=x');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Assign_FromBoundB_AGone_Runs()
    // CLAIM: A record opened under A, B then the default: it := a record opened under B. Its Count is 1. Connection A unregistered before
    //   the measured statement. The receiver's Name is then read.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        BoundB: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        Bound.Name := 'a';
        Bound.Insert();
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        Disconnect();
        asserterror begin
            BoundB.Name := 'x';
            Bound := BoundB;
            Held := Format(Bound.Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := Bound.Name;
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=; value=1');
        Observer.Expect('after', 'raised=No; code=; text=; value=x');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Modify_BoundA_AReg_Runs()
    // CLAIM: A record opened under A, B then the default: FindFirst, another Name, Modify through it. The write goes to A's rows; B keeps
    //   its two. Connection A still registered.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        KeeperA: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        Bound.Name := 'a';
        Bound.Insert();
        if KeeperA.IsEmpty() then;
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        asserterror begin
            Bound.FindFirst();
            Bound.Name := 'changed';
            Bound.Modify();
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; A: ' + Rows(KeeperA);
        Reading += '; B: ' + Rows(RowB);
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; A: count=1 names=changed; B: count=2 names=b1,b2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Modify_BoundA_AGone_Runs()
    // CLAIM: A record opened under A, B then the default: FindFirst, another Name, Modify through it. The write goes to A's rows; B keeps
    //   its two. Connection A unregistered before the measured statement.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        KeeperA: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        Bound.Name := 'a';
        Bound.Insert();
        if KeeperA.IsEmpty() then;
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        Disconnect();
        asserterror begin
            Bound.FindFirst();
            Bound.Name := 'changed';
            Bound.Modify();
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; A: ' + Rows(KeeperA);
        Reading += '; B: ' + Rows(RowB);
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; A: count=1 names=changed; B: count=2 names=b1,b2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Rename_BoundA_AReg_Runs()
    // CLAIM: A record opened under A, B then the default: Rename of it to a new Guid. The write goes to A's rows; B keeps its two.
    //   Connection A still registered.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        KeeperA: Record "ALT CRM Entity";
        OldId: Guid;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        Bound.Name := 'a';
        Bound.Insert();
        if KeeperA.IsEmpty() then;
        OldId := Bound.EntityId;
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        asserterror begin
            Bound.Rename(CreateGuid());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; A: ' + Rows(KeeperA);
        Reading += '; B: ' + Rows(RowB);
        Reading += '; oldkey=' + Format(KeeperA.Get(OldId));
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; A: count=1 names=a; B: count=2 names=b1,b2; oldkey=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Rename_BoundA_AGone_Runs()
    // CLAIM: A record opened under A, B then the default: Rename of it to a new Guid. The write goes to A's rows; B keeps its two.
    //   Connection A unregistered before the measured statement.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        KeeperA: Record "ALT CRM Entity";
        OldId: Guid;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        Bound.Name := 'a';
        Bound.Insert();
        if KeeperA.IsEmpty() then;
        OldId := Bound.EntityId;
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        Disconnect();
        asserterror begin
            Bound.Rename(CreateGuid());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; A: ' + Rows(KeeperA);
        Reading += '; B: ' + Rows(RowB);
        Reading += '; oldkey=' + Format(KeeperA.Get(OldId));
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; A: count=1 names=a; B: count=2 names=b1,b2; oldkey=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Validate_BoundA_AReg_Runs()
    // CLAIM: A record opened under A, B then the default: Validate of Name through it: neither A's nor B's rows change. Connection A still
    //   registered. The receiver's Name is then read.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        KeeperA: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        Bound.Name := 'a';
        Bound.Insert();
        if KeeperA.IsEmpty() then;
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        asserterror begin
            Bound.Validate(Name, 'validated');
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; A: ' + Rows(KeeperA);
        Reading += '; B: ' + Rows(RowB);
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := Bound.Name;
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=; A: count=1 names=a; B: count=2 names=b1,b2');
        Observer.Expect('after', 'raised=No; code=; text=; value=validated');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Validate_BoundA_AGone_Runs()
    // CLAIM: A record opened under A, B then the default: Validate of Name through it: neither A's nor B's rows change. Connection A
    //   unregistered before the measured statement. The receiver's Name is then read.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        KeeperA: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        Bound.Name := 'a';
        Bound.Insert();
        if KeeperA.IsEmpty() then;
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        Disconnect();
        asserterror begin
            Bound.Validate(Name, 'validated');
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; A: ' + Rows(KeeperA);
        Reading += '; B: ' + Rows(RowB);
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := Bound.Name;
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=; A: count=1 names=a; B: count=2 names=b1,b2');
        Observer.Expect('after', 'raised=No; code=; text=; value=validated');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Insert_BoundA_AReg_Runs()
    // CLAIM: A record opened under A, B then the default: a second row inserted through it. The write goes to A's rows; B keeps its two.
    //   Connection A still registered.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        KeeperA: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        Bound.Name := 'a';
        Bound.Insert();
        if KeeperA.IsEmpty() then;
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        asserterror begin
            Bound.Init();
            Clear(Bound.EntityId);
            Bound.Name := 'a2';
            Bound.Insert();
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; A: ' + Rows(KeeperA);
        Reading += '; B: ' + Rows(RowB);
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; A: count=2 names=a,a2; B: count=2 names=b1,b2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Insert_BoundA_AGone_Runs()
    // CLAIM: A record opened under A, B then the default: a second row inserted through it. The write goes to A's rows; B keeps its two.
    //   Connection A unregistered before the measured statement.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        KeeperA: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        Bound.Name := 'a';
        Bound.Insert();
        if KeeperA.IsEmpty() then;
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        Disconnect();
        asserterror begin
            Bound.Init();
            Clear(Bound.EntityId);
            Bound.Name := 'a2';
            Bound.Insert();
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; A: ' + Rows(KeeperA);
        Reading += '; B: ' + Rows(RowB);
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; A: count=2 names=a,a2; B: count=2 names=b1,b2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_DeleteAll_BoundA_AReg_Runs()
    // CLAIM: A record opened under A, B then the default: DeleteAll through it. The write goes to A's rows; B keeps its two. Connection A
    //   still registered.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        KeeperA: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        Bound.Name := 'a';
        Bound.Insert();
        if KeeperA.IsEmpty() then;
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        asserterror begin
            Bound.DeleteAll();
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; A: ' + Rows(KeeperA);
        Reading += '; B: ' + Rows(RowB);
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; A: count=0 names=; B: count=2 names=b1,b2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_DeleteAll_BoundA_AGone_Runs()
    // CLAIM: A record opened under A, B then the default: DeleteAll through it. The write goes to A's rows; B keeps its two. Connection A
    //   unregistered before the measured statement.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        KeeperA: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        Bound.Name := 'a';
        Bound.Insert();
        if KeeperA.IsEmpty() then;
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        Disconnect();
        asserterror begin
            Bound.DeleteAll();
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; A: ' + Rows(KeeperA);
        Reading += '; B: ' + Rows(RowB);
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; A: count=0 names=; B: count=2 names=b1,b2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_FindLast_NoConnection_Runs()
    // CLAIM: A record opened under A, two rows inserted, then no connection at all: FindLast, then whether Name is not empty on it. Runs on
    //   the rows of A: Yes. Name is 'z' before; the value is whether it is then a1 or a2.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        InsertRow(Bound, 'a1');
        InsertRow(Bound, 'a2');
        Bound.Name := 'z';
        Disconnect();
        asserterror begin
            Bound.FindLast();
            Held := Format((Bound.Name = 'a1') or (Bound.Name = 'a2'));
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Find_NoConnection_Runs()
    // CLAIM: A record opened under A, two rows inserted, then no connection at all: Find('-') on it. Runs on the rows of A: Yes.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        InsertRow(Bound, 'a1');
        InsertRow(Bound, 'a2');
        Disconnect();
        asserterror begin
            Held := Format(Bound.Find('-'));
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_FindSet_NoConnection_Runs()
    // CLAIM: A record opened under A, two rows inserted, then no connection at all: FindSet and Next over the rows on it. Runs on the rows
    //   of A: 2.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        InsertRow(Bound, 'a1');
        InsertRow(Bound, 'a2');
        Disconnect();
        asserterror begin
            Held := Format(Walk(Bound));
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Get_NoConnection_Runs()
    // CLAIM: A record opened under A, two rows inserted, then no connection at all: Get of the first row by its key on it. Runs on the rows
    //   of A: a1.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        FirstId: Guid;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        InsertRow(Bound, 'a1');
        FirstId := Bound.EntityId;
        InsertRow(Bound, 'a2');
        Disconnect();
        asserterror begin
            Bound.Get(FirstId);
            Held := Bound.Name;
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=a1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetRange_NoConnection_Runs()
    // CLAIM: A record opened under A, two rows inserted, then no connection at all: SetRange on the name of the second row, then Count on
    //   it. Runs on the rows of A: 1.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        InsertRow(Bound, 'a1');
        InsertRow(Bound, 'a2');
        Disconnect();
        asserterror begin
            Bound.SetRange(Name, 'a2');
            Held := Format(Bound.Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_DeleteAll_NoConnection_Runs()
    // CLAIM: A record opened under A, two rows inserted, then no connection at all: DeleteAll, then Count on it. Runs on the rows of A: 0.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        InsertRow(Bound, 'a1');
        InsertRow(Bound, 'a2');
        Disconnect();
        asserterror begin
            Bound.DeleteAll();
            Held := Format(Bound.Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=0');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_FindFirst_NoConnection_Runs()
    // CLAIM: A record opened under A, two rows inserted, then no connection at all: FindFirst through a RecordRef that took it by GetTable
    //   while connected. Runs on the rows of A: Yes.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        InsertRow(Bound, 'a1');
        InsertRow(Bound, 'a2');
        Ref.GetTable(Bound);
        Disconnect();
        asserterror begin
            Held := Format(Ref.FindFirst());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_FindSet_NoConnection_Runs()
    // CLAIM: A record opened under A, two rows inserted, then no connection at all: FindSet and Next over the rows through a RecordRef that
    //   took it by GetTable while connected. Runs on the rows of A: 2.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        InsertRow(Bound, 'a1');
        InsertRow(Bound, 'a2');
        Ref.GetTable(Bound);
        Disconnect();
        asserterror begin
            Held := Format(WalkRef(Ref));
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_IsEmpty_NoConnection_Runs()
    // CLAIM: A record opened under A, two rows inserted, then no connection at all: IsEmpty through a RecordRef that took it by GetTable
    //   while connected. Runs on the rows of A: No.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        InsertRow(Bound, 'a1');
        InsertRow(Bound, 'a2');
        Ref.GetTable(Bound);
        Disconnect();
        asserterror begin
            Held := Format(Ref.IsEmpty());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Insert_NoConnection_Runs()
    // CLAIM: A record opened under A, two rows inserted, then no connection at all: Insert of a third row, then Count through a RecordRef
    //   that took it by GetTable while connected. Runs on the rows of A: 3.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        InsertRow(Bound, 'a1');
        InsertRow(Bound, 'a2');
        Ref.GetTable(Bound);
        Disconnect();
        asserterror begin
            Ref.Init();
            Ref.Field(1).Value := CreateGuid();
            Ref.Field(2).Value := 'a3';
            Ref.Insert();
            Held := Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=3');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Delete_NoConnection_Runs()
    // CLAIM: A record opened under A, two rows inserted, then no connection at all: Delete of the first row found, then Count through a
    //   RecordRef that took it by GetTable while connected. Runs on the rows of A: 1.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        InsertRow(Bound, 'a1');
        InsertRow(Bound, 'a2');
        Ref.GetTable(Bound);
        Disconnect();
        asserterror begin
            Ref.FindFirst();
            Ref.Delete();
            Held := Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_DeleteAll_NoConnection_Runs()
    // CLAIM: A record opened under A, two rows inserted, then no connection at all: DeleteAll, then Count through a RecordRef that took it
    //   by GetTable while connected. Runs on the rows of A: 0.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        InsertRow(Bound, 'a1');
        InsertRow(Bound, 'a2');
        Ref.GetTable(Bound);
        Disconnect();
        asserterror begin
            Ref.DeleteAll();
            Held := Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=0');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_FindLast_OtherDefault_Runs()
    // CLAIM: A record opened under A with one row, B then the default with two rows: FindLast, then its Name is a. Name is 'z' before.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        InsertRow(Bound, 'a');
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        Bound.Name := 'z';
        asserterror begin
            Bound.FindLast();
            Held := Bound.Name;
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=a');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_FindSet_OtherDefault_Runs()
    // CLAIM: A record opened under A with one row, B then the default with two rows: FindSet and Next walk one row.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        InsertRow(Bound, 'a');
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        asserterror begin
            Held := Format(Walk(Bound));
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Get_OtherDefaultOwnRow_Runs()
    // CLAIM: A record opened under A with one row, B then the default with two rows: Get of the row of A by its key. Name is 'z' before.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        OwnId: Guid;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        InsertRow(Bound, 'a');
        OwnId := Bound.EntityId;
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        Bound.Name := 'z';
        asserterror begin
            Bound.Get(OwnId);
            Held := Bound.Name;
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=a');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Get_OtherDefaultRowOfB_RaisesRecordNotFound()
    // CLAIM: A record opened under A with one row, B then the default with two rows: Get of a row of B by its key raises the
    //   record-not-found error.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        InsertRow(Bound, 'a');
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        asserterror begin
            Bound.Get(RowB.EntityId);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=DB:RecordNotFound; text=The ALT CRM Entity does not exist. Identification fields and values: Entity Id=''' + Format(RowB.EntityId) + '''');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Delete_OtherDefaultOwnRow_Runs()
    // CLAIM: A record opened under A with one row, B then the default with two rows: Delete of the row of A leaves the two of B. The count
    //   of the rows of A is then read.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        InsertRow(Bound, 'a');
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        asserterror begin
            Bound.Delete();
            Held := Format(RowB.Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := Format(Bound.Count());
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        Observer.Expect('after', 'raised=No; code=; text=; value=0');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_GetTable_TakenBeforeOtherDefault_Runs()
    // CLAIM: A record opened under A with one row, B then the default with two rows: RecordRef.GetTable of it taken while A was the
    //   default: Count of the RecordRef is 1.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        InsertRow(Bound, 'a');
        Ref.GetTable(Bound);
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        asserterror begin
            Held := Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Insert_ThenError_Runs()
    // CLAIM: Connection A registered and default throughout: a row inserted, then asserterror Error: Count is still 1.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        InsertRow(Bound, 'a');
        asserterror Error('x');
        Held := Format(Bound.Count());
        Reading := 'value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'value=1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Modify_CommittedThenError_Runs()
    // CLAIM: Connection A registered and default throughout: a row inserted and committed, its Name modified, then asserterror Error: the
    //   modified Name is kept. The row is read through a second record opened under A before the error.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Other: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        InsertRow(Bound, 'a');
        Commit();
        Bound.Name := 'm';
        Bound.Modify();
        if Other.IsEmpty() then;
        asserterror Error('x');
        Other.FindFirst();
        Reading := 'value=' + Other.Name;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'value=m');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Insert_InFailingCodeunitRun_Runs()
    // CLAIM: Connection A registered and default throughout: Codeunit.Run of a codeunit that inserts a row and fails returns false, and the
    //   row stays.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        Commit();
        Held := Format(Codeunit.Run(Codeunit::"REC CrmRows Insert Fail"));
        Reading := 'value=' + Held + ' count=' + Format(Bound.Count());
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'value=No count=1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Insert_InFailingTryFunction_Runs()
    // CLAIM: Connection A registered and default throughout: a TryFunction that inserts a row and fails returns false, and the row stays.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        Commit();
        Held := Format(TryInsertFail());
        Reading := 'value=' + Held + ' count=' + Format(Bound.Count());
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'value=No count=1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Insert_ThenGetFails_Runs()
    // CLAIM: Connection A registered and default throughout: a row inserted, then asserterror Get of a key that is not there: the error
    //   code, and Count is still 1.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Other: Record "ALT CRM Entity";
        MissingId: Guid;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        InsertRow(Bound, 'a');
        Evaluate(MissingId, '{11111111-1111-1111-1111-111111111111}');
        asserterror Other.Get(MissingId);
        Reading := 'code=' + GetLastErrorCode() + ';count=' + Format(Bound.Count());
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'code=DB:RecordNotFound;count=1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Insert_ThenDuplicateInsert_Runs()
    // CLAIM: Connection A registered and default throughout: a row inserted, then asserterror Insert of it again: the error code, and Count
    //   is still 1.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        InsertRow(Bound, 'a');
        asserterror Bound.Insert();
        Reading := 'code=' + GetLastErrorCode() + ';count=' + Format(Bound.Count());
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'code=DB:RecordExists;count=1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Insert_ThenTestFieldFails_Runs()
    // CLAIM: Connection A registered and default throughout: a row inserted, then asserterror TestField of Name with another value: the
    //   error code, and Count is still 1.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        InsertRow(Bound, 'a');
        asserterror Bound.TestField(Name, 'other');
        Reading := 'code=' + GetLastErrorCode() + ';count=' + Format(Bound.Count());
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'code=TestField;count=1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_SetTable_ToBoundA_AReg_Runs()
    // CLAIM: A record opened under A, B then the default: RecordRef.SetTable into it from a record opened under B. The receiver keeps A:
    //   its Count is 1. Connection A still registered.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        BoundB: Record "ALT CRM Entity";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        InsertRow(Bound, 'a');
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        BoundB.Name := 'x';
        asserterror begin
            Ref.GetTable(BoundB);
            Ref.SetTable(Bound);
            Held := Format(Bound.Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := Bound.Name;
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=; value=1');
        Observer.Expect('after', 'raised=No; code=; text=; value=x');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Copy_ToBoundA_AReg_Runs()
    // CLAIM: A record opened under A, B then the default: Copy into it from a record opened under B. The receiver keeps A: its Count is 1.
    //   Connection A still registered.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        BoundB: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        InsertRow(Bound, 'a');
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        BoundB.Name := 'x';
        asserterror begin
            Bound.Copy(BoundB);
            Held := Format(Bound.Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := Bound.Name;
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=; value=1');
        Observer.Expect('after', 'raised=No; code=; text=; value=x');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_TransferFields_ToBoundA_AReg_Runs()
    // CLAIM: A record opened under A, B then the default: TransferFields into it from a record opened under B. The receiver keeps A: its
    //   Count is 1. Connection A still registered.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        BoundB: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        InsertRow(Bound, 'a');
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        BoundB.Name := 'x';
        asserterror begin
            Bound.TransferFields(BoundB);
            Held := Format(Bound.Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := Bound.Name;
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=; value=1');
        Observer.Expect('after', 'raised=No; code=; text=; value=x');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_ToBoundA_AReg_Runs()
    // CLAIM: A record opened under A, B then the default: RecordRef.Copy from a record opened under B into a RecordRef that took it by
    //   GetTable while A was the default. The receiver keeps A: its Count is 1. Connection A still registered.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        BoundB: Record "ALT CRM Entity";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        InsertRow(Bound, 'a');
        Ref.GetTable(Bound);
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        BoundB.Name := 'x';
        asserterror begin
            Ref.Copy(BoundB);
            Held := Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := Format(Ref.Field(2).Value);
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=; value=1');
        Observer.Expect('after', 'raised=No; code=; text=; value=x');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_SetTable_ToBoundA_AGone_Runs()
    // CLAIM: A record opened under A, B then the default: RecordRef.SetTable into it from a record opened under B. The receiver keeps A:
    //   its Count is 1. Connection A unregistered before the measured statement.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        BoundB: Record "ALT CRM Entity";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        InsertRow(Bound, 'a');
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        BoundB.Name := 'x';
        Disconnect();
        asserterror begin
            Ref.GetTable(BoundB);
            Ref.SetTable(Bound);
            Held := Format(Bound.Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := Bound.Name;
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=; value=1');
        Observer.Expect('after', 'raised=No; code=; text=; value=x');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Copy_ToBoundA_AGone_Runs()
    // CLAIM: A record opened under A, B then the default: Copy into it from a record opened under B. The receiver keeps A: its Count is 1.
    //   Connection A unregistered before the measured statement.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        BoundB: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        InsertRow(Bound, 'a');
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        BoundB.Name := 'x';
        Disconnect();
        asserterror begin
            Bound.Copy(BoundB);
            Held := Format(Bound.Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := Bound.Name;
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=; value=1');
        Observer.Expect('after', 'raised=No; code=; text=; value=x');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_TransferFields_ToBoundA_AGone_Runs()
    // CLAIM: A record opened under A, B then the default: TransferFields into it from a record opened under B. The receiver keeps A: its
    //   Count is 1. Connection A unregistered before the measured statement.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        BoundB: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        InsertRow(Bound, 'a');
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        BoundB.Name := 'x';
        Disconnect();
        asserterror begin
            Bound.TransferFields(BoundB);
            Held := Format(Bound.Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := Bound.Name;
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=; value=1');
        Observer.Expect('after', 'raised=No; code=; text=; value=x');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_ToBoundA_AGone_Runs()
    // CLAIM: A record opened under A, B then the default: RecordRef.Copy from a record opened under B into a RecordRef that took it by
    //   GetTable while A was the default. The receiver keeps A: its Count is 1. Connection A unregistered before the measured statement.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        BoundB: Record "ALT CRM Entity";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        InsertRow(Bound, 'a');
        Ref.GetTable(Bound);
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        BoundB.Name := 'x';
        Disconnect();
        asserterror begin
            Ref.Copy(BoundB);
            Held := Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := Format(Ref.Field(2).Value);
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=; value=1');
        Observer.Expect('after', 'raised=No; code=; text=; value=x');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Return_CountOfNamedAtEnd_AReg_Runs()
    // CLAIM: A function opens its named record result under A, registers B as the default and ends at the end of its body: Count of the
    //   call is 1. A stays registered.
    var
        Observer: Codeunit "Probe Observer";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        asserterror begin
            Held := Format(OpenedAtEnd(false, false).Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Return_NamedToFreshAtEnd_AReg_Runs()
    // CLAIM: The same function ending at the end of its body, its result assigned to a fresh record: Count of that record is 2. A stays
    //   registered.
    var
        Observer: Codeunit "Probe Observer";
        Fresh: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        asserterror begin
            Fresh := OpenedAtEnd(false, false);
            Held := Format(Fresh.Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := Fresh.Name;
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        Observer.Expect('after', 'raised=No; code=; text=; value=a');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Return_CountOfNamedBareExit_AReg_Runs()
    // CLAIM: A function opens its named record result under A, registers B as the default and ends with a bare exit: Count of the call is
    //   1. A stays registered.
    var
        Observer: Codeunit "Probe Observer";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        asserterror begin
            Held := Format(OpenedBareExit(false, false).Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Return_NamedToFreshBareExit_AReg_Runs()
    // CLAIM: The same function ending with a bare exit, its result assigned to a fresh record: Count of that record is 2. A stays
    //   registered.
    var
        Observer: Codeunit "Probe Observer";
        Fresh: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        asserterror begin
            Fresh := OpenedBareExit(false, false);
            Held := Format(Fresh.Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := Fresh.Name;
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        Observer.Expect('after', 'raised=No; code=; text=; value=a');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Return_CountOfNamedAtEnd_AGone_Runs()
    // CLAIM: A function opens its named record result under A, registers B as the default and ends at the end of its body: Count of the
    //   call is 1. A is unregistered before it ends.
    var
        Observer: Codeunit "Probe Observer";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        asserterror begin
            Held := Format(OpenedAtEnd(true, false).Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Return_NamedToFreshAtEnd_AGone_Runs()
    // CLAIM: The same function ending at the end of its body, its result assigned to a fresh record: Count of that record is 2. A is
    //   unregistered before it ends.
    var
        Observer: Codeunit "Probe Observer";
        Fresh: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        asserterror begin
            Fresh := OpenedAtEnd(true, false);
            Held := Format(Fresh.Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := Fresh.Name;
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        Observer.Expect('after', 'raised=No; code=; text=; value=a');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Return_CountOfNamedBareExit_AGone_Runs()
    // CLAIM: A function opens its named record result under A, registers B as the default and ends with a bare exit: Count of the call is
    //   1. A is unregistered before it ends.
    var
        Observer: Codeunit "Probe Observer";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        asserterror begin
            Held := Format(OpenedBareExit(true, false).Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Return_NamedToFreshBareExit_AGone_Runs()
    // CLAIM: The same function ending with a bare exit, its result assigned to a fresh record: Count of that record is 2. A is unregistered
    //   before it ends.
    var
        Observer: Codeunit "Probe Observer";
        Fresh: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        asserterror begin
            Fresh := OpenedBareExit(true, false);
            Held := Format(Fresh.Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := Fresh.Name;
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        Observer.Expect('after', 'raised=No; code=; text=; value=a');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Return_CountOfNamedAtEnd_NoConnection_Runs()
    // CLAIM: The same function, with every connection gone before it ends: Count of the call runs and is 1.
    var
        Observer: Codeunit "Probe Observer";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        asserterror begin
            Held := Format(OpenedAtEnd(true, true).Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Run_Succeeds_AReg_Runs()
    // CLAIM: A record opened under A, B then the default: Codeunit.Run with it. The callee counts A's row and so does the caller
    //   afterwards. Connection A still registered.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        Ran: Boolean;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        InsertRow(Bound, 'a');
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        Commit();
        Ran := Codeunit.Run(Codeunit::"REC CrmRows Count Run", Bound);
        Reading := 'ran=' + Format(Ran) + '; callee=' + Bound.Name + '; count=' + Format(Bound.Count());
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'ran=Yes; callee=1; count=1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Run_Fails_AReg_Runs()
    // CLAIM: A record opened under A, B then the default: Codeunit.Run with it, the callee failing after its Count. It counts A's row and
    //   so does the caller afterwards. Connection A still registered.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        Ran: Boolean;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        InsertRow(Bound, 'a');
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        Bound.Amount := 1;
        Commit();
        Ran := Codeunit.Run(Codeunit::"REC CrmRows Count Run", Bound);
        Reading := 'ran=' + Format(Ran) + '; callee=' + GetLastErrorText() + '; count=' + Format(Bound.Count());
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'ran=No; callee=1; count=1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Run_Succeeds_AGone_Runs()
    // CLAIM: A record opened under A, B then the default: Codeunit.Run with it. The callee counts A's row and so does the caller
    //   afterwards. Connection A unregistered before the measured statement.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        Ran: Boolean;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        InsertRow(Bound, 'a');
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        Disconnect();
        Commit();
        Ran := Codeunit.Run(Codeunit::"REC CrmRows Count Run", Bound);
        Reading := 'ran=' + Format(Ran) + '; callee=' + Bound.Name + '; count=' + Format(Bound.Count());
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'ran=Yes; callee=1; count=1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Run_Fails_AGone_Runs()
    // CLAIM: A record opened under A, B then the default: Codeunit.Run with it, the callee failing after its Count. It counts A's row and
    //   so does the caller afterwards. Connection A unregistered before the measured statement.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        Ran: Boolean;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        InsertRow(Bound, 'a');
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        Disconnect();
        Bound.Amount := 1;
        Commit();
        Ran := Codeunit.Run(Codeunit::"REC CrmRows Count Run", Bound);
        Reading := 'ran=' + Format(Ran) + '; callee=' + GetLastErrorText() + '; count=' + Format(Bound.Count());
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'ran=No; callee=1; count=1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Run_Succeeds_NoConnection_Runs()
    // CLAIM: A record opened under A, then no connection at all: Codeunit.Run with it. The callee counts A's row and so does the caller
    //   afterwards.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Ran: Boolean;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        InsertRow(Bound, 'a');
        Disconnect();
        Commit();
        Ran := Codeunit.Run(Codeunit::"REC CrmRows Count Run", Bound);
        Reading := 'ran=' + Format(Ran) + '; callee=' + Bound.Name + '; count=' + Format(Bound.Count());
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'ran=Yes; callee=1; count=1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_SetTable_ToVariantOfRefA_AReg_Runs()
    // CLAIM: A RecordRef took a record by GetTable while A was the default and was put into a Variant; B then the default: SetTable of a
    //   RecordRef of a B record into that Variant. Count of the first RecordRef is 1. Connection A still registered. The first RecordRef
    //   then has the B record's Name, 'x'.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        BoundB: Record "ALT CRM Entity";
        TargetRef: RecordRef;
        SourceRef: RecordRef;
        Value: Variant;
        Held: Text;
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        InsertRow(Bound, 'a');
        TargetRef.GetTable(Bound);
        Value := TargetRef;
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        BoundB.Name := 'x';
        SourceRef.GetTable(BoundB);
        asserterror begin
            SourceRef.SetTable(Value);
            Held := Format(TargetRef.Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := Format(TargetRef.Field(2).Value);
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=; value=1');
        Observer.Expect('after', 'raised=No; code=; text=; value=x');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_SetTable_ToVariantOfRefA_AGone_Runs()
    // CLAIM: A RecordRef took a record by GetTable while A was the default and was put into a Variant; B then the default: SetTable of a
    //   RecordRef of a B record into that Variant. Count of the first RecordRef is 1. Connection A unregistered before the measured
    //   statement. The first RecordRef then has the B record's Name, 'x'.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        BoundB: Record "ALT CRM Entity";
        TargetRef: RecordRef;
        SourceRef: RecordRef;
        Value: Variant;
        Held: Text;
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        InsertRow(Bound, 'a');
        TargetRef.GetTable(Bound);
        Value := TargetRef;
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        BoundB.Name := 'x';
        SourceRef.GetTable(BoundB);
        Disconnect();
        asserterror begin
            SourceRef.SetTable(Value);
            Held := Format(TargetRef.Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := Format(TargetRef.Field(2).Value);
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=; value=1');
        Observer.Expect('after', 'raised=No; code=; text=; value=x');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_SetTable_ToVariantOfRefA_NoConnection_Runs()
    // CLAIM: A RecordRef took a record by GetTable while A was the default and was put into a Variant; B then the default: SetTable of a
    //   RecordRef of a B record into that Variant. Count of the first RecordRef is 1. Then no connection at all. The first RecordRef then
    //   has the B record's Name, 'x'.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        BoundB: Record "ALT CRM Entity";
        TargetRef: RecordRef;
        SourceRef: RecordRef;
        Value: Variant;
        Held: Text;
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        InsertRow(Bound, 'a');
        TargetRef.GetTable(Bound);
        Value := TargetRef;
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        BoundB.Name := 'x';
        SourceRef.GetTable(BoundB);
        Disconnect();
        UnregisterTableConnection(TableConnectionType::CRM, 'LTCMOB');
        asserterror begin
            SourceRef.SetTable(Value);
            Held := Format(TargetRef.Count());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := Format(TargetRef.Field(2).Value);
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=; value=1');
        Observer.Expect('after', 'raised=No; code=; text=; value=x');
        LeaveDisconnected();
        Observer.Verify();
    end;

    local procedure Initialize()
    begin
        LeaveDisconnected();
        ClearLastError();
    end;

    // Every test ends here, before Verify: no connection stays registered for the next test or codeunit.
    local procedure LeaveDisconnected()
    begin
        if HasTableConnection(TableConnectionType::CRM, 'LTCMO') then
            Disconnect();
        if HasTableConnection(TableConnectionType::CRM, 'LTCMOB') then
            UnregisterTableConnection(TableConnectionType::CRM, 'LTCMOB');
    end;

    local procedure Connect()
    begin
        RegisterTableConnection(TableConnectionType::CRM, 'LTCMO', '@@test@@');
        SetDefaultTableConnection(TableConnectionType::CRM, 'LTCMO');
    end;

    local procedure Disconnect()
    begin
        UnregisterTableConnection(TableConnectionType::CRM, 'LTCMO');
    end;

    local procedure RegisterB()
    begin
        RegisterTableConnection(TableConnectionType::CRM, 'LTCMOB', '@@test@@');
        SetDefaultTableConnection(TableConnectionType::CRM, 'LTCMOB');
    end;

    local procedure InsertRow(var Row: Record "ALT CRM Entity"; NewName: Text)
    begin
        Row.Init();
        Clear(Row.EntityId);
        Row.Name := CopyStr(NewName, 1, MaxStrLen(Row.Name));
        Row.Insert();
    end;

    // The count and which of the names a cell can write are there, read without depending on the Guid order.
    local procedure Rows(var Row: Record "ALT CRM Entity"): Text
    var
        Candidate: Text;
        Names: Text;
    begin
        Row.Reset();
        foreach Candidate in 'a,changed,validated,a2,b1,b2'.Split(',') do begin
            Row.SetRange(Name, Candidate);
            if not Row.IsEmpty() then
                Names += ',' + Candidate;
        end;
        Row.Reset();
        exit('count=' + Format(Row.Count()) + ' names=' + CopyStr(Names, 2));
    end;

    local procedure Walk(var Row: Record "ALT CRM Entity"): Integer
    var
        Walked: Integer;
    begin
        if Row.FindSet() then
            repeat
                Walked += 1;
            until Row.Next() = 0;
        exit(Walked);
    end;

    local procedure WalkRef(var Ref: RecordRef): Integer
    var
        Walked: Integer;
    begin
        if Ref.FindSet() then
            repeat
                Walked += 1;
            until Ref.Next() = 0;
        exit(Walked);
    end;

    [TryFunction]
    local procedure TryInsertFail()
    var
        Row: Record "ALT CRM Entity";
    begin
        Row.Name := 't';
        Row.Insert();
        Error('x');
    end;

    // The named result is opened under A; B is then the default. UnregisterA and UnregisterB drop them before the end.
    local procedure OpenedAtEnd(UnregisterA: Boolean; UnregisterB: Boolean) Result: Record "ALT CRM Entity"
    var
        RowB: Record "ALT CRM Entity";
    begin
        Connect();
        InsertRow(Result, 'a');
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        if UnregisterA then
            Disconnect();
        if UnregisterB then
            UnregisterTableConnection(TableConnectionType::CRM, 'LTCMOB');
    end;

    // The named result is opened under A; B is then the default. UnregisterA and UnregisterB drop them before the end.
    local procedure OpenedBareExit(UnregisterA: Boolean; UnregisterB: Boolean) Result: Record "ALT CRM Entity"
    var
        RowB: Record "ALT CRM Entity";
    begin
        Connect();
        InsertRow(Result, 'a');
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        if UnregisterA then
            Disconnect();
        if UnregisterB then
            UnregisterTableConnection(TableConnectionType::CRM, 'LTCMOB');
        exit;
    end;

    local procedure CountInCallee(Param: Record "ALT CRM Entity"; var SeenName: Text): Text
    begin
        SeenName := Param.Name;
        exit(Format(Param.Count()));
    end;

    local procedure ResultOf(var Row: Record "ALT CRM Entity"): Record "ALT CRM Entity"
    begin
        exit(Row);
    end;

    local procedure Outcome(): Text
    begin
        if GetLastErrorText() = 'cell done' then
            exit('raised=No; code=; text=');
        exit('raised=Yes; code=' + GetLastErrorCode() + '; text=' + GetLastErrorText());
    end;
}
