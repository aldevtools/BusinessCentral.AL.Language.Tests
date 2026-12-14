// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-value-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 79214 to 79224; test codeunit 79214
// local object: the keys of the tables are what the tests measure.
// Probe (AL Runner issue 9264, AL Runner pull request 10784): a typed Integer of 0, 1 or 31 written through a FieldRef into a Date
//   field of the primary key. Corpus pull request 2259 has six writes for each cell below; this file has the other six, on tables of
//   the same shape, so that each cell has all twelve.
//   Every expected value is a PREDICTION until this pull request's CI run gives the readings. Observe round: every test ends with
//   Observer.Finish(), so the tests fail on purpose and report what BC did (OBSERVE messages); the assertions follow.
//   Prediction, the answer of every key position measured so far: the TryFunction returns false, the field keeps its value, and
//     BC 28.5 and 29.0: 'The format of the Date '<n>' does not match your device's date settings. ...' (Evaluate:Conversion)
//     BC 27.5: 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.' (Conversion)
//   (a) Layout cells, RR.Field(n) on a fresh RR.Open of the empty, non-temporary table; <key> in brackets:
//     PrimaryFirstOfThree (pk3first): table 79214, RR.Field(1). First in a primary key of three fields
//     PrimarySecondOfThree (pk3second): table 79215, RR.Field(2). Second in a primary key of three fields
//     PrimaryThirdOfThree (pk3third): table 79216, RR.Field(3). Third in a primary key of three fields
//     PrimaryThirdOfFour (pk4third): table 79217, RR.Field(3). Third in a primary key of four fields
//     PrimaryFirstAndKey (pkfirstkey): table 79218, RR.Field(1). First in the primary key and alone in a secondary key
//     PrimaryFirstAndLongKey (pkfirstlong): table 79219, RR.Field(1). First in the primary key and second in a secondary key
//     NonClusteredSecond (nonclustsecond): table 79220, RR.Field(2). Second in a primary key that is not clustered, beside a clustered key of one field
//     PrimarySumDecimal (pksum): table 79221, RR.Field(1). The primary key has SumIndexFields with one Decimal field
//     PrimaryNoSiftIndex (pknosift): table 79222, RR.Field(1). The primary key has MaintainSiftIndex = false
//   (b) Route cells, the FieldRef reached through the key, on a fresh RR.Open of the empty table:
//     PrimaryAloneKeyIndex (alonekeyidx): FR := RR.KeyIndex(1).FieldIndex(1); The only field of the primary key, table 79223
//     PrimaryAloneKeyRef (alonekeyref): KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); The only field of the primary key, table 79223
//     PrimarySecondKeyIndex (secondkeyidx): FR := RR.KeyIndex(1).FieldIndex(2); Second in a primary key of three fields, table 79215
//     PrimarySecondKeyRef (secondkeyref): KR := RR.KeyIndex(1); FR := KR.FieldIndex(2); Second in a primary key of three fields, table 79215
//   (c) State cells, table 79224: Id (field 1), D2 (field 2, Date), N (field 3); keys PK (Id, D2), S (D2) and T (N). Every one of them
//       writes to RR.Field(2) of a table with three rows: Id 1, 2 and 3 with D2 2026-01-15, 2026-02-16 and 2026-03-17 and N 30, 20
//       and 10. The current key is S, which holds D2 (State Key_<Read>), or T, which does not (State Other_<Read>); <Read>:
//     FindFirst (sfindfirst, tfindfirst): RR.CurrentKeyIndex(n), RR.Field(1).SetRange(2), RR.FindFirst()
//     Get (sget, tget): Row.SetCurrentKey(...), Row.Get(2, 20260216D), RR.GetTable(Row)
//     FindSetNext (sfindnext, tfindnext): RR.CurrentKeyIndex(n), RR.FindSet(), one RR.Next(). Both keys have Id 2 as the second row;
//       FvcIntegerIntoPkDateStoredRows.al has rows whose second record differs between the keys
//     NewRecord (snew, tnew): RR.CurrentKeyIndex(n), RR.Init(), Id := 9; a record that is not stored
//   State_<Cell> builds the same state and reads it instead of writing: _keyindex (RR.CurrentKeyIndex()), _key (RR.CurrentKey()),
//   _filters, _f1, _f2, _f3 (the three fields) and _count (RR.Count()).
//   The rows are inserted in the test and not committed, so BC rolls them back under the lone asserterror.
//   Tests Write_<Cell>_<n>_<Frame>_<Form>: n is the value of the typed Integer X; Frame is TryFunction (Ok := TryAssign(FR, X) or
//   TryValue(FR, X); reading _try) or AssertError (a lone asserterror in the test method); Form is Assign (FR.Value := X) or Value
//   (FR.Value(X)). The reading keys start with <key>_v<n>_<frame>_<form>: |text and |code (ObserveError; 'none' for both when the
//   TryFunction returned true), _after (Format(FR.Value, 0, 9) after the write) and _count (RR.Count() after the write).
//   The twelve writes of a cell are 0, 1 and 31 in both frames and both forms.
//   Six of them are here: 0 as TryFunction_Value, 0 as AssertError in both forms, 31 as TryFunction in both forms, 31 as AssertError_Assign.
//   The state cells also read _id (field 1 after the write). _count is predicted 0 on the empty tables; in the state cells 1 under the
//   filter and 3 without it in the TryFunction frame, and 0 in the AssertError frame (the rows are rolled back).
//   KeyList_<Cell> reads how BC lists the keys: _keycount and _key<i> (field names and Active()). Predicted: the declared order, then
//   $systemId, Active() Yes for every key.
//   PrimarySumDecimal is the cell PrimarySumIndexFields of pull request 2259; FvcIntegerIntoPkDateKeyProperties.al has other sums.
//   Not measured: the first, second and fourth field of a primary key of four fields; a primary key of five or more fields; temporary
//   tables; values other than 0, 1 and 31; FR.Validate.
// BC versions: 27, 28, 29 by CI
table 79214 "LT FKY PK3 First Row"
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
        key(PK; D2, Id, N) { Clustered = true; }
    }
}

table 79215 "LT FKY PK3 Second Row"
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
        key(PK; Id, D2, N) { Clustered = true; }
    }
}

table 79216 "LT FKY PK3 Third Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; N; Integer) { }
        field(3; D2; Date) { }
    }

    keys
    {
        key(PK; Id, N, D2) { Clustered = true; }
    }
}

table 79217 "LT FKY PK4 Third Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; N; Integer) { }
        field(3; D2; Date) { }
        field(4; M; Integer) { }
    }

    keys
    {
        key(PK; Id, N, D2, M) { Clustered = true; }
    }
}

table 79218 "LT FKY PK First Key Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; D2; Date) { }
        field(2; Id; Integer) { }
    }

    keys
    {
        key(PK; D2, Id) { Clustered = true; }
        key(S; D2) { }
    }
}

table 79219 "LT FKY PK First Long Key Row"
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
        key(PK; D2, Id) { Clustered = true; }
        key(S; N, D2) { }
    }
}

table 79220 "LT FKY Non Clustered Row"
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
        key(PK; Id, D2) { Clustered = false; }
        key(ByN; N) { Clustered = true; }
    }
}

table 79221 "LT FKY PK Sum Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; D2; Date) { }
        field(2; Amount; Decimal) { }
    }

    keys
    {
        key(PK; D2) { Clustered = true; SumIndexFields = Amount; }
    }
}

