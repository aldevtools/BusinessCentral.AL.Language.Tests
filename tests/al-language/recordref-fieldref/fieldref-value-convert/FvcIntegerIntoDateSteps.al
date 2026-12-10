// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-value-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); table 73490 "LT FVR Row" (FvcTemporalIntoNumberPlaces.al, field 5 DateF is the Date field); test
//   codeunit 73486
// Probe (AL Runner issue 9264): does a step between RecordRef.Open and the write of X (a typed Integer of 1) into the Date field change
//   BC's answer? Codeunit 73493 (FvcTemporalIntoNumberPlaces.al), codeunit 73494 (FvcIntegerIntoDateRecordStates.al) and codeunit 73485
//   (FvcIntegerIntoDateAssertError.al) measure the write right after RR.Open and RR.Field. AL Runner serves only measured shapes, so this
//   file measures six steps in between:
//     commit      Commit() after FR := RR.Field(5) (the test carries [TransactionModel(TransactionModel::AutoCommit)], the pattern of
//                 TestTransactionModelAutoRollback.al Test06)
//     reopen      RR.Close() and RR.Open(same table) again after the first Open, then FR := RR.Field(5)
//     secondrr    a second RecordRef opened on the same table (RR2.Open) after FR := RR.Field(5); the write goes through the first
//     datefirst   FR.Value := 2026-01-15 first, then the Integer write through the same FieldRef
//     nopcall     a call of a local procedure that does nothing, after FR := RR.Field(5)
//     rolledback  asserterror Error('x') after FR := RR.Field(5)
//   Write frames; the Open, the Field call, the step and the write all sit in the test method's own frame:
//     _tryfn      Ok := TryW(FR, X), FR.Value := X in a TryFunction with FR by var (as in codeunits 73493 and 73494); reading <cell>_try
//     _aserr      asserterror FR.Value := X (as in codeunit 73485)
//     _aserrv     asserterror FR.Value(X), the method form of the _aserr write
//     _tryfnv     Ok := TryV(FR, X), FR.Value(X) in a TryFunction with FR by var, the method form of the _tryfn write; reading <cell>_try
//   Each cell: Initialize() (DeleteAll of the table), X := 1, ClearLastError, RR.Open, then the step and the write in the order above.
//   Readings: <cell>|text and <cell>|code (ObserveError; for a _tryfn or _tryfnv cell whose TryFunction returned true, 'none' for both)
//   and <cell>_after (Format(FR.Value, 0, 9) after the write). One test per cell.
//   Asserted, all 24 cells: the _tryfn and _aserr cells of every step (CI run 47785122705), the _aserrv cells (CI run 48350196272) and
//   the _tryfnv cells (CI run 48483608679), each measured on 27.5, 28.5 and 29.0 and asserted verbatim. No step changes the answer, and
//   FR.Value(X) gives the same answer as FR.Value := X after every step, in both frames. Every write fails, and every TryFunction
//   returns false (No):
//     BC 28.5 and 29.0: 'The format of the Date '1' does not match your device's date settings.\\Make sure that the day, month, and year
//       are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format
//       'yyyy-mm-dd'.' (Evaluate:Conversion), the same as codeunits 73493, 73494 and 73485 measure without a step
//     BC 27.5 (#else): 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.' (Conversion)
//   The failed write leaves the field unchanged on every version: blank ('') after every step except datefirst, where the field keeps
//   2026-01-15.
//   Not measured: a TryFunction whose result is not used.
// BC versions: 27, 28, 29 by CI
codeunit 73486 "LT FVR Date Steps Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryW(var FR: FieldRef; X: Integer)
    begin
        FR.Value := X;
    end;

    // The method form of TryW's write.
    [TryFunction]
    local procedure TryV(var FR: FieldRef; X: Integer)
    begin
        FR.Value(X);
    end;

    local procedure DoNothing()
    begin
    end;

    // Every test's first line: the table starts empty.
    local procedure Initialize()
    var
        Row: Record "LT FVR Row";
    begin
        Row.DeleteAll();
    end;

    local procedure ObserveTry(var Observer: Codeunit "Probe Observer"; Cell: Text; Ok: Boolean)
    begin
        Observer.Observe(Cell + '_try', Format(Ok));
        if Ok then begin
            Observer.Observe(Cell + '|text', 'none');
            Observer.Observe(Cell + '|code', 'none');
        end else
            Observer.ObserveError(Cell);
    end;

    // Commit() between RR.Field and the write. Write frame: a used TryFunction.
    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Commit_TryFunction()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FVR Row");
        FR := RR.Field(5);
        Commit();
        Ok := TryW(FR, X);
        ObserveTry(Observer, 'commit_tryfn', Ok);
        Observer.Observe('commit_tryfn_after', Format(FR.Value, 0, 9));
        Observer.Expect('commit_tryfn_try', 'No');
