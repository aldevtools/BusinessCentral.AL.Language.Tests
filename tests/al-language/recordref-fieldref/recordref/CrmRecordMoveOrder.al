// Probe: where a CRM record move is checked and what goes first: events with arrays, Variant into a record, Record.Copy and what lets a
//   record be used later (AL Runner issue 10886, AL Runner pull request 11232)
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-copy-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); shared table "ALT CRM Entity" (60291); own table 59327, codeunits 59327 (log), 59328 (event
//   publisher), 59329 (subscribers), 59331 (callee), test codeunit 59330
// No CRM table connection is registered except where a cell says so (the test connection '@@test@@', registered and default). A record
//   variable is Temp (temporary), Fresh (stored, never used) or Bound (stored, Name set while connected, the connection then unregistered).
//   The Copy and B cells use local variables, so no cell depends on another.
// Readings: whether the cell raised, the error code and text; for events also what ran and whether the error call stack names the
//   subscriber (B29, B30: the called procedure); for Copy the receiver's Name afterwards, read after connecting when it is stored.
// MEASURED by an earlier run of this pull request, the same on BC 27.5, 28.5 and 29.0: E1 to E12 and T1 to T8. A publisher without a
//   subscriber checks nothing; with a by-value subscriber the error is raised inside the subscriber; a record of another table is refused
//   before the connection is asked for.
// PREDICTED, not measured yet: every Copy cell (the connected ones are rewritten on local variables) and B1 to B30.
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

    procedure Reset()
    begin
        Ran := '-';
    end;

    procedure SetRan()
    begin
        Ran := 'Yes';
    end;

    procedure Reading(): Text
    begin
        exit(Ran);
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


    [InternalEvent(false)]
    internal procedure OnB15(Row: Record "ALT CRM Entity")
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

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"REC CrmOrder Publisher", 'OnB15', '', false, false)]
    local procedure TakesB15(Row: Record "ALT CRM Entity")
    var
        Log: Codeunit "REC CrmOrder Log";
    begin
        Log.SetRan();
    end;
}

// local object: a procedure of another codeunit, so that the call stack can name it.
codeunit 59331 "REC CrmOrder Callee"
{
    procedure TakeRow(Row: Record "ALT CRM Entity")
    begin
    end;
}

