// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-value-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own table 81844 and its table extension 81845; test codeunit 81847
// Probe (AL Runner issue 9264, AL Runner pull request 11278): does an InitValue on a field that a table extension adds change what a typed
//   Integer written through a FieldRef into a Date field of the primary key does? FvcIntegerIntoPkDateStates.al has the InitValue on fields
//   of the table itself.
// Cells: 0, 1 and 31, each as Ok := TryAssign(FR, X) (:=) and as asserterror FR.Value(X), after RR.Init (Init_) and on a row read by
//   FindFirst (FindFirst_).
// Readings: _n (the extension field before the write), _try, |text, |code, _after (Format(FR.Value, 0, 9)), _id (the field Id), _count. The
//   rows are not committed, so BC rolls them back under asserterror and _count is 0.
// MEASURED by run 51364173296 of this pull request, the same on BC 27.5, 28.5 and 29.0 apart from the error of the major: every cell here.
//   The write fails as for a table without the extension, and the extension field holds its InitValue 9 before it.
// BC versions: 27, 28, 29 by CI
// local object: the primary key and the extension below are what the cells need.
table 81844 "LT FKE Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; D2; Date) { }
    }

    keys
    {
        key(PK; Id, D2) { Clustered = true; }
    }
}

// local object: the extension field with an InitValue is what the cells measure.
tableextension 81845 "LT FKE Row Ext" extends "LT FKE Row"
{
    fields
    {
        field(81845; N; Integer)
        {
            DataClassification = SystemMetadata;
            InitValue = 9;
        }
    }
}

codeunit 81847 "LT FKE Ext Init Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // Every test's first line: the table starts empty. The Commit keeps it empty when asserterror rolls back.
    local procedure Initialize()
    var
        Row: Record "LT FKE Row";
    begin
        Row.DeleteAll();
        Commit();
        ClearLastError();
    end;

    local procedure InsertRows()
    begin
        InsertRow(1, 20260115D);
        InsertRow(2, 20260216D);
        InsertRow(3, 20260317D);
    end;

    local procedure InsertRow(Id: Integer; D2: Date)
    var
        Row: Record "LT FKE Row";
    begin
        Row.Init();
        Row.Id := Id;
        Row.D2 := D2;
        Row.Insert();
    end;

    [TryFunction]
    local procedure TryAssign(var FR: FieldRef; X: Integer)
    begin
        FR.Value := X;
    end;

    local procedure ObserveAfter(var Observer: Codeunit "Probe Observer"; var RR: RecordRef; var FR: FieldRef; Cell: Text)
    begin
        Observer.ObserveError(Cell);
        Observer.Observe(Cell + '_after', Format(FR.Value, 0, 9));
        Observer.Observe(Cell + '_id', Format(RR.Field(1).Value, 0, 9));
        Observer.Observe(Cell + '_count', Format(RR.Count()));
    end;

    local procedure ExpectRefused(var Observer: Codeunit "Probe Observer"; Cell: Text; Written: Text; After: Text; Id: Text; RowCount: Text)
    begin
