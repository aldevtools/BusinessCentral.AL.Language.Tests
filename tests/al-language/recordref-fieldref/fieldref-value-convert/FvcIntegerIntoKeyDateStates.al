// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-value-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own table 73615 "LT FKP State Row"; test codeunit 73614
// local object: the Date field alone in a secondary key is what the tests measure.
// Probe (AL Runner issue 9264, AL Runner pull request 10784): a typed Integer of 0, 1 or 31 written through RR.Field(2) into a Date
//   field that is the only field of a plain secondary key, while that key is the current key or the RecordRef holds a stored row.
//   Corpus pull request 2219 (codeunit 73509) measured the same field on a fresh RR.Open only. FvcIntegerIntoDateRecordStates.al
//   (codeunit 73494) measured record states for a Date field in no key. FvcIntegerIntoDateKeyPositions.al (codeunit 73612) and
//   FvcIntegerIntoPrimaryKeyDate.al (codeunit 73613) measure the other key positions on a fresh RR.Open, and
//   FvcIntegerIntoDateKeyShapes.al (codeunit 73616) has more key shapes.
//   Measured by this pull request's CI run 49136795311 on 27.5, 28.5 and 29.0; the readings are asserted verbatim.
//   Finding: the current key and the stored row do not matter. Every state, every value, every frame and every form gives the
//   Control's answer, the one pull request 2219 measured. Every TryFunction returns false (No) and the field is unchanged: blank ('')
//   in SetCurrentKey, CurrentKeyIndex and Control, 2026-02-16 in FilterFindFirst, GetTableAfterGet and FindSetNext:
//     BC 28.5 and 29.0: 'The format of the Date '<n>' does not match your device's date settings.\\Make sure that the day, month,
//       and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the
//       format 'yyyy-mm-dd'.' (Evaluate:Conversion), <n> the value written
//     BC 27.5 (#else): 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.' (Conversion)
//   Only the text and code lines are version-guarded; 28.5 and 29.0 agree on every reading.
//   State_<Cell>, the same on every version: the current key is 2 (D2) in SetCurrentKey and CurrentKeyIndex and 1 (Id) in the
//   others. FilterFindFirst has the filter 'Id: 2' and counts 1 row; GetTableAfterGet and FindSetNext have no filter and count 3.
//   KeyList, the same on every version: 3 keys, Id, D2 and $systemId.
//   Table 73615: Id (field 1, Integer, the primary key PK), D2 (field 2, Date, the only field of the secondary key S). S is key 2.
//   States (<Cell> in the test name, <cell> in the reading keys), each before FR := RR.Field(2) and the write:
//     SetCurrentKey (setcurkey)       Row.SetCurrentKey(D2) on a Record never read, then RR.GetTable(Row) (RecordRef has no
//                                     SetCurrentKey); empty table
//     CurrentKeyIndex (curkeyidx)     RR.Open, RR.CurrentKeyIndex(2); empty table
//     FilterFindFirst (filterfind)    RR.Open, RR.Field(1).SetRange(2), RR.FindFirst(); three rows stored
//     GetTableAfterGet (gettable)     Fetched.Get(2) into a Record, then RR.GetTable(Fetched); three rows stored
//     FindSetNext (findnext)          RR.Open, RR.FindSet(), one RR.Next(); three rows stored
//     Control (control)               a fresh RR.Open of the empty table, value 1 only (the shape pull request 2219 measured, so
//                                     this run has a known reading)
//   The three rows: Id 1 with D2 2026-01-15, Id 2 with 2026-02-16, Id 3 with 2026-03-17, inserted in the test and not committed. The
//   three stored-row states stand on Id 2, so _after tells an unchanged field from a cleared or a changed one. Under the lone
//   asserterror BC rolls the inserts back; _after reads the RecordRef in memory, not the database.
//   Cells Write_<Cell>_<n>_<Frame>_<Form>, n the value 0, 1 or 31 of the typed Integer X; Frame is TryFunction (Ok :=
//   TryAssign(FR, X) or TryValue(FR, X), FR by var, X a by-value Integer; reading <cell>_try) or AssertError (a lone asserterror
//   in the test method); Form is Assign (FR.Value := X) or Value (FR.Value(X)). The reading keys start with
//   <cell>_v<n>_<frame>_<form> (frame tryfn or aserr; form assign or value): |text and |code (ObserveError; 'none' for both when
//   the TryFunction returned true) and _after (Format(FR.Value, 0, 9) after the write).
//   Each write test: Initialize() (DeleteAll), InsertRows() in the stored-row states, X set, ClearLastError, the state, FR :=
//   RR.Field(2), then the write; nothing else runs between the state and the write.
//   State_<Cell> builds the same state with the same statements and reads it instead of writing: <cell>_keyindex
//   (RR.CurrentKeyIndex()), <cell>_key (RR.CurrentKey()), <cell>_filters (RR.GetFilters()), <cell>_id and <cell>_d2 (fields 1 and 2 of
//   the RecordRef, format 9) and <cell>_count (RR.Count()).
//   KeyList reads how BC lists the keys: keycount (RR.KeyCount()) and key<i> (the field names of RR.KeyIndex(i) and its Active()).
//   Not measured: a filter on the Date field itself; a state with another current key and a stored row; a current key that does not
//   hold the Date field; RR.Get, RR.Find('-'), RR.FindLast, RR.SetRecFilter, RR.SetTable, RR.Init; a second write after a failed
//   one; a temporary table; these states for the other key positions and shapes;
//   values other than 0, 1 and 31; an Integer in a Variant, BigInteger, Decimal; FR.Validate; Time and DateTime fields in a key.
// BC versions: 27, 28, 29 by CI
table 73615 "LT FKP State Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; D2; Date) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(S; D2) { }
    }
}

