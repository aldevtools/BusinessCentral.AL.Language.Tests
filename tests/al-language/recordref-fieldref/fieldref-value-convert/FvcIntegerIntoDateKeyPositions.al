// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-value-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own table 73612 "LT FKP Row" and its table extension 73612 "LT FKP Row Ext"; test codeunit 73612
// local object: the keys of the table and of its extension are what the tests measure.
// Probe (AL Runner issue 9264, AL Runner pull request 10784): a typed Integer of 0, 1 or 31 written through RR.Field(n) into a Date
//   field by its position in the secondary keys. Corpus pull request 2219 (codeunit 73509) measured a Date field that is the only
//   field of a plain secondary key, and codeunits 73485, 73493 and 73494 a Date field in no key. FvcIntegerIntoPrimaryKeyDate.al
//   (codeunit 73613) measures the primary key, FvcIntegerIntoKeyDateStates.al (codeunit 73614) other record states and the control.
//   Observe round: every test ends with Observer.Finish(), so the CI run reports the readings (OBSERVE messages); the assertions
//   follow.
//   Each cell is a Date field of its own in table 73612, on a fresh RR.Open of the empty, non-temporary table:
//     FirstOfTwo (first2)     field 3, first in the key FirstOfTwo (FirstD, N) and in no other key
//     SecondOfTwo (second2)   field 4, second in the key SecondOfTwo (N, SecondD) and in no other key
//     TwoKeys (twokeys)       field 5, alone in the key BothAlone and first in the key BothOfTwo (BothD, N)
//     DisabledKey (off)       field 6, alone in the key Off, Enabled = false
//     SumIndexKey (sums)      field 7, alone in the key Sums, SumIndexFields = Amount (field 8, Decimal)
//     ExtensionKey (extkey)   field 9, a field of the table itself, alone in the key ExtKey that the table extension declares. The
//                             extension is in the same app and file as its table, as in Y82Objects.al
//   Cells Write_<Cell>_<n>_<Frame>_<Form>, n the value 0, 1 or 31 of the typed Integer X; Frame is TryFunction (Ok :=
//   TryAssign(FR, X) or TryValue(FR, X), FR by var, X a by-value Integer; reading <cell>_try) or AssertError (a lone asserterror
//   in the test method); Form is Assign (FR.Value := X) or Value (FR.Value(X)). The reading keys start with
//   <cell>_v<n>_<frame>_<form> (frame tryfn or aserr; form assign or value): |text and |code (ObserveError; 'none' for both when
//   the TryFunction returned true) and _after (Format(FR.Value, 0, 9) after the write).
//   Each write test: Initialize() (DeleteAll), X set, ClearLastError, RR.Open, FR := RR.Field(n), then the write; nothing else runs
//   between RR.Open and the write.
//   KeyList reads how BC lists the keys: keycount (RR.KeyCount()) and key<i> (the field names of RR.KeyIndex(i) and its Active()).
//   Not measured: the field reached through KeyIndex, FieldIndex or a KeyRef; keys of three or more fields; a Date field that is in a
//   secondary key and in the primary key; a key with other properties (Unique, IncludedFields, MaintainSqlIndex,
//   MaintainSiftIndex, SqlIndex, ObsoleteState); a key or field a table extension of another app declares; a field the extension
//   itself adds; a record state other than a fresh RR.Open in these positions; a temporary table;
//   values other than 0, 1 and 31; an Integer in a Variant, BigInteger, Decimal; FR.Validate; Time and DateTime fields in a key.
// BC versions: 27, 28, 29 by CI
table 73612 "LT FKP Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; N; Integer) { }
        field(3; FirstD; Date) { }
        field(4; SecondD; Date) { }
        field(5; BothD; Date) { }
        field(6; OffD; Date) { }
        field(7; SumsD; Date) { }
        field(8; Amount; Decimal) { }
        field(9; ExtD; Date) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(FirstOfTwo; FirstD, N) { }
        key(SecondOfTwo; N, SecondD) { }
        key(BothAlone; BothD) { }
        key(BothOfTwo; BothD, N) { }
        key(Off; OffD) { Enabled = false; }
        key(Sums; SumsD) { SumIndexFields = Amount; }
    }
}

tableextension 73612 "LT FKP Row Ext" extends "LT FKP Row"
{
    keys
    {
        key(ExtKey; ExtD) { }
    }
}

