// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-value-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own table 73509 "LT FSK Row"; test codeunit 73509
// Probe (AL Runner issue 9264, AL Runner pull request 10659): a typed Integer of 0, 1 or 31 written through a FieldRef into a Date
//   field that is the only field of a secondary key. FvcIntegerIntoDateAssertError.al (codeunit 73485),
//   FvcTemporalIntoNumberPlaces.al (codeunit 73493) and FvcIntegerIntoDateRecordStates.al (codeunit 73494) measured the same writes
//   into a Date field that is in no key. This file measures the Date field of a secondary key, reached by its number and through
//   the key, next to a Date field in no key of the same table as the control.
//   Measured by this pull request's CI run 49122412538 on 27.5, 28.5 and 29.0; the readings are asserted verbatim.
//   Finding: every route (Field, KeyIndex, KeyRef and the NoKey control), every value (0, 1, 31), every frame and every form gives
//   the same answer on each version, so a Date field that is the only field of a secondary key takes these writes like a Date
//   field in no key. Every TryFunction returns false (No) and the field stays blank (''):
//     BC 28.5 and 29.0: 'The format of the Date '<n>' does not match your device's date settings.\\Make sure that the day, month,
//       and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the
//       format 'yyyy-mm-dd'.' (Evaluate:Conversion), <n> the value written
//     BC 27.5 (#else): 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.' (Conversion)
//   Only the text and code lines are version-guarded; 28.5 and 29.0 agree on every reading. KeyIndexFieldNumber: on every
//   version RR.KeyIndex(2).FieldIndex(1) is field 2 (D2), keyidx_is_d2 Yes, and RR.KeyCount() is 3.
//   Table 73509: Id (field 1, Integer, the primary key PK), D2 (field 2, Date, the only field of the secondary key S) and DateF
//   (field 3, Date, in no key). Keys in this order: key(PK; Id), key(S; D2).
//   Routes (<Route> in the test name, <route> in the reading keys), each on a fresh RR.Open of the empty, non-temporary table:
//     Field (field)        FR := RR.Field(2)
//     KeyIndex (keyidx)    FR := RR.KeyIndex(2).FieldIndex(1)
//     KeyRef (keyref)      KR := RR.KeyIndex(2); FR := KR.FieldIndex(1) (KR: a KeyRef variable)
//     NoKey (nokey)        control: FR := RR.Field(3), the Date field in no key
//   Cells Write_<Route>_<n>_<Frame>_<Form>, n the value 0, 1 or 31 of the typed Integer X; Frame is TryFunction (Ok :=
//   TryAssign(FR, X) or TryValue(FR, X), FR by var, X a by-value Integer; reading <cell>_try) or AssertError (a lone asserterror
//   in the test method); Form is Assign (FR.Value := X) or Value (FR.Value(X)). The cell key is <route>_v<n>_<frame>_<form> (frame
//   tryfn or aserr; form assign or value). Readings: <cell>|text and <cell>|code (ObserveError; 'none' for both when the
//   TryFunction returned true) and <cell>_after (Format(FR.Value, 0, 9) after the write).
//   Each write test: Initialize() (DeleteAll), X set, ClearLastError, RR.Open, the route, then the write; nothing else runs between
//   the route and the write.
//   KeyIndexFieldNumber reads what the KeyIndex(2).FieldIndex(1) FieldRef points at: keyidx_number (its Number), keyidx_name (its
//   Name), keyidx_is_d2 (Format(Number = RR.Field(2).Number)), and keycount (RR.KeyCount()).
//   Not measured: a Date field in the primary key, a Date field second in a key or in a key of several fields, a disabled key
//   (Enabled = false), a key of a table extension; values other than 0, 1 and 31; an Integer in a Variant, BigInteger, Decimal;
//   FR.Validate; record states other than a fresh RR.Open; RR.CurrentKeyIndex or SetCurrentKey before the write; Time and
//   DateTime fields in a key.
// BC versions: 27, 28, 29 by CI
table 73509 "LT FSK Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; D2; Date) { }
        field(3; DateF; Date) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(S; D2) { }
    }
}

