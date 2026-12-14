// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-value-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 79225 "LT FKY Stored Row" and 79226 "LT FKY Stored Key Row"; test codeunit 79225
// local object: the keys of the tables are what the tests measure.
// Probe (AL Runner issue 9264, AL Runner pull request 10784): a typed Integer of 0, 1 or 31 written through a FieldRef into the
//   Date field that is the only field of the primary key, for a new record and a stored row, three ways to read the row, three ways to
//   get the FieldRef and two current keys. Corpus pull requests 2220 and 2259 have this key on a fresh RR.Open of an empty table only.
//   Every expected value is a PREDICTION until this pull request's CI run gives the readings. Observe round: every test ends with
//   Observer.Finish(), so the tests fail on purpose and report what BC did (OBSERVE messages); the assertions follow.
//   Prediction, the answer of every key position measured so far: the TryFunction returns false, the field keeps its value, and
//     BC 28.5 and 29.0: 'The format of the Date '<n>' does not match your device's date settings. ...' (Evaluate:Conversion)
//     BC 27.5: 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.' (Conversion)
//   Both tables have D2 (field 1, Date), Id (field 2) and N (field 3) and the key PK (D2) { Clustered = true; }. Table 79226 also has
//   the key ByN (N). Both have three rows: Id 1, 2 and 3 with D2 2026-01-15, 2026-02-16 and 2026-03-17 and N 20, 30 and 10. The second
//   row is Id 2 in the order of D2 and Id 1 in the order of N.
//   Cells <Current>_<Read>_<Route>. <Current>; <key> in brackets:
//     Primary (p...): table 79225, the primary key current
//     ByN (n...): table 79226, ByN current, a key that does not hold D2
//     Control (c...): table 79226, the primary key current; FindFirst and Field only. It parts the second key from the current key
//   <Read>:
//     NewRecord (...new): RR.Init(), Id := 9; a record that is not stored
//     FindFirst (...findfirst): RR.Field(2).SetRange(2), RR.FindFirst(). Id 2
//     Get (...get): Row.SetCurrentKey(N) for ByN, Row.Get(20260216D), RR.GetTable(Row). Id 2
//     FindSetNext (...findnext): RR.FindSet(), one RR.Next(). Id 2 for Primary, Id 1 for ByN
//     ByN sets the current key of a RecordRef with RR.CurrentKeyIndex(2) before the read; the other two leave it as RR.Open has it.
//   <Route>:
//     Field (_fld): FR := RR.Field(1)
//     KeyIndex (_kix): FR := RR.KeyIndex(1).FieldIndex(1)
//     KeyRef (_krf): KR := RR.KeyIndex(1); FR := KR.FieldIndex(1)
//   State_<Current>_<Read> builds the same state and reads it instead of writing: _keyindex (RR.CurrentKeyIndex()), _key
//   (RR.CurrentKey()), _filters, _f1, _f2, _f3 (D2, Id and N) and _count (RR.Count()).
//   The rows are inserted in the test and not committed, so BC rolls them back under the lone asserterror.
//   Tests Write_<Cell>_<n>_<Frame>_<Form>: n is the value of the typed Integer X; Frame is TryFunction (Ok := TryAssign(FR, X) or
//   TryValue(FR, X); reading _try) or AssertError (a lone asserterror in the test method); Form is Assign (FR.Value := X) or Value
//   (FR.Value(X)). The reading keys start with <key>_v<n>_<frame>_<form>: |text and |code (ObserveError; 'none' for both when the
//   TryFunction returned true), _after (Format(FR.Value, 0, 9) after the write) and _count (RR.Count() after the write).
//   The twelve writes of a cell are 0, 1 and 31 in both frames and both forms.
//   Every test also reads _id (field 2 after the write), which shows the row it stands on.
//   Field has all twelve, except in the Control cell. KeyIndex and the Control cell have six:
//     0 as TryFunction_Assign, 1 in both frames and both forms, 31 as AssertError_Value.
//   KeyRef has the other six:
//     0 as TryFunction_Value, 0 as AssertError in both forms, 31 as TryFunction in both forms, 31 as AssertError_Assign.
//   So the two key routes together have the twelve of Field for each state.
//   _count is predicted 1 under the filter and 3 without it in the TryFunction frame, and 0 in the AssertError frame (the rows are
//   rolled back).
//   KeyList_<Table> reads how BC lists the keys: _keycount and _key<i> (field names and Active()).
//   Not measured: the other six writes of KeyIndex and of KeyRef; the routes and states for a primary key of two or more fields, not
//   clustered or with a property; FindLast, Find('-'), SetRecFilter, SetTable; a filter on the Date field; a second write after a
//   failed one; RR.Insert, RR.Modify or RR.Rename after the write; temporary tables; FR.Validate.
// BC versions: 27, 28, 29 by CI
table 79225 "LT FKY Stored Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; D2; Date) { }
        field(2; Id; Integer) { }
        field(3; N; Integer) { }
    }

    keys
    {
        key(PK; D2) { Clustered = true; }
    }
}

table 79226 "LT FKY Stored Key Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; D2; Date) { }
        field(2; Id; Integer) { }
        field(3; N; Integer) { }
    }

    keys
    {
        key(PK; D2) { Clustered = true; }
        key(ByN; N) { }
    }
}