codeunit 73614 "LT FKP Key State Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // Every test's first line: the table starts empty.
    local procedure Initialize()
    var
        Row: Record "LT FKP State Row";
    begin
        Row.DeleteAll();
    end;

    // The rows of the stored-row states, each with a Date of its own.
    local procedure InsertRows()
    begin
        InsertRow(1, 20260115D);
        InsertRow(2, 20260216D);
        InsertRow(3, 20260317D);
    end;

    local procedure InsertRow(Id: Integer; D2: Date)
    var
        Row: Record "LT FKP State Row";
    begin
        Row.Id := Id;
        Row.D2 := D2;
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
    local procedure ObserveKeys(var Observer: Codeunit "Probe Observer"; var RR: RecordRef)
    var
        KR: KeyRef;
        FR: FieldRef;
        i: Integer;
        j: Integer;
        Names: Text;
    begin
        Observer.Observe('keycount', Format(RR.KeyCount()));
        for i := 1 to RR.KeyCount() do begin
            KR := RR.KeyIndex(i);
            Names := '';
            for j := 1 to KR.FieldCount() do begin
                FR := KR.FieldIndex(j);
                if j > 1 then
                    Names += ',';
                Names += FR.Name;
            end;
            Observer.Observe('key' + Format(i), Names + ' active=' + Format(KR.Active()));
        end;
    end;

    local procedure ObserveState(var Observer: Codeunit "Probe Observer"; var RR: RecordRef; Cell: Text)
    begin
        Observer.Observe(Cell + '_keyindex', Format(RR.CurrentKeyIndex()));
        Observer.Observe(Cell + '_key', RR.CurrentKey());
        Observer.Observe(Cell + '_filters', RR.GetFilters());
        Observer.Observe(Cell + '_id', Format(RR.Field(1).Value, 0, 9));
        Observer.Observe(Cell + '_d2', Format(RR.Field(2).Value, 0, 9));
        Observer.Observe(Cell + '_count', Format(RR.Count()));
    end;

    // The keys of the table as BC lists them: key 2 is the Date field alone.
    [Test]
    procedure KeyList()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT FKP State Row");
        ObserveKeys(Observer, RR);
        Observer.Expect('keycount', '3');
        Observer.Expect('key1', 'Id active=Yes');
        Observer.Expect('key2', 'D2 active=Yes');
        Observer.Expect('key3', '$systemId active=Yes');
        Observer.Verify();
    end;

    // State: S current by Row.SetCurrentKey and RR.GetTable. Reads it, no write.
    [Test]
    procedure State_SetCurrentKey()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKP State Row";
        RR: RecordRef;
    begin
        Initialize();
        Row.SetCurrentKey(D2);
        RR.GetTable(Row);
        ObserveState(Observer, RR, 'setcurkey');
        Observer.Expect('setcurkey_keyindex', '2');
        Observer.Expect('setcurkey_key', 'D2');
        Observer.Expect('setcurkey_filters', '');
        Observer.Expect('setcurkey_id', '0');
        Observer.Expect('setcurkey_d2', '');
        Observer.Expect('setcurkey_count', '0');
        Observer.Verify();
    end;

    // S current by Row.SetCurrentKey and RR.GetTable; X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_SetCurrentKey_0_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKP State Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        Row.SetCurrentKey(D2);
        RR.GetTable(Row);
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'setcurkey_v0_tryfn_assign', Ok);
        Observer.Observe('setcurkey_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('setcurkey_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('setcurkey_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('setcurkey_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('setcurkey_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('setcurkey_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('setcurkey_v0_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // S current by Row.SetCurrentKey and RR.GetTable; X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_SetCurrentKey_0_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKP State Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        Row.SetCurrentKey(D2);
        RR.GetTable(Row);
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'setcurkey_v0_tryfn_value', Ok);
        Observer.Observe('setcurkey_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('setcurkey_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('setcurkey_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('setcurkey_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('setcurkey_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('setcurkey_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('setcurkey_v0_tryfn_value_after', '');
        Observer.Verify();
    end;

    // S current by Row.SetCurrentKey and RR.GetTable; X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_SetCurrentKey_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKP State Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        Row.SetCurrentKey(D2);
        RR.GetTable(Row);
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('setcurkey_v0_aserr_assign');
        Observer.Observe('setcurkey_v0_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('setcurkey_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('setcurkey_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('setcurkey_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('setcurkey_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('setcurkey_v0_aserr_assign_after', '');
        Observer.Verify();
    end;

    // S current by Row.SetCurrentKey and RR.GetTable; X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_SetCurrentKey_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKP State Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        Row.SetCurrentKey(D2);
        RR.GetTable(Row);
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('setcurkey_v0_aserr_value');
        Observer.Observe('setcurkey_v0_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('setcurkey_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('setcurkey_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('setcurkey_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('setcurkey_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('setcurkey_v0_aserr_value_after', '');
        Observer.Verify();
    end;

    // S current by Row.SetCurrentKey and RR.GetTable; X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_SetCurrentKey_1_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKP State Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        Row.SetCurrentKey(D2);
        RR.GetTable(Row);
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'setcurkey_v1_tryfn_assign', Ok);
        Observer.Observe('setcurkey_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('setcurkey_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('setcurkey_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('setcurkey_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('setcurkey_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('setcurkey_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('setcurkey_v1_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // S current by Row.SetCurrentKey and RR.GetTable; X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_SetCurrentKey_1_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKP State Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        Row.SetCurrentKey(D2);
        RR.GetTable(Row);
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'setcurkey_v1_tryfn_value', Ok);
        Observer.Observe('setcurkey_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('setcurkey_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('setcurkey_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('setcurkey_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('setcurkey_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('setcurkey_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('setcurkey_v1_tryfn_value_after', '');
        Observer.Verify();
    end;

    // S current by Row.SetCurrentKey and RR.GetTable; X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_SetCurrentKey_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKP State Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        Row.SetCurrentKey(D2);
        RR.GetTable(Row);
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('setcurkey_v1_aserr_assign');
        Observer.Observe('setcurkey_v1_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('setcurkey_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('setcurkey_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('setcurkey_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('setcurkey_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('setcurkey_v1_aserr_assign_after', '');
        Observer.Verify();
    end;

    // S current by Row.SetCurrentKey and RR.GetTable; X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_SetCurrentKey_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKP State Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        Row.SetCurrentKey(D2);
        RR.GetTable(Row);
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('setcurkey_v1_aserr_value');
        Observer.Observe('setcurkey_v1_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('setcurkey_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('setcurkey_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('setcurkey_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('setcurkey_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('setcurkey_v1_aserr_value_after', '');
        Observer.Verify();
    end;

    // S current by Row.SetCurrentKey and RR.GetTable; X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_SetCurrentKey_31_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKP State Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        Row.SetCurrentKey(D2);
        RR.GetTable(Row);
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'setcurkey_v31_tryfn_assign', Ok);
        Observer.Observe('setcurkey_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('setcurkey_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('setcurkey_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('setcurkey_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('setcurkey_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('setcurkey_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('setcurkey_v31_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // S current by Row.SetCurrentKey and RR.GetTable; X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_SetCurrentKey_31_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKP State Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        Row.SetCurrentKey(D2);
        RR.GetTable(Row);
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'setcurkey_v31_tryfn_value', Ok);
        Observer.Observe('setcurkey_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('setcurkey_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('setcurkey_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('setcurkey_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('setcurkey_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('setcurkey_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('setcurkey_v31_tryfn_value_after', '');
        Observer.Verify();
    end;

    // S current by Row.SetCurrentKey and RR.GetTable; X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_SetCurrentKey_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKP State Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        Row.SetCurrentKey(D2);
        RR.GetTable(Row);
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('setcurkey_v31_aserr_assign');
        Observer.Observe('setcurkey_v31_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('setcurkey_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('setcurkey_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('setcurkey_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('setcurkey_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('setcurkey_v31_aserr_assign_after', '');
        Observer.Verify();
    end;

    // S current by Row.SetCurrentKey and RR.GetTable; X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_SetCurrentKey_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKP State Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        Row.SetCurrentKey(D2);
        RR.GetTable(Row);
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('setcurkey_v31_aserr_value');
        Observer.Observe('setcurkey_v31_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('setcurkey_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('setcurkey_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('setcurkey_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('setcurkey_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('setcurkey_v31_aserr_value_after', '');
        Observer.Verify();
    end;

    // State: S current by RR.CurrentKeyIndex(2). Reads it, no write.
    [Test]
    procedure State_CurrentKeyIndex()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT FKP State Row");
        RR.CurrentKeyIndex(2);
        ObserveState(Observer, RR, 'curkeyidx');
        Observer.Expect('curkeyidx_keyindex', '2');
        Observer.Expect('curkeyidx_key', 'D2');
        Observer.Expect('curkeyidx_filters', '');
        Observer.Expect('curkeyidx_id', '0');
        Observer.Expect('curkeyidx_d2', '');
        Observer.Expect('curkeyidx_count', '0');
        Observer.Verify();
    end;

    // S current by RR.CurrentKeyIndex(2); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_CurrentKeyIndex_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP State Row");
        RR.CurrentKeyIndex(2);
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'curkeyidx_v0_tryfn_assign', Ok);
        Observer.Observe('curkeyidx_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('curkeyidx_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('curkeyidx_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('curkeyidx_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('curkeyidx_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('curkeyidx_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('curkeyidx_v0_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // S current by RR.CurrentKeyIndex(2); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_CurrentKeyIndex_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKP State Row");
        RR.CurrentKeyIndex(2);
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'curkeyidx_v0_tryfn_value', Ok);
        Observer.Observe('curkeyidx_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('curkeyidx_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('curkeyidx_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('curkeyidx_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('curkeyidx_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('curkeyidx_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('curkeyidx_v0_tryfn_value_after', '');
        Observer.Verify();
    end;

    // S current by RR.CurrentKeyIndex(2); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_CurrentKeyIndex_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKP State Row");
        RR.CurrentKeyIndex(2);
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('curkeyidx_v0_aserr_assign');
        Observer.Observe('curkeyidx_v0_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('curkeyidx_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('curkeyidx_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('curkeyidx_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('curkeyidx_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('curkeyidx_v0_aserr_assign_after', '');
        Observer.Verify();
    end;

    // S current by RR.CurrentKeyIndex(2); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_CurrentKeyIndex_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKP State Row");
        RR.CurrentKeyIndex(2);
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('curkeyidx_v0_aserr_value');
        Observer.Observe('curkeyidx_v0_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('curkeyidx_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('curkeyidx_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('curkeyidx_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('curkeyidx_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('curkeyidx_v0_aserr_value_after', '');
        Observer.Verify();
    end;

    // S current by RR.CurrentKeyIndex(2); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_CurrentKeyIndex_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP State Row");
        RR.CurrentKeyIndex(2);
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'curkeyidx_v1_tryfn_assign', Ok);
        Observer.Observe('curkeyidx_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('curkeyidx_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('curkeyidx_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('curkeyidx_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('curkeyidx_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('curkeyidx_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('curkeyidx_v1_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // S current by RR.CurrentKeyIndex(2); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_CurrentKeyIndex_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKP State Row");
        RR.CurrentKeyIndex(2);
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'curkeyidx_v1_tryfn_value', Ok);
        Observer.Observe('curkeyidx_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('curkeyidx_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('curkeyidx_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('curkeyidx_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('curkeyidx_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('curkeyidx_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('curkeyidx_v1_tryfn_value_after', '');
        Observer.Verify();
    end;

    // S current by RR.CurrentKeyIndex(2); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_CurrentKeyIndex_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKP State Row");
        RR.CurrentKeyIndex(2);
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('curkeyidx_v1_aserr_assign');
        Observer.Observe('curkeyidx_v1_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('curkeyidx_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('curkeyidx_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('curkeyidx_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('curkeyidx_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('curkeyidx_v1_aserr_assign_after', '');
        Observer.Verify();
    end;

    // S current by RR.CurrentKeyIndex(2); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_CurrentKeyIndex_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKP State Row");
        RR.CurrentKeyIndex(2);
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('curkeyidx_v1_aserr_value');
        Observer.Observe('curkeyidx_v1_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('curkeyidx_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('curkeyidx_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('curkeyidx_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('curkeyidx_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('curkeyidx_v1_aserr_value_after', '');
        Observer.Verify();
    end;

    // S current by RR.CurrentKeyIndex(2); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_CurrentKeyIndex_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP State Row");
        RR.CurrentKeyIndex(2);
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'curkeyidx_v31_tryfn_assign', Ok);
        Observer.Observe('curkeyidx_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('curkeyidx_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('curkeyidx_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('curkeyidx_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('curkeyidx_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('curkeyidx_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('curkeyidx_v31_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // S current by RR.CurrentKeyIndex(2); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_CurrentKeyIndex_31_TryFunction_Value()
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
        RR.Open(Database::"LT FKP State Row");
        RR.CurrentKeyIndex(2);
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'curkeyidx_v31_tryfn_value', Ok);
        Observer.Observe('curkeyidx_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('curkeyidx_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('curkeyidx_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('curkeyidx_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('curkeyidx_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('curkeyidx_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('curkeyidx_v31_tryfn_value_after', '');
        Observer.Verify();
    end;

    // S current by RR.CurrentKeyIndex(2); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_CurrentKeyIndex_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKP State Row");
        RR.CurrentKeyIndex(2);
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('curkeyidx_v31_aserr_assign');
        Observer.Observe('curkeyidx_v31_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('curkeyidx_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('curkeyidx_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('curkeyidx_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('curkeyidx_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('curkeyidx_v31_aserr_assign_after', '');
        Observer.Verify();
    end;

    // S current by RR.CurrentKeyIndex(2); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_CurrentKeyIndex_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKP State Row");
        RR.CurrentKeyIndex(2);
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('curkeyidx_v31_aserr_value');
        Observer.Observe('curkeyidx_v31_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('curkeyidx_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('curkeyidx_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('curkeyidx_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('curkeyidx_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('curkeyidx_v31_aserr_value_after', '');
        Observer.Verify();
    end;

    // State: Row Id 2 found by a filter on Id and RR.FindFirst. Reads it, no write.
    [Test]
    procedure State_FilterFindFirst()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        InsertRows();
        RR.Open(Database::"LT FKP State Row");
        RR.Field(1).SetRange(2);
        RR.FindFirst();
        ObserveState(Observer, RR, 'filterfind');
        Observer.Expect('filterfind_keyindex', '1');
        Observer.Expect('filterfind_key', 'Id');
        Observer.Expect('filterfind_filters', 'Id: 2');
        Observer.Expect('filterfind_id', '2');
        Observer.Expect('filterfind_d2', '2026-02-16');
        Observer.Expect('filterfind_count', '1');
        Observer.Verify();
    end;

    // Row Id 2 found by a filter on Id and RR.FindFirst; X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_FilterFindFirst_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP State Row");
        RR.Field(1).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'filterfind_v0_tryfn_assign', Ok);
        Observer.Observe('filterfind_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('filterfind_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('filterfind_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('filterfind_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('filterfind_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('filterfind_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('filterfind_v0_tryfn_assign_after', '2026-02-16');
        Observer.Verify();
    end;

    // Row Id 2 found by a filter on Id and RR.FindFirst; X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_FilterFindFirst_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKP State Row");
        RR.Field(1).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'filterfind_v0_tryfn_value', Ok);
        Observer.Observe('filterfind_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('filterfind_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('filterfind_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('filterfind_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('filterfind_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('filterfind_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('filterfind_v0_tryfn_value_after', '2026-02-16');
        Observer.Verify();
    end;

    // Row Id 2 found by a filter on Id and RR.FindFirst; X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_FilterFindFirst_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKP State Row");
        RR.Field(1).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('filterfind_v0_aserr_assign');
        Observer.Observe('filterfind_v0_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('filterfind_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('filterfind_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('filterfind_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('filterfind_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('filterfind_v0_aserr_assign_after', '2026-02-16');
        Observer.Verify();
    end;

    // Row Id 2 found by a filter on Id and RR.FindFirst; X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_FilterFindFirst_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKP State Row");
        RR.Field(1).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('filterfind_v0_aserr_value');
        Observer.Observe('filterfind_v0_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('filterfind_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('filterfind_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('filterfind_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('filterfind_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('filterfind_v0_aserr_value_after', '2026-02-16');
        Observer.Verify();
    end;

    // Row Id 2 found by a filter on Id and RR.FindFirst; X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_FilterFindFirst_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP State Row");
        RR.Field(1).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'filterfind_v1_tryfn_assign', Ok);
        Observer.Observe('filterfind_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('filterfind_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('filterfind_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('filterfind_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('filterfind_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('filterfind_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('filterfind_v1_tryfn_assign_after', '2026-02-16');
        Observer.Verify();
    end;

    // Row Id 2 found by a filter on Id and RR.FindFirst; X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_FilterFindFirst_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKP State Row");
        RR.Field(1).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'filterfind_v1_tryfn_value', Ok);
        Observer.Observe('filterfind_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('filterfind_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('filterfind_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('filterfind_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('filterfind_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('filterfind_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('filterfind_v1_tryfn_value_after', '2026-02-16');
        Observer.Verify();
    end;

    // Row Id 2 found by a filter on Id and RR.FindFirst; X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_FilterFindFirst_1_AssertError_Assign()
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
        RR.Open(Database::"LT FKP State Row");
        RR.Field(1).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('filterfind_v1_aserr_assign');
        Observer.Observe('filterfind_v1_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('filterfind_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('filterfind_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('filterfind_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('filterfind_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('filterfind_v1_aserr_assign_after', '2026-02-16');
        Observer.Verify();
    end;

    // Row Id 2 found by a filter on Id and RR.FindFirst; X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_FilterFindFirst_1_AssertError_Value()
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
        RR.Open(Database::"LT FKP State Row");
        RR.Field(1).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('filterfind_v1_aserr_value');
        Observer.Observe('filterfind_v1_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('filterfind_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('filterfind_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('filterfind_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('filterfind_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('filterfind_v1_aserr_value_after', '2026-02-16');
        Observer.Verify();
    end;

    // Row Id 2 found by a filter on Id and RR.FindFirst; X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_FilterFindFirst_31_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKP State Row");
        RR.Field(1).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'filterfind_v31_tryfn_assign', Ok);
        Observer.Observe('filterfind_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('filterfind_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('filterfind_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('filterfind_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('filterfind_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('filterfind_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('filterfind_v31_tryfn_assign_after', '2026-02-16');
        Observer.Verify();
    end;

    // Row Id 2 found by a filter on Id and RR.FindFirst; X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_FilterFindFirst_31_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKP State Row");
        RR.Field(1).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'filterfind_v31_tryfn_value', Ok);
        Observer.Observe('filterfind_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('filterfind_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('filterfind_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('filterfind_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('filterfind_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('filterfind_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('filterfind_v31_tryfn_value_after', '2026-02-16');
        Observer.Verify();
    end;

    // Row Id 2 found by a filter on Id and RR.FindFirst; X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_FilterFindFirst_31_AssertError_Assign()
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
        RR.Open(Database::"LT FKP State Row");
        RR.Field(1).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('filterfind_v31_aserr_assign');
        Observer.Observe('filterfind_v31_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('filterfind_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('filterfind_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('filterfind_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('filterfind_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('filterfind_v31_aserr_assign_after', '2026-02-16');
        Observer.Verify();
    end;

    // Row Id 2 found by a filter on Id and RR.FindFirst; X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_FilterFindFirst_31_AssertError_Value()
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
        RR.Open(Database::"LT FKP State Row");
        RR.Field(1).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('filterfind_v31_aserr_value');
        Observer.Observe('filterfind_v31_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('filterfind_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('filterfind_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('filterfind_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('filterfind_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('filterfind_v31_aserr_value_after', '2026-02-16');
        Observer.Verify();
    end;

    // State: Row Id 2 read by Get, then RR.GetTable. Reads it, no write.
    [Test]
    procedure State_GetTableAfterGet()
    var
        Observer: Codeunit "Probe Observer";
        Fetched: Record "LT FKP State Row";
        RR: RecordRef;
    begin
        Initialize();
        InsertRows();
        Fetched.Get(2);
        RR.GetTable(Fetched);
        ObserveState(Observer, RR, 'gettable');
        Observer.Expect('gettable_keyindex', '1');
        Observer.Expect('gettable_key', 'Id');
        Observer.Expect('gettable_filters', '');
        Observer.Expect('gettable_id', '2');
        Observer.Expect('gettable_d2', '2026-02-16');
        Observer.Expect('gettable_count', '3');
        Observer.Verify();
    end;

    // Row Id 2 read by Get, then RR.GetTable; X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_GetTableAfterGet_0_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Fetched: Record "LT FKP State Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertRows();
        X := 0;
        ClearLastError();
        Fetched.Get(2);
        RR.GetTable(Fetched);
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'gettable_v0_tryfn_assign', Ok);
        Observer.Observe('gettable_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('gettable_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('gettable_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('gettable_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('gettable_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('gettable_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('gettable_v0_tryfn_assign_after', '2026-02-16');
        Observer.Verify();
    end;

    // Row Id 2 read by Get, then RR.GetTable; X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_GetTableAfterGet_0_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        Fetched: Record "LT FKP State Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertRows();
        X := 0;
        ClearLastError();
        Fetched.Get(2);
        RR.GetTable(Fetched);
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'gettable_v0_tryfn_value', Ok);
        Observer.Observe('gettable_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('gettable_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('gettable_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('gettable_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('gettable_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('gettable_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('gettable_v0_tryfn_value_after', '2026-02-16');
        Observer.Verify();
    end;

    // Row Id 2 read by Get, then RR.GetTable; X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_GetTableAfterGet_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Fetched: Record "LT FKP State Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertRows();
        X := 0;
        ClearLastError();
        Fetched.Get(2);
        RR.GetTable(Fetched);
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('gettable_v0_aserr_assign');
        Observer.Observe('gettable_v0_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('gettable_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('gettable_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('gettable_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('gettable_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('gettable_v0_aserr_assign_after', '2026-02-16');
        Observer.Verify();
    end;

    // Row Id 2 read by Get, then RR.GetTable; X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_GetTableAfterGet_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        Fetched: Record "LT FKP State Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertRows();
        X := 0;
        ClearLastError();
        Fetched.Get(2);
        RR.GetTable(Fetched);
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('gettable_v0_aserr_value');
        Observer.Observe('gettable_v0_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('gettable_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('gettable_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('gettable_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('gettable_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('gettable_v0_aserr_value_after', '2026-02-16');
        Observer.Verify();
    end;

    // Row Id 2 read by Get, then RR.GetTable; X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_GetTableAfterGet_1_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Fetched: Record "LT FKP State Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertRows();
        X := 1;
        ClearLastError();
        Fetched.Get(2);
        RR.GetTable(Fetched);
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'gettable_v1_tryfn_assign', Ok);
        Observer.Observe('gettable_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('gettable_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('gettable_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('gettable_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('gettable_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('gettable_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('gettable_v1_tryfn_assign_after', '2026-02-16');
        Observer.Verify();
    end;

    // Row Id 2 read by Get, then RR.GetTable; X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_GetTableAfterGet_1_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        Fetched: Record "LT FKP State Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertRows();
        X := 1;
        ClearLastError();
        Fetched.Get(2);
        RR.GetTable(Fetched);
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'gettable_v1_tryfn_value', Ok);
        Observer.Observe('gettable_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('gettable_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('gettable_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('gettable_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('gettable_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('gettable_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('gettable_v1_tryfn_value_after', '2026-02-16');
        Observer.Verify();
    end;

    // Row Id 2 read by Get, then RR.GetTable; X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_GetTableAfterGet_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Fetched: Record "LT FKP State Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertRows();
        X := 1;
        ClearLastError();
        Fetched.Get(2);
        RR.GetTable(Fetched);
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('gettable_v1_aserr_assign');
        Observer.Observe('gettable_v1_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('gettable_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('gettable_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('gettable_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('gettable_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('gettable_v1_aserr_assign_after', '2026-02-16');
        Observer.Verify();
    end;

    // Row Id 2 read by Get, then RR.GetTable; X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_GetTableAfterGet_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        Fetched: Record "LT FKP State Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertRows();
        X := 1;
        ClearLastError();
        Fetched.Get(2);
        RR.GetTable(Fetched);
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('gettable_v1_aserr_value');
        Observer.Observe('gettable_v1_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('gettable_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('gettable_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('gettable_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('gettable_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('gettable_v1_aserr_value_after', '2026-02-16');
        Observer.Verify();
    end;

    // Row Id 2 read by Get, then RR.GetTable; X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_GetTableAfterGet_31_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Fetched: Record "LT FKP State Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertRows();
        X := 31;
        ClearLastError();
        Fetched.Get(2);
        RR.GetTable(Fetched);
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'gettable_v31_tryfn_assign', Ok);
        Observer.Observe('gettable_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('gettable_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('gettable_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('gettable_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('gettable_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('gettable_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('gettable_v31_tryfn_assign_after', '2026-02-16');
        Observer.Verify();
    end;

    // Row Id 2 read by Get, then RR.GetTable; X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_GetTableAfterGet_31_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        Fetched: Record "LT FKP State Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertRows();
        X := 31;
        ClearLastError();
        Fetched.Get(2);
        RR.GetTable(Fetched);
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'gettable_v31_tryfn_value', Ok);
        Observer.Observe('gettable_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('gettable_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('gettable_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('gettable_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('gettable_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('gettable_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('gettable_v31_tryfn_value_after', '2026-02-16');
        Observer.Verify();
    end;

    // Row Id 2 read by Get, then RR.GetTable; X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_GetTableAfterGet_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Fetched: Record "LT FKP State Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertRows();
        X := 31;
        ClearLastError();
        Fetched.Get(2);
        RR.GetTable(Fetched);
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('gettable_v31_aserr_assign');
        Observer.Observe('gettable_v31_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('gettable_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('gettable_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('gettable_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('gettable_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('gettable_v31_aserr_assign_after', '2026-02-16');
        Observer.Verify();
    end;

    // Row Id 2 read by Get, then RR.GetTable; X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_GetTableAfterGet_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        Fetched: Record "LT FKP State Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertRows();
        X := 31;
        ClearLastError();
        Fetched.Get(2);
        RR.GetTable(Fetched);
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('gettable_v31_aserr_value');
        Observer.Observe('gettable_v31_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('gettable_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('gettable_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('gettable_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('gettable_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('gettable_v31_aserr_value_after', '2026-02-16');
        Observer.Verify();
    end;

    // State: Row Id 2 reached by RR.FindSet and one RR.Next. Reads it, no write.
    [Test]
    procedure State_FindSetNext()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        InsertRows();
        RR.Open(Database::"LT FKP State Row");
        RR.FindSet();
        RR.Next();
        ObserveState(Observer, RR, 'findnext');
        Observer.Expect('findnext_keyindex', '1');
        Observer.Expect('findnext_key', 'Id');
        Observer.Expect('findnext_filters', '');
        Observer.Expect('findnext_id', '2');
        Observer.Expect('findnext_d2', '2026-02-16');
        Observer.Expect('findnext_count', '3');
        Observer.Verify();
    end;

    // Row Id 2 reached by RR.FindSet and one RR.Next; X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_FindSetNext_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP State Row");
        RR.FindSet();
        RR.Next();
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'findnext_v0_tryfn_assign', Ok);
        Observer.Observe('findnext_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('findnext_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('findnext_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('findnext_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('findnext_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('findnext_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('findnext_v0_tryfn_assign_after', '2026-02-16');
        Observer.Verify();
    end;

    // Row Id 2 reached by RR.FindSet and one RR.Next; X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_FindSetNext_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKP State Row");
        RR.FindSet();
        RR.Next();
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'findnext_v0_tryfn_value', Ok);
        Observer.Observe('findnext_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('findnext_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('findnext_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('findnext_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('findnext_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('findnext_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('findnext_v0_tryfn_value_after', '2026-02-16');
        Observer.Verify();
    end;

    // Row Id 2 reached by RR.FindSet and one RR.Next; X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_FindSetNext_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKP State Row");
        RR.FindSet();
        RR.Next();
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('findnext_v0_aserr_assign');
        Observer.Observe('findnext_v0_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('findnext_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('findnext_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('findnext_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('findnext_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('findnext_v0_aserr_assign_after', '2026-02-16');
        Observer.Verify();
    end;

    // Row Id 2 reached by RR.FindSet and one RR.Next; X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_FindSetNext_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKP State Row");
        RR.FindSet();
        RR.Next();
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('findnext_v0_aserr_value');
        Observer.Observe('findnext_v0_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('findnext_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('findnext_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('findnext_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('findnext_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('findnext_v0_aserr_value_after', '2026-02-16');
        Observer.Verify();
    end;

    // Row Id 2 reached by RR.FindSet and one RR.Next; X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_FindSetNext_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP State Row");
        RR.FindSet();
        RR.Next();
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'findnext_v1_tryfn_assign', Ok);
        Observer.Observe('findnext_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('findnext_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('findnext_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('findnext_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('findnext_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('findnext_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('findnext_v1_tryfn_assign_after', '2026-02-16');
        Observer.Verify();
    end;

    // Row Id 2 reached by RR.FindSet and one RR.Next; X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_FindSetNext_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKP State Row");
        RR.FindSet();
        RR.Next();
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'findnext_v1_tryfn_value', Ok);
        Observer.Observe('findnext_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('findnext_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('findnext_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('findnext_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('findnext_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('findnext_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('findnext_v1_tryfn_value_after', '2026-02-16');
        Observer.Verify();
    end;

    // Row Id 2 reached by RR.FindSet and one RR.Next; X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_FindSetNext_1_AssertError_Assign()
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
        RR.Open(Database::"LT FKP State Row");
        RR.FindSet();
        RR.Next();
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('findnext_v1_aserr_assign');
        Observer.Observe('findnext_v1_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('findnext_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('findnext_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('findnext_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('findnext_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('findnext_v1_aserr_assign_after', '2026-02-16');
        Observer.Verify();
    end;

    // Row Id 2 reached by RR.FindSet and one RR.Next; X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_FindSetNext_1_AssertError_Value()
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
        RR.Open(Database::"LT FKP State Row");
        RR.FindSet();
        RR.Next();
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('findnext_v1_aserr_value');
        Observer.Observe('findnext_v1_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('findnext_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('findnext_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('findnext_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('findnext_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('findnext_v1_aserr_value_after', '2026-02-16');
        Observer.Verify();
    end;

    // Row Id 2 reached by RR.FindSet and one RR.Next; X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_FindSetNext_31_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKP State Row");
        RR.FindSet();
        RR.Next();
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'findnext_v31_tryfn_assign', Ok);
        Observer.Observe('findnext_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('findnext_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('findnext_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('findnext_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('findnext_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('findnext_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('findnext_v31_tryfn_assign_after', '2026-02-16');
        Observer.Verify();
    end;

    // Row Id 2 reached by RR.FindSet and one RR.Next; X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_FindSetNext_31_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKP State Row");
        RR.FindSet();
        RR.Next();
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'findnext_v31_tryfn_value', Ok);
        Observer.Observe('findnext_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('findnext_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('findnext_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('findnext_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('findnext_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('findnext_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('findnext_v31_tryfn_value_after', '2026-02-16');
        Observer.Verify();
    end;

    // Row Id 2 reached by RR.FindSet and one RR.Next; X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_FindSetNext_31_AssertError_Assign()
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
        RR.Open(Database::"LT FKP State Row");
        RR.FindSet();
        RR.Next();
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('findnext_v31_aserr_assign');
        Observer.Observe('findnext_v31_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('findnext_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('findnext_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('findnext_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('findnext_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('findnext_v31_aserr_assign_after', '2026-02-16');
        Observer.Verify();
    end;

    // Row Id 2 reached by RR.FindSet and one RR.Next; X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_FindSetNext_31_AssertError_Value()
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
        RR.Open(Database::"LT FKP State Row");
        RR.FindSet();
        RR.Next();
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('findnext_v31_aserr_value');
        Observer.Observe('findnext_v31_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('findnext_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('findnext_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('findnext_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('findnext_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('findnext_v31_aserr_value_after', '2026-02-16');
        Observer.Verify();
    end;

    // State: Control, a fresh RR.Open. Reads it, no write.
    [Test]
    procedure State_Control()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT FKP State Row");
        ObserveState(Observer, RR, 'control');
        Observer.Expect('control_keyindex', '1');
        Observer.Expect('control_key', 'Id');
        Observer.Expect('control_filters', '');
        Observer.Expect('control_id', '0');
        Observer.Expect('control_d2', '');
        Observer.Expect('control_count', '0');
        Observer.Verify();
    end;

    // Control, a fresh RR.Open; X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Control_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP State Row");
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'control_v1_tryfn_assign', Ok);
        Observer.Observe('control_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('control_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('control_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('control_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('control_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('control_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('control_v1_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Control, a fresh RR.Open; X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Control_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKP State Row");
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'control_v1_tryfn_value', Ok);
        Observer.Observe('control_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('control_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('control_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('control_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('control_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('control_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('control_v1_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Control, a fresh RR.Open; X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Control_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKP State Row");
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('control_v1_aserr_assign');
        Observer.Observe('control_v1_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('control_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('control_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('control_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('control_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('control_v1_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Control, a fresh RR.Open; X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Control_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKP State Row");
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('control_v1_aserr_value');
        Observer.Observe('control_v1_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('control_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('control_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49136795311 on 27.5
        Observer.Expect('control_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('control_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('control_v1_aserr_value_after', '');
        Observer.Verify();
    end;
}