codeunit 73612 "LT FKP Secondary Key Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // Every test's first line: the table starts empty.
    local procedure Initialize()
    var
        Row: Record "LT FKP Row";
    begin
        Row.DeleteAll();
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

    // The keys of the table as BC lists them, so the positions below can be checked.
    [Test]
    procedure KeyList()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT FKP Row");
        ObserveKeys(Observer, RR);
        Observer.Finish();
    end;

    // First in a key of two fields (RR.Field(3)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_FirstOfTwo_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(3);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'first2_v0_tryfn_assign', Ok);
        Observer.Observe('first2_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // First in a key of two fields (RR.Field(3)); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_FirstOfTwo_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(3);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'first2_v0_tryfn_value', Ok);
        Observer.Observe('first2_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // First in a key of two fields (RR.Field(3)); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_FirstOfTwo_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(3);
        asserterror FR.Value := X;
        Observer.ObserveError('first2_v0_aserr_assign');
        Observer.Observe('first2_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // First in a key of two fields (RR.Field(3)); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_FirstOfTwo_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(3);
        asserterror FR.Value(X);
        Observer.ObserveError('first2_v0_aserr_value');
        Observer.Observe('first2_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // First in a key of two fields (RR.Field(3)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_FirstOfTwo_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(3);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'first2_v1_tryfn_assign', Ok);
        Observer.Observe('first2_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // First in a key of two fields (RR.Field(3)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_FirstOfTwo_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(3);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'first2_v1_tryfn_value', Ok);
        Observer.Observe('first2_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // First in a key of two fields (RR.Field(3)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_FirstOfTwo_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(3);
        asserterror FR.Value := X;
        Observer.ObserveError('first2_v1_aserr_assign');
        Observer.Observe('first2_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // First in a key of two fields (RR.Field(3)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_FirstOfTwo_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(3);
        asserterror FR.Value(X);
        Observer.ObserveError('first2_v1_aserr_value');
        Observer.Observe('first2_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // First in a key of two fields (RR.Field(3)); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_FirstOfTwo_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(3);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'first2_v31_tryfn_assign', Ok);
        Observer.Observe('first2_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // First in a key of two fields (RR.Field(3)); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_FirstOfTwo_31_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(3);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'first2_v31_tryfn_value', Ok);
        Observer.Observe('first2_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // First in a key of two fields (RR.Field(3)); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_FirstOfTwo_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(3);
        asserterror FR.Value := X;
        Observer.ObserveError('first2_v31_aserr_assign');
        Observer.Observe('first2_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // First in a key of two fields (RR.Field(3)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_FirstOfTwo_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(3);
        asserterror FR.Value(X);
        Observer.ObserveError('first2_v31_aserr_value');
        Observer.Observe('first2_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Second in a key of two fields (RR.Field(4)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_SecondOfTwo_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(4);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'second2_v0_tryfn_assign', Ok);
        Observer.Observe('second2_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Second in a key of two fields (RR.Field(4)); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_SecondOfTwo_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(4);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'second2_v0_tryfn_value', Ok);
        Observer.Observe('second2_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Second in a key of two fields (RR.Field(4)); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_SecondOfTwo_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(4);
        asserterror FR.Value := X;
        Observer.ObserveError('second2_v0_aserr_assign');
        Observer.Observe('second2_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Second in a key of two fields (RR.Field(4)); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_SecondOfTwo_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(4);
        asserterror FR.Value(X);
        Observer.ObserveError('second2_v0_aserr_value');
        Observer.Observe('second2_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Second in a key of two fields (RR.Field(4)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_SecondOfTwo_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(4);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'second2_v1_tryfn_assign', Ok);
        Observer.Observe('second2_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Second in a key of two fields (RR.Field(4)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_SecondOfTwo_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(4);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'second2_v1_tryfn_value', Ok);
        Observer.Observe('second2_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Second in a key of two fields (RR.Field(4)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_SecondOfTwo_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(4);
        asserterror FR.Value := X;
        Observer.ObserveError('second2_v1_aserr_assign');
        Observer.Observe('second2_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Second in a key of two fields (RR.Field(4)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_SecondOfTwo_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(4);
        asserterror FR.Value(X);
        Observer.ObserveError('second2_v1_aserr_value');
        Observer.Observe('second2_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Second in a key of two fields (RR.Field(4)); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_SecondOfTwo_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(4);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'second2_v31_tryfn_assign', Ok);
        Observer.Observe('second2_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Second in a key of two fields (RR.Field(4)); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_SecondOfTwo_31_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(4);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'second2_v31_tryfn_value', Ok);
        Observer.Observe('second2_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Second in a key of two fields (RR.Field(4)); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_SecondOfTwo_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(4);
        asserterror FR.Value := X;
        Observer.ObserveError('second2_v31_aserr_assign');
        Observer.Observe('second2_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Second in a key of two fields (RR.Field(4)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_SecondOfTwo_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(4);
        asserterror FR.Value(X);
        Observer.ObserveError('second2_v31_aserr_value');
        Observer.Observe('second2_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Alone in one key and first of two in another (RR.Field(5)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_TwoKeys_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(5);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'twokeys_v0_tryfn_assign', Ok);
        Observer.Observe('twokeys_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Alone in one key and first of two in another (RR.Field(5)); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_TwoKeys_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(5);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'twokeys_v0_tryfn_value', Ok);
        Observer.Observe('twokeys_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Alone in one key and first of two in another (RR.Field(5)); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_TwoKeys_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(5);
        asserterror FR.Value := X;
        Observer.ObserveError('twokeys_v0_aserr_assign');
        Observer.Observe('twokeys_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Alone in one key and first of two in another (RR.Field(5)); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_TwoKeys_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(5);
        asserterror FR.Value(X);
        Observer.ObserveError('twokeys_v0_aserr_value');
        Observer.Observe('twokeys_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Alone in one key and first of two in another (RR.Field(5)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_TwoKeys_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(5);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'twokeys_v1_tryfn_assign', Ok);
        Observer.Observe('twokeys_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Alone in one key and first of two in another (RR.Field(5)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_TwoKeys_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(5);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'twokeys_v1_tryfn_value', Ok);
        Observer.Observe('twokeys_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Alone in one key and first of two in another (RR.Field(5)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_TwoKeys_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(5);
        asserterror FR.Value := X;
        Observer.ObserveError('twokeys_v1_aserr_assign');
        Observer.Observe('twokeys_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Alone in one key and first of two in another (RR.Field(5)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_TwoKeys_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(5);
        asserterror FR.Value(X);
        Observer.ObserveError('twokeys_v1_aserr_value');
        Observer.Observe('twokeys_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Alone in one key and first of two in another (RR.Field(5)); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_TwoKeys_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(5);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'twokeys_v31_tryfn_assign', Ok);
        Observer.Observe('twokeys_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Alone in one key and first of two in another (RR.Field(5)); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_TwoKeys_31_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(5);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'twokeys_v31_tryfn_value', Ok);
        Observer.Observe('twokeys_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Alone in one key and first of two in another (RR.Field(5)); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_TwoKeys_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(5);
        asserterror FR.Value := X;
        Observer.ObserveError('twokeys_v31_aserr_assign');
        Observer.Observe('twokeys_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Alone in one key and first of two in another (RR.Field(5)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_TwoKeys_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(5);
        asserterror FR.Value(X);
        Observer.ObserveError('twokeys_v31_aserr_value');
        Observer.Observe('twokeys_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Alone in a key with Enabled = false (RR.Field(6)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_DisabledKey_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(6);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'off_v0_tryfn_assign', Ok);
        Observer.Observe('off_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Alone in a key with Enabled = false (RR.Field(6)); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_DisabledKey_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(6);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'off_v0_tryfn_value', Ok);
        Observer.Observe('off_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Alone in a key with Enabled = false (RR.Field(6)); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_DisabledKey_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(6);
        asserterror FR.Value := X;
        Observer.ObserveError('off_v0_aserr_assign');
        Observer.Observe('off_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Alone in a key with Enabled = false (RR.Field(6)); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_DisabledKey_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(6);
        asserterror FR.Value(X);
        Observer.ObserveError('off_v0_aserr_value');
        Observer.Observe('off_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Alone in a key with Enabled = false (RR.Field(6)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_DisabledKey_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(6);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'off_v1_tryfn_assign', Ok);
        Observer.Observe('off_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Alone in a key with Enabled = false (RR.Field(6)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_DisabledKey_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(6);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'off_v1_tryfn_value', Ok);
        Observer.Observe('off_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Alone in a key with Enabled = false (RR.Field(6)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_DisabledKey_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(6);
        asserterror FR.Value := X;
        Observer.ObserveError('off_v1_aserr_assign');
        Observer.Observe('off_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Alone in a key with Enabled = false (RR.Field(6)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_DisabledKey_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(6);
        asserterror FR.Value(X);
        Observer.ObserveError('off_v1_aserr_value');
        Observer.Observe('off_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Alone in a key with Enabled = false (RR.Field(6)); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_DisabledKey_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(6);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'off_v31_tryfn_assign', Ok);
        Observer.Observe('off_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Alone in a key with Enabled = false (RR.Field(6)); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_DisabledKey_31_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(6);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'off_v31_tryfn_value', Ok);
        Observer.Observe('off_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Alone in a key with Enabled = false (RR.Field(6)); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_DisabledKey_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(6);
        asserterror FR.Value := X;
        Observer.ObserveError('off_v31_aserr_assign');
        Observer.Observe('off_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Alone in a key with Enabled = false (RR.Field(6)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_DisabledKey_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(6);
        asserterror FR.Value(X);
        Observer.ObserveError('off_v31_aserr_value');
        Observer.Observe('off_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Alone in a key with SumIndexFields (RR.Field(7)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_SumIndexKey_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(7);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'sums_v0_tryfn_assign', Ok);
        Observer.Observe('sums_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Alone in a key with SumIndexFields (RR.Field(7)); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_SumIndexKey_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(7);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'sums_v0_tryfn_value', Ok);
        Observer.Observe('sums_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Alone in a key with SumIndexFields (RR.Field(7)); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_SumIndexKey_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(7);
        asserterror FR.Value := X;
        Observer.ObserveError('sums_v0_aserr_assign');
        Observer.Observe('sums_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Alone in a key with SumIndexFields (RR.Field(7)); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_SumIndexKey_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(7);
        asserterror FR.Value(X);
        Observer.ObserveError('sums_v0_aserr_value');
        Observer.Observe('sums_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Alone in a key with SumIndexFields (RR.Field(7)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_SumIndexKey_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(7);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'sums_v1_tryfn_assign', Ok);
        Observer.Observe('sums_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Alone in a key with SumIndexFields (RR.Field(7)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_SumIndexKey_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(7);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'sums_v1_tryfn_value', Ok);
        Observer.Observe('sums_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Alone in a key with SumIndexFields (RR.Field(7)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_SumIndexKey_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(7);
        asserterror FR.Value := X;
        Observer.ObserveError('sums_v1_aserr_assign');
        Observer.Observe('sums_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Alone in a key with SumIndexFields (RR.Field(7)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_SumIndexKey_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(7);
        asserterror FR.Value(X);
        Observer.ObserveError('sums_v1_aserr_value');
        Observer.Observe('sums_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Alone in a key with SumIndexFields (RR.Field(7)); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_SumIndexKey_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(7);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'sums_v31_tryfn_assign', Ok);
        Observer.Observe('sums_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Alone in a key with SumIndexFields (RR.Field(7)); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_SumIndexKey_31_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(7);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'sums_v31_tryfn_value', Ok);
        Observer.Observe('sums_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Alone in a key with SumIndexFields (RR.Field(7)); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_SumIndexKey_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(7);
        asserterror FR.Value := X;
        Observer.ObserveError('sums_v31_aserr_assign');
        Observer.Observe('sums_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Alone in a key with SumIndexFields (RR.Field(7)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_SumIndexKey_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(7);
        asserterror FR.Value(X);
        Observer.ObserveError('sums_v31_aserr_value');
        Observer.Observe('sums_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Alone in a key the table extension declares (RR.Field(9)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_ExtensionKey_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(9);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'extkey_v0_tryfn_assign', Ok);
        Observer.Observe('extkey_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Alone in a key the table extension declares (RR.Field(9)); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_ExtensionKey_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(9);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'extkey_v0_tryfn_value', Ok);
        Observer.Observe('extkey_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Alone in a key the table extension declares (RR.Field(9)); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_ExtensionKey_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(9);
        asserterror FR.Value := X;
        Observer.ObserveError('extkey_v0_aserr_assign');
        Observer.Observe('extkey_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Alone in a key the table extension declares (RR.Field(9)); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_ExtensionKey_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(9);
        asserterror FR.Value(X);
        Observer.ObserveError('extkey_v0_aserr_value');
        Observer.Observe('extkey_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Alone in a key the table extension declares (RR.Field(9)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_ExtensionKey_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(9);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'extkey_v1_tryfn_assign', Ok);
        Observer.Observe('extkey_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Alone in a key the table extension declares (RR.Field(9)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_ExtensionKey_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(9);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'extkey_v1_tryfn_value', Ok);
        Observer.Observe('extkey_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Alone in a key the table extension declares (RR.Field(9)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_ExtensionKey_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(9);
        asserterror FR.Value := X;
        Observer.ObserveError('extkey_v1_aserr_assign');
        Observer.Observe('extkey_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Alone in a key the table extension declares (RR.Field(9)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_ExtensionKey_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(9);
        asserterror FR.Value(X);
        Observer.ObserveError('extkey_v1_aserr_value');
        Observer.Observe('extkey_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Alone in a key the table extension declares (RR.Field(9)); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_ExtensionKey_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(9);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'extkey_v31_tryfn_assign', Ok);
        Observer.Observe('extkey_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Alone in a key the table extension declares (RR.Field(9)); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_ExtensionKey_31_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(9);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'extkey_v31_tryfn_value', Ok);
        Observer.Observe('extkey_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Alone in a key the table extension declares (RR.Field(9)); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_ExtensionKey_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(9);
        asserterror FR.Value := X;
        Observer.ObserveError('extkey_v31_aserr_assign');
        Observer.Observe('extkey_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Alone in a key the table extension declares (RR.Field(9)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_ExtensionKey_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKP Row");
        FR := RR.Field(9);
        asserterror FR.Value(X);
        Observer.ObserveError('extkey_v31_aserr_value');
        Observer.Observe('extkey_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;
}
