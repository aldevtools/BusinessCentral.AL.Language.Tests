// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-value-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 73613 "LT FKP Date PK Row" and 73614 "LT FKP Two PK Row"; test codeunit 73613
// local object: the primary keys of the two tables are what the tests measure.
// Probe (AL Runner issue 9264, AL Runner pull request 10784): a typed Integer of 0, 1 or 31 written through RR.Field(n) into a Date
//   field of the primary key. Corpus pull request 2219 (codeunit 73509) measured a Date field that is the only field of a
//   secondary key, and codeunits 73485, 73493 and 73494 a Date field in no key. FvcIntegerIntoDateKeyPositions.al (codeunit 73612)
//   measures the positions in secondary keys.
//   Observe round: every test ends with Observer.Finish(), so the CI run reports the readings (OBSERVE messages); the assertions
//   follow.
//   Cells, each on a fresh RR.Open of the empty, non-temporary table:
//     PrimaryKeyAlone (pkalone)     table 73613, RR.Field(1), the only field of the primary key PK (D2)
//     PrimaryKeySecond (pksecond)   table 73614, RR.Field(2), the second field of the primary key PK (Id, D2)
//   Cells Write_<Cell>_<n>_<Frame>_<Form>, n the value 0, 1 or 31 of the typed Integer X; Frame is TryFunction (Ok :=
//   TryAssign(FR, X) or TryValue(FR, X), FR by var, X a by-value Integer; reading <cell>_try) or AssertError (a lone asserterror
//   in the test method); Form is Assign (FR.Value := X) or Value (FR.Value(X)). The reading keys start with
//   <cell>_v<n>_<frame>_<form> (frame tryfn or aserr; form assign or value): |text and |code (ObserveError; 'none' for both when
//   the TryFunction returned true) and _after (Format(FR.Value, 0, 9) after the write) and _count
//   (RR.Count() after the write; the table was empty before it).
//   Each write test: Initialize() (DeleteAll of both tables), X set, ClearLastError, RR.Open, FR := RR.Field(n), then the write;
//   nothing else runs between RR.Open and the write.
//   KeyList_<Cell> reads how BC lists the keys: keycount (RR.KeyCount()) and key<i> (the field names of RR.KeyIndex(i) and its
//   Active()).
//   Not measured: the field reached through KeyIndex, FieldIndex or a KeyRef; a Date field first in a primary key of two fields, or in
//   one of three or more; a Date field in the primary key and in a secondary key; a primary key that is not clustered; a stored
//   row read before the write, or another current key; RR.Insert, RR.Modify or RR.Rename after the write; a temporary table;
//   values other than 0, 1 and 31; an Integer in a Variant, BigInteger, Decimal; FR.Validate; Time and DateTime fields in a key.
// BC versions: 27, 28, 29 by CI
table 73613 "LT FKP Date PK Row"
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

table 73614 "LT FKP Two PK Row"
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

