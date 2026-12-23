// Probe: where a CRM record move is checked and what goes first: events with arrays, Variant into a record, and Record.Copy (AL Runner
//   issue 10886, AL Runner pull request 11232)
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-copy-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); shared table "ALT CRM Entity" (60291); own table 59327, codeunits 59327 (log), 59328 (event
//   publisher), 59329 (subscribers), test codeunit 59330
// No CRM table connection is registered except where a cell says so (the test connection '@@test@@', registered and default).
// Readings: one value per cell: whether it raised, the error code and text, whether the subscriber or procedure ran ("-" when none ran),
//   and for the Copy cells whether the Copy line was reached and the receiver's Name afterwards. In the Copy cells the source's Name is set
//   first, for a stored source while connected (without a connection every use of a stored CRM record raises). The event cells also read
//   whether the error call stack names the subscriber.
// PREDICTED, not measured yet: every cell.
// BC versions: 27, 28, 29 by CI

// local object: an ordinary table that is not the CRM table, for the moves between different tables.
table 59327 "REC CrmOrder Other"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(2; Name; Text[100])
        {
            DataClassification = SystemMetadata;
        }
    }

    keys
    {
        key(PK; Name)
        {
            Clustered = true;
        }
    }
}

// local object: what ran; a single instance, so the called codeunits see it.
codeunit 59327 "REC CrmOrder Log"
{
    SingleInstance = true;

    var
        Ran: Text;
        Reached: Text;

    procedure Reset()
    begin
        Ran := '-';
        Reached := '-';
    end;

    procedure SetRan()
    begin
        Ran := 'Yes';
    end;

    procedure SetReached()
    begin
        Reached := 'Yes';
    end;

    procedure Reading(): Text
    begin
        exit(Ran);
    end;

    procedure ReachedReading(): Text
    begin
        exit(Reached);
    end;
}

// local object: the event publisher, one event per cell so that each cell has only its own subscriber.
codeunit 59328 "REC CrmOrder Publisher"
{
    [InternalEvent(false)]
    internal procedure OnE1(Rows: array[2] of Record "ALT CRM Entity")
    begin
    end;

    [InternalEvent(false)]
    internal procedure OnE2(Values: array[2] of Variant)
    begin
    end;

    [InternalEvent(false)]
    internal procedure OnE3(Values: array[2] of Variant)
    begin
    end;

    [InternalEvent(false)]
    internal procedure OnE4(var Rows: array[2] of Record "ALT CRM Entity")
    begin
    end;

    [InternalEvent(false)]
    internal procedure OnE5(var Values: array[2] of Variant)
    begin
    end;

    [InternalEvent(false)]
    internal procedure OnE6(Row: Record "ALT CRM Entity")
    begin
    end;

    [InternalEvent(false)]
    internal procedure OnE7(Value: Variant)
    begin
    end;

    [InternalEvent(false)]
    internal procedure OnE8(Row: Record "ALT CRM Entity")
    begin
    end;

    [InternalEvent(false)]
    internal procedure OnE9(Row: Record "ALT CRM Entity")
    begin
    end;

    [InternalEvent(false)]
    internal procedure OnE10(var Row: Record "ALT CRM Entity")
    begin
    end;

    [InternalEvent(false)]
    internal procedure OnE11(Rows: array[2] of Record "ALT CRM Entity")
    begin
    end;
}

