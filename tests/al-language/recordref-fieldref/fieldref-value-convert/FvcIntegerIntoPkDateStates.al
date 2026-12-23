// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-value-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); tables 81840 "LT FKS Second Row" and 81841 "LT FKS Keys Row" of FvcIntegerIntoPkDateSteps.al; own
//   tables 81842 and 81843; test codeunit 81843.
// Probe (AL Runner issue 9264, AL Runner pull request 10784): two record states before a typed Integer is written through a FieldRef into a
//   Date field of the primary key that FvcIntegerIntoPkDateSteps.al does not have: a primary key changed after the read, and a table with
//   an InitValue.
// Cells: KeyChanged_Date, KeyChanged_Other, KeyChanged_Get, InitValueId, InitValueKey, InitValueRead; each as its CLAIM lines say.
// Two writes per cell and the readings as in FvcIntegerIntoPkDateSteps.al: 1 as Ok := TryAssign(FR, X); 31 as asserterror FR.Value(X);
//   _try, |text, |code, _after, _id (the field Id), _count; InitValueId and InitValueRead also _n (the field N before the write).
// MEASURED by an earlier run of this pull request: every reading here except the _n readings. A primary key changed after the read (the
//   Date itself or the other key field, after FindFirst or Get) and a table with an InitValue (on a key field or outside the key) change
//   nothing: the write fails with the Date error of the major (the date format error on BC 28.5 and 29.0, the conversion error on 27.5) and
//   the field keeps its value.
// PREDICTED, not measured yet: the _n readings of InitValueId and InitValueRead (the field N holds the InitValue 9 before the write).
// BC versions: 27, 28, 29 by CI
// local object: a table whose field outside the primary key declares an InitValue is what the cells need.
table 81842 "LT FKS Init Field Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; D2; Date) { }
        field(3; N; Integer) { InitValue = 9; }
    }

    keys
    {
        key(PK; Id, D2) { Clustered = true; }
    }
}

// local object: a table whose first primary key field declares an InitValue is what the cells need.
table 81843 "LT FKS Init Key Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { InitValue = 9; }
        field(2; D2; Date) { }
        field(3; N; Integer) { }
    }

    keys
    {
        key(PK; Id, D2) { Clustered = true; }
    }
}