#if BC28PLUS
        Observer.Expect('commit_tryfn|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('commit_tryfn|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 47785122705 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('commit_tryfn|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('commit_tryfn|code', 'Conversion');
#endif
        Observer.Expect('commit_tryfn_after', '');
        Observer.Verify();
    end;

    // Commit() between RR.Field and the write. Write frame: asserterror in the test method.
    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Commit_AssertError()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FVR Row");
        FR := RR.Field(5);
        Commit();
        asserterror FR.Value := X;
        Observer.ObserveError('commit_aserr');
        Observer.Observe('commit_aserr_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('commit_aserr|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('commit_aserr|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 47785122705 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('commit_aserr|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('commit_aserr|code', 'Conversion');
#endif
        Observer.Expect('commit_aserr_after', '');
        Observer.Verify();
    end;

    // RR.Close() and RR.Open() again before RR.Field. Write frame: a used TryFunction.
    [Test]
    procedure Reopen_TryFunction()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FVR Row");
        RR.Close();
        RR.Open(Database::"LT FVR Row");
        FR := RR.Field(5);
        Ok := TryW(FR, X);
        ObserveTry(Observer, 'reopen_tryfn', Ok);
        Observer.Observe('reopen_tryfn_after', Format(FR.Value, 0, 9));
        Observer.Expect('reopen_tryfn_try', 'No');
#if BC28PLUS
        Observer.Expect('reopen_tryfn|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('reopen_tryfn|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 47785122705 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('reopen_tryfn|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('reopen_tryfn|code', 'Conversion');
#endif
        Observer.Expect('reopen_tryfn_after', '');
        Observer.Verify();
    end;

    // RR.Close() and RR.Open() again before RR.Field. Write frame: asserterror in the test method.
    [Test]
    procedure Reopen_AssertError()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FVR Row");
        RR.Close();
        RR.Open(Database::"LT FVR Row");
        FR := RR.Field(5);
        asserterror FR.Value := X;
        Observer.ObserveError('reopen_aserr');
        Observer.Observe('reopen_aserr_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('reopen_aserr|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('reopen_aserr|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 47785122705 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('reopen_aserr|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('reopen_aserr|code', 'Conversion');
#endif
        Observer.Expect('reopen_aserr_after', '');
        Observer.Verify();
    end;

    // RR2.Open(same table) between RR.Field and the write. Write frame: a used TryFunction.
    [Test]
    procedure SecondRecordRef_TryFunction()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        RR2: RecordRef;
        Ok: Boolean;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FVR Row");
        FR := RR.Field(5);
        RR2.Open(Database::"LT FVR Row");
        Ok := TryW(FR, X);
        ObserveTry(Observer, 'secondrr_tryfn', Ok);
        Observer.Observe('secondrr_tryfn_after', Format(FR.Value, 0, 9));
        Observer.Expect('secondrr_tryfn_try', 'No');
#if BC28PLUS
        Observer.Expect('secondrr_tryfn|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('secondrr_tryfn|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 47785122705 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('secondrr_tryfn|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('secondrr_tryfn|code', 'Conversion');
#endif
        Observer.Expect('secondrr_tryfn_after', '');
        Observer.Verify();
    end;

    // RR2.Open(same table) between RR.Field and the write. Write frame: asserterror in the test method.
    [Test]
    procedure SecondRecordRef_AssertError()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        RR2: RecordRef;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FVR Row");
        FR := RR.Field(5);
        RR2.Open(Database::"LT FVR Row");
        asserterror FR.Value := X;
        Observer.ObserveError('secondrr_aserr');
        Observer.Observe('secondrr_aserr_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('secondrr_aserr|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('secondrr_aserr|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 47785122705 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('secondrr_aserr|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('secondrr_aserr|code', 'Conversion');
#endif
        Observer.Expect('secondrr_aserr_after', '');
        Observer.Verify();
    end;

    // FR.Value := 2026-01-15 between RR.Field and the write. Write frame: a used TryFunction.
    [Test]
    procedure DateFirst_TryFunction()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FVR Row");
        FR := RR.Field(5);
        FR.Value := 20260115D;
        Ok := TryW(FR, X);
        ObserveTry(Observer, 'datefirst_tryfn', Ok);
        Observer.Observe('datefirst_tryfn_after', Format(FR.Value, 0, 9));
        Observer.Expect('datefirst_tryfn_try', 'No');
#if BC28PLUS
        Observer.Expect('datefirst_tryfn|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('datefirst_tryfn|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 47785122705 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('datefirst_tryfn|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('datefirst_tryfn|code', 'Conversion');
#endif
        Observer.Expect('datefirst_tryfn_after', '2026-01-15');
        Observer.Verify();
    end;

    // FR.Value := 2026-01-15 between RR.Field and the write. Write frame: asserterror in the test method.
    [Test]
    procedure DateFirst_AssertError()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FVR Row");
        FR := RR.Field(5);
        FR.Value := 20260115D;
        asserterror FR.Value := X;
        Observer.ObserveError('datefirst_aserr');
        Observer.Observe('datefirst_aserr_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('datefirst_aserr|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('datefirst_aserr|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 47785122705 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('datefirst_aserr|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('datefirst_aserr|code', 'Conversion');
#endif
        Observer.Expect('datefirst_aserr_after', '2026-01-15');
        Observer.Verify();
    end;

    // A call of a local procedure that does nothing between RR.Field and the write. Write frame: a used TryFunction.
    [Test]
    procedure NoOpCall_TryFunction()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FVR Row");
        FR := RR.Field(5);
        DoNothing();
        Ok := TryW(FR, X);
        ObserveTry(Observer, 'nopcall_tryfn', Ok);
        Observer.Observe('nopcall_tryfn_after', Format(FR.Value, 0, 9));
        Observer.Expect('nopcall_tryfn_try', 'No');
#if BC28PLUS
        Observer.Expect('nopcall_tryfn|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nopcall_tryfn|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 47785122705 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('nopcall_tryfn|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nopcall_tryfn|code', 'Conversion');
#endif
        Observer.Expect('nopcall_tryfn_after', '');
        Observer.Verify();
    end;

    // A call of a local procedure that does nothing between RR.Field and the write. Write frame: asserterror in the test method.
    [Test]
    procedure NoOpCall_AssertError()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FVR Row");
        FR := RR.Field(5);
        DoNothing();
        asserterror FR.Value := X;
        Observer.ObserveError('nopcall_aserr');
        Observer.Observe('nopcall_aserr_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('nopcall_aserr|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nopcall_aserr|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 47785122705 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('nopcall_aserr|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nopcall_aserr|code', 'Conversion');
#endif
        Observer.Expect('nopcall_aserr_after', '');
        Observer.Verify();
    end;

    // asserterror Error('x') between RR.Field and the write. Write frame: a used TryFunction.
    [Test]
    procedure RolledBackError_TryFunction()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FVR Row");
        FR := RR.Field(5);
        asserterror Error('x');
        Ok := TryW(FR, X);
        ObserveTry(Observer, 'rolledback_tryfn', Ok);
        Observer.Observe('rolledback_tryfn_after', Format(FR.Value, 0, 9));
        Observer.Expect('rolledback_tryfn_try', 'No');
#if BC28PLUS
        Observer.Expect('rolledback_tryfn|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('rolledback_tryfn|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 47785122705 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('rolledback_tryfn|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('rolledback_tryfn|code', 'Conversion');
#endif
        Observer.Expect('rolledback_tryfn_after', '');
        Observer.Verify();
    end;

    // asserterror Error('x') between RR.Field and the write. Write frame: asserterror in the test method.
    [Test]
    procedure RolledBackError_AssertError()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FVR Row");
        FR := RR.Field(5);
        asserterror Error('x');
        asserterror FR.Value := X;
        Observer.ObserveError('rolledback_aserr');
        Observer.Observe('rolledback_aserr_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('rolledback_aserr|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('rolledback_aserr|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 47785122705 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('rolledback_aserr|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('rolledback_aserr|code', 'Conversion');
#endif
        Observer.Expect('rolledback_aserr_after', '');
        Observer.Verify();
    end;

    // Commit() between RR.Field and the write. Write: asserterror FR.Value(X) in the test method.
    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Commit_AssertErrorValue()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FVR Row");
        FR := RR.Field(5);
        Commit();
        asserterror FR.Value(X);
        Observer.ObserveError('commit_aserrv');
        Observer.Observe('commit_aserrv_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('commit_aserrv|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('commit_aserrv|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48350196272 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('commit_aserrv|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('commit_aserrv|code', 'Conversion');
#endif
        Observer.Expect('commit_aserrv_after', '');
        Observer.Verify();
    end;

    // RR.Close() and RR.Open() again before RR.Field. Write: asserterror FR.Value(X) in the test method.
    [Test]
    procedure Reopen_AssertErrorValue()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FVR Row");
        RR.Close();
        RR.Open(Database::"LT FVR Row");
        FR := RR.Field(5);
        asserterror FR.Value(X);
        Observer.ObserveError('reopen_aserrv');
        Observer.Observe('reopen_aserrv_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('reopen_aserrv|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('reopen_aserrv|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48350196272 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('reopen_aserrv|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('reopen_aserrv|code', 'Conversion');
#endif
        Observer.Expect('reopen_aserrv_after', '');
        Observer.Verify();
    end;

    // RR2.Open(same table) between RR.Field and the write. Write: asserterror FR.Value(X) in the test method.
    [Test]
    procedure SecondRecordRef_AssertErrorValue()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        RR2: RecordRef;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FVR Row");
        FR := RR.Field(5);
        RR2.Open(Database::"LT FVR Row");
        asserterror FR.Value(X);
        Observer.ObserveError('secondrr_aserrv');
        Observer.Observe('secondrr_aserrv_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('secondrr_aserrv|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('secondrr_aserrv|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48350196272 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('secondrr_aserrv|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('secondrr_aserrv|code', 'Conversion');
#endif
        Observer.Expect('secondrr_aserrv_after', '');
        Observer.Verify();
    end;

    // FR.Value := 2026-01-15 between RR.Field and the write. Write: asserterror FR.Value(X) in the test method.
    [Test]
    procedure DateFirst_AssertErrorValue()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FVR Row");
        FR := RR.Field(5);
        FR.Value := 20260115D;
        asserterror FR.Value(X);
        Observer.ObserveError('datefirst_aserrv');
        Observer.Observe('datefirst_aserrv_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('datefirst_aserrv|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('datefirst_aserrv|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48350196272 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('datefirst_aserrv|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('datefirst_aserrv|code', 'Conversion');
#endif
        Observer.Expect('datefirst_aserrv_after', '2026-01-15');
        Observer.Verify();
    end;

    // A call of a local procedure that does nothing between RR.Field and the write. Write: asserterror FR.Value(X) in the test method.
    [Test]
    procedure NoOpCall_AssertErrorValue()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FVR Row");
        FR := RR.Field(5);
        DoNothing();
        asserterror FR.Value(X);
        Observer.ObserveError('nopcall_aserrv');
        Observer.Observe('nopcall_aserrv_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('nopcall_aserrv|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nopcall_aserrv|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48350196272 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('nopcall_aserrv|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nopcall_aserrv|code', 'Conversion');
#endif
        Observer.Expect('nopcall_aserrv_after', '');
        Observer.Verify();
    end;

    // asserterror Error('x') between RR.Field and the write. Write: asserterror FR.Value(X) in the test method.
    [Test]
    procedure RolledBackError_AssertErrorValue()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FVR Row");
        FR := RR.Field(5);
        asserterror Error('x');
        asserterror FR.Value(X);
        Observer.ObserveError('rolledback_aserrv');
        Observer.Observe('rolledback_aserrv_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('rolledback_aserrv|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('rolledback_aserrv|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48350196272 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('rolledback_aserrv|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('rolledback_aserrv|code', 'Conversion');
#endif
        Observer.Expect('rolledback_aserrv_after', '');
        Observer.Verify();
    end;

    // Commit() between RR.Field and the write. Write frame: FR.Value(X) in a used TryFunction.
    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Commit_TryFunctionValue()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FVR Row");
        FR := RR.Field(5);
        Commit();
        Ok := TryV(FR, X);
        ObserveTry(Observer, 'commit_tryfnv', Ok);
        Observer.Observe('commit_tryfnv_after', Format(FR.Value, 0, 9));
        Observer.Expect('commit_tryfnv_try', 'No');
#if BC28PLUS
        Observer.Expect('commit_tryfnv|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('commit_tryfnv|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48483608679 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('commit_tryfnv|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('commit_tryfnv|code', 'Conversion');
#endif
        Observer.Expect('commit_tryfnv_after', '');
        Observer.Verify();
    end;

    // RR.Close() and RR.Open() again before RR.Field. Write frame: FR.Value(X) in a used TryFunction.
    [Test]
    procedure Reopen_TryFunctionValue()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FVR Row");
        RR.Close();
        RR.Open(Database::"LT FVR Row");
        FR := RR.Field(5);
        Ok := TryV(FR, X);
        ObserveTry(Observer, 'reopen_tryfnv', Ok);
        Observer.Observe('reopen_tryfnv_after', Format(FR.Value, 0, 9));
        Observer.Expect('reopen_tryfnv_try', 'No');
#if BC28PLUS
        Observer.Expect('reopen_tryfnv|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('reopen_tryfnv|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48483608679 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('reopen_tryfnv|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('reopen_tryfnv|code', 'Conversion');
#endif
        Observer.Expect('reopen_tryfnv_after', '');
        Observer.Verify();
    end;

    // RR2.Open(same table) between RR.Field and the write. Write frame: FR.Value(X) in a used TryFunction.
    [Test]
    procedure SecondRecordRef_TryFunctionValue()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        RR2: RecordRef;
        Ok: Boolean;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FVR Row");
        FR := RR.Field(5);
        RR2.Open(Database::"LT FVR Row");
        Ok := TryV(FR, X);
        ObserveTry(Observer, 'secondrr_tryfnv', Ok);
        Observer.Observe('secondrr_tryfnv_after', Format(FR.Value, 0, 9));
        Observer.Expect('secondrr_tryfnv_try', 'No');
#if BC28PLUS
        Observer.Expect('secondrr_tryfnv|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('secondrr_tryfnv|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48483608679 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('secondrr_tryfnv|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('secondrr_tryfnv|code', 'Conversion');
#endif
        Observer.Expect('secondrr_tryfnv_after', '');
        Observer.Verify();
    end;

    // FR.Value := 2026-01-15 between RR.Field and the write. Write frame: FR.Value(X) in a used TryFunction.
    [Test]
    procedure DateFirst_TryFunctionValue()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FVR Row");
        FR := RR.Field(5);
        FR.Value := 20260115D;
        Ok := TryV(FR, X);
        ObserveTry(Observer, 'datefirst_tryfnv', Ok);
        Observer.Observe('datefirst_tryfnv_after', Format(FR.Value, 0, 9));
        Observer.Expect('datefirst_tryfnv_try', 'No');
#if BC28PLUS
        Observer.Expect('datefirst_tryfnv|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('datefirst_tryfnv|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48483608679 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('datefirst_tryfnv|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('datefirst_tryfnv|code', 'Conversion');
#endif
        Observer.Expect('datefirst_tryfnv_after', '2026-01-15');
        Observer.Verify();
    end;

    // A call of a local procedure that does nothing between RR.Field and the write. Write frame: FR.Value(X) in a used TryFunction.
    [Test]
    procedure NoOpCall_TryFunctionValue()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FVR Row");
        FR := RR.Field(5);
        DoNothing();
        Ok := TryV(FR, X);
        ObserveTry(Observer, 'nopcall_tryfnv', Ok);
        Observer.Observe('nopcall_tryfnv_after', Format(FR.Value, 0, 9));
        Observer.Expect('nopcall_tryfnv_try', 'No');
#if BC28PLUS
        Observer.Expect('nopcall_tryfnv|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nopcall_tryfnv|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48483608679 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('nopcall_tryfnv|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nopcall_tryfnv|code', 'Conversion');
#endif
        Observer.Expect('nopcall_tryfnv_after', '');
        Observer.Verify();
    end;

    // asserterror Error('x') between RR.Field and the write. Write frame: FR.Value(X) in a used TryFunction.
    [Test]
    procedure RolledBackError_TryFunctionValue()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FVR Row");
        FR := RR.Field(5);
        asserterror Error('x');
        Ok := TryV(FR, X);
        ObserveTry(Observer, 'rolledback_tryfnv', Ok);
        Observer.Observe('rolledback_tryfnv_after', Format(FR.Value, 0, 9));
        Observer.Expect('rolledback_tryfnv_try', 'No');
#if BC28PLUS
        Observer.Expect('rolledback_tryfnv|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('rolledback_tryfnv|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48483608679 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('rolledback_tryfnv|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('rolledback_tryfnv|code', 'Conversion');
#endif
        Observer.Expect('rolledback_tryfnv_after', '');
        Observer.Verify();
    end;
}
