// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-value-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 79452 "LT FKX Shape Row" and 79453 to 79462, one per key shape; test codeunit 79452
// local object: the keys of the tables are what the tests measure.
// Probe (AL Runner issue 9264, AL Runner pull request 10784): a typed Integer of 0, 1 or 31 written through RR.Field(n) into a Date
//   field that is in a key, for the key shapes that FvcIntegerIntoSecondaryKeyDate.al (corpus pull request 2219) and
//   FvcIntegerIntoDateKeyPositions.al, FvcIntegerIntoDateKeyShapes.al and FvcIntegerIntoPrimaryKeyDate.al (2220) do not have.
//   Measured by this pull request's CI run 49480835092 on 27.5, 28.5 and 29.0; the readings are asserted verbatim.
//   Finding: no key shape changes the answer those files pin. Every TryFunction returns false (No), the field stays blank ('') and
//   the tables of the cells that read _count stay empty (0):
//     BC 28.5 and 29.0: 'The format of the Date '<n>' does not match your device's date settings.\\Make sure that the day, month,
//       and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the
//       format 'yyyy-mm-dd'.' (Evaluate:Conversion), <n> the value written
//     BC 27.5 (#else): 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.' (Conversion)
//   Only the text and code lines are version-guarded; 28.5 and 29.0 agree on every reading.
//   Cells, each a Date field on a fresh RR.Open of the empty, non-temporary table; <key> in brackets:
//   In tables of their own:
//     PrimaryFirstOfThree (pk3first): table 79453, RR.Field(1). First in a primary key of three fields
//     PrimarySecondOfThree (pk3second): table 79454, RR.Field(2). Second in a primary key of three fields
//     PrimaryThirdOfThree (pk3third): table 79455, RR.Field(3). Third in a primary key of three fields
//     PrimaryThirdOfFour (pk4third): table 79456, RR.Field(3). Third in a primary key of four fields
//     PrimaryFirstAndKey (pkfirstkey): table 79457, RR.Field(1). First in the primary key and alone in a secondary key
//     PrimaryFirstAndLongKey (pkfirstlong): table 79458, RR.Field(1). First in the primary key and second in a secondary key
//     ClusteredKey (clustkey): table 79459, RR.Field(2). Alone in a clustered secondary key
//     NonClusteredSecond (nonclustsecond): table 79460, RR.Field(2). Second in a primary key that is not clustered
//     PrimarySumIndexFields (pksum): table 79461, RR.Field(1). The primary key has SumIndexFields
//     PrimaryNoSiftIndex (pknosift): table 79462, RR.Field(1). The primary key has MaintainSiftIndex = false
//   In table 79452, each a field of its own in one key only:
//     FirstOfFour (four1): RR.Field(7). First in a secondary key of four fields
//     SecondOfFour (four2): RR.Field(8). Second in a secondary key of four fields
//     FourthOfFour (four4): RR.Field(9). Fourth in a secondary key of four fields
//     FirstOfFive (five1): RR.Field(10). First in a secondary key of five fields
//     ThirdOfFive (five3): RR.Field(11). Third in a secondary key of five fields
//     FifthOfFive (five5): RR.Field(12). Fifth in a secondary key of five fields
//     DisabledUnique (offuniq): RR.Field(13). Key with Enabled = false and Unique = true
//     DisabledSum (offsum): RR.Field(14). Key with Enabled = false and SumIndexFields
//     DisabledPending (offpend): RR.Field(15). Key with Enabled = false and ObsoleteState = Pending
//     NoSqlIndexSum (nosqlsum): RR.Field(16). Key with MaintainSqlIndex = false and SumIndexFields
//     IncludedSum (inclsum): RR.Field(17). Key with IncludedFields and SumIndexFields
//     IncludedNoSqlIndex (inclnosql): RR.Field(18). Key with IncludedFields and MaintainSqlIndex = false
//     IncludedSecondOfTwo (inclmulti): RR.Field(19). Second in a secondary key of two fields with IncludedFields
//     Control (control): RR.Field(20). Second in a secondary key of three fields, value 1 only. Corpus pull request 2220 measured this shape
//       (SecondOfThree), so it shows that this file reads the same way.
//   A property pair or a property on the primary key is here only when Microsoft's Base Application or this corpus already ships it.
//   Tests Write_<Cell>_<n>_<Frame>_<Form>: n is the value of the typed Integer X; Frame is TryFunction (Ok := TryAssign(FR, X) or
//   TryValue(FR, X); reading _try) or AssertError (a lone asserterror in the test method); Form is Assign (FR.Value := X) or Value
//   (FR.Value(X)). The reading keys start with <key>_v<n>_<frame>_<form>: |text and |code (ObserveError; 'none' for both when the
//   TryFunction returned true) and _after (Format(FR.Value, 0, 9) after the write).
//   Each cell has six writes: 1 in both frames and both forms, 0 as TryFunction_Assign, 31 as AssertError_Value. The other six
//   crossings of value, frame and form are left out: none of the 316 write cells of corpus pull request 2220 depends on them.
//   The cells in tables of their own also read _count (RR.Count() after the write; 0 in every cell).
//   KeyList_<Cell> reads how BC lists the keys: _keycount and _key<i> (field names and Active()). Measured: the declared order, then
//   $systemId; Active() is No for a key with Enabled = false and Yes for every other one.
//   Not measured: Unique with IncludedFields, SumIndexFields or Clustered, and three or more properties at once; Unique, SqlIndex or
//   IncludedFields on a primary key; a property on a key of three or more fields; Removed keys; the third field of a key of four and
//   the second and fourth of a key of five; the other positions in a primary key of four fields; a clustered secondary key of several
//   fields; RR.KeyIndex routes and record states in these shapes (FvcIntegerIntoPrimaryKeyDateRoutes.al has them for other shapes);
//   temporary tables; values other than 0, 1 and 31; FR.Validate.
// BC versions: 27, 28, 29 by CI
table 79452 "LT FKX Shape Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; N; Integer) { }
        field(3; M; Integer) { }
        field(4; K; Integer) { }
        field(5; L; Integer) { }
        field(6; Amount; Decimal) { }
        field(7; First4D; Date) { }
        field(8; Second4D; Date) { }
        field(9; Fourth4D; Date) { }
        field(10; First5D; Date) { }
        field(11; Third5D; Date) { }
        field(12; Fifth5D; Date) { }
        field(13; OffUniqueD; Date) { }
        field(14; OffSumD; Date) { }
        field(15; OffPendingD; Date) { }
        field(16; NoSqlSumD; Date) { }
        field(17; InclSumD; Date) { }
        field(18; InclNoSqlD; Date) { }
        field(19; InclMultiD; Date) { }
        field(20; ControlD; Date) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(First4; First4D, N, M, K) { }
        key(Second4; N, Second4D, M, K) { }
        key(Fourth4; N, M, K, Fourth4D) { }
        key(First5; First5D, N, M, K, L) { }
        key(Third5; N, M, Third5D, K, L) { }
        key(Fifth5; N, M, K, L, Fifth5D) { }
        key(OffUnique; OffUniqueD) { Enabled = false; Unique = true; }
        key(OffSum; OffSumD) { Enabled = false; SumIndexFields = Amount; }
        key(OffPending; OffPendingD) { Enabled = false; ObsoleteState = Pending; ObsoleteReason = 'Probe of a pending obsolete key'; ObsoleteTag = '1.0'; }
        key(NoSqlSum; NoSqlSumD) { SumIndexFields = Amount; MaintainSqlIndex = false; }
        key(InclSum; InclSumD) { IncludedFields = L; SumIndexFields = Amount; }
        key(InclNoSql; InclNoSqlD) { IncludedFields = L; MaintainSqlIndex = false; }
        key(InclMulti; N, InclMultiD) { IncludedFields = Amount; }
        key(Control; N, ControlD, M) { }
    }
}

table 79453 "LT FKX PK3 First Row"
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

table 79454 "LT FKX PK3 Second Row"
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

table 79455 "LT FKX PK3 Third Row"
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

table 79456 "LT FKX PK4 Third Row"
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

table 79457 "LT FKX PK First Key Row"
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

table 79458 "LT FKX PK First Long Key Row"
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

table 79459 "LT FKX Clustered Key Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; D2; Date) { }
    }

    keys
    {
        key(PK; Id) { Clustered = false; }
        key(S; D2) { Clustered = true; }
    }
}

table 79460 "LT FKX Non Clustered Row"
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

table 79461 "LT FKX PK Sum Row"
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

table 79462 "LT FKX PK No Sift Row"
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

