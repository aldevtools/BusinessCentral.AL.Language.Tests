// Probe: whose rows a CRM record sees when it was opened under one registration and is then moved or used while another is the default (AL
//   Runner issue 10886)
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/database/database-registertableconnection-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); shared table "ALT CRM Entity" (60291); test codeunit 59333
// Setup of every cell: connection A ('LTCMO', '@@test@@') registered and default, Bound opened under it and one row 'a' inserted; then
//   connection B ('LTCMOB', the same string) registered and default, with rows 'b1' and 'b2' inserted through another record. So a Count of
//   1 is A's rows and 2 is B's. Each cell runs with A still registered (_AReg) and with A unregistered before the measured statement
//   (_AGone).
// Readings: whether the cell raised, the error code and text; value is the Count of the receiver; for the writes, the count and names of
//   A's rows (read through a second record opened under A) and of B's.
// Known from CrmRecordMoveOrder.al (G5 to G12): an open record keeps the rows of the registration it was opened under.
// MEASURED by an earlier run of this pull request, the same on BC 27.5, 28.5 and 29.0: every cell here. A record belongs to the
//   registration that is the default when it is first used. No move passes the source's registration on: a record, Variant, RecordRef,
//   parameter or result not yet opened counts B's rows, also when A is unregistered. The source keeps A, as do Clear, Reset, Init and an
//   assignment from a record of B. Writes go to the record's own rows.
// BC versions: 27, 28, 29 by CI