codeunit 73509 "LT FSK Secondary Key Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // Every test's first line: the table starts empty.
    local procedure Initialize()
    var
        Row: Record "LT FSK Row";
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

    // What RR.KeyIndex(2).FieldIndex(1) points at: the field number and name, whether that is D2's number, and the key count.
    [Test]
    procedure KeyIndexFieldNumber()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        D2Ref: FieldRef;
    begin
        Initialize();
        RR.Open(Database::"LT FSK Row");
        FR := RR.KeyIndex(2).FieldIndex(1);
        D2Ref := RR.Field(2);
        Observer.Observe('keyidx_number', Format(FR.Number));
        Observer.Observe('keyidx_name', FR.Name);
        Observer.Observe('keyidx_is_d2', Format(FR.Number = D2Ref.Number));
        Observer.Observe('keycount', Format(RR.KeyCount()));
        Observer.Expect('keyidx_number', '2');
        Observer.Expect('keyidx_name', 'D2');
        Observer.Expect('keyidx_is_d2', 'Yes');
        Observer.Expect('keycount', '3');
        Observer.Verify();
    end;

    // Route Field (FR := RR.Field(2), D2 named by its number); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Field_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FSK Row");
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'field_v0_tryfn_assign', Ok);
        Observer.Observe('field_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('field_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('field_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('field_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49122412538 on 27.5
        Observer.Expect('field_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('field_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('field_v0_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Route Field (FR := RR.Field(2), D2 named by its number); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Field_0_TryFunction_Value()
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
        RR.Open(Database::"LT FSK Row");
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'field_v0_tryfn_value', Ok);
        Observer.Observe('field_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('field_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('field_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('field_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49122412538 on 27.5
        Observer.Expect('field_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('field_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('field_v0_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Route Field (FR := RR.Field(2), D2 named by its number); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Field_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FSK Row");
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('field_v0_aserr_assign');
        Observer.Observe('field_v0_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('field_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('field_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49122412538 on 27.5
        Observer.Expect('field_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('field_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('field_v0_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Route Field (FR := RR.Field(2), D2 named by its number); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Field_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FSK Row");
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('field_v0_aserr_value');
        Observer.Observe('field_v0_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('field_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('field_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49122412538 on 27.5
        Observer.Expect('field_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('field_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('field_v0_aserr_value_after', '');
        Observer.Verify();
    end;

    // Route Field (FR := RR.Field(2), D2 named by its number); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Field_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FSK Row");
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'field_v1_tryfn_assign', Ok);
        Observer.Observe('field_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('field_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('field_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('field_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49122412538 on 27.5
        Observer.Expect('field_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('field_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('field_v1_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Route Field (FR := RR.Field(2), D2 named by its number); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Field_1_TryFunction_Value()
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
        RR.Open(Database::"LT FSK Row");
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'field_v1_tryfn_value', Ok);
        Observer.Observe('field_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('field_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('field_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('field_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49122412538 on 27.5
        Observer.Expect('field_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('field_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('field_v1_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Route Field (FR := RR.Field(2), D2 named by its number); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Field_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FSK Row");
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('field_v1_aserr_assign');
        Observer.Observe('field_v1_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('field_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('field_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49122412538 on 27.5
        Observer.Expect('field_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('field_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('field_v1_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Route Field (FR := RR.Field(2), D2 named by its number); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Field_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FSK Row");
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('field_v1_aserr_value');
        Observer.Observe('field_v1_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('field_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('field_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49122412538 on 27.5
        Observer.Expect('field_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('field_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('field_v1_aserr_value_after', '');
        Observer.Verify();
    end;

    // Route Field (FR := RR.Field(2), D2 named by its number); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_Field_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FSK Row");
        FR := RR.Field(2);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'field_v31_tryfn_assign', Ok);
        Observer.Observe('field_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('field_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('field_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('field_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49122412538 on 27.5
        Observer.Expect('field_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('field_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('field_v31_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Route Field (FR := RR.Field(2), D2 named by its number); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_Field_31_TryFunction_Value()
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
        RR.Open(Database::"LT FSK Row");
        FR := RR.Field(2);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'field_v31_tryfn_value', Ok);
        Observer.Observe('field_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('field_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('field_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('field_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49122412538 on 27.5
        Observer.Expect('field_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('field_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('field_v31_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Route Field (FR := RR.Field(2), D2 named by its number); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_Field_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FSK Row");
        FR := RR.Field(2);
        asserterror FR.Value := X;
        Observer.ObserveError('field_v31_aserr_assign');
        Observer.Observe('field_v31_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('field_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('field_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49122412538 on 27.5
        Observer.Expect('field_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('field_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('field_v31_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Route Field (FR := RR.Field(2), D2 named by its number); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_Field_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FSK Row");
        FR := RR.Field(2);
        asserterror FR.Value(X);
        Observer.ObserveError('field_v31_aserr_value');
        Observer.Observe('field_v31_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('field_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('field_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49122412538 on 27.5
        Observer.Expect('field_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('field_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('field_v31_aserr_value_after', '');
        Observer.Verify();
    end;

    // Route KeyIndex (FR := RR.KeyIndex(2).FieldIndex(1)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_KeyIndex_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FSK Row");
        FR := RR.KeyIndex(2).FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'keyidx_v0_tryfn_assign', Ok);
        Observer.Observe('keyidx_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('keyidx_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('keyidx_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('keyidx_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49122412538 on 27.5
        Observer.Expect('keyidx_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('keyidx_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('keyidx_v0_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Route KeyIndex (FR := RR.KeyIndex(2).FieldIndex(1)); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_KeyIndex_0_TryFunction_Value()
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
        RR.Open(Database::"LT FSK Row");
        FR := RR.KeyIndex(2).FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'keyidx_v0_tryfn_value', Ok);
        Observer.Observe('keyidx_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('keyidx_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('keyidx_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('keyidx_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49122412538 on 27.5
        Observer.Expect('keyidx_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('keyidx_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('keyidx_v0_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Route KeyIndex (FR := RR.KeyIndex(2).FieldIndex(1)); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_KeyIndex_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FSK Row");
        FR := RR.KeyIndex(2).FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('keyidx_v0_aserr_assign');
        Observer.Observe('keyidx_v0_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('keyidx_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('keyidx_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49122412538 on 27.5
        Observer.Expect('keyidx_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('keyidx_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('keyidx_v0_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Route KeyIndex (FR := RR.KeyIndex(2).FieldIndex(1)); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_KeyIndex_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FSK Row");
        FR := RR.KeyIndex(2).FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('keyidx_v0_aserr_value');
        Observer.Observe('keyidx_v0_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('keyidx_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('keyidx_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49122412538 on 27.5
        Observer.Expect('keyidx_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('keyidx_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('keyidx_v0_aserr_value_after', '');
        Observer.Verify();
    end;

    // Route KeyIndex (FR := RR.KeyIndex(2).FieldIndex(1)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_KeyIndex_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FSK Row");
        FR := RR.KeyIndex(2).FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'keyidx_v1_tryfn_assign', Ok);
        Observer.Observe('keyidx_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('keyidx_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('keyidx_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('keyidx_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49122412538 on 27.5
        Observer.Expect('keyidx_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('keyidx_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('keyidx_v1_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Route KeyIndex (FR := RR.KeyIndex(2).FieldIndex(1)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_KeyIndex_1_TryFunction_Value()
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
        RR.Open(Database::"LT FSK Row");
        FR := RR.KeyIndex(2).FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'keyidx_v1_tryfn_value', Ok);
        Observer.Observe('keyidx_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('keyidx_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('keyidx_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('keyidx_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49122412538 on 27.5
        Observer.Expect('keyidx_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('keyidx_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('keyidx_v1_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Route KeyIndex (FR := RR.KeyIndex(2).FieldIndex(1)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_KeyIndex_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FSK Row");
        FR := RR.KeyIndex(2).FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('keyidx_v1_aserr_assign');
        Observer.Observe('keyidx_v1_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('keyidx_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('keyidx_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49122412538 on 27.5
        Observer.Expect('keyidx_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('keyidx_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('keyidx_v1_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Route KeyIndex (FR := RR.KeyIndex(2).FieldIndex(1)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_KeyIndex_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FSK Row");
        FR := RR.KeyIndex(2).FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('keyidx_v1_aserr_value');
        Observer.Observe('keyidx_v1_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('keyidx_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('keyidx_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49122412538 on 27.5
        Observer.Expect('keyidx_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('keyidx_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('keyidx_v1_aserr_value_after', '');
        Observer.Verify();
    end;

    // Route KeyIndex (FR := RR.KeyIndex(2).FieldIndex(1)); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_KeyIndex_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FSK Row");
        FR := RR.KeyIndex(2).FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'keyidx_v31_tryfn_assign', Ok);
        Observer.Observe('keyidx_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('keyidx_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('keyidx_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('keyidx_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49122412538 on 27.5
        Observer.Expect('keyidx_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('keyidx_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('keyidx_v31_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Route KeyIndex (FR := RR.KeyIndex(2).FieldIndex(1)); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_KeyIndex_31_TryFunction_Value()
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
        RR.Open(Database::"LT FSK Row");
        FR := RR.KeyIndex(2).FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'keyidx_v31_tryfn_value', Ok);
        Observer.Observe('keyidx_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('keyidx_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('keyidx_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('keyidx_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49122412538 on 27.5
        Observer.Expect('keyidx_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('keyidx_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('keyidx_v31_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Route KeyIndex (FR := RR.KeyIndex(2).FieldIndex(1)); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_KeyIndex_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FSK Row");
        FR := RR.KeyIndex(2).FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('keyidx_v31_aserr_assign');
        Observer.Observe('keyidx_v31_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('keyidx_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('keyidx_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49122412538 on 27.5
        Observer.Expect('keyidx_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('keyidx_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('keyidx_v31_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Route KeyIndex (FR := RR.KeyIndex(2).FieldIndex(1)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_KeyIndex_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FSK Row");
        FR := RR.KeyIndex(2).FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('keyidx_v31_aserr_value');
        Observer.Observe('keyidx_v31_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('keyidx_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('keyidx_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49122412538 on 27.5
        Observer.Expect('keyidx_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('keyidx_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('keyidx_v31_aserr_value_after', '');
        Observer.Verify();
    end;

    // Route KeyRef (KR := RR.KeyIndex(2); FR := KR.FieldIndex(1)); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_KeyRef_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FSK Row");
        KR := RR.KeyIndex(2);
        FR := KR.FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'keyref_v0_tryfn_assign', Ok);
        Observer.Observe('keyref_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('keyref_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('keyref_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('keyref_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49122412538 on 27.5
        Observer.Expect('keyref_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('keyref_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('keyref_v0_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Route KeyRef (KR := RR.KeyIndex(2); FR := KR.FieldIndex(1)); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_KeyRef_0_TryFunction_Value()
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
        RR.Open(Database::"LT FSK Row");
        KR := RR.KeyIndex(2);
        FR := KR.FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'keyref_v0_tryfn_value', Ok);
        Observer.Observe('keyref_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('keyref_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('keyref_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('keyref_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49122412538 on 27.5
        Observer.Expect('keyref_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('keyref_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('keyref_v0_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Route KeyRef (KR := RR.KeyIndex(2); FR := KR.FieldIndex(1)); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_KeyRef_0_AssertError_Assign()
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
        RR.Open(Database::"LT FSK Row");
        KR := RR.KeyIndex(2);
        FR := KR.FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('keyref_v0_aserr_assign');
        Observer.Observe('keyref_v0_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('keyref_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('keyref_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49122412538 on 27.5
        Observer.Expect('keyref_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('keyref_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('keyref_v0_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Route KeyRef (KR := RR.KeyIndex(2); FR := KR.FieldIndex(1)); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_KeyRef_0_AssertError_Value()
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
        RR.Open(Database::"LT FSK Row");
        KR := RR.KeyIndex(2);
        FR := KR.FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('keyref_v0_aserr_value');
        Observer.Observe('keyref_v0_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('keyref_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('keyref_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49122412538 on 27.5
        Observer.Expect('keyref_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('keyref_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('keyref_v0_aserr_value_after', '');
        Observer.Verify();
    end;

    // Route KeyRef (KR := RR.KeyIndex(2); FR := KR.FieldIndex(1)); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_KeyRef_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FSK Row");
        KR := RR.KeyIndex(2);
        FR := KR.FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'keyref_v1_tryfn_assign', Ok);
        Observer.Observe('keyref_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('keyref_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('keyref_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('keyref_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49122412538 on 27.5
        Observer.Expect('keyref_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('keyref_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('keyref_v1_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Route KeyRef (KR := RR.KeyIndex(2); FR := KR.FieldIndex(1)); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_KeyRef_1_TryFunction_Value()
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
        RR.Open(Database::"LT FSK Row");
        KR := RR.KeyIndex(2);
        FR := KR.FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'keyref_v1_tryfn_value', Ok);
        Observer.Observe('keyref_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('keyref_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('keyref_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('keyref_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49122412538 on 27.5
        Observer.Expect('keyref_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('keyref_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('keyref_v1_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Route KeyRef (KR := RR.KeyIndex(2); FR := KR.FieldIndex(1)); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_KeyRef_1_AssertError_Assign()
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
        RR.Open(Database::"LT FSK Row");
        KR := RR.KeyIndex(2);
        FR := KR.FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('keyref_v1_aserr_assign');
        Observer.Observe('keyref_v1_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('keyref_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('keyref_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49122412538 on 27.5
        Observer.Expect('keyref_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('keyref_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('keyref_v1_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Route KeyRef (KR := RR.KeyIndex(2); FR := KR.FieldIndex(1)); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_KeyRef_1_AssertError_Value()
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
        RR.Open(Database::"LT FSK Row");
        KR := RR.KeyIndex(2);
        FR := KR.FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('keyref_v1_aserr_value');
        Observer.Observe('keyref_v1_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('keyref_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('keyref_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49122412538 on 27.5
        Observer.Expect('keyref_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('keyref_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('keyref_v1_aserr_value_after', '');
        Observer.Verify();
    end;

    // Route KeyRef (KR := RR.KeyIndex(2); FR := KR.FieldIndex(1)); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_KeyRef_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FSK Row");
        KR := RR.KeyIndex(2);
        FR := KR.FieldIndex(1);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'keyref_v31_tryfn_assign', Ok);
        Observer.Observe('keyref_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('keyref_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('keyref_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('keyref_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49122412538 on 27.5
        Observer.Expect('keyref_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('keyref_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('keyref_v31_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Route KeyRef (KR := RR.KeyIndex(2); FR := KR.FieldIndex(1)); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_KeyRef_31_TryFunction_Value()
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
        RR.Open(Database::"LT FSK Row");
        KR := RR.KeyIndex(2);
        FR := KR.FieldIndex(1);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'keyref_v31_tryfn_value', Ok);
        Observer.Observe('keyref_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('keyref_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('keyref_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('keyref_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49122412538 on 27.5
        Observer.Expect('keyref_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('keyref_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('keyref_v31_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Route KeyRef (KR := RR.KeyIndex(2); FR := KR.FieldIndex(1)); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_KeyRef_31_AssertError_Assign()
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
        RR.Open(Database::"LT FSK Row");
        KR := RR.KeyIndex(2);
        FR := KR.FieldIndex(1);
        asserterror FR.Value := X;
        Observer.ObserveError('keyref_v31_aserr_assign');
        Observer.Observe('keyref_v31_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('keyref_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('keyref_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49122412538 on 27.5
        Observer.Expect('keyref_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('keyref_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('keyref_v31_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Route KeyRef (KR := RR.KeyIndex(2); FR := KR.FieldIndex(1)); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_KeyRef_31_AssertError_Value()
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
        RR.Open(Database::"LT FSK Row");
        KR := RR.KeyIndex(2);
        FR := KR.FieldIndex(1);
        asserterror FR.Value(X);
        Observer.ObserveError('keyref_v31_aserr_value');
        Observer.Observe('keyref_v31_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('keyref_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('keyref_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49122412538 on 27.5
        Observer.Expect('keyref_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('keyref_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('keyref_v31_aserr_value_after', '');
        Observer.Verify();
    end;

    // Route NoKey (control: FR := RR.Field(3), DateF in no key); X := 0, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_NoKey_0_TryFunction_Assign()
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
        RR.Open(Database::"LT FSK Row");
        FR := RR.Field(3);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nokey_v0_tryfn_assign', Ok);
        Observer.Observe('nokey_v0_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('nokey_v0_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nokey_v0_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nokey_v0_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49122412538 on 27.5
        Observer.Expect('nokey_v0_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nokey_v0_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nokey_v0_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Route NoKey (control: FR := RR.Field(3), DateF in no key); X := 0, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_NoKey_0_TryFunction_Value()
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
        RR.Open(Database::"LT FSK Row");
        FR := RR.Field(3);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nokey_v0_tryfn_value', Ok);
        Observer.Observe('nokey_v0_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('nokey_v0_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nokey_v0_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nokey_v0_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49122412538 on 27.5
        Observer.Expect('nokey_v0_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nokey_v0_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nokey_v0_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Route NoKey (control: FR := RR.Field(3), DateF in no key); X := 0, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_NoKey_0_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FSK Row");
        FR := RR.Field(3);
        asserterror FR.Value := X;
        Observer.ObserveError('nokey_v0_aserr_assign');
        Observer.Observe('nokey_v0_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('nokey_v0_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nokey_v0_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49122412538 on 27.5
        Observer.Expect('nokey_v0_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nokey_v0_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nokey_v0_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Route NoKey (control: FR := RR.Field(3), DateF in no key); X := 0, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_NoKey_0_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 0;
        ClearLastError();
        RR.Open(Database::"LT FSK Row");
        FR := RR.Field(3);
        asserterror FR.Value(X);
        Observer.ObserveError('nokey_v0_aserr_value');
        Observer.Observe('nokey_v0_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('nokey_v0_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nokey_v0_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49122412538 on 27.5
        Observer.Expect('nokey_v0_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nokey_v0_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nokey_v0_aserr_value_after', '');
        Observer.Verify();
    end;

    // Route NoKey (control: FR := RR.Field(3), DateF in no key); X := 1, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_NoKey_1_TryFunction_Assign()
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
        RR.Open(Database::"LT FSK Row");
        FR := RR.Field(3);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nokey_v1_tryfn_assign', Ok);
        Observer.Observe('nokey_v1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('nokey_v1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nokey_v1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nokey_v1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49122412538 on 27.5
        Observer.Expect('nokey_v1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nokey_v1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nokey_v1_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Route NoKey (control: FR := RR.Field(3), DateF in no key); X := 1, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_NoKey_1_TryFunction_Value()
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
        RR.Open(Database::"LT FSK Row");
        FR := RR.Field(3);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nokey_v1_tryfn_value', Ok);
        Observer.Observe('nokey_v1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('nokey_v1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nokey_v1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nokey_v1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49122412538 on 27.5
        Observer.Expect('nokey_v1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nokey_v1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nokey_v1_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Route NoKey (control: FR := RR.Field(3), DateF in no key); X := 1, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_NoKey_1_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FSK Row");
        FR := RR.Field(3);
        asserterror FR.Value := X;
        Observer.ObserveError('nokey_v1_aserr_assign');
        Observer.Observe('nokey_v1_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('nokey_v1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nokey_v1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49122412538 on 27.5
        Observer.Expect('nokey_v1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nokey_v1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nokey_v1_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Route NoKey (control: FR := RR.Field(3), DateF in no key); X := 1, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_NoKey_1_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 1;
        ClearLastError();
        RR.Open(Database::"LT FSK Row");
        FR := RR.Field(3);
        asserterror FR.Value(X);
        Observer.ObserveError('nokey_v1_aserr_value');
        Observer.Observe('nokey_v1_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('nokey_v1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nokey_v1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49122412538 on 27.5
        Observer.Expect('nokey_v1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nokey_v1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nokey_v1_aserr_value_after', '');
        Observer.Verify();
    end;

    // Route NoKey (control: FR := RR.Field(3), DateF in no key); X := 31, then FR.Value := X through a used TryFunction.
    [Test]
    procedure Write_NoKey_31_TryFunction_Assign()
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
        RR.Open(Database::"LT FSK Row");
        FR := RR.Field(3);
        Ok := TryAssign(FR, X);
        ObserveTry(Observer, 'nokey_v31_tryfn_assign', Ok);
        Observer.Observe('nokey_v31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('nokey_v31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('nokey_v31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nokey_v31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49122412538 on 27.5
        Observer.Expect('nokey_v31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nokey_v31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('nokey_v31_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Route NoKey (control: FR := RR.Field(3), DateF in no key); X := 31, then FR.Value(X) through a used TryFunction.
    [Test]
    procedure Write_NoKey_31_TryFunction_Value()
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
        RR.Open(Database::"LT FSK Row");
        FR := RR.Field(3);
        Ok := TryValue(FR, X);
        ObserveTry(Observer, 'nokey_v31_tryfn_value', Ok);
        Observer.Observe('nokey_v31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('nokey_v31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('nokey_v31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nokey_v31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49122412538 on 27.5
        Observer.Expect('nokey_v31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nokey_v31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('nokey_v31_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Route NoKey (control: FR := RR.Field(3), DateF in no key); X := 31, then FR.Value := X under a lone asserterror in this method.
    [Test]
    procedure Write_NoKey_31_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FSK Row");
        FR := RR.Field(3);
        asserterror FR.Value := X;
        Observer.ObserveError('nokey_v31_aserr_assign');
        Observer.Observe('nokey_v31_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('nokey_v31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nokey_v31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49122412538 on 27.5
        Observer.Expect('nokey_v31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nokey_v31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('nokey_v31_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Route NoKey (control: FR := RR.Field(3), DateF in no key); X := 31, then FR.Value(X) under a lone asserterror in this method.
    [Test]
    procedure Write_NoKey_31_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        X: Integer;
    begin
        Initialize();
        X := 31;
        ClearLastError();
        RR.Open(Database::"LT FSK Row");
        FR := RR.Field(3);
        asserterror FR.Value(X);
        Observer.ObserveError('nokey_v31_aserr_value');
        Observer.Observe('nokey_v31_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('nokey_v31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('nokey_v31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 49122412538 on 27.5
        Observer.Expect('nokey_v31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('nokey_v31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('nokey_v31_aserr_value_after', '');
        Observer.Verify();
    end;
}
