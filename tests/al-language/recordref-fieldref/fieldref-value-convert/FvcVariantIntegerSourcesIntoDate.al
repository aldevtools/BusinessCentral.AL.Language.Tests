// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/variant/variant-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own table 73488 "LT VIS Row"; test codeunit 73488
// Probe (AL Runner issue 9264, review of AL Runner pull request 10355): which sources of an Integer in a Variant give the typed-Integer
//   answer when that Variant is written into a Date field through a FieldRef. FvcOptionMemberVariantIntoDate.al (codeunit 73487)
//   measured V := Row.O::B and V := LocalO::B; FvcIntegerIntoDateAssertError.al (codeunit 73485) and FvcTemporalIntoNumberPlaces.al
//   (codeunit 73493) measured Integer literals (V := 0, 1, 31). This file measures the other ways an Integer reaches a Variant, in the
//   shape of codeunit 73487.
//   Measured by this pull request's CI run 48495340149 on 27.5, 28.5 and 29.0; the readings are asserted verbatim.
//   Finding: every source gives the typed-Integer answer. On every version, the Variant of every source cell is an Integer: flags
//   'Integer,', IsOption No, IsInteger Yes; Format(V) and Format(V, 0, 9) are '1', except int31 ('31') and recmembera ('0'). The
//   Option value before the reassignment reads 'Option,' (reassigned_first_flags, param_caller_flags); after V := 1 it is an Integer.
//   Every write of that Variant into the Date field fails, for every source, frame and form (FR.Value := V and FR.Value(V)); every
//   TryFunction returns false (No) and the field stays blank (''):
//     BC 28.5 and 29.0: 'The format of the Date '<n>' does not match your device's date settings.\\Make sure that the day, month, and
//       year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format
//       'yyyy-mm-dd'.' (Evaluate:Conversion), where <n> is Format(V): '1', '31' for int31, '0' for recmembera
//     BC 27.5 (#else): 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.' (Conversion)
//   Only the text and code lines are version-guarded; 28.5 and 29.0 agree on every reading.
//   Table 73488: Id (Integer, the key), N (Integer), O (Option A,B,C) and DateF (a Normal Date field outside the key), all Normal.
//   Sources (<Src> in the test name, <src> in the reading keys):
//     TypedLocalOne (int1)             I := 1; V := I (I: Integer)
//     TypedLocalThirtyOne (int31)      I := 31; V := I
//     IntegerExpression (intexpr)      I := 1; V := I * 1
//     StoredRecordField (recfield)     V := Row.N, Row inserted with N = 1, cleared and read back with Get(1)
//     ProcedureResult (proc)           V := GetOne(), a local procedure returning Integer 1
//     FieldRefValue (fieldref)         V := FR2.Value, FR2 := RR2.Field(2) on a second RecordRef, FR2.Value := 1 first
//     RecordOptionMemberA (recmembera) V := Row.O::A, the record Option member constant A (0)
//     ReassignedFromOption (reassigned) V := LocalO (LocalO = B, an Option variable), then V := 1
//     ParameterReassigned (param)      a by-value Variant parameter that the callee reassigns to 1 (V := 1) before it reads or writes
//                                      it; the caller passes V := LocalO (LocalO = B)
//   Cells:
//     Variant_<Src>                    readings of the Variant: <src>_flags (the Is* flags in the shape of LTP89IsMisc.al's Flags
//                                      helper), <src>_isoption, <src>_isinteger, <src>_format (Format(V)), <src>_format9
//                                      (Format(V, 0, 9)). ReassignedFromOption also reads reassigned_first_flags after V := LocalO;
//                                      ParameterReassigned reads param_caller_flags in the caller and the five readings in the callee
//                                      after its V := 1.
//     Write_<Src>_<Frame>_<Form>       a write of that Variant into DateF on a fresh RR.Open, FR := RR.Field(4); Frame is TryFunction
//                                      (Ok := TryAssign(FR, V) or TryValue(FR, V), FR by var; reading <cell>_try) or AssertError (a
//                                      lone asserterror in the test method); Form is Assign (FR.Value := V) or Value (FR.Value(V)).
//                                      The cell key is <src>_<frame>_<form> (frame tryfn or aserr; form assign or value). Readings:
//                                      <cell>|text and <cell>|code (ObserveError; 'none' for both when the TryFunction returned true)
//                                      and <cell>_after (Format(FR.Value, 0, 9) after the write). ParameterReassigned has the
//                                      TryFunction frame only (TryAssignReset, TryValueReset: the TryFunction's own V := 1, then the
//                                      write).
//   Each write test: Initialize() (DeleteAll), V set, ClearLastError, RR.Open, FR := RR.Field(4), then the write; nothing runs between
//   RR.Field and the write.
//   Not measured: ParameterReassigned under asserterror (codeunit 73487 has no asserterror-around-a-procedure shape to copy); an
//   Init'ed, not inserted record field; a var Variant parameter; FR.Validate(V); a Time, DateTime or Integer target field; values other
//   than 0, 1 and 31; BigInteger, Byte, Decimal or enum sources.
// BC versions: 27, 28, 29 by CI
table 73488 "LT VIS Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; N; Integer) { }
        field(3; O; Option) { OptionMembers = A,B,C; }
        field(4; DateF; Date) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 73488 "LT VIS Integer Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // Every test's first line: the table starts empty.
    local procedure Initialize()
    var
        Row: Record "LT VIS Row";
    begin
        Row.DeleteAll();
    end;

    // The Is* flags of V, in the shape of LTP89IsMisc.al's Flags helper (codeunit 74630).
    local procedure Flags(V: Variant): Text
    var
        R: Text;
    begin
        if V.IsBinary() then
            R += 'Binary,';
        if V.IsWideChar() then
            R += 'WideChar,';
        if V.IsChar() then
            R += 'Char,';
        if V.IsText() then
            R += 'Text,';
        if V.IsCode() then
            R += 'Code,';
        if V.IsInteger() then
            R += 'Integer,';
        if V.IsBigInteger() then
            R += 'BigInteger,';
        if V.IsByte() then
            R += 'Byte,';
        if V.IsOption() then
            R += 'Option,';
        if V.IsDecimal() then
            R += 'Decimal,';
        if V.IsBoolean() then
            R += 'Boolean,';
        exit(R);
    end;

    local procedure ObserveVariant(var Observer: Codeunit "Probe Observer"; Src: Text; V: Variant)
    begin
        Observer.Observe(Src + '_flags', Flags(V));
        Observer.Observe(Src + '_isoption', Format(V.IsOption()));
        Observer.Observe(Src + '_isinteger', Format(V.IsInteger()));
        Observer.Observe(Src + '_format', Format(V));
        Observer.Observe(Src + '_format9', Format(V, 0, 9));
    end;

    // The ParameterReassigned source: the callee reassigns its by-value Variant parameter to 1, then reads it.
    local procedure ObserveReassignedParameter(var Observer: Codeunit "Probe Observer"; V: Variant)
    begin
        V := 1;
        ObserveVariant(Observer, 'param', V);
    end;

    local procedure GetOne(): Integer
    begin
        exit(1);
    end;

    [TryFunction]
    local procedure TryAssign(var FR: FieldRef; V: Variant)
    begin
        FR.Value := V;
    end;

    [TryFunction]
    local procedure TryValue(var FR: FieldRef; V: Variant)
    begin
        FR.Value(V);
    end;

    // The ParameterReassigned source: the TryFunction reassigns its by-value Variant parameter to 1, then writes it.
    [TryFunction]
    local procedure TryAssignReset(var FR: FieldRef; V: Variant)
    begin
        V := 1;
        FR.Value := V;
    end;

    [TryFunction]
    local procedure TryValueReset(var FR: FieldRef; V: Variant)
    begin
        V := 1;
        FR.Value(V);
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

    // I := 1; V := I, a typed Integer local holding 1.
    [Test]
    procedure Variant_TypedLocalOne()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        V: Variant;
    begin
        Initialize();
        I := 1;
        V := I;
        ObserveVariant(Observer, 'int1', V);
        Observer.Expect('int1_flags', 'Integer,');
        Observer.Expect('int1_isoption', 'No');
        Observer.Expect('int1_isinteger', 'Yes');
        Observer.Expect('int1_format', '1');
        Observer.Expect('int1_format9', '1');
        Observer.Verify();
    end;

    // Source TypedLocalOne (int1), then FR.Value := V into the Date field through a used TryFunction.
    [Test]
    procedure Write_TypedLocalOne_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        I := 1;
        V := I;
        ClearLastError();
        RR.Open(Database::"LT VIS Row");
        FR := RR.Field(4);
        Ok := TryAssign(FR, V);
        ObserveTry(Observer, 'int1_tryfn_assign', Ok);
        Observer.Observe('int1_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('int1_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('int1_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('int1_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48495340149 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('int1_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('int1_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('int1_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Source TypedLocalOne (int1), then FR.Value(V) into the Date field through a used TryFunction.
    [Test]
    procedure Write_TypedLocalOne_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        I := 1;
        V := I;
        ClearLastError();
        RR.Open(Database::"LT VIS Row");
        FR := RR.Field(4);
        Ok := TryValue(FR, V);
        ObserveTry(Observer, 'int1_tryfn_value', Ok);
        Observer.Observe('int1_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('int1_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('int1_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('int1_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48495340149 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('int1_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('int1_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('int1_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Source TypedLocalOne (int1), then FR.Value := V into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_TypedLocalOne_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        I := 1;
        V := I;
        ClearLastError();
        RR.Open(Database::"LT VIS Row");
        FR := RR.Field(4);
        asserterror FR.Value := V;
        Observer.ObserveError('int1_aserr_assign');
        Observer.Observe('int1_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('int1_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('int1_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48495340149 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('int1_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('int1_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('int1_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Source TypedLocalOne (int1), then FR.Value(V) into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_TypedLocalOne_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        I := 1;
        V := I;
        ClearLastError();
        RR.Open(Database::"LT VIS Row");
        FR := RR.Field(4);
        asserterror FR.Value(V);
        Observer.ObserveError('int1_aserr_value');
        Observer.Observe('int1_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('int1_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('int1_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48495340149 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('int1_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('int1_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('int1_aserr_value_after', '');
        Observer.Verify();
    end;

    // I := 31; V := I, a typed Integer local holding 31.
    [Test]
    procedure Variant_TypedLocalThirtyOne()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        V: Variant;
    begin
        Initialize();
        I := 31;
        V := I;
        ObserveVariant(Observer, 'int31', V);
        Observer.Expect('int31_flags', 'Integer,');
        Observer.Expect('int31_isoption', 'No');
        Observer.Expect('int31_isinteger', 'Yes');
        Observer.Expect('int31_format', '31');
        Observer.Expect('int31_format9', '31');
        Observer.Verify();
    end;

    // Source TypedLocalThirtyOne (int31), then FR.Value := V into the Date field through a used TryFunction.
    [Test]
    procedure Write_TypedLocalThirtyOne_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        I := 31;
        V := I;
        ClearLastError();
        RR.Open(Database::"LT VIS Row");
        FR := RR.Field(4);
        Ok := TryAssign(FR, V);
        ObserveTry(Observer, 'int31_tryfn_assign', Ok);
        Observer.Observe('int31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('int31_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('int31_tryfn_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('int31_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48495340149 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('int31_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('int31_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('int31_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Source TypedLocalThirtyOne (int31), then FR.Value(V) into the Date field through a used TryFunction.
    [Test]
    procedure Write_TypedLocalThirtyOne_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        I := 31;
        V := I;
        ClearLastError();
        RR.Open(Database::"LT VIS Row");
        FR := RR.Field(4);
        Ok := TryValue(FR, V);
        ObserveTry(Observer, 'int31_tryfn_value', Ok);
        Observer.Observe('int31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('int31_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('int31_tryfn_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('int31_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48495340149 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('int31_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('int31_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('int31_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Source TypedLocalThirtyOne (int31), then FR.Value := V into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_TypedLocalThirtyOne_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        I := 31;
        V := I;
        ClearLastError();
        RR.Open(Database::"LT VIS Row");
        FR := RR.Field(4);
        asserterror FR.Value := V;
        Observer.ObserveError('int31_aserr_assign');
        Observer.Observe('int31_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('int31_aserr_assign|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('int31_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48495340149 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('int31_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('int31_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('int31_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Source TypedLocalThirtyOne (int31), then FR.Value(V) into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_TypedLocalThirtyOne_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        I := 31;
        V := I;
        ClearLastError();
        RR.Open(Database::"LT VIS Row");
        FR := RR.Field(4);
        asserterror FR.Value(V);
        Observer.ObserveError('int31_aserr_value');
        Observer.Observe('int31_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('int31_aserr_value|text', 'The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('int31_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48495340149 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('int31_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('int31_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('int31_aserr_value_after', '');
        Observer.Verify();
    end;

    // I := 1; V := I * 1, an Integer expression.
    [Test]
    procedure Variant_IntegerExpression()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        V: Variant;
    begin
        Initialize();
        I := 1;
        V := I * 1;
        ObserveVariant(Observer, 'intexpr', V);
        Observer.Expect('intexpr_flags', 'Integer,');
        Observer.Expect('intexpr_isoption', 'No');
        Observer.Expect('intexpr_isinteger', 'Yes');
        Observer.Expect('intexpr_format', '1');
        Observer.Expect('intexpr_format9', '1');
        Observer.Verify();
    end;

    // Source IntegerExpression (intexpr), then FR.Value := V into the Date field through a used TryFunction.
    [Test]
    procedure Write_IntegerExpression_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        I := 1;
        V := I * 1;
        ClearLastError();
        RR.Open(Database::"LT VIS Row");
        FR := RR.Field(4);
        Ok := TryAssign(FR, V);
        ObserveTry(Observer, 'intexpr_tryfn_assign', Ok);
        Observer.Observe('intexpr_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('intexpr_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('intexpr_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('intexpr_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48495340149 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('intexpr_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('intexpr_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('intexpr_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Source IntegerExpression (intexpr), then FR.Value(V) into the Date field through a used TryFunction.
    [Test]
    procedure Write_IntegerExpression_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        I := 1;
        V := I * 1;
        ClearLastError();
        RR.Open(Database::"LT VIS Row");
        FR := RR.Field(4);
        Ok := TryValue(FR, V);
        ObserveTry(Observer, 'intexpr_tryfn_value', Ok);
        Observer.Observe('intexpr_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('intexpr_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('intexpr_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('intexpr_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48495340149 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('intexpr_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('intexpr_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('intexpr_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Source IntegerExpression (intexpr), then FR.Value := V into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_IntegerExpression_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        I := 1;
        V := I * 1;
        ClearLastError();
        RR.Open(Database::"LT VIS Row");
        FR := RR.Field(4);
        asserterror FR.Value := V;
        Observer.ObserveError('intexpr_aserr_assign');
        Observer.Observe('intexpr_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('intexpr_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('intexpr_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48495340149 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('intexpr_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('intexpr_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('intexpr_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Source IntegerExpression (intexpr), then FR.Value(V) into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_IntegerExpression_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        I := 1;
        V := I * 1;
        ClearLastError();
        RR.Open(Database::"LT VIS Row");
        FR := RR.Field(4);
        asserterror FR.Value(V);
        Observer.ObserveError('intexpr_aserr_value');
        Observer.Observe('intexpr_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('intexpr_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('intexpr_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48495340149 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('intexpr_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('intexpr_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('intexpr_aserr_value_after', '');
        Observer.Verify();
    end;

    // V := Row.N, the Integer field of a stored row (inserted with N = 1, read back with Get).
    [Test]
    procedure Variant_StoredRecordField()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT VIS Row";
        V: Variant;
    begin
        Initialize();
        Row.Init();
        Row.Id := 1;
        Row.N := 1;
        Row.Insert();
        Clear(Row);
        Row.Get(1);
        V := Row.N;
        ObserveVariant(Observer, 'recfield', V);
        Observer.Expect('recfield_flags', 'Integer,');
        Observer.Expect('recfield_isoption', 'No');
        Observer.Expect('recfield_isinteger', 'Yes');
        Observer.Expect('recfield_format', '1');
        Observer.Expect('recfield_format9', '1');
        Observer.Verify();
    end;

    // Source StoredRecordField (recfield), then FR.Value := V into the Date field through a used TryFunction.
    [Test]
    procedure Write_StoredRecordField_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT VIS Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        Row.Init();
        Row.Id := 1;
        Row.N := 1;
        Row.Insert();
        Clear(Row);
        Row.Get(1);
        V := Row.N;
        ClearLastError();
        RR.Open(Database::"LT VIS Row");
        FR := RR.Field(4);
        Ok := TryAssign(FR, V);
        ObserveTry(Observer, 'recfield_tryfn_assign', Ok);
        Observer.Observe('recfield_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('recfield_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('recfield_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('recfield_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48495340149 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('recfield_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('recfield_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('recfield_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Source StoredRecordField (recfield), then FR.Value(V) into the Date field through a used TryFunction.
    [Test]
    procedure Write_StoredRecordField_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT VIS Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        Row.Init();
        Row.Id := 1;
        Row.N := 1;
        Row.Insert();
        Clear(Row);
        Row.Get(1);
        V := Row.N;
        ClearLastError();
        RR.Open(Database::"LT VIS Row");
        FR := RR.Field(4);
        Ok := TryValue(FR, V);
        ObserveTry(Observer, 'recfield_tryfn_value', Ok);
        Observer.Observe('recfield_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('recfield_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('recfield_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('recfield_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48495340149 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('recfield_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('recfield_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('recfield_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Source StoredRecordField (recfield), then FR.Value := V into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_StoredRecordField_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT VIS Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        Row.Init();
        Row.Id := 1;
        Row.N := 1;
        Row.Insert();
        Clear(Row);
        Row.Get(1);
        V := Row.N;
        ClearLastError();
        RR.Open(Database::"LT VIS Row");
        FR := RR.Field(4);
        asserterror FR.Value := V;
        Observer.ObserveError('recfield_aserr_assign');
        Observer.Observe('recfield_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('recfield_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('recfield_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48495340149 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('recfield_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('recfield_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('recfield_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Source StoredRecordField (recfield), then FR.Value(V) into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_StoredRecordField_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT VIS Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        Row.Init();
        Row.Id := 1;
        Row.N := 1;
        Row.Insert();
        Clear(Row);
        Row.Get(1);
        V := Row.N;
        ClearLastError();
        RR.Open(Database::"LT VIS Row");
        FR := RR.Field(4);
        asserterror FR.Value(V);
        Observer.ObserveError('recfield_aserr_value');
        Observer.Observe('recfield_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('recfield_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('recfield_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48495340149 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('recfield_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('recfield_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('recfield_aserr_value_after', '');
        Observer.Verify();
    end;

    // V := GetOne(), a local procedure returning the Integer 1.
    [Test]
    procedure Variant_ProcedureResult()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
    begin
        Initialize();
        V := GetOne();
        ObserveVariant(Observer, 'proc', V);
        Observer.Expect('proc_flags', 'Integer,');
        Observer.Expect('proc_isoption', 'No');
        Observer.Expect('proc_isinteger', 'Yes');
        Observer.Expect('proc_format', '1');
        Observer.Expect('proc_format9', '1');
        Observer.Verify();
    end;

    // Source ProcedureResult (proc), then FR.Value := V into the Date field through a used TryFunction.
    [Test]
    procedure Write_ProcedureResult_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        V := GetOne();
        ClearLastError();
        RR.Open(Database::"LT VIS Row");
        FR := RR.Field(4);
        Ok := TryAssign(FR, V);
        ObserveTry(Observer, 'proc_tryfn_assign', Ok);
        Observer.Observe('proc_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('proc_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('proc_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('proc_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48495340149 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('proc_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('proc_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('proc_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Source ProcedureResult (proc), then FR.Value(V) into the Date field through a used TryFunction.
    [Test]
    procedure Write_ProcedureResult_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        V := GetOne();
        ClearLastError();
        RR.Open(Database::"LT VIS Row");
        FR := RR.Field(4);
        Ok := TryValue(FR, V);
        ObserveTry(Observer, 'proc_tryfn_value', Ok);
        Observer.Observe('proc_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('proc_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('proc_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('proc_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48495340149 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('proc_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('proc_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('proc_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Source ProcedureResult (proc), then FR.Value := V into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_ProcedureResult_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        V := GetOne();
        ClearLastError();
        RR.Open(Database::"LT VIS Row");
        FR := RR.Field(4);
        asserterror FR.Value := V;
        Observer.ObserveError('proc_aserr_assign');
        Observer.Observe('proc_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('proc_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('proc_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48495340149 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('proc_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('proc_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('proc_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Source ProcedureResult (proc), then FR.Value(V) into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_ProcedureResult_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        V := GetOne();
        ClearLastError();
        RR.Open(Database::"LT VIS Row");
        FR := RR.Field(4);
        asserterror FR.Value(V);
        Observer.ObserveError('proc_aserr_value');
        Observer.Observe('proc_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('proc_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('proc_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48495340149 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('proc_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('proc_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('proc_aserr_value_after', '');
        Observer.Verify();
    end;

    // V := FR2.Value, FR2 a FieldRef on the Integer field N of a second RecordRef, set to 1 by FR2.Value := 1.
    [Test]
    procedure Variant_FieldRefValue()
    var
        Observer: Codeunit "Probe Observer";
        RR2: RecordRef;
        FR2: FieldRef;
        V: Variant;
    begin
        Initialize();
        RR2.Open(Database::"LT VIS Row");
        FR2 := RR2.Field(2);
        FR2.Value := 1;
        V := FR2.Value;
        ObserveVariant(Observer, 'fieldref', V);
        Observer.Expect('fieldref_flags', 'Integer,');
        Observer.Expect('fieldref_isoption', 'No');
        Observer.Expect('fieldref_isinteger', 'Yes');
        Observer.Expect('fieldref_format', '1');
        Observer.Expect('fieldref_format9', '1');
        Observer.Verify();
    end;

    // Source FieldRefValue (fieldref), then FR.Value := V into the Date field through a used TryFunction.
    [Test]
    procedure Write_FieldRefValue_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR2: RecordRef;
        FR2: FieldRef;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        RR2.Open(Database::"LT VIS Row");
        FR2 := RR2.Field(2);
        FR2.Value := 1;
        V := FR2.Value;
        ClearLastError();
        RR.Open(Database::"LT VIS Row");
        FR := RR.Field(4);
        Ok := TryAssign(FR, V);
        ObserveTry(Observer, 'fieldref_tryfn_assign', Ok);
        Observer.Observe('fieldref_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('fieldref_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('fieldref_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('fieldref_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48495340149 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('fieldref_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('fieldref_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('fieldref_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Source FieldRefValue (fieldref), then FR.Value(V) into the Date field through a used TryFunction.
    [Test]
    procedure Write_FieldRefValue_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR2: RecordRef;
        FR2: FieldRef;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        RR2.Open(Database::"LT VIS Row");
        FR2 := RR2.Field(2);
        FR2.Value := 1;
        V := FR2.Value;
        ClearLastError();
        RR.Open(Database::"LT VIS Row");
        FR := RR.Field(4);
        Ok := TryValue(FR, V);
        ObserveTry(Observer, 'fieldref_tryfn_value', Ok);
        Observer.Observe('fieldref_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('fieldref_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('fieldref_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('fieldref_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48495340149 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('fieldref_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('fieldref_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('fieldref_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Source FieldRefValue (fieldref), then FR.Value := V into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_FieldRefValue_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR2: RecordRef;
        FR2: FieldRef;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        RR2.Open(Database::"LT VIS Row");
        FR2 := RR2.Field(2);
        FR2.Value := 1;
        V := FR2.Value;
        ClearLastError();
        RR.Open(Database::"LT VIS Row");
        FR := RR.Field(4);
        asserterror FR.Value := V;
        Observer.ObserveError('fieldref_aserr_assign');
        Observer.Observe('fieldref_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('fieldref_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('fieldref_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48495340149 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('fieldref_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('fieldref_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('fieldref_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Source FieldRefValue (fieldref), then FR.Value(V) into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_FieldRefValue_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR2: RecordRef;
        FR2: FieldRef;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        RR2.Open(Database::"LT VIS Row");
        FR2 := RR2.Field(2);
        FR2.Value := 1;
        V := FR2.Value;
        ClearLastError();
        RR.Open(Database::"LT VIS Row");
        FR := RR.Field(4);
        asserterror FR.Value(V);
        Observer.ObserveError('fieldref_aserr_value');
        Observer.Observe('fieldref_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('fieldref_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('fieldref_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48495340149 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('fieldref_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('fieldref_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('fieldref_aserr_value_after', '');
        Observer.Verify();
    end;

    // V := Row.O::A, the record Option field's member constant A (ordinal 0).
    [Test]
    procedure Variant_RecordOptionMemberA()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT VIS Row";
        V: Variant;
    begin
        Initialize();
        V := Row.O::A;
        ObserveVariant(Observer, 'recmembera', V);
        Observer.Expect('recmembera_flags', 'Integer,');
        Observer.Expect('recmembera_isoption', 'No');
        Observer.Expect('recmembera_isinteger', 'Yes');
        Observer.Expect('recmembera_format', '0');
        Observer.Expect('recmembera_format9', '0');
        Observer.Verify();
    end;

    // Source RecordOptionMemberA (recmembera), then FR.Value := V into the Date field through a used TryFunction.
    [Test]
    procedure Write_RecordOptionMemberA_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT VIS Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        V := Row.O::A;
        ClearLastError();
        RR.Open(Database::"LT VIS Row");
        FR := RR.Field(4);
        Ok := TryAssign(FR, V);
        ObserveTry(Observer, 'recmembera_tryfn_assign', Ok);
        Observer.Observe('recmembera_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('recmembera_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('recmembera_tryfn_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('recmembera_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48495340149 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('recmembera_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('recmembera_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('recmembera_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Source RecordOptionMemberA (recmembera), then FR.Value(V) into the Date field through a used TryFunction.
    [Test]
    procedure Write_RecordOptionMemberA_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT VIS Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        V := Row.O::A;
        ClearLastError();
        RR.Open(Database::"LT VIS Row");
        FR := RR.Field(4);
        Ok := TryValue(FR, V);
        ObserveTry(Observer, 'recmembera_tryfn_value', Ok);
        Observer.Observe('recmembera_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('recmembera_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('recmembera_tryfn_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('recmembera_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48495340149 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('recmembera_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('recmembera_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('recmembera_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Source RecordOptionMemberA (recmembera), then FR.Value := V into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_RecordOptionMemberA_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT VIS Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        V := Row.O::A;
        ClearLastError();
        RR.Open(Database::"LT VIS Row");
        FR := RR.Field(4);
        asserterror FR.Value := V;
        Observer.ObserveError('recmembera_aserr_assign');
        Observer.Observe('recmembera_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('recmembera_aserr_assign|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('recmembera_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48495340149 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('recmembera_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('recmembera_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('recmembera_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Source RecordOptionMemberA (recmembera), then FR.Value(V) into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_RecordOptionMemberA_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT VIS Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        V := Row.O::A;
        ClearLastError();
        RR.Open(Database::"LT VIS Row");
        FR := RR.Field(4);
        asserterror FR.Value(V);
        Observer.ObserveError('recmembera_aserr_value');
        Observer.Observe('recmembera_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('recmembera_aserr_value|text', 'The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('recmembera_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48495340149 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('recmembera_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('recmembera_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('recmembera_aserr_value_after', '');
        Observer.Verify();
    end;

    // V := LocalO (LocalO: Option A,B,C, set to B), then V := 1 on the same Variant.
    [Test]
    procedure Variant_ReassignedFromOption()
    var
        Observer: Codeunit "Probe Observer";
        LocalO: Option A,B,C;
        V: Variant;
    begin
        Initialize();
        LocalO := LocalO::B;
        V := LocalO;
        Observer.Observe('reassigned_first_flags', Flags(V));
        V := 1;
        ObserveVariant(Observer, 'reassigned', V);
        Observer.Expect('reassigned_first_flags', 'Option,');
        Observer.Expect('reassigned_flags', 'Integer,');
        Observer.Expect('reassigned_isoption', 'No');
        Observer.Expect('reassigned_isinteger', 'Yes');
        Observer.Expect('reassigned_format', '1');
        Observer.Expect('reassigned_format9', '1');
        Observer.Verify();
    end;

    // Source ReassignedFromOption (reassigned), then FR.Value := V into the Date field through a used TryFunction.
    [Test]
    procedure Write_ReassignedFromOption_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        LocalO: Option A,B,C;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        LocalO := LocalO::B;
        V := LocalO;
        V := 1;
        ClearLastError();
        RR.Open(Database::"LT VIS Row");
        FR := RR.Field(4);
        Ok := TryAssign(FR, V);
        ObserveTry(Observer, 'reassigned_tryfn_assign', Ok);
        Observer.Observe('reassigned_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('reassigned_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('reassigned_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('reassigned_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48495340149 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('reassigned_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('reassigned_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('reassigned_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Source ReassignedFromOption (reassigned), then FR.Value(V) into the Date field through a used TryFunction.
    [Test]
    procedure Write_ReassignedFromOption_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        LocalO: Option A,B,C;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        LocalO := LocalO::B;
        V := LocalO;
        V := 1;
        ClearLastError();
        RR.Open(Database::"LT VIS Row");
        FR := RR.Field(4);
        Ok := TryValue(FR, V);
        ObserveTry(Observer, 'reassigned_tryfn_value', Ok);
        Observer.Observe('reassigned_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('reassigned_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('reassigned_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('reassigned_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48495340149 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('reassigned_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('reassigned_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('reassigned_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Source ReassignedFromOption (reassigned), then FR.Value := V into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_ReassignedFromOption_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        LocalO: Option A,B,C;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        LocalO := LocalO::B;
        V := LocalO;
        V := 1;
        ClearLastError();
        RR.Open(Database::"LT VIS Row");
        FR := RR.Field(4);
        asserterror FR.Value := V;
        Observer.ObserveError('reassigned_aserr_assign');
        Observer.Observe('reassigned_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('reassigned_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('reassigned_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48495340149 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('reassigned_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('reassigned_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('reassigned_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Source ReassignedFromOption (reassigned), then FR.Value(V) into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_ReassignedFromOption_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        LocalO: Option A,B,C;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        LocalO := LocalO::B;
        V := LocalO;
        V := 1;
        ClearLastError();
        RR.Open(Database::"LT VIS Row");
        FR := RR.Field(4);
        asserterror FR.Value(V);
        Observer.ObserveError('reassigned_aserr_value');
        Observer.Observe('reassigned_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('reassigned_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('reassigned_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48495340149 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('reassigned_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('reassigned_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('reassigned_aserr_value_after', '');
        Observer.Verify();
    end;

    // A by-value Variant parameter that the callee reassigns to 1; the caller passes V := LocalO (LocalO = B).
    [Test]
    procedure Variant_ParameterReassigned()
    var
        Observer: Codeunit "Probe Observer";
        LocalO: Option A,B,C;
        V: Variant;
    begin
        Initialize();
        LocalO := LocalO::B;
        V := LocalO;
        Observer.Observe('param_caller_flags', Flags(V));
        ObserveReassignedParameter(Observer, V);
        Observer.Expect('param_caller_flags', 'Option,');
        Observer.Expect('param_flags', 'Integer,');
        Observer.Expect('param_isoption', 'No');
        Observer.Expect('param_isinteger', 'Yes');
        Observer.Expect('param_format', '1');
        Observer.Expect('param_format9', '1');
        Observer.Verify();
    end;

    // The caller passes V := LocalO (LocalO = B); the TryFunction reassigns its by-value V to 1, then FR.Value := V into the Date field.
    [Test]
    procedure Write_ParameterReassigned_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        LocalO: Option A,B,C;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        LocalO := LocalO::B;
        V := LocalO;
        ClearLastError();
        RR.Open(Database::"LT VIS Row");
        FR := RR.Field(4);
        Ok := TryAssignReset(FR, V);
        ObserveTry(Observer, 'param_tryfn_assign', Ok);
        Observer.Observe('param_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('param_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('param_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('param_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48495340149 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('param_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('param_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('param_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // The caller passes V := LocalO (LocalO = B); the TryFunction reassigns its by-value V to 1, then FR.Value(V) into the Date field.
    [Test]
    procedure Write_ParameterReassigned_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        LocalO: Option A,B,C;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        LocalO := LocalO::B;
        V := LocalO;
        ClearLastError();
        RR.Open(Database::"LT VIS Row");
        FR := RR.Field(4);
        Ok := TryValueReset(FR, V);
        ObserveTry(Observer, 'param_tryfn_value', Ok);
        Observer.Observe('param_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('param_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('param_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('param_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48495340149 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('param_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('param_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('param_tryfn_value_after', '');
        Observer.Verify();
    end;
}