// local object: the subscribers of the events.
codeunit 59329 "REC CrmOrder Subscriber"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"REC CrmOrder Publisher", 'OnE3', '', false, false)]
    local procedure TakesE3(Values: array[2] of Variant)
    var
        Log: Codeunit "REC CrmOrder Log";
    begin
        Log.SetRan();
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"REC CrmOrder Publisher", 'OnE4', '', false, false)]
    local procedure TakesE4(Rows: array[2] of Record "ALT CRM Entity")
    var
        Log: Codeunit "REC CrmOrder Log";
    begin
        Log.SetRan();
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"REC CrmOrder Publisher", 'OnE5', '', false, false)]
    local procedure TakesE5(Values: array[2] of Variant)
    var
        Log: Codeunit "REC CrmOrder Log";
    begin
        Log.SetRan();
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"REC CrmOrder Publisher", 'OnE9', '', false, false)]
    local procedure TakesE9(Row: Record "ALT CRM Entity")
    var
        Log: Codeunit "REC CrmOrder Log";
    begin
        Log.SetRan();
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"REC CrmOrder Publisher", 'OnE10', '', false, false)]
    local procedure TakesE10(Row: Record "ALT CRM Entity")
    var
        Log: Codeunit "REC CrmOrder Log";
    begin
        Log.SetRan();
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"REC CrmOrder Publisher", 'OnE11', '', false, false)]
    local procedure TakesE11(Rows: array[2] of Record "ALT CRM Entity")
    var
        Log: Codeunit "REC CrmOrder Log";
    begin
        Log.SetRan();
    end;
}

