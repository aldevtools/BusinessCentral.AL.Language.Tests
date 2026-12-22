// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/variant/variant-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own table 73507 "LT VIS3 Row"; test codeunit 73507
// Probe (AL Runner issue 9264, review of AL Runner pull request 10659): seven more sources of the value 1 in a Variant, written
//   into a Date field through a FieldRef. FvcVariantIntegerSourcesIntoDate.al (codeunit 73488, corpus pull request 2097) and
//   FvcVariantIntegerSourcesIntoDate2.al (codeunit 73489, corpus pull request 2099) measured other sources in the same shape. This
//   file measures the sources the review of 10659 asks for: Time - Time, DateTime - DateTime, Byte arithmetic (+ and *), Char
//   arithmetic, a Variant returned by a procedure and a Variant filled through a var parameter. Each source is meant to leave the
//   value 1 in the Variant; the readings show what the Variant really holds: six sources leave an Integer, DateTime - DateTime
//   leaves a Duration.
//   Measured by this pull request's CI run 48624570516 on 27.5, 28.5 and 29.0; the readings are asserted verbatim.
//   Finding: Time - Time, Byte + 0, Byte * 1, Char + 0, a Variant returned by a procedure and a Variant filled through a var
//   parameter (timediff, byteadd, bytemul, charadd, procret, varparam) all leave an Integer in the Variant, on every version:
//   flags 'Integer,', IsInteger Yes, IsOption, IsDuration, IsDateTime, IsDate, IsTime, IsByte and IsChar No, Format(V) and
//   Format(V, 0, 9) '1'. They give the typed Integer's write answers. Time - Time is an Integer in BC, not a Duration.
//   Finding: DateTime - DateTime (dtdiff) leaves a Duration, on every version: flags '' (empty), IsDuration Yes, IsInteger and
//   every other Is* flag No, Format(V) '1 millisecond', Format(V, 0, 9) 'P0DT0H0M0.001S'. Its writes fail with Duration texts,
//   with the same error codes as the Integer's.
//   Every write of every source's Variant into the Date field fails, for every frame and form (FR.Value := V and FR.Value(V));
//   every TryFunction returns false (No) and the field stays blank (''):
//     BC 28.5 and 29.0: 'The format of the Date '1' does not match your device's date settings.\\Make sure that the day, month, and
//       year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format
//       'yyyy-mm-dd'.' (Evaluate:Conversion) for the six Integer sources; for dtdiff the same text with '1 millisecond' in place
//       of '1' (Evaluate:Conversion)
//     BC 27.5 (#else): 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.' (Conversion) for the
//       six Integer sources, 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDuration to System.DateTime.' (Conversion)
//       for dtdiff
//   Only the text and code lines are version-guarded; 28.5 and 29.0 agree on every reading.
//   Table 73507: Id (Integer, the key) and DateF (field 2, a Normal Date field outside the key).
//   Sources (<Src> in the test name, <src> in the reading keys):
//     TimeDifference (timediff)   T1 := 080000T; T2 := T1 + 1; V := T2 - T1 (T1, T2: Time; Time - Time, one millisecond apart)
//     DateTimeDifference (dtdiff) DT1 := CreateDateTime(20240101D, 080000T); DT2 := CreateDateTime(20240101D, 080000.001T);
//                                 V := DT2 - DT1 (DateTime - DateTime, one millisecond apart)
//     ByteAdd (byteadd)           B := 1; V := B + 0 (B: Byte)
//     ByteMultiply (bytemul)      B := 1; V := B * 1 (B: Byte)
//     CharAdd (charadd)           C := 1; V := C + 0 (C: Char)
//     ProcedureVariant (procret)  V := GetV() (local procedure GetV(): Variant; I: Integer := 1; exit(I))
//     VarParameter (varparam)     Fill(V) (local procedure Fill(var V: Variant); I: Integer := 1; V := I)
//   Cells:
//     Variant_<Src>                    readings of the Variant: <src>_flags (the Is* flags in the shape of LTP89IsMisc.al's Flags
//                                      helper), <src>_isoption, <src>_isinteger, <src>_isduration, <src>_isdatetime, <src>_isdate,
//                                      <src>_istime, <src>_isbyte, <src>_ischar, <src>_format (Format(V)), <src>_format9
//                                      (Format(V, 0, 9)).
//     Write_<Src>_<Frame>_<Form>       a write of that Variant into DateF on a fresh RR.Open, FR := RR.Field(2); Frame is TryFunction
//                                      (Ok := TryAssign(FR, V) or TryValue(FR, V), FR by var; reading <cell>_try) or AssertError (a
//                                      lone asserterror in the test method); Form is Assign (FR.Value := V) or Value (FR.Value(V)).
//                                      The cell key is <src>_<frame>_<form> (frame tryfn or aserr; form assign or value). Readings:
//                                      <cell>|text and <cell>|code (ObserveError; 'none' for both when the TryFunction returned true)
//                                      and <cell>_after (Format(FR.Value, 0, 9) after the write).
//   Each write test: Initialize() (DeleteAll), V set, ClearLastError, RR.Open, FR := RR.Field(2), then the write; nothing runs between
//   RR.Field and the write.
//   Not measured: values other than 1; other Variant sources (Byte - or div, Char * or -, a procedure or var parameter Variant set
//   from another type than Integer, a procedure returning Integer into a Variant); FR.Validate(V); a Time, DateTime or Integer
//   target field.
// BC versions: 27, 28, 29 by CI
table 73507 "LT VIS3 Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; DateF; Date) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 73507 "LT VIS3 Sources Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // Every test's first line: the table starts empty.
    local procedure Initialize()
    var
        Row: Record "LT VIS3 Row";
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
        Observer.Observe(Src + '_isduration', Format(V.IsDuration()));
        Observer.Observe(Src + '_isdatetime', Format(V.IsDateTime()));
        Observer.Observe(Src + '_isdate', Format(V.IsDate()));
        Observer.Observe(Src + '_istime', Format(V.IsTime()));
        Observer.Observe(Src + '_isbyte', Format(V.IsByte()));
        Observer.Observe(Src + '_ischar', Format(V.IsChar()));
        Observer.Observe(Src + '_format', Format(V));
        Observer.Observe(Src + '_format9', Format(V, 0, 9));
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

    local procedure ObserveTry(var Observer: Codeunit "Probe Observer"; Cell: Text; Ok: Boolean)
    begin
        Observer.Observe(Cell + '_try', Format(Ok));
        if Ok then begin
            Observer.Observe(Cell + '|text', 'none');
            Observer.Observe(Cell + '|code', 'none');
        end else
            Observer.ObserveError(Cell);
    end;

    // Source procret: a Variant returned by a procedure, set from the Integer 1.
    local procedure GetV(): Variant
    var
        I: Integer;
    begin
        I := 1;
        exit(I);
    end;

    // Source varparam: a Variant filled through a var parameter from the Integer 1.
    local procedure Fill(var V: Variant)
    var
        I: Integer;
    begin
        I := 1;
        V := I;
    end;

    // T1 := 080000T; T2 := T1 + 1; V := T2 - T1 (T1, T2: Time; Time - Time, one millisecond apart).
    // Time - Time leaves an Integer, not a Duration, on every version (flags 'Integer,', IsInteger Yes, IsDuration No).
    [Test]
    procedure Variant_TimeDifference()
    var
        Observer: Codeunit "Probe Observer";
        T1: Time;
        T2: Time;
        V: Variant;
    begin
        Initialize();
        T1 := 080000T;
        T2 := T1 + 1;
        V := T2 - T1;
        ObserveVariant(Observer, 'timediff', V);
        Observer.Expect('timediff_flags', 'Integer,');
        Observer.Expect('timediff_isoption', 'No');
        Observer.Expect('timediff_isinteger', 'Yes');
        Observer.Expect('timediff_isduration', 'No');
        Observer.Expect('timediff_isdatetime', 'No');
        Observer.Expect('timediff_isdate', 'No');
        Observer.Expect('timediff_istime', 'No');
        Observer.Expect('timediff_isbyte', 'No');
        Observer.Expect('timediff_ischar', 'No');
        Observer.Expect('timediff_format', '1');
        Observer.Expect('timediff_format9', '1');
        Observer.Verify();
    end;

    // Source TimeDifference (timediff), then FR.Value := V into the Date field through a used TryFunction.
    [Test]
    procedure Write_TimeDifference_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        T1: Time;
        T2: Time;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        T1 := 080000T;
        T2 := T1 + 1;
        V := T2 - T1;
        ClearLastError();
        RR.Open(Database::"LT VIS3 Row");
        FR := RR.Field(2);
        Ok := TryAssign(FR, V);
        ObserveTry(Observer, 'timediff_tryfn_assign', Ok);
        Observer.Observe('timediff_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('timediff_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('timediff_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('timediff_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48624570516 on 27.5
        Observer.Expect('timediff_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('timediff_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('timediff_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Source TimeDifference (timediff), then FR.Value(V) into the Date field through a used TryFunction.
    [Test]
    procedure Write_TimeDifference_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        T1: Time;
        T2: Time;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        T1 := 080000T;
        T2 := T1 + 1;
        V := T2 - T1;
        ClearLastError();
        RR.Open(Database::"LT VIS3 Row");
        FR := RR.Field(2);
        Ok := TryValue(FR, V);
        ObserveTry(Observer, 'timediff_tryfn_value', Ok);
        Observer.Observe('timediff_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('timediff_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('timediff_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('timediff_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48624570516 on 27.5
        Observer.Expect('timediff_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('timediff_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('timediff_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Source TimeDifference (timediff), then FR.Value := V into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_TimeDifference_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        T1: Time;
        T2: Time;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        T1 := 080000T;
        T2 := T1 + 1;
        V := T2 - T1;
        ClearLastError();
        RR.Open(Database::"LT VIS3 Row");
        FR := RR.Field(2);
        asserterror FR.Value := V;
        Observer.ObserveError('timediff_aserr_assign');
        Observer.Observe('timediff_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('timediff_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('timediff_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48624570516 on 27.5
        Observer.Expect('timediff_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('timediff_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('timediff_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Source TimeDifference (timediff), then FR.Value(V) into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_TimeDifference_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        T1: Time;
        T2: Time;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        T1 := 080000T;
        T2 := T1 + 1;
        V := T2 - T1;
        ClearLastError();
        RR.Open(Database::"LT VIS3 Row");
        FR := RR.Field(2);
        asserterror FR.Value(V);
        Observer.ObserveError('timediff_aserr_value');
        Observer.Observe('timediff_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('timediff_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('timediff_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48624570516 on 27.5
        Observer.Expect('timediff_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('timediff_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('timediff_aserr_value_after', '');
        Observer.Verify();
    end;

    // DT1 := CreateDateTime(20240101D, 080000T); DT2 := CreateDateTime(20240101D, 080000.001T); V := DT2 - DT1.
    // DateTime - DateTime leaves a Duration, not an Integer, on every version (flags '', IsDuration Yes, IsInteger No,
    // Format(V) '1 millisecond').
    [Test]
    procedure Variant_DateTimeDifference()
    var
        Observer: Codeunit "Probe Observer";
        DT1: DateTime;
        DT2: DateTime;
        V: Variant;
    begin
        Initialize();
        DT1 := CreateDateTime(20240101D, 080000T);
        DT2 := CreateDateTime(20240101D, 080000.001T);
        V := DT2 - DT1;
        ObserveVariant(Observer, 'dtdiff', V);
        Observer.Expect('dtdiff_flags', '');
        Observer.Expect('dtdiff_isoption', 'No');
        Observer.Expect('dtdiff_isinteger', 'No');
        Observer.Expect('dtdiff_isduration', 'Yes');
        Observer.Expect('dtdiff_isdatetime', 'No');
        Observer.Expect('dtdiff_isdate', 'No');
        Observer.Expect('dtdiff_istime', 'No');
        Observer.Expect('dtdiff_isbyte', 'No');
        Observer.Expect('dtdiff_ischar', 'No');
        Observer.Expect('dtdiff_format', '1 millisecond');
        Observer.Expect('dtdiff_format9', 'P0DT0H0M0.001S');
        Observer.Verify();
    end;

    // Source DateTimeDifference (dtdiff), then FR.Value := V into the Date field through a used TryFunction.
    [Test]
    procedure Write_DateTimeDifference_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        DT1: DateTime;
        DT2: DateTime;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        DT1 := CreateDateTime(20240101D, 080000T);
        DT2 := CreateDateTime(20240101D, 080000.001T);
        V := DT2 - DT1;
        ClearLastError();
        RR.Open(Database::"LT VIS3 Row");
        FR := RR.Field(2);
        Ok := TryAssign(FR, V);
        ObserveTry(Observer, 'dtdiff_tryfn_assign', Ok);
        Observer.Observe('dtdiff_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('dtdiff_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('dtdiff_tryfn_assign|text', 'The format of the Date ''1 millisecond'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('dtdiff_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48624570516 on 27.5
        Observer.Expect('dtdiff_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDuration to System.DateTime.');
        Observer.Expect('dtdiff_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('dtdiff_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Source DateTimeDifference (dtdiff), then FR.Value(V) into the Date field through a used TryFunction.
    [Test]
    procedure Write_DateTimeDifference_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        DT1: DateTime;
        DT2: DateTime;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        DT1 := CreateDateTime(20240101D, 080000T);
        DT2 := CreateDateTime(20240101D, 080000.001T);
        V := DT2 - DT1;
        ClearLastError();
        RR.Open(Database::"LT VIS3 Row");
        FR := RR.Field(2);
        Ok := TryValue(FR, V);
        ObserveTry(Observer, 'dtdiff_tryfn_value', Ok);
        Observer.Observe('dtdiff_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('dtdiff_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('dtdiff_tryfn_value|text', 'The format of the Date ''1 millisecond'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('dtdiff_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48624570516 on 27.5
        Observer.Expect('dtdiff_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDuration to System.DateTime.');
        Observer.Expect('dtdiff_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('dtdiff_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Source DateTimeDifference (dtdiff), then FR.Value := V into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_DateTimeDifference_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        DT1: DateTime;
        DT2: DateTime;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        DT1 := CreateDateTime(20240101D, 080000T);
        DT2 := CreateDateTime(20240101D, 080000.001T);
        V := DT2 - DT1;
        ClearLastError();
        RR.Open(Database::"LT VIS3 Row");
        FR := RR.Field(2);
        asserterror FR.Value := V;
        Observer.ObserveError('dtdiff_aserr_assign');
        Observer.Observe('dtdiff_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('dtdiff_aserr_assign|text', 'The format of the Date ''1 millisecond'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('dtdiff_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48624570516 on 27.5
        Observer.Expect('dtdiff_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDuration to System.DateTime.');
        Observer.Expect('dtdiff_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('dtdiff_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Source DateTimeDifference (dtdiff), then FR.Value(V) into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_DateTimeDifference_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        DT1: DateTime;
        DT2: DateTime;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        DT1 := CreateDateTime(20240101D, 080000T);
        DT2 := CreateDateTime(20240101D, 080000.001T);
        V := DT2 - DT1;
        ClearLastError();
        RR.Open(Database::"LT VIS3 Row");
        FR := RR.Field(2);
        asserterror FR.Value(V);
        Observer.ObserveError('dtdiff_aserr_value');
        Observer.Observe('dtdiff_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('dtdiff_aserr_value|text', 'The format of the Date ''1 millisecond'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('dtdiff_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48624570516 on 27.5
        Observer.Expect('dtdiff_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDuration to System.DateTime.');
        Observer.Expect('dtdiff_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('dtdiff_aserr_value_after', '');
        Observer.Verify();
    end;

    // B := 1; V := B + 0 (B: Byte).
    // The Variant holds an Integer on every version (flags 'Integer,', IsInteger Yes, IsDuration, IsByte and IsChar No).
    [Test]
    procedure Variant_ByteAdd()
    var
        Observer: Codeunit "Probe Observer";
        B: Byte;
        V: Variant;
    begin
        Initialize();
        B := 1;
        V := B + 0;
        ObserveVariant(Observer, 'byteadd', V);
        Observer.Expect('byteadd_flags', 'Integer,');
        Observer.Expect('byteadd_isoption', 'No');
        Observer.Expect('byteadd_isinteger', 'Yes');
        Observer.Expect('byteadd_isduration', 'No');
        Observer.Expect('byteadd_isdatetime', 'No');
        Observer.Expect('byteadd_isdate', 'No');
        Observer.Expect('byteadd_istime', 'No');
        Observer.Expect('byteadd_isbyte', 'No');
        Observer.Expect('byteadd_ischar', 'No');
        Observer.Expect('byteadd_format', '1');
        Observer.Expect('byteadd_format9', '1');
        Observer.Verify();
    end;

    // Source ByteAdd (byteadd), then FR.Value := V into the Date field through a used TryFunction.
    [Test]
    procedure Write_ByteAdd_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        B: Byte;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        B := 1;
        V := B + 0;
        ClearLastError();
        RR.Open(Database::"LT VIS3 Row");
        FR := RR.Field(2);
        Ok := TryAssign(FR, V);
        ObserveTry(Observer, 'byteadd_tryfn_assign', Ok);
        Observer.Observe('byteadd_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('byteadd_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('byteadd_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('byteadd_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48624570516 on 27.5
        Observer.Expect('byteadd_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('byteadd_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('byteadd_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Source ByteAdd (byteadd), then FR.Value(V) into the Date field through a used TryFunction.
    [Test]
    procedure Write_ByteAdd_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        B: Byte;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        B := 1;
        V := B + 0;
        ClearLastError();
        RR.Open(Database::"LT VIS3 Row");
        FR := RR.Field(2);
        Ok := TryValue(FR, V);
        ObserveTry(Observer, 'byteadd_tryfn_value', Ok);
        Observer.Observe('byteadd_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('byteadd_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('byteadd_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('byteadd_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48624570516 on 27.5
        Observer.Expect('byteadd_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('byteadd_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('byteadd_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Source ByteAdd (byteadd), then FR.Value := V into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_ByteAdd_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        B: Byte;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        B := 1;
        V := B + 0;
        ClearLastError();
        RR.Open(Database::"LT VIS3 Row");
        FR := RR.Field(2);
        asserterror FR.Value := V;
        Observer.ObserveError('byteadd_aserr_assign');
        Observer.Observe('byteadd_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('byteadd_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('byteadd_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48624570516 on 27.5
        Observer.Expect('byteadd_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('byteadd_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('byteadd_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Source ByteAdd (byteadd), then FR.Value(V) into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_ByteAdd_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        B: Byte;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        B := 1;
        V := B + 0;
        ClearLastError();
        RR.Open(Database::"LT VIS3 Row");
        FR := RR.Field(2);
        asserterror FR.Value(V);
        Observer.ObserveError('byteadd_aserr_value');
        Observer.Observe('byteadd_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('byteadd_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('byteadd_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48624570516 on 27.5
        Observer.Expect('byteadd_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('byteadd_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('byteadd_aserr_value_after', '');
        Observer.Verify();
    end;

    // B := 1; V := B * 1 (B: Byte).
    // The Variant holds an Integer on every version (flags 'Integer,', IsInteger Yes, IsDuration, IsByte and IsChar No).
    [Test]
    procedure Variant_ByteMultiply()
    var
        Observer: Codeunit "Probe Observer";
        B: Byte;
        V: Variant;
    begin
        Initialize();
        B := 1;
        V := B * 1;
        ObserveVariant(Observer, 'bytemul', V);
        Observer.Expect('bytemul_flags', 'Integer,');
        Observer.Expect('bytemul_isoption', 'No');
        Observer.Expect('bytemul_isinteger', 'Yes');
        Observer.Expect('bytemul_isduration', 'No');
        Observer.Expect('bytemul_isdatetime', 'No');
        Observer.Expect('bytemul_isdate', 'No');
        Observer.Expect('bytemul_istime', 'No');
        Observer.Expect('bytemul_isbyte', 'No');
        Observer.Expect('bytemul_ischar', 'No');
        Observer.Expect('bytemul_format', '1');
        Observer.Expect('bytemul_format9', '1');
        Observer.Verify();
    end;

    // Source ByteMultiply (bytemul), then FR.Value := V into the Date field through a used TryFunction.
    [Test]
    procedure Write_ByteMultiply_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        B: Byte;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        B := 1;
        V := B * 1;
        ClearLastError();
        RR.Open(Database::"LT VIS3 Row");
        FR := RR.Field(2);
        Ok := TryAssign(FR, V);
        ObserveTry(Observer, 'bytemul_tryfn_assign', Ok);
        Observer.Observe('bytemul_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('bytemul_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('bytemul_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('bytemul_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48624570516 on 27.5
        Observer.Expect('bytemul_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('bytemul_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('bytemul_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Source ByteMultiply (bytemul), then FR.Value(V) into the Date field through a used TryFunction.
    [Test]
    procedure Write_ByteMultiply_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        B: Byte;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        B := 1;
        V := B * 1;
        ClearLastError();
        RR.Open(Database::"LT VIS3 Row");
        FR := RR.Field(2);
        Ok := TryValue(FR, V);
        ObserveTry(Observer, 'bytemul_tryfn_value', Ok);
        Observer.Observe('bytemul_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('bytemul_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('bytemul_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('bytemul_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48624570516 on 27.5
        Observer.Expect('bytemul_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('bytemul_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('bytemul_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Source ByteMultiply (bytemul), then FR.Value := V into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_ByteMultiply_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        B: Byte;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        B := 1;
        V := B * 1;
        ClearLastError();
        RR.Open(Database::"LT VIS3 Row");
        FR := RR.Field(2);
        asserterror FR.Value := V;
        Observer.ObserveError('bytemul_aserr_assign');
        Observer.Observe('bytemul_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('bytemul_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('bytemul_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48624570516 on 27.5
        Observer.Expect('bytemul_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('bytemul_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('bytemul_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Source ByteMultiply (bytemul), then FR.Value(V) into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_ByteMultiply_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        B: Byte;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        B := 1;
        V := B * 1;
        ClearLastError();
        RR.Open(Database::"LT VIS3 Row");
        FR := RR.Field(2);
        asserterror FR.Value(V);
        Observer.ObserveError('bytemul_aserr_value');
        Observer.Observe('bytemul_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('bytemul_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('bytemul_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48624570516 on 27.5
        Observer.Expect('bytemul_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('bytemul_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('bytemul_aserr_value_after', '');
        Observer.Verify();
    end;

    // C := 1; V := C + 0 (C: Char).
    // The Variant holds an Integer on every version (flags 'Integer,', IsInteger Yes, IsDuration, IsByte and IsChar No).
    [Test]
    procedure Variant_CharAdd()
    var
        Observer: Codeunit "Probe Observer";
        C: Char;
        V: Variant;
    begin
        Initialize();
        C := 1;
        V := C + 0;
        ObserveVariant(Observer, 'charadd', V);
        Observer.Expect('charadd_flags', 'Integer,');
        Observer.Expect('charadd_isoption', 'No');
        Observer.Expect('charadd_isinteger', 'Yes');
        Observer.Expect('charadd_isduration', 'No');
        Observer.Expect('charadd_isdatetime', 'No');
        Observer.Expect('charadd_isdate', 'No');
        Observer.Expect('charadd_istime', 'No');
        Observer.Expect('charadd_isbyte', 'No');
        Observer.Expect('charadd_ischar', 'No');
        Observer.Expect('charadd_format', '1');
        Observer.Expect('charadd_format9', '1');
        Observer.Verify();
    end;

    // Source CharAdd (charadd), then FR.Value := V into the Date field through a used TryFunction.
    [Test]
    procedure Write_CharAdd_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        C: Char;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        C := 1;
        V := C + 0;
        ClearLastError();
        RR.Open(Database::"LT VIS3 Row");
        FR := RR.Field(2);
        Ok := TryAssign(FR, V);
        ObserveTry(Observer, 'charadd_tryfn_assign', Ok);
        Observer.Observe('charadd_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('charadd_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('charadd_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('charadd_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48624570516 on 27.5
        Observer.Expect('charadd_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('charadd_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('charadd_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Source CharAdd (charadd), then FR.Value(V) into the Date field through a used TryFunction.
    [Test]
    procedure Write_CharAdd_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        C: Char;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        C := 1;
        V := C + 0;
        ClearLastError();
        RR.Open(Database::"LT VIS3 Row");
        FR := RR.Field(2);
        Ok := TryValue(FR, V);
        ObserveTry(Observer, 'charadd_tryfn_value', Ok);
        Observer.Observe('charadd_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('charadd_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('charadd_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('charadd_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48624570516 on 27.5
        Observer.Expect('charadd_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('charadd_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('charadd_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Source CharAdd (charadd), then FR.Value := V into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_CharAdd_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        C: Char;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        C := 1;
        V := C + 0;
        ClearLastError();
        RR.Open(Database::"LT VIS3 Row");
        FR := RR.Field(2);
        asserterror FR.Value := V;
        Observer.ObserveError('charadd_aserr_assign');
        Observer.Observe('charadd_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('charadd_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('charadd_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48624570516 on 27.5
        Observer.Expect('charadd_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('charadd_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('charadd_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Source CharAdd (charadd), then FR.Value(V) into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_CharAdd_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        C: Char;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        C := 1;
        V := C + 0;
        ClearLastError();
        RR.Open(Database::"LT VIS3 Row");
        FR := RR.Field(2);
        asserterror FR.Value(V);
        Observer.ObserveError('charadd_aserr_value');
        Observer.Observe('charadd_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('charadd_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('charadd_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48624570516 on 27.5
        Observer.Expect('charadd_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('charadd_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('charadd_aserr_value_after', '');
        Observer.Verify();
    end;

    // V := GetV() (local procedure GetV(): Variant; I: Integer := 1; exit(I)).
    // The Variant holds an Integer on every version (flags 'Integer,', IsInteger Yes, IsDuration, IsByte and IsChar No).
    [Test]
    procedure Variant_ProcedureVariant()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
    begin
        Initialize();
        V := GetV();
        ObserveVariant(Observer, 'procret', V);
        Observer.Expect('procret_flags', 'Integer,');
        Observer.Expect('procret_isoption', 'No');
        Observer.Expect('procret_isinteger', 'Yes');
        Observer.Expect('procret_isduration', 'No');
        Observer.Expect('procret_isdatetime', 'No');
        Observer.Expect('procret_isdate', 'No');
        Observer.Expect('procret_istime', 'No');
        Observer.Expect('procret_isbyte', 'No');
        Observer.Expect('procret_ischar', 'No');
        Observer.Expect('procret_format', '1');
        Observer.Expect('procret_format9', '1');
        Observer.Verify();
    end;

    // Source ProcedureVariant (procret), then FR.Value := V into the Date field through a used TryFunction.
    [Test]
    procedure Write_ProcedureVariant_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        V := GetV();
        ClearLastError();
        RR.Open(Database::"LT VIS3 Row");
        FR := RR.Field(2);
        Ok := TryAssign(FR, V);
        ObserveTry(Observer, 'procret_tryfn_assign', Ok);
        Observer.Observe('procret_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('procret_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('procret_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('procret_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48624570516 on 27.5
        Observer.Expect('procret_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('procret_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('procret_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Source ProcedureVariant (procret), then FR.Value(V) into the Date field through a used TryFunction.
    [Test]
    procedure Write_ProcedureVariant_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        V := GetV();
        ClearLastError();
        RR.Open(Database::"LT VIS3 Row");
        FR := RR.Field(2);
        Ok := TryValue(FR, V);
        ObserveTry(Observer, 'procret_tryfn_value', Ok);
        Observer.Observe('procret_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('procret_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('procret_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('procret_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48624570516 on 27.5
        Observer.Expect('procret_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('procret_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('procret_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Source ProcedureVariant (procret), then FR.Value := V into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_ProcedureVariant_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        V := GetV();
        ClearLastError();
        RR.Open(Database::"LT VIS3 Row");
        FR := RR.Field(2);
        asserterror FR.Value := V;
        Observer.ObserveError('procret_aserr_assign');
        Observer.Observe('procret_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('procret_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('procret_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48624570516 on 27.5
        Observer.Expect('procret_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('procret_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('procret_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Source ProcedureVariant (procret), then FR.Value(V) into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_ProcedureVariant_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        V := GetV();
        ClearLastError();
        RR.Open(Database::"LT VIS3 Row");
        FR := RR.Field(2);
        asserterror FR.Value(V);
        Observer.ObserveError('procret_aserr_value');
        Observer.Observe('procret_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('procret_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('procret_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48624570516 on 27.5
        Observer.Expect('procret_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('procret_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('procret_aserr_value_after', '');
        Observer.Verify();
    end;

    // Fill(V) (local procedure Fill(var V: Variant); I: Integer := 1; V := I).
    // The Variant holds an Integer on every version (flags 'Integer,', IsInteger Yes, IsDuration, IsByte and IsChar No).
    [Test]
    procedure Variant_VarParameter()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
    begin
        Initialize();
        Fill(V);
        ObserveVariant(Observer, 'varparam', V);
        Observer.Expect('varparam_flags', 'Integer,');
        Observer.Expect('varparam_isoption', 'No');
        Observer.Expect('varparam_isinteger', 'Yes');
        Observer.Expect('varparam_isduration', 'No');
        Observer.Expect('varparam_isdatetime', 'No');
        Observer.Expect('varparam_isdate', 'No');
        Observer.Expect('varparam_istime', 'No');
        Observer.Expect('varparam_isbyte', 'No');
        Observer.Expect('varparam_ischar', 'No');
        Observer.Expect('varparam_format', '1');
        Observer.Expect('varparam_format9', '1');
        Observer.Verify();
    end;

    // Source VarParameter (varparam), then FR.Value := V into the Date field through a used TryFunction.
    [Test]
    procedure Write_VarParameter_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        Fill(V);
        ClearLastError();
        RR.Open(Database::"LT VIS3 Row");
        FR := RR.Field(2);
        Ok := TryAssign(FR, V);
        ObserveTry(Observer, 'varparam_tryfn_assign', Ok);
        Observer.Observe('varparam_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('varparam_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('varparam_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('varparam_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48624570516 on 27.5
        Observer.Expect('varparam_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('varparam_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('varparam_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Source VarParameter (varparam), then FR.Value(V) into the Date field through a used TryFunction.
    [Test]
    procedure Write_VarParameter_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        Fill(V);
        ClearLastError();
        RR.Open(Database::"LT VIS3 Row");
        FR := RR.Field(2);
        Ok := TryValue(FR, V);
        ObserveTry(Observer, 'varparam_tryfn_value', Ok);
        Observer.Observe('varparam_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('varparam_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('varparam_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('varparam_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48624570516 on 27.5
        Observer.Expect('varparam_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('varparam_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('varparam_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Source VarParameter (varparam), then FR.Value := V into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_VarParameter_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        Fill(V);
        ClearLastError();
        RR.Open(Database::"LT VIS3 Row");
        FR := RR.Field(2);
        asserterror FR.Value := V;
        Observer.ObserveError('varparam_aserr_assign');
        Observer.Observe('varparam_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('varparam_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('varparam_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48624570516 on 27.5
        Observer.Expect('varparam_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('varparam_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('varparam_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Source VarParameter (varparam), then FR.Value(V) into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_VarParameter_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        Fill(V);
        ClearLastError();
        RR.Open(Database::"LT VIS3 Row");
        FR := RR.Field(2);
        asserterror FR.Value(V);
        Observer.ObserveError('varparam_aserr_value');
        Observer.Observe('varparam_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('varparam_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('varparam_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48624570516 on 27.5
        Observer.Expect('varparam_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('varparam_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('varparam_aserr_value_after', '');
        Observer.Verify();
    end;
}
