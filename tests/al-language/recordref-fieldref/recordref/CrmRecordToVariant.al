// Probe: where a record of a table with TableType = CRM moves into a Variant, with and without a table connection (AL Runner issue 10886,
//   AL Runner pull request 10899)
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/variant/variant-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160); shared table "ALT CRM Entity" (60291); own codeunits 59314 (log), 59315 (called procedure and
//   event publisher), 59316 (subscriber), 59318 (implements the own interface of V18), test codeunit 59317
// "Filled" = the CRM test connection '@@test@@' registered and set as default, V := Row, then the connection unregistered. The other cells run
//   with no connection registered.
// Readings: one value per cell: whether it raised, the error code and text, whether the called procedure or subscriber ran ("-" when none
//   ran), and IsRecord() of the Variant the cell is about ("No" where that Variant is local to a procedure that raised or never got the
//   value; in V3 to V5, V12, V14 and V24 the Variant handed over; in V25 the subscriber's parameter).
// MEASURED by an earlier run of this pull request, the same on BC 27.5, 28.5 and 29.0: V1 to V21, then on an own CRM table. Without a
//   connection a move by value of a CRM record raises Argument: a record into a Variant or a record parameter, a filled Variant into a
//   Variant; only handing the filled Variant to a var parameter does not. A temporary record raises nothing (V20).
// PREDICTED, not measured yet: V22 to V25. V22 and V23 (the result discarded) and V24 (a filled Variant into a record parameter) raise
//   Argument; V25 (the event of V10 with a temporary record) runs the subscriber.
// BC versions: 27, 28, 29 by CI

// local object: whether the called procedure ran; a single instance, so the called codeunits see it.
codeunit 59314 "REC CrmVar Log"
{
    SingleInstance = true;

    var
        Ran: Text;
        Got: Boolean;

    procedure Set(NewRan: Text)
    begin
        Ran := NewRan;
        Got := false;
    end;

    procedure Get(): Text
    begin
        exit(Ran);
    end;

    procedure SetGotRecord(Value: Boolean)
    begin
        Got := Value;
    end;

    procedure GotRecord(): Boolean
    begin
        exit(Got);
    end;
}

// local object: the global procedure of V9 and the event publisher of V10.
codeunit 59315 "REC CrmVar Callee"
{
    procedure Take(Value: Variant)
    var
        Log: Codeunit "REC CrmVar Log";
    begin
        Log.Set('Yes');
    end;

    [InternalEvent(false)]
    internal procedure OnTake(Value: Variant)
    begin
    end;
}

// local object: the subscriber of V10.
codeunit 59316 "REC CrmVar Subscriber"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"REC CrmVar Callee", 'OnTake', '', false, false)]
    local procedure OnTake(Value: Variant)
    var
        Log: Codeunit "REC CrmVar Log";
    begin
        Log.Set('Yes');
        Log.SetGotRecord(Value.IsRecord());
    end;
}

// local object: the interface of V18.
interface "REC CrmVar ITake"
{
    procedure Take(Value: Variant);
}

// local object: the implementation of V18.
codeunit 59318 "REC CrmVar Taker" implements "REC CrmVar ITake"
{
    procedure Take(Value: Variant)
    var
        Log: Codeunit "REC CrmVar Log";
    begin
        Log.Set('Yes');
    end;
}

