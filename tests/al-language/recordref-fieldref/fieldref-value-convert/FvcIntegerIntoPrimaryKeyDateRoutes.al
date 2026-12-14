// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-value-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 79463 "LT FKX PK Alone Row" and 79464 "LT FKX State Row", table 79454
//   (FvcIntegerIntoDateMoreKeyShapes.al); test codeunit 79453
// local object: the keys of the tables are what the tests measure.
// Probe (AL Runner issue 9264, AL Runner pull request 10784): a typed Integer of 0, 1 or 31 written through a FieldRef into a Date
//   field of the primary key: (a) the FieldRef reached through the key instead of RR.Field(n), (b) the field also in other keys, for
//   two current keys and four ways to get the record. Corpus pull requests 2219 and 2220 have these routes and states for a Date
//   field in a secondary key only.
//   Every expected value is a PREDICTION until this pull request's CI run gives the readings. Observe round: every test ends with
//   Observer.Finish(), so the tests fail on purpose and report what BC did (OBSERVE messages); the assertions follow.
//   Prediction, the answer of every key position measured so far: the TryFunction returns false, the field keeps its value, and
//     BC 28.5 and 29.0: 'The format of the Date '<n>' does not match your device's date settings. ...' (Evaluate:Conversion)
//     BC 27.5: 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.' (Conversion)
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
//   _filters, _id, _d2, _n and _count (RR.Count()).
//   The rows are inserted in the test and not committed. Under the lone asserterror BC rolls them back; _after reads the RecordRef in
//   memory, not the database.
//   Tests Write_<Cell>_<n>_<Frame>_<Form>: n is the value of the typed Integer X; Frame is TryFunction (Ok := TryAssign(FR, X) or
//   TryValue(FR, X); reading _try) or AssertError (a lone asserterror in the test method); Form is Assign (FR.Value := X) or Value
//   (FR.Value(X)). The reading keys start with <key>_v<n>_<frame>_<form>: |text and |code (ObserveError; 'none' for both when the
//   TryFunction returned true) and _after (Format(FR.Value, 0, 9) after the write).
//   Each cell has six writes: 1 in both frames and both forms, 0 as TryFunction_Assign, 31 as AssertError_Value. The other six
//   crossings of value, frame and form are left out: none of the 316 write cells of corpus pull request 2220 depends on them.
//   The route cells also read _count (RR.Count() after the write; predicted 0).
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
    end;
}
