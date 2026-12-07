// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-value-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); table 73490 "LT FVR Row" (FvcTemporalIntoNumberPlaces.al, field 5 DateF is the Date field); test
//   codeunit 73486
// Probe (AL Runner issue 9264): does a step between RecordRef.Open and FR.Value := X (X a typed Integer of 1, the Date field) change BC's
//   answer? FvcTemporalIntoNumberPlaces.al (codeunit 73493), FvcIntegerIntoDateRecordStates.al and FvcIntegerIntoDateAssertError.al
//   measure the write right after RR.Open and RR.Field. AL Runner serves only measured shapes, so this file measures six steps in
//   between:
//     commit      Commit() after FR := RR.Field(5) (the test carries [TransactionModel(TransactionModel::AutoCommit)], the pattern of
//                 TestTransactionModelAutoRollback.al Test06)
//     reopen      RR.Close() and RR.Open(same table) again after the first Open, then FR := RR.Field(5)
//     secondrr    a second RecordRef opened on the same table (RR2.Open) after FR := RR.Field(5); the write goes through the first
//     datefirst   FR.Value := 2026-01-15 first, then the Integer write through the same FieldRef
//     nopcall     a call of a local procedure that does nothing, after FR := RR.Field(5)
//     rolledback  asserterror Error('x') after FR := RR.Field(5)
//   Each step in two write frames; the Open, the Field call, the step and the write all sit in the test method's own frame:
//     _tryfn      Ok := TryW(FR, X), a TryFunction with FR by var (as in codeunits 73493 and 73494); reading <cell>_try
//     _aserr      asserterror FR.Value := X (as in codeunit 73485)
//   Each cell: X := 1, ClearLastError, RR.Open, then the step and the write in the order above. Readings: <cell>|text and <cell>|code
//   (ObserveError; for a _tryfn cell whose TryFunction returned true, 'none' for both) and <cell>_after (Format(FR.Value, 0, 9) after the
//   write). One test per cell. Every test starts with DeleteAll of the table.
//   Observe round: every test ends with Observer.Finish(), so the CI run reports the readings (OBSERVE messages); the assertions follow.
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

    local procedure DoNothing()
    begin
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
        Row: Record "LT FVR Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Row.DeleteAll();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FVR Row");
        FR := RR.Field(5);
        Commit();
        Ok := TryW(FR, X);
        ObserveTry(Observer, 'commit_tryfn', Ok);
        Observer.Observe('commit_tryfn_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Commit() between RR.Field and the write. Write frame: asserterror in the test method.
    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Commit_AssertError()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FVR Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Row.DeleteAll();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FVR Row");
        FR := RR.Field(5);
        Commit();
        asserterror FR.Value := X;
        Observer.ObserveError('commit_aserr');
        Observer.Observe('commit_aserr_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // RR.Close() and RR.Open() again before RR.Field. Write frame: a used TryFunction.
    [Test]
    procedure Reopen_TryFunction()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FVR Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Row.DeleteAll();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FVR Row");
        RR.Close();
        RR.Open(Database::"LT FVR Row");
        FR := RR.Field(5);
        Ok := TryW(FR, X);
        ObserveTry(Observer, 'reopen_tryfn', Ok);
        Observer.Observe('reopen_tryfn_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // RR.Close() and RR.Open() again before RR.Field. Write frame: asserterror in the test method.
    [Test]
    procedure Reopen_AssertError()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FVR Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Row.DeleteAll();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FVR Row");
        RR.Close();
        RR.Open(Database::"LT FVR Row");
        FR := RR.Field(5);
        asserterror FR.Value := X;
        Observer.ObserveError('reopen_aserr');
        Observer.Observe('reopen_aserr_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // RR2.Open(same table) between RR.Field and the write. Write frame: a used TryFunction.
    [Test]
    procedure SecondRecordRef_TryFunction()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FVR Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        RR2: RecordRef;
        Ok: Boolean;
    begin
        Row.DeleteAll();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FVR Row");
        FR := RR.Field(5);
        RR2.Open(Database::"LT FVR Row");
        Ok := TryW(FR, X);
        ObserveTry(Observer, 'secondrr_tryfn', Ok);
        Observer.Observe('secondrr_tryfn_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // RR2.Open(same table) between RR.Field and the write. Write frame: asserterror in the test method.
    [Test]
    procedure SecondRecordRef_AssertError()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FVR Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        RR2: RecordRef;
    begin
        Row.DeleteAll();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FVR Row");
        FR := RR.Field(5);
        RR2.Open(Database::"LT FVR Row");
        asserterror FR.Value := X;
        Observer.ObserveError('secondrr_aserr');
        Observer.Observe('secondrr_aserr_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // FR.Value := 2026-01-15 between RR.Field and the write. Write frame: a used TryFunction.
    [Test]
    procedure DateFirst_TryFunction()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FVR Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Row.DeleteAll();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FVR Row");
        FR := RR.Field(5);
        FR.Value := 20260115D;
        Ok := TryW(FR, X);
        ObserveTry(Observer, 'datefirst_tryfn', Ok);
        Observer.Observe('datefirst_tryfn_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // FR.Value := 2026-01-15 between RR.Field and the write. Write frame: asserterror in the test method.
    [Test]
    procedure DateFirst_AssertError()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FVR Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Row.DeleteAll();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FVR Row");
        FR := RR.Field(5);
        FR.Value := 20260115D;
        asserterror FR.Value := X;
        Observer.ObserveError('datefirst_aserr');
        Observer.Observe('datefirst_aserr_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // A call of a local procedure that does nothing between RR.Field and the write. Write frame: a used TryFunction.
    [Test]
    procedure NoOpCall_TryFunction()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FVR Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Row.DeleteAll();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FVR Row");
        FR := RR.Field(5);
        DoNothing();
        Ok := TryW(FR, X);
        ObserveTry(Observer, 'nopcall_tryfn', Ok);
        Observer.Observe('nopcall_tryfn_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // A call of a local procedure that does nothing between RR.Field and the write. Write frame: asserterror in the test method.
    [Test]
    procedure NoOpCall_AssertError()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FVR Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Row.DeleteAll();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FVR Row");
        FR := RR.Field(5);
        DoNothing();
        asserterror FR.Value := X;
        Observer.ObserveError('nopcall_aserr');
        Observer.Observe('nopcall_aserr_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // asserterror Error('x') between RR.Field and the write. Write frame: a used TryFunction.
    [Test]
    procedure RolledBackError_TryFunction()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FVR Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Row.DeleteAll();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FVR Row");
        FR := RR.Field(5);
        asserterror Error('x');
        Ok := TryW(FR, X);
        ObserveTry(Observer, 'rolledback_tryfn', Ok);
        Observer.Observe('rolledback_tryfn_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // asserterror Error('x') between RR.Field and the write. Write frame: asserterror in the test method.
    [Test]
    procedure RolledBackError_AssertError()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FVR Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Row.DeleteAll();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FVR Row");
        FR := RR.Field(5);
        asserterror Error('x');
        asserterror FR.Value := X;
        Observer.ObserveError('rolledback_aserr');
        Observer.Observe('rolledback_aserr_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;
}
