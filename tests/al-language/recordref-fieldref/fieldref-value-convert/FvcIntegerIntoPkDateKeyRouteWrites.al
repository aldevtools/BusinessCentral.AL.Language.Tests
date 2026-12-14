// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-value-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 81210 "LT FKZ Stored Row" and 81211 "LT FKZ Stored Key Row"; test codeunit 81210
// local object: the keys of the tables are what the tests measure.
// Probe (AL Runner issue 9264, AL Runner pull request 10784): a typed Integer of 0, 1 or 31 written through a FieldRef into the
//   Date field that is the only field of the primary key. (a) The FieldRef through RR.KeyIndex(1) or a KeyRef variable, for new and
//   stored rows: corpus pull request 2273 has six of the twelve writes for each of the two routes, and this file has the other six.
//   (b) Three more shapes: RR.FieldIndex(1), a second write after a failed one, and a FieldRef taken before the read.
//   Every asserted value is a PREDICTION until this pull request's CI run is green on 27.5, 28.5 and 29.0. Where each one comes from:
//     (a): the reading of the same write in the same state through RR.Field(1) in pull request 2273, which has all twelve. Where it
//       has the write through the other key route too, the two readings are equal.
//     FieldIndex: Open from PrimaryKeyAlone of FvcIntegerIntoPrimaryKeyDate.al (RR.Field(1)), FindFirst from pull request 2273.
//     Second, weaker: the first and the second write are each predicted from a lone write in pull request 2273. No test in this
//       corpus writes an Integer into a Date field again after a failed write; RfTValues.al (Value_Truncation_And_Length) writes a
//       Text field again and succeeds.
//     Early, weaker: RfTOpen.al (Find_Directions, Next_Steps) shows that Value of a FieldRef taken before the read follows the record.
//       No test writes an Integer into a Date field through such a FieldRef.
//   Predicted: every TryFunction returns false (No), the field keeps its value, and
//     BC 28.5 and 29.0: 'The format of the Date '<n>' does not match your device's date settings.\\Make sure that the day, month,
//       and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the
//       format 'yyyy-mm-dd'.' (Evaluate:Conversion), <n> the value written
//     BC 27.5 (#else): 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.' (Conversion)
//   Both tables have D2 (field 1, Date), Id (field 2) and N (field 3) and the key PK (D2) { Clustered = true; }. Table 81211 also has
//   the key ByN (N). Both have three rows: Id 1, 2 and 3 with D2 2026-01-15, 2026-02-16 and 2026-03-17 and N 20, 30 and 10. The second
//   row is Id 2 in the order of D2 and Id 1 in the order of N. The layout is that of tables 79225 and 79226 of pull request 2273.
//   (a) Cells <Current>_<Read>_<Route>. <Current>; <key> in brackets:
//     Primary (p...): table 81210, the primary key current
//     ByN (n...): table 81211, ByN current, a key that does not hold D2; RR.CurrentKeyIndex(2) before the read of a RecordRef
//   <Read>:
//     NewRecord (...new): RR.Init(), Id := 9; a record that is not stored
//     FindFirst (...findfirst): RR.Field(2).SetRange(2), RR.FindFirst(). Id 2
//     Get (...get): Row.SetCurrentKey(N) for ByN, Row.Get(20260216D), RR.GetTable(Row). Id 2
//     FindSetNext (...findnext): RR.FindSet(), one RR.Next(). Id 2 for Primary, Id 1 for ByN
//   <Route>:
//     KeyIndex (_kix): FR := RR.KeyIndex(1).FieldIndex(1). Writes: 0 as TryFunction_Value, 0 as AssertError in both forms, 31 as
//       TryFunction in both forms, 31 as AssertError_Assign
//     KeyRef (_krf): KR := RR.KeyIndex(1); FR := KR.FieldIndex(1). Writes: 0 as TryFunction_Assign, 1 in both frames and both forms, 31
//       as AssertError_Value
//   (b) Cells with all twelve writes, table 81210, the primary key current:
//     FieldIndex_Open (fixopen): FR := RR.FieldIndex(1) on a fresh RR.Open of the empty table
//     FieldIndex_FindFirst (fixfindfirst): FR := RR.FieldIndex(1) after FindFirst
//     Second_FindFirst (secfindfirst): FR := RR.Field(1) after FindFirst; Ok := TryAssign(FR, 1), read as _first_try, _first|text and
//       _first|code; ClearLastError(); then the write through the same FR
//     Early_FindFirst (earlyfindfirst): FR := RR.Field(1) right after RR.Open, then the filter and FindFirst, then the write
//     Early_FindSetNext (earlyfindnext): FR := RR.Field(1) right after RR.Open, then FindSet and Next, then the write
//   State_<Cell> builds the same state and reads it instead of writing: _keyindex (RR.CurrentKeyIndex()), _key (RR.CurrentKey()),
//   _filters, _f1, _f2, _f3 (D2, Id and N) and _count (RR.Count()); State_Early_<Read> also _early (Format(FR.Value, 0, 9)).
//   Initialize() commits the empty tables. The rows are inserted after that and not committed, so BC rolls them back under asserterror.
//   Tests Write_<Cell>_<n>_<Frame>_<Form>: n is the value of the typed Integer X; Frame is TryFunction (Ok := TryAssign(FR, X) or
//   TryValue(FR, X); reading _try) or AssertError (asserterror in the test method); Form is Assign (FR.Value := X) or Value
//   (FR.Value(X)). The reading keys start with <key>_v<n>_<frame>_<form>: |text and |code (ObserveError; 'none' for both when the
//   TryFunction returned true), _after (Format(FR.Value, 0, 9) after the write), _id (field 2 after the write, the row the test stands
//   on; not in FieldIndex_Open) and _count (RR.Count() after the write).
//   KeyList_<Table> reads how BC lists the keys: _keycount and _key<i> (field names and Active()).
//   Not measured: the cells of (b) with another current key, another way to read the row or a key route; a first write in another
//   frame or form, or of another value; a FieldRef taken from a key before the read; a FieldRef taken before RR.Init, RR.Get or
//   RR.GetTable; a primary key of two or more fields, not clustered or with a property; RR.Insert, RR.Modify or RR.Rename after the
//   write; temporary tables; values other than 0, 1 and 31; FR.Validate.
// BC versions: 27, 28, 29 by CI
table 81210 "LT FKZ Stored Row"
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

table 81211 "LT FKZ Stored Key Row"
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

