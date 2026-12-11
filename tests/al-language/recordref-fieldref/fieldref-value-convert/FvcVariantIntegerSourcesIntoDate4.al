// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/variant/variant-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own table 73508 "LT VIS4 Row", own enum 73508 "LT VIS4 Enum"; test codeunit 73508
// Probe (AL Runner issue 9264, AL Runner pull request 10659): sixteen more expressions that are meant to put an Integer in a
//   Variant, written into a Date field through a FieldRef. FvcVariantIntegerSourcesIntoDate.al (codeunit 73488, corpus pull
//   request 2097), FvcVariantIntegerSourcesIntoDate2.al (codeunit 73489, corpus pull request 2099) and
//   FvcVariantIntegerSourcesIntoDate3.al (codeunit 73507, corpus pull request 2112) measured other sources in the same shape.
//   This file measures expression classes none of them wrote: an Option operand in arithmetic (variable and field), an Enum's
//   AsInteger(), the remaining Byte and Char operators (Byte mod, Char div and mod), Integer arithmetic other than * (-, div,
//   unary minus), Integer results of built-ins (StrLen, List.Count, Abs), a literal converted at the call into a by-value Variant
//   parameter, exit(1) from a procedure typed Variant, a codeunit-level Variant copied to the local, and Time - Time of 31
//   milliseconds. Each source is meant to leave the value 1 (31 for TimeDifference31) in the Variant; the readings show what the
//   Variant really holds (Integer, Option, Byte, Char, Duration or another type), and the writes show whether BC answers as for
//   the typed Integer.
//   Observe round: every test ends with Observer.Finish(), so the CI run reports the readings (OBSERVE messages); the assertions
//   follow.
//   Table 73508: Id (Integer, the key), DateF (field 2, a Normal Date field outside the key) and O (field 3, Option A,B,C).
//   Enum 73508: A (0), B (1).
//   Sources (<Src> in the test name, <src> in the reading keys):
//     OptionAdd (optadd)             O := O::B; V := O + 0 (O: Option A,B,C, a local variable; member index 1)
//     RowOptionAdd (rowoptadd)       Row.O := Row.O::B; V := Row.O + 0 (O: an Option field A,B,C of the table; member index 1)
//     EnumAsInteger (enumint)        E := E::B; V := E.AsInteger() (enum 73508, value B has ordinal 1)
//     ByteMod (bytemod)              B := 1; V := B mod 2 (B: Byte)
//     CharDiv (chardiv)              C := 1; V := C div 1 (C: Char)
//     CharMod (charmod)              C := 1; V := C mod 2 (C: Char)
//     IntegerSubtract (intsub)       I := 1; V := I - 0 (I: Integer)
//     IntegerDiv (intdiv)            I := 1; V := I div 1 (I: Integer)
//     IntegerNegate (intneg)         I := -1; V := -I (I: Integer; unary minus)
//     StrLen (strlen)                V := StrLen('x')
//     ListCount (listcount)          L.Add(5); V := L.Count() (L: List of [Integer], one element)
//     AbsInteger (absint)            V := Abs(-1)
//     ArgumentLiteral (arglit)       the literal 1 passed straight to a by-value Variant parameter (the call converts it)
//     ExitLiteral (exitlit)          V := GetVLiteral() (local procedure GetVLiteral(): Variant; exit(1))
//     GlobalVariant (globalvar)      G := 1; V := G (G: a codeunit-level Variant, V the local)
//     TimeDifference31 (timediff31)  T1 := 080000T; T2 := T1 + 31; V := T2 - T1 (Time - Time, 31 milliseconds apart; value 31)
//   Cells:
//     Variant_<Src>                    readings of the Variant: <src>_flags (the Is* flags in the shape of LTP89IsMisc.al's Flags
//                                      helper), <src>_isoption, <src>_isinteger, <src>_isduration, <src>_isdatetime, <src>_isdate,
//                                      <src>_istime, <src>_isbyte, <src>_ischar, <src>_format (Format(V)), <src>_format9
//                                      (Format(V, 0, 9)). For ArgumentLiteral the readings are taken inside the helper
//                                      ObserveVariant, whose by-value Variant parameter receives the literal 1 at the call.
//     Write_<Src>_<Frame>_<Form>       a write of that Variant into DateF on a fresh RR.Open, FR := RR.Field(2); Frame is TryFunction
//                                      (Ok := TryAssign(FR, V) or TryValue(FR, V), FR by var; reading <cell>_try) or AssertError (a
//                                      lone asserterror in the test method); Form is Assign (FR.Value := V) or Value (FR.Value(V)).
//                                      The cell key is <src>_<frame>_<form> (frame tryfn or aserr; form assign or value). Readings:
//                                      <cell>|text and <cell>|code (ObserveError; 'none' for both when the TryFunction returned true)
//                                      and <cell>_after (Format(FR.Value, 0, 9) after the write).
//                                      ArgumentLiteral passes the literal: TryAssign(FR, 1) and TryValue(FR, 1); its AssertError
//                                      frame is asserterror AssignVariant(FR, 1) or asserterror ValueVariant(FR, 1), plain local
//                                      procedures with the same by-value Variant parameter (a lone asserterror around FR.Value := 1
//                                      would write a typed Integer, not a Variant).
//   Each write test: Initialize() (DeleteAll), V set (not for ArgumentLiteral), ClearLastError, RR.Open, FR := RR.Field(2), then the
//   write; nothing runs between RR.Field and the write.
//   Not measured: values other than 1 (and 31 for Time - Time); Byte + Byte, Integer + and mod, a constant expression, a
//   parenthesized literal, an Integer array element; StrPos, Record.Count, Date2DMY, ArrayLen, FieldNo; other arguments converted
//   at the call (a typed Integer, a Byte or Integer expression, an Option member, a procedure's Integer result); a procedure of
//   another codeunit returning a Variant, exit of a Byte expression, a var parameter set from a literal or a Byte expression;
//   FR.Validate(V); a Time, DateTime or Integer target field.
// BC versions: 27, 28, 29 by CI
table 73508 "LT VIS4 Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; DateF; Date) { }
        field(3; O; Option) { OptionMembers = A,B,C; }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

