// Probe: the by-value moves of a record of a table with TableType = CRM that CrmRecordToVariant.al does not have (AL Runner issue 10886,
//   AL Runner pull request 11232)
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/variant/variant-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160); shared table "ALT CRM Entity" (60291); own table 59323, codeunits 59323 (log),
//   59324 (event publisher), 59325 (subscribers), test codeunit 59326
// No CRM table connection is registered except where a cell says "filled" or "connected" (the test connection '@@test@@').
// Readings: one value per cell: whether it raised, the error code and text, whether the receiving procedure or subscriber ran ("-" when none
//   ran), and whether the procedure that returns the record reached its last statement ("-" when the cell calls none).
// MEASURED in run 51286537741, the same on BC 27.5, 28.5 and 29.0: every cell as written here. Without a connection a move raises Argument
//   when the source or the target record is a stored CRM record: W1 to W9, W11, W13, W14, W16, W18 to W20, W23 to W27, W29 to W33, W35, W38
//   and W40. That includes a temporary record into a by-value parameter that is not temporary (W35) or out of a Variant into a stored
//   record (W38), and TransferFields into an ordinary table (W40). A move between temporary records, into a var parameter, or of a result
//   left without exit(value) is none and raises nothing: W10, W12, W15, W21, W22, W34, W36, W37 and W39. Moving such a result on
//   afterwards is a move again (W7, W20). W28 has a connection and raises nothing. Whole arrays cannot be assigned (AL0145).
// BC versions: 27, 28, 29 by CI

// local object: an ordinary table that shares only field 2 (number and type) with "ALT CRM Entity", so that TransferFields has one field to move.
table 59323 "REC CrmMove Target"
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
codeunit 59323 "REC CrmMove Log"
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
        exit('; ran=' + Ran + '; reached=' + Reached);
    end;
}

// local object: the event publisher.
codeunit 59324 "REC CrmMove Publisher"
{
    [InternalEvent(false)]
    internal procedure OnVarRecordByValue(var Row: Record "ALT CRM Entity")
    begin
    end;

    [InternalEvent(false)]
    internal procedure OnVarRecordByVar(var Row: Record "ALT CRM Entity")
    begin
    end;

    [InternalEvent(false)]
    internal procedure OnVarVariant(var Value: Variant)
    begin
    end;

    [InternalEvent(false)]
    internal procedure OnRecordArray(Rows: array[2] of Record "ALT CRM Entity")
    begin
    end;
}

// local object: the subscribers of the events.
codeunit 59325 "REC CrmMove Subscriber"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"REC CrmMove Publisher", 'OnVarRecordByValue', '', false, false)]
    local procedure TakesByValue(Row: Record "ALT CRM Entity")
    var
        Log: Codeunit "REC CrmMove Log";
    begin
        Log.SetRan();
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"REC CrmMove Publisher", 'OnVarRecordByVar', '', false, false)]
    local procedure TakesByVar(var Row: Record "ALT CRM Entity")
    var
        Log: Codeunit "REC CrmMove Log";
    begin
        Log.SetRan();
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"REC CrmMove Publisher", 'OnVarVariant', '', false, false)]
    local procedure TakesVariantByValue(Value: Variant)
    var
        Log: Codeunit "REC CrmMove Log";
    begin
        Log.SetRan();
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"REC CrmMove Publisher", 'OnRecordArray', '', false, false)]
    local procedure TakesRecordArray(Rows: array[2] of Record "ALT CRM Entity")
    var
        Log: Codeunit "REC CrmMove Log";
    begin
        Log.SetRan();
    end;
}