codeunit 79225 "LT FKY Stored Row Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // Every test's first line: the tables start empty.
    local procedure Initialize()
    var
        StoredRow: Record "LT FKY Stored Row";
        StoredKeyRow: Record "LT FKY Stored Key Row";
    begin
        StoredRow.DeleteAll();
        StoredKeyRow.DeleteAll();
    end;

    // The rows of table "LT FKY Stored Row".
    local procedure InsertStoredRows()
    begin
        InsertStoredRow(1, 20260115D, 20);
        InsertStoredRow(2, 20260216D, 30);
        InsertStoredRow(3, 20260317D, 10);
    end;

    local procedure InsertStoredRow(Id: Integer; D2: Date; N: Integer)
    var
        Row: Record "LT FKY Stored Row";
    begin
        Row.Id := Id;
        Row.D2 := D2;
        Row.N := N;
        Row.Insert();
    end;

    // The rows of table "LT FKY Stored Key Row".
    local procedure InsertStoredKeyRows()
    begin
        InsertStoredKeyRow(1, 20260115D, 20);
        InsertStoredKeyRow(2, 20260216D, 30);
        InsertStoredKeyRow(3, 20260317D, 10);
    end;

    local procedure InsertStoredKeyRow(Id: Integer; D2: Date; N: Integer)
    var
        Row: Record "LT FKY Stored Key Row";
    begin
        Row.Id := Id;
        Row.D2 := D2;
        Row.N := N;
        Row.Insert();
    end;

    [TryFunction]
    local procedure TryAssign(var FR: FieldRef; X: Integer)
    begin
        FR.Value := X;
    end;

    [TryFunction]
    local procedure TryValue(var FR: FieldRef; X: Integer)
    begin
        FR.Value(X);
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

    // Every key RR.KeyIndex(1 .. KeyCount()) lists: its field names and KeyRef.Active().
    local procedure ObserveKeys(var Observer: Codeunit "Probe Observer"; var RR: RecordRef; Cell: Text)
    var
        KR: KeyRef;
        FR: FieldRef;
        i: Integer;
        j: Integer;
        Names: Text;
    begin
        Observer.Observe(Cell + '_keycount', Format(RR.KeyCount()));
        for i := 1 to RR.KeyCount() do begin
            KR := RR.KeyIndex(i);
            Names := '';
            for j := 1 to KR.FieldCount() do begin
                FR := KR.FieldIndex(j);
                if j > 1 then
                    Names += ',';
                Names += FR.Name;
            end;
            Observer.Observe(Cell + '_key' + Format(i), Names + ' active=' + Format(KR.Active()));
        end;
    end;

    local procedure ObserveState(var Observer: Codeunit "Probe Observer"; var RR: RecordRef; Cell: Text)
    begin
        Observer.Observe(Cell + '_keyindex', Format(RR.CurrentKeyIndex()));
        Observer.Observe(Cell + '_key', RR.CurrentKey());
        Observer.Observe(Cell + '_filters', RR.GetFilters());
        Observer.Observe(Cell + '_f1', Format(RR.Field(1).Value, 0, 9));
        Observer.Observe(Cell + '_f2', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe(Cell + '_f3', Format(RR.Field(3).Value, 0, 9));
        Observer.Observe(Cell + '_count', Format(RR.Count()));
    end;

    // The keys of table "LT FKY Stored Row" as BC lists them.
    [Test]
    procedure KeyList_Stored()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT FKY Stored Row");
        ObserveKeys(Observer, RR, 'stored');
        Observer.Finish();
    end;

    // The keys of table "LT FKY Stored Key Row" as BC lists them.
    [Test]
    procedure KeyList_StoredKey()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT FKY Stored Key Row");
        ObserveKeys(Observer, RR, 'storedkey');
        Observer.Finish();
    end;

    // State: the primary key current; a new record that is not stored (Id 9). Reads it, no write.
    [Test]
    procedure State_Primary_NewRecord()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        InsertStoredRows();
        RR.Open(Database::"LT FKY Stored Row");
        RR.Init();
        RR.Field(2).Value := 9;
        ObserveState(Observer, RR, 'pnew');
        Observer.Finish();
    end;

    // the primary key current; a new record that is not stored (Id 9); FR := RR.Field(1); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Primary_NewRecord_Field_0_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.Init();
        RR.Field(2).Value := 9;
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pnew_fld_v0_tryfn_assign', Ok);
        Observer.Observe('pnew_fld_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pnew_fld_v0_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pnew_fld_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; a new record that is not stored (Id 9); FR := RR.Field(1); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Primary_NewRecord_Field_0_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.Init();
        RR.Field(2).Value := 9;
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pnew_fld_v0_tryfn_value', Ok);
        Observer.Observe('pnew_fld_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pnew_fld_v0_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pnew_fld_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; a new record that is not stored (Id 9); FR := RR.Field(1); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_NewRecord_Field_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.Init();
        RR.Field(2).Value := 9;
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('pnew_fld_v0_aserr_assign');
        Observer.Observe('pnew_fld_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pnew_fld_v0_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pnew_fld_v0_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; a new record that is not stored (Id 9); FR := RR.Field(1); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_NewRecord_Field_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.Init();
        RR.Field(2).Value := 9;
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('pnew_fld_v0_aserr_value');
        Observer.Observe('pnew_fld_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pnew_fld_v0_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pnew_fld_v0_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; a new record that is not stored (Id 9); FR := RR.Field(1); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Primary_NewRecord_Field_1_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.Init();
        RR.Field(2).Value := 9;
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pnew_fld_v1_tryfn_assign', Ok);
        Observer.Observe('pnew_fld_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pnew_fld_v1_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pnew_fld_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; a new record that is not stored (Id 9); FR := RR.Field(1); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Primary_NewRecord_Field_1_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.Init();
        RR.Field(2).Value := 9;
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pnew_fld_v1_tryfn_value', Ok);
        Observer.Observe('pnew_fld_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pnew_fld_v1_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pnew_fld_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; a new record that is not stored (Id 9); FR := RR.Field(1); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_NewRecord_Field_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.Init();
        RR.Field(2).Value := 9;
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('pnew_fld_v1_aserr_assign');
        Observer.Observe('pnew_fld_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pnew_fld_v1_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pnew_fld_v1_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; a new record that is not stored (Id 9); FR := RR.Field(1); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_NewRecord_Field_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.Init();
        RR.Field(2).Value := 9;
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('pnew_fld_v1_aserr_value');
        Observer.Observe('pnew_fld_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pnew_fld_v1_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pnew_fld_v1_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; a new record that is not stored (Id 9); FR := RR.Field(1); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Primary_NewRecord_Field_31_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.Init();
        RR.Field(2).Value := 9;
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pnew_fld_v31_tryfn_assign', Ok);
        Observer.Observe('pnew_fld_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pnew_fld_v31_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pnew_fld_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; a new record that is not stored (Id 9); FR := RR.Field(1); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Primary_NewRecord_Field_31_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.Init();
        RR.Field(2).Value := 9;
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pnew_fld_v31_tryfn_value', Ok);
        Observer.Observe('pnew_fld_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pnew_fld_v31_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pnew_fld_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; a new record that is not stored (Id 9); FR := RR.Field(1); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_NewRecord_Field_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.Init();
        RR.Field(2).Value := 9;
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('pnew_fld_v31_aserr_assign');
        Observer.Observe('pnew_fld_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pnew_fld_v31_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pnew_fld_v31_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; a new record that is not stored (Id 9); FR := RR.Field(1); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_NewRecord_Field_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.Init();
        RR.Field(2).Value := 9;
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('pnew_fld_v31_aserr_value');
        Observer.Observe('pnew_fld_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pnew_fld_v31_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pnew_fld_v31_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; a new record that is not stored (Id 9); FR := RR.KeyIndex(1).FieldIndex(1); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Primary_NewRecord_KeyIndex_0_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.Init();
        RR.Field(2).Value := 9;
        FR := RR.KeyIndex(1).FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pnew_kix_v0_tryfn_assign', Ok);
        Observer.Observe('pnew_kix_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pnew_kix_v0_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pnew_kix_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; a new record that is not stored (Id 9); FR := RR.KeyIndex(1).FieldIndex(1); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Primary_NewRecord_KeyIndex_1_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.Init();
        RR.Field(2).Value := 9;
        FR := RR.KeyIndex(1).FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pnew_kix_v1_tryfn_assign', Ok);
        Observer.Observe('pnew_kix_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pnew_kix_v1_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pnew_kix_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; a new record that is not stored (Id 9); FR := RR.KeyIndex(1).FieldIndex(1); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Primary_NewRecord_KeyIndex_1_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.Init();
        RR.Field(2).Value := 9;
        FR := RR.KeyIndex(1).FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pnew_kix_v1_tryfn_value', Ok);
        Observer.Observe('pnew_kix_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pnew_kix_v1_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pnew_kix_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; a new record that is not stored (Id 9); FR := RR.KeyIndex(1).FieldIndex(1); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_NewRecord_KeyIndex_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.Init();
        RR.Field(2).Value := 9;
        FR := RR.KeyIndex(1).FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('pnew_kix_v1_aserr_assign');
        Observer.Observe('pnew_kix_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pnew_kix_v1_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pnew_kix_v1_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; a new record that is not stored (Id 9); FR := RR.KeyIndex(1).FieldIndex(1); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_NewRecord_KeyIndex_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.Init();
        RR.Field(2).Value := 9;
        FR := RR.KeyIndex(1).FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('pnew_kix_v1_aserr_value');
        Observer.Observe('pnew_kix_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pnew_kix_v1_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pnew_kix_v1_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; a new record that is not stored (Id 9); FR := RR.KeyIndex(1).FieldIndex(1); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_NewRecord_KeyIndex_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.Init();
        RR.Field(2).Value := 9;
        FR := RR.KeyIndex(1).FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('pnew_kix_v31_aserr_value');
        Observer.Observe('pnew_kix_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pnew_kix_v31_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pnew_kix_v31_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; a new record that is not stored (Id 9); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Primary_NewRecord_KeyRef_0_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.Init();
        RR.Field(2).Value := 9;
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pnew_krf_v0_tryfn_value', Ok);
        Observer.Observe('pnew_krf_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pnew_krf_v0_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pnew_krf_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; a new record that is not stored (Id 9); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_NewRecord_KeyRef_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.Init();
        RR.Field(2).Value := 9;
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('pnew_krf_v0_aserr_assign');
        Observer.Observe('pnew_krf_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pnew_krf_v0_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pnew_krf_v0_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; a new record that is not stored (Id 9); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_NewRecord_KeyRef_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.Init();
        RR.Field(2).Value := 9;
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('pnew_krf_v0_aserr_value');
        Observer.Observe('pnew_krf_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pnew_krf_v0_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pnew_krf_v0_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; a new record that is not stored (Id 9); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Primary_NewRecord_KeyRef_31_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.Init();
        RR.Field(2).Value := 9;
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pnew_krf_v31_tryfn_assign', Ok);
        Observer.Observe('pnew_krf_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pnew_krf_v31_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pnew_krf_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; a new record that is not stored (Id 9); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Primary_NewRecord_KeyRef_31_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.Init();
        RR.Field(2).Value := 9;
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pnew_krf_v31_tryfn_value', Ok);
        Observer.Observe('pnew_krf_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pnew_krf_v31_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pnew_krf_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; a new record that is not stored (Id 9); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_NewRecord_KeyRef_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.Init();
        RR.Field(2).Value := 9;
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('pnew_krf_v31_aserr_assign');
        Observer.Observe('pnew_krf_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pnew_krf_v31_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pnew_krf_v31_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // State: the primary key current; a filter on Id and RR.FindFirst(). Reads it, no write.
    [Test]
    procedure State_Primary_FindFirst()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        InsertStoredRows();
        RR.Open(Database::"LT FKY Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        ObserveState(Observer, RR, 'pfindfirst');
        Observer.Finish();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); FR := RR.Field(1); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Primary_FindFirst_Field_0_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pfindfirst_fld_v0_tryfn_assign', Ok);
        Observer.Observe('pfindfirst_fld_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindfirst_fld_v0_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindfirst_fld_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); FR := RR.Field(1); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Primary_FindFirst_Field_0_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pfindfirst_fld_v0_tryfn_value', Ok);
        Observer.Observe('pfindfirst_fld_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindfirst_fld_v0_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindfirst_fld_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); FR := RR.Field(1); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_FindFirst_Field_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('pfindfirst_fld_v0_aserr_assign');
        Observer.Observe('pfindfirst_fld_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindfirst_fld_v0_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindfirst_fld_v0_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); FR := RR.Field(1); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_FindFirst_Field_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('pfindfirst_fld_v0_aserr_value');
        Observer.Observe('pfindfirst_fld_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindfirst_fld_v0_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindfirst_fld_v0_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); FR := RR.Field(1); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Primary_FindFirst_Field_1_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pfindfirst_fld_v1_tryfn_assign', Ok);
        Observer.Observe('pfindfirst_fld_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindfirst_fld_v1_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindfirst_fld_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); FR := RR.Field(1); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Primary_FindFirst_Field_1_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pfindfirst_fld_v1_tryfn_value', Ok);
        Observer.Observe('pfindfirst_fld_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindfirst_fld_v1_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindfirst_fld_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); FR := RR.Field(1); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_FindFirst_Field_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('pfindfirst_fld_v1_aserr_assign');
        Observer.Observe('pfindfirst_fld_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindfirst_fld_v1_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindfirst_fld_v1_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); FR := RR.Field(1); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_FindFirst_Field_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('pfindfirst_fld_v1_aserr_value');
        Observer.Observe('pfindfirst_fld_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindfirst_fld_v1_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindfirst_fld_v1_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); FR := RR.Field(1); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Primary_FindFirst_Field_31_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pfindfirst_fld_v31_tryfn_assign', Ok);
        Observer.Observe('pfindfirst_fld_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindfirst_fld_v31_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindfirst_fld_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); FR := RR.Field(1); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Primary_FindFirst_Field_31_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pfindfirst_fld_v31_tryfn_value', Ok);
        Observer.Observe('pfindfirst_fld_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindfirst_fld_v31_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindfirst_fld_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); FR := RR.Field(1); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_FindFirst_Field_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('pfindfirst_fld_v31_aserr_assign');
        Observer.Observe('pfindfirst_fld_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindfirst_fld_v31_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindfirst_fld_v31_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); FR := RR.Field(1); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_FindFirst_Field_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('pfindfirst_fld_v31_aserr_value');
        Observer.Observe('pfindfirst_fld_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindfirst_fld_v31_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindfirst_fld_v31_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); FR := RR.KeyIndex(1).FieldIndex(1); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Primary_FindFirst_KeyIndex_0_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.KeyIndex(1).FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pfindfirst_kix_v0_tryfn_assign', Ok);
        Observer.Observe('pfindfirst_kix_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindfirst_kix_v0_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindfirst_kix_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); FR := RR.KeyIndex(1).FieldIndex(1); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Primary_FindFirst_KeyIndex_1_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.KeyIndex(1).FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pfindfirst_kix_v1_tryfn_assign', Ok);
        Observer.Observe('pfindfirst_kix_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindfirst_kix_v1_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindfirst_kix_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); FR := RR.KeyIndex(1).FieldIndex(1); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Primary_FindFirst_KeyIndex_1_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.KeyIndex(1).FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pfindfirst_kix_v1_tryfn_value', Ok);
        Observer.Observe('pfindfirst_kix_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindfirst_kix_v1_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindfirst_kix_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); FR := RR.KeyIndex(1).FieldIndex(1); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_FindFirst_KeyIndex_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.KeyIndex(1).FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('pfindfirst_kix_v1_aserr_assign');
        Observer.Observe('pfindfirst_kix_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindfirst_kix_v1_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindfirst_kix_v1_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); FR := RR.KeyIndex(1).FieldIndex(1); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_FindFirst_KeyIndex_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.KeyIndex(1).FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('pfindfirst_kix_v1_aserr_value');
        Observer.Observe('pfindfirst_kix_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindfirst_kix_v1_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindfirst_kix_v1_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); FR := RR.KeyIndex(1).FieldIndex(1); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_FindFirst_KeyIndex_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.KeyIndex(1).FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('pfindfirst_kix_v31_aserr_value');
        Observer.Observe('pfindfirst_kix_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindfirst_kix_v31_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindfirst_kix_v31_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Primary_FindFirst_KeyRef_0_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pfindfirst_krf_v0_tryfn_value', Ok);
        Observer.Observe('pfindfirst_krf_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindfirst_krf_v0_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindfirst_krf_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_FindFirst_KeyRef_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('pfindfirst_krf_v0_aserr_assign');
        Observer.Observe('pfindfirst_krf_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindfirst_krf_v0_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindfirst_krf_v0_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_FindFirst_KeyRef_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('pfindfirst_krf_v0_aserr_value');
        Observer.Observe('pfindfirst_krf_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindfirst_krf_v0_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindfirst_krf_v0_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Primary_FindFirst_KeyRef_31_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pfindfirst_krf_v31_tryfn_assign', Ok);
        Observer.Observe('pfindfirst_krf_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindfirst_krf_v31_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindfirst_krf_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Primary_FindFirst_KeyRef_31_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pfindfirst_krf_v31_tryfn_value', Ok);
        Observer.Observe('pfindfirst_krf_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindfirst_krf_v31_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindfirst_krf_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_FindFirst_KeyRef_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('pfindfirst_krf_v31_aserr_assign');
        Observer.Observe('pfindfirst_krf_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindfirst_krf_v31_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindfirst_krf_v31_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // State: the primary key current; Row.Get and RR.GetTable(Row). Reads it, no write.
    [Test]
    procedure State_Primary_Get()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY Stored Row";
        RR: RecordRef;
    begin
        Initialize();
        InsertStoredRows();
        Row.Get(20260216D);
        RR.GetTable(Row);
        ObserveState(Observer, RR, 'pget');
        Observer.Finish();
    end;

    // the primary key current; Row.Get and RR.GetTable(Row); FR := RR.Field(1); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Primary_Get_Field_0_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY Stored Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        X := 0;
        ClearLastError();
        Row.Get(20260216D);
        RR.GetTable(Row);
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pget_fld_v0_tryfn_assign', Ok);
        Observer.Observe('pget_fld_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pget_fld_v0_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pget_fld_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; Row.Get and RR.GetTable(Row); FR := RR.Field(1); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Primary_Get_Field_0_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY Stored Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        X := 0;
        ClearLastError();
        Row.Get(20260216D);
        RR.GetTable(Row);
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pget_fld_v0_tryfn_value', Ok);
        Observer.Observe('pget_fld_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pget_fld_v0_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pget_fld_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; Row.Get and RR.GetTable(Row); FR := RR.Field(1); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_Get_Field_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY Stored Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredRows();
        X := 0;
        ClearLastError();
        Row.Get(20260216D);
        RR.GetTable(Row);
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('pget_fld_v0_aserr_assign');
        Observer.Observe('pget_fld_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pget_fld_v0_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pget_fld_v0_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; Row.Get and RR.GetTable(Row); FR := RR.Field(1); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_Get_Field_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY Stored Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredRows();
        X := 0;
        ClearLastError();
        Row.Get(20260216D);
        RR.GetTable(Row);
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('pget_fld_v0_aserr_value');
        Observer.Observe('pget_fld_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pget_fld_v0_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pget_fld_v0_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; Row.Get and RR.GetTable(Row); FR := RR.Field(1); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Primary_Get_Field_1_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY Stored Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        X := 1;
        ClearLastError();
        Row.Get(20260216D);
        RR.GetTable(Row);
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pget_fld_v1_tryfn_assign', Ok);
        Observer.Observe('pget_fld_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pget_fld_v1_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pget_fld_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; Row.Get and RR.GetTable(Row); FR := RR.Field(1); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Primary_Get_Field_1_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY Stored Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        X := 1;
        ClearLastError();
        Row.Get(20260216D);
        RR.GetTable(Row);
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pget_fld_v1_tryfn_value', Ok);
        Observer.Observe('pget_fld_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pget_fld_v1_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pget_fld_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; Row.Get and RR.GetTable(Row); FR := RR.Field(1); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_Get_Field_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY Stored Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredRows();
        X := 1;
        ClearLastError();
        Row.Get(20260216D);
        RR.GetTable(Row);
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('pget_fld_v1_aserr_assign');
        Observer.Observe('pget_fld_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pget_fld_v1_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pget_fld_v1_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; Row.Get and RR.GetTable(Row); FR := RR.Field(1); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_Get_Field_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY Stored Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredRows();
        X := 1;
        ClearLastError();
        Row.Get(20260216D);
        RR.GetTable(Row);
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('pget_fld_v1_aserr_value');
        Observer.Observe('pget_fld_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pget_fld_v1_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pget_fld_v1_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; Row.Get and RR.GetTable(Row); FR := RR.Field(1); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Primary_Get_Field_31_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY Stored Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        X := 31;
        ClearLastError();
        Row.Get(20260216D);
        RR.GetTable(Row);
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pget_fld_v31_tryfn_assign', Ok);
        Observer.Observe('pget_fld_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pget_fld_v31_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pget_fld_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; Row.Get and RR.GetTable(Row); FR := RR.Field(1); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Primary_Get_Field_31_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY Stored Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        X := 31;
        ClearLastError();
        Row.Get(20260216D);
        RR.GetTable(Row);
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pget_fld_v31_tryfn_value', Ok);
        Observer.Observe('pget_fld_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pget_fld_v31_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pget_fld_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; Row.Get and RR.GetTable(Row); FR := RR.Field(1); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_Get_Field_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY Stored Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredRows();
        X := 31;
        ClearLastError();
        Row.Get(20260216D);
        RR.GetTable(Row);
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('pget_fld_v31_aserr_assign');
        Observer.Observe('pget_fld_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pget_fld_v31_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pget_fld_v31_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; Row.Get and RR.GetTable(Row); FR := RR.Field(1); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_Get_Field_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY Stored Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredRows();
        X := 31;
        ClearLastError();
        Row.Get(20260216D);
        RR.GetTable(Row);
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('pget_fld_v31_aserr_value');
        Observer.Observe('pget_fld_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pget_fld_v31_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pget_fld_v31_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; Row.Get and RR.GetTable(Row); FR := RR.KeyIndex(1).FieldIndex(1); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Primary_Get_KeyIndex_0_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY Stored Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        X := 0;
        ClearLastError();
        Row.Get(20260216D);
        RR.GetTable(Row);
        FR := RR.KeyIndex(1).FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pget_kix_v0_tryfn_assign', Ok);
        Observer.Observe('pget_kix_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pget_kix_v0_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pget_kix_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; Row.Get and RR.GetTable(Row); FR := RR.KeyIndex(1).FieldIndex(1); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Primary_Get_KeyIndex_1_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY Stored Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        X := 1;
        ClearLastError();
        Row.Get(20260216D);
        RR.GetTable(Row);
        FR := RR.KeyIndex(1).FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pget_kix_v1_tryfn_assign', Ok);
        Observer.Observe('pget_kix_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pget_kix_v1_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pget_kix_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; Row.Get and RR.GetTable(Row); FR := RR.KeyIndex(1).FieldIndex(1); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Primary_Get_KeyIndex_1_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY Stored Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        X := 1;
        ClearLastError();
        Row.Get(20260216D);
        RR.GetTable(Row);
        FR := RR.KeyIndex(1).FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pget_kix_v1_tryfn_value', Ok);
        Observer.Observe('pget_kix_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pget_kix_v1_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pget_kix_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; Row.Get and RR.GetTable(Row); FR := RR.KeyIndex(1).FieldIndex(1); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_Get_KeyIndex_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY Stored Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredRows();
        X := 1;
        ClearLastError();
        Row.Get(20260216D);
        RR.GetTable(Row);
        FR := RR.KeyIndex(1).FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('pget_kix_v1_aserr_assign');
        Observer.Observe('pget_kix_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pget_kix_v1_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pget_kix_v1_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; Row.Get and RR.GetTable(Row); FR := RR.KeyIndex(1).FieldIndex(1); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_Get_KeyIndex_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY Stored Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredRows();
        X := 1;
        ClearLastError();
        Row.Get(20260216D);
        RR.GetTable(Row);
        FR := RR.KeyIndex(1).FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('pget_kix_v1_aserr_value');
        Observer.Observe('pget_kix_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pget_kix_v1_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pget_kix_v1_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; Row.Get and RR.GetTable(Row); FR := RR.KeyIndex(1).FieldIndex(1); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_Get_KeyIndex_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY Stored Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredRows();
        X := 31;
        ClearLastError();
        Row.Get(20260216D);
        RR.GetTable(Row);
        FR := RR.KeyIndex(1).FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('pget_kix_v31_aserr_value');
        Observer.Observe('pget_kix_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pget_kix_v31_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pget_kix_v31_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; Row.Get and RR.GetTable(Row); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Primary_Get_KeyRef_0_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY Stored Row";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        X := 0;
        ClearLastError();
        Row.Get(20260216D);
        RR.GetTable(Row);
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pget_krf_v0_tryfn_value', Ok);
        Observer.Observe('pget_krf_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pget_krf_v0_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pget_krf_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; Row.Get and RR.GetTable(Row); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_Get_KeyRef_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY Stored Row";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredRows();
        X := 0;
        ClearLastError();
        Row.Get(20260216D);
        RR.GetTable(Row);
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('pget_krf_v0_aserr_assign');
        Observer.Observe('pget_krf_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pget_krf_v0_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pget_krf_v0_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; Row.Get and RR.GetTable(Row); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_Get_KeyRef_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY Stored Row";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredRows();
        X := 0;
        ClearLastError();
        Row.Get(20260216D);
        RR.GetTable(Row);
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('pget_krf_v0_aserr_value');
        Observer.Observe('pget_krf_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pget_krf_v0_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pget_krf_v0_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; Row.Get and RR.GetTable(Row); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Primary_Get_KeyRef_31_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY Stored Row";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        X := 31;
        ClearLastError();
        Row.Get(20260216D);
        RR.GetTable(Row);
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pget_krf_v31_tryfn_assign', Ok);
        Observer.Observe('pget_krf_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pget_krf_v31_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pget_krf_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; Row.Get and RR.GetTable(Row); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Primary_Get_KeyRef_31_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY Stored Row";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        X := 31;
        ClearLastError();
        Row.Get(20260216D);
        RR.GetTable(Row);
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pget_krf_v31_tryfn_value', Ok);
        Observer.Observe('pget_krf_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pget_krf_v31_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pget_krf_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; Row.Get and RR.GetTable(Row); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_Get_KeyRef_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY Stored Row";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredRows();
        X := 31;
        ClearLastError();
        Row.Get(20260216D);
        RR.GetTable(Row);
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('pget_krf_v31_aserr_assign');
        Observer.Observe('pget_krf_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pget_krf_v31_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pget_krf_v31_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // State: the primary key current; RR.FindSet() and one RR.Next(). Reads it, no write.
    [Test]
    procedure State_Primary_FindSetNext()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        InsertStoredRows();
        RR.Open(Database::"LT FKY Stored Row");
        RR.FindSet();
        RR.Next();
        ObserveState(Observer, RR, 'pfindnext');
        Observer.Finish();
    end;

    // the primary key current; RR.FindSet() and one RR.Next(); FR := RR.Field(1); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Primary_FindSetNext_Field_0_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.FindSet();
        RR.Next();
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pfindnext_fld_v0_tryfn_assign', Ok);
        Observer.Observe('pfindnext_fld_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindnext_fld_v0_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindnext_fld_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; RR.FindSet() and one RR.Next(); FR := RR.Field(1); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Primary_FindSetNext_Field_0_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.FindSet();
        RR.Next();
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pfindnext_fld_v0_tryfn_value', Ok);
        Observer.Observe('pfindnext_fld_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindnext_fld_v0_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindnext_fld_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; RR.FindSet() and one RR.Next(); FR := RR.Field(1); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_FindSetNext_Field_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.FindSet();
        RR.Next();
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('pfindnext_fld_v0_aserr_assign');
        Observer.Observe('pfindnext_fld_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindnext_fld_v0_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindnext_fld_v0_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; RR.FindSet() and one RR.Next(); FR := RR.Field(1); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_FindSetNext_Field_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.FindSet();
        RR.Next();
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('pfindnext_fld_v0_aserr_value');
        Observer.Observe('pfindnext_fld_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindnext_fld_v0_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindnext_fld_v0_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; RR.FindSet() and one RR.Next(); FR := RR.Field(1); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Primary_FindSetNext_Field_1_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.FindSet();
        RR.Next();
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pfindnext_fld_v1_tryfn_assign', Ok);
        Observer.Observe('pfindnext_fld_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindnext_fld_v1_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindnext_fld_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; RR.FindSet() and one RR.Next(); FR := RR.Field(1); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Primary_FindSetNext_Field_1_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.FindSet();
        RR.Next();
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pfindnext_fld_v1_tryfn_value', Ok);
        Observer.Observe('pfindnext_fld_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindnext_fld_v1_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindnext_fld_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; RR.FindSet() and one RR.Next(); FR := RR.Field(1); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_FindSetNext_Field_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.FindSet();
        RR.Next();
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('pfindnext_fld_v1_aserr_assign');
        Observer.Observe('pfindnext_fld_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindnext_fld_v1_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindnext_fld_v1_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; RR.FindSet() and one RR.Next(); FR := RR.Field(1); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_FindSetNext_Field_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.FindSet();
        RR.Next();
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('pfindnext_fld_v1_aserr_value');
        Observer.Observe('pfindnext_fld_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindnext_fld_v1_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindnext_fld_v1_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; RR.FindSet() and one RR.Next(); FR := RR.Field(1); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Primary_FindSetNext_Field_31_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.FindSet();
        RR.Next();
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pfindnext_fld_v31_tryfn_assign', Ok);
        Observer.Observe('pfindnext_fld_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindnext_fld_v31_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindnext_fld_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; RR.FindSet() and one RR.Next(); FR := RR.Field(1); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Primary_FindSetNext_Field_31_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.FindSet();
        RR.Next();
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pfindnext_fld_v31_tryfn_value', Ok);
        Observer.Observe('pfindnext_fld_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindnext_fld_v31_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindnext_fld_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; RR.FindSet() and one RR.Next(); FR := RR.Field(1); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_FindSetNext_Field_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.FindSet();
        RR.Next();
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('pfindnext_fld_v31_aserr_assign');
        Observer.Observe('pfindnext_fld_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindnext_fld_v31_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindnext_fld_v31_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; RR.FindSet() and one RR.Next(); FR := RR.Field(1); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_FindSetNext_Field_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.FindSet();
        RR.Next();
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('pfindnext_fld_v31_aserr_value');
        Observer.Observe('pfindnext_fld_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindnext_fld_v31_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindnext_fld_v31_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; RR.FindSet() and one RR.Next(); FR := RR.KeyIndex(1).FieldIndex(1); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Primary_FindSetNext_KeyIndex_0_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.FindSet();
        RR.Next();
        FR := RR.KeyIndex(1).FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pfindnext_kix_v0_tryfn_assign', Ok);
        Observer.Observe('pfindnext_kix_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindnext_kix_v0_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindnext_kix_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; RR.FindSet() and one RR.Next(); FR := RR.KeyIndex(1).FieldIndex(1); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Primary_FindSetNext_KeyIndex_1_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.FindSet();
        RR.Next();
        FR := RR.KeyIndex(1).FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pfindnext_kix_v1_tryfn_assign', Ok);
        Observer.Observe('pfindnext_kix_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindnext_kix_v1_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindnext_kix_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; RR.FindSet() and one RR.Next(); FR := RR.KeyIndex(1).FieldIndex(1); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Primary_FindSetNext_KeyIndex_1_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.FindSet();
        RR.Next();
        FR := RR.KeyIndex(1).FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pfindnext_kix_v1_tryfn_value', Ok);
        Observer.Observe('pfindnext_kix_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindnext_kix_v1_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindnext_kix_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; RR.FindSet() and one RR.Next(); FR := RR.KeyIndex(1).FieldIndex(1); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_FindSetNext_KeyIndex_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.FindSet();
        RR.Next();
        FR := RR.KeyIndex(1).FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('pfindnext_kix_v1_aserr_assign');
        Observer.Observe('pfindnext_kix_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindnext_kix_v1_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindnext_kix_v1_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; RR.FindSet() and one RR.Next(); FR := RR.KeyIndex(1).FieldIndex(1); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_FindSetNext_KeyIndex_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.FindSet();
        RR.Next();
        FR := RR.KeyIndex(1).FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('pfindnext_kix_v1_aserr_value');
        Observer.Observe('pfindnext_kix_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindnext_kix_v1_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindnext_kix_v1_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; RR.FindSet() and one RR.Next(); FR := RR.KeyIndex(1).FieldIndex(1); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_FindSetNext_KeyIndex_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.FindSet();
        RR.Next();
        FR := RR.KeyIndex(1).FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('pfindnext_kix_v31_aserr_value');
        Observer.Observe('pfindnext_kix_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindnext_kix_v31_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindnext_kix_v31_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; RR.FindSet() and one RR.Next(); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Primary_FindSetNext_KeyRef_0_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.FindSet();
        RR.Next();
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pfindnext_krf_v0_tryfn_value', Ok);
        Observer.Observe('pfindnext_krf_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindnext_krf_v0_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindnext_krf_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; RR.FindSet() and one RR.Next(); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_FindSetNext_KeyRef_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.FindSet();
        RR.Next();
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('pfindnext_krf_v0_aserr_assign');
        Observer.Observe('pfindnext_krf_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindnext_krf_v0_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindnext_krf_v0_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; RR.FindSet() and one RR.Next(); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_FindSetNext_KeyRef_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.FindSet();
        RR.Next();
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('pfindnext_krf_v0_aserr_value');
        Observer.Observe('pfindnext_krf_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindnext_krf_v0_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindnext_krf_v0_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; RR.FindSet() and one RR.Next(); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Primary_FindSetNext_KeyRef_31_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.FindSet();
        RR.Next();
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pfindnext_krf_v31_tryfn_assign', Ok);
        Observer.Observe('pfindnext_krf_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindnext_krf_v31_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindnext_krf_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; RR.FindSet() and one RR.Next(); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Primary_FindSetNext_KeyRef_31_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.FindSet();
        RR.Next();
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pfindnext_krf_v31_tryfn_value', Ok);
        Observer.Observe('pfindnext_krf_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindnext_krf_v31_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindnext_krf_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; RR.FindSet() and one RR.Next(); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_FindSetNext_KeyRef_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Row");
        RR.FindSet();
        RR.Next();
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('pfindnext_krf_v31_aserr_assign');
        Observer.Observe('pfindnext_krf_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindnext_krf_v31_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindnext_krf_v31_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // State: ByN current, the key on N; a new record that is not stored (Id 9). Reads it, no write.
    [Test]
    procedure State_ByN_NewRecord()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        InsertStoredKeyRows();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Init();
        RR.Field(2).Value := 9;
        ObserveState(Observer, RR, 'nnew');
        Observer.Finish();
    end;

    // ByN current, the key on N; a new record that is not stored (Id 9); FR := RR.Field(1); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_ByN_NewRecord_Field_0_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Init();
        RR.Field(2).Value := 9;
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nnew_fld_v0_tryfn_assign', Ok);
        Observer.Observe('nnew_fld_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nnew_fld_v0_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nnew_fld_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; a new record that is not stored (Id 9); FR := RR.Field(1); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_ByN_NewRecord_Field_0_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Init();
        RR.Field(2).Value := 9;
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nnew_fld_v0_tryfn_value', Ok);
        Observer.Observe('nnew_fld_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nnew_fld_v0_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nnew_fld_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; a new record that is not stored (Id 9); FR := RR.Field(1); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_NewRecord_Field_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Init();
        RR.Field(2).Value := 9;
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('nnew_fld_v0_aserr_assign');
        Observer.Observe('nnew_fld_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nnew_fld_v0_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nnew_fld_v0_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; a new record that is not stored (Id 9); FR := RR.Field(1); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_NewRecord_Field_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Init();
        RR.Field(2).Value := 9;
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('nnew_fld_v0_aserr_value');
        Observer.Observe('nnew_fld_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nnew_fld_v0_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nnew_fld_v0_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; a new record that is not stored (Id 9); FR := RR.Field(1); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_ByN_NewRecord_Field_1_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Init();
        RR.Field(2).Value := 9;
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nnew_fld_v1_tryfn_assign', Ok);
        Observer.Observe('nnew_fld_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nnew_fld_v1_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nnew_fld_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; a new record that is not stored (Id 9); FR := RR.Field(1); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_ByN_NewRecord_Field_1_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Init();
        RR.Field(2).Value := 9;
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nnew_fld_v1_tryfn_value', Ok);
        Observer.Observe('nnew_fld_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nnew_fld_v1_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nnew_fld_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; a new record that is not stored (Id 9); FR := RR.Field(1); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_NewRecord_Field_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Init();
        RR.Field(2).Value := 9;
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('nnew_fld_v1_aserr_assign');
        Observer.Observe('nnew_fld_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nnew_fld_v1_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nnew_fld_v1_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; a new record that is not stored (Id 9); FR := RR.Field(1); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_NewRecord_Field_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Init();
        RR.Field(2).Value := 9;
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('nnew_fld_v1_aserr_value');
        Observer.Observe('nnew_fld_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nnew_fld_v1_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nnew_fld_v1_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; a new record that is not stored (Id 9); FR := RR.Field(1); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_ByN_NewRecord_Field_31_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Init();
        RR.Field(2).Value := 9;
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nnew_fld_v31_tryfn_assign', Ok);
        Observer.Observe('nnew_fld_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nnew_fld_v31_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nnew_fld_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; a new record that is not stored (Id 9); FR := RR.Field(1); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_ByN_NewRecord_Field_31_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Init();
        RR.Field(2).Value := 9;
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nnew_fld_v31_tryfn_value', Ok);
        Observer.Observe('nnew_fld_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nnew_fld_v31_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nnew_fld_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; a new record that is not stored (Id 9); FR := RR.Field(1); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_NewRecord_Field_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Init();
        RR.Field(2).Value := 9;
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('nnew_fld_v31_aserr_assign');
        Observer.Observe('nnew_fld_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nnew_fld_v31_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nnew_fld_v31_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; a new record that is not stored (Id 9); FR := RR.Field(1); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_NewRecord_Field_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Init();
        RR.Field(2).Value := 9;
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('nnew_fld_v31_aserr_value');
        Observer.Observe('nnew_fld_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nnew_fld_v31_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nnew_fld_v31_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; a new record that is not stored (Id 9); FR := RR.KeyIndex(1).FieldIndex(1); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_ByN_NewRecord_KeyIndex_0_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Init();
        RR.Field(2).Value := 9;
        FR := RR.KeyIndex(1).FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nnew_kix_v0_tryfn_assign', Ok);
        Observer.Observe('nnew_kix_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nnew_kix_v0_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nnew_kix_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; a new record that is not stored (Id 9); FR := RR.KeyIndex(1).FieldIndex(1); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_ByN_NewRecord_KeyIndex_1_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Init();
        RR.Field(2).Value := 9;
        FR := RR.KeyIndex(1).FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nnew_kix_v1_tryfn_assign', Ok);
        Observer.Observe('nnew_kix_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nnew_kix_v1_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nnew_kix_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; a new record that is not stored (Id 9); FR := RR.KeyIndex(1).FieldIndex(1); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_ByN_NewRecord_KeyIndex_1_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Init();
        RR.Field(2).Value := 9;
        FR := RR.KeyIndex(1).FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nnew_kix_v1_tryfn_value', Ok);
        Observer.Observe('nnew_kix_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nnew_kix_v1_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nnew_kix_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; a new record that is not stored (Id 9); FR := RR.KeyIndex(1).FieldIndex(1); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_NewRecord_KeyIndex_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Init();
        RR.Field(2).Value := 9;
        FR := RR.KeyIndex(1).FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('nnew_kix_v1_aserr_assign');
        Observer.Observe('nnew_kix_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nnew_kix_v1_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nnew_kix_v1_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; a new record that is not stored (Id 9); FR := RR.KeyIndex(1).FieldIndex(1); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_NewRecord_KeyIndex_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Init();
        RR.Field(2).Value := 9;
        FR := RR.KeyIndex(1).FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('nnew_kix_v1_aserr_value');
        Observer.Observe('nnew_kix_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nnew_kix_v1_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nnew_kix_v1_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; a new record that is not stored (Id 9); FR := RR.KeyIndex(1).FieldIndex(1); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_NewRecord_KeyIndex_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Init();
        RR.Field(2).Value := 9;
        FR := RR.KeyIndex(1).FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('nnew_kix_v31_aserr_value');
        Observer.Observe('nnew_kix_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nnew_kix_v31_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nnew_kix_v31_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; a new record that is not stored (Id 9); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_ByN_NewRecord_KeyRef_0_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Init();
        RR.Field(2).Value := 9;
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nnew_krf_v0_tryfn_value', Ok);
        Observer.Observe('nnew_krf_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nnew_krf_v0_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nnew_krf_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; a new record that is not stored (Id 9); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_NewRecord_KeyRef_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Init();
        RR.Field(2).Value := 9;
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('nnew_krf_v0_aserr_assign');
        Observer.Observe('nnew_krf_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nnew_krf_v0_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nnew_krf_v0_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; a new record that is not stored (Id 9); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_NewRecord_KeyRef_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Init();
        RR.Field(2).Value := 9;
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('nnew_krf_v0_aserr_value');
        Observer.Observe('nnew_krf_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nnew_krf_v0_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nnew_krf_v0_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; a new record that is not stored (Id 9); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_ByN_NewRecord_KeyRef_31_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Init();
        RR.Field(2).Value := 9;
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nnew_krf_v31_tryfn_assign', Ok);
        Observer.Observe('nnew_krf_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nnew_krf_v31_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nnew_krf_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; a new record that is not stored (Id 9); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_ByN_NewRecord_KeyRef_31_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Init();
        RR.Field(2).Value := 9;
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nnew_krf_v31_tryfn_value', Ok);
        Observer.Observe('nnew_krf_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nnew_krf_v31_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nnew_krf_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; a new record that is not stored (Id 9); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_NewRecord_KeyRef_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Init();
        RR.Field(2).Value := 9;
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('nnew_krf_v31_aserr_assign');
        Observer.Observe('nnew_krf_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nnew_krf_v31_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nnew_krf_v31_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // State: ByN current, the key on N; a filter on Id and RR.FindFirst(). Reads it, no write.
    [Test]
    procedure State_ByN_FindFirst()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        InsertStoredKeyRows();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        ObserveState(Observer, RR, 'nfindfirst');
        Observer.Finish();
    end;

    // ByN current, the key on N; a filter on Id and RR.FindFirst(); FR := RR.Field(1); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_ByN_FindFirst_Field_0_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nfindfirst_fld_v0_tryfn_assign', Ok);
        Observer.Observe('nfindfirst_fld_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindfirst_fld_v0_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindfirst_fld_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; a filter on Id and RR.FindFirst(); FR := RR.Field(1); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_ByN_FindFirst_Field_0_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nfindfirst_fld_v0_tryfn_value', Ok);
        Observer.Observe('nfindfirst_fld_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindfirst_fld_v0_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindfirst_fld_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; a filter on Id and RR.FindFirst(); FR := RR.Field(1); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_FindFirst_Field_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('nfindfirst_fld_v0_aserr_assign');
        Observer.Observe('nfindfirst_fld_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindfirst_fld_v0_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindfirst_fld_v0_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; a filter on Id and RR.FindFirst(); FR := RR.Field(1); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_FindFirst_Field_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('nfindfirst_fld_v0_aserr_value');
        Observer.Observe('nfindfirst_fld_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindfirst_fld_v0_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindfirst_fld_v0_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; a filter on Id and RR.FindFirst(); FR := RR.Field(1); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_ByN_FindFirst_Field_1_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nfindfirst_fld_v1_tryfn_assign', Ok);
        Observer.Observe('nfindfirst_fld_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindfirst_fld_v1_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindfirst_fld_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; a filter on Id and RR.FindFirst(); FR := RR.Field(1); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_ByN_FindFirst_Field_1_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nfindfirst_fld_v1_tryfn_value', Ok);
        Observer.Observe('nfindfirst_fld_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindfirst_fld_v1_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindfirst_fld_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; a filter on Id and RR.FindFirst(); FR := RR.Field(1); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_FindFirst_Field_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('nfindfirst_fld_v1_aserr_assign');
        Observer.Observe('nfindfirst_fld_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindfirst_fld_v1_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindfirst_fld_v1_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; a filter on Id and RR.FindFirst(); FR := RR.Field(1); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_FindFirst_Field_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('nfindfirst_fld_v1_aserr_value');
        Observer.Observe('nfindfirst_fld_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindfirst_fld_v1_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindfirst_fld_v1_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; a filter on Id and RR.FindFirst(); FR := RR.Field(1); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_ByN_FindFirst_Field_31_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nfindfirst_fld_v31_tryfn_assign', Ok);
        Observer.Observe('nfindfirst_fld_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindfirst_fld_v31_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindfirst_fld_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; a filter on Id and RR.FindFirst(); FR := RR.Field(1); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_ByN_FindFirst_Field_31_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nfindfirst_fld_v31_tryfn_value', Ok);
        Observer.Observe('nfindfirst_fld_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindfirst_fld_v31_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindfirst_fld_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; a filter on Id and RR.FindFirst(); FR := RR.Field(1); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_FindFirst_Field_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('nfindfirst_fld_v31_aserr_assign');
        Observer.Observe('nfindfirst_fld_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindfirst_fld_v31_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindfirst_fld_v31_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; a filter on Id and RR.FindFirst(); FR := RR.Field(1); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_FindFirst_Field_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('nfindfirst_fld_v31_aserr_value');
        Observer.Observe('nfindfirst_fld_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindfirst_fld_v31_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindfirst_fld_v31_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; a filter on Id and RR.FindFirst(); FR := RR.KeyIndex(1).FieldIndex(1); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_ByN_FindFirst_KeyIndex_0_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.KeyIndex(1).FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nfindfirst_kix_v0_tryfn_assign', Ok);
        Observer.Observe('nfindfirst_kix_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindfirst_kix_v0_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindfirst_kix_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; a filter on Id and RR.FindFirst(); FR := RR.KeyIndex(1).FieldIndex(1); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_ByN_FindFirst_KeyIndex_1_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.KeyIndex(1).FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nfindfirst_kix_v1_tryfn_assign', Ok);
        Observer.Observe('nfindfirst_kix_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindfirst_kix_v1_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindfirst_kix_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; a filter on Id and RR.FindFirst(); FR := RR.KeyIndex(1).FieldIndex(1); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_ByN_FindFirst_KeyIndex_1_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.KeyIndex(1).FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nfindfirst_kix_v1_tryfn_value', Ok);
        Observer.Observe('nfindfirst_kix_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindfirst_kix_v1_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindfirst_kix_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; a filter on Id and RR.FindFirst(); FR := RR.KeyIndex(1).FieldIndex(1); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_FindFirst_KeyIndex_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.KeyIndex(1).FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('nfindfirst_kix_v1_aserr_assign');
        Observer.Observe('nfindfirst_kix_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindfirst_kix_v1_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindfirst_kix_v1_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; a filter on Id and RR.FindFirst(); FR := RR.KeyIndex(1).FieldIndex(1); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_FindFirst_KeyIndex_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.KeyIndex(1).FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('nfindfirst_kix_v1_aserr_value');
        Observer.Observe('nfindfirst_kix_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindfirst_kix_v1_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindfirst_kix_v1_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; a filter on Id and RR.FindFirst(); FR := RR.KeyIndex(1).FieldIndex(1); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_FindFirst_KeyIndex_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.KeyIndex(1).FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('nfindfirst_kix_v31_aserr_value');
        Observer.Observe('nfindfirst_kix_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindfirst_kix_v31_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindfirst_kix_v31_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; a filter on Id and RR.FindFirst(); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_ByN_FindFirst_KeyRef_0_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nfindfirst_krf_v0_tryfn_value', Ok);
        Observer.Observe('nfindfirst_krf_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindfirst_krf_v0_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindfirst_krf_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; a filter on Id and RR.FindFirst(); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_FindFirst_KeyRef_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('nfindfirst_krf_v0_aserr_assign');
        Observer.Observe('nfindfirst_krf_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindfirst_krf_v0_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindfirst_krf_v0_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; a filter on Id and RR.FindFirst(); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_FindFirst_KeyRef_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('nfindfirst_krf_v0_aserr_value');
        Observer.Observe('nfindfirst_krf_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindfirst_krf_v0_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindfirst_krf_v0_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; a filter on Id and RR.FindFirst(); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_ByN_FindFirst_KeyRef_31_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nfindfirst_krf_v31_tryfn_assign', Ok);
        Observer.Observe('nfindfirst_krf_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindfirst_krf_v31_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindfirst_krf_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; a filter on Id and RR.FindFirst(); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_ByN_FindFirst_KeyRef_31_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nfindfirst_krf_v31_tryfn_value', Ok);
        Observer.Observe('nfindfirst_krf_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindfirst_krf_v31_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindfirst_krf_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; a filter on Id and RR.FindFirst(); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_FindFirst_KeyRef_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('nfindfirst_krf_v31_aserr_assign');
        Observer.Observe('nfindfirst_krf_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindfirst_krf_v31_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindfirst_krf_v31_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // State: ByN current, the key on N; Row.Get and RR.GetTable(Row). Reads it, no write.
    [Test]
    procedure State_ByN_Get()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY Stored Key Row";
        RR: RecordRef;
    begin
        Initialize();
        InsertStoredKeyRows();
        Row.SetCurrentKey(N);
        Row.Get(20260216D);
        RR.GetTable(Row);
        ObserveState(Observer, RR, 'nget');
        Observer.Finish();
    end;

    // ByN current, the key on N; Row.Get and RR.GetTable(Row); FR := RR.Field(1); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_ByN_Get_Field_0_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY Stored Key Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 0;
        ClearLastError();
        Row.SetCurrentKey(N);
        Row.Get(20260216D);
        RR.GetTable(Row);
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nget_fld_v0_tryfn_assign', Ok);
        Observer.Observe('nget_fld_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nget_fld_v0_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nget_fld_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; Row.Get and RR.GetTable(Row); FR := RR.Field(1); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_ByN_Get_Field_0_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY Stored Key Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 0;
        ClearLastError();
        Row.SetCurrentKey(N);
        Row.Get(20260216D);
        RR.GetTable(Row);
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nget_fld_v0_tryfn_value', Ok);
        Observer.Observe('nget_fld_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nget_fld_v0_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nget_fld_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; Row.Get and RR.GetTable(Row); FR := RR.Field(1); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_Get_Field_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY Stored Key Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 0;
        ClearLastError();
        Row.SetCurrentKey(N);
        Row.Get(20260216D);
        RR.GetTable(Row);
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('nget_fld_v0_aserr_assign');
        Observer.Observe('nget_fld_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nget_fld_v0_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nget_fld_v0_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; Row.Get and RR.GetTable(Row); FR := RR.Field(1); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_Get_Field_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY Stored Key Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 0;
        ClearLastError();
        Row.SetCurrentKey(N);
        Row.Get(20260216D);
        RR.GetTable(Row);
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('nget_fld_v0_aserr_value');
        Observer.Observe('nget_fld_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nget_fld_v0_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nget_fld_v0_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; Row.Get and RR.GetTable(Row); FR := RR.Field(1); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_ByN_Get_Field_1_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY Stored Key Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 1;
        ClearLastError();
        Row.SetCurrentKey(N);
        Row.Get(20260216D);
        RR.GetTable(Row);
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nget_fld_v1_tryfn_assign', Ok);
        Observer.Observe('nget_fld_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nget_fld_v1_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nget_fld_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; Row.Get and RR.GetTable(Row); FR := RR.Field(1); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_ByN_Get_Field_1_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY Stored Key Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 1;
        ClearLastError();
        Row.SetCurrentKey(N);
        Row.Get(20260216D);
        RR.GetTable(Row);
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nget_fld_v1_tryfn_value', Ok);
        Observer.Observe('nget_fld_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nget_fld_v1_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nget_fld_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; Row.Get and RR.GetTable(Row); FR := RR.Field(1); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_Get_Field_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY Stored Key Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 1;
        ClearLastError();
        Row.SetCurrentKey(N);
        Row.Get(20260216D);
        RR.GetTable(Row);
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('nget_fld_v1_aserr_assign');
        Observer.Observe('nget_fld_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nget_fld_v1_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nget_fld_v1_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; Row.Get and RR.GetTable(Row); FR := RR.Field(1); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_Get_Field_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY Stored Key Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 1;
        ClearLastError();
        Row.SetCurrentKey(N);
        Row.Get(20260216D);
        RR.GetTable(Row);
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('nget_fld_v1_aserr_value');
        Observer.Observe('nget_fld_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nget_fld_v1_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nget_fld_v1_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; Row.Get and RR.GetTable(Row); FR := RR.Field(1); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_ByN_Get_Field_31_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY Stored Key Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 31;
        ClearLastError();
        Row.SetCurrentKey(N);
        Row.Get(20260216D);
        RR.GetTable(Row);
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nget_fld_v31_tryfn_assign', Ok);
        Observer.Observe('nget_fld_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nget_fld_v31_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nget_fld_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; Row.Get and RR.GetTable(Row); FR := RR.Field(1); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_ByN_Get_Field_31_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY Stored Key Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 31;
        ClearLastError();
        Row.SetCurrentKey(N);
        Row.Get(20260216D);
        RR.GetTable(Row);
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nget_fld_v31_tryfn_value', Ok);
        Observer.Observe('nget_fld_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nget_fld_v31_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nget_fld_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; Row.Get and RR.GetTable(Row); FR := RR.Field(1); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_Get_Field_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY Stored Key Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 31;
        ClearLastError();
        Row.SetCurrentKey(N);
        Row.Get(20260216D);
        RR.GetTable(Row);
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('nget_fld_v31_aserr_assign');
        Observer.Observe('nget_fld_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nget_fld_v31_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nget_fld_v31_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; Row.Get and RR.GetTable(Row); FR := RR.Field(1); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_Get_Field_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY Stored Key Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 31;
        ClearLastError();
        Row.SetCurrentKey(N);
        Row.Get(20260216D);
        RR.GetTable(Row);
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('nget_fld_v31_aserr_value');
        Observer.Observe('nget_fld_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nget_fld_v31_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nget_fld_v31_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; Row.Get and RR.GetTable(Row); FR := RR.KeyIndex(1).FieldIndex(1); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_ByN_Get_KeyIndex_0_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY Stored Key Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 0;
        ClearLastError();
        Row.SetCurrentKey(N);
        Row.Get(20260216D);
        RR.GetTable(Row);
        FR := RR.KeyIndex(1).FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nget_kix_v0_tryfn_assign', Ok);
        Observer.Observe('nget_kix_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nget_kix_v0_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nget_kix_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; Row.Get and RR.GetTable(Row); FR := RR.KeyIndex(1).FieldIndex(1); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_ByN_Get_KeyIndex_1_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY Stored Key Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 1;
        ClearLastError();
        Row.SetCurrentKey(N);
        Row.Get(20260216D);
        RR.GetTable(Row);
        FR := RR.KeyIndex(1).FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nget_kix_v1_tryfn_assign', Ok);
        Observer.Observe('nget_kix_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nget_kix_v1_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nget_kix_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; Row.Get and RR.GetTable(Row); FR := RR.KeyIndex(1).FieldIndex(1); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_ByN_Get_KeyIndex_1_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY Stored Key Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 1;
        ClearLastError();
        Row.SetCurrentKey(N);
        Row.Get(20260216D);
        RR.GetTable(Row);
        FR := RR.KeyIndex(1).FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nget_kix_v1_tryfn_value', Ok);
        Observer.Observe('nget_kix_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nget_kix_v1_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nget_kix_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; Row.Get and RR.GetTable(Row); FR := RR.KeyIndex(1).FieldIndex(1); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_Get_KeyIndex_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY Stored Key Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 1;
        ClearLastError();
        Row.SetCurrentKey(N);
        Row.Get(20260216D);
        RR.GetTable(Row);
        FR := RR.KeyIndex(1).FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('nget_kix_v1_aserr_assign');
        Observer.Observe('nget_kix_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nget_kix_v1_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nget_kix_v1_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; Row.Get and RR.GetTable(Row); FR := RR.KeyIndex(1).FieldIndex(1); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_Get_KeyIndex_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY Stored Key Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 1;
        ClearLastError();
        Row.SetCurrentKey(N);
        Row.Get(20260216D);
        RR.GetTable(Row);
        FR := RR.KeyIndex(1).FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('nget_kix_v1_aserr_value');
        Observer.Observe('nget_kix_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nget_kix_v1_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nget_kix_v1_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; Row.Get and RR.GetTable(Row); FR := RR.KeyIndex(1).FieldIndex(1); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_Get_KeyIndex_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY Stored Key Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 31;
        ClearLastError();
        Row.SetCurrentKey(N);
        Row.Get(20260216D);
        RR.GetTable(Row);
        FR := RR.KeyIndex(1).FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('nget_kix_v31_aserr_value');
        Observer.Observe('nget_kix_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nget_kix_v31_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nget_kix_v31_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; Row.Get and RR.GetTable(Row); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_ByN_Get_KeyRef_0_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY Stored Key Row";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 0;
        ClearLastError();
        Row.SetCurrentKey(N);
        Row.Get(20260216D);
        RR.GetTable(Row);
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nget_krf_v0_tryfn_value', Ok);
        Observer.Observe('nget_krf_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nget_krf_v0_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nget_krf_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; Row.Get and RR.GetTable(Row); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_Get_KeyRef_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY Stored Key Row";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 0;
        ClearLastError();
        Row.SetCurrentKey(N);
        Row.Get(20260216D);
        RR.GetTable(Row);
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('nget_krf_v0_aserr_assign');
        Observer.Observe('nget_krf_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nget_krf_v0_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nget_krf_v0_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; Row.Get and RR.GetTable(Row); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_Get_KeyRef_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY Stored Key Row";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 0;
        ClearLastError();
        Row.SetCurrentKey(N);
        Row.Get(20260216D);
        RR.GetTable(Row);
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('nget_krf_v0_aserr_value');
        Observer.Observe('nget_krf_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nget_krf_v0_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nget_krf_v0_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; Row.Get and RR.GetTable(Row); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_ByN_Get_KeyRef_31_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY Stored Key Row";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 31;
        ClearLastError();
        Row.SetCurrentKey(N);
        Row.Get(20260216D);
        RR.GetTable(Row);
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nget_krf_v31_tryfn_assign', Ok);
        Observer.Observe('nget_krf_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nget_krf_v31_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nget_krf_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; Row.Get and RR.GetTable(Row); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_ByN_Get_KeyRef_31_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY Stored Key Row";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 31;
        ClearLastError();
        Row.SetCurrentKey(N);
        Row.Get(20260216D);
        RR.GetTable(Row);
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nget_krf_v31_tryfn_value', Ok);
        Observer.Observe('nget_krf_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nget_krf_v31_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nget_krf_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; Row.Get and RR.GetTable(Row); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_Get_KeyRef_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY Stored Key Row";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 31;
        ClearLastError();
        Row.SetCurrentKey(N);
        Row.Get(20260216D);
        RR.GetTable(Row);
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('nget_krf_v31_aserr_assign');
        Observer.Observe('nget_krf_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nget_krf_v31_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nget_krf_v31_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // State: ByN current, the key on N; RR.FindSet() and one RR.Next(). Reads it, no write.
    [Test]
    procedure State_ByN_FindSetNext()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        InsertStoredKeyRows();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.FindSet();
        RR.Next();
        ObserveState(Observer, RR, 'nfindnext');
        Observer.Finish();
    end;

    // ByN current, the key on N; RR.FindSet() and one RR.Next(); FR := RR.Field(1); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_ByN_FindSetNext_Field_0_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.FindSet();
        RR.Next();
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nfindnext_fld_v0_tryfn_assign', Ok);
        Observer.Observe('nfindnext_fld_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindnext_fld_v0_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindnext_fld_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; RR.FindSet() and one RR.Next(); FR := RR.Field(1); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_ByN_FindSetNext_Field_0_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.FindSet();
        RR.Next();
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nfindnext_fld_v0_tryfn_value', Ok);
        Observer.Observe('nfindnext_fld_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindnext_fld_v0_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindnext_fld_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; RR.FindSet() and one RR.Next(); FR := RR.Field(1); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_FindSetNext_Field_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.FindSet();
        RR.Next();
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('nfindnext_fld_v0_aserr_assign');
        Observer.Observe('nfindnext_fld_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindnext_fld_v0_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindnext_fld_v0_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; RR.FindSet() and one RR.Next(); FR := RR.Field(1); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_FindSetNext_Field_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.FindSet();
        RR.Next();
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('nfindnext_fld_v0_aserr_value');
        Observer.Observe('nfindnext_fld_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindnext_fld_v0_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindnext_fld_v0_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; RR.FindSet() and one RR.Next(); FR := RR.Field(1); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_ByN_FindSetNext_Field_1_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.FindSet();
        RR.Next();
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nfindnext_fld_v1_tryfn_assign', Ok);
        Observer.Observe('nfindnext_fld_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindnext_fld_v1_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindnext_fld_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; RR.FindSet() and one RR.Next(); FR := RR.Field(1); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_ByN_FindSetNext_Field_1_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.FindSet();
        RR.Next();
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nfindnext_fld_v1_tryfn_value', Ok);
        Observer.Observe('nfindnext_fld_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindnext_fld_v1_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindnext_fld_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; RR.FindSet() and one RR.Next(); FR := RR.Field(1); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_FindSetNext_Field_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.FindSet();
        RR.Next();
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('nfindnext_fld_v1_aserr_assign');
        Observer.Observe('nfindnext_fld_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindnext_fld_v1_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindnext_fld_v1_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; RR.FindSet() and one RR.Next(); FR := RR.Field(1); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_FindSetNext_Field_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.FindSet();
        RR.Next();
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('nfindnext_fld_v1_aserr_value');
        Observer.Observe('nfindnext_fld_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindnext_fld_v1_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindnext_fld_v1_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; RR.FindSet() and one RR.Next(); FR := RR.Field(1); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_ByN_FindSetNext_Field_31_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.FindSet();
        RR.Next();
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nfindnext_fld_v31_tryfn_assign', Ok);
        Observer.Observe('nfindnext_fld_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindnext_fld_v31_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindnext_fld_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; RR.FindSet() and one RR.Next(); FR := RR.Field(1); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_ByN_FindSetNext_Field_31_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.FindSet();
        RR.Next();
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nfindnext_fld_v31_tryfn_value', Ok);
        Observer.Observe('nfindnext_fld_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindnext_fld_v31_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindnext_fld_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; RR.FindSet() and one RR.Next(); FR := RR.Field(1); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_FindSetNext_Field_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.FindSet();
        RR.Next();
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('nfindnext_fld_v31_aserr_assign');
        Observer.Observe('nfindnext_fld_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindnext_fld_v31_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindnext_fld_v31_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; RR.FindSet() and one RR.Next(); FR := RR.Field(1); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_FindSetNext_Field_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.FindSet();
        RR.Next();
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('nfindnext_fld_v31_aserr_value');
        Observer.Observe('nfindnext_fld_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindnext_fld_v31_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindnext_fld_v31_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; RR.FindSet() and one RR.Next(); FR := RR.KeyIndex(1).FieldIndex(1); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_ByN_FindSetNext_KeyIndex_0_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.FindSet();
        RR.Next();
        FR := RR.KeyIndex(1).FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nfindnext_kix_v0_tryfn_assign', Ok);
        Observer.Observe('nfindnext_kix_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindnext_kix_v0_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindnext_kix_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; RR.FindSet() and one RR.Next(); FR := RR.KeyIndex(1).FieldIndex(1); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_ByN_FindSetNext_KeyIndex_1_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.FindSet();
        RR.Next();
        FR := RR.KeyIndex(1).FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nfindnext_kix_v1_tryfn_assign', Ok);
        Observer.Observe('nfindnext_kix_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindnext_kix_v1_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindnext_kix_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; RR.FindSet() and one RR.Next(); FR := RR.KeyIndex(1).FieldIndex(1); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_ByN_FindSetNext_KeyIndex_1_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.FindSet();
        RR.Next();
        FR := RR.KeyIndex(1).FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nfindnext_kix_v1_tryfn_value', Ok);
        Observer.Observe('nfindnext_kix_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindnext_kix_v1_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindnext_kix_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; RR.FindSet() and one RR.Next(); FR := RR.KeyIndex(1).FieldIndex(1); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_FindSetNext_KeyIndex_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.FindSet();
        RR.Next();
        FR := RR.KeyIndex(1).FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('nfindnext_kix_v1_aserr_assign');
        Observer.Observe('nfindnext_kix_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindnext_kix_v1_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindnext_kix_v1_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; RR.FindSet() and one RR.Next(); FR := RR.KeyIndex(1).FieldIndex(1); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_FindSetNext_KeyIndex_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.FindSet();
        RR.Next();
        FR := RR.KeyIndex(1).FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('nfindnext_kix_v1_aserr_value');
        Observer.Observe('nfindnext_kix_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindnext_kix_v1_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindnext_kix_v1_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; RR.FindSet() and one RR.Next(); FR := RR.KeyIndex(1).FieldIndex(1); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_FindSetNext_KeyIndex_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.FindSet();
        RR.Next();
        FR := RR.KeyIndex(1).FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('nfindnext_kix_v31_aserr_value');
        Observer.Observe('nfindnext_kix_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindnext_kix_v31_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindnext_kix_v31_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; RR.FindSet() and one RR.Next(); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_ByN_FindSetNext_KeyRef_0_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.FindSet();
        RR.Next();
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nfindnext_krf_v0_tryfn_value', Ok);
        Observer.Observe('nfindnext_krf_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindnext_krf_v0_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindnext_krf_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; RR.FindSet() and one RR.Next(); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_FindSetNext_KeyRef_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.FindSet();
        RR.Next();
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('nfindnext_krf_v0_aserr_assign');
        Observer.Observe('nfindnext_krf_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindnext_krf_v0_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindnext_krf_v0_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; RR.FindSet() and one RR.Next(); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_FindSetNext_KeyRef_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.FindSet();
        RR.Next();
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('nfindnext_krf_v0_aserr_value');
        Observer.Observe('nfindnext_krf_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindnext_krf_v0_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindnext_krf_v0_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; RR.FindSet() and one RR.Next(); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_ByN_FindSetNext_KeyRef_31_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.FindSet();
        RR.Next();
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nfindnext_krf_v31_tryfn_assign', Ok);
        Observer.Observe('nfindnext_krf_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindnext_krf_v31_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindnext_krf_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; RR.FindSet() and one RR.Next(); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_ByN_FindSetNext_KeyRef_31_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.FindSet();
        RR.Next();
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nfindnext_krf_v31_tryfn_value', Ok);
        Observer.Observe('nfindnext_krf_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindnext_krf_v31_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindnext_krf_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // ByN current, the key on N; RR.FindSet() and one RR.Next(); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_FindSetNext_KeyRef_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.FindSet();
        RR.Next();
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('nfindnext_krf_v31_aserr_assign');
        Observer.Observe('nfindnext_krf_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindnext_krf_v31_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindnext_krf_v31_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // State: the primary key current; a filter on Id and RR.FindFirst(). Reads it, no write.
    [Test]
    procedure State_Control_FindFirst()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        InsertStoredKeyRows();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        ObserveState(Observer, RR, 'cfindfirst');
        Observer.Finish();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); FR := RR.Field(1); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Control_FindFirst_Field_0_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'cfindfirst_fld_v0_tryfn_assign', Ok);
        Observer.Observe('cfindfirst_fld_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('cfindfirst_fld_v0_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('cfindfirst_fld_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); FR := RR.Field(1); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Control_FindFirst_Field_1_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'cfindfirst_fld_v1_tryfn_assign', Ok);
        Observer.Observe('cfindfirst_fld_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('cfindfirst_fld_v1_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('cfindfirst_fld_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); FR := RR.Field(1); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Control_FindFirst_Field_1_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'cfindfirst_fld_v1_tryfn_value', Ok);
        Observer.Observe('cfindfirst_fld_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('cfindfirst_fld_v1_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('cfindfirst_fld_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); FR := RR.Field(1); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Control_FindFirst_Field_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('cfindfirst_fld_v1_aserr_assign');
        Observer.Observe('cfindfirst_fld_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('cfindfirst_fld_v1_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('cfindfirst_fld_v1_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); FR := RR.Field(1); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Control_FindFirst_Field_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('cfindfirst_fld_v1_aserr_value');
        Observer.Observe('cfindfirst_fld_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('cfindfirst_fld_v1_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('cfindfirst_fld_v1_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); FR := RR.Field(1); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Control_FindFirst_Field_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Stored Key Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('cfindfirst_fld_v31_aserr_value');
        Observer.Observe('cfindfirst_fld_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('cfindfirst_fld_v31_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('cfindfirst_fld_v31_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;
}
