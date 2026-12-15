// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-value-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 79463 "LT FKX PK Alone Row" and 79464 "LT FKX State Row", table 79454
//   (FvcIntegerIntoDateMoreKeyShapes.al); test codeunit 79453
// local object: the keys of the tables are what the tests measure.
// Probe (AL Runner issue 9264, AL Runner pull request 10784): a typed Integer of 0, 1 or 31 written through a FieldRef into a Date
//   field of the primary key: (a) the FieldRef reached through the key instead of RR.Field(n), (b) the field also in other keys, for
//   two current keys and four ways to get the record. FvcIntegerIntoSecondaryKeyDate.al (corpus pull request 2219) has these routes
//   and FvcIntegerIntoKeyDateStates.al (2220) such states for a Date field in a secondary key only.
//   Measured by this pull request's CI run 49480835092 on 27.5, 28.5 and 29.0; the readings are asserted verbatim.
//   Finding: no route, current key or way to get the record changes the answer those files pin. Every TryFunction returns false
//   (No) and the field keeps its value: 2026-02-16 in the stored-row states, blank ('') in the route cells and NewRecord:
//     BC 28.5 and 29.0: 'The format of the Date '<n>' does not match your device's date settings.\\Make sure that the day, month,
//       and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the
//       format 'yyyy-mm-dd'.' (Evaluate:Conversion), <n> the value written
//     BC 27.5 (#else): 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.' (Conversion)
//   Only the text and code lines are version-guarded; 28.5 and 29.0 agree on every reading.
//   (a) Route cells, on a fresh RR.Open of the empty table; <key> in brackets:
//     PrimaryAloneKeyIndex (alonekeyidx): FR := RR.KeyIndex(1).FieldIndex(1); The only field of the primary key, table 79463
//     PrimaryAloneKeyRef (alonekeyref): KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); The only field of the primary key, table 79463
//     PrimarySecondKeyIndex (secondkeyidx): FR := RR.KeyIndex(1).FieldIndex(2); Second in a primary key of three fields, table 79454
//     PrimarySecondKeyRef (secondkeyref): KR := RR.KeyIndex(1); FR := KR.FieldIndex(2); Second in a primary key of three fields, table 79454
//   (b) State cells, table 79464: Id (field 1), D2 (field 2, Date), N (field 3); keys PK (Id, D2), S (D2) and T (N). Every one of them
//       writes to RR.Field(2) of a table with three rows: Id 1, 2 and 3 with D2 2026-01-15, 2026-02-16 and 2026-03-17 and N 30, 20
//       and 10. The stored-row states stand on Id 2, so _after tells an unchanged field from a cleared or a changed one.
//       The current key is S, which holds D2 (State Key_<Read>), or T, which does not (State Other_<Read>); <Read>:
//     FindFirst (sfindfirst, tfindfirst): RR.CurrentKeyIndex(n), RR.Field(1).SetRange(2), RR.FindFirst()
//     Get (sget, tget): Row.SetCurrentKey(...), Row.Get(2, 20260216D), RR.GetTable(Row)
//     FindSetNext (sfindnext, tfindnext): RR.CurrentKeyIndex(n), RR.FindSet(), one RR.Next(). Both keys have Id 2 as the second row
//     NewRecord (snew, tnew): RR.CurrentKeyIndex(n), RR.Init(), Id := 9; the control, a record that is not stored
//   State_<Cell> builds the same state and reads it instead of writing: _keyindex (RR.CurrentKeyIndex()), _key (RR.CurrentKey()),
//   _filters, _id, _d2, _n and _count (RR.Count()). Each test writes out its steps, as the write tests do, so no helper hides one.
//   The rows are inserted in the test and not committed. Under the lone asserterror BC rolls them back; _after reads the RecordRef in
//   memory, not the database.
//   Tests Write_<Cell>_<n>_<Frame>_<Form>: n is the value of the typed Integer X; Frame is TryFunction (Ok := TryAssign(FR, X) or
//   TryValue(FR, X); reading _try) or AssertError (a lone asserterror in the test method); Form is Assign (FR.Value := X) or Value
//   (FR.Value(X)). The reading keys start with <key>_v<n>_<frame>_<form>: |text and |code (ObserveError; 'none' for both when the
//   TryFunction returned true) and _after (Format(FR.Value, 0, 9) after the write).
//   Each cell has six writes: 1 in both frames and both forms, 0 as TryFunction_Assign, 31 as AssertError_Value. The other six
//   crossings of value, frame and form are left out: none of the 316 write cells of corpus pull request 2220 depends on them.
//   The route cells also read _count (RR.Count() after the write; 0 in every cell).
//   KeyList_<Table> reads how BC lists the keys: _keycount and _key<i> (field names and Active()).
//   Not measured: the primary key as the current key with a stored row; the routes together with a stored row or another current key;
//   the states with the Date field first in the primary key or with a key of three or more fields; FindLast, Find('-'), SetRecFilter,
//   SetTable; a filter on the Date field; a second write after a failed one; temporary tables; FR.Validate.
// BC versions: 27, 28, 29 by CI
table 79463 "LT FKX PK Alone Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; D2; Date) { }
        field(2; Id; Integer) { }
    }

    keys
    {
        key(PK; D2) { Clustered = true; }
    }
}

table 79464 "LT FKX State Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; D2; Date) { }
        field(3; N; Integer) { }
    }

    keys
    {
        key(PK; Id, D2) { Clustered = true; }
        key(S; D2) { }
        key(T; N) { }
    }
}