codeunit 59326 "REC CrmMove Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Record_ResultOfRecordType_Discarded_RaisesArgument()
    // CLAIM: (W1) The result of a procedure with a Record return type discarded: raises Argument.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('W1', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-; reached=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Record_Assign_ResultToRecord_RaisesArgument()
    // CLAIM: (W2) The Record result assigned to a record variable: raises Argument.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('W2', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-; reached=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Assign_RecordResultToLocalVariant_RaisesArgument()
    // CLAIM: (W3) The Record result into a local Variant: raises Argument.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('W3', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-; reached=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Assign_RecordResultToArrayElement_RaisesArgument()
    // CLAIM: (W4) The Record result into an element of an array of Variant: raises Argument.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('W4', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-; reached=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_ValueParameter_RecordResult_RaisesArgument()
    // CLAIM: (W5) The Record result handed to a by-value Variant parameter: raises Argument, the procedure does not run.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('W5', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-; reached=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Record_ValueParameter_RecordResult_RaisesArgument()
    // CLAIM: (W6) The Record result handed to a by-value record parameter: raises Argument, the procedure does not run.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('W6', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-; reached=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Assign_NamedRecordResultToLocalVariant_RaisesArgument()
    // CLAIM: (W7) As W3 with a named Record result left by the end of the body: raises Argument.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('W7', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-; reached=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Record_Assign_RecordToRecord_RaisesArgument()
    // CLAIM: (W8) A record assigned to another record variable: raises Argument.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('W8', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-; reached=-');
        Observer.Verify();
    end;

    [Test]
    procedure Record_TemporaryParameter_StoredRecord_RaisesArgument()
    // CLAIM: (W9) A stored record variable handed to a by-value temporary record parameter: raises Argument, the procedure does not run.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('W9', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-; reached=-');
        Observer.Verify();
    end;

    [Test]
    procedure Record_TemporaryParameter_TemporaryRecord_Runs()
    // CLAIM: (W10) A temporary record variable handed to a by-value temporary record parameter: no error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('W10', Observer);
        Observer.Expect('reading', 'raised=No; code=; text=; ran=Yes; reached=-');
        Observer.Verify();
    end;

    [Test]
    procedure Record_EventVarParameter_ValueSubscriber_RaisesArgument()
    // CLAIM: (W11) A publisher with a var record parameter and a subscriber that takes it by value: raises Argument, the subscriber does
    //   not run.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('W11', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-; reached=-');
        Observer.Verify();
    end;

    [Test]
    procedure Record_EventVarParameter_VarSubscriber_Runs()
    // CLAIM: (W12) Control: the same with a var subscriber parameter: no error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('W12', Observer);
        Observer.Expect('reading', 'raised=No; code=; text=; ran=Yes; reached=-');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_EventVarParameter_ValueSubscriber_RaisesArgument()
    // CLAIM: (W13) A publisher with a var Variant parameter holding the filled Variant, the subscriber takes the Variant by value: raises
    //   Argument, the subscriber does not run.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Fill();
        Run('W13', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-; reached=-');
        Observer.Verify();
    end;

    [Test]
    procedure Record_ArrayValueParameter_Records_RaisesArgument()
    // CLAIM: (W14) An array of CRM records handed to a by-value array parameter: raises Argument, the procedure does not run.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('W14', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-; reached=-');
        Observer.Verify();
    end;

    [Test]
    procedure Record_ArrayVarParameter_Records_Runs()
    // CLAIM: (W15) Control: the same array handed to a var array parameter: no error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('W15', Observer);
        Observer.Expect('reading', 'raised=No; code=; text=; ran=Yes; reached=-');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_ArrayValueParameter_FilledElement_RaisesArgument()
    // CLAIM: (W16) An array of Variant with one filled element handed to a by-value array parameter: raises Argument, the procedure does
    //   not run.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('W16', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-; reached=-');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Exit_AfterVarParameterWrite_KeepsTheWrite()
    // CLAIM: (W18) A procedure writes its var parameter and then does exit(Row) with a Variant result, the call inside asserterror: raises
    //   Argument and the caller sees the written value.
    var
        Observer: Codeunit "Probe Observer";
        Value: Variant;
        N: Integer;
    begin
        Initialize();
        asserterror begin
            Value := ResultAfterWrite(N);
            Error('cell done');
        end;
        Observer.Observe('reading', Outcome());
        Observer.Observe('n', Format(N));
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-; reached=Yes');
        Observer.Expect('n', '1');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Exit_Error_CallStackNamesProcedure()
    // CLAIM: (W19) The same raise: GetLastErrorCallStack names the procedure whose exit raised.
    var
        Observer: Codeunit "Probe Observer";
        Value: Variant;
        Stack: Text;
        N: Integer;
    begin
        Initialize();
        asserterror begin
            Value := ResultAfterWrite(N);
            Error('cell done');
        end;
        Stack := GetLastErrorCallStack();
        Observer.Observe('reading', Outcome());
        Observer.Observe('stack names it', Format(StrPos(Stack, 'ResultAfterWrite') > 0));
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-; reached=Yes');
        Observer.Expect('stack names it', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Exit_NamedVariantResultFilledThenUnregistered_RaisesArgument()
    // CLAIM: (W20) A named Variant result filled while connected, the connection unregistered inside, the procedure left by the end of its
    //   body: raises Argument.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('W20', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-; reached=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Record_NamedRecordResult_Discarded_Runs()
    // CLAIM: (W21) The result of a procedure with a named Record result, left by the end of the body, discarded: no error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('W21', Observer);
        Observer.Expect('reading', 'raised=No; code=; text=; ran=-; reached=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Record_RecordResultBareExit_Discarded_Runs()
    // CLAIM: (W22) A procedure with an unnamed Record result left by a bare exit, the result discarded: no error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('W22', Observer);
        Observer.Expect('reading', 'raised=No; code=; text=; ran=-; reached=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Record_Assign_StoredToTemporary_RaisesArgument()
    // CLAIM: (W23) A stored record assigned to a temporary record variable: raises Argument.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('W23', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-; reached=-');
        Observer.Verify();
    end;

    [Test]
    procedure Record_Assign_TemporaryToStored_RaisesArgument()
    // CLAIM: (W24) A temporary record assigned to a stored record variable: raises Argument.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('W24', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-; reached=-');
        Observer.Verify();
    end;

    [Test]
    procedure Record_Assign_RecordToArrayElement_RaisesArgument()
    // CLAIM: (W25) A record assigned to an element of an array of records: raises Argument.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('W25', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-; reached=-');
        Observer.Verify();
    end;

    [Test]
    procedure Record_ResultOfTemporaryRecord_Discarded_RaisesArgument()
    // CLAIM: (W26) A procedure with a Record result that does exit of a temporary record, the result discarded: raises Argument.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('W26', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-; reached=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Record_Exit_AfterVarParameterWrite_KeepsTheWrite()
    // CLAIM: (W27) A procedure with a Record result writes its var parameter, then does exit(Row); the result assigned inside asserterror:
    //   raises Argument and the caller sees the written value.
    var
        Observer: Codeunit "Probe Observer";
        OtherRow: Record "ALT CRM Entity";
        N: Integer;
    begin
        Initialize();
        asserterror begin
            OtherRow := RecordResultAfterWrite(N);
            Error('cell done');
        end;
        Observer.Observe('reading', Outcome());
        Observer.Observe('n', Format(N));
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-; reached=Yes');
        Observer.Expect('n', '1');
        Observer.Verify();
    end;

    [Test]
    procedure Record_Assign_RecordToRecordWhileConnected_Runs()
    // CLAIM: (W28) Control for W8: the same assignment with the test connection registered and default: no error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('W28', Observer);
        Observer.Expect('reading', 'raised=No; code=; text=; ran=-; reached=-');
        Observer.Verify();
    end;

    [Test]
    procedure Record_Assign_RecordToItself_RaisesArgument()
    // CLAIM: (W29) A record variable assigned to itself: raises Argument.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('W29', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-; reached=-');
        Observer.Verify();
    end;

    [Test]
    procedure Record_Copy_StoredToTemporary_RaisesArgument()
    // CLAIM: (W30) Copy from a stored record into a temporary record variable: raises Argument.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('W30', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-; reached=-');
        Observer.Verify();
    end;

    [Test]
    procedure Record_TransferFields_StoredToTemporary_RaisesArgument()
    // CLAIM: (W31) TransferFields from a stored record into a temporary record variable: raises Argument.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('W31', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-; reached=-');
        Observer.Verify();
    end;

    [Test]
    procedure Record_TemporaryResult_StoredRecord_RaisesArgument()
    // CLAIM: (W32) A procedure whose result is declared temporary does exit of a stored record, the result discarded: raises
    //   Argument.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('W32', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-; reached=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Record_EventArrayValueParameter_RaisesArgument()
    // CLAIM: (W33) An event publisher with a by-value array parameter of records, raised with an array of stored records: raises Argument,
    //   the subscriber does not run.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('W33', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-; reached=-');
        Observer.Verify();
    end;

    [Test]
    procedure Record_TemporaryResult_TemporaryRecord_Runs()
    // CLAIM: (W34) A procedure whose result is declared temporary does exit of a temporary record, the result discarded: no error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('W34', Observer);
        Observer.Expect('reading', 'raised=No; code=; text=; ran=-; reached=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Record_ValueParameter_TemporaryRecord_RaisesArgument()
    // CLAIM: (W35) A temporary record handed to a by-value record parameter that is not declared temporary: raises Argument, the
    //   procedure does not run.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('W35', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-; reached=-');
        Observer.Verify();
    end;

    [Test]
    procedure Record_Assign_TemporaryToTemporary_Runs()
    // CLAIM: (W36) Control: a temporary record assigned to another temporary record variable: no error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('W36', Observer);
        Observer.Expect('reading', 'raised=No; code=; text=; ran=-; reached=-');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Exit_NamedVariantResult_Discarded_Runs()
    // CLAIM: (W37) The procedure of W20, a named Variant result filled while connected and left by the end of the body, its result
    //   discarded: no error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('W37', Observer);
        Observer.Expect('reading', 'raised=No; code=; text=; ran=-; reached=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Record_Assign_TemporaryInVariantToStored_RaisesArgument()
    // CLAIM: (W38) A Variant holding a temporary record assigned to a stored record variable: raises Argument.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('W38', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-; reached=-');
        Observer.Verify();
    end;

    [Test]
    procedure Record_Copy_TemporaryToTemporary_Runs()
    // CLAIM: (W39) Copy from a temporary record into another temporary record variable: no error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('W39', Observer);
        Observer.Expect('reading', 'raised=No; code=; text=; ran=-; reached=-');
        Observer.Verify();
    end;

    [Test]
    procedure Record_TransferFields_StoredToOrdinaryTable_RaisesArgument()
    // CLAIM: (W40) TransferFields from a stored record into a record of an ordinary table: raises Argument.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('W40', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-; reached=-');
        Observer.Verify();
    end;

    var
        Log: Codeunit "REC CrmMove Log";
        Source: Variant;

    // Every test starts here: no connection, nothing held, nothing run.
    local procedure Initialize()
    begin
        if HasTableConnection(TableConnectionType::CRM, 'LTCMV') then
            UnregisterTableConnection(TableConnectionType::CRM, 'LTCMV');
        Clear(Source);
        Log.Reset();
        ClearLastError();
    end;

    local procedure Connect()
    begin
        RegisterTableConnection(TableConnectionType::CRM, 'LTCMV', '@@test@@');
        SetDefaultTableConnection(TableConnectionType::CRM, 'LTCMV');
    end;

    local procedure Disconnect()
    begin
        UnregisterTableConnection(TableConnectionType::CRM, 'LTCMV');
    end;

    // Fills Source with a CRM record while connected, then unregisters the connection.
    local procedure Fill()
    begin
        FillInto(Source);
    end;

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
        Observer.Observe('reading', Outcome());
    end;

    local procedure Outcome(): Text
    begin
        if GetLastErrorText() = 'cell done' then
            exit('raised=No; code=; text=' + Log.Reading());
        exit('raised=Yes; code=' + GetLastErrorCode() + '; text=' + GetLastErrorText() + Log.Reading());
    end;

    local procedure Act(Cell: Text)
    var
        Row: Record "ALT CRM Entity";
        OtherRow: Record "ALT CRM Entity";
        TemporaryRow: Record "ALT CRM Entity" temporary;
        OtherTemporaryRow: Record "ALT CRM Entity" temporary;
        OrdinaryRow: Record "REC CrmMove Target";
        Rows: array[2] of Record "ALT CRM Entity";
        Publisher: Codeunit "REC CrmMove Publisher";
        Dest: Variant;
        Values: array[2] of Variant;
    begin
        case Cell of
            'W1':
                GetRow();
            'W2':
                OtherRow := GetRow();
            'W3':
                Dest := GetRow();
            'W4':
                Values[1] := GetRow();
            'W5':
                TakeVariant(GetRow());
            'W6':
                TakeRecord(GetRow());
            'W7':
                Dest := GetNamedRow();
            'W8':
                OtherRow := Row;
            'W9':
                TakeTemporary(Row);
            'W10':
                TakeTemporary(TemporaryRow);
            'W11':
                Publisher.OnVarRecordByValue(Row);
            'W12':
                Publisher.OnVarRecordByVar(Row);
            'W13':
                Publisher.OnVarVariant(Source);
            'W14':
                TakeRecords(Rows);
            'W15':
                TakeRecordsByVar(Rows);
            'W16':
                begin
                    FillInto(Values[1]);
                    TakeVariants(Values);
                end;
            'W20':
                Dest := NamedVariantResult();
            'W21':
                GetNamedRow();
            'W22':
                GetRowByBareExit();
            'W23':
                TemporaryRow := Row;
            'W24':
                Row := TemporaryRow;
            'W25':
                Rows[1] := Row;
            'W26':
                GetTemporaryRow();
            'W29':
                Row := Row;
            'W30':
                TemporaryRow.Copy(Row);
            'W31':
                TemporaryRow.TransferFields(Row);
            'W32':
                GetTemporaryDeclared();
            'W33':
                Publisher.OnRecordArray(Rows);
            'W34':
                GetTemporaryFromTemporary();
            'W35':
                TakeRecord(TemporaryRow);
            'W36':
                OtherTemporaryRow := TemporaryRow;
            'W37':
                NamedVariantResult();
            'W38':
                begin
                    Dest := TemporaryRow;
                    Row := Dest;
                end;
            'W39':
                OtherTemporaryRow.Copy(TemporaryRow);
            'W40':
                OrdinaryRow.TransferFields(Row);
            'W28':
                begin
                    Connect();
                    OtherRow := Row;
                    Disconnect();
                end;
        end;
    end;

    local procedure GetRow(): Record "ALT CRM Entity"
    var
        Row: Record "ALT CRM Entity";
    begin
        Log.SetReached();
        exit(Row);
    end;

    local procedure GetNamedRow() Result: Record "ALT CRM Entity"
    begin
        Log.SetReached();
    end;

    local procedure GetRowByBareExit(): Record "ALT CRM Entity"
    begin
        Log.SetReached();
        exit;
    end;

    local procedure GetTemporaryRow(): Record "ALT CRM Entity"
    var
        TemporaryRow: Record "ALT CRM Entity" temporary;
    begin
        Log.SetReached();
        exit(TemporaryRow);
    end;

    local procedure RecordResultAfterWrite(var N: Integer): Record "ALT CRM Entity"
    var
        Row: Record "ALT CRM Entity";
    begin
        N := 1;
        Log.SetReached();
        exit(Row);
    end;

    local procedure GetTemporaryDeclared(): Record "ALT CRM Entity" temporary
    var
        Row: Record "ALT CRM Entity";
    begin
        Log.SetReached();
        exit(Row);
    end;

    local procedure GetTemporaryFromTemporary(): Record "ALT CRM Entity" temporary
    var
        TemporaryRow: Record "ALT CRM Entity" temporary;
    begin
        Log.SetReached();
        exit(TemporaryRow);
    end;

    local procedure ResultAfterWrite(var N: Integer): Variant
    var
        Row: Record "ALT CRM Entity";
    begin
        N := 1;
        Log.SetReached();
        exit(Row);
    end;

    local procedure NamedVariantResult() Result: Variant
    var
        Row: Record "ALT CRM Entity";
    begin
        Connect();
        Result := Row;
        Disconnect();
        Log.SetReached();
    end;

    local procedure TakeVariant(Value: Variant)
    begin
        Log.SetRan();
    end;

    local procedure TakeRecord(Row: Record "ALT CRM Entity")
    begin
        Log.SetRan();
    end;

    local procedure TakeTemporary(Row: Record "ALT CRM Entity" temporary)
    begin
        Log.SetRan();
    end;

    local procedure TakeRecords(Rows: array[2] of Record "ALT CRM Entity")
    begin
        Log.SetRan();
    end;

    local procedure TakeRecordsByVar(var Rows: array[2] of Record "ALT CRM Entity")
    begin
        Log.SetRan();
    end;

    local procedure TakeVariants(Values: array[2] of Variant)
    begin
        Log.SetRan();
    end;
}