enum 73508 "LT VIS4 Enum"
{
    Extensible = false;

    value(0; A) { }
    value(1; B) { }
}

codeunit 73508 "LT VIS4 Sources Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        // Source globalvar: a codeunit-level Variant, copied to the test's local V.
        G: Variant;

    // Every test's first line: the table starts empty.
    local procedure Initialize()
    var
        Row: Record "LT VIS4 Row";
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

    // Source arglit, AssertError frame: the same by-value Variant parameter as TryAssign, without [TryFunction].
    local procedure AssignVariant(var FR: FieldRef; V: Variant)
    begin
        FR.Value := V;
    end;

    // Source arglit, AssertError frame: the same by-value Variant parameter as TryValue, without [TryFunction].
    local procedure ValueVariant(var FR: FieldRef; V: Variant)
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

    // Source exitlit: a procedure typed Variant that exits with the literal 1.
    local procedure GetVLiteral(): Variant
    begin
        exit(1);
    end;


    // O := O::B; V := O + 0;
    [Test]
    procedure Variant_OptionAdd()
    var
        Observer: Codeunit "Probe Observer";
        O: Option A,B,C;
        V: Variant;
    begin
        Initialize();
        O := O::B;
        V := O + 0;
        ObserveVariant(Observer, 'optadd', V);
        Observer.Finish();
    end;

    // Source OptionAdd (optadd), then FR.Value := V into the Date field through a used TryFunction.
    [Test]
    procedure Write_OptionAdd_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        O: Option A,B,C;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        O := O::B;
        V := O + 0;
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        Ok := TryAssign(FR, V);
        ObserveTry(Observer, 'optadd_tryfn_assign', Ok);
        Observer.Observe('optadd_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Source OptionAdd (optadd), then FR.Value(V) into the Date field through a used TryFunction.
    [Test]
    procedure Write_OptionAdd_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        O: Option A,B,C;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        O := O::B;
        V := O + 0;
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        Ok := TryValue(FR, V);
        ObserveTry(Observer, 'optadd_tryfn_value', Ok);
        Observer.Observe('optadd_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Source OptionAdd (optadd), then FR.Value := V into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_OptionAdd_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        O: Option A,B,C;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        O := O::B;
        V := O + 0;
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        asserterror FR.Value := V;
        Observer.ObserveError('optadd_aserr_assign');
        Observer.Observe('optadd_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Source OptionAdd (optadd), then FR.Value(V) into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_OptionAdd_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        O: Option A,B,C;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        O := O::B;
        V := O + 0;
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        asserterror FR.Value(V);
        Observer.ObserveError('optadd_aserr_value');
        Observer.Observe('optadd_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Row.O := Row.O::B; V := Row.O + 0;
    [Test]
    procedure Variant_RowOptionAdd()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT VIS4 Row";
        V: Variant;
    begin
        Initialize();
        Row.O := Row.O::B;
        V := Row.O + 0;
        ObserveVariant(Observer, 'rowoptadd', V);
        Observer.Finish();
    end;

    // Source RowOptionAdd (rowoptadd), then FR.Value := V into the Date field through a used TryFunction.
    [Test]
    procedure Write_RowOptionAdd_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT VIS4 Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        Row.O := Row.O::B;
        V := Row.O + 0;
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        Ok := TryAssign(FR, V);
        ObserveTry(Observer, 'rowoptadd_tryfn_assign', Ok);
        Observer.Observe('rowoptadd_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Source RowOptionAdd (rowoptadd), then FR.Value(V) into the Date field through a used TryFunction.
    [Test]
    procedure Write_RowOptionAdd_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT VIS4 Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        Row.O := Row.O::B;
        V := Row.O + 0;
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        Ok := TryValue(FR, V);
        ObserveTry(Observer, 'rowoptadd_tryfn_value', Ok);
        Observer.Observe('rowoptadd_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Source RowOptionAdd (rowoptadd), then FR.Value := V into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_RowOptionAdd_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT VIS4 Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        Row.O := Row.O::B;
        V := Row.O + 0;
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        asserterror FR.Value := V;
        Observer.ObserveError('rowoptadd_aserr_assign');
        Observer.Observe('rowoptadd_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Source RowOptionAdd (rowoptadd), then FR.Value(V) into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_RowOptionAdd_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT VIS4 Row";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        Row.O := Row.O::B;
        V := Row.O + 0;
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        asserterror FR.Value(V);
        Observer.ObserveError('rowoptadd_aserr_value');
        Observer.Observe('rowoptadd_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // E := E::B; V := E.AsInteger();
    [Test]
    procedure Variant_EnumAsInteger()
    var
        Observer: Codeunit "Probe Observer";
        E: Enum "LT VIS4 Enum";
        V: Variant;
    begin
        Initialize();
        E := E::B;
        V := E.AsInteger();
        ObserveVariant(Observer, 'enumint', V);
        Observer.Finish();
    end;

    // Source EnumAsInteger (enumint), then FR.Value := V into the Date field through a used TryFunction.
    [Test]
    procedure Write_EnumAsInteger_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        E: Enum "LT VIS4 Enum";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        E := E::B;
        V := E.AsInteger();
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        Ok := TryAssign(FR, V);
        ObserveTry(Observer, 'enumint_tryfn_assign', Ok);
        Observer.Observe('enumint_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Source EnumAsInteger (enumint), then FR.Value(V) into the Date field through a used TryFunction.
    [Test]
    procedure Write_EnumAsInteger_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        E: Enum "LT VIS4 Enum";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        E := E::B;
        V := E.AsInteger();
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        Ok := TryValue(FR, V);
        ObserveTry(Observer, 'enumint_tryfn_value', Ok);
        Observer.Observe('enumint_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Source EnumAsInteger (enumint), then FR.Value := V into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_EnumAsInteger_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        E: Enum "LT VIS4 Enum";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        E := E::B;
        V := E.AsInteger();
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        asserterror FR.Value := V;
        Observer.ObserveError('enumint_aserr_assign');
        Observer.Observe('enumint_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Source EnumAsInteger (enumint), then FR.Value(V) into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_EnumAsInteger_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        E: Enum "LT VIS4 Enum";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        E := E::B;
        V := E.AsInteger();
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        asserterror FR.Value(V);
        Observer.ObserveError('enumint_aserr_value');
        Observer.Observe('enumint_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // B := 1; V := B mod 2;
    [Test]
    procedure Variant_ByteMod()
    var
        Observer: Codeunit "Probe Observer";
        B: Byte;
        V: Variant;
    begin
        Initialize();
        B := 1;
        V := B mod 2;
        ObserveVariant(Observer, 'bytemod', V);
        Observer.Finish();
    end;

    // Source ByteMod (bytemod), then FR.Value := V into the Date field through a used TryFunction.
    [Test]
    procedure Write_ByteMod_TryFunction_Assign()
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
        V := B mod 2;
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        Ok := TryAssign(FR, V);
        ObserveTry(Observer, 'bytemod_tryfn_assign', Ok);
        Observer.Observe('bytemod_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Source ByteMod (bytemod), then FR.Value(V) into the Date field through a used TryFunction.
    [Test]
    procedure Write_ByteMod_TryFunction_Value()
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
        V := B mod 2;
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        Ok := TryValue(FR, V);
        ObserveTry(Observer, 'bytemod_tryfn_value', Ok);
        Observer.Observe('bytemod_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Source ByteMod (bytemod), then FR.Value := V into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_ByteMod_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        B: Byte;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        B := 1;
        V := B mod 2;
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        asserterror FR.Value := V;
        Observer.ObserveError('bytemod_aserr_assign');
        Observer.Observe('bytemod_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Source ByteMod (bytemod), then FR.Value(V) into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_ByteMod_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        B: Byte;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        B := 1;
        V := B mod 2;
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        asserterror FR.Value(V);
        Observer.ObserveError('bytemod_aserr_value');
        Observer.Observe('bytemod_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // C := 1; V := C div 1;
    [Test]
    procedure Variant_CharDiv()
    var
        Observer: Codeunit "Probe Observer";
        C: Char;
        V: Variant;
    begin
        Initialize();
        C := 1;
        V := C div 1;
        ObserveVariant(Observer, 'chardiv', V);
        Observer.Finish();
    end;

    // Source CharDiv (chardiv), then FR.Value := V into the Date field through a used TryFunction.
    [Test]
    procedure Write_CharDiv_TryFunction_Assign()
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
        V := C div 1;
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        Ok := TryAssign(FR, V);
        ObserveTry(Observer, 'chardiv_tryfn_assign', Ok);
        Observer.Observe('chardiv_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Source CharDiv (chardiv), then FR.Value(V) into the Date field through a used TryFunction.
    [Test]
    procedure Write_CharDiv_TryFunction_Value()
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
        V := C div 1;
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        Ok := TryValue(FR, V);
        ObserveTry(Observer, 'chardiv_tryfn_value', Ok);
        Observer.Observe('chardiv_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Source CharDiv (chardiv), then FR.Value := V into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_CharDiv_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        C: Char;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        C := 1;
        V := C div 1;
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        asserterror FR.Value := V;
        Observer.ObserveError('chardiv_aserr_assign');
        Observer.Observe('chardiv_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Source CharDiv (chardiv), then FR.Value(V) into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_CharDiv_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        C: Char;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        C := 1;
        V := C div 1;
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        asserterror FR.Value(V);
        Observer.ObserveError('chardiv_aserr_value');
        Observer.Observe('chardiv_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // C := 1; V := C mod 2;
    [Test]
    procedure Variant_CharMod()
    var
        Observer: Codeunit "Probe Observer";
        C: Char;
        V: Variant;
    begin
        Initialize();
        C := 1;
        V := C mod 2;
        ObserveVariant(Observer, 'charmod', V);
        Observer.Finish();
    end;

    // Source CharMod (charmod), then FR.Value := V into the Date field through a used TryFunction.
    [Test]
    procedure Write_CharMod_TryFunction_Assign()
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
        V := C mod 2;
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        Ok := TryAssign(FR, V);
        ObserveTry(Observer, 'charmod_tryfn_assign', Ok);
        Observer.Observe('charmod_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Source CharMod (charmod), then FR.Value(V) into the Date field through a used TryFunction.
    [Test]
    procedure Write_CharMod_TryFunction_Value()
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
        V := C mod 2;
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        Ok := TryValue(FR, V);
        ObserveTry(Observer, 'charmod_tryfn_value', Ok);
        Observer.Observe('charmod_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Source CharMod (charmod), then FR.Value := V into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_CharMod_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        C: Char;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        C := 1;
        V := C mod 2;
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        asserterror FR.Value := V;
        Observer.ObserveError('charmod_aserr_assign');
        Observer.Observe('charmod_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Source CharMod (charmod), then FR.Value(V) into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_CharMod_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        C: Char;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        C := 1;
        V := C mod 2;
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        asserterror FR.Value(V);
        Observer.ObserveError('charmod_aserr_value');
        Observer.Observe('charmod_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // I := 1; V := I - 0;
    [Test]
    procedure Variant_IntegerSubtract()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        V: Variant;
    begin
        Initialize();
        I := 1;
        V := I - 0;
        ObserveVariant(Observer, 'intsub', V);
        Observer.Finish();
    end;

    // Source IntegerSubtract (intsub), then FR.Value := V into the Date field through a used TryFunction.
    [Test]
    procedure Write_IntegerSubtract_TryFunction_Assign()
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
        V := I - 0;
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        Ok := TryAssign(FR, V);
        ObserveTry(Observer, 'intsub_tryfn_assign', Ok);
        Observer.Observe('intsub_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Source IntegerSubtract (intsub), then FR.Value(V) into the Date field through a used TryFunction.
    [Test]
    procedure Write_IntegerSubtract_TryFunction_Value()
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
        V := I - 0;
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        Ok := TryValue(FR, V);
        ObserveTry(Observer, 'intsub_tryfn_value', Ok);
        Observer.Observe('intsub_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Source IntegerSubtract (intsub), then FR.Value := V into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_IntegerSubtract_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        I := 1;
        V := I - 0;
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        asserterror FR.Value := V;
        Observer.ObserveError('intsub_aserr_assign');
        Observer.Observe('intsub_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Source IntegerSubtract (intsub), then FR.Value(V) into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_IntegerSubtract_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        I := 1;
        V := I - 0;
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        asserterror FR.Value(V);
        Observer.ObserveError('intsub_aserr_value');
        Observer.Observe('intsub_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // I := 1; V := I div 1;
    [Test]
    procedure Variant_IntegerDiv()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        V: Variant;
    begin
        Initialize();
        I := 1;
        V := I div 1;
        ObserveVariant(Observer, 'intdiv', V);
        Observer.Finish();
    end;

    // Source IntegerDiv (intdiv), then FR.Value := V into the Date field through a used TryFunction.
    [Test]
    procedure Write_IntegerDiv_TryFunction_Assign()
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
        V := I div 1;
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        Ok := TryAssign(FR, V);
        ObserveTry(Observer, 'intdiv_tryfn_assign', Ok);
        Observer.Observe('intdiv_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Source IntegerDiv (intdiv), then FR.Value(V) into the Date field through a used TryFunction.
    [Test]
    procedure Write_IntegerDiv_TryFunction_Value()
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
        V := I div 1;
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        Ok := TryValue(FR, V);
        ObserveTry(Observer, 'intdiv_tryfn_value', Ok);
        Observer.Observe('intdiv_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Source IntegerDiv (intdiv), then FR.Value := V into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_IntegerDiv_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        I := 1;
        V := I div 1;
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        asserterror FR.Value := V;
        Observer.ObserveError('intdiv_aserr_assign');
        Observer.Observe('intdiv_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Source IntegerDiv (intdiv), then FR.Value(V) into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_IntegerDiv_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        I := 1;
        V := I div 1;
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        asserterror FR.Value(V);
        Observer.ObserveError('intdiv_aserr_value');
        Observer.Observe('intdiv_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // I := -1; V := -I;
    [Test]
    procedure Variant_IntegerNegate()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        V: Variant;
    begin
        Initialize();
        I := -1;
        V := -I;
        ObserveVariant(Observer, 'intneg', V);
        Observer.Finish();
    end;

    // Source IntegerNegate (intneg), then FR.Value := V into the Date field through a used TryFunction.
    [Test]
    procedure Write_IntegerNegate_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        I := -1;
        V := -I;
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        Ok := TryAssign(FR, V);
        ObserveTry(Observer, 'intneg_tryfn_assign', Ok);
        Observer.Observe('intneg_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Source IntegerNegate (intneg), then FR.Value(V) into the Date field through a used TryFunction.
    [Test]
    procedure Write_IntegerNegate_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        I := -1;
        V := -I;
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        Ok := TryValue(FR, V);
        ObserveTry(Observer, 'intneg_tryfn_value', Ok);
        Observer.Observe('intneg_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Source IntegerNegate (intneg), then FR.Value := V into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_IntegerNegate_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        I := -1;
        V := -I;
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        asserterror FR.Value := V;
        Observer.ObserveError('intneg_aserr_assign');
        Observer.Observe('intneg_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Source IntegerNegate (intneg), then FR.Value(V) into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_IntegerNegate_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        I: Integer;
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        I := -1;
        V := -I;
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        asserterror FR.Value(V);
        Observer.ObserveError('intneg_aserr_value');
        Observer.Observe('intneg_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // V := StrLen('x');
    [Test]
    procedure Variant_StrLen()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
    begin
        Initialize();
        V := StrLen('x');
        ObserveVariant(Observer, 'strlen', V);
        Observer.Finish();
    end;

    // Source StrLen (strlen), then FR.Value := V into the Date field through a used TryFunction.
    [Test]
    procedure Write_StrLen_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        V := StrLen('x');
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        Ok := TryAssign(FR, V);
        ObserveTry(Observer, 'strlen_tryfn_assign', Ok);
        Observer.Observe('strlen_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Source StrLen (strlen), then FR.Value(V) into the Date field through a used TryFunction.
    [Test]
    procedure Write_StrLen_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        V := StrLen('x');
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        Ok := TryValue(FR, V);
        ObserveTry(Observer, 'strlen_tryfn_value', Ok);
        Observer.Observe('strlen_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Source StrLen (strlen), then FR.Value := V into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_StrLen_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        V := StrLen('x');
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        asserterror FR.Value := V;
        Observer.ObserveError('strlen_aserr_assign');
        Observer.Observe('strlen_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Source StrLen (strlen), then FR.Value(V) into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_StrLen_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        V := StrLen('x');
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        asserterror FR.Value(V);
        Observer.ObserveError('strlen_aserr_value');
        Observer.Observe('strlen_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // L.Add(5); V := L.Count();
    [Test]
    procedure Variant_ListCount()
    var
        Observer: Codeunit "Probe Observer";
        L: List of [Integer];
        V: Variant;
    begin
        Initialize();
        L.Add(5);
        V := L.Count();
        ObserveVariant(Observer, 'listcount', V);
        Observer.Finish();
    end;

    // Source ListCount (listcount), then FR.Value := V into the Date field through a used TryFunction.
    [Test]
    procedure Write_ListCount_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        L: List of [Integer];
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        L.Add(5);
        V := L.Count();
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        Ok := TryAssign(FR, V);
        ObserveTry(Observer, 'listcount_tryfn_assign', Ok);
        Observer.Observe('listcount_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Source ListCount (listcount), then FR.Value(V) into the Date field through a used TryFunction.
    [Test]
    procedure Write_ListCount_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        L: List of [Integer];
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        L.Add(5);
        V := L.Count();
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        Ok := TryValue(FR, V);
        ObserveTry(Observer, 'listcount_tryfn_value', Ok);
        Observer.Observe('listcount_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Source ListCount (listcount), then FR.Value := V into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_ListCount_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        L: List of [Integer];
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        L.Add(5);
        V := L.Count();
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        asserterror FR.Value := V;
        Observer.ObserveError('listcount_aserr_assign');
        Observer.Observe('listcount_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Source ListCount (listcount), then FR.Value(V) into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_ListCount_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        L: List of [Integer];
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        L.Add(5);
        V := L.Count();
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        asserterror FR.Value(V);
        Observer.ObserveError('listcount_aserr_value');
        Observer.Observe('listcount_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // V := Abs(-1);
    [Test]
    procedure Variant_AbsInteger()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
    begin
        Initialize();
        V := Abs(-1);
        ObserveVariant(Observer, 'absint', V);
        Observer.Finish();
    end;

    // Source AbsInteger (absint), then FR.Value := V into the Date field through a used TryFunction.
    [Test]
    procedure Write_AbsInteger_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        V := Abs(-1);
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        Ok := TryAssign(FR, V);
        ObserveTry(Observer, 'absint_tryfn_assign', Ok);
        Observer.Observe('absint_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Source AbsInteger (absint), then FR.Value(V) into the Date field through a used TryFunction.
    [Test]
    procedure Write_AbsInteger_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        V := Abs(-1);
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        Ok := TryValue(FR, V);
        ObserveTry(Observer, 'absint_tryfn_value', Ok);
        Observer.Observe('absint_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Source AbsInteger (absint), then FR.Value := V into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_AbsInteger_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        V := Abs(-1);
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        asserterror FR.Value := V;
        Observer.ObserveError('absint_aserr_assign');
        Observer.Observe('absint_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Source AbsInteger (absint), then FR.Value(V) into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_AbsInteger_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        V := Abs(-1);
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        asserterror FR.Value(V);
        Observer.ObserveError('absint_aserr_value');
        Observer.Observe('absint_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // The literal 1 passed straight to ObserveVariant's by-value Variant parameter; the readings are taken inside it.
    [Test]
    procedure Variant_ArgumentLiteral()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveVariant(Observer, 'arglit', 1);
        Observer.Finish();
    end;

    // Source ArgumentLiteral (arglit): TryAssign(FR, 1), the literal converted at the call into the by-value Variant parameter; the used
    // TryFunction runs FR.Value := V into the Date field.
    [Test]
    procedure Write_ArgumentLiteral_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        Ok: Boolean;
    begin
        Initialize();
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        Ok := TryAssign(FR, 1);
        ObserveTry(Observer, 'arglit_tryfn_assign', Ok);
        Observer.Observe('arglit_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Source ArgumentLiteral (arglit): TryValue(FR, 1), the literal converted at the call into the by-value Variant parameter; the used
    // TryFunction runs FR.Value(V) into the Date field.
    [Test]
    procedure Write_ArgumentLiteral_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        Ok: Boolean;
    begin
        Initialize();
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        Ok := TryValue(FR, 1);
        ObserveTry(Observer, 'arglit_tryfn_value', Ok);
        Observer.Observe('arglit_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Source ArgumentLiteral (arglit): asserterror AssignVariant(FR, 1), the literal converted at the call into the by-value Variant
    // parameter; the procedure runs FR.Value := V into the Date field.
    [Test]
    procedure Write_ArgumentLiteral_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Initialize();
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        asserterror AssignVariant(FR, 1);
        Observer.ObserveError('arglit_aserr_assign');
        Observer.Observe('arglit_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Source ArgumentLiteral (arglit): asserterror ValueVariant(FR, 1), the literal converted at the call into the by-value Variant
    // parameter; the procedure runs FR.Value(V) into the Date field.
    [Test]
    procedure Write_ArgumentLiteral_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
    begin
        Initialize();
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        asserterror ValueVariant(FR, 1);
        Observer.ObserveError('arglit_aserr_value');
        Observer.Observe('arglit_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // V := GetVLiteral();
    [Test]
    procedure Variant_ExitLiteral()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
    begin
        Initialize();
        V := GetVLiteral();
        ObserveVariant(Observer, 'exitlit', V);
        Observer.Finish();
    end;

    // Source ExitLiteral (exitlit), then FR.Value := V into the Date field through a used TryFunction.
    [Test]
    procedure Write_ExitLiteral_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        V := GetVLiteral();
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        Ok := TryAssign(FR, V);
        ObserveTry(Observer, 'exitlit_tryfn_assign', Ok);
        Observer.Observe('exitlit_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Source ExitLiteral (exitlit), then FR.Value(V) into the Date field through a used TryFunction.
    [Test]
    procedure Write_ExitLiteral_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        V := GetVLiteral();
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        Ok := TryValue(FR, V);
        ObserveTry(Observer, 'exitlit_tryfn_value', Ok);
        Observer.Observe('exitlit_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Source ExitLiteral (exitlit), then FR.Value := V into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_ExitLiteral_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        V := GetVLiteral();
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        asserterror FR.Value := V;
        Observer.ObserveError('exitlit_aserr_assign');
        Observer.Observe('exitlit_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Source ExitLiteral (exitlit), then FR.Value(V) into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_ExitLiteral_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        V := GetVLiteral();
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        asserterror FR.Value(V);
        Observer.ObserveError('exitlit_aserr_value');
        Observer.Observe('exitlit_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // G := 1; V := G;
    [Test]
    procedure Variant_GlobalVariant()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
    begin
        Initialize();
        G := 1;
        V := G;
        ObserveVariant(Observer, 'globalvar', V);
        Observer.Finish();
    end;

    // Source GlobalVariant (globalvar), then FR.Value := V into the Date field through a used TryFunction.
    [Test]
    procedure Write_GlobalVariant_TryFunction_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        G := 1;
        V := G;
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        Ok := TryAssign(FR, V);
        ObserveTry(Observer, 'globalvar_tryfn_assign', Ok);
        Observer.Observe('globalvar_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Source GlobalVariant (globalvar), then FR.Value(V) into the Date field through a used TryFunction.
    [Test]
    procedure Write_GlobalVariant_TryFunction_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        Initialize();
        G := 1;
        V := G;
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        Ok := TryValue(FR, V);
        ObserveTry(Observer, 'globalvar_tryfn_value', Ok);
        Observer.Observe('globalvar_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Source GlobalVariant (globalvar), then FR.Value := V into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_GlobalVariant_AssertError_Assign()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        G := 1;
        V := G;
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        asserterror FR.Value := V;
        Observer.ObserveError('globalvar_aserr_assign');
        Observer.Observe('globalvar_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Source GlobalVariant (globalvar), then FR.Value(V) into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_GlobalVariant_AssertError_Value()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        FR: FieldRef;
        V: Variant;
    begin
        Initialize();
        G := 1;
        V := G;
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        asserterror FR.Value(V);
        Observer.ObserveError('globalvar_aserr_value');
        Observer.Observe('globalvar_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // T1 := 080000T; T2 := T1 + 31; V := T2 - T1;
    [Test]
    procedure Variant_TimeDifference31()
    var
        Observer: Codeunit "Probe Observer";
        T1: Time;
        T2: Time;
        V: Variant;
    begin
        Initialize();
        T1 := 080000T;
        T2 := T1 + 31;
        V := T2 - T1;
        ObserveVariant(Observer, 'timediff31', V);
        Observer.Finish();
    end;

    // Source TimeDifference31 (timediff31), then FR.Value := V into the Date field through a used TryFunction.
    [Test]
    procedure Write_TimeDifference31_TryFunction_Assign()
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
        T2 := T1 + 31;
        V := T2 - T1;
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        Ok := TryAssign(FR, V);
        ObserveTry(Observer, 'timediff31_tryfn_assign', Ok);
        Observer.Observe('timediff31_tryfn_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Source TimeDifference31 (timediff31), then FR.Value(V) into the Date field through a used TryFunction.
    [Test]
    procedure Write_TimeDifference31_TryFunction_Value()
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
        T2 := T1 + 31;
        V := T2 - T1;
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        Ok := TryValue(FR, V);
        ObserveTry(Observer, 'timediff31_tryfn_value', Ok);
        Observer.Observe('timediff31_tryfn_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Source TimeDifference31 (timediff31), then FR.Value := V into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_TimeDifference31_AssertError_Assign()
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
        T2 := T1 + 31;
        V := T2 - T1;
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        asserterror FR.Value := V;
        Observer.ObserveError('timediff31_aserr_assign');
        Observer.Observe('timediff31_aserr_assign_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;

    // Source TimeDifference31 (timediff31), then FR.Value(V) into the Date field through a lone asserterror in the test method.
    [Test]
    procedure Write_TimeDifference31_AssertError_Value()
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
        T2 := T1 + 31;
        V := T2 - T1;
        ClearLastError();
        RR.Open(Database::"LT VIS4 Row");
        FR := RR.Field(2);
        asserterror FR.Value(V);
        Observer.ObserveError('timediff31_aserr_value');
        Observer.Observe('timediff31_aserr_value_after', Format(FR.Value, 0, 9));
        Observer.Finish();
    end;
}