codeunit 79453 "LT FKX PK Route State Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // Every test's first line: the tables start empty.
    local procedure Initialize()
    var
        AloneRow: Record "LT FKX PK Alone Row";
        SecondRow: Record "LT FKX PK3 Second Row";
        StateRow: Record "LT FKX State Row";
    begin
        AloneRow.DeleteAll();
        SecondRow.DeleteAll();
        StateRow.DeleteAll();
    end;

    // The rows of the state cells.
    local procedure InsertRows()
    begin
        InsertRow(1, 20260115D, 30);
        InsertRow(2, 20260216D, 20);
        InsertRow(3, 20260317D, 10);
    end;

    local procedure InsertRow(Id: Integer; D2: Date; N: Integer)
    var
        Row: Record "LT FKX State Row";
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
        Observer.Observe(Cell + '_id', Format(RR.Field(1).Value, 0, 9));
        Observer.Observe(Cell + '_d2', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe(Cell + '_n', Format(RR.Field(3).Value, 0, 9));
        Observer.Observe(Cell + '_count', Format(RR.Count()));
    end;

    // The keys of table "LT FKX PK Alone Row" as BC lists them.
    [Test]
    procedure KeyList_PrimaryAlone()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT FKX PK Alone Row");
        ObserveKeys(Observer, RR, 'alone');
        Observer.Expect('alone_keycount', '2');
        Observer.Expect('alone_key1', 'D2 active=Yes');
        Observer.Expect('alone_key2', '$systemId active=Yes');
        Observer.Verify();
    end;

    // The keys of table "LT FKX State Row" as BC lists them.
    [Test]
    procedure KeyList_State()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT FKX State Row");
        ObserveKeys(Observer, RR, 'state');
        Observer.Expect('state_keycount', '4');
        Observer.Expect('state_key1', 'Id,D2 active=Yes');
        Observer.Expect('state_key2', 'D2 active=Yes');
        Observer.Expect('state_key3', 'N active=Yes');
        Observer.Expect('state_key4', '$systemId active=Yes');
        Observer.Verify();
    end;

    // The only field of the primary key, FR := RR.KeyIndex(1).FieldIndex(1); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PrimaryAloneKeyIndex_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKX PK Alone Row");
        FR := RR.KeyIndex(1).FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'alonekeyidx_v0_tryfn_assign', Ok);
        Observer.Observe('alonekeyidx_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('alonekeyidx_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('alonekeyidx_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('alonekeyidx_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('alonekeyidx_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('alonekeyidx_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('alonekeyidx_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('alonekeyidx_v0_tryfn_assign_after', '');
        Observer.Expect('alonekeyidx_v0_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // The only field of the primary key, FR := RR.KeyIndex(1).FieldIndex(1); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PrimaryAloneKeyIndex_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKX PK Alone Row");
        FR := RR.KeyIndex(1).FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'alonekeyidx_v1_tryfn_assign', Ok);
        Observer.Observe('alonekeyidx_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('alonekeyidx_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('alonekeyidx_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('alonekeyidx_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('alonekeyidx_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('alonekeyidx_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('alonekeyidx_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('alonekeyidx_v1_tryfn_assign_after', '');
        Observer.Expect('alonekeyidx_v1_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // The only field of the primary key, FR := RR.KeyIndex(1).FieldIndex(1); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PrimaryAloneKeyIndex_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKX PK Alone Row");
        FR := RR.KeyIndex(1).FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'alonekeyidx_v1_tryfn_value', Ok);
        Observer.Observe('alonekeyidx_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('alonekeyidx_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('alonekeyidx_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('alonekeyidx_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('alonekeyidx_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('alonekeyidx_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('alonekeyidx_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('alonekeyidx_v1_tryfn_value_after', '');
        Observer.Expect('alonekeyidx_v1_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // The only field of the primary key, FR := RR.KeyIndex(1).FieldIndex(1); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryAloneKeyIndex_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX PK Alone Row");
        FR := RR.KeyIndex(1).FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('alonekeyidx_v1_aserr_assign');
        Observer.Observe('alonekeyidx_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('alonekeyidx_v1_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('alonekeyidx_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('alonekeyidx_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('alonekeyidx_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('alonekeyidx_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('alonekeyidx_v1_aserr_assign_after', '');
        Observer.Expect('alonekeyidx_v1_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // The only field of the primary key, FR := RR.KeyIndex(1).FieldIndex(1); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryAloneKeyIndex_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX PK Alone Row");
        FR := RR.KeyIndex(1).FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('alonekeyidx_v1_aserr_value');
        Observer.Observe('alonekeyidx_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('alonekeyidx_v1_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('alonekeyidx_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('alonekeyidx_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('alonekeyidx_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('alonekeyidx_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('alonekeyidx_v1_aserr_value_after', '');
        Observer.Expect('alonekeyidx_v1_aserr_value_count', '0');
        Observer.Verify();
    end;

    // The only field of the primary key, FR := RR.KeyIndex(1).FieldIndex(1); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryAloneKeyIndex_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKX PK Alone Row");
        FR := RR.KeyIndex(1).FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('alonekeyidx_v31_aserr_value');
        Observer.Observe('alonekeyidx_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('alonekeyidx_v31_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('alonekeyidx_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('alonekeyidx_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('alonekeyidx_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('alonekeyidx_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('alonekeyidx_v31_aserr_value_after', '');
        Observer.Expect('alonekeyidx_v31_aserr_value_count', '0');
        Observer.Verify();
    end;

    // The only field of the primary key, KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PrimaryAloneKeyRef_0_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKX PK Alone Row");
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'alonekeyref_v0_tryfn_assign', Ok);
        Observer.Observe('alonekeyref_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('alonekeyref_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('alonekeyref_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('alonekeyref_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('alonekeyref_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('alonekeyref_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('alonekeyref_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('alonekeyref_v0_tryfn_assign_after', '');
        Observer.Expect('alonekeyref_v0_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // The only field of the primary key, KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PrimaryAloneKeyRef_1_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX PK Alone Row");
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'alonekeyref_v1_tryfn_assign', Ok);
        Observer.Observe('alonekeyref_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('alonekeyref_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('alonekeyref_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('alonekeyref_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('alonekeyref_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('alonekeyref_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('alonekeyref_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('alonekeyref_v1_tryfn_assign_after', '');
        Observer.Expect('alonekeyref_v1_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // The only field of the primary key, KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PrimaryAloneKeyRef_1_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX PK Alone Row");
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'alonekeyref_v1_tryfn_value', Ok);
        Observer.Observe('alonekeyref_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('alonekeyref_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('alonekeyref_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('alonekeyref_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('alonekeyref_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('alonekeyref_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('alonekeyref_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('alonekeyref_v1_tryfn_value_after', '');
        Observer.Expect('alonekeyref_v1_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // The only field of the primary key, KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryAloneKeyRef_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX PK Alone Row");
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('alonekeyref_v1_aserr_assign');
        Observer.Observe('alonekeyref_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('alonekeyref_v1_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('alonekeyref_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('alonekeyref_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('alonekeyref_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('alonekeyref_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('alonekeyref_v1_aserr_assign_after', '');
        Observer.Expect('alonekeyref_v1_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // The only field of the primary key, KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryAloneKeyRef_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX PK Alone Row");
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('alonekeyref_v1_aserr_value');
        Observer.Observe('alonekeyref_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('alonekeyref_v1_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('alonekeyref_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('alonekeyref_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('alonekeyref_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('alonekeyref_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('alonekeyref_v1_aserr_value_after', '');
        Observer.Expect('alonekeyref_v1_aserr_value_count', '0');
        Observer.Verify();
    end;

    // The only field of the primary key, KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryAloneKeyRef_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKX PK Alone Row");
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('alonekeyref_v31_aserr_value');
        Observer.Observe('alonekeyref_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('alonekeyref_v31_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('alonekeyref_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('alonekeyref_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('alonekeyref_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('alonekeyref_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('alonekeyref_v31_aserr_value_after', '');
        Observer.Expect('alonekeyref_v31_aserr_value_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key of three fields, FR := RR.KeyIndex(1).FieldIndex(2); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PrimarySecondKeyIndex_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKX PK3 Second Row");
        FR := RR.KeyIndex(1).FieldIndex(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'secondkeyidx_v0_tryfn_assign', Ok);
        Observer.Observe('secondkeyidx_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('secondkeyidx_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('secondkeyidx_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('secondkeyidx_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('secondkeyidx_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('secondkeyidx_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('secondkeyidx_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('secondkeyidx_v0_tryfn_assign_after', '');
        Observer.Expect('secondkeyidx_v0_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key of three fields, FR := RR.KeyIndex(1).FieldIndex(2); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PrimarySecondKeyIndex_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKX PK3 Second Row");
        FR := RR.KeyIndex(1).FieldIndex(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'secondkeyidx_v1_tryfn_assign', Ok);
        Observer.Observe('secondkeyidx_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('secondkeyidx_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('secondkeyidx_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('secondkeyidx_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('secondkeyidx_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('secondkeyidx_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('secondkeyidx_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('secondkeyidx_v1_tryfn_assign_after', '');
        Observer.Expect('secondkeyidx_v1_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key of three fields, FR := RR.KeyIndex(1).FieldIndex(2); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PrimarySecondKeyIndex_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKX PK3 Second Row");
        FR := RR.KeyIndex(1).FieldIndex(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'secondkeyidx_v1_tryfn_value', Ok);
        Observer.Observe('secondkeyidx_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('secondkeyidx_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('secondkeyidx_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('secondkeyidx_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('secondkeyidx_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('secondkeyidx_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('secondkeyidx_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('secondkeyidx_v1_tryfn_value_after', '');
        Observer.Expect('secondkeyidx_v1_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key of three fields, FR := RR.KeyIndex(1).FieldIndex(2); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PrimarySecondKeyIndex_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX PK3 Second Row");
        FR := RR.KeyIndex(1).FieldIndex(2);
        asserterror FR.Value := X;
        Observer.ObserveError('secondkeyidx_v1_aserr_assign');
        Observer.Observe('secondkeyidx_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('secondkeyidx_v1_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('secondkeyidx_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('secondkeyidx_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('secondkeyidx_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('secondkeyidx_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('secondkeyidx_v1_aserr_assign_after', '');
        Observer.Expect('secondkeyidx_v1_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key of three fields, FR := RR.KeyIndex(1).FieldIndex(2); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PrimarySecondKeyIndex_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX PK3 Second Row");
        FR := RR.KeyIndex(1).FieldIndex(2);
        asserterror FR.Value(X);
        Observer.ObserveError('secondkeyidx_v1_aserr_value');
        Observer.Observe('secondkeyidx_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('secondkeyidx_v1_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('secondkeyidx_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('secondkeyidx_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('secondkeyidx_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('secondkeyidx_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('secondkeyidx_v1_aserr_value_after', '');
        Observer.Expect('secondkeyidx_v1_aserr_value_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key of three fields, FR := RR.KeyIndex(1).FieldIndex(2); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PrimarySecondKeyIndex_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKX PK3 Second Row");
        FR := RR.KeyIndex(1).FieldIndex(2);
        asserterror FR.Value(X);
        Observer.ObserveError('secondkeyidx_v31_aserr_value');
        Observer.Observe('secondkeyidx_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('secondkeyidx_v31_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('secondkeyidx_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('secondkeyidx_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('secondkeyidx_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('secondkeyidx_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('secondkeyidx_v31_aserr_value_after', '');
        Observer.Expect('secondkeyidx_v31_aserr_value_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key of three fields, KR := RR.KeyIndex(1); FR := KR.FieldIndex(2); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PrimarySecondKeyRef_0_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKX PK3 Second Row");
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'secondkeyref_v0_tryfn_assign', Ok);
        Observer.Observe('secondkeyref_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('secondkeyref_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('secondkeyref_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('secondkeyref_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('secondkeyref_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('secondkeyref_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('secondkeyref_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('secondkeyref_v0_tryfn_assign_after', '');
        Observer.Expect('secondkeyref_v0_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key of three fields, KR := RR.KeyIndex(1); FR := KR.FieldIndex(2); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PrimarySecondKeyRef_1_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX PK3 Second Row");
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'secondkeyref_v1_tryfn_assign', Ok);
        Observer.Observe('secondkeyref_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('secondkeyref_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('secondkeyref_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('secondkeyref_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('secondkeyref_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('secondkeyref_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('secondkeyref_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('secondkeyref_v1_tryfn_assign_after', '');
        Observer.Expect('secondkeyref_v1_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key of three fields, KR := RR.KeyIndex(1); FR := KR.FieldIndex(2); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PrimarySecondKeyRef_1_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX PK3 Second Row");
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'secondkeyref_v1_tryfn_value', Ok);
        Observer.Observe('secondkeyref_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('secondkeyref_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('secondkeyref_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('secondkeyref_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('secondkeyref_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('secondkeyref_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('secondkeyref_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('secondkeyref_v1_tryfn_value_after', '');
        Observer.Expect('secondkeyref_v1_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key of three fields, KR := RR.KeyIndex(1); FR := KR.FieldIndex(2); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PrimarySecondKeyRef_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX PK3 Second Row");
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(2);
        asserterror FR.Value := X;
        Observer.ObserveError('secondkeyref_v1_aserr_assign');
        Observer.Observe('secondkeyref_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('secondkeyref_v1_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('secondkeyref_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('secondkeyref_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('secondkeyref_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('secondkeyref_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('secondkeyref_v1_aserr_assign_after', '');
        Observer.Expect('secondkeyref_v1_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key of three fields, KR := RR.KeyIndex(1); FR := KR.FieldIndex(2); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PrimarySecondKeyRef_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX PK3 Second Row");
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(2);
        asserterror FR.Value(X);
        Observer.ObserveError('secondkeyref_v1_aserr_value');
        Observer.Observe('secondkeyref_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('secondkeyref_v1_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('secondkeyref_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('secondkeyref_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('secondkeyref_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('secondkeyref_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('secondkeyref_v1_aserr_value_after', '');
        Observer.Expect('secondkeyref_v1_aserr_value_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key of three fields, KR := RR.KeyIndex(1); FR := KR.FieldIndex(2); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PrimarySecondKeyRef_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKX PK3 Second Row");
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(2);
        asserterror FR.Value(X);
        Observer.ObserveError('secondkeyref_v31_aserr_value');
        Observer.Observe('secondkeyref_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('secondkeyref_v31_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('secondkeyref_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('secondkeyref_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('secondkeyref_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('secondkeyref_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('secondkeyref_v31_aserr_value_after', '');
        Observer.Expect('secondkeyref_v31_aserr_value_count', '0');
        Observer.Verify();
    end;

    // State: S current, the key on D2; a filter on Id and RR.FindFirst(). Reads it, no write.
    [Test]
    procedure State_Key_FindFirst()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        InsertRows();
        RR.Open(Database::"LT FKX State Row");
        RR.CurrentKeyIndex(2);
        RR.Field(1).SetRange(2);
        RR.FindFirst();
        ObserveState(Observer, RR, 'sfindfirst');
        Observer.Expect('sfindfirst_keyindex', '2');
        Observer.Expect('sfindfirst_key', 'D2');
        Observer.Expect('sfindfirst_filters', 'Id: 2');
        Observer.Expect('sfindfirst_id', '2');
        Observer.Expect('sfindfirst_d2', '2026-02-16');
        Observer.Expect('sfindfirst_n', '20');
        Observer.Expect('sfindfirst_count', '1');
        Observer.Verify();
    end;

    // S current, the key on D2; a filter on Id and RR.FindFirst(); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Key_FindFirst_0_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKX State Row");
        RR.CurrentKeyIndex(2);
        RR.Field(1).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'sfindfirst_v0_tryfn_assign', Ok);
        Observer.Observe('sfindfirst_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('sfindfirst_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('sfindfirst_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sfindfirst_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('sfindfirst_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sfindfirst_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('sfindfirst_v0_tryfn_assign_after', '2026-02-16');
        Observer.Verify();
    end;

    // S current, the key on D2; a filter on Id and RR.FindFirst(); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Key_FindFirst_1_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX State Row");
        RR.CurrentKeyIndex(2);
        RR.Field(1).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'sfindfirst_v1_tryfn_assign', Ok);
        Observer.Observe('sfindfirst_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('sfindfirst_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('sfindfirst_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sfindfirst_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('sfindfirst_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sfindfirst_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('sfindfirst_v1_tryfn_assign_after', '2026-02-16');
        Observer.Verify();
    end;

    // S current, the key on D2; a filter on Id and RR.FindFirst(); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Key_FindFirst_1_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX State Row");
        RR.CurrentKeyIndex(2);
        RR.Field(1).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'sfindfirst_v1_tryfn_value', Ok);
        Observer.Observe('sfindfirst_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('sfindfirst_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('sfindfirst_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sfindfirst_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('sfindfirst_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sfindfirst_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('sfindfirst_v1_tryfn_value_after', '2026-02-16');
        Observer.Verify();
    end;

    // S current, the key on D2; a filter on Id and RR.FindFirst(); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Key_FindFirst_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX State Row");
        RR.CurrentKeyIndex(2);
        RR.Field(1).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('sfindfirst_v1_aserr_assign');
        Observer.Observe('sfindfirst_v1_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('sfindfirst_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sfindfirst_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('sfindfirst_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sfindfirst_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('sfindfirst_v1_aserr_assign_after', '2026-02-16');
        Observer.Verify();
    end;

    // S current, the key on D2; a filter on Id and RR.FindFirst(); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Key_FindFirst_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX State Row");
        RR.CurrentKeyIndex(2);
        RR.Field(1).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('sfindfirst_v1_aserr_value');
        Observer.Observe('sfindfirst_v1_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('sfindfirst_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sfindfirst_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('sfindfirst_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sfindfirst_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('sfindfirst_v1_aserr_value_after', '2026-02-16');
        Observer.Verify();
    end;

    // S current, the key on D2; a filter on Id and RR.FindFirst(); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Key_FindFirst_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKX State Row");
        RR.CurrentKeyIndex(2);
        RR.Field(1).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('sfindfirst_v31_aserr_value');
        Observer.Observe('sfindfirst_v31_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('sfindfirst_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sfindfirst_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('sfindfirst_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sfindfirst_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('sfindfirst_v31_aserr_value_after', '2026-02-16');
        Observer.Verify();
    end;

    // State: S current, the key on D2; Row.Get and RR.GetTable(Row). Reads it, no write.
    [Test]
    procedure State_Key_Get()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKX State Row";
        RR: RecordRef;
    begin
        Initialize();
        InsertRows();
        Row.SetCurrentKey(D2);
        Row.Get(2, 20260216D);
        RR.GetTable(Row);
        ObserveState(Observer, RR, 'sget');
        Observer.Expect('sget_keyindex', '2');
        Observer.Expect('sget_key', 'D2');
        Observer.Expect('sget_filters', '');
        Observer.Expect('sget_id', '2');
        Observer.Expect('sget_d2', '2026-02-16');
        Observer.Expect('sget_n', '20');
        Observer.Expect('sget_count', '3');
        Observer.Verify();
    end;

    // S current, the key on D2; Row.Get and RR.GetTable(Row); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Key_Get_0_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKX State Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertRows();
        X := 0;
        ClearLastError();
        Row.SetCurrentKey(D2);
        Row.Get(2, 20260216D);
        RR.GetTable(Row);
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'sget_v0_tryfn_assign', Ok);
        Observer.Observe('sget_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('sget_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('sget_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sget_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('sget_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sget_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('sget_v0_tryfn_assign_after', '2026-02-16');
        Observer.Verify();
    end;

    // S current, the key on D2; Row.Get and RR.GetTable(Row); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Key_Get_1_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKX State Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertRows();
        X := 1;
        ClearLastError();
        Row.SetCurrentKey(D2);
        Row.Get(2, 20260216D);
        RR.GetTable(Row);
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'sget_v1_tryfn_assign', Ok);
        Observer.Observe('sget_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('sget_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('sget_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sget_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('sget_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sget_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('sget_v1_tryfn_assign_after', '2026-02-16');
        Observer.Verify();
    end;

    // S current, the key on D2; Row.Get and RR.GetTable(Row); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Key_Get_1_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKX State Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertRows();
        X := 1;
        ClearLastError();
        Row.SetCurrentKey(D2);
        Row.Get(2, 20260216D);
        RR.GetTable(Row);
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'sget_v1_tryfn_value', Ok);
        Observer.Observe('sget_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('sget_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('sget_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sget_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('sget_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sget_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('sget_v1_tryfn_value_after', '2026-02-16');
        Observer.Verify();
    end;

    // S current, the key on D2; Row.Get and RR.GetTable(Row); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Key_Get_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKX State Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertRows();
        X := 1;
        ClearLastError();
        Row.SetCurrentKey(D2);
        Row.Get(2, 20260216D);
        RR.GetTable(Row);
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('sget_v1_aserr_assign');
        Observer.Observe('sget_v1_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('sget_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sget_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('sget_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sget_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('sget_v1_aserr_assign_after', '2026-02-16');
        Observer.Verify();
    end;

    // S current, the key on D2; Row.Get and RR.GetTable(Row); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Key_Get_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKX State Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertRows();
        X := 1;
        ClearLastError();
        Row.SetCurrentKey(D2);
        Row.Get(2, 20260216D);
        RR.GetTable(Row);
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('sget_v1_aserr_value');
        Observer.Observe('sget_v1_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('sget_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sget_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('sget_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sget_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('sget_v1_aserr_value_after', '2026-02-16');
        Observer.Verify();
    end;

    // S current, the key on D2; Row.Get and RR.GetTable(Row); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Key_Get_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKX State Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertRows();
        X := 31;
        ClearLastError();
        Row.SetCurrentKey(D2);
        Row.Get(2, 20260216D);
        RR.GetTable(Row);
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('sget_v31_aserr_value');
        Observer.Observe('sget_v31_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('sget_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sget_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('sget_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sget_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('sget_v31_aserr_value_after', '2026-02-16');
        Observer.Verify();
    end;

    // State: S current, the key on D2; RR.FindSet() and one RR.Next(). Reads it, no write.
    [Test]
    procedure State_Key_FindSetNext()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        InsertRows();
        RR.Open(Database::"LT FKX State Row");
        RR.CurrentKeyIndex(2);
        RR.FindSet();
        RR.Next();
        ObserveState(Observer, RR, 'sfindnext');
        Observer.Expect('sfindnext_keyindex', '2');
        Observer.Expect('sfindnext_key', 'D2');
        Observer.Expect('sfindnext_filters', '');
        Observer.Expect('sfindnext_id', '2');
        Observer.Expect('sfindnext_d2', '2026-02-16');
        Observer.Expect('sfindnext_n', '20');
        Observer.Expect('sfindnext_count', '3');
        Observer.Verify();
    end;

    // S current, the key on D2; RR.FindSet() and one RR.Next(); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Key_FindSetNext_0_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKX State Row");
        RR.CurrentKeyIndex(2);
        RR.FindSet();
        RR.Next();
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'sfindnext_v0_tryfn_assign', Ok);
        Observer.Observe('sfindnext_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('sfindnext_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('sfindnext_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sfindnext_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('sfindnext_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sfindnext_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('sfindnext_v0_tryfn_assign_after', '2026-02-16');
        Observer.Verify();
    end;

    // S current, the key on D2; RR.FindSet() and one RR.Next(); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Key_FindSetNext_1_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX State Row");
        RR.CurrentKeyIndex(2);
        RR.FindSet();
        RR.Next();
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'sfindnext_v1_tryfn_assign', Ok);
        Observer.Observe('sfindnext_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('sfindnext_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('sfindnext_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sfindnext_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('sfindnext_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sfindnext_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('sfindnext_v1_tryfn_assign_after', '2026-02-16');
        Observer.Verify();
    end;

    // S current, the key on D2; RR.FindSet() and one RR.Next(); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Key_FindSetNext_1_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX State Row");
        RR.CurrentKeyIndex(2);
        RR.FindSet();
        RR.Next();
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'sfindnext_v1_tryfn_value', Ok);
        Observer.Observe('sfindnext_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('sfindnext_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('sfindnext_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sfindnext_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('sfindnext_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sfindnext_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('sfindnext_v1_tryfn_value_after', '2026-02-16');
        Observer.Verify();
    end;

    // S current, the key on D2; RR.FindSet() and one RR.Next(); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Key_FindSetNext_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX State Row");
        RR.CurrentKeyIndex(2);
        RR.FindSet();
        RR.Next();
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('sfindnext_v1_aserr_assign');
        Observer.Observe('sfindnext_v1_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('sfindnext_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sfindnext_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('sfindnext_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sfindnext_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('sfindnext_v1_aserr_assign_after', '2026-02-16');
        Observer.Verify();
    end;

    // S current, the key on D2; RR.FindSet() and one RR.Next(); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Key_FindSetNext_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX State Row");
        RR.CurrentKeyIndex(2);
        RR.FindSet();
        RR.Next();
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('sfindnext_v1_aserr_value');
        Observer.Observe('sfindnext_v1_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('sfindnext_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sfindnext_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('sfindnext_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sfindnext_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('sfindnext_v1_aserr_value_after', '2026-02-16');
        Observer.Verify();
    end;

    // S current, the key on D2; RR.FindSet() and one RR.Next(); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Key_FindSetNext_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKX State Row");
        RR.CurrentKeyIndex(2);
        RR.FindSet();
        RR.Next();
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('sfindnext_v31_aserr_value');
        Observer.Observe('sfindnext_v31_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('sfindnext_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sfindnext_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('sfindnext_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sfindnext_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('sfindnext_v31_aserr_value_after', '2026-02-16');
        Observer.Verify();
    end;

    // State: S current, the key on D2; a new record that is not stored (Id 9). Reads it, no write.
    [Test]
    procedure State_Key_NewRecord()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        InsertRows();
        RR.Open(Database::"LT FKX State Row");
        RR.CurrentKeyIndex(2);
        RR.Init();
        RR.Field(1).Value := 9;
        ObserveState(Observer, RR, 'snew');
        Observer.Expect('snew_keyindex', '2');
        Observer.Expect('snew_key', 'D2');
        Observer.Expect('snew_filters', '');
        Observer.Expect('snew_id', '9');
        Observer.Expect('snew_d2', '');
        Observer.Expect('snew_n', '0');
        Observer.Expect('snew_count', '3');
        Observer.Verify();
    end;

    // S current, the key on D2; a new record that is not stored (Id 9); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Key_NewRecord_0_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKX State Row");
        RR.CurrentKeyIndex(2);
        RR.Init();
        RR.Field(1).Value := 9;
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'snew_v0_tryfn_assign', Ok);
        Observer.Observe('snew_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('snew_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('snew_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('snew_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('snew_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('snew_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('snew_v0_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // S current, the key on D2; a new record that is not stored (Id 9); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Key_NewRecord_1_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX State Row");
        RR.CurrentKeyIndex(2);
        RR.Init();
        RR.Field(1).Value := 9;
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'snew_v1_tryfn_assign', Ok);
        Observer.Observe('snew_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('snew_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('snew_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('snew_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('snew_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('snew_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('snew_v1_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // S current, the key on D2; a new record that is not stored (Id 9); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Key_NewRecord_1_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX State Row");
        RR.CurrentKeyIndex(2);
        RR.Init();
        RR.Field(1).Value := 9;
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'snew_v1_tryfn_value', Ok);
        Observer.Observe('snew_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('snew_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('snew_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('snew_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('snew_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('snew_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('snew_v1_tryfn_value_after', '');
        Observer.Verify();
    end;

    // S current, the key on D2; a new record that is not stored (Id 9); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Key_NewRecord_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX State Row");
        RR.CurrentKeyIndex(2);
        RR.Init();
        RR.Field(1).Value := 9;
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('snew_v1_aserr_assign');
        Observer.Observe('snew_v1_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('snew_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('snew_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('snew_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('snew_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('snew_v1_aserr_assign_after', '');
        Observer.Verify();
    end;

    // S current, the key on D2; a new record that is not stored (Id 9); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Key_NewRecord_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX State Row");
        RR.CurrentKeyIndex(2);
        RR.Init();
        RR.Field(1).Value := 9;
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('snew_v1_aserr_value');
        Observer.Observe('snew_v1_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('snew_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('snew_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('snew_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('snew_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('snew_v1_aserr_value_after', '');
        Observer.Verify();
    end;

    // S current, the key on D2; a new record that is not stored (Id 9); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Key_NewRecord_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKX State Row");
        RR.CurrentKeyIndex(2);
        RR.Init();
        RR.Field(1).Value := 9;
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('snew_v31_aserr_value');
        Observer.Observe('snew_v31_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('snew_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('snew_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('snew_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('snew_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('snew_v31_aserr_value_after', '');
        Observer.Verify();
    end;

    // State: T current, the key on N; a filter on Id and RR.FindFirst(). Reads it, no write.
    [Test]
    procedure State_Other_FindFirst()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        InsertRows();
        RR.Open(Database::"LT FKX State Row");
        RR.CurrentKeyIndex(3);
        RR.Field(1).SetRange(2);
        RR.FindFirst();
        ObserveState(Observer, RR, 'tfindfirst');
        Observer.Expect('tfindfirst_keyindex', '3');
        Observer.Expect('tfindfirst_key', 'N');
        Observer.Expect('tfindfirst_filters', 'Id: 2');
        Observer.Expect('tfindfirst_id', '2');
        Observer.Expect('tfindfirst_d2', '2026-02-16');
        Observer.Expect('tfindfirst_n', '20');
        Observer.Expect('tfindfirst_count', '1');
        Observer.Verify();
    end;

    // T current, the key on N; a filter on Id and RR.FindFirst(); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Other_FindFirst_0_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKX State Row");
        RR.CurrentKeyIndex(3);
        RR.Field(1).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'tfindfirst_v0_tryfn_assign', Ok);
        Observer.Observe('tfindfirst_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('tfindfirst_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('tfindfirst_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('tfindfirst_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('tfindfirst_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('tfindfirst_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('tfindfirst_v0_tryfn_assign_after', '2026-02-16');
        Observer.Verify();
    end;

    // T current, the key on N; a filter on Id and RR.FindFirst(); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Other_FindFirst_1_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX State Row");
        RR.CurrentKeyIndex(3);
        RR.Field(1).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'tfindfirst_v1_tryfn_assign', Ok);
        Observer.Observe('tfindfirst_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('tfindfirst_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('tfindfirst_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('tfindfirst_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('tfindfirst_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('tfindfirst_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('tfindfirst_v1_tryfn_assign_after', '2026-02-16');
        Observer.Verify();
    end;

    // T current, the key on N; a filter on Id and RR.FindFirst(); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Other_FindFirst_1_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX State Row");
        RR.CurrentKeyIndex(3);
        RR.Field(1).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'tfindfirst_v1_tryfn_value', Ok);
        Observer.Observe('tfindfirst_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('tfindfirst_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('tfindfirst_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('tfindfirst_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('tfindfirst_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('tfindfirst_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('tfindfirst_v1_tryfn_value_after', '2026-02-16');
        Observer.Verify();
    end;

    // T current, the key on N; a filter on Id and RR.FindFirst(); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Other_FindFirst_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX State Row");
        RR.CurrentKeyIndex(3);
        RR.Field(1).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('tfindfirst_v1_aserr_assign');
        Observer.Observe('tfindfirst_v1_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('tfindfirst_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('tfindfirst_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('tfindfirst_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('tfindfirst_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('tfindfirst_v1_aserr_assign_after', '2026-02-16');
        Observer.Verify();
    end;

    // T current, the key on N; a filter on Id and RR.FindFirst(); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Other_FindFirst_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX State Row");
        RR.CurrentKeyIndex(3);
        RR.Field(1).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('tfindfirst_v1_aserr_value');
        Observer.Observe('tfindfirst_v1_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('tfindfirst_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('tfindfirst_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('tfindfirst_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('tfindfirst_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('tfindfirst_v1_aserr_value_after', '2026-02-16');
        Observer.Verify();
    end;

    // T current, the key on N; a filter on Id and RR.FindFirst(); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Other_FindFirst_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKX State Row");
        RR.CurrentKeyIndex(3);
        RR.Field(1).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('tfindfirst_v31_aserr_value');
        Observer.Observe('tfindfirst_v31_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('tfindfirst_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('tfindfirst_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('tfindfirst_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('tfindfirst_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('tfindfirst_v31_aserr_value_after', '2026-02-16');
        Observer.Verify();
    end;

    // State: T current, the key on N; Row.Get and RR.GetTable(Row). Reads it, no write.
    [Test]
    procedure State_Other_Get()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKX State Row";
        RR: RecordRef;
    begin
        Initialize();
        InsertRows();
        Row.SetCurrentKey(N);
        Row.Get(2, 20260216D);
        RR.GetTable(Row);
        ObserveState(Observer, RR, 'tget');
        Observer.Expect('tget_keyindex', '3');
        Observer.Expect('tget_key', 'N');
        Observer.Expect('tget_filters', '');
        Observer.Expect('tget_id', '2');
        Observer.Expect('tget_d2', '2026-02-16');
        Observer.Expect('tget_n', '20');
        Observer.Expect('tget_count', '3');
        Observer.Verify();
    end;

    // T current, the key on N; Row.Get and RR.GetTable(Row); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Other_Get_0_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKX State Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertRows();
        X := 0;
        ClearLastError();
        Row.SetCurrentKey(N);
        Row.Get(2, 20260216D);
        RR.GetTable(Row);
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'tget_v0_tryfn_assign', Ok);
        Observer.Observe('tget_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('tget_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('tget_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('tget_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('tget_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('tget_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('tget_v0_tryfn_assign_after', '2026-02-16');
        Observer.Verify();
    end;

    // T current, the key on N; Row.Get and RR.GetTable(Row); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Other_Get_1_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKX State Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertRows();
        X := 1;
        ClearLastError();
        Row.SetCurrentKey(N);
        Row.Get(2, 20260216D);
        RR.GetTable(Row);
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'tget_v1_tryfn_assign', Ok);
        Observer.Observe('tget_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('tget_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('tget_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('tget_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('tget_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('tget_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('tget_v1_tryfn_assign_after', '2026-02-16');
        Observer.Verify();
    end;

    // T current, the key on N; Row.Get and RR.GetTable(Row); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Other_Get_1_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKX State Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertRows();
        X := 1;
        ClearLastError();
        Row.SetCurrentKey(N);
        Row.Get(2, 20260216D);
        RR.GetTable(Row);
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'tget_v1_tryfn_value', Ok);
        Observer.Observe('tget_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('tget_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('tget_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('tget_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('tget_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('tget_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('tget_v1_tryfn_value_after', '2026-02-16');
        Observer.Verify();
    end;

    // T current, the key on N; Row.Get and RR.GetTable(Row); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Other_Get_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKX State Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertRows();
        X := 1;
        ClearLastError();
        Row.SetCurrentKey(N);
        Row.Get(2, 20260216D);
        RR.GetTable(Row);
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('tget_v1_aserr_assign');
        Observer.Observe('tget_v1_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('tget_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('tget_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('tget_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('tget_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('tget_v1_aserr_assign_after', '2026-02-16');
        Observer.Verify();
    end;

    // T current, the key on N; Row.Get and RR.GetTable(Row); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Other_Get_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKX State Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertRows();
        X := 1;
        ClearLastError();
        Row.SetCurrentKey(N);
        Row.Get(2, 20260216D);
        RR.GetTable(Row);
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('tget_v1_aserr_value');
        Observer.Observe('tget_v1_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('tget_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('tget_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('tget_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('tget_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('tget_v1_aserr_value_after', '2026-02-16');
        Observer.Verify();
    end;

    // T current, the key on N; Row.Get and RR.GetTable(Row); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Other_Get_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKX State Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertRows();
        X := 31;
        ClearLastError();
        Row.SetCurrentKey(N);
        Row.Get(2, 20260216D);
        RR.GetTable(Row);
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('tget_v31_aserr_value');
        Observer.Observe('tget_v31_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('tget_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('tget_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('tget_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('tget_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('tget_v31_aserr_value_after', '2026-02-16');
        Observer.Verify();
    end;

    // State: T current, the key on N; RR.FindSet() and one RR.Next(). Reads it, no write.
    [Test]
    procedure State_Other_FindSetNext()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        InsertRows();
        RR.Open(Database::"LT FKX State Row");
        RR.CurrentKeyIndex(3);
        RR.FindSet();
        RR.Next();
        ObserveState(Observer, RR, 'tfindnext');
        Observer.Expect('tfindnext_keyindex', '3');
        Observer.Expect('tfindnext_key', 'N');
        Observer.Expect('tfindnext_filters', '');
        Observer.Expect('tfindnext_id', '2');
        Observer.Expect('tfindnext_d2', '2026-02-16');
        Observer.Expect('tfindnext_n', '20');
        Observer.Expect('tfindnext_count', '3');
        Observer.Verify();
    end;

    // T current, the key on N; RR.FindSet() and one RR.Next(); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Other_FindSetNext_0_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKX State Row");
        RR.CurrentKeyIndex(3);
        RR.FindSet();
        RR.Next();
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'tfindnext_v0_tryfn_assign', Ok);
        Observer.Observe('tfindnext_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('tfindnext_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('tfindnext_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('tfindnext_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('tfindnext_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('tfindnext_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('tfindnext_v0_tryfn_assign_after', '2026-02-16');
        Observer.Verify();
    end;

    // T current, the key on N; RR.FindSet() and one RR.Next(); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Other_FindSetNext_1_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX State Row");
        RR.CurrentKeyIndex(3);
        RR.FindSet();
        RR.Next();
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'tfindnext_v1_tryfn_assign', Ok);
        Observer.Observe('tfindnext_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('tfindnext_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('tfindnext_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('tfindnext_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('tfindnext_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('tfindnext_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('tfindnext_v1_tryfn_assign_after', '2026-02-16');
        Observer.Verify();
    end;

    // T current, the key on N; RR.FindSet() and one RR.Next(); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Other_FindSetNext_1_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX State Row");
        RR.CurrentKeyIndex(3);
        RR.FindSet();
        RR.Next();
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'tfindnext_v1_tryfn_value', Ok);
        Observer.Observe('tfindnext_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('tfindnext_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('tfindnext_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('tfindnext_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('tfindnext_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('tfindnext_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('tfindnext_v1_tryfn_value_after', '2026-02-16');
        Observer.Verify();
    end;

    // T current, the key on N; RR.FindSet() and one RR.Next(); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Other_FindSetNext_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX State Row");
        RR.CurrentKeyIndex(3);
        RR.FindSet();
        RR.Next();
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('tfindnext_v1_aserr_assign');
        Observer.Observe('tfindnext_v1_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('tfindnext_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('tfindnext_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('tfindnext_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('tfindnext_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('tfindnext_v1_aserr_assign_after', '2026-02-16');
        Observer.Verify();
    end;

    // T current, the key on N; RR.FindSet() and one RR.Next(); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Other_FindSetNext_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX State Row");
        RR.CurrentKeyIndex(3);
        RR.FindSet();
        RR.Next();
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('tfindnext_v1_aserr_value');
        Observer.Observe('tfindnext_v1_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('tfindnext_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('tfindnext_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('tfindnext_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('tfindnext_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('tfindnext_v1_aserr_value_after', '2026-02-16');
        Observer.Verify();
    end;

    // T current, the key on N; RR.FindSet() and one RR.Next(); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Other_FindSetNext_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKX State Row");
        RR.CurrentKeyIndex(3);
        RR.FindSet();
        RR.Next();
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('tfindnext_v31_aserr_value');
        Observer.Observe('tfindnext_v31_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('tfindnext_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('tfindnext_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('tfindnext_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('tfindnext_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('tfindnext_v31_aserr_value_after', '2026-02-16');
        Observer.Verify();
    end;

    // State: T current, the key on N; a new record that is not stored (Id 9). Reads it, no write.
    [Test]
    procedure State_Other_NewRecord()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        InsertRows();
        RR.Open(Database::"LT FKX State Row");
        RR.CurrentKeyIndex(3);
        RR.Init();
        RR.Field(1).Value := 9;
        ObserveState(Observer, RR, 'tnew');
        Observer.Expect('tnew_keyindex', '3');
        Observer.Expect('tnew_key', 'N');
        Observer.Expect('tnew_filters', '');
        Observer.Expect('tnew_id', '9');
        Observer.Expect('tnew_d2', '');
        Observer.Expect('tnew_n', '0');
        Observer.Expect('tnew_count', '3');
        Observer.Verify();
    end;

    // T current, the key on N; a new record that is not stored (Id 9); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Other_NewRecord_0_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKX State Row");
        RR.CurrentKeyIndex(3);
        RR.Init();
        RR.Field(1).Value := 9;
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'tnew_v0_tryfn_assign', Ok);
        Observer.Observe('tnew_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('tnew_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('tnew_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('tnew_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('tnew_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('tnew_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('tnew_v0_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // T current, the key on N; a new record that is not stored (Id 9); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Other_NewRecord_1_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX State Row");
        RR.CurrentKeyIndex(3);
        RR.Init();
        RR.Field(1).Value := 9;
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'tnew_v1_tryfn_assign', Ok);
        Observer.Observe('tnew_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('tnew_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('tnew_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('tnew_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('tnew_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('tnew_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('tnew_v1_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // T current, the key on N; a new record that is not stored (Id 9); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Other_NewRecord_1_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX State Row");
        RR.CurrentKeyIndex(3);
        RR.Init();
        RR.Field(1).Value := 9;
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'tnew_v1_tryfn_value', Ok);
        Observer.Observe('tnew_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('tnew_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('tnew_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('tnew_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('tnew_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('tnew_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('tnew_v1_tryfn_value_after', '');
        Observer.Verify();
    end;

    // T current, the key on N; a new record that is not stored (Id 9); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Other_NewRecord_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX State Row");
        RR.CurrentKeyIndex(3);
        RR.Init();
        RR.Field(1).Value := 9;
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('tnew_v1_aserr_assign');
        Observer.Observe('tnew_v1_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('tnew_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('tnew_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('tnew_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('tnew_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('tnew_v1_aserr_assign_after', '');
        Observer.Verify();
    end;

    // T current, the key on N; a new record that is not stored (Id 9); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Other_NewRecord_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertRows();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX State Row");
        RR.CurrentKeyIndex(3);
        RR.Init();
        RR.Field(1).Value := 9;
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('tnew_v1_aserr_value');
        Observer.Observe('tnew_v1_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('tnew_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('tnew_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('tnew_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('tnew_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('tnew_v1_aserr_value_after', '');
        Observer.Verify();
    end;

    // T current, the key on N; a new record that is not stored (Id 9); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Other_NewRecord_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKX State Row");
        RR.CurrentKeyIndex(3);
        RR.Init();
        RR.Field(1).Value := 9;
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('tnew_v31_aserr_value');
        Observer.Observe('tnew_v31_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('tnew_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('tnew_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('tnew_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('tnew_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('tnew_v31_aserr_value_after', '');
        Observer.Verify();
    end;
}