table 79222 "LT FKY PK No Sift Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; D2; Date) { }
        field(2; Amount; Decimal) { }
    }

    keys
    {
        key(PK; D2) { Clustered = true; MaintainSiftIndex = false; }
    }
}

table 79223 "LT FKY PK Alone Row"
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

table 79224 "LT FKY State Row"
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

codeunit 79214 "LT FKY PK Other Write Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // Every test's first line: the tables start empty.
    local procedure Initialize()
    var
        PK3FirstRow: Record "LT FKY PK3 First Row";
        PK3SecondRow: Record "LT FKY PK3 Second Row";
        PK3ThirdRow: Record "LT FKY PK3 Third Row";
        PK4ThirdRow: Record "LT FKY PK4 Third Row";
        PKFirstKeyRow: Record "LT FKY PK First Key Row";
        PKFirstLongKeyRow: Record "LT FKY PK First Long Key Row";
        NonClusteredRow: Record "LT FKY Non Clustered Row";
        PKSumRow: Record "LT FKY PK Sum Row";
        PKNoSiftRow: Record "LT FKY PK No Sift Row";
        PKAloneRow: Record "LT FKY PK Alone Row";
        StateRow: Record "LT FKY State Row";
    begin
        PK3FirstRow.DeleteAll();
        PK3SecondRow.DeleteAll();
        PK3ThirdRow.DeleteAll();
        PK4ThirdRow.DeleteAll();
        PKFirstKeyRow.DeleteAll();
        PKFirstLongKeyRow.DeleteAll();
        NonClusteredRow.DeleteAll();
        PKSumRow.DeleteAll();
        PKNoSiftRow.DeleteAll();
        PKAloneRow.DeleteAll();
        StateRow.DeleteAll();
    end;

    // The rows of table "LT FKY State Row".
    local procedure InsertStateRows()
    begin
        InsertStateRow(1, 20260115D, 30);
        InsertStateRow(2, 20260216D, 20);
        InsertStateRow(3, 20260317D, 10);
    end;

    local procedure InsertStateRow(Id: Integer; D2: Date; N: Integer)
    var
        Row: Record "LT FKY State Row";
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

    // The keys of table "LT FKY PK3 First Row" as BC lists them.
    [Test]
    procedure KeyList_PrimaryFirstOfThree()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT FKY PK3 First Row");
        ObserveKeys(Observer, RR, 'pk3first');
        Observer.Finish();
    end;

    // The keys of table "LT FKY PK3 Second Row" as BC lists them.
    [Test]
    procedure KeyList_PrimarySecondOfThree()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT FKY PK3 Second Row");
        ObserveKeys(Observer, RR, 'pk3second');
        Observer.Finish();
    end;

    // The keys of table "LT FKY PK3 Third Row" as BC lists them.
    [Test]
    procedure KeyList_PrimaryThirdOfThree()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT FKY PK3 Third Row");
        ObserveKeys(Observer, RR, 'pk3third');
        Observer.Finish();
    end;

    // The keys of table "LT FKY PK4 Third Row" as BC lists them.
    [Test]
    procedure KeyList_PrimaryThirdOfFour()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT FKY PK4 Third Row");
        ObserveKeys(Observer, RR, 'pk4third');
        Observer.Finish();
    end;

    // The keys of table "LT FKY PK First Key Row" as BC lists them.
    [Test]
    procedure KeyList_PrimaryFirstAndKey()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT FKY PK First Key Row");
        ObserveKeys(Observer, RR, 'pkfirstkey');
        Observer.Finish();
    end;

    // The keys of table "LT FKY PK First Long Key Row" as BC lists them.
    [Test]
    procedure KeyList_PrimaryFirstAndLongKey()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT FKY PK First Long Key Row");
        ObserveKeys(Observer, RR, 'pkfirstlong');
        Observer.Finish();
    end;

    // The keys of table "LT FKY Non Clustered Row" as BC lists them.
    [Test]
    procedure KeyList_NonClusteredSecond()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT FKY Non Clustered Row");
        ObserveKeys(Observer, RR, 'nonclustsecond');
        Observer.Finish();
    end;

    // The keys of table "LT FKY PK Sum Row" as BC lists them.
    [Test]
    procedure KeyList_PrimarySumDecimal()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT FKY PK Sum Row");
        ObserveKeys(Observer, RR, 'pksum');
        Observer.Finish();
    end;

    // The keys of table "LT FKY PK No Sift Row" as BC lists them.
    [Test]
    procedure KeyList_PrimaryNoSiftIndex()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT FKY PK No Sift Row");
        ObserveKeys(Observer, RR, 'pknosift');
        Observer.Finish();
    end;

    // The keys of table "LT FKY PK Alone Row" as BC lists them.
    [Test]
    procedure KeyList_PrimaryAlone()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT FKY PK Alone Row");
        ObserveKeys(Observer, RR, 'alone');
        Observer.Finish();
    end;

    // The keys of table "LT FKY State Row" as BC lists them.
    [Test]
    procedure KeyList_State()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT FKY State Row");
        ObserveKeys(Observer, RR, 'state');
        Observer.Finish();
    end;

    // First in a primary key of three fields (RR.Field(1)); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PrimaryFirstOfThree_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKY PK3 First Row");
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pk3first_v0_tryfn_value', Ok);
        Observer.Observe('pk3first_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pk3first_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // First in a primary key of three fields (RR.Field(1)); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryFirstOfThree_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY PK3 First Row");
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('pk3first_v0_aserr_assign');
        Observer.Observe('pk3first_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pk3first_v0_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // First in a primary key of three fields (RR.Field(1)); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryFirstOfThree_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY PK3 First Row");
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('pk3first_v0_aserr_value');
        Observer.Observe('pk3first_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pk3first_v0_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // First in a primary key of three fields (RR.Field(1)); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PrimaryFirstOfThree_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FKY PK3 First Row");
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pk3first_v31_tryfn_assign', Ok);
        Observer.Observe('pk3first_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pk3first_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // First in a primary key of three fields (RR.Field(1)); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PrimaryFirstOfThree_31_TryFunction_Value()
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
        RR.Open(Database::"LT FKY PK3 First Row");
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pk3first_v31_tryfn_value', Ok);
        Observer.Observe('pk3first_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pk3first_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // First in a primary key of three fields (RR.Field(1)); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryFirstOfThree_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY PK3 First Row");
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('pk3first_v31_aserr_assign');
        Observer.Observe('pk3first_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pk3first_v31_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // Second in a primary key of three fields (RR.Field(2)); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PrimarySecondOfThree_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKY PK3 Second Row");
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pk3second_v0_tryfn_value', Ok);
        Observer.Observe('pk3second_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pk3second_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // Second in a primary key of three fields (RR.Field(2)); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PrimarySecondOfThree_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY PK3 Second Row");
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('pk3second_v0_aserr_assign');
        Observer.Observe('pk3second_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pk3second_v0_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // Second in a primary key of three fields (RR.Field(2)); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PrimarySecondOfThree_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY PK3 Second Row");
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('pk3second_v0_aserr_value');
        Observer.Observe('pk3second_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pk3second_v0_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // Second in a primary key of three fields (RR.Field(2)); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PrimarySecondOfThree_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FKY PK3 Second Row");
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pk3second_v31_tryfn_assign', Ok);
        Observer.Observe('pk3second_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pk3second_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // Second in a primary key of three fields (RR.Field(2)); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PrimarySecondOfThree_31_TryFunction_Value()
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
        RR.Open(Database::"LT FKY PK3 Second Row");
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pk3second_v31_tryfn_value', Ok);
        Observer.Observe('pk3second_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pk3second_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // Second in a primary key of three fields (RR.Field(2)); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PrimarySecondOfThree_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY PK3 Second Row");
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('pk3second_v31_aserr_assign');
        Observer.Observe('pk3second_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pk3second_v31_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // Third in a primary key of three fields (RR.Field(3)); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PrimaryThirdOfThree_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKY PK3 Third Row");
        FR := RR.Field(3);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pk3third_v0_tryfn_value', Ok);
        Observer.Observe('pk3third_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pk3third_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // Third in a primary key of three fields (RR.Field(3)); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryThirdOfThree_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY PK3 Third Row");
        FR := RR.Field(3);
        asserterror FR.Value := X;
        Observer.ObserveError('pk3third_v0_aserr_assign');
        Observer.Observe('pk3third_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pk3third_v0_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // Third in a primary key of three fields (RR.Field(3)); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryThirdOfThree_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY PK3 Third Row");
        FR := RR.Field(3);
        asserterror FR.Value(X);
        Observer.ObserveError('pk3third_v0_aserr_value');
        Observer.Observe('pk3third_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pk3third_v0_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // Third in a primary key of three fields (RR.Field(3)); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PrimaryThirdOfThree_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FKY PK3 Third Row");
        FR := RR.Field(3);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pk3third_v31_tryfn_assign', Ok);
        Observer.Observe('pk3third_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pk3third_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // Third in a primary key of three fields (RR.Field(3)); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PrimaryThirdOfThree_31_TryFunction_Value()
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
        RR.Open(Database::"LT FKY PK3 Third Row");
        FR := RR.Field(3);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pk3third_v31_tryfn_value', Ok);
        Observer.Observe('pk3third_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pk3third_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // Third in a primary key of three fields (RR.Field(3)); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryThirdOfThree_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY PK3 Third Row");
        FR := RR.Field(3);
        asserterror FR.Value := X;
        Observer.ObserveError('pk3third_v31_aserr_assign');
        Observer.Observe('pk3third_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pk3third_v31_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // Third in a primary key of four fields (RR.Field(3)); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PrimaryThirdOfFour_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKY PK4 Third Row");
        FR := RR.Field(3);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pk4third_v0_tryfn_value', Ok);
        Observer.Observe('pk4third_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pk4third_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // Third in a primary key of four fields (RR.Field(3)); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryThirdOfFour_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY PK4 Third Row");
        FR := RR.Field(3);
        asserterror FR.Value := X;
        Observer.ObserveError('pk4third_v0_aserr_assign');
        Observer.Observe('pk4third_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pk4third_v0_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // Third in a primary key of four fields (RR.Field(3)); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryThirdOfFour_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY PK4 Third Row");
        FR := RR.Field(3);
        asserterror FR.Value(X);
        Observer.ObserveError('pk4third_v0_aserr_value');
        Observer.Observe('pk4third_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pk4third_v0_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // Third in a primary key of four fields (RR.Field(3)); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PrimaryThirdOfFour_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FKY PK4 Third Row");
        FR := RR.Field(3);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pk4third_v31_tryfn_assign', Ok);
        Observer.Observe('pk4third_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pk4third_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // Third in a primary key of four fields (RR.Field(3)); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PrimaryThirdOfFour_31_TryFunction_Value()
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
        RR.Open(Database::"LT FKY PK4 Third Row");
        FR := RR.Field(3);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pk4third_v31_tryfn_value', Ok);
        Observer.Observe('pk4third_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pk4third_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // Third in a primary key of four fields (RR.Field(3)); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryThirdOfFour_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY PK4 Third Row");
        FR := RR.Field(3);
        asserterror FR.Value := X;
        Observer.ObserveError('pk4third_v31_aserr_assign');
        Observer.Observe('pk4third_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pk4third_v31_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // First in the primary key and alone in a secondary key (RR.Field(1)); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PrimaryFirstAndKey_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKY PK First Key Row");
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pkfirstkey_v0_tryfn_value', Ok);
        Observer.Observe('pkfirstkey_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkfirstkey_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // First in the primary key and alone in a secondary key (RR.Field(1)); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryFirstAndKey_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY PK First Key Row");
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('pkfirstkey_v0_aserr_assign');
        Observer.Observe('pkfirstkey_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkfirstkey_v0_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // First in the primary key and alone in a secondary key (RR.Field(1)); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryFirstAndKey_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY PK First Key Row");
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('pkfirstkey_v0_aserr_value');
        Observer.Observe('pkfirstkey_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkfirstkey_v0_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // First in the primary key and alone in a secondary key (RR.Field(1)); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PrimaryFirstAndKey_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FKY PK First Key Row");
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pkfirstkey_v31_tryfn_assign', Ok);
        Observer.Observe('pkfirstkey_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkfirstkey_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // First in the primary key and alone in a secondary key (RR.Field(1)); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PrimaryFirstAndKey_31_TryFunction_Value()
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
        RR.Open(Database::"LT FKY PK First Key Row");
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pkfirstkey_v31_tryfn_value', Ok);
        Observer.Observe('pkfirstkey_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkfirstkey_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // First in the primary key and alone in a secondary key (RR.Field(1)); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryFirstAndKey_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY PK First Key Row");
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('pkfirstkey_v31_aserr_assign');
        Observer.Observe('pkfirstkey_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkfirstkey_v31_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // First in the primary key and second in a secondary key (RR.Field(1)); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PrimaryFirstAndLongKey_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKY PK First Long Key Row");
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pkfirstlong_v0_tryfn_value', Ok);
        Observer.Observe('pkfirstlong_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkfirstlong_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // First in the primary key and second in a secondary key (RR.Field(1)); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryFirstAndLongKey_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY PK First Long Key Row");
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('pkfirstlong_v0_aserr_assign');
        Observer.Observe('pkfirstlong_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkfirstlong_v0_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // First in the primary key and second in a secondary key (RR.Field(1)); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryFirstAndLongKey_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY PK First Long Key Row");
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('pkfirstlong_v0_aserr_value');
        Observer.Observe('pkfirstlong_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkfirstlong_v0_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // First in the primary key and second in a secondary key (RR.Field(1)); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PrimaryFirstAndLongKey_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FKY PK First Long Key Row");
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pkfirstlong_v31_tryfn_assign', Ok);
        Observer.Observe('pkfirstlong_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkfirstlong_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // First in the primary key and second in a secondary key (RR.Field(1)); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PrimaryFirstAndLongKey_31_TryFunction_Value()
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
        RR.Open(Database::"LT FKY PK First Long Key Row");
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pkfirstlong_v31_tryfn_value', Ok);
        Observer.Observe('pkfirstlong_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkfirstlong_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // First in the primary key and second in a secondary key (RR.Field(1)); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryFirstAndLongKey_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY PK First Long Key Row");
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('pkfirstlong_v31_aserr_assign');
        Observer.Observe('pkfirstlong_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkfirstlong_v31_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // Second in a primary key that is not clustered, beside a clustered key of one field (RR.Field(2)); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_NonClusteredSecond_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKY Non Clustered Row");
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nonclustsecond_v0_tryfn_value', Ok);
        Observer.Observe('nonclustsecond_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nonclustsecond_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // Second in a primary key that is not clustered, beside a clustered key of one field (RR.Field(2)); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_NonClusteredSecond_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Non Clustered Row");
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('nonclustsecond_v0_aserr_assign');
        Observer.Observe('nonclustsecond_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nonclustsecond_v0_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // Second in a primary key that is not clustered, beside a clustered key of one field (RR.Field(2)); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_NonClusteredSecond_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Non Clustered Row");
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('nonclustsecond_v0_aserr_value');
        Observer.Observe('nonclustsecond_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nonclustsecond_v0_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // Second in a primary key that is not clustered, beside a clustered key of one field (RR.Field(2)); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_NonClusteredSecond_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FKY Non Clustered Row");
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nonclustsecond_v31_tryfn_assign', Ok);
        Observer.Observe('nonclustsecond_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nonclustsecond_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // Second in a primary key that is not clustered, beside a clustered key of one field (RR.Field(2)); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_NonClusteredSecond_31_TryFunction_Value()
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
        RR.Open(Database::"LT FKY Non Clustered Row");
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nonclustsecond_v31_tryfn_value', Ok);
        Observer.Observe('nonclustsecond_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nonclustsecond_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // Second in a primary key that is not clustered, beside a clustered key of one field (RR.Field(2)); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_NonClusteredSecond_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Non Clustered Row");
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('nonclustsecond_v31_aserr_assign');
        Observer.Observe('nonclustsecond_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nonclustsecond_v31_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // The primary key has SumIndexFields with one Decimal field (RR.Field(1)); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PrimarySumDecimal_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKY PK Sum Row");
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pksum_v0_tryfn_value', Ok);
        Observer.Observe('pksum_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pksum_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // The primary key has SumIndexFields with one Decimal field (RR.Field(1)); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PrimarySumDecimal_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY PK Sum Row");
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('pksum_v0_aserr_assign');
        Observer.Observe('pksum_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pksum_v0_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // The primary key has SumIndexFields with one Decimal field (RR.Field(1)); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PrimarySumDecimal_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY PK Sum Row");
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('pksum_v0_aserr_value');
        Observer.Observe('pksum_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pksum_v0_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // The primary key has SumIndexFields with one Decimal field (RR.Field(1)); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PrimarySumDecimal_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FKY PK Sum Row");
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pksum_v31_tryfn_assign', Ok);
        Observer.Observe('pksum_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pksum_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // The primary key has SumIndexFields with one Decimal field (RR.Field(1)); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PrimarySumDecimal_31_TryFunction_Value()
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
        RR.Open(Database::"LT FKY PK Sum Row");
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pksum_v31_tryfn_value', Ok);
        Observer.Observe('pksum_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pksum_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // The primary key has SumIndexFields with one Decimal field (RR.Field(1)); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PrimarySumDecimal_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY PK Sum Row");
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('pksum_v31_aserr_assign');
        Observer.Observe('pksum_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pksum_v31_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // The primary key has MaintainSiftIndex = false (RR.Field(1)); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PrimaryNoSiftIndex_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKY PK No Sift Row");
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pknosift_v0_tryfn_value', Ok);
        Observer.Observe('pknosift_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pknosift_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // The primary key has MaintainSiftIndex = false (RR.Field(1)); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryNoSiftIndex_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY PK No Sift Row");
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('pknosift_v0_aserr_assign');
        Observer.Observe('pknosift_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pknosift_v0_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // The primary key has MaintainSiftIndex = false (RR.Field(1)); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryNoSiftIndex_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY PK No Sift Row");
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('pknosift_v0_aserr_value');
        Observer.Observe('pknosift_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pknosift_v0_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // The primary key has MaintainSiftIndex = false (RR.Field(1)); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PrimaryNoSiftIndex_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FKY PK No Sift Row");
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pknosift_v31_tryfn_assign', Ok);
        Observer.Observe('pknosift_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pknosift_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // The primary key has MaintainSiftIndex = false (RR.Field(1)); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PrimaryNoSiftIndex_31_TryFunction_Value()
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
        RR.Open(Database::"LT FKY PK No Sift Row");
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pknosift_v31_tryfn_value', Ok);
        Observer.Observe('pknosift_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pknosift_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // The primary key has MaintainSiftIndex = false (RR.Field(1)); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryNoSiftIndex_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY PK No Sift Row");
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('pknosift_v31_aserr_assign');
        Observer.Observe('pknosift_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pknosift_v31_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // The only field of the primary key, FR := RR.KeyIndex(1).FieldIndex(1); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PrimaryAloneKeyIndex_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKY PK Alone Row");
        FR := RR.KeyIndex(1).FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'alonekeyidx_v0_tryfn_value', Ok);
        Observer.Observe('alonekeyidx_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('alonekeyidx_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // The only field of the primary key, FR := RR.KeyIndex(1).FieldIndex(1); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryAloneKeyIndex_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY PK Alone Row");
        FR := RR.KeyIndex(1).FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('alonekeyidx_v0_aserr_assign');
        Observer.Observe('alonekeyidx_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('alonekeyidx_v0_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // The only field of the primary key, FR := RR.KeyIndex(1).FieldIndex(1); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryAloneKeyIndex_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY PK Alone Row");
        FR := RR.KeyIndex(1).FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('alonekeyidx_v0_aserr_value');
        Observer.Observe('alonekeyidx_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('alonekeyidx_v0_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // The only field of the primary key, FR := RR.KeyIndex(1).FieldIndex(1); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PrimaryAloneKeyIndex_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FKY PK Alone Row");
        FR := RR.KeyIndex(1).FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'alonekeyidx_v31_tryfn_assign', Ok);
        Observer.Observe('alonekeyidx_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('alonekeyidx_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // The only field of the primary key, FR := RR.KeyIndex(1).FieldIndex(1); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PrimaryAloneKeyIndex_31_TryFunction_Value()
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
        RR.Open(Database::"LT FKY PK Alone Row");
        FR := RR.KeyIndex(1).FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'alonekeyidx_v31_tryfn_value', Ok);
        Observer.Observe('alonekeyidx_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('alonekeyidx_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // The only field of the primary key, FR := RR.KeyIndex(1).FieldIndex(1); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryAloneKeyIndex_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY PK Alone Row");
        FR := RR.KeyIndex(1).FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('alonekeyidx_v31_aserr_assign');
        Observer.Observe('alonekeyidx_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('alonekeyidx_v31_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // The only field of the primary key, KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PrimaryAloneKeyRef_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKY PK Alone Row");
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'alonekeyref_v0_tryfn_value', Ok);
        Observer.Observe('alonekeyref_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('alonekeyref_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // The only field of the primary key, KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryAloneKeyRef_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY PK Alone Row");
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('alonekeyref_v0_aserr_assign');
        Observer.Observe('alonekeyref_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('alonekeyref_v0_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // The only field of the primary key, KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryAloneKeyRef_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY PK Alone Row");
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('alonekeyref_v0_aserr_value');
        Observer.Observe('alonekeyref_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('alonekeyref_v0_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // The only field of the primary key, KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PrimaryAloneKeyRef_31_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY PK Alone Row");
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'alonekeyref_v31_tryfn_assign', Ok);
        Observer.Observe('alonekeyref_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('alonekeyref_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // The only field of the primary key, KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PrimaryAloneKeyRef_31_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY PK Alone Row");
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'alonekeyref_v31_tryfn_value', Ok);
        Observer.Observe('alonekeyref_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('alonekeyref_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // The only field of the primary key, KR := RR.KeyIndex(1); FR := KR.FieldIndex(1); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryAloneKeyRef_31_AssertError_Assign()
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
        RR.Open(Database::"LT FKY PK Alone Row");
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('alonekeyref_v31_aserr_assign');
        Observer.Observe('alonekeyref_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('alonekeyref_v31_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // Second in a primary key of three fields, FR := RR.KeyIndex(1).FieldIndex(2); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PrimarySecondKeyIndex_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKY PK3 Second Row");
        FR := RR.KeyIndex(1).FieldIndex(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'secondkeyidx_v0_tryfn_value', Ok);
        Observer.Observe('secondkeyidx_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('secondkeyidx_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // Second in a primary key of three fields, FR := RR.KeyIndex(1).FieldIndex(2); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PrimarySecondKeyIndex_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY PK3 Second Row");
        FR := RR.KeyIndex(1).FieldIndex(2);
        asserterror FR.Value := X;
        Observer.ObserveError('secondkeyidx_v0_aserr_assign');
        Observer.Observe('secondkeyidx_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('secondkeyidx_v0_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // Second in a primary key of three fields, FR := RR.KeyIndex(1).FieldIndex(2); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PrimarySecondKeyIndex_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY PK3 Second Row");
        FR := RR.KeyIndex(1).FieldIndex(2);
        asserterror FR.Value(X);
        Observer.ObserveError('secondkeyidx_v0_aserr_value');
        Observer.Observe('secondkeyidx_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('secondkeyidx_v0_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // Second in a primary key of three fields, FR := RR.KeyIndex(1).FieldIndex(2); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PrimarySecondKeyIndex_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FKY PK3 Second Row");
        FR := RR.KeyIndex(1).FieldIndex(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'secondkeyidx_v31_tryfn_assign', Ok);
        Observer.Observe('secondkeyidx_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('secondkeyidx_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // Second in a primary key of three fields, FR := RR.KeyIndex(1).FieldIndex(2); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PrimarySecondKeyIndex_31_TryFunction_Value()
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
        RR.Open(Database::"LT FKY PK3 Second Row");
        FR := RR.KeyIndex(1).FieldIndex(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'secondkeyidx_v31_tryfn_value', Ok);
        Observer.Observe('secondkeyidx_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('secondkeyidx_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // Second in a primary key of three fields, FR := RR.KeyIndex(1).FieldIndex(2); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PrimarySecondKeyIndex_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY PK3 Second Row");
        FR := RR.KeyIndex(1).FieldIndex(2);
        asserterror FR.Value := X;
        Observer.ObserveError('secondkeyidx_v31_aserr_assign');
        Observer.Observe('secondkeyidx_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('secondkeyidx_v31_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // Second in a primary key of three fields, KR := RR.KeyIndex(1); FR := KR.FieldIndex(2); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PrimarySecondKeyRef_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKY PK3 Second Row");
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'secondkeyref_v0_tryfn_value', Ok);
        Observer.Observe('secondkeyref_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('secondkeyref_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // Second in a primary key of three fields, KR := RR.KeyIndex(1); FR := KR.FieldIndex(2); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PrimarySecondKeyRef_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY PK3 Second Row");
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(2);
        asserterror FR.Value := X;
        Observer.ObserveError('secondkeyref_v0_aserr_assign');
        Observer.Observe('secondkeyref_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('secondkeyref_v0_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // Second in a primary key of three fields, KR := RR.KeyIndex(1); FR := KR.FieldIndex(2); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PrimarySecondKeyRef_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY PK3 Second Row");
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(2);
        asserterror FR.Value(X);
        Observer.ObserveError('secondkeyref_v0_aserr_value');
        Observer.Observe('secondkeyref_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('secondkeyref_v0_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // Second in a primary key of three fields, KR := RR.KeyIndex(1); FR := KR.FieldIndex(2); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PrimarySecondKeyRef_31_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY PK3 Second Row");
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'secondkeyref_v31_tryfn_assign', Ok);
        Observer.Observe('secondkeyref_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('secondkeyref_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // Second in a primary key of three fields, KR := RR.KeyIndex(1); FR := KR.FieldIndex(2); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PrimarySecondKeyRef_31_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        KR: KeyRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY PK3 Second Row");
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'secondkeyref_v31_tryfn_value', Ok);
        Observer.Observe('secondkeyref_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('secondkeyref_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // Second in a primary key of three fields, KR := RR.KeyIndex(1); FR := KR.FieldIndex(2); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PrimarySecondKeyRef_31_AssertError_Assign()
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
        RR.Open(Database::"LT FKY PK3 Second Row");
        KR := RR.KeyIndex(1);
        FR := KR.FieldIndex(2);
        asserterror FR.Value := X;
        Observer.ObserveError('secondkeyref_v31_aserr_assign');
        Observer.Observe('secondkeyref_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('secondkeyref_v31_aserr_assign_count', Format(RR.Count()));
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
        InsertStateRows();
        RR.Open(Database::"LT FKY State Row");
        RR.CurrentKeyIndex(2);
        RR.Field(1).SetRange(2);
        RR.FindFirst();
        ObserveState(Observer, RR, 'sfindfirst');
        Observer.Finish();
    end;

    // S current, the key on D2; a filter on Id and RR.FindFirst(); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Key_FindFirst_0_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStateRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY State Row");
        RR.CurrentKeyIndex(2);
        RR.Field(1).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'sfindfirst_v0_tryfn_value', Ok);
        Observer.Observe('sfindfirst_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('sfindfirst_v0_tryfn_value_id', Format(RR.Field(1).Value, 0, 9));
        Observer.Observe('sfindfirst_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // S current, the key on D2; a filter on Id and RR.FindFirst(); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Key_FindFirst_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStateRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY State Row");
        RR.CurrentKeyIndex(2);
        RR.Field(1).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('sfindfirst_v0_aserr_assign');
        Observer.Observe('sfindfirst_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('sfindfirst_v0_aserr_assign_id', Format(RR.Field(1).Value, 0, 9));
        Observer.Observe('sfindfirst_v0_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // S current, the key on D2; a filter on Id and RR.FindFirst(); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Key_FindFirst_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStateRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY State Row");
        RR.CurrentKeyIndex(2);
        RR.Field(1).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('sfindfirst_v0_aserr_value');
        Observer.Observe('sfindfirst_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('sfindfirst_v0_aserr_value_id', Format(RR.Field(1).Value, 0, 9));
        Observer.Observe('sfindfirst_v0_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // S current, the key on D2; a filter on Id and RR.FindFirst(); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Key_FindFirst_31_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStateRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY State Row");
        RR.CurrentKeyIndex(2);
        RR.Field(1).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'sfindfirst_v31_tryfn_assign', Ok);
        Observer.Observe('sfindfirst_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('sfindfirst_v31_tryfn_assign_id', Format(RR.Field(1).Value, 0, 9));
        Observer.Observe('sfindfirst_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // S current, the key on D2; a filter on Id and RR.FindFirst(); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Key_FindFirst_31_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStateRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY State Row");
        RR.CurrentKeyIndex(2);
        RR.Field(1).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'sfindfirst_v31_tryfn_value', Ok);
        Observer.Observe('sfindfirst_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('sfindfirst_v31_tryfn_value_id', Format(RR.Field(1).Value, 0, 9));
        Observer.Observe('sfindfirst_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // S current, the key on D2; a filter on Id and RR.FindFirst(); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Key_FindFirst_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStateRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY State Row");
        RR.CurrentKeyIndex(2);
        RR.Field(1).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('sfindfirst_v31_aserr_assign');
        Observer.Observe('sfindfirst_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('sfindfirst_v31_aserr_assign_id', Format(RR.Field(1).Value, 0, 9));
        Observer.Observe('sfindfirst_v31_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // State: S current, the key on D2; Row.Get and RR.GetTable(Row). Reads it, no write.
    [Test]
    procedure State_Key_Get()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY State Row";
        RR: RecordRef;
    begin
        Initialize();
        InsertStateRows();
        Row.SetCurrentKey(D2);
        Row.Get(2, 20260216D);
        RR.GetTable(Row);
        ObserveState(Observer, RR, 'sget');
        Observer.Finish();
    end;

    // S current, the key on D2; Row.Get and RR.GetTable(Row); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Key_Get_0_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY State Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStateRows();
        X := 0;
        ClearLastError();
        Row.SetCurrentKey(D2);
        Row.Get(2, 20260216D);
        RR.GetTable(Row);
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'sget_v0_tryfn_value', Ok);
        Observer.Observe('sget_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('sget_v0_tryfn_value_id', Format(RR.Field(1).Value, 0, 9));
        Observer.Observe('sget_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // S current, the key on D2; Row.Get and RR.GetTable(Row); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Key_Get_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY State Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStateRows();
        X := 0;
        ClearLastError();
        Row.SetCurrentKey(D2);
        Row.Get(2, 20260216D);
        RR.GetTable(Row);
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('sget_v0_aserr_assign');
        Observer.Observe('sget_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('sget_v0_aserr_assign_id', Format(RR.Field(1).Value, 0, 9));
        Observer.Observe('sget_v0_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // S current, the key on D2; Row.Get and RR.GetTable(Row); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Key_Get_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY State Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStateRows();
        X := 0;
        ClearLastError();
        Row.SetCurrentKey(D2);
        Row.Get(2, 20260216D);
        RR.GetTable(Row);
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('sget_v0_aserr_value');
        Observer.Observe('sget_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('sget_v0_aserr_value_id', Format(RR.Field(1).Value, 0, 9));
        Observer.Observe('sget_v0_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // S current, the key on D2; Row.Get and RR.GetTable(Row); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Key_Get_31_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY State Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStateRows();
        X := 31;
        ClearLastError();
        Row.SetCurrentKey(D2);
        Row.Get(2, 20260216D);
        RR.GetTable(Row);
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'sget_v31_tryfn_assign', Ok);
        Observer.Observe('sget_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('sget_v31_tryfn_assign_id', Format(RR.Field(1).Value, 0, 9));
        Observer.Observe('sget_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // S current, the key on D2; Row.Get and RR.GetTable(Row); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Key_Get_31_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY State Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStateRows();
        X := 31;
        ClearLastError();
        Row.SetCurrentKey(D2);
        Row.Get(2, 20260216D);
        RR.GetTable(Row);
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'sget_v31_tryfn_value', Ok);
        Observer.Observe('sget_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('sget_v31_tryfn_value_id', Format(RR.Field(1).Value, 0, 9));
        Observer.Observe('sget_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // S current, the key on D2; Row.Get and RR.GetTable(Row); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Key_Get_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY State Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStateRows();
        X := 31;
        ClearLastError();
        Row.SetCurrentKey(D2);
        Row.Get(2, 20260216D);
        RR.GetTable(Row);
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('sget_v31_aserr_assign');
        Observer.Observe('sget_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('sget_v31_aserr_assign_id', Format(RR.Field(1).Value, 0, 9));
        Observer.Observe('sget_v31_aserr_assign_count', Format(RR.Count()));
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
        InsertStateRows();
        RR.Open(Database::"LT FKY State Row");
        RR.CurrentKeyIndex(2);
        RR.FindSet();
        RR.Next();
        ObserveState(Observer, RR, 'sfindnext');
        Observer.Finish();
    end;

    // S current, the key on D2; RR.FindSet() and one RR.Next(); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Key_FindSetNext_0_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStateRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY State Row");
        RR.CurrentKeyIndex(2);
        RR.FindSet();
        RR.Next();
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'sfindnext_v0_tryfn_value', Ok);
        Observer.Observe('sfindnext_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('sfindnext_v0_tryfn_value_id', Format(RR.Field(1).Value, 0, 9));
        Observer.Observe('sfindnext_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // S current, the key on D2; RR.FindSet() and one RR.Next(); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Key_FindSetNext_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStateRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY State Row");
        RR.CurrentKeyIndex(2);
        RR.FindSet();
        RR.Next();
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('sfindnext_v0_aserr_assign');
        Observer.Observe('sfindnext_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('sfindnext_v0_aserr_assign_id', Format(RR.Field(1).Value, 0, 9));
        Observer.Observe('sfindnext_v0_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // S current, the key on D2; RR.FindSet() and one RR.Next(); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Key_FindSetNext_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStateRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY State Row");
        RR.CurrentKeyIndex(2);
        RR.FindSet();
        RR.Next();
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('sfindnext_v0_aserr_value');
        Observer.Observe('sfindnext_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('sfindnext_v0_aserr_value_id', Format(RR.Field(1).Value, 0, 9));
        Observer.Observe('sfindnext_v0_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // S current, the key on D2; RR.FindSet() and one RR.Next(); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Key_FindSetNext_31_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStateRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY State Row");
        RR.CurrentKeyIndex(2);
        RR.FindSet();
        RR.Next();
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'sfindnext_v31_tryfn_assign', Ok);
        Observer.Observe('sfindnext_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('sfindnext_v31_tryfn_assign_id', Format(RR.Field(1).Value, 0, 9));
        Observer.Observe('sfindnext_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // S current, the key on D2; RR.FindSet() and one RR.Next(); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Key_FindSetNext_31_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStateRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY State Row");
        RR.CurrentKeyIndex(2);
        RR.FindSet();
        RR.Next();
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'sfindnext_v31_tryfn_value', Ok);
        Observer.Observe('sfindnext_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('sfindnext_v31_tryfn_value_id', Format(RR.Field(1).Value, 0, 9));
        Observer.Observe('sfindnext_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // S current, the key on D2; RR.FindSet() and one RR.Next(); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Key_FindSetNext_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStateRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY State Row");
        RR.CurrentKeyIndex(2);
        RR.FindSet();
        RR.Next();
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('sfindnext_v31_aserr_assign');
        Observer.Observe('sfindnext_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('sfindnext_v31_aserr_assign_id', Format(RR.Field(1).Value, 0, 9));
        Observer.Observe('sfindnext_v31_aserr_assign_count', Format(RR.Count()));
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
        InsertStateRows();
        RR.Open(Database::"LT FKY State Row");
        RR.CurrentKeyIndex(2);
        RR.Init();
        RR.Field(1).Value := 9;
        ObserveState(Observer, RR, 'snew');
        Observer.Finish();
    end;

    // S current, the key on D2; a new record that is not stored (Id 9); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Key_NewRecord_0_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStateRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY State Row");
        RR.CurrentKeyIndex(2);
        RR.Init();
        RR.Field(1).Value := 9;
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'snew_v0_tryfn_value', Ok);
        Observer.Observe('snew_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('snew_v0_tryfn_value_id', Format(RR.Field(1).Value, 0, 9));
        Observer.Observe('snew_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // S current, the key on D2; a new record that is not stored (Id 9); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Key_NewRecord_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStateRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY State Row");
        RR.CurrentKeyIndex(2);
        RR.Init();
        RR.Field(1).Value := 9;
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('snew_v0_aserr_assign');
        Observer.Observe('snew_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('snew_v0_aserr_assign_id', Format(RR.Field(1).Value, 0, 9));
        Observer.Observe('snew_v0_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // S current, the key on D2; a new record that is not stored (Id 9); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Key_NewRecord_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStateRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY State Row");
        RR.CurrentKeyIndex(2);
        RR.Init();
        RR.Field(1).Value := 9;
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('snew_v0_aserr_value');
        Observer.Observe('snew_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('snew_v0_aserr_value_id', Format(RR.Field(1).Value, 0, 9));
        Observer.Observe('snew_v0_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // S current, the key on D2; a new record that is not stored (Id 9); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Key_NewRecord_31_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStateRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY State Row");
        RR.CurrentKeyIndex(2);
        RR.Init();
        RR.Field(1).Value := 9;
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'snew_v31_tryfn_assign', Ok);
        Observer.Observe('snew_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('snew_v31_tryfn_assign_id', Format(RR.Field(1).Value, 0, 9));
        Observer.Observe('snew_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // S current, the key on D2; a new record that is not stored (Id 9); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Key_NewRecord_31_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStateRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY State Row");
        RR.CurrentKeyIndex(2);
        RR.Init();
        RR.Field(1).Value := 9;
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'snew_v31_tryfn_value', Ok);
        Observer.Observe('snew_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('snew_v31_tryfn_value_id', Format(RR.Field(1).Value, 0, 9));
        Observer.Observe('snew_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // S current, the key on D2; a new record that is not stored (Id 9); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Key_NewRecord_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStateRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY State Row");
        RR.CurrentKeyIndex(2);
        RR.Init();
        RR.Field(1).Value := 9;
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('snew_v31_aserr_assign');
        Observer.Observe('snew_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('snew_v31_aserr_assign_id', Format(RR.Field(1).Value, 0, 9));
        Observer.Observe('snew_v31_aserr_assign_count', Format(RR.Count()));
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
        InsertStateRows();
        RR.Open(Database::"LT FKY State Row");
        RR.CurrentKeyIndex(3);
        RR.Field(1).SetRange(2);
        RR.FindFirst();
        ObserveState(Observer, RR, 'tfindfirst');
        Observer.Finish();
    end;

    // T current, the key on N; a filter on Id and RR.FindFirst(); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Other_FindFirst_0_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStateRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY State Row");
        RR.CurrentKeyIndex(3);
        RR.Field(1).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'tfindfirst_v0_tryfn_value', Ok);
        Observer.Observe('tfindfirst_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('tfindfirst_v0_tryfn_value_id', Format(RR.Field(1).Value, 0, 9));
        Observer.Observe('tfindfirst_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // T current, the key on N; a filter on Id and RR.FindFirst(); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Other_FindFirst_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStateRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY State Row");
        RR.CurrentKeyIndex(3);
        RR.Field(1).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('tfindfirst_v0_aserr_assign');
        Observer.Observe('tfindfirst_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('tfindfirst_v0_aserr_assign_id', Format(RR.Field(1).Value, 0, 9));
        Observer.Observe('tfindfirst_v0_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // T current, the key on N; a filter on Id and RR.FindFirst(); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Other_FindFirst_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStateRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY State Row");
        RR.CurrentKeyIndex(3);
        RR.Field(1).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('tfindfirst_v0_aserr_value');
        Observer.Observe('tfindfirst_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('tfindfirst_v0_aserr_value_id', Format(RR.Field(1).Value, 0, 9));
        Observer.Observe('tfindfirst_v0_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // T current, the key on N; a filter on Id and RR.FindFirst(); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Other_FindFirst_31_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStateRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY State Row");
        RR.CurrentKeyIndex(3);
        RR.Field(1).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'tfindfirst_v31_tryfn_assign', Ok);
        Observer.Observe('tfindfirst_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('tfindfirst_v31_tryfn_assign_id', Format(RR.Field(1).Value, 0, 9));
        Observer.Observe('tfindfirst_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // T current, the key on N; a filter on Id and RR.FindFirst(); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Other_FindFirst_31_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStateRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY State Row");
        RR.CurrentKeyIndex(3);
        RR.Field(1).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'tfindfirst_v31_tryfn_value', Ok);
        Observer.Observe('tfindfirst_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('tfindfirst_v31_tryfn_value_id', Format(RR.Field(1).Value, 0, 9));
        Observer.Observe('tfindfirst_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // T current, the key on N; a filter on Id and RR.FindFirst(); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Other_FindFirst_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStateRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY State Row");
        RR.CurrentKeyIndex(3);
        RR.Field(1).SetRange(2);
        RR.FindFirst();
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('tfindfirst_v31_aserr_assign');
        Observer.Observe('tfindfirst_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('tfindfirst_v31_aserr_assign_id', Format(RR.Field(1).Value, 0, 9));
        Observer.Observe('tfindfirst_v31_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // State: T current, the key on N; Row.Get and RR.GetTable(Row). Reads it, no write.
    [Test]
    procedure State_Other_Get()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY State Row";
        RR: RecordRef;
    begin
        Initialize();
        InsertStateRows();
        Row.SetCurrentKey(N);
        Row.Get(2, 20260216D);
        RR.GetTable(Row);
        ObserveState(Observer, RR, 'tget');
        Observer.Finish();
    end;

    // T current, the key on N; Row.Get and RR.GetTable(Row); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Other_Get_0_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY State Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStateRows();
        X := 0;
        ClearLastError();
        Row.SetCurrentKey(N);
        Row.Get(2, 20260216D);
        RR.GetTable(Row);
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'tget_v0_tryfn_value', Ok);
        Observer.Observe('tget_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('tget_v0_tryfn_value_id', Format(RR.Field(1).Value, 0, 9));
        Observer.Observe('tget_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // T current, the key on N; Row.Get and RR.GetTable(Row); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Other_Get_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY State Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStateRows();
        X := 0;
        ClearLastError();
        Row.SetCurrentKey(N);
        Row.Get(2, 20260216D);
        RR.GetTable(Row);
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('tget_v0_aserr_assign');
        Observer.Observe('tget_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('tget_v0_aserr_assign_id', Format(RR.Field(1).Value, 0, 9));
        Observer.Observe('tget_v0_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // T current, the key on N; Row.Get and RR.GetTable(Row); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Other_Get_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY State Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStateRows();
        X := 0;
        ClearLastError();
        Row.SetCurrentKey(N);
        Row.Get(2, 20260216D);
        RR.GetTable(Row);
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('tget_v0_aserr_value');
        Observer.Observe('tget_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('tget_v0_aserr_value_id', Format(RR.Field(1).Value, 0, 9));
        Observer.Observe('tget_v0_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // T current, the key on N; Row.Get and RR.GetTable(Row); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Other_Get_31_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY State Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStateRows();
        X := 31;
        ClearLastError();
        Row.SetCurrentKey(N);
        Row.Get(2, 20260216D);
        RR.GetTable(Row);
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'tget_v31_tryfn_assign', Ok);
        Observer.Observe('tget_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('tget_v31_tryfn_assign_id', Format(RR.Field(1).Value, 0, 9));
        Observer.Observe('tget_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // T current, the key on N; Row.Get and RR.GetTable(Row); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Other_Get_31_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY State Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStateRows();
        X := 31;
        ClearLastError();
        Row.SetCurrentKey(N);
        Row.Get(2, 20260216D);
        RR.GetTable(Row);
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'tget_v31_tryfn_value', Ok);
        Observer.Observe('tget_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('tget_v31_tryfn_value_id', Format(RR.Field(1).Value, 0, 9));
        Observer.Observe('tget_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // T current, the key on N; Row.Get and RR.GetTable(Row); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Other_Get_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FKY State Row";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStateRows();
        X := 31;
        ClearLastError();
        Row.SetCurrentKey(N);
        Row.Get(2, 20260216D);
        RR.GetTable(Row);
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('tget_v31_aserr_assign');
        Observer.Observe('tget_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('tget_v31_aserr_assign_id', Format(RR.Field(1).Value, 0, 9));
        Observer.Observe('tget_v31_aserr_assign_count', Format(RR.Count()));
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
        InsertStateRows();
        RR.Open(Database::"LT FKY State Row");
        RR.CurrentKeyIndex(3);
        RR.FindSet();
        RR.Next();
        ObserveState(Observer, RR, 'tfindnext');
        Observer.Finish();
    end;

    // T current, the key on N; RR.FindSet() and one RR.Next(); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Other_FindSetNext_0_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStateRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY State Row");
        RR.CurrentKeyIndex(3);
        RR.FindSet();
        RR.Next();
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'tfindnext_v0_tryfn_value', Ok);
        Observer.Observe('tfindnext_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('tfindnext_v0_tryfn_value_id', Format(RR.Field(1).Value, 0, 9));
        Observer.Observe('tfindnext_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // T current, the key on N; RR.FindSet() and one RR.Next(); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Other_FindSetNext_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStateRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY State Row");
        RR.CurrentKeyIndex(3);
        RR.FindSet();
        RR.Next();
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('tfindnext_v0_aserr_assign');
        Observer.Observe('tfindnext_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('tfindnext_v0_aserr_assign_id', Format(RR.Field(1).Value, 0, 9));
        Observer.Observe('tfindnext_v0_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // T current, the key on N; RR.FindSet() and one RR.Next(); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Other_FindSetNext_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStateRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY State Row");
        RR.CurrentKeyIndex(3);
        RR.FindSet();
        RR.Next();
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('tfindnext_v0_aserr_value');
        Observer.Observe('tfindnext_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('tfindnext_v0_aserr_value_id', Format(RR.Field(1).Value, 0, 9));
        Observer.Observe('tfindnext_v0_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // T current, the key on N; RR.FindSet() and one RR.Next(); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Other_FindSetNext_31_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStateRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY State Row");
        RR.CurrentKeyIndex(3);
        RR.FindSet();
        RR.Next();
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'tfindnext_v31_tryfn_assign', Ok);
        Observer.Observe('tfindnext_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('tfindnext_v31_tryfn_assign_id', Format(RR.Field(1).Value, 0, 9));
        Observer.Observe('tfindnext_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // T current, the key on N; RR.FindSet() and one RR.Next(); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Other_FindSetNext_31_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStateRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY State Row");
        RR.CurrentKeyIndex(3);
        RR.FindSet();
        RR.Next();
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'tfindnext_v31_tryfn_value', Ok);
        Observer.Observe('tfindnext_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('tfindnext_v31_tryfn_value_id', Format(RR.Field(1).Value, 0, 9));
        Observer.Observe('tfindnext_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // T current, the key on N; RR.FindSet() and one RR.Next(); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Other_FindSetNext_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStateRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY State Row");
        RR.CurrentKeyIndex(3);
        RR.FindSet();
        RR.Next();
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('tfindnext_v31_aserr_assign');
        Observer.Observe('tfindnext_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('tfindnext_v31_aserr_assign_id', Format(RR.Field(1).Value, 0, 9));
        Observer.Observe('tfindnext_v31_aserr_assign_count', Format(RR.Count()));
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
        InsertStateRows();
        RR.Open(Database::"LT FKY State Row");
        RR.CurrentKeyIndex(3);
        RR.Init();
        RR.Field(1).Value := 9;
        ObserveState(Observer, RR, 'tnew');
        Observer.Finish();
    end;

    // T current, the key on N; a new record that is not stored (Id 9); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Other_NewRecord_0_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStateRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY State Row");
        RR.CurrentKeyIndex(3);
        RR.Init();
        RR.Field(1).Value := 9;
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'tnew_v0_tryfn_value', Ok);
        Observer.Observe('tnew_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('tnew_v0_tryfn_value_id', Format(RR.Field(1).Value, 0, 9));
        Observer.Observe('tnew_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // T current, the key on N; a new record that is not stored (Id 9); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Other_NewRecord_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStateRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY State Row");
        RR.CurrentKeyIndex(3);
        RR.Init();
        RR.Field(1).Value := 9;
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('tnew_v0_aserr_assign');
        Observer.Observe('tnew_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('tnew_v0_aserr_assign_id', Format(RR.Field(1).Value, 0, 9));
        Observer.Observe('tnew_v0_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // T current, the key on N; a new record that is not stored (Id 9); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Other_NewRecord_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStateRows();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY State Row");
        RR.CurrentKeyIndex(3);
        RR.Init();
        RR.Field(1).Value := 9;
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('tnew_v0_aserr_value');
        Observer.Observe('tnew_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('tnew_v0_aserr_value_id', Format(RR.Field(1).Value, 0, 9));
        Observer.Observe('tnew_v0_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // T current, the key on N; a new record that is not stored (Id 9); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Other_NewRecord_31_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStateRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY State Row");
        RR.CurrentKeyIndex(3);
        RR.Init();
        RR.Field(1).Value := 9;
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'tnew_v31_tryfn_assign', Ok);
        Observer.Observe('tnew_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('tnew_v31_tryfn_assign_id', Format(RR.Field(1).Value, 0, 9));
        Observer.Observe('tnew_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // T current, the key on N; a new record that is not stored (Id 9); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Other_NewRecord_31_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
        Ok: Boolean;
    begin
        Initialize();
        InsertStateRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY State Row");
        RR.CurrentKeyIndex(3);
        RR.Init();
        RR.Field(1).Value := 9;
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'tnew_v31_tryfn_value', Ok);
        Observer.Observe('tnew_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('tnew_v31_tryfn_value_id', Format(RR.Field(1).Value, 0, 9));
        Observer.Observe('tnew_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // T current, the key on N; a new record that is not stored (Id 9); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Other_NewRecord_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        InsertStateRows();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY State Row");
        RR.CurrentKeyIndex(3);
        RR.Init();
        RR.Field(1).Value := 9;
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('tnew_v31_aserr_assign');
        Observer.Observe('tnew_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('tnew_v31_aserr_assign_id', Format(RR.Field(1).Value, 0, 9));
        Observer.Observe('tnew_v31_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;
}