codeunit 59330 "REC CrmOrder Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Event_E1_Runs()
    // CLAIM: (E1) A by-value record array publisher that no subscriber binds: no error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('E1', Observer);
        Observer.Observe('site', Format(StrPos(GetLastErrorCallStack(), 'Takes') > 0));
        Observer.Expect('reading', 'raised=No; code=; text=; ran=-');
        Observer.Expect('site', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Event_E2_Runs()
    // CLAIM: (E2) A by-value Variant array publisher with one filled element, no subscriber: no error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('E2', Observer);
        Observer.Observe('site', Format(StrPos(GetLastErrorCallStack(), 'Takes') > 0));
        Observer.Expect('reading', 'raised=No; code=; text=; ran=-');
        Observer.Expect('site', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Event_E3_RaisesArgument()
    // CLAIM: (E3) As E2 with a by-value subscriber: raises the connection error inside the subscriber, whose body does not run.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('E3', Observer);
        Observer.Observe('site', Format(StrPos(GetLastErrorCallStack(), 'TakesE3') > 0));
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-');
        Observer.Expect('site', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Event_E4_RaisesArgument()
    // CLAIM: (E4) A var record array publisher with a by-value subscriber: raises the connection error inside the subscriber, whose body
    //   does not run.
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
    // CLAIM: (E5) A var Variant array publisher with one filled element and a by-value subscriber: raises the connection error inside the
    //   subscriber, whose body does not run.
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
    procedure Event_E6_Runs()
    // CLAIM: (E6) A by-value record publisher that no subscriber binds: no error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('E6', Observer);
        Observer.Observe('site', Format(StrPos(GetLastErrorCallStack(), 'Takes') > 0));
        Observer.Expect('reading', 'raised=No; code=; text=; ran=-');
        Observer.Expect('site', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Event_E7_Runs()
    // CLAIM: (E7) A by-value Variant publisher with a filled Variant, no subscriber: no error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('E7', Observer);
        Observer.Observe('site', Format(StrPos(GetLastErrorCallStack(), 'Takes') > 0));
        Observer.Expect('reading', 'raised=No; code=; text=; ran=-');
        Observer.Expect('site', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Event_E8_Runs()
    // CLAIM: (E8) A temporary record to a by-value record publisher that no subscriber binds: no error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('E8', Observer);
        Observer.Observe('site', Format(StrPos(GetLastErrorCallStack(), 'Takes') > 0));
        Observer.Expect('reading', 'raised=No; code=; text=; ran=-');
        Observer.Expect('site', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Event_E9_RaisesArgument()
    // CLAIM: (E9) As E8 with a by-value subscriber: raises the connection error inside the subscriber, whose body does not run.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('E9', Observer);
        Observer.Observe('site', Format(StrPos(GetLastErrorCallStack(), 'TakesE9') > 0));
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-');
        Observer.Expect('site', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Event_E10_RaisesArgument()
    // CLAIM: (E10) A temporary record to a var record publisher with a by-value subscriber: raises the connection error inside the
    //   subscriber, whose body does not run.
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
    // CLAIM: (E11) A by-value record array publisher with a by-value subscriber: raises the connection error inside the subscriber, whose
    //   body does not run.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('E11', Observer);
        Observer.Observe('site', Format(StrPos(GetLastErrorCallStack(), 'TakesE11') > 0));
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-');
        Observer.Expect('site', 'Yes');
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
    procedure Variant_T1_IntoRecord_RaisesNotSupported()
    // CLAIM: (T1) A Variant with a stored CRM record into a record of another table, no connection: the table mismatch.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('T1', Observer);
        Observer.Expect('reading', 'raised=Yes; code=NotSupportedOperation; text=The requested operation is not supported.; ran=-');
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
    procedure Variant_T3_IntoRecord_RaisesNotSupported()
    // CLAIM: (T3) A Variant with a temporary CRM record into a record of another table, no connection: the table mismatch.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('T3', Observer);
        Observer.Expect('reading', 'raised=Yes; code=NotSupportedOperation; text=The requested operation is not supported.; ran=-');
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
    procedure Variant_T7_IntoRecord_RaisesNotSupported()
    // CLAIM: (T7) A Variant with a record of another table into a stored CRM record, no connection: the table mismatch.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('T7', Observer);
        Observer.Expect('reading', 'raised=Yes; code=NotSupportedOperation; text=The requested operation is not supported.; ran=-');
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
    // CLAIM: Copy without a connection, receiver Temp, source Temp, ShareTable omitted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Target: Record "ALT CRM Entity" temporary;
        Source: Record "ALT CRM Entity" temporary;
        Reading: Text;
    begin
        Initialize();
        Source.Name := 'src';
        Target.Name := 'rec';
        asserterror begin
            Target.Copy(Source);
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; name=' + Target.Name;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; name=src');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecTemp_SrcTemp_NoConn_ShareFalse_Runs()
    // CLAIM: Copy without a connection, receiver Temp, source Temp, ShareTable false: no error.
    var
        Observer: Codeunit "Probe Observer";
        Target: Record "ALT CRM Entity" temporary;
        Source: Record "ALT CRM Entity" temporary;
        Reading: Text;
    begin
        Initialize();
        Source.Name := 'src';
        Target.Name := 'rec';
        asserterror begin
            Target.Copy(Source, false);
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; name=' + Target.Name;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; name=src');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecTemp_SrcTemp_NoConn_ShareTrue_Runs()
    // CLAIM: (unsure) Copy without a connection, receiver Temp, source Temp, ShareTable true: no error.
    var
        Observer: Codeunit "Probe Observer";
        Target: Record "ALT CRM Entity" temporary;
        Source: Record "ALT CRM Entity" temporary;
        Reading: Text;
    begin
        Initialize();
        Source.Name := 'src';
        Target.Name := 'rec';
        asserterror begin
            Target.Copy(Source, true);
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; name=' + Target.Name;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; name=src');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecTemp_SrcFresh_NoConn_ShareOmitted_RaisesArgument()
    // CLAIM: (unsure) Copy without a connection, receiver Temp, source Fresh, ShareTable omitted: the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Target: Record "ALT CRM Entity" temporary;
        Source: Record "ALT CRM Entity";
        Reading: Text;
    begin
        Initialize();
        Target.Name := 'rec';
        asserterror begin
            Target.Copy(Source);
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; name=' + Target.Name;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; name=rec');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecTemp_SrcFresh_NoConn_ShareFalse_RaisesArgument()
    // CLAIM: (unsure) Copy without a connection, receiver Temp, source Fresh, ShareTable false: the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Target: Record "ALT CRM Entity" temporary;
        Source: Record "ALT CRM Entity";
        Reading: Text;
    begin
        Initialize();
        Target.Name := 'rec';
        asserterror begin
            Target.Copy(Source, false);
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; name=' + Target.Name;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; name=rec');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecTemp_SrcFresh_NoConn_ShareTrue_RaisesShareTableError()
    // CLAIM: (unsure) Copy without a connection, receiver Temp, source Fresh, ShareTable true: the ShareTable error.
    var
        Observer: Codeunit "Probe Observer";
        Target: Record "ALT CRM Entity" temporary;
        Source: Record "ALT CRM Entity";
        Reading: Text;
    begin
        Initialize();
        Target.Name := 'rec';
        asserterror begin
            Target.Copy(Source, true);
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; name=' + Target.Name;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=The COPY function can only be used with the shareTable argument set to true if both records are temporary.; name=rec');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecTemp_SrcBound_NoConn_ShareOmitted_Runs()
    // CLAIM: Copy without a connection, receiver Temp, source Bound, ShareTable omitted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Target: Record "ALT CRM Entity" temporary;
        Source: Record "ALT CRM Entity";
        Reading: Text;
    begin
        Initialize();
        Connect();
        Source.Name := 'src';
        Disconnect();
        Target.Name := 'rec';
        asserterror begin
            Target.Copy(Source);
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; name=' + Target.Name;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; name=src');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecTemp_SrcBound_NoConn_ShareFalse_Runs()
    // CLAIM: Copy without a connection, receiver Temp, source Bound, ShareTable false: no error.
    var
        Observer: Codeunit "Probe Observer";
        Target: Record "ALT CRM Entity" temporary;
        Source: Record "ALT CRM Entity";
        Reading: Text;
    begin
        Initialize();
        Connect();
        Source.Name := 'src';
        Disconnect();
        Target.Name := 'rec';
        asserterror begin
            Target.Copy(Source, false);
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; name=' + Target.Name;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; name=src');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecTemp_SrcBound_NoConn_ShareTrue_RaisesShareTableError()
    // CLAIM: Copy without a connection, receiver Temp, source Bound, ShareTable true: the ShareTable error.
    var
        Observer: Codeunit "Probe Observer";
        Target: Record "ALT CRM Entity" temporary;
        Source: Record "ALT CRM Entity";
        Reading: Text;
    begin
        Initialize();
        Connect();
        Source.Name := 'src';
        Disconnect();
        Target.Name := 'rec';
        asserterror begin
            Target.Copy(Source, true);
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; name=' + Target.Name;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=The COPY function can only be used with the shareTable argument set to true if both records are temporary.; name=rec');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecFresh_SrcTemp_NoConn_ShareOmitted_RaisesArgument()
    // CLAIM: (unsure) Copy without a connection, receiver Fresh, source Temp, ShareTable omitted: the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Target: Record "ALT CRM Entity";
        Source: Record "ALT CRM Entity" temporary;
        Reading: Text;
    begin
        Initialize();
        Source.Name := 'src';
        asserterror begin
            Target.Copy(Source);
            Error('cell done');
        end;
        Reading := Outcome();
        if not HasTableConnection(TableConnectionType::CRM, 'LTCMO') then
            Connect();
        Reading += '; name=' + Target.Name;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; name=');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecFresh_SrcTemp_NoConn_ShareFalse_RaisesArgument()
    // CLAIM: (unsure) Copy without a connection, receiver Fresh, source Temp, ShareTable false: the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Target: Record "ALT CRM Entity";
        Source: Record "ALT CRM Entity" temporary;
        Reading: Text;
    begin
        Initialize();
        Source.Name := 'src';
        asserterror begin
            Target.Copy(Source, false);
            Error('cell done');
        end;
        Reading := Outcome();
        if not HasTableConnection(TableConnectionType::CRM, 'LTCMO') then
            Connect();
        Reading += '; name=' + Target.Name;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; name=');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecFresh_SrcTemp_NoConn_ShareTrue_RaisesShareTableError()
    // CLAIM: (unsure) Copy without a connection, receiver Fresh, source Temp, ShareTable true: the ShareTable error.
    var
        Observer: Codeunit "Probe Observer";
        Target: Record "ALT CRM Entity";
        Source: Record "ALT CRM Entity" temporary;
        Reading: Text;
    begin
        Initialize();
        Source.Name := 'src';
        asserterror begin
            Target.Copy(Source, true);
            Error('cell done');
        end;
        Reading := Outcome();
        if not HasTableConnection(TableConnectionType::CRM, 'LTCMO') then
            Connect();
        Reading += '; name=' + Target.Name;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=The COPY function can only be used with the shareTable argument set to true if both records are temporary.; name=');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecFresh_SrcFresh_NoConn_ShareOmitted_RaisesArgument()
    // CLAIM: (unsure) Copy without a connection, receiver Fresh, source Fresh, ShareTable omitted: the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Target: Record "ALT CRM Entity";
        Source: Record "ALT CRM Entity";
        Reading: Text;
    begin
        Initialize();
        asserterror begin
            Target.Copy(Source);
            Error('cell done');
        end;
        Reading := Outcome();
        if not HasTableConnection(TableConnectionType::CRM, 'LTCMO') then
            Connect();
        Reading += '; name=' + Target.Name;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; name=');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecFresh_SrcFresh_NoConn_ShareFalse_RaisesArgument()
    // CLAIM: (unsure) Copy without a connection, receiver Fresh, source Fresh, ShareTable false: the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Target: Record "ALT CRM Entity";
        Source: Record "ALT CRM Entity";
        Reading: Text;
    begin
        Initialize();
        asserterror begin
            Target.Copy(Source, false);
            Error('cell done');
        end;
        Reading := Outcome();
        if not HasTableConnection(TableConnectionType::CRM, 'LTCMO') then
            Connect();
        Reading += '; name=' + Target.Name;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; name=');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecFresh_SrcFresh_NoConn_ShareTrue_RaisesShareTableError()
    // CLAIM: (unsure) Copy without a connection, receiver Fresh, source Fresh, ShareTable true: the ShareTable error.
    var
        Observer: Codeunit "Probe Observer";
        Target: Record "ALT CRM Entity";
        Source: Record "ALT CRM Entity";
        Reading: Text;
    begin
        Initialize();
        asserterror begin
            Target.Copy(Source, true);
            Error('cell done');
        end;
        Reading := Outcome();
        if not HasTableConnection(TableConnectionType::CRM, 'LTCMO') then
            Connect();
        Reading += '; name=' + Target.Name;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=The COPY function can only be used with the shareTable argument set to true if both records are temporary.; name=');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecFresh_SrcBound_NoConn_ShareOmitted_RaisesArgument()
    // CLAIM: (unsure) Copy without a connection, receiver Fresh, source Bound, ShareTable omitted: the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Target: Record "ALT CRM Entity";
        Source: Record "ALT CRM Entity";
        Reading: Text;
    begin
        Initialize();
        Connect();
        Source.Name := 'src';
        Disconnect();
        asserterror begin
            Target.Copy(Source);
            Error('cell done');
        end;
        Reading := Outcome();
        if not HasTableConnection(TableConnectionType::CRM, 'LTCMO') then
            Connect();
        Reading += '; name=' + Target.Name;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; name=');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecFresh_SrcBound_NoConn_ShareFalse_RaisesArgument()
    // CLAIM: (unsure) Copy without a connection, receiver Fresh, source Bound, ShareTable false: the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Target: Record "ALT CRM Entity";
        Source: Record "ALT CRM Entity";
        Reading: Text;
    begin
        Initialize();
        Connect();
        Source.Name := 'src';
        Disconnect();
        asserterror begin
            Target.Copy(Source, false);
            Error('cell done');
        end;
        Reading := Outcome();
        if not HasTableConnection(TableConnectionType::CRM, 'LTCMO') then
            Connect();
        Reading += '; name=' + Target.Name;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; name=');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecFresh_SrcBound_NoConn_ShareTrue_RaisesShareTableError()
    // CLAIM: (unsure) Copy without a connection, receiver Fresh, source Bound, ShareTable true: the ShareTable error.
    var
        Observer: Codeunit "Probe Observer";
        Target: Record "ALT CRM Entity";
        Source: Record "ALT CRM Entity";
        Reading: Text;
    begin
        Initialize();
        Connect();
        Source.Name := 'src';
        Disconnect();
        asserterror begin
            Target.Copy(Source, true);
            Error('cell done');
        end;
        Reading := Outcome();
        if not HasTableConnection(TableConnectionType::CRM, 'LTCMO') then
            Connect();
        Reading += '; name=' + Target.Name;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=The COPY function can only be used with the shareTable argument set to true if both records are temporary.; name=');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecBound_SrcTemp_NoConn_ShareOmitted_Runs()
    // CLAIM: Copy without a connection, receiver Bound, source Temp, ShareTable omitted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Target: Record "ALT CRM Entity";
        Source: Record "ALT CRM Entity" temporary;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Target.Name := 'rec';
        Disconnect();
        Source.Name := 'src';
        asserterror begin
            Target.Copy(Source);
            Error('cell done');
        end;
        Reading := Outcome();
        if not HasTableConnection(TableConnectionType::CRM, 'LTCMO') then
            Connect();
        Reading += '; name=' + Target.Name;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; name=src');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecBound_SrcTemp_NoConn_ShareFalse_Runs()
    // CLAIM: Copy without a connection, receiver Bound, source Temp, ShareTable false: no error.
    var
        Observer: Codeunit "Probe Observer";
        Target: Record "ALT CRM Entity";
        Source: Record "ALT CRM Entity" temporary;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Target.Name := 'rec';
        Disconnect();
        Source.Name := 'src';
        asserterror begin
            Target.Copy(Source, false);
            Error('cell done');
        end;
        Reading := Outcome();
        if not HasTableConnection(TableConnectionType::CRM, 'LTCMO') then
            Connect();
        Reading += '; name=' + Target.Name;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; name=src');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecBound_SrcTemp_NoConn_ShareTrue_RaisesShareTableError()
    // CLAIM: Copy without a connection, receiver Bound, source Temp, ShareTable true: the ShareTable error.
    var
        Observer: Codeunit "Probe Observer";
        Target: Record "ALT CRM Entity";
        Source: Record "ALT CRM Entity" temporary;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Target.Name := 'rec';
        Disconnect();
        Source.Name := 'src';
        asserterror begin
            Target.Copy(Source, true);
            Error('cell done');
        end;
        Reading := Outcome();
        if not HasTableConnection(TableConnectionType::CRM, 'LTCMO') then
            Connect();
        Reading += '; name=' + Target.Name;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=The COPY function can only be used with the shareTable argument set to true if both records are temporary.; name=rec');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecBound_SrcFresh_NoConn_ShareOmitted_RaisesArgument()
    // CLAIM: (unsure) Copy without a connection, receiver Bound, source Fresh, ShareTable omitted: the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Target: Record "ALT CRM Entity";
        Source: Record "ALT CRM Entity";
        Reading: Text;
    begin
        Initialize();
        Connect();
        Target.Name := 'rec';
        Disconnect();
        asserterror begin
            Target.Copy(Source);
            Error('cell done');
        end;
        Reading := Outcome();
        if not HasTableConnection(TableConnectionType::CRM, 'LTCMO') then
            Connect();
        Reading += '; name=' + Target.Name;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; name=rec');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecBound_SrcFresh_NoConn_ShareFalse_RaisesArgument()
    // CLAIM: (unsure) Copy without a connection, receiver Bound, source Fresh, ShareTable false: the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Target: Record "ALT CRM Entity";
        Source: Record "ALT CRM Entity";
        Reading: Text;
    begin
        Initialize();
        Connect();
        Target.Name := 'rec';
        Disconnect();
        asserterror begin
            Target.Copy(Source, false);
            Error('cell done');
        end;
        Reading := Outcome();
        if not HasTableConnection(TableConnectionType::CRM, 'LTCMO') then
            Connect();
        Reading += '; name=' + Target.Name;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; name=rec');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecBound_SrcFresh_NoConn_ShareTrue_RaisesShareTableError()
    // CLAIM: (unsure) Copy without a connection, receiver Bound, source Fresh, ShareTable true: the ShareTable error.
    var
        Observer: Codeunit "Probe Observer";
        Target: Record "ALT CRM Entity";
        Source: Record "ALT CRM Entity";
        Reading: Text;
    begin
        Initialize();
        Connect();
        Target.Name := 'rec';
        Disconnect();
        asserterror begin
            Target.Copy(Source, true);
            Error('cell done');
        end;
        Reading := Outcome();
        if not HasTableConnection(TableConnectionType::CRM, 'LTCMO') then
            Connect();
        Reading += '; name=' + Target.Name;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=The COPY function can only be used with the shareTable argument set to true if both records are temporary.; name=rec');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecBound_SrcBound_NoConn_ShareOmitted_Runs()
    // CLAIM: Copy without a connection, receiver Bound, source Bound, ShareTable omitted: no error.
    var
        Observer: Codeunit "Probe Observer";
        Target: Record "ALT CRM Entity";
        Source: Record "ALT CRM Entity";
        Reading: Text;
    begin
        Initialize();
        Connect();
        Target.Name := 'rec';
        Source.Name := 'src';
        Disconnect();
        asserterror begin
            Target.Copy(Source);
            Error('cell done');
        end;
        Reading := Outcome();
        if not HasTableConnection(TableConnectionType::CRM, 'LTCMO') then
            Connect();
        Reading += '; name=' + Target.Name;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; name=src');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecBound_SrcBound_NoConn_ShareFalse_Runs()
    // CLAIM: Copy without a connection, receiver Bound, source Bound, ShareTable false: no error.
    var
        Observer: Codeunit "Probe Observer";
        Target: Record "ALT CRM Entity";
        Source: Record "ALT CRM Entity";
        Reading: Text;
    begin
        Initialize();
        Connect();
        Target.Name := 'rec';
        Source.Name := 'src';
        Disconnect();
        asserterror begin
            Target.Copy(Source, false);
            Error('cell done');
        end;
        Reading := Outcome();
        if not HasTableConnection(TableConnectionType::CRM, 'LTCMO') then
            Connect();
        Reading += '; name=' + Target.Name;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; name=src');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecBound_SrcBound_NoConn_ShareTrue_RaisesShareTableError()
    // CLAIM: Copy without a connection, receiver Bound, source Bound, ShareTable true: the ShareTable error.
    var
        Observer: Codeunit "Probe Observer";
        Target: Record "ALT CRM Entity";
        Source: Record "ALT CRM Entity";
        Reading: Text;
    begin
        Initialize();
        Connect();
        Target.Name := 'rec';
        Source.Name := 'src';
        Disconnect();
        asserterror begin
            Target.Copy(Source, true);
            Error('cell done');
        end;
        Reading := Outcome();
        if not HasTableConnection(TableConnectionType::CRM, 'LTCMO') then
            Connect();
        Reading += '; name=' + Target.Name;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=The COPY function can only be used with the shareTable argument set to true if both records are temporary.; name=rec');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecTemp_SrcTemp_Conn_ShareOmitted_Runs()
    // CLAIM: Copy with the connection registered, receiver Temp, source Temp, ShareTable omitted: no error, the receiver has the source
    //   Name.
    var
        Observer: Codeunit "Probe Observer";
        Target: Record "ALT CRM Entity" temporary;
        Source: Record "ALT CRM Entity" temporary;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Source.Name := 'src';
        asserterror begin
            Target.Copy(Source);
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; name=' + Target.Name;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; name=src');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecTemp_SrcTemp_Conn_ShareFalse_Runs()
    // CLAIM: Copy with the connection registered, receiver Temp, source Temp, ShareTable false: no error, the receiver has the source Name.
    var
        Observer: Codeunit "Probe Observer";
        Target: Record "ALT CRM Entity" temporary;
        Source: Record "ALT CRM Entity" temporary;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Source.Name := 'src';
        asserterror begin
            Target.Copy(Source, false);
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; name=' + Target.Name;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; name=src');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecTemp_SrcTemp_Conn_ShareTrue_Runs()
    // CLAIM: Copy with the connection registered, receiver Temp, source Temp, ShareTable true: no error, the receiver has the source Name.
    var
        Observer: Codeunit "Probe Observer";
        Target: Record "ALT CRM Entity" temporary;
        Source: Record "ALT CRM Entity" temporary;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Source.Name := 'src';
        asserterror begin
            Target.Copy(Source, true);
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; name=' + Target.Name;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; name=src');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecTemp_SrcStored_Conn_ShareOmitted_Runs()
    // CLAIM: Copy with the connection registered, receiver Temp, source Stored, ShareTable omitted: no error, the receiver has the source
    //   Name.
    var
        Observer: Codeunit "Probe Observer";
        Target: Record "ALT CRM Entity" temporary;
        Source: Record "ALT CRM Entity";
        Reading: Text;
    begin
        Initialize();
        Connect();
        Source.Name := 'src';
        asserterror begin
            Target.Copy(Source);
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; name=' + Target.Name;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; name=src');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecTemp_SrcStored_Conn_ShareFalse_Runs()
    // CLAIM: Copy with the connection registered, receiver Temp, source Stored, ShareTable false: no error, the receiver has the source
    //   Name.
    var
        Observer: Codeunit "Probe Observer";
        Target: Record "ALT CRM Entity" temporary;
        Source: Record "ALT CRM Entity";
        Reading: Text;
    begin
        Initialize();
        Connect();
        Source.Name := 'src';
        asserterror begin
            Target.Copy(Source, false);
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; name=' + Target.Name;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; name=src');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecTemp_SrcStored_Conn_ShareTrue_RaisesShareTableError()
    // CLAIM: Copy with the connection registered, receiver Temp, source Stored, ShareTable true: the ShareTable error.
    var
        Observer: Codeunit "Probe Observer";
        Target: Record "ALT CRM Entity" temporary;
        Source: Record "ALT CRM Entity";
        Reading: Text;
    begin
        Initialize();
        Connect();
        Source.Name := 'src';
        asserterror begin
            Target.Copy(Source, true);
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; name=' + Target.Name;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=The COPY function can only be used with the shareTable argument set to true if both records are temporary.; name=');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecStored_SrcTemp_Conn_ShareOmitted_Runs()
    // CLAIM: Copy with the connection registered, receiver Stored, source Temp, ShareTable omitted: no error, the receiver has the source
    //   Name.
    var
        Observer: Codeunit "Probe Observer";
        Target: Record "ALT CRM Entity";
        Source: Record "ALT CRM Entity" temporary;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Source.Name := 'src';
        asserterror begin
            Target.Copy(Source);
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; name=' + Target.Name;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; name=src');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecStored_SrcTemp_Conn_ShareFalse_Runs()
    // CLAIM: Copy with the connection registered, receiver Stored, source Temp, ShareTable false: no error, the receiver has the source
    //   Name.
    var
        Observer: Codeunit "Probe Observer";
        Target: Record "ALT CRM Entity";
        Source: Record "ALT CRM Entity" temporary;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Source.Name := 'src';
        asserterror begin
            Target.Copy(Source, false);
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; name=' + Target.Name;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; name=src');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecStored_SrcTemp_Conn_ShareTrue_RaisesShareTableError()
    // CLAIM: Copy with the connection registered, receiver Stored, source Temp, ShareTable true: the ShareTable error.
    var
        Observer: Codeunit "Probe Observer";
        Target: Record "ALT CRM Entity";
        Source: Record "ALT CRM Entity" temporary;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Source.Name := 'src';
        asserterror begin
            Target.Copy(Source, true);
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; name=' + Target.Name;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=The COPY function can only be used with the shareTable argument set to true if both records are temporary.; name=');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecStored_SrcStored_Conn_ShareOmitted_Runs()
    // CLAIM: Copy with the connection registered, receiver Stored, source Stored, ShareTable omitted: no error, the receiver has the source
    //   Name.
    var
        Observer: Codeunit "Probe Observer";
        Target: Record "ALT CRM Entity";
        Source: Record "ALT CRM Entity";
        Reading: Text;
    begin
        Initialize();
        Connect();
        Source.Name := 'src';
        asserterror begin
            Target.Copy(Source);
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; name=' + Target.Name;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; name=src');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecStored_SrcStored_Conn_ShareFalse_Runs()
    // CLAIM: Copy with the connection registered, receiver Stored, source Stored, ShareTable false: no error, the receiver has the source
    //   Name.
    var
        Observer: Codeunit "Probe Observer";
        Target: Record "ALT CRM Entity";
        Source: Record "ALT CRM Entity";
        Reading: Text;
    begin
        Initialize();
        Connect();
        Source.Name := 'src';
        asserterror begin
            Target.Copy(Source, false);
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; name=' + Target.Name;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; name=src');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_RecStored_SrcStored_Conn_ShareTrue_RaisesShareTableError()
    // CLAIM: Copy with the connection registered, receiver Stored, source Stored, ShareTable true: the ShareTable error.
    var
        Observer: Codeunit "Probe Observer";
        Target: Record "ALT CRM Entity";
        Source: Record "ALT CRM Entity";
        Reading: Text;
    begin
        Initialize();
        Connect();
        Source.Name := 'src';
        asserterror begin
            Target.Copy(Source, true);
            Error('cell done');
        end;
        Reading := Outcome();
        Reading += '; name=' + Target.Name;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=The COPY function can only be used with the shareTable argument set to true if both records are temporary.; name=');
        Observer.Verify();
    end;

    [Test]
    procedure B1_BoundToBound_Runs()
    // CLAIM: (B1) No connection, a bound record assigned to a bound record: no error.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Other: Record "ALT CRM Entity";
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.Name := 'rec';
        Other.Name := 'o';
        Disconnect();
        asserterror begin
            Other := Bound;
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Verify();
    end;

    [Test]
    procedure B2_BoundToFresh_RaisesArgument()
    // CLAIM: (B2) A bound record assigned to a fresh one: the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Fresh: Record "ALT CRM Entity";
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.Name := 'rec';
        Disconnect();
        asserterror begin
            Fresh := Bound;
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.');
        Observer.Verify();
    end;

    [Test]
    procedure B3_FreshToBound_RaisesArgument()
    // CLAIM: (B3) A fresh record assigned to a bound one: the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Fresh: Record "ALT CRM Entity";
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.Name := 'rec';
        Disconnect();
        asserterror begin
            Bound := Fresh;
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.');
        Observer.Verify();
    end;

    [Test]
    procedure B4_TemporaryToBound_Runs()
    // CLAIM: (B4) A temporary record assigned to a bound one: no error.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        TemporaryRow: Record "ALT CRM Entity" temporary;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.Name := 'rec';
        Disconnect();
        asserterror begin
            Bound := TemporaryRow;
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Verify();
    end;

    [Test]
    procedure B5_BoundToVariant_RaisesArgument()
    // CLAIM: (B5) A bound record assigned to a Variant: the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Value: Variant;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.Name := 'rec';
        Disconnect();
        asserterror begin
            Value := Bound;
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.');
        Observer.Verify();
    end;

    [Test]
    procedure B6_FilledVariantToBound_Runs()
    // CLAIM: (B6, unsure) A filled Variant assigned to a bound record: no error.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.Name := 'rec';
        Disconnect();
        FillInto(Source);
        asserterror begin
            Bound := Source;
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Verify();
    end;

    [Test]
    procedure B7_BoundToRecordParameter_RaisesArgument()
    // CLAIM: (B7) A bound record to a by-value record parameter: the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.Name := 'rec';
        Disconnect();
        asserterror begin
            TakeRecord(Bound);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.');
        Observer.Verify();
    end;

    [Test]
    procedure B8_BoundToTemporaryParameter_RaisesArgument()
    // CLAIM: (B8) A bound record to a by-value temporary record parameter: the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.Name := 'rec';
        Disconnect();
        asserterror begin
            TakeTemporary(Bound);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.');
        Observer.Verify();
    end;

    [Test]
    procedure B9_BoundToVariantParameter_RaisesArgument()
    // CLAIM: (B9) A bound record to a by-value Variant parameter: the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.Name := 'rec';
        Disconnect();
        asserterror begin
            TakeVariant(Bound);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.');
        Observer.Verify();
    end;

    [Test]
    procedure B10_ExitBound_RaisesArgument()
    // CLAIM: (B10) A Record function does exit of a bound record, the result assigned to a bound record: the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Other: Record "ALT CRM Entity";
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.Name := 'rec';
        Other.Name := 'o';
        Disconnect();
        asserterror begin
            Other := ExitOf(Bound);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.');
        Observer.Verify();
    end;

    [Test]
    procedure B11_TemporaryTransferFieldsBound_Runs()
    // CLAIM: (B11) TransferFields from a bound record into a temporary one: no error.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        TemporaryRow: Record "ALT CRM Entity" temporary;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.Name := 'rec';
        Disconnect();
        asserterror begin
            TemporaryRow.TransferFields(Bound);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Verify();
    end;

    [Test]
    procedure B12_BoundTransferFieldsTemporary_Runs()
    // CLAIM: (B12) TransferFields from a temporary record into a bound one: no error.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        TemporaryRow: Record "ALT CRM Entity" temporary;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.Name := 'rec';
        Disconnect();
        asserterror begin
            Bound.TransferFields(TemporaryRow);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Verify();
    end;

    [Test]
    procedure B13_GetTableBound_Runs()
    // CLAIM: (B13) RecordRef.GetTable of a bound record: no error.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Ref: RecordRef;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.Name := 'rec';
        Disconnect();
        asserterror begin
            Ref.GetTable(Bound);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Verify();
    end;

    [Test]
    procedure B14_BoundArrayToValueArray_RaisesArgument()
    // CLAIM: (B14) An array of bound records to a by-value array parameter: the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Rows: array[2] of Record "ALT CRM Entity";
        Reading: Text;
    begin
        Initialize();
        Connect();
        Rows[1].Name := 'a';
        Rows[2].Name := 'b';
        Disconnect();
        asserterror begin
            TakeRecords(Rows);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.');
        Observer.Verify();
    end;

    [Test]
    procedure B15_BoundToValueSubscriber_RaisesArgument()
    // CLAIM: (B15) A bound record to a publisher with a by-value subscriber: the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Publisher: Codeunit "REC CrmOrder Publisher";
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.Name := 'rec';
        Disconnect();
        asserterror begin
            Publisher.OnB15(Bound);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.');
        Observer.Verify();
    end;

    [Test]
    procedure B16_CopyAfterCleared_RaisesArgument()
    // CLAIM: (B16) A temporary record copies from a record on which the only thing done while connected was nothing but Clear: the
    //   connection error.
    var
        Observer: Codeunit "Probe Observer";
        Fresh: Record "ALT CRM Entity";
        TemporaryRow: Record "ALT CRM Entity" temporary;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Clear(Fresh);
        Disconnect();
        asserterror begin
            TemporaryRow.Copy(Fresh);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.');
        Observer.Verify();
    end;

    [Test]
    procedure B17_CopyAfterInited_Runs()
    // CLAIM: (B17, unsure) A temporary record copies from a record on which the only thing done while connected was Init: no error.
    var
        Observer: Codeunit "Probe Observer";
        Fresh: Record "ALT CRM Entity";
        TemporaryRow: Record "ALT CRM Entity" temporary;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Fresh.Init();
        Disconnect();
        asserterror begin
            TemporaryRow.Copy(Fresh);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Verify();
    end;

    [Test]
    procedure B18_CopyAfterNameRead_Runs()
    // CLAIM: (B18, unsure) A temporary record copies from a record on which the only thing done while connected was a read of Name: no
    //   error.
    var
        Observer: Codeunit "Probe Observer";
        Fresh: Record "ALT CRM Entity";
        TemporaryRow: Record "ALT CRM Entity" temporary;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Held := Fresh.Name;
        Disconnect();
        asserterror begin
            TemporaryRow.Copy(Fresh);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Verify();
    end;

    [Test]
    procedure B19_CopyAfterReset_Runs()
    // CLAIM: (B19, unsure) A temporary record copies from a record on which the only thing done while connected was Reset: no error.
    var
        Observer: Codeunit "Probe Observer";
        Fresh: Record "ALT CRM Entity";
        TemporaryRow: Record "ALT CRM Entity" temporary;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Fresh.Reset();
        Disconnect();
        asserterror begin
            TemporaryRow.Copy(Fresh);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Verify();
    end;

    [Test]
    procedure B20_CopyAfterFiltered_Runs()
    // CLAIM: (B20, unsure) A temporary record copies from a record on which the only thing done while connected was SetRange on Name: no
    //   error.
    var
        Observer: Codeunit "Probe Observer";
        Fresh: Record "ALT CRM Entity";
        TemporaryRow: Record "ALT CRM Entity" temporary;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Fresh.SetRange(Name, 'x');
        Disconnect();
        asserterror begin
            TemporaryRow.Copy(Fresh);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Verify();
    end;

    [Test]
    procedure B21_CopyAfterAssignedTemporary_Runs()
    // CLAIM: (B21, unsure) A temporary record copies from a record on which the only thing done while connected was the assignment of a
    //   temporary record to it: no error.
    var
        Observer: Codeunit "Probe Observer";
        Fresh: Record "ALT CRM Entity";
        TemporaryRow: Record "ALT CRM Entity" temporary;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Fresh := TemporaryRow;
        Disconnect();
        asserterror begin
            TemporaryRow.Copy(Fresh);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Verify();
    end;

    [Test]
    procedure B22_CopyAfterPassedByVar_RaisesArgument()
    // CLAIM: (B22, unsure) A temporary record copies from a record on which the only thing done while connected was a call that takes it as
    //   a var parameter and does nothing: the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Fresh: Record "ALT CRM Entity";
        TemporaryRow: Record "ALT CRM Entity" temporary;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Nothing(Fresh);
        Disconnect();
        asserterror begin
            TemporaryRow.Copy(Fresh);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.');
        Observer.Verify();
    end;

    [Test]
    procedure B23_CopyAfterClearUnconnected_Runs()
    // CLAIM: (B23, unsure) A temporary record copies from a bound record cleared without the connection: no error.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        TemporaryRow: Record "ALT CRM Entity" temporary;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.Name := 'rec';
        Disconnect();
        Clear(Bound);
        asserterror begin
            TemporaryRow.Copy(Bound);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Verify();
    end;

    [Test]
    procedure B24_CopyAfterClearConnected_Runs()
    // CLAIM: (B24) A temporary record copies from a record that had its Name set and was cleared, both while connected: no error.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        TemporaryRow: Record "ALT CRM Entity" temporary;
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.Name := 'rec';
        Clear(Bound);
        Disconnect();
        asserterror begin
            TemporaryRow.Copy(Bound);
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Verify();
    end;

    [Test]
    procedure B25_WriteFresh_RaisesArgument()
    // CLAIM: (B25, unsure) No connection, a field write on a fresh record: the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Fresh: Record "ALT CRM Entity";
        Reading: Text;
    begin
        Initialize();
        asserterror begin
            Fresh.Name := 'x';
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.');
        Observer.Verify();
    end;

    [Test]
    procedure B26_WriteBound_Runs()
    // CLAIM: (B26) No connection, a field write on a bound record: no error.
    var
        Observer: Codeunit "Probe Observer";
        Bound: Record "ALT CRM Entity";
        Reading: Text;
    begin
        Initialize();
        Connect();
        Bound.Name := 'rec';
        Disconnect();
        asserterror begin
            Bound.Name := 'x';
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=');
        Observer.Verify();
    end;

    [Test]
    procedure B27_ReadFresh_RaisesArgument()
    // CLAIM: (B27, unsure) No connection, a field read of a fresh record: the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Fresh: Record "ALT CRM Entity";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        asserterror begin
            Held := Fresh.Name;
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.');
        Observer.Verify();
    end;

    [Test]
    procedure B28_FilterFresh_RaisesArgument()
    // CLAIM: (B28, unsure) No connection, SetRange on a fresh record: the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Fresh: Record "ALT CRM Entity";
        Reading: Text;
    begin
        Initialize();
        asserterror begin
            Fresh.SetRange(Name, 'x');
            Error('cell done');
        end;
        Reading := Outcome();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.');
        Observer.Verify();
    end;

    [Test]
    procedure B29_FreshToCalleeParameter_RaisesArgument()
    // CLAIM: (B29, site unsure) A fresh record to a by-value record parameter of a procedure of a codeunit: the connection error; the call
    //   stack names the procedure.
    var
        Observer: Codeunit "Probe Observer";
        Fresh: Record "ALT CRM Entity";
        Callee: Codeunit "REC CrmOrder Callee";
        Reading: Text;
        Stack: Text;
    begin
        Initialize();
        asserterror begin
            Callee.TakeRow(Fresh);
            Error('cell done');
        end;
        Reading := Outcome();
        Stack := GetLastErrorCallStack();
        Observer.Observe('reading', Reading);
        Observer.Observe('site', Format(StrPos(Stack, 'TakeRow') > 0));
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.');
        Observer.Expect('site', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B30_TemporaryToCalleeParameter_RaisesArgument()
    // CLAIM: (B30, site unsure) A temporary record to a by-value record parameter of a procedure of a codeunit: the connection error; the
    //   call stack names the procedure.
    var
        Observer: Codeunit "Probe Observer";
        TemporaryRow: Record "ALT CRM Entity" temporary;
        Callee: Codeunit "REC CrmOrder Callee";
        Reading: Text;
        Stack: Text;
    begin
        Initialize();
        asserterror begin
            Callee.TakeRow(TemporaryRow);
            Error('cell done');
        end;
        Reading := Outcome();
        Stack := GetLastErrorCallStack();
        Observer.Observe('reading', Reading);
        Observer.Observe('site', Format(StrPos(Stack, 'TakeRow') > 0));
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.');
        Observer.Expect('site', 'Yes');
        Observer.Verify();
    end;

    var
        Log: Codeunit "REC CrmOrder Log";
        Source: Variant;

    // Every test starts here: nothing held, nothing run, and at the end no connection. The Variant is cleared while connected.
    local procedure Initialize()
    begin
        if HasTableConnection(TableConnectionType::CRM, 'LTCMO') then
            Disconnect();
        Connect();
        Clear(Source);
        Disconnect();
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
    begin
        ClearLastError();
        asserterror begin
            Act(Cell);
            Error('cell done');
        end;
        Observer.Observe('reading', Outcome() + '; ran=' + Log.Reading());
    end;

    local procedure Outcome(): Text
    begin
        if GetLastErrorText() = 'cell done' then
            exit('raised=No; code=; text=');
        exit('raised=Yes; code=' + GetLastErrorCode() + '; text=' + GetLastErrorText());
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
        end;
    end;

    local procedure TakeRecords(Records: array[2] of Record "ALT CRM Entity")
    begin
        Log.SetRan();
    end;

    local procedure TakeRecord(Row: Record "ALT CRM Entity")
    begin
    end;

    local procedure TakeTemporary(Row: Record "ALT CRM Entity" temporary)
    begin
    end;

    local procedure TakeVariant(Value: Variant)
    begin
    end;

    local procedure Nothing(var Row: Record "ALT CRM Entity")
    begin
    end;

    local procedure ExitOf(var Row: Record "ALT CRM Entity"): Record "ALT CRM Entity"
    begin
        exit(Row);
    end;
}