codeunit 59333 "REC CrmRows Move Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Move_VariantToRecord_AReg_Runs()
    // CLAIM: A record opened under A, B then the default: Variant := Bound, a fresh record := the Variant. Count of the receiver is 2.
    //   Connection A still registered.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        Fresh: Record "ALT CRM Entity";
        Value: Variant;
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
            Value := Bound;
            Fresh := Value;
            Held := Format(Fresh.Count());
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
    procedure Move_VariantToRecord_AGone_Runs()
    // CLAIM: A record opened under A, B then the default: Variant := Bound, a fresh record := the Variant. Count of the receiver is 2.
    //   Connection A unregistered before the measured statement.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        Fresh: Record "ALT CRM Entity";
        Value: Variant;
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
            Value := Bound;
            Fresh := Value;
            Held := Format(Fresh.Count());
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
    procedure Move_GetTable_AReg_Runs()
    // CLAIM: A record opened under A, B then the default: RecordRef.GetTable of it. Count of the receiver is 2. Connection A still
    //   registered.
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
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Move_GetTable_AGone_Runs()
    // CLAIM: A record opened under A, B then the default: RecordRef.GetTable of it. Count of the receiver is 2. Connection A unregistered
    //   before the measured statement.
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
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Move_SetTableFresh_AReg_Runs()
    // CLAIM: A record opened under A, B then the default: GetTable, then SetTable into a fresh record. Count of the receiver is 2.
    //   Connection A still registered.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        Ref: RecordRef;
        Fresh: Record "ALT CRM Entity";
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
            Ref.GetTable(Bound);
            Ref.SetTable(Fresh);
            Held := Format(Fresh.Count());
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
    procedure Move_SetTableFresh_AGone_Runs()
    // CLAIM: A record opened under A, B then the default: GetTable, then SetTable into a fresh record. Count of the receiver is 2.
    //   Connection A unregistered before the measured statement.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        Ref: RecordRef;
        Fresh: Record "ALT CRM Entity";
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
            Ref.GetTable(Bound);
            Ref.SetTable(Fresh);
            Held := Format(Fresh.Count());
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
    procedure Move_SetTableBoundB_AReg_Runs()
    // CLAIM: A record opened under A, B then the default: GetTable, then SetTable into a record opened under B. Count of the receiver is 2.
    //   Connection A still registered.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        Ref: RecordRef;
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
            Ref.GetTable(Bound);
            Ref.SetTable(BoundB);
            Held := Format(BoundB.Count());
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
    procedure Move_SetTableBoundB_AGone_Runs()
    // CLAIM: A record opened under A, B then the default: GetTable, then SetTable into a record opened under B. Count of the receiver is 2.
    //   Connection A unregistered before the measured statement.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        Ref: RecordRef;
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
            Ref.GetTable(Bound);
            Ref.SetTable(BoundB);
            Held := Format(BoundB.Count());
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
    procedure Move_ValueParameter_AReg_Runs()
    // CLAIM: A record opened under A, B then the default: it is passed to a by-value record parameter. Count of the receiver is 2.
    //   Connection A still registered.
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
        Bound.Name := 'a';
        Bound.Insert();
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        asserterror begin
            Held := CountInCallee(Bound);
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
    procedure Move_ValueParameter_AGone_Runs()
    // CLAIM: A record opened under A, B then the default: it is passed to a by-value record parameter. Count of the receiver is 2.
    //   Connection A unregistered before the measured statement.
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
        Bound.Name := 'a';
        Bound.Insert();
        RegisterB();
        InsertRow(RowB, 'b1');
        InsertRow(RowB, 'b2');
        Disconnect();
        asserterror begin
            Held := CountInCallee(Bound);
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
    procedure Move_ExitResult_AReg_Runs()
    // CLAIM: A record opened under A, B then the default: a function returns it with exit. Count of the receiver is 2. Connection A still
    //   registered.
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
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Move_ExitResult_AGone_Runs()
    // CLAIM: A record opened under A, B then the default: a function returns it with exit. Count of the receiver is 2. Connection A
    //   unregistered before the measured statement.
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
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Move_AssignFresh_AReg_Runs()
    // CLAIM: A record opened under A, B then the default: a fresh record := it. Count of the receiver is 2. Connection A still registered.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        Fresh: Record "ALT CRM Entity";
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
            Fresh := Bound;
            Held := Format(Fresh.Count());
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
    procedure Move_AssignFresh_AGone_Runs()
    // CLAIM: A record opened under A, B then the default: a fresh record := it. Count of the receiver is 2. Connection A unregistered
    //   before the measured statement.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        Fresh: Record "ALT CRM Entity";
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
            Fresh := Bound;
            Held := Format(Fresh.Count());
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
    procedure Move_AssignBoundB_AReg_Runs()
    // CLAIM: A record opened under A, B then the default: a record opened under B := it. Count of the receiver is 2. Connection A still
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
            Held := Format(BoundB.Count());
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
    procedure Move_AssignBoundB_AGone_Runs()
    // CLAIM: A record opened under A, B then the default: a record opened under B := it. Count of the receiver is 2. Connection A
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
            Held := Format(BoundB.Count());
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
    procedure Move_CopyFresh_AReg_Runs()
    // CLAIM: A record opened under A, B then the default: Copy into a fresh record. Count of the receiver is 2. Connection A still
    //   registered.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        Fresh: Record "ALT CRM Entity";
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
            Fresh.Copy(Bound);
            Held := Format(Fresh.Count());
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
    procedure Move_CopyFresh_AGone_Runs()
    // CLAIM: A record opened under A, B then the default: Copy into a fresh record. Count of the receiver is 2. Connection A unregistered
    //   before the measured statement.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        Fresh: Record "ALT CRM Entity";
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
            Fresh.Copy(Bound);
            Held := Format(Fresh.Count());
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
    procedure Move_CopyBoundB_AReg_Runs()
    // CLAIM: A record opened under A, B then the default: Copy into a record opened under B. Count of the receiver is 2. Connection A still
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
            BoundB.Copy(Bound);
            Held := Format(BoundB.Count());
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
    procedure Move_CopyBoundB_AGone_Runs()
    // CLAIM: A record opened under A, B then the default: Copy into a record opened under B. Count of the receiver is 2. Connection A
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
            BoundB.Copy(Bound);
            Held := Format(BoundB.Count());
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
    procedure Move_TransferFieldsBoundB_AReg_Runs()
    // CLAIM: A record opened under A, B then the default: TransferFields into a record opened under B. Count of the receiver is 2.
    //   Connection A still registered.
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
            BoundB.TransferFields(Bound);
            Held := Format(BoundB.Count());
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
    procedure Move_TransferFieldsBoundB_AGone_Runs()
    // CLAIM: A record opened under A, B then the default: TransferFields into a record opened under B. Count of the receiver is 2.
    //   Connection A unregistered before the measured statement.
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
            BoundB.TransferFields(Bound);
            Held := Format(BoundB.Count());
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
    procedure Move_Duplicate_AReg_Runs()
    // CLAIM: A record opened under A, B then the default: GetTable, then Duplicate of the RecordRef. Count of the receiver is 2. Connection
    //   A still registered.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        Ref: RecordRef;
        Copied: RecordRef;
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
            Ref.GetTable(Bound);
            Copied := Ref.Duplicate();
            Held := Format(Copied.Count());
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
    procedure Move_Duplicate_AGone_Runs()
    // CLAIM: A record opened under A, B then the default: GetTable, then Duplicate of the RecordRef. Count of the receiver is 2. Connection
    //   A unregistered before the measured statement.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        Ref: RecordRef;
        Copied: RecordRef;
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
            Ref.GetTable(Bound);
            Copied := Ref.Duplicate();
            Held := Format(Copied.Count());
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
    procedure Move_RefCopyBoundB_AReg_Runs()
    // CLAIM: A record opened under A, B then the default: RecordRef.Copy into a RecordRef that holds a record opened under B. Count of the
    //   receiver is 2. Connection A still registered.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        BoundB: Record "ALT CRM Entity";
        Ref: RecordRef;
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
            Ref.GetTable(BoundB);
            Ref.Copy(Bound);
            Held := Format(Ref.Count());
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
    procedure Move_RefCopyBoundB_AGone_Runs()
    // CLAIM: A record opened under A, B then the default: RecordRef.Copy into a RecordRef that holds a record opened under B. Count of the
    //   receiver is 2. Connection A unregistered before the measured statement.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        RowB: Record "ALT CRM Entity";
        BoundB: Record "ALT CRM Entity";
        Ref: RecordRef;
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
            Ref.GetTable(BoundB);
            Ref.Copy(Bound);
            Held := Format(Ref.Count());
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
    procedure Source_AfterAssignBoundB_AReg_Runs()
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
    procedure Source_AfterAssignBoundB_AGone_Runs()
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
    procedure Reuse_Clear_AReg_Runs()
    // CLAIM: A record opened under A, B then the default: Clear of it. Its Count is 1. Connection A still registered.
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
        Observer.Expect('reading', 'raised=No; code=; text=; value=1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Reuse_Clear_AGone_Runs()
    // CLAIM: A record opened under A, B then the default: Clear of it. Its Count is 1. Connection A unregistered before the measured
    //   statement.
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
        Observer.Expect('reading', 'raised=No; code=; text=; value=1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Reuse_ResetInit_AReg_Runs()
    // CLAIM: A record opened under A, B then the default: Reset, then Init of it. Its Count is 1. Connection A still registered.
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
        Observer.Expect('reading', 'raised=No; code=; text=; value=1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Reuse_ResetInit_AGone_Runs()
    // CLAIM: A record opened under A, B then the default: Reset, then Init of it. Its Count is 1. Connection A unregistered before the
    //   measured statement.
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
        Observer.Expect('reading', 'raised=No; code=; text=; value=1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Reuse_AssignFromB_AReg_Runs()
    // CLAIM: A record opened under A, B then the default: it := a record opened under B. Its Count is 1. Connection A still registered.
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
            Bound := BoundB;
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
    procedure Reuse_AssignFromB_AGone_Runs()
    // CLAIM: A record opened under A, B then the default: it := a record opened under B. Its Count is 1. Connection A unregistered before
    //   the measured statement.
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
            Bound := BoundB;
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
    procedure Write_Modify_AReg_Runs()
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
    procedure Write_Modify_AGone_Runs()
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
    procedure Write_Rename_AReg_Runs()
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
    procedure Write_Rename_AGone_Runs()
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
    procedure Write_Validate_AReg_Runs()
    // CLAIM: A record opened under A, B then the default: Validate of Name through it, which writes no row. The write goes to A's rows; B
    //   keeps its two. Connection A still registered.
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
            Bound.Validate(Name, 'validated');
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; A: ' + Rows(KeeperA);
        Reading += '; B: ' + Rows(RowB);
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; A: count=1 names=a; B: count=2 names=b1,b2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Write_Validate_AGone_Runs()
    // CLAIM: A record opened under A, B then the default: Validate of Name through it, which writes no row. The write goes to A's rows; B
    //   keeps its two. Connection A unregistered before the measured statement.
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
            Bound.Validate(Name, 'validated');
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; A: ' + Rows(KeeperA);
        Reading += '; B: ' + Rows(RowB);
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; A: count=1 names=a; B: count=2 names=b1,b2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Write_Insert_AReg_Runs()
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
    procedure Write_Insert_AGone_Runs()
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
    procedure Write_DeleteAll_AReg_Runs()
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
    procedure Write_DeleteAll_AGone_Runs()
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

    local procedure CountInCallee(Param: Record "ALT CRM Entity"): Text
    begin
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
