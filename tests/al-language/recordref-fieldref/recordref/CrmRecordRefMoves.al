// Probe: a record of a table with TableType = CRM through RecordRef and FieldRef, Record.CopyFilters, and the Record methods that
//   CrmRecordMoveOrder.al does not have (AL Runner issue 10886, AL Runner pull request 11232)
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-copy-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); shared tables "ALT CRM Entity" (60291) and "ALT Base" (60007); test codeunit 59332
// The test connection is '@@test@@', registered and default. A stored record is Fresh (never used) or Bound (Name set while connected, the
//   connection then unregistered); Temp is temporary. RefBound has taken a bound record by GetTable, RefTemp a temporary one, RefOpened was
//   only opened on the table while connected. "No connection" means none is registered at the measured statement. Every cell uses local
//   variables.
// Readings: 'reading' is whether the measured statement raised, the error code and text, and for some cells a value; 'after' is what is
//   read from the receiver after a run (for the copy cells the name and temporary state), or - when the statement raised.
// MEASURED by an earlier run of this pull request, the same on BC 27.5, 28.5 and 29.0: every reading here except the ones named
//   below. RecordRef.Copy behaves as Record.Copy: a source never used needs the connection, and that error comes before the ShareTable
//   error; everything else runs without a connection, ShareTable true raises unless both are temporary, and the receiver keeps its own
//   temporary state. Every method of a RecordRef or FieldRef and every Record method here that reads no row runs on an open record;
//   Validate and Modify raise. CopyFilters and CopyFilter need the connection when either side is a stored record never used. SetAscending
//   and GetAscending of a field outside the current key raise. CopyFilter between the CRM table and the ordinary table "ALT Base" (60007,
//   field Name) follows the same rule.
// A field value read through a RecordRef opened or filled while connected is pinned by R1_ReadFieldAfterGetTable_Runs and
//   R5_ReadFieldAfterOpen_Runs of CrmRecordMoveOrder.al (corpus pull request 2581). Cells that insert rows leave no row behind for a later
//   codeunit: a registration starts empty (G6_CountFreshAfterReregister_CountsZero_Runs of CrmRecordMoveOrder.al) and every test
//   unregisters.
// PREDICTED, not measured yet: the after readings of RecordRef_SetView_Bound_Runs, RecordRef_SetPosition_Bound_Runs,
//   FieldRef_Value_BoundWrite_Runs, FieldRef_SetRange_Bound_Runs, FieldRef_SetFilter_Bound_Runs, RecordRef_Init_Opened_Runs,
//   FieldRef_SetRange_Opened_Runs, FieldRef_SetFilter_Opened_Runs, RecordRef_Mark_Bound_Runs, RecordRef_MarkedOnly_Bound_Runs,
//   Record_SetView_Bound_Runs, Record_SetPosition_Bound_Runs, Record_Mark_Bound_Runs, Record_MarkedOnly_Bound_Runs,
//   Record_SetView_Connected_Runs, Record_SetPosition_Connected_Runs, Record_SetAscending_BoundKey_Runs,
//   Record_SetAscending_ConnectedKey_Runs.
// Also predicted, because the state before the call changed: the reading of RecordRef_SetView_Bound_Runs, Record_SetView_Bound_Runs,
//   Record_SetView_Connected_Runs, RecordRef_SetPosition_Bound_Runs, Record_SetPosition_Bound_Runs, Record_SetPosition_Connected_Runs,
//   RecordRef_Init_Opened_Runs.
// BC versions: 27, 28, 29 by CI