codeunit 81843 "LT FKS Date States Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // Every test's first line: the tables start empty. The Commit keeps them empty when asserterror rolls back.
    local procedure Initialize()
    var
        SecondRow: Record "LT FKS Second Row";
        KeysRow: Record "LT FKS Keys Row";
        InitRow: Record "LT FKS Init Field Row";
        InitKeyRow: Record "LT FKS Init Key Row";
    begin
        SecondRow.DeleteAll();
        KeysRow.DeleteAll();
        InitRow.DeleteAll();
        InitKeyRow.DeleteAll();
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
        Row: Record "LT FKS Second Row";
    begin
        Row.D2 := D2;
        Row.Id := Id;
        Row.OtherDate := 20260401D;
        Row.Insert();
    end;

    local procedure InsertKeysRows()
    begin
        InsertKeysRow(1, 20260115D);
        InsertKeysRow(2, 20260216D);
        InsertKeysRow(3, 20260317D);
    end;

    local procedure InsertKeysRow(Id: Integer; D2: Date)
    var
        Row: Record "LT FKS Keys Row";
    begin
        Row.Id := Id;
        Row.D2 := D2;
        Row.Insert();
    end;

    local procedure InsertInitRow()
    var
        Row: Record "LT FKS Init Field Row";
    begin
        Row.Init();
        Row.Id := 1;
        Row.D2 := 20260216D;
        Row.Insert();
    end;

    [TryFunction]
    local procedure TryAssign(var FR: FieldRef; X: Integer)
    begin
        FR.Value := X;
    end;

    local procedure ObserveAfter(var Observer: Codeunit "Probe Observer"; var RR: RecordRef; var FR: FieldRef; Cell: Text; IdField: Integer)
    begin
        Observer.ObserveError(Cell);
        Observer.Observe(Cell + '_after', Format(FR.Value, 0, 9));
        Observer.Observe(Cell + '_id', Format(RR.Field(IdField).Value, 0, 9));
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
    procedure KeyChanged_Date_1_TryFunction_Assign_Refused()
    // CLAIM: A row read by FindFirst, its primary key Date changed through the FieldRef, then 1 assigned in a used TryFunction: the Date
    //   error of the major, the field keeps its value.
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
        RR.Open(Database::"LT FKS Second Row");
        RR.FindFirst();
        RR.Field(2).Value := 20260301D;
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        Observer.Observe('keychangeddate_v1_tryfn_assign_try', Format(Ok));
        ObserveAfter(Observer, RR, FR, 'keychangeddate_v1_tryfn_assign', 3);
        Observer.Expect('keychangeddate_v1_tryfn_assign_try', 'No');
        ExpectRefused(Observer, 'keychangeddate_v1_tryfn_assign', '1', '2026-03-01', '1', '3');
    end;

    [Test]
    procedure KeyChanged_Date_31_AssertError_Value_Refused()
    // CLAIM: A row read by FindFirst, its primary key Date changed through the FieldRef, then FR.Value(31) under asserterror: the Date
    //   error of the major, the field keeps its value.
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        InsertRows();
        RR.Open(Database::"LT FKS Second Row");
        RR.FindFirst();
        RR.Field(2).Value := 20260301D;
        FR := RR.Field(2);
        asserterror FR.Value(X);
        ObserveAfter(Observer, RR, FR, 'keychangeddate_v31_aserr_value', 3);
        ExpectRefused(Observer, 'keychangeddate_v31_aserr_value', '31', '2026-03-01', '1', '0');
    end;

    [Test]
    procedure KeyChanged_Other_1_TryFunction_Assign_Refused()
    // CLAIM: A row read by FindFirst, the other field of its primary key changed through the FieldRef, then 1 assigned in a used
    //   TryFunction: the Date error of the major, the field keeps its value.
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 1;
        InsertKeysRows();
        RR.Open(Database::"LT FKS Keys Row");
        RR.FindFirst();
        RR.Field(1).Value := 9;
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        Observer.Observe('keychangedother_v1_tryfn_assign_try', Format(Ok));
        ObserveAfter(Observer, RR, FR, 'keychangedother_v1_tryfn_assign', 1);
        Observer.Expect('keychangedother_v1_tryfn_assign_try', 'No');
        ExpectRefused(Observer, 'keychangedother_v1_tryfn_assign', '1', '2026-01-15', '9', '3');
    end;

    [Test]
    procedure KeyChanged_Other_31_AssertError_Value_Refused()
    // CLAIM: A row read by FindFirst, the other field of its primary key changed through the FieldRef, then FR.Value(31) under asserterror:
    //   the Date error of the major, the field keeps its value.
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        InsertKeysRows();
        RR.Open(Database::"LT FKS Keys Row");
        RR.FindFirst();
        RR.Field(1).Value := 9;
        FR := RR.Field(2);
        asserterror FR.Value(X);
        ObserveAfter(Observer, RR, FR, 'keychangedother_v31_aserr_value', 1);
        ExpectRefused(Observer, 'keychangedother_v31_aserr_value', '31', '2026-01-15', '9', '0');
    end;

    [Test]
    procedure KeyChanged_Get_1_TryFunction_Assign_Refused()
    // CLAIM: A row read by Get on a Record and taken by GetTable, its primary key Date changed through the FieldRef, then 1 assigned in a
    //   used TryFunction: the Date error of the major, the field keeps its value.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKS Second Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 1;
        InsertRows();
        Row.Get(20260216D);
        RR.GetTable(Row);
        RR.Field(2).Value := 20260301D;
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        Observer.Observe('keychangedget_v1_tryfn_assign_try', Format(Ok));
        ObserveAfter(Observer, RR, FR, 'keychangedget_v1_tryfn_assign', 3);
        Observer.Expect('keychangedget_v1_tryfn_assign_try', 'No');
        ExpectRefused(Observer, 'keychangedget_v1_tryfn_assign', '1', '2026-03-01', '2', '3');
    end;

    [Test]
    procedure KeyChanged_Get_31_AssertError_Value_Refused()
    // CLAIM: A row read by Get on a Record and taken by GetTable, its primary key Date changed through the FieldRef, then FR.Value(31)
    //   under asserterror: the Date error of the major, the field keeps its value.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKS Second Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        InsertRows();
        Row.Get(20260216D);
        RR.GetTable(Row);
        RR.Field(2).Value := 20260301D;
        FR := RR.Field(2);
        asserterror FR.Value(X);
        ObserveAfter(Observer, RR, FR, 'keychangedget_v31_aserr_value', 3);
        ExpectRefused(Observer, 'keychangedget_v31_aserr_value', '31', '2026-03-01', '2', '0');
    end;

    [Test]
    procedure InitValueId_1_TryFunction_Assign_Refused()
    // CLAIM: After RR.Init of a table whose field outside the primary key declares an InitValue, then 1 assigned in a used TryFunction: the
    //   Date error of the major, the field keeps its value. The field N holds its InitValue 9 before the write.
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 1;
        RR.Open(Database::"LT FKS Init Field Row");
        RR.Init();
        FR := RR.Field(2);
        Observer.Observe('initvalueid_v1_tryfn_assign_n', Format(RR.Field(3).Value, 0, 9));
        Ok := TryAssign(FR, X);
        Observer.Observe('initvalueid_v1_tryfn_assign_try', Format(Ok));
        ObserveAfter(Observer, RR, FR, 'initvalueid_v1_tryfn_assign', 1);
        Observer.Expect('initvalueid_v1_tryfn_assign_n', '9');
        Observer.Expect('initvalueid_v1_tryfn_assign_try', 'No');
        ExpectRefused(Observer, 'initvalueid_v1_tryfn_assign', '1', '', '0', '0');
    end;

    [Test]
    procedure InitValueId_31_AssertError_Value_Refused()
    // CLAIM: After RR.Init of a table whose field outside the primary key declares an InitValue, then FR.Value(31) under asserterror: the
    //   Date error of the major, the field keeps its value. The field N holds its InitValue 9 before the write.
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        RR.Open(Database::"LT FKS Init Field Row");
        RR.Init();
        FR := RR.Field(2);
        Observer.Observe('initvalueid_v31_aserr_value_n', Format(RR.Field(3).Value, 0, 9));
        asserterror FR.Value(X);
        ObserveAfter(Observer, RR, FR, 'initvalueid_v31_aserr_value', 1);
        Observer.Expect('initvalueid_v31_aserr_value_n', '9');
        ExpectRefused(Observer, 'initvalueid_v31_aserr_value', '31', '', '0', '0');
    end;

    [Test]
    procedure InitValueKey_1_TryFunction_Assign_Refused()
    // CLAIM: After RR.Init of a table whose other primary key field declares an InitValue, then 1 assigned in a used TryFunction: the Date
    //   error of the major, the field keeps its value.
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 1;
        RR.Open(Database::"LT FKS Init Key Row");
        RR.Init();
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        Observer.Observe('initvaluekey_v1_tryfn_assign_try', Format(Ok));
        ObserveAfter(Observer, RR, FR, 'initvaluekey_v1_tryfn_assign', 1);
        Observer.Expect('initvaluekey_v1_tryfn_assign_try', 'No');
        ExpectRefused(Observer, 'initvaluekey_v1_tryfn_assign', '1', '', '9', '0');
    end;

    [Test]
    procedure InitValueKey_31_AssertError_Value_Refused()
    // CLAIM: After RR.Init of a table whose other primary key field declares an InitValue, then FR.Value(31) under asserterror: the Date
    //   error of the major, the field keeps its value.
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        RR.Open(Database::"LT FKS Init Key Row");
        RR.Init();
        FR := RR.Field(2);
        asserterror FR.Value(X);
        ObserveAfter(Observer, RR, FR, 'initvaluekey_v31_aserr_value', 1);
        ExpectRefused(Observer, 'initvaluekey_v31_aserr_value', '31', '', '9', '0');
    end;

    [Test]
    procedure InitValueRead_1_TryFunction_Assign_Refused()
    // CLAIM: A row of the table with a field InitValue, read by FindFirst with its key unchanged, then 1 assigned in a used TryFunction:
    //   the Date error of the major, the field keeps its value. The field N holds its InitValue 9 before the write.
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 1;
        InsertInitRow();
        RR.Open(Database::"LT FKS Init Field Row");
        RR.FindFirst();
        FR := RR.Field(2);
        Observer.Observe('initvalueread_v1_tryfn_assign_n', Format(RR.Field(3).Value, 0, 9));
        Ok := TryAssign(FR, X);
        Observer.Observe('initvalueread_v1_tryfn_assign_try', Format(Ok));
        ObserveAfter(Observer, RR, FR, 'initvalueread_v1_tryfn_assign', 1);
        Observer.Expect('initvalueread_v1_tryfn_assign_n', '9');
        Observer.Expect('initvalueread_v1_tryfn_assign_try', 'No');
        ExpectRefused(Observer, 'initvalueread_v1_tryfn_assign', '1', '2026-02-16', '1', '1');
    end;

    [Test]
    procedure InitValueRead_31_AssertError_Value_Refused()
    // CLAIM: A row of the table with a field InitValue, read by FindFirst with its key unchanged, then FR.Value(31) under asserterror: the
    //   Date error of the major, the field keeps its value. The field N holds its InitValue 9 before the write.
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        InsertInitRow();
        RR.Open(Database::"LT FKS Init Field Row");
        RR.FindFirst();
        FR := RR.Field(2);
        Observer.Observe('initvalueread_v31_aserr_value_n', Format(RR.Field(3).Value, 0, 9));
        asserterror FR.Value(X);
        ObserveAfter(Observer, RR, FR, 'initvalueread_v31_aserr_value', 1);
        Observer.Expect('initvalueread_v31_aserr_value_n', '9');
        ExpectRefused(Observer, 'initvalueread_v31_aserr_value', '31', '2026-02-16', '1', '0');
    end;
}