codeunit 59317 "REC CrmVar Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Variant_Assign_FilledToLocalVariant_RaisesArgument()
    // CLAIM: (V1) A Variant filled with the default test connection, the connection unregistered, then W := V into a local Variant: raises
    //   Argument.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Fill();
        Run('V1', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-; isrecord=No');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Assign_FilledToGlobalVariant_RaisesArgument()
    // CLAIM: (V2) The same into a global Variant of the test codeunit: raises Argument.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Fill();
        Run('V2', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-; isrecord=No');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_VarParameter_FilledUnused_Runs()
    // CLAIM: (V3) The filled Variant handed to a var Variant parameter that does not use it: no error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Fill();
        Run('V3', Observer);
        Observer.Expect('reading', 'raised=No; code=; text=; ran=Yes; isrecord=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_VarParameter_FilledCopiedInCallee_RaisesArgument()
    // CLAIM: (V4) The same, the called procedure does W := V: raises Argument inside the called procedure.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Fill();
        Run('V4', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=Yes; isrecord=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_ValueParameter_Filled_RaisesArgument()
    // CLAIM: (V5) The filled Variant handed to a by-value Variant parameter: raises Argument before the called procedure runs.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Fill();
        Run('V5', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-; isrecord=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Assign_RecordToValueParameter_RaisesArgument()
    // CLAIM: (V6) No connection: a by-value Variant parameter is the target, P := Row inside the procedure, which is called with an
    //   Integer: raises Argument inside it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('V6', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=Yes; isrecord=No');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Assign_GlobalRecordToLocalVariant_RaisesArgument()
    // CLAIM: (V7) No connection: a global CRM record variable into a local Variant: raises Argument.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('V7', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-; isrecord=No');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Assign_RecordParameterToLocalVariant_RaisesArgument()
    // CLAIM: (V8) No connection: a var record parameter into a local Variant of the called procedure: raises Argument inside it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('V8', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=Yes; isrecord=No');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_ValueParameter_RecordToOtherCodeunit_RaisesArgument()
    // CLAIM: (V9) No connection: the record handed by value to the Variant parameter of a global procedure of another codeunit: raises
    //   Argument before it runs.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('V9', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-; isrecord=No');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_EventParameter_Record_RaisesArgument()
    // CLAIM: (V10) No connection: the record handed to the Variant parameter of an event publisher: raises Argument before a subscriber
    //   runs.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('V10', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-; isrecord=No');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Assign_FilledLocalToLocalVariant_RaisesArgument()
    // CLAIM: (V11) A local Variant filled with the default test connection, the connection unregistered, then into another local Variant:
    //   raises Argument.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('V11', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-; isrecord=No');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_ValueParameter_FilledLocal_RaisesArgument()
    // CLAIM: (V12) A filled local Variant handed to a by-value Variant parameter: raises Argument before the called procedure runs.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('V12', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-; isrecord=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_RecordValueParameter_Record_RaisesArgumentBeforeCallee()
    // CLAIM: (V13) No connection: the record handed by value to a record parameter of a procedure that assigns it into a Variant: the
    //   handover raises Argument before the procedure runs.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('V13', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-; isrecord=No');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Assign_ValueParameterToLocalVariant_RaisesArgument()
    // CLAIM: (V14) A filled Variant handed by value while the connection is registered, the called procedure unregisters and does W := P:
    //   raises Argument.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('V14', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=Yes; isrecord=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Exit_RecordAsVariantResult_RaisesArgument()
    // CLAIM: (V15) No connection: returning the record from a procedure with a Variant result into a local Variant raises Argument.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('V15', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=Yes; isrecord=No');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Exit_FilledVariantAsResult_RaisesArgument()
    // CLAIM: (V16) A procedure returns the filled Variant and its result goes into a local Variant: raises Argument.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Fill();
        Run('V16', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=Yes; isrecord=No');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Assign_RecordToArrayElement_RaisesArgument()
    // CLAIM: (V17) No connection: the record into an element of an array of Variant: raises Argument.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('V17', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-; isrecord=No');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_InterfaceParameter_Record_RaisesArgument()
    // CLAIM: (V18) No connection: the record handed to the by-value Variant parameter of an interface method: raises Argument before it
    //   runs.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('V18', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-; isrecord=No');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_TryFunctionParameter_Record_ReturnsFalse()
    // CLAIM: (V19) No connection: the record handed to the by-value Variant parameter of a TryFunction whose result is used: the result is
    //   false with the Argument error, the TryFunction does not run.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT CRM Entity";
        Reading: Text;
        Succeeded: Boolean;
    begin
        Initialize();
        asserterror begin
            ClearLastError();
            Succeeded := TryTake(Row);
            Reading := 'raised=No; result=' + Format(Succeeded) + '; code=' + GetLastErrorCode() + '; text=' + GetLastErrorText();
            Error('cell done');
        end;
        if GetLastErrorText() <> 'cell done' then
            Reading := 'raised=Yes; result=-; code=' + GetLastErrorCode() + '; text=' + GetLastErrorText();
        Observer.Observe('reading', Reading + '; ran=' + Log.Get());
        Observer.Expect('reading', 'raised=No; result=No; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Assign_TemporaryRecordToVariants_Succeeds()
    // CLAIM: (V20) Control, no connection: a temporary record of the CRM table into a local Variant and that Variant into another: no
    //   error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('V20', Observer);
        Observer.Expect('reading', 'raised=No; code=; text=; ran=-; isrecord=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_RecordValueParameter_RecordUnused_RaisesArgumentBeforeCallee()
    // CLAIM: (V21) No connection: the record handed by value to a record parameter of a procedure that does not use it: raises Argument
    //   before the procedure runs.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('V21', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-; isrecord=No');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Exit_RecordResultDiscarded_RaisesArgument()
    // CLAIM: (V22) No connection: the procedure of V15 called and its result discarded: raises Argument inside it.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('V22', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=Yes; isrecord=No');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Exit_FilledVariantResultDiscarded_RaisesArgument()
    // CLAIM: (V23) The procedure of V16, returning the filled Variant, called and its result discarded: raises Argument.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Fill();
        Run('V23', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=Yes; isrecord=No');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_RecordValueParameter_FilledVariant_RaisesArgumentBeforeCallee()
    // CLAIM: (V24) A filled Variant handed by value to a record parameter: raises Argument before the procedure runs.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Fill();
        Run('V24', Observer);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; ran=-; isrecord=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_EventParameter_TemporaryRecord_RunsSubscriber()
    // CLAIM: (V25) Control, no connection: the event of V10 raised with a temporary record: no error, the subscriber runs and gets a
    //   record.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Run('V25', Observer);
        Observer.Expect('reading', 'raised=No; code=; text=; ran=Yes; isrecord=Yes');
        Observer.Verify();
    end;

    var
        Log: Codeunit "REC CrmVar Log";
        GlobalRow: Record "ALT CRM Entity";
        GlobalHolder: Variant;
        Source: Variant;
        IsRec: Boolean;

    // Every test starts here: no connection, nothing held, no procedure run.
    local procedure Initialize()
    begin
        if HasTableConnection(TableConnectionType::CRM, 'LTCVM') then
            UnregisterTableConnection(TableConnectionType::CRM, 'LTCVM');
        Clear(GlobalHolder);
        Clear(Source);
        IsRec := false;
        Log.Set('-');
        ClearLastError();
    end;

    // Fills Source with a CRM record while the test connection is the default one, then unregisters it.
    local procedure Fill()
    var
        Row: Record "ALT CRM Entity";
    begin
        RegisterTableConnection(TableConnectionType::CRM, 'LTCVM', '@@test@@');
        SetDefaultTableConnection(TableConnectionType::CRM, 'LTCVM');
        Source := Row;
        UnregisterTableConnection(TableConnectionType::CRM, 'LTCVM');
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
        Observer.Observe('reading', Reading + '; ran=' + Log.Get() + '; isrecord=' + Format(IsRec));
    end;

    local procedure Act(Cell: Text)
    var
        Row: Record "ALT CRM Entity";
        Callee: Codeunit "REC CrmVar Callee";
        Dest: Variant;
        TemporaryRow: Record "ALT CRM Entity" temporary;
        TakerCodeunit: Codeunit "REC CrmVar Taker";
        Taker: Interface "REC CrmVar ITake";
        Held: Variant;
        Other: Variant;
        Holders: array[2] of Variant;
        Number: Integer;
    begin
        case Cell of
            'V1':
                begin
                    Dest := Source;
                    IsRec := Dest.IsRecord();
                end;
            'V2':
                begin
                    GlobalHolder := Source;
                    IsRec := GlobalHolder.IsRecord();
                end;
            'V3':
                begin
                    IsRec := Source.IsRecord();
                    Ignore(Source);
                end;
            'V4':
                begin
                    IsRec := Source.IsRecord();
                    CopyInside(Source);
                end;
            'V5':
                begin
                    IsRec := Source.IsRecord();
                    IgnoreValue(Source);
                end;
            'V6':
                AssignToParameter(Number);
            'V7':
                begin
                    Dest := GlobalRow;
                    IsRec := Dest.IsRecord();
                end;
            'V8':
                AssignFromParameter(Row);
            'V9':
                Callee.Take(Row);
            'V10':
                Callee.OnTake(Row);
            'V11':
                begin
                    FillInto(Held);
                    Dest := Held;
                    IsRec := Dest.IsRecord();
                end;
            'V12':
                begin
                    FillInto(Held);
                    IsRec := Held.IsRecord();
                    IgnoreValue(Held);
                end;
            'V13':
                AssignFromValueParameter(Row);
            'V14':
                begin
                    RegisterTableConnection(TableConnectionType::CRM, 'LTCVM', '@@test@@');
                    SetDefaultTableConnection(TableConnectionType::CRM, 'LTCVM');
                    Held := Row;
                    IsRec := Held.IsRecord();
                    UnregisterThenCopy(Held);
                end;
            'V15':
                Dest := ReturnRow();
            'V16':
                begin
                    Dest := ReturnSource();
                    IsRec := Dest.IsRecord();
                end;
            'V17':
                begin
                    Holders[1] := Row;
                    IsRec := Holders[1].IsRecord();
                end;
            'V18':
                begin
                    Taker := TakerCodeunit;
                    Taker.Take(Row);
                end;
            'V20':
                begin
                    Dest := TemporaryRow;
                    Other := Dest;
                    IsRec := Other.IsRecord();
                end;
            'V21':
                IgnoreRecord(Row);
            'V22':
                ReturnRow();
            'V23':
                ReturnSource();
            'V24':
                begin
                    IsRec := Source.IsRecord();
                    IgnoreRecord(Source);
                end;
            'V25':
                begin
                    Callee.OnTake(TemporaryRow);
                    IsRec := Log.GotRecord();
                end;
        end;
    end;

    local procedure Ignore(var Value: Variant)
    begin
        Log.Set('Yes');
    end;

    local procedure CopyInside(var Value: Variant)
    var
        Copied: Variant;
    begin
        Log.Set('Yes');
        Copied := Value;
    end;

    local procedure IgnoreValue(Value: Variant)
    begin
        Log.Set('Yes');
    end;

    local procedure AssignToParameter(Value: Variant)
    var
        Row: Record "ALT CRM Entity";
    begin
        Log.Set('Yes');
        Value := Row;
        IsRec := Value.IsRecord();
    end;

    local procedure AssignFromParameter(var Row: Record "ALT CRM Entity")
    var
        Dest: Variant;
    begin
        Log.Set('Yes');
        Dest := Row;
        IsRec := Dest.IsRecord();
    end;

    local procedure FillInto(var Value: Variant)
    var
        Row: Record "ALT CRM Entity";
    begin
        RegisterTableConnection(TableConnectionType::CRM, 'LTCVM', '@@test@@');
        SetDefaultTableConnection(TableConnectionType::CRM, 'LTCVM');
        Value := Row;
        UnregisterTableConnection(TableConnectionType::CRM, 'LTCVM');
    end;

    local procedure IgnoreRecord(Row: Record "ALT CRM Entity")
    begin
        Log.Set('Yes');
    end;

    local procedure AssignFromValueParameter(Row: Record "ALT CRM Entity")
    var
        Dest: Variant;
    begin
        Log.Set('Yes');
        Dest := Row;
        IsRec := Dest.IsRecord();
    end;

    local procedure UnregisterThenCopy(Value: Variant)
    var
        Copied: Variant;
    begin
        Log.Set('Yes');
        UnregisterTableConnection(TableConnectionType::CRM, 'LTCVM');
        Copied := Value;
    end;

    local procedure ReturnRow(): Variant
    var
        Row: Record "ALT CRM Entity";
    begin
        Log.Set('Yes');
        exit(Row);
    end;

    local procedure ReturnSource(): Variant
    begin
        Log.Set('Yes');
        exit(Source);
    end;

    [TryFunction]
    local procedure TryTake(Value: Variant)
    begin
        Log.Set('Yes');
    end;
}
