// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/variant/variant-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own table 73489 "LT VIS2 Row"; test codeunit 73489
// Probe (AL Runner issue 9264, review of AL Runner pull request 10355): more sources of an Integer in a Variant, written into a Date
//   field through a FieldRef. FvcOptionMemberVariantIntoDate.al (codeunit 73487) measured V := Row.O::B and V := LocalO::B;
//   FvcVariantIntegerSourcesIntoDate.al (codeunit 73488, corpus pull request 2097) measures typed Integer locals, an Integer
//   expression, a record field, a procedure result, a FieldRef value, an Option member and reassigned Variants. This file measures
//   six more sources, in the same shape. Each source is meant to leave the value 1 in the Variant; the readings show what the
//   Variant really holds: five sources leave an Integer, Dec div 1 leaves a Decimal.
//   Measured by this pull request's CI run 48511532335 on 27.5, 28.5 and 29.0; the readings are asserted verbatim.
//   Finding: V := Dec div 1 (Dec: Decimal) leaves a Decimal in the Variant, not an Integer, on every version: flags 'Decimal,',
//   IsOption No, IsInteger No, Format(V) and Format(V, 0, 9) '1'. Its writes into the Date field fail like the Integer's on 28.5
//   and 29.0 (same text and code); on 27.5 the error names NavDecimal in place of NavInteger (Conversion).
//   The other five sources (varcopy, listget, dictget, json, datediff) leave an Integer and give the typed Integer's answers: on
//   every version flags 'Integer,', IsOption No, IsInteger Yes, Format(V) and Format(V, 0, 9) '1'.
//   Every write of every source's Variant into the Date field fails, for every frame and form (FR.Value := V and FR.Value(V));
//   every TryFunction returns false (No) and the field stays blank (''):
//     BC 28.5 and 29.0: 'The format of the Date '1' does not match your device's date settings.\\Make sure that the day, month, and
//       year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format
//       'yyyy-mm-dd'.' (Evaluate:Conversion), for all six sources
//     BC 27.5 (#else): 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.' (Conversion) for the
//       five Integer sources, 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDecimal to System.DateTime.' (Conversion)
//       for decdiv
//   Only the text and code lines are version-guarded; 28.5 and 29.0 agree on every reading.
//   Table 73489: Id (Integer, the key) and DateF (field 2, a Normal Date field outside the key).
//   Sources (<Src> in the test name, <src> in the reading keys):
//     VariantCopy (varcopy)     V1 := 1; V := V1 (V1: Variant)
//     ListGet (listget)         Lst.Add(1); V := Lst.Get(1) (Lst: List of [Integer])
//     DictionaryGet (dictget)   Dict.Add(1, 1); V := Dict.Get(1) (Dict: Dictionary of [Integer, Integer])
//     JsonAsInteger (json)      J.SetValue(1); V := J.AsInteger() (J: JsonValue, set from the Integer 1)
//     DateDifference (datediff) D1 := 20240101D; D2 := 20240102D; V := D2 - D1 (Date - Date, one day apart)
//     DecimalDiv (decdiv)       Dec := 1; V := Dec div 1 (Dec: Decimal; the div result in the Variant is a Decimal, not an Integer)
//   Cells:
//     Variant_<Src>                    readings of the Variant: <src>_flags (the Is* flags in the shape of LTP89IsMisc.al's Flags
//                                      helper), <src>_isoption, <src>_isinteger, <src>_format (Format(V)), <src>_format9
//                                      (Format(V, 0, 9)).
//     Write_<Src>_<Frame>_<Form>       a write of that Variant into DateF on a fresh RR.Open, FR := RR.Field(2); Frame is TryFunction
//                                      (Ok := TryAssign(FR, V) or TryValue(FR, V), FR by var; reading <cell>_try) or AssertError (a
//                                      lone asserterror in the test method); Form is Assign (FR.Value := V) or Value (FR.Value(V)).
//                                      The cell key is <src>_<frame>_<form> (frame tryfn or aserr; form assign or value). Readings:
//                                      <cell>|text and <cell>|code (ObserveError; 'none' for both when the TryFunction returned true)
//                                      and <cell>_after (Format(FR.Value, 0, 9) after the write).
//   Each write test: Initialize() (DeleteAll), V set, ClearLastError, RR.Open, FR := RR.Field(2), then the write; nothing runs between
//   RR.Field and the write.
//   Not measured: values other than 1; other Variant sources (a List or Dictionary of Variant, JsonValue.AsBigInteger or
//   AsDecimal, Time - Time, DateTime - DateTime, Integer div, Decimal Round); FR.Validate(V); a Time, DateTime or Integer target
//   field; a Variant parameter.
// BC versions: 27, 28, 29 by CI
table 73489 "LT VIS2 Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; DateF; Date) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 73489 "LT VIS2 Integer Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // Every test's first line: the table starts empty.
    local procedure Initialize()
    var
        Row: Record "LT VIS2 Row";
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

    // V1 := 1; V := V1 (V1: Variant).
    [Test]
    procedure Variant_VariantCopy()
    var
        Observer: Codeunit "Probe Observer";
        V1: Variant;
        V: Variant;
    begin
        Initialize();
        V1 := 1;
        V := V1;
        ObserveVariant(Observer, 'varcopy', V);
        Observer.Expect('varcopy_flags', 'Integer,');
        Observer.Expect('varcopy_isoption', 'No');
        Observer.Expect('varcopy_isinteger', 'Yes');
        Observer.Expect('varcopy_format', '1');
        Observer.Expect('varcopy_format9', '1');
        Observer.Verify();
    end;

    // Source VariantCopy (varcopy), then FR.Value := V into the Date field through a used TryFunction.
    [Test]
    procedure Write_VariantCopy_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        V1: Variant;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        V1 := 1;
        V := V1;
        ClearLastError();
        RR.Open(Database::"LT VIS2 Row");
        FR := RR.Field(2);
        Ok := TryAssign(FR, V);
        ObserveTry(Observer, 'varcopy_tryfn_assign', Ok);
        Observer.Observe('varcopy_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('varcopy_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('varcopy_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('varcopy_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48511532335 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('varcopy_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('varcopy_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('varcopy_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Source VariantCopy (varcopy), then FR.Value(V) into the Date field through a used TryFunction.
    [Test]
    procedure Write_VariantCopy_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        V1: Variant;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        V1 := 1;
        V := V1;
        ClearLastError();
        RR.Open(Database::"LT VIS2 Row");
        FR := RR.Field(2);
        Ok := TryValue(FR, V);
        ObserveTry(Observer, 'varcopy_tryfn_value', Ok);
        Observer.Observe('varcopy_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('varcopy_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('varcopy_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('varcopy_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48511532335 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('varcopy_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('varcopy_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('varcopy_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Source VariantCopy (varcopy), then FR.Value := V into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_VariantCopy_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        V1: Variant;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        V1 := 1;
        V := V1;
        ClearLastError();
        RR.Open(Database::"LT VIS2 Row");
        FR := RR.Field(2);
        asserterror FR.Value := V;
        Observer.ObserveError('varcopy_aserr_assign');
        Observer.Observe('varcopy_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('varcopy_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('varcopy_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48511532335 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('varcopy_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('varcopy_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('varcopy_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Source VariantCopy (varcopy), then FR.Value(V) into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_VariantCopy_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        V1: Variant;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        V1 := 1;
        V := V1;
        ClearLastError();
        RR.Open(Database::"LT VIS2 Row");
        FR := RR.Field(2);
        asserterror FR.Value(V);
        Observer.ObserveError('varcopy_aserr_value');
        Observer.Observe('varcopy_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('varcopy_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('varcopy_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48511532335 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('varcopy_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('varcopy_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('varcopy_aserr_value_after', '');
        Observer.Verify();
    end;

    // Lst.Add(1); V := Lst.Get(1) (Lst: List of [Integer]).
    [Test]
    procedure Variant_ListGet()
    var
        Observer: Codeunit "Probe Observer";
        Lst: List of [Integer];
        V: Variant;
    begin
        Initialize();
        Lst.Add(1);
        V := Lst.Get(1);
        ObserveVariant(Observer, 'listget', V);
        Observer.Expect('listget_flags', 'Integer,');
        Observer.Expect('listget_isoption', 'No');
        Observer.Expect('listget_isinteger', 'Yes');
        Observer.Expect('listget_format', '1');
        Observer.Expect('listget_format9', '1');
        Observer.Verify();
    end;

    // Source ListGet (listget), then FR.Value := V into the Date field through a used TryFunction.
    [Test]
    procedure Write_ListGet_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Lst: List of [Integer];
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        Lst.Add(1);
        V := Lst.Get(1);
        ClearLastError();
        RR.Open(Database::"LT VIS2 Row");
        FR := RR.Field(2);
        Ok := TryAssign(FR, V);
        ObserveTry(Observer, 'listget_tryfn_assign', Ok);
        Observer.Observe('listget_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('listget_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('listget_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('listget_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48511532335 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('listget_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('listget_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('listget_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Source ListGet (listget), then FR.Value(V) into the Date field through a used TryFunction.
    [Test]
    procedure Write_ListGet_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        Lst: List of [Integer];
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        Lst.Add(1);
        V := Lst.Get(1);
        ClearLastError();
        RR.Open(Database::"LT VIS2 Row");
        FR := RR.Field(2);
        Ok := TryValue(FR, V);
        ObserveTry(Observer, 'listget_tryfn_value', Ok);
        Observer.Observe('listget_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('listget_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('listget_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('listget_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48511532335 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('listget_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('listget_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('listget_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Source ListGet (listget), then FR.Value := V into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_ListGet_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Lst: List of [Integer];
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        Lst.Add(1);
        V := Lst.Get(1);
        ClearLastError();
        RR.Open(Database::"LT VIS2 Row");
        FR := RR.Field(2);
        asserterror FR.Value := V;
        Observer.ObserveError('listget_aserr_assign');
        Observer.Observe('listget_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('listget_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('listget_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48511532335 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('listget_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('listget_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('listget_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Source ListGet (listget), then FR.Value(V) into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_ListGet_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        Lst: List of [Integer];
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        Lst.Add(1);
        V := Lst.Get(1);
        ClearLastError();
        RR.Open(Database::"LT VIS2 Row");
        FR := RR.Field(2);
        asserterror FR.Value(V);
        Observer.ObserveError('listget_aserr_value');
        Observer.Observe('listget_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('listget_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('listget_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48511532335 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('listget_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('listget_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('listget_aserr_value_after', '');
        Observer.Verify();
    end;

    // Dict.Add(1, 1); V := Dict.Get(1) (Dict: Dictionary of [Integer, Integer]).
    [Test]
    procedure Variant_DictionaryGet()
    var
        Observer: Codeunit "Probe Observer";
        Dict: Dictionary of [Integer, Integer];
        V: Variant;
    begin
        Initialize();
        Dict.Add(1, 1);
        V := Dict.Get(1);
        ObserveVariant(Observer, 'dictget', V);
        Observer.Expect('dictget_flags', 'Integer,');
        Observer.Expect('dictget_isoption', 'No');
        Observer.Expect('dictget_isinteger', 'Yes');
        Observer.Expect('dictget_format', '1');
        Observer.Expect('dictget_format9', '1');
        Observer.Verify();
    end;

    // Source DictionaryGet (dictget), then FR.Value := V into the Date field through a used TryFunction.
    [Test]
    procedure Write_DictionaryGet_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Dict: Dictionary of [Integer, Integer];
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        Dict.Add(1, 1);
        V := Dict.Get(1);
        ClearLastError();
        RR.Open(Database::"LT VIS2 Row");
        FR := RR.Field(2);
        Ok := TryAssign(FR, V);
        ObserveTry(Observer, 'dictget_tryfn_assign', Ok);
        Observer.Observe('dictget_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('dictget_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('dictget_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('dictget_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48511532335 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('dictget_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('dictget_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('dictget_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Source DictionaryGet (dictget), then FR.Value(V) into the Date field through a used TryFunction.
    [Test]
    procedure Write_DictionaryGet_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        Dict: Dictionary of [Integer, Integer];
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        Dict.Add(1, 1);
        V := Dict.Get(1);
        ClearLastError();
        RR.Open(Database::"LT VIS2 Row");
        FR := RR.Field(2);
        Ok := TryValue(FR, V);
        ObserveTry(Observer, 'dictget_tryfn_value', Ok);
        Observer.Observe('dictget_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('dictget_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('dictget_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('dictget_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48511532335 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('dictget_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('dictget_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('dictget_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Source DictionaryGet (dictget), then FR.Value := V into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_DictionaryGet_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Dict: Dictionary of [Integer, Integer];
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        Dict.Add(1, 1);
        V := Dict.Get(1);
        ClearLastError();
        RR.Open(Database::"LT VIS2 Row");
        FR := RR.Field(2);
        asserterror FR.Value := V;
        Observer.ObserveError('dictget_aserr_assign');
        Observer.Observe('dictget_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('dictget_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('dictget_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48511532335 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('dictget_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('dictget_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('dictget_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Source DictionaryGet (dictget), then FR.Value(V) into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_DictionaryGet_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        Dict: Dictionary of [Integer, Integer];
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        Dict.Add(1, 1);
        V := Dict.Get(1);
        ClearLastError();
        RR.Open(Database::"LT VIS2 Row");
        FR := RR.Field(2);
        asserterror FR.Value(V);
        Observer.ObserveError('dictget_aserr_value');
        Observer.Observe('dictget_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('dictget_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('dictget_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48511532335 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('dictget_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('dictget_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('dictget_aserr_value_after', '');
        Observer.Verify();
    end;

    // J.SetValue(1); V := J.AsInteger() (J: JsonValue, set from the Integer 1).
    [Test]
    procedure Variant_JsonAsInteger()
    var
        Observer: Codeunit "Probe Observer";
        J: JsonValue;
        V: Variant;
    begin
        Initialize();
        J.SetValue(1);
        V := J.AsInteger();
        ObserveVariant(Observer, 'json', V);
        Observer.Expect('json_flags', 'Integer,');
        Observer.Expect('json_isoption', 'No');
        Observer.Expect('json_isinteger', 'Yes');
        Observer.Expect('json_format', '1');
        Observer.Expect('json_format9', '1');
        Observer.Verify();
    end;

    // Source JsonAsInteger (json), then FR.Value := V into the Date field through a used TryFunction.
    [Test]
    procedure Write_JsonAsInteger_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        J: JsonValue;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        J.SetValue(1);
        V := J.AsInteger();
        ClearLastError();
        RR.Open(Database::"LT VIS2 Row");
        FR := RR.Field(2);
        Ok := TryAssign(FR, V);
        ObserveTry(Observer, 'json_tryfn_assign', Ok);
        Observer.Observe('json_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('json_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('json_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('json_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48511532335 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('json_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('json_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('json_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Source JsonAsInteger (json), then FR.Value(V) into the Date field through a used TryFunction.
    [Test]
    procedure Write_JsonAsInteger_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        J: JsonValue;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        J.SetValue(1);
        V := J.AsInteger();
        ClearLastError();
        RR.Open(Database::"LT VIS2 Row");
        FR := RR.Field(2);
        Ok := TryValue(FR, V);
        ObserveTry(Observer, 'json_tryfn_value', Ok);
        Observer.Observe('json_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('json_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('json_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('json_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48511532335 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('json_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('json_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('json_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Source JsonAsInteger (json), then FR.Value := V into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_JsonAsInteger_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        J: JsonValue;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        J.SetValue(1);
        V := J.AsInteger();
        ClearLastError();
        RR.Open(Database::"LT VIS2 Row");
        FR := RR.Field(2);
        asserterror FR.Value := V;
        Observer.ObserveError('json_aserr_assign');
        Observer.Observe('json_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('json_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('json_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48511532335 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('json_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('json_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('json_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Source JsonAsInteger (json), then FR.Value(V) into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_JsonAsInteger_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        J: JsonValue;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        J.SetValue(1);
        V := J.AsInteger();
        ClearLastError();
        RR.Open(Database::"LT VIS2 Row");
        FR := RR.Field(2);
        asserterror FR.Value(V);
        Observer.ObserveError('json_aserr_value');
        Observer.Observe('json_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('json_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('json_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48511532335 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('json_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('json_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('json_aserr_value_after', '');
        Observer.Verify();
    end;

    // D1 := 20240101D; D2 := 20240102D; V := D2 - D1 (Date - Date, one day apart).
    [Test]
    procedure Variant_DateDifference()
    var
        Observer: Codeunit "Probe Observer";
        D1: Date;
        D2: Date;
        V: Variant;
    begin
        Initialize();
        D1 := 20240101D;
        D2 := 20240102D;
        V := D2 - D1;
        ObserveVariant(Observer, 'datediff', V);
        Observer.Expect('datediff_flags', 'Integer,');
        Observer.Expect('datediff_isoption', 'No');
        Observer.Expect('datediff_isinteger', 'Yes');
        Observer.Expect('datediff_format', '1');
        Observer.Expect('datediff_format9', '1');
        Observer.Verify();
    end;

    // Source DateDifference (datediff), then FR.Value := V into the Date field through a used TryFunction.
    [Test]
    procedure Write_DateDifference_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        D1: Date;
        D2: Date;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        D1 := 20240101D;
        D2 := 20240102D;
        V := D2 - D1;
        ClearLastError();
        RR.Open(Database::"LT VIS2 Row");
        FR := RR.Field(2);
        Ok := TryAssign(FR, V);
        ObserveTry(Observer, 'datediff_tryfn_assign', Ok);
        Observer.Observe('datediff_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('datediff_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('datediff_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('datediff_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48511532335 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('datediff_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('datediff_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('datediff_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Source DateDifference (datediff), then FR.Value(V) into the Date field through a used TryFunction.
    [Test]
    procedure Write_DateDifference_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        D1: Date;
        D2: Date;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        D1 := 20240101D;
        D2 := 20240102D;
        V := D2 - D1;
        ClearLastError();
        RR.Open(Database::"LT VIS2 Row");
        FR := RR.Field(2);
        Ok := TryValue(FR, V);
        ObserveTry(Observer, 'datediff_tryfn_value', Ok);
        Observer.Observe('datediff_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('datediff_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('datediff_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('datediff_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48511532335 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('datediff_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('datediff_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('datediff_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Source DateDifference (datediff), then FR.Value := V into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_DateDifference_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        D1: Date;
        D2: Date;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        D1 := 20240101D;
        D2 := 20240102D;
        V := D2 - D1;
        ClearLastError();
        RR.Open(Database::"LT VIS2 Row");
        FR := RR.Field(2);
        asserterror FR.Value := V;
        Observer.ObserveError('datediff_aserr_assign');
        Observer.Observe('datediff_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('datediff_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('datediff_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48511532335 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('datediff_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('datediff_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('datediff_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Source DateDifference (datediff), then FR.Value(V) into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_DateDifference_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        D1: Date;
        D2: Date;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        D1 := 20240101D;
        D2 := 20240102D;
        V := D2 - D1;
        ClearLastError();
        RR.Open(Database::"LT VIS2 Row");
        FR := RR.Field(2);
        asserterror FR.Value(V);
        Observer.ObserveError('datediff_aserr_value');
        Observer.Observe('datediff_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('datediff_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('datediff_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48511532335 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('datediff_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('datediff_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('datediff_aserr_value_after', '');
        Observer.Verify();
    end;

    // Dec := 1; V := Dec div 1 (Dec: Decimal). Finding: the Variant holds a Decimal, not an Integer, on every version (flags
    // 'Decimal,', IsInteger No, Format '1'). Its writes into the Date field fail like the Integer's on 28.5 and 29.0 (same text and
    // code); 27.5 names NavDecimal in place of NavInteger (Conversion).
    [Test]
    procedure Variant_DecimalDiv()
    var
        Observer: Codeunit "Probe Observer";
        Dec: Decimal;
        V: Variant;
    begin
        Initialize();
        Dec := 1;
        V := Dec div 1;
        ObserveVariant(Observer, 'decdiv', V);
        Observer.Expect('decdiv_flags', 'Decimal,');
        Observer.Expect('decdiv_isoption', 'No');
        Observer.Expect('decdiv_isinteger', 'No');
        Observer.Expect('decdiv_format', '1');
        Observer.Expect('decdiv_format9', '1');
        Observer.Verify();
    end;

    // Source DecimalDiv (decdiv), then FR.Value := V into the Date field through a used TryFunction.
    [Test]
    procedure Write_DecimalDiv_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Dec: Decimal;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        Dec := 1;
        V := Dec div 1;
        ClearLastError();
        RR.Open(Database::"LT VIS2 Row");
        FR := RR.Field(2);
        Ok := TryAssign(FR, V);
        ObserveTry(Observer, 'decdiv_tryfn_assign', Ok);
        Observer.Observe('decdiv_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('decdiv_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('decdiv_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('decdiv_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48511532335 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('decdiv_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDecimal to System.DateTime.');
        Observer.Expect('decdiv_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('decdiv_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // Source DecimalDiv (decdiv), then FR.Value(V) into the Date field through a used TryFunction.
    [Test]
    procedure Write_DecimalDiv_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        Dec: Decimal;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        Dec := 1;
        V := Dec div 1;
        ClearLastError();
        RR.Open(Database::"LT VIS2 Row");
        FR := RR.Field(2);
        Ok := TryValue(FR, V);
        ObserveTry(Observer, 'decdiv_tryfn_value', Ok);
        Observer.Observe('decdiv_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('decdiv_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('decdiv_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('decdiv_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48511532335 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('decdiv_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDecimal to System.DateTime.');
        Observer.Expect('decdiv_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('decdiv_tryfn_value_after', '');
        Observer.Verify();
    end;

    // Source DecimalDiv (decdiv), then FR.Value := V into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_DecimalDiv_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Dec: Decimal;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        Dec := 1;
        V := Dec div 1;
        ClearLastError();
        RR.Open(Database::"LT VIS2 Row");
        FR := RR.Field(2);
        asserterror FR.Value := V;
        Observer.ObserveError('decdiv_aserr_assign');
        Observer.Observe('decdiv_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('decdiv_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('decdiv_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48511532335 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('decdiv_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDecimal to System.DateTime.');
        Observer.Expect('decdiv_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('decdiv_aserr_assign_after', '');
        Observer.Verify();
    end;

    // Source DecimalDiv (decdiv), then FR.Value(V) into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_DecimalDiv_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        Dec: Decimal;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        Dec := 1;
        V := Dec div 1;
        ClearLastError();
        RR.Open(Database::"LT VIS2 Row");
        FR := RR.Field(2);
        asserterror FR.Value(V);
        Observer.ObserveError('decdiv_aserr_value');
        Observer.Observe('decdiv_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('decdiv_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('decdiv_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48511532335 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('decdiv_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDecimal to System.DateTime.');
        Observer.Expect('decdiv_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('decdiv_aserr_value_after', '');
        Observer.Verify();
    end;
}
