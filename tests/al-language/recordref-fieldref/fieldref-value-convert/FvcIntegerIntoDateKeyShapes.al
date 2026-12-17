// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-value-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 73616 "LT FKP Shape Row", 73617 "LT FKP Date First PK Row", 73618 "LT FKP PK And
//   Key Row" and 73619 "LT FKP Non Clustered Row"; test codeunit 73616
// local object: the keys of the tables are what the tests measure.
// Probe (AL Runner issue 9264, AL Runner pull request 10784): a typed Integer of 0, 1 or 31 written through RR.Field(n) into a Date
//   field, for the key shapes that FvcIntegerIntoDateKeyPositions.al (codeunit 73612), FvcIntegerIntoPrimaryKeyDate.al (codeunit
//   73613) and corpus pull request 2219 (codeunit 73509) do not have: keys of three fields, more primary key shapes, and one key per
//   key property.
//   Measured by this pull request's CI run 49139281628 on 27.5, 28.5 and 29.0; the readings are asserted verbatim.
//   Finding: every key shape, every value, every frame and every form gives the answer pull request 2219 measured for a Date field
//   alone in a plain secondary key. Every TryFunction returns false (No), the field stays blank ('') and the tables of the three
//   primary key cells stay empty (_count 0):
//     BC 28.5 and 29.0: 'The format of the Date '<n>' does not match your device's date settings.\\Make sure that the day, month,
//       and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the
//       format 'yyyy-mm-dd'.' (Evaluate:Conversion), <n> the value written
//     BC 27.5 (#else): 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.' (Conversion)
//   Only the text and code lines are version-guarded; 28.5 and 29.0 agree on every reading.
//   KeyList_<Table>, the same on every version: the keys in the declared order, then $systemId; Active() is Yes for each, also for
//   the keys with MaintainSqlIndex = false and ObsoleteState = Pending.
//   Each cell is a Date field on a fresh RR.Open of the empty, non-temporary table. In table 73616 each is a field of its own, in one
//   key only:
//     FirstOfThree (first3)           field 4, first in a secondary key of three fields
//     SecondOfThree (second3)         field 5, second in a secondary key of three fields
//     ThirdOfThree (third3)           field 6, third in a secondary key of three fields
//     UniqueKey (unique)              field 7, alone in a key with Unique = true
//     IncludedFieldsKey (included)    field 8, alone in a key with IncludedFields = Amount
//     NoSqlIndexKey (nosqlidx)        field 9, alone in a key with MaintainSqlIndex = false
//     NoSiftIndexKey (nosift)         field 10, alone in a key with MaintainSiftIndex = false, no SumIndexFields
//     SumNoSiftIndexKey (sumnosift)   field 11, alone in a key with SumIndexFields = Amount and MaintainSiftIndex = false
//     SqlIndexKey (sqlidx)            field 12, alone in a key with SqlIndex = the same field
//     PendingKey (pending)            field 13, alone in a key with ObsoleteState = Pending
//   In tables of their own, with the Date field in the primary key:
//     PrimaryKeyFirst (pkfirst)       table 73617, RR.Field(1), first in the primary key of two fields (D2, Id)
//     PrimaryAndSecondary (pkandsec)  table 73618, RR.Field(2), second in the primary key (Id, D2) and alone in the secondary key S
//     NonClusteredPK (nonclust)       table 73619, RR.Field(1), the only field of the primary key, which has Clustered = false; the
//                                     secondary key ById (Id) is the clustered key
//   MaintainSiftIndex compiles without SumIndexFields, so it has a cell without them and a cell with them.
//   Cells Write_<Cell>_<n>_<Frame>_<Form>, n the value 0, 1 or 31 of the typed Integer X; Frame is TryFunction (Ok :=
//   TryAssign(FR, X) or TryValue(FR, X), FR by var, X a by-value Integer; reading <cell>_try) or AssertError (a lone asserterror
//   in the test method); Form is Assign (FR.Value := X) or Value (FR.Value(X)). The reading keys start with
//   <cell>_v<n>_<frame>_<form> (frame tryfn or aserr; form assign or value): |text and |code (ObserveError; 'none' for both when
//   the TryFunction returned true) and _after (Format(FR.Value, 0, 9) after the write).
//   The three primary key cells also read _count (RR.Count() after the write; the table was empty before it).
//   Each write test: Initialize() (DeleteAll of the four tables), X set, ClearLastError, RR.Open, FR := RR.Field(n), then the write;
//   nothing else runs between RR.Open and the write.
//   KeyList_<Table> reads how BC lists the keys: keycount (RR.KeyCount()) and key<i> (the field names of RR.KeyIndex(i) and its
//   Active()).
//   Not measured: the field reached through KeyIndex, FieldIndex or a KeyRef; keys of four or more fields; a primary key of three or
//   more fields; a Date field first in the primary key and also in a secondary key, or in both with the secondary key of several
//   fields; a Date field in a clustered secondary key, or second in a primary key that is not clustered; two key properties at once
//   (other than SumIndexFields with MaintainSiftIndex); a property on a key of several fields or on the primary key;
//   ObsoleteState = Removed; a key a table extension of another app declares; a key on a field an extension adds; a record state
//   other than a fresh RR.Open in these shapes; a temporary table;
//   values other than 0, 1 and 31; an Integer in a Variant, BigInteger, Decimal; FR.Validate; Time and DateTime fields in a key.
// BC versions: 27, 28, 29 by CI
table 73616 "LT FKP Shape Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; N; Integer) { }
        field(3; M; Integer) { }
        field(4; First3D; Date) { }
        field(5; Second3D; Date) { }
        field(6; Third3D; Date) { }
        field(7; UniqueD; Date) { }
        field(8; IncludedD; Date) { }
        field(9; NoSqlD; Date) { }
        field(10; NoSiftD; Date) { }
        field(11; SumNoSiftD; Date) { }
        field(12; SqlIdxD; Date) { }
        field(13; PendingD; Date) { }
        field(14; Amount; Decimal) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(FirstOf3; First3D, N, M) { }
        key(SecondOf3; N, Second3D, M) { }
        key(ThirdOf3; N, M, Third3D) { }
        key(Uniq; UniqueD) { Unique = true; }
        key(Included; IncludedD) { IncludedFields = Amount; }
        key(NoSql; NoSqlD) { MaintainSqlIndex = false; }
        key(NoSift; NoSiftD) { MaintainSiftIndex = false; }
        key(SumNoSift; SumNoSiftD) { SumIndexFields = Amount; MaintainSiftIndex = false; }
        key(SqlIdx; SqlIdxD) { SqlIndex = SqlIdxD; }
        key(Pending; PendingD) { ObsoleteState = Pending; ObsoleteReason = 'Probe of a pending obsolete key'; ObsoleteTag = '1.0'; }
    }
}

table 73617 "LT FKP Date First PK Row"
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
    }
}

table 73618 "LT FKP PK And Key Row"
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
        key(S; D2) { }
    }
}

table 73619 "LT FKP Non Clustered Row"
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

