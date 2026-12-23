// Probe: where a record of a table with TableType = CRM moves into a Variant, with and without a table connection (AL Runner issue 10886,
//   AL Runner pull request 10899)
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/variant/variant-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own table 59314, codeunits 59314 (log), 59315 (called procedure and event publisher), 59316
//   (subscriber), test codeunit 59317
// "Filled" = the CRM test connection '@@test@@' registered and set as default, V := Row, then the connection unregistered. The other cells run
//   with no connection registered.
// Readings: one value per cell: whether it raised, the error code and text, whether the called procedure or subscriber ran ("-" when none
//   ran), and IsRecord() of the Variant the cell is about ("No" where that Variant is local to a procedure that raised or never got the
//   value; in V3 to V5 the Variant of the test).
// MEASURED in run 51233888267, the same on BC 27.5, 28.5 and 29.0: every cell as written here. Every move by value of a CRM record into a
//   Variant without a connection raises Argument, from a record or from a filled Variant; only handing the Variant to a var parameter does
//   not.
// BC versions: 27, 28, 29 by CI

// local object: the CRM table the cells move.
table 59314 "REC CrmVar Row"
{
    TableType = CRM;

    fields
    {
        field(1; K; Guid) { }
        field(2; A; Integer) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

// local object: whether the called procedure ran; a single instance, so the called codeunits see it.
codeunit 59314 "REC CrmVar Log"
{
    SingleInstance = true;

    var
        Ran: Text;

    procedure Set(NewRan: Text)
    begin
        Ran := NewRan;
    end;

    procedure Get(): Text
    begin
        exit(Ran);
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

    var
        Log: Codeunit "REC CrmVar Log";
        GlobalRow: Record "REC CrmVar Row";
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
        Row: Record "REC CrmVar Row";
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
        Row: Record "REC CrmVar Row";
        Callee: Codeunit "REC CrmVar Callee";
        Dest: Variant;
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
        Row: Record "REC CrmVar Row";
    begin
        Log.Set('Yes');
        Value := Row;
        IsRec := Value.IsRecord();
    end;

    local procedure AssignFromParameter(var Row: Record "REC CrmVar Row")
    var
        Dest: Variant;
    begin
        Log.Set('Yes');
        Dest := Row;
        IsRec := Dest.IsRecord();
    end;
}
