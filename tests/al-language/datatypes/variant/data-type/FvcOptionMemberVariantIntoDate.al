// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/variant/variant-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own table 73487 "LT VRO Row"; test codeunit 73487
// Probe (AL Runner issue 9264, review of AL Runner pull request 10355): what a Variant holds after V := Row.O::B, a member constant of a
//   record's Option field, and what a FieldRef write of that Variant into a Date field does. The control is the same member through a
//   local Option variable, V := LocalO::B, which LTP89IsMisc.al (codeunit 74630) reads as 'Integer,' (option_literal).
//   Measured by this pull request's CI run 48394953552 on 27.5, 28.5 and 29.0; the readings are asserted verbatim.
//   Finding: a record Option member constant in a Variant is an Integer, like the local literal. For both V := Row.O::B and
//   V := LocalO::B, on every version: flags 'Integer,', IsOption No, IsInteger Yes, Format(V) '1', Format(V, 0, 9) '1'.
//   The write of that Variant into the Date field fails the same way for both sources, both frames and both forms (FR.Value := V and
//   FR.Value(V)); every TryFunction returns false (No) and the field stays blank (''):
//     BC 28.5 and 29.0: 'The format of the Date '1' does not match your device's date settings.\\Make sure that the day, month, and year
//       are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format
//       'yyyy-mm-dd'.' (Evaluate:Conversion)
//     BC 27.5 (#else): 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.' (Conversion)
//   Table 73487: Id (Integer, the key), O (Option A,B,C, a Normal field) and DateF (a Normal Date field outside the key).
//   Cells:
//     Variant_RecordOptionMember  V := Row.O::B, readings keyed recmember: <src>_flags (the Is* flags in the shape of
//                                 LTP89IsMisc.al's Flags helper), <src>_isoption, <src>_isinteger, <src>_format (Format(V)) and
//                                 <src>_format9 (Format(V, 0, 9))
//     Variant_LocalOptionMember   the same readings for V := LocalO::B (LocalO: Option A,B,C), keyed localmember
//     Write_<Src>_<Frame>_<Form>  a write of that Variant into DateF on a fresh RR.Open, FR := RR.Field(3); Src is RecordMember or
//                                 LocalMember; Frame is TryFunction (Ok := TryAssign(FR, V) or TryValue(FR, V), FR by var; reading
//                                 <cell>_try) or AssertError (a lone asserterror in the test method); Form is Assign (FR.Value := V) or
//                                 Value (FR.Value(V)). The cell key is <src>_<frame>_<form> (rec or local; tryfn or aserr;
//                                 assign or value). Readings: <cell>|text and <cell>|code (ObserveError; 'none' for both when the
//                                 TryFunction returned true) and <cell>_after (Format(FR.Value, 0, 9) after the write).
//   Each write test: Initialize() (DeleteAll), V set, ClearLastError, RR.Open, FR := RR.Field(3), then the write; nothing runs between
//   RR.Field and the write.
//   Not measured: FR.Validate(V); members other than B; an Option field read back from a stored row (V := Row.O);
//   an enum member; a Time, DateTime or Integer target field; a typed Option (not in a Variant) written into the FieldRef.
// BC versions: 27, 28, 29 by CI
table 73487 "LT VRO Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; O; Option) { OptionMembers = A,B,C; }
        field(3; DateF; Date) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 73487 "LT VRO Option Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // Every test's first line: the table starts empty.
    local procedure Initialize()
    var
        Row: Record "LT VRO Row";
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

    // V := Row.O::B, a member constant of the record's Option field.
    [Test]
    procedure Variant_RecordOptionMember()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT VRO Row";
        V: Variant;
    begin
        Initialize();
        V := Row.O::B;
        ObserveVariant(Observer, 'recmember', V);
        Observer.Expect('recmember_flags', 'Integer,');
        Observer.Expect('recmember_isoption', 'No');
        Observer.Expect('recmember_isinteger', 'Yes');
        Observer.Expect('recmember_format', '1');
        Observer.Expect('recmember_format9', '1');
        Observer.Verify();
    end;

    // Control: V := LocalO::B, a local Option variable's member (LTP89IsMisc.al option_literal).
    [Test]
    procedure Variant_LocalOptionMember()
    var
        Observer: Codeunit "Probe Observer";
        LocalO: Option A,B,C;
        V: Variant;
    begin
        Initialize();
        V := LocalO::B;
        ObserveVariant(Observer, 'localmember', V);
        Observer.Expect('localmember_flags', 'Integer,');
        Observer.Expect('localmember_isoption', 'No');
        Observer.Expect('localmember_isinteger', 'Yes');
        Observer.Expect('localmember_format', '1');
        Observer.Expect('localmember_format9', '1');
        Observer.Verify();
    end;

    // V := Row.O::B, then FR.Value := V into the Date field through a used TryFunction.
    [Test]
    procedure Write_RecordMember_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT VRO Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        V := Row.O::B;
        ClearLastError();
        RR.Open(Database::"LT VRO Row");
        FR := RR.Field(3);
        Ok := TryAssign(FR, V);
        ObserveTry(Observer, 'rec_tryfn_assign', Ok);
        Observer.Observe('rec_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('rec_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('rec_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('rec_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48394953552 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('rec_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('rec_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('rec_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // V := Row.O::B, then FR.Value(V) into the Date field through a used TryFunction.
    [Test]
    procedure Write_RecordMember_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT VRO Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        V := Row.O::B;
        ClearLastError();
        RR.Open(Database::"LT VRO Row");
        FR := RR.Field(3);
        Ok := TryValue(FR, V);
        ObserveTry(Observer, 'rec_tryfn_value', Ok);
        Observer.Observe('rec_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('rec_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('rec_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('rec_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48394953552 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('rec_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('rec_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('rec_tryfn_value_after', '');
        Observer.Verify();
    end;

    // V := Row.O::B, then FR.Value := V into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_RecordMember_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT VRO Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        V := Row.O::B;
        ClearLastError();
        RR.Open(Database::"LT VRO Row");
        FR := RR.Field(3);
        asserterror FR.Value := V;
        Observer.ObserveError('rec_aserr_assign');
        Observer.Observe('rec_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('rec_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('rec_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48394953552 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('rec_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('rec_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('rec_aserr_assign_after', '');
        Observer.Verify();
    end;

    // V := Row.O::B, then FR.Value(V) into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_RecordMember_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT VRO Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        V := Row.O::B;
        ClearLastError();
        RR.Open(Database::"LT VRO Row");
        FR := RR.Field(3);
        asserterror FR.Value(V);
        Observer.ObserveError('rec_aserr_value');
        Observer.Observe('rec_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('rec_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('rec_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48394953552 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('rec_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('rec_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('rec_aserr_value_after', '');
        Observer.Verify();
    end;

    // V := LocalO::B, then FR.Value := V into the Date field through a used TryFunction.
    [Test]
    procedure Write_LocalMember_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        LocalO: Option A,B,C;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        V := LocalO::B;
        ClearLastError();
        RR.Open(Database::"LT VRO Row");
        FR := RR.Field(3);
        Ok := TryAssign(FR, V);
        ObserveTry(Observer, 'local_tryfn_assign', Ok);
        Observer.Observe('local_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Expect('local_tryfn_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('local_tryfn_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('local_tryfn_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48394953552 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('local_tryfn_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('local_tryfn_assign|code', 'Conversion');
#endif
        Observer.Expect('local_tryfn_assign_after', '');
        Observer.Verify();
    end;

    // V := LocalO::B, then FR.Value(V) into the Date field through a used TryFunction.
    [Test]
    procedure Write_LocalMember_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        LocalO: Option A,B,C;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        V := LocalO::B;
        ClearLastError();
        RR.Open(Database::"LT VRO Row");
        FR := RR.Field(3);
        Ok := TryValue(FR, V);
        ObserveTry(Observer, 'local_tryfn_value', Ok);
        Observer.Observe('local_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Expect('local_tryfn_value_try', 'No');
#if BC28PLUS
        Observer.Expect('local_tryfn_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('local_tryfn_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48394953552 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('local_tryfn_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('local_tryfn_value|code', 'Conversion');
#endif
        Observer.Expect('local_tryfn_value_after', '');
        Observer.Verify();
    end;

    // V := LocalO::B, then FR.Value := V into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_LocalMember_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        LocalO: Option A,B,C;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        V := LocalO::B;
        ClearLastError();
        RR.Open(Database::"LT VRO Row");
        FR := RR.Field(3);
        asserterror FR.Value := V;
        Observer.ObserveError('local_aserr_assign');
        Observer.Observe('local_aserr_assign_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('local_aserr_assign|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('local_aserr_assign|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48394953552 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('local_aserr_assign|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('local_aserr_assign|code', 'Conversion');
#endif
        Observer.Expect('local_aserr_assign_after', '');
        Observer.Verify();
    end;

    // V := LocalO::B, then FR.Value(V) into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_LocalMember_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        LocalO: Option A,B,C;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        V := LocalO::B;
        ClearLastError();
        RR.Open(Database::"LT VRO Row");
        FR := RR.Field(3);
        asserterror FR.Value(V);
        Observer.ObserveError('local_aserr_value');
        Observer.Observe('local_aserr_value_after', Format(FR.Value, 0, 9));
#if BC28PLUS
        Observer.Expect('local_aserr_value|text', 'The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.');
        Observer.Expect('local_aserr_value|code', 'Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48394953552 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('local_aserr_value|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.');
        Observer.Expect('local_aserr_value|code', 'Conversion');
#endif
        Observer.Expect('local_aserr_value_after', '');
        Observer.Verify();
    end;
}