codeunit 79452 "LT FKX Key Shape Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // Every test's first line: the tables start empty.
    local procedure Initialize()
    var
        ShapeRow: Record "LT FKX Shape Row";
        PK3FirstRow: Record "LT FKX PK3 First Row";
        PK3SecondRow: Record "LT FKX PK3 Second Row";
        PK3ThirdRow: Record "LT FKX PK3 Third Row";
        PK4ThirdRow: Record "LT FKX PK4 Third Row";
        PKFirstKeyRow: Record "LT FKX PK First Key Row";
        PKFirstLongKeyRow: Record "LT FKX PK First Long Key Row";
        ClusteredKeyRow: Record "LT FKX Clustered Key Row";
        NonClusteredRow: Record "LT FKX Non Clustered Row";
        PKSumRow: Record "LT FKX PK Sum Row";
        PKNoSiftRow: Record "LT FKX PK No Sift Row";
    begin
        ShapeRow.DeleteAll();
        PK3FirstRow.DeleteAll();
        PK3SecondRow.DeleteAll();
        PK3ThirdRow.DeleteAll();
        PK4ThirdRow.DeleteAll();
        PKFirstKeyRow.DeleteAll();
        PKFirstLongKeyRow.DeleteAll();
        ClusteredKeyRow.DeleteAll();
        NonClusteredRow.DeleteAll();
        PKSumRow.DeleteAll();
        PKNoSiftRow.DeleteAll();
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

    // The keys of table "LT FKX Shape Row" as BC lists them.
    [Test]
    procedure KeyList_Shapes()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT FKX Shape Row");
        ObserveKeys(Observer, RR, 'shape');
        Observer.Expect('shape_keycount', '16');
        Observer.Expect('shape_key1', 'Id active=Yes');
        Observer.Expect('shape_key2', 'First4D,N,M,K active=Yes');
        Observer.Expect('shape_key3', 'N,Second4D,M,K active=Yes');
        Observer.Expect('shape_key4', 'N,M,K,Fourth4D active=Yes');
        Observer.Expect('shape_key5', 'First5D,N,M,K,L active=Yes');
        Observer.Expect('shape_key6', 'N,M,Third5D,K,L active=Yes');
        Observer.Expect('shape_key7', 'N,M,K,L,Fifth5D active=Yes');
        Observer.Expect('shape_key8', 'OffUniqueD active=No');
        Observer.Expect('shape_key9', 'OffSumD active=No');
        Observer.Expect('shape_key10', 'OffPendingD active=No');
        Observer.Expect('shape_key11', 'NoSqlSumD active=Yes');
        Observer.Expect('shape_key12', 'InclSumD active=Yes');
        Observer.Expect('shape_key13', 'InclNoSqlD active=Yes');
        Observer.Expect('shape_key14', 'N,InclMultiD active=Yes');
        Observer.Expect('shape_key15', 'N,ControlD,M active=Yes');
        Observer.Expect('shape_key16', '$systemId active=Yes');
        Observer.Verify();
    end;

    // The keys of table "LT FKX PK3 First Row" as BC lists them.
    [Test]
    procedure KeyList_PrimaryFirstOfThree()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT FKX PK3 First Row");
        ObserveKeys(Observer, RR, 'pk3first');
        Observer.Expect('pk3first_keycount', '2');
        Observer.Expect('pk3first_key1', 'D2,Id,N active=Yes');
        Observer.Expect('pk3first_key2', '$systemId active=Yes');
        Observer.Verify();
    end;

    // The keys of table "LT FKX PK3 Second Row" as BC lists them.
    [Test]
    procedure KeyList_PrimarySecondOfThree()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT FKX PK3 Second Row");
        ObserveKeys(Observer, RR, 'pk3second');
        Observer.Expect('pk3second_keycount', '2');
        Observer.Expect('pk3second_key1', 'Id,D2,N active=Yes');
        Observer.Expect('pk3second_key2', '$systemId active=Yes');
        Observer.Verify();
    end;

    // The keys of table "LT FKX PK3 Third Row" as BC lists them.
    [Test]
    procedure KeyList_PrimaryThirdOfThree()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT FKX PK3 Third Row");
        ObserveKeys(Observer, RR, 'pk3third');
        Observer.Expect('pk3third_keycount', '2');
        Observer.Expect('pk3third_key1', 'Id,N,D2 active=Yes');
        Observer.Expect('pk3third_key2', '$systemId active=Yes');
        Observer.Verify();
    end;

    // The keys of table "LT FKX PK4 Third Row" as BC lists them.
    [Test]
    procedure KeyList_PrimaryThirdOfFour()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT FKX PK4 Third Row");
        ObserveKeys(Observer, RR, 'pk4third');
        Observer.Expect('pk4third_keycount', '2');
        Observer.Expect('pk4third_key1', 'Id,N,D2,M active=Yes');
        Observer.Expect('pk4third_key2', '$systemId active=Yes');
        Observer.Verify();
    end;

    // The keys of table "LT FKX PK First Key Row" as BC lists them.
    [Test]
    procedure KeyList_PrimaryFirstAndKey()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT FKX PK First Key Row");
        ObserveKeys(Observer, RR, 'pkfirstkey');
        Observer.Expect('pkfirstkey_keycount', '3');
        Observer.Expect('pkfirstkey_key1', 'D2,Id active=Yes');
        Observer.Expect('pkfirstkey_key2', 'D2 active=Yes');
        Observer.Expect('pkfirstkey_key3', '$systemId active=Yes');
        Observer.Verify();
    end;

    // The keys of table "LT FKX PK First Long Key Row" as BC lists them.
    [Test]
    procedure KeyList_PrimaryFirstAndLongKey()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT FKX PK First Long Key Row");
        ObserveKeys(Observer, RR, 'pkfirstlong');
        Observer.Expect('pkfirstlong_keycount', '3');
        Observer.Expect('pkfirstlong_key1', 'D2,Id active=Yes');
        Observer.Expect('pkfirstlong_key2', 'N,D2 active=Yes');
        Observer.Expect('pkfirstlong_key3', '$systemId active=Yes');
        Observer.Verify();
    end;

    // The keys of table "LT FKX Clustered Key Row" as BC lists them.
    [Test]
    procedure KeyList_ClusteredKey()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT FKX Clustered Key Row");
        ObserveKeys(Observer, RR, 'clustkey');
        Observer.Expect('clustkey_keycount', '3');
        Observer.Expect('clustkey_key1', 'Id active=Yes');
        Observer.Expect('clustkey_key2', 'D2 active=Yes');
        Observer.Expect('clustkey_key3', '$systemId active=Yes');
        Observer.Verify();
    end;

    // The keys of table "LT FKX Non Clustered Row" as BC lists them.
    [Test]
    procedure KeyList_NonClusteredSecond()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT FKX Non Clustered Row");
        ObserveKeys(Observer, RR, 'nonclustsecond');
        Observer.Expect('nonclustsecond_keycount', '3');
        Observer.Expect('nonclustsecond_key1', 'Id,D2 active=Yes');
        Observer.Expect('nonclustsecond_key2', 'N active=Yes');
        Observer.Expect('nonclustsecond_key3', '$systemId active=Yes');
        Observer.Verify();
    end;

    // The keys of table "LT FKX PK Sum Row" as BC lists them.
    [Test]
    procedure KeyList_PrimarySumIndexFields()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT FKX PK Sum Row");
        ObserveKeys(Observer, RR, 'pksum');
        Observer.Expect('pksum_keycount', '2');
        Observer.Expect('pksum_key1', 'D2 active=Yes');
        Observer.Expect('pksum_key2', '$systemId active=Yes');
        Observer.Verify();
    end;

    // The keys of table "LT FKX PK No Sift Row" as BC lists them.
    [Test]
    procedure KeyList_PrimaryNoSiftIndex()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT FKX PK No Sift Row");
        ObserveKeys(Observer, RR, 'pknosift');
        Observer.Expect('pknosift_keycount', '2');
        Observer.Expect('pknosift_key1', 'D2 active=Yes');
        Observer.Expect('pknosift_key2', '$systemId active=Yes');
        Observer.Verify();
    end;

    // First in a primary key of three fields (RR.Field(1)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PrimaryFirstOfThree_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKX PK3 First Row");
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pk3first_v0_tryfn_assign', Ok);
        Observer.Observe('pk3first_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pk3first_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('pk3first_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pk3first_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pk3first_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('pk3first_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pk3first_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pk3first_v0_tryfn_assign_after', '');
        Observer.Expect('pk3first_v0_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // First in a primary key of three fields (RR.Field(1)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PrimaryFirstOfThree_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKX PK3 First Row");
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pk3first_v1_tryfn_assign', Ok);
        Observer.Observe('pk3first_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pk3first_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('pk3first_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pk3first_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pk3first_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('pk3first_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pk3first_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pk3first_v1_tryfn_assign_after', '');
        Observer.Expect('pk3first_v1_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // First in a primary key of three fields (RR.Field(1)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PrimaryFirstOfThree_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKX PK3 First Row");
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pk3first_v1_tryfn_value', Ok);
        Observer.Observe('pk3first_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pk3first_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('pk3first_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('pk3first_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pk3first_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('pk3first_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pk3first_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('pk3first_v1_tryfn_value_after', '');
        Observer.Expect('pk3first_v1_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // First in a primary key of three fields (RR.Field(1)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryFirstOfThree_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX PK3 First Row");
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('pk3first_v1_aserr_assign');
        Observer.Observe('pk3first_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pk3first_v1_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pk3first_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pk3first_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('pk3first_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pk3first_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('pk3first_v1_aserr_assign_after', '');
        Observer.Expect('pk3first_v1_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // First in a primary key of three fields (RR.Field(1)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryFirstOfThree_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX PK3 First Row");
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('pk3first_v1_aserr_value');
        Observer.Observe('pk3first_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pk3first_v1_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pk3first_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pk3first_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('pk3first_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pk3first_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pk3first_v1_aserr_value_after', '');
        Observer.Expect('pk3first_v1_aserr_value_count', '0');
        Observer.Verify();
    end;

    // First in a primary key of three fields (RR.Field(1)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryFirstOfThree_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKX PK3 First Row");
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('pk3first_v31_aserr_value');
        Observer.Observe('pk3first_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pk3first_v31_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pk3first_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pk3first_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('pk3first_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pk3first_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pk3first_v31_aserr_value_after', '');
        Observer.Expect('pk3first_v31_aserr_value_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key of three fields (RR.Field(2)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PrimarySecondOfThree_0_TryFunction_Assign()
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
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pk3second_v0_tryfn_assign', Ok);
        Observer.Observe('pk3second_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pk3second_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('pk3second_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pk3second_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pk3second_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('pk3second_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pk3second_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pk3second_v0_tryfn_assign_after', '');
        Observer.Expect('pk3second_v0_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key of three fields (RR.Field(2)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PrimarySecondOfThree_1_TryFunction_Assign()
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
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pk3second_v1_tryfn_assign', Ok);
        Observer.Observe('pk3second_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pk3second_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('pk3second_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pk3second_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pk3second_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('pk3second_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pk3second_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pk3second_v1_tryfn_assign_after', '');
        Observer.Expect('pk3second_v1_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key of three fields (RR.Field(2)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PrimarySecondOfThree_1_TryFunction_Value()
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
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pk3second_v1_tryfn_value', Ok);
        Observer.Observe('pk3second_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pk3second_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('pk3second_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('pk3second_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pk3second_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('pk3second_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pk3second_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('pk3second_v1_tryfn_value_after', '');
        Observer.Expect('pk3second_v1_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key of three fields (RR.Field(2)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PrimarySecondOfThree_1_AssertError_Assign()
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
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('pk3second_v1_aserr_assign');
        Observer.Observe('pk3second_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pk3second_v1_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pk3second_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pk3second_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('pk3second_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pk3second_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('pk3second_v1_aserr_assign_after', '');
        Observer.Expect('pk3second_v1_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key of three fields (RR.Field(2)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PrimarySecondOfThree_1_AssertError_Value()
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
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('pk3second_v1_aserr_value');
        Observer.Observe('pk3second_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pk3second_v1_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pk3second_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pk3second_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('pk3second_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pk3second_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pk3second_v1_aserr_value_after', '');
        Observer.Expect('pk3second_v1_aserr_value_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key of three fields (RR.Field(2)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PrimarySecondOfThree_31_AssertError_Value()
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
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('pk3second_v31_aserr_value');
        Observer.Observe('pk3second_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pk3second_v31_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pk3second_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pk3second_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('pk3second_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pk3second_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pk3second_v31_aserr_value_after', '');
        Observer.Expect('pk3second_v31_aserr_value_count', '0');
        Observer.Verify();
    end;

    // Third in a primary key of three fields (RR.Field(3)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PrimaryThirdOfThree_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKX PK3 Third Row");
        FR := RR.Field(3);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pk3third_v0_tryfn_assign', Ok);
        Observer.Observe('pk3third_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pk3third_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('pk3third_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pk3third_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pk3third_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('pk3third_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pk3third_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pk3third_v0_tryfn_assign_after', '');
        Observer.Expect('pk3third_v0_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // Third in a primary key of three fields (RR.Field(3)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PrimaryThirdOfThree_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKX PK3 Third Row");
        FR := RR.Field(3);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pk3third_v1_tryfn_assign', Ok);
        Observer.Observe('pk3third_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pk3third_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('pk3third_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pk3third_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pk3third_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('pk3third_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pk3third_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pk3third_v1_tryfn_assign_after', '');
        Observer.Expect('pk3third_v1_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // Third in a primary key of three fields (RR.Field(3)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PrimaryThirdOfThree_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKX PK3 Third Row");
        FR := RR.Field(3);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pk3third_v1_tryfn_value', Ok);
        Observer.Observe('pk3third_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pk3third_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('pk3third_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('pk3third_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pk3third_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('pk3third_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pk3third_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('pk3third_v1_tryfn_value_after', '');
        Observer.Expect('pk3third_v1_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // Third in a primary key of three fields (RR.Field(3)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryThirdOfThree_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX PK3 Third Row");
        FR := RR.Field(3);
        asserterror FR.Value := X;
        Observer.ObserveError('pk3third_v1_aserr_assign');
        Observer.Observe('pk3third_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pk3third_v1_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pk3third_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pk3third_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('pk3third_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pk3third_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('pk3third_v1_aserr_assign_after', '');
        Observer.Expect('pk3third_v1_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // Third in a primary key of three fields (RR.Field(3)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryThirdOfThree_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX PK3 Third Row");
        FR := RR.Field(3);
        asserterror FR.Value(X);
        Observer.ObserveError('pk3third_v1_aserr_value');
        Observer.Observe('pk3third_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pk3third_v1_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pk3third_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pk3third_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('pk3third_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pk3third_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pk3third_v1_aserr_value_after', '');
        Observer.Expect('pk3third_v1_aserr_value_count', '0');
        Observer.Verify();
    end;

    // Third in a primary key of three fields (RR.Field(3)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryThirdOfThree_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKX PK3 Third Row");
        FR := RR.Field(3);
        asserterror FR.Value(X);
        Observer.ObserveError('pk3third_v31_aserr_value');
        Observer.Observe('pk3third_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pk3third_v31_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pk3third_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pk3third_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('pk3third_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pk3third_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pk3third_v31_aserr_value_after', '');
        Observer.Expect('pk3third_v31_aserr_value_count', '0');
        Observer.Verify();
    end;

    // Third in a primary key of four fields (RR.Field(3)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PrimaryThirdOfFour_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKX PK4 Third Row");
        FR := RR.Field(3);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pk4third_v0_tryfn_assign', Ok);
        Observer.Observe('pk4third_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pk4third_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('pk4third_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pk4third_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pk4third_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('pk4third_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pk4third_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pk4third_v0_tryfn_assign_after', '');
        Observer.Expect('pk4third_v0_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // Third in a primary key of four fields (RR.Field(3)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PrimaryThirdOfFour_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKX PK4 Third Row");
        FR := RR.Field(3);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pk4third_v1_tryfn_assign', Ok);
        Observer.Observe('pk4third_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pk4third_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('pk4third_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pk4third_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pk4third_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('pk4third_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pk4third_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pk4third_v1_tryfn_assign_after', '');
        Observer.Expect('pk4third_v1_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // Third in a primary key of four fields (RR.Field(3)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PrimaryThirdOfFour_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKX PK4 Third Row");
        FR := RR.Field(3);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pk4third_v1_tryfn_value', Ok);
        Observer.Observe('pk4third_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pk4third_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('pk4third_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('pk4third_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pk4third_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('pk4third_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pk4third_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('pk4third_v1_tryfn_value_after', '');
        Observer.Expect('pk4third_v1_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // Third in a primary key of four fields (RR.Field(3)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryThirdOfFour_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX PK4 Third Row");
        FR := RR.Field(3);
        asserterror FR.Value := X;
        Observer.ObserveError('pk4third_v1_aserr_assign');
        Observer.Observe('pk4third_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pk4third_v1_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pk4third_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pk4third_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('pk4third_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pk4third_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('pk4third_v1_aserr_assign_after', '');
        Observer.Expect('pk4third_v1_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // Third in a primary key of four fields (RR.Field(3)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryThirdOfFour_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX PK4 Third Row");
        FR := RR.Field(3);
        asserterror FR.Value(X);
        Observer.ObserveError('pk4third_v1_aserr_value');
        Observer.Observe('pk4third_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pk4third_v1_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pk4third_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pk4third_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('pk4third_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pk4third_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pk4third_v1_aserr_value_after', '');
        Observer.Expect('pk4third_v1_aserr_value_count', '0');
        Observer.Verify();
    end;

    // Third in a primary key of four fields (RR.Field(3)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryThirdOfFour_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKX PK4 Third Row");
        FR := RR.Field(3);
        asserterror FR.Value(X);
        Observer.ObserveError('pk4third_v31_aserr_value');
        Observer.Observe('pk4third_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pk4third_v31_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pk4third_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pk4third_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('pk4third_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pk4third_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pk4third_v31_aserr_value_after', '');
        Observer.Expect('pk4third_v31_aserr_value_count', '0');
        Observer.Verify();
    end;

    // First in the primary key and alone in a secondary key (RR.Field(1)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PrimaryFirstAndKey_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKX PK First Key Row");
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pkfirstkey_v0_tryfn_assign', Ok);
        Observer.Observe('pkfirstkey_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkfirstkey_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('pkfirstkey_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pkfirstkey_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pkfirstkey_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('pkfirstkey_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pkfirstkey_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pkfirstkey_v0_tryfn_assign_after', '');
        Observer.Expect('pkfirstkey_v0_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // First in the primary key and alone in a secondary key (RR.Field(1)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PrimaryFirstAndKey_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKX PK First Key Row");
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pkfirstkey_v1_tryfn_assign', Ok);
        Observer.Observe('pkfirstkey_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkfirstkey_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('pkfirstkey_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pkfirstkey_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pkfirstkey_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('pkfirstkey_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pkfirstkey_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pkfirstkey_v1_tryfn_assign_after', '');
        Observer.Expect('pkfirstkey_v1_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // First in the primary key and alone in a secondary key (RR.Field(1)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PrimaryFirstAndKey_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKX PK First Key Row");
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pkfirstkey_v1_tryfn_value', Ok);
        Observer.Observe('pkfirstkey_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkfirstkey_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('pkfirstkey_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('pkfirstkey_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pkfirstkey_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('pkfirstkey_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pkfirstkey_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('pkfirstkey_v1_tryfn_value_after', '');
        Observer.Expect('pkfirstkey_v1_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // First in the primary key and alone in a secondary key (RR.Field(1)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryFirstAndKey_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX PK First Key Row");
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('pkfirstkey_v1_aserr_assign');
        Observer.Observe('pkfirstkey_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkfirstkey_v1_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pkfirstkey_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pkfirstkey_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('pkfirstkey_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pkfirstkey_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('pkfirstkey_v1_aserr_assign_after', '');
        Observer.Expect('pkfirstkey_v1_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // First in the primary key and alone in a secondary key (RR.Field(1)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryFirstAndKey_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX PK First Key Row");
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('pkfirstkey_v1_aserr_value');
        Observer.Observe('pkfirstkey_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkfirstkey_v1_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pkfirstkey_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pkfirstkey_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('pkfirstkey_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pkfirstkey_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pkfirstkey_v1_aserr_value_after', '');
        Observer.Expect('pkfirstkey_v1_aserr_value_count', '0');
        Observer.Verify();
    end;

    // First in the primary key and alone in a secondary key (RR.Field(1)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryFirstAndKey_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKX PK First Key Row");
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('pkfirstkey_v31_aserr_value');
        Observer.Observe('pkfirstkey_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkfirstkey_v31_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pkfirstkey_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pkfirstkey_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('pkfirstkey_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pkfirstkey_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pkfirstkey_v31_aserr_value_after', '');
        Observer.Expect('pkfirstkey_v31_aserr_value_count', '0');
        Observer.Verify();
    end;

    // First in the primary key and second in a secondary key (RR.Field(1)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PrimaryFirstAndLongKey_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKX PK First Long Key Row");
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pkfirstlong_v0_tryfn_assign', Ok);
        Observer.Observe('pkfirstlong_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkfirstlong_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('pkfirstlong_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pkfirstlong_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pkfirstlong_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('pkfirstlong_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pkfirstlong_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pkfirstlong_v0_tryfn_assign_after', '');
        Observer.Expect('pkfirstlong_v0_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // First in the primary key and second in a secondary key (RR.Field(1)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PrimaryFirstAndLongKey_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKX PK First Long Key Row");
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pkfirstlong_v1_tryfn_assign', Ok);
        Observer.Observe('pkfirstlong_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkfirstlong_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('pkfirstlong_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pkfirstlong_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pkfirstlong_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('pkfirstlong_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pkfirstlong_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pkfirstlong_v1_tryfn_assign_after', '');
        Observer.Expect('pkfirstlong_v1_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // First in the primary key and second in a secondary key (RR.Field(1)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PrimaryFirstAndLongKey_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKX PK First Long Key Row");
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pkfirstlong_v1_tryfn_value', Ok);
        Observer.Observe('pkfirstlong_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkfirstlong_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('pkfirstlong_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('pkfirstlong_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pkfirstlong_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('pkfirstlong_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pkfirstlong_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('pkfirstlong_v1_tryfn_value_after', '');
        Observer.Expect('pkfirstlong_v1_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // First in the primary key and second in a secondary key (RR.Field(1)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryFirstAndLongKey_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX PK First Long Key Row");
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('pkfirstlong_v1_aserr_assign');
        Observer.Observe('pkfirstlong_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkfirstlong_v1_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pkfirstlong_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pkfirstlong_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('pkfirstlong_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pkfirstlong_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('pkfirstlong_v1_aserr_assign_after', '');
        Observer.Expect('pkfirstlong_v1_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // First in the primary key and second in a secondary key (RR.Field(1)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryFirstAndLongKey_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX PK First Long Key Row");
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('pkfirstlong_v1_aserr_value');
        Observer.Observe('pkfirstlong_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkfirstlong_v1_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pkfirstlong_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pkfirstlong_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('pkfirstlong_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pkfirstlong_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pkfirstlong_v1_aserr_value_after', '');
        Observer.Expect('pkfirstlong_v1_aserr_value_count', '0');
        Observer.Verify();
    end;

    // First in the primary key and second in a secondary key (RR.Field(1)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryFirstAndLongKey_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKX PK First Long Key Row");
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('pkfirstlong_v31_aserr_value');
        Observer.Observe('pkfirstlong_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkfirstlong_v31_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pkfirstlong_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pkfirstlong_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('pkfirstlong_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pkfirstlong_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pkfirstlong_v31_aserr_value_after', '');
        Observer.Expect('pkfirstlong_v31_aserr_value_count', '0');
        Observer.Verify();
    end;

    // Alone in a clustered secondary key (RR.Field(2)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_ClusteredKey_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKX Clustered Key Row");
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'clustkey_v0_tryfn_assign', Ok);
        Observer.Observe('clustkey_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('clustkey_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('clustkey_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('clustkey_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('clustkey_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('clustkey_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('clustkey_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('clustkey_v0_tryfn_assign_after', '');
        Observer.Expect('clustkey_v0_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // Alone in a clustered secondary key (RR.Field(2)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_ClusteredKey_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKX Clustered Key Row");
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'clustkey_v1_tryfn_assign', Ok);
        Observer.Observe('clustkey_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('clustkey_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('clustkey_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('clustkey_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('clustkey_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('clustkey_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('clustkey_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('clustkey_v1_tryfn_assign_after', '');
        Observer.Expect('clustkey_v1_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // Alone in a clustered secondary key (RR.Field(2)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_ClusteredKey_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKX Clustered Key Row");
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'clustkey_v1_tryfn_value', Ok);
        Observer.Observe('clustkey_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('clustkey_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('clustkey_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('clustkey_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('clustkey_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('clustkey_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('clustkey_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('clustkey_v1_tryfn_value_after', '');
        Observer.Expect('clustkey_v1_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // Alone in a clustered secondary key (RR.Field(2)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_ClusteredKey_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX Clustered Key Row");
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('clustkey_v1_aserr_assign');
        Observer.Observe('clustkey_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('clustkey_v1_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('clustkey_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('clustkey_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('clustkey_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('clustkey_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('clustkey_v1_aserr_assign_after', '');
        Observer.Expect('clustkey_v1_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // Alone in a clustered secondary key (RR.Field(2)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_ClusteredKey_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX Clustered Key Row");
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('clustkey_v1_aserr_value');
        Observer.Observe('clustkey_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('clustkey_v1_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('clustkey_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('clustkey_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('clustkey_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('clustkey_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('clustkey_v1_aserr_value_after', '');
        Observer.Expect('clustkey_v1_aserr_value_count', '0');
        Observer.Verify();
    end;

    // Alone in a clustered secondary key (RR.Field(2)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_ClusteredKey_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKX Clustered Key Row");
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('clustkey_v31_aserr_value');
        Observer.Observe('clustkey_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('clustkey_v31_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('clustkey_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('clustkey_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('clustkey_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('clustkey_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('clustkey_v31_aserr_value_after', '');
        Observer.Expect('clustkey_v31_aserr_value_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key that is not clustered (RR.Field(2)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_NonClusteredSecond_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKX Non Clustered Row");
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nonclustsecond_v0_tryfn_assign', Ok);
        Observer.Observe('nonclustsecond_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nonclustsecond_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('nonclustsecond_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nonclustsecond_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nonclustsecond_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('nonclustsecond_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nonclustsecond_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nonclustsecond_v0_tryfn_assign_after', '');
        Observer.Expect('nonclustsecond_v0_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key that is not clustered (RR.Field(2)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_NonClusteredSecond_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKX Non Clustered Row");
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nonclustsecond_v1_tryfn_assign', Ok);
        Observer.Observe('nonclustsecond_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nonclustsecond_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('nonclustsecond_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nonclustsecond_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nonclustsecond_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('nonclustsecond_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nonclustsecond_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nonclustsecond_v1_tryfn_assign_after', '');
        Observer.Expect('nonclustsecond_v1_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key that is not clustered (RR.Field(2)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_NonClusteredSecond_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKX Non Clustered Row");
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nonclustsecond_v1_tryfn_value', Ok);
        Observer.Observe('nonclustsecond_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nonclustsecond_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('nonclustsecond_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nonclustsecond_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nonclustsecond_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('nonclustsecond_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nonclustsecond_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nonclustsecond_v1_tryfn_value_after', '');
        Observer.Expect('nonclustsecond_v1_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key that is not clustered (RR.Field(2)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_NonClusteredSecond_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX Non Clustered Row");
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('nonclustsecond_v1_aserr_assign');
        Observer.Observe('nonclustsecond_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nonclustsecond_v1_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nonclustsecond_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nonclustsecond_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('nonclustsecond_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nonclustsecond_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nonclustsecond_v1_aserr_assign_after', '');
        Observer.Expect('nonclustsecond_v1_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key that is not clustered (RR.Field(2)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_NonClusteredSecond_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX Non Clustered Row");
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('nonclustsecond_v1_aserr_value');
        Observer.Observe('nonclustsecond_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nonclustsecond_v1_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nonclustsecond_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nonclustsecond_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('nonclustsecond_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nonclustsecond_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nonclustsecond_v1_aserr_value_after', '');
        Observer.Expect('nonclustsecond_v1_aserr_value_count', '0');
        Observer.Verify();
    end;

    // Second in a primary key that is not clustered (RR.Field(2)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_NonClusteredSecond_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKX Non Clustered Row");
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('nonclustsecond_v31_aserr_value');
        Observer.Observe('nonclustsecond_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nonclustsecond_v31_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nonclustsecond_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nonclustsecond_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('nonclustsecond_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nonclustsecond_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nonclustsecond_v31_aserr_value_after', '');
        Observer.Expect('nonclustsecond_v31_aserr_value_count', '0');
        Observer.Verify();
    end;

    // The primary key has SumIndexFields (RR.Field(1)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PrimarySumIndexFields_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKX PK Sum Row");
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pksum_v0_tryfn_assign', Ok);
        Observer.Observe('pksum_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pksum_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('pksum_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pksum_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pksum_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('pksum_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pksum_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pksum_v0_tryfn_assign_after', '');
        Observer.Expect('pksum_v0_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // The primary key has SumIndexFields (RR.Field(1)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PrimarySumIndexFields_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKX PK Sum Row");
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pksum_v1_tryfn_assign', Ok);
        Observer.Observe('pksum_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pksum_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('pksum_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pksum_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pksum_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('pksum_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pksum_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pksum_v1_tryfn_assign_after', '');
        Observer.Expect('pksum_v1_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // The primary key has SumIndexFields (RR.Field(1)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PrimarySumIndexFields_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKX PK Sum Row");
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pksum_v1_tryfn_value', Ok);
        Observer.Observe('pksum_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pksum_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('pksum_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('pksum_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pksum_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('pksum_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pksum_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('pksum_v1_tryfn_value_after', '');
        Observer.Expect('pksum_v1_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // The primary key has SumIndexFields (RR.Field(1)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PrimarySumIndexFields_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX PK Sum Row");
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('pksum_v1_aserr_assign');
        Observer.Observe('pksum_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pksum_v1_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pksum_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pksum_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('pksum_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pksum_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('pksum_v1_aserr_assign_after', '');
        Observer.Expect('pksum_v1_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // The primary key has SumIndexFields (RR.Field(1)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PrimarySumIndexFields_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX PK Sum Row");
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('pksum_v1_aserr_value');
        Observer.Observe('pksum_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pksum_v1_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pksum_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pksum_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('pksum_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pksum_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pksum_v1_aserr_value_after', '');
        Observer.Expect('pksum_v1_aserr_value_count', '0');
        Observer.Verify();
    end;

    // The primary key has SumIndexFields (RR.Field(1)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PrimarySumIndexFields_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKX PK Sum Row");
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('pksum_v31_aserr_value');
        Observer.Observe('pksum_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pksum_v31_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pksum_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pksum_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('pksum_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pksum_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pksum_v31_aserr_value_after', '');
        Observer.Expect('pksum_v31_aserr_value_count', '0');
        Observer.Verify();
    end;

    // The primary key has MaintainSiftIndex = false (RR.Field(1)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PrimaryNoSiftIndex_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKX PK No Sift Row");
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pknosift_v0_tryfn_assign', Ok);
        Observer.Observe('pknosift_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pknosift_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('pknosift_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pknosift_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pknosift_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('pknosift_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pknosift_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pknosift_v0_tryfn_assign_after', '');
        Observer.Expect('pknosift_v0_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // The primary key has MaintainSiftIndex = false (RR.Field(1)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PrimaryNoSiftIndex_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKX PK No Sift Row");
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pknosift_v1_tryfn_assign', Ok);
        Observer.Observe('pknosift_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pknosift_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('pknosift_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pknosift_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pknosift_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('pknosift_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pknosift_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pknosift_v1_tryfn_assign_after', '');
        Observer.Expect('pknosift_v1_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // The primary key has MaintainSiftIndex = false (RR.Field(1)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PrimaryNoSiftIndex_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKX PK No Sift Row");
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pknosift_v1_tryfn_value', Ok);
        Observer.Observe('pknosift_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pknosift_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('pknosift_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('pknosift_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pknosift_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('pknosift_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pknosift_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('pknosift_v1_tryfn_value_after', '');
        Observer.Expect('pknosift_v1_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // The primary key has MaintainSiftIndex = false (RR.Field(1)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryNoSiftIndex_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX PK No Sift Row");
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('pknosift_v1_aserr_assign');
        Observer.Observe('pknosift_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pknosift_v1_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pknosift_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pknosift_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('pknosift_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pknosift_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('pknosift_v1_aserr_assign_after', '');
        Observer.Expect('pknosift_v1_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // The primary key has MaintainSiftIndex = false (RR.Field(1)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryNoSiftIndex_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX PK No Sift Row");
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('pknosift_v1_aserr_value');
        Observer.Observe('pknosift_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pknosift_v1_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pknosift_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pknosift_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('pknosift_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pknosift_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pknosift_v1_aserr_value_after', '');
        Observer.Expect('pknosift_v1_aserr_value_count', '0');
        Observer.Verify();
    end;

    // The primary key has MaintainSiftIndex = false (RR.Field(1)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryNoSiftIndex_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKX PK No Sift Row");
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('pknosift_v31_aserr_value');
        Observer.Observe('pknosift_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pknosift_v31_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pknosift_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pknosift_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('pknosift_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pknosift_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pknosift_v31_aserr_value_after', '');
        Observer.Expect('pknosift_v31_aserr_value_count', '0');
        Observer.Verify();
    end;

    // First in a secondary key of four fields (RR.Field(7)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_FirstOfFour_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(7);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'four1_v0_tryfn_assign', Ok);
        Observer.Observe('four1_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('four1_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('four1_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('four1_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('four1_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('four1_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('four1_v0_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // First in a secondary key of four fields (RR.Field(7)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_FirstOfFour_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(7);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'four1_v1_tryfn_assign', Ok);
        Observer.Observe('four1_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('four1_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('four1_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('four1_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('four1_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('four1_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('four1_v1_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // First in a secondary key of four fields (RR.Field(7)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_FirstOfFour_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(7);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'four1_v1_tryfn_value', Ok);
        Observer.Observe('four1_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('four1_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('four1_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('four1_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('four1_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('four1_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('four1_v1_tryfn_value_after', '');
        Observer.Verify();
    end;

    // First in a secondary key of four fields (RR.Field(7)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_FirstOfFour_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(7);
        asserterror FR.Value := X;
        Observer.ObserveError('four1_v1_aserr_assign');
        Observer.Observe('four1_v1_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('four1_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('four1_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('four1_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('four1_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('four1_v1_aserr_assign_after', '');
        Observer.Verify();
    end;

    // First in a secondary key of four fields (RR.Field(7)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_FirstOfFour_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(7);
        asserterror FR.Value(X);
        Observer.ObserveError('four1_v1_aserr_value');
        Observer.Observe('four1_v1_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('four1_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('four1_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('four1_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('four1_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('four1_v1_aserr_value_after', '');
        Observer.Verify();
    end;

    // First in a secondary key of four fields (RR.Field(7)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_FirstOfFour_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(7);
        asserterror FR.Value(X);
        Observer.ObserveError('four1_v31_aserr_value');
        Observer.Observe('four1_v31_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('four1_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('four1_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('four1_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('four1_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('four1_v31_aserr_value_after', '');
        Observer.Verify();
    end;

    // Second in a secondary key of four fields (RR.Field(8)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_SecondOfFour_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(8);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'four2_v0_tryfn_assign', Ok);
        Observer.Observe('four2_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('four2_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('four2_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('four2_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('four2_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('four2_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('four2_v0_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Second in a secondary key of four fields (RR.Field(8)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_SecondOfFour_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(8);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'four2_v1_tryfn_assign', Ok);
        Observer.Observe('four2_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('four2_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('four2_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('four2_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('four2_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('four2_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('four2_v1_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Second in a secondary key of four fields (RR.Field(8)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_SecondOfFour_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(8);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'four2_v1_tryfn_value', Ok);
        Observer.Observe('four2_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('four2_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('four2_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('four2_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('four2_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('four2_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('four2_v1_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Second in a secondary key of four fields (RR.Field(8)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_SecondOfFour_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(8);
        asserterror FR.Value := X;
        Observer.ObserveError('four2_v1_aserr_assign');
        Observer.Observe('four2_v1_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('four2_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('four2_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('four2_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('four2_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('four2_v1_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Second in a secondary key of four fields (RR.Field(8)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_SecondOfFour_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(8);
        asserterror FR.Value(X);
        Observer.ObserveError('four2_v1_aserr_value');
        Observer.Observe('four2_v1_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('four2_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('four2_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('four2_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('four2_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('four2_v1_aserr_value_after', '');
        Observer.Verify();
    end;

    // Second in a secondary key of four fields (RR.Field(8)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_SecondOfFour_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(8);
        asserterror FR.Value(X);
        Observer.ObserveError('four2_v31_aserr_value');
        Observer.Observe('four2_v31_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('four2_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('four2_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('four2_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('four2_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('four2_v31_aserr_value_after', '');
        Observer.Verify();
    end;

    // Fourth in a secondary key of four fields (RR.Field(9)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_FourthOfFour_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(9);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'four4_v0_tryfn_assign', Ok);
        Observer.Observe('four4_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('four4_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('four4_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('four4_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('four4_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('four4_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('four4_v0_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Fourth in a secondary key of four fields (RR.Field(9)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_FourthOfFour_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(9);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'four4_v1_tryfn_assign', Ok);
        Observer.Observe('four4_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('four4_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('four4_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('four4_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('four4_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('four4_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('four4_v1_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Fourth in a secondary key of four fields (RR.Field(9)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_FourthOfFour_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(9);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'four4_v1_tryfn_value', Ok);
        Observer.Observe('four4_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('four4_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('four4_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('four4_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('four4_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('four4_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('four4_v1_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Fourth in a secondary key of four fields (RR.Field(9)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_FourthOfFour_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(9);
        asserterror FR.Value := X;
        Observer.ObserveError('four4_v1_aserr_assign');
        Observer.Observe('four4_v1_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('four4_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('four4_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('four4_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('four4_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('four4_v1_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Fourth in a secondary key of four fields (RR.Field(9)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_FourthOfFour_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(9);
        asserterror FR.Value(X);
        Observer.ObserveError('four4_v1_aserr_value');
        Observer.Observe('four4_v1_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('four4_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('four4_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('four4_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('four4_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('four4_v1_aserr_value_after', '');
        Observer.Verify();
    end;

    // Fourth in a secondary key of four fields (RR.Field(9)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_FourthOfFour_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(9);
        asserterror FR.Value(X);
        Observer.ObserveError('four4_v31_aserr_value');
        Observer.Observe('four4_v31_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('four4_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('four4_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('four4_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('four4_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('four4_v31_aserr_value_after', '');
        Observer.Verify();
    end;

    // First in a secondary key of five fields (RR.Field(10)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_FirstOfFive_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(10);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'five1_v0_tryfn_assign', Ok);
        Observer.Observe('five1_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('five1_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('five1_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('five1_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('five1_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('five1_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('five1_v0_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // First in a secondary key of five fields (RR.Field(10)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_FirstOfFive_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(10);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'five1_v1_tryfn_assign', Ok);
        Observer.Observe('five1_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('five1_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('five1_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('five1_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('five1_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('five1_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('five1_v1_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // First in a secondary key of five fields (RR.Field(10)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_FirstOfFive_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(10);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'five1_v1_tryfn_value', Ok);
        Observer.Observe('five1_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('five1_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('five1_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('five1_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('five1_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('five1_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('five1_v1_tryfn_value_after', '');
        Observer.Verify();
    end;

    // First in a secondary key of five fields (RR.Field(10)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_FirstOfFive_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(10);
        asserterror FR.Value := X;
        Observer.ObserveError('five1_v1_aserr_assign');
        Observer.Observe('five1_v1_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('five1_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('five1_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('five1_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('five1_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('five1_v1_aserr_assign_after', '');
        Observer.Verify();
    end;

    // First in a secondary key of five fields (RR.Field(10)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_FirstOfFive_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(10);
        asserterror FR.Value(X);
        Observer.ObserveError('five1_v1_aserr_value');
        Observer.Observe('five1_v1_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('five1_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('five1_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('five1_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('five1_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('five1_v1_aserr_value_after', '');
        Observer.Verify();
    end;

    // First in a secondary key of five fields (RR.Field(10)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_FirstOfFive_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(10);
        asserterror FR.Value(X);
        Observer.ObserveError('five1_v31_aserr_value');
        Observer.Observe('five1_v31_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('five1_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('five1_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('five1_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('five1_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('five1_v31_aserr_value_after', '');
        Observer.Verify();
    end;

    // Third in a secondary key of five fields (RR.Field(11)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_ThirdOfFive_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(11);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'five3_v0_tryfn_assign', Ok);
        Observer.Observe('five3_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('five3_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('five3_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('five3_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('five3_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('five3_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('five3_v0_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Third in a secondary key of five fields (RR.Field(11)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_ThirdOfFive_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(11);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'five3_v1_tryfn_assign', Ok);
        Observer.Observe('five3_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('five3_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('five3_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('five3_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('five3_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('five3_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('five3_v1_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Third in a secondary key of five fields (RR.Field(11)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_ThirdOfFive_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(11);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'five3_v1_tryfn_value', Ok);
        Observer.Observe('five3_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('five3_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('five3_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('five3_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('five3_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('five3_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('five3_v1_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Third in a secondary key of five fields (RR.Field(11)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_ThirdOfFive_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(11);
        asserterror FR.Value := X;
        Observer.ObserveError('five3_v1_aserr_assign');
        Observer.Observe('five3_v1_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('five3_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('five3_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('five3_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('five3_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('five3_v1_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Third in a secondary key of five fields (RR.Field(11)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_ThirdOfFive_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(11);
        asserterror FR.Value(X);
        Observer.ObserveError('five3_v1_aserr_value');
        Observer.Observe('five3_v1_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('five3_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('five3_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('five3_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('five3_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('five3_v1_aserr_value_after', '');
        Observer.Verify();
    end;

    // Third in a secondary key of five fields (RR.Field(11)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_ThirdOfFive_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(11);
        asserterror FR.Value(X);
        Observer.ObserveError('five3_v31_aserr_value');
        Observer.Observe('five3_v31_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('five3_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('five3_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('five3_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('five3_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('five3_v31_aserr_value_after', '');
        Observer.Verify();
    end;

    // Fifth in a secondary key of five fields (RR.Field(12)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_FifthOfFive_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(12);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'five5_v0_tryfn_assign', Ok);
        Observer.Observe('five5_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('five5_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('five5_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('five5_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('five5_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('five5_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('five5_v0_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Fifth in a secondary key of five fields (RR.Field(12)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_FifthOfFive_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(12);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'five5_v1_tryfn_assign', Ok);
        Observer.Observe('five5_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('five5_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('five5_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('five5_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('five5_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('five5_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('five5_v1_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Fifth in a secondary key of five fields (RR.Field(12)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_FifthOfFive_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(12);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'five5_v1_tryfn_value', Ok);
        Observer.Observe('five5_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('five5_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('five5_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('five5_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('five5_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('five5_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('five5_v1_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Fifth in a secondary key of five fields (RR.Field(12)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_FifthOfFive_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(12);
        asserterror FR.Value := X;
        Observer.ObserveError('five5_v1_aserr_assign');
        Observer.Observe('five5_v1_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('five5_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('five5_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('five5_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('five5_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('five5_v1_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Fifth in a secondary key of five fields (RR.Field(12)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_FifthOfFive_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(12);
        asserterror FR.Value(X);
        Observer.ObserveError('five5_v1_aserr_value');
        Observer.Observe('five5_v1_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('five5_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('five5_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('five5_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('five5_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('five5_v1_aserr_value_after', '');
        Observer.Verify();
    end;

    // Fifth in a secondary key of five fields (RR.Field(12)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_FifthOfFive_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(12);
        asserterror FR.Value(X);
        Observer.ObserveError('five5_v31_aserr_value');
        Observer.Observe('five5_v31_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('five5_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('five5_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('five5_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('five5_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('five5_v31_aserr_value_after', '');
        Observer.Verify();
    end;

    // Key with Enabled = false and Unique = true (RR.Field(13)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_DisabledUnique_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(13);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'offuniq_v0_tryfn_assign', Ok);
        Observer.Observe('offuniq_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('offuniq_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('offuniq_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('offuniq_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('offuniq_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('offuniq_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('offuniq_v0_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Key with Enabled = false and Unique = true (RR.Field(13)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_DisabledUnique_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(13);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'offuniq_v1_tryfn_assign', Ok);
        Observer.Observe('offuniq_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('offuniq_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('offuniq_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('offuniq_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('offuniq_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('offuniq_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('offuniq_v1_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Key with Enabled = false and Unique = true (RR.Field(13)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_DisabledUnique_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(13);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'offuniq_v1_tryfn_value', Ok);
        Observer.Observe('offuniq_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('offuniq_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('offuniq_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('offuniq_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('offuniq_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('offuniq_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('offuniq_v1_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Key with Enabled = false and Unique = true (RR.Field(13)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_DisabledUnique_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(13);
        asserterror FR.Value := X;
        Observer.ObserveError('offuniq_v1_aserr_assign');
        Observer.Observe('offuniq_v1_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('offuniq_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('offuniq_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('offuniq_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('offuniq_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('offuniq_v1_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Key with Enabled = false and Unique = true (RR.Field(13)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_DisabledUnique_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(13);
        asserterror FR.Value(X);
        Observer.ObserveError('offuniq_v1_aserr_value');
        Observer.Observe('offuniq_v1_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('offuniq_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('offuniq_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('offuniq_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('offuniq_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('offuniq_v1_aserr_value_after', '');
        Observer.Verify();
    end;

    // Key with Enabled = false and Unique = true (RR.Field(13)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_DisabledUnique_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(13);
        asserterror FR.Value(X);
        Observer.ObserveError('offuniq_v31_aserr_value');
        Observer.Observe('offuniq_v31_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('offuniq_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('offuniq_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('offuniq_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('offuniq_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('offuniq_v31_aserr_value_after', '');
        Observer.Verify();
    end;

    // Key with Enabled = false and SumIndexFields (RR.Field(14)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_DisabledSum_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(14);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'offsum_v0_tryfn_assign', Ok);
        Observer.Observe('offsum_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('offsum_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('offsum_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('offsum_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('offsum_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('offsum_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('offsum_v0_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Key with Enabled = false and SumIndexFields (RR.Field(14)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_DisabledSum_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(14);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'offsum_v1_tryfn_assign', Ok);
        Observer.Observe('offsum_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('offsum_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('offsum_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('offsum_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('offsum_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('offsum_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('offsum_v1_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Key with Enabled = false and SumIndexFields (RR.Field(14)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_DisabledSum_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(14);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'offsum_v1_tryfn_value', Ok);
        Observer.Observe('offsum_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('offsum_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('offsum_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('offsum_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('offsum_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('offsum_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('offsum_v1_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Key with Enabled = false and SumIndexFields (RR.Field(14)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_DisabledSum_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(14);
        asserterror FR.Value := X;
        Observer.ObserveError('offsum_v1_aserr_assign');
        Observer.Observe('offsum_v1_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('offsum_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('offsum_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('offsum_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('offsum_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('offsum_v1_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Key with Enabled = false and SumIndexFields (RR.Field(14)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_DisabledSum_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(14);
        asserterror FR.Value(X);
        Observer.ObserveError('offsum_v1_aserr_value');
        Observer.Observe('offsum_v1_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('offsum_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('offsum_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('offsum_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('offsum_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('offsum_v1_aserr_value_after', '');
        Observer.Verify();
    end;

    // Key with Enabled = false and SumIndexFields (RR.Field(14)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_DisabledSum_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(14);
        asserterror FR.Value(X);
        Observer.ObserveError('offsum_v31_aserr_value');
        Observer.Observe('offsum_v31_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('offsum_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('offsum_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('offsum_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('offsum_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('offsum_v31_aserr_value_after', '');
        Observer.Verify();
    end;

    // Key with Enabled = false and ObsoleteState = Pending (RR.Field(15)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_DisabledPending_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(15);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'offpend_v0_tryfn_assign', Ok);
        Observer.Observe('offpend_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('offpend_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('offpend_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('offpend_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('offpend_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('offpend_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('offpend_v0_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Key with Enabled = false and ObsoleteState = Pending (RR.Field(15)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_DisabledPending_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(15);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'offpend_v1_tryfn_assign', Ok);
        Observer.Observe('offpend_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('offpend_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('offpend_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('offpend_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('offpend_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('offpend_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('offpend_v1_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Key with Enabled = false and ObsoleteState = Pending (RR.Field(15)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_DisabledPending_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(15);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'offpend_v1_tryfn_value', Ok);
        Observer.Observe('offpend_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('offpend_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('offpend_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('offpend_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('offpend_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('offpend_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('offpend_v1_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Key with Enabled = false and ObsoleteState = Pending (RR.Field(15)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_DisabledPending_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(15);
        asserterror FR.Value := X;
        Observer.ObserveError('offpend_v1_aserr_assign');
        Observer.Observe('offpend_v1_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('offpend_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('offpend_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('offpend_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('offpend_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('offpend_v1_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Key with Enabled = false and ObsoleteState = Pending (RR.Field(15)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_DisabledPending_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(15);
        asserterror FR.Value(X);
        Observer.ObserveError('offpend_v1_aserr_value');
        Observer.Observe('offpend_v1_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('offpend_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('offpend_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('offpend_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('offpend_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('offpend_v1_aserr_value_after', '');
        Observer.Verify();
    end;

    // Key with Enabled = false and ObsoleteState = Pending (RR.Field(15)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_DisabledPending_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(15);
        asserterror FR.Value(X);
        Observer.ObserveError('offpend_v31_aserr_value');
        Observer.Observe('offpend_v31_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('offpend_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('offpend_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('offpend_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('offpend_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('offpend_v31_aserr_value_after', '');
        Observer.Verify();
    end;

    // Key with MaintainSqlIndex = false and SumIndexFields (RR.Field(16)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_NoSqlIndexSum_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(16);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nosqlsum_v0_tryfn_assign', Ok);
        Observer.Observe('nosqlsum_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('nosqlsum_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nosqlsum_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nosqlsum_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('nosqlsum_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nosqlsum_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nosqlsum_v0_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Key with MaintainSqlIndex = false and SumIndexFields (RR.Field(16)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_NoSqlIndexSum_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(16);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nosqlsum_v1_tryfn_assign', Ok);
        Observer.Observe('nosqlsum_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('nosqlsum_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nosqlsum_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nosqlsum_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('nosqlsum_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nosqlsum_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nosqlsum_v1_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Key with MaintainSqlIndex = false and SumIndexFields (RR.Field(16)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_NoSqlIndexSum_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(16);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nosqlsum_v1_tryfn_value', Ok);
        Observer.Observe('nosqlsum_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('nosqlsum_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nosqlsum_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nosqlsum_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('nosqlsum_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nosqlsum_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nosqlsum_v1_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Key with MaintainSqlIndex = false and SumIndexFields (RR.Field(16)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_NoSqlIndexSum_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(16);
        asserterror FR.Value := X;
        Observer.ObserveError('nosqlsum_v1_aserr_assign');
        Observer.Observe('nosqlsum_v1_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('nosqlsum_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nosqlsum_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('nosqlsum_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nosqlsum_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nosqlsum_v1_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Key with MaintainSqlIndex = false and SumIndexFields (RR.Field(16)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_NoSqlIndexSum_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(16);
        asserterror FR.Value(X);
        Observer.ObserveError('nosqlsum_v1_aserr_value');
        Observer.Observe('nosqlsum_v1_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('nosqlsum_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nosqlsum_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('nosqlsum_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nosqlsum_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nosqlsum_v1_aserr_value_after', '');
        Observer.Verify();
    end;

    // Key with MaintainSqlIndex = false and SumIndexFields (RR.Field(16)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_NoSqlIndexSum_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(16);
        asserterror FR.Value(X);
        Observer.ObserveError('nosqlsum_v31_aserr_value');
        Observer.Observe('nosqlsum_v31_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('nosqlsum_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nosqlsum_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('nosqlsum_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nosqlsum_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nosqlsum_v31_aserr_value_after', '');
        Observer.Verify();
    end;

    // Key with IncludedFields and SumIndexFields (RR.Field(17)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_IncludedSum_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(17);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'inclsum_v0_tryfn_assign', Ok);
        Observer.Observe('inclsum_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('inclsum_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('inclsum_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('inclsum_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('inclsum_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('inclsum_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('inclsum_v0_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Key with IncludedFields and SumIndexFields (RR.Field(17)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_IncludedSum_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(17);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'inclsum_v1_tryfn_assign', Ok);
        Observer.Observe('inclsum_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('inclsum_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('inclsum_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('inclsum_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('inclsum_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('inclsum_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('inclsum_v1_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Key with IncludedFields and SumIndexFields (RR.Field(17)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_IncludedSum_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(17);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'inclsum_v1_tryfn_value', Ok);
        Observer.Observe('inclsum_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('inclsum_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('inclsum_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('inclsum_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('inclsum_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('inclsum_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('inclsum_v1_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Key with IncludedFields and SumIndexFields (RR.Field(17)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_IncludedSum_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(17);
        asserterror FR.Value := X;
        Observer.ObserveError('inclsum_v1_aserr_assign');
        Observer.Observe('inclsum_v1_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('inclsum_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('inclsum_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('inclsum_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('inclsum_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('inclsum_v1_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Key with IncludedFields and SumIndexFields (RR.Field(17)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_IncludedSum_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(17);
        asserterror FR.Value(X);
        Observer.ObserveError('inclsum_v1_aserr_value');
        Observer.Observe('inclsum_v1_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('inclsum_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('inclsum_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('inclsum_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('inclsum_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('inclsum_v1_aserr_value_after', '');
        Observer.Verify();
    end;

    // Key with IncludedFields and SumIndexFields (RR.Field(17)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_IncludedSum_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(17);
        asserterror FR.Value(X);
        Observer.ObserveError('inclsum_v31_aserr_value');
        Observer.Observe('inclsum_v31_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('inclsum_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('inclsum_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('inclsum_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('inclsum_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('inclsum_v31_aserr_value_after', '');
        Observer.Verify();
    end;

    // Key with IncludedFields and MaintainSqlIndex = false (RR.Field(18)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_IncludedNoSqlIndex_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(18);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'inclnosql_v0_tryfn_assign', Ok);
        Observer.Observe('inclnosql_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('inclnosql_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('inclnosql_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('inclnosql_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('inclnosql_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('inclnosql_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('inclnosql_v0_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Key with IncludedFields and MaintainSqlIndex = false (RR.Field(18)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_IncludedNoSqlIndex_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(18);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'inclnosql_v1_tryfn_assign', Ok);
        Observer.Observe('inclnosql_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('inclnosql_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('inclnosql_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('inclnosql_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('inclnosql_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('inclnosql_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('inclnosql_v1_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Key with IncludedFields and MaintainSqlIndex = false (RR.Field(18)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_IncludedNoSqlIndex_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(18);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'inclnosql_v1_tryfn_value', Ok);
        Observer.Observe('inclnosql_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('inclnosql_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('inclnosql_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('inclnosql_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('inclnosql_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('inclnosql_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('inclnosql_v1_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Key with IncludedFields and MaintainSqlIndex = false (RR.Field(18)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_IncludedNoSqlIndex_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(18);
        asserterror FR.Value := X;
        Observer.ObserveError('inclnosql_v1_aserr_assign');
        Observer.Observe('inclnosql_v1_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('inclnosql_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('inclnosql_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('inclnosql_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('inclnosql_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('inclnosql_v1_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Key with IncludedFields and MaintainSqlIndex = false (RR.Field(18)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_IncludedNoSqlIndex_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(18);
        asserterror FR.Value(X);
        Observer.ObserveError('inclnosql_v1_aserr_value');
        Observer.Observe('inclnosql_v1_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('inclnosql_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('inclnosql_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('inclnosql_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('inclnosql_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('inclnosql_v1_aserr_value_after', '');
        Observer.Verify();
    end;

    // Key with IncludedFields and MaintainSqlIndex = false (RR.Field(18)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_IncludedNoSqlIndex_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(18);
        asserterror FR.Value(X);
        Observer.ObserveError('inclnosql_v31_aserr_value');
        Observer.Observe('inclnosql_v31_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('inclnosql_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('inclnosql_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('inclnosql_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('inclnosql_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('inclnosql_v31_aserr_value_after', '');
        Observer.Verify();
    end;

    // Second in a secondary key of two fields with IncludedFields (RR.Field(19)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_IncludedSecondOfTwo_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(19);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'inclmulti_v0_tryfn_assign', Ok);
        Observer.Observe('inclmulti_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('inclmulti_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('inclmulti_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('inclmulti_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('inclmulti_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('inclmulti_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('inclmulti_v0_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Second in a secondary key of two fields with IncludedFields (RR.Field(19)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_IncludedSecondOfTwo_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(19);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'inclmulti_v1_tryfn_assign', Ok);
        Observer.Observe('inclmulti_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('inclmulti_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('inclmulti_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('inclmulti_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('inclmulti_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('inclmulti_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('inclmulti_v1_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Second in a secondary key of two fields with IncludedFields (RR.Field(19)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_IncludedSecondOfTwo_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(19);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'inclmulti_v1_tryfn_value', Ok);
        Observer.Observe('inclmulti_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('inclmulti_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('inclmulti_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('inclmulti_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('inclmulti_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('inclmulti_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('inclmulti_v1_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Second in a secondary key of two fields with IncludedFields (RR.Field(19)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_IncludedSecondOfTwo_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(19);
        asserterror FR.Value := X;
        Observer.ObserveError('inclmulti_v1_aserr_assign');
        Observer.Observe('inclmulti_v1_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('inclmulti_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('inclmulti_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('inclmulti_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('inclmulti_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('inclmulti_v1_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Second in a secondary key of two fields with IncludedFields (RR.Field(19)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_IncludedSecondOfTwo_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(19);
        asserterror FR.Value(X);
        Observer.ObserveError('inclmulti_v1_aserr_value');
        Observer.Observe('inclmulti_v1_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('inclmulti_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('inclmulti_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('inclmulti_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('inclmulti_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('inclmulti_v1_aserr_value_after', '');
        Observer.Verify();
    end;

    // Second in a secondary key of two fields with IncludedFields (RR.Field(19)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_IncludedSecondOfTwo_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(19);
        asserterror FR.Value(X);
        Observer.ObserveError('inclmulti_v31_aserr_value');
        Observer.Observe('inclmulti_v31_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('inclmulti_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('inclmulti_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('inclmulti_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('inclmulti_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('inclmulti_v31_aserr_value_after', '');
        Observer.Verify();
    end;

    // Second in a secondary key of three fields, the control (RR.Field(20)); X := 1, then FR.Value := X through a used TryFunction.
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
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(20);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'control_v1_tryfn_assign', Ok);
        Observer.Observe('control_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('control_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('control_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('control_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('control_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('control_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('control_v1_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Second in a secondary key of three fields, the control (RR.Field(20)); X := 1, then FR.Value(X) through a used TryFunction.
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
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(20);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'control_v1_tryfn_value', Ok);
        Observer.Observe('control_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('control_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('control_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('control_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('control_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('control_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('control_v1_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Second in a secondary key of three fields, the control (RR.Field(20)); X := 1, then FR.Value := X under a lone asserterror in this method.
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
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(20);
        asserterror FR.Value := X;
        Observer.ObserveError('control_v1_aserr_assign');
        Observer.Observe('control_v1_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('control_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('control_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('control_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('control_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('control_v1_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Second in a secondary key of three fields, the control (RR.Field(20)); X := 1, then FR.Value(X) under a lone asserterror in this method.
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
        RR.Open(Database::"LT FKX Shape Row");
        FR := RR.Field(20);
        asserterror FR.Value(X);
        Observer.ObserveError('control_v1_aserr_value');
        Observer.Observe('control_v1_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('control_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('control_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49480835092 on 27.5
        Observer.Expect('control_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('control_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('control_v1_aserr_value_after', '');
        Observer.Verify();
    end;
}
