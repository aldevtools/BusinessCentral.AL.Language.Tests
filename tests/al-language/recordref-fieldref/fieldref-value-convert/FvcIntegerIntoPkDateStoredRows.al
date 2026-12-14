// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-value-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 79225 "LT FKY Stored Row" and 79226 "LT FKY Stored Key Row"; test codeunit 79225
// local object: the keys of the tables are what the tests measure.
// Probe (AL Runner issue 9264, AL Runner pull request 10784): a typed Integer of 0, 1 or 31 written through a FieldRef into the
//   Date field that is the only field of the primary key, for a new record and a stored row, three ways to read the row, three ways to
//   get the FieldRef and two current keys. Corpus pull requests 2220 and 2259 have this key on a fresh RR.Open of an empty table only.
//   Measured by this pull request's CI run 49399444724 on 27.5, 28.5 and 29.0; the readings are asserted verbatim.
//   Finding: no way to read the row, route to the FieldRef or current key changes the answer. Every TryFunction returns false (No) and
//   the field keeps its value: the date of the row the test stands on, blank ('') for a new record. _id shows that FindFirst and Get
//   stand on Id 2, and that FindSet and Next stand on Id 2 (2026-02-16) for Primary and on Id 1 (2026-01-15) for ByN:
//     BC 28.5 and 29.0: 'The format of the Date '<n>' does not match your device's date settings.\\Make sure that the day, month,
//       and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the
//       format 'yyyy-mm-dd'.' (Evaluate:Conversion), <n> the value written
//     BC 27.5 (#else): 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.' (Conversion)
//   Only the text and code lines are version-guarded; 28.5 and 29.0 agree on every reading.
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
//   Initialize() commits the empty tables. The rows are inserted after that and not committed, so BC rolls them back under the lone
//   asserterror.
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
//   _count is 1 under the filter and 3 without it in the TryFunction frame, and 0 in the AssertError frame (the rows are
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

    // Every test's first line: the tables start empty. The Commit keeps them empty when asserterror rolls back: BC commits the rows of a
    // test that passes, so without it _count after asserterror would read the rows of the test before.
    local procedure Initialize()
    var
        StoredRow: Record "LT FKY Stored Row";
        StoredKeyRow: Record "LT FKY Stored Key Row";
    begin
        StoredRow.DeleteAll();
        StoredKeyRow.DeleteAll();
        Commit();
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
        Observer.Expect('stored_keycount', '2');
        Observer.Expect('stored_key1', 'D2 active=Yes');
        Observer.Expect('stored_key2', '$systemId active=Yes');
        Observer.Verify();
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
        Observer.Expect('storedkey_keycount', '3');
        Observer.Expect('storedkey_key1', 'D2 active=Yes');
        Observer.Expect('storedkey_key2', 'N active=Yes');
        Observer.Expect('storedkey_key3', '$systemId active=Yes');
        Observer.Verify();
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
        Observer.Expect('pnew_keyindex', '1');
        Observer.Expect('pnew_key', 'D2');
        Observer.Expect('pnew_filters', '');
        Observer.Expect('pnew_f1', '');
        Observer.Expect('pnew_f2', '9');
        Observer.Expect('pnew_f3', '0');
        Observer.Expect('pnew_count', '3');
        Observer.Verify();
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
        Observer.Expect('pnew_fld_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pnew_fld_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pnew_fld_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pnew_fld_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pnew_fld_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pnew_fld_v0_tryfn_assign_after', '');
        Observer.Expect('pnew_fld_v0_tryfn_assign_id', '9');
        Observer.Expect('pnew_fld_v0_tryfn_assign_count', '3');
        Observer.Verify();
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
        Observer.Expect('pnew_fld_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('pnew_fld_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pnew_fld_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pnew_fld_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pnew_fld_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('pnew_fld_v0_tryfn_value_after', '');
        Observer.Expect('pnew_fld_v0_tryfn_value_id', '9');
        Observer.Expect('pnew_fld_v0_tryfn_value_count', '3');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('pnew_fld_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pnew_fld_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pnew_fld_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pnew_fld_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('pnew_fld_v0_aserr_assign_after', '');
        Observer.Expect('pnew_fld_v0_aserr_assign_id', '9');
        Observer.Expect('pnew_fld_v0_aserr_assign_count', '0');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('pnew_fld_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pnew_fld_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pnew_fld_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pnew_fld_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pnew_fld_v0_aserr_value_after', '');
        Observer.Expect('pnew_fld_v0_aserr_value_id', '9');
        Observer.Expect('pnew_fld_v0_aserr_value_count', '0');
        Observer.Verify();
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
        Observer.Expect('pnew_fld_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pnew_fld_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pnew_fld_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pnew_fld_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pnew_fld_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pnew_fld_v1_tryfn_assign_after', '');
        Observer.Expect('pnew_fld_v1_tryfn_assign_id', '9');
        Observer.Expect('pnew_fld_v1_tryfn_assign_count', '3');
        Observer.Verify();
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
        Observer.Expect('pnew_fld_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('pnew_fld_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pnew_fld_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pnew_fld_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pnew_fld_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('pnew_fld_v1_tryfn_value_after', '');
        Observer.Expect('pnew_fld_v1_tryfn_value_id', '9');
        Observer.Expect('pnew_fld_v1_tryfn_value_count', '3');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('pnew_fld_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pnew_fld_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pnew_fld_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pnew_fld_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('pnew_fld_v1_aserr_assign_after', '');
        Observer.Expect('pnew_fld_v1_aserr_assign_id', '9');
        Observer.Expect('pnew_fld_v1_aserr_assign_count', '0');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('pnew_fld_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pnew_fld_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pnew_fld_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pnew_fld_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pnew_fld_v1_aserr_value_after', '');
        Observer.Expect('pnew_fld_v1_aserr_value_id', '9');
        Observer.Expect('pnew_fld_v1_aserr_value_count', '0');
        Observer.Verify();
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
        Observer.Expect('pnew_fld_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pnew_fld_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pnew_fld_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pnew_fld_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pnew_fld_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pnew_fld_v31_tryfn_assign_after', '');
        Observer.Expect('pnew_fld_v31_tryfn_assign_id', '9');
        Observer.Expect('pnew_fld_v31_tryfn_assign_count', '3');
        Observer.Verify();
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
        Observer.Expect('pnew_fld_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('pnew_fld_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pnew_fld_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pnew_fld_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pnew_fld_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('pnew_fld_v31_tryfn_value_after', '');
        Observer.Expect('pnew_fld_v31_tryfn_value_id', '9');
        Observer.Expect('pnew_fld_v31_tryfn_value_count', '3');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('pnew_fld_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pnew_fld_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pnew_fld_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pnew_fld_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('pnew_fld_v31_aserr_assign_after', '');
        Observer.Expect('pnew_fld_v31_aserr_assign_id', '9');
        Observer.Expect('pnew_fld_v31_aserr_assign_count', '0');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('pnew_fld_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pnew_fld_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pnew_fld_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pnew_fld_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pnew_fld_v31_aserr_value_after', '');
        Observer.Expect('pnew_fld_v31_aserr_value_id', '9');
        Observer.Expect('pnew_fld_v31_aserr_value_count', '0');
        Observer.Verify();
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
        Observer.Expect('pnew_kix_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pnew_kix_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pnew_kix_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pnew_kix_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pnew_kix_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pnew_kix_v0_tryfn_assign_after', '');
        Observer.Expect('pnew_kix_v0_tryfn_assign_id', '9');
        Observer.Expect('pnew_kix_v0_tryfn_assign_count', '3');
        Observer.Verify();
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
        Observer.Expect('pnew_kix_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pnew_kix_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pnew_kix_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pnew_kix_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pnew_kix_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pnew_kix_v1_tryfn_assign_after', '');
        Observer.Expect('pnew_kix_v1_tryfn_assign_id', '9');
        Observer.Expect('pnew_kix_v1_tryfn_assign_count', '3');
        Observer.Verify();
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
        Observer.Expect('pnew_kix_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('pnew_kix_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pnew_kix_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pnew_kix_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pnew_kix_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('pnew_kix_v1_tryfn_value_after', '');
        Observer.Expect('pnew_kix_v1_tryfn_value_id', '9');
        Observer.Expect('pnew_kix_v1_tryfn_value_count', '3');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('pnew_kix_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pnew_kix_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pnew_kix_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pnew_kix_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('pnew_kix_v1_aserr_assign_after', '');
        Observer.Expect('pnew_kix_v1_aserr_assign_id', '9');
        Observer.Expect('pnew_kix_v1_aserr_assign_count', '0');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('pnew_kix_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pnew_kix_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pnew_kix_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pnew_kix_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pnew_kix_v1_aserr_value_after', '');
        Observer.Expect('pnew_kix_v1_aserr_value_id', '9');
        Observer.Expect('pnew_kix_v1_aserr_value_count', '0');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('pnew_kix_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pnew_kix_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pnew_kix_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pnew_kix_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pnew_kix_v31_aserr_value_after', '');
        Observer.Expect('pnew_kix_v31_aserr_value_id', '9');
        Observer.Expect('pnew_kix_v31_aserr_value_count', '0');
        Observer.Verify();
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
        Observer.Expect('pnew_krf_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('pnew_krf_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pnew_krf_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pnew_krf_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pnew_krf_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('pnew_krf_v0_tryfn_value_after', '');
        Observer.Expect('pnew_krf_v0_tryfn_value_id', '9');
        Observer.Expect('pnew_krf_v0_tryfn_value_count', '3');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('pnew_krf_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pnew_krf_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pnew_krf_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pnew_krf_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('pnew_krf_v0_aserr_assign_after', '');
        Observer.Expect('pnew_krf_v0_aserr_assign_id', '9');
        Observer.Expect('pnew_krf_v0_aserr_assign_count', '0');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('pnew_krf_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pnew_krf_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pnew_krf_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pnew_krf_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pnew_krf_v0_aserr_value_after', '');
        Observer.Expect('pnew_krf_v0_aserr_value_id', '9');
        Observer.Expect('pnew_krf_v0_aserr_value_count', '0');
        Observer.Verify();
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
        Observer.Expect('pnew_krf_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pnew_krf_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pnew_krf_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pnew_krf_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pnew_krf_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pnew_krf_v31_tryfn_assign_after', '');
        Observer.Expect('pnew_krf_v31_tryfn_assign_id', '9');
        Observer.Expect('pnew_krf_v31_tryfn_assign_count', '3');
        Observer.Verify();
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
        Observer.Expect('pnew_krf_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('pnew_krf_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pnew_krf_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pnew_krf_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pnew_krf_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('pnew_krf_v31_tryfn_value_after', '');
        Observer.Expect('pnew_krf_v31_tryfn_value_id', '9');
        Observer.Expect('pnew_krf_v31_tryfn_value_count', '3');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('pnew_krf_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pnew_krf_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pnew_krf_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pnew_krf_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('pnew_krf_v31_aserr_assign_after', '');
        Observer.Expect('pnew_krf_v31_aserr_assign_id', '9');
        Observer.Expect('pnew_krf_v31_aserr_assign_count', '0');
        Observer.Verify();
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
        Observer.Expect('pfindfirst_keyindex', '1');
        Observer.Expect('pfindfirst_key', 'D2');
        Observer.Expect('pfindfirst_filters', 'Id: 2');
        Observer.Expect('pfindfirst_f1', '2026-02-16');
        Observer.Expect('pfindfirst_f2', '2');
        Observer.Expect('pfindfirst_f3', '30');
        Observer.Expect('pfindfirst_count', '1');
        Observer.Verify();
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
        Observer.Expect('pfindfirst_fld_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pfindfirst_fld_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindfirst_fld_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pfindfirst_fld_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindfirst_fld_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pfindfirst_fld_v0_tryfn_assign_after', '2026-02-16');
        Observer.Expect('pfindfirst_fld_v0_tryfn_assign_id', '2');
        Observer.Expect('pfindfirst_fld_v0_tryfn_assign_count', '1');
        Observer.Verify();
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
        Observer.Expect('pfindfirst_fld_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('pfindfirst_fld_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindfirst_fld_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pfindfirst_fld_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindfirst_fld_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('pfindfirst_fld_v0_tryfn_value_after', '2026-02-16');
        Observer.Expect('pfindfirst_fld_v0_tryfn_value_id', '2');
        Observer.Expect('pfindfirst_fld_v0_tryfn_value_count', '1');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('pfindfirst_fld_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindfirst_fld_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pfindfirst_fld_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindfirst_fld_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('pfindfirst_fld_v0_aserr_assign_after', '2026-02-16');
        Observer.Expect('pfindfirst_fld_v0_aserr_assign_id', '2');
        Observer.Expect('pfindfirst_fld_v0_aserr_assign_count', '0');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('pfindfirst_fld_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindfirst_fld_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pfindfirst_fld_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindfirst_fld_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pfindfirst_fld_v0_aserr_value_after', '2026-02-16');
        Observer.Expect('pfindfirst_fld_v0_aserr_value_id', '2');
        Observer.Expect('pfindfirst_fld_v0_aserr_value_count', '0');
        Observer.Verify();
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
        Observer.Expect('pfindfirst_fld_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pfindfirst_fld_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindfirst_fld_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pfindfirst_fld_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindfirst_fld_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pfindfirst_fld_v1_tryfn_assign_after', '2026-02-16');
        Observer.Expect('pfindfirst_fld_v1_tryfn_assign_id', '2');
        Observer.Expect('pfindfirst_fld_v1_tryfn_assign_count', '1');
        Observer.Verify();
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
        Observer.Expect('pfindfirst_fld_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('pfindfirst_fld_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindfirst_fld_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pfindfirst_fld_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindfirst_fld_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('pfindfirst_fld_v1_tryfn_value_after', '2026-02-16');
        Observer.Expect('pfindfirst_fld_v1_tryfn_value_id', '2');
        Observer.Expect('pfindfirst_fld_v1_tryfn_value_count', '1');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('pfindfirst_fld_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindfirst_fld_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pfindfirst_fld_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindfirst_fld_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('pfindfirst_fld_v1_aserr_assign_after', '2026-02-16');
        Observer.Expect('pfindfirst_fld_v1_aserr_assign_id', '2');
        Observer.Expect('pfindfirst_fld_v1_aserr_assign_count', '0');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('pfindfirst_fld_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindfirst_fld_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pfindfirst_fld_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindfirst_fld_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pfindfirst_fld_v1_aserr_value_after', '2026-02-16');
        Observer.Expect('pfindfirst_fld_v1_aserr_value_id', '2');
        Observer.Expect('pfindfirst_fld_v1_aserr_value_count', '0');
        Observer.Verify();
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
        Observer.Expect('pfindfirst_fld_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pfindfirst_fld_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindfirst_fld_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pfindfirst_fld_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindfirst_fld_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pfindfirst_fld_v31_tryfn_assign_after', '2026-02-16');
        Observer.Expect('pfindfirst_fld_v31_tryfn_assign_id', '2');
        Observer.Expect('pfindfirst_fld_v31_tryfn_assign_count', '1');
        Observer.Verify();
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
        Observer.Expect('pfindfirst_fld_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('pfindfirst_fld_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindfirst_fld_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pfindfirst_fld_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindfirst_fld_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('pfindfirst_fld_v31_tryfn_value_after', '2026-02-16');
        Observer.Expect('pfindfirst_fld_v31_tryfn_value_id', '2');
        Observer.Expect('pfindfirst_fld_v31_tryfn_value_count', '1');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('pfindfirst_fld_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindfirst_fld_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pfindfirst_fld_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindfirst_fld_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('pfindfirst_fld_v31_aserr_assign_after', '2026-02-16');
        Observer.Expect('pfindfirst_fld_v31_aserr_assign_id', '2');
        Observer.Expect('pfindfirst_fld_v31_aserr_assign_count', '0');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('pfindfirst_fld_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindfirst_fld_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pfindfirst_fld_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindfirst_fld_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pfindfirst_fld_v31_aserr_value_after', '2026-02-16');
        Observer.Expect('pfindfirst_fld_v31_aserr_value_id', '2');
        Observer.Expect('pfindfirst_fld_v31_aserr_value_count', '0');
        Observer.Verify();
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
        Observer.Expect('pfindfirst_kix_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pfindfirst_kix_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindfirst_kix_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pfindfirst_kix_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindfirst_kix_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pfindfirst_kix_v0_tryfn_assign_after', '2026-02-16');
        Observer.Expect('pfindfirst_kix_v0_tryfn_assign_id', '2');
        Observer.Expect('pfindfirst_kix_v0_tryfn_assign_count', '1');
        Observer.Verify();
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
        Observer.Expect('pfindfirst_kix_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pfindfirst_kix_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindfirst_kix_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pfindfirst_kix_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindfirst_kix_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pfindfirst_kix_v1_tryfn_assign_after', '2026-02-16');
        Observer.Expect('pfindfirst_kix_v1_tryfn_assign_id', '2');
        Observer.Expect('pfindfirst_kix_v1_tryfn_assign_count', '1');
        Observer.Verify();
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
        Observer.Expect('pfindfirst_kix_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('pfindfirst_kix_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindfirst_kix_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pfindfirst_kix_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindfirst_kix_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('pfindfirst_kix_v1_tryfn_value_after', '2026-02-16');
        Observer.Expect('pfindfirst_kix_v1_tryfn_value_id', '2');
        Observer.Expect('pfindfirst_kix_v1_tryfn_value_count', '1');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('pfindfirst_kix_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindfirst_kix_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pfindfirst_kix_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindfirst_kix_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('pfindfirst_kix_v1_aserr_assign_after', '2026-02-16');
        Observer.Expect('pfindfirst_kix_v1_aserr_assign_id', '2');
        Observer.Expect('pfindfirst_kix_v1_aserr_assign_count', '0');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('pfindfirst_kix_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindfirst_kix_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pfindfirst_kix_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindfirst_kix_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pfindfirst_kix_v1_aserr_value_after', '2026-02-16');
        Observer.Expect('pfindfirst_kix_v1_aserr_value_id', '2');
        Observer.Expect('pfindfirst_kix_v1_aserr_value_count', '0');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('pfindfirst_kix_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindfirst_kix_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pfindfirst_kix_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindfirst_kix_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pfindfirst_kix_v31_aserr_value_after', '2026-02-16');
        Observer.Expect('pfindfirst_kix_v31_aserr_value_id', '2');
        Observer.Expect('pfindfirst_kix_v31_aserr_value_count', '0');
        Observer.Verify();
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
        Observer.Expect('pfindfirst_krf_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('pfindfirst_krf_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindfirst_krf_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pfindfirst_krf_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindfirst_krf_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('pfindfirst_krf_v0_tryfn_value_after', '2026-02-16');
        Observer.Expect('pfindfirst_krf_v0_tryfn_value_id', '2');
        Observer.Expect('pfindfirst_krf_v0_tryfn_value_count', '1');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('pfindfirst_krf_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindfirst_krf_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pfindfirst_krf_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindfirst_krf_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('pfindfirst_krf_v0_aserr_assign_after', '2026-02-16');
        Observer.Expect('pfindfirst_krf_v0_aserr_assign_id', '2');
        Observer.Expect('pfindfirst_krf_v0_aserr_assign_count', '0');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('pfindfirst_krf_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindfirst_krf_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pfindfirst_krf_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindfirst_krf_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pfindfirst_krf_v0_aserr_value_after', '2026-02-16');
        Observer.Expect('pfindfirst_krf_v0_aserr_value_id', '2');
        Observer.Expect('pfindfirst_krf_v0_aserr_value_count', '0');
        Observer.Verify();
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
        Observer.Expect('pfindfirst_krf_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pfindfirst_krf_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindfirst_krf_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pfindfirst_krf_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindfirst_krf_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pfindfirst_krf_v31_tryfn_assign_after', '2026-02-16');
        Observer.Expect('pfindfirst_krf_v31_tryfn_assign_id', '2');
        Observer.Expect('pfindfirst_krf_v31_tryfn_assign_count', '1');
        Observer.Verify();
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
        Observer.Expect('pfindfirst_krf_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('pfindfirst_krf_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindfirst_krf_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pfindfirst_krf_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindfirst_krf_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('pfindfirst_krf_v31_tryfn_value_after', '2026-02-16');
        Observer.Expect('pfindfirst_krf_v31_tryfn_value_id', '2');
        Observer.Expect('pfindfirst_krf_v31_tryfn_value_count', '1');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('pfindfirst_krf_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindfirst_krf_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pfindfirst_krf_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindfirst_krf_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('pfindfirst_krf_v31_aserr_assign_after', '2026-02-16');
        Observer.Expect('pfindfirst_krf_v31_aserr_assign_id', '2');
        Observer.Expect('pfindfirst_krf_v31_aserr_assign_count', '0');
        Observer.Verify();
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
        Observer.Expect('pget_keyindex', '1');
        Observer.Expect('pget_key', 'D2');
        Observer.Expect('pget_filters', '');
        Observer.Expect('pget_f1', '2026-02-16');
        Observer.Expect('pget_f2', '2');
        Observer.Expect('pget_f3', '30');
        Observer.Expect('pget_count', '3');
        Observer.Verify();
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
        Observer.Expect('pget_fld_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pget_fld_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pget_fld_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pget_fld_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pget_fld_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pget_fld_v0_tryfn_assign_after', '2026-02-16');
        Observer.Expect('pget_fld_v0_tryfn_assign_id', '2');
        Observer.Expect('pget_fld_v0_tryfn_assign_count', '3');
        Observer.Verify();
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
        Observer.Expect('pget_fld_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('pget_fld_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pget_fld_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pget_fld_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pget_fld_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('pget_fld_v0_tryfn_value_after', '2026-02-16');
        Observer.Expect('pget_fld_v0_tryfn_value_id', '2');
        Observer.Expect('pget_fld_v0_tryfn_value_count', '3');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('pget_fld_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pget_fld_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pget_fld_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pget_fld_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('pget_fld_v0_aserr_assign_after', '2026-02-16');
        Observer.Expect('pget_fld_v0_aserr_assign_id', '2');
        Observer.Expect('pget_fld_v0_aserr_assign_count', '0');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('pget_fld_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pget_fld_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pget_fld_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pget_fld_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pget_fld_v0_aserr_value_after', '2026-02-16');
        Observer.Expect('pget_fld_v0_aserr_value_id', '2');
        Observer.Expect('pget_fld_v0_aserr_value_count', '0');
        Observer.Verify();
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
        Observer.Expect('pget_fld_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pget_fld_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pget_fld_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pget_fld_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pget_fld_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pget_fld_v1_tryfn_assign_after', '2026-02-16');
        Observer.Expect('pget_fld_v1_tryfn_assign_id', '2');
        Observer.Expect('pget_fld_v1_tryfn_assign_count', '3');
        Observer.Verify();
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
        Observer.Expect('pget_fld_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('pget_fld_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pget_fld_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pget_fld_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pget_fld_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('pget_fld_v1_tryfn_value_after', '2026-02-16');
        Observer.Expect('pget_fld_v1_tryfn_value_id', '2');
        Observer.Expect('pget_fld_v1_tryfn_value_count', '3');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('pget_fld_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pget_fld_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pget_fld_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pget_fld_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('pget_fld_v1_aserr_assign_after', '2026-02-16');
        Observer.Expect('pget_fld_v1_aserr_assign_id', '2');
        Observer.Expect('pget_fld_v1_aserr_assign_count', '0');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('pget_fld_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pget_fld_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pget_fld_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pget_fld_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pget_fld_v1_aserr_value_after', '2026-02-16');
        Observer.Expect('pget_fld_v1_aserr_value_id', '2');
        Observer.Expect('pget_fld_v1_aserr_value_count', '0');
        Observer.Verify();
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
        Observer.Expect('pget_fld_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pget_fld_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pget_fld_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pget_fld_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pget_fld_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pget_fld_v31_tryfn_assign_after', '2026-02-16');
        Observer.Expect('pget_fld_v31_tryfn_assign_id', '2');
        Observer.Expect('pget_fld_v31_tryfn_assign_count', '3');
        Observer.Verify();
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
        Observer.Expect('pget_fld_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('pget_fld_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pget_fld_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pget_fld_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pget_fld_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('pget_fld_v31_tryfn_value_after', '2026-02-16');
        Observer.Expect('pget_fld_v31_tryfn_value_id', '2');
        Observer.Expect('pget_fld_v31_tryfn_value_count', '3');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('pget_fld_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pget_fld_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pget_fld_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pget_fld_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('pget_fld_v31_aserr_assign_after', '2026-02-16');
        Observer.Expect('pget_fld_v31_aserr_assign_id', '2');
        Observer.Expect('pget_fld_v31_aserr_assign_count', '0');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('pget_fld_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pget_fld_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pget_fld_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pget_fld_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pget_fld_v31_aserr_value_after', '2026-02-16');
        Observer.Expect('pget_fld_v31_aserr_value_id', '2');
        Observer.Expect('pget_fld_v31_aserr_value_count', '0');
        Observer.Verify();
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
        Observer.Expect('pget_kix_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pget_kix_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pget_kix_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pget_kix_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pget_kix_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pget_kix_v0_tryfn_assign_after', '2026-02-16');
        Observer.Expect('pget_kix_v0_tryfn_assign_id', '2');
        Observer.Expect('pget_kix_v0_tryfn_assign_count', '3');
        Observer.Verify();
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
        Observer.Expect('pget_kix_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pget_kix_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pget_kix_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pget_kix_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pget_kix_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pget_kix_v1_tryfn_assign_after', '2026-02-16');
        Observer.Expect('pget_kix_v1_tryfn_assign_id', '2');
        Observer.Expect('pget_kix_v1_tryfn_assign_count', '3');
        Observer.Verify();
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
        Observer.Expect('pget_kix_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('pget_kix_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pget_kix_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pget_kix_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pget_kix_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('pget_kix_v1_tryfn_value_after', '2026-02-16');
        Observer.Expect('pget_kix_v1_tryfn_value_id', '2');
        Observer.Expect('pget_kix_v1_tryfn_value_count', '3');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('pget_kix_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pget_kix_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pget_kix_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pget_kix_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('pget_kix_v1_aserr_assign_after', '2026-02-16');
        Observer.Expect('pget_kix_v1_aserr_assign_id', '2');
        Observer.Expect('pget_kix_v1_aserr_assign_count', '0');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('pget_kix_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pget_kix_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pget_kix_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pget_kix_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pget_kix_v1_aserr_value_after', '2026-02-16');
        Observer.Expect('pget_kix_v1_aserr_value_id', '2');
        Observer.Expect('pget_kix_v1_aserr_value_count', '0');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('pget_kix_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pget_kix_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pget_kix_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pget_kix_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pget_kix_v31_aserr_value_after', '2026-02-16');
        Observer.Expect('pget_kix_v31_aserr_value_id', '2');
        Observer.Expect('pget_kix_v31_aserr_value_count', '0');
        Observer.Verify();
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
        Observer.Expect('pget_krf_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('pget_krf_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pget_krf_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pget_krf_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pget_krf_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('pget_krf_v0_tryfn_value_after', '2026-02-16');
        Observer.Expect('pget_krf_v0_tryfn_value_id', '2');
        Observer.Expect('pget_krf_v0_tryfn_value_count', '3');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('pget_krf_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pget_krf_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pget_krf_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pget_krf_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('pget_krf_v0_aserr_assign_after', '2026-02-16');
        Observer.Expect('pget_krf_v0_aserr_assign_id', '2');
        Observer.Expect('pget_krf_v0_aserr_assign_count', '0');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('pget_krf_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pget_krf_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pget_krf_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pget_krf_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pget_krf_v0_aserr_value_after', '2026-02-16');
        Observer.Expect('pget_krf_v0_aserr_value_id', '2');
        Observer.Expect('pget_krf_v0_aserr_value_count', '0');
        Observer.Verify();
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
        Observer.Expect('pget_krf_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pget_krf_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pget_krf_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pget_krf_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pget_krf_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pget_krf_v31_tryfn_assign_after', '2026-02-16');
        Observer.Expect('pget_krf_v31_tryfn_assign_id', '2');
        Observer.Expect('pget_krf_v31_tryfn_assign_count', '3');
        Observer.Verify();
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
        Observer.Expect('pget_krf_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('pget_krf_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pget_krf_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pget_krf_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pget_krf_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('pget_krf_v31_tryfn_value_after', '2026-02-16');
        Observer.Expect('pget_krf_v31_tryfn_value_id', '2');
        Observer.Expect('pget_krf_v31_tryfn_value_count', '3');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('pget_krf_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pget_krf_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pget_krf_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pget_krf_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('pget_krf_v31_aserr_assign_after', '2026-02-16');
        Observer.Expect('pget_krf_v31_aserr_assign_id', '2');
        Observer.Expect('pget_krf_v31_aserr_assign_count', '0');
        Observer.Verify();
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
        Observer.Expect('pfindnext_keyindex', '1');
        Observer.Expect('pfindnext_key', 'D2');
        Observer.Expect('pfindnext_filters', '');
        Observer.Expect('pfindnext_f1', '2026-02-16');
        Observer.Expect('pfindnext_f2', '2');
        Observer.Expect('pfindnext_f3', '30');
        Observer.Expect('pfindnext_count', '3');
        Observer.Verify();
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
        Observer.Expect('pfindnext_fld_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pfindnext_fld_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindnext_fld_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pfindnext_fld_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindnext_fld_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pfindnext_fld_v0_tryfn_assign_after', '2026-02-16');
        Observer.Expect('pfindnext_fld_v0_tryfn_assign_id', '2');
        Observer.Expect('pfindnext_fld_v0_tryfn_assign_count', '3');
        Observer.Verify();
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
        Observer.Expect('pfindnext_fld_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('pfindnext_fld_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindnext_fld_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pfindnext_fld_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindnext_fld_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('pfindnext_fld_v0_tryfn_value_after', '2026-02-16');
        Observer.Expect('pfindnext_fld_v0_tryfn_value_id', '2');
        Observer.Expect('pfindnext_fld_v0_tryfn_value_count', '3');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('pfindnext_fld_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindnext_fld_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pfindnext_fld_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindnext_fld_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('pfindnext_fld_v0_aserr_assign_after', '2026-02-16');
        Observer.Expect('pfindnext_fld_v0_aserr_assign_id', '2');
        Observer.Expect('pfindnext_fld_v0_aserr_assign_count', '0');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('pfindnext_fld_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindnext_fld_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pfindnext_fld_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindnext_fld_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pfindnext_fld_v0_aserr_value_after', '2026-02-16');
        Observer.Expect('pfindnext_fld_v0_aserr_value_id', '2');
        Observer.Expect('pfindnext_fld_v0_aserr_value_count', '0');
        Observer.Verify();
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
        Observer.Expect('pfindnext_fld_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pfindnext_fld_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindnext_fld_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pfindnext_fld_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindnext_fld_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pfindnext_fld_v1_tryfn_assign_after', '2026-02-16');
        Observer.Expect('pfindnext_fld_v1_tryfn_assign_id', '2');
        Observer.Expect('pfindnext_fld_v1_tryfn_assign_count', '3');
        Observer.Verify();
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
        Observer.Expect('pfindnext_fld_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('pfindnext_fld_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindnext_fld_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pfindnext_fld_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindnext_fld_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('pfindnext_fld_v1_tryfn_value_after', '2026-02-16');
        Observer.Expect('pfindnext_fld_v1_tryfn_value_id', '2');
        Observer.Expect('pfindnext_fld_v1_tryfn_value_count', '3');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('pfindnext_fld_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindnext_fld_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pfindnext_fld_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindnext_fld_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('pfindnext_fld_v1_aserr_assign_after', '2026-02-16');
        Observer.Expect('pfindnext_fld_v1_aserr_assign_id', '2');
        Observer.Expect('pfindnext_fld_v1_aserr_assign_count', '0');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('pfindnext_fld_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindnext_fld_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pfindnext_fld_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindnext_fld_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pfindnext_fld_v1_aserr_value_after', '2026-02-16');
        Observer.Expect('pfindnext_fld_v1_aserr_value_id', '2');
        Observer.Expect('pfindnext_fld_v1_aserr_value_count', '0');
        Observer.Verify();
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
        Observer.Expect('pfindnext_fld_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pfindnext_fld_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindnext_fld_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pfindnext_fld_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindnext_fld_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pfindnext_fld_v31_tryfn_assign_after', '2026-02-16');
        Observer.Expect('pfindnext_fld_v31_tryfn_assign_id', '2');
        Observer.Expect('pfindnext_fld_v31_tryfn_assign_count', '3');
        Observer.Verify();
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
        Observer.Expect('pfindnext_fld_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('pfindnext_fld_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindnext_fld_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pfindnext_fld_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindnext_fld_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('pfindnext_fld_v31_tryfn_value_after', '2026-02-16');
        Observer.Expect('pfindnext_fld_v31_tryfn_value_id', '2');
        Observer.Expect('pfindnext_fld_v31_tryfn_value_count', '3');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('pfindnext_fld_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindnext_fld_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pfindnext_fld_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindnext_fld_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('pfindnext_fld_v31_aserr_assign_after', '2026-02-16');
        Observer.Expect('pfindnext_fld_v31_aserr_assign_id', '2');
        Observer.Expect('pfindnext_fld_v31_aserr_assign_count', '0');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('pfindnext_fld_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindnext_fld_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pfindnext_fld_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindnext_fld_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pfindnext_fld_v31_aserr_value_after', '2026-02-16');
        Observer.Expect('pfindnext_fld_v31_aserr_value_id', '2');
        Observer.Expect('pfindnext_fld_v31_aserr_value_count', '0');
        Observer.Verify();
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
        Observer.Expect('pfindnext_kix_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pfindnext_kix_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindnext_kix_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pfindnext_kix_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindnext_kix_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pfindnext_kix_v0_tryfn_assign_after', '2026-02-16');
        Observer.Expect('pfindnext_kix_v0_tryfn_assign_id', '2');
        Observer.Expect('pfindnext_kix_v0_tryfn_assign_count', '3');
        Observer.Verify();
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
        Observer.Expect('pfindnext_kix_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pfindnext_kix_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindnext_kix_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pfindnext_kix_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindnext_kix_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pfindnext_kix_v1_tryfn_assign_after', '2026-02-16');
        Observer.Expect('pfindnext_kix_v1_tryfn_assign_id', '2');
        Observer.Expect('pfindnext_kix_v1_tryfn_assign_count', '3');
        Observer.Verify();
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
        Observer.Expect('pfindnext_kix_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('pfindnext_kix_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindnext_kix_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pfindnext_kix_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindnext_kix_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('pfindnext_kix_v1_tryfn_value_after', '2026-02-16');
        Observer.Expect('pfindnext_kix_v1_tryfn_value_id', '2');
        Observer.Expect('pfindnext_kix_v1_tryfn_value_count', '3');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('pfindnext_kix_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindnext_kix_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pfindnext_kix_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindnext_kix_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('pfindnext_kix_v1_aserr_assign_after', '2026-02-16');
        Observer.Expect('pfindnext_kix_v1_aserr_assign_id', '2');
        Observer.Expect('pfindnext_kix_v1_aserr_assign_count', '0');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('pfindnext_kix_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindnext_kix_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pfindnext_kix_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindnext_kix_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pfindnext_kix_v1_aserr_value_after', '2026-02-16');
        Observer.Expect('pfindnext_kix_v1_aserr_value_id', '2');
        Observer.Expect('pfindnext_kix_v1_aserr_value_count', '0');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('pfindnext_kix_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindnext_kix_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pfindnext_kix_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindnext_kix_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pfindnext_kix_v31_aserr_value_after', '2026-02-16');
        Observer.Expect('pfindnext_kix_v31_aserr_value_id', '2');
        Observer.Expect('pfindnext_kix_v31_aserr_value_count', '0');
        Observer.Verify();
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
        Observer.Expect('pfindnext_krf_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('pfindnext_krf_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindnext_krf_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pfindnext_krf_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindnext_krf_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('pfindnext_krf_v0_tryfn_value_after', '2026-02-16');
        Observer.Expect('pfindnext_krf_v0_tryfn_value_id', '2');
        Observer.Expect('pfindnext_krf_v0_tryfn_value_count', '3');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('pfindnext_krf_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindnext_krf_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pfindnext_krf_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindnext_krf_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('pfindnext_krf_v0_aserr_assign_after', '2026-02-16');
        Observer.Expect('pfindnext_krf_v0_aserr_assign_id', '2');
        Observer.Expect('pfindnext_krf_v0_aserr_assign_count', '0');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('pfindnext_krf_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindnext_krf_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pfindnext_krf_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindnext_krf_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pfindnext_krf_v0_aserr_value_after', '2026-02-16');
        Observer.Expect('pfindnext_krf_v0_aserr_value_id', '2');
        Observer.Expect('pfindnext_krf_v0_aserr_value_count', '0');
        Observer.Verify();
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
        Observer.Expect('pfindnext_krf_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pfindnext_krf_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindnext_krf_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pfindnext_krf_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindnext_krf_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pfindnext_krf_v31_tryfn_assign_after', '2026-02-16');
        Observer.Expect('pfindnext_krf_v31_tryfn_assign_id', '2');
        Observer.Expect('pfindnext_krf_v31_tryfn_assign_count', '3');
        Observer.Verify();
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
        Observer.Expect('pfindnext_krf_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('pfindnext_krf_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindnext_krf_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pfindnext_krf_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindnext_krf_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('pfindnext_krf_v31_tryfn_value_after', '2026-02-16');
        Observer.Expect('pfindnext_krf_v31_tryfn_value_id', '2');
        Observer.Expect('pfindnext_krf_v31_tryfn_value_count', '3');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('pfindnext_krf_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindnext_krf_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('pfindnext_krf_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindnext_krf_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('pfindnext_krf_v31_aserr_assign_after', '2026-02-16');
        Observer.Expect('pfindnext_krf_v31_aserr_assign_id', '2');
        Observer.Expect('pfindnext_krf_v31_aserr_assign_count', '0');
        Observer.Verify();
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
        Observer.Expect('nnew_keyindex', '2');
        Observer.Expect('nnew_key', 'N');
        Observer.Expect('nnew_filters', '');
        Observer.Expect('nnew_f1', '');
        Observer.Expect('nnew_f2', '9');
        Observer.Expect('nnew_f3', '0');
        Observer.Expect('nnew_count', '3');
        Observer.Verify();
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
        Observer.Expect('nnew_fld_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nnew_fld_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nnew_fld_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nnew_fld_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nnew_fld_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nnew_fld_v0_tryfn_assign_after', '');
        Observer.Expect('nnew_fld_v0_tryfn_assign_id', '9');
        Observer.Expect('nnew_fld_v0_tryfn_assign_count', '3');
        Observer.Verify();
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
        Observer.Expect('nnew_fld_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nnew_fld_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nnew_fld_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nnew_fld_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nnew_fld_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nnew_fld_v0_tryfn_value_after', '');
        Observer.Expect('nnew_fld_v0_tryfn_value_id', '9');
        Observer.Expect('nnew_fld_v0_tryfn_value_count', '3');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('nnew_fld_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nnew_fld_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nnew_fld_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nnew_fld_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nnew_fld_v0_aserr_assign_after', '');
        Observer.Expect('nnew_fld_v0_aserr_assign_id', '9');
        Observer.Expect('nnew_fld_v0_aserr_assign_count', '0');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('nnew_fld_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nnew_fld_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nnew_fld_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nnew_fld_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nnew_fld_v0_aserr_value_after', '');
        Observer.Expect('nnew_fld_v0_aserr_value_id', '9');
        Observer.Expect('nnew_fld_v0_aserr_value_count', '0');
        Observer.Verify();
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
        Observer.Expect('nnew_fld_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nnew_fld_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nnew_fld_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nnew_fld_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nnew_fld_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nnew_fld_v1_tryfn_assign_after', '');
        Observer.Expect('nnew_fld_v1_tryfn_assign_id', '9');
        Observer.Expect('nnew_fld_v1_tryfn_assign_count', '3');
        Observer.Verify();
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
        Observer.Expect('nnew_fld_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nnew_fld_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nnew_fld_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nnew_fld_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nnew_fld_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nnew_fld_v1_tryfn_value_after', '');
        Observer.Expect('nnew_fld_v1_tryfn_value_id', '9');
        Observer.Expect('nnew_fld_v1_tryfn_value_count', '3');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('nnew_fld_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nnew_fld_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nnew_fld_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nnew_fld_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nnew_fld_v1_aserr_assign_after', '');
        Observer.Expect('nnew_fld_v1_aserr_assign_id', '9');
        Observer.Expect('nnew_fld_v1_aserr_assign_count', '0');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('nnew_fld_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nnew_fld_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nnew_fld_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nnew_fld_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nnew_fld_v1_aserr_value_after', '');
        Observer.Expect('nnew_fld_v1_aserr_value_id', '9');
        Observer.Expect('nnew_fld_v1_aserr_value_count', '0');
        Observer.Verify();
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
        Observer.Expect('nnew_fld_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nnew_fld_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nnew_fld_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nnew_fld_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nnew_fld_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nnew_fld_v31_tryfn_assign_after', '');
        Observer.Expect('nnew_fld_v31_tryfn_assign_id', '9');
        Observer.Expect('nnew_fld_v31_tryfn_assign_count', '3');
        Observer.Verify();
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
        Observer.Expect('nnew_fld_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nnew_fld_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nnew_fld_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nnew_fld_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nnew_fld_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nnew_fld_v31_tryfn_value_after', '');
        Observer.Expect('nnew_fld_v31_tryfn_value_id', '9');
        Observer.Expect('nnew_fld_v31_tryfn_value_count', '3');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('nnew_fld_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nnew_fld_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nnew_fld_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nnew_fld_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nnew_fld_v31_aserr_assign_after', '');
        Observer.Expect('nnew_fld_v31_aserr_assign_id', '9');
        Observer.Expect('nnew_fld_v31_aserr_assign_count', '0');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('nnew_fld_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nnew_fld_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nnew_fld_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nnew_fld_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nnew_fld_v31_aserr_value_after', '');
        Observer.Expect('nnew_fld_v31_aserr_value_id', '9');
        Observer.Expect('nnew_fld_v31_aserr_value_count', '0');
        Observer.Verify();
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
        Observer.Expect('nnew_kix_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nnew_kix_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nnew_kix_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nnew_kix_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nnew_kix_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nnew_kix_v0_tryfn_assign_after', '');
        Observer.Expect('nnew_kix_v0_tryfn_assign_id', '9');
        Observer.Expect('nnew_kix_v0_tryfn_assign_count', '3');
        Observer.Verify();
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
        Observer.Expect('nnew_kix_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nnew_kix_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nnew_kix_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nnew_kix_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nnew_kix_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nnew_kix_v1_tryfn_assign_after', '');
        Observer.Expect('nnew_kix_v1_tryfn_assign_id', '9');
        Observer.Expect('nnew_kix_v1_tryfn_assign_count', '3');
        Observer.Verify();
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
        Observer.Expect('nnew_kix_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nnew_kix_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nnew_kix_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nnew_kix_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nnew_kix_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nnew_kix_v1_tryfn_value_after', '');
        Observer.Expect('nnew_kix_v1_tryfn_value_id', '9');
        Observer.Expect('nnew_kix_v1_tryfn_value_count', '3');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('nnew_kix_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nnew_kix_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nnew_kix_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nnew_kix_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nnew_kix_v1_aserr_assign_after', '');
        Observer.Expect('nnew_kix_v1_aserr_assign_id', '9');
        Observer.Expect('nnew_kix_v1_aserr_assign_count', '0');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('nnew_kix_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nnew_kix_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nnew_kix_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nnew_kix_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nnew_kix_v1_aserr_value_after', '');
        Observer.Expect('nnew_kix_v1_aserr_value_id', '9');
        Observer.Expect('nnew_kix_v1_aserr_value_count', '0');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('nnew_kix_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nnew_kix_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nnew_kix_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nnew_kix_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nnew_kix_v31_aserr_value_after', '');
        Observer.Expect('nnew_kix_v31_aserr_value_id', '9');
        Observer.Expect('nnew_kix_v31_aserr_value_count', '0');
        Observer.Verify();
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
        Observer.Expect('nnew_krf_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nnew_krf_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nnew_krf_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nnew_krf_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nnew_krf_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nnew_krf_v0_tryfn_value_after', '');
        Observer.Expect('nnew_krf_v0_tryfn_value_id', '9');
        Observer.Expect('nnew_krf_v0_tryfn_value_count', '3');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('nnew_krf_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nnew_krf_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nnew_krf_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nnew_krf_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nnew_krf_v0_aserr_assign_after', '');
        Observer.Expect('nnew_krf_v0_aserr_assign_id', '9');
        Observer.Expect('nnew_krf_v0_aserr_assign_count', '0');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('nnew_krf_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nnew_krf_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nnew_krf_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nnew_krf_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nnew_krf_v0_aserr_value_after', '');
        Observer.Expect('nnew_krf_v0_aserr_value_id', '9');
        Observer.Expect('nnew_krf_v0_aserr_value_count', '0');
        Observer.Verify();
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
        Observer.Expect('nnew_krf_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nnew_krf_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nnew_krf_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nnew_krf_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nnew_krf_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nnew_krf_v31_tryfn_assign_after', '');
        Observer.Expect('nnew_krf_v31_tryfn_assign_id', '9');
        Observer.Expect('nnew_krf_v31_tryfn_assign_count', '3');
        Observer.Verify();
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
        Observer.Expect('nnew_krf_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nnew_krf_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nnew_krf_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nnew_krf_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nnew_krf_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nnew_krf_v31_tryfn_value_after', '');
        Observer.Expect('nnew_krf_v31_tryfn_value_id', '9');
        Observer.Expect('nnew_krf_v31_tryfn_value_count', '3');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('nnew_krf_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nnew_krf_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nnew_krf_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nnew_krf_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nnew_krf_v31_aserr_assign_after', '');
        Observer.Expect('nnew_krf_v31_aserr_assign_id', '9');
        Observer.Expect('nnew_krf_v31_aserr_assign_count', '0');
        Observer.Verify();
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
        Observer.Expect('nfindfirst_keyindex', '2');
        Observer.Expect('nfindfirst_key', 'N');
        Observer.Expect('nfindfirst_filters', 'Id: 2');
        Observer.Expect('nfindfirst_f1', '2026-02-16');
        Observer.Expect('nfindfirst_f2', '2');
        Observer.Expect('nfindfirst_f3', '30');
        Observer.Expect('nfindfirst_count', '1');
        Observer.Verify();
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
        Observer.Expect('nfindfirst_fld_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nfindfirst_fld_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindfirst_fld_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nfindfirst_fld_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindfirst_fld_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nfindfirst_fld_v0_tryfn_assign_after', '2026-02-16');
        Observer.Expect('nfindfirst_fld_v0_tryfn_assign_id', '2');
        Observer.Expect('nfindfirst_fld_v0_tryfn_assign_count', '1');
        Observer.Verify();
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
        Observer.Expect('nfindfirst_fld_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nfindfirst_fld_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindfirst_fld_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nfindfirst_fld_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindfirst_fld_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nfindfirst_fld_v0_tryfn_value_after', '2026-02-16');
        Observer.Expect('nfindfirst_fld_v0_tryfn_value_id', '2');
        Observer.Expect('nfindfirst_fld_v0_tryfn_value_count', '1');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('nfindfirst_fld_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindfirst_fld_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nfindfirst_fld_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindfirst_fld_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nfindfirst_fld_v0_aserr_assign_after', '2026-02-16');
        Observer.Expect('nfindfirst_fld_v0_aserr_assign_id', '2');
        Observer.Expect('nfindfirst_fld_v0_aserr_assign_count', '0');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('nfindfirst_fld_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindfirst_fld_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nfindfirst_fld_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindfirst_fld_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nfindfirst_fld_v0_aserr_value_after', '2026-02-16');
        Observer.Expect('nfindfirst_fld_v0_aserr_value_id', '2');
        Observer.Expect('nfindfirst_fld_v0_aserr_value_count', '0');
        Observer.Verify();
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
        Observer.Expect('nfindfirst_fld_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nfindfirst_fld_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindfirst_fld_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nfindfirst_fld_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindfirst_fld_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nfindfirst_fld_v1_tryfn_assign_after', '2026-02-16');
        Observer.Expect('nfindfirst_fld_v1_tryfn_assign_id', '2');
        Observer.Expect('nfindfirst_fld_v1_tryfn_assign_count', '1');
        Observer.Verify();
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
        Observer.Expect('nfindfirst_fld_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nfindfirst_fld_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindfirst_fld_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nfindfirst_fld_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindfirst_fld_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nfindfirst_fld_v1_tryfn_value_after', '2026-02-16');
        Observer.Expect('nfindfirst_fld_v1_tryfn_value_id', '2');
        Observer.Expect('nfindfirst_fld_v1_tryfn_value_count', '1');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('nfindfirst_fld_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindfirst_fld_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nfindfirst_fld_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindfirst_fld_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nfindfirst_fld_v1_aserr_assign_after', '2026-02-16');
        Observer.Expect('nfindfirst_fld_v1_aserr_assign_id', '2');
        Observer.Expect('nfindfirst_fld_v1_aserr_assign_count', '0');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('nfindfirst_fld_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindfirst_fld_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nfindfirst_fld_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindfirst_fld_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nfindfirst_fld_v1_aserr_value_after', '2026-02-16');
        Observer.Expect('nfindfirst_fld_v1_aserr_value_id', '2');
        Observer.Expect('nfindfirst_fld_v1_aserr_value_count', '0');
        Observer.Verify();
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
        Observer.Expect('nfindfirst_fld_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nfindfirst_fld_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindfirst_fld_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nfindfirst_fld_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindfirst_fld_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nfindfirst_fld_v31_tryfn_assign_after', '2026-02-16');
        Observer.Expect('nfindfirst_fld_v31_tryfn_assign_id', '2');
        Observer.Expect('nfindfirst_fld_v31_tryfn_assign_count', '1');
        Observer.Verify();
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
        Observer.Expect('nfindfirst_fld_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nfindfirst_fld_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindfirst_fld_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nfindfirst_fld_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindfirst_fld_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nfindfirst_fld_v31_tryfn_value_after', '2026-02-16');
        Observer.Expect('nfindfirst_fld_v31_tryfn_value_id', '2');
        Observer.Expect('nfindfirst_fld_v31_tryfn_value_count', '1');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('nfindfirst_fld_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindfirst_fld_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nfindfirst_fld_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindfirst_fld_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nfindfirst_fld_v31_aserr_assign_after', '2026-02-16');
        Observer.Expect('nfindfirst_fld_v31_aserr_assign_id', '2');
        Observer.Expect('nfindfirst_fld_v31_aserr_assign_count', '0');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('nfindfirst_fld_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindfirst_fld_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nfindfirst_fld_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindfirst_fld_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nfindfirst_fld_v31_aserr_value_after', '2026-02-16');
        Observer.Expect('nfindfirst_fld_v31_aserr_value_id', '2');
        Observer.Expect('nfindfirst_fld_v31_aserr_value_count', '0');
        Observer.Verify();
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
        Observer.Expect('nfindfirst_kix_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nfindfirst_kix_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindfirst_kix_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nfindfirst_kix_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindfirst_kix_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nfindfirst_kix_v0_tryfn_assign_after', '2026-02-16');
        Observer.Expect('nfindfirst_kix_v0_tryfn_assign_id', '2');
        Observer.Expect('nfindfirst_kix_v0_tryfn_assign_count', '1');
        Observer.Verify();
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
        Observer.Expect('nfindfirst_kix_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nfindfirst_kix_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindfirst_kix_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nfindfirst_kix_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindfirst_kix_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nfindfirst_kix_v1_tryfn_assign_after', '2026-02-16');
        Observer.Expect('nfindfirst_kix_v1_tryfn_assign_id', '2');
        Observer.Expect('nfindfirst_kix_v1_tryfn_assign_count', '1');
        Observer.Verify();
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
        Observer.Expect('nfindfirst_kix_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nfindfirst_kix_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindfirst_kix_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nfindfirst_kix_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindfirst_kix_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nfindfirst_kix_v1_tryfn_value_after', '2026-02-16');
        Observer.Expect('nfindfirst_kix_v1_tryfn_value_id', '2');
        Observer.Expect('nfindfirst_kix_v1_tryfn_value_count', '1');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('nfindfirst_kix_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindfirst_kix_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nfindfirst_kix_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindfirst_kix_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nfindfirst_kix_v1_aserr_assign_after', '2026-02-16');
        Observer.Expect('nfindfirst_kix_v1_aserr_assign_id', '2');
        Observer.Expect('nfindfirst_kix_v1_aserr_assign_count', '0');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('nfindfirst_kix_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindfirst_kix_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nfindfirst_kix_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindfirst_kix_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nfindfirst_kix_v1_aserr_value_after', '2026-02-16');
        Observer.Expect('nfindfirst_kix_v1_aserr_value_id', '2');
        Observer.Expect('nfindfirst_kix_v1_aserr_value_count', '0');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('nfindfirst_kix_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindfirst_kix_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nfindfirst_kix_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindfirst_kix_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nfindfirst_kix_v31_aserr_value_after', '2026-02-16');
        Observer.Expect('nfindfirst_kix_v31_aserr_value_id', '2');
        Observer.Expect('nfindfirst_kix_v31_aserr_value_count', '0');
        Observer.Verify();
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
        Observer.Expect('nfindfirst_krf_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nfindfirst_krf_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindfirst_krf_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nfindfirst_krf_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindfirst_krf_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nfindfirst_krf_v0_tryfn_value_after', '2026-02-16');
        Observer.Expect('nfindfirst_krf_v0_tryfn_value_id', '2');
        Observer.Expect('nfindfirst_krf_v0_tryfn_value_count', '1');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('nfindfirst_krf_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindfirst_krf_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nfindfirst_krf_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindfirst_krf_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nfindfirst_krf_v0_aserr_assign_after', '2026-02-16');
        Observer.Expect('nfindfirst_krf_v0_aserr_assign_id', '2');
        Observer.Expect('nfindfirst_krf_v0_aserr_assign_count', '0');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('nfindfirst_krf_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindfirst_krf_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nfindfirst_krf_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindfirst_krf_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nfindfirst_krf_v0_aserr_value_after', '2026-02-16');
        Observer.Expect('nfindfirst_krf_v0_aserr_value_id', '2');
        Observer.Expect('nfindfirst_krf_v0_aserr_value_count', '0');
        Observer.Verify();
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
        Observer.Expect('nfindfirst_krf_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nfindfirst_krf_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindfirst_krf_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nfindfirst_krf_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindfirst_krf_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nfindfirst_krf_v31_tryfn_assign_after', '2026-02-16');
        Observer.Expect('nfindfirst_krf_v31_tryfn_assign_id', '2');
        Observer.Expect('nfindfirst_krf_v31_tryfn_assign_count', '1');
        Observer.Verify();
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
        Observer.Expect('nfindfirst_krf_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nfindfirst_krf_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindfirst_krf_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nfindfirst_krf_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindfirst_krf_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nfindfirst_krf_v31_tryfn_value_after', '2026-02-16');
        Observer.Expect('nfindfirst_krf_v31_tryfn_value_id', '2');
        Observer.Expect('nfindfirst_krf_v31_tryfn_value_count', '1');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('nfindfirst_krf_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindfirst_krf_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nfindfirst_krf_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindfirst_krf_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nfindfirst_krf_v31_aserr_assign_after', '2026-02-16');
        Observer.Expect('nfindfirst_krf_v31_aserr_assign_id', '2');
        Observer.Expect('nfindfirst_krf_v31_aserr_assign_count', '0');
        Observer.Verify();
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
        Observer.Expect('nget_keyindex', '2');
        Observer.Expect('nget_key', 'N');
        Observer.Expect('nget_filters', '');
        Observer.Expect('nget_f1', '2026-02-16');
        Observer.Expect('nget_f2', '2');
        Observer.Expect('nget_f3', '30');
        Observer.Expect('nget_count', '3');
        Observer.Verify();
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
        Observer.Expect('nget_fld_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nget_fld_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nget_fld_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nget_fld_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nget_fld_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nget_fld_v0_tryfn_assign_after', '2026-02-16');
        Observer.Expect('nget_fld_v0_tryfn_assign_id', '2');
        Observer.Expect('nget_fld_v0_tryfn_assign_count', '3');
        Observer.Verify();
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
        Observer.Expect('nget_fld_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nget_fld_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nget_fld_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nget_fld_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nget_fld_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nget_fld_v0_tryfn_value_after', '2026-02-16');
        Observer.Expect('nget_fld_v0_tryfn_value_id', '2');
        Observer.Expect('nget_fld_v0_tryfn_value_count', '3');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('nget_fld_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nget_fld_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nget_fld_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nget_fld_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nget_fld_v0_aserr_assign_after', '2026-02-16');
        Observer.Expect('nget_fld_v0_aserr_assign_id', '2');
        Observer.Expect('nget_fld_v0_aserr_assign_count', '0');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('nget_fld_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nget_fld_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nget_fld_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nget_fld_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nget_fld_v0_aserr_value_after', '2026-02-16');
        Observer.Expect('nget_fld_v0_aserr_value_id', '2');
        Observer.Expect('nget_fld_v0_aserr_value_count', '0');
        Observer.Verify();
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
        Observer.Expect('nget_fld_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nget_fld_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nget_fld_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nget_fld_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nget_fld_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nget_fld_v1_tryfn_assign_after', '2026-02-16');
        Observer.Expect('nget_fld_v1_tryfn_assign_id', '2');
        Observer.Expect('nget_fld_v1_tryfn_assign_count', '3');
        Observer.Verify();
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
        Observer.Expect('nget_fld_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nget_fld_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nget_fld_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nget_fld_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nget_fld_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nget_fld_v1_tryfn_value_after', '2026-02-16');
        Observer.Expect('nget_fld_v1_tryfn_value_id', '2');
        Observer.Expect('nget_fld_v1_tryfn_value_count', '3');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('nget_fld_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nget_fld_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nget_fld_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nget_fld_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nget_fld_v1_aserr_assign_after', '2026-02-16');
        Observer.Expect('nget_fld_v1_aserr_assign_id', '2');
        Observer.Expect('nget_fld_v1_aserr_assign_count', '0');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('nget_fld_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nget_fld_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nget_fld_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nget_fld_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nget_fld_v1_aserr_value_after', '2026-02-16');
        Observer.Expect('nget_fld_v1_aserr_value_id', '2');
        Observer.Expect('nget_fld_v1_aserr_value_count', '0');
        Observer.Verify();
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
        Observer.Expect('nget_fld_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nget_fld_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nget_fld_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nget_fld_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nget_fld_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nget_fld_v31_tryfn_assign_after', '2026-02-16');
        Observer.Expect('nget_fld_v31_tryfn_assign_id', '2');
        Observer.Expect('nget_fld_v31_tryfn_assign_count', '3');
        Observer.Verify();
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
        Observer.Expect('nget_fld_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nget_fld_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nget_fld_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nget_fld_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nget_fld_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nget_fld_v31_tryfn_value_after', '2026-02-16');
        Observer.Expect('nget_fld_v31_tryfn_value_id', '2');
        Observer.Expect('nget_fld_v31_tryfn_value_count', '3');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('nget_fld_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nget_fld_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nget_fld_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nget_fld_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nget_fld_v31_aserr_assign_after', '2026-02-16');
        Observer.Expect('nget_fld_v31_aserr_assign_id', '2');
        Observer.Expect('nget_fld_v31_aserr_assign_count', '0');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('nget_fld_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nget_fld_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nget_fld_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nget_fld_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nget_fld_v31_aserr_value_after', '2026-02-16');
        Observer.Expect('nget_fld_v31_aserr_value_id', '2');
        Observer.Expect('nget_fld_v31_aserr_value_count', '0');
        Observer.Verify();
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
        Observer.Expect('nget_kix_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nget_kix_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nget_kix_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nget_kix_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nget_kix_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nget_kix_v0_tryfn_assign_after', '2026-02-16');
        Observer.Expect('nget_kix_v0_tryfn_assign_id', '2');
        Observer.Expect('nget_kix_v0_tryfn_assign_count', '3');
        Observer.Verify();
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
        Observer.Expect('nget_kix_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nget_kix_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nget_kix_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nget_kix_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nget_kix_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nget_kix_v1_tryfn_assign_after', '2026-02-16');
        Observer.Expect('nget_kix_v1_tryfn_assign_id', '2');
        Observer.Expect('nget_kix_v1_tryfn_assign_count', '3');
        Observer.Verify();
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
        Observer.Expect('nget_kix_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nget_kix_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nget_kix_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nget_kix_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nget_kix_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nget_kix_v1_tryfn_value_after', '2026-02-16');
        Observer.Expect('nget_kix_v1_tryfn_value_id', '2');
        Observer.Expect('nget_kix_v1_tryfn_value_count', '3');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('nget_kix_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nget_kix_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nget_kix_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nget_kix_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nget_kix_v1_aserr_assign_after', '2026-02-16');
        Observer.Expect('nget_kix_v1_aserr_assign_id', '2');
        Observer.Expect('nget_kix_v1_aserr_assign_count', '0');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('nget_kix_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nget_kix_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nget_kix_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nget_kix_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nget_kix_v1_aserr_value_after', '2026-02-16');
        Observer.Expect('nget_kix_v1_aserr_value_id', '2');
        Observer.Expect('nget_kix_v1_aserr_value_count', '0');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('nget_kix_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nget_kix_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nget_kix_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nget_kix_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nget_kix_v31_aserr_value_after', '2026-02-16');
        Observer.Expect('nget_kix_v31_aserr_value_id', '2');
        Observer.Expect('nget_kix_v31_aserr_value_count', '0');
        Observer.Verify();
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
        Observer.Expect('nget_krf_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nget_krf_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nget_krf_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nget_krf_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nget_krf_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nget_krf_v0_tryfn_value_after', '2026-02-16');
        Observer.Expect('nget_krf_v0_tryfn_value_id', '2');
        Observer.Expect('nget_krf_v0_tryfn_value_count', '3');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('nget_krf_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nget_krf_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nget_krf_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nget_krf_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nget_krf_v0_aserr_assign_after', '2026-02-16');
        Observer.Expect('nget_krf_v0_aserr_assign_id', '2');
        Observer.Expect('nget_krf_v0_aserr_assign_count', '0');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('nget_krf_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nget_krf_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nget_krf_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nget_krf_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nget_krf_v0_aserr_value_after', '2026-02-16');
        Observer.Expect('nget_krf_v0_aserr_value_id', '2');
        Observer.Expect('nget_krf_v0_aserr_value_count', '0');
        Observer.Verify();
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
        Observer.Expect('nget_krf_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nget_krf_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nget_krf_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nget_krf_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nget_krf_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nget_krf_v31_tryfn_assign_after', '2026-02-16');
        Observer.Expect('nget_krf_v31_tryfn_assign_id', '2');
        Observer.Expect('nget_krf_v31_tryfn_assign_count', '3');
        Observer.Verify();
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
        Observer.Expect('nget_krf_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nget_krf_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nget_krf_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nget_krf_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nget_krf_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nget_krf_v31_tryfn_value_after', '2026-02-16');
        Observer.Expect('nget_krf_v31_tryfn_value_id', '2');
        Observer.Expect('nget_krf_v31_tryfn_value_count', '3');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('nget_krf_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nget_krf_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nget_krf_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nget_krf_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nget_krf_v31_aserr_assign_after', '2026-02-16');
        Observer.Expect('nget_krf_v31_aserr_assign_id', '2');
        Observer.Expect('nget_krf_v31_aserr_assign_count', '0');
        Observer.Verify();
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
        Observer.Expect('nfindnext_keyindex', '2');
        Observer.Expect('nfindnext_key', 'N');
        Observer.Expect('nfindnext_filters', '');
        Observer.Expect('nfindnext_f1', '2026-01-15');
        Observer.Expect('nfindnext_f2', '1');
        Observer.Expect('nfindnext_f3', '20');
        Observer.Expect('nfindnext_count', '3');
        Observer.Verify();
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
        Observer.Expect('nfindnext_fld_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nfindnext_fld_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindnext_fld_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nfindnext_fld_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindnext_fld_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nfindnext_fld_v0_tryfn_assign_after', '2026-01-15');
        Observer.Expect('nfindnext_fld_v0_tryfn_assign_id', '1');
        Observer.Expect('nfindnext_fld_v0_tryfn_assign_count', '3');
        Observer.Verify();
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
        Observer.Expect('nfindnext_fld_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nfindnext_fld_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindnext_fld_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nfindnext_fld_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindnext_fld_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nfindnext_fld_v0_tryfn_value_after', '2026-01-15');
        Observer.Expect('nfindnext_fld_v0_tryfn_value_id', '1');
        Observer.Expect('nfindnext_fld_v0_tryfn_value_count', '3');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('nfindnext_fld_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindnext_fld_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nfindnext_fld_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindnext_fld_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nfindnext_fld_v0_aserr_assign_after', '2026-01-15');
        Observer.Expect('nfindnext_fld_v0_aserr_assign_id', '1');
        Observer.Expect('nfindnext_fld_v0_aserr_assign_count', '0');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('nfindnext_fld_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindnext_fld_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nfindnext_fld_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindnext_fld_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nfindnext_fld_v0_aserr_value_after', '2026-01-15');
        Observer.Expect('nfindnext_fld_v0_aserr_value_id', '1');
        Observer.Expect('nfindnext_fld_v0_aserr_value_count', '0');
        Observer.Verify();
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
        Observer.Expect('nfindnext_fld_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nfindnext_fld_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindnext_fld_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nfindnext_fld_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindnext_fld_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nfindnext_fld_v1_tryfn_assign_after', '2026-01-15');
        Observer.Expect('nfindnext_fld_v1_tryfn_assign_id', '1');
        Observer.Expect('nfindnext_fld_v1_tryfn_assign_count', '3');
        Observer.Verify();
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
        Observer.Expect('nfindnext_fld_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nfindnext_fld_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindnext_fld_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nfindnext_fld_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindnext_fld_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nfindnext_fld_v1_tryfn_value_after', '2026-01-15');
        Observer.Expect('nfindnext_fld_v1_tryfn_value_id', '1');
        Observer.Expect('nfindnext_fld_v1_tryfn_value_count', '3');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('nfindnext_fld_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindnext_fld_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nfindnext_fld_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindnext_fld_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nfindnext_fld_v1_aserr_assign_after', '2026-01-15');
        Observer.Expect('nfindnext_fld_v1_aserr_assign_id', '1');
        Observer.Expect('nfindnext_fld_v1_aserr_assign_count', '0');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('nfindnext_fld_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindnext_fld_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nfindnext_fld_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindnext_fld_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nfindnext_fld_v1_aserr_value_after', '2026-01-15');
        Observer.Expect('nfindnext_fld_v1_aserr_value_id', '1');
        Observer.Expect('nfindnext_fld_v1_aserr_value_count', '0');
        Observer.Verify();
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
        Observer.Expect('nfindnext_fld_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nfindnext_fld_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindnext_fld_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nfindnext_fld_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindnext_fld_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nfindnext_fld_v31_tryfn_assign_after', '2026-01-15');
        Observer.Expect('nfindnext_fld_v31_tryfn_assign_id', '1');
        Observer.Expect('nfindnext_fld_v31_tryfn_assign_count', '3');
        Observer.Verify();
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
        Observer.Expect('nfindnext_fld_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nfindnext_fld_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindnext_fld_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nfindnext_fld_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindnext_fld_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nfindnext_fld_v31_tryfn_value_after', '2026-01-15');
        Observer.Expect('nfindnext_fld_v31_tryfn_value_id', '1');
        Observer.Expect('nfindnext_fld_v31_tryfn_value_count', '3');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('nfindnext_fld_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindnext_fld_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nfindnext_fld_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindnext_fld_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nfindnext_fld_v31_aserr_assign_after', '2026-01-15');
        Observer.Expect('nfindnext_fld_v31_aserr_assign_id', '1');
        Observer.Expect('nfindnext_fld_v31_aserr_assign_count', '0');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('nfindnext_fld_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindnext_fld_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nfindnext_fld_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindnext_fld_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nfindnext_fld_v31_aserr_value_after', '2026-01-15');
        Observer.Expect('nfindnext_fld_v31_aserr_value_id', '1');
        Observer.Expect('nfindnext_fld_v31_aserr_value_count', '0');
        Observer.Verify();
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
        Observer.Expect('nfindnext_kix_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nfindnext_kix_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindnext_kix_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nfindnext_kix_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindnext_kix_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nfindnext_kix_v0_tryfn_assign_after', '2026-01-15');
        Observer.Expect('nfindnext_kix_v0_tryfn_assign_id', '1');
        Observer.Expect('nfindnext_kix_v0_tryfn_assign_count', '3');
        Observer.Verify();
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
        Observer.Expect('nfindnext_kix_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nfindnext_kix_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindnext_kix_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nfindnext_kix_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindnext_kix_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nfindnext_kix_v1_tryfn_assign_after', '2026-01-15');
        Observer.Expect('nfindnext_kix_v1_tryfn_assign_id', '1');
        Observer.Expect('nfindnext_kix_v1_tryfn_assign_count', '3');
        Observer.Verify();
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
        Observer.Expect('nfindnext_kix_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nfindnext_kix_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindnext_kix_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nfindnext_kix_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindnext_kix_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nfindnext_kix_v1_tryfn_value_after', '2026-01-15');
        Observer.Expect('nfindnext_kix_v1_tryfn_value_id', '1');
        Observer.Expect('nfindnext_kix_v1_tryfn_value_count', '3');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('nfindnext_kix_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindnext_kix_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nfindnext_kix_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindnext_kix_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nfindnext_kix_v1_aserr_assign_after', '2026-01-15');
        Observer.Expect('nfindnext_kix_v1_aserr_assign_id', '1');
        Observer.Expect('nfindnext_kix_v1_aserr_assign_count', '0');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('nfindnext_kix_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindnext_kix_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nfindnext_kix_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindnext_kix_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nfindnext_kix_v1_aserr_value_after', '2026-01-15');
        Observer.Expect('nfindnext_kix_v1_aserr_value_id', '1');
        Observer.Expect('nfindnext_kix_v1_aserr_value_count', '0');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('nfindnext_kix_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindnext_kix_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nfindnext_kix_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindnext_kix_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nfindnext_kix_v31_aserr_value_after', '2026-01-15');
        Observer.Expect('nfindnext_kix_v31_aserr_value_id', '1');
        Observer.Expect('nfindnext_kix_v31_aserr_value_count', '0');
        Observer.Verify();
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
        Observer.Expect('nfindnext_krf_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nfindnext_krf_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindnext_krf_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nfindnext_krf_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindnext_krf_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nfindnext_krf_v0_tryfn_value_after', '2026-01-15');
        Observer.Expect('nfindnext_krf_v0_tryfn_value_id', '1');
        Observer.Expect('nfindnext_krf_v0_tryfn_value_count', '3');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('nfindnext_krf_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindnext_krf_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nfindnext_krf_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindnext_krf_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nfindnext_krf_v0_aserr_assign_after', '2026-01-15');
        Observer.Expect('nfindnext_krf_v0_aserr_assign_id', '1');
        Observer.Expect('nfindnext_krf_v0_aserr_assign_count', '0');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('nfindnext_krf_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindnext_krf_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nfindnext_krf_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindnext_krf_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nfindnext_krf_v0_aserr_value_after', '2026-01-15');
        Observer.Expect('nfindnext_krf_v0_aserr_value_id', '1');
        Observer.Expect('nfindnext_krf_v0_aserr_value_count', '0');
        Observer.Verify();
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
        Observer.Expect('nfindnext_krf_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nfindnext_krf_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindnext_krf_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nfindnext_krf_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindnext_krf_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nfindnext_krf_v31_tryfn_assign_after', '2026-01-15');
        Observer.Expect('nfindnext_krf_v31_tryfn_assign_id', '1');
        Observer.Expect('nfindnext_krf_v31_tryfn_assign_count', '3');
        Observer.Verify();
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
        Observer.Expect('nfindnext_krf_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nfindnext_krf_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindnext_krf_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nfindnext_krf_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindnext_krf_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nfindnext_krf_v31_tryfn_value_after', '2026-01-15');
        Observer.Expect('nfindnext_krf_v31_tryfn_value_id', '1');
        Observer.Expect('nfindnext_krf_v31_tryfn_value_count', '3');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('nfindnext_krf_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindnext_krf_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('nfindnext_krf_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindnext_krf_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nfindnext_krf_v31_aserr_assign_after', '2026-01-15');
        Observer.Expect('nfindnext_krf_v31_aserr_assign_id', '1');
        Observer.Expect('nfindnext_krf_v31_aserr_assign_count', '0');
        Observer.Verify();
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
        Observer.Expect('cfindfirst_keyindex', '1');
        Observer.Expect('cfindfirst_key', 'D2');
        Observer.Expect('cfindfirst_filters', 'Id: 2');
        Observer.Expect('cfindfirst_f1', '2026-02-16');
        Observer.Expect('cfindfirst_f2', '2');
        Observer.Expect('cfindfirst_f3', '30');
        Observer.Expect('cfindfirst_count', '1');
        Observer.Verify();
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
        Observer.Expect('cfindfirst_fld_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('cfindfirst_fld_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('cfindfirst_fld_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('cfindfirst_fld_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('cfindfirst_fld_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('cfindfirst_fld_v0_tryfn_assign_after', '2026-02-16');
        Observer.Expect('cfindfirst_fld_v0_tryfn_assign_id', '2');
        Observer.Expect('cfindfirst_fld_v0_tryfn_assign_count', '1');
        Observer.Verify();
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
        Observer.Expect('cfindfirst_fld_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('cfindfirst_fld_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('cfindfirst_fld_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('cfindfirst_fld_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('cfindfirst_fld_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('cfindfirst_fld_v1_tryfn_assign_after', '2026-02-16');
        Observer.Expect('cfindfirst_fld_v1_tryfn_assign_id', '2');
        Observer.Expect('cfindfirst_fld_v1_tryfn_assign_count', '1');
        Observer.Verify();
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
        Observer.Expect('cfindfirst_fld_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('cfindfirst_fld_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('cfindfirst_fld_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('cfindfirst_fld_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('cfindfirst_fld_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('cfindfirst_fld_v1_tryfn_value_after', '2026-02-16');
        Observer.Expect('cfindfirst_fld_v1_tryfn_value_id', '2');
        Observer.Expect('cfindfirst_fld_v1_tryfn_value_count', '1');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('cfindfirst_fld_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('cfindfirst_fld_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('cfindfirst_fld_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('cfindfirst_fld_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('cfindfirst_fld_v1_aserr_assign_after', '2026-02-16');
        Observer.Expect('cfindfirst_fld_v1_aserr_assign_id', '2');
        Observer.Expect('cfindfirst_fld_v1_aserr_assign_count', '0');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('cfindfirst_fld_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('cfindfirst_fld_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('cfindfirst_fld_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('cfindfirst_fld_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('cfindfirst_fld_v1_aserr_value_after', '2026-02-16');
        Observer.Expect('cfindfirst_fld_v1_aserr_value_id', '2');
        Observer.Expect('cfindfirst_fld_v1_aserr_value_count', '0');
        Observer.Verify();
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
#if BC28PLUS
        Observer.Expect('cfindfirst_fld_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('cfindfirst_fld_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49399444724 on 27.5
        Observer.Expect('cfindfirst_fld_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('cfindfirst_fld_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('cfindfirst_fld_v31_aserr_value_after', '2026-02-16');
        Observer.Expect('cfindfirst_fld_v31_aserr_value_id', '2');
        Observer.Expect('cfindfirst_fld_v31_aserr_value_count', '0');
        Observer.Verify();
    end;
}