codeunit 59330 "REC CrmOrder Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Event_E1_RaisesArgument()
    // CLAIM: (E1) A by-value record array publisher that no subscriber binds: raises the connection error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('E1', Observer);
        Observer.Observe('site', Format(StrPos(GetLastErrorCallStack(), 'Takes') > 0));
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-');
        Observer.Expect('site', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Event_E2_RaisesArgument()
    // CLAIM: (E2) A by-value Variant array publisher with one filled element, no subscriber: raises the connection error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('E2', Observer);
        Observer.Observe('site', Format(StrPos(GetLastErrorCallStack(), 'Takes') > 0));
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-');
        Observer.Expect('site', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Event_E3_RaisesArgument()
    // CLAIM: (E3) As E2 with a by-value subscriber: raises the connection error, raised at the publisher, and its body does not run.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('E3', Observer);
        Observer.Observe('site', Format(StrPos(GetLastErrorCallStack(), 'TakesE3') > 0));
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-');
        Observer.Expect('site', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Event_E4_RaisesArgument()
    // CLAIM: (E4) A var record array publisher with a by-value subscriber: raises the connection error, raised in the subscriber, and its
    //   body does not run.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('E4', Observer);
        Observer.Observe('site', Format(StrPos(GetLastErrorCallStack(), 'TakesE4') > 0));
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-');
        Observer.Expect('site', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Event_E5_RaisesArgument()
    // CLAIM: (E5) A var Variant array publisher with one filled element and a by-value subscriber: raises the connection error, raised in
    //   the subscriber, and its body does not run.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('E5', Observer);
        Observer.Observe('site', Format(StrPos(GetLastErrorCallStack(), 'TakesE5') > 0));
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-');
        Observer.Expect('site', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Event_E6_RaisesArgument()
    // CLAIM: (E6) A by-value record publisher that no subscriber binds: raises the connection error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('E6', Observer);
        Observer.Observe('site', Format(StrPos(GetLastErrorCallStack(), 'Takes') > 0));
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-');
        Observer.Expect('site', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Event_E7_RaisesArgument()
    // CLAIM: (E7) A by-value Variant publisher with a filled Variant, no subscriber: raises the connection error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('E7', Observer);
        Observer.Observe('site', Format(StrPos(GetLastErrorCallStack(), 'Takes') > 0));
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-');
        Observer.Expect('site', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Event_E8_RaisesArgument()
    // CLAIM: (E8) A temporary record to a by-value record publisher that no subscriber binds: raises the connection error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('E8', Observer);
        Observer.Observe('site', Format(StrPos(GetLastErrorCallStack(), 'Takes') > 0));
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-');
        Observer.Expect('site', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Event_E9_RaisesArgument()
    // CLAIM: (E9) As E8 with a by-value subscriber: raises the connection error, raised at the publisher, and its body does not run.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('E9', Observer);
        Observer.Observe('site', Format(StrPos(GetLastErrorCallStack(), 'TakesE9') > 0));
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-');
        Observer.Expect('site', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Event_E10_RaisesArgument()
    // CLAIM: (E10) A temporary record to a var record publisher with a by-value subscriber: raises the connection error, raised in the
    //   subscriber, and its body does not run.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('E10', Observer);
        Observer.Observe('site', Format(StrPos(GetLastErrorCallStack(), 'TakesE10') > 0));
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-');
        Observer.Expect('site', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Event_E11_RaisesArgument()
    // CLAIM: (E11) A by-value record array publisher with a by-value subscriber: raises the connection error, raised at the publisher, and
    //   its body does not run.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('E11', Observer);
        Observer.Observe('site', Format(StrPos(GetLastErrorCallStack(), 'TakesE11') > 0));
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-');
        Observer.Expect('site', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Procedure_E12_TemporaryArrayToValueArray_RaisesArgument()
    // CLAIM: (E12) An array of temporary records handed to a by-value array parameter that is not temporary: raises the connection error,
    //   the procedure does not run.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('E12', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_T1_IntoRecord_RaisesArgument()
    // CLAIM: (T1, unsure) A Variant with a stored CRM record into a record of another table, no connection: the connection error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('T1', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_T2_IntoRecord_RaisesNotSupported()
    // CLAIM: (T2) As T1 with the connection: the table mismatch.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('T2', Observer);
        Observer.Expect('reading', 'raised=Yes; code=NotSupportedOperation; text=The requested operation is not supported.; ran=-');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_T3_IntoRecord_RaisesArgument()
    // CLAIM: (T3, unsure) A Variant with a temporary CRM record into a record of another table, no connection: the connection error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('T3', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_T4_IntoRecord_RaisesNotSupported()
    // CLAIM: (T4) As T3 with the connection: the table mismatch.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('T4', Observer);
        Observer.Expect('reading', 'raised=Yes; code=NotSupportedOperation; text=The requested operation is not supported.; ran=-');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_T5_IntoRecord_RaisesArgument()
    // CLAIM: (T5) A filled Variant into a CRM record, no connection: the connection error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('T5', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_T6_IntoRecord_Runs()
    // CLAIM: (T6) As T5 with the connection: no error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('T6', Observer);
        Observer.Expect('reading', 'raised=No; code=; text=; ran=-');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_T7_IntoRecord_RaisesArgument()
    // CLAIM: (T7, unsure) A Variant with a record of another table into a stored CRM record, no connection: the connection error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('T7', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_T8_IntoRecord_RaisesNotSupported()
    // CLAIM: (T8) As T7 with the connection: the table mismatch.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('T8', Observer);
        Observer.Expect('reading', 'raised=Yes; code=NotSupportedOperation; text=The requested operation is not supported.; ran=-');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecTemp_SrcTemp_NoConn_ShareOmitted_Runs()
    // CLAIM: Receiver temp, source temp, no connection, ShareTable omitted: no error, the receiver has the source Name.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('C_TempTempNOmitted', Observer);
        Observer.Expect('reading', 'raised=No; code=; text=; ran=-; reached=Yes; name=src');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecTemp_SrcTemp_NoConn_ShareFalse_Runs()
    // CLAIM: Receiver temp, source temp, no connection, ShareTable false: no error, the receiver has the source Name.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('C_TempTempNFalse', Observer);
        Observer.Expect('reading', 'raised=No; code=; text=; ran=-; reached=Yes; name=src');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecTemp_SrcTemp_NoConn_ShareTrue_Runs()
    // CLAIM: (unsure) Receiver temp, source temp, no connection, ShareTable true: no error, the receiver has the source Name.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('C_TempTempNTrue', Observer);
        Observer.Expect('reading', 'raised=No; code=; text=; ran=-; reached=Yes; name=src');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecTemp_SrcTemp_Conn_ShareOmitted_Runs()
    // CLAIM: Receiver temp, source temp, the connection registered, ShareTable omitted: no error, the receiver has the source Name.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('C_TempTempCOmitted', Observer);
        Observer.Expect('reading', 'raised=No; code=; text=; ran=-; reached=Yes; name=src');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecTemp_SrcTemp_Conn_ShareFalse_Runs()
    // CLAIM: Receiver temp, source temp, the connection registered, ShareTable false: no error, the receiver has the source Name.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('C_TempTempCFalse', Observer);
        Observer.Expect('reading', 'raised=No; code=; text=; ran=-; reached=Yes; name=src');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecTemp_SrcTemp_Conn_ShareTrue_Runs()
    // CLAIM: (unsure) Receiver temp, source temp, the connection registered, ShareTable true: no error, the receiver has the source Name.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('C_TempTempCTrue', Observer);
        Observer.Expect('reading', 'raised=No; code=; text=; ran=-; reached=Yes; name=src');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecTemp_SrcStored_NoConn_ShareOmitted_RaisesArgument()
    // CLAIM: Receiver temp, source stored, no connection, ShareTable omitted: the connection error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('C_TempStoredNOmitted', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-; reached=Yes; name=');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecTemp_SrcStored_NoConn_ShareFalse_RaisesArgument()
    // CLAIM: Receiver temp, source stored, no connection, ShareTable false: the connection error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('C_TempStoredNFalse', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-; reached=Yes; name=');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecTemp_SrcStored_NoConn_ShareTrue_RaisesArgument()
    // CLAIM: (unsure) Receiver temp, source stored, no connection, ShareTable true: the connection error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('C_TempStoredNTrue', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-; reached=Yes; name=');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecTemp_SrcStored_Conn_ShareOmitted_Runs()
    // CLAIM: (unsure) Receiver temp, source stored, the connection registered, ShareTable omitted: no error, the receiver has the source
    //   Name.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('C_TempStoredCOmitted', Observer);
        Observer.Expect('reading', 'raised=No; code=; text=; ran=-; reached=Yes; name=src');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecTemp_SrcStored_Conn_ShareFalse_Runs()
    // CLAIM: (unsure) Receiver temp, source stored, the connection registered, ShareTable false: no error, the receiver has the source
    //   Name.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('C_TempStoredCFalse', Observer);
        Observer.Expect('reading', 'raised=No; code=; text=; ran=-; reached=Yes; name=src');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecTemp_SrcStored_Conn_ShareTrue_RaisesShareTableError()
    // CLAIM: (unsure) Receiver temp, source stored, the connection registered, ShareTable true: the ShareTable error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('C_TempStoredCTrue', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=The COPY function can only be used with the shareTable argument set to true if both records are temporary.; ran=-; reached=Yes; name=');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecStored_SrcTemp_NoConn_ShareOmitted_RaisesArgument()
    // CLAIM: Receiver stored, source temp, no connection, ShareTable omitted: the connection error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('C_StoredTempNOmitted', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-; reached=Yes; name=');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecStored_SrcTemp_NoConn_ShareFalse_RaisesArgument()
    // CLAIM: Receiver stored, source temp, no connection, ShareTable false: the connection error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('C_StoredTempNFalse', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-; reached=Yes; name=');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecStored_SrcTemp_NoConn_ShareTrue_RaisesArgument()
    // CLAIM: (unsure) Receiver stored, source temp, no connection, ShareTable true: the connection error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('C_StoredTempNTrue', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-; reached=Yes; name=');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecStored_SrcTemp_Conn_ShareOmitted_Runs()
    // CLAIM: (unsure) Receiver stored, source temp, the connection registered, ShareTable omitted: no error, the receiver has the source
    //   Name.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('C_StoredTempCOmitted', Observer);
        Observer.Expect('reading', 'raised=No; code=; text=; ran=-; reached=Yes; name=src');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecStored_SrcTemp_Conn_ShareFalse_Runs()
    // CLAIM: (unsure) Receiver stored, source temp, the connection registered, ShareTable false: no error, the receiver has the source
    //   Name.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('C_StoredTempCFalse', Observer);
        Observer.Expect('reading', 'raised=No; code=; text=; ran=-; reached=Yes; name=src');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecStored_SrcTemp_Conn_ShareTrue_RaisesShareTableError()
    // CLAIM: (unsure) Receiver stored, source temp, the connection registered, ShareTable true: the ShareTable error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('C_StoredTempCTrue', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=The COPY function can only be used with the shareTable argument set to true if both records are temporary.; ran=-; reached=Yes; name=');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecStored_SrcStored_NoConn_ShareOmitted_RaisesArgument()
    // CLAIM: Receiver stored, source stored, no connection, ShareTable omitted: the connection error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('C_StoredStoredNOmitted', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-; reached=Yes; name=');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecStored_SrcStored_NoConn_ShareFalse_RaisesArgument()
    // CLAIM: Receiver stored, source stored, no connection, ShareTable false: the connection error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('C_StoredStoredNFalse', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-; reached=Yes; name=');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecStored_SrcStored_NoConn_ShareTrue_RaisesArgument()
    // CLAIM: (unsure) Receiver stored, source stored, no connection, ShareTable true: the connection error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('C_StoredStoredNTrue', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-; reached=Yes; name=');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecStored_SrcStored_Conn_ShareOmitted_Runs()
    // CLAIM: (unsure) Receiver stored, source stored, the connection registered, ShareTable omitted: no error, the receiver has the source
    //   Name.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('C_StoredStoredCOmitted', Observer);
        Observer.Expect('reading', 'raised=No; code=; text=; ran=-; reached=Yes; name=src');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecStored_SrcStored_Conn_ShareFalse_Runs()
    // CLAIM: (unsure) Receiver stored, source stored, the connection registered, ShareTable false: no error, the receiver has the source
    //   Name.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('C_StoredStoredCFalse', Observer);
        Observer.Expect('reading', 'raised=No; code=; text=; ran=-; reached=Yes; name=src');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecStored_SrcStored_Conn_ShareTrue_RaisesShareTableError()
    // CLAIM: (unsure) Receiver stored, source stored, the connection registered, ShareTable true: the ShareTable error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('C_StoredStoredCTrue', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=The COPY function can only be used with the shareTable argument set to true if both records are temporary.; ran=-; reached=Yes; name=');
        Observer.Verify();
    end;

    var
        TempTarget: Record "ALT CRM Entity" temporary;
        TempSource: Record "ALT CRM Entity" temporary;
        StoredTarget: Record "ALT CRM Entity";
        StoredSource: Record "ALT CRM Entity";
        Log: Codeunit "REC CrmOrder Log";
        Source: Variant;

    // Every test starts here: nothing held, nothing run, and at the end no connection. The stored records and the Variant are cleared while
    // connected, because whether Clear is a use of them is not measured.
    local procedure Initialize()
    begin
        if HasTableConnection(TableConnectionType::CRM, 'LTCMO') then
            Disconnect();
        Connect();
        Clear(StoredTarget);
        Clear(StoredSource);
        Clear(Source);
        Disconnect();
        Clear(TempTarget);
        Clear(TempSource);
        Log.Reset();
        ClearLastError();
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

    // Puts a stored CRM record into the Variant while connected, then unregisters the connection.
    local procedure FillInto(var Value: Variant)
    var
        Row: Record "ALT CRM Entity";
    begin
        Connect();
        Value := Row;
        Disconnect();
    end;

    // The cell inside asserterror, ended by an Error when it returns, so that both ways are read the same.
    local procedure Run(Cell: Text; var Observer: Codeunit "Probe Observer")
    var
        Reading: Text;
    begin
        ClearLastError();
        asserterror begin
            Act(Cell);
            Error('cell done');
        end;
        if GetLastErrorText() = 'cell done' then
            Reading := 'raised=No; code=; text='
        else
            Reading := 'raised=Yes; code=' + GetLastErrorCode() + '; text=' + GetLastErrorText();
        Reading += '; ran=' + Log.Reading();
        if StrPos(Cell, 'C_') = 1 then
            Reading += '; reached=' + Log.ReachedReading();
        case true of
            StrPos(Cell, 'C_Temp') = 1:
                Reading += '; name=' + TempTarget.Name;
            StrPos(Cell, 'C_Stored') = 1:
                begin
                    // Reading a field of a stored CRM record is itself a use of it.
                    if not HasTableConnection(TableConnectionType::CRM, 'LTCMO') then
                        Connect();
                    Reading += '; name=' + StoredTarget.Name;
                end;
        end;
        Observer.Observe('reading', Reading);
    end;

    local procedure Act(Cell: Text)
    var
        Row: Record "ALT CRM Entity";
        StoredRow: Record "ALT CRM Entity";
        TemporaryRow: Record "ALT CRM Entity" temporary;
        Rows: array[2] of Record "ALT CRM Entity";
        TemporaryRows: array[2] of Record "ALT CRM Entity" temporary;
        OtherRow: Record "REC CrmOrder Other";
        Publisher: Codeunit "REC CrmOrder Publisher";
        Values: array[2] of Variant;
    begin
        case Cell of
            'E1':
                Publisher.OnE1(Rows);
            'E2':
                begin
                    FillInto(Values[1]);
                    Publisher.OnE2(Values);
                end;
            'E3':
                begin
                    FillInto(Values[1]);
                    Publisher.OnE3(Values);
                end;
            'E4':
                Publisher.OnE4(Rows);
            'E5':
                begin
                    FillInto(Values[1]);
                    Publisher.OnE5(Values);
                end;
            'E6':
                Publisher.OnE6(Row);
            'E7':
                begin
                    FillInto(Source);
                    Publisher.OnE7(Source);
                end;
            'E8':
                Publisher.OnE8(TemporaryRow);
            'E9':
                Publisher.OnE9(TemporaryRow);
            'E10':
                Publisher.OnE10(TemporaryRow);
            'E11':
                Publisher.OnE11(Rows);
            'E12':
                TakeRecords(TemporaryRows);
            'T1':
                begin
                    FillInto(Source);
                    OtherRow := Source;
                end;
            'T2':
                begin
                    Connect();
                    Source := StoredRow;
                    OtherRow := Source;
                end;
            'T3':
                begin
                    Source := TemporaryRow;
                    OtherRow := Source;
                end;
            'T4':
                begin
                    Connect();
                    Source := TemporaryRow;
                    OtherRow := Source;
                end;
            'T5':
                begin
                    FillInto(Source);
                    Row := Source;
                end;
            'T6':
                begin
                    Connect();
                    Source := StoredRow;
                    Row := Source;
                end;
            'T7':
                begin
                    Source := OtherRow;
                    Row := Source;
                end;
            'T8':
                begin
                    Connect();
                    Source := OtherRow;
                    Row := Source;
                end;
            'C_TempTempNOmitted':
                begin
                    TempSource.Name := 'src';
                    Log.SetReached();
                    TempTarget.Copy(TempSource);
                end;
            'C_TempTempNFalse':
                begin
                    TempSource.Name := 'src';
                    Log.SetReached();
                    TempTarget.Copy(TempSource, false);
                end;
            'C_TempTempNTrue':
                begin
                    TempSource.Name := 'src';
                    Log.SetReached();
                    TempTarget.Copy(TempSource, true);
                end;
            'C_TempTempCOmitted':
                begin
                    Connect();
                    TempSource.Name := 'src';
                    Log.SetReached();
                    TempTarget.Copy(TempSource);
                end;
            'C_TempTempCFalse':
                begin
                    Connect();
                    TempSource.Name := 'src';
                    Log.SetReached();
                    TempTarget.Copy(TempSource, false);
                end;
            'C_TempTempCTrue':
                begin
                    Connect();
                    TempSource.Name := 'src';
                    Log.SetReached();
                    TempTarget.Copy(TempSource, true);
                end;
            'C_TempStoredNOmitted':
                begin
                    Connect();
                    StoredSource.Name := 'src';
                    Disconnect();
                    Log.SetReached();
                    TempTarget.Copy(StoredSource);
                end;
            'C_TempStoredNFalse':
                begin
                    Connect();
                    StoredSource.Name := 'src';
                    Disconnect();
                    Log.SetReached();
                    TempTarget.Copy(StoredSource, false);
                end;
            'C_TempStoredNTrue':
                begin
                    Connect();
                    StoredSource.Name := 'src';
                    Disconnect();
                    Log.SetReached();
                    TempTarget.Copy(StoredSource, true);
                end;
            'C_TempStoredCOmitted':
                begin
                    Connect();
                    StoredSource.Name := 'src';
                    Log.SetReached();
                    TempTarget.Copy(StoredSource);
                end;
            'C_TempStoredCFalse':
                begin
                    Connect();
                    StoredSource.Name := 'src';
                    Log.SetReached();
                    TempTarget.Copy(StoredSource, false);
                end;
            'C_TempStoredCTrue':
                begin
                    Connect();
                    StoredSource.Name := 'src';
                    Log.SetReached();
                    TempTarget.Copy(StoredSource, true);
                end;
            'C_StoredTempNOmitted':
                begin
                    TempSource.Name := 'src';
                    Log.SetReached();
                    StoredTarget.Copy(TempSource);
                end;
            'C_StoredTempNFalse':
                begin
                    TempSource.Name := 'src';
                    Log.SetReached();
                    StoredTarget.Copy(TempSource, false);
                end;
            'C_StoredTempNTrue':
                begin
                    TempSource.Name := 'src';
                    Log.SetReached();
                    StoredTarget.Copy(TempSource, true);
                end;
            'C_StoredTempCOmitted':
                begin
                    Connect();
                    TempSource.Name := 'src';
                    Log.SetReached();
                    StoredTarget.Copy(TempSource);
                end;
            'C_StoredTempCFalse':
                begin
                    Connect();
                    TempSource.Name := 'src';
                    Log.SetReached();
                    StoredTarget.Copy(TempSource, false);
                end;
            'C_StoredTempCTrue':
                begin
                    Connect();
                    TempSource.Name := 'src';
                    Log.SetReached();
                    StoredTarget.Copy(TempSource, true);
                end;
            'C_StoredStoredNOmitted':
                begin
                    Connect();
                    StoredSource.Name := 'src';
                    Disconnect();
                    Log.SetReached();
                    StoredTarget.Copy(StoredSource);
                end;
            'C_StoredStoredNFalse':
                begin
                    Connect();
                    StoredSource.Name := 'src';
                    Disconnect();
                    Log.SetReached();
                    StoredTarget.Copy(StoredSource, false);
                end;
            'C_StoredStoredNTrue':
                begin
                    Connect();
                    StoredSource.Name := 'src';
                    Disconnect();
                    Log.SetReached();
                    StoredTarget.Copy(StoredSource, true);
                end;
            'C_StoredStoredCOmitted':
                begin
                    Connect();
                    StoredSource.Name := 'src';
                    Log.SetReached();
                    StoredTarget.Copy(StoredSource);
                end;
            'C_StoredStoredCFalse':
                begin
                    Connect();
                    StoredSource.Name := 'src';
                    Log.SetReached();
                    StoredTarget.Copy(StoredSource, false);
                end;
            'C_StoredStoredCTrue':
                begin
                    Connect();
                    StoredSource.Name := 'src';
                    Log.SetReached();
                    StoredTarget.Copy(StoredSource, true);
                end;
        end;
    end;

    local procedure TakeRecords(Records: array[2] of Record "ALT CRM Entity")
    begin
        Log.SetRan();
    end;
}
