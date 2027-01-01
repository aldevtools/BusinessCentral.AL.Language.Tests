// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-value-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 79227 to 79238, one per cell; test codeunit 79227
// local object: the keys of the tables are what the tests measure.
// Probe (AL Runner issue 9264, AL Runner pull request 10784): a typed Integer of 0, 1 or 31 written through RR.Field(n) into a Date
//   field of the primary key, for other clustered keys beside a primary key that is not clustered, other sums on the primary key, and a
//   primary key without a property.
//   Measured by this pull request's CI run 49407839671 on 27.5, 28.5 and 29.0; the readings are asserted verbatim.
//   Finding: no clustered companion key, no sum and no missing property changes the answer. Every TryFunction returns false (No), the
//   field stays blank ('') and the table stays empty (_count 0):
//     BC 28.5 and 29.0: 'The format of the Date '<n>' does not match your device's date settings.\\Make sure that the day, month,
//       and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the
//       format 'yyyy-mm-dd'.' (Evaluate:Conversion), <n> the value written
//     BC 27.5 (#else): 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.' (Conversion)
//   Only the text and code lines are version-guarded; 28.5 and 29.0 agree on every reading.
//   Cells, RR.Field(n) on a fresh RR.Open of the empty, non-temporary table; <key> in brackets:
//   Companion cells: the primary key has Clustered = false, beside a clustered secondary key:
//     AloneBesideOne (nc1one): table 79227, RR.Field(1); PK (D2) { Clustered = false; }; ById (Id) { Clustered = true; }
//     AloneBesideTwo (nc1two): table 79228, RR.Field(1); PK (D2) { Clustered = false; }; ByIdN (Id, N) { Clustered = true; }
//     AloneBesideSum (nc1sum): table 79229, RR.Field(1); PK (D2) { Clustered = false; }; ById (Id) { Clustered = true; SumIndexFields = Amount; }
//     SecondBesideTwo (nc2two): table 79230, RR.Field(2); PK (Id, D2) { Clustered = false; }; ByNM (N, M) { Clustered = true; }
//     SecondBesideSum (nc2sum): table 79231, RR.Field(2); PK (Id, D2) { Clustered = false; }; ByN (N) { Clustered = true; SumIndexFields = Amount; }
//   Sum cells: the primary key is the Date field alone, with Clustered = true and SumIndexFields:
//     SumInteger (sumint): table 79232, RR.Field(1); PK (D2) { Clustered = true; SumIndexFields = N; }
//     SumTwoIntegers (sumint2): table 79233, RR.Field(1); PK (D2) { Clustered = true; SumIndexFields = N, M; }
//     SumThreeIntegers (sumint3): table 79234, RR.Field(1); PK (D2) { Clustered = true; SumIndexFields = N, M, K; }
//     SumBigInteger (sumbig): table 79235, RR.Field(1); PK (D2) { Clustered = true; SumIndexFields = Big; }
//     SumDuration (sumdur): table 79236, RR.Field(1); PK (D2) { Clustered = true; SumIndexFields = Dur; }
//   Plain cells: the primary key is written without a property:
//     PlainAlone (plain1): table 79237, RR.Field(1); PK (D2)
//     PlainSecond (plain2): table 79238, RR.Field(2); PK (Id, D2)
//   AloneBesideOne has value 1 only: corpus pull request 2220 measured this shape (NonClusteredPK) with all twelve writes, so it shows
//   that this file reads the same way. The same control for the second field is NonClusteredSecond, in pull request 2259 and in
//   FvcIntegerIntoPkDateOtherWrites.al. That file also has the sum of one Decimal field (PrimarySumDecimal).
//   SumIndexFields is the extra property of the clustered secondary key because Microsoft's Base Application ships it on many secondary
//   keys. None of the nine clustered secondary keys in the sources of Microsoft's apps (27.5 and 29.0) has a
//   second property.
//   Tests Write_<Cell>_<n>_<Frame>_<Form>: n is the value of the typed Integer X; Frame is TryFunction (Ok := TryAssign(FR, X) or
//   TryValue(FR, X); reading _try) or AssertError (a lone asserterror in the test method); Form is Assign (FR.Value := X) or Value
//   (FR.Value(X)). The reading keys start with <key>_v<n>_<frame>_<form>: |text and |code (ObserveError; 'none' for both when the
//   TryFunction returned true), _after (Format(FR.Value, 0, 9) after the write) and _count (RR.Count() after the write).
//   The twelve writes of a cell are 0, 1 and 31 in both frames and both forms.
//   Every cell but AloneBesideOne has all twelve. _count is 0 in every cell.
//   KeyList_<Cell> reads how BC lists the keys: _keycount and _key<i> (field names and Active()). Measured: the declared order, then
//   $systemId, Active() Yes for every key.
//   Not measured: a clustered secondary key with Unique, SqlIndex, IncludedFields or another property, of three or more fields, or of a
//   table extension; a further secondary key beside the clustered one; sums of different types in one key or of two or more Decimal,
//   BigInteger or Duration fields; Unique, SqlIndex, IncludedFields or MaintainSqlIndex = false on the primary key; a property on a
//   primary key of two or more fields; RR.KeyIndex routes and stored rows in these shapes; temporary tables; values other than 0, 1 and
//   31; FR.Validate.
// BC versions: 27, 28, 29 by CI
table 79227 "LT FKY NC One Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; D2; Date) { }
        field(2; Id; Integer) { }
    }

    keys
    {
        key(PK; D2) { Clustered = false; }
        key(ById; Id) { Clustered = true; }
    }
}

table 79228 "LT FKY NC Two Row"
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
        key(PK; D2) { Clustered = false; }
        key(ByIdN; Id, N) { Clustered = true; }
    }
}

table 79229 "LT FKY NC Sum Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; D2; Date) { }
        field(2; Id; Integer) { }
        field(3; Amount; Decimal) { }
    }

    keys
    {
        key(PK; D2) { Clustered = false; }
        key(ById; Id) { Clustered = true; SumIndexFields = Amount; }
    }
}

table 79230 "LT FKY NC Second Two Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; D2; Date) { }
        field(3; N; Integer) { }
        field(4; M; Integer) { }
    }

    keys
    {
        key(PK; Id, D2) { Clustered = false; }
        key(ByNM; N, M) { Clustered = true; }
    }
}

table 79231 "LT FKY NC Second Sum Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; D2; Date) { }
        field(3; N; Integer) { }
        field(4; Amount; Decimal) { }
    }

    keys
    {
        key(PK; Id, D2) { Clustered = false; }
        key(ByN; N) { Clustered = true; SumIndexFields = Amount; }
    }
}

table 79232 "LT FKY Sum Integer Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; D2; Date) { }
        field(2; N; Integer) { }
    }

    keys
    {
        key(PK; D2) { Clustered = true; SumIndexFields = N; }
    }
}

table 79233 "LT FKY Sum Two Integers Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; D2; Date) { }
        field(2; N; Integer) { }
        field(3; M; Integer) { }
    }

    keys
    {
        key(PK; D2) { Clustered = true; SumIndexFields = N, M; }
    }
}

table 79234 "LT FKY Sum Three Integers Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; D2; Date) { }
        field(2; N; Integer) { }
        field(3; M; Integer) { }
        field(4; K; Integer) { }
    }

    keys
    {
        key(PK; D2) { Clustered = true; SumIndexFields = N, M, K; }
    }
}

table 79235 "LT FKY Sum BigInteger Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; D2; Date) { }
        field(2; Big; BigInteger) { }
    }

    keys
    {
        key(PK; D2) { Clustered = true; SumIndexFields = Big; }
    }
}

table 79236 "LT FKY Sum Duration Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; D2; Date) { }
        field(2; Dur; Duration) { }
    }

    keys
    {
        key(PK; D2) { Clustered = true; SumIndexFields = Dur; }
    }
}

table 79237 "LT FKY Plain Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; D2; Date) { }
        field(2; Id; Integer) { }
    }

    keys
    {
        key(PK; D2) { }
    }
}

table 79238 "LT FKY Plain Second Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; D2; Date) { }
    }

    keys
    {
        key(PK; Id, D2) { }
    }
}