codeunit 59332 "REC CrmRefMove Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure RecordRef_Copy_RefBound_FromRefBound_NoConn_ShareOmitted_Runs()
    // CLAIM: RecordRef.Copy, receiver RefBound, source RefBound, no connection, ShareTable omitted. No error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefBound_FromRefBound_NoConn_ShareTrue_RaisesShareError()
    // CLAIM: RecordRef.Copy, receiver RefBound, source RefBound, no connection, ShareTable true. Raises the ShareTable error.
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
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=The COPY function can only be used with the shareTable argument set to true if both records are temporary.');
        Observer.Expect('after', '-');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefBound_FromRefBound_Conn_ShareOmitted_Runs()
    // CLAIM: RecordRef.Copy, receiver RefBound, source RefBound, the connection registered, ShareTable omitted. No error.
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
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; name=src; temporary=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefBound_FromRefBound_Conn_ShareTrue_RaisesShareError()
    // CLAIM: RecordRef.Copy, receiver RefBound, source RefBound, the connection registered, ShareTable true. Raises the ShareTable error.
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
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=The COPY function can only be used with the shareTable argument set to true if both records are temporary.');
        Observer.Expect('after', '-');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefBound_FromRefTemp_NoConn_ShareOmitted_Runs()
    // CLAIM: RecordRef.Copy, receiver RefBound, source RefTemp, no connection, ShareTable omitted. No error.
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
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; name=src; temporary=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefBound_FromRefTemp_NoConn_ShareTrue_RaisesShareError()
    // CLAIM: RecordRef.Copy, receiver RefBound, source RefTemp, no connection, ShareTable true. Raises the ShareTable error.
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
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=The COPY function can only be used with the shareTable argument set to true if both records are temporary.');
        Observer.Expect('after', '-');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefBound_FromRefTemp_Conn_ShareOmitted_Runs()
    // CLAIM: RecordRef.Copy, receiver RefBound, source RefTemp, the connection registered, ShareTable omitted. No error.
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
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; name=src; temporary=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefBound_FromRefTemp_Conn_ShareTrue_RaisesShareError()
    // CLAIM: RecordRef.Copy, receiver RefBound, source RefTemp, the connection registered, ShareTable true. Raises the ShareTable error.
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
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=The COPY function can only be used with the shareTable argument set to true if both records are temporary.');
        Observer.Expect('after', '-');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefBound_FromRefOpened_NoConn_ShareOmitted_Runs()
    // CLAIM: RecordRef.Copy, receiver RefBound, source RefOpened, no connection, ShareTable omitted. No error.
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
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; name=; temporary=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefBound_FromRefOpened_NoConn_ShareTrue_RaisesShareError()
    // CLAIM: RecordRef.Copy, receiver RefBound, source RefOpened, no connection, ShareTable true. Raises the ShareTable error.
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
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=The COPY function can only be used with the shareTable argument set to true if both records are temporary.');
        Observer.Expect('after', '-');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefBound_FromRefOpened_Conn_ShareOmitted_Runs()
    // CLAIM: RecordRef.Copy, receiver RefBound, source RefOpened, the connection registered, ShareTable omitted. No error.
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
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; name=; temporary=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefBound_FromRefOpened_Conn_ShareTrue_RaisesShareError()
    // CLAIM: RecordRef.Copy, receiver RefBound, source RefOpened, the connection registered, ShareTable true. Raises the ShareTable error.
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
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=The COPY function can only be used with the shareTable argument set to true if both records are temporary.');
        Observer.Expect('after', '-');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefBound_FromFresh_NoConn_ShareOmitted_RaisesArgument()
    // CLAIM: RecordRef.Copy, receiver RefBound, source a fresh record, no connection, ShareTable omitted. Raises the connection error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefBound_FromFresh_NoConn_ShareTrue_RaisesArgument()
    // CLAIM: RecordRef.Copy, receiver RefBound, source a fresh record, no connection, ShareTable true. Raises the connection error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefBound_FromFresh_Conn_ShareOmitted_Runs()
    // CLAIM: RecordRef.Copy, receiver RefBound, source a fresh record, the connection registered, ShareTable omitted. No error.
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
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; name=; temporary=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefBound_FromFresh_Conn_ShareTrue_RaisesShareError()
    // CLAIM: RecordRef.Copy, receiver RefBound, source a fresh record, the connection registered, ShareTable true. Raises the ShareTable
    //   error.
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
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=The COPY function can only be used with the shareTable argument set to true if both records are temporary.');
        Observer.Expect('after', '-');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefBound_FromBound_NoConn_ShareOmitted_Runs()
    // CLAIM: RecordRef.Copy, receiver RefBound, source a bound record, no connection, ShareTable omitted. No error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefBound_FromBound_NoConn_ShareTrue_RaisesShareError()
    // CLAIM: RecordRef.Copy, receiver RefBound, source a bound record, no connection, ShareTable true. Raises the ShareTable error.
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
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=The COPY function can only be used with the shareTable argument set to true if both records are temporary.');
        Observer.Expect('after', '-');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefBound_FromBound_Conn_ShareOmitted_Runs()
    // CLAIM: RecordRef.Copy, receiver RefBound, source a bound record, the connection registered, ShareTable omitted. No error.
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
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; name=src; temporary=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefBound_FromBound_Conn_ShareTrue_RaisesShareError()
    // CLAIM: RecordRef.Copy, receiver RefBound, source a bound record, the connection registered, ShareTable true. Raises the ShareTable
    //   error.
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
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=The COPY function can only be used with the shareTable argument set to true if both records are temporary.');
        Observer.Expect('after', '-');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefBound_FromTemp_NoConn_ShareOmitted_Runs()
    // CLAIM: RecordRef.Copy, receiver RefBound, source a temporary record, no connection, ShareTable omitted. No error.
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
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; name=src; temporary=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefBound_FromTemp_NoConn_ShareTrue_RaisesShareError()
    // CLAIM: RecordRef.Copy, receiver RefBound, source a temporary record, no connection, ShareTable true. Raises the ShareTable error.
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
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=The COPY function can only be used with the shareTable argument set to true if both records are temporary.');
        Observer.Expect('after', '-');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefBound_FromTemp_Conn_ShareOmitted_Runs()
    // CLAIM: RecordRef.Copy, receiver RefBound, source a temporary record, the connection registered, ShareTable omitted. No error.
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
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; name=src; temporary=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefBound_FromTemp_Conn_ShareTrue_RaisesShareError()
    // CLAIM: RecordRef.Copy, receiver RefBound, source a temporary record, the connection registered, ShareTable true. Raises the
    //   ShareTable error.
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
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=The COPY function can only be used with the shareTable argument set to true if both records are temporary.');
        Observer.Expect('after', '-');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefTemp_FromRefBound_NoConn_ShareOmitted_Runs()
    // CLAIM: RecordRef.Copy, receiver RefTemp, source RefBound, no connection, ShareTable omitted. No error.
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
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; name=src; temporary=Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefTemp_FromRefBound_NoConn_ShareTrue_RaisesShareError()
    // CLAIM: RecordRef.Copy, receiver RefTemp, source RefBound, no connection, ShareTable true. Raises the ShareTable error.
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
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=The COPY function can only be used with the shareTable argument set to true if both records are temporary.');
        Observer.Expect('after', '-');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefTemp_FromRefBound_Conn_ShareOmitted_Runs()
    // CLAIM: RecordRef.Copy, receiver RefTemp, source RefBound, the connection registered, ShareTable omitted. No error.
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
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; name=src; temporary=Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefTemp_FromRefBound_Conn_ShareTrue_RaisesShareError()
    // CLAIM: RecordRef.Copy, receiver RefTemp, source RefBound, the connection registered, ShareTable true. Raises the ShareTable error.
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
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=The COPY function can only be used with the shareTable argument set to true if both records are temporary.');
        Observer.Expect('after', '-');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefTemp_FromRefTemp_NoConn_ShareOmitted_Runs()
    // CLAIM: RecordRef.Copy, receiver RefTemp, source RefTemp, no connection, ShareTable omitted. No error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefTemp_FromRefTemp_NoConn_ShareTrue_Runs()
    // CLAIM: RecordRef.Copy, receiver RefTemp, source RefTemp, no connection, ShareTable true. No error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefTemp_FromRefTemp_Conn_ShareOmitted_Runs()
    // CLAIM: RecordRef.Copy, receiver RefTemp, source RefTemp, the connection registered, ShareTable omitted. No error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefTemp_FromRefTemp_Conn_ShareTrue_Runs()
    // CLAIM: RecordRef.Copy, receiver RefTemp, source RefTemp, the connection registered, ShareTable true. No error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefTemp_FromRefOpened_NoConn_ShareOmitted_Runs()
    // CLAIM: RecordRef.Copy, receiver RefTemp, source RefOpened, no connection, ShareTable omitted. No error.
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
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; name=; temporary=Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefTemp_FromRefOpened_NoConn_ShareTrue_RaisesShareError()
    // CLAIM: RecordRef.Copy, receiver RefTemp, source RefOpened, no connection, ShareTable true. Raises the ShareTable error.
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
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=The COPY function can only be used with the shareTable argument set to true if both records are temporary.');
        Observer.Expect('after', '-');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefTemp_FromRefOpened_Conn_ShareOmitted_Runs()
    // CLAIM: RecordRef.Copy, receiver RefTemp, source RefOpened, the connection registered, ShareTable omitted. No error.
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
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; name=; temporary=Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefTemp_FromRefOpened_Conn_ShareTrue_RaisesShareError()
    // CLAIM: RecordRef.Copy, receiver RefTemp, source RefOpened, the connection registered, ShareTable true. Raises the ShareTable error.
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
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=The COPY function can only be used with the shareTable argument set to true if both records are temporary.');
        Observer.Expect('after', '-');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefTemp_FromFresh_NoConn_ShareOmitted_RaisesArgument()
    // CLAIM: RecordRef.Copy, receiver RefTemp, source a fresh record, no connection, ShareTable omitted. Raises the connection error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefTemp_FromFresh_NoConn_ShareTrue_RaisesArgument()
    // CLAIM: RecordRef.Copy, receiver RefTemp, source a fresh record, no connection, ShareTable true. Raises the connection error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefTemp_FromFresh_Conn_ShareOmitted_Runs()
    // CLAIM: RecordRef.Copy, receiver RefTemp, source a fresh record, the connection registered, ShareTable omitted. No error.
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
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; name=; temporary=Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefTemp_FromFresh_Conn_ShareTrue_RaisesShareError()
    // CLAIM: RecordRef.Copy, receiver RefTemp, source a fresh record, the connection registered, ShareTable true. Raises the ShareTable
    //   error.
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
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=The COPY function can only be used with the shareTable argument set to true if both records are temporary.');
        Observer.Expect('after', '-');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefTemp_FromBound_NoConn_ShareOmitted_Runs()
    // CLAIM: RecordRef.Copy, receiver RefTemp, source a bound record, no connection, ShareTable omitted. No error.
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
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; name=src; temporary=Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefTemp_FromBound_NoConn_ShareTrue_RaisesShareError()
    // CLAIM: RecordRef.Copy, receiver RefTemp, source a bound record, no connection, ShareTable true. Raises the ShareTable error.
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
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=The COPY function can only be used with the shareTable argument set to true if both records are temporary.');
        Observer.Expect('after', '-');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefTemp_FromBound_Conn_ShareOmitted_Runs()
    // CLAIM: RecordRef.Copy, receiver RefTemp, source a bound record, the connection registered, ShareTable omitted. No error.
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
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; name=src; temporary=Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefTemp_FromBound_Conn_ShareTrue_RaisesShareError()
    // CLAIM: RecordRef.Copy, receiver RefTemp, source a bound record, the connection registered, ShareTable true. Raises the ShareTable
    //   error.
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
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=The COPY function can only be used with the shareTable argument set to true if both records are temporary.');
        Observer.Expect('after', '-');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefTemp_FromTemp_NoConn_ShareOmitted_Runs()
    // CLAIM: RecordRef.Copy, receiver RefTemp, source a temporary record, no connection, ShareTable omitted. No error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefTemp_FromTemp_NoConn_ShareTrue_Runs()
    // CLAIM: RecordRef.Copy, receiver RefTemp, source a temporary record, no connection, ShareTable true. No error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefTemp_FromTemp_Conn_ShareOmitted_Runs()
    // CLAIM: RecordRef.Copy, receiver RefTemp, source a temporary record, the connection registered, ShareTable omitted. No error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefTemp_FromTemp_Conn_ShareTrue_Runs()
    // CLAIM: RecordRef.Copy, receiver RefTemp, source a temporary record, the connection registered, ShareTable true. No error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefOpened_FromRefBound_NoConn_ShareOmitted_Runs()
    // CLAIM: RecordRef.Copy, receiver RefOpened, source RefBound, no connection, ShareTable omitted. No error.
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
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; name=src; temporary=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefOpened_FromRefBound_NoConn_ShareTrue_RaisesShareError()
    // CLAIM: RecordRef.Copy, receiver RefOpened, source RefBound, no connection, ShareTable true. Raises the ShareTable error.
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
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=The COPY function can only be used with the shareTable argument set to true if both records are temporary.');
        Observer.Expect('after', '-');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefOpened_FromRefBound_Conn_ShareOmitted_Runs()
    // CLAIM: RecordRef.Copy, receiver RefOpened, source RefBound, the connection registered, ShareTable omitted. No error.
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
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; name=src; temporary=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefOpened_FromRefBound_Conn_ShareTrue_RaisesShareError()
    // CLAIM: RecordRef.Copy, receiver RefOpened, source RefBound, the connection registered, ShareTable true. Raises the ShareTable error.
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
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=The COPY function can only be used with the shareTable argument set to true if both records are temporary.');
        Observer.Expect('after', '-');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefOpened_FromRefTemp_NoConn_ShareOmitted_Runs()
    // CLAIM: RecordRef.Copy, receiver RefOpened, source RefTemp, no connection, ShareTable omitted. No error.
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
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; name=src; temporary=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefOpened_FromRefTemp_NoConn_ShareTrue_RaisesShareError()
    // CLAIM: RecordRef.Copy, receiver RefOpened, source RefTemp, no connection, ShareTable true. Raises the ShareTable error.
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
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=The COPY function can only be used with the shareTable argument set to true if both records are temporary.');
        Observer.Expect('after', '-');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefOpened_FromRefTemp_Conn_ShareOmitted_Runs()
    // CLAIM: RecordRef.Copy, receiver RefOpened, source RefTemp, the connection registered, ShareTable omitted. No error.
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
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; name=src; temporary=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefOpened_FromRefTemp_Conn_ShareTrue_RaisesShareError()
    // CLAIM: RecordRef.Copy, receiver RefOpened, source RefTemp, the connection registered, ShareTable true. Raises the ShareTable error.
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
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=The COPY function can only be used with the shareTable argument set to true if both records are temporary.');
        Observer.Expect('after', '-');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefOpened_FromRefOpened_NoConn_ShareOmitted_Runs()
    // CLAIM: RecordRef.Copy, receiver RefOpened, source RefOpened, no connection, ShareTable omitted. No error.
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
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; name=; temporary=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefOpened_FromRefOpened_NoConn_ShareTrue_RaisesShareError()
    // CLAIM: RecordRef.Copy, receiver RefOpened, source RefOpened, no connection, ShareTable true. Raises the ShareTable error.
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
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=The COPY function can only be used with the shareTable argument set to true if both records are temporary.');
        Observer.Expect('after', '-');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefOpened_FromRefOpened_Conn_ShareOmitted_Runs()
    // CLAIM: RecordRef.Copy, receiver RefOpened, source RefOpened, the connection registered, ShareTable omitted. No error.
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
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; name=; temporary=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefOpened_FromRefOpened_Conn_ShareTrue_RaisesShareError()
    // CLAIM: RecordRef.Copy, receiver RefOpened, source RefOpened, the connection registered, ShareTable true. Raises the ShareTable error.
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
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=The COPY function can only be used with the shareTable argument set to true if both records are temporary.');
        Observer.Expect('after', '-');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefOpened_FromFresh_NoConn_ShareOmitted_RaisesArgument()
    // CLAIM: RecordRef.Copy, receiver RefOpened, source a fresh record, no connection, ShareTable omitted. Raises the connection error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefOpened_FromFresh_NoConn_ShareTrue_RaisesArgument()
    // CLAIM: RecordRef.Copy, receiver RefOpened, source a fresh record, no connection, ShareTable true. Raises the connection error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefOpened_FromFresh_Conn_ShareOmitted_Runs()
    // CLAIM: RecordRef.Copy, receiver RefOpened, source a fresh record, the connection registered, ShareTable omitted. No error.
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
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; name=; temporary=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefOpened_FromFresh_Conn_ShareTrue_RaisesShareError()
    // CLAIM: RecordRef.Copy, receiver RefOpened, source a fresh record, the connection registered, ShareTable true. Raises the ShareTable
    //   error.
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
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=The COPY function can only be used with the shareTable argument set to true if both records are temporary.');
        Observer.Expect('after', '-');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefOpened_FromBound_NoConn_ShareOmitted_Runs()
    // CLAIM: RecordRef.Copy, receiver RefOpened, source a bound record, no connection, ShareTable omitted. No error.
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
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; name=src; temporary=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefOpened_FromBound_NoConn_ShareTrue_RaisesShareError()
    // CLAIM: RecordRef.Copy, receiver RefOpened, source a bound record, no connection, ShareTable true. Raises the ShareTable error.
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
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=The COPY function can only be used with the shareTable argument set to true if both records are temporary.');
        Observer.Expect('after', '-');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefOpened_FromBound_Conn_ShareOmitted_Runs()
    // CLAIM: RecordRef.Copy, receiver RefOpened, source a bound record, the connection registered, ShareTable omitted. No error.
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
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; name=src; temporary=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefOpened_FromBound_Conn_ShareTrue_RaisesShareError()
    // CLAIM: RecordRef.Copy, receiver RefOpened, source a bound record, the connection registered, ShareTable true. Raises the ShareTable
    //   error.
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
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=The COPY function can only be used with the shareTable argument set to true if both records are temporary.');
        Observer.Expect('after', '-');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefOpened_FromTemp_NoConn_ShareOmitted_Runs()
    // CLAIM: RecordRef.Copy, receiver RefOpened, source a temporary record, no connection, ShareTable omitted. No error.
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
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; name=src; temporary=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefOpened_FromTemp_NoConn_ShareTrue_RaisesShareError()
    // CLAIM: RecordRef.Copy, receiver RefOpened, source a temporary record, no connection, ShareTable true. Raises the ShareTable error.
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
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=The COPY function can only be used with the shareTable argument set to true if both records are temporary.');
        Observer.Expect('after', '-');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefOpened_FromTemp_Conn_ShareOmitted_Runs()
    // CLAIM: RecordRef.Copy, receiver RefOpened, source a temporary record, the connection registered, ShareTable omitted. No error.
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
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; name=src; temporary=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Copy_RefOpened_FromTemp_Conn_ShareTrue_RaisesShareError()
    // CLAIM: RecordRef.Copy, receiver RefOpened, source a temporary record, the connection registered, ShareTable true. Raises the
    //   ShareTable error.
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
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=The COPY function can only be used with the shareTable argument set to true if both records are temporary.');
        Observer.Expect('after', '-');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Init_Bound_Runs()
    // CLAIM: No connection, RefBound: Init, then Field(2).Value. No error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Reset_Bound_Runs()
    // CLAIM: No connection, RefBound: Reset, then Field(2).Value. No error. Control: R2_ResetAfterGetTable_Runs of CrmRecordMoveOrder.al
    //   (corpus pull request 2581) has the same Reset; this cell also reads the field.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_SetRecFilter_Bound_Runs()
    // CLAIM: No connection, RefBound: SetRecFilter, then HasFilter. No error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_GetFilters_Bound_Runs()
    // CLAIM: No connection, RefBound: GetFilters. No error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_HasFilter_Bound_Runs()
    // CLAIM: No connection, RefBound: HasFilter. No error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_GetView_Bound_Runs()
    // CLAIM: No connection, RefBound: GetView. No error.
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
        Observer.Expect('reading', 'raised=No; code=; text=; value=VERSION(1) SORTING(Entity Id)');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_SetView_Bound_Runs()
    // CLAIM: No connection, RefBound, a filter on Name set before: SetView of the empty view. No error. The view read back has no filter.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "ALT CRM Entity";
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Row.Name := 'x';
        Ref.GetTable(Row);
        SetNameRange(Ref);
        Disconnect();
        asserterror begin
            Ref.SetView('');
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := Ref.GetView();
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; value=VERSION(1) SORTING(Entity Id)');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_GetPosition_Bound_Runs()
    // CLAIM: No connection, RefBound: GetPosition. No error.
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
        Observer.Expect('reading', 'raised=No; code=; text=; value=Entity Id=CONST({00000000-0000-0000-0000-000000000000})');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_SetPosition_Bound_Runs()
    // CLAIM: No connection, RefBound: SetPosition of a position with a fixed Guid, read before the key was set back to the empty Guid. No
    //   error. The position read back has the fixed Guid.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Position: Text;
        FixedId: Guid;
        EmptyId: Guid;
        Row: Record "ALT CRM Entity";
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Row.Name := 'x';
        Evaluate(FixedId, '{11111111-1111-1111-1111-111111111111}');
        Row.EntityId := FixedId;
        Ref.GetTable(Row);
        Position := Ref.GetPosition();
        Ref.Field(1).Value := EmptyId;
        Disconnect();
        asserterror begin
            Ref.SetPosition(Position);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := Ref.GetPosition();
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; value=Entity Id=CONST({11111111-1111-1111-1111-111111111111})');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_RecordId_Bound_Runs()
    // CLAIM: No connection, RefBound: the text of RecordId. No error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_CurrentKeyIndex_BoundRead_Runs()
    // CLAIM: No connection, RefBound: a read of CurrentKeyIndex. No error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_CurrentKeyIndex_BoundWrite_Runs()
    // CLAIM: No connection, RefBound: a write of CurrentKeyIndex. No error. The table has one key, so no read-back could tell whether the
    //   write did anything.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Caption_Bound_Runs()
    // CLAIM: No connection, RefBound: Caption. No error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Name_Bound_Runs()
    // CLAIM: No connection, RefBound: Name. No error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Number_Bound_Runs()
    // CLAIM: No connection, RefBound: Number. No error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_FieldCount_Bound_Runs()
    // CLAIM: No connection, RefBound: FieldCount. No error.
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
        Observer.Expect('reading', 'raised=No; code=; text=; value=3');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_KeyCount_Bound_Runs()
    // CLAIM: No connection, RefBound: KeyCount. No error.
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
        Observer.Expect('reading', 'raised=No; code=; text=; value=1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure FieldRef_Value_BoundWrite_Runs()
    // CLAIM: No connection, RefBound: Field(2).Value write. No error. The value set is then read back.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "ALT CRM Entity";
        Reading: Text;
        Back: Text;
        After: Text;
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
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := Format(Ref.Field(2).Value);
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; value=z');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure FieldRef_SetRange_Bound_Runs()
    // CLAIM: No connection, RefBound: FieldRef.SetRange. No error. The value set is then read back.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        FieldRef: FieldRef;
        Row: Record "ALT CRM Entity";
        Reading: Text;
        Back: Text;
        After: Text;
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
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := Ref.GetFilters();
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; value=Name: y');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure FieldRef_SetFilter_Bound_Runs()
    // CLAIM: No connection, RefBound: FieldRef.SetFilter. No error. The value set is then read back.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        FieldRef: FieldRef;
        Row: Record "ALT CRM Entity";
        Reading: Text;
        Back: Text;
        After: Text;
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
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := Ref.GetFilters();
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; value=Name: y');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure FieldRef_GetFilter_Bound_Runs()
    // CLAIM: No connection, RefBound: FieldRef.GetFilter after a SetRange made while connected. No error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure FieldRef_GetRangeMin_Bound_Runs()
    // CLAIM: No connection, RefBound: FieldRef.GetRangeMin after a SetRange made while connected. No error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure FieldRef_TestField_Bound_Runs()
    // CLAIM: No connection, RefBound: FieldRef.TestField with the value held. No error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure FieldRef_Caption_Bound_Runs()
    // CLAIM: No connection, RefBound: FieldRef.Caption. No error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure FieldRef_Name_Bound_Runs()
    // CLAIM: No connection, RefBound: FieldRef.Name. No error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure FieldRef_Validate_Bound_RaisesArgument()
    // CLAIM: No connection, RefBound: FieldRef.Validate. Raises the connection error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Modify_Bound_RaisesArgument()
    // CLAIM: No connection, RefBound: Modify. Raises the connection error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Clear_BoundThenNumber_Runs()
    // CLAIM: No connection, RefBound: Clear of the RecordRef, then Number. No error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Close_Bound_Runs()
    // CLAIM: No connection, RefBound: Close. No error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Init_Opened_Runs()
    // CLAIM: No connection, RefOpened, 'x' written to field 2 before: Init. No error. The field read back is empty.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Ref.Open(Database::"ALT CRM Entity");
        Ref.Field(2).Value := 'x';
        Disconnect();
        asserterror begin
            Ref.Init();
            Error('cell done');
        end;
        Reading := Outcome();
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
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; value=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure FieldRef_SetRange_Opened_Runs()
    // CLAIM: No connection, RefOpened: FieldRef.SetRange. No error. The value set is then read back.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        FieldRef: FieldRef;
        Reading: Text;
        Back: Text;
        After: Text;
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
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := Ref.GetFilters();
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; value=Name: y');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure FieldRef_SetFilter_Opened_Runs()
    // CLAIM: No connection, RefOpened: FieldRef.SetFilter. No error. The value set is then read back.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        FieldRef: FieldRef;
        Reading: Text;
        Back: Text;
        After: Text;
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
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := Ref.GetFilters();
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; value=Name: y');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure FieldRef_TestField_Opened_Runs()
    // CLAIM: No connection, RefOpened: FieldRef.TestField with the empty text. No error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_CopyFilters_Fresh_FromFresh_NoConn_RaisesArgument()
    // CLAIM: Record.CopyFilters, receiver Fresh, source Fresh, no connection. Raises the connection error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_CopyFilters_Fresh_FromBound_NoConn_RaisesArgument()
    // CLAIM: Record.CopyFilters, receiver Fresh, source Bound, no connection. Raises the connection error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_CopyFilters_Fresh_FromTemp_NoConn_RaisesArgument()
    // CLAIM: Record.CopyFilters, receiver Fresh, source Temp, no connection. Raises the connection error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_CopyFilters_Bound_FromFresh_NoConn_RaisesArgument()
    // CLAIM: Record.CopyFilters, receiver Bound, source Fresh, no connection. Raises the connection error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_CopyFilters_Bound_FromBound_NoConn_Runs()
    // CLAIM: Record.CopyFilters, receiver Bound, source Bound, no connection. No error. Control: C22_CopyFilters_Runs of
    //   CrmRecordMoveOrder.al (corpus pull request 2581) has the same move without a filter; this cell also reads that the filter arrives.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_CopyFilters_Bound_FromTemp_NoConn_Runs()
    // CLAIM: Record.CopyFilters, receiver Bound, source Temp, no connection. No error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_CopyFilters_Temp_FromFresh_NoConn_RaisesArgument()
    // CLAIM: Record.CopyFilters, receiver Temp, source Fresh, no connection. Raises the connection error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_CopyFilters_Temp_FromBound_NoConn_Runs()
    // CLAIM: Record.CopyFilters, receiver Temp, source Bound, no connection. No error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_CopyFilters_Temp_FromTemp_NoConn_Runs()
    // CLAIM: Record.CopyFilters, receiver Temp, source Temp, no connection. No error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_CopyFilters_Fresh_FromFresh_Conn_Runs()
    // CLAIM: Record.CopyFilters, receiver Fresh, source Fresh, the connection registered. No error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_CopyFilters_Bound_FromFresh_Conn_Runs()
    // CLAIM: Record.CopyFilters, receiver Bound, source Fresh, the connection registered. No error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_CopyFilter_Bound_FromFresh_NoConn_RaisesArgument()
    // CLAIM: Record.CopyFilter of Name, receiver Bound, source Fresh, no connection. Raises the connection error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_CopyFilter_Fresh_FromBound_NoConn_RaisesArgument()
    // CLAIM: Record.CopyFilter of Name, receiver Fresh, source Bound, no connection. Raises the connection error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_CopyFilter_Bound_FromBound_NoConn_Runs()
    // CLAIM: Record.CopyFilter of Name, receiver Bound, source Bound, no connection. No error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_CopyFilter_Temp_FromFresh_NoConn_RaisesArgument()
    // CLAIM: Record.CopyFilter of Name, receiver Temp, source Fresh, no connection. Raises the connection error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_CopyFilter_Fresh_FromOrdinary_RaisesArgument()
    // CLAIM: Record.CopyFilter of the Name of an ordinary record (ALT Base, filtered) to a fresh CRM record, no connection. Raises the
    //   connection error.
    var
        Observer: Codeunit "Probe Observer";
        Ordinary: Record "ALT Base";
        Fresh: Record "ALT CRM Entity";
        Reading: Text;
    begin
        Initialize();
        Ordinary.SetRange(Name, 'y');
        asserterror begin
            Ordinary.CopyFilter(Name, Fresh.Name);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_CopyFilter_Bound_FromOrdinary_Runs()
    // CLAIM: Record.CopyFilter of the Name of an ordinary record (ALT Base, filtered) to a bound CRM record, no connection. No error.
    var
        Observer: Codeunit "Probe Observer";
        Ordinary: Record "ALT Base";
        Bound: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Bound.Name := 'rcv';
        Disconnect();
        Ordinary.SetRange(Name, 'y');
        asserterror begin
            Ordinary.CopyFilter(Name, Bound.Name);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Bound.GetFilter(Name);
                Error('cell done');
            end;
            After := Outcome() + '; filter=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; filter=y');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_CopyFilter_Ordinary_FromBound_Runs()
    // CLAIM: Record.CopyFilter of the Name of a bound CRM record, filtered while connected, to an ordinary record (ALT Base), no
    //   connection. No error.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Ordinary: Record "ALT Base";
        Held: Text;
        Reading: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Bound.Name := 'src';
        Bound.SetRange(Name, 'y');
        Disconnect();
        asserterror begin
            Bound.CopyFilter(Name, Ordinary.Name);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            Held := '';
            asserterror begin
                Held := Ordinary.GetFilter(Name);
                Error('cell done');
            end;
            After := Outcome() + '; filter=' + Held;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; filter=y');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_CopyFilter_Ordinary_FromFresh_RaisesArgument()
    // CLAIM: Record.CopyFilter of the Name of a fresh CRM record to an ordinary record (ALT Base), no connection. Raises the connection
    //   error.
    var
        Observer: Codeunit "Probe Observer";
        Fresh: Record "ALT CRM Entity";
        Ordinary: Record "ALT Base";
        Reading: Text;
    begin
        Initialize();
        asserterror begin
            Fresh.CopyFilter(Name, Ordinary.Name);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetRecFilter_Bound_Runs()
    // CLAIM: No connection, a bound record: SetRecFilter, then HasFilter. No error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_GetView_Bound_Runs()
    // CLAIM: No connection, a bound record: GetView. No error.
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
        Observer.Expect('reading', 'raised=No; code=; text=; value=VERSION(1) SORTING(Entity Id)');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_Bound_Runs()
    // CLAIM: No connection, a bound record, a filter on Name set before: SetView of the empty view. No error. The view read back has no
    //   filter.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Bound.Name := 'x';
        Bound.SetRange(Name, 'y');
        Disconnect();
        asserterror begin
            Bound.SetView('');
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := Bound.GetView();
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; value=VERSION(1) SORTING(Entity Id)');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_GetPosition_Bound_Runs()
    // CLAIM: No connection, a bound record: GetPosition. No error.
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
        Observer.Expect('reading', 'raised=No; code=; text=; value=Entity Id=CONST({00000000-0000-0000-0000-000000000000})');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetPosition_Bound_Runs()
    // CLAIM: No connection, a bound record: SetPosition of a position with a fixed Guid, read before the key was set back to the empty
    //   Guid. No error. The position read back has the fixed Guid.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Position: Text;
        FixedId: Guid;
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Bound.Name := 'x';
        Evaluate(FixedId, '{11111111-1111-1111-1111-111111111111}');
        Bound.EntityId := FixedId;
        Position := Bound.GetPosition();
        Clear(Bound.EntityId);
        Disconnect();
        asserterror begin
            Bound.SetPosition(Position);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := Bound.GetPosition();
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; value=Entity Id=CONST({11111111-1111-1111-1111-111111111111})');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_GetFilter_Bound_Runs()
    // CLAIM: No connection, a bound record: GetFilter after a SetRange made while connected. No error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_GetRangeMin_Bound_Runs()
    // CLAIM: No connection, a bound record: GetRangeMin after a SetRange made while connected. No error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_FilterGroup_Bound_Runs()
    // CLAIM: No connection, a bound record: FilterGroup set and read. No error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_CurrentKey_Bound_Runs()
    // CLAIM: No connection, a bound record: CurrentKey. No error.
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
        Observer.Expect('reading', 'raised=No; code=; text=; value=Entity Id');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Ascending_BoundRead_Runs()
    // CLAIM: No connection, a bound record: Ascending. No error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_FieldActive_Bound_Runs()
    // CLAIM: No connection, a bound record: FieldActive of Name. No error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Mark_Bound_Runs()
    // CLAIM: No connection, a bound record: Mark. No error. The value set is then read back.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Reading: Text;
        Back: Text;
        After: Text;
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
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := Format(Bound.Mark());
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; value=Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_MarkedOnly_Bound_Runs()
    // CLAIM: No connection, a bound record: MarkedOnly. No error. The value set is then read back.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Reading: Text;
        Back: Text;
        After: Text;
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
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := Format(Bound.MarkedOnly());
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; value=Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_ClearMarks_Bound_Runs()
    // CLAIM: No connection, a bound record: ClearMarks. No error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_IsTemporary_Bound_Runs()
    // CLAIM: No connection, a bound record: IsTemporary. No error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_TableName_Bound_Runs()
    // CLAIM: No connection, a bound record: TableName. No error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_FieldName_Bound_Runs()
    // CLAIM: No connection, a bound record: FieldName of Name. No error.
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
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Mark_Bound_Runs()
    // CLAIM: No connection, RefBound: Mark(true). No error. The value set is then read back.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "ALT CRM Entity";
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Row.Name := 'x';
        Ref.GetTable(Row);
        Disconnect();
        asserterror begin
            Ref.Mark(true);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := Format(Ref.Mark());
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; value=Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Mark_BoundMarkThenRead_Runs()
    // CLAIM: No connection, RefBound: Mark(true), then Mark read. No error.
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
            Ref.Mark(true);
            Held := Format(Ref.Mark());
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
    procedure RecordRef_MarkedOnly_Bound_Runs()
    // CLAIM: No connection, RefBound: MarkedOnly(true). No error. The value set is then read back.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "ALT CRM Entity";
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Row.Name := 'x';
        Ref.GetTable(Row);
        Disconnect();
        asserterror begin
            Ref.MarkedOnly(true);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := Format(Ref.MarkedOnly());
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; value=Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_MarkedOnly_BoundRead_Runs()
    // CLAIM: No connection, RefBound: MarkedOnly read. No error.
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
            Held := Format(Ref.MarkedOnly());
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
    procedure RecordRef_ClearMarks_Bound_Runs()
    // CLAIM: No connection, RefBound: ClearMarks. No error.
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
            Ref.ClearMarks();
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Ascending_BoundRead_Runs()
    // CLAIM: No connection, RefBound: Ascending read. No error.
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
            Held := Format(Ref.Ascending());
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
    procedure RecordRef_Ascending_BoundWrite_Runs()
    // CLAIM: No connection, RefBound: Ascending(false), then read. No error.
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
            Ref.Ascending(false);
            Held := Format(Ref.Ascending());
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
    procedure RecordRef_CurrentKey_Bound_Runs()
    // CLAIM: No connection, RefBound: CurrentKey. No error.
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
            Held := Ref.CurrentKey();
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Entity Id');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_FilterGroup_Bound_Runs()
    // CLAIM: No connection, RefBound: FilterGroup(2), then read. No error.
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
            Ref.FilterGroup(2);
            Held := Format(Ref.FilterGroup());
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
    procedure RecordRef_FieldIndex_Bound_Runs()
    // CLAIM: No connection, RefBound: the number of FieldIndex(1). No error.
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
            Held := Format(Ref.FieldIndex(1).Number());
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
    procedure RecordRef_KeyIndex_Bound_Runs()
    // CLAIM: No connection, RefBound: the field count of KeyIndex(1). No error.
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
            Held := Format(Ref.KeyIndex(1).FieldCount());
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
    procedure RecordRef_FieldExist_Bound_Runs()
    // CLAIM: No connection, RefBound: FieldExist of field 2. No error.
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
            Held := Format(Ref.FieldExist(2));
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
    procedure FieldRef_GetRangeMax_Bound_Runs()
    // CLAIM: No connection, RefBound: FieldRef.GetRangeMax after a SetRange made while connected. No error.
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
            Held := Format(Ref.Field(2).GetRangeMax());
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=y');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_SetLoadFields_Bound_Runs()
    // CLAIM: No connection, RefBound: SetLoadFields of field 2. No error.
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
            Ref.SetLoadFields(2);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_IsTemporary_Bound_Runs()
    // CLAIM: No connection, RefBound: IsTemporary. No error.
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
            Held := Format(Ref.IsTemporary());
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
    procedure Record_Mark_BoundRead_Runs()
    // CLAIM: No connection, a bound record: Mark read. No error.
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
            Held := Format(Bound.Mark());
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
    procedure Record_MarkedOnly_BoundRead_Runs()
    // CLAIM: No connection, a bound record: MarkedOnly read. No error.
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
            Held := Format(Bound.MarkedOnly());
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
    procedure Record_Ascending_BoundWrite_Runs()
    // CLAIM: No connection, a bound record: Ascending(false), then read. No error.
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
            Bound.Ascending(false);
            Held := Format(Bound.Ascending());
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
    procedure Record_SetAscending_BoundOutsideKey_RaisesNotInSorting()
    // CLAIM: No connection, a bound record: SetAscending of Name, which is not in the current key. Raises: the field is not part of the
    //   current sorting.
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
            Bound.SetAscending(Name, false);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=DB:Ok; text=Cannot call SetAscending on field Name because it is not part of the current sorting.');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_GetAscending_BoundOutsideKey_RaisesNotInSorting()
    // CLAIM: No connection, a bound record: GetAscending of Name, which is not in the current key. Raises: the field is not part of the
    //   current sorting.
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
            Held := Format(Bound.GetAscending(Name));
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=DB:Ok; text=Cannot call GetAscending on field Name because it is not part of the current sorting.; value=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_GetRangeMax_Bound_Runs()
    // CLAIM: No connection, a bound record: GetRangeMax after a SetRange made while connected. No error.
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
            Held := Bound.GetRangeMax(Name);
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=y');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetLoadFields_Bound_Runs()
    // CLAIM: No connection, a bound record: SetLoadFields of Name. No error.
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
            Bound.SetLoadFields(Name);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_GetPosition_Connected_Runs()
    // CLAIM: A bound record, the connection still registered: GetPosition. No error.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.Name := 'x';
        asserterror begin
            Held := Bound.GetPosition();
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Entity Id=CONST({00000000-0000-0000-0000-000000000000})');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetPosition_Connected_Runs()
    // CLAIM: The connection still registered, a bound record: SetPosition of a position with a fixed Guid, read before the key was set back
    //   to the empty Guid. No error. The position read back has the fixed Guid.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Position: Text;
        FixedId: Guid;
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Bound.Name := 'x';
        Evaluate(FixedId, '{11111111-1111-1111-1111-111111111111}');
        Bound.EntityId := FixedId;
        Position := Bound.GetPosition();
        Clear(Bound.EntityId);
        asserterror begin
            Bound.SetPosition(Position);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := Bound.GetPosition();
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; value=Entity Id=CONST({11111111-1111-1111-1111-111111111111})');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_GetView_Connected_Runs()
    // CLAIM: A bound record, the connection still registered: GetView. No error.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.Name := 'x';
        asserterror begin
            Held := Bound.GetView();
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=VERSION(1) SORTING(Entity Id)');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetView_Connected_Runs()
    // CLAIM: The connection still registered, a bound record, a filter on Name set before: SetView of the empty view. No error. The view
    //   read back has no filter.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Bound.Name := 'x';
        Bound.SetRange(Name, 'y');
        asserterror begin
            Bound.SetView('');
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := Bound.GetView();
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; value=VERSION(1) SORTING(Entity Id)');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Mark_Connected_Runs()
    // CLAIM: A bound record, the connection still registered: Mark(true), then Mark read. No error.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.Name := 'x';
        asserterror begin
            Bound.Mark(true);
            Held := Format(Bound.Mark());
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
    procedure Record_MarkedOnly_Connected_Runs()
    // CLAIM: A bound record, the connection still registered: MarkedOnly(true), then MarkedOnly read. No error.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.Name := 'x';
        asserterror begin
            Bound.MarkedOnly(true);
            Held := Format(Bound.MarkedOnly());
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
    procedure Record_ClearMarks_Connected_Runs()
    // CLAIM: A bound record, the connection still registered: ClearMarks. No error.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.Name := 'x';
        asserterror begin
            Bound.ClearMarks();
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetAscending_BoundKey_Runs()
    // CLAIM: No connection, a bound record: SetAscending of the primary key field. No error. The value set is then read back.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Bound.Name := 'x';
        Disconnect();
        asserterror begin
            Bound.SetAscending(EntityId, false);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := Format(Bound.GetAscending(EntityId));
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; value=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_GetAscending_BoundKey_Runs()
    // CLAIM: No connection, a bound record: GetAscending of the primary key field. No error.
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
            Held := Format(Bound.GetAscending(EntityId));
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
    procedure Record_FieldActive_Connected_Runs()
    // CLAIM: A bound record, the connection still registered: FieldActive of Name. No error.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.Name := 'x';
        asserterror begin
            Held := Format(Bound.FieldActive(Name));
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
    procedure Record_SetAscending_ConnectedKey_Runs()
    // CLAIM: A bound record, the connection still registered: SetAscending of the primary key field. No error. The value set is then read
    //   back.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Reading: Text;
        Back: Text;
        After: Text;
    begin
        Initialize();
        Connect();
        Bound.Name := 'x';
        asserterror begin
            Bound.SetAscending(EntityId, false);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        After := '-';
        if Reading.StartsWith('raised=No') then begin
            asserterror begin
                Back := Format(Bound.GetAscending(EntityId));
                Error('cell done');
            end;
            After := Outcome() + '; value=' + Back;
        end;
        Observer.Observe('after', After);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Expect('after', 'raised=No; code=; text=; value=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_GetAscending_ConnectedKey_Runs()
    // CLAIM: A bound record, the connection still registered: GetAscending of the primary key field. No error.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.Name := 'x';
        asserterror begin
            Held := Format(Bound.GetAscending(EntityId));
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
    procedure Record_SetLoadFields_Connected_Runs()
    // CLAIM: A bound record, the connection still registered: SetLoadFields of Name. No error.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.Name := 'x';
        asserterror begin
            Bound.SetLoadFields(Name);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_MarkedOnly_ConnectedCount_Runs()
    // CLAIM: The connection registered: two rows inserted, the last one marked, MarkedOnly(true), Count. No error.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.DeleteAll();
        Bound.Name := 'one';
        Bound.Insert();
        Bound.Init();
        Clear(Bound.EntityId);
        Bound.Name := 'two';
        Bound.Insert();
        asserterror begin
            Bound.Mark(true);
            Bound.MarkedOnly(true);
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
    procedure Record_SetLoadFields_ConnectedGet_Runs()
    // CLAIM: The connection registered: a row inserted with a Name, then Get of it into another record variable that loads only Amount; its
    //   Name. No error.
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
        Bound.Name := 'loaded';
        Bound.Insert();
        asserterror begin
            Other.SetLoadFields(Amount);
            Other.Get(Bound.EntityId);
            Held := Other.Name;
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=loaded');
        LeaveDisconnected();
        Observer.Verify();
    end;


    // Every test starts here: at the end no connection.
    local procedure Initialize()
    begin
        if HasTableConnection(TableConnectionType::CRM, 'LTCRR') then
            Disconnect();
        ClearLastError();
    end;

    // Every test ends here, before Verify: no connection stays registered for the next test or codeunit.
    local procedure LeaveDisconnected()
    begin
        if HasTableConnection(TableConnectionType::CRM, 'LTCRR') then
            Disconnect();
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