codeunit 81210 "LT FKZ PK Key Route Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // Every test's first line: the tables start empty. The Commit keeps them empty when asserterror rolls back: BC commits the rows of a
    // test that passes, so without it _count after asserterror would read the rows of the test before.
    local procedure Initialize()
    var
        StoredRow: Record "LT FKZ Stored Row";
        StoredKeyRow: Record "LT FKZ Stored Key Row";
    begin
        StoredRow.DeleteAll();
        StoredKeyRow.DeleteAll();
        Commit();
    end;

    // The rows of table "LT FKZ Stored Row".
    local procedure InsertStoredRows()
    begin
        InsertStoredRow(1, 20260115D, 20);
        InsertStoredRow(2, 20260216D, 30);
        InsertStoredRow(3, 20260317D, 10);
    end;

    local procedure InsertStoredRow(Id: Integer; D2: Date; N: Integer)
    var
        Row: Record "LT FKZ Stored Row";
    begin
        Row.Id := Id;
        Row.D2 := D2;
        Row.N := N;
        Row.Insert();
    end;

    // The rows of table "LT FKZ Stored Key Row".
    local procedure InsertStoredKeyRows()
    begin
        InsertStoredKeyRow(1, 20260115D, 20);
        InsertStoredKeyRow(2, 20260216D, 30);
        InsertStoredKeyRow(3, 20260317D, 10);
    end;

    local procedure InsertStoredKeyRow(Id: Integer; D2: Date; N: Integer)
    var
        Row: Record "LT FKZ Stored Key Row";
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

    // The keys of table "LT FKZ Stored Row" as BC lists them.
    [Test]
    procedure KeyList_Stored()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT FKZ Stored Row");
        ObserveKeys(Observer, RR, 'stored');
        Observer.Expect('stored_keycount', '2');
        Observer.Expect('stored_key1', 'D2 active=Yes');
        Observer.Expect('stored_key2', '$systemId active=Yes');
        Observer.Verify();
    end;

    // The keys of table "LT FKZ Stored Key Row" as BC lists them.
    [Test]
    procedure KeyList_StoredKey()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT FKZ Stored Key Row");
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
        RR.Open(Database::"LT FKZ Stored Row");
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

    // the primary key current; a new record that is not stored (Id 9); FR := RR.KeyIndex(1).FieldIndex(1); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Primary_NewRecord_KeyIndex_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKZ Stored Row");
        RR.Init();
        RR.Field(2).Value := 9;
        FR := RR.KeyIndex(1).FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pnew_kix_v0_tryfn_value', Ok);
        Observer.Observe('pnew_kix_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pnew_kix_v0_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pnew_kix_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('pnew_kix_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('pnew_kix_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pnew_kix_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('pnew_kix_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pnew_kix_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('pnew_kix_v0_tryfn_value_after', '');
        Observer.Expect('pnew_kix_v0_tryfn_value_id', '9');
        Observer.Expect('pnew_kix_v0_tryfn_value_count', '3');
        Observer.Verify();
    end;

    // the primary key current; a new record that is not stored (Id 9); FR := RR.KeyIndex(1).FieldIndex(1); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_NewRecord_KeyIndex_0_AssertError_Assign()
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
        RR.Open(Database::"LT FKZ Stored Row");
        RR.Init();
        RR.Field(2).Value := 9;
        FR := RR.KeyIndex(1).FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('pnew_kix_v0_aserr_assign');
        Observer.Observe('pnew_kix_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pnew_kix_v0_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pnew_kix_v0_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pnew_kix_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pnew_kix_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('pnew_kix_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pnew_kix_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('pnew_kix_v0_aserr_assign_after', '');
        Observer.Expect('pnew_kix_v0_aserr_assign_id', '9');
        Observer.Expect('pnew_kix_v0_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // the primary key current; a new record that is not stored (Id 9); FR := RR.KeyIndex(1).FieldIndex(1); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_NewRecord_KeyIndex_0_AssertError_Value()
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
        RR.Open(Database::"LT FKZ Stored Row");
        RR.Init();
        RR.Field(2).Value := 9;
        FR := RR.KeyIndex(1).FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('pnew_kix_v0_aserr_value');
        Observer.Observe('pnew_kix_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pnew_kix_v0_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pnew_kix_v0_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pnew_kix_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pnew_kix_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('pnew_kix_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pnew_kix_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pnew_kix_v0_aserr_value_after', '');
        Observer.Expect('pnew_kix_v0_aserr_value_id', '9');
        Observer.Expect('pnew_kix_v0_aserr_value_count', '0');
        Observer.Verify();
    end;

    // the primary key current; a new record that is not stored (Id 9); FR := RR.KeyIndex(1).FieldIndex(1); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Primary_NewRecord_KeyIndex_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FKZ Stored Row");
        RR.Init();
        RR.Field(2).Value := 9;
        FR := RR.KeyIndex(1).FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pnew_kix_v31_tryfn_assign', Ok);
        Observer.Observe('pnew_kix_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pnew_kix_v31_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pnew_kix_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('pnew_kix_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pnew_kix_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pnew_kix_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('pnew_kix_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pnew_kix_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pnew_kix_v31_tryfn_assign_after', '');
        Observer.Expect('pnew_kix_v31_tryfn_assign_id', '9');
        Observer.Expect('pnew_kix_v31_tryfn_assign_count', '3');
        Observer.Verify();
    end;

    // the primary key current; a new record that is not stored (Id 9); FR := RR.KeyIndex(1).FieldIndex(1); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Primary_NewRecord_KeyIndex_31_TryFunction_Value()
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
        RR.Open(Database::"LT FKZ Stored Row");
        RR.Init();
        RR.Field(2).Value := 9;
        FR := RR.KeyIndex(1).FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pnew_kix_v31_tryfn_value', Ok);
        Observer.Observe('pnew_kix_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pnew_kix_v31_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pnew_kix_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('pnew_kix_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('pnew_kix_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pnew_kix_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('pnew_kix_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pnew_kix_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('pnew_kix_v31_tryfn_value_after', '');
        Observer.Expect('pnew_kix_v31_tryfn_value_id', '9');
        Observer.Expect('pnew_kix_v31_tryfn_value_count', '3');
        Observer.Verify();
    end;

    // the primary key current; a new record that is not stored (Id 9); FR := RR.KeyIndex(1).FieldIndex(1); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_NewRecord_KeyIndex_31_AssertError_Assign()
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
        RR.Open(Database::"LT FKZ Stored Row");
        RR.Init();
        RR.Field(2).Value := 9;
        FR := RR.KeyIndex(1).FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('pnew_kix_v31_aserr_assign');
        Observer.Observe('pnew_kix_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pnew_kix_v31_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pnew_kix_v31_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pnew_kix_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pnew_kix_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('pnew_kix_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pnew_kix_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('pnew_kix_v31_aserr_assign_after', '');
        Observer.Expect('pnew_kix_v31_aserr_assign_id', '9');
        Observer.Expect('pnew_kix_v31_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // the primary key current; a new record that is not stored (Id 9); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Primary_NewRecord_KeyRef_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKZ Stored Row");
        RR.Init();
        RR.Field(2).Value := 9;
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pnew_krf_v0_tryfn_assign', Ok);
        Observer.Observe('pnew_krf_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pnew_krf_v0_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pnew_krf_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('pnew_krf_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pnew_krf_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pnew_krf_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('pnew_krf_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pnew_krf_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pnew_krf_v0_tryfn_assign_after', '');
        Observer.Expect('pnew_krf_v0_tryfn_assign_id', '9');
        Observer.Expect('pnew_krf_v0_tryfn_assign_count', '3');
        Observer.Verify();
    end;

    // the primary key current; a new record that is not stored (Id 9); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Primary_NewRecord_KeyRef_1_TryFunction_Assign()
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
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKZ Stored Row");
        RR.Init();
        RR.Field(2).Value := 9;
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pnew_krf_v1_tryfn_assign', Ok);
        Observer.Observe('pnew_krf_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pnew_krf_v1_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pnew_krf_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('pnew_krf_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pnew_krf_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pnew_krf_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('pnew_krf_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pnew_krf_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pnew_krf_v1_tryfn_assign_after', '');
        Observer.Expect('pnew_krf_v1_tryfn_assign_id', '9');
        Observer.Expect('pnew_krf_v1_tryfn_assign_count', '3');
        Observer.Verify();
    end;

    // the primary key current; a new record that is not stored (Id 9); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Primary_NewRecord_KeyRef_1_TryFunction_Value()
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
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKZ Stored Row");
        RR.Init();
        RR.Field(2).Value := 9;
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pnew_krf_v1_tryfn_value', Ok);
        Observer.Observe('pnew_krf_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pnew_krf_v1_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pnew_krf_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('pnew_krf_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('pnew_krf_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pnew_krf_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('pnew_krf_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pnew_krf_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('pnew_krf_v1_tryfn_value_after', '');
        Observer.Expect('pnew_krf_v1_tryfn_value_id', '9');
        Observer.Expect('pnew_krf_v1_tryfn_value_count', '3');
        Observer.Verify();
    end;

    // the primary key current; a new record that is not stored (Id 9); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_NewRecord_KeyRef_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKZ Stored Row");
        RR.Init();
        RR.Field(2).Value := 9;
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('pnew_krf_v1_aserr_assign');
        Observer.Observe('pnew_krf_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pnew_krf_v1_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pnew_krf_v1_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pnew_krf_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pnew_krf_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('pnew_krf_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pnew_krf_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('pnew_krf_v1_aserr_assign_after', '');
        Observer.Expect('pnew_krf_v1_aserr_assign_id', '9');
        Observer.Expect('pnew_krf_v1_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // the primary key current; a new record that is not stored (Id 9); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_NewRecord_KeyRef_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKZ Stored Row");
        RR.Init();
        RR.Field(2).Value := 9;
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('pnew_krf_v1_aserr_value');
        Observer.Observe('pnew_krf_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pnew_krf_v1_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pnew_krf_v1_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pnew_krf_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pnew_krf_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('pnew_krf_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pnew_krf_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pnew_krf_v1_aserr_value_after', '');
        Observer.Expect('pnew_krf_v1_aserr_value_id', '9');
        Observer.Expect('pnew_krf_v1_aserr_value_count', '0');
        Observer.Verify();
    end;

    // the primary key current; a new record that is not stored (Id 9); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_NewRecord_KeyRef_31_AssertError_Value()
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
        RR.Open(Database::"LT FKZ Stored Row");
        RR.Init();
        RR.Field(2).Value := 9;
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('pnew_krf_v31_aserr_value');
        Observer.Observe('pnew_krf_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pnew_krf_v31_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pnew_krf_v31_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pnew_krf_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pnew_krf_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('pnew_krf_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pnew_krf_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pnew_krf_v31_aserr_value_after', '');
        Observer.Expect('pnew_krf_v31_aserr_value_id', '9');
        Observer.Expect('pnew_krf_v31_aserr_value_count', '0');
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
        RR.Open(Database::"LT FKZ Stored Row");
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

    // the primary key current; a filter on Id and RR.FindFirst(); FR := RR.KeyIndex(1).FieldIndex(1); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Primary_FindFirst_KeyIndex_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKZ Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.KeyIndex(1).FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pfindfirst_kix_v0_tryfn_value', Ok);
        Observer.Observe('pfindfirst_kix_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindfirst_kix_v0_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindfirst_kix_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('pfindfirst_kix_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('pfindfirst_kix_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindfirst_kix_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('pfindfirst_kix_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindfirst_kix_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('pfindfirst_kix_v0_tryfn_value_after', '2026-02-16');
        Observer.Expect('pfindfirst_kix_v0_tryfn_value_id', '2');
        Observer.Expect('pfindfirst_kix_v0_tryfn_value_count', '1');
        Observer.Verify();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); FR := RR.KeyIndex(1).FieldIndex(1); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_FindFirst_KeyIndex_0_AssertError_Assign()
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
        RR.Open(Database::"LT FKZ Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.KeyIndex(1).FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('pfindfirst_kix_v0_aserr_assign');
        Observer.Observe('pfindfirst_kix_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindfirst_kix_v0_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindfirst_kix_v0_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pfindfirst_kix_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindfirst_kix_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('pfindfirst_kix_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindfirst_kix_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('pfindfirst_kix_v0_aserr_assign_after', '2026-02-16');
        Observer.Expect('pfindfirst_kix_v0_aserr_assign_id', '2');
        Observer.Expect('pfindfirst_kix_v0_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); FR := RR.KeyIndex(1).FieldIndex(1); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_FindFirst_KeyIndex_0_AssertError_Value()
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
        RR.Open(Database::"LT FKZ Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.KeyIndex(1).FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('pfindfirst_kix_v0_aserr_value');
        Observer.Observe('pfindfirst_kix_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindfirst_kix_v0_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindfirst_kix_v0_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pfindfirst_kix_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindfirst_kix_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('pfindfirst_kix_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindfirst_kix_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pfindfirst_kix_v0_aserr_value_after', '2026-02-16');
        Observer.Expect('pfindfirst_kix_v0_aserr_value_id', '2');
        Observer.Expect('pfindfirst_kix_v0_aserr_value_count', '0');
        Observer.Verify();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); FR := RR.KeyIndex(1).FieldIndex(1); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Primary_FindFirst_KeyIndex_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FKZ Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.KeyIndex(1).FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pfindfirst_kix_v31_tryfn_assign', Ok);
        Observer.Observe('pfindfirst_kix_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindfirst_kix_v31_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindfirst_kix_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('pfindfirst_kix_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pfindfirst_kix_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindfirst_kix_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('pfindfirst_kix_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindfirst_kix_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pfindfirst_kix_v31_tryfn_assign_after', '2026-02-16');
        Observer.Expect('pfindfirst_kix_v31_tryfn_assign_id', '2');
        Observer.Expect('pfindfirst_kix_v31_tryfn_assign_count', '1');
        Observer.Verify();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); FR := RR.KeyIndex(1).FieldIndex(1); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Primary_FindFirst_KeyIndex_31_TryFunction_Value()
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
        RR.Open(Database::"LT FKZ Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.KeyIndex(1).FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pfindfirst_kix_v31_tryfn_value', Ok);
        Observer.Observe('pfindfirst_kix_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindfirst_kix_v31_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindfirst_kix_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('pfindfirst_kix_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('pfindfirst_kix_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindfirst_kix_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('pfindfirst_kix_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindfirst_kix_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('pfindfirst_kix_v31_tryfn_value_after', '2026-02-16');
        Observer.Expect('pfindfirst_kix_v31_tryfn_value_id', '2');
        Observer.Expect('pfindfirst_kix_v31_tryfn_value_count', '1');
        Observer.Verify();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); FR := RR.KeyIndex(1).FieldIndex(1); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_FindFirst_KeyIndex_31_AssertError_Assign()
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
        RR.Open(Database::"LT FKZ Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.KeyIndex(1).FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('pfindfirst_kix_v31_aserr_assign');
        Observer.Observe('pfindfirst_kix_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindfirst_kix_v31_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindfirst_kix_v31_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pfindfirst_kix_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindfirst_kix_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('pfindfirst_kix_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindfirst_kix_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('pfindfirst_kix_v31_aserr_assign_after', '2026-02-16');
        Observer.Expect('pfindfirst_kix_v31_aserr_assign_id', '2');
        Observer.Expect('pfindfirst_kix_v31_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Primary_FindFirst_KeyRef_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKZ Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pfindfirst_krf_v0_tryfn_assign', Ok);
        Observer.Observe('pfindfirst_krf_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindfirst_krf_v0_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindfirst_krf_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('pfindfirst_krf_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pfindfirst_krf_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindfirst_krf_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('pfindfirst_krf_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindfirst_krf_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pfindfirst_krf_v0_tryfn_assign_after', '2026-02-16');
        Observer.Expect('pfindfirst_krf_v0_tryfn_assign_id', '2');
        Observer.Expect('pfindfirst_krf_v0_tryfn_assign_count', '1');
        Observer.Verify();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Primary_FindFirst_KeyRef_1_TryFunction_Assign()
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
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKZ Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pfindfirst_krf_v1_tryfn_assign', Ok);
        Observer.Observe('pfindfirst_krf_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindfirst_krf_v1_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindfirst_krf_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('pfindfirst_krf_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pfindfirst_krf_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindfirst_krf_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('pfindfirst_krf_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindfirst_krf_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pfindfirst_krf_v1_tryfn_assign_after', '2026-02-16');
        Observer.Expect('pfindfirst_krf_v1_tryfn_assign_id', '2');
        Observer.Expect('pfindfirst_krf_v1_tryfn_assign_count', '1');
        Observer.Verify();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Primary_FindFirst_KeyRef_1_TryFunction_Value()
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
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKZ Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pfindfirst_krf_v1_tryfn_value', Ok);
        Observer.Observe('pfindfirst_krf_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindfirst_krf_v1_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindfirst_krf_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('pfindfirst_krf_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('pfindfirst_krf_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindfirst_krf_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('pfindfirst_krf_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindfirst_krf_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('pfindfirst_krf_v1_tryfn_value_after', '2026-02-16');
        Observer.Expect('pfindfirst_krf_v1_tryfn_value_id', '2');
        Observer.Expect('pfindfirst_krf_v1_tryfn_value_count', '1');
        Observer.Verify();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_FindFirst_KeyRef_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKZ Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('pfindfirst_krf_v1_aserr_assign');
        Observer.Observe('pfindfirst_krf_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindfirst_krf_v1_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindfirst_krf_v1_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pfindfirst_krf_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindfirst_krf_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('pfindfirst_krf_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindfirst_krf_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('pfindfirst_krf_v1_aserr_assign_after', '2026-02-16');
        Observer.Expect('pfindfirst_krf_v1_aserr_assign_id', '2');
        Observer.Expect('pfindfirst_krf_v1_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_FindFirst_KeyRef_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKZ Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('pfindfirst_krf_v1_aserr_value');
        Observer.Observe('pfindfirst_krf_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindfirst_krf_v1_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindfirst_krf_v1_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pfindfirst_krf_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindfirst_krf_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('pfindfirst_krf_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindfirst_krf_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pfindfirst_krf_v1_aserr_value_after', '2026-02-16');
        Observer.Expect('pfindfirst_krf_v1_aserr_value_id', '2');
        Observer.Expect('pfindfirst_krf_v1_aserr_value_count', '0');
        Observer.Verify();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_FindFirst_KeyRef_31_AssertError_Value()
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
        RR.Open(Database::"LT FKZ Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('pfindfirst_krf_v31_aserr_value');
        Observer.Observe('pfindfirst_krf_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindfirst_krf_v31_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindfirst_krf_v31_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pfindfirst_krf_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindfirst_krf_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('pfindfirst_krf_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindfirst_krf_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pfindfirst_krf_v31_aserr_value_after', '2026-02-16');
        Observer.Expect('pfindfirst_krf_v31_aserr_value_id', '2');
        Observer.Expect('pfindfirst_krf_v31_aserr_value_count', '0');
        Observer.Verify();
    end;

    // State: the primary key current; Row.Get and RR.GetTable(Row). Reads it, no write.
    [Test]
    procedure State_Primary_Get()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKZ Stored Row";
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

    // the primary key current; Row.Get and RR.GetTable(Row); FR := RR.KeyIndex(1).FieldIndex(1); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Primary_Get_KeyIndex_0_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKZ Stored Row";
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
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pget_kix_v0_tryfn_value', Ok);
        Observer.Observe('pget_kix_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pget_kix_v0_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pget_kix_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('pget_kix_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('pget_kix_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pget_kix_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('pget_kix_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pget_kix_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('pget_kix_v0_tryfn_value_after', '2026-02-16');
        Observer.Expect('pget_kix_v0_tryfn_value_id', '2');
        Observer.Expect('pget_kix_v0_tryfn_value_count', '3');
        Observer.Verify();
    end;

    // the primary key current; Row.Get and RR.GetTable(Row); FR := RR.KeyIndex(1).FieldIndex(1); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_Get_KeyIndex_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKZ Stored Row";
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
        FR := RR.KeyIndex(1).FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('pget_kix_v0_aserr_assign');
        Observer.Observe('pget_kix_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pget_kix_v0_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pget_kix_v0_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pget_kix_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pget_kix_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('pget_kix_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pget_kix_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('pget_kix_v0_aserr_assign_after', '2026-02-16');
        Observer.Expect('pget_kix_v0_aserr_assign_id', '2');
        Observer.Expect('pget_kix_v0_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // the primary key current; Row.Get and RR.GetTable(Row); FR := RR.KeyIndex(1).FieldIndex(1); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_Get_KeyIndex_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKZ Stored Row";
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
        FR := RR.KeyIndex(1).FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('pget_kix_v0_aserr_value');
        Observer.Observe('pget_kix_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pget_kix_v0_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pget_kix_v0_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pget_kix_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pget_kix_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('pget_kix_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pget_kix_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pget_kix_v0_aserr_value_after', '2026-02-16');
        Observer.Expect('pget_kix_v0_aserr_value_id', '2');
        Observer.Expect('pget_kix_v0_aserr_value_count', '0');
        Observer.Verify();
    end;

    // the primary key current; Row.Get and RR.GetTable(Row); FR := RR.KeyIndex(1).FieldIndex(1); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Primary_Get_KeyIndex_31_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKZ Stored Row";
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
        FR := RR.KeyIndex(1).FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pget_kix_v31_tryfn_assign', Ok);
        Observer.Observe('pget_kix_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pget_kix_v31_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pget_kix_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('pget_kix_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pget_kix_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pget_kix_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('pget_kix_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pget_kix_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pget_kix_v31_tryfn_assign_after', '2026-02-16');
        Observer.Expect('pget_kix_v31_tryfn_assign_id', '2');
        Observer.Expect('pget_kix_v31_tryfn_assign_count', '3');
        Observer.Verify();
    end;

    // the primary key current; Row.Get and RR.GetTable(Row); FR := RR.KeyIndex(1).FieldIndex(1); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Primary_Get_KeyIndex_31_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKZ Stored Row";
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
        FR := RR.KeyIndex(1).FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pget_kix_v31_tryfn_value', Ok);
        Observer.Observe('pget_kix_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pget_kix_v31_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pget_kix_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('pget_kix_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('pget_kix_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pget_kix_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('pget_kix_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pget_kix_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('pget_kix_v31_tryfn_value_after', '2026-02-16');
        Observer.Expect('pget_kix_v31_tryfn_value_id', '2');
        Observer.Expect('pget_kix_v31_tryfn_value_count', '3');
        Observer.Verify();
    end;

    // the primary key current; Row.Get and RR.GetTable(Row); FR := RR.KeyIndex(1).FieldIndex(1); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_Get_KeyIndex_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKZ Stored Row";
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
        asserterror FR.Value := X;
        Observer.ObserveError('pget_kix_v31_aserr_assign');
        Observer.Observe('pget_kix_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pget_kix_v31_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pget_kix_v31_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pget_kix_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pget_kix_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('pget_kix_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pget_kix_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('pget_kix_v31_aserr_assign_after', '2026-02-16');
        Observer.Expect('pget_kix_v31_aserr_assign_id', '2');
        Observer.Expect('pget_kix_v31_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // the primary key current; Row.Get and RR.GetTable(Row); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Primary_Get_KeyRef_0_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKZ Stored Row";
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
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pget_krf_v0_tryfn_assign', Ok);
        Observer.Observe('pget_krf_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pget_krf_v0_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pget_krf_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('pget_krf_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pget_krf_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pget_krf_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('pget_krf_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pget_krf_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pget_krf_v0_tryfn_assign_after', '2026-02-16');
        Observer.Expect('pget_krf_v0_tryfn_assign_id', '2');
        Observer.Expect('pget_krf_v0_tryfn_assign_count', '3');
        Observer.Verify();
    end;

    // the primary key current; Row.Get and RR.GetTable(Row); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Primary_Get_KeyRef_1_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKZ Stored Row";
        RR: RecordRef;
        KR: KeyRef;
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
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pget_krf_v1_tryfn_assign', Ok);
        Observer.Observe('pget_krf_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pget_krf_v1_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pget_krf_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('pget_krf_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pget_krf_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pget_krf_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('pget_krf_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pget_krf_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pget_krf_v1_tryfn_assign_after', '2026-02-16');
        Observer.Expect('pget_krf_v1_tryfn_assign_id', '2');
        Observer.Expect('pget_krf_v1_tryfn_assign_count', '3');
        Observer.Verify();
    end;

    // the primary key current; Row.Get and RR.GetTable(Row); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Primary_Get_KeyRef_1_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKZ Stored Row";
        RR: RecordRef;
        KR: KeyRef;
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
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pget_krf_v1_tryfn_value', Ok);
        Observer.Observe('pget_krf_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pget_krf_v1_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pget_krf_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('pget_krf_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('pget_krf_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pget_krf_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('pget_krf_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pget_krf_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('pget_krf_v1_tryfn_value_after', '2026-02-16');
        Observer.Expect('pget_krf_v1_tryfn_value_id', '2');
        Observer.Expect('pget_krf_v1_tryfn_value_count', '3');
        Observer.Verify();
    end;

    // the primary key current; Row.Get and RR.GetTable(Row); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_Get_KeyRef_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKZ Stored Row";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredRows();
        X := 1;
        ClearLastError();
        Row.Get(20260216D);
        RR.GetTable(Row);
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('pget_krf_v1_aserr_assign');
        Observer.Observe('pget_krf_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pget_krf_v1_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pget_krf_v1_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pget_krf_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pget_krf_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('pget_krf_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pget_krf_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('pget_krf_v1_aserr_assign_after', '2026-02-16');
        Observer.Expect('pget_krf_v1_aserr_assign_id', '2');
        Observer.Expect('pget_krf_v1_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // the primary key current; Row.Get and RR.GetTable(Row); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_Get_KeyRef_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKZ Stored Row";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredRows();
        X := 1;
        ClearLastError();
        Row.Get(20260216D);
        RR.GetTable(Row);
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('pget_krf_v1_aserr_value');
        Observer.Observe('pget_krf_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pget_krf_v1_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pget_krf_v1_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pget_krf_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pget_krf_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('pget_krf_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pget_krf_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pget_krf_v1_aserr_value_after', '2026-02-16');
        Observer.Expect('pget_krf_v1_aserr_value_id', '2');
        Observer.Expect('pget_krf_v1_aserr_value_count', '0');
        Observer.Verify();
    end;

    // the primary key current; Row.Get and RR.GetTable(Row); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_Get_KeyRef_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKZ Stored Row";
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
        asserterror FR.Value(X);
        Observer.ObserveError('pget_krf_v31_aserr_value');
        Observer.Observe('pget_krf_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pget_krf_v31_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pget_krf_v31_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pget_krf_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pget_krf_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('pget_krf_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pget_krf_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pget_krf_v31_aserr_value_after', '2026-02-16');
        Observer.Expect('pget_krf_v31_aserr_value_id', '2');
        Observer.Expect('pget_krf_v31_aserr_value_count', '0');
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
        RR.Open(Database::"LT FKZ Stored Row");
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

    // the primary key current; RR.FindSet() and one RR.Next(); FR := RR.KeyIndex(1).FieldIndex(1); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Primary_FindSetNext_KeyIndex_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKZ Stored Row");
        RR.FindSet();
        RR.Next();
        FR := RR.KeyIndex(1).FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pfindnext_kix_v0_tryfn_value', Ok);
        Observer.Observe('pfindnext_kix_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindnext_kix_v0_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindnext_kix_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('pfindnext_kix_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('pfindnext_kix_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindnext_kix_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('pfindnext_kix_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindnext_kix_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('pfindnext_kix_v0_tryfn_value_after', '2026-02-16');
        Observer.Expect('pfindnext_kix_v0_tryfn_value_id', '2');
        Observer.Expect('pfindnext_kix_v0_tryfn_value_count', '3');
        Observer.Verify();
    end;

    // the primary key current; RR.FindSet() and one RR.Next(); FR := RR.KeyIndex(1).FieldIndex(1); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_FindSetNext_KeyIndex_0_AssertError_Assign()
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
        RR.Open(Database::"LT FKZ Stored Row");
        RR.FindSet();
        RR.Next();
        FR := RR.KeyIndex(1).FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('pfindnext_kix_v0_aserr_assign');
        Observer.Observe('pfindnext_kix_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindnext_kix_v0_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindnext_kix_v0_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pfindnext_kix_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindnext_kix_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('pfindnext_kix_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindnext_kix_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('pfindnext_kix_v0_aserr_assign_after', '2026-02-16');
        Observer.Expect('pfindnext_kix_v0_aserr_assign_id', '2');
        Observer.Expect('pfindnext_kix_v0_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // the primary key current; RR.FindSet() and one RR.Next(); FR := RR.KeyIndex(1).FieldIndex(1); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_FindSetNext_KeyIndex_0_AssertError_Value()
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
        RR.Open(Database::"LT FKZ Stored Row");
        RR.FindSet();
        RR.Next();
        FR := RR.KeyIndex(1).FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('pfindnext_kix_v0_aserr_value');
        Observer.Observe('pfindnext_kix_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindnext_kix_v0_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindnext_kix_v0_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pfindnext_kix_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindnext_kix_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('pfindnext_kix_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindnext_kix_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pfindnext_kix_v0_aserr_value_after', '2026-02-16');
        Observer.Expect('pfindnext_kix_v0_aserr_value_id', '2');
        Observer.Expect('pfindnext_kix_v0_aserr_value_count', '0');
        Observer.Verify();
    end;

    // the primary key current; RR.FindSet() and one RR.Next(); FR := RR.KeyIndex(1).FieldIndex(1); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Primary_FindSetNext_KeyIndex_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FKZ Stored Row");
        RR.FindSet();
        RR.Next();
        FR := RR.KeyIndex(1).FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pfindnext_kix_v31_tryfn_assign', Ok);
        Observer.Observe('pfindnext_kix_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindnext_kix_v31_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindnext_kix_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('pfindnext_kix_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pfindnext_kix_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindnext_kix_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('pfindnext_kix_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindnext_kix_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pfindnext_kix_v31_tryfn_assign_after', '2026-02-16');
        Observer.Expect('pfindnext_kix_v31_tryfn_assign_id', '2');
        Observer.Expect('pfindnext_kix_v31_tryfn_assign_count', '3');
        Observer.Verify();
    end;

    // the primary key current; RR.FindSet() and one RR.Next(); FR := RR.KeyIndex(1).FieldIndex(1); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Primary_FindSetNext_KeyIndex_31_TryFunction_Value()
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
        RR.Open(Database::"LT FKZ Stored Row");
        RR.FindSet();
        RR.Next();
        FR := RR.KeyIndex(1).FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pfindnext_kix_v31_tryfn_value', Ok);
        Observer.Observe('pfindnext_kix_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindnext_kix_v31_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindnext_kix_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('pfindnext_kix_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('pfindnext_kix_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindnext_kix_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('pfindnext_kix_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindnext_kix_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('pfindnext_kix_v31_tryfn_value_after', '2026-02-16');
        Observer.Expect('pfindnext_kix_v31_tryfn_value_id', '2');
        Observer.Expect('pfindnext_kix_v31_tryfn_value_count', '3');
        Observer.Verify();
    end;

    // the primary key current; RR.FindSet() and one RR.Next(); FR := RR.KeyIndex(1).FieldIndex(1); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_FindSetNext_KeyIndex_31_AssertError_Assign()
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
        RR.Open(Database::"LT FKZ Stored Row");
        RR.FindSet();
        RR.Next();
        FR := RR.KeyIndex(1).FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('pfindnext_kix_v31_aserr_assign');
        Observer.Observe('pfindnext_kix_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindnext_kix_v31_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindnext_kix_v31_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pfindnext_kix_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindnext_kix_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('pfindnext_kix_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindnext_kix_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('pfindnext_kix_v31_aserr_assign_after', '2026-02-16');
        Observer.Expect('pfindnext_kix_v31_aserr_assign_id', '2');
        Observer.Expect('pfindnext_kix_v31_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // the primary key current; RR.FindSet() and one RR.Next(); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Primary_FindSetNext_KeyRef_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKZ Stored Row");
        RR.FindSet();
        RR.Next();
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pfindnext_krf_v0_tryfn_assign', Ok);
        Observer.Observe('pfindnext_krf_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindnext_krf_v0_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindnext_krf_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('pfindnext_krf_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pfindnext_krf_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindnext_krf_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('pfindnext_krf_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindnext_krf_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pfindnext_krf_v0_tryfn_assign_after', '2026-02-16');
        Observer.Expect('pfindnext_krf_v0_tryfn_assign_id', '2');
        Observer.Expect('pfindnext_krf_v0_tryfn_assign_count', '3');
        Observer.Verify();
    end;

    // the primary key current; RR.FindSet() and one RR.Next(); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Primary_FindSetNext_KeyRef_1_TryFunction_Assign()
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
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKZ Stored Row");
        RR.FindSet();
        RR.Next();
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pfindnext_krf_v1_tryfn_assign', Ok);
        Observer.Observe('pfindnext_krf_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindnext_krf_v1_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindnext_krf_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('pfindnext_krf_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pfindnext_krf_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindnext_krf_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('pfindnext_krf_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindnext_krf_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pfindnext_krf_v1_tryfn_assign_after', '2026-02-16');
        Observer.Expect('pfindnext_krf_v1_tryfn_assign_id', '2');
        Observer.Expect('pfindnext_krf_v1_tryfn_assign_count', '3');
        Observer.Verify();
    end;

    // the primary key current; RR.FindSet() and one RR.Next(); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Primary_FindSetNext_KeyRef_1_TryFunction_Value()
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
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKZ Stored Row");
        RR.FindSet();
        RR.Next();
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pfindnext_krf_v1_tryfn_value', Ok);
        Observer.Observe('pfindnext_krf_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindnext_krf_v1_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindnext_krf_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('pfindnext_krf_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('pfindnext_krf_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindnext_krf_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('pfindnext_krf_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindnext_krf_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('pfindnext_krf_v1_tryfn_value_after', '2026-02-16');
        Observer.Expect('pfindnext_krf_v1_tryfn_value_id', '2');
        Observer.Expect('pfindnext_krf_v1_tryfn_value_count', '3');
        Observer.Verify();
    end;

    // the primary key current; RR.FindSet() and one RR.Next(); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_FindSetNext_KeyRef_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKZ Stored Row");
        RR.FindSet();
        RR.Next();
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('pfindnext_krf_v1_aserr_assign');
        Observer.Observe('pfindnext_krf_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindnext_krf_v1_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindnext_krf_v1_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pfindnext_krf_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindnext_krf_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('pfindnext_krf_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindnext_krf_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('pfindnext_krf_v1_aserr_assign_after', '2026-02-16');
        Observer.Expect('pfindnext_krf_v1_aserr_assign_id', '2');
        Observer.Expect('pfindnext_krf_v1_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // the primary key current; RR.FindSet() and one RR.Next(); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_FindSetNext_KeyRef_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKZ Stored Row");
        RR.FindSet();
        RR.Next();
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('pfindnext_krf_v1_aserr_value');
        Observer.Observe('pfindnext_krf_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindnext_krf_v1_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindnext_krf_v1_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pfindnext_krf_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindnext_krf_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('pfindnext_krf_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindnext_krf_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pfindnext_krf_v1_aserr_value_after', '2026-02-16');
        Observer.Expect('pfindnext_krf_v1_aserr_value_id', '2');
        Observer.Expect('pfindnext_krf_v1_aserr_value_count', '0');
        Observer.Verify();
    end;

    // the primary key current; RR.FindSet() and one RR.Next(); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Primary_FindSetNext_KeyRef_31_AssertError_Value()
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
        RR.Open(Database::"LT FKZ Stored Row");
        RR.FindSet();
        RR.Next();
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('pfindnext_krf_v31_aserr_value');
        Observer.Observe('pfindnext_krf_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pfindnext_krf_v31_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('pfindnext_krf_v31_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pfindnext_krf_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pfindnext_krf_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('pfindnext_krf_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pfindnext_krf_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pfindnext_krf_v31_aserr_value_after', '2026-02-16');
        Observer.Expect('pfindnext_krf_v31_aserr_value_id', '2');
        Observer.Expect('pfindnext_krf_v31_aserr_value_count', '0');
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
        RR.Open(Database::"LT FKZ Stored Key Row");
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

    // ByN current, the key on N; a new record that is not stored (Id 9); FR := RR.KeyIndex(1).FieldIndex(1); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_ByN_NewRecord_KeyIndex_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKZ Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Init();
        RR.Field(2).Value := 9;
        FR := RR.KeyIndex(1).FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nnew_kix_v0_tryfn_value', Ok);
        Observer.Observe('nnew_kix_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nnew_kix_v0_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nnew_kix_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('nnew_kix_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nnew_kix_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nnew_kix_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('nnew_kix_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nnew_kix_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nnew_kix_v0_tryfn_value_after', '');
        Observer.Expect('nnew_kix_v0_tryfn_value_id', '9');
        Observer.Expect('nnew_kix_v0_tryfn_value_count', '3');
        Observer.Verify();
    end;

    // ByN current, the key on N; a new record that is not stored (Id 9); FR := RR.KeyIndex(1).FieldIndex(1); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_NewRecord_KeyIndex_0_AssertError_Assign()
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
        RR.Open(Database::"LT FKZ Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Init();
        RR.Field(2).Value := 9;
        FR := RR.KeyIndex(1).FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('nnew_kix_v0_aserr_assign');
        Observer.Observe('nnew_kix_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nnew_kix_v0_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nnew_kix_v0_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nnew_kix_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nnew_kix_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('nnew_kix_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nnew_kix_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nnew_kix_v0_aserr_assign_after', '');
        Observer.Expect('nnew_kix_v0_aserr_assign_id', '9');
        Observer.Expect('nnew_kix_v0_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // ByN current, the key on N; a new record that is not stored (Id 9); FR := RR.KeyIndex(1).FieldIndex(1); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_NewRecord_KeyIndex_0_AssertError_Value()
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
        RR.Open(Database::"LT FKZ Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Init();
        RR.Field(2).Value := 9;
        FR := RR.KeyIndex(1).FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('nnew_kix_v0_aserr_value');
        Observer.Observe('nnew_kix_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nnew_kix_v0_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nnew_kix_v0_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nnew_kix_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nnew_kix_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('nnew_kix_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nnew_kix_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nnew_kix_v0_aserr_value_after', '');
        Observer.Expect('nnew_kix_v0_aserr_value_id', '9');
        Observer.Expect('nnew_kix_v0_aserr_value_count', '0');
        Observer.Verify();
    end;

    // ByN current, the key on N; a new record that is not stored (Id 9); FR := RR.KeyIndex(1).FieldIndex(1); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_ByN_NewRecord_KeyIndex_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FKZ Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Init();
        RR.Field(2).Value := 9;
        FR := RR.KeyIndex(1).FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nnew_kix_v31_tryfn_assign', Ok);
        Observer.Observe('nnew_kix_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nnew_kix_v31_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nnew_kix_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('nnew_kix_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nnew_kix_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nnew_kix_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('nnew_kix_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nnew_kix_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nnew_kix_v31_tryfn_assign_after', '');
        Observer.Expect('nnew_kix_v31_tryfn_assign_id', '9');
        Observer.Expect('nnew_kix_v31_tryfn_assign_count', '3');
        Observer.Verify();
    end;

    // ByN current, the key on N; a new record that is not stored (Id 9); FR := RR.KeyIndex(1).FieldIndex(1); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_ByN_NewRecord_KeyIndex_31_TryFunction_Value()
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
        RR.Open(Database::"LT FKZ Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Init();
        RR.Field(2).Value := 9;
        FR := RR.KeyIndex(1).FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nnew_kix_v31_tryfn_value', Ok);
        Observer.Observe('nnew_kix_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nnew_kix_v31_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nnew_kix_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('nnew_kix_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nnew_kix_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nnew_kix_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('nnew_kix_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nnew_kix_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nnew_kix_v31_tryfn_value_after', '');
        Observer.Expect('nnew_kix_v31_tryfn_value_id', '9');
        Observer.Expect('nnew_kix_v31_tryfn_value_count', '3');
        Observer.Verify();
    end;

    // ByN current, the key on N; a new record that is not stored (Id 9); FR := RR.KeyIndex(1).FieldIndex(1); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_NewRecord_KeyIndex_31_AssertError_Assign()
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
        RR.Open(Database::"LT FKZ Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Init();
        RR.Field(2).Value := 9;
        FR := RR.KeyIndex(1).FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('nnew_kix_v31_aserr_assign');
        Observer.Observe('nnew_kix_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nnew_kix_v31_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nnew_kix_v31_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nnew_kix_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nnew_kix_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('nnew_kix_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nnew_kix_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nnew_kix_v31_aserr_assign_after', '');
        Observer.Expect('nnew_kix_v31_aserr_assign_id', '9');
        Observer.Expect('nnew_kix_v31_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // ByN current, the key on N; a new record that is not stored (Id 9); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_ByN_NewRecord_KeyRef_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKZ Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Init();
        RR.Field(2).Value := 9;
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nnew_krf_v0_tryfn_assign', Ok);
        Observer.Observe('nnew_krf_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nnew_krf_v0_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nnew_krf_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('nnew_krf_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nnew_krf_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nnew_krf_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('nnew_krf_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nnew_krf_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nnew_krf_v0_tryfn_assign_after', '');
        Observer.Expect('nnew_krf_v0_tryfn_assign_id', '9');
        Observer.Expect('nnew_krf_v0_tryfn_assign_count', '3');
        Observer.Verify();
    end;

    // ByN current, the key on N; a new record that is not stored (Id 9); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_ByN_NewRecord_KeyRef_1_TryFunction_Assign()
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
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKZ Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Init();
        RR.Field(2).Value := 9;
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nnew_krf_v1_tryfn_assign', Ok);
        Observer.Observe('nnew_krf_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nnew_krf_v1_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nnew_krf_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('nnew_krf_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nnew_krf_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nnew_krf_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('nnew_krf_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nnew_krf_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nnew_krf_v1_tryfn_assign_after', '');
        Observer.Expect('nnew_krf_v1_tryfn_assign_id', '9');
        Observer.Expect('nnew_krf_v1_tryfn_assign_count', '3');
        Observer.Verify();
    end;

    // ByN current, the key on N; a new record that is not stored (Id 9); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_ByN_NewRecord_KeyRef_1_TryFunction_Value()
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
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKZ Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Init();
        RR.Field(2).Value := 9;
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nnew_krf_v1_tryfn_value', Ok);
        Observer.Observe('nnew_krf_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nnew_krf_v1_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nnew_krf_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('nnew_krf_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nnew_krf_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nnew_krf_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('nnew_krf_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nnew_krf_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nnew_krf_v1_tryfn_value_after', '');
        Observer.Expect('nnew_krf_v1_tryfn_value_id', '9');
        Observer.Expect('nnew_krf_v1_tryfn_value_count', '3');
        Observer.Verify();
    end;

    // ByN current, the key on N; a new record that is not stored (Id 9); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_NewRecord_KeyRef_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKZ Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Init();
        RR.Field(2).Value := 9;
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('nnew_krf_v1_aserr_assign');
        Observer.Observe('nnew_krf_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nnew_krf_v1_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nnew_krf_v1_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nnew_krf_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nnew_krf_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('nnew_krf_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nnew_krf_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nnew_krf_v1_aserr_assign_after', '');
        Observer.Expect('nnew_krf_v1_aserr_assign_id', '9');
        Observer.Expect('nnew_krf_v1_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // ByN current, the key on N; a new record that is not stored (Id 9); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_NewRecord_KeyRef_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKZ Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Init();
        RR.Field(2).Value := 9;
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('nnew_krf_v1_aserr_value');
        Observer.Observe('nnew_krf_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nnew_krf_v1_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nnew_krf_v1_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nnew_krf_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nnew_krf_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('nnew_krf_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nnew_krf_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nnew_krf_v1_aserr_value_after', '');
        Observer.Expect('nnew_krf_v1_aserr_value_id', '9');
        Observer.Expect('nnew_krf_v1_aserr_value_count', '0');
        Observer.Verify();
    end;

    // ByN current, the key on N; a new record that is not stored (Id 9); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_NewRecord_KeyRef_31_AssertError_Value()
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
        RR.Open(Database::"LT FKZ Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Init();
        RR.Field(2).Value := 9;
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('nnew_krf_v31_aserr_value');
        Observer.Observe('nnew_krf_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nnew_krf_v31_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nnew_krf_v31_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nnew_krf_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nnew_krf_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('nnew_krf_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nnew_krf_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nnew_krf_v31_aserr_value_after', '');
        Observer.Expect('nnew_krf_v31_aserr_value_id', '9');
        Observer.Expect('nnew_krf_v31_aserr_value_count', '0');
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
        RR.Open(Database::"LT FKZ Stored Key Row");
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

    // ByN current, the key on N; a filter on Id and RR.FindFirst(); FR := RR.KeyIndex(1).FieldIndex(1); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_ByN_FindFirst_KeyIndex_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKZ Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.KeyIndex(1).FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nfindfirst_kix_v0_tryfn_value', Ok);
        Observer.Observe('nfindfirst_kix_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindfirst_kix_v0_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindfirst_kix_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('nfindfirst_kix_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nfindfirst_kix_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindfirst_kix_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('nfindfirst_kix_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindfirst_kix_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nfindfirst_kix_v0_tryfn_value_after', '2026-02-16');
        Observer.Expect('nfindfirst_kix_v0_tryfn_value_id', '2');
        Observer.Expect('nfindfirst_kix_v0_tryfn_value_count', '1');
        Observer.Verify();
    end;

    // ByN current, the key on N; a filter on Id and RR.FindFirst(); FR := RR.KeyIndex(1).FieldIndex(1); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_FindFirst_KeyIndex_0_AssertError_Assign()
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
        RR.Open(Database::"LT FKZ Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.KeyIndex(1).FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('nfindfirst_kix_v0_aserr_assign');
        Observer.Observe('nfindfirst_kix_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindfirst_kix_v0_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindfirst_kix_v0_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nfindfirst_kix_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindfirst_kix_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('nfindfirst_kix_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindfirst_kix_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nfindfirst_kix_v0_aserr_assign_after', '2026-02-16');
        Observer.Expect('nfindfirst_kix_v0_aserr_assign_id', '2');
        Observer.Expect('nfindfirst_kix_v0_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // ByN current, the key on N; a filter on Id and RR.FindFirst(); FR := RR.KeyIndex(1).FieldIndex(1); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_FindFirst_KeyIndex_0_AssertError_Value()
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
        RR.Open(Database::"LT FKZ Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.KeyIndex(1).FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('nfindfirst_kix_v0_aserr_value');
        Observer.Observe('nfindfirst_kix_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindfirst_kix_v0_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindfirst_kix_v0_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nfindfirst_kix_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindfirst_kix_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('nfindfirst_kix_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindfirst_kix_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nfindfirst_kix_v0_aserr_value_after', '2026-02-16');
        Observer.Expect('nfindfirst_kix_v0_aserr_value_id', '2');
        Observer.Expect('nfindfirst_kix_v0_aserr_value_count', '0');
        Observer.Verify();
    end;

    // ByN current, the key on N; a filter on Id and RR.FindFirst(); FR := RR.KeyIndex(1).FieldIndex(1); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_ByN_FindFirst_KeyIndex_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FKZ Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.KeyIndex(1).FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nfindfirst_kix_v31_tryfn_assign', Ok);
        Observer.Observe('nfindfirst_kix_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindfirst_kix_v31_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindfirst_kix_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('nfindfirst_kix_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nfindfirst_kix_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindfirst_kix_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('nfindfirst_kix_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindfirst_kix_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nfindfirst_kix_v31_tryfn_assign_after', '2026-02-16');
        Observer.Expect('nfindfirst_kix_v31_tryfn_assign_id', '2');
        Observer.Expect('nfindfirst_kix_v31_tryfn_assign_count', '1');
        Observer.Verify();
    end;

    // ByN current, the key on N; a filter on Id and RR.FindFirst(); FR := RR.KeyIndex(1).FieldIndex(1); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_ByN_FindFirst_KeyIndex_31_TryFunction_Value()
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
        RR.Open(Database::"LT FKZ Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.KeyIndex(1).FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nfindfirst_kix_v31_tryfn_value', Ok);
        Observer.Observe('nfindfirst_kix_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindfirst_kix_v31_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindfirst_kix_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('nfindfirst_kix_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nfindfirst_kix_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindfirst_kix_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('nfindfirst_kix_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindfirst_kix_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nfindfirst_kix_v31_tryfn_value_after', '2026-02-16');
        Observer.Expect('nfindfirst_kix_v31_tryfn_value_id', '2');
        Observer.Expect('nfindfirst_kix_v31_tryfn_value_count', '1');
        Observer.Verify();
    end;

    // ByN current, the key on N; a filter on Id and RR.FindFirst(); FR := RR.KeyIndex(1).FieldIndex(1); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_FindFirst_KeyIndex_31_AssertError_Assign()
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
        RR.Open(Database::"LT FKZ Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.KeyIndex(1).FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('nfindfirst_kix_v31_aserr_assign');
        Observer.Observe('nfindfirst_kix_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindfirst_kix_v31_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindfirst_kix_v31_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nfindfirst_kix_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindfirst_kix_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('nfindfirst_kix_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindfirst_kix_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nfindfirst_kix_v31_aserr_assign_after', '2026-02-16');
        Observer.Expect('nfindfirst_kix_v31_aserr_assign_id', '2');
        Observer.Expect('nfindfirst_kix_v31_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // ByN current, the key on N; a filter on Id and RR.FindFirst(); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_ByN_FindFirst_KeyRef_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKZ Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nfindfirst_krf_v0_tryfn_assign', Ok);
        Observer.Observe('nfindfirst_krf_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindfirst_krf_v0_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindfirst_krf_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('nfindfirst_krf_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nfindfirst_krf_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindfirst_krf_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('nfindfirst_krf_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindfirst_krf_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nfindfirst_krf_v0_tryfn_assign_after', '2026-02-16');
        Observer.Expect('nfindfirst_krf_v0_tryfn_assign_id', '2');
        Observer.Expect('nfindfirst_krf_v0_tryfn_assign_count', '1');
        Observer.Verify();
    end;

    // ByN current, the key on N; a filter on Id and RR.FindFirst(); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_ByN_FindFirst_KeyRef_1_TryFunction_Assign()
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
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKZ Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nfindfirst_krf_v1_tryfn_assign', Ok);
        Observer.Observe('nfindfirst_krf_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindfirst_krf_v1_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindfirst_krf_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('nfindfirst_krf_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nfindfirst_krf_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindfirst_krf_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('nfindfirst_krf_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindfirst_krf_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nfindfirst_krf_v1_tryfn_assign_after', '2026-02-16');
        Observer.Expect('nfindfirst_krf_v1_tryfn_assign_id', '2');
        Observer.Expect('nfindfirst_krf_v1_tryfn_assign_count', '1');
        Observer.Verify();
    end;

    // ByN current, the key on N; a filter on Id and RR.FindFirst(); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_ByN_FindFirst_KeyRef_1_TryFunction_Value()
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
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKZ Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nfindfirst_krf_v1_tryfn_value', Ok);
        Observer.Observe('nfindfirst_krf_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindfirst_krf_v1_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindfirst_krf_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('nfindfirst_krf_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nfindfirst_krf_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindfirst_krf_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('nfindfirst_krf_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindfirst_krf_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nfindfirst_krf_v1_tryfn_value_after', '2026-02-16');
        Observer.Expect('nfindfirst_krf_v1_tryfn_value_id', '2');
        Observer.Expect('nfindfirst_krf_v1_tryfn_value_count', '1');
        Observer.Verify();
    end;

    // ByN current, the key on N; a filter on Id and RR.FindFirst(); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_FindFirst_KeyRef_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKZ Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('nfindfirst_krf_v1_aserr_assign');
        Observer.Observe('nfindfirst_krf_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindfirst_krf_v1_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindfirst_krf_v1_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nfindfirst_krf_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindfirst_krf_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('nfindfirst_krf_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindfirst_krf_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nfindfirst_krf_v1_aserr_assign_after', '2026-02-16');
        Observer.Expect('nfindfirst_krf_v1_aserr_assign_id', '2');
        Observer.Expect('nfindfirst_krf_v1_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // ByN current, the key on N; a filter on Id and RR.FindFirst(); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_FindFirst_KeyRef_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKZ Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('nfindfirst_krf_v1_aserr_value');
        Observer.Observe('nfindfirst_krf_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindfirst_krf_v1_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindfirst_krf_v1_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nfindfirst_krf_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindfirst_krf_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('nfindfirst_krf_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindfirst_krf_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nfindfirst_krf_v1_aserr_value_after', '2026-02-16');
        Observer.Expect('nfindfirst_krf_v1_aserr_value_id', '2');
        Observer.Expect('nfindfirst_krf_v1_aserr_value_count', '0');
        Observer.Verify();
    end;

    // ByN current, the key on N; a filter on Id and RR.FindFirst(); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_FindFirst_KeyRef_31_AssertError_Value()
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
        RR.Open(Database::"LT FKZ Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('nfindfirst_krf_v31_aserr_value');
        Observer.Observe('nfindfirst_krf_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindfirst_krf_v31_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindfirst_krf_v31_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nfindfirst_krf_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindfirst_krf_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('nfindfirst_krf_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindfirst_krf_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nfindfirst_krf_v31_aserr_value_after', '2026-02-16');
        Observer.Expect('nfindfirst_krf_v31_aserr_value_id', '2');
        Observer.Expect('nfindfirst_krf_v31_aserr_value_count', '0');
        Observer.Verify();
    end;

    // State: ByN current, the key on N; Row.Get and RR.GetTable(Row). Reads it, no write.
    [Test]
    procedure State_ByN_Get()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKZ Stored Key Row";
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

    // ByN current, the key on N; Row.Get and RR.GetTable(Row); FR := RR.KeyIndex(1).FieldIndex(1); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_ByN_Get_KeyIndex_0_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKZ Stored Key Row";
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
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nget_kix_v0_tryfn_value', Ok);
        Observer.Observe('nget_kix_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nget_kix_v0_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nget_kix_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('nget_kix_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nget_kix_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nget_kix_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('nget_kix_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nget_kix_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nget_kix_v0_tryfn_value_after', '2026-02-16');
        Observer.Expect('nget_kix_v0_tryfn_value_id', '2');
        Observer.Expect('nget_kix_v0_tryfn_value_count', '3');
        Observer.Verify();
    end;

    // ByN current, the key on N; Row.Get and RR.GetTable(Row); FR := RR.KeyIndex(1).FieldIndex(1); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_Get_KeyIndex_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKZ Stored Key Row";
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
        FR := RR.KeyIndex(1).FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('nget_kix_v0_aserr_assign');
        Observer.Observe('nget_kix_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nget_kix_v0_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nget_kix_v0_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nget_kix_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nget_kix_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('nget_kix_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nget_kix_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nget_kix_v0_aserr_assign_after', '2026-02-16');
        Observer.Expect('nget_kix_v0_aserr_assign_id', '2');
        Observer.Expect('nget_kix_v0_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // ByN current, the key on N; Row.Get and RR.GetTable(Row); FR := RR.KeyIndex(1).FieldIndex(1); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_Get_KeyIndex_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKZ Stored Key Row";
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
        FR := RR.KeyIndex(1).FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('nget_kix_v0_aserr_value');
        Observer.Observe('nget_kix_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nget_kix_v0_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nget_kix_v0_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nget_kix_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nget_kix_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('nget_kix_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nget_kix_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nget_kix_v0_aserr_value_after', '2026-02-16');
        Observer.Expect('nget_kix_v0_aserr_value_id', '2');
        Observer.Expect('nget_kix_v0_aserr_value_count', '0');
        Observer.Verify();
    end;

    // ByN current, the key on N; Row.Get and RR.GetTable(Row); FR := RR.KeyIndex(1).FieldIndex(1); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_ByN_Get_KeyIndex_31_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKZ Stored Key Row";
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
        FR := RR.KeyIndex(1).FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nget_kix_v31_tryfn_assign', Ok);
        Observer.Observe('nget_kix_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nget_kix_v31_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nget_kix_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('nget_kix_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nget_kix_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nget_kix_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('nget_kix_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nget_kix_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nget_kix_v31_tryfn_assign_after', '2026-02-16');
        Observer.Expect('nget_kix_v31_tryfn_assign_id', '2');
        Observer.Expect('nget_kix_v31_tryfn_assign_count', '3');
        Observer.Verify();
    end;

    // ByN current, the key on N; Row.Get and RR.GetTable(Row); FR := RR.KeyIndex(1).FieldIndex(1); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_ByN_Get_KeyIndex_31_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKZ Stored Key Row";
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
        FR := RR.KeyIndex(1).FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nget_kix_v31_tryfn_value', Ok);
        Observer.Observe('nget_kix_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nget_kix_v31_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nget_kix_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('nget_kix_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nget_kix_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nget_kix_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('nget_kix_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nget_kix_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nget_kix_v31_tryfn_value_after', '2026-02-16');
        Observer.Expect('nget_kix_v31_tryfn_value_id', '2');
        Observer.Expect('nget_kix_v31_tryfn_value_count', '3');
        Observer.Verify();
    end;

    // ByN current, the key on N; Row.Get and RR.GetTable(Row); FR := RR.KeyIndex(1).FieldIndex(1); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_Get_KeyIndex_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKZ Stored Key Row";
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
        asserterror FR.Value := X;
        Observer.ObserveError('nget_kix_v31_aserr_assign');
        Observer.Observe('nget_kix_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nget_kix_v31_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nget_kix_v31_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nget_kix_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nget_kix_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('nget_kix_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nget_kix_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nget_kix_v31_aserr_assign_after', '2026-02-16');
        Observer.Expect('nget_kix_v31_aserr_assign_id', '2');
        Observer.Expect('nget_kix_v31_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // ByN current, the key on N; Row.Get and RR.GetTable(Row); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_ByN_Get_KeyRef_0_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKZ Stored Key Row";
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
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nget_krf_v0_tryfn_assign', Ok);
        Observer.Observe('nget_krf_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nget_krf_v0_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nget_krf_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('nget_krf_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nget_krf_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nget_krf_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('nget_krf_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nget_krf_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nget_krf_v0_tryfn_assign_after', '2026-02-16');
        Observer.Expect('nget_krf_v0_tryfn_assign_id', '2');
        Observer.Expect('nget_krf_v0_tryfn_assign_count', '3');
        Observer.Verify();
    end;

    // ByN current, the key on N; Row.Get and RR.GetTable(Row); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_ByN_Get_KeyRef_1_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKZ Stored Key Row";
        RR: RecordRef;
        KR: KeyRef;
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
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nget_krf_v1_tryfn_assign', Ok);
        Observer.Observe('nget_krf_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nget_krf_v1_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nget_krf_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('nget_krf_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nget_krf_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nget_krf_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('nget_krf_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nget_krf_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nget_krf_v1_tryfn_assign_after', '2026-02-16');
        Observer.Expect('nget_krf_v1_tryfn_assign_id', '2');
        Observer.Expect('nget_krf_v1_tryfn_assign_count', '3');
        Observer.Verify();
    end;

    // ByN current, the key on N; Row.Get and RR.GetTable(Row); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_ByN_Get_KeyRef_1_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKZ Stored Key Row";
        RR: RecordRef;
        KR: KeyRef;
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
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nget_krf_v1_tryfn_value', Ok);
        Observer.Observe('nget_krf_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nget_krf_v1_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nget_krf_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('nget_krf_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nget_krf_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nget_krf_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('nget_krf_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nget_krf_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nget_krf_v1_tryfn_value_after', '2026-02-16');
        Observer.Expect('nget_krf_v1_tryfn_value_id', '2');
        Observer.Expect('nget_krf_v1_tryfn_value_count', '3');
        Observer.Verify();
    end;

    // ByN current, the key on N; Row.Get and RR.GetTable(Row); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_Get_KeyRef_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKZ Stored Key Row";
        RR: RecordRef;
        KR: KeyRef;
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
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('nget_krf_v1_aserr_assign');
        Observer.Observe('nget_krf_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nget_krf_v1_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nget_krf_v1_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nget_krf_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nget_krf_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('nget_krf_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nget_krf_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nget_krf_v1_aserr_assign_after', '2026-02-16');
        Observer.Expect('nget_krf_v1_aserr_assign_id', '2');
        Observer.Expect('nget_krf_v1_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // ByN current, the key on N; Row.Get and RR.GetTable(Row); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_Get_KeyRef_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKZ Stored Key Row";
        RR: RecordRef;
        KR: KeyRef;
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
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('nget_krf_v1_aserr_value');
        Observer.Observe('nget_krf_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nget_krf_v1_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nget_krf_v1_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nget_krf_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nget_krf_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('nget_krf_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nget_krf_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nget_krf_v1_aserr_value_after', '2026-02-16');
        Observer.Expect('nget_krf_v1_aserr_value_id', '2');
        Observer.Expect('nget_krf_v1_aserr_value_count', '0');
        Observer.Verify();
    end;

    // ByN current, the key on N; Row.Get and RR.GetTable(Row); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_Get_KeyRef_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKZ Stored Key Row";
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
        asserterror FR.Value(X);
        Observer.ObserveError('nget_krf_v31_aserr_value');
        Observer.Observe('nget_krf_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nget_krf_v31_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nget_krf_v31_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nget_krf_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nget_krf_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('nget_krf_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nget_krf_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nget_krf_v31_aserr_value_after', '2026-02-16');
        Observer.Expect('nget_krf_v31_aserr_value_id', '2');
        Observer.Expect('nget_krf_v31_aserr_value_count', '0');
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
        RR.Open(Database::"LT FKZ Stored Key Row");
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

    // ByN current, the key on N; RR.FindSet() and one RR.Next(); FR := RR.KeyIndex(1).FieldIndex(1); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_ByN_FindSetNext_KeyIndex_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKZ Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.FindSet();
        RR.Next();
        FR := RR.KeyIndex(1).FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nfindnext_kix_v0_tryfn_value', Ok);
        Observer.Observe('nfindnext_kix_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindnext_kix_v0_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindnext_kix_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('nfindnext_kix_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nfindnext_kix_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindnext_kix_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('nfindnext_kix_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindnext_kix_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nfindnext_kix_v0_tryfn_value_after', '2026-01-15');
        Observer.Expect('nfindnext_kix_v0_tryfn_value_id', '1');
        Observer.Expect('nfindnext_kix_v0_tryfn_value_count', '3');
        Observer.Verify();
    end;

    // ByN current, the key on N; RR.FindSet() and one RR.Next(); FR := RR.KeyIndex(1).FieldIndex(1); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_FindSetNext_KeyIndex_0_AssertError_Assign()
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
        RR.Open(Database::"LT FKZ Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.FindSet();
        RR.Next();
        FR := RR.KeyIndex(1).FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('nfindnext_kix_v0_aserr_assign');
        Observer.Observe('nfindnext_kix_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindnext_kix_v0_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindnext_kix_v0_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nfindnext_kix_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindnext_kix_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('nfindnext_kix_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindnext_kix_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nfindnext_kix_v0_aserr_assign_after', '2026-01-15');
        Observer.Expect('nfindnext_kix_v0_aserr_assign_id', '1');
        Observer.Expect('nfindnext_kix_v0_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // ByN current, the key on N; RR.FindSet() and one RR.Next(); FR := RR.KeyIndex(1).FieldIndex(1); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_FindSetNext_KeyIndex_0_AssertError_Value()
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
        RR.Open(Database::"LT FKZ Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.FindSet();
        RR.Next();
        FR := RR.KeyIndex(1).FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('nfindnext_kix_v0_aserr_value');
        Observer.Observe('nfindnext_kix_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindnext_kix_v0_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindnext_kix_v0_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nfindnext_kix_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindnext_kix_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('nfindnext_kix_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindnext_kix_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nfindnext_kix_v0_aserr_value_after', '2026-01-15');
        Observer.Expect('nfindnext_kix_v0_aserr_value_id', '1');
        Observer.Expect('nfindnext_kix_v0_aserr_value_count', '0');
        Observer.Verify();
    end;

    // ByN current, the key on N; RR.FindSet() and one RR.Next(); FR := RR.KeyIndex(1).FieldIndex(1); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_ByN_FindSetNext_KeyIndex_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FKZ Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.FindSet();
        RR.Next();
        FR := RR.KeyIndex(1).FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nfindnext_kix_v31_tryfn_assign', Ok);
        Observer.Observe('nfindnext_kix_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindnext_kix_v31_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindnext_kix_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('nfindnext_kix_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nfindnext_kix_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindnext_kix_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('nfindnext_kix_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindnext_kix_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nfindnext_kix_v31_tryfn_assign_after', '2026-01-15');
        Observer.Expect('nfindnext_kix_v31_tryfn_assign_id', '1');
        Observer.Expect('nfindnext_kix_v31_tryfn_assign_count', '3');
        Observer.Verify();
    end;

    // ByN current, the key on N; RR.FindSet() and one RR.Next(); FR := RR.KeyIndex(1).FieldIndex(1); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_ByN_FindSetNext_KeyIndex_31_TryFunction_Value()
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
        RR.Open(Database::"LT FKZ Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.FindSet();
        RR.Next();
        FR := RR.KeyIndex(1).FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nfindnext_kix_v31_tryfn_value', Ok);
        Observer.Observe('nfindnext_kix_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindnext_kix_v31_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindnext_kix_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('nfindnext_kix_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nfindnext_kix_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindnext_kix_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('nfindnext_kix_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindnext_kix_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nfindnext_kix_v31_tryfn_value_after', '2026-01-15');
        Observer.Expect('nfindnext_kix_v31_tryfn_value_id', '1');
        Observer.Expect('nfindnext_kix_v31_tryfn_value_count', '3');
        Observer.Verify();
    end;

    // ByN current, the key on N; RR.FindSet() and one RR.Next(); FR := RR.KeyIndex(1).FieldIndex(1); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_FindSetNext_KeyIndex_31_AssertError_Assign()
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
        RR.Open(Database::"LT FKZ Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.FindSet();
        RR.Next();
        FR := RR.KeyIndex(1).FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('nfindnext_kix_v31_aserr_assign');
        Observer.Observe('nfindnext_kix_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindnext_kix_v31_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindnext_kix_v31_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nfindnext_kix_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindnext_kix_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('nfindnext_kix_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindnext_kix_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nfindnext_kix_v31_aserr_assign_after', '2026-01-15');
        Observer.Expect('nfindnext_kix_v31_aserr_assign_id', '1');
        Observer.Expect('nfindnext_kix_v31_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // ByN current, the key on N; RR.FindSet() and one RR.Next(); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_ByN_FindSetNext_KeyRef_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKZ Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.FindSet();
        RR.Next();
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nfindnext_krf_v0_tryfn_assign', Ok);
        Observer.Observe('nfindnext_krf_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindnext_krf_v0_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindnext_krf_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('nfindnext_krf_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nfindnext_krf_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindnext_krf_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('nfindnext_krf_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindnext_krf_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nfindnext_krf_v0_tryfn_assign_after', '2026-01-15');
        Observer.Expect('nfindnext_krf_v0_tryfn_assign_id', '1');
        Observer.Expect('nfindnext_krf_v0_tryfn_assign_count', '3');
        Observer.Verify();
    end;

    // ByN current, the key on N; RR.FindSet() and one RR.Next(); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_ByN_FindSetNext_KeyRef_1_TryFunction_Assign()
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
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKZ Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.FindSet();
        RR.Next();
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nfindnext_krf_v1_tryfn_assign', Ok);
        Observer.Observe('nfindnext_krf_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindnext_krf_v1_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindnext_krf_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('nfindnext_krf_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nfindnext_krf_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindnext_krf_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('nfindnext_krf_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindnext_krf_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nfindnext_krf_v1_tryfn_assign_after', '2026-01-15');
        Observer.Expect('nfindnext_krf_v1_tryfn_assign_id', '1');
        Observer.Expect('nfindnext_krf_v1_tryfn_assign_count', '3');
        Observer.Verify();
    end;

    // ByN current, the key on N; RR.FindSet() and one RR.Next(); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_ByN_FindSetNext_KeyRef_1_TryFunction_Value()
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
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKZ Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.FindSet();
        RR.Next();
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nfindnext_krf_v1_tryfn_value', Ok);
        Observer.Observe('nfindnext_krf_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindnext_krf_v1_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindnext_krf_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('nfindnext_krf_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nfindnext_krf_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindnext_krf_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('nfindnext_krf_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindnext_krf_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nfindnext_krf_v1_tryfn_value_after', '2026-01-15');
        Observer.Expect('nfindnext_krf_v1_tryfn_value_id', '1');
        Observer.Expect('nfindnext_krf_v1_tryfn_value_count', '3');
        Observer.Verify();
    end;

    // ByN current, the key on N; RR.FindSet() and one RR.Next(); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_FindSetNext_KeyRef_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKZ Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.FindSet();
        RR.Next();
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('nfindnext_krf_v1_aserr_assign');
        Observer.Observe('nfindnext_krf_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindnext_krf_v1_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindnext_krf_v1_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nfindnext_krf_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindnext_krf_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('nfindnext_krf_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindnext_krf_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nfindnext_krf_v1_aserr_assign_after', '2026-01-15');
        Observer.Expect('nfindnext_krf_v1_aserr_assign_id', '1');
        Observer.Expect('nfindnext_krf_v1_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // ByN current, the key on N; RR.FindSet() and one RR.Next(); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_FindSetNext_KeyRef_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStoredKeyRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKZ Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.FindSet();
        RR.Next();
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('nfindnext_krf_v1_aserr_value');
        Observer.Observe('nfindnext_krf_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindnext_krf_v1_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindnext_krf_v1_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nfindnext_krf_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindnext_krf_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('nfindnext_krf_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindnext_krf_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nfindnext_krf_v1_aserr_value_after', '2026-01-15');
        Observer.Expect('nfindnext_krf_v1_aserr_value_id', '1');
        Observer.Expect('nfindnext_krf_v1_aserr_value_count', '0');
        Observer.Verify();
    end;

    // ByN current, the key on N; RR.FindSet() and one RR.Next(); KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_ByN_FindSetNext_KeyRef_31_AssertError_Value()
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
        RR.Open(Database::"LT FKZ Stored Key Row");
        RR.CurrentKeyIndex(2);
        RR.FindSet();
        RR.Next();
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('nfindnext_krf_v31_aserr_value');
        Observer.Observe('nfindnext_krf_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nfindnext_krf_v31_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('nfindnext_krf_v31_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nfindnext_krf_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nfindnext_krf_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('nfindnext_krf_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nfindnext_krf_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nfindnext_krf_v31_aserr_value_after', '2026-01-15');
        Observer.Expect('nfindnext_krf_v31_aserr_value_id', '1');
        Observer.Expect('nfindnext_krf_v31_aserr_value_count', '0');
        Observer.Verify();
    end;

    // a fresh RR.Open of the empty table; FR := RR.FieldIndex(1); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_FieldIndex_Open_0_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKZ Stored Row");
        FR := RR.FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'fixopen_v0_tryfn_assign', Ok);
        Observer.Observe('fixopen_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('fixopen_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('fixopen_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('fixopen_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('fixopen_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('fixopen_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('fixopen_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('fixopen_v0_tryfn_assign_after', '');
        Observer.Expect('fixopen_v0_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // a fresh RR.Open of the empty table; FR := RR.FieldIndex(1); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_FieldIndex_Open_0_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKZ Stored Row");
        FR := RR.FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'fixopen_v0_tryfn_value', Ok);
        Observer.Observe('fixopen_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('fixopen_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('fixopen_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('fixopen_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('fixopen_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('fixopen_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('fixopen_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('fixopen_v0_tryfn_value_after', '');
        Observer.Expect('fixopen_v0_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // a fresh RR.Open of the empty table; FR := RR.FieldIndex(1); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_FieldIndex_Open_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKZ Stored Row");
        FR := RR.FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('fixopen_v0_aserr_assign');
        Observer.Observe('fixopen_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('fixopen_v0_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('fixopen_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('fixopen_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('fixopen_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('fixopen_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('fixopen_v0_aserr_assign_after', '');
        Observer.Expect('fixopen_v0_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // a fresh RR.Open of the empty table; FR := RR.FieldIndex(1); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_FieldIndex_Open_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKZ Stored Row");
        FR := RR.FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('fixopen_v0_aserr_value');
        Observer.Observe('fixopen_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('fixopen_v0_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('fixopen_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('fixopen_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('fixopen_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('fixopen_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('fixopen_v0_aserr_value_after', '');
        Observer.Expect('fixopen_v0_aserr_value_count', '0');
        Observer.Verify();
    end;

    // a fresh RR.Open of the empty table; FR := RR.FieldIndex(1); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_FieldIndex_Open_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKZ Stored Row");
        FR := RR.FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'fixopen_v1_tryfn_assign', Ok);
        Observer.Observe('fixopen_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('fixopen_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('fixopen_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('fixopen_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('fixopen_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('fixopen_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('fixopen_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('fixopen_v1_tryfn_assign_after', '');
        Observer.Expect('fixopen_v1_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // a fresh RR.Open of the empty table; FR := RR.FieldIndex(1); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_FieldIndex_Open_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKZ Stored Row");
        FR := RR.FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'fixopen_v1_tryfn_value', Ok);
        Observer.Observe('fixopen_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('fixopen_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('fixopen_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('fixopen_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('fixopen_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('fixopen_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('fixopen_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('fixopen_v1_tryfn_value_after', '');
        Observer.Expect('fixopen_v1_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // a fresh RR.Open of the empty table; FR := RR.FieldIndex(1); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_FieldIndex_Open_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKZ Stored Row");
        FR := RR.FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('fixopen_v1_aserr_assign');
        Observer.Observe('fixopen_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('fixopen_v1_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('fixopen_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('fixopen_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('fixopen_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('fixopen_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('fixopen_v1_aserr_assign_after', '');
        Observer.Expect('fixopen_v1_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // a fresh RR.Open of the empty table; FR := RR.FieldIndex(1); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_FieldIndex_Open_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKZ Stored Row");
        FR := RR.FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('fixopen_v1_aserr_value');
        Observer.Observe('fixopen_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('fixopen_v1_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('fixopen_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('fixopen_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('fixopen_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('fixopen_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('fixopen_v1_aserr_value_after', '');
        Observer.Expect('fixopen_v1_aserr_value_count', '0');
        Observer.Verify();
    end;

    // a fresh RR.Open of the empty table; FR := RR.FieldIndex(1); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_FieldIndex_Open_31_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKZ Stored Row");
        FR := RR.FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'fixopen_v31_tryfn_assign', Ok);
        Observer.Observe('fixopen_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('fixopen_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('fixopen_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('fixopen_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('fixopen_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('fixopen_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('fixopen_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('fixopen_v31_tryfn_assign_after', '');
        Observer.Expect('fixopen_v31_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // a fresh RR.Open of the empty table; FR := RR.FieldIndex(1); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_FieldIndex_Open_31_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKZ Stored Row");
        FR := RR.FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'fixopen_v31_tryfn_value', Ok);
        Observer.Observe('fixopen_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('fixopen_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('fixopen_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('fixopen_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('fixopen_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('fixopen_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('fixopen_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('fixopen_v31_tryfn_value_after', '');
        Observer.Expect('fixopen_v31_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // a fresh RR.Open of the empty table; FR := RR.FieldIndex(1); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_FieldIndex_Open_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKZ Stored Row");
        FR := RR.FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('fixopen_v31_aserr_assign');
        Observer.Observe('fixopen_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('fixopen_v31_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('fixopen_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('fixopen_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('fixopen_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('fixopen_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('fixopen_v31_aserr_assign_after', '');
        Observer.Expect('fixopen_v31_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // a fresh RR.Open of the empty table; FR := RR.FieldIndex(1); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_FieldIndex_Open_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKZ Stored Row");
        FR := RR.FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('fixopen_v31_aserr_value');
        Observer.Observe('fixopen_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('fixopen_v31_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('fixopen_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('fixopen_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('fixopen_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('fixopen_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('fixopen_v31_aserr_value_after', '');
        Observer.Expect('fixopen_v31_aserr_value_count', '0');
        Observer.Verify();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); FR := RR.FieldIndex(1); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_FieldIndex_FindFirst_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKZ Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'fixfindfirst_v0_tryfn_assign', Ok);
        Observer.Observe('fixfindfirst_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('fixfindfirst_v0_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('fixfindfirst_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('fixfindfirst_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('fixfindfirst_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('fixfindfirst_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('fixfindfirst_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('fixfindfirst_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('fixfindfirst_v0_tryfn_assign_after', '2026-02-16');
        Observer.Expect('fixfindfirst_v0_tryfn_assign_id', '2');
        Observer.Expect('fixfindfirst_v0_tryfn_assign_count', '1');
        Observer.Verify();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); FR := RR.FieldIndex(1); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_FieldIndex_FindFirst_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKZ Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'fixfindfirst_v0_tryfn_value', Ok);
        Observer.Observe('fixfindfirst_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('fixfindfirst_v0_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('fixfindfirst_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('fixfindfirst_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('fixfindfirst_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('fixfindfirst_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('fixfindfirst_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('fixfindfirst_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('fixfindfirst_v0_tryfn_value_after', '2026-02-16');
        Observer.Expect('fixfindfirst_v0_tryfn_value_id', '2');
        Observer.Expect('fixfindfirst_v0_tryfn_value_count', '1');
        Observer.Verify();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); FR := RR.FieldIndex(1); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_FieldIndex_FindFirst_0_AssertError_Assign()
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
        RR.Open(Database::"LT FKZ Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('fixfindfirst_v0_aserr_assign');
        Observer.Observe('fixfindfirst_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('fixfindfirst_v0_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('fixfindfirst_v0_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('fixfindfirst_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('fixfindfirst_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('fixfindfirst_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('fixfindfirst_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('fixfindfirst_v0_aserr_assign_after', '2026-02-16');
        Observer.Expect('fixfindfirst_v0_aserr_assign_id', '2');
        Observer.Expect('fixfindfirst_v0_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); FR := RR.FieldIndex(1); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_FieldIndex_FindFirst_0_AssertError_Value()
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
        RR.Open(Database::"LT FKZ Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('fixfindfirst_v0_aserr_value');
        Observer.Observe('fixfindfirst_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('fixfindfirst_v0_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('fixfindfirst_v0_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('fixfindfirst_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('fixfindfirst_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('fixfindfirst_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('fixfindfirst_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('fixfindfirst_v0_aserr_value_after', '2026-02-16');
        Observer.Expect('fixfindfirst_v0_aserr_value_id', '2');
        Observer.Expect('fixfindfirst_v0_aserr_value_count', '0');
        Observer.Verify();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); FR := RR.FieldIndex(1); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_FieldIndex_FindFirst_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKZ Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'fixfindfirst_v1_tryfn_assign', Ok);
        Observer.Observe('fixfindfirst_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('fixfindfirst_v1_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('fixfindfirst_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('fixfindfirst_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('fixfindfirst_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('fixfindfirst_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('fixfindfirst_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('fixfindfirst_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('fixfindfirst_v1_tryfn_assign_after', '2026-02-16');
        Observer.Expect('fixfindfirst_v1_tryfn_assign_id', '2');
        Observer.Expect('fixfindfirst_v1_tryfn_assign_count', '1');
        Observer.Verify();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); FR := RR.FieldIndex(1); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_FieldIndex_FindFirst_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKZ Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'fixfindfirst_v1_tryfn_value', Ok);
        Observer.Observe('fixfindfirst_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('fixfindfirst_v1_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('fixfindfirst_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('fixfindfirst_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('fixfindfirst_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('fixfindfirst_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('fixfindfirst_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('fixfindfirst_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('fixfindfirst_v1_tryfn_value_after', '2026-02-16');
        Observer.Expect('fixfindfirst_v1_tryfn_value_id', '2');
        Observer.Expect('fixfindfirst_v1_tryfn_value_count', '1');
        Observer.Verify();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); FR := RR.FieldIndex(1); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_FieldIndex_FindFirst_1_AssertError_Assign()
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
        RR.Open(Database::"LT FKZ Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('fixfindfirst_v1_aserr_assign');
        Observer.Observe('fixfindfirst_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('fixfindfirst_v1_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('fixfindfirst_v1_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('fixfindfirst_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('fixfindfirst_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('fixfindfirst_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('fixfindfirst_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('fixfindfirst_v1_aserr_assign_after', '2026-02-16');
        Observer.Expect('fixfindfirst_v1_aserr_assign_id', '2');
        Observer.Expect('fixfindfirst_v1_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); FR := RR.FieldIndex(1); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_FieldIndex_FindFirst_1_AssertError_Value()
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
        RR.Open(Database::"LT FKZ Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('fixfindfirst_v1_aserr_value');
        Observer.Observe('fixfindfirst_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('fixfindfirst_v1_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('fixfindfirst_v1_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('fixfindfirst_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('fixfindfirst_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('fixfindfirst_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('fixfindfirst_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('fixfindfirst_v1_aserr_value_after', '2026-02-16');
        Observer.Expect('fixfindfirst_v1_aserr_value_id', '2');
        Observer.Expect('fixfindfirst_v1_aserr_value_count', '0');
        Observer.Verify();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); FR := RR.FieldIndex(1); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_FieldIndex_FindFirst_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FKZ Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'fixfindfirst_v31_tryfn_assign', Ok);
        Observer.Observe('fixfindfirst_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('fixfindfirst_v31_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('fixfindfirst_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('fixfindfirst_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('fixfindfirst_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('fixfindfirst_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('fixfindfirst_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('fixfindfirst_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('fixfindfirst_v31_tryfn_assign_after', '2026-02-16');
        Observer.Expect('fixfindfirst_v31_tryfn_assign_id', '2');
        Observer.Expect('fixfindfirst_v31_tryfn_assign_count', '1');
        Observer.Verify();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); FR := RR.FieldIndex(1); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_FieldIndex_FindFirst_31_TryFunction_Value()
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
        RR.Open(Database::"LT FKZ Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'fixfindfirst_v31_tryfn_value', Ok);
        Observer.Observe('fixfindfirst_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('fixfindfirst_v31_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('fixfindfirst_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('fixfindfirst_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('fixfindfirst_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('fixfindfirst_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('fixfindfirst_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('fixfindfirst_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('fixfindfirst_v31_tryfn_value_after', '2026-02-16');
        Observer.Expect('fixfindfirst_v31_tryfn_value_id', '2');
        Observer.Expect('fixfindfirst_v31_tryfn_value_count', '1');
        Observer.Verify();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); FR := RR.FieldIndex(1); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_FieldIndex_FindFirst_31_AssertError_Assign()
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
        RR.Open(Database::"LT FKZ Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('fixfindfirst_v31_aserr_assign');
        Observer.Observe('fixfindfirst_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('fixfindfirst_v31_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('fixfindfirst_v31_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('fixfindfirst_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('fixfindfirst_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('fixfindfirst_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('fixfindfirst_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('fixfindfirst_v31_aserr_assign_after', '2026-02-16');
        Observer.Expect('fixfindfirst_v31_aserr_assign_id', '2');
        Observer.Expect('fixfindfirst_v31_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); FR := RR.FieldIndex(1); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_FieldIndex_FindFirst_31_AssertError_Value()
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
        RR.Open(Database::"LT FKZ Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('fixfindfirst_v31_aserr_value');
        Observer.Observe('fixfindfirst_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('fixfindfirst_v31_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('fixfindfirst_v31_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('fixfindfirst_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('fixfindfirst_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('fixfindfirst_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('fixfindfirst_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('fixfindfirst_v31_aserr_value_after', '2026-02-16');
        Observer.Expect('fixfindfirst_v31_aserr_value_id', '2');
        Observer.Expect('fixfindfirst_v31_aserr_value_count', '0');
        Observer.Verify();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); a first write of 1 by Assign in a used TryFunction; then the same FR; X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Second_FindFirst_0_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        ClearLastError();
        RR.Open(Database::"LT FKZ Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(1);
        X := 1;
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'secfindfirst_v0_tryfn_assign_first', Ok);
        ClearLastError();
        X := 0;
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'secfindfirst_v0_tryfn_assign', Ok);
        Observer.Observe('secfindfirst_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('secfindfirst_v0_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('secfindfirst_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('secfindfirst_v0_tryfn_assign_first_try', 'No');
#if BC28PLUS
        Observer.Expect('secfindfirst_v0_tryfn_assign_first|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('secfindfirst_v0_tryfn_assign_first|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('secfindfirst_v0_tryfn_assign_first|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('secfindfirst_v0_tryfn_assign_first|code', 'Conversion');
#endif
        Observer.Expect('secfindfirst_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('secfindfirst_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('secfindfirst_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('secfindfirst_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('secfindfirst_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('secfindfirst_v0_tryfn_assign_after', '2026-02-16');
        Observer.Expect('secfindfirst_v0_tryfn_assign_id', '2');
        Observer.Expect('secfindfirst_v0_tryfn_assign_count', '1');
        Observer.Verify();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); a first write of 1 by Assign in a used TryFunction; then the same FR; X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Second_FindFirst_0_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        ClearLastError();
        RR.Open(Database::"LT FKZ Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(1);
        X := 1;
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'secfindfirst_v0_tryfn_value_first', Ok);
        ClearLastError();
        X := 0;
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'secfindfirst_v0_tryfn_value', Ok);
        Observer.Observe('secfindfirst_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('secfindfirst_v0_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('secfindfirst_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('secfindfirst_v0_tryfn_value_first_try', 'No');
#if BC28PLUS
        Observer.Expect('secfindfirst_v0_tryfn_value_first|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('secfindfirst_v0_tryfn_value_first|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('secfindfirst_v0_tryfn_value_first|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('secfindfirst_v0_tryfn_value_first|code', 'Conversion');
#endif
        Observer.Expect('secfindfirst_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('secfindfirst_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('secfindfirst_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('secfindfirst_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('secfindfirst_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('secfindfirst_v0_tryfn_value_after', '2026-02-16');
        Observer.Expect('secfindfirst_v0_tryfn_value_id', '2');
        Observer.Expect('secfindfirst_v0_tryfn_value_count', '1');
        Observer.Verify();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); a first write of 1 by Assign in a used TryFunction; then the same FR; X := 0, then FR.Value := X under asserterror in this method.
    [Test]
    procedure Write_Second_FindFirst_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        ClearLastError();
        RR.Open(Database::"LT FKZ Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(1);
        X := 1;
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'secfindfirst_v0_aserr_assign_first', Ok);
        ClearLastError();
        X := 0;
        asserterror FR.Value := X;
        Observer.ObserveError('secfindfirst_v0_aserr_assign');
        Observer.Observe('secfindfirst_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('secfindfirst_v0_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('secfindfirst_v0_aserr_assign_count', Format(RR.Count()));
        Observer.Expect('secfindfirst_v0_aserr_assign_first_try', 'No');
#if BC28PLUS
        Observer.Expect('secfindfirst_v0_aserr_assign_first|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('secfindfirst_v0_aserr_assign_first|code', 'Evaluate:Conversion');
        Observer.Expect('secfindfirst_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('secfindfirst_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('secfindfirst_v0_aserr_assign_first|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('secfindfirst_v0_aserr_assign_first|code', 'Conversion');
        Observer.Expect('secfindfirst_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('secfindfirst_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('secfindfirst_v0_aserr_assign_after', '2026-02-16');
        Observer.Expect('secfindfirst_v0_aserr_assign_id', '2');
        Observer.Expect('secfindfirst_v0_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); a first write of 1 by Assign in a used TryFunction; then the same FR; X := 0, then FR.Value(X) under asserterror in this method.
    [Test]
    procedure Write_Second_FindFirst_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        ClearLastError();
        RR.Open(Database::"LT FKZ Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(1);
        X := 1;
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'secfindfirst_v0_aserr_value_first', Ok);
        ClearLastError();
        X := 0;
        asserterror FR.Value(X);
        Observer.ObserveError('secfindfirst_v0_aserr_value');
        Observer.Observe('secfindfirst_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('secfindfirst_v0_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('secfindfirst_v0_aserr_value_count', Format(RR.Count()));
        Observer.Expect('secfindfirst_v0_aserr_value_first_try', 'No');
#if BC28PLUS
        Observer.Expect('secfindfirst_v0_aserr_value_first|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('secfindfirst_v0_aserr_value_first|code', 'Evaluate:Conversion');
        Observer.Expect('secfindfirst_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('secfindfirst_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('secfindfirst_v0_aserr_value_first|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('secfindfirst_v0_aserr_value_first|code', 'Conversion');
        Observer.Expect('secfindfirst_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('secfindfirst_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('secfindfirst_v0_aserr_value_after', '2026-02-16');
        Observer.Expect('secfindfirst_v0_aserr_value_id', '2');
        Observer.Expect('secfindfirst_v0_aserr_value_count', '0');
        Observer.Verify();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); a first write of 1 by Assign in a used TryFunction; then the same FR; X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Second_FindFirst_1_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        ClearLastError();
        RR.Open(Database::"LT FKZ Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(1);
        X := 1;
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'secfindfirst_v1_tryfn_assign_first', Ok);
        ClearLastError();
        X := 1;
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'secfindfirst_v1_tryfn_assign', Ok);
        Observer.Observe('secfindfirst_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('secfindfirst_v1_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('secfindfirst_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('secfindfirst_v1_tryfn_assign_first_try', 'No');
#if BC28PLUS
        Observer.Expect('secfindfirst_v1_tryfn_assign_first|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('secfindfirst_v1_tryfn_assign_first|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('secfindfirst_v1_tryfn_assign_first|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('secfindfirst_v1_tryfn_assign_first|code', 'Conversion');
#endif
        Observer.Expect('secfindfirst_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('secfindfirst_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('secfindfirst_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('secfindfirst_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('secfindfirst_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('secfindfirst_v1_tryfn_assign_after', '2026-02-16');
        Observer.Expect('secfindfirst_v1_tryfn_assign_id', '2');
        Observer.Expect('secfindfirst_v1_tryfn_assign_count', '1');
        Observer.Verify();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); a first write of 1 by Assign in a used TryFunction; then the same FR; X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Second_FindFirst_1_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        ClearLastError();
        RR.Open(Database::"LT FKZ Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(1);
        X := 1;
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'secfindfirst_v1_tryfn_value_first', Ok);
        ClearLastError();
        X := 1;
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'secfindfirst_v1_tryfn_value', Ok);
        Observer.Observe('secfindfirst_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('secfindfirst_v1_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('secfindfirst_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('secfindfirst_v1_tryfn_value_first_try', 'No');
#if BC28PLUS
        Observer.Expect('secfindfirst_v1_tryfn_value_first|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('secfindfirst_v1_tryfn_value_first|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('secfindfirst_v1_tryfn_value_first|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('secfindfirst_v1_tryfn_value_first|code', 'Conversion');
#endif
        Observer.Expect('secfindfirst_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('secfindfirst_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('secfindfirst_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('secfindfirst_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('secfindfirst_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('secfindfirst_v1_tryfn_value_after', '2026-02-16');
        Observer.Expect('secfindfirst_v1_tryfn_value_id', '2');
        Observer.Expect('secfindfirst_v1_tryfn_value_count', '1');
        Observer.Verify();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); a first write of 1 by Assign in a used TryFunction; then the same FR; X := 1, then FR.Value := X under asserterror in this method.
    [Test]
    procedure Write_Second_FindFirst_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        ClearLastError();
        RR.Open(Database::"LT FKZ Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(1);
        X := 1;
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'secfindfirst_v1_aserr_assign_first', Ok);
        ClearLastError();
        X := 1;
        asserterror FR.Value := X;
        Observer.ObserveError('secfindfirst_v1_aserr_assign');
        Observer.Observe('secfindfirst_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('secfindfirst_v1_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('secfindfirst_v1_aserr_assign_count', Format(RR.Count()));
        Observer.Expect('secfindfirst_v1_aserr_assign_first_try', 'No');
#if BC28PLUS
        Observer.Expect('secfindfirst_v1_aserr_assign_first|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('secfindfirst_v1_aserr_assign_first|code', 'Evaluate:Conversion');
        Observer.Expect('secfindfirst_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('secfindfirst_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('secfindfirst_v1_aserr_assign_first|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('secfindfirst_v1_aserr_assign_first|code', 'Conversion');
        Observer.Expect('secfindfirst_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('secfindfirst_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('secfindfirst_v1_aserr_assign_after', '2026-02-16');
        Observer.Expect('secfindfirst_v1_aserr_assign_id', '2');
        Observer.Expect('secfindfirst_v1_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); a first write of 1 by Assign in a used TryFunction; then the same FR; X := 1, then FR.Value(X) under asserterror in this method.
    [Test]
    procedure Write_Second_FindFirst_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        ClearLastError();
        RR.Open(Database::"LT FKZ Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(1);
        X := 1;
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'secfindfirst_v1_aserr_value_first', Ok);
        ClearLastError();
        X := 1;
        asserterror FR.Value(X);
        Observer.ObserveError('secfindfirst_v1_aserr_value');
        Observer.Observe('secfindfirst_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('secfindfirst_v1_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('secfindfirst_v1_aserr_value_count', Format(RR.Count()));
        Observer.Expect('secfindfirst_v1_aserr_value_first_try', 'No');
#if BC28PLUS
        Observer.Expect('secfindfirst_v1_aserr_value_first|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('secfindfirst_v1_aserr_value_first|code', 'Evaluate:Conversion');
        Observer.Expect('secfindfirst_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('secfindfirst_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('secfindfirst_v1_aserr_value_first|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('secfindfirst_v1_aserr_value_first|code', 'Conversion');
        Observer.Expect('secfindfirst_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('secfindfirst_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('secfindfirst_v1_aserr_value_after', '2026-02-16');
        Observer.Expect('secfindfirst_v1_aserr_value_id', '2');
        Observer.Expect('secfindfirst_v1_aserr_value_count', '0');
        Observer.Verify();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); a first write of 1 by Assign in a used TryFunction; then the same FR; X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Second_FindFirst_31_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        ClearLastError();
        RR.Open(Database::"LT FKZ Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(1);
        X := 1;
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'secfindfirst_v31_tryfn_assign_first', Ok);
        ClearLastError();
        X := 31;
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'secfindfirst_v31_tryfn_assign', Ok);
        Observer.Observe('secfindfirst_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('secfindfirst_v31_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('secfindfirst_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('secfindfirst_v31_tryfn_assign_first_try', 'No');
#if BC28PLUS
        Observer.Expect('secfindfirst_v31_tryfn_assign_first|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('secfindfirst_v31_tryfn_assign_first|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('secfindfirst_v31_tryfn_assign_first|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('secfindfirst_v31_tryfn_assign_first|code', 'Conversion');
#endif
        Observer.Expect('secfindfirst_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('secfindfirst_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('secfindfirst_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('secfindfirst_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('secfindfirst_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('secfindfirst_v31_tryfn_assign_after', '2026-02-16');
        Observer.Expect('secfindfirst_v31_tryfn_assign_id', '2');
        Observer.Expect('secfindfirst_v31_tryfn_assign_count', '1');
        Observer.Verify();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); a first write of 1 by Assign in a used TryFunction; then the same FR; X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Second_FindFirst_31_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        ClearLastError();
        RR.Open(Database::"LT FKZ Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(1);
        X := 1;
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'secfindfirst_v31_tryfn_value_first', Ok);
        ClearLastError();
        X := 31;
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'secfindfirst_v31_tryfn_value', Ok);
        Observer.Observe('secfindfirst_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('secfindfirst_v31_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('secfindfirst_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('secfindfirst_v31_tryfn_value_first_try', 'No');
#if BC28PLUS
        Observer.Expect('secfindfirst_v31_tryfn_value_first|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('secfindfirst_v31_tryfn_value_first|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('secfindfirst_v31_tryfn_value_first|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('secfindfirst_v31_tryfn_value_first|code', 'Conversion');
#endif
        Observer.Expect('secfindfirst_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('secfindfirst_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('secfindfirst_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('secfindfirst_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('secfindfirst_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('secfindfirst_v31_tryfn_value_after', '2026-02-16');
        Observer.Expect('secfindfirst_v31_tryfn_value_id', '2');
        Observer.Expect('secfindfirst_v31_tryfn_value_count', '1');
        Observer.Verify();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); a first write of 1 by Assign in a used TryFunction; then the same FR; X := 31, then FR.Value := X under asserterror in this method.
    [Test]
    procedure Write_Second_FindFirst_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        ClearLastError();
        RR.Open(Database::"LT FKZ Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(1);
        X := 1;
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'secfindfirst_v31_aserr_assign_first', Ok);
        ClearLastError();
        X := 31;
        asserterror FR.Value := X;
        Observer.ObserveError('secfindfirst_v31_aserr_assign');
        Observer.Observe('secfindfirst_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('secfindfirst_v31_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('secfindfirst_v31_aserr_assign_count', Format(RR.Count()));
        Observer.Expect('secfindfirst_v31_aserr_assign_first_try', 'No');
#if BC28PLUS
        Observer.Expect('secfindfirst_v31_aserr_assign_first|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('secfindfirst_v31_aserr_assign_first|code', 'Evaluate:Conversion');
        Observer.Expect('secfindfirst_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('secfindfirst_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('secfindfirst_v31_aserr_assign_first|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('secfindfirst_v31_aserr_assign_first|code', 'Conversion');
        Observer.Expect('secfindfirst_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('secfindfirst_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('secfindfirst_v31_aserr_assign_after', '2026-02-16');
        Observer.Expect('secfindfirst_v31_aserr_assign_id', '2');
        Observer.Expect('secfindfirst_v31_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // the primary key current; a filter on Id and RR.FindFirst(); a first write of 1 by Assign in a used TryFunction; then the same FR; X := 31, then FR.Value(X) under asserterror in this method.
    [Test]
    procedure Write_Second_FindFirst_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStoredRows();
        ClearLastError();
        RR.Open(Database::"LT FKZ Stored Row");
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(1);
        X := 1;
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'secfindfirst_v31_aserr_value_first', Ok);
        ClearLastError();
        X := 31;
        asserterror FR.Value(X);
        Observer.ObserveError('secfindfirst_v31_aserr_value');
        Observer.Observe('secfindfirst_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('secfindfirst_v31_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('secfindfirst_v31_aserr_value_count', Format(RR.Count()));
        Observer.Expect('secfindfirst_v31_aserr_value_first_try', 'No');
#if BC28PLUS
        Observer.Expect('secfindfirst_v31_aserr_value_first|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('secfindfirst_v31_aserr_value_first|code', 'Evaluate:Conversion');
        Observer.Expect('secfindfirst_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('secfindfirst_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('secfindfirst_v31_aserr_value_first|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('secfindfirst_v31_aserr_value_first|code', 'Conversion');
        Observer.Expect('secfindfirst_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('secfindfirst_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('secfindfirst_v31_aserr_value_after', '2026-02-16');
        Observer.Expect('secfindfirst_v31_aserr_value_id', '2');
        Observer.Expect('secfindfirst_v31_aserr_value_count', '0');
        Observer.Verify();
    end;

    // State: the primary key current; FR := RR.Field(1) right after RR.Open; then a filter on Id and RR.FindFirst(). Reads it, no write.
    [Test]
    procedure State_Early_FindFirst()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Initialize();
        InsertStoredRows();
        RR.Open(Database::"LT FKZ Stored Row");
        FR := RR.Field(1);
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        ObserveState(Observer, RR, 'earlyfindfirst');
        Observer.Observe('earlyfindfirst_early', Format(FR.Value, 0, 9));
        Observer.Expect('earlyfindfirst_keyindex', '1');
        Observer.Expect('earlyfindfirst_key', 'D2');
        Observer.Expect('earlyfindfirst_filters', 'Id: 2');
        Observer.Expect('earlyfindfirst_f1', '2026-02-16');
        Observer.Expect('earlyfindfirst_f2', '2');
        Observer.Expect('earlyfindfirst_f3', '30');
        Observer.Expect('earlyfindfirst_count', '1');
        Observer.Expect('earlyfindfirst_early', '2026-02-16');
        Observer.Verify();
    end;

    // the primary key current; FR := RR.Field(1) right after RR.Open; then a filter on Id and RR.FindFirst(); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Early_FindFirst_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKZ Stored Row");
        FR := RR.Field(1);
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'earlyfindfirst_v0_tryfn_assign', Ok);
        Observer.Observe('earlyfindfirst_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('earlyfindfirst_v0_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('earlyfindfirst_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('earlyfindfirst_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('earlyfindfirst_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('earlyfindfirst_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('earlyfindfirst_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('earlyfindfirst_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('earlyfindfirst_v0_tryfn_assign_after', '2026-02-16');
        Observer.Expect('earlyfindfirst_v0_tryfn_assign_id', '2');
        Observer.Expect('earlyfindfirst_v0_tryfn_assign_count', '1');
        Observer.Verify();
    end;

    // the primary key current; FR := RR.Field(1) right after RR.Open; then a filter on Id and RR.FindFirst(); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Early_FindFirst_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKZ Stored Row");
        FR := RR.Field(1);
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'earlyfindfirst_v0_tryfn_value', Ok);
        Observer.Observe('earlyfindfirst_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('earlyfindfirst_v0_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('earlyfindfirst_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('earlyfindfirst_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('earlyfindfirst_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('earlyfindfirst_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('earlyfindfirst_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('earlyfindfirst_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('earlyfindfirst_v0_tryfn_value_after', '2026-02-16');
        Observer.Expect('earlyfindfirst_v0_tryfn_value_id', '2');
        Observer.Expect('earlyfindfirst_v0_tryfn_value_count', '1');
        Observer.Verify();
    end;

    // the primary key current; FR := RR.Field(1) right after RR.Open; then a filter on Id and RR.FindFirst(); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Early_FindFirst_0_AssertError_Assign()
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
        RR.Open(Database::"LT FKZ Stored Row");
        FR := RR.Field(1);
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        asserterror FR.Value := X;
        Observer.ObserveError('earlyfindfirst_v0_aserr_assign');
        Observer.Observe('earlyfindfirst_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('earlyfindfirst_v0_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('earlyfindfirst_v0_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('earlyfindfirst_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('earlyfindfirst_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('earlyfindfirst_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('earlyfindfirst_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('earlyfindfirst_v0_aserr_assign_after', '2026-02-16');
        Observer.Expect('earlyfindfirst_v0_aserr_assign_id', '2');
        Observer.Expect('earlyfindfirst_v0_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // the primary key current; FR := RR.Field(1) right after RR.Open; then a filter on Id and RR.FindFirst(); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Early_FindFirst_0_AssertError_Value()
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
        RR.Open(Database::"LT FKZ Stored Row");
        FR := RR.Field(1);
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        asserterror FR.Value(X);
        Observer.ObserveError('earlyfindfirst_v0_aserr_value');
        Observer.Observe('earlyfindfirst_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('earlyfindfirst_v0_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('earlyfindfirst_v0_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('earlyfindfirst_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('earlyfindfirst_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('earlyfindfirst_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('earlyfindfirst_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('earlyfindfirst_v0_aserr_value_after', '2026-02-16');
        Observer.Expect('earlyfindfirst_v0_aserr_value_id', '2');
        Observer.Expect('earlyfindfirst_v0_aserr_value_count', '0');
        Observer.Verify();
    end;

    // the primary key current; FR := RR.Field(1) right after RR.Open; then a filter on Id and RR.FindFirst(); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Early_FindFirst_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKZ Stored Row");
        FR := RR.Field(1);
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'earlyfindfirst_v1_tryfn_assign', Ok);
        Observer.Observe('earlyfindfirst_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('earlyfindfirst_v1_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('earlyfindfirst_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('earlyfindfirst_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('earlyfindfirst_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('earlyfindfirst_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('earlyfindfirst_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('earlyfindfirst_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('earlyfindfirst_v1_tryfn_assign_after', '2026-02-16');
        Observer.Expect('earlyfindfirst_v1_tryfn_assign_id', '2');
        Observer.Expect('earlyfindfirst_v1_tryfn_assign_count', '1');
        Observer.Verify();
    end;

    // the primary key current; FR := RR.Field(1) right after RR.Open; then a filter on Id and RR.FindFirst(); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Early_FindFirst_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKZ Stored Row");
        FR := RR.Field(1);
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'earlyfindfirst_v1_tryfn_value', Ok);
        Observer.Observe('earlyfindfirst_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('earlyfindfirst_v1_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('earlyfindfirst_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('earlyfindfirst_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('earlyfindfirst_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('earlyfindfirst_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('earlyfindfirst_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('earlyfindfirst_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('earlyfindfirst_v1_tryfn_value_after', '2026-02-16');
        Observer.Expect('earlyfindfirst_v1_tryfn_value_id', '2');
        Observer.Expect('earlyfindfirst_v1_tryfn_value_count', '1');
        Observer.Verify();
    end;

    // the primary key current; FR := RR.Field(1) right after RR.Open; then a filter on Id and RR.FindFirst(); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Early_FindFirst_1_AssertError_Assign()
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
        RR.Open(Database::"LT FKZ Stored Row");
        FR := RR.Field(1);
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        asserterror FR.Value := X;
        Observer.ObserveError('earlyfindfirst_v1_aserr_assign');
        Observer.Observe('earlyfindfirst_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('earlyfindfirst_v1_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('earlyfindfirst_v1_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('earlyfindfirst_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('earlyfindfirst_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('earlyfindfirst_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('earlyfindfirst_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('earlyfindfirst_v1_aserr_assign_after', '2026-02-16');
        Observer.Expect('earlyfindfirst_v1_aserr_assign_id', '2');
        Observer.Expect('earlyfindfirst_v1_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // the primary key current; FR := RR.Field(1) right after RR.Open; then a filter on Id and RR.FindFirst(); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Early_FindFirst_1_AssertError_Value()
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
        RR.Open(Database::"LT FKZ Stored Row");
        FR := RR.Field(1);
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        asserterror FR.Value(X);
        Observer.ObserveError('earlyfindfirst_v1_aserr_value');
        Observer.Observe('earlyfindfirst_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('earlyfindfirst_v1_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('earlyfindfirst_v1_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('earlyfindfirst_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('earlyfindfirst_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('earlyfindfirst_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('earlyfindfirst_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('earlyfindfirst_v1_aserr_value_after', '2026-02-16');
        Observer.Expect('earlyfindfirst_v1_aserr_value_id', '2');
        Observer.Expect('earlyfindfirst_v1_aserr_value_count', '0');
        Observer.Verify();
    end;

    // the primary key current; FR := RR.Field(1) right after RR.Open; then a filter on Id and RR.FindFirst(); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Early_FindFirst_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FKZ Stored Row");
        FR := RR.Field(1);
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'earlyfindfirst_v31_tryfn_assign', Ok);
        Observer.Observe('earlyfindfirst_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('earlyfindfirst_v31_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('earlyfindfirst_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('earlyfindfirst_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('earlyfindfirst_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('earlyfindfirst_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('earlyfindfirst_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('earlyfindfirst_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('earlyfindfirst_v31_tryfn_assign_after', '2026-02-16');
        Observer.Expect('earlyfindfirst_v31_tryfn_assign_id', '2');
        Observer.Expect('earlyfindfirst_v31_tryfn_assign_count', '1');
        Observer.Verify();
    end;

    // the primary key current; FR := RR.Field(1) right after RR.Open; then a filter on Id and RR.FindFirst(); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Early_FindFirst_31_TryFunction_Value()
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
        RR.Open(Database::"LT FKZ Stored Row");
        FR := RR.Field(1);
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'earlyfindfirst_v31_tryfn_value', Ok);
        Observer.Observe('earlyfindfirst_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('earlyfindfirst_v31_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('earlyfindfirst_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('earlyfindfirst_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('earlyfindfirst_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('earlyfindfirst_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('earlyfindfirst_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('earlyfindfirst_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('earlyfindfirst_v31_tryfn_value_after', '2026-02-16');
        Observer.Expect('earlyfindfirst_v31_tryfn_value_id', '2');
        Observer.Expect('earlyfindfirst_v31_tryfn_value_count', '1');
        Observer.Verify();
    end;

    // the primary key current; FR := RR.Field(1) right after RR.Open; then a filter on Id and RR.FindFirst(); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Early_FindFirst_31_AssertError_Assign()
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
        RR.Open(Database::"LT FKZ Stored Row");
        FR := RR.Field(1);
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        asserterror FR.Value := X;
        Observer.ObserveError('earlyfindfirst_v31_aserr_assign');
        Observer.Observe('earlyfindfirst_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('earlyfindfirst_v31_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('earlyfindfirst_v31_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('earlyfindfirst_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('earlyfindfirst_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('earlyfindfirst_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('earlyfindfirst_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('earlyfindfirst_v31_aserr_assign_after', '2026-02-16');
        Observer.Expect('earlyfindfirst_v31_aserr_assign_id', '2');
        Observer.Expect('earlyfindfirst_v31_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // the primary key current; FR := RR.Field(1) right after RR.Open; then a filter on Id and RR.FindFirst(); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Early_FindFirst_31_AssertError_Value()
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
        RR.Open(Database::"LT FKZ Stored Row");
        FR := RR.Field(1);
        RR.Field(2).SetRange(2);
        RR.FindFirst();
        asserterror FR.Value(X);
        Observer.ObserveError('earlyfindfirst_v31_aserr_value');
        Observer.Observe('earlyfindfirst_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('earlyfindfirst_v31_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('earlyfindfirst_v31_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('earlyfindfirst_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('earlyfindfirst_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('earlyfindfirst_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('earlyfindfirst_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('earlyfindfirst_v31_aserr_value_after', '2026-02-16');
        Observer.Expect('earlyfindfirst_v31_aserr_value_id', '2');
        Observer.Expect('earlyfindfirst_v31_aserr_value_count', '0');
        Observer.Verify();
    end;

    // State: the primary key current; FR := RR.Field(1) right after RR.Open; then RR.FindSet() and one RR.Next(). Reads it, no write.
    [Test]
    procedure State_Early_FindSetNext()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Initialize();
        InsertStoredRows();
        RR.Open(Database::"LT FKZ Stored Row");
        FR := RR.Field(1);
        RR.FindSet();
        RR.Next();
        ObserveState(Observer, RR, 'earlyfindnext');
        Observer.Observe('earlyfindnext_early', Format(FR.Value, 0, 9));
        Observer.Expect('earlyfindnext_keyindex', '1');
        Observer.Expect('earlyfindnext_key', 'D2');
        Observer.Expect('earlyfindnext_filters', '');
        Observer.Expect('earlyfindnext_f1', '2026-02-16');
        Observer.Expect('earlyfindnext_f2', '2');
        Observer.Expect('earlyfindnext_f3', '30');
        Observer.Expect('earlyfindnext_count', '3');
        Observer.Expect('earlyfindnext_early', '2026-02-16');
        Observer.Verify();
    end;

    // the primary key current; FR := RR.Field(1) right after RR.Open; then RR.FindSet() and one RR.Next(); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Early_FindSetNext_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKZ Stored Row");
        FR := RR.Field(1);
        RR.FindSet();
        RR.Next();
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'earlyfindnext_v0_tryfn_assign', Ok);
        Observer.Observe('earlyfindnext_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('earlyfindnext_v0_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('earlyfindnext_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('earlyfindnext_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('earlyfindnext_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('earlyfindnext_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('earlyfindnext_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('earlyfindnext_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('earlyfindnext_v0_tryfn_assign_after', '2026-02-16');
        Observer.Expect('earlyfindnext_v0_tryfn_assign_id', '2');
        Observer.Expect('earlyfindnext_v0_tryfn_assign_count', '3');
        Observer.Verify();
    end;

    // the primary key current; FR := RR.Field(1) right after RR.Open; then RR.FindSet() and one RR.Next(); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Early_FindSetNext_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKZ Stored Row");
        FR := RR.Field(1);
        RR.FindSet();
        RR.Next();
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'earlyfindnext_v0_tryfn_value', Ok);
        Observer.Observe('earlyfindnext_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('earlyfindnext_v0_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('earlyfindnext_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('earlyfindnext_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('earlyfindnext_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('earlyfindnext_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('earlyfindnext_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('earlyfindnext_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('earlyfindnext_v0_tryfn_value_after', '2026-02-16');
        Observer.Expect('earlyfindnext_v0_tryfn_value_id', '2');
        Observer.Expect('earlyfindnext_v0_tryfn_value_count', '3');
        Observer.Verify();
    end;

    // the primary key current; FR := RR.Field(1) right after RR.Open; then RR.FindSet() and one RR.Next(); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Early_FindSetNext_0_AssertError_Assign()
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
        RR.Open(Database::"LT FKZ Stored Row");
        FR := RR.Field(1);
        RR.FindSet();
        RR.Next();
        asserterror FR.Value := X;
        Observer.ObserveError('earlyfindnext_v0_aserr_assign');
        Observer.Observe('earlyfindnext_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('earlyfindnext_v0_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('earlyfindnext_v0_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('earlyfindnext_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('earlyfindnext_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('earlyfindnext_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('earlyfindnext_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('earlyfindnext_v0_aserr_assign_after', '2026-02-16');
        Observer.Expect('earlyfindnext_v0_aserr_assign_id', '2');
        Observer.Expect('earlyfindnext_v0_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // the primary key current; FR := RR.Field(1) right after RR.Open; then RR.FindSet() and one RR.Next(); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Early_FindSetNext_0_AssertError_Value()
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
        RR.Open(Database::"LT FKZ Stored Row");
        FR := RR.Field(1);
        RR.FindSet();
        RR.Next();
        asserterror FR.Value(X);
        Observer.ObserveError('earlyfindnext_v0_aserr_value');
        Observer.Observe('earlyfindnext_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('earlyfindnext_v0_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('earlyfindnext_v0_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('earlyfindnext_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('earlyfindnext_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('earlyfindnext_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('earlyfindnext_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('earlyfindnext_v0_aserr_value_after', '2026-02-16');
        Observer.Expect('earlyfindnext_v0_aserr_value_id', '2');
        Observer.Expect('earlyfindnext_v0_aserr_value_count', '0');
        Observer.Verify();
    end;

    // the primary key current; FR := RR.Field(1) right after RR.Open; then RR.FindSet() and one RR.Next(); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Early_FindSetNext_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKZ Stored Row");
        FR := RR.Field(1);
        RR.FindSet();
        RR.Next();
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'earlyfindnext_v1_tryfn_assign', Ok);
        Observer.Observe('earlyfindnext_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('earlyfindnext_v1_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('earlyfindnext_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('earlyfindnext_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('earlyfindnext_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('earlyfindnext_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('earlyfindnext_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('earlyfindnext_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('earlyfindnext_v1_tryfn_assign_after', '2026-02-16');
        Observer.Expect('earlyfindnext_v1_tryfn_assign_id', '2');
        Observer.Expect('earlyfindnext_v1_tryfn_assign_count', '3');
        Observer.Verify();
    end;

    // the primary key current; FR := RR.Field(1) right after RR.Open; then RR.FindSet() and one RR.Next(); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Early_FindSetNext_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKZ Stored Row");
        FR := RR.Field(1);
        RR.FindSet();
        RR.Next();
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'earlyfindnext_v1_tryfn_value', Ok);
        Observer.Observe('earlyfindnext_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('earlyfindnext_v1_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('earlyfindnext_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('earlyfindnext_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('earlyfindnext_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('earlyfindnext_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('earlyfindnext_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('earlyfindnext_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('earlyfindnext_v1_tryfn_value_after', '2026-02-16');
        Observer.Expect('earlyfindnext_v1_tryfn_value_id', '2');
        Observer.Expect('earlyfindnext_v1_tryfn_value_count', '3');
        Observer.Verify();
    end;

    // the primary key current; FR := RR.Field(1) right after RR.Open; then RR.FindSet() and one RR.Next(); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Early_FindSetNext_1_AssertError_Assign()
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
        RR.Open(Database::"LT FKZ Stored Row");
        FR := RR.Field(1);
        RR.FindSet();
        RR.Next();
        asserterror FR.Value := X;
        Observer.ObserveError('earlyfindnext_v1_aserr_assign');
        Observer.Observe('earlyfindnext_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('earlyfindnext_v1_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('earlyfindnext_v1_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('earlyfindnext_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('earlyfindnext_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('earlyfindnext_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('earlyfindnext_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('earlyfindnext_v1_aserr_assign_after', '2026-02-16');
        Observer.Expect('earlyfindnext_v1_aserr_assign_id', '2');
        Observer.Expect('earlyfindnext_v1_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // the primary key current; FR := RR.Field(1) right after RR.Open; then RR.FindSet() and one RR.Next(); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Early_FindSetNext_1_AssertError_Value()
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
        RR.Open(Database::"LT FKZ Stored Row");
        FR := RR.Field(1);
        RR.FindSet();
        RR.Next();
        asserterror FR.Value(X);
        Observer.ObserveError('earlyfindnext_v1_aserr_value');
        Observer.Observe('earlyfindnext_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('earlyfindnext_v1_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('earlyfindnext_v1_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('earlyfindnext_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('earlyfindnext_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('earlyfindnext_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('earlyfindnext_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('earlyfindnext_v1_aserr_value_after', '2026-02-16');
        Observer.Expect('earlyfindnext_v1_aserr_value_id', '2');
        Observer.Expect('earlyfindnext_v1_aserr_value_count', '0');
        Observer.Verify();
    end;

    // the primary key current; FR := RR.Field(1) right after RR.Open; then RR.FindSet() and one RR.Next(); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Early_FindSetNext_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FKZ Stored Row");
        FR := RR.Field(1);
        RR.FindSet();
        RR.Next();
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'earlyfindnext_v31_tryfn_assign', Ok);
        Observer.Observe('earlyfindnext_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('earlyfindnext_v31_tryfn_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('earlyfindnext_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('earlyfindnext_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('earlyfindnext_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('earlyfindnext_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('earlyfindnext_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('earlyfindnext_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('earlyfindnext_v31_tryfn_assign_after', '2026-02-16');
        Observer.Expect('earlyfindnext_v31_tryfn_assign_id', '2');
        Observer.Expect('earlyfindnext_v31_tryfn_assign_count', '3');
        Observer.Verify();
    end;

    // the primary key current; FR := RR.Field(1) right after RR.Open; then RR.FindSet() and one RR.Next(); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Early_FindSetNext_31_TryFunction_Value()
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
        RR.Open(Database::"LT FKZ Stored Row");
        FR := RR.Field(1);
        RR.FindSet();
        RR.Next();
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'earlyfindnext_v31_tryfn_value', Ok);
        Observer.Observe('earlyfindnext_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('earlyfindnext_v31_tryfn_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('earlyfindnext_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('earlyfindnext_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('earlyfindnext_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('earlyfindnext_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('earlyfindnext_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('earlyfindnext_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('earlyfindnext_v31_tryfn_value_after', '2026-02-16');
        Observer.Expect('earlyfindnext_v31_tryfn_value_id', '2');
        Observer.Expect('earlyfindnext_v31_tryfn_value_count', '3');
        Observer.Verify();
    end;

    // the primary key current; FR := RR.Field(1) right after RR.Open; then RR.FindSet() and one RR.Next(); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Early_FindSetNext_31_AssertError_Assign()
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
        RR.Open(Database::"LT FKZ Stored Row");
        FR := RR.Field(1);
        RR.FindSet();
        RR.Next();
        asserterror FR.Value := X;
        Observer.ObserveError('earlyfindnext_v31_aserr_assign');
        Observer.Observe('earlyfindnext_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('earlyfindnext_v31_aserr_assign_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('earlyfindnext_v31_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('earlyfindnext_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('earlyfindnext_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('earlyfindnext_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('earlyfindnext_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('earlyfindnext_v31_aserr_assign_after', '2026-02-16');
        Observer.Expect('earlyfindnext_v31_aserr_assign_id', '2');
        Observer.Expect('earlyfindnext_v31_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // the primary key current; FR := RR.Field(1) right after RR.Open; then RR.FindSet() and one RR.Next(); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Early_FindSetNext_31_AssertError_Value()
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
        RR.Open(Database::"LT FKZ Stored Row");
        FR := RR.Field(1);
        RR.FindSet();
        RR.Next();
        asserterror FR.Value(X);
        Observer.ObserveError('earlyfindnext_v31_aserr_value');
        Observer.Observe('earlyfindnext_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('earlyfindnext_v31_aserr_value_id', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe('earlyfindnext_v31_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('earlyfindnext_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('earlyfindnext_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, as in corpus pull request 2273
        Observer.Expect('earlyfindnext_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('earlyfindnext_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('earlyfindnext_v31_aserr_value_after', '2026-02-16');
        Observer.Expect('earlyfindnext_v31_aserr_value_id', '2');
        Observer.Expect('earlyfindnext_v31_aserr_value_count', '0');
        Observer.Verify();
    end;
}