codeunit 79227 "LT FKY PK Property Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // Every test's first line: the tables start empty.
    local procedure Initialize()
    var
        NCOneRow: Record "LT FKY NC One Row";
        NCTwoRow: Record "LT FKY NC Two Row";
        NCSumRow: Record "LT FKY NC Sum Row";
        NCSecondTwoRow: Record "LT FKY NC Second Two Row";
        NCSecondSumRow: Record "LT FKY NC Second Sum Row";
        SumIntegerRow: Record "LT FKY Sum Integer Row";
        SumTwoIntegersRow: Record "LT FKY Sum Two Integers Row";
        SumThreeIntegersRow: Record "LT FKY Sum Three Integers Row";
        SumBigIntegerRow: Record "LT FKY Sum BigInteger Row";
        SumDurationRow: Record "LT FKY Sum Duration Row";
        PlainRow: Record "LT FKY Plain Row";
        PlainSecondRow: Record "LT FKY Plain Second Row";
    begin
        NCOneRow.DeleteAll();
        NCTwoRow.DeleteAll();
        NCSumRow.DeleteAll();
        NCSecondTwoRow.DeleteAll();
        NCSecondSumRow.DeleteAll();
        SumIntegerRow.DeleteAll();
        SumTwoIntegersRow.DeleteAll();
        SumThreeIntegersRow.DeleteAll();
        SumBigIntegerRow.DeleteAll();
        SumDurationRow.DeleteAll();
        PlainRow.DeleteAll();
        PlainSecondRow.DeleteAll();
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

    // The keys of table "LT FKY NC One Row" as BC lists them.
    [Test]
    procedure KeyList_AloneBesideOne()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT FKY NC One Row");
        ObserveKeys(Observer, RR, 'nc1one');
        Observer.Expect('nc1one_keycount', '3');
        Observer.Expect('nc1one_key1', 'D2 active=Yes');
        Observer.Expect('nc1one_key2', 'Id active=Yes');
        Observer.Expect('nc1one_key3', '$systemId active=Yes');
        Observer.Verify();
    end;

    // The keys of table "LT FKY NC Two Row" as BC lists them.
    [Test]
    procedure KeyList_AloneBesideTwo()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT FKY NC Two Row");
        ObserveKeys(Observer, RR, 'nc1two');
        Observer.Expect('nc1two_keycount', '3');
        Observer.Expect('nc1two_key1', 'D2 active=Yes');
        Observer.Expect('nc1two_key2', 'Id,N active=Yes');
        Observer.Expect('nc1two_key3', '$systemId active=Yes');
        Observer.Verify();
    end;

    // The keys of table "LT FKY NC Sum Row" as BC lists them.
    [Test]
    procedure KeyList_AloneBesideSum()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT FKY NC Sum Row");
        ObserveKeys(Observer, RR, 'nc1sum');
        Observer.Expect('nc1sum_keycount', '3');
        Observer.Expect('nc1sum_key1', 'D2 active=Yes');
        Observer.Expect('nc1sum_key2', 'Id active=Yes');
        Observer.Expect('nc1sum_key3', '$systemId active=Yes');
        Observer.Verify();
    end;

    // The keys of table "LT FKY NC Second Two Row" as BC lists them.
    [Test]
    procedure KeyList_SecondBesideTwo()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT FKY NC Second Two Row");
        ObserveKeys(Observer, RR, 'nc2two');
        Observer.Expect('nc2two_keycount', '3');
        Observer.Expect('nc2two_key1', 'Id,D2 active=Yes');
        Observer.Expect('nc2two_key2', 'N,M active=Yes');
        Observer.Expect('nc2two_key3', '$systemId active=Yes');
        Observer.Verify();
    end;

    // The keys of table "LT FKY NC Second Sum Row" as BC lists them.
    [Test]
    procedure KeyList_SecondBesideSum()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT FKY NC Second Sum Row");
        ObserveKeys(Observer, RR, 'nc2sum');
        Observer.Expect('nc2sum_keycount', '3');
        Observer.Expect('nc2sum_key1', 'Id,D2 active=Yes');
        Observer.Expect('nc2sum_key2', 'N active=Yes');
        Observer.Expect('nc2sum_key3', '$systemId active=Yes');
        Observer.Verify();
    end;

    // The keys of table "LT FKY Sum Integer Row" as BC lists them.
    [Test]
    procedure KeyList_SumInteger()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT FKY Sum Integer Row");
        ObserveKeys(Observer, RR, 'sumint');
        Observer.Expect('sumint_keycount', '2');
        Observer.Expect('sumint_key1', 'D2 active=Yes');
        Observer.Expect('sumint_key2', '$systemId active=Yes');
        Observer.Verify();
    end;

    // The keys of table "LT FKY Sum Two Integers Row" as BC lists them.
    [Test]
    procedure KeyList_SumTwoIntegers()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT FKY Sum Two Integers Row");
        ObserveKeys(Observer, RR, 'sumint2');
        Observer.Expect('sumint2_keycount', '2');
        Observer.Expect('sumint2_key1', 'D2 active=Yes');
        Observer.Expect('sumint2_key2', '$systemId active=Yes');
        Observer.Verify();
    end;

    // The keys of table "LT FKY Sum Three Integers Row" as BC lists them.
    [Test]
    procedure KeyList_SumThreeIntegers()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT FKY Sum Three Integers Row");
        ObserveKeys(Observer, RR, 'sumint3');
        Observer.Expect('sumint3_keycount', '2');
        Observer.Expect('sumint3_key1', 'D2 active=Yes');
        Observer.Expect('sumint3_key2', '$systemId active=Yes');
        Observer.Verify();
    end;

    // The keys of table "LT FKY Sum BigInteger Row" as BC lists them.
    [Test]
    procedure KeyList_SumBigInteger()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT FKY Sum BigInteger Row");
        ObserveKeys(Observer, RR, 'sumbig');
        Observer.Expect('sumbig_keycount', '2');
        Observer.Expect('sumbig_key1', 'D2 active=Yes');
        Observer.Expect('sumbig_key2', '$systemId active=Yes');
        Observer.Verify();
    end;

    // The keys of table "LT FKY Sum Duration Row" as BC lists them.
    [Test]
    procedure KeyList_SumDuration()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT FKY Sum Duration Row");
        ObserveKeys(Observer, RR, 'sumdur');
        Observer.Expect('sumdur_keycount', '2');
        Observer.Expect('sumdur_key1', 'D2 active=Yes');
        Observer.Expect('sumdur_key2', '$systemId active=Yes');
        Observer.Verify();
    end;

    // The keys of table "LT FKY Plain Row" as BC lists them.
    [Test]
    procedure KeyList_PlainAlone()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT FKY Plain Row");
        ObserveKeys(Observer, RR, 'plain1');
        Observer.Expect('plain1_keycount', '2');
        Observer.Expect('plain1_key1', 'D2 active=Yes');
        Observer.Expect('plain1_key2', '$systemId active=Yes');
        Observer.Verify();
    end;

    // The keys of table "LT FKY Plain Second Row" as BC lists them.
    [Test]
    procedure KeyList_PlainSecond()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT FKY Plain Second Row");
        ObserveKeys(Observer, RR, 'plain2');
        Observer.Expect('plain2_keycount', '2');
        Observer.Expect('plain2_key1', 'Id,D2 active=Yes');
        Observer.Expect('plain2_key2', '$systemId active=Yes');
        Observer.Verify();
    end;

    // Alone in a primary key that is not clustered, beside a clustered key of one field (RR.Field(1)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_AloneBesideOne_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKY NC One Row");
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nc1one_v1_tryfn_assign', Ok);
        Observer.Observe('nc1one_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nc1one_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('nc1one_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nc1one_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nc1one_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('nc1one_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nc1one_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nc1one_v1_tryfn_assign_after', '');
        Observer.Expect('nc1one_v1_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // Alone in a primary key that is not clustered, beside a clustered key of one field (RR.Field(1)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_AloneBesideOne_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKY NC One Row");
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nc1one_v1_tryfn_value', Ok);
        Observer.Observe('nc1one_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nc1one_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('nc1one_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nc1one_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nc1one_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('nc1one_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nc1one_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nc1one_v1_tryfn_value_after', '');
        Observer.Expect('nc1one_v1_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // Alone in a primary key that is not clustered, beside a clustered key of one field (RR.Field(1)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_AloneBesideOne_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY NC One Row");
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('nc1one_v1_aserr_assign');
        Observer.Observe('nc1one_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nc1one_v1_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nc1one_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nc1one_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('nc1one_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nc1one_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nc1one_v1_aserr_assign_after', '');
        Observer.Expect('nc1one_v1_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // Alone in a primary key that is not clustered, beside a clustered key of one field (RR.Field(1)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_AloneBesideOne_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY NC One Row");
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('nc1one_v1_aserr_value');
        Observer.Observe('nc1one_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nc1one_v1_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nc1one_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nc1one_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('nc1one_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nc1one_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nc1one_v1_aserr_value_after', '');
        Observer.Expect('nc1one_v1_aserr_value_count', '0');
        Observer.Verify();
    end;

    // Alone in a primary key that is not clustered, beside a clustered key of two fields (RR.Field(1)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_AloneBesideTwo_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKY NC Two Row");
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nc1two_v0_tryfn_assign', Ok);
        Observer.Observe('nc1two_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nc1two_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('nc1two_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nc1two_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nc1two_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('nc1two_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nc1two_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nc1two_v0_tryfn_assign_after', '');
        Observer.Expect('nc1two_v0_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // Alone in a primary key that is not clustered, beside a clustered key of two fields (RR.Field(1)); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_AloneBesideTwo_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKY NC Two Row");
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nc1two_v0_tryfn_value', Ok);
        Observer.Observe('nc1two_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nc1two_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('nc1two_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nc1two_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nc1two_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('nc1two_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nc1two_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nc1two_v0_tryfn_value_after', '');
        Observer.Expect('nc1two_v0_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // Alone in a primary key that is not clustered, beside a clustered key of two fields (RR.Field(1)); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_AloneBesideTwo_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY NC Two Row");
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('nc1two_v0_aserr_assign');
        Observer.Observe('nc1two_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nc1two_v0_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nc1two_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nc1two_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('nc1two_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nc1two_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nc1two_v0_aserr_assign_after', '');
        Observer.Expect('nc1two_v0_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // Alone in a primary key that is not clustered, beside a clustered key of two fields (RR.Field(1)); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_AloneBesideTwo_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY NC Two Row");
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('nc1two_v0_aserr_value');
        Observer.Observe('nc1two_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nc1two_v0_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nc1two_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nc1two_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('nc1two_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nc1two_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nc1two_v0_aserr_value_after', '');
        Observer.Expect('nc1two_v0_aserr_value_count', '0');
        Observer.Verify();
    end;

    // Alone in a primary key that is not clustered, beside a clustered key of two fields (RR.Field(1)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_AloneBesideTwo_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKY NC Two Row");
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nc1two_v1_tryfn_assign', Ok);
        Observer.Observe('nc1two_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nc1two_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('nc1two_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nc1two_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nc1two_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('nc1two_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nc1two_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nc1two_v1_tryfn_assign_after', '');
        Observer.Expect('nc1two_v1_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // Alone in a primary key that is not clustered, beside a clustered key of two fields (RR.Field(1)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_AloneBesideTwo_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKY NC Two Row");
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nc1two_v1_tryfn_value', Ok);
        Observer.Observe('nc1two_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nc1two_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('nc1two_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nc1two_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nc1two_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('nc1two_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nc1two_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nc1two_v1_tryfn_value_after', '');
        Observer.Expect('nc1two_v1_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // Alone in a primary key that is not clustered, beside a clustered key of two fields (RR.Field(1)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_AloneBesideTwo_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY NC Two Row");
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('nc1two_v1_aserr_assign');
        Observer.Observe('nc1two_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nc1two_v1_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nc1two_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nc1two_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('nc1two_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nc1two_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nc1two_v1_aserr_assign_after', '');
        Observer.Expect('nc1two_v1_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // Alone in a primary key that is not clustered, beside a clustered key of two fields (RR.Field(1)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_AloneBesideTwo_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY NC Two Row");
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('nc1two_v1_aserr_value');
        Observer.Observe('nc1two_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nc1two_v1_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nc1two_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nc1two_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('nc1two_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nc1two_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nc1two_v1_aserr_value_after', '');
        Observer.Expect('nc1two_v1_aserr_value_count', '0');
        Observer.Verify();
    end;

    // Alone in a primary key that is not clustered, beside a clustered key of two fields (RR.Field(1)); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_AloneBesideTwo_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FKY NC Two Row");
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nc1two_v31_tryfn_assign', Ok);
        Observer.Observe('nc1two_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nc1two_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('nc1two_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nc1two_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nc1two_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('nc1two_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nc1two_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nc1two_v31_tryfn_assign_after', '');
        Observer.Expect('nc1two_v31_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // Alone in a primary key that is not clustered, beside a clustered key of two fields (RR.Field(1)); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_AloneBesideTwo_31_TryFunction_Value()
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
        RR.Open(Database::"LT FKY NC Two Row");
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nc1two_v31_tryfn_value', Ok);
        Observer.Observe('nc1two_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nc1two_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('nc1two_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nc1two_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nc1two_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('nc1two_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nc1two_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nc1two_v31_tryfn_value_after', '');
        Observer.Expect('nc1two_v31_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // Alone in a primary key that is not clustered, beside a clustered key of two fields (RR.Field(1)); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_AloneBesideTwo_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY NC Two Row");
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('nc1two_v31_aserr_assign');
        Observer.Observe('nc1two_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nc1two_v31_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nc1two_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nc1two_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('nc1two_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nc1two_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nc1two_v31_aserr_assign_after', '');
        Observer.Expect('nc1two_v31_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // Alone in a primary key that is not clustered, beside a clustered key of two fields (RR.Field(1)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_AloneBesideTwo_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY NC Two Row");
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('nc1two_v31_aserr_value');
        Observer.Observe('nc1two_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nc1two_v31_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nc1two_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nc1two_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('nc1two_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nc1two_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nc1two_v31_aserr_value_after', '');
        Observer.Expect('nc1two_v31_aserr_value_count', '0');
        Observer.Verify();
    end;

    // Alone in a primary key that is not clustered, beside a clustered key of one field with SumIndexFields (RR.Field(1)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_AloneBesideSum_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKY NC Sum Row");
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nc1sum_v0_tryfn_assign', Ok);
        Observer.Observe('nc1sum_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nc1sum_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('nc1sum_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nc1sum_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nc1sum_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('nc1sum_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nc1sum_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nc1sum_v0_tryfn_assign_after', '');
        Observer.Expect('nc1sum_v0_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // Alone in a primary key that is not clustered, beside a clustered key of one field with SumIndexFields (RR.Field(1)); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_AloneBesideSum_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKY NC Sum Row");
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nc1sum_v0_tryfn_value', Ok);
        Observer.Observe('nc1sum_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nc1sum_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('nc1sum_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nc1sum_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nc1sum_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('nc1sum_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nc1sum_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nc1sum_v0_tryfn_value_after', '');
        Observer.Expect('nc1sum_v0_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // Alone in a primary key that is not clustered, beside a clustered key of one field with SumIndexFields (RR.Field(1)); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_AloneBesideSum_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY NC Sum Row");
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('nc1sum_v0_aserr_assign');
        Observer.Observe('nc1sum_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nc1sum_v0_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nc1sum_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nc1sum_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('nc1sum_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nc1sum_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nc1sum_v0_aserr_assign_after', '');
        Observer.Expect('nc1sum_v0_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // Alone in a primary key that is not clustered, beside a clustered key of one field with SumIndexFields (RR.Field(1)); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_AloneBesideSum_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY NC Sum Row");
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('nc1sum_v0_aserr_value');
        Observer.Observe('nc1sum_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nc1sum_v0_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nc1sum_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nc1sum_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('nc1sum_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nc1sum_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nc1sum_v0_aserr_value_after', '');
        Observer.Expect('nc1sum_v0_aserr_value_count', '0');
        Observer.Verify();
    end;

    // Alone in a primary key that is not clustered, beside a clustered key of one field with SumIndexFields (RR.Field(1)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_AloneBesideSum_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKY NC Sum Row");
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nc1sum_v1_tryfn_assign', Ok);
        Observer.Observe('nc1sum_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nc1sum_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('nc1sum_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nc1sum_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nc1sum_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('nc1sum_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nc1sum_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nc1sum_v1_tryfn_assign_after', '');
        Observer.Expect('nc1sum_v1_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // Alone in a primary key that is not clustered, beside a clustered key of one field with SumIndexFields (RR.Field(1)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_AloneBesideSum_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKY NC Sum Row");
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nc1sum_v1_tryfn_value', Ok);
        Observer.Observe('nc1sum_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nc1sum_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('nc1sum_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nc1sum_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nc1sum_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('nc1sum_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nc1sum_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nc1sum_v1_tryfn_value_after', '');
        Observer.Expect('nc1sum_v1_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // Alone in a primary key that is not clustered, beside a clustered key of one field with SumIndexFields (RR.Field(1)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_AloneBesideSum_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY NC Sum Row");
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('nc1sum_v1_aserr_assign');
        Observer.Observe('nc1sum_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nc1sum_v1_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nc1sum_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nc1sum_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('nc1sum_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nc1sum_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nc1sum_v1_aserr_assign_after', '');
        Observer.Expect('nc1sum_v1_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // Alone in a primary key that is not clustered, beside a clustered key of one field with SumIndexFields (RR.Field(1)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_AloneBesideSum_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY NC Sum Row");
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('nc1sum_v1_aserr_value');
        Observer.Observe('nc1sum_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nc1sum_v1_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nc1sum_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nc1sum_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('nc1sum_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nc1sum_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nc1sum_v1_aserr_value_after', '');
        Observer.Expect('nc1sum_v1_aserr_value_count', '0');
        Observer.Verify();
    end;

    // Alone in a primary key that is not clustered, beside a clustered key of one field with SumIndexFields (RR.Field(1)); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_AloneBesideSum_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FKY NC Sum Row");
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nc1sum_v31_tryfn_assign', Ok);
        Observer.Observe('nc1sum_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nc1sum_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('nc1sum_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nc1sum_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nc1sum_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('nc1sum_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nc1sum_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nc1sum_v31_tryfn_assign_after', '');
        Observer.Expect('nc1sum_v31_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // Alone in a primary key that is not clustered, beside a clustered key of one field with SumIndexFields (RR.Field(1)); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_AloneBesideSum_31_TryFunction_Value()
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
        RR.Open(Database::"LT FKY NC Sum Row");
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nc1sum_v31_tryfn_value', Ok);
        Observer.Observe('nc1sum_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nc1sum_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('nc1sum_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nc1sum_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nc1sum_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('nc1sum_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nc1sum_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nc1sum_v31_tryfn_value_after', '');
        Observer.Expect('nc1sum_v31_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // Alone in a primary key that is not clustered, beside a clustered key of one field with SumIndexFields (RR.Field(1)); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_AloneBesideSum_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY NC Sum Row");
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('nc1sum_v31_aserr_assign');
        Observer.Observe('nc1sum_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nc1sum_v31_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nc1sum_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nc1sum_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('nc1sum_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nc1sum_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nc1sum_v31_aserr_assign_after', '');
        Observer.Expect('nc1sum_v31_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // Alone in a primary key that is not clustered, beside a clustered key of one field with SumIndexFields (RR.Field(1)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_AloneBesideSum_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY NC Sum Row");
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('nc1sum_v31_aserr_value');
        Observer.Observe('nc1sum_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nc1sum_v31_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nc1sum_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nc1sum_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('nc1sum_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nc1sum_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nc1sum_v31_aserr_value_after', '');
        Observer.Expect('nc1sum_v31_aserr_value_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key that is not clustered, beside a clustered key of two fields (RR.Field(2)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_SecondBesideTwo_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKY NC Second Two Row");
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nc2two_v0_tryfn_assign', Ok);
        Observer.Observe('nc2two_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nc2two_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('nc2two_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nc2two_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nc2two_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('nc2two_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nc2two_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nc2two_v0_tryfn_assign_after', '');
        Observer.Expect('nc2two_v0_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key that is not clustered, beside a clustered key of two fields (RR.Field(2)); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_SecondBesideTwo_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKY NC Second Two Row");
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nc2two_v0_tryfn_value', Ok);
        Observer.Observe('nc2two_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nc2two_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('nc2two_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nc2two_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nc2two_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('nc2two_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nc2two_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nc2two_v0_tryfn_value_after', '');
        Observer.Expect('nc2two_v0_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key that is not clustered, beside a clustered key of two fields (RR.Field(2)); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_SecondBesideTwo_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY NC Second Two Row");
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('nc2two_v0_aserr_assign');
        Observer.Observe('nc2two_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nc2two_v0_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nc2two_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nc2two_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('nc2two_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nc2two_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nc2two_v0_aserr_assign_after', '');
        Observer.Expect('nc2two_v0_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key that is not clustered, beside a clustered key of two fields (RR.Field(2)); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_SecondBesideTwo_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY NC Second Two Row");
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('nc2two_v0_aserr_value');
        Observer.Observe('nc2two_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nc2two_v0_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nc2two_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nc2two_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('nc2two_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nc2two_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nc2two_v0_aserr_value_after', '');
        Observer.Expect('nc2two_v0_aserr_value_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key that is not clustered, beside a clustered key of two fields (RR.Field(2)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_SecondBesideTwo_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKY NC Second Two Row");
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nc2two_v1_tryfn_assign', Ok);
        Observer.Observe('nc2two_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nc2two_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('nc2two_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nc2two_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nc2two_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('nc2two_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nc2two_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nc2two_v1_tryfn_assign_after', '');
        Observer.Expect('nc2two_v1_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key that is not clustered, beside a clustered key of two fields (RR.Field(2)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_SecondBesideTwo_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKY NC Second Two Row");
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nc2two_v1_tryfn_value', Ok);
        Observer.Observe('nc2two_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nc2two_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('nc2two_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nc2two_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nc2two_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('nc2two_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nc2two_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nc2two_v1_tryfn_value_after', '');
        Observer.Expect('nc2two_v1_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key that is not clustered, beside a clustered key of two fields (RR.Field(2)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_SecondBesideTwo_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY NC Second Two Row");
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('nc2two_v1_aserr_assign');
        Observer.Observe('nc2two_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nc2two_v1_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nc2two_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nc2two_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('nc2two_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nc2two_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nc2two_v1_aserr_assign_after', '');
        Observer.Expect('nc2two_v1_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key that is not clustered, beside a clustered key of two fields (RR.Field(2)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_SecondBesideTwo_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY NC Second Two Row");
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('nc2two_v1_aserr_value');
        Observer.Observe('nc2two_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nc2two_v1_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nc2two_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nc2two_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('nc2two_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nc2two_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nc2two_v1_aserr_value_after', '');
        Observer.Expect('nc2two_v1_aserr_value_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key that is not clustered, beside a clustered key of two fields (RR.Field(2)); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_SecondBesideTwo_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FKY NC Second Two Row");
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nc2two_v31_tryfn_assign', Ok);
        Observer.Observe('nc2two_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nc2two_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('nc2two_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nc2two_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nc2two_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('nc2two_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nc2two_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nc2two_v31_tryfn_assign_after', '');
        Observer.Expect('nc2two_v31_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key that is not clustered, beside a clustered key of two fields (RR.Field(2)); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_SecondBesideTwo_31_TryFunction_Value()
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
        RR.Open(Database::"LT FKY NC Second Two Row");
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nc2two_v31_tryfn_value', Ok);
        Observer.Observe('nc2two_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nc2two_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('nc2two_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nc2two_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nc2two_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('nc2two_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nc2two_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nc2two_v31_tryfn_value_after', '');
        Observer.Expect('nc2two_v31_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key that is not clustered, beside a clustered key of two fields (RR.Field(2)); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_SecondBesideTwo_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY NC Second Two Row");
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('nc2two_v31_aserr_assign');
        Observer.Observe('nc2two_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nc2two_v31_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nc2two_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nc2two_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('nc2two_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nc2two_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nc2two_v31_aserr_assign_after', '');
        Observer.Expect('nc2two_v31_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key that is not clustered, beside a clustered key of two fields (RR.Field(2)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_SecondBesideTwo_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY NC Second Two Row");
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('nc2two_v31_aserr_value');
        Observer.Observe('nc2two_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nc2two_v31_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nc2two_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nc2two_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('nc2two_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nc2two_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nc2two_v31_aserr_value_after', '');
        Observer.Expect('nc2two_v31_aserr_value_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key that is not clustered, beside a clustered key of one field with SumIndexFields (RR.Field(2)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_SecondBesideSum_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKY NC Second Sum Row");
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nc2sum_v0_tryfn_assign', Ok);
        Observer.Observe('nc2sum_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nc2sum_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('nc2sum_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nc2sum_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nc2sum_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('nc2sum_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nc2sum_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nc2sum_v0_tryfn_assign_after', '');
        Observer.Expect('nc2sum_v0_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key that is not clustered, beside a clustered key of one field with SumIndexFields (RR.Field(2)); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_SecondBesideSum_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKY NC Second Sum Row");
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nc2sum_v0_tryfn_value', Ok);
        Observer.Observe('nc2sum_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nc2sum_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('nc2sum_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nc2sum_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nc2sum_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('nc2sum_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nc2sum_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nc2sum_v0_tryfn_value_after', '');
        Observer.Expect('nc2sum_v0_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key that is not clustered, beside a clustered key of one field with SumIndexFields (RR.Field(2)); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_SecondBesideSum_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY NC Second Sum Row");
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('nc2sum_v0_aserr_assign');
        Observer.Observe('nc2sum_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nc2sum_v0_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nc2sum_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nc2sum_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('nc2sum_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nc2sum_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nc2sum_v0_aserr_assign_after', '');
        Observer.Expect('nc2sum_v0_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key that is not clustered, beside a clustered key of one field with SumIndexFields (RR.Field(2)); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_SecondBesideSum_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY NC Second Sum Row");
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('nc2sum_v0_aserr_value');
        Observer.Observe('nc2sum_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nc2sum_v0_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nc2sum_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nc2sum_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('nc2sum_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nc2sum_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nc2sum_v0_aserr_value_after', '');
        Observer.Expect('nc2sum_v0_aserr_value_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key that is not clustered, beside a clustered key of one field with SumIndexFields (RR.Field(2)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_SecondBesideSum_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKY NC Second Sum Row");
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nc2sum_v1_tryfn_assign', Ok);
        Observer.Observe('nc2sum_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nc2sum_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('nc2sum_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nc2sum_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nc2sum_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('nc2sum_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nc2sum_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nc2sum_v1_tryfn_assign_after', '');
        Observer.Expect('nc2sum_v1_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key that is not clustered, beside a clustered key of one field with SumIndexFields (RR.Field(2)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_SecondBesideSum_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKY NC Second Sum Row");
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nc2sum_v1_tryfn_value', Ok);
        Observer.Observe('nc2sum_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nc2sum_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('nc2sum_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nc2sum_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nc2sum_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('nc2sum_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nc2sum_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nc2sum_v1_tryfn_value_after', '');
        Observer.Expect('nc2sum_v1_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key that is not clustered, beside a clustered key of one field with SumIndexFields (RR.Field(2)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_SecondBesideSum_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY NC Second Sum Row");
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('nc2sum_v1_aserr_assign');
        Observer.Observe('nc2sum_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nc2sum_v1_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nc2sum_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nc2sum_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('nc2sum_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nc2sum_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nc2sum_v1_aserr_assign_after', '');
        Observer.Expect('nc2sum_v1_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key that is not clustered, beside a clustered key of one field with SumIndexFields (RR.Field(2)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_SecondBesideSum_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY NC Second Sum Row");
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('nc2sum_v1_aserr_value');
        Observer.Observe('nc2sum_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nc2sum_v1_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nc2sum_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nc2sum_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('nc2sum_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nc2sum_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nc2sum_v1_aserr_value_after', '');
        Observer.Expect('nc2sum_v1_aserr_value_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key that is not clustered, beside a clustered key of one field with SumIndexFields (RR.Field(2)); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_SecondBesideSum_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FKY NC Second Sum Row");
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nc2sum_v31_tryfn_assign', Ok);
        Observer.Observe('nc2sum_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nc2sum_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('nc2sum_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nc2sum_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nc2sum_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('nc2sum_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nc2sum_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nc2sum_v31_tryfn_assign_after', '');
        Observer.Expect('nc2sum_v31_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key that is not clustered, beside a clustered key of one field with SumIndexFields (RR.Field(2)); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_SecondBesideSum_31_TryFunction_Value()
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
        RR.Open(Database::"LT FKY NC Second Sum Row");
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nc2sum_v31_tryfn_value', Ok);
        Observer.Observe('nc2sum_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nc2sum_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('nc2sum_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nc2sum_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nc2sum_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('nc2sum_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nc2sum_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nc2sum_v31_tryfn_value_after', '');
        Observer.Expect('nc2sum_v31_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key that is not clustered, beside a clustered key of one field with SumIndexFields (RR.Field(2)); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_SecondBesideSum_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY NC Second Sum Row");
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('nc2sum_v31_aserr_assign');
        Observer.Observe('nc2sum_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nc2sum_v31_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nc2sum_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nc2sum_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('nc2sum_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nc2sum_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nc2sum_v31_aserr_assign_after', '');
        Observer.Expect('nc2sum_v31_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key that is not clustered, beside a clustered key of one field with SumIndexFields (RR.Field(2)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_SecondBesideSum_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY NC Second Sum Row");
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('nc2sum_v31_aserr_value');
        Observer.Observe('nc2sum_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nc2sum_v31_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nc2sum_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nc2sum_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('nc2sum_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nc2sum_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nc2sum_v31_aserr_value_after', '');
        Observer.Expect('nc2sum_v31_aserr_value_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with one Integer field (RR.Field(1)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_SumInteger_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKY Sum Integer Row");
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'sumint_v0_tryfn_assign', Ok);
        Observer.Observe('sumint_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumint_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('sumint_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('sumint_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumint_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumint_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumint_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('sumint_v0_tryfn_assign_after', '');
        Observer.Expect('sumint_v0_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with one Integer field (RR.Field(1)); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_SumInteger_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKY Sum Integer Row");
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'sumint_v0_tryfn_value', Ok);
        Observer.Observe('sumint_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumint_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('sumint_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('sumint_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumint_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumint_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumint_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('sumint_v0_tryfn_value_after', '');
        Observer.Expect('sumint_v0_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with one Integer field (RR.Field(1)); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_SumInteger_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Sum Integer Row");
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('sumint_v0_aserr_assign');
        Observer.Observe('sumint_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumint_v0_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('sumint_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumint_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumint_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumint_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('sumint_v0_aserr_assign_after', '');
        Observer.Expect('sumint_v0_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with one Integer field (RR.Field(1)); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_SumInteger_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Sum Integer Row");
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('sumint_v0_aserr_value');
        Observer.Observe('sumint_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumint_v0_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('sumint_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumint_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumint_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumint_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('sumint_v0_aserr_value_after', '');
        Observer.Expect('sumint_v0_aserr_value_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with one Integer field (RR.Field(1)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_SumInteger_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKY Sum Integer Row");
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'sumint_v1_tryfn_assign', Ok);
        Observer.Observe('sumint_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumint_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('sumint_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('sumint_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumint_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumint_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumint_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('sumint_v1_tryfn_assign_after', '');
        Observer.Expect('sumint_v1_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with one Integer field (RR.Field(1)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_SumInteger_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKY Sum Integer Row");
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'sumint_v1_tryfn_value', Ok);
        Observer.Observe('sumint_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumint_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('sumint_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('sumint_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumint_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumint_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumint_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('sumint_v1_tryfn_value_after', '');
        Observer.Expect('sumint_v1_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with one Integer field (RR.Field(1)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_SumInteger_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Sum Integer Row");
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('sumint_v1_aserr_assign');
        Observer.Observe('sumint_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumint_v1_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('sumint_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumint_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumint_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumint_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('sumint_v1_aserr_assign_after', '');
        Observer.Expect('sumint_v1_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with one Integer field (RR.Field(1)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_SumInteger_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Sum Integer Row");
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('sumint_v1_aserr_value');
        Observer.Observe('sumint_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumint_v1_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('sumint_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumint_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumint_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumint_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('sumint_v1_aserr_value_after', '');
        Observer.Expect('sumint_v1_aserr_value_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with one Integer field (RR.Field(1)); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_SumInteger_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FKY Sum Integer Row");
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'sumint_v31_tryfn_assign', Ok);
        Observer.Observe('sumint_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumint_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('sumint_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('sumint_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumint_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumint_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumint_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('sumint_v31_tryfn_assign_after', '');
        Observer.Expect('sumint_v31_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with one Integer field (RR.Field(1)); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_SumInteger_31_TryFunction_Value()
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
        RR.Open(Database::"LT FKY Sum Integer Row");
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'sumint_v31_tryfn_value', Ok);
        Observer.Observe('sumint_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumint_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('sumint_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('sumint_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumint_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumint_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumint_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('sumint_v31_tryfn_value_after', '');
        Observer.Expect('sumint_v31_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with one Integer field (RR.Field(1)); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_SumInteger_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Sum Integer Row");
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('sumint_v31_aserr_assign');
        Observer.Observe('sumint_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumint_v31_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('sumint_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumint_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumint_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumint_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('sumint_v31_aserr_assign_after', '');
        Observer.Expect('sumint_v31_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with one Integer field (RR.Field(1)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_SumInteger_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Sum Integer Row");
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('sumint_v31_aserr_value');
        Observer.Observe('sumint_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumint_v31_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('sumint_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumint_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumint_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumint_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('sumint_v31_aserr_value_after', '');
        Observer.Expect('sumint_v31_aserr_value_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with two Integer fields (RR.Field(1)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_SumTwoIntegers_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKY Sum Two Integers Row");
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'sumint2_v0_tryfn_assign', Ok);
        Observer.Observe('sumint2_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumint2_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('sumint2_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('sumint2_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumint2_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumint2_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumint2_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('sumint2_v0_tryfn_assign_after', '');
        Observer.Expect('sumint2_v0_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with two Integer fields (RR.Field(1)); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_SumTwoIntegers_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKY Sum Two Integers Row");
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'sumint2_v0_tryfn_value', Ok);
        Observer.Observe('sumint2_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumint2_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('sumint2_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('sumint2_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumint2_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumint2_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumint2_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('sumint2_v0_tryfn_value_after', '');
        Observer.Expect('sumint2_v0_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with two Integer fields (RR.Field(1)); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_SumTwoIntegers_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Sum Two Integers Row");
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('sumint2_v0_aserr_assign');
        Observer.Observe('sumint2_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumint2_v0_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('sumint2_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumint2_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumint2_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumint2_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('sumint2_v0_aserr_assign_after', '');
        Observer.Expect('sumint2_v0_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with two Integer fields (RR.Field(1)); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_SumTwoIntegers_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Sum Two Integers Row");
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('sumint2_v0_aserr_value');
        Observer.Observe('sumint2_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumint2_v0_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('sumint2_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumint2_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumint2_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumint2_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('sumint2_v0_aserr_value_after', '');
        Observer.Expect('sumint2_v0_aserr_value_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with two Integer fields (RR.Field(1)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_SumTwoIntegers_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKY Sum Two Integers Row");
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'sumint2_v1_tryfn_assign', Ok);
        Observer.Observe('sumint2_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumint2_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('sumint2_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('sumint2_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumint2_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumint2_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumint2_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('sumint2_v1_tryfn_assign_after', '');
        Observer.Expect('sumint2_v1_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with two Integer fields (RR.Field(1)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_SumTwoIntegers_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKY Sum Two Integers Row");
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'sumint2_v1_tryfn_value', Ok);
        Observer.Observe('sumint2_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumint2_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('sumint2_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('sumint2_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumint2_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumint2_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumint2_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('sumint2_v1_tryfn_value_after', '');
        Observer.Expect('sumint2_v1_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with two Integer fields (RR.Field(1)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_SumTwoIntegers_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Sum Two Integers Row");
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('sumint2_v1_aserr_assign');
        Observer.Observe('sumint2_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumint2_v1_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('sumint2_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumint2_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumint2_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumint2_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('sumint2_v1_aserr_assign_after', '');
        Observer.Expect('sumint2_v1_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with two Integer fields (RR.Field(1)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_SumTwoIntegers_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Sum Two Integers Row");
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('sumint2_v1_aserr_value');
        Observer.Observe('sumint2_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumint2_v1_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('sumint2_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumint2_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumint2_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumint2_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('sumint2_v1_aserr_value_after', '');
        Observer.Expect('sumint2_v1_aserr_value_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with two Integer fields (RR.Field(1)); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_SumTwoIntegers_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FKY Sum Two Integers Row");
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'sumint2_v31_tryfn_assign', Ok);
        Observer.Observe('sumint2_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumint2_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('sumint2_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('sumint2_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumint2_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumint2_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumint2_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('sumint2_v31_tryfn_assign_after', '');
        Observer.Expect('sumint2_v31_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with two Integer fields (RR.Field(1)); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_SumTwoIntegers_31_TryFunction_Value()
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
        RR.Open(Database::"LT FKY Sum Two Integers Row");
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'sumint2_v31_tryfn_value', Ok);
        Observer.Observe('sumint2_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumint2_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('sumint2_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('sumint2_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumint2_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumint2_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumint2_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('sumint2_v31_tryfn_value_after', '');
        Observer.Expect('sumint2_v31_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with two Integer fields (RR.Field(1)); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_SumTwoIntegers_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Sum Two Integers Row");
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('sumint2_v31_aserr_assign');
        Observer.Observe('sumint2_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumint2_v31_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('sumint2_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumint2_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumint2_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumint2_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('sumint2_v31_aserr_assign_after', '');
        Observer.Expect('sumint2_v31_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with two Integer fields (RR.Field(1)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_SumTwoIntegers_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Sum Two Integers Row");
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('sumint2_v31_aserr_value');
        Observer.Observe('sumint2_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumint2_v31_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('sumint2_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumint2_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumint2_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumint2_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('sumint2_v31_aserr_value_after', '');
        Observer.Expect('sumint2_v31_aserr_value_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with three Integer fields (RR.Field(1)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_SumThreeIntegers_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKY Sum Three Integers Row");
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'sumint3_v0_tryfn_assign', Ok);
        Observer.Observe('sumint3_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumint3_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('sumint3_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('sumint3_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumint3_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumint3_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumint3_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('sumint3_v0_tryfn_assign_after', '');
        Observer.Expect('sumint3_v0_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with three Integer fields (RR.Field(1)); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_SumThreeIntegers_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKY Sum Three Integers Row");
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'sumint3_v0_tryfn_value', Ok);
        Observer.Observe('sumint3_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumint3_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('sumint3_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('sumint3_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumint3_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumint3_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumint3_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('sumint3_v0_tryfn_value_after', '');
        Observer.Expect('sumint3_v0_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with three Integer fields (RR.Field(1)); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_SumThreeIntegers_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Sum Three Integers Row");
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('sumint3_v0_aserr_assign');
        Observer.Observe('sumint3_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumint3_v0_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('sumint3_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumint3_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumint3_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumint3_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('sumint3_v0_aserr_assign_after', '');
        Observer.Expect('sumint3_v0_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with three Integer fields (RR.Field(1)); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_SumThreeIntegers_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Sum Three Integers Row");
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('sumint3_v0_aserr_value');
        Observer.Observe('sumint3_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumint3_v0_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('sumint3_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumint3_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumint3_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumint3_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('sumint3_v0_aserr_value_after', '');
        Observer.Expect('sumint3_v0_aserr_value_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with three Integer fields (RR.Field(1)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_SumThreeIntegers_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKY Sum Three Integers Row");
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'sumint3_v1_tryfn_assign', Ok);
        Observer.Observe('sumint3_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumint3_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('sumint3_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('sumint3_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumint3_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumint3_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumint3_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('sumint3_v1_tryfn_assign_after', '');
        Observer.Expect('sumint3_v1_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with three Integer fields (RR.Field(1)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_SumThreeIntegers_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKY Sum Three Integers Row");
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'sumint3_v1_tryfn_value', Ok);
        Observer.Observe('sumint3_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumint3_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('sumint3_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('sumint3_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumint3_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumint3_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumint3_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('sumint3_v1_tryfn_value_after', '');
        Observer.Expect('sumint3_v1_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with three Integer fields (RR.Field(1)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_SumThreeIntegers_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Sum Three Integers Row");
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('sumint3_v1_aserr_assign');
        Observer.Observe('sumint3_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumint3_v1_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('sumint3_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumint3_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumint3_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumint3_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('sumint3_v1_aserr_assign_after', '');
        Observer.Expect('sumint3_v1_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with three Integer fields (RR.Field(1)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_SumThreeIntegers_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Sum Three Integers Row");
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('sumint3_v1_aserr_value');
        Observer.Observe('sumint3_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumint3_v1_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('sumint3_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumint3_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumint3_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumint3_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('sumint3_v1_aserr_value_after', '');
        Observer.Expect('sumint3_v1_aserr_value_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with three Integer fields (RR.Field(1)); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_SumThreeIntegers_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FKY Sum Three Integers Row");
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'sumint3_v31_tryfn_assign', Ok);
        Observer.Observe('sumint3_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumint3_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('sumint3_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('sumint3_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumint3_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumint3_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumint3_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('sumint3_v31_tryfn_assign_after', '');
        Observer.Expect('sumint3_v31_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with three Integer fields (RR.Field(1)); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_SumThreeIntegers_31_TryFunction_Value()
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
        RR.Open(Database::"LT FKY Sum Three Integers Row");
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'sumint3_v31_tryfn_value', Ok);
        Observer.Observe('sumint3_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumint3_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('sumint3_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('sumint3_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumint3_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumint3_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumint3_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('sumint3_v31_tryfn_value_after', '');
        Observer.Expect('sumint3_v31_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with three Integer fields (RR.Field(1)); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_SumThreeIntegers_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Sum Three Integers Row");
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('sumint3_v31_aserr_assign');
        Observer.Observe('sumint3_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumint3_v31_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('sumint3_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumint3_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumint3_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumint3_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('sumint3_v31_aserr_assign_after', '');
        Observer.Expect('sumint3_v31_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with three Integer fields (RR.Field(1)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_SumThreeIntegers_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Sum Three Integers Row");
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('sumint3_v31_aserr_value');
        Observer.Observe('sumint3_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumint3_v31_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('sumint3_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumint3_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumint3_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumint3_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('sumint3_v31_aserr_value_after', '');
        Observer.Expect('sumint3_v31_aserr_value_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with one BigInteger field (RR.Field(1)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_SumBigInteger_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKY Sum BigInteger Row");
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'sumbig_v0_tryfn_assign', Ok);
        Observer.Observe('sumbig_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumbig_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('sumbig_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('sumbig_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumbig_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumbig_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumbig_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('sumbig_v0_tryfn_assign_after', '');
        Observer.Expect('sumbig_v0_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with one BigInteger field (RR.Field(1)); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_SumBigInteger_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKY Sum BigInteger Row");
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'sumbig_v0_tryfn_value', Ok);
        Observer.Observe('sumbig_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumbig_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('sumbig_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('sumbig_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumbig_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumbig_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumbig_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('sumbig_v0_tryfn_value_after', '');
        Observer.Expect('sumbig_v0_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with one BigInteger field (RR.Field(1)); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_SumBigInteger_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Sum BigInteger Row");
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('sumbig_v0_aserr_assign');
        Observer.Observe('sumbig_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumbig_v0_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('sumbig_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumbig_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumbig_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumbig_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('sumbig_v0_aserr_assign_after', '');
        Observer.Expect('sumbig_v0_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with one BigInteger field (RR.Field(1)); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_SumBigInteger_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Sum BigInteger Row");
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('sumbig_v0_aserr_value');
        Observer.Observe('sumbig_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumbig_v0_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('sumbig_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumbig_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumbig_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumbig_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('sumbig_v0_aserr_value_after', '');
        Observer.Expect('sumbig_v0_aserr_value_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with one BigInteger field (RR.Field(1)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_SumBigInteger_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKY Sum BigInteger Row");
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'sumbig_v1_tryfn_assign', Ok);
        Observer.Observe('sumbig_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumbig_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('sumbig_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('sumbig_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumbig_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumbig_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumbig_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('sumbig_v1_tryfn_assign_after', '');
        Observer.Expect('sumbig_v1_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with one BigInteger field (RR.Field(1)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_SumBigInteger_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKY Sum BigInteger Row");
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'sumbig_v1_tryfn_value', Ok);
        Observer.Observe('sumbig_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumbig_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('sumbig_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('sumbig_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumbig_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumbig_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumbig_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('sumbig_v1_tryfn_value_after', '');
        Observer.Expect('sumbig_v1_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with one BigInteger field (RR.Field(1)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_SumBigInteger_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Sum BigInteger Row");
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('sumbig_v1_aserr_assign');
        Observer.Observe('sumbig_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumbig_v1_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('sumbig_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumbig_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumbig_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumbig_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('sumbig_v1_aserr_assign_after', '');
        Observer.Expect('sumbig_v1_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with one BigInteger field (RR.Field(1)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_SumBigInteger_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Sum BigInteger Row");
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('sumbig_v1_aserr_value');
        Observer.Observe('sumbig_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumbig_v1_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('sumbig_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumbig_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumbig_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumbig_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('sumbig_v1_aserr_value_after', '');
        Observer.Expect('sumbig_v1_aserr_value_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with one BigInteger field (RR.Field(1)); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_SumBigInteger_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FKY Sum BigInteger Row");
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'sumbig_v31_tryfn_assign', Ok);
        Observer.Observe('sumbig_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumbig_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('sumbig_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('sumbig_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumbig_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumbig_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumbig_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('sumbig_v31_tryfn_assign_after', '');
        Observer.Expect('sumbig_v31_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with one BigInteger field (RR.Field(1)); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_SumBigInteger_31_TryFunction_Value()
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
        RR.Open(Database::"LT FKY Sum BigInteger Row");
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'sumbig_v31_tryfn_value', Ok);
        Observer.Observe('sumbig_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumbig_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('sumbig_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('sumbig_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumbig_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumbig_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumbig_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('sumbig_v31_tryfn_value_after', '');
        Observer.Expect('sumbig_v31_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with one BigInteger field (RR.Field(1)); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_SumBigInteger_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Sum BigInteger Row");
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('sumbig_v31_aserr_assign');
        Observer.Observe('sumbig_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumbig_v31_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('sumbig_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumbig_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumbig_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumbig_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('sumbig_v31_aserr_assign_after', '');
        Observer.Expect('sumbig_v31_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with one BigInteger field (RR.Field(1)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_SumBigInteger_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Sum BigInteger Row");
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('sumbig_v31_aserr_value');
        Observer.Observe('sumbig_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumbig_v31_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('sumbig_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumbig_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumbig_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumbig_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('sumbig_v31_aserr_value_after', '');
        Observer.Expect('sumbig_v31_aserr_value_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with one Duration field (RR.Field(1)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_SumDuration_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKY Sum Duration Row");
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'sumdur_v0_tryfn_assign', Ok);
        Observer.Observe('sumdur_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumdur_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('sumdur_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('sumdur_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumdur_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumdur_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumdur_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('sumdur_v0_tryfn_assign_after', '');
        Observer.Expect('sumdur_v0_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with one Duration field (RR.Field(1)); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_SumDuration_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKY Sum Duration Row");
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'sumdur_v0_tryfn_value', Ok);
        Observer.Observe('sumdur_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumdur_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('sumdur_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('sumdur_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumdur_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumdur_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumdur_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('sumdur_v0_tryfn_value_after', '');
        Observer.Expect('sumdur_v0_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with one Duration field (RR.Field(1)); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_SumDuration_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Sum Duration Row");
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('sumdur_v0_aserr_assign');
        Observer.Observe('sumdur_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumdur_v0_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('sumdur_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumdur_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumdur_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumdur_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('sumdur_v0_aserr_assign_after', '');
        Observer.Expect('sumdur_v0_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with one Duration field (RR.Field(1)); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_SumDuration_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Sum Duration Row");
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('sumdur_v0_aserr_value');
        Observer.Observe('sumdur_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumdur_v0_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('sumdur_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumdur_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumdur_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumdur_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('sumdur_v0_aserr_value_after', '');
        Observer.Expect('sumdur_v0_aserr_value_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with one Duration field (RR.Field(1)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_SumDuration_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKY Sum Duration Row");
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'sumdur_v1_tryfn_assign', Ok);
        Observer.Observe('sumdur_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumdur_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('sumdur_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('sumdur_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumdur_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumdur_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumdur_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('sumdur_v1_tryfn_assign_after', '');
        Observer.Expect('sumdur_v1_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with one Duration field (RR.Field(1)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_SumDuration_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKY Sum Duration Row");
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'sumdur_v1_tryfn_value', Ok);
        Observer.Observe('sumdur_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumdur_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('sumdur_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('sumdur_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumdur_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumdur_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumdur_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('sumdur_v1_tryfn_value_after', '');
        Observer.Expect('sumdur_v1_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with one Duration field (RR.Field(1)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_SumDuration_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Sum Duration Row");
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('sumdur_v1_aserr_assign');
        Observer.Observe('sumdur_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumdur_v1_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('sumdur_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumdur_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumdur_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumdur_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('sumdur_v1_aserr_assign_after', '');
        Observer.Expect('sumdur_v1_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with one Duration field (RR.Field(1)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_SumDuration_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Sum Duration Row");
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('sumdur_v1_aserr_value');
        Observer.Observe('sumdur_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumdur_v1_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('sumdur_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumdur_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumdur_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumdur_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('sumdur_v1_aserr_value_after', '');
        Observer.Expect('sumdur_v1_aserr_value_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with one Duration field (RR.Field(1)); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_SumDuration_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FKY Sum Duration Row");
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'sumdur_v31_tryfn_assign', Ok);
        Observer.Observe('sumdur_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumdur_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('sumdur_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('sumdur_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumdur_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumdur_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumdur_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('sumdur_v31_tryfn_assign_after', '');
        Observer.Expect('sumdur_v31_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with one Duration field (RR.Field(1)); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_SumDuration_31_TryFunction_Value()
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
        RR.Open(Database::"LT FKY Sum Duration Row");
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'sumdur_v31_tryfn_value', Ok);
        Observer.Observe('sumdur_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumdur_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('sumdur_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('sumdur_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumdur_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumdur_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumdur_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('sumdur_v31_tryfn_value_after', '');
        Observer.Expect('sumdur_v31_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with one Duration field (RR.Field(1)); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_SumDuration_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Sum Duration Row");
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('sumdur_v31_aserr_assign');
        Observer.Observe('sumdur_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumdur_v31_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('sumdur_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumdur_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumdur_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumdur_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('sumdur_v31_aserr_assign_after', '');
        Observer.Expect('sumdur_v31_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // SumIndexFields with one Duration field (RR.Field(1)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_SumDuration_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Sum Duration Row");
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('sumdur_v31_aserr_value');
        Observer.Observe('sumdur_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('sumdur_v31_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('sumdur_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumdur_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('sumdur_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumdur_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('sumdur_v31_aserr_value_after', '');
        Observer.Expect('sumdur_v31_aserr_value_count', '0');
        Observer.Verify();
    end;

    // Alone in a primary key without a property (RR.Field(1)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PlainAlone_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKY Plain Row");
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'plain1_v0_tryfn_assign', Ok);
        Observer.Observe('plain1_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('plain1_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('plain1_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('plain1_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('plain1_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('plain1_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('plain1_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('plain1_v0_tryfn_assign_after', '');
        Observer.Expect('plain1_v0_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // Alone in a primary key without a property (RR.Field(1)); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PlainAlone_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKY Plain Row");
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'plain1_v0_tryfn_value', Ok);
        Observer.Observe('plain1_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('plain1_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('plain1_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('plain1_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('plain1_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('plain1_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('plain1_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('plain1_v0_tryfn_value_after', '');
        Observer.Expect('plain1_v0_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // Alone in a primary key without a property (RR.Field(1)); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PlainAlone_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Plain Row");
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('plain1_v0_aserr_assign');
        Observer.Observe('plain1_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('plain1_v0_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('plain1_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('plain1_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('plain1_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('plain1_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('plain1_v0_aserr_assign_after', '');
        Observer.Expect('plain1_v0_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // Alone in a primary key without a property (RR.Field(1)); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PlainAlone_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Plain Row");
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('plain1_v0_aserr_value');
        Observer.Observe('plain1_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('plain1_v0_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('plain1_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('plain1_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('plain1_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('plain1_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('plain1_v0_aserr_value_after', '');
        Observer.Expect('plain1_v0_aserr_value_count', '0');
        Observer.Verify();
    end;

    // Alone in a primary key without a property (RR.Field(1)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PlainAlone_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKY Plain Row");
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'plain1_v1_tryfn_assign', Ok);
        Observer.Observe('plain1_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('plain1_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('plain1_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('plain1_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('plain1_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('plain1_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('plain1_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('plain1_v1_tryfn_assign_after', '');
        Observer.Expect('plain1_v1_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // Alone in a primary key without a property (RR.Field(1)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PlainAlone_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKY Plain Row");
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'plain1_v1_tryfn_value', Ok);
        Observer.Observe('plain1_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('plain1_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('plain1_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('plain1_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('plain1_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('plain1_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('plain1_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('plain1_v1_tryfn_value_after', '');
        Observer.Expect('plain1_v1_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // Alone in a primary key without a property (RR.Field(1)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PlainAlone_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Plain Row");
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('plain1_v1_aserr_assign');
        Observer.Observe('plain1_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('plain1_v1_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('plain1_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('plain1_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('plain1_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('plain1_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('plain1_v1_aserr_assign_after', '');
        Observer.Expect('plain1_v1_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // Alone in a primary key without a property (RR.Field(1)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PlainAlone_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Plain Row");
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('plain1_v1_aserr_value');
        Observer.Observe('plain1_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('plain1_v1_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('plain1_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('plain1_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('plain1_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('plain1_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('plain1_v1_aserr_value_after', '');
        Observer.Expect('plain1_v1_aserr_value_count', '0');
        Observer.Verify();
    end;

    // Alone in a primary key without a property (RR.Field(1)); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PlainAlone_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FKY Plain Row");
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'plain1_v31_tryfn_assign', Ok);
        Observer.Observe('plain1_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('plain1_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('plain1_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('plain1_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('plain1_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('plain1_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('plain1_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('plain1_v31_tryfn_assign_after', '');
        Observer.Expect('plain1_v31_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // Alone in a primary key without a property (RR.Field(1)); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PlainAlone_31_TryFunction_Value()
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
        RR.Open(Database::"LT FKY Plain Row");
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'plain1_v31_tryfn_value', Ok);
        Observer.Observe('plain1_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('plain1_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('plain1_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('plain1_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('plain1_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('plain1_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('plain1_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('plain1_v31_tryfn_value_after', '');
        Observer.Expect('plain1_v31_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // Alone in a primary key without a property (RR.Field(1)); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PlainAlone_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Plain Row");
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('plain1_v31_aserr_assign');
        Observer.Observe('plain1_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('plain1_v31_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('plain1_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('plain1_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('plain1_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('plain1_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('plain1_v31_aserr_assign_after', '');
        Observer.Expect('plain1_v31_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // Alone in a primary key without a property (RR.Field(1)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PlainAlone_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Plain Row");
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('plain1_v31_aserr_value');
        Observer.Observe('plain1_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('plain1_v31_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('plain1_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('plain1_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('plain1_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('plain1_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('plain1_v31_aserr_value_after', '');
        Observer.Expect('plain1_v31_aserr_value_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key without a property (RR.Field(2)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PlainSecond_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKY Plain Second Row");
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'plain2_v0_tryfn_assign', Ok);
        Observer.Observe('plain2_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('plain2_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('plain2_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('plain2_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('plain2_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('plain2_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('plain2_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('plain2_v0_tryfn_assign_after', '');
        Observer.Expect('plain2_v0_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key without a property (RR.Field(2)); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PlainSecond_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKY Plain Second Row");
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'plain2_v0_tryfn_value', Ok);
        Observer.Observe('plain2_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('plain2_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('plain2_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('plain2_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('plain2_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('plain2_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('plain2_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('plain2_v0_tryfn_value_after', '');
        Observer.Expect('plain2_v0_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key without a property (RR.Field(2)); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PlainSecond_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Plain Second Row");
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('plain2_v0_aserr_assign');
        Observer.Observe('plain2_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('plain2_v0_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('plain2_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('plain2_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('plain2_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('plain2_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('plain2_v0_aserr_assign_after', '');
        Observer.Expect('plain2_v0_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key without a property (RR.Field(2)); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PlainSecond_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKY Plain Second Row");
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('plain2_v0_aserr_value');
        Observer.Observe('plain2_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('plain2_v0_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('plain2_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('plain2_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('plain2_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('plain2_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('plain2_v0_aserr_value_after', '');
        Observer.Expect('plain2_v0_aserr_value_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key without a property (RR.Field(2)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PlainSecond_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKY Plain Second Row");
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'plain2_v1_tryfn_assign', Ok);
        Observer.Observe('plain2_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('plain2_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('plain2_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('plain2_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('plain2_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('plain2_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('plain2_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('plain2_v1_tryfn_assign_after', '');
        Observer.Expect('plain2_v1_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key without a property (RR.Field(2)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PlainSecond_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKY Plain Second Row");
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'plain2_v1_tryfn_value', Ok);
        Observer.Observe('plain2_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('plain2_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('plain2_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('plain2_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('plain2_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('plain2_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('plain2_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('plain2_v1_tryfn_value_after', '');
        Observer.Expect('plain2_v1_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key without a property (RR.Field(2)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PlainSecond_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Plain Second Row");
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('plain2_v1_aserr_assign');
        Observer.Observe('plain2_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('plain2_v1_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('plain2_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('plain2_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('plain2_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('plain2_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('plain2_v1_aserr_assign_after', '');
        Observer.Expect('plain2_v1_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key without a property (RR.Field(2)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PlainSecond_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKY Plain Second Row");
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('plain2_v1_aserr_value');
        Observer.Observe('plain2_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('plain2_v1_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('plain2_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('plain2_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('plain2_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('plain2_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('plain2_v1_aserr_value_after', '');
        Observer.Expect('plain2_v1_aserr_value_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key without a property (RR.Field(2)); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PlainSecond_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FKY Plain Second Row");
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'plain2_v31_tryfn_assign', Ok);
        Observer.Observe('plain2_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('plain2_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('plain2_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('plain2_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('plain2_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('plain2_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('plain2_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('plain2_v31_tryfn_assign_after', '');
        Observer.Expect('plain2_v31_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key without a property (RR.Field(2)); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PlainSecond_31_TryFunction_Value()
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
        RR.Open(Database::"LT FKY Plain Second Row");
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'plain2_v31_tryfn_value', Ok);
        Observer.Observe('plain2_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('plain2_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('plain2_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('plain2_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('plain2_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('plain2_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('plain2_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('plain2_v31_tryfn_value_after', '');
        Observer.Expect('plain2_v31_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key without a property (RR.Field(2)); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PlainSecond_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Plain Second Row");
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('plain2_v31_aserr_assign');
        Observer.Observe('plain2_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('plain2_v31_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('plain2_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('plain2_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('plain2_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('plain2_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('plain2_v31_aserr_assign_after', '');
        Observer.Expect('plain2_v31_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key without a property (RR.Field(2)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PlainSecond_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKY Plain Second Row");
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('plain2_v31_aserr_value');
        Observer.Observe('plain2_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('plain2_v31_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('plain2_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('plain2_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49407839671 on 27.5
        Observer.Expect('plain2_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('plain2_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('plain2_v31_aserr_value_after', '');
        Observer.Expect('plain2_v31_aserr_value_count', '0');
        Observer.Verify();
    end;
}