#if BC28PLUS
        Observer.Expect(Cell + '|text', 'The format of the Date ''' + Written + ''' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect(Cell + '|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect(Cell + '|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect(Cell + '|code', 'Conversion');
#endif
        Observer.Expect(Cell + '_after', After);
        Observer.Expect(Cell + '_id', Id);
        Observer.Expect(Cell + '_count', RowCount);
        Observer.Verify();
    end;

    [Test]
    procedure Init_0_TryFunction_Assign_Refused()
    // CLAIM: After RR.Init of a table to which a table extension adds a field with an InitValue, then 0 assigned in a used TryFunction: the
    //   Date error of the major, the field keeps its value. The extension field holds its InitValue 9 before the write.
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 0;
        RR.Open(Database::"LT FKE Row");
        RR.Init();
        FR := RR.Field(2);
        Observer.Observe('init_v0_tryfn_assign_n', Format(RR.Field(81845).Value, 0, 9));
        Ok := TryAssign(FR, X);
        Observer.Observe('init_v0_tryfn_assign_try', Format(Ok));
        ObserveAfter(Observer, RR, FR, 'init_v0_tryfn_assign');
        Observer.Expect('init_v0_tryfn_assign_n', '9');
        Observer.Expect('init_v0_tryfn_assign_try', 'No');
        ExpectRefused(Observer, 'init_v0_tryfn_assign', '0', '', '0', '0');
    end;

    [Test]
    procedure Init_0_AssertError_Value_Refused()
    // CLAIM: After RR.Init of a table to which a table extension adds a field with an InitValue, then FR.Value(0) under asserterror: the
    //   Date error of the major, the field keeps its value. The extension field holds its InitValue 9 before the write.
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        RR.Open(Database::"LT FKE Row");
        RR.Init();
        FR := RR.Field(2);
        Observer.Observe('init_v0_aserr_value_n', Format(RR.Field(81845).Value, 0, 9));
        asserterror FR.Value(X);
        ObserveAfter(Observer, RR, FR, 'init_v0_aserr_value');
        Observer.Expect('init_v0_aserr_value_n', '9');
        ExpectRefused(Observer, 'init_v0_aserr_value', '0', '', '0', '0');
    end;

    [Test]
    procedure Init_1_TryFunction_Assign_Refused()
    // CLAIM: After RR.Init of a table to which a table extension adds a field with an InitValue, then 1 assigned in a used TryFunction: the
    //   Date error of the major, the field keeps its value. The extension field holds its InitValue 9 before the write.
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 1;
        RR.Open(Database::"LT FKE Row");
        RR.Init();
        FR := RR.Field(2);
        Observer.Observe('init_v1_tryfn_assign_n', Format(RR.Field(81845).Value, 0, 9));
        Ok := TryAssign(FR, X);
        Observer.Observe('init_v1_tryfn_assign_try', Format(Ok));
        ObserveAfter(Observer, RR, FR, 'init_v1_tryfn_assign');
        Observer.Expect('init_v1_tryfn_assign_n', '9');
        Observer.Expect('init_v1_tryfn_assign_try', 'No');
        ExpectRefused(Observer, 'init_v1_tryfn_assign', '1', '', '0', '0');
    end;

    [Test]
    procedure Init_1_AssertError_Value_Refused()
    // CLAIM: After RR.Init of a table to which a table extension adds a field with an InitValue, then FR.Value(1) under asserterror: the
    //   Date error of the major, the field keeps its value. The extension field holds its InitValue 9 before the write.
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        RR.Open(Database::"LT FKE Row");
        RR.Init();
        FR := RR.Field(2);
        Observer.Observe('init_v1_aserr_value_n', Format(RR.Field(81845).Value, 0, 9));
        asserterror FR.Value(X);
        ObserveAfter(Observer, RR, FR, 'init_v1_aserr_value');
        Observer.Expect('init_v1_aserr_value_n', '9');
        ExpectRefused(Observer, 'init_v1_aserr_value', '1', '', '0', '0');
    end;

    [Test]
    procedure Init_31_TryFunction_Assign_Refused()
    // CLAIM: After RR.Init of a table to which a table extension adds a field with an InitValue, then 31 assigned in a used TryFunction:
    //   the Date error of the major, the field keeps its value. The extension field holds its InitValue 9 before the write.
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 31;
        RR.Open(Database::"LT FKE Row");
        RR.Init();
        FR := RR.Field(2);
        Observer.Observe('init_v31_tryfn_assign_n', Format(RR.Field(81845).Value, 0, 9));
        Ok := TryAssign(FR, X);
        Observer.Observe('init_v31_tryfn_assign_try', Format(Ok));
        ObserveAfter(Observer, RR, FR, 'init_v31_tryfn_assign');
        Observer.Expect('init_v31_tryfn_assign_n', '9');
        Observer.Expect('init_v31_tryfn_assign_try', 'No');
        ExpectRefused(Observer, 'init_v31_tryfn_assign', '31', '', '0', '0');
    end;

    [Test]
    procedure Init_31_AssertError_Value_Refused()
    // CLAIM: After RR.Init of a table to which a table extension adds a field with an InitValue, then FR.Value(31) under asserterror: the
    //   Date error of the major, the field keeps its value. The extension field holds its InitValue 9 before the write.
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        RR.Open(Database::"LT FKE Row");
        RR.Init();
        FR := RR.Field(2);
        Observer.Observe('init_v31_aserr_value_n', Format(RR.Field(81845).Value, 0, 9));
        asserterror FR.Value(X);
        ObserveAfter(Observer, RR, FR, 'init_v31_aserr_value');
        Observer.Expect('init_v31_aserr_value_n', '9');
        ExpectRefused(Observer, 'init_v31_aserr_value', '31', '', '0', '0');
    end;

    [Test]
    procedure FindFirst_0_TryFunction_Assign_Refused()
    // CLAIM: A row read by FindFirst of a table to which a table extension adds a field with an InitValue, then 0 assigned in a used
    //   TryFunction: the Date error of the major, the field keeps its value. The extension field holds its InitValue 9 before the write.
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 0;
        InsertRows();
        RR.Open(Database::"LT FKE Row");
        RR.FindFirst();
        FR := RR.Field(2);
        Observer.Observe('findfirst_v0_tryfn_assign_n', Format(RR.Field(81845).Value, 0, 9));
        Ok := TryAssign(FR, X);
        Observer.Observe('findfirst_v0_tryfn_assign_try', Format(Ok));
        ObserveAfter(Observer, RR, FR, 'findfirst_v0_tryfn_assign');
        Observer.Expect('findfirst_v0_tryfn_assign_n', '9');
        Observer.Expect('findfirst_v0_tryfn_assign_try', 'No');
        ExpectRefused(Observer, 'findfirst_v0_tryfn_assign', '0', '2026-01-15', '1', '3');
    end;

    [Test]
    procedure FindFirst_0_AssertError_Value_Refused()
    // CLAIM: A row read by FindFirst of a table to which a table extension adds a field with an InitValue, then FR.Value(0) under
    //   asserterror: the Date error of the major, the field keeps its value. The extension field holds its InitValue 9 before the write.
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        InsertRows();
        RR.Open(Database::"LT FKE Row");
        RR.FindFirst();
        FR := RR.Field(2);
        Observer.Observe('findfirst_v0_aserr_value_n', Format(RR.Field(81845).Value, 0, 9));
        asserterror FR.Value(X);
        ObserveAfter(Observer, RR, FR, 'findfirst_v0_aserr_value');
        Observer.Expect('findfirst_v0_aserr_value_n', '9');
        ExpectRefused(Observer, 'findfirst_v0_aserr_value', '0', '2026-01-15', '1', '0');
    end;

    [Test]
    procedure FindFirst_1_TryFunction_Assign_Refused()
    // CLAIM: A row read by FindFirst of a table to which a table extension adds a field with an InitValue, then 1 assigned in a used
    //   TryFunction: the Date error of the major, the field keeps its value. The extension field holds its InitValue 9 before the write.
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 1;
        InsertRows();
        RR.Open(Database::"LT FKE Row");
        RR.FindFirst();
        FR := RR.Field(2);
        Observer.Observe('findfirst_v1_tryfn_assign_n', Format(RR.Field(81845).Value, 0, 9));
        Ok := TryAssign(FR, X);
        Observer.Observe('findfirst_v1_tryfn_assign_try', Format(Ok));
        ObserveAfter(Observer, RR, FR, 'findfirst_v1_tryfn_assign');
        Observer.Expect('findfirst_v1_tryfn_assign_n', '9');
        Observer.Expect('findfirst_v1_tryfn_assign_try', 'No');
        ExpectRefused(Observer, 'findfirst_v1_tryfn_assign', '1', '2026-01-15', '1', '3');
    end;

    [Test]
    procedure FindFirst_1_AssertError_Value_Refused()
    // CLAIM: A row read by FindFirst of a table to which a table extension adds a field with an InitValue, then FR.Value(1) under
    //   asserterror: the Date error of the major, the field keeps its value. The extension field holds its InitValue 9 before the write.
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        InsertRows();
        RR.Open(Database::"LT FKE Row");
        RR.FindFirst();
        FR := RR.Field(2);
        Observer.Observe('findfirst_v1_aserr_value_n', Format(RR.Field(81845).Value, 0, 9));
        asserterror FR.Value(X);
        ObserveAfter(Observer, RR, FR, 'findfirst_v1_aserr_value');
        Observer.Expect('findfirst_v1_aserr_value_n', '9');
        ExpectRefused(Observer, 'findfirst_v1_aserr_value', '1', '2026-01-15', '1', '0');
    end;

    [Test]
    procedure FindFirst_31_TryFunction_Assign_Refused()
    // CLAIM: A row read by FindFirst of a table to which a table extension adds a field with an InitValue, then 31 assigned in a used
    //   TryFunction: the Date error of the major, the field keeps its value. The extension field holds its InitValue 9 before the write.
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 31;
        InsertRows();
        RR.Open(Database::"LT FKE Row");
        RR.FindFirst();
        FR := RR.Field(2);
        Observer.Observe('findfirst_v31_tryfn_assign_n', Format(RR.Field(81845).Value, 0, 9));
        Ok := TryAssign(FR, X);
        Observer.Observe('findfirst_v31_tryfn_assign_try', Format(Ok));
        ObserveAfter(Observer, RR, FR, 'findfirst_v31_tryfn_assign');
        Observer.Expect('findfirst_v31_tryfn_assign_n', '9');
        Observer.Expect('findfirst_v31_tryfn_assign_try', 'No');
        ExpectRefused(Observer, 'findfirst_v31_tryfn_assign', '31', '2026-01-15', '1', '3');
    end;

    [Test]
    procedure FindFirst_31_AssertError_Value_Refused()
    // CLAIM: A row read by FindFirst of a table to which a table extension adds a field with an InitValue, then FR.Value(31) under
    //   asserterror: the Date error of the major, the field keeps its value. The extension field holds its InitValue 9 before the write.
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        InsertRows();
        RR.Open(Database::"LT FKE Row");
        RR.FindFirst();
        FR := RR.Field(2);
        Observer.Observe('findfirst_v31_aserr_value_n', Format(RR.Field(81845).Value, 0, 9));
        asserterror FR.Value(X);
        ObserveAfter(Observer, RR, FR, 'findfirst_v31_aserr_value');
        Observer.Expect('findfirst_v31_aserr_value_n', '9');
        ExpectRefused(Observer, 'findfirst_v31_aserr_value', '31', '2026-01-15', '1', '0');
    end;
}
