// Probe: a record of a table with TableType = CRM through RecordRef and FieldRef, Record.CopyFilters, and the Record methods that
//   CrmRecordMoveOrder.al does not have (AL Runner issue 10886, AL Runner pull request 11232)
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-copy-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); shared table "ALT CRM Entity" (60291); test codeunit 59332
// The test connection is '@@test@@', registered and default. A stored record is Fresh (never used) or Bound (Name set while connected, the
//   connection then unregistered); Temp is temporary. RefBound has taken a bound record by GetTable, RefTemp a temporary one, RefOpened was
//   only opened on the table while connected. "No connection" means none is registered at the measured statement. Every cell uses local
//   variables.
// Readings: 'reading' is whether the measured statement raised, the error code and text, and for some cells a value; 'after' (copy cells)
//   is what is read from the receiver after a run, or the error of reading it, or - when the statement raised.
// PREDICTED, not measured yet: every Expect here. The tests whose names end in _Observed have no prediction and only report their reading
//   (they fail with OBSERVE).
// BC versions: 27, 28, 29 by CI

codeunit 59332 "REC CrmRefMove Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Copy_RefBound_FromRefBound_NoConn_ShareOmitted_Runs()
    // CLAIM: RecordRef.Copy, receiver RefBound, source RefBound, no connection, ShareTable omitted. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        ReceiverRow: Record "ALT CRM Entity";
        SourceRef: RecordRef;
        SourceRow: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        ReceiverRow.Name := 'rcv';
        Ref.GetTable(ReceiverRow);
        Disconnect();
        Connect();
        SourceRow.Name := 'src';
        SourceRef.GetTable(SourceRow);
        Disconnect();
        asserterror begin
            Ref.Copy(SourceRef);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; name=src; temporary=No');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RefBound_FromRefBound_NoConn_ShareTrue_Observed()
    // CLAIM: RecordRef.Copy, receiver RefBound, source RefBound, no connection, ShareTable true. Observed, no prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        ReceiverRow: Record "ALT CRM Entity";
        SourceRef: RecordRef;
        SourceRow: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        ReceiverRow.Name := 'rcv';
        Ref.GetTable(ReceiverRow);
        Disconnect();
        Connect();
        SourceRow.Name := 'src';
        SourceRef.GetTable(SourceRow);
        Disconnect();
        asserterror begin
            Ref.Copy(SourceRef, true);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Finish();
    end;

    [Test]
    procedure Copy_RefBound_FromRefBound_Conn_ShareOmitted_Observed()
    // CLAIM: RecordRef.Copy, receiver RefBound, source RefBound, the connection registered, ShareTable omitted. Observed, no prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        ReceiverRow: Record "ALT CRM Entity";
        SourceRef: RecordRef;
        SourceRow: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        ReceiverRow.Name := 'rcv';
        Ref.GetTable(ReceiverRow);
        Disconnect();
        Connect();
        SourceRow.Name := 'src';
        SourceRef.GetTable(SourceRow);
        Disconnect();
        Connect();
        asserterror begin
            Ref.Copy(SourceRef);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Finish();
    end;

    [Test]
    procedure Copy_RefBound_FromRefBound_Conn_ShareTrue_Observed()
    // CLAIM: RecordRef.Copy, receiver RefBound, source RefBound, the connection registered, ShareTable true. Observed, no prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        ReceiverRow: Record "ALT CRM Entity";
        SourceRef: RecordRef;
        SourceRow: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        ReceiverRow.Name := 'rcv';
        Ref.GetTable(ReceiverRow);
        Disconnect();
        Connect();
        SourceRow.Name := 'src';
        SourceRef.GetTable(SourceRow);
        Disconnect();
        Connect();
        asserterror begin
            Ref.Copy(SourceRef, true);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Finish();
    end;

    [Test]
    procedure Copy_RefBound_FromRefTemp_NoConn_ShareOmitted_Observed()
    // CLAIM: RecordRef.Copy, receiver RefBound, source RefTemp, no connection, ShareTable omitted. Observed, no prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        ReceiverRow: Record "ALT CRM Entity";
        SourceRef: RecordRef;
        SourceRow: Record "ALT CRM Entity" temporary;
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        ReceiverRow.Name := 'rcv';
        Ref.GetTable(ReceiverRow);
        Disconnect();
        SourceRow.Name := 'src';
        SourceRef.GetTable(SourceRow);
        asserterror begin
            Ref.Copy(SourceRef);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Finish();
    end;

    [Test]
    procedure Copy_RefBound_FromRefTemp_NoConn_ShareTrue_Observed()
    // CLAIM: RecordRef.Copy, receiver RefBound, source RefTemp, no connection, ShareTable true. Observed, no prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        ReceiverRow: Record "ALT CRM Entity";
        SourceRef: RecordRef;
        SourceRow: Record "ALT CRM Entity" temporary;
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        ReceiverRow.Name := 'rcv';
        Ref.GetTable(ReceiverRow);
        Disconnect();
        SourceRow.Name := 'src';
        SourceRef.GetTable(SourceRow);
        asserterror begin
            Ref.Copy(SourceRef, true);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Finish();
    end;

    [Test]
    procedure Copy_RefBound_FromRefTemp_Conn_ShareOmitted_Observed()
    // CLAIM: RecordRef.Copy, receiver RefBound, source RefTemp, the connection registered, ShareTable omitted. Observed, no prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        ReceiverRow: Record "ALT CRM Entity";
        SourceRef: RecordRef;
        SourceRow: Record "ALT CRM Entity" temporary;
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        ReceiverRow.Name := 'rcv';
        Ref.GetTable(ReceiverRow);
        Disconnect();
        SourceRow.Name := 'src';
        SourceRef.GetTable(SourceRow);
        Connect();
        asserterror begin
            Ref.Copy(SourceRef);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Finish();
    end;

    [Test]
    procedure Copy_RefBound_FromRefTemp_Conn_ShareTrue_Observed()
    // CLAIM: RecordRef.Copy, receiver RefBound, source RefTemp, the connection registered, ShareTable true. Observed, no prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        ReceiverRow: Record "ALT CRM Entity";
        SourceRef: RecordRef;
        SourceRow: Record "ALT CRM Entity" temporary;
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        ReceiverRow.Name := 'rcv';
        Ref.GetTable(ReceiverRow);
        Disconnect();
        SourceRow.Name := 'src';
        SourceRef.GetTable(SourceRow);
        Connect();
        asserterror begin
            Ref.Copy(SourceRef, true);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Finish();
    end;

    [Test]
    procedure Copy_RefBound_FromRefOpened_NoConn_ShareOmitted_Observed()
    // CLAIM: RecordRef.Copy, receiver RefBound, source RefOpened, no connection, ShareTable omitted. Observed, no prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        ReceiverRow: Record "ALT CRM Entity";
        SourceRef: RecordRef;
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        ReceiverRow.Name := 'rcv';
        Ref.GetTable(ReceiverRow);
        Disconnect();
        Connect();
        SourceRef.Open(Database::"ALT CRM Entity");
        Disconnect();
        asserterror begin
            Ref.Copy(SourceRef);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Finish();
    end;

    [Test]
    procedure Copy_RefBound_FromRefOpened_NoConn_ShareTrue_Observed()
    // CLAIM: RecordRef.Copy, receiver RefBound, source RefOpened, no connection, ShareTable true. Observed, no prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        ReceiverRow: Record "ALT CRM Entity";
        SourceRef: RecordRef;
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        ReceiverRow.Name := 'rcv';
        Ref.GetTable(ReceiverRow);
        Disconnect();
        Connect();
        SourceRef.Open(Database::"ALT CRM Entity");
        Disconnect();
        asserterror begin
            Ref.Copy(SourceRef, true);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Finish();
    end;

    [Test]
    procedure Copy_RefBound_FromRefOpened_Conn_ShareOmitted_Observed()
    // CLAIM: RecordRef.Copy, receiver RefBound, source RefOpened, the connection registered, ShareTable omitted. Observed, no prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        ReceiverRow: Record "ALT CRM Entity";
        SourceRef: RecordRef;
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        ReceiverRow.Name := 'rcv';
        Ref.GetTable(ReceiverRow);
        Disconnect();
        Connect();
        SourceRef.Open(Database::"ALT CRM Entity");
        Disconnect();
        Connect();
        asserterror begin
            Ref.Copy(SourceRef);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Finish();
    end;

    [Test]
    procedure Copy_RefBound_FromRefOpened_Conn_ShareTrue_Observed()
    // CLAIM: RecordRef.Copy, receiver RefBound, source RefOpened, the connection registered, ShareTable true. Observed, no prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        ReceiverRow: Record "ALT CRM Entity";
        SourceRef: RecordRef;
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        ReceiverRow.Name := 'rcv';
        Ref.GetTable(ReceiverRow);
        Disconnect();
        Connect();
        SourceRef.Open(Database::"ALT CRM Entity");
        Disconnect();
        Connect();
        asserterror begin
            Ref.Copy(SourceRef, true);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Finish();
    end;

    [Test]
    procedure Copy_RefBound_FromFresh_NoConn_ShareOmitted_RaisesArgument()
    // CLAIM: RecordRef.Copy, receiver RefBound, source a fresh record, no connection, ShareTable omitted. Predicted: the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        ReceiverRow: Record "ALT CRM Entity";
        Source: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        ReceiverRow.Name := 'rcv';
        Ref.GetTable(ReceiverRow);
        Disconnect();
        asserterror begin
            Ref.Copy(Source);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.');
        Observer.Expect('after', '-');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RefBound_FromFresh_NoConn_ShareTrue_RaisesArgument()
    // CLAIM: RecordRef.Copy, receiver RefBound, source a fresh record, no connection, ShareTable true. Predicted: the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        ReceiverRow: Record "ALT CRM Entity";
        Source: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        ReceiverRow.Name := 'rcv';
        Ref.GetTable(ReceiverRow);
        Disconnect();
        asserterror begin
            Ref.Copy(Source, true);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.');
        Observer.Expect('after', '-');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RefBound_FromFresh_Conn_ShareOmitted_Observed()
    // CLAIM: RecordRef.Copy, receiver RefBound, source a fresh record, the connection registered, ShareTable omitted. Observed, no
    //   prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        ReceiverRow: Record "ALT CRM Entity";
        Source: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        ReceiverRow.Name := 'rcv';
        Ref.GetTable(ReceiverRow);
        Disconnect();
        Connect();
        asserterror begin
            Ref.Copy(Source);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Finish();
    end;

    [Test]
    procedure Copy_RefBound_FromFresh_Conn_ShareTrue_Observed()
    // CLAIM: RecordRef.Copy, receiver RefBound, source a fresh record, the connection registered, ShareTable true. Observed, no prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        ReceiverRow: Record "ALT CRM Entity";
        Source: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        ReceiverRow.Name := 'rcv';
        Ref.GetTable(ReceiverRow);
        Disconnect();
        Connect();
        asserterror begin
            Ref.Copy(Source, true);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Finish();
    end;

    [Test]
    procedure Copy_RefBound_FromBound_NoConn_ShareOmitted_Runs()
    // CLAIM: RecordRef.Copy, receiver RefBound, source a bound record, no connection, ShareTable omitted. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        ReceiverRow: Record "ALT CRM Entity";
        Source: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        ReceiverRow.Name := 'rcv';
        Ref.GetTable(ReceiverRow);
        Disconnect();
        Connect();
        Source.Name := 'src';
        Disconnect();
        asserterror begin
            Ref.Copy(Source);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; name=src; temporary=No');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RefBound_FromBound_NoConn_ShareTrue_Observed()
    // CLAIM: RecordRef.Copy, receiver RefBound, source a bound record, no connection, ShareTable true. Observed, no prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        ReceiverRow: Record "ALT CRM Entity";
        Source: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        ReceiverRow.Name := 'rcv';
        Ref.GetTable(ReceiverRow);
        Disconnect();
        Connect();
        Source.Name := 'src';
        Disconnect();
        asserterror begin
            Ref.Copy(Source, true);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Finish();
    end;

    [Test]
    procedure Copy_RefBound_FromBound_Conn_ShareOmitted_Observed()
    // CLAIM: RecordRef.Copy, receiver RefBound, source a bound record, the connection registered, ShareTable omitted. Observed, no
    //   prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        ReceiverRow: Record "ALT CRM Entity";
        Source: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        ReceiverRow.Name := 'rcv';
        Ref.GetTable(ReceiverRow);
        Disconnect();
        Connect();
        Source.Name := 'src';
        Disconnect();
        Connect();
        asserterror begin
            Ref.Copy(Source);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Finish();
    end;

    [Test]
    procedure Copy_RefBound_FromBound_Conn_ShareTrue_Observed()
    // CLAIM: RecordRef.Copy, receiver RefBound, source a bound record, the connection registered, ShareTable true. Observed, no prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        ReceiverRow: Record "ALT CRM Entity";
        Source: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        ReceiverRow.Name := 'rcv';
        Ref.GetTable(ReceiverRow);
        Disconnect();
        Connect();
        Source.Name := 'src';
        Disconnect();
        Connect();
        asserterror begin
            Ref.Copy(Source, true);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Finish();
    end;

    [Test]
    procedure Copy_RefBound_FromTemp_NoConn_ShareOmitted_Observed()
    // CLAIM: RecordRef.Copy, receiver RefBound, source a temporary record, no connection, ShareTable omitted. Observed, no prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        ReceiverRow: Record "ALT CRM Entity";
        Source: Record "ALT CRM Entity" temporary;
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        ReceiverRow.Name := 'rcv';
        Ref.GetTable(ReceiverRow);
        Disconnect();
        Source.Name := 'src';
        asserterror begin
            Ref.Copy(Source);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Finish();
    end;

    [Test]
    procedure Copy_RefBound_FromTemp_NoConn_ShareTrue_Observed()
    // CLAIM: RecordRef.Copy, receiver RefBound, source a temporary record, no connection, ShareTable true. Observed, no prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        ReceiverRow: Record "ALT CRM Entity";
        Source: Record "ALT CRM Entity" temporary;
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        ReceiverRow.Name := 'rcv';
        Ref.GetTable(ReceiverRow);
        Disconnect();
        Source.Name := 'src';
        asserterror begin
            Ref.Copy(Source, true);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Finish();
    end;

    [Test]
    procedure Copy_RefBound_FromTemp_Conn_ShareOmitted_Observed()
    // CLAIM: RecordRef.Copy, receiver RefBound, source a temporary record, the connection registered, ShareTable omitted. Observed, no
    //   prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        ReceiverRow: Record "ALT CRM Entity";
        Source: Record "ALT CRM Entity" temporary;
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        ReceiverRow.Name := 'rcv';
        Ref.GetTable(ReceiverRow);
        Disconnect();
        Source.Name := 'src';
        Connect();
        asserterror begin
            Ref.Copy(Source);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Finish();
    end;

    [Test]
    procedure Copy_RefBound_FromTemp_Conn_ShareTrue_Observed()
    // CLAIM: RecordRef.Copy, receiver RefBound, source a temporary record, the connection registered, ShareTable true. Observed, no
    //   prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        ReceiverRow: Record "ALT CRM Entity";
        Source: Record "ALT CRM Entity" temporary;
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        ReceiverRow.Name := 'rcv';
        Ref.GetTable(ReceiverRow);
        Disconnect();
        Source.Name := 'src';
        Connect();
        asserterror begin
            Ref.Copy(Source, true);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Finish();
    end;

    [Test]
    procedure Copy_RefTemp_FromRefBound_NoConn_ShareOmitted_Observed()
    // CLAIM: RecordRef.Copy, receiver RefTemp, source RefBound, no connection, ShareTable omitted. Observed, no prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        ReceiverRow: Record "ALT CRM Entity" temporary;
        SourceRef: RecordRef;
        SourceRow: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        ReceiverRow.Name := 'rcv';
        Ref.GetTable(ReceiverRow);
        Connect();
        SourceRow.Name := 'src';
        SourceRef.GetTable(SourceRow);
        Disconnect();
        asserterror begin
            Ref.Copy(SourceRef);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Finish();
    end;

    [Test]
    procedure Copy_RefTemp_FromRefBound_NoConn_ShareTrue_Observed()
    // CLAIM: RecordRef.Copy, receiver RefTemp, source RefBound, no connection, ShareTable true. Observed, no prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        ReceiverRow: Record "ALT CRM Entity" temporary;
        SourceRef: RecordRef;
        SourceRow: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        ReceiverRow.Name := 'rcv';
        Ref.GetTable(ReceiverRow);
        Connect();
        SourceRow.Name := 'src';
        SourceRef.GetTable(SourceRow);
        Disconnect();
        asserterror begin
            Ref.Copy(SourceRef, true);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Finish();
    end;

    [Test]
    procedure Copy_RefTemp_FromRefBound_Conn_ShareOmitted_Observed()
    // CLAIM: RecordRef.Copy, receiver RefTemp, source RefBound, the connection registered, ShareTable omitted. Observed, no prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        ReceiverRow: Record "ALT CRM Entity" temporary;
        SourceRef: RecordRef;
        SourceRow: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        ReceiverRow.Name := 'rcv';
        Ref.GetTable(ReceiverRow);
        Connect();
        SourceRow.Name := 'src';
        SourceRef.GetTable(SourceRow);
        Disconnect();
        Connect();
        asserterror begin
            Ref.Copy(SourceRef);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Finish();
    end;

    [Test]
    procedure Copy_RefTemp_FromRefBound_Conn_ShareTrue_Observed()
    // CLAIM: RecordRef.Copy, receiver RefTemp, source RefBound, the connection registered, ShareTable true. Observed, no prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        ReceiverRow: Record "ALT CRM Entity" temporary;
        SourceRef: RecordRef;
        SourceRow: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        ReceiverRow.Name := 'rcv';
        Ref.GetTable(ReceiverRow);
        Connect();
        SourceRow.Name := 'src';
        SourceRef.GetTable(SourceRow);
        Disconnect();
        Connect();
        asserterror begin
            Ref.Copy(SourceRef, true);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Finish();
    end;

    [Test]
    procedure Copy_RefTemp_FromRefTemp_NoConn_ShareOmitted_Runs()
    // CLAIM: RecordRef.Copy, receiver RefTemp, source RefTemp, no connection, ShareTable omitted. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        ReceiverRow: Record "ALT CRM Entity" temporary;
        SourceRef: RecordRef;
        SourceRow: Record "ALT CRM Entity" temporary;
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        ReceiverRow.Name := 'rcv';
        Ref.GetTable(ReceiverRow);
        SourceRow.Name := 'src';
        SourceRef.GetTable(SourceRow);
        asserterror begin
            Ref.Copy(SourceRef);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; name=src; temporary=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RefTemp_FromRefTemp_NoConn_ShareTrue_Runs()
    // CLAIM: RecordRef.Copy, receiver RefTemp, source RefTemp, no connection, ShareTable true. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        ReceiverRow: Record "ALT CRM Entity" temporary;
        SourceRef: RecordRef;
        SourceRow: Record "ALT CRM Entity" temporary;
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        ReceiverRow.Name := 'rcv';
        Ref.GetTable(ReceiverRow);
        SourceRow.Name := 'src';
        SourceRef.GetTable(SourceRow);
        asserterror begin
            Ref.Copy(SourceRef, true);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; name=src; temporary=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RefTemp_FromRefTemp_Conn_ShareOmitted_Runs()
    // CLAIM: RecordRef.Copy, receiver RefTemp, source RefTemp, the connection registered, ShareTable omitted. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        ReceiverRow: Record "ALT CRM Entity" temporary;
        SourceRef: RecordRef;
        SourceRow: Record "ALT CRM Entity" temporary;
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        ReceiverRow.Name := 'rcv';
        Ref.GetTable(ReceiverRow);
        SourceRow.Name := 'src';
        SourceRef.GetTable(SourceRow);
        Connect();
        asserterror begin
            Ref.Copy(SourceRef);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; name=src; temporary=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RefTemp_FromRefTemp_Conn_ShareTrue_Runs()
    // CLAIM: RecordRef.Copy, receiver RefTemp, source RefTemp, the connection registered, ShareTable true. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        ReceiverRow: Record "ALT CRM Entity" temporary;
        SourceRef: RecordRef;
        SourceRow: Record "ALT CRM Entity" temporary;
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        ReceiverRow.Name := 'rcv';
        Ref.GetTable(ReceiverRow);
        SourceRow.Name := 'src';
        SourceRef.GetTable(SourceRow);
        Connect();
        asserterror begin
            Ref.Copy(SourceRef, true);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; name=src; temporary=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RefTemp_FromRefOpened_NoConn_ShareOmitted_Observed()
    // CLAIM: RecordRef.Copy, receiver RefTemp, source RefOpened, no connection, ShareTable omitted. Observed, no prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        ReceiverRow: Record "ALT CRM Entity" temporary;
        SourceRef: RecordRef;
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        ReceiverRow.Name := 'rcv';
        Ref.GetTable(ReceiverRow);
        Connect();
        SourceRef.Open(Database::"ALT CRM Entity");
        Disconnect();
        asserterror begin
            Ref.Copy(SourceRef);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Finish();
    end;

    [Test]
    procedure Copy_RefTemp_FromRefOpened_NoConn_ShareTrue_Observed()
    // CLAIM: RecordRef.Copy, receiver RefTemp, source RefOpened, no connection, ShareTable true. Observed, no prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        ReceiverRow: Record "ALT CRM Entity" temporary;
        SourceRef: RecordRef;
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        ReceiverRow.Name := 'rcv';
        Ref.GetTable(ReceiverRow);
        Connect();
        SourceRef.Open(Database::"ALT CRM Entity");
        Disconnect();
        asserterror begin
            Ref.Copy(SourceRef, true);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Finish();
    end;

    [Test]
    procedure Copy_RefTemp_FromRefOpened_Conn_ShareOmitted_Observed()
    // CLAIM: RecordRef.Copy, receiver RefTemp, source RefOpened, the connection registered, ShareTable omitted. Observed, no prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        ReceiverRow: Record "ALT CRM Entity" temporary;
        SourceRef: RecordRef;
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        ReceiverRow.Name := 'rcv';
        Ref.GetTable(ReceiverRow);
        Connect();
        SourceRef.Open(Database::"ALT CRM Entity");
        Disconnect();
        Connect();
        asserterror begin
            Ref.Copy(SourceRef);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Finish();
    end;

    [Test]
    procedure Copy_RefTemp_FromRefOpened_Conn_ShareTrue_Observed()
    // CLAIM: RecordRef.Copy, receiver RefTemp, source RefOpened, the connection registered, ShareTable true. Observed, no prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        ReceiverRow: Record "ALT CRM Entity" temporary;
        SourceRef: RecordRef;
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        ReceiverRow.Name := 'rcv';
        Ref.GetTable(ReceiverRow);
        Connect();
        SourceRef.Open(Database::"ALT CRM Entity");
        Disconnect();
        Connect();
        asserterror begin
            Ref.Copy(SourceRef, true);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Finish();
    end;

    [Test]
    procedure Copy_RefTemp_FromFresh_NoConn_ShareOmitted_RaisesArgument()
    // CLAIM: RecordRef.Copy, receiver RefTemp, source a fresh record, no connection, ShareTable omitted. Predicted: the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        ReceiverRow: Record "ALT CRM Entity" temporary;
        Source: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        ReceiverRow.Name := 'rcv';
        Ref.GetTable(ReceiverRow);
        asserterror begin
            Ref.Copy(Source);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.');
        Observer.Expect('after', '-');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RefTemp_FromFresh_NoConn_ShareTrue_RaisesArgument()
    // CLAIM: RecordRef.Copy, receiver RefTemp, source a fresh record, no connection, ShareTable true. Predicted: the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        ReceiverRow: Record "ALT CRM Entity" temporary;
        Source: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        ReceiverRow.Name := 'rcv';
        Ref.GetTable(ReceiverRow);
        asserterror begin
            Ref.Copy(Source, true);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.');
        Observer.Expect('after', '-');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RefTemp_FromFresh_Conn_ShareOmitted_Observed()
    // CLAIM: RecordRef.Copy, receiver RefTemp, source a fresh record, the connection registered, ShareTable omitted. Observed, no
    //   prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        ReceiverRow: Record "ALT CRM Entity" temporary;
        Source: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        ReceiverRow.Name := 'rcv';
        Ref.GetTable(ReceiverRow);
        Connect();
        asserterror begin
            Ref.Copy(Source);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Finish();
    end;

    [Test]
    procedure Copy_RefTemp_FromFresh_Conn_ShareTrue_Observed()
    // CLAIM: RecordRef.Copy, receiver RefTemp, source a fresh record, the connection registered, ShareTable true. Observed, no prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        ReceiverRow: Record "ALT CRM Entity" temporary;
        Source: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        ReceiverRow.Name := 'rcv';
        Ref.GetTable(ReceiverRow);
        Connect();
        asserterror begin
            Ref.Copy(Source, true);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Finish();
    end;

    [Test]
    procedure Copy_RefTemp_FromBound_NoConn_ShareOmitted_Observed()
    // CLAIM: RecordRef.Copy, receiver RefTemp, source a bound record, no connection, ShareTable omitted. Observed, no prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        ReceiverRow: Record "ALT CRM Entity" temporary;
        Source: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        ReceiverRow.Name := 'rcv';
        Ref.GetTable(ReceiverRow);
        Connect();
        Source.Name := 'src';
        Disconnect();
        asserterror begin
            Ref.Copy(Source);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Finish();
    end;

    [Test]
    procedure Copy_RefTemp_FromBound_NoConn_ShareTrue_Observed()
    // CLAIM: RecordRef.Copy, receiver RefTemp, source a bound record, no connection, ShareTable true. Observed, no prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        ReceiverRow: Record "ALT CRM Entity" temporary;
        Source: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        ReceiverRow.Name := 'rcv';
        Ref.GetTable(ReceiverRow);
        Connect();
        Source.Name := 'src';
        Disconnect();
        asserterror begin
            Ref.Copy(Source, true);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Finish();
    end;

    [Test]
    procedure Copy_RefTemp_FromBound_Conn_ShareOmitted_Observed()
    // CLAIM: RecordRef.Copy, receiver RefTemp, source a bound record, the connection registered, ShareTable omitted. Observed, no
    //   prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        ReceiverRow: Record "ALT CRM Entity" temporary;
        Source: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        ReceiverRow.Name := 'rcv';
        Ref.GetTable(ReceiverRow);
        Connect();
        Source.Name := 'src';
        Disconnect();
        Connect();
        asserterror begin
            Ref.Copy(Source);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Finish();
    end;

    [Test]
    procedure Copy_RefTemp_FromBound_Conn_ShareTrue_Observed()
    // CLAIM: RecordRef.Copy, receiver RefTemp, source a bound record, the connection registered, ShareTable true. Observed, no prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        ReceiverRow: Record "ALT CRM Entity" temporary;
        Source: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        ReceiverRow.Name := 'rcv';
        Ref.GetTable(ReceiverRow);
        Connect();
        Source.Name := 'src';
        Disconnect();
        Connect();
        asserterror begin
            Ref.Copy(Source, true);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Finish();
    end;

    [Test]
    procedure Copy_RefTemp_FromTemp_NoConn_ShareOmitted_Runs()
    // CLAIM: RecordRef.Copy, receiver RefTemp, source a temporary record, no connection, ShareTable omitted. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        ReceiverRow: Record "ALT CRM Entity" temporary;
        Source: Record "ALT CRM Entity" temporary;
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        ReceiverRow.Name := 'rcv';
        Ref.GetTable(ReceiverRow);
        Source.Name := 'src';
        asserterror begin
            Ref.Copy(Source);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; name=src; temporary=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RefTemp_FromTemp_NoConn_ShareTrue_Runs()
    // CLAIM: RecordRef.Copy, receiver RefTemp, source a temporary record, no connection, ShareTable true. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        ReceiverRow: Record "ALT CRM Entity" temporary;
        Source: Record "ALT CRM Entity" temporary;
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        ReceiverRow.Name := 'rcv';
        Ref.GetTable(ReceiverRow);
        Source.Name := 'src';
        asserterror begin
            Ref.Copy(Source, true);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; name=src; temporary=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RefTemp_FromTemp_Conn_ShareOmitted_Runs()
    // CLAIM: RecordRef.Copy, receiver RefTemp, source a temporary record, the connection registered, ShareTable omitted. Predicted: no
    //   error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        ReceiverRow: Record "ALT CRM Entity" temporary;
        Source: Record "ALT CRM Entity" temporary;
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        ReceiverRow.Name := 'rcv';
        Ref.GetTable(ReceiverRow);
        Source.Name := 'src';
        Connect();
        asserterror begin
            Ref.Copy(Source);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; name=src; temporary=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RefTemp_FromTemp_Conn_ShareTrue_Runs()
    // CLAIM: RecordRef.Copy, receiver RefTemp, source a temporary record, the connection registered, ShareTable true. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        ReceiverRow: Record "ALT CRM Entity" temporary;
        Source: Record "ALT CRM Entity" temporary;
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        ReceiverRow.Name := 'rcv';
        Ref.GetTable(ReceiverRow);
        Source.Name := 'src';
        Connect();
        asserterror begin
            Ref.Copy(Source, true);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; name=src; temporary=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RefOpened_FromRefBound_NoConn_ShareOmitted_Observed()
    // CLAIM: RecordRef.Copy, receiver RefOpened, source RefBound, no connection, ShareTable omitted. Observed, no prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        SourceRef: RecordRef;
        SourceRow: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Ref.Open(Database::"ALT CRM Entity");
        Disconnect();
        Connect();
        SourceRow.Name := 'src';
        SourceRef.GetTable(SourceRow);
        Disconnect();
        asserterror begin
            Ref.Copy(SourceRef);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Finish();
    end;

    [Test]
    procedure Copy_RefOpened_FromRefBound_NoConn_ShareTrue_Observed()
    // CLAIM: RecordRef.Copy, receiver RefOpened, source RefBound, no connection, ShareTable true. Observed, no prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        SourceRef: RecordRef;
        SourceRow: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Ref.Open(Database::"ALT CRM Entity");
        Disconnect();
        Connect();
        SourceRow.Name := 'src';
        SourceRef.GetTable(SourceRow);
        Disconnect();
        asserterror begin
            Ref.Copy(SourceRef, true);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Finish();
    end;

    [Test]
    procedure Copy_RefOpened_FromRefBound_Conn_ShareOmitted_Observed()
    // CLAIM: RecordRef.Copy, receiver RefOpened, source RefBound, the connection registered, ShareTable omitted. Observed, no prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        SourceRef: RecordRef;
        SourceRow: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Ref.Open(Database::"ALT CRM Entity");
        Disconnect();
        Connect();
        SourceRow.Name := 'src';
        SourceRef.GetTable(SourceRow);
        Disconnect();
        Connect();
        asserterror begin
            Ref.Copy(SourceRef);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Finish();
    end;

    [Test]
    procedure Copy_RefOpened_FromRefBound_Conn_ShareTrue_Observed()
    // CLAIM: RecordRef.Copy, receiver RefOpened, source RefBound, the connection registered, ShareTable true. Observed, no prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        SourceRef: RecordRef;
        SourceRow: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Ref.Open(Database::"ALT CRM Entity");
        Disconnect();
        Connect();
        SourceRow.Name := 'src';
        SourceRef.GetTable(SourceRow);
        Disconnect();
        Connect();
        asserterror begin
            Ref.Copy(SourceRef, true);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Finish();
    end;

    [Test]
    procedure Copy_RefOpened_FromRefTemp_NoConn_ShareOmitted_Observed()
    // CLAIM: RecordRef.Copy, receiver RefOpened, source RefTemp, no connection, ShareTable omitted. Observed, no prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        SourceRef: RecordRef;
        SourceRow: Record "ALT CRM Entity" temporary;
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Ref.Open(Database::"ALT CRM Entity");
        Disconnect();
        SourceRow.Name := 'src';
        SourceRef.GetTable(SourceRow);
        asserterror begin
            Ref.Copy(SourceRef);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Finish();
    end;

    [Test]
    procedure Copy_RefOpened_FromRefTemp_NoConn_ShareTrue_Observed()
    // CLAIM: RecordRef.Copy, receiver RefOpened, source RefTemp, no connection, ShareTable true. Observed, no prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        SourceRef: RecordRef;
        SourceRow: Record "ALT CRM Entity" temporary;
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Ref.Open(Database::"ALT CRM Entity");
        Disconnect();
        SourceRow.Name := 'src';
        SourceRef.GetTable(SourceRow);
        asserterror begin
            Ref.Copy(SourceRef, true);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Finish();
    end;

    [Test]
    procedure Copy_RefOpened_FromRefTemp_Conn_ShareOmitted_Observed()
    // CLAIM: RecordRef.Copy, receiver RefOpened, source RefTemp, the connection registered, ShareTable omitted. Observed, no prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        SourceRef: RecordRef;
        SourceRow: Record "ALT CRM Entity" temporary;
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Ref.Open(Database::"ALT CRM Entity");
        Disconnect();
        SourceRow.Name := 'src';
        SourceRef.GetTable(SourceRow);
        Connect();
        asserterror begin
            Ref.Copy(SourceRef);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Finish();
    end;

    [Test]
    procedure Copy_RefOpened_FromRefTemp_Conn_ShareTrue_Observed()
    // CLAIM: RecordRef.Copy, receiver RefOpened, source RefTemp, the connection registered, ShareTable true. Observed, no prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        SourceRef: RecordRef;
        SourceRow: Record "ALT CRM Entity" temporary;
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Ref.Open(Database::"ALT CRM Entity");
        Disconnect();
        SourceRow.Name := 'src';
        SourceRef.GetTable(SourceRow);
        Connect();
        asserterror begin
            Ref.Copy(SourceRef, true);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Finish();
    end;

    [Test]
    procedure Copy_RefOpened_FromRefOpened_NoConn_ShareOmitted_Observed()
    // CLAIM: RecordRef.Copy, receiver RefOpened, source RefOpened, no connection, ShareTable omitted. Observed, no prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        SourceRef: RecordRef;
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Ref.Open(Database::"ALT CRM Entity");
        Disconnect();
        Connect();
        SourceRef.Open(Database::"ALT CRM Entity");
        Disconnect();
        asserterror begin
            Ref.Copy(SourceRef);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Finish();
    end;

    [Test]
    procedure Copy_RefOpened_FromRefOpened_NoConn_ShareTrue_Observed()
    // CLAIM: RecordRef.Copy, receiver RefOpened, source RefOpened, no connection, ShareTable true. Observed, no prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        SourceRef: RecordRef;
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Ref.Open(Database::"ALT CRM Entity");
        Disconnect();
        Connect();
        SourceRef.Open(Database::"ALT CRM Entity");
        Disconnect();
        asserterror begin
            Ref.Copy(SourceRef, true);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Finish();
    end;

    [Test]
    procedure Copy_RefOpened_FromRefOpened_Conn_ShareOmitted_Observed()
    // CLAIM: RecordRef.Copy, receiver RefOpened, source RefOpened, the connection registered, ShareTable omitted. Observed, no prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        SourceRef: RecordRef;
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Ref.Open(Database::"ALT CRM Entity");
        Disconnect();
        Connect();
        SourceRef.Open(Database::"ALT CRM Entity");
        Disconnect();
        Connect();
        asserterror begin
            Ref.Copy(SourceRef);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Finish();
    end;

    [Test]
    procedure Copy_RefOpened_FromRefOpened_Conn_ShareTrue_Observed()
    // CLAIM: RecordRef.Copy, receiver RefOpened, source RefOpened, the connection registered, ShareTable true. Observed, no prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        SourceRef: RecordRef;
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Ref.Open(Database::"ALT CRM Entity");
        Disconnect();
        Connect();
        SourceRef.Open(Database::"ALT CRM Entity");
        Disconnect();
        Connect();
        asserterror begin
            Ref.Copy(SourceRef, true);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Finish();
    end;

    [Test]
    procedure Copy_RefOpened_FromFresh_NoConn_ShareOmitted_RaisesArgument()
    // CLAIM: RecordRef.Copy, receiver RefOpened, source a fresh record, no connection, ShareTable omitted. Predicted: the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Source: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Ref.Open(Database::"ALT CRM Entity");
        Disconnect();
        asserterror begin
            Ref.Copy(Source);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.');
        Observer.Expect('after', '-');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RefOpened_FromFresh_NoConn_ShareTrue_RaisesArgument()
    // CLAIM: RecordRef.Copy, receiver RefOpened, source a fresh record, no connection, ShareTable true. Predicted: the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Source: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Ref.Open(Database::"ALT CRM Entity");
        Disconnect();
        asserterror begin
            Ref.Copy(Source, true);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.');
        Observer.Expect('after', '-');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RefOpened_FromFresh_Conn_ShareOmitted_Observed()
    // CLAIM: RecordRef.Copy, receiver RefOpened, source a fresh record, the connection registered, ShareTable omitted. Observed, no
    //   prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Source: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Ref.Open(Database::"ALT CRM Entity");
        Disconnect();
        Connect();
        asserterror begin
            Ref.Copy(Source);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Finish();
    end;

    [Test]
    procedure Copy_RefOpened_FromFresh_Conn_ShareTrue_Observed()
    // CLAIM: RecordRef.Copy, receiver RefOpened, source a fresh record, the connection registered, ShareTable true. Observed, no
    //   prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Source: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Ref.Open(Database::"ALT CRM Entity");
        Disconnect();
        Connect();
        asserterror begin
            Ref.Copy(Source, true);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Finish();
    end;

    [Test]
    procedure Copy_RefOpened_FromBound_NoConn_ShareOmitted_Observed()
    // CLAIM: RecordRef.Copy, receiver RefOpened, source a bound record, no connection, ShareTable omitted. Observed, no prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Source: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Ref.Open(Database::"ALT CRM Entity");
        Disconnect();
        Connect();
        Source.Name := 'src';
        Disconnect();
        asserterror begin
            Ref.Copy(Source);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Finish();
    end;

    [Test]
    procedure Copy_RefOpened_FromBound_NoConn_ShareTrue_Observed()
    // CLAIM: RecordRef.Copy, receiver RefOpened, source a bound record, no connection, ShareTable true. Observed, no prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Source: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Ref.Open(Database::"ALT CRM Entity");
        Disconnect();
        Connect();
        Source.Name := 'src';
        Disconnect();
        asserterror begin
            Ref.Copy(Source, true);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Finish();
    end;

    [Test]
    procedure Copy_RefOpened_FromBound_Conn_ShareOmitted_Observed()
    // CLAIM: RecordRef.Copy, receiver RefOpened, source a bound record, the connection registered, ShareTable omitted. Observed, no
    //   prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Source: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Ref.Open(Database::"ALT CRM Entity");
        Disconnect();
        Connect();
        Source.Name := 'src';
        Disconnect();
        Connect();
        asserterror begin
            Ref.Copy(Source);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Finish();
    end;

    [Test]
    procedure Copy_RefOpened_FromBound_Conn_ShareTrue_Observed()
    // CLAIM: RecordRef.Copy, receiver RefOpened, source a bound record, the connection registered, ShareTable true. Observed, no
    //   prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Source: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Ref.Open(Database::"ALT CRM Entity");
        Disconnect();
        Connect();
        Source.Name := 'src';
        Disconnect();
        Connect();
        asserterror begin
            Ref.Copy(Source, true);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Finish();
    end;

    [Test]
    procedure Copy_RefOpened_FromTemp_NoConn_ShareOmitted_Observed()
    // CLAIM: RecordRef.Copy, receiver RefOpened, source a temporary record, no connection, ShareTable omitted. Observed, no prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Source: Record "ALT CRM Entity" temporary;
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Ref.Open(Database::"ALT CRM Entity");
        Disconnect();
        Source.Name := 'src';
        asserterror begin
            Ref.Copy(Source);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Finish();
    end;

    [Test]
    procedure Copy_RefOpened_FromTemp_NoConn_ShareTrue_Observed()
    // CLAIM: RecordRef.Copy, receiver RefOpened, source a temporary record, no connection, ShareTable true. Observed, no prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Source: Record "ALT CRM Entity" temporary;
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Ref.Open(Database::"ALT CRM Entity");
        Disconnect();
        Source.Name := 'src';
        asserterror begin
            Ref.Copy(Source, true);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Finish();
    end;

    [Test]
    procedure Copy_RefOpened_FromTemp_Conn_ShareOmitted_Observed()
    // CLAIM: RecordRef.Copy, receiver RefOpened, source a temporary record, the connection registered, ShareTable omitted. Observed, no
    //   prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Source: Record "ALT CRM Entity" temporary;
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Ref.Open(Database::"ALT CRM Entity");
        Disconnect();
        Source.Name := 'src';
        Connect();
        asserterror begin
            Ref.Copy(Source);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Finish();
    end;

    [Test]
    procedure Copy_RefOpened_FromTemp_Conn_ShareTrue_Observed()
    // CLAIM: RecordRef.Copy, receiver RefOpened, source a temporary record, the connection registered, ShareTable true. Observed, no
    //   prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Source: Record "ALT CRM Entity" temporary;
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Ref.Open(Database::"ALT CRM Entity");
        Disconnect();
        Source.Name := 'src';
        Connect();
        asserterror begin
            Ref.Copy(Source, true);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Format(Ref.Field(2).Value);
                Held += '; temporary=' + Format(Ref.IsTemporary());
                Error('cell done');
            end;
            After := Outcome() + '; name=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Finish();
    end;

    [Test]
    procedure M_RefBound_Init_Runs()
    // CLAIM: No connection, RefBound: Init, then Field(2).Value. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Row.Name := 'x';
        Ref.GetTable(Row);
        Disconnect();
        asserterror begin
            Ref.Init();
            Held := Format(Ref.Field(2).Value);
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=');
        Observer.Verify();
    end;

    [Test]
    procedure M_RefBound_Reset_Runs()
    // CLAIM: No connection, RefBound: Reset, then Field(2).Value. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Row.Name := 'x';
        Ref.GetTable(Row);
        Disconnect();
        asserterror begin
            Ref.Reset();
            Held := Format(Ref.Field(2).Value);
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=x');
        Observer.Verify();
    end;

    [Test]
    procedure M_RefBound_SetRecFilter_Runs()
    // CLAIM: No connection, RefBound: SetRecFilter, then HasFilter. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Row.Name := 'x';
        Ref.GetTable(Row);
        Disconnect();
        asserterror begin
            Ref.SetRecFilter();
            Held := Format(Ref.HasFilter());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure M_RefBound_GetFilters_Runs()
    // CLAIM: No connection, RefBound: GetFilters. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Row.Name := 'x';
        Ref.GetTable(Row);
        Disconnect();
        asserterror begin
            Held := Ref.GetFilters();
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=');
        Observer.Verify();
    end;

    [Test]
    procedure M_RefBound_HasFilter_Runs()
    // CLAIM: No connection, RefBound: HasFilter. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Row.Name := 'x';
        Ref.GetTable(Row);
        Disconnect();
        asserterror begin
            Held := Format(Ref.HasFilter());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=No');
        Observer.Verify();
    end;

    [Test]
    procedure M_RefBound_GetView_Observed()
    // CLAIM: No connection, RefBound: GetView. Observed, no prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Row.Name := 'x';
        Ref.GetTable(Row);
        Disconnect();
        asserterror begin
            Held := Ref.GetView();
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Finish();
    end;

    [Test]
    procedure M_RefBound_SetView_Runs()
    // CLAIM: No connection, RefBound: SetView of the empty view. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "ALT CRM Entity";
        Reading: Text;
    begin
        Initialize();
        Connect();
        Row.Name := 'x';
        Ref.GetTable(Row);
        Disconnect();
        asserterror begin
            Ref.SetView('');
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Verify();
    end;

    [Test]
    procedure M_RefBound_GetPosition_Observed()
    // CLAIM: No connection, RefBound: GetPosition. Observed, no prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Row.Name := 'x';
        Ref.GetTable(Row);
        Disconnect();
        asserterror begin
            Held := Ref.GetPosition();
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Finish();
    end;

    [Test]
    procedure M_RefBound_SetPosition_Runs()
    // CLAIM: No connection, RefBound: SetPosition of a position read while connected. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Position: Text;
        Row: Record "ALT CRM Entity";
        Reading: Text;
    begin
        Initialize();
        Connect();
        Row.Name := 'x';
        Ref.GetTable(Row);
        Position := Ref.GetPosition();
        Disconnect();
        asserterror begin
            Ref.SetPosition(Position);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Verify();
    end;

    [Test]
    procedure M_RefBound_RecordId_Runs()
    // CLAIM: No connection, RefBound: the text of RecordId. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Row.Name := 'x';
        Ref.GetTable(Row);
        Disconnect();
        asserterror begin
            Held := Format(Ref.RecordId());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=ALT CRM Entity: {00000000-0000-0000-0000-000000000000}');
        Observer.Verify();
    end;

    [Test]
    procedure M_RefBound_CurrentKeyIndexRead_Runs()
    // CLAIM: No connection, RefBound: a read of CurrentKeyIndex. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Row.Name := 'x';
        Ref.GetTable(Row);
        Disconnect();
        asserterror begin
            Held := Format(Ref.CurrentKeyIndex());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=1');
        Observer.Verify();
    end;

    [Test]
    procedure M_RefBound_CurrentKeyIndexWrite_Runs()
    // CLAIM: No connection, RefBound: a write of CurrentKeyIndex. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "ALT CRM Entity";
        Reading: Text;
    begin
        Initialize();
        Connect();
        Row.Name := 'x';
        Ref.GetTable(Row);
        Disconnect();
        asserterror begin
            Ref.CurrentKeyIndex(1);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Verify();
    end;

    [Test]
    procedure M_RefBound_Caption_Runs()
    // CLAIM: No connection, RefBound: Caption. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Row.Name := 'x';
        Ref.GetTable(Row);
        Disconnect();
        asserterror begin
            Held := Ref.Caption();
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=ALT CRM Entity');
        Observer.Verify();
    end;

    [Test]
    procedure M_RefBound_Name_Runs()
    // CLAIM: No connection, RefBound: Name. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Row.Name := 'x';
        Ref.GetTable(Row);
        Disconnect();
        asserterror begin
            Held := Ref.Name();
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=ALT CRM Entity');
        Observer.Verify();
    end;

    [Test]
    procedure M_RefBound_Number_Runs()
    // CLAIM: No connection, RefBound: Number. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Row.Name := 'x';
        Ref.GetTable(Row);
        Disconnect();
        asserterror begin
            Held := Format(Ref.Number());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=60291');
        Observer.Verify();
    end;

    [Test]
    procedure M_RefBound_FieldCount_Observed()
    // CLAIM: No connection, RefBound: FieldCount. Observed, no prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Row.Name := 'x';
        Ref.GetTable(Row);
        Disconnect();
        asserterror begin
            Held := Format(Ref.FieldCount());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Finish();
    end;

    [Test]
    procedure M_RefBound_KeyCount_Observed()
    // CLAIM: No connection, RefBound: KeyCount. Observed, no prediction.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Row.Name := 'x';
        Ref.GetTable(Row);
        Disconnect();
        asserterror begin
            Held := Format(Ref.KeyCount());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Finish();
    end;

    [Test]
    procedure M_RefBound_FieldValueRead_Runs()
    // CLAIM: No connection, RefBound: Field(2).Value read. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Row.Name := 'x';
        Ref.GetTable(Row);
        Disconnect();
        asserterror begin
            Held := Format(Ref.Field(2).Value);
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=x');
        Observer.Verify();
    end;

    [Test]
    procedure M_RefBound_FieldValueWrite_Runs()
    // CLAIM: No connection, RefBound: Field(2).Value write. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "ALT CRM Entity";
        Reading: Text;
    begin
        Initialize();
        Connect();
        Row.Name := 'x';
        Ref.GetTable(Row);
        Disconnect();
        asserterror begin
            Ref.Field(2).Value := 'z';
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Verify();
    end;

    [Test]
    procedure M_RefBound_FieldSetRange_Runs()
    // CLAIM: No connection, RefBound: FieldRef.SetRange. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        FieldRef: FieldRef;
        Row: Record "ALT CRM Entity";
        Reading: Text;
    begin
        Initialize();
        Connect();
        Row.Name := 'x';
        Ref.GetTable(Row);
        Disconnect();
        asserterror begin
            FieldRef := Ref.Field(2);
            FieldRef.SetRange('y');
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Verify();
    end;

    [Test]
    procedure M_RefBound_FieldSetFilter_Runs()
    // CLAIM: No connection, RefBound: FieldRef.SetFilter. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        FieldRef: FieldRef;
        Row: Record "ALT CRM Entity";
        Reading: Text;
    begin
        Initialize();
        Connect();
        Row.Name := 'x';
        Ref.GetTable(Row);
        Disconnect();
        asserterror begin
            FieldRef := Ref.Field(2);
            FieldRef.SetFilter('y');
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Verify();
    end;

    [Test]
    procedure M_RefBound_FieldGetFilter_Runs()
    // CLAIM: No connection, RefBound: FieldRef.GetFilter after a SetRange made while connected. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Row.Name := 'x';
        Ref.GetTable(Row);
        SetNameRange(Ref);
        Disconnect();
        asserterror begin
            Held := Ref.Field(2).GetFilter();
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=y');
        Observer.Verify();
    end;

    [Test]
    procedure M_RefBound_FieldGetRangeMin_Runs()
    // CLAIM: No connection, RefBound: FieldRef.GetRangeMin after a SetRange made while connected. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Row.Name := 'x';
        Ref.GetTable(Row);
        SetNameRange(Ref);
        Disconnect();
        asserterror begin
            Held := Format(Ref.Field(2).GetRangeMin());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=y');
        Observer.Verify();
    end;

    [Test]
    procedure M_RefBound_FieldTestField_Runs()
    // CLAIM: No connection, RefBound: FieldRef.TestField with the value held. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "ALT CRM Entity";
        Reading: Text;
    begin
        Initialize();
        Connect();
        Row.Name := 'x';
        Ref.GetTable(Row);
        Disconnect();
        asserterror begin
            Ref.Field(2).TestField('x');
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Verify();
    end;

    [Test]
    procedure M_RefBound_FieldCaption_Runs()
    // CLAIM: No connection, RefBound: FieldRef.Caption. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Row.Name := 'x';
        Ref.GetTable(Row);
        Disconnect();
        asserterror begin
            Held := Ref.Field(2).Caption();
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Name');
        Observer.Verify();
    end;

    [Test]
    procedure M_RefBound_FieldName_Runs()
    // CLAIM: No connection, RefBound: FieldRef.Name. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Row.Name := 'x';
        Ref.GetTable(Row);
        Disconnect();
        asserterror begin
            Held := Ref.Field(2).Name();
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Name');
        Observer.Verify();
    end;

    [Test]
    procedure M_RefBound_FieldValidate_RaisesArgument()
    // CLAIM: No connection, RefBound: FieldRef.Validate. Predicted: the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "ALT CRM Entity";
        Reading: Text;
    begin
        Initialize();
        Connect();
        Row.Name := 'x';
        Ref.GetTable(Row);
        Disconnect();
        asserterror begin
            Ref.Field(2).Validate('z');
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.');
        Observer.Verify();
    end;

    [Test]
    procedure M_RefBound_Modify_RaisesArgument()
    // CLAIM: No connection, RefBound: Modify. Predicted: the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "ALT CRM Entity";
        Reading: Text;
    begin
        Initialize();
        Connect();
        Row.Name := 'x';
        Ref.GetTable(Row);
        Disconnect();
        asserterror begin
            Ref.Modify();
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.');
        Observer.Verify();
    end;

    [Test]
    procedure M_RefBound_ClearThenNumber_Runs()
    // CLAIM: No connection, RefBound: Clear of the RecordRef, then Number. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Row.Name := 'x';
        Ref.GetTable(Row);
        Disconnect();
        asserterror begin
            Clear(Ref);
            Held := Format(Ref.Number());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=0');
        Observer.Verify();
    end;

    [Test]
    procedure M_RefBound_Close_Runs()
    // CLAIM: No connection, RefBound: Close. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "ALT CRM Entity";
        Reading: Text;
    begin
        Initialize();
        Connect();
        Row.Name := 'x';
        Ref.GetTable(Row);
        Disconnect();
        asserterror begin
            Ref.Close();
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Verify();
    end;

    [Test]
    procedure M_RefOpened_Init_Runs()
    // CLAIM: No connection, RefOpened: Init. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Ref.Open(Database::"ALT CRM Entity");
        Disconnect();
        asserterror begin
            Ref.Init();
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Verify();
    end;

    [Test]
    procedure M_RefOpened_FieldSetRange_Runs()
    // CLAIM: No connection, RefOpened: FieldRef.SetRange. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        FieldRef: FieldRef;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Ref.Open(Database::"ALT CRM Entity");
        Disconnect();
        asserterror begin
            FieldRef := Ref.Field(2);
            FieldRef.SetRange('y');
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Verify();
    end;

    [Test]
    procedure M_RefOpened_FieldSetFilter_Runs()
    // CLAIM: No connection, RefOpened: FieldRef.SetFilter. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        FieldRef: FieldRef;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Ref.Open(Database::"ALT CRM Entity");
        Disconnect();
        asserterror begin
            FieldRef := Ref.Field(2);
            FieldRef.SetFilter('y');
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Verify();
    end;

    [Test]
    procedure M_RefOpened_FieldTestField_Runs()
    // CLAIM: No connection, RefOpened: FieldRef.TestField with the empty text. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Ref.Open(Database::"ALT CRM Entity");
        Disconnect();
        asserterror begin
            Ref.Field(2).TestField('');
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Verify();
    end;

    [Test]
    procedure M_RefOpened_FieldValueRead_Runs()
    // CLAIM: No connection, RefOpened: Field(2).Value read. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Ref.Open(Database::"ALT CRM Entity");
        Disconnect();
        asserterror begin
            Held := Format(Ref.Field(2).Value);
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=');
        Observer.Verify();
    end;

    [Test]
    procedure CopyFilters_RecFresh_SrcFresh_NoConn_RaisesArgument()
    // CLAIM: Record.CopyFilters, receiver Fresh, source Fresh, no connection. Predicted: the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Target: Record "ALT CRM Entity";
        Source: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        asserterror begin
            Target.CopyFilters(Source);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Target.GetFilters();
                Error('cell done');
            end;
            After := Outcome() + '; filters=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.');
        Observer.Expect('after', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CopyFilters_RecFresh_SrcBound_NoConn_RaisesArgument()
    // CLAIM: Record.CopyFilters, receiver Fresh, source Bound, no connection. Predicted: the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Target: Record "ALT CRM Entity";
        Source: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Source.Name := 'src';
        Source.SetRange(Name, 'y');
        Disconnect();
        asserterror begin
            Target.CopyFilters(Source);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Target.GetFilters();
                Error('cell done');
            end;
            After := Outcome() + '; filters=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.');
        Observer.Expect('after', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CopyFilters_RecFresh_SrcTemp_NoConn_RaisesArgument()
    // CLAIM: Record.CopyFilters, receiver Fresh, source Temp, no connection. Predicted: the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Target: Record "ALT CRM Entity";
        Source: Record "ALT CRM Entity" temporary;
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Source.Name := 'src';
        Source.SetRange(Name, 'y');
        asserterror begin
            Target.CopyFilters(Source);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Target.GetFilters();
                Error('cell done');
            end;
            After := Outcome() + '; filters=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.');
        Observer.Expect('after', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CopyFilters_RecBound_SrcFresh_NoConn_RaisesArgument()
    // CLAIM: Record.CopyFilters, receiver Bound, source Fresh, no connection. Predicted: the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Target: Record "ALT CRM Entity";
        Source: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Target.Name := 'rcv';
        Disconnect();
        asserterror begin
            Target.CopyFilters(Source);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Target.GetFilters();
                Error('cell done');
            end;
            After := Outcome() + '; filters=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.');
        Observer.Expect('after', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CopyFilters_RecBound_SrcBound_NoConn_Runs()
    // CLAIM: Record.CopyFilters, receiver Bound, source Bound, no connection. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Target: Record "ALT CRM Entity";
        Source: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Target.Name := 'rcv';
        Disconnect();
        Connect();
        Source.Name := 'src';
        Source.SetRange(Name, 'y');
        Disconnect();
        asserterror begin
            Target.CopyFilters(Source);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Target.GetFilters();
                Error('cell done');
            end;
            After := Outcome() + '; filters=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; filters=Name: y');
        Observer.Verify();
    end;

    [Test]
    procedure CopyFilters_RecBound_SrcTemp_NoConn_Runs()
    // CLAIM: Record.CopyFilters, receiver Bound, source Temp, no connection. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Target: Record "ALT CRM Entity";
        Source: Record "ALT CRM Entity" temporary;
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Target.Name := 'rcv';
        Disconnect();
        Source.Name := 'src';
        Source.SetRange(Name, 'y');
        asserterror begin
            Target.CopyFilters(Source);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Target.GetFilters();
                Error('cell done');
            end;
            After := Outcome() + '; filters=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; filters=Name: y');
        Observer.Verify();
    end;

    [Test]
    procedure CopyFilters_RecTemp_SrcFresh_NoConn_RaisesArgument()
    // CLAIM: Record.CopyFilters, receiver Temp, source Fresh, no connection. Predicted: the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Target: Record "ALT CRM Entity" temporary;
        Source: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Target.Name := 'rcv';
        asserterror begin
            Target.CopyFilters(Source);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Target.GetFilters();
                Error('cell done');
            end;
            After := Outcome() + '; filters=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.');
        Observer.Expect('after', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CopyFilters_RecTemp_SrcBound_NoConn_Runs()
    // CLAIM: Record.CopyFilters, receiver Temp, source Bound, no connection. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Target: Record "ALT CRM Entity" temporary;
        Source: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Target.Name := 'rcv';
        Connect();
        Source.Name := 'src';
        Source.SetRange(Name, 'y');
        Disconnect();
        asserterror begin
            Target.CopyFilters(Source);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Target.GetFilters();
                Error('cell done');
            end;
            After := Outcome() + '; filters=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; filters=Name: y');
        Observer.Verify();
    end;

    [Test]
    procedure CopyFilters_RecTemp_SrcTemp_NoConn_Runs()
    // CLAIM: Record.CopyFilters, receiver Temp, source Temp, no connection. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Target: Record "ALT CRM Entity" temporary;
        Source: Record "ALT CRM Entity" temporary;
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Target.Name := 'rcv';
        Source.Name := 'src';
        Source.SetRange(Name, 'y');
        asserterror begin
            Target.CopyFilters(Source);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Target.GetFilters();
                Error('cell done');
            end;
            After := Outcome() + '; filters=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; filters=Name: y');
        Observer.Verify();
    end;

    [Test]
    procedure CopyFilters_RecFresh_SrcFresh_Conn_Runs()
    // CLAIM: Record.CopyFilters, receiver Fresh, source Fresh, the connection registered. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Target: Record "ALT CRM Entity";
        Source: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        asserterror begin
            Target.CopyFilters(Source);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Target.GetFilters();
                Error('cell done');
            end;
            After := Outcome() + '; filters=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; filters=');
        Observer.Verify();
    end;

    [Test]
    procedure CopyFilters_RecBound_SrcFresh_Conn_Runs()
    // CLAIM: Record.CopyFilters, receiver Bound, source Fresh, the connection registered. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Target: Record "ALT CRM Entity";
        Source: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Target.Name := 'rcv';
        Disconnect();
        Connect();
        asserterror begin
            Target.CopyFilters(Source);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Target.GetFilters();
                Error('cell done');
            end;
            After := Outcome() + '; filters=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; filters=');
        Observer.Verify();
    end;

    [Test]
    procedure CopyFilter_RecBound_SrcFresh_NoConn_RaisesArgument()
    // CLAIM: Record.CopyFilter of Name, receiver Bound, source Fresh, no connection. Predicted: the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Target: Record "ALT CRM Entity";
        Source: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Target.Name := 'rcv';
        Disconnect();
        asserterror begin
            Source.CopyFilter(Name, Target.Name);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Target.GetFilters();
                Error('cell done');
            end;
            After := Outcome() + '; filters=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.');
        Observer.Expect('after', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CopyFilter_RecFresh_SrcBound_NoConn_RaisesArgument()
    // CLAIM: Record.CopyFilter of Name, receiver Fresh, source Bound, no connection. Predicted: the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Target: Record "ALT CRM Entity";
        Source: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Source.Name := 'src';
        Source.SetRange(Name, 'y');
        Disconnect();
        asserterror begin
            Source.CopyFilter(Name, Target.Name);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Target.GetFilters();
                Error('cell done');
            end;
            After := Outcome() + '; filters=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.');
        Observer.Expect('after', '-');
        Observer.Verify();
    end;

    [Test]
    procedure CopyFilter_RecBound_SrcBound_NoConn_Runs()
    // CLAIM: Record.CopyFilter of Name, receiver Bound, source Bound, no connection. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Target: Record "ALT CRM Entity";
        Source: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Target.Name := 'rcv';
        Disconnect();
        Connect();
        Source.Name := 'src';
        Source.SetRange(Name, 'y');
        Disconnect();
        asserterror begin
            Source.CopyFilter(Name, Target.Name);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Target.GetFilters();
                Error('cell done');
            end;
            After := Outcome() + '; filters=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; filters=Name: y');
        Observer.Verify();
    end;

    [Test]
    procedure CopyFilter_RecTemp_SrcFresh_NoConn_RaisesArgument()
    // CLAIM: Record.CopyFilter of Name, receiver Temp, source Fresh, no connection. Predicted: the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Target: Record "ALT CRM Entity" temporary;
        Source: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Target.Name := 'rcv';
        asserterror begin
            Source.CopyFilter(Name, Target.Name);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Target.GetFilters();
                Error('cell done');
            end;
            After := Outcome() + '; filters=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.');
        Observer.Expect('after', '-');
        Observer.Verify();
    end;

    [Test]
    procedure S_SetRecFilter_Runs()
    // CLAIM: No connection, a bound record: SetRecFilter, then HasFilter. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.Name := 'x';
        Disconnect();
        asserterror begin
            Bound.SetRecFilter();
            Held := Format(Bound.HasFilter());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure S_GetView_Observed()
    // CLAIM: No connection, a bound record: GetView. Observed, no prediction.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.Name := 'x';
        Disconnect();
        asserterror begin
            Held := Bound.GetView();
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Finish();
    end;

    [Test]
    procedure S_SetView_Runs()
    // CLAIM: No connection, a bound record: SetView of the empty view. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.Name := 'x';
        Disconnect();
        asserterror begin
            Bound.SetView('');
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Verify();
    end;

    [Test]
    procedure S_GetPosition_Observed()
    // CLAIM: No connection, a bound record: GetPosition. Observed, no prediction.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.Name := 'x';
        Disconnect();
        asserterror begin
            Held := Bound.GetPosition();
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Finish();
    end;

    [Test]
    procedure S_SetPosition_Runs()
    // CLAIM: No connection, a bound record: SetPosition of a position read while connected. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Position: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.Name := 'x';
        Position := Bound.GetPosition();
        Disconnect();
        asserterror begin
            Bound.SetPosition(Position);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Verify();
    end;

    [Test]
    procedure S_GetFilter_Runs()
    // CLAIM: No connection, a bound record: GetFilter after a SetRange made while connected. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.Name := 'x';
        Bound.SetRange(Name, 'y');
        Disconnect();
        asserterror begin
            Held := Bound.GetFilter(Name);
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=y');
        Observer.Verify();
    end;

    [Test]
    procedure S_GetRangeMin_Runs()
    // CLAIM: No connection, a bound record: GetRangeMin after a SetRange made while connected. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.Name := 'x';
        Bound.SetRange(Name, 'y');
        Disconnect();
        asserterror begin
            Held := Bound.GetRangeMin(Name);
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=y');
        Observer.Verify();
    end;

    [Test]
    procedure S_FilterGroup_Runs()
    // CLAIM: No connection, a bound record: FilterGroup set and read. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.Name := 'x';
        Disconnect();
        asserterror begin
            Bound.FilterGroup(2);
            Held := Format(Bound.FilterGroup());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        Observer.Verify();
    end;

    [Test]
    procedure S_CurrentKey_Observed()
    // CLAIM: No connection, a bound record: CurrentKey. Observed, no prediction.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.Name := 'x';
        Disconnect();
        asserterror begin
            Held := Bound.CurrentKey();
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Finish();
    end;

    [Test]
    procedure S_Ascending_Runs()
    // CLAIM: No connection, a bound record: Ascending. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.Name := 'x';
        Disconnect();
        asserterror begin
            Held := Format(Bound.Ascending());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure S_FieldActive_Runs()
    // CLAIM: No connection, a bound record: FieldActive of Name. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.Name := 'x';
        Disconnect();
        asserterror begin
            Held := Format(Bound.FieldActive(Name));
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure S_Mark_Runs()
    // CLAIM: No connection, a bound record: Mark. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.Name := 'x';
        Disconnect();
        asserterror begin
            Bound.Mark(true);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Verify();
    end;

    [Test]
    procedure S_MarkedOnly_Runs()
    // CLAIM: No connection, a bound record: MarkedOnly. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.Name := 'x';
        Disconnect();
        asserterror begin
            Bound.MarkedOnly(true);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Verify();
    end;

    [Test]
    procedure S_ClearMarks_Runs()
    // CLAIM: No connection, a bound record: ClearMarks. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.Name := 'x';
        Disconnect();
        asserterror begin
            Bound.ClearMarks();
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Verify();
    end;

    [Test]
    procedure S_IsTemporary_Runs()
    // CLAIM: No connection, a bound record: IsTemporary. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.Name := 'x';
        Disconnect();
        asserterror begin
            Held := Format(Bound.IsTemporary());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=No');
        Observer.Verify();
    end;

    [Test]
    procedure S_TableName_Runs()
    // CLAIM: No connection, a bound record: TableName. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.Name := 'x';
        Disconnect();
        asserterror begin
            Held := Bound.TableName();
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=ALT CRM Entity');
        Observer.Verify();
    end;

    [Test]
    procedure S_FieldName_Runs()
    // CLAIM: No connection, a bound record: FieldName of Name. Predicted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.Name := 'x';
        Disconnect();
        asserterror begin
            Held := Bound.FieldName(Name);
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Name');
        Observer.Verify();
    end;

    // Every test starts here: at the end no connection.
    local procedure Initialize()
    begin
        if HasTableConnection(TableConnectionType::CRM, 'LTCRR') then
            Disconnect();
        ClearLastError();
    end;

    local procedure Connect()
    begin
        RegisterTableConnection(TableConnectionType::CRM, 'LTCRR', '@@test@@');
        SetDefaultTableConnection(TableConnectionType::CRM, 'LTCRR');
    end;

    local procedure Disconnect()
    begin
        UnregisterTableConnection(TableConnectionType::CRM, 'LTCRR');
    end;

    local procedure SetNameRange(var Ref: RecordRef)
    var
        FieldRef: FieldRef;
    begin
        FieldRef := Ref.Field(2);
        FieldRef.SetRange('y');
    end;

    local procedure Outcome(): Text
    begin
        if GetLastErrorText() = 'cell done' then
            exit('raised=No; code=; text=');
        exit('raised=Yes; code=' + GetLastErrorCode() + '; text=' + GetLastErrorText());
    end;
}