codeunit 73613 "LT FKP Primary Key Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // Every test's first line: both tables start empty.
    local procedure Initialize()
    var
        DateRow: Record "LT FKP Date PK Row";
        TwoRow: Record "LT FKP Two PK Row";
    begin
        DateRow.DeleteAll();
        TwoRow.DeleteAll();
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

    // The keys of the table whose primary key is the Date field.
    [Test]
    procedure KeyList_PrimaryKeyAlone()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT FKP Date PK Row");
        ObserveKeys(Observer, RR);
        Observer.Finish();
    end;

    // The keys of the table whose primary key has the Date field second.
    [Test]
    procedure KeyList_PrimaryKeySecond()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT FKP Two PK Row");
        ObserveKeys(Observer, RR);
        Observer.Finish();
    end;

    // The only field of the primary key (RR.Field(1)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PrimaryKeyAlone_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Date PK Row");
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pkalone_v0_tryfn_assign', Ok);
        Observer.Observe('pkalone_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkalone_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // The only field of the primary key (RR.Field(1)); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PrimaryKeyAlone_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Date PK Row");
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pkalone_v0_tryfn_value', Ok);
        Observer.Observe('pkalone_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkalone_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // The only field of the primary key (RR.Field(1)); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryKeyAlone_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKP Date PK Row");
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('pkalone_v0_aserr_assign');
        Observer.Observe('pkalone_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkalone_v0_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // The only field of the primary key (RR.Field(1)); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryKeyAlone_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKP Date PK Row");
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('pkalone_v0_aserr_value');
        Observer.Observe('pkalone_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkalone_v0_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // The only field of the primary key (RR.Field(1)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PrimaryKeyAlone_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Date PK Row");
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pkalone_v1_tryfn_assign', Ok);
        Observer.Observe('pkalone_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkalone_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // The only field of the primary key (RR.Field(1)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PrimaryKeyAlone_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Date PK Row");
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pkalone_v1_tryfn_value', Ok);
        Observer.Observe('pkalone_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkalone_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // The only field of the primary key (RR.Field(1)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryKeyAlone_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKP Date PK Row");
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('pkalone_v1_aserr_assign');
        Observer.Observe('pkalone_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkalone_v1_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // The only field of the primary key (RR.Field(1)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryKeyAlone_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKP Date PK Row");
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('pkalone_v1_aserr_value');
        Observer.Observe('pkalone_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkalone_v1_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // The only field of the primary key (RR.Field(1)); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PrimaryKeyAlone_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Date PK Row");
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pkalone_v31_tryfn_assign', Ok);
        Observer.Observe('pkalone_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkalone_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // The only field of the primary key (RR.Field(1)); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PrimaryKeyAlone_31_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Date PK Row");
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pkalone_v31_tryfn_value', Ok);
        Observer.Observe('pkalone_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkalone_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // The only field of the primary key (RR.Field(1)); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryKeyAlone_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKP Date PK Row");
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('pkalone_v31_aserr_assign');
        Observer.Observe('pkalone_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkalone_v31_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // The only field of the primary key (RR.Field(1)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryKeyAlone_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKP Date PK Row");
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('pkalone_v31_aserr_value');
        Observer.Observe('pkalone_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkalone_v31_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // Second in the primary key (RR.Field(2)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PrimaryKeySecond_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Two PK Row");
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pksecond_v0_tryfn_assign', Ok);
        Observer.Observe('pksecond_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pksecond_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // Second in the primary key (RR.Field(2)); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PrimaryKeySecond_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Two PK Row");
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pksecond_v0_tryfn_value', Ok);
        Observer.Observe('pksecond_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pksecond_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // Second in the primary key (RR.Field(2)); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryKeySecond_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKP Two PK Row");
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('pksecond_v0_aserr_assign');
        Observer.Observe('pksecond_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pksecond_v0_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // Second in the primary key (RR.Field(2)); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryKeySecond_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKP Two PK Row");
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('pksecond_v0_aserr_value');
        Observer.Observe('pksecond_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pksecond_v0_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // Second in the primary key (RR.Field(2)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PrimaryKeySecond_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Two PK Row");
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pksecond_v1_tryfn_assign', Ok);
        Observer.Observe('pksecond_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pksecond_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // Second in the primary key (RR.Field(2)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PrimaryKeySecond_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Two PK Row");
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pksecond_v1_tryfn_value', Ok);
        Observer.Observe('pksecond_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pksecond_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // Second in the primary key (RR.Field(2)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryKeySecond_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKP Two PK Row");
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('pksecond_v1_aserr_assign');
        Observer.Observe('pksecond_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pksecond_v1_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // Second in the primary key (RR.Field(2)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryKeySecond_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKP Two PK Row");
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('pksecond_v1_aserr_value');
        Observer.Observe('pksecond_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pksecond_v1_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // Second in the primary key (RR.Field(2)); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PrimaryKeySecond_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Two PK Row");
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pksecond_v31_tryfn_assign', Ok);
        Observer.Observe('pksecond_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pksecond_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // Second in the primary key (RR.Field(2)); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PrimaryKeySecond_31_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Two PK Row");
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pksecond_v31_tryfn_value', Ok);
        Observer.Observe('pksecond_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pksecond_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // Second in the primary key (RR.Field(2)); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryKeySecond_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKP Two PK Row");
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('pksecond_v31_aserr_assign');
        Observer.Observe('pksecond_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pksecond_v31_aserr_assign_count', Format(RR.Count()));
        Observer.Finish();
    end;

    // Second in the primary key (RR.Field(2)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryKeySecond_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKP Two PK Row");
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('pksecond_v31_aserr_value');
        Observer.Observe('pksecond_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pksecond_v31_aserr_value_count', Format(RR.Count()));
        Observer.Finish();
    end;
}