codeunit 73616 "LT FKP Key Shape Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // Every test's first line: the four tables start empty.
    local procedure Initialize()
    var
        ShapeRow: Record "LT FKP Shape Row";
        DateFirstRow: Record "LT FKP Date First PK Row";
        PkAndKeyRow: Record "LT FKP PK And Key Row";
        NonClusteredRow: Record "LT FKP Non Clustered Row";
    begin
        ShapeRow.DeleteAll();
        DateFirstRow.DeleteAll();
        PkAndKeyRow.DeleteAll();
        NonClusteredRow.DeleteAll();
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

    // The keys of table "LT FKP Shape Row" as BC lists them.
    [Test]
    procedure KeyList_Shapes()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT FKP Shape Row");
        ObserveKeys(Observer, RR);
        Observer.Expect('keycount', '12');
        Observer.Expect('key1', 'Id active=Yes');
        Observer.Expect('key2', 'First3D,N,M active=Yes');
        Observer.Expect('key3', 'N,Second3D,M active=Yes');
        Observer.Expect('key4', 'N,M,Third3D active=Yes');
        Observer.Expect('key5', 'UniqueD active=Yes');
        Observer.Expect('key6', 'IncludedD active=Yes');
        Observer.Expect('key7', 'NoSqlD active=Yes');
        Observer.Expect('key8', 'NoSiftD active=Yes');
        Observer.Expect('key9', 'SumNoSiftD active=Yes');
        Observer.Expect('key10', 'SqlIdxD active=Yes');
        Observer.Expect('key11', 'PendingD active=Yes');
        Observer.Expect('key12', '$systemId active=Yes');
        Observer.Verify();
    end;

    // The keys of table "LT FKP Date First PK Row" as BC lists them.
    [Test]
    procedure KeyList_PrimaryKeyFirst()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT FKP Date First PK Row");
        ObserveKeys(Observer, RR);
        Observer.Expect('keycount', '2');
        Observer.Expect('key1', 'D2,Id active=Yes');
        Observer.Expect('key2', '$systemId active=Yes');
        Observer.Verify();
    end;

    // The keys of table "LT FKP PK And Key Row" as BC lists them.
    [Test]
    procedure KeyList_PrimaryAndSecondary()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT FKP PK And Key Row");
        ObserveKeys(Observer, RR);
        Observer.Expect('keycount', '3');
        Observer.Expect('key1', 'Id,D2 active=Yes');
        Observer.Expect('key2', 'D2 active=Yes');
        Observer.Expect('key3', '$systemId active=Yes');
        Observer.Verify();
    end;

    // The keys of table "LT FKP Non Clustered Row" as BC lists them.
    [Test]
    procedure KeyList_NonClusteredPK()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Initialize();
        RR.Open(Database::"LT FKP Non Clustered Row");
        ObserveKeys(Observer, RR);
        Observer.Expect('keycount', '3');
        Observer.Expect('key1', 'D2 active=Yes');
        Observer.Expect('key2', 'Id active=Yes');
        Observer.Expect('key3', '$systemId active=Yes');
        Observer.Verify();
    end;

    // First in a secondary key of three fields (RR.Field(4)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_FirstOfThree_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(4);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'first3_v0_tryfn_assign', Ok);
        Observer.Observe('first3_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('first3_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('first3_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('first3_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('first3_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('first3_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('first3_v0_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // First in a secondary key of three fields (RR.Field(4)); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_FirstOfThree_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(4);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'first3_v0_tryfn_value', Ok);
        Observer.Observe('first3_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('first3_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('first3_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('first3_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('first3_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('first3_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('first3_v0_tryfn_value_after', '');
        Observer.Verify();
    end;

    // First in a secondary key of three fields (RR.Field(4)); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_FirstOfThree_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(4);
        asserterror FR.Value := X;
        Observer.ObserveError('first3_v0_aserr_assign');
        Observer.Observe('first3_v0_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('first3_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('first3_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('first3_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('first3_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('first3_v0_aserr_assign_after', '');
        Observer.Verify();
    end;

    // First in a secondary key of three fields (RR.Field(4)); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_FirstOfThree_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(4);
        asserterror FR.Value(X);
        Observer.ObserveError('first3_v0_aserr_value');
        Observer.Observe('first3_v0_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('first3_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('first3_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('first3_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('first3_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('first3_v0_aserr_value_after', '');
        Observer.Verify();
    end;

    // First in a secondary key of three fields (RR.Field(4)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_FirstOfThree_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(4);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'first3_v1_tryfn_assign', Ok);
        Observer.Observe('first3_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('first3_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('first3_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('first3_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('first3_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('first3_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('first3_v1_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // First in a secondary key of three fields (RR.Field(4)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_FirstOfThree_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(4);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'first3_v1_tryfn_value', Ok);
        Observer.Observe('first3_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('first3_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('first3_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('first3_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('first3_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('first3_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('first3_v1_tryfn_value_after', '');
        Observer.Verify();
    end;

    // First in a secondary key of three fields (RR.Field(4)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_FirstOfThree_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(4);
        asserterror FR.Value := X;
        Observer.ObserveError('first3_v1_aserr_assign');
        Observer.Observe('first3_v1_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('first3_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('first3_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('first3_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('first3_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('first3_v1_aserr_assign_after', '');
        Observer.Verify();
    end;

    // First in a secondary key of three fields (RR.Field(4)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_FirstOfThree_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(4);
        asserterror FR.Value(X);
        Observer.ObserveError('first3_v1_aserr_value');
        Observer.Observe('first3_v1_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('first3_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('first3_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('first3_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('first3_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('first3_v1_aserr_value_after', '');
        Observer.Verify();
    end;

    // First in a secondary key of three fields (RR.Field(4)); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_FirstOfThree_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(4);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'first3_v31_tryfn_assign', Ok);
        Observer.Observe('first3_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('first3_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('first3_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('first3_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('first3_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('first3_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('first3_v31_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // First in a secondary key of three fields (RR.Field(4)); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_FirstOfThree_31_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(4);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'first3_v31_tryfn_value', Ok);
        Observer.Observe('first3_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('first3_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('first3_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('first3_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('first3_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('first3_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('first3_v31_tryfn_value_after', '');
        Observer.Verify();
    end;

    // First in a secondary key of three fields (RR.Field(4)); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_FirstOfThree_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(4);
        asserterror FR.Value := X;
        Observer.ObserveError('first3_v31_aserr_assign');
        Observer.Observe('first3_v31_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('first3_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('first3_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('first3_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('first3_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('first3_v31_aserr_assign_after', '');
        Observer.Verify();
    end;

    // First in a secondary key of three fields (RR.Field(4)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_FirstOfThree_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(4);
        asserterror FR.Value(X);
        Observer.ObserveError('first3_v31_aserr_value');
        Observer.Observe('first3_v31_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('first3_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('first3_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('first3_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('first3_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('first3_v31_aserr_value_after', '');
        Observer.Verify();
    end;

    // Second in a secondary key of three fields (RR.Field(5)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_SecondOfThree_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(5);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'second3_v0_tryfn_assign', Ok);
        Observer.Observe('second3_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('second3_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('second3_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('second3_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('second3_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('second3_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('second3_v0_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Second in a secondary key of three fields (RR.Field(5)); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_SecondOfThree_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(5);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'second3_v0_tryfn_value', Ok);
        Observer.Observe('second3_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('second3_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('second3_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('second3_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('second3_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('second3_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('second3_v0_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Second in a secondary key of three fields (RR.Field(5)); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_SecondOfThree_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(5);
        asserterror FR.Value := X;
        Observer.ObserveError('second3_v0_aserr_assign');
        Observer.Observe('second3_v0_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('second3_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('second3_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('second3_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('second3_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('second3_v0_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Second in a secondary key of three fields (RR.Field(5)); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_SecondOfThree_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(5);
        asserterror FR.Value(X);
        Observer.ObserveError('second3_v0_aserr_value');
        Observer.Observe('second3_v0_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('second3_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('second3_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('second3_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('second3_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('second3_v0_aserr_value_after', '');
        Observer.Verify();
    end;

    // Second in a secondary key of three fields (RR.Field(5)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_SecondOfThree_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(5);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'second3_v1_tryfn_assign', Ok);
        Observer.Observe('second3_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('second3_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('second3_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('second3_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('second3_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('second3_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('second3_v1_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Second in a secondary key of three fields (RR.Field(5)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_SecondOfThree_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(5);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'second3_v1_tryfn_value', Ok);
        Observer.Observe('second3_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('second3_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('second3_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('second3_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('second3_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('second3_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('second3_v1_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Second in a secondary key of three fields (RR.Field(5)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_SecondOfThree_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(5);
        asserterror FR.Value := X;
        Observer.ObserveError('second3_v1_aserr_assign');
        Observer.Observe('second3_v1_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('second3_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('second3_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('second3_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('second3_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('second3_v1_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Second in a secondary key of three fields (RR.Field(5)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_SecondOfThree_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(5);
        asserterror FR.Value(X);
        Observer.ObserveError('second3_v1_aserr_value');
        Observer.Observe('second3_v1_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('second3_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('second3_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('second3_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('second3_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('second3_v1_aserr_value_after', '');
        Observer.Verify();
    end;

    // Second in a secondary key of three fields (RR.Field(5)); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_SecondOfThree_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(5);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'second3_v31_tryfn_assign', Ok);
        Observer.Observe('second3_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('second3_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('second3_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('second3_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('second3_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('second3_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('second3_v31_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Second in a secondary key of three fields (RR.Field(5)); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_SecondOfThree_31_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(5);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'second3_v31_tryfn_value', Ok);
        Observer.Observe('second3_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('second3_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('second3_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('second3_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('second3_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('second3_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('second3_v31_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Second in a secondary key of three fields (RR.Field(5)); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_SecondOfThree_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(5);
        asserterror FR.Value := X;
        Observer.ObserveError('second3_v31_aserr_assign');
        Observer.Observe('second3_v31_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('second3_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('second3_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('second3_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('second3_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('second3_v31_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Second in a secondary key of three fields (RR.Field(5)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_SecondOfThree_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(5);
        asserterror FR.Value(X);
        Observer.ObserveError('second3_v31_aserr_value');
        Observer.Observe('second3_v31_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('second3_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('second3_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('second3_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('second3_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('second3_v31_aserr_value_after', '');
        Observer.Verify();
    end;

    // Third in a secondary key of three fields (RR.Field(6)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_ThirdOfThree_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(6);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'third3_v0_tryfn_assign', Ok);
        Observer.Observe('third3_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('third3_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('third3_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('third3_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('third3_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('third3_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('third3_v0_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Third in a secondary key of three fields (RR.Field(6)); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_ThirdOfThree_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(6);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'third3_v0_tryfn_value', Ok);
        Observer.Observe('third3_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('third3_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('third3_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('third3_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('third3_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('third3_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('third3_v0_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Third in a secondary key of three fields (RR.Field(6)); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_ThirdOfThree_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(6);
        asserterror FR.Value := X;
        Observer.ObserveError('third3_v0_aserr_assign');
        Observer.Observe('third3_v0_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('third3_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('third3_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('third3_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('third3_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('third3_v0_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Third in a secondary key of three fields (RR.Field(6)); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_ThirdOfThree_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(6);
        asserterror FR.Value(X);
        Observer.ObserveError('third3_v0_aserr_value');
        Observer.Observe('third3_v0_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('third3_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('third3_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('third3_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('third3_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('third3_v0_aserr_value_after', '');
        Observer.Verify();
    end;

    // Third in a secondary key of three fields (RR.Field(6)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_ThirdOfThree_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(6);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'third3_v1_tryfn_assign', Ok);
        Observer.Observe('third3_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('third3_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('third3_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('third3_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('third3_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('third3_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('third3_v1_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Third in a secondary key of three fields (RR.Field(6)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_ThirdOfThree_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(6);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'third3_v1_tryfn_value', Ok);
        Observer.Observe('third3_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('third3_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('third3_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('third3_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('third3_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('third3_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('third3_v1_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Third in a secondary key of three fields (RR.Field(6)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_ThirdOfThree_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(6);
        asserterror FR.Value := X;
        Observer.ObserveError('third3_v1_aserr_assign');
        Observer.Observe('third3_v1_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('third3_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('third3_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('third3_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('third3_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('third3_v1_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Third in a secondary key of three fields (RR.Field(6)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_ThirdOfThree_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(6);
        asserterror FR.Value(X);
        Observer.ObserveError('third3_v1_aserr_value');
        Observer.Observe('third3_v1_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('third3_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('third3_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('third3_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('third3_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('third3_v1_aserr_value_after', '');
        Observer.Verify();
    end;

    // Third in a secondary key of three fields (RR.Field(6)); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_ThirdOfThree_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(6);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'third3_v31_tryfn_assign', Ok);
        Observer.Observe('third3_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('third3_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('third3_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('third3_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('third3_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('third3_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('third3_v31_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Third in a secondary key of three fields (RR.Field(6)); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_ThirdOfThree_31_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(6);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'third3_v31_tryfn_value', Ok);
        Observer.Observe('third3_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('third3_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('third3_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('third3_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('third3_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('third3_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('third3_v31_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Third in a secondary key of three fields (RR.Field(6)); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_ThirdOfThree_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(6);
        asserterror FR.Value := X;
        Observer.ObserveError('third3_v31_aserr_assign');
        Observer.Observe('third3_v31_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('third3_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('third3_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('third3_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('third3_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('third3_v31_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Third in a secondary key of three fields (RR.Field(6)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_ThirdOfThree_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(6);
        asserterror FR.Value(X);
        Observer.ObserveError('third3_v31_aserr_value');
        Observer.Observe('third3_v31_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('third3_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('third3_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('third3_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('third3_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('third3_v31_aserr_value_after', '');
        Observer.Verify();
    end;

    // Alone in a key with Unique = true (RR.Field(7)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_UniqueKey_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(7);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'unique_v0_tryfn_assign', Ok);
        Observer.Observe('unique_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('unique_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('unique_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('unique_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('unique_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('unique_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('unique_v0_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Alone in a key with Unique = true (RR.Field(7)); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_UniqueKey_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(7);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'unique_v0_tryfn_value', Ok);
        Observer.Observe('unique_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('unique_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('unique_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('unique_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('unique_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('unique_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('unique_v0_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Alone in a key with Unique = true (RR.Field(7)); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_UniqueKey_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(7);
        asserterror FR.Value := X;
        Observer.ObserveError('unique_v0_aserr_assign');
        Observer.Observe('unique_v0_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('unique_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('unique_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('unique_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('unique_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('unique_v0_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Alone in a key with Unique = true (RR.Field(7)); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_UniqueKey_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(7);
        asserterror FR.Value(X);
        Observer.ObserveError('unique_v0_aserr_value');
        Observer.Observe('unique_v0_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('unique_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('unique_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('unique_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('unique_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('unique_v0_aserr_value_after', '');
        Observer.Verify();
    end;

    // Alone in a key with Unique = true (RR.Field(7)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_UniqueKey_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(7);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'unique_v1_tryfn_assign', Ok);
        Observer.Observe('unique_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('unique_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('unique_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('unique_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('unique_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('unique_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('unique_v1_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Alone in a key with Unique = true (RR.Field(7)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_UniqueKey_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(7);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'unique_v1_tryfn_value', Ok);
        Observer.Observe('unique_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('unique_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('unique_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('unique_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('unique_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('unique_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('unique_v1_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Alone in a key with Unique = true (RR.Field(7)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_UniqueKey_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(7);
        asserterror FR.Value := X;
        Observer.ObserveError('unique_v1_aserr_assign');
        Observer.Observe('unique_v1_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('unique_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('unique_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('unique_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('unique_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('unique_v1_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Alone in a key with Unique = true (RR.Field(7)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_UniqueKey_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(7);
        asserterror FR.Value(X);
        Observer.ObserveError('unique_v1_aserr_value');
        Observer.Observe('unique_v1_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('unique_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('unique_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('unique_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('unique_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('unique_v1_aserr_value_after', '');
        Observer.Verify();
    end;

    // Alone in a key with Unique = true (RR.Field(7)); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_UniqueKey_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(7);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'unique_v31_tryfn_assign', Ok);
        Observer.Observe('unique_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('unique_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('unique_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('unique_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('unique_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('unique_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('unique_v31_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Alone in a key with Unique = true (RR.Field(7)); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_UniqueKey_31_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(7);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'unique_v31_tryfn_value', Ok);
        Observer.Observe('unique_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('unique_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('unique_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('unique_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('unique_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('unique_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('unique_v31_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Alone in a key with Unique = true (RR.Field(7)); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_UniqueKey_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(7);
        asserterror FR.Value := X;
        Observer.ObserveError('unique_v31_aserr_assign');
        Observer.Observe('unique_v31_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('unique_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('unique_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('unique_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('unique_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('unique_v31_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Alone in a key with Unique = true (RR.Field(7)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_UniqueKey_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(7);
        asserterror FR.Value(X);
        Observer.ObserveError('unique_v31_aserr_value');
        Observer.Observe('unique_v31_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('unique_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('unique_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('unique_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('unique_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('unique_v31_aserr_value_after', '');
        Observer.Verify();
    end;

    // Alone in a key with IncludedFields = Amount (RR.Field(8)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_IncludedFieldsKey_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(8);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'included_v0_tryfn_assign', Ok);
        Observer.Observe('included_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('included_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('included_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('included_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('included_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('included_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('included_v0_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Alone in a key with IncludedFields = Amount (RR.Field(8)); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_IncludedFieldsKey_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(8);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'included_v0_tryfn_value', Ok);
        Observer.Observe('included_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('included_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('included_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('included_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('included_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('included_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('included_v0_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Alone in a key with IncludedFields = Amount (RR.Field(8)); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_IncludedFieldsKey_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(8);
        asserterror FR.Value := X;
        Observer.ObserveError('included_v0_aserr_assign');
        Observer.Observe('included_v0_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('included_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('included_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('included_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('included_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('included_v0_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Alone in a key with IncludedFields = Amount (RR.Field(8)); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_IncludedFieldsKey_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(8);
        asserterror FR.Value(X);
        Observer.ObserveError('included_v0_aserr_value');
        Observer.Observe('included_v0_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('included_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('included_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('included_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('included_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('included_v0_aserr_value_after', '');
        Observer.Verify();
    end;

    // Alone in a key with IncludedFields = Amount (RR.Field(8)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_IncludedFieldsKey_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(8);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'included_v1_tryfn_assign', Ok);
        Observer.Observe('included_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('included_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('included_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('included_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('included_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('included_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('included_v1_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Alone in a key with IncludedFields = Amount (RR.Field(8)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_IncludedFieldsKey_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(8);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'included_v1_tryfn_value', Ok);
        Observer.Observe('included_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('included_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('included_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('included_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('included_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('included_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('included_v1_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Alone in a key with IncludedFields = Amount (RR.Field(8)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_IncludedFieldsKey_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(8);
        asserterror FR.Value := X;
        Observer.ObserveError('included_v1_aserr_assign');
        Observer.Observe('included_v1_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('included_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('included_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('included_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('included_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('included_v1_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Alone in a key with IncludedFields = Amount (RR.Field(8)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_IncludedFieldsKey_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(8);
        asserterror FR.Value(X);
        Observer.ObserveError('included_v1_aserr_value');
        Observer.Observe('included_v1_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('included_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('included_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('included_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('included_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('included_v1_aserr_value_after', '');
        Observer.Verify();
    end;

    // Alone in a key with IncludedFields = Amount (RR.Field(8)); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_IncludedFieldsKey_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(8);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'included_v31_tryfn_assign', Ok);
        Observer.Observe('included_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('included_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('included_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('included_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('included_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('included_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('included_v31_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Alone in a key with IncludedFields = Amount (RR.Field(8)); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_IncludedFieldsKey_31_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(8);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'included_v31_tryfn_value', Ok);
        Observer.Observe('included_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('included_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('included_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('included_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('included_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('included_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('included_v31_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Alone in a key with IncludedFields = Amount (RR.Field(8)); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_IncludedFieldsKey_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(8);
        asserterror FR.Value := X;
        Observer.ObserveError('included_v31_aserr_assign');
        Observer.Observe('included_v31_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('included_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('included_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('included_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('included_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('included_v31_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Alone in a key with IncludedFields = Amount (RR.Field(8)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_IncludedFieldsKey_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(8);
        asserterror FR.Value(X);
        Observer.ObserveError('included_v31_aserr_value');
        Observer.Observe('included_v31_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('included_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('included_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('included_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('included_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('included_v31_aserr_value_after', '');
        Observer.Verify();
    end;

    // Alone in a key with MaintainSqlIndex = false (RR.Field(9)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_NoSqlIndexKey_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(9);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nosqlidx_v0_tryfn_assign', Ok);
        Observer.Observe('nosqlidx_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('nosqlidx_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nosqlidx_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nosqlidx_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('nosqlidx_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nosqlidx_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nosqlidx_v0_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Alone in a key with MaintainSqlIndex = false (RR.Field(9)); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_NoSqlIndexKey_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(9);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nosqlidx_v0_tryfn_value', Ok);
        Observer.Observe('nosqlidx_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('nosqlidx_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nosqlidx_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nosqlidx_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('nosqlidx_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nosqlidx_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nosqlidx_v0_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Alone in a key with MaintainSqlIndex = false (RR.Field(9)); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_NoSqlIndexKey_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(9);
        asserterror FR.Value := X;
        Observer.ObserveError('nosqlidx_v0_aserr_assign');
        Observer.Observe('nosqlidx_v0_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('nosqlidx_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nosqlidx_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('nosqlidx_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nosqlidx_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nosqlidx_v0_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Alone in a key with MaintainSqlIndex = false (RR.Field(9)); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_NoSqlIndexKey_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(9);
        asserterror FR.Value(X);
        Observer.ObserveError('nosqlidx_v0_aserr_value');
        Observer.Observe('nosqlidx_v0_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('nosqlidx_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nosqlidx_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('nosqlidx_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nosqlidx_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nosqlidx_v0_aserr_value_after', '');
        Observer.Verify();
    end;

    // Alone in a key with MaintainSqlIndex = false (RR.Field(9)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_NoSqlIndexKey_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(9);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nosqlidx_v1_tryfn_assign', Ok);
        Observer.Observe('nosqlidx_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('nosqlidx_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nosqlidx_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nosqlidx_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('nosqlidx_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nosqlidx_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nosqlidx_v1_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Alone in a key with MaintainSqlIndex = false (RR.Field(9)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_NoSqlIndexKey_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(9);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nosqlidx_v1_tryfn_value', Ok);
        Observer.Observe('nosqlidx_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('nosqlidx_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nosqlidx_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nosqlidx_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('nosqlidx_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nosqlidx_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nosqlidx_v1_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Alone in a key with MaintainSqlIndex = false (RR.Field(9)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_NoSqlIndexKey_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(9);
        asserterror FR.Value := X;
        Observer.ObserveError('nosqlidx_v1_aserr_assign');
        Observer.Observe('nosqlidx_v1_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('nosqlidx_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nosqlidx_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('nosqlidx_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nosqlidx_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nosqlidx_v1_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Alone in a key with MaintainSqlIndex = false (RR.Field(9)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_NoSqlIndexKey_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(9);
        asserterror FR.Value(X);
        Observer.ObserveError('nosqlidx_v1_aserr_value');
        Observer.Observe('nosqlidx_v1_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('nosqlidx_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nosqlidx_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('nosqlidx_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nosqlidx_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nosqlidx_v1_aserr_value_after', '');
        Observer.Verify();
    end;

    // Alone in a key with MaintainSqlIndex = false (RR.Field(9)); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_NoSqlIndexKey_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(9);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nosqlidx_v31_tryfn_assign', Ok);
        Observer.Observe('nosqlidx_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('nosqlidx_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nosqlidx_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nosqlidx_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('nosqlidx_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nosqlidx_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nosqlidx_v31_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Alone in a key with MaintainSqlIndex = false (RR.Field(9)); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_NoSqlIndexKey_31_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(9);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nosqlidx_v31_tryfn_value', Ok);
        Observer.Observe('nosqlidx_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('nosqlidx_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nosqlidx_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nosqlidx_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('nosqlidx_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nosqlidx_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nosqlidx_v31_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Alone in a key with MaintainSqlIndex = false (RR.Field(9)); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_NoSqlIndexKey_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(9);
        asserterror FR.Value := X;
        Observer.ObserveError('nosqlidx_v31_aserr_assign');
        Observer.Observe('nosqlidx_v31_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('nosqlidx_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nosqlidx_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('nosqlidx_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nosqlidx_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nosqlidx_v31_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Alone in a key with MaintainSqlIndex = false (RR.Field(9)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_NoSqlIndexKey_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(9);
        asserterror FR.Value(X);
        Observer.ObserveError('nosqlidx_v31_aserr_value');
        Observer.Observe('nosqlidx_v31_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('nosqlidx_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nosqlidx_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('nosqlidx_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nosqlidx_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nosqlidx_v31_aserr_value_after', '');
        Observer.Verify();
    end;

    // Alone in a key with MaintainSiftIndex = false, no SumIndexFields (RR.Field(10)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_NoSiftIndexKey_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(10);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nosift_v0_tryfn_assign', Ok);
        Observer.Observe('nosift_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('nosift_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nosift_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nosift_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('nosift_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nosift_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nosift_v0_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Alone in a key with MaintainSiftIndex = false, no SumIndexFields (RR.Field(10)); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_NoSiftIndexKey_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(10);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nosift_v0_tryfn_value', Ok);
        Observer.Observe('nosift_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('nosift_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nosift_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nosift_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('nosift_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nosift_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nosift_v0_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Alone in a key with MaintainSiftIndex = false, no SumIndexFields (RR.Field(10)); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_NoSiftIndexKey_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(10);
        asserterror FR.Value := X;
        Observer.ObserveError('nosift_v0_aserr_assign');
        Observer.Observe('nosift_v0_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('nosift_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nosift_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('nosift_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nosift_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nosift_v0_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Alone in a key with MaintainSiftIndex = false, no SumIndexFields (RR.Field(10)); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_NoSiftIndexKey_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(10);
        asserterror FR.Value(X);
        Observer.ObserveError('nosift_v0_aserr_value');
        Observer.Observe('nosift_v0_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('nosift_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nosift_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('nosift_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nosift_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nosift_v0_aserr_value_after', '');
        Observer.Verify();
    end;

    // Alone in a key with MaintainSiftIndex = false, no SumIndexFields (RR.Field(10)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_NoSiftIndexKey_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(10);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nosift_v1_tryfn_assign', Ok);
        Observer.Observe('nosift_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('nosift_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nosift_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nosift_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('nosift_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nosift_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nosift_v1_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Alone in a key with MaintainSiftIndex = false, no SumIndexFields (RR.Field(10)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_NoSiftIndexKey_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(10);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nosift_v1_tryfn_value', Ok);
        Observer.Observe('nosift_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('nosift_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nosift_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nosift_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('nosift_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nosift_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nosift_v1_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Alone in a key with MaintainSiftIndex = false, no SumIndexFields (RR.Field(10)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_NoSiftIndexKey_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(10);
        asserterror FR.Value := X;
        Observer.ObserveError('nosift_v1_aserr_assign');
        Observer.Observe('nosift_v1_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('nosift_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nosift_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('nosift_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nosift_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nosift_v1_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Alone in a key with MaintainSiftIndex = false, no SumIndexFields (RR.Field(10)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_NoSiftIndexKey_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(10);
        asserterror FR.Value(X);
        Observer.ObserveError('nosift_v1_aserr_value');
        Observer.Observe('nosift_v1_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('nosift_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nosift_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('nosift_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nosift_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nosift_v1_aserr_value_after', '');
        Observer.Verify();
    end;

    // Alone in a key with MaintainSiftIndex = false, no SumIndexFields (RR.Field(10)); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_NoSiftIndexKey_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(10);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nosift_v31_tryfn_assign', Ok);
        Observer.Observe('nosift_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('nosift_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nosift_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nosift_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('nosift_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nosift_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nosift_v31_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Alone in a key with MaintainSiftIndex = false, no SumIndexFields (RR.Field(10)); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_NoSiftIndexKey_31_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(10);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nosift_v31_tryfn_value', Ok);
        Observer.Observe('nosift_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('nosift_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nosift_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nosift_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('nosift_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nosift_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nosift_v31_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Alone in a key with MaintainSiftIndex = false, no SumIndexFields (RR.Field(10)); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_NoSiftIndexKey_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(10);
        asserterror FR.Value := X;
        Observer.ObserveError('nosift_v31_aserr_assign');
        Observer.Observe('nosift_v31_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('nosift_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nosift_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('nosift_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nosift_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nosift_v31_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Alone in a key with MaintainSiftIndex = false, no SumIndexFields (RR.Field(10)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_NoSiftIndexKey_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(10);
        asserterror FR.Value(X);
        Observer.ObserveError('nosift_v31_aserr_value');
        Observer.Observe('nosift_v31_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('nosift_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nosift_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('nosift_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nosift_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nosift_v31_aserr_value_after', '');
        Observer.Verify();
    end;

    // Alone in a key with SumIndexFields = Amount and MaintainSiftIndex = false (RR.Field(11)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_SumNoSiftIndexKey_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(11);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'sumnosift_v0_tryfn_assign', Ok);
        Observer.Observe('sumnosift_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('sumnosift_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('sumnosift_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumnosift_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('sumnosift_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumnosift_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('sumnosift_v0_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Alone in a key with SumIndexFields = Amount and MaintainSiftIndex = false (RR.Field(11)); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_SumNoSiftIndexKey_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(11);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'sumnosift_v0_tryfn_value', Ok);
        Observer.Observe('sumnosift_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('sumnosift_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('sumnosift_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumnosift_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('sumnosift_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumnosift_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('sumnosift_v0_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Alone in a key with SumIndexFields = Amount and MaintainSiftIndex = false (RR.Field(11)); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_SumNoSiftIndexKey_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(11);
        asserterror FR.Value := X;
        Observer.ObserveError('sumnosift_v0_aserr_assign');
        Observer.Observe('sumnosift_v0_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('sumnosift_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumnosift_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('sumnosift_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumnosift_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('sumnosift_v0_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Alone in a key with SumIndexFields = Amount and MaintainSiftIndex = false (RR.Field(11)); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_SumNoSiftIndexKey_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(11);
        asserterror FR.Value(X);
        Observer.ObserveError('sumnosift_v0_aserr_value');
        Observer.Observe('sumnosift_v0_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('sumnosift_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumnosift_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('sumnosift_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumnosift_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('sumnosift_v0_aserr_value_after', '');
        Observer.Verify();
    end;

    // Alone in a key with SumIndexFields = Amount and MaintainSiftIndex = false (RR.Field(11)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_SumNoSiftIndexKey_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(11);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'sumnosift_v1_tryfn_assign', Ok);
        Observer.Observe('sumnosift_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('sumnosift_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('sumnosift_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumnosift_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('sumnosift_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumnosift_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('sumnosift_v1_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Alone in a key with SumIndexFields = Amount and MaintainSiftIndex = false (RR.Field(11)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_SumNoSiftIndexKey_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(11);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'sumnosift_v1_tryfn_value', Ok);
        Observer.Observe('sumnosift_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('sumnosift_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('sumnosift_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumnosift_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('sumnosift_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumnosift_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('sumnosift_v1_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Alone in a key with SumIndexFields = Amount and MaintainSiftIndex = false (RR.Field(11)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_SumNoSiftIndexKey_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(11);
        asserterror FR.Value := X;
        Observer.ObserveError('sumnosift_v1_aserr_assign');
        Observer.Observe('sumnosift_v1_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('sumnosift_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumnosift_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('sumnosift_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumnosift_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('sumnosift_v1_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Alone in a key with SumIndexFields = Amount and MaintainSiftIndex = false (RR.Field(11)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_SumNoSiftIndexKey_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(11);
        asserterror FR.Value(X);
        Observer.ObserveError('sumnosift_v1_aserr_value');
        Observer.Observe('sumnosift_v1_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('sumnosift_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumnosift_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('sumnosift_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumnosift_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('sumnosift_v1_aserr_value_after', '');
        Observer.Verify();
    end;

    // Alone in a key with SumIndexFields = Amount and MaintainSiftIndex = false (RR.Field(11)); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_SumNoSiftIndexKey_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(11);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'sumnosift_v31_tryfn_assign', Ok);
        Observer.Observe('sumnosift_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('sumnosift_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('sumnosift_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumnosift_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('sumnosift_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumnosift_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('sumnosift_v31_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Alone in a key with SumIndexFields = Amount and MaintainSiftIndex = false (RR.Field(11)); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_SumNoSiftIndexKey_31_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(11);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'sumnosift_v31_tryfn_value', Ok);
        Observer.Observe('sumnosift_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('sumnosift_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('sumnosift_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumnosift_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('sumnosift_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumnosift_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('sumnosift_v31_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Alone in a key with SumIndexFields = Amount and MaintainSiftIndex = false (RR.Field(11)); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_SumNoSiftIndexKey_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(11);
        asserterror FR.Value := X;
        Observer.ObserveError('sumnosift_v31_aserr_assign');
        Observer.Observe('sumnosift_v31_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('sumnosift_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumnosift_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('sumnosift_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumnosift_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('sumnosift_v31_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Alone in a key with SumIndexFields = Amount and MaintainSiftIndex = false (RR.Field(11)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_SumNoSiftIndexKey_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(11);
        asserterror FR.Value(X);
        Observer.ObserveError('sumnosift_v31_aserr_value');
        Observer.Observe('sumnosift_v31_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('sumnosift_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sumnosift_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('sumnosift_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sumnosift_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('sumnosift_v31_aserr_value_after', '');
        Observer.Verify();
    end;

    // Alone in a key with SqlIndex = the same field (RR.Field(12)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_SqlIndexKey_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(12);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'sqlidx_v0_tryfn_assign', Ok);
        Observer.Observe('sqlidx_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('sqlidx_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('sqlidx_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sqlidx_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('sqlidx_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sqlidx_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('sqlidx_v0_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Alone in a key with SqlIndex = the same field (RR.Field(12)); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_SqlIndexKey_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(12);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'sqlidx_v0_tryfn_value', Ok);
        Observer.Observe('sqlidx_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('sqlidx_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('sqlidx_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sqlidx_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('sqlidx_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sqlidx_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('sqlidx_v0_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Alone in a key with SqlIndex = the same field (RR.Field(12)); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_SqlIndexKey_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(12);
        asserterror FR.Value := X;
        Observer.ObserveError('sqlidx_v0_aserr_assign');
        Observer.Observe('sqlidx_v0_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('sqlidx_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sqlidx_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('sqlidx_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sqlidx_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('sqlidx_v0_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Alone in a key with SqlIndex = the same field (RR.Field(12)); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_SqlIndexKey_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(12);
        asserterror FR.Value(X);
        Observer.ObserveError('sqlidx_v0_aserr_value');
        Observer.Observe('sqlidx_v0_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('sqlidx_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sqlidx_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('sqlidx_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sqlidx_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('sqlidx_v0_aserr_value_after', '');
        Observer.Verify();
    end;

    // Alone in a key with SqlIndex = the same field (RR.Field(12)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_SqlIndexKey_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(12);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'sqlidx_v1_tryfn_assign', Ok);
        Observer.Observe('sqlidx_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('sqlidx_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('sqlidx_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sqlidx_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('sqlidx_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sqlidx_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('sqlidx_v1_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Alone in a key with SqlIndex = the same field (RR.Field(12)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_SqlIndexKey_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(12);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'sqlidx_v1_tryfn_value', Ok);
        Observer.Observe('sqlidx_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('sqlidx_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('sqlidx_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sqlidx_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('sqlidx_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sqlidx_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('sqlidx_v1_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Alone in a key with SqlIndex = the same field (RR.Field(12)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_SqlIndexKey_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(12);
        asserterror FR.Value := X;
        Observer.ObserveError('sqlidx_v1_aserr_assign');
        Observer.Observe('sqlidx_v1_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('sqlidx_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sqlidx_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('sqlidx_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sqlidx_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('sqlidx_v1_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Alone in a key with SqlIndex = the same field (RR.Field(12)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_SqlIndexKey_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(12);
        asserterror FR.Value(X);
        Observer.ObserveError('sqlidx_v1_aserr_value');
        Observer.Observe('sqlidx_v1_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('sqlidx_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sqlidx_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('sqlidx_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sqlidx_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('sqlidx_v1_aserr_value_after', '');
        Observer.Verify();
    end;

    // Alone in a key with SqlIndex = the same field (RR.Field(12)); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_SqlIndexKey_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(12);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'sqlidx_v31_tryfn_assign', Ok);
        Observer.Observe('sqlidx_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('sqlidx_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('sqlidx_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sqlidx_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('sqlidx_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sqlidx_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('sqlidx_v31_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Alone in a key with SqlIndex = the same field (RR.Field(12)); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_SqlIndexKey_31_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(12);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'sqlidx_v31_tryfn_value', Ok);
        Observer.Observe('sqlidx_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('sqlidx_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('sqlidx_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sqlidx_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('sqlidx_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sqlidx_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('sqlidx_v31_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Alone in a key with SqlIndex = the same field (RR.Field(12)); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_SqlIndexKey_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(12);
        asserterror FR.Value := X;
        Observer.ObserveError('sqlidx_v31_aserr_assign');
        Observer.Observe('sqlidx_v31_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('sqlidx_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sqlidx_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('sqlidx_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sqlidx_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('sqlidx_v31_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Alone in a key with SqlIndex = the same field (RR.Field(12)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_SqlIndexKey_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(12);
        asserterror FR.Value(X);
        Observer.ObserveError('sqlidx_v31_aserr_value');
        Observer.Observe('sqlidx_v31_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('sqlidx_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('sqlidx_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('sqlidx_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('sqlidx_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('sqlidx_v31_aserr_value_after', '');
        Observer.Verify();
    end;

    // Alone in a key with ObsoleteState = Pending (RR.Field(13)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PendingKey_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(13);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pending_v0_tryfn_assign', Ok);
        Observer.Observe('pending_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('pending_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pending_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pending_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('pending_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pending_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pending_v0_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Alone in a key with ObsoleteState = Pending (RR.Field(13)); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PendingKey_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(13);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pending_v0_tryfn_value', Ok);
        Observer.Observe('pending_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('pending_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('pending_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pending_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('pending_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pending_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('pending_v0_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Alone in a key with ObsoleteState = Pending (RR.Field(13)); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PendingKey_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(13);
        asserterror FR.Value := X;
        Observer.ObserveError('pending_v0_aserr_assign');
        Observer.Observe('pending_v0_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('pending_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pending_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('pending_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pending_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('pending_v0_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Alone in a key with ObsoleteState = Pending (RR.Field(13)); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PendingKey_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(13);
        asserterror FR.Value(X);
        Observer.ObserveError('pending_v0_aserr_value');
        Observer.Observe('pending_v0_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('pending_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pending_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('pending_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pending_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pending_v0_aserr_value_after', '');
        Observer.Verify();
    end;

    // Alone in a key with ObsoleteState = Pending (RR.Field(13)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PendingKey_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(13);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pending_v1_tryfn_assign', Ok);
        Observer.Observe('pending_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('pending_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pending_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pending_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('pending_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pending_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pending_v1_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Alone in a key with ObsoleteState = Pending (RR.Field(13)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PendingKey_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(13);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pending_v1_tryfn_value', Ok);
        Observer.Observe('pending_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('pending_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('pending_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pending_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('pending_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pending_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('pending_v1_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Alone in a key with ObsoleteState = Pending (RR.Field(13)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PendingKey_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(13);
        asserterror FR.Value := X;
        Observer.ObserveError('pending_v1_aserr_assign');
        Observer.Observe('pending_v1_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('pending_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pending_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('pending_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pending_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('pending_v1_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Alone in a key with ObsoleteState = Pending (RR.Field(13)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PendingKey_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(13);
        asserterror FR.Value(X);
        Observer.ObserveError('pending_v1_aserr_value');
        Observer.Observe('pending_v1_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('pending_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pending_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('pending_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pending_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pending_v1_aserr_value_after', '');
        Observer.Verify();
    end;

    // Alone in a key with ObsoleteState = Pending (RR.Field(13)); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PendingKey_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(13);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pending_v31_tryfn_assign', Ok);
        Observer.Observe('pending_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('pending_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pending_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pending_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('pending_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pending_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pending_v31_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Alone in a key with ObsoleteState = Pending (RR.Field(13)); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PendingKey_31_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(13);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pending_v31_tryfn_value', Ok);
        Observer.Observe('pending_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('pending_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('pending_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pending_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('pending_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pending_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('pending_v31_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Alone in a key with ObsoleteState = Pending (RR.Field(13)); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PendingKey_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(13);
        asserterror FR.Value := X;
        Observer.ObserveError('pending_v31_aserr_assign');
        Observer.Observe('pending_v31_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('pending_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pending_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('pending_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pending_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('pending_v31_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Alone in a key with ObsoleteState = Pending (RR.Field(13)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PendingKey_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKP Shape Row");
        FR := RR.Field(13);
        asserterror FR.Value(X);
        Observer.ObserveError('pending_v31_aserr_value');
        Observer.Observe('pending_v31_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('pending_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pending_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('pending_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pending_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pending_v31_aserr_value_after', '');
        Observer.Verify();
    end;

    // First in a primary key of two fields (RR.Field(1)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PrimaryKeyFirst_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Date First PK Row");
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pkfirst_v0_tryfn_assign', Ok);
        Observer.Observe('pkfirst_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkfirst_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('pkfirst_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pkfirst_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pkfirst_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('pkfirst_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pkfirst_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pkfirst_v0_tryfn_assign_after', '');
        Observer.Expect('pkfirst_v0_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // First in a primary key of two fields (RR.Field(1)); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PrimaryKeyFirst_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Date First PK Row");
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pkfirst_v0_tryfn_value', Ok);
        Observer.Observe('pkfirst_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkfirst_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('pkfirst_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('pkfirst_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pkfirst_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('pkfirst_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pkfirst_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('pkfirst_v0_tryfn_value_after', '');
        Observer.Expect('pkfirst_v0_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // First in a primary key of two fields (RR.Field(1)); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryKeyFirst_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKP Date First PK Row");
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('pkfirst_v0_aserr_assign');
        Observer.Observe('pkfirst_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkfirst_v0_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pkfirst_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pkfirst_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('pkfirst_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pkfirst_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('pkfirst_v0_aserr_assign_after', '');
        Observer.Expect('pkfirst_v0_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // First in a primary key of two fields (RR.Field(1)); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryKeyFirst_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKP Date First PK Row");
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('pkfirst_v0_aserr_value');
        Observer.Observe('pkfirst_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkfirst_v0_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pkfirst_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pkfirst_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('pkfirst_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pkfirst_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pkfirst_v0_aserr_value_after', '');
        Observer.Expect('pkfirst_v0_aserr_value_count', '0');
        Observer.Verify();
    end;

    // First in a primary key of two fields (RR.Field(1)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PrimaryKeyFirst_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Date First PK Row");
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pkfirst_v1_tryfn_assign', Ok);
        Observer.Observe('pkfirst_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkfirst_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('pkfirst_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pkfirst_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pkfirst_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('pkfirst_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pkfirst_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pkfirst_v1_tryfn_assign_after', '');
        Observer.Expect('pkfirst_v1_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // First in a primary key of two fields (RR.Field(1)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PrimaryKeyFirst_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Date First PK Row");
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pkfirst_v1_tryfn_value', Ok);
        Observer.Observe('pkfirst_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkfirst_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('pkfirst_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('pkfirst_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pkfirst_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('pkfirst_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pkfirst_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('pkfirst_v1_tryfn_value_after', '');
        Observer.Expect('pkfirst_v1_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // First in a primary key of two fields (RR.Field(1)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryKeyFirst_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKP Date First PK Row");
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('pkfirst_v1_aserr_assign');
        Observer.Observe('pkfirst_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkfirst_v1_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pkfirst_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pkfirst_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('pkfirst_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pkfirst_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('pkfirst_v1_aserr_assign_after', '');
        Observer.Expect('pkfirst_v1_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // First in a primary key of two fields (RR.Field(1)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryKeyFirst_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKP Date First PK Row");
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('pkfirst_v1_aserr_value');
        Observer.Observe('pkfirst_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkfirst_v1_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pkfirst_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pkfirst_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('pkfirst_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pkfirst_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pkfirst_v1_aserr_value_after', '');
        Observer.Expect('pkfirst_v1_aserr_value_count', '0');
        Observer.Verify();
    end;

    // First in a primary key of two fields (RR.Field(1)); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PrimaryKeyFirst_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Date First PK Row");
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pkfirst_v31_tryfn_assign', Ok);
        Observer.Observe('pkfirst_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkfirst_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('pkfirst_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pkfirst_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pkfirst_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('pkfirst_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pkfirst_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pkfirst_v31_tryfn_assign_after', '');
        Observer.Expect('pkfirst_v31_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // First in a primary key of two fields (RR.Field(1)); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PrimaryKeyFirst_31_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Date First PK Row");
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pkfirst_v31_tryfn_value', Ok);
        Observer.Observe('pkfirst_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkfirst_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('pkfirst_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('pkfirst_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pkfirst_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('pkfirst_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pkfirst_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('pkfirst_v31_tryfn_value_after', '');
        Observer.Expect('pkfirst_v31_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // First in a primary key of two fields (RR.Field(1)); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryKeyFirst_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKP Date First PK Row");
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('pkfirst_v31_aserr_assign');
        Observer.Observe('pkfirst_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkfirst_v31_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pkfirst_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pkfirst_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('pkfirst_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pkfirst_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('pkfirst_v31_aserr_assign_after', '');
        Observer.Expect('pkfirst_v31_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // First in a primary key of two fields (RR.Field(1)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryKeyFirst_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKP Date First PK Row");
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('pkfirst_v31_aserr_value');
        Observer.Observe('pkfirst_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkfirst_v31_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pkfirst_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pkfirst_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('pkfirst_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pkfirst_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pkfirst_v31_aserr_value_after', '');
        Observer.Expect('pkfirst_v31_aserr_value_count', '0');
        Observer.Verify();
    end;

    // Second in the primary key and alone in a secondary key (RR.Field(2)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PrimaryAndSecondary_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP PK And Key Row");
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pkandsec_v0_tryfn_assign', Ok);
        Observer.Observe('pkandsec_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkandsec_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('pkandsec_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pkandsec_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pkandsec_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('pkandsec_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pkandsec_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pkandsec_v0_tryfn_assign_after', '');
        Observer.Expect('pkandsec_v0_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // Second in the primary key and alone in a secondary key (RR.Field(2)); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PrimaryAndSecondary_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKP PK And Key Row");
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pkandsec_v0_tryfn_value', Ok);
        Observer.Observe('pkandsec_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkandsec_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('pkandsec_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('pkandsec_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pkandsec_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('pkandsec_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pkandsec_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('pkandsec_v0_tryfn_value_after', '');
        Observer.Expect('pkandsec_v0_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // Second in the primary key and alone in a secondary key (RR.Field(2)); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryAndSecondary_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKP PK And Key Row");
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('pkandsec_v0_aserr_assign');
        Observer.Observe('pkandsec_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkandsec_v0_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pkandsec_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pkandsec_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('pkandsec_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pkandsec_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('pkandsec_v0_aserr_assign_after', '');
        Observer.Expect('pkandsec_v0_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // Second in the primary key and alone in a secondary key (RR.Field(2)); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryAndSecondary_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKP PK And Key Row");
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('pkandsec_v0_aserr_value');
        Observer.Observe('pkandsec_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkandsec_v0_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pkandsec_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pkandsec_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('pkandsec_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pkandsec_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pkandsec_v0_aserr_value_after', '');
        Observer.Expect('pkandsec_v0_aserr_value_count', '0');
        Observer.Verify();
    end;

    // Second in the primary key and alone in a secondary key (RR.Field(2)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PrimaryAndSecondary_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP PK And Key Row");
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pkandsec_v1_tryfn_assign', Ok);
        Observer.Observe('pkandsec_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkandsec_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('pkandsec_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pkandsec_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pkandsec_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('pkandsec_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pkandsec_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pkandsec_v1_tryfn_assign_after', '');
        Observer.Expect('pkandsec_v1_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // Second in the primary key and alone in a secondary key (RR.Field(2)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PrimaryAndSecondary_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKP PK And Key Row");
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pkandsec_v1_tryfn_value', Ok);
        Observer.Observe('pkandsec_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkandsec_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('pkandsec_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('pkandsec_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pkandsec_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('pkandsec_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pkandsec_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('pkandsec_v1_tryfn_value_after', '');
        Observer.Expect('pkandsec_v1_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // Second in the primary key and alone in a secondary key (RR.Field(2)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryAndSecondary_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKP PK And Key Row");
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('pkandsec_v1_aserr_assign');
        Observer.Observe('pkandsec_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkandsec_v1_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pkandsec_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pkandsec_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('pkandsec_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pkandsec_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('pkandsec_v1_aserr_assign_after', '');
        Observer.Expect('pkandsec_v1_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // Second in the primary key and alone in a secondary key (RR.Field(2)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryAndSecondary_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKP PK And Key Row");
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('pkandsec_v1_aserr_value');
        Observer.Observe('pkandsec_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkandsec_v1_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pkandsec_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pkandsec_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('pkandsec_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pkandsec_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pkandsec_v1_aserr_value_after', '');
        Observer.Expect('pkandsec_v1_aserr_value_count', '0');
        Observer.Verify();
    end;

    // Second in the primary key and alone in a secondary key (RR.Field(2)); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_PrimaryAndSecondary_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP PK And Key Row");
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'pkandsec_v31_tryfn_assign', Ok);
        Observer.Observe('pkandsec_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkandsec_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('pkandsec_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('pkandsec_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pkandsec_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('pkandsec_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pkandsec_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('pkandsec_v31_tryfn_assign_after', '');
        Observer.Expect('pkandsec_v31_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // Second in the primary key and alone in a secondary key (RR.Field(2)); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_PrimaryAndSecondary_31_TryFunction_Value()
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
        RR.Open(Database::"LT FKP PK And Key Row");
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'pkandsec_v31_tryfn_value', Ok);
        Observer.Observe('pkandsec_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkandsec_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('pkandsec_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('pkandsec_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pkandsec_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('pkandsec_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pkandsec_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('pkandsec_v31_tryfn_value_after', '');
        Observer.Expect('pkandsec_v31_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // Second in the primary key and alone in a secondary key (RR.Field(2)); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryAndSecondary_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKP PK And Key Row");
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('pkandsec_v31_aserr_assign');
        Observer.Observe('pkandsec_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkandsec_v31_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pkandsec_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pkandsec_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('pkandsec_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pkandsec_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('pkandsec_v31_aserr_assign_after', '');
        Observer.Expect('pkandsec_v31_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // Second in the primary key and alone in a secondary key (RR.Field(2)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_PrimaryAndSecondary_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKP PK And Key Row");
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('pkandsec_v31_aserr_value');
        Observer.Observe('pkandsec_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('pkandsec_v31_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('pkandsec_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('pkandsec_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('pkandsec_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('pkandsec_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('pkandsec_v31_aserr_value_after', '');
        Observer.Expect('pkandsec_v31_aserr_value_count', '0');
        Observer.Verify();
    end;

    // The only field of a primary key with Clustered = false (RR.Field(1)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_NonClusteredPK_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Non Clustered Row");
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nonclust_v0_tryfn_assign', Ok);
        Observer.Observe('nonclust_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nonclust_v0_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('nonclust_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nonclust_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nonclust_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('nonclust_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nonclust_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nonclust_v0_tryfn_assign_after', '');
        Observer.Expect('nonclust_v0_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // The only field of a primary key with Clustered = false (RR.Field(1)); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_NonClusteredPK_0_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Non Clustered Row");
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nonclust_v0_tryfn_value', Ok);
        Observer.Observe('nonclust_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nonclust_v0_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('nonclust_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nonclust_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nonclust_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('nonclust_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nonclust_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nonclust_v0_tryfn_value_after', '');
        Observer.Expect('nonclust_v0_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // The only field of a primary key with Clustered = false (RR.Field(1)); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_NonClusteredPK_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKP Non Clustered Row");
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('nonclust_v0_aserr_assign');
        Observer.Observe('nonclust_v0_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nonclust_v0_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nonclust_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nonclust_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('nonclust_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nonclust_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nonclust_v0_aserr_assign_after', '');
        Observer.Expect('nonclust_v0_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // The only field of a primary key with Clustered = false (RR.Field(1)); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_NonClusteredPK_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FKP Non Clustered Row");
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('nonclust_v0_aserr_value');
        Observer.Observe('nonclust_v0_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nonclust_v0_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nonclust_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nonclust_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('nonclust_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nonclust_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nonclust_v0_aserr_value_after', '');
        Observer.Expect('nonclust_v0_aserr_value_count', '0');
        Observer.Verify();
    end;

    // The only field of a primary key with Clustered = false (RR.Field(1)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_NonClusteredPK_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Non Clustered Row");
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nonclust_v1_tryfn_assign', Ok);
        Observer.Observe('nonclust_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nonclust_v1_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('nonclust_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nonclust_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nonclust_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('nonclust_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nonclust_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nonclust_v1_tryfn_assign_after', '');
        Observer.Expect('nonclust_v1_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // The only field of a primary key with Clustered = false (RR.Field(1)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_NonClusteredPK_1_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Non Clustered Row");
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nonclust_v1_tryfn_value', Ok);
        Observer.Observe('nonclust_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nonclust_v1_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('nonclust_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nonclust_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nonclust_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('nonclust_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nonclust_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nonclust_v1_tryfn_value_after', '');
        Observer.Expect('nonclust_v1_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // The only field of a primary key with Clustered = false (RR.Field(1)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_NonClusteredPK_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKP Non Clustered Row");
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('nonclust_v1_aserr_assign');
        Observer.Observe('nonclust_v1_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nonclust_v1_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nonclust_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nonclust_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('nonclust_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nonclust_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nonclust_v1_aserr_assign_after', '');
        Observer.Expect('nonclust_v1_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // The only field of a primary key with Clustered = false (RR.Field(1)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_NonClusteredPK_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FKP Non Clustered Row");
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('nonclust_v1_aserr_value');
        Observer.Observe('nonclust_v1_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nonclust_v1_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nonclust_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nonclust_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('nonclust_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nonclust_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nonclust_v1_aserr_value_after', '');
        Observer.Expect('nonclust_v1_aserr_value_count', '0');
        Observer.Verify();
    end;

    // The only field of a primary key with Clustered = false (RR.Field(1)); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_NonClusteredPK_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FKP Non Clustered Row");
        FR := RR.Field(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nonclust_v31_tryfn_assign', Ok);
        Observer.Observe('nonclust_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nonclust_v31_tryfn_assign_count', Format(RR.Count()));
        Observer.Expect('nonclust_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nonclust_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nonclust_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('nonclust_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nonclust_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nonclust_v31_tryfn_assign_after', '');
        Observer.Expect('nonclust_v31_tryfn_assign_count', '0');
        Observer.Verify();
    end;

    // The only field of a primary key with Clustered = false (RR.Field(1)); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_NonClusteredPK_31_TryFunction_Value()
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
        RR.Open(Database::"LT FKP Non Clustered Row");
        FR := RR.Field(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nonclust_v31_tryfn_value', Ok);
        Observer.Observe('nonclust_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nonclust_v31_tryfn_value_count', Format(RR.Count()));
        Observer.Expect('nonclust_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nonclust_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nonclust_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('nonclust_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nonclust_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nonclust_v31_tryfn_value_after', '');
        Observer.Expect('nonclust_v31_tryfn_value_count', '0');
        Observer.Verify();
    end;

    // The only field of a primary key with Clustered = false (RR.Field(1)); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_NonClusteredPK_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKP Non Clustered Row");
        FR := RR.Field(1);
        asserterror FR.Value := X;
        Observer.ObserveError('nonclust_v31_aserr_assign');
        Observer.Observe('nonclust_v31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Observe('nonclust_v31_aserr_assign_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nonclust_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nonclust_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('nonclust_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nonclust_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nonclust_v31_aserr_assign_after', '');
        Observer.Expect('nonclust_v31_aserr_assign_count', '0');
        Observer.Verify();
    end;

    // The only field of a primary key with Clustered = false (RR.Field(1)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_NonClusteredPK_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FKP Non Clustered Row");
        FR := RR.Field(1);
        asserterror FR.Value(X);
        Observer.ObserveError('nonclust_v31_aserr_value');
        Observer.Observe('nonclust_v31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Observe('nonclust_v31_aserr_value_count', Format(RR.Count()));
#if BC28PLUS
        Observer.Expect('nonclust_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nonclust_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49139281628 on 27.5
        Observer.Expect('nonclust_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nonclust_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nonclust_v31_aserr_value_after', '');
        Observer.Expect('nonclust_v31_aserr_value_count', '0');
        Observer.Verify();
    end;
}
